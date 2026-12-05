const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-missing-value.js OOPGIVM.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 2) throw new Error(`Expected two empty-value routes, got ${rows.length}.`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const e = instance.exports;
  const result = e.run_oop_missing_value_capture_checks();
  if (result !== 0) throw new Error(`Production OOP empty-value harness returned ${result}.`);
  const pointer = e.oop_missing_value_output_ptr();
  const view = new DataView(e.memory.buffer);
  const labels = ['case id', 'health', 'ammo', 'gems', 'torches', 'score', 'time', 'cycle', 'DataPos', 'DataLen', 'OopValue'];
  let compared = 0;
  for (let row = 0; row < rows.length; row++) {
    const fields = rows[row].trim().split(/\s+/).map(Number);
    if (fields.length !== labels.length || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Pascal empty-value case ${row + 1}: ${rows[row]}`);
    }
    if (fields[0] !== row + 1) throw new Error(`Pascal empty-value cases are out of order at ${row + 1}.`);
    for (let column = 0; column < labels.length; column++) {
      const actual = view.getInt16(pointer + (row * labels.length + column) * 2, true);
      if (actual !== fields[column]) {
        throw new Error(`case ${row + 1} ${labels[column]} differs: production ${actual}, Pascal ${fields[column]}`);
      }
      compared++;
    }
  }
  console.log(`Direct Pascal / production OOP missing-value #GIVE and #TAKE routes: 2/2 routes, ${compared}/${compared} counter, cycle, cursor, length, and parser-value fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
