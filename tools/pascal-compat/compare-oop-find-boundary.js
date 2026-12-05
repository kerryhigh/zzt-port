const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-find-boundary.js OOPFND.OUT oop_label.wasm');
}

const expected = [
  [1, 0, 0], // Uppercase identifier continuation rejects the prefix.
  [2, 0, 0], // UpCase makes lowercase continuation equivalent.
  [3, 0, 0], // Underscore is also an identifier continuation.
  [4, 1, 5], // CR terminates the exact label; DataPos points at that CR.
];
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== expected.length) {
  throw new Error(`Expected ${expected.length} direct Pascal label-boundary rows, found ${lines.length}`);
}
const oracle = lines.map((line, row) => {
  const fields = line.trim().split(/\s+/).map(Number);
  if (fields.length !== 3 || fields.some(value => !Number.isInteger(value))) {
    throw new Error(`Malformed Pascal label-boundary row ${row + 1}: ${line}`);
  }
  if (fields.some((value, column) => value !== expected[row][column])) {
    throw new Error(`Direct Pascal label-boundary row ${row + 1} differs from its expected route: ${fields.join(' ')}`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_oop_find_boundary_checks();
  if (result !== 0) throw new Error(`Production OOP label-boundary check returned ${result}`);
  const pointer = instance.exports.oop_find_boundary_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, expected.length * 3);
  let fieldIndex = 0;
  for (let row = 0; row < oracle.length; row++) {
    for (let column = 0; column < oracle[row].length; column++, fieldIndex++) {
      if (production[fieldIndex] !== oracle[row][column]) {
        throw new Error(`Label-boundary case ${row + 1} field ${column + 1} differs: production ${production[fieldIndex]}, Pascal ${oracle[row][column]}`);
      }
    }
  }
  console.log(`Turbo Pascal versus production OopSend label-boundary check: 4 cases and 12/12 return/cursor fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
