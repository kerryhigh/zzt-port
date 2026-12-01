const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-directions.js OOPDIR.OUT oop_label.wasm');
}

const caseCount = 28;
const fieldsPerCase = 15;
const fieldNames = [
  'case', 'position', 'DataPos', 'StepX', 'StepY', 'Cycle', 'P2',
  'objectX', 'objectY', 'RandSeed.low', 'RandSeed.high', 'EnergizerTicks',
  'playerX', 'playerY', 'DataLen'
];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal direction matrix should contain ${caseCount} cases; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const status = exports.run_oop_direction_alias_checks();
  if (status !== 0) throw new Error(`Production OOP direction matrix returned ${status}`);
  const pointer = exports.oop_direction_output_ptr();
  const view = new DataView(exports.memory.buffer);
  let fieldsCompared = 0;

  for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
    const expected = rows[caseIndex].trim().split(/\s+/).map(Number);
    if (expected.length !== fieldsPerCase || expected.some(value => !Number.isInteger(value))) {
      throw new Error(`Malformed Pascal direction case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    if (expected[0] !== caseIndex + 1) {
      throw new Error(`Pascal direction case order mismatch at ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    const actual = [];
    for (let field = 0; field < fieldsPerCase; field++) {
      actual.push(view.getInt16(pointer + (caseIndex * fieldsPerCase + field) * 2, true));
    }
    for (let field = 0; field < fieldsPerCase; field++) {
      if (actual[field] !== expected[field]) {
        throw new Error(`OOP direction case ${caseIndex + 1} ${fieldNames[field]} differs: production ${actual[field]}, Pascal ${expected[field]}; production row ${actual.join(' ')}, Pascal row ${expected.join(' ')}`);
      }
      fieldsCompared++;
    }
  }
  console.log(`Turbo Pascal versus production OOP direction aliases: ${caseCount}/${caseCount} cases, ${fieldsCompared}/${caseCount * fieldsPerCase} state fields matched across cardinal/idle aliases, FLOW/SEEK, seeded random directions, and nested CW/CCW/RNDP/OPP.`);
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
