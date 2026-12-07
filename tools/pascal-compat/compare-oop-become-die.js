const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-become-die.js OOPBD.OUT oop_label.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 3) throw new Error(`Expected 3 Pascal #BECOME/#DIE rows, found ${lines.length}`);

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

  const dynamicExpected = lines[2].trim().split(/\s+/).map(Number);
  if (dynamicExpected.length !== 22 || dynamicExpected[0] !== 3
      || dynamicExpected.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Pascal dynamic #BECOME row: ${lines[2]}`);
  }
  if (typeof instance.exports.run_oop_dynamic_become_checks !== 'function'
      || typeof instance.exports.oop_dynamic_become_output_ptr !== 'function') {
    throw new Error('Production OOP harness lacks the dynamic #BECOME stat-allocation probe.');
  }
  const dynamicResult = instance.exports.run_oop_dynamic_become_checks();
  if (dynamicResult !== 0) throw new Error(`Production dynamic #BECOME check returned ${dynamicResult}`);
  const dynamicPointer = instance.exports.oop_dynamic_become_output_ptr();
  const dynamicActual = new Int32Array(instance.exports.memory.buffer, dynamicPointer, dynamicExpected.length);
  for (let field = 0; field < dynamicExpected.length; field++) {
    if (dynamicActual[field] !== dynamicExpected[field]) {
      throw new Error(`Dynamic #BECOME field ${field + 1} differs: production ${dynamicActual[field]}, Pascal ${dynamicExpected[field]}`);
    }
    fields++;
  }

  console.log(`Turbo Pascal versus production OOP #BECOME/#DIE: 3/3 command routes and ${fields}/36 tile/stat/cursor fields matched, including dynamic Tiger stat allocation.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
