const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-board.js EDBOARD.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error('Expected one Pascal Passage board-selection row, found ' + lines.length);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const fieldNames = [
  'stat P1', 'stat P2', 'stat P3', 'stat step X', 'stat step Y',
  'Passage default P1', 'Passage default P2', 'Passage default P3',
  'Passage default step X', 'Passage default step Y',
];
if (pascal.length !== fieldNames.length + 2 || pascal.some((value) => !Number.isInteger(value))) {
  throw new Error('Malformed Pascal Passage board-selection row: ' + lines[0]);
}
if (pascal[10] !== 2 || pascal[11] !== 1) {
  throw new Error('Passage selector changed board count/current board unexpectedly: count=' + pascal[10] + ', current=' + pascal[11]);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_update_stat_board_checks();
  if (result !== 0) throw new Error('Production shared Passage stat-update check returned ' + result);
  const pointer = exports.editor_update_stat_board_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 11));
  if (production[0] !== 0) throw new Error('Production Passage stat-update API returned ' + production[0]);
  for (let i = 0; i < fieldNames.length; i++) {
    const actual = production[i + 1];
    if (actual !== pascal[i]) {
      throw new Error('EditorEditStatSettings ' + fieldNames[i] + ' differs: Pascal ' + pascal[i] + ', production ' + actual);
    }
  }
  console.log('Direct Turbo Pascal EditorLoop versus shared LibZoo Passage stat-update API: ' + fieldNames.length + '/' + fieldNames.length + ' fields match; board count/current board remain 2/1.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
