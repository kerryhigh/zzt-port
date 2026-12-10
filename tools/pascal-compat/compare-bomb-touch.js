const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-bomb-touch.js BOMB.OUT oop_movement.wasm');
}

const caseNames = ['bomb-start', 'bomb-push', 'bomb-blocked'];
const fieldNames = [
  'bomb fuse', 'stat count', 'bomb stat x', 'bomb stat y',
  'bomb tile element', 'bomb tile color', 'destination element', 'destination color',
  'under element', 'under color', 'message length', 'message timer x',
  'message timer y', 'message timer p2', 'sound priority', 'sound length',
  ...Array.from({ length: 10 }, (_, i) => 'sound byte ' + (i + 1)),
  'delta x', 'delta y'
];
const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const expectedRows = caseNames.map((name) => {
  const row = lines.find((line) => line.startsWith(name + ' '));
  if (!row) throw new Error('Turbo Pascal Bomb output is missing the ' + name + ' touch row');
  const values = row.trim().split(/\s+/).slice(1).map(Number);
  if (values.length !== fieldNames.length || values.some((value) => !Number.isInteger(value))) {
    throw new Error('Malformed Turbo Pascal ' + name + ' row: ' + row);
  }
  return values;
});
const cellLine = lines.find((line) => line.startsWith('bomb-start-cell '));
if (!cellLine) throw new Error('Turbo Pascal Bomb output is missing the bomb-start-cell row');
const expectedCell = cellLine.trim().split(/\s+/).slice(1).map(Number);
if (expectedCell.length !== 5 || expectedCell.some((value) => !Number.isInteger(value))) {
  throw new Error('Malformed Turbo Pascal bomb-start-cell row: ' + cellLine);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_bomb_touch_capture_checks();
  if (status !== 0) throw new Error('Production Bomb-touch capture returned ' + status);
  const pointer = instance.exports.bomb_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, caseNames.length * fieldNames.length);
  let matchingFields = 0;
  for (let row = 0; row < caseNames.length; row++) {
    for (let i = 0; i < fieldNames.length; i++) {
      const actualValue = actual[row * fieldNames.length + i];
      const expectedValue = expectedRows[row][i];
      if (actualValue !== expectedValue) {
        throw new Error('Bomb-touch ' + caseNames[row] + ' ' + fieldNames[i]
          + ' differs: production=' + actualValue + ', Turbo Pascal=' + expectedValue);
      }
      matchingFields++;
    }
  }
  const cellPointer = instance.exports.bomb_touch_cell_output_ptr();
  const actualCell = new Int16Array(instance.exports.memory.buffer, cellPointer, 5);
  const cellNames = ['matching-coordinate write count', 'video x', 'video y', 'DOS color attribute', 'CP437 character'];
  for (let i = 0; i < expectedCell.length; i++) {
    if (actualCell[i] !== expectedCell[i]) {
      throw new Error('Bomb-touch bomb-start ' + cellNames[i]
        + ' differs: production=' + actualCell[i] + ', Turbo Pascal=' + expectedCell[i]);
    }
  }
  console.log('Turbo Pascal versus production ElementBombTouch: ' + caseNames.length + '/'
    + caseNames.length + ' cases and ' + matchingFields + '/' + matchingFields
    + ' state fields match across activation, push, and blocked routes; the activation route also matches '
    + '1/1 ordered BoardDrawTile writes and 5/5 event fields.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
