const fs = require('node:fs');

const [pascalOutputPath, wasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !wasmPath) {
  throw new Error('Usage: node compare-player-movement-sound.js PLAYERMS.OUT oop_movement.wasm');
}

const labels = ['idle-walkable', 'idle-blocked', 'already-playing'];
const pinnedOracleRows = [
  'idle-walkable player 11 10 delta 1 0 dir 1 0 stats 0 t0 0 23 t1 4 31 t2 0 0 under 0 71 sound -1 0 events 2 1 110 2 0',
  'idle-blocked player 10 10 delta 1 0 dir 1 0 stats 0 t0 4 31 t1 21 95 t2 0 0 under 0 23 sound -1 0 events 2 1 110 2 0',
  'already-playing player 11 10 delta 1 0 dir 1 0 stats 0 t0 0 23 t1 4 31 t2 0 0 under 0 71 sound -1 0 events 0 0 0 0 0'
];
const oracleLines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (oracleLines.length !== pinnedOracleRows.length) {
  throw new Error(`PLAYERMS.OUT should contain ${pinnedOracleRows.length} pinned cases; got ${oracleLines.length}`);
}
const expectedRows = oracleLines.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens[0] !== labels[index]) {
    throw new Error(`PLAYERMS.OUT row ${index + 1} should be ${labels[index]}; got ${tokens[0]}`);
  }
  if (row.trim() !== pinnedOracleRows[index]) {
    throw new Error(`PLAYERMS.OUT ${labels[index]} differs from the pinned direct-Pascal output: ${row}`);
  }
  const values = tokens.slice(1).filter((token) => /^-?\d+$/.test(token)).map(Number);
  if (values.length !== 22) {
    throw new Error(`PLAYERMS.OUT ${labels[index]} has ${values.length} numeric fields; expected 22`);
  }
  return values;
});
if (expectedRows.length !== labels.length) {
  throw new Error(`PLAYERMS.OUT should contain ${labels.length} cases; got ${expectedRows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_movement_sound_capture_checks();
  if (status !== 0) throw new Error(`Production player movement sound capture returned ${status}`);

  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_movement_sound_output_ptr(), labels.length * 22);
  let compared = 0;
  for (let rowIndex = 0; rowIndex < expectedRows.length; rowIndex++) {
    for (let fieldIndex = 0; fieldIndex < 22; fieldIndex++) {
      const actualValue = actual[rowIndex * 22 + fieldIndex];
      const expectedValue = expectedRows[rowIndex][fieldIndex];
      if (actualValue !== expectedValue) {
        throw new Error(`PLAYERMS.OUT ${labels[rowIndex]} field ${fieldIndex + 1} differs: production ${actualValue}, Turbo Pascal ${expectedValue}`);
      }
      compared++;
    }
  }
  console.log(`Turbo Pascal versus production PlayerTick movement sound: ${labels.length}/${labels.length} cases and ${compared}/${compared} fields match, including 110 Hz, stop requests, blocked moves, and already-playing suppression.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
