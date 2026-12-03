const fs = require('node:fs');

const [pascalOutput, oracleOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !oracleOutput || !wasmPath) {
  throw new Error('Usage: node compare-editor-append.js EDAPPEND.OUT oracle-outputs/EDAPPEND.OUT editor_flood_fill.wasm');
}

(async () => {
  const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 1) throw new Error(`EDAPPEND.OUT has ${rows.length} rows; expected one.`);
  const pinned = fs.readFileSync(oracleOutput, 'ascii').trim();
  if (rows[0].trim() !== pinned) {
    throw new Error(`Direct Pascal EditorAppendBoard output changed: expected ${JSON.stringify(pinned)}, received ${JSON.stringify(rows[0].trim())}`);
  }
  const pascal = rows[0].trim().split(/\s+/).map(Number);
  if (pascal.length !== 28 || pascal.some((value) => !Number.isInteger(value))) {
    throw new Error(`EDAPPEND.OUT contains ${pascal.length} numeric fields; expected 28.`);
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const result = exports.run_editor_append_board_checks();
  if (result !== 0) throw new Error(`Production EditorAppendBoard regression checks failed: ${result}`);
  const ptr = exports.editor_append_success_output_ptr();
  const production = Array.from(new Int32Array(exports.memory.buffer, ptr, 28));
  for (let index = 0; index < pascal.length; index++) {
    if (pascal[index] !== production[index]) {
      throw new Error(`EditorAppendBoard field ${index} differs: Pascal ${pascal[index]}, production ${production[index]}`);
    }
  }
  console.log(`Direct Turbo Pascal versus production EditorAppendBoard matched all ${pascal.length} state fields.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
