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
const expectedBroadcastState = parseRow('energizer-broadcast', 22);
const expectedBroadcastMessage = parseRow('energizer-broadcast-message', 30);
const expectedBroadcastSound = parseRow('energizer-broadcast-sound', 112);
const expectedCells = [
  ...parseRow('energizer-broadcast-cell', 5),
  ...parseRow('energizer-cell', 5),
  ...parseRow('energizer-repeat-cell', 5)
];
const cellRoutes = ['broadcast', 'first pickup', 'repeat pickup'];
const cellFieldNames = ['event count', 'screen x', 'screen y', 'attribute', 'CP437 character'];
const stateNames = [
  'tile element', 'tile color', 'energizer ticks', 'sound priority', 'sound queue length',
  'first sound byte', 'second sound byte', 'penultimate sound byte', 'last sound byte',
  'message length', 'first-message flag', 'stat count', 'message timer x', 'message timer y',
  'message timer p2', 'object script position', 'delta x', 'delta y'
];
const broadcastStateNames = [
  'tile element', 'tile color', 'energizer ticks', 'sound priority', 'sound queue length',
  'first sound byte', 'second sound byte', 'penultimate sound byte', 'last sound byte',
  'message length', 'first-message flag', 'stat count',
  'stat 1 lock', 'stat 1 script position', 'stat 2 lock', 'stat 2 script position',
  'stat 3 lock', 'stat 3 script position', 'stat 4 lock', 'stat 4 script position',
  'delta x', 'delta y'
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
  const broadcastStatePointer = instance.exports.energizer_touch_broadcast_state_output_ptr();
  const actualBroadcastState = new Int16Array(instance.exports.memory.buffer, broadcastStatePointer, 22);
  for (let i = 0; i < broadcastStateNames.length; i++) {
    if (actualBroadcastState[i] !== expectedBroadcastState[i]) {
      throw new Error(`Energizer-touch broadcast ${broadcastStateNames[i]} differs: production=${actualBroadcastState[i]}, Turbo Pascal=${expectedBroadcastState[i]}`);
    }
  }
  const broadcastMessagePointer = instance.exports.energizer_touch_broadcast_message_output_ptr();
  const actualBroadcastMessage = new Int16Array(instance.exports.memory.buffer, broadcastMessagePointer, 30);
  for (let i = 0; i < 30; i++) {
    if (actualBroadcastMessage[i] !== expectedBroadcastMessage[i]) {
      throw new Error(`Energizer-touch broadcast message byte ${i + 1} differs: production=${actualBroadcastMessage[i]}, Turbo Pascal=${expectedBroadcastMessage[i]}`);
    }
  }
  const broadcastSoundPointer = instance.exports.energizer_touch_broadcast_sound_output_ptr();
  const actualBroadcastSound = new Int16Array(instance.exports.memory.buffer, broadcastSoundPointer, 112);
  for (let i = 0; i < 112; i++) {
    if (actualBroadcastSound[i] !== expectedBroadcastSound[i]) {
      throw new Error(`Energizer-touch broadcast sound byte ${i + 1} differs: production=${actualBroadcastSound[i]}, Turbo Pascal=${expectedBroadcastSound[i]}`);
    }
  }
  const cellPointer = instance.exports.energizer_touch_cell_output_ptr();
  const actualCells = new Int16Array(instance.exports.memory.buffer, cellPointer, expectedCells.length);
  for (let route = 0; route < cellRoutes.length; route++) {
    for (let field = 0; field < cellFieldNames.length; field++) {
      const index = route * cellFieldNames.length + field;
      if (actualCells[index] !== expectedCells[index]) {
        throw new Error(`Energizer-touch ${cellRoutes[route]} cell ${cellFieldNames[field]} differs: production=${actualCells[index]}, Turbo Pascal=${expectedCells[index]}`);
      }
    }
  }
  console.log('Turbo Pascal versus production ElementEnergizerTouch: two broadcast recipients, locked/nonmatching recipients, first pickup, and repeat pickup match 484/484 state, message, and sound fields plus 3/3 ordered cell redraws (15/15 event fields; 499/499 total), including all three 112-byte priority-9 payloads.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
