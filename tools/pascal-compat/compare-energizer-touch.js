const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-energizer-touch.js ENERGY.OUT oop_movement.wasm');
}

const output = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
function parseRow(label, fieldCount) {
  const line = output.find((item) => item.startsWith(`${label} `));
  if (!line) throw new Error(`Turbo Pascal Energizer output is missing the ${label} row`);
  const fields = line.trim().split(/\s+/).slice(1).map(Number);
  if (fields.length !== fieldCount || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${label} row: expected ${fieldCount} fields, got ${fields.length}`);
  }
  return fields;
}

const expectedState = parseRow('energizer', 18);
const expectedSound = parseRow('energizer-sound', 112);
const stateNames = [
  'tile element', 'tile color', 'energizer ticks', 'sound priority', 'sound queue length',
  'first sound byte', 'second sound byte', 'penultimate sound byte', 'last sound byte',
  'message length', 'first-message flag', 'stat count', 'message timer x', 'message timer y',
  'message timer p2', 'object script position', 'delta x', 'delta y'
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_energizer_touch_capture_checks();
  if (status !== 0) throw new Error(`Production Energizer-touch capture returned ${status}`);

  const statePointer = instance.exports.energizer_touch_state_output_ptr();
  const actualState = new Int16Array(instance.exports.memory.buffer, statePointer, expectedState.length);
  for (let i = 0; i < expectedState.length; i++) {
    if (actualState[i] !== expectedState[i]) {
      throw new Error(`Energizer-touch ${stateNames[i]} differs: production=${actualState[i]}, Turbo Pascal=${expectedState[i]}`);
    }
  }

  const soundPointer = instance.exports.energizer_touch_sound_output_ptr();
  const actualSound = new Int16Array(instance.exports.memory.buffer, soundPointer, expectedSound.length);
  for (let i = 0; i < expectedSound.length; i++) {
    if (actualSound[i] !== expectedSound[i]) {
      throw new Error(`Energizer-touch sound byte ${i + 1} differs: production=${actualSound[i]}, Turbo Pascal=${expectedSound[i]}`);
    }
  }
  console.log('Turbo Pascal versus production ElementEnergizerTouch: state and full priority-9 sound payload match 130/130 fields, including all 112 queue bytes.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
