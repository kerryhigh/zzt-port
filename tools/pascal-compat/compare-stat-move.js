import fs from 'node:fs';

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('usage: node compare-stat-move.js <pascal-1.out> <pascal-2.out> <oop_movement.wasm>');
}

function readCapture(path) {
  const tokens = fs.readFileSync(path, 'ascii').trim().split(/\s+/);
  if (tokens.shift() !== 'move') throw new Error(path + ': missing move header');
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(path + ': nonnumeric capture token ' + JSON.stringify(token));
    return Number(token);
  });
  if (values.length !== 69) throw new Error(path + ': expected 69 capture fields, got ' + values.length);
  return values;
}

const firstPascal = readCapture(firstPath);
const secondPascal = readCapture(secondPath);
if (firstPascal.some((value, index) => value !== secondPascal[index])) {
  const index = firstPascal.findIndex((value, i) => value !== secondPascal[i]);
  throw new Error('Fresh direct Pascal sessions differ at field ' + index + ': ' + firstPascal[index] + ' vs ' + secondPascal[index]);
}

const names = [];
for (let snapshot = 1; snapshot <= 3; snapshot++) {
  names.push('snapshot id', 'stat x', 'stat y', 'step x', 'step y', 'cycle',
    'follower', 'leader', 'under element', 'under color', 'data position', 'data length',
    'data present', 'script byte');
  for (let x = 10; x <= 13; x++) names.push('tile ' + x + ' element', 'tile ' + x + ' color');
  names.push('draw callback count');
}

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
const result = instance.exports.run_oop_stat_move_capture_checks();
if (result !== 0) throw new Error('Production MoveStat scenario returned ' + result);
const ptr = instance.exports.oop_stat_move_output_ptr() >>> 0;
const production = new Int16Array(instance.exports.memory.buffer, ptr, 69);
for (let index = 0; index < firstPascal.length; index++) {
  if (firstPascal[index] !== production[index]) {
    throw new Error('Direct Pascal/production mismatch at field ' + index + ' (' + names[index]
      + '): Pascal=' + firstPascal[index] + ' production=' + production[index]);
  }
}
console.log('Direct Pascal/production MoveStat comparison matched all 69 fields over three real MoveStat calls.');
console.log('Coverage: empty-tile background handling, nonempty destination background preservation, under-tile restoration, stat/script fields, and draw callback count/order.');
