const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-drum-table.js DRUMRNG.OUT sound_tick.wasm');
}

const expectedRanges = [
  ...Array(14).fill(5000),
  ...Array(8).fill(1600),
  ...Array.from({ length: 14 }, (_, i) => (i + 1) * 40),
  ...Array(14).fill(440)
];
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 6) throw new Error(`Expected six SoundInitDrumTable rows; got ${lines.length}`);

function readDrum(line, label, allowUnused16 = false) {
  const fields = line.split(/\s+/);
  if (fields[0] !== label || Number(fields[1]) !== 14) {
    throw new Error(`Malformed ${label} output: ${line}`);
  }
  const values = fields.slice(2, 16).map(Number);
  if (values.length !== 14 || values.some(value => !Number.isInteger(value))) {
    throw new Error(`Malformed ${label} values: ${line}`);
  }
  let unused16;
  if (allowUnused16) {
    if (fields.length !== 18 || fields[16] !== 'unused16') throw new Error(`Missing Data[16] RNG result: ${line}`);
    unused16 = Number(fields[17]);
    if (!Number.isInteger(unused16)) throw new Error(`Invalid Data[16] value: ${line}`);
  } else if (fields.length !== 16) {
    throw new Error(`Unexpected ${label} output fields: ${line}`);
  }
  return { values, unused16 };
}

const drums = [
  readDrum(lines[0], 'drum-4'),
  readDrum(lines[1], 'drum-5', true),
  readDrum(lines[2], 'drum-8'),
  readDrum(lines[3], 'drum-9')
];
if (lines[4] !== 'random-calls 50') throw new Error(`Expected 50 SoundInitDrumTable RNG calls; got ${lines[4]}`);
const seedLine = lines[5].split(/\s+/);
if (seedLine[0] !== 'randseed' || seedLine.length !== 3) throw new Error(`Malformed final RandSeed row: ${lines[5]}`);
const pascalSeed = seedLine.slice(1).map(Number);

const draws = [
  ...drums[0].values.map(value => value - 500),
  ...[1, 3, 5, 7, 9, 11, 13].map(index => drums[1].values[index] - 800),
  drums[1].unused16 - 800,
  ...drums[2].values.map((value, i) => (i + 1) * 20 + 1200 - value),
  ...drums[3].values.map(value => value - 220)
];
if (draws.length !== 50) throw new Error(`Expected 50 recovered Pascal draws; got ${draws.length}`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_sound_drum_table_checks();
  if (result !== 0) throw new Error(`Production SoundDrumTable capture returned ${result}`);

  const rngPtr = instance.exports.sound_drum_rng_output_ptr();
  const productionRng = new Int32Array(instance.exports.memory.buffer, rngPtr, 102);
  for (let i = 0; i < 50; i++) {
    const range = productionRng[i * 2];
    const value = productionRng[i * 2 + 1];
    if (range !== expectedRanges[i] || value !== draws[i]) {
      throw new Error(`SoundInitDrumTable RNG call ${i + 1} differs: Pascal range/value ${expectedRanges[i]}/${draws[i]}, production ${range}/${value}; preceding draws=${JSON.stringify(draws.slice(Math.max(0, i - 3), i + 1))}`);
    }
  }
  const productionSeed = [productionRng[100], productionRng[101]];
  if (productionSeed[0] !== pascalSeed[0] || productionSeed[1] !== pascalSeed[1]) {
    throw new Error(`SoundInitDrumTable final RandSeed differs: Pascal ${pascalSeed.join('/')}, production ${productionSeed.join('/')}`);
  }
  const modulus = 1n << 32n;
  const multiplierInverse = 0xd94fa8cdn;
  let recoveredInitialSeed = (BigInt(pascalSeed[1]) << 16n) | BigInt(pascalSeed[0]);
  for (let i = 0; i < 50; i++) {
    recoveredInitialSeed = ((recoveredInitialSeed - 1n + modulus) * multiplierInverse) % modulus;
  }
  if (recoveredInitialSeed !== 0n) {
    throw new Error(`SoundInitDrumTable pre-initialization RandSeed inferred as ${recoveredInitialSeed}, expected Turbo Pascal startup seed 0`);
  }

  const dispatchPtr = instance.exports.sound_drum_dispatch_output_ptr();
  const productionDrums = new Int32Array(instance.exports.memory.buffer, dispatchPtr, 4 * 15);
  for (let drum = 0; drum < drums.length; drum++) {
    const offset = drum * 15;
    if (productionDrums[offset] !== 14) throw new Error(`Production drum ${drum} length differs: ${productionDrums[offset]}`);
    for (let i = 0; i < 14; i++) {
      if (productionDrums[offset + i + 1] !== drums[drum].values[i]) {
        throw new Error(`Drum ${[4, 5, 8, 9][drum]} Data[${i + 1}] differs: production ${productionDrums[offset + i + 1]}, Pascal ${drums[drum].values[i]}`);
      }
    }
  }

  console.log('Turbo Pascal SoundInitDrumTable versus production: all 50 ranges/draws and final seed words matched (startup seed inferred as zero); all four 14-frequency drum dispatches matched (102 RNG fields, 56 sound fields).');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
