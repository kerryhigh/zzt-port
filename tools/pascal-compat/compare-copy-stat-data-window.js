const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-copy-stat-data-window.js EDTCOPY.OUT editor_flood_fill.wasm');
}

const expectedRows = [
  [1, 1, 1, 65],
  [2, 2, 1, 65, 1, 66],
  [3, 2, 0, 0],
  [4, 1, 3, 128, 0, 255],
  [5, 1, 50, ...Array(50).fill(65)],
  [6, 0],
  [7, 1, 0],
  [8, 1, 50, ...Array(50).fill(65)]
];
const directLines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (directLines.length !== expectedRows.length) {
  throw new Error(`Direct Pascal stat-text import produced ${directLines.length} cases; expected ${expectedRows.length}.`);
}
const direct = [];
for (let row = 0; row < directLines.length; row++) {
  const values = directLines[row].trim().split(/\s+/).map(Number);
  const expected = expectedRows[row];
  if (values.length !== expected.length
      || values.some((value, index) => value !== expected[index])) {
    throw new Error(`Direct Pascal CopyStatData case ${row + 1} differs: ${values.join(',')}`);
  }
  direct.push(...values, -1);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_copy_stat_text_window_checks();
  if (result !== 0) throw new Error(`Shared stat-text import check returned ${result}.`);
  const pointer = exports.editor_copy_stat_text_window_output_ptr();
  const count = exports.editor_copy_stat_text_window_output_length();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, count));
  const difference = direct.findIndex((value, index) => value !== production[index]);
  if (difference >= 0 || production.length < direct.length) {
    const field = difference >= 0 ? difference : Math.min(direct.length, production.length);
    throw new Error(`Pascal/shared CopyStatDataToTextWindow first divergence at serialized state field ${field}: Pascal ${direct[field]}, production ${production[field]}; lengths ${direct.length}/${production.length}.`);
  }
  const productionOnlyFallback = [9, 1, 1, 65, -1];
  const fallback = production.slice(direct.length);
  if (fallback.length !== productionOnlyFallback.length
      || fallback.some((value, index) => value !== productionOnlyFallback[index])) {
    throw new Error(`Unknown-lookahead production fallback differs: ${fallback.join(',')}`);
  }
  console.log(`Direct Turbo Pascal/shared LibZoo CopyStatDataToTextWindow matched ${expectedRows.length}/${expectedRows.length} cases and ${direct.length}/${direct.length} serialized state fields.`);
  console.log('Production-only unknown-lookahead policy passed: no host out-of-bounds read is used.');
})();
