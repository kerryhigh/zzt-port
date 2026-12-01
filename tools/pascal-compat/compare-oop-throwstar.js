const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-throwstar.js OOPTHRW.OUT board_shoot.wasm');
}

const caseCount = 3;
const stride = 21;
const fieldNames = [
  'case', 'script cursor', 'object cycle', 'stat count',
  'source element', 'source color', 'target element', 'target color',
  'sound queue length', 'star x', 'star y', 'star cycle', 'star source',
  'star lifetime', 'star third parameter', 'star step x', 'star step y',
  'star under element', 'star under color', 'star data position', 'star data length'
];
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== caseCount) {
  throw new Error(`Turbo Pascal OOP #THROWSTAR output should contain ${caseCount} rows; got ${lines.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_throwstar_checks();
  if (status !== 0) throw new Error(`Production OOP #THROWSTAR harness returned ${status}`);
  const pointer = instance.exports.oop_throwstar_output_ptr();
  const debugPointer = instance.exports.oop_throwstar_debug_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, caseCount * stride);
  const debug = new Int16Array(instance.exports.memory.buffer, debugPointer, caseCount * 3);
  const mismatches = [];

  for (let row = 0; row < caseCount; row++) {
    const expected = lines[row].trim().split(/\s+/).map(Number);
    if (expected.length !== stride || expected[0] !== row + 1) {
      throw new Error(`Malformed Turbo Pascal OOP #THROWSTAR row ${row + 1}: ${lines[row]}`);
    }
    for (let field = 0; field < stride; field++) {
      const actual = production[row * stride + field];
      if (actual !== expected[field]) {
        mismatches.push(`#THROWSTAR ${['empty', 'water', 'solid'][row]} ${fieldNames[field]} differs: production=${actual}, Pascal=${expected[field]}`);
      }
    }
  }

  if (mismatches.length !== 0) {
    const debugRows = Array.from({length: caseCount}, (_, row) =>
      `${['empty', 'water', 'solid'][row]} { cursor=${debug[row * 3]}, oop_char=${debug[row * 3 + 1]}, data_pos=${debug[row * 3 + 2]} }`
    );
    throw new Error(`${mismatches.join('\n')}\nProduction parser checkpoints: ${debugRows.join('; ')}`);
  }

  console.log(`Turbo Pascal versus production OOP #THROWSTAR: ${caseCount}/${caseCount} empty/water/solid cases and ${caseCount * stride}/${caseCount * stride} state fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
