const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-bind.js BINDSEL.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const expectedCaseCount = 5;
const fieldsPerCase = 111;
const scriptCaptureBytes = 96;
if (rows.length !== expectedCaseCount) {
  throw new Error(`Turbo Pascal BIND selector probe should contain ${expectedCaseCount} cases; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_bind_selector_checks();
  if (status !== 0) throw new Error(`Production OOP BIND selector harness returned ${status}`);
  const pointer = instance.exports.oop_bind_selector_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, expectedCaseCount * fieldsPerCase);

  for (let caseIndex = 0; caseIndex < expectedCaseCount; caseIndex++) {
    const fields = rows[caseIndex].trim().split(/\s+/).map(Number);
    if (fields.length !== fieldsPerCase || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal BIND selector case ${caseIndex + 1}: got ${fields.length} fields, expected ${fieldsPerCase}.`);
    }
    if (fields[0] !== caseIndex + 1) {
      throw new Error(`Turbo Pascal BIND selector output is out of order at case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    for (let field = 0; field < fieldsPerCase; field++) {
      const actual = production[caseIndex * fieldsPerCase + field];
      if (actual !== fields[field]) {
        let detail = `field ${field + 1}`;
        if (field === 5) detail = 'selected target stat ID';
        else if (field >= 6 && field <= 11) {
          const statId = Math.floor((field - 6) / 2) + 1;
          detail = `stat ${statId} ${field % 2 === 0 ? 'DataLen' : 'DataPos'}`;
        } else if (field >= 12 && field <= 14) {
          const pairs = ['1~2', '1~3', '2~3'];
          detail = `logical data alias ${pairs[field - 12]}`;
        } else if (field >= 15) {
          detail = `visible source script byte ${field - 15 + 1} of ${scriptCaptureBytes}`;
        }
        throw new Error(`OOP BIND selector case ${caseIndex + 1} ${detail} differs: production ${actual}, Turbo Pascal ${fields[field]}.`);
      }
    }
  }

  console.log('Turbo Pascal versus production OOP #BIND: all five OTHERS/ALL/named/missing-target cases match cycles, stat data lengths/positions, logical alias pairs, and 96 captured bytes visible through the executing script.');
})();
