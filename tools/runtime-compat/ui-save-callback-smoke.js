const fs = require('fs');

const wasmPath = process.argv[2];
const pascalOraclePath = process.argv[3];
if (!wasmPath || !pascalOraclePath) throw new Error('Usage: ui-save-callback-smoke.js <wasm> <pinned-pascal-output>');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const env = {};
  for (const imported of WebAssembly.Module.imports(module)) {
    if (imported.kind !== 'function') throw new Error(`Unexpected UI harness import: ${imported.name}`);
    env[imported.name] = () => { throw new Error(`Unexpected UI save harness call: ${imported.name}`); };
  }
  const instance = await WebAssembly.instantiate(module, { env });
  const result = instance.exports.run_ui_save_callback_checks();
  const pointer = instance.exports.ui_save_callback_output_ptr() >>> 0;
  const actual = Array.from(new Int32Array(instance.exports.memory.buffer, pointer, 18));
  if (result !== 0) {
    throw new Error(`Shared save callback case ${result} failed; captured rows: ${JSON.stringify(actual)}`);
  }

  const oracleRows = fs.readFileSync(pascalOraclePath, 'ascii').trim().split(/\r?\n/);
  const expectedOracle = [
    'ACCEPT SAVED ORIGINAL 1 1 1',
    'EMPTY EMPTY ORIGINAL 1 1 0',
    'ESCAPE CANCEL ORIGINAL 1 1 0',
  ];
  if (JSON.stringify(oracleRows) !== JSON.stringify(expectedOracle)) {
    throw new Error(`Pinned compiled-Pascal save-route rows changed: ${JSON.stringify(oracleRows)}`);
  }

  const productionRows = [
    [1, 1, 1, 1, 1, 1],
    [0, 0, 0, 0, 0, 1],
    [0, 0, 0, 0, 0, 1],
  ];
  for (let row = 0; row < productionRows.length; row++) {
    const actualRow = actual.slice(row * 6, row * 6 + 6);
    if (JSON.stringify(actualRow) !== JSON.stringify(productionRows[row])) {
      throw new Error(`Pascal/production save-route differential failed at ${oracleRows[row]}: ${JSON.stringify(actualRow)}`);
    }
  }
  console.log('Pascal/production save prompt differential: SAVED + Enter writes; empty + Enter and Escape perform no file operation');
})().catch(error => { console.error(error); process.exitCode = 1; });
