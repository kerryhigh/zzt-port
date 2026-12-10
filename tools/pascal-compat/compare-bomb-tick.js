const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-bomb-tick.js BOMB.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .filter((row) => row.startsWith('bomb-tick '));
const caseCount = 6;
const fieldsPerCase = 23;
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal Bomb tick output should contain ${caseCount} cases; got ${rows.length}`);
}

const pascalValues = [];
for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
  const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
  const values = fields.map(Number);
  if (label !== 'bomb-tick' || values.length !== fieldsPerCase
    || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Bomb tick case ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  if (values[0] !== caseIndex + 1) {
    throw new Error(`Turbo Pascal Bomb tick cases are out of order: ${rows[caseIndex]}`);
  }
  pascalValues.push(...values);
}
const cellLine = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/)
  .find((row) => row.startsWith('bomb-tick-cell '));
if (!cellLine) throw new Error('Turbo Pascal Bomb tick output is missing the bomb-tick-cell row');
const expectedCell = cellLine.trim().split(/\s+/).slice(1).map(Number);
if (expectedCell.length !== 5 || expectedCell.some((value) => !Number.isInteger(value))) {
  throw new Error('Malformed Turbo Pascal bomb-tick-cell row: ' + cellLine);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_bomb_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Bomb tick capture returned ${status}`);
  const pointer = instance.exports.bomb_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseCount * fieldsPerCase);

  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const field = i % fieldsPerCase;
      throw new Error(`Bomb tick case ${caseIndex + 1} field ${field + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  const cellPointer = instance.exports.bomb_tick_cell_output_ptr();
  const actualCell = new Int16Array(instance.exports.memory.buffer, cellPointer, 5);
  const cellNames = ['matching-coordinate write count', 'video x', 'video y', 'DOS color attribute', 'CP437 character'];
  for (let i = 0; i < expectedCell.length; i++) {
    if (actualCell[i] !== expectedCell[i]) {
      throw new Error('Bomb tick fuse-4 ' + cellNames[i]
        + ' differs: production=' + actualCell[i] + ', Turbo Pascal=' + expectedCell[i]);
    }
  }

  console.log('Turbo Pascal versus production Bomb tick: six cases match across ' + pascalValues.length
    + '/' + pascalValues.length + ' state fields, including fuse, warning melody, detonation, and byte wrapping; '
    + 'fuse-4 redraw matches 1/1 ordered cell writes and 5/5 event fields.');
})();
