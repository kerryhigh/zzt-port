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

const expectedState = [
  ...parseRow('energizer', 18),
  ...parseRow('energizer-repeat', 18)
];
const expectedMessage = [
  ...parseRow('energizer-message', 30),
  ...parseRow('energizer-repeat-message', 30)
];
const expectedSound = [
  ...parseRow('energizer-sound', 112),
  ...parseRow('energizer-repeat-sound', 112)
];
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
  const messagePointer = instance.exports.energizer_touch_message_output_ptr();
  const actualMessage = new Int16Array(instance.exports.memory.buffer, messagePointer, expectedMessage.length);
  for (let row = 0; row < 2; row++) {
    const label = row === 0 ? 'first pickup' : 'repeat pickup';
    for (let i = 0; i < stateNames.length; i++) {
      const index = row * stateNames.length + i;
      if (actualState[index] !== expectedState[index]) {
        throw new Error(`Energizer-touch ${label} ${stateNames[i]} differs: production=${actualState[index]}, Turbo Pascal=${expectedState[index]}`);
      }
    }
    for (let i = 0; i < 30; i++) {
      const index = row * 30 + i;
      if (actualMessage[index] !== expectedMessage[index]) {
        throw new Error(`Energizer-touch ${label} message byte ${i + 1} differs: production=${actualMessage[index]}, Turbo Pascal=${expectedMessage[index]}`);
      }
    }
  }

  const soundPointer = instance.exports.energizer_touch_sound_output_ptr();
  const actualSound = new Int16Array(instance.exports.memory.buffer, soundPointer, expectedSound.length);
  for (let row = 0; row < 2; row++) {
    const label = row === 0 ? 'first pickup' : 'repeat pickup';
    for (let i = 0; i < 112; i++) {
      const index = row * 112 + i;
      if (actualSound[index] !== expectedSound[index]) {
        throw new Error(`Energizer-touch ${label} sound byte ${i + 1} differs: production=${actualSound[index]}, Turbo Pascal=${expectedSound[index]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production ElementEnergizerTouch: first and repeat pickups match 320/320 state, message, and sound fields, including both 112-byte priority-9 payloads.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
