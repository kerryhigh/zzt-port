const fs = require('node:fs');

const [pascalPath, wasmPath, charLimitPath, emptyEscapePath, cp437Path] = process.argv.slice(2);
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
  if (emptyEscapePath) {
    const emptyRows = fs.readFileSync(emptyEscapePath, 'ascii').trim().split(/\r?\n/);
    if (emptyRows.length !== 1) throw new Error(`Expected one direct Pascal empty-window Escape row, found ${emptyRows.length}`);
    const direct = emptyRows[0].trim().split(/\s+/).map(Number);
    const expectedDirect = [1, 27, 1, 1, 1, 1, 0, 0];
    if (direct.length !== expectedDirect.length || direct.some((value, index) => value !== expectedDirect[index])) {
      throw new Error(`Direct Pascal TextWindowEdit empty-window Escape state differs from the source-derived transition: ${direct.join(',')}`);
    }
    const emptyResult = exports.run_text_window_edit_empty_escape_checks();
    if (emptyResult !== 0) throw new Error(`Shared empty-window Escape check returned ${emptyResult}`);
    const emptyPointer = exports.text_window_edit_empty_escape_output_ptr();
    const production = Array.from(new Int16Array(exports.memory.buffer, emptyPointer, 3));
    if (direct[7] !== production[1]) {
      throw new Error(`Direct Pascal/shared TextWindowEdit empty-window final line count differs: Pascal ${direct[7]}, production ${production[1]}`);
    }
    console.log('Direct Turbo Pascal/shared LibZoo TextWindowEdit empty-window Escape: 1/1 final line-count field matches; production begin/Escape lifecycle is [1,0,inactive].');
  }
  if (cp437Path) {
    const cp437Rows = fs.readFileSync(cp437Path, 'ascii').trim().split(/\r?\n/);
    if (cp437Rows.length !== 1) throw new Error(`Expected one direct Pascal CP437 text-edit row, found ${cp437Rows.length}`);
    const direct = cp437Rows[0].trim().split(/\s+/).map(Number);
    const expected = [1, 4, 0x80, 0xFF, 0x82, 0xFF];
    if (direct.length !== expected.length || direct.some((value, index) => value !== expected[index])) {
      throw new Error(`Direct Pascal TextWindowEdit CP437 bytes differ from the selected source route: ${direct.join(',')}`);
    }
    const cp437Result = exports.run_text_window_edit_cp437_checks();
    if (cp437Result !== 0) throw new Error(`Shared CP437 text-edit check returned ${cp437Result}`);
    const cp437Pointer = exports.text_window_edit_cp437_output_ptr();
    const production = Array.from(new Int16Array(exports.memory.buffer, cp437Pointer, 6));
    const mismatch = direct.findIndex((value, index) => value !== production[index]);
    if (mismatch >= 0) {
      throw new Error(`Direct Turbo Pascal/shared LibZoo TextWindowEdit CP437 first divergence at field ${mismatch + 1}: Pascal ${direct[mismatch]}, production ${production[mismatch]}`);
    }
    console.log('Direct Turbo Pascal/shared LibZoo TextWindowEdit CP437 route: 6/6 line-count, length, and byte values match.');
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
