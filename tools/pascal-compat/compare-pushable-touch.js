const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-pushable-touch.js PUSHTCH.OUT oop_movement.wasm');
}

const stride = 63;
const labels = [
  'case', 'deltaX', 'deltaY', 'playerX', 'playerY', 'world.health',
  ...Array.from({ length: 5 }, (_, i) => [`tile${i + 10}.element`, `tile${i + 10}.color`]).flat(),
  'tile11,11.element', 'tile11,11.color',
  'statCount', 'stat1.x', 'stat1.y', 'stat1.stepX', 'stat1.stepY',
  'stat2.x', 'stat2.y', 'stat2.stepX', 'stat2.stepY',
  'sound.priority', 'sound.isPlaying', 'sound.length',
  ...Array.from({ length: 16 }, (_, i) => `sound.byte${i}`),
  'video.writeCount',
  ...Array.from({ length: 4 }, (_, i) => [`video${i}.x`, `video${i}.y`, `video${i}.color`, `video${i}.character`]).flat(),
];

const lines = fs.readFileSync(pascalPath, 'utf8').trim().split(/\r?\n/);
if (lines.length !== 14) throw new Error(`Expected fourteen direct Pascal touch cases, found ${lines.length}`);
const expected = lines.map((line, row) => {
  const fields = line.trim().split(/\s+/);
  if (fields.shift() !== 'push-touch') throw new Error(`Unexpected Pascal row ${row + 1}: ${line}`);
  const values = fields.map(Number);
  if (values.length !== stride || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Pascal row ${row + 1} should contain ${stride} integer fields: ${line}`);
  }
  if (values[0] !== row + 1) throw new Error(`Pascal route order changed at row ${row + 1}: ${values[0]}`);
  return values;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let instance;
  let heapTop = 8 * 1024 * 1024;
  const allocations = new Map();
  const malloc = (size) => {
    const length = Math.max(1, Number(size) >>> 0);
    const pointer = heapTop;
    heapTop = (heapTop + length + 7) & ~7;
    if (heapTop > 15 * 1024 * 1024) return 0;
    allocations.set(pointer, length);
    return pointer;
  };
  const environment = new Proxy({}, {
    get: (_target, name) => {
      if (name === 'malloc') return malloc;
      if (name === 'free') return (pointer) => { allocations.delete(Number(pointer)); };
      if (name === 'realloc') return (pointer, size) => {
        pointer = Number(pointer);
        const length = Math.max(1, Number(size) >>> 0);
        if (!pointer) return malloc(length);
        const oldLength = allocations.get(pointer) || 0;
        if (length <= oldLength) {
          allocations.set(pointer, length);
          return pointer;
        }
        const nextPointer = malloc(length);
        if (!nextPointer) return 0;
        if (instance) {
          new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
        }
        return nextPointer;
      };
      return () => 0;
    }
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const result = instance.exports.run_pushable_touch_capture_checks();
  if (result !== 0) throw new Error(`Production pushable-touch capture returned ${result}`);
  const count = instance.exports.pushable_touch_output_count();
  if (count !== expected.length * stride) {
    throw new Error(`Production output has ${count} fields; expected ${expected.length * stride}`);
  }
  const ptr = instance.exports.pushable_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, ptr, count);
  let compared = 0;
  for (let row = 0; row < expected.length; row++) {
    for (let column = 0; column < stride; column++) {
      const expectedValue = expected[row][column];
      const actualValue = actual[row * stride + column];
      if (actualValue !== expectedValue) {
        throw new Error(`Pushable touch route ${row + 1} field ${labels[column]}: production ${actualValue} != compiled Pascal ${expectedValue}`);
      }
      compared++;
    }
  }
  console.log(`ElementPushableTouch: ${expected.length}/${expected.length} routes and ${compared}/${compared} direct fields match (tile state, delta, sound queue, ordered video writes)`);
})().catch((error) => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
