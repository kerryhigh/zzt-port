const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-restart-label.js OOPRSTR.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
const expected = [
  [1, 0, 0, 0, 0, 14],
  [2, 0, 0, 17, 1, 14],
];
if (rows.length !== expected.length || rows.some((row) => row.length !== 6)) {
  throw new Error(`Expected two six-field targeted RESTART-label rows; found ${rows.length}`);
}
for (let row = 0; row < expected.length; row++) {
  for (let field = 0; field < 6; field++) {
    if (rows[row][field] !== expected[row][field]) {
      throw new Error(`Turbo Pascal RESTART-label case ${row + 1}, field ${field + 1} differs: ${rows[row].join(' ')}`);
    }
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const result = exports.run_oop_restart_label_capture_checks();
  if (result !== 0) throw new Error(`Production RESTART-label capture returned ${result}`);
  const pointer = exports.oop_restart_label_output_ptr();
  const production = new Int16Array(exports.memory.buffer, pointer, 12);
  for (let row = 0; row < expected.length; row++) {
    for (let field = 0; field < 6; field++) {
      const actual = production[row * 6 + field];
      if (actual !== rows[row][field]) {
        throw new Error(`RESTART-label case ${row + 1}, field ${field + 1} differs: production ${actual}, Turbo Pascal ${rows[row][field]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production targeted OopFindLabel RESTART: 2/2 cases and 12/12 fields match, including unlocked restart and locked-target retention.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
