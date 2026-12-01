const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-bind-self.js BINDPROB.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const cases = [
  { label: '#BIND SELF', fields: 3 },
  { label: '#BIND TARGET cross-object control', fields: 3 }
];
if (rows.length !== cases.length) {
  throw new Error(`Turbo Pascal BINDPROBE should contain ${cases.length} rows; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_bind_self_checks();
  if (status !== 0) throw new Error(`Production OOP BIND SELF harness returned ${status}`);
  const pointer = instance.exports.oop_bind_self_output_ptr();
  const production = new Uint8Array(instance.exports.memory.buffer, pointer, 6);

  let comparedFields = 0;
  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const fields = rows[caseIndex].trim().split(/\s+/).map(Number);
    if (fields.length !== cases[caseIndex].fields || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal ${cases[caseIndex].label} row ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    for (let field = 0; field < fields.length; field++) {
      const actual = production[caseIndex * 3 + field];
      if (actual !== fields[field]) {
        throw new Error(`${cases[caseIndex].label} field ${field + 1} differs: production ${actual}, Turbo Pascal ${fields[field]}`);
      }
      comparedFields++;
    }
  }

  console.log(`Turbo Pascal versus production OOP #BIND SELF and cross-object control: ${cases.length}/${cases.length} rows, ${comparedFields}/6 fields matched.`);
})();
