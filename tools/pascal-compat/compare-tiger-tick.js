const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-tiger-tick.js TIGER.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const caseNames = ['blocked-vertical', 'star-horizontal', 'threshold-false', 'vertical-shot-success'];
const expectedSeeds = [330, 330, 526, 330];
const expectedFinalSeeds = [-1860696767, -1860696767, -2116807435, -1860696767];
if (rows.length !== caseNames.length) {
  throw new Error(`Turbo Pascal Tiger tick output should contain ${caseNames.length} cases; got ${rows.length}`);
}

const pascalValues = [];
const expectedDraws = [[0, 0, 0], [0, 0, 0], [1, 0, 0], [0, 0, 0]];
for (let i = 0; i < rows.length; i++) {
  const match = rows[i].match(/^(blocked-vertical|star-horizontal|threshold-false|vertical-shot-success) seed (-?\d+) draws (-?\d+) (-?\d+) (-?\d+) count (-?\d+) tiger (-?\d+) (-?\d+) tiles (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+)(?: projectile (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+))? final-seed (-?\d+)$/);
  if (!match) throw new Error(`Malformed Turbo Pascal Tiger tick case ${i + 1}: ${rows[i]}`);
  const draws = match.slice(3, 6).map(Number);
  if (match[1] !== caseNames[i]
    || Number(match[2]) !== expectedSeeds[i]
    || Number(match[23]) !== expectedFinalSeeds[i]
    || draws.some((value, index) => value !== expectedDraws[i][index])) {
    throw new Error(`Unexpected Turbo Pascal Tiger tick fixture state in case ${i + 1}: ${rows[i]}`);
  }

  const projectile = match[17] === undefined
    ? Array(6).fill(-1)
    : match.slice(17, 23).map(Number);
  pascalValues.push(
    i + 1,
    3,
    ...draws,
    10, 10, 2,
    ...match.slice(6, 17).map(Number),
    ...projectile,
  );
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_tiger_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Tiger tick capture returned ${status}`);

  const pointer = instance.exports.tiger_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, 4 * 25);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / 25);
      const field = i % 25;
      throw new Error(`Tiger tick case ${caseIndex + 1} field ${field + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  console.log('Turbo Pascal versus production Tiger tick: four routes match across 100 random-order, movement, tile, and projectile fields, including threshold-false and successful vertical-shot outcomes.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
