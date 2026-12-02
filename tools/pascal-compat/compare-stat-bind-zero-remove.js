import fs from 'node:fs';

const [zeroFirstA, zeroFirstB, positiveFirstA, positiveFirstB, wasmPath] = process.argv.slice(2);
if (![zeroFirstA, zeroFirstB, positiveFirstA, positiveFirstB, wasmPath].every(Boolean)) {
  throw new Error('usage: node compare-stat-bind-zero-remove.js zero-1.out zero-2.out positive-1.out positive-2.out oop_movement.wasm');
}

function readRow(path, label, count) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter(Boolean);
  if (lines.length !== 1) throw new Error(`${path}: expected one output row`);
  const tokens = lines[0].trim().split(/\s+/);
  if (tokens.shift() !== label) throw new Error(`${path}: expected ${label} row`);
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(`${path}: invalid integer ${JSON.stringify(token)}`);
    return Number(token);
  });
  if (values.length !== count) throw new Error(`${path}: expected ${count} fields, got ${values.length}`);
  return { bytes, values };
}

const zeroA = readRow(zeroFirstA, 'ZERO', 17);
const zeroB = readRow(zeroFirstB, 'ZERO', 17);
const positiveA = readRow(positiveFirstA, 'POSITIVE', 26);
const positiveB = readRow(positiveFirstB, 'POSITIVE', 26);
if (!zeroA.bytes.equals(zeroB.bytes)) throw new Error('Fresh Pascal ZERO-first removal captures differ');
if (!positiveA.bytes.equals(positiveB.bytes)) throw new Error('Fresh Pascal POSITIVE-first removal captures differ');
const expected = [...zeroA.values, ...positiveA.values];
if (expected.length !== 43) throw new Error(`Internal output size ${expected.length}, expected 43`);

const names = [
  'ZERO scenario id', 'ZERO initial stat count', 'ZERO initial DataLen', 'positive initial DataLen',
  'ZERO pointer present', 'initial logical alias', 'initial script byte',
  'count after removing ZERO', 'tick after removing ZERO', 'survivor DataLen',
  'survivor still points to original block', 'survivor script byte',
  'count after adding R', 'survivor still points to original block after R',
  'R allocation aliases original block', 'survivor byte after R', 'R byte',
  'POSITIVE scenario id', 'POSITIVE initial stat count', 'ZERO initial DataLen', 'positive initial DataLen',
  'ZERO pointer present', 'initial logical alias', 'initial script byte',
  'count after removing positive stat', 'tick after removing positive stat', 'ZERO survivor DataLen',
  'ZERO survivor points to original block', 'ZERO survivor byte',
  'count after adding R', 'ZERO survivor points to original block after R',
  'R allocation aliases original block', 'ZERO byte after R', 'R byte',
  'count after removing ZERO', 'tick after removing ZERO', 'R survivor DataLen', 'R byte after removing ZERO',
  'count after adding S', 'R allocation identity preserved', 'S allocation aliases original block', 'R byte after S', 'S byte',
];

const module = new WebAssembly.Module(fs.readFileSync(wasmPath));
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
const env = new Proxy({}, {
  get: (_target, name) => {
    if (name === 'malloc') return malloc;
    if (name === 'free') return (pointer) => { allocations.delete(Number(pointer)); };
    if (name === 'realloc') return (pointer, size) => {
      pointer = Number(pointer);
      const length = Math.max(1, Number(size) >>> 0);
      if (!pointer) return malloc(length);
      const oldLength = allocations.get(pointer) || 0;
      if (length <= oldLength) { allocations.set(pointer, length); return pointer; }
      const nextPointer = malloc(length);
      if (!nextPointer) return 0;
      new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
      allocations.delete(pointer);
      return nextPointer;
    };
    return () => 0;
  },
});
instance = new WebAssembly.Instance(module, { env });
const result = instance.exports.run_oop_bind_zero_remove_checks();
if (result !== 0) throw new Error(`Production zero-length alias removal replay returned ${result}`);
const ptr = instance.exports.oop_bind_zero_remove_output_ptr() >>> 0;
const actual = new Int16Array(instance.exports.memory.buffer, ptr, 43);
const mismatches = [];
for (let i = 0; i < expected.length; i++) {
  if (actual[i] !== expected[i]) mismatches.push(`${names[i]}: Pascal ${expected[i]}, production ${actual[i]}`);
}
if (mismatches.length) {
  console.error(`First divergence: ${mismatches[0]}`);
  for (const item of mismatches.slice(1, 20)) console.error(`Additional divergence: ${item}`);
  throw new Error(`${mismatches.length} mismatches; ${43 - mismatches.length}/43 fields matched.`);
}
console.log('Turbo Pascal vs production zero-length alias removal: two fresh captures for each removal order were repeatable; 43/43 fields matched.');
