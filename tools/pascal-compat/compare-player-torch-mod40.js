const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-torch-mod40.js PLAYERTH.OUT oop_movement.wasm');
}

const labels = ['torch-mod40-update', 'torch-mod40-no-update'];
const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
if (rows.length !== labels.length) {
  throw new Error(`PLAYERTH.OUT should contain ${labels.length} cases; got ${rows.length}`);
}
const expected = rows.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens[0] !== labels[index]) {
    throw new Error(`PLAYERTH.OUT case ${index + 1} should be ${labels[index]}; got ${tokens[0]}`);
  }
  const fields = tokens.slice(1).filter((token) => /^-?\d+$/.test(token)).map(Number);
  if (fields.length !== 15) {
    throw new Error(`PLAYERTH.OUT ${labels[index]} has ${fields.length} fields; expected 15`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_torch_mod40_capture_checks();
  if (status !== 0) throw new Error(`Production PlayerTick Torch modulo capture returned ${status}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_torch_mod40_output_ptr(), labels.length * 15);
  let compared = 0;
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < 15; field++) {
      const got = actual[row * 15 + field];
      if (got !== expected[row][field]) {
        throw new Error(`PLAYERTH.OUT ${labels[row]} field ${field + 1} differs: production ${got}, Turbo Pascal ${expected[row][field]}`);
      }
      compared++;
    }
  }
  console.log(`Turbo Pascal versus production PlayerTick Torch modulo-40 branch: ${labels.length}/${labels.length} cases and ${compared}/${compared} fields match.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
