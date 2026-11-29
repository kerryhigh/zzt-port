const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-ruffian-tick.js RUFFIAN.OUT oop_movement.wasm');
}

const fieldNames = [
  'case id', 'Random call count', 'Random value 1', 'Random value 2', 'Random value 3',
  'Random max 1', 'Random max 2', 'Random max 3', 'player x', 'player y', 'Ruffian x',
  'Ruffian y', 'StepX', 'StepY', 'under element', 'under color', 'tile 10 element',
  'tile 10 color', 'tile 11 element', 'tile 11 color', 'tile 12 element', 'tile 12 color',
  'health', 'stat count', 'player color', 'message length', 'message byte 1', 'message byte 2',
  'message byte 3', 'message byte 4', 'message byte 5', 'current stat tick', 'board time',
  'stat 1 P2'
];
const caseNames = ['wake', 'move-retain', 'move-stop', 'sleep', 'wake-random', 'blocked', 'player-attack', 'unaligned-move'];
const expectedMaxima = [[17, 9, 2], [9, 2, 17], [9, 17, -1], [17, -1, -1], [17, 9, 3], [9, 2, -1], [9, 2, -1], [17, -1, -1]];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const seedMatch = rows[0].match(/^seeds (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+)$/);
if (!seedMatch) throw new Error(`Malformed Turbo Pascal Ruffian seed row: ${rows[0]}`);
const seeds = seedMatch.slice(1).map(Number);
if (seeds[0] !== 1 || seeds[1] !== 85 || seeds[2] !== 454 || seeds[3] !== 0 || seeds[4] < 0 || seeds[5] < 0 || seeds[6] !== 0) {
  throw new Error(`Unexpected Turbo Pascal Ruffian seed fixture: ${rows[0]}`);
}
if (rows.length !== caseNames.length + 1) {
  throw new Error(`Turbo Pascal Ruffian output should contain ${caseNames.length} cases and a seed row; got ${rows.length - 1} cases`);
}

const expected = [];
for (let i = 0; i < caseNames.length; i++) {
  const row = rows[i + 1];
  const match = row.match(/^(wake|move-retain|move-stop|sleep|wake-random|blocked|player-attack|unaligned-move) draws (.*?) player (-?\d+) (-?\d+) ruffian (-?\d+) (-?\d+) step (-?\d+) (-?\d+) under (-?\d+) (-?\d+) tiles (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) health (-?\d+) stats (-?\d+) playercolor (-?\d+) message (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) tick (-?\d+) time (-?\d+) timer (-?\d+)$/);
  if (!match) throw new Error(`Malformed Turbo Pascal Ruffian tick case ${i + 1}: ${row}`);
  if (match[1] !== caseNames[i]) throw new Error(`Unexpected Turbo Pascal Ruffian case order at ${i + 1}: ${match[1]}`);

  const draws = match[2].trim().split(/\s+/).map(Number);
  const expectedDrawCount = expectedMaxima[i].filter((max) => max >= 0).length;
  if (draws.length !== expectedDrawCount) {
    throw new Error(`Turbo Pascal Ruffian case ${i + 1} should make ${expectedDrawCount} Random calls; got ${draws.length}`);
  }
  const paddedDraws = [...draws, ...Array(3 - draws.length).fill(-1)];
  const state = match.slice(3).map(Number);
  expected.push(i + 1, draws.length, ...paddedDraws, ...expectedMaxima[i], ...state);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_ruffian_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Ruffian tick capture returned ${status}`);

  const pointer = instance.exports.ruffian_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseNames.length * fieldNames.length);
  for (let i = 0; i < expected.length; i++) {
    if (productionValues[i] !== expected[i]) {
      const caseIndex = Math.floor(i / fieldNames.length);
      const field = i % fieldNames.length;
      throw new Error(`Ruffian case ${caseIndex + 1} (${caseNames[caseIndex]}) ${fieldNames[field]} differs: production ${productionValues[i]}, Turbo Pascal ${expected[i]}`);
    }
  }

  console.log(`Turbo Pascal versus production Ruffian tick: ${caseNames.length}/${caseNames.length} cases and ${expected.length}/${expected.length} fields match, including aligned/unaligned movement, sleep/wake selection, seek/random direction, blocked movement, and player attack.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
