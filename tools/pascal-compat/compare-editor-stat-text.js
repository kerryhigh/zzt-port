const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-text.js EDTEXT.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal stat-text row, found ${lines.length}`);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const expectedPascal = [4, 88, 13, 89, 13];
if (pascal.length !== expectedPascal.length || pascal.some((value, index) => value !== expectedPascal[index])) {
  throw new Error(`Pascal Scroll text serialization/input-tape result differs from expected values: ${pascal.join(',')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_update_stat_text_checks();
  if (result !== 0) throw new Error(`Production shared stat-text update self-check returned ${result}`);
  const pointer = exports.editor_update_stat_text_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 6));
const expectedProduction = [0, ...expectedPascal];
  if (production.some((value, index) => value !== expectedProduction[index])) {
    throw new Error(`Pascal/production Scroll text bytes differ: Pascal ${pascal.join(',')}, production ${production.join(',')}`);
  }
  const editResult = exports.run_text_window_edit_checks();
  if (editResult !== 0) throw new Error(`Production shared TextWindowEdit check returned ${editResult}`);
  const editPointer = exports.text_window_edit_output_ptr();
  const edit = Array.from(new Int16Array(exports.memory.buffer, editPointer, 9));
  const expectedEdit = [0, ...expectedPascal, 0, 2, 2];
  if (edit.some((value, index) => value !== expectedEdit[index])) {
    throw new Error(`Pascal/production Scroll TextWindowEdit result differs: Pascal ${pascal.join(',')}, production ${edit.join(',')}`);
  }
  console.log('Direct Turbo Pascal EditorLoop versus shared LibZoo Scroll text update: 5/5 length/byte fields match.');
  console.log('Direct Turbo Pascal EditorLoop versus shared TextWindowEdit line content: 5/5 length/byte fields match; production record allocation/release regression: 2/2 each.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
