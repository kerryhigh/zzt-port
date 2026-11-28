const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-register-message.js REGMSG.OUT rng.wasm');
}

const seeds = Array.from({ length: 16 }, (_, i) => i);
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== seeds.length * 2) {
  throw new Error(`GamePrintRegisterMessage should produce ${seeds.length * 2} rows; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const api = instance.exports;
  const observedMessages = new Set();

  for (let i = 0; i < seeds.length; i++) {
    const selection = rows[i * 2].match(/^REGISTER (END[1-4]\.MSG)$/);
    const state = rows[i * 2 + 1].match(/^STATE (\d+) (\d+) (\d+)$/);
    if (!selection || !state) {
      throw new Error(`Malformed GamePrintRegisterMessage output at seed ${seeds[i]}: ${rows.slice(i * 2, i * 2 + 2).join(' | ')}`);
    }

    const seed = seeds[i];
    if (Number(state[1]) !== seed) {
      throw new Error(`Pascal seed identity differs at case ${i}: ${state[1]} != ${seed}`);
    }
    api.rng_vector_set_seed(seed >>> 0);
    const draw = api.rng_vector_next(4);
    const productionMessage = `END${draw + 1}.MSG`;
    const productionLow = api.rng_vector_seed_low();
    const productionHigh = api.rng_vector_seed_high();
    const pascalLow = Number(state[2]);
    const pascalHigh = Number(state[3]);

    if (selection[1] !== productionMessage) {
      throw new Error(`Register-message choice differs at seed ${seed}: Pascal=${selection[1]}, production=${productionMessage}, Random(4)=${draw}`);
    }
    if (pascalLow !== productionLow || pascalHigh !== productionHigh) {
      throw new Error(`RandSeed differs at seed ${seed}: Pascal=${pascalLow}/${pascalHigh}, production=${productionLow}/${productionHigh}`);
    }
    observedMessages.add(selection[1]);
  }

  if (observedMessages.size !== 4) {
    throw new Error(`Expected all four END resource names; observed ${[...observedMessages].join(', ')}`);
  }
  console.log(`Turbo Pascal GamePrintRegisterMessage caller: ${seeds.length}/16 selected names and resulting 32-bit RNG states matched the shared production PRNG (D/DP); all four names observed.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
