const fs = require('node:fs');

const ROW_WIDTH = 108;

async function main() {
  const [pascalOutputPath, wasmPath] = process.argv.slice(2);
  if (!pascalOutputPath || !wasmPath) {
    throw new Error('Usage: node compare-oop-text-window-dispatch.js <OOPWIN.OUT> <oop_label.wasm>');
  }

  const pascalRows = fs.readFileSync(pascalOutputPath, 'utf8')
    .trim()
    .split(/\r?\n/)
    .map((line) => line.trim().split(/\s+/).map(Number));
  const labels = [
    'CR with zero accumulated lines',
    'single-line DisplayMessage',
    'default-title multi-line window',
    'explicit @ title',
    'empty @ title fallback',
    'selected missing hyperlink',
    'selected hyperlink with OOP label send',
  ];
  const fieldNames = [
    'case id', 'cursor position', 'cycle', 'window requested', 'title length',
    ...Array.from({ length: 50 }, (_, index) => `title byte ${index + 1}`),
    'DisplayMessage calls', 'DisplayMessage duration', 'message length',
    ...Array.from({ length: 50 }, (_, index) => `message byte ${index + 1}`),
  ];
  if (fieldNames.length !== ROW_WIDTH || pascalRows.length !== labels.length ||
      pascalRows.some((row) => row.length !== ROW_WIDTH)) {
    throw new Error(`Direct Pascal output has unexpected shape: ${pascalRows.length} rows, expected ${labels.length} rows of ${ROW_WIDTH} fields.`);
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const { exports } = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 }),
  });
  const captureResult = exports.run_oop_window_dispatch_checks();
  if (captureResult !== 0) throw new Error(`Production OOP text-window capture returned ${captureResult}.`);
  const production = new Int16Array(exports.memory.buffer,
    exports.oop_window_dispatch_output_ptr(), labels.length * ROW_WIDTH);

  let comparisons = 0;
  for (let rowIndex = 0; rowIndex < labels.length; rowIndex++) {
    for (let fieldIndex = 0; fieldIndex < ROW_WIDTH; fieldIndex++) {
      comparisons++;
      const actual = production[rowIndex * ROW_WIDTH + fieldIndex];
      const expected = pascalRows[rowIndex][fieldIndex];
      if (actual !== expected) {
        const start = rowIndex * ROW_WIDTH;
        const row = Array.from(production.subarray(start, start + ROW_WIDTH));
        throw new Error(`${labels[rowIndex]}: ${fieldNames[fieldIndex]} differs: production ${actual}, compiled Pascal ${expected}; row production=[${row.join(' ')}], Pascal=[${pascalRows[rowIndex].join(' ')}]`);
      }
    }
  }

  console.log(`OOP text-window dispatch: ${labels.length}/${labels.length} compiled-Pascal cases match production across ${comparisons}/${comparisons} fields.`);
  labels.forEach((label, index) => {
    const row = Array.from(production.subarray(index * ROW_WIDTH, (index + 1) * ROW_WIDTH));
    const titleLength = row[4];
    const messageLength = row[57];
    const title = String.fromCharCode(...row.slice(5, 5 + titleLength));
    const message = String.fromCharCode(...row.slice(58, 58 + messageLength));
    console.log(`  ${index + 1}. ${label}: cursor=${row[1]} cycle=${row[2]} window=${row[3]} title=${JSON.stringify(title)} message=${JSON.stringify(message)} DisplayMessage=${row[55] ? `${row[56]} ticks` : 'none'}`);
  });
}

main().catch((error) => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
