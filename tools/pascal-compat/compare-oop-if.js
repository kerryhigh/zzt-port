const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-if.js OOPIF.OUT oop_label.wasm');
}

const CASES = 55;
const FIELDS_PER_CASE = 27;
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== CASES) {
  throw new Error(`Turbo Pascal OOP IF probe should contain ${CASES} rows; got ${rows.length}`);
}

const pascalState = new Int32Array(CASES * FIELDS_PER_CASE);
for (let caseIndex = 0; caseIndex < CASES; caseIndex++) {
  const fields = rows[caseIndex].trim().split(/\s+/).map(Number);
  if (fields.length !== FIELDS_PER_CASE + 1 || fields[0] !== caseIndex + 1 ||
      fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal OOP IF state row ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  pascalState.set(fields.slice(1), caseIndex * FIELDS_PER_CASE);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_if_condition_checks();
  if (status !== 0) throw new Error(`Production OOP IF harness returned ${status}`);

  const pointer = instance.exports.oop_if_output_ptr();
  const productionState = new Int32Array(
    instance.exports.memory.buffer,
    pointer,
    CASES * FIELDS_PER_CASE
  );
  for (let index = 0; index < pascalState.length; index++) {
    if (productionState[index] !== pascalState[index]) {
      const caseIndex = Math.floor(index / FIELDS_PER_CASE);
      const fieldIndex = index % FIELDS_PER_CASE;
      throw new Error(`OOP IF case ${caseIndex + 1} field ${fieldIndex} differs: ` +
        `production ${productionState[index]}, Turbo Pascal ${pascalState[index]}`);
    }
  }

  console.log(`Turbo Pascal versus production OOP #IF: all ${CASES} cases and ` +
    `${pascalState.length}/${pascalState.length} state fields match, including the aliased ` +
    `DataPos cursor, resulting stat, counters, and selected tile state.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
