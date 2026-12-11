const fs = require('node:fs');

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('Usage: node compare-stat-adjacent-free.js ADJFRE1.OUT ADJFRE2.OUT oop_movement.wasm');
}

const expected = [1, 2, 16, 75, 0, 0x12, 0, 0x23, 36, 0x0F, 20, 10, 4, 64, 0, 0x67,
  1, 0, 0, 82, 82, 75, 36, 0x0F, 0, 1];

function readCapture(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (lines.length !== 1) throw new Error('Expected one capture record in ' + path);
  const tokens = lines[0].trim().split(/\s+/);
  if (tokens[0] !== 'capture') throw new Error('Missing capture marker in ' + path);
  const values = tokens.slice(1).map(Number);
  if (values.length !== expected.length || values.some((value) => !Number.isInteger(value))) {
    throw new Error('Malformed capture in ' + path + ': got ' + values.length + ' fields');
  }
  for (let i = 0; i < expected.length; i++) {
    if (values[i] !== expected[i]) {
      throw new Error('Direct Pascal field ' + i + ' differs: got ' + values[i] + ', expected ' + expected[i]);
    }
  }
  return { bytes, values };
}

(async () => {
  const first = readCapture(firstPath);
  const second = readCapture(secondPath);
  if (!first.bytes.equals(second.bytes)) {
    throw new Error('Fresh direct Pascal adjacent-free captures differ byte-for-byte');
  }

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
  if (status !== 0) throw new Error('Production adjacent-free capture returned ' + status);
  const pointer = instance.exports.oop_stat_adjacent_free_output_ptr() >>> 0;
  const production = Array.from(new Int16Array(instance.exports.memory.buffer, pointer, expected.length));
  for (let i = 0; i < expected.length; i++) {
    if (production[i] !== first.values[i]) {
      throw new Error('Production field ' + i + ' differs: got ' + production[i] + ', Pascal ' + first.values[i]);
    }
  }
  process.stdout.write('Turbo Pascal versus production adjacent-free coalescing: 2/2 fresh Pascal sessions were byte-identical; 26/26 state and alias fields match. The 64-byte AddStat reused the first of two consecutive freed blocks.\n');
})().catch((error) => {
  process.stderr.write((error.stack || String(error)) + '\n');
  process.exitCode = 1;
});
