const fs = require('node:fs');

const [pascalOutput, oracleOutput, wasmPath, maxOutputPath, maxOraclePath] = process.argv.slice(2);
if (!pascalOutput || !oracleOutput || !wasmPath || !maxOutputPath || !maxOraclePath) {
  throw new Error('Usage: node compare-editor-append.js EDAPPEND.OUT oracle-outputs/EDAPPEND.OUT editor_flood_fill.wasm EDAPPMX.OUT oracle-outputs/EDAPPMX.OUT');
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

  const maxRows = fs.readFileSync(maxOutputPath, 'ascii').trim().split(/\r?\n/);
  const maxPinned = fs.readFileSync(maxOraclePath, 'ascii').trim();
  if (maxRows.join('\n') !== maxPinned.replace(/\r\n/g, '\n')) {
    throw new Error(`Direct Pascal maximum-board append capture differs from its pinned oracle: ${JSON.stringify(maxRows)}`);
  }
  if (maxRows.length !== 2) throw new Error(`EDAPPMX.OUT has ${maxRows.length} rows; expected before/after snapshots.`);
  const maxPascal = maxRows.map((line) => line.trim().split(/\s+/).map(Number));
  if (maxPascal.some((row) => row.length !== 29 || row.some((value) => !Number.isInteger(value)))) {
    throw new Error(`EDAPPMX.OUT snapshot width mismatch: ${maxPascal.map((row) => row.length).join(',')}`);
  }
  const maxExpected = maxPascal.flat();
  const maxPointer = exports.editor_append_max_output_ptr();
  const maxProduction = Array.from(new Int32Array(exports.memory.buffer, maxPointer, 58));
  const maxMismatch = maxExpected.findIndex((value, index) => value !== maxProduction[index]);
  if (maxMismatch !== -1) {
    const row = Math.floor(maxMismatch / 29);
    const column = maxMismatch % 29;
    throw new Error(`Maximum-board append snapshot differs at row ${row}, field ${column}: Pascal=${maxExpected[maxMismatch]}, production=${maxProduction[maxMismatch]}`);
  }
  if (maxExpected.slice(1, 29).some((value, index) => value !== maxExpected[index + 30])) {
    throw new Error('Pascal EditorAppendBoard changed a captured field at MAX_BOARD; expected a no-op.');
  }
  console.log(`Direct Turbo Pascal versus production EditorAppendBoard matched ${pascal.length}/${pascal.length} append fields and 58/58 maximum-board snapshot fields.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
