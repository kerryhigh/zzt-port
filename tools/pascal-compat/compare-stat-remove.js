import fs from 'node:fs';

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('usage: node compare-stat-remove.js <pascal-1.out> <pascal-2.out> <oop_movement.wasm>');
}

function readPascalCapture(path) {
  const tokens = fs.readFileSync(path, 'ascii').trim().split(/\s+/);
  if (tokens.shift() !== 'capture') throw new Error(path + ': missing capture header');
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(path + ': nonnumeric capture token ' + JSON.stringify(token));
    return Number(token);
  });
  if (values.length !== 95) throw new Error(path + ': expected 95 capture fields, got ' + values.length);
  return values;
}

const firstPascal = readPascalCapture(firstPath);
const secondPascal = readPascalCapture(secondPath);
if (firstPascal.some((value, index) => value !== secondPascal[index])) {
  const index = firstPascal.findIndex((value, i) => value !== secondPascal[i]);
  throw new Error('Fresh direct Pascal sessions differ at capture field ' + index + ': ' + firstPascal[index] + ' vs ' + secondPascal[index]);
}

const names = [
  'after first removal: stat count', 'current stat tick', 'surviving alias equals original block',
  'surviving alias data length', 'surviving alias data position', 'surviving script first byte',
  'first removed tile element', 'first removed tile color',
];
const statFields = ['x', 'y', 'step x', 'step y', 'cycle', 'follower', 'leader', 'data position', 'data length', 'data present'];
for (let stat = 1; stat <= 3; stat++) {
  for (const field of statFields) names.push('after first removal stat ' + stat + ' ' + field);
}
names.push('after final alias removal: stat count', 'current stat tick',
  'second removed tile element', 'second removed tile color');
for (let stat = 1; stat <= 2; stat++) {
  for (const field of statFields) names.push('after final alias removal stat ' + stat + ' ' + field);
}
names.push('after AddStat: stat count', 'current stat tick', 'new script reuses released block',
  'new script data length', 'new tile element', 'new tile color');
for (let index = 0; index < 27; index++) names.push('replacement script byte ' + (index + 1));
if (names.length !== 95) throw new Error('internal field-label count mismatch: ' + names.length);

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
      if (length <= oldLength) {
        allocations.set(pointer, length);
        return pointer;
      }
      const nextPointer = malloc(length);
      if (!nextPointer) return 0;
      if (instance) new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
      return nextPointer;
    };
    return () => 0;
  },
});
instance = new WebAssembly.Instance(module, { env });
const result = instance.exports.run_oop_stat_remove_alias_checks();
if (result !== 0) throw new Error('Production RemoveStat/AddStat scenario returned ' + result);
const ptr = instance.exports.oop_stat_remove_output_ptr() >>> 0;
const production = new Int16Array(instance.exports.memory.buffer, ptr, 95);
for (let index = 0; index < firstPascal.length; index++) {
  if (firstPascal[index] !== production[index]) {
    throw new Error('Direct Pascal/production mismatch at field ' + index + ' (' + names[index]
      + '): Pascal=' + firstPascal[index] + ' production=' + production[index]);
  }
}
console.log('Direct Pascal/production RemoveStat comparison matched all ' + firstPascal.length
  + ' fields across two byte-identical fresh Pascal sessions.');
console.log('Coverage: shared alias survives first removal; last alias removal restores tile and links; AddStat reuses released block and copies all 27 replacement bytes.');
