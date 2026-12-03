const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-direction.js EDDIR.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal direction-settings row, found ${lines.length}`);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const fieldNames = [
  'stat P1', 'stat P2', 'stat P3', 'stat step X', 'stat step Y',
  'Duplicator default P1', 'Duplicator default P2', 'Duplicator default P3',
  'Duplicator default step X', 'Duplicator default step Y',
];
if (pascal.length !== fieldNames.length || pascal.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed Pascal stat-direction row: ${lines[0]}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_update_stat_direction_checks();
  if (result !== 0) throw new Error(`Production shared stat-direction API self-check returned ${result}`);
  const pointer = exports.editor_update_stat_direction_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 11));
  if (production[0] !== 0) throw new Error(`Production stat-direction API returned ${production[0]}`);
  for (let i = 0; i < fieldNames.length; i++) {
    const actual = production[i + 1];
    if (actual !== pascal[i]) {
      throw new Error(`EditorEditStatSettings ${fieldNames[i]} differs: Pascal ${pascal[i]}, production ${actual}`);
    }
  }
  console.log(`Direct Turbo Pascal EditorLoop versus shared LibZoo stat-direction API: ${fieldNames.length}/${fieldNames.length} fields match for Duplicator P2 and direction.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
