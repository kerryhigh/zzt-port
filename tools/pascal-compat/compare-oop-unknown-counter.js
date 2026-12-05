const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-unknown-counter.js OOPGIVU.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 2) throw new Error(`Turbo Pascal unknown-counter probe should contain 2 cases; got ${rows.length}`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_unknown_counter_capture_checks();
  if (status !== 0) throw new Error(`Production unknown-counter harness returned ${status}`);
  const pointer = instance.exports.oop_unknown_counter_output_ptr();
  const view = new DataView(instance.exports.memory.buffer);
  const labels = ['case id', 'health', 'ammo', 'gems', 'torches', 'score', 'time', 'cycle', 'DataPos', 'DataLen'];
  for (let row = 0; row < rows.length; row++) {
    const fields = rows[row].trim().split(/\s+/).map(Number);
    if (fields.length !== labels.length || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal unknown-counter case ${row + 1}: ${rows[row]}`);
    }
    if (fields[0] !== row + 1) throw new Error(`Turbo Pascal unknown-counter cases out of order at ${row + 1}`);
    for (let column = 0; column < labels.length; column++) {
      const actual = view.getInt16(pointer + (row * labels.length + column) * 2, true);
      if (actual !== fields[column]) {
        throw new Error(`unknown-counter case ${row + 1} ${labels[column]} differs: production ${actual}, Turbo Pascal ${fields[column]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production OOP #GIVE/#TAKE unknown-counter nil route: 2/2 commands and 20/20 counter, cycle, and cursor fields matched.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
