const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-text-window-edit-limits.js EDTLMAX.OUT text_window_edit_limits.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
const expectedRows = [
  [1023, 1024, 0, 0, 1, 65, 1, 65],
  [1024, 1024, 1, 65, 1, 65, 1, 65]
];
if (rows.length !== expectedRows.length || rows.some((row, i) =>
  row.length !== expectedRows[i].length || row.some((value, j) => value !== expectedRows[i][j]))) {
  throw new Error(`Compiled Pascal TextWindowEdit limit output differs from source-derived rows: ${JSON.stringify(rows)}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_text_window_edit_limit_checks();
  if (result !== 0) throw new Error(`Shared text-window editor limit check returned ${result}`);
  const pointer = exports.text_window_edit_limit_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 14));
  const expected = expectedRows.flatMap((row) => row.slice(1));
  if (production.some((value, index) => value !== expected[index])) {
    throw new Error(`Compiled Pascal/shared TextWindowEdit limit mismatch: Pascal ${expected.join(',')}, production ${production.join(',')}`);
  }
  console.log('Direct compiled-Pascal versus shared TextWindowEdit limit comparison: 14/14 line-count/content fields match.');
  console.log('Cases: Enter splits the first line at 1,023 existing lines; Enter is ignored at the 1,024-line cap.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
