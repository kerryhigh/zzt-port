const fs = require('node:fs');

const [pascalOutput, oracleOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !oracleOutput || !wasmPath) {
  throw new Error('Usage: compare-editor-clear-board.js EDCLR.OUT oracle-outputs/EDCLR.OUT editor_flood_fill.wasm');
}

(async () => {
  const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 1) throw new Error('EDCLR.OUT has ' + rows.length + ' rows; expected one.');
  const pinned = fs.readFileSync(oracleOutput, 'ascii').trim();
  if (rows[0].trim() !== pinned) {
    throw new Error('Direct Pascal EDCLR.OUT differs from its pinned oracle: expected '
      + JSON.stringify(pinned) + ', received ' + JSON.stringify(rows[0].trim()));
  }
  const pascal = rows[0].trim().split(/\s+/).map(Number);
  if (pascal.length !== 40 || pascal.some((value) => !Number.isInteger(value))) {
    throw new Error('EDCLR.OUT contains ' + pascal.length + ' numeric fields; expected 40.');
  }
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const result = exports.run_editor_clear_board_differential();
  if (result !== 0) throw new Error('Shared zoo_editor_clear_board capture failed: ' + result);
  const pointer = exports.editor_clear_board_output_ptr();
  const production = Array.from(new Int32Array(exports.memory.buffer, pointer, 40));
  const names = [
    'world current board', 'world board count', 'world score', 'stat count', 'current stat tick',
    'player x', 'player y', 'player cycle', 'player tile element', 'player tile color',
    'old stat 1 tile element', 'old stat 1 tile color',
    'old stat 2 tile element', 'old stat 2 tile color',
    'old stat 3 tile element', 'old stat 3 tile color',
    'border tile element', 'border tile color', 'max shots', 'dark flag',
    'reenter flag', 'time limit', 'north board', 'south board', 'west board', 'east board',
    'board name length', 'board message length',
    'stale stat 1 cycle', 'stale stat 1 p1', 'stale stat 1 p2', 'stale stat 1 p3',
    'stale stat 2 cycle', 'stale stat 2 p1', 'stale stat 2 p2', 'stale stat 2 p3',
    'stale stat 3 cycle', 'stale stat 3 p1', 'stale stat 3 p2', 'stale stat 3 p3'
  ];
  for (let index = 0; index < pascal.length; index++) {
    if (pascal[index] !== production[index]) {
      throw new Error('EditorClearBoard ' + names[index] + ' differs: Pascal '
        + pascal[index] + ', production ' + production[index]);
    }
  }
  console.log('Direct Turbo Pascal versus shared production EditorClearBoard matched all '
    + pascal.length + ' captured fields.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
