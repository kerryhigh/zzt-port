const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: node compare-sound-tick.js SOUNDTIK.OUT sound_tick.wasm');
}

const cases = [
  ['single', 1],
  ['odd-first', 1],
  ['odd-end', 2],
  ['even-first', 1],
  ['even-end', 2],
  ['zero-first', 1],
  ['zero-wrapped', 256],
  ['zero-next', 257],
  ['parse-255-before-tail', 127],
  ['parse-255-lone-tail', 128],
];
const lines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== cases.length) {
  throw new Error(`Expected ${cases.length} Pascal sound-timer checkpoints; found ${lines.length}`);
}

const pascalStates = lines.map((line, index) => {
  const fields = line.trim().split(/\s+/);
  const [label, timerTicks, bufferPos, durationCounter, isPlaying, bufferLength, finalByte] = fields;
  if (label !== cases[index][0] || fields.length !== 7) {
    throw new Error(`Malformed Pascal sound-timer row ${index + 1}: ${line}`);
  }
  const values = [timerTicks, bufferPos, durationCounter, isPlaying, bufferLength, finalByte].map(Number);
  if (values.some((value) => !Number.isInteger(value)) || values[0] !== cases[index][1]) {
    throw new Error(`Unexpected Pascal timer count in ${label}: ${line}`);
  }
  return values.slice(1);
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_sound_tick_checks();
  if (status !== 0) throw new Error(`Production sound-tick checks returned ${status}`);

  const pointer = instance.exports.sound_tick_state_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, cases.length * 5);
  const fields = ['buffer position', 'duration counter', 'playing state', 'buffer length', 'final byte'];
  for (let row = 0; row < cases.length; row++) {
    const expected = pascalStates[row];
    // Turbo Pascal stores SoundBufferPos as one-based; LibZoo stores its cursor zero-based.
    const production = [
      actual[row * 5] + 1,
      actual[row * 5 + 1],
      actual[row * 5 + 2],
      actual[row * 5 + 3],
      actual[row * 5 + 4],
    ];
    for (let field = 0; field < fields.length; field++) {
      if (production[field] !== expected[field]) {
        throw new Error(`${cases[row][0]} ${fields[field]} differs: production=${production[field]}, Pascal=${expected[field]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production sound-timer state: 10 checkpoints match for cursor, duration, playing state, buffer length, and final byte, including the parser-produced 255-byte lone-tail stop and zero-duration 256-tick wrap.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
