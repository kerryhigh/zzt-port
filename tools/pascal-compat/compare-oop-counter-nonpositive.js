const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-counter-nonpositive.js OOPGIVZERO.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 2) throw new Error(`Turbo Pascal nonpositive counter probe should contain 2 cases; got ${rows.length}`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_counter_nonpositive_capture_checks();
  if (status !== 0) throw new Error(`Production nonpositive counter harness returned ${status}`);
  const pointer = instance.exports.oop_nonpositive_counter_output_ptr();
  const view = new DataView(instance.exports.memory.buffer);
  const labels = ['case id', 'health', 'ammo', 'gems', 'torches', 'score', 'time', 'cycle', 'DataPos', 'DataLen'];
  for (let row = 0; row < rows.length; row++) {
    const fields = rows[row].trim().split(/\s+/).map(Number);
    if (fields.length !== labels.length || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal zero-value counter case ${row + 1}: ${rows[row]}`);
    }
    if (fields[0] !== row + 25) throw new Error(`Turbo Pascal zero-value counter cases out of order at ${row + 25}`);
    const expectedCounters = [91, 92, 93, 94, 95, 96];
    for (let column = 1; column <= 6; column++) {
      if (fields[column] !== expectedCounters[column - 1]) {
        throw new Error(`Pascal #GIVE/#TAKE zero-value route changed ${labels[column]}: ${fields[column]}`);
      }
    }
    if (fields[7] !== 0) throw new Error(`Pascal zero-value route changed Cycle despite taking the nonpositive branch: ${fields[7]}`);
    if (fields[8] !== -1) throw new Error(`Pascal zero-value route produced unexpected aliased DataPos: ${fields[8]}`);
    for (let column = 0; column < labels.length; column++) {
      const actual = view.getInt16(pointer + (row * labels.length + column) * 2, true);
      if (actual !== fields[column]) {
        throw new Error(`zero-value case ${row + 25} ${labels[column]} differs: production ${actual}, Turbo Pascal ${fields[column]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production OOP #GIVE/#TAKE OopValue=0 false route: 2/2 commands and 20/20 state fields matched.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
