const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-put-push.js OOPPUSH.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
if (rows.length !== 2 || rows.some((row, index) => row.length !== 71 || row[0] !== index + 1)) {
  throw new Error(`Expected two 71-field direct Pascal #PUT push snapshots; found ${rows.length} rows.`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const exports = instance.exports;
  const result = exports.run_oop_put_push_capture_checks();
  if (result !== 0) throw new Error(`Production #PUT push capture returned ${result}`);
  const pointer = exports.oop_put_push_output_ptr();
  const view = new DataView(exports.memory.buffer);

  for (let caseIndex = 0; caseIndex < rows.length; caseIndex++) {
    const pascal = rows[caseIndex];
    for (let field = 0; field < pascal.length; field++) {
      const actual = view.getInt16(pointer + (caseIndex * 71 + field) * 2, true);
      if (actual !== pascal[field]) {
        throw new Error(`#PUT push case ${caseIndex + 1}, field ${field + 1} differs: production ${actual}, Turbo Pascal ${pascal[field]}`);
      }
    }
  }

  const open = rows[0];
  if (open[3] !== 2 || open[7] !== 21 || open[8] !== 0x0F
      || open[9] !== 24 || open[10] !== 0x0A
      || open[41] !== 12 || open[42] !== 10) {
    throw new Error(`Open #PUT push did not move Boulder east before placing Solid: ${open.join(' ')}`);
  }
  const blocked = rows[1];
  const expectedSound = [64, 1, 16, 1, 80, 1, 48, 1];
  if (blocked[3] !== 1 || blocked[7] !== 21 || blocked[8] !== 0x2A
      || blocked[9] !== 21 || blocked[10] !== 0x0F
      || blocked[55] !== 3 || blocked[56] !== 1 || blocked[57] !== 8
      || expectedSound.some((byte, index) => blocked[59 + index] !== byte)) {
    throw new Error(`Blocked #PUT push did not preserve the blocking Solid and destroy the Boulder with its DOS sound: ${blocked.join(' ')}`);
  }

  console.log('Turbo Pascal versus production OOP #PUT push: 2 direct board/stat/sound snapshots and 142 fields match (open Boulder push; blocked Boulder destruction).');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
