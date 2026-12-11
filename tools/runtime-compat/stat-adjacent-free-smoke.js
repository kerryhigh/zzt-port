const fs = require('node:fs');

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) throw new Error('Usage: node stat-adjacent-free-smoke.js oop_movement.wasm');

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
        new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
        return nextPointer;
      };
      return () => 0;
    },
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const status = instance.exports.run_oop_stat_adjacent_free_checks();
  const pointer = instance.exports.oop_stat_adjacent_free_output_ptr() >>> 0;
  const actual = Array.from(new Int16Array(instance.exports.memory.buffer, pointer, 26));
  const expected = [1, 2, 16, 75, 0, 0x12, 0, 0x23, 36, 0x0F, 20, 10, 4, 64, 0, 0x67,
    1, 0, 0, 82, 82, 75, 36, 0x0F, 0, 1];
  if (status !== 0 || actual.some((value, index) => value !== expected[index])) {
    throw new Error('Adjacent-free allocation state differs: ' + JSON.stringify({ status, actual, expected }));
  }
  process.stdout.write('Adjacent-free regression passed: RemoveStat coalesced two consecutive script blocks; a 64-byte AddStat reused the first block, and the keeper script and tiles remained correct.\n');
})().catch((error) => {
  process.stderr.write((error.stack || String(error)) + '\n');
  process.exitCode = 1;
});
