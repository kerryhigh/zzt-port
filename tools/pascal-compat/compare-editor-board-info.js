const fs = require('node:fs');
const path = require('node:path');

const oraclePath = path.resolve(process.argv[2]);
const wasmPath = path.resolve(process.argv[3]);
if (!process.argv[2] || !process.argv[3]) {
  throw new Error('Usage: compare-editor-board-info.js <EDBINFO.OUT> <editor_flood_fill.wasm>');
}

const expected = fs.readFileSync(oraclePath, 'ascii').trim().split(/\s+/).map(Number);
if (expected.length !== 5 || expected.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed direct-Pascal board-info capture: ${expected.join(' ')}`);
}
if (expected[2] !== 3 || expected[3] !== 0) {
  throw new Error(`Board-info input staging did not exercise the expected title and three key events: ${expected.join(' ')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const e = instance.exports;
  if (typeof e.run_editor_board_info_action_probe !== 'function'
      || typeof e.editor_board_info_action_output_ptr !== 'function') {
    throw new Error('Shared editor harness lacks the board-info action probe.');
  }
  const result = e.run_editor_board_info_action_probe();
  if (result !== 0) throw new Error(`Shared board-info action probe returned ${result}.`);
  const actual = Array.from(new Uint8Array(
    e.memory.buffer, e.editor_board_info_action_output_ptr(), 3));
  const directState = [expected[0], expected[1], expected[4]];
  if (actual.some((value, index) => value !== directState[index])) {
    throw new Error(`Direct Pascal board-info state ${directState.join(' ')} differs from shared LibZoo ${actual.join(' ')}.`);
  }
  console.log(`Direct Pascal EditorEditBoardInfo row-3 and row-8 toggles match shared LibZoo: dark/dirty/re-enter state ${actual.join(' ')} (${actual.length}/3 fields); title and three-key injection checks passed.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
