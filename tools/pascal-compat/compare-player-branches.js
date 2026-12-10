const fs = require('node:fs');
const path = require('node:path');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-branches.js PLAYERBR.OUT oop_movement.wasm');
}

const labels = [
  'no-shoot-message', 'no-shoot-hidden', 'no-ammo-message', 'no-ammo-hidden',
  'torch-light-message', 'torch-light-hidden', 'torch-empty-message',
  'torch-empty-hidden', 'torch-already-active', 'enemy-bullet-ignored',
  'mixed-bullet-count-at-limit'
];
const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
if (rows.length !== labels.length) {
  throw new Error(`PLAYERBR.OUT should contain ${labels.length} cases; got ${rows.length}`);
}
const expected = rows.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens[0] !== labels[index]) {
    throw new Error(`PLAYERBR.OUT case ${index + 1} should be ${labels[index]}; got ${tokens[0]}`);
  }
  const fields = tokens.slice(1).map(Number);
  if (fields.length !== 82 || fields.some((field) => !Number.isInteger(field))) {
    throw new Error(`PLAYERBR.OUT ${labels[index]} has ${fields.length} numeric fields; expected 82`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_branch_capture_checks();
  if (status !== 0) throw new Error(`Production player-branch capture returned ${status}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_branch_output_ptr(), labels.length * 82);
  let comparisons = 0;
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < 82; field++) {
      const got = actual[(row * 82) + field];
      if (got !== expected[row][field]) {
        throw new Error(`PLAYERBR.OUT ${labels[row]} field ${field + 1} differs: production ${got}, Turbo Pascal ${expected[row][field]}`);
      }
      comparisons++;
    }
  }
  console.log(`Turbo Pascal versus production ElementPlayerTick message and bullet-count branches: ${labels.length}/${labels.length} cases and ${comparisons}/${comparisons} fields match.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
