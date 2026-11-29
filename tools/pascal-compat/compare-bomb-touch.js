const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-bomb-touch.js BOMB.OUT oop_movement.wasm');
}

const row = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/)
  .find((line) => line.startsWith('bomb-start '));
if (!row) throw new Error('Turbo Pascal Bomb output is missing the bomb-start touch row');
const expectedFields = row.trim().split(/\s+/).slice(1).map(Number);
if (expectedFields.length !== 22 || expectedFields.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed Turbo Pascal bomb-start row: ${row}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_bomb_touch_capture_checks();
  if (status !== 0) throw new Error(`Production Bomb-touch capture returned ${status}`);
  const pointer = instance.exports.bomb_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expectedFields.length);
  const names = [
    'bomb fuse', 'tile element', 'tile color', 'message length', 'stat count',
    'message timer x', 'message timer y', 'message timer p2', 'sound priority',
    'sound queue length', 'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
    'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8', 'sound byte 9',
    'sound byte 10', 'delta x', 'delta y'
  ];
  for (let i = 0; i < expectedFields.length; i++) {
    if (actual[i] !== expectedFields[i]) {
      throw new Error(`Bomb-touch ${names[i]} differs: production=${actual[i]}, Turbo Pascal=${expectedFields[i]}`);
    }
  }
  console.log('Turbo Pascal versus production ElementBombTouch: activation state, priority-4 melody, and touch deltas match 22/22 fields.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
