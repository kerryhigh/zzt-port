const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-stat-heap-growth.js STATGROW.OUT oop_movement.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const line = lines.find((item) => item.startsWith('stat-heap-growth '));
if (!line) throw new Error('Turbo Pascal stat heap growth output is missing its capture row');
const expected = line.trim().split(/\s+/).slice(1).map(Number);
const scriptLength = 120;
const fieldsPerStat = 6 + scriptLength;
const expectedLength = 1 + 3 * fieldsPerStat + 3;
if (expected.length !== expectedLength || expected.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed Turbo Pascal stat heap growth row: expected ${expectedLength} fields, got ${expected.length}`);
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
        const nextPointer = malloc(length);
        if (!nextPointer) return 0;
        if (instance) {
          new Uint8Array(instance.exports.memory.buffer)
            .copyWithin(nextPointer, pointer, pointer + oldLength);
        }
        return nextPointer;
      };
      return () => 0;
    }
  });
  instance = await WebAssembly.instantiate(module, { env });
  const status = instance.exports.run_stat_heap_growth_capture_checks();
  if (status !== 0) throw new Error(`Production stat heap growth capture returned ${status}`);
  const outputPointer = instance.exports.stat_heap_growth_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, outputPointer, expected.length);
  for (let index = 0; index < expected.length; index++) {
    if (actual[index] !== expected[index]) {
      const name = index === 0 ? 'stat count' : `capture field ${index + 1}`;
      throw new Error(`Stat heap growth ${name} differs: production=${actual[index]}, Turbo Pascal=${expected[index]}`);
    }
  }
  console.log(`Turbo Pascal versus production AddStat heap-growth/aliased-template capture: ${expected.length}/${expected.length} fields match across three 120-byte scripts, including the pre-growth source copied during the 256-byte heap expansion.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
