const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-death.js PLAYERDE.OUT oop_movement.wasm');
}

const labels = ['dead-space', 'dead-existing-stat', 'dead-pause-key'];
const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
if (rows.length !== labels.length) {
  throw new Error(`PLAYERDE.OUT should contain ${labels.length} cases; got ${rows.length}`);
}
const expected = rows.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens[0] !== labels[index]) {
    throw new Error(`PLAYERDE.OUT case ${index + 1} should be ${labels[index]}; got ${tokens[0]}`);
  }
  const fields = tokens.slice(1)
    .map((token) => token === 'TRUE' ? '1' : token === 'FALSE' ? '0' : token)
    .filter((token) => /^-?\d+$/.test(token))
    .map(Number);
  if (fields.length !== 19 || fields.some((field) => !Number.isInteger(field))) {
    throw new Error(`PLAYERDE.OUT ${labels[index]} has ${fields.length} numeric fields; expected 19`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_death_capture_checks();
  if (status !== 0) throw new Error(`Production PlayerTick death capture returned ${status}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_death_output_ptr(), labels.length * 19);
  let comparisons = 0;
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < 19; field++) {
      const got = actual[(row * 19) + field];
      if (got !== expected[row][field]) {
        throw new Error(`PLAYERDE.OUT ${labels[row]} field ${field + 1} differs: production ${got}, Turbo Pascal ${expected[row][field]}`);
      }
      comparisons++;
    }
  }
  console.log(`Turbo Pascal versus production PlayerTick death branches: ${labels.length}/${labels.length} cases and ${comparisons}/${comparisons} fields match.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
