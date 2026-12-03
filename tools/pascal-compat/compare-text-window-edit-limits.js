const fs = require('node:fs');

const [pascalPath, wasmPath, charLimitPath] = process.argv.slice(2);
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
  if (charLimitPath) {
    const charLines = fs.readFileSync(charLimitPath, 'ascii').trim().split(/\r?\n/);
    if (charLines.length !== 3) throw new Error(`Expected three direct Pascal character-limit rows, found ${charLines.length}`);
    const direct = charLines.flatMap((line, row) => {
      const fields = line.trim().split(/\s+/).map(Number);
      if (fields.length !== 45 || fields.some((value) => !Number.isInteger(value))) {
        throw new Error(`Direct Pascal character-limit case ${row + 1} has ${fields.length} fields; expected 45`);
      }
      return fields;
    });
    const characterResult = exports.run_text_window_edit_char_limit_checks();
    if (characterResult !== 0) throw new Error(`Shared text-window character-limit check returned ${characterResult}`);
    const characterPointer = exports.text_window_edit_char_limit_output_ptr();
    const productionCharacters = Array.from(new Int16Array(exports.memory.buffer, characterPointer, 135));
    const mismatch = direct.findIndex((value, index) => value !== productionCharacters[index]);
    if (mismatch >= 0) {
      const scenario = Math.floor(mismatch / 45) + 1;
      const field = mismatch % 45;
      const name = field < 3 ? ['case id', 'line count', 'line length'][field] : `byte ${field - 2}`;
      throw new Error(`Direct Pascal/shared TextWindowEdit first divergence at character-limit scenario ${scenario}, ${name}: Pascal ${direct[mismatch]}, production ${productionCharacters[mismatch]}`);
    }
    console.log('Direct Turbo Pascal/shared LibZoo TextWindowEdit: 135/135 fields match for insert below limit, refused insert at limit, and overwrite at limit.');
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
