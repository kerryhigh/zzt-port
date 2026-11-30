const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-conveyor-tick.js CONVPRB.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .filter((row) => row.startsWith('conveyor-tick '));
const caseNames = ['cw-boulder', 'ccw-boulder', 'cw-bomb-stat', 'cw-adjacent-solid', 'cw-terminal-solid', 'cw-solid-ring', 'cw-adjacent-boulders'];
const caseCount = caseNames.length;
const statCount = 3;
const fieldsPerStat = 14;
const writeCapacity = 16;
const fieldsPerWrite = 5;
const fixedFieldsPerCase = 3 + statCount * fieldsPerStat + 2 + 16 + 2;
const fieldsPerCase = fixedFieldsPerCase + writeCapacity * fieldsPerWrite;
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal Conveyor tick output should contain ${caseCount} cases; got ${rows.length}`);
}

const pascalValues = [];
let totalWriteEvents = 0;
for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
  const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
  const values = fields.map(Number);
  if (label !== 'conveyor-tick' || values.length !== fieldsPerCase
    || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Conveyor tick case ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  if (values[0] !== caseIndex + 1) {
    throw new Error(`Turbo Pascal Conveyor tick cases are out of order: ${rows[caseIndex]}`);
  }
  const expectedDirection = caseIndex === 1 ? -1 : 1;
  if (values[1] !== expectedDirection) {
    throw new Error(`Turbo Pascal Conveyor tick ${caseNames[caseIndex]} has direction ${values[1]}, expected ${expectedDirection}`);
  }
  const overflow = values[fixedFieldsPerCase - 2];
  const writeCount = values[fixedFieldsPerCase - 1];
  if (overflow !== 0 || !Number.isInteger(writeCount) || writeCount < 0 || writeCount > writeCapacity) {
    throw new Error(`Invalid ordered-write capture for Conveyor ${caseNames[caseIndex]}: overflow=${overflow}, count=${writeCount}`);
  }
  totalWriteEvents += writeCount;
  for (let writeIndex = 0; writeIndex < writeCount; writeIndex++) {
    const offset = fixedFieldsPerCase + writeIndex * fieldsPerWrite;
    if (values[offset + 3] !== 1) {
      throw new Error(`Expected a one-character BoardDrawTile write for Conveyor ${caseNames[caseIndex]}, event ${writeIndex + 1}`);
    }
  }
  pascalValues.push(...values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_conveyor_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Conveyor tick capture returned ${status}`);
  const pointer = instance.exports.conveyor_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseCount * fieldsPerCase);

  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const field = i % fieldsPerCase;
      throw new Error(`Conveyor tick ${caseNames[caseIndex]} field ${field + 1}/${fieldsPerCase} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  console.log(`Turbo Pascal versus production Conveyor tick: clockwise/counterclockwise ring order, Boulder/Bomb stat movement, terminal and adjacent blockers, three stat records, all ring tiles, and ${totalWriteEvents} ordered VideoWriteText events (${totalWriteEvents * fieldsPerWrite} event fields) match across ${caseCount} cases (${caseCount * fieldsPerCase} fixed fields).`);
})();
