const fs = require('node:fs');

const [pascalPath, wasmPath, mode = 'baseline'] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-text.js EDTEXT.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal stat-text row, found ${lines.length}`);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const branchRoute = mode === 'branches';
const expectedPascal = branchRoute ? [2, 79, 13] : [4, 88, 13, 89, 13];
const expectedStatText = [4, 88, 13, 89, 13];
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
  const expectedProduction = [0, ...expectedStatText];
  if (production.some((value, index) => value !== expectedProduction[index])) {
    throw new Error(`Pascal/production Scroll text bytes differ: Pascal ${pascal.join(',')}, production ${production.join(',')}`);
  }
  const editResult = branchRoute
    ? exports.run_text_window_edit_branch_checks()
    : exports.run_text_window_edit_checks();
  if (editResult !== 0) throw new Error(`Production shared TextWindowEdit check returned ${editResult}`);
  const editPointer = branchRoute
    ? exports.text_window_edit_branch_output_ptr()
    : exports.text_window_edit_output_ptr();
  const edit = Array.from(new Int16Array(exports.memory.buffer, editPointer, 9));
  const expectedEdit = [0, ...expectedPascal];
  const allocationCount = branchRoute ? 3 : 2;
  if (edit.slice(0, expectedEdit.length).some((value, index) => value !== expectedEdit[index])
      || edit[6] !== 0 || edit[7] !== allocationCount || edit[8] !== allocationCount) {
    throw new Error(`Pascal/production Scroll TextWindowEdit result differs: Pascal ${pascal.join(',')}, production ${edit.join(',')}`);
  }
  console.log('Direct Turbo Pascal EditorLoop versus shared LibZoo Scroll text update: 5/5 length/byte fields match.');
  console.log(`Direct Turbo Pascal EditorLoop versus shared TextWindowEdit ${branchRoute ? 'branch tape' : 'baseline tape'}: ${expectedPascal.length}/${expectedPascal.length} final length/byte fields match; production line-record allocation/release regression: ${allocationCount}/${allocationCount} each.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
