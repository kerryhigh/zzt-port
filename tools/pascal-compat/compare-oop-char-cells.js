const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-char-cells.js OOPCHARC.OUT oop_place_tile_cell.wasm');
}

const inputValues = [-32768, -1, 0, 1, 127, 255, 256, 32767];
const expectedWriteCounts = [0, 0, 0, 1, 1, 1, 0, 0];
const expectedWriteTotal = expectedWriteCounts.reduce((sum, count) => sum + count, 0);
const pascalRows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
if (pascalRows.length !== inputValues.length) {
  throw new Error(`Expected ${inputValues.length} Pascal #CHAR cell rows, found ${pascalRows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const result = exports.run_oop_char_cell_capture_checks();
  if (result !== 0) throw new Error(`Production #CHAR cell capture returned case ${result}`);

  const pointer = exports.oop_char_cell_output_ptr();
  const stride = 3 + (2 * 4);
  const actualRows = Array.from(
    new Int16Array(exports.memory.buffer, pointer, inputValues.length * stride),
  );
  let routeHeaderFieldsMatched = 0;
  let cellFieldsMatched = 0;
  let oneByteLengthChecks = 0;

  for (let index = 0; index < inputValues.length; index++) {
    const expected = pascalRows[index];
    const actualOffset = index * stride;
    const actualId = actualRows[actualOffset];
    const actualCount = actualRows[actualOffset + 1];
    const actualOverflow = actualRows[actualOffset + 2];
    const count = expectedWriteCounts[index];
    if (expected.length !== 3 + count * 5 || expected[0] !== index + 1) {
      throw new Error(`Unexpected Pascal #CHAR cell case ${index + 1}: ${expected.join(' ')}`);
    }
    if (expected[1] !== count || expected[2] !== 0) {
      throw new Error(`Pascal #CHAR ${inputValues[index]} emitted unexpected count/overflow: ${expected.join(' ')}`);
    }
    if (actualId !== expected[0] || actualCount !== expected[1] || actualOverflow !== expected[2]) {
      throw new Error(`Pascal/production #CHAR cell route ${index + 1} differs in id/count/overflow`);
    }
    routeHeaderFieldsMatched += 3;

    for (let event = 0; event < count; event++) {
      const pascalEvent = expected.slice(3 + event * 5, 8 + event * 5);
      const actualEventOffset = actualOffset + 3 + event * 4;
      const actualEvent = actualRows.slice(actualEventOffset, actualEventOffset + 4);
      const [x, y, color, length, character] = pascalEvent;
      if (length !== 1) {
        throw new Error(`Turbo Pascal #CHAR ${inputValues[index]} produced non-cell text length ${length}`);
      }
      oneByteLengthChecks++;
      const projectedPascalEvent = [x, y, color, character];
      if (actualEvent.some((value, field) => value !== projectedPascalEvent[field])) {
        throw new Error(
          `Pascal/production #CHAR ${inputValues[index]} cell ${event + 1} differs: `
          + `${projectedPascalEvent.join(' ')} != ${actualEvent.join(' ')}`,
        );
      }
      cellFieldsMatched += projectedPascalEvent.length;
      const expectedCharacter = inputValues[index];
      if (x !== 9 || y !== 9 || color !== 0x0F || character !== expectedCharacter) {
        throw new Error(`Unexpected Pascal #CHAR redraw for ${inputValues[index]}: ${pascalEvent.join(' ')}`);
      }
    }
  }

  console.log(
    `Turbo Pascal versus production OOP #CHAR: ${inputValues.length}/${inputValues.length} routes, `
    + `${routeHeaderFieldsMatched}/${inputValues.length * 3} route/header fields, `
    + `${cellFieldsMatched}/${expectedWriteTotal * 4} cell fields, `
    + `${oneByteLengthChecks}/${expectedWriteTotal} one-byte text lengths; all ordered writes and no-redraw boundaries match.`,
  );
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
