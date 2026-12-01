const fs = require('node:fs');

async function main() {
  const [pascalOutputPath, wasmPath] = process.argv.slice(2);
  if (!pascalOutputPath || !wasmPath) {
    throw new Error('Usage: node compare-oop-script-entry.js <OOPENT.OUT> <oop_label.wasm>');
  }

  const pascalRows = fs.readFileSync(pascalOutputPath, 'utf8')
    .trim()
    .split(/\r?\n/)
    .map((line) => line.trim().split(/\s+/).map(Number));
  const labels = [
    'object-header line skip',
    'slash directional movement',
    'question-mark directional movement',
    'directional movement with trailing command text',
    'empty command line skip',
  ];
  const fieldNames = [
    'case id', 'cursor position', 'cycle', 'stat x', 'stat y',
    'source tile element', 'source tile color', 'east tile element',
    'east tile color', 'under element', 'under color',
  ];
  if (pascalRows.length !== labels.length || pascalRows.some((row) => row.length !== fieldNames.length)) {
    throw new Error(`Direct Pascal output has unexpected shape: ${pascalRows.length} rows, expected ${labels.length} rows of ${fieldNames.length} fields.`);
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const { exports } = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 }),
  });
  const captureResult = exports.run_oop_script_entry_capture_checks();
  if (captureResult !== 0) throw new Error(`Production OOP script-entry capture returned ${captureResult}.`);
  const production = new Int16Array(exports.memory.buffer,
    exports.oop_script_entry_output_ptr(), labels.length * fieldNames.length);

  let comparisons = 0;
  for (let rowIndex = 0; rowIndex < labels.length; rowIndex++) {
    for (let fieldIndex = 0; fieldIndex < fieldNames.length; fieldIndex++) {
      comparisons++;
      const actual = production[rowIndex * fieldNames.length + fieldIndex];
      const expected = pascalRows[rowIndex][fieldIndex];
      if (actual !== expected) {
        throw new Error(`${labels[rowIndex]}: ${fieldNames[fieldIndex]} differs: production ${actual}, compiled Pascal ${expected}; row production=[${Array.from(production.subarray(rowIndex * fieldNames.length, (rowIndex + 1) * fieldNames.length)).join(' ')}], Pascal=[${pascalRows[rowIndex].join(' ')}]`);
      }
    }
  }

  console.log(`OOP script entry: ${labels.length}/${labels.length} compiled-Pascal cases match production across ${comparisons}/${comparisons} fields.`);
  labels.forEach((label, index) => {
    const row = Array.from(production.subarray(index * fieldNames.length, (index + 1) * fieldNames.length));
    console.log(`  ${index + 1}. ${label}: ${row.join(' ')}`);
  });
}

main().catch((error) => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
