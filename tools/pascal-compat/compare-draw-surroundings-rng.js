const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-draw-surroundings-rng.js DRAWRNG.OUT oop_movement.wasm');
}

const seeds = [0, 1, 2, 3, 4, 5, 7];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== seeds.length) {
  throw new Error(`Turbo Pascal DrawPlayerSurroundings output should have ${seeds.length} rows; got ${rows.length}`);
}

const expected = [];
for (let i = 0; i < seeds.length; i++) {
  const name = `seed-${seeds[i]}`;
  const match = rows[i].match(/^(seed-(?:0|1|2|3|4|5|7))(?:\s+-?\d+){11}$/);
  if (!match || match[1] !== name) {
    throw new Error(`Malformed Turbo Pascal DrawPlayerSurroundings RNG row ${i + 1}: ${rows[i]}`);
  }
  expected.push(...rows[i].split(/\s+/).slice(1).map(Number));
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_draw_surroundings_rng_caller_checks();
  if (status !== 0) throw new Error(`Production DrawPlayerSurroundings RNG capture returned ${status}`);

  const pointer = instance.exports.draw_surroundings_rng_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, seeds.length * 11);
  for (let i = 0; i < expected.length; i++) {
    if (actual[i] !== expected[i]) {
      const caseIndex = Math.floor(i / 11);
      const field = i % 11;
      throw new Error(`DrawPlayerSurroundings seed ${seeds[caseIndex]}, field ${field + 1} differs: production ${actual[i]}, Turbo Pascal ${expected[i]}; preceding fields=${JSON.stringify(Array.from(actual.slice(Math.max(0, i - 3), i + 4)))}`);
    }
  }

  console.log('Turbo Pascal versus production DrawPlayerSurroundings RNG caller: all seven Random(7) outcomes, final seeds, tile elements, and colors match (77/77 fields).');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
