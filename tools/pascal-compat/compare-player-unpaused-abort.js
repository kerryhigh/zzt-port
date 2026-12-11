const fs = require('node:fs');

const pascalPath = process.argv[2];
const wasmPath = process.argv[3];
const worldPath = process.argv[4];
if (!pascalPath || !wasmPath || !worldPath) {
  throw new Error('Usage: compare-player-unpaused-abort.js <ABORTUP.OUT> <integrated_gameplay.wasm> <DEMO.ZZT>');
}

const names = [
  'exit requested', 'paused', 'key pressed', 'key buffer count', 'current tick',
  'current stat tick', 'tick duration', 'tick counter', 'current board',
  'return board', 'health', 'ammo', 'save flag', 'stat count', 'player x',
  'player y', 'player tile element', 'player tile color', 'sound blocking',
  'sound buffer position', 'sound buffer length', 'sound priority',
  'torch ticks after prompt', 'energizer ticks after prompt',
];
const expected = fs.readFileSync(pascalPath, 'ascii').trim().split(/\s+/).map(Number);
if (expected.length !== names.length || expected.some(value => !Number.isInteger(value))) {
  throw new Error(`Malformed Pascal unpaused abort capture: ${expected.length} fields, expected ${names.length}.`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let instance;
  let heapTop = 8 * 1024 * 1024;
  const allocations = new Map();
  const malloc = size => {
    const length = Math.max(1, Number(size) >>> 0);
    const pointer = heapTop;
    heapTop = (heapTop + length + 7) & ~7;
    if (heapTop > 15 * 1024 * 1024) return 0;
    allocations.set(pointer, length);
    return pointer;
  };
  const env = new Proxy({}, {
    get: (_target, name) => {
      if (name === 'malloc') return malloc;
      if (name === 'free') return pointer => { allocations.delete(Number(pointer)); };
      if (name === 'realloc') return (pointer, size) => {
        pointer = Number(pointer);
        const length = Math.max(1, Number(size) >>> 0);
        if (!pointer) return malloc(length);
        const oldLength = allocations.get(pointer) || 0;
        if (length <= oldLength) {
          allocations.set(pointer, length);
          return pointer;
        }
        const next = malloc(length);
        if (next && instance) new Uint8Array(instance.exports.memory.buffer).copyWithin(next, pointer, pointer + oldLength);
        return next;
      };
      return () => 0;
    },
  });
  instance = await WebAssembly.instantiate(module, { env });
  const world = fs.readFileSync(worldPath);
  const capacity = instance.exports.integrated_demo_world_bytes_capacity();
  if (world.length > capacity) throw new Error(`DEMO.ZZT exceeds production harness capacity: ${world.length}/${capacity}`);
  const worldPointer = instance.exports.integrated_demo_world_bytes_ptr();
  new Uint8Array(instance.exports.memory.buffer, worldPointer, world.length).set(world);

  const result = instance.exports.run_integrated_unpaused_end_play_check(world.length);
  if (result !== 0) throw new Error(`Production unpaused player-abort replay returned ${result}`);
  const count = instance.exports.integrated_unpaused_end_play_output_count();
  if (count !== expected.length) throw new Error(`Production unpaused abort emitted ${count} fields; expected ${expected.length}`);
  const pointer = instance.exports.integrated_unpaused_end_play_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, count);
  for (let field = 0; field < count; field++) {
    if (expected[field] !== actual[field]) {
      const from = Math.max(0, field - 2);
      const to = Math.min(count - 1, field + 2);
      const context = [];
      for (let near = from; near <= to; near++) {
        context.push({ field: names[near], pascal: expected[near], production: actual[near] });
      }
      throw new Error(`Unpaused player-abort first difference at field ${field} (${names[field]}): Pascal=${expected[field]}, production=${actual[field]}; nearby=${JSON.stringify(context)}`);
    }
  }
  console.log(`Unpaused player abort: actual Pascal GamePlayLoop and shared zoo_tick matched ${count}/${count} state fields; torch timer continued through the resolved prompt.`);
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
