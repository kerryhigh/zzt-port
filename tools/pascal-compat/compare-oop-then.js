const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-then.js OOPTHEN.OUT oop_label.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 2) throw new Error(`Expected 2 Pascal #THEN rows, found ${lines.length}`);
const fieldsPerCase = 27;

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_oop_then_separator_checks();
  if (result !== 0) throw new Error(`Production #THEN separator check returned ${result}`);
  const pointer = instance.exports.oop_then_output_ptr();
  const production = new Int32Array(instance.exports.memory.buffer, pointer, 2 * fieldsPerCase);
  let fields = 0;

  for (let row = 0; row < 2; row++) {
    const expected = lines[row].trim().split(/\s+/).map(Number);
    if (expected.length !== fieldsPerCase + 2 || expected[0] !== row + 1 ||
        expected[1] !== (row === 0 ? 1 : 0) ||
        expected.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Pascal #THEN row ${row + 1}: ${lines[row]}`);
    }
    for (let field = 0; field < fieldsPerCase; field++) {
      const actual = production[row * fieldsPerCase + field];
      const pascal = expected[field + 2];
      if (actual !== pascal) {
        throw new Error(`#THEN case ${row + 1}, state field ${field + 1} differs: production ${actual}, Pascal ${pascal}`);
      }
      fields++;
    }
  }

  console.log(`Turbo Pascal versus production #IF THEN separator: 2/2 true/false cases and ${fields}/${2 * fieldsPerCase} state fields matched, including aliased DataPos.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
