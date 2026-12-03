const fs = require('node:fs');
const path = require('node:path');

const oraclePath = path.resolve(process.argv[2]);
const wasmPath = path.resolve(process.argv[3]);
if (!process.argv[2] || !process.argv[3]) {
  throw new Error('Usage: compare-editor-board-name.js <EDGNAME.OUT> <editor_flood_fill.wasm>');
}

const expected = fs.readFileSync(oraclePath, 'ascii').trim().split(/\s+/).map(Number);
const expectedFixture = [
  4, 78, 111, 110, 101,
  6, 65, 67, 84, 73, 86, 69,
  5, 66, 79, 65, 82, 68,
  7, 83, 69, 86, 69, 78, 33, 33,
];
if (expected.length !== expectedFixture.length || expected.some((value, index) =>
  !Number.isInteger(value) || value !== expectedFixture[index])) {
  throw new Error(`Direct Pascal board-name capture does not match its deterministic fixture: ${expected.join(' ')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const e = instance.exports;
  const result = e.run_editor_get_board_name_checks();
  if (result !== 0) throw new Error(`Shared editor board-name checks returned ${result}.`);
  const actual = Array.from(new Uint8Array(e.memory.buffer, e.editor_board_name_output_ptr(), expected.length));
  const difference = actual.findIndex((value, index) => value !== expected[index]);
  if (difference >= 0) {
    throw new Error(`Direct Pascal/shared LibZoo EditorGetBoardName differs at field ${difference}: Pascal=${expected[difference]}, LibZoo=${actual[difference]}.`);
  }
  console.log(`Direct Pascal EditorGetBoardName matches shared LibZoo for title sentinel, active board, and two inactive board names: ${actual.length}/${actual.length} deterministic fields. Raw inactive 51-byte record copies are separately asserted in production checks; Pascal short-string tail bytes are excluded as nondeterministic.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
