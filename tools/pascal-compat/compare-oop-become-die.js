const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-become-die.js OOPBD.OUT oop_label.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 2) throw new Error(`Expected 2 Pascal #BECOME/#DIE rows, found ${lines.length}`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_oop_become_die_checks();
  if (result !== 0) throw new Error(`Production #BECOME/#DIE check returned ${result}`);
  const pointer = instance.exports.oop_become_die_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, 14);
  let fields = 0;

  for (let row = 0; row < 2; row++) {
    const expected = lines[row].trim().split(/\s+/).map(Number);
    if (expected.length !== 7 || expected[0] !== row + 1) {
      throw new Error(`Malformed Pascal #BECOME/#DIE row ${row + 1}: ${lines[row]}`);
    }
    for (let field = 0; field < 7; field++) {
      const actual = production[row * 7 + field];
      if (actual !== expected[field]) {
        throw new Error(`#${row === 0 ? 'BECOME' : 'DIE'} field ${field + 1} differs: production ${actual}, Pascal ${expected[field]}`);
      }
      fields++;
    }
  }

  console.log(`Turbo Pascal versus production OOP #BECOME/#DIE: 2/2 command cases and ${fields}/14 state fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
