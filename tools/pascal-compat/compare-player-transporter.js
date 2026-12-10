const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-transporter.js PLAYERTR.OUT oop_movement.wasm');
}

const row = fs.readFileSync(pascalOutput, 'ascii').trim();
const tokens = row.split(/\s+/);
if (tokens[0] !== 'move-transporter') {
  throw new Error(`PLAYERTR.OUT should contain move-transporter; got ${tokens[0]}`);
}
const expected = tokens.slice(1).map(Number).filter(Number.isInteger);
if (expected.length !== 23) {
  throw new Error(`PLAYERTR.OUT has ${expected.length} numeric fields; expected 23`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_transporter_capture_checks();
  if (status !== 0) throw new Error(`Production PlayerTick transporter capture returned ${status}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_transporter_output_ptr(), expected.length);
  for (let field = 0; field < expected.length; field++) {
    if (actual[field] !== expected[field]) {
      throw new Error(`PLAYERTR.OUT move-transporter field ${field + 1} differs: production ${actual[field]}, Turbo Pascal ${expected[field]}`);
    }
  }
  console.log(`Turbo Pascal versus production PlayerTick transporter continuation: 1/1 case and ${expected.length}/${expected.length} fields match.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
