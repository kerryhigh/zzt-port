const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-settings.js EDPARM.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal stat-settings row, found ${lines.length}`);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const fieldNames = [
  'stat P1', 'stat P2', 'stat P3', 'stat step X', 'stat step Y',
  'Tiger default P1', 'Tiger default P2', 'Tiger default P3',
  'Tiger default step X', 'Tiger default step Y',
];
if (pascal.length !== fieldNames.length || pascal.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed Pascal stat-settings row: ${lines[0]}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_update_stat_checks();
  if (result !== 0) throw new Error(`Production shared stat-update API self-check returned ${result}`);
  const pointer = exports.editor_update_stat_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 11));
  if (production[0] !== 0) throw new Error(`Production stat-update API returned ${production[0]}`);
  for (let i = 0; i < fieldNames.length; i++) {
    const actual = production[i + 1];
    if (actual !== pascal[i]) {
      throw new Error(`EditorEditStat ${fieldNames[i]} differs: Pascal ${pascal[i]}, production ${actual}`);
    }
  }
  console.log(`Direct Turbo Pascal EditorLoop versus shared LibZoo stat-update API: ${fieldNames.length}/${fieldNames.length} fields match for Tiger P1/P2 and defaults.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
