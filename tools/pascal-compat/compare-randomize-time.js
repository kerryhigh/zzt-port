const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-randomize-time.js RNDMTIME.OUT rng.wasm');
}

const requested = [
  [0, 0, 0, 0],
  [1, 2, 3, 4],
  [8, 9, 10, 45],
  [8, 9, 10, 46],
  [12, 34, 56, 0],
  [12, 34, 56, 78],
  [23, 59, 58, 90],
  [23, 59, 59, 90],
  [23, 59, 59, 99],
  [0, 0, 0, 1],
];
const dayHundredths = 24 * 60 * 60 * 100;
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== requested.length) {
  throw new Error(`Turbo Pascal Randomize time probe should contain ${requested.length} rows; got ${rows.length}`);
}

function parseClock(hour, minute, second, hundredth, label) {
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59 || second < 0 || second > 59
      || hundredth < 0 || hundredth > 99) {
    throw new Error(`${label} has invalid DOS time fields: ${hour}:${minute}:${second}.${hundredth}`);
  }
  return (((hour * 60 + minute) * 60 + second) * 100) + hundredth;
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const seedFromTime = instance.exports.rng_vector_seed_from_dos_time;
  if (typeof seedFromTime !== 'function') {
    throw new Error('Production DOS-time seed helper is not exported by rng.wasm');
  }
  let matched = 0;
  let clockSetDriftRows = 0;
  const distinctSeeds = new Set();

  for (let index = 0; index < requested.length; index++) {
    const fields = rows[index].trim().split(/\s+/).map(Number);
    if (fields.length !== 15 || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal Randomize time row ${index + 1}: ${rows[index]}`);
    }
    const [id, ...values] = fields;
    const [targetHour, targetMinute, targetSecond, targetHundredth] = requested[index];
    if (id !== index + 1 || values.slice(0, 4).some((value, i) => value !== requested[index][i])) {
      throw new Error(`Randomize time input identity differs in row ${index + 1}: ${rows[index]}`);
    }
    const before = values.slice(4, 8);
    const after = values.slice(8, 12);
    const [seedLow, seedHigh] = values.slice(12, 14);
    const beforeTicks = parseClock(...before, `row ${index + 1} before`);
    const afterTicks = parseClock(...after, `row ${index + 1} after`);
    const requestedTicks = parseClock(targetHour, targetMinute, targetSecond, targetHundredth, `row ${index + 1} requested`);
    const nearRequested = (value) => {
      const difference = Math.abs(value - requestedTicks);
      return Math.min(difference, dayHundredths - difference);
    };
    // DOSBox-X may report a time behind the requested SetTime value, including
    // at second boundaries. Randomize uses GetTime's observed clock, so compare
    // against the captured before/after values and report target drift separately.
    if (nearRequested(beforeTicks) > 50 || nearRequested(afterTicks) > 50) clockSetDriftRows++;

    const elapsed = (afterTicks - beforeTicks + dayHundredths) % dayHundredths;
    if (elapsed > 10) {
      throw new Error(`Clock advanced by an unreasonable ${elapsed} hundredths around Randomize in row ${index + 1}`);
    }
    const pascalSeed = (((seedHigh & 0xFFFF) << 16) | (seedLow & 0xFFFF)) >>> 0;
    let matchedClock = null;
    for (let step = 0; step <= elapsed; step++) {
      const ticks = (beforeTicks + step) % dayHundredths;
      const hour = Math.floor(ticks / 360000);
      const minute = Math.floor((ticks % 360000) / 6000);
      const second = Math.floor((ticks % 6000) / 100);
      const hundredth = ticks % 100;
      const productionSeed = seedFromTime(hour, minute, second, hundredth) >>> 0;
      if (pascalSeed === productionSeed) {
        matchedClock = `${hour}:${minute}:${second}.${hundredth}`;
        break;
      }
    }
    if (matchedClock === null) {
      throw new Error(`Randomize seed differs from production for row ${index + 1}: Pascal=0x${pascalSeed.toString(16)}, before=${before.join(':')}, after=${after.join(':')}`);
    }
    matched++;
    distinctSeeds.add(pascalSeed);
  }

  // DOSBox-X's emulated DOS clock may quantize adjacent requested hundredths
  // to the same reported value. Require several distinct inputs without
  // assuming that every requested 10 ms step is representable.
  if (distinctSeeds.size < 4) {
    throw new Error(`Controlled clock vectors produced only ${distinctSeeds.size} distinct seeds`);
  }
  console.log(`Turbo Pascal Randomize DOS-time seeds: ${matched}/${requested.length} matched the shared production seed conversion within each observed before/after clock interval; ${distinctSeeds.size} distinct seeds; DOS SetTime readback drift exceeded 0.50s in ${clockSetDriftRows}/${requested.length} rows.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
