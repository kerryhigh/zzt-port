const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-debug-prompt.js PLAYERQ.OUT world_reload.wasm');
}

const labels = [
  'health', 'ammo', 'gems', 'torches', 'torchTicks', 'energizerTicks',
  'boardTimeSec', 'boardTimeHsec', 'debugEnabled', 'dark', 'currentBoard',
  'isSave', 'statCount', 'playerX', 'playerY', 'keyPressed', 'soundPriority',
  'soundEnabled', 'soundBlockQueueing', 'soundPlaying', 'soundBufferLength',
  'soundBufferPosition', 'soundByte1', 'soundByte2'
];

(async () => {
  const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 1) throw new Error(`PLAYERQ.OUT should contain one row; got ${rows.length}`);
  const tokens = rows[0].trim().split(/\s+/);
  if (tokens[0] !== 'question-health') {
    throw new Error(`PLAYERQ.OUT row should be question-health; got ${tokens[0]}`);
  }
  const expected = tokens.slice(1).map(Number);
  if (expected.length !== labels.length || expected.some((value) => !Number.isInteger(value))) {
    throw new Error(`PLAYERQ.OUT has ${expected.length} numeric fields; expected ${labels.length}`);
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const exports = instance.exports;
  const result = exports.run_player_debug_prompt_check();
  const count = exports.player_debug_prompt_output_count();
  const actual = new Int16Array(exports.memory.buffer, exports.player_debug_prompt_output_ptr(), count);
  if (result !== 0) {
    throw new Error(`Production PlayerTick '?' handoff/resume invariant failed with code ${result}; action=${actual[0]}, key=${actual[1]}, fields=${Array.from(actual).join(',')}`);
  }
  if (count !== labels.length) throw new Error(`Production capture has ${count} fields; expected ${labels.length}`);
  for (let i = 0; i < labels.length; i++) {
    if (actual[i] !== expected[i]) {
      throw new Error(`ElementPlayerTick '?' ${labels[i]} differs: production ${actual[i]}, Turbo Pascal ${expected[i]}`);
    }
  }
  console.log(`Turbo Pascal ElementPlayerTick '?' versus production action/continuation: ${labels.length}/${labels.length} state fields match; handoff, key consumption, and continuation invariants pass.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
