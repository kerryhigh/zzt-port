import fs from 'node:fs';

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('usage: node compare-stat-prepare.js <pascal-1.out> <pascal-2.out> <oop_movement.wasm>');
}

function readCapture(path) {
  const tokens = fs.readFileSync(path, 'ascii').trim().split(/\s+/);
  if (tokens.shift() !== 'prepare') throw new Error(path + ': missing prepare header');
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(path + ': nonnumeric capture token ' + JSON.stringify(token));
    return Number(token);
  });
  if (values.length !== 100) throw new Error(path + ': expected 100 capture fields, got ' + values.length);
  return values;
}

const firstPascal = readCapture(firstPath);
const secondPascal = readCapture(secondPath);
if (firstPascal.some((value, index) => value !== secondPascal[index])) {
  const index = firstPascal.findIndex((value, i) => value !== secondPascal[i]);
  throw new Error('Fresh direct Pascal sessions differ at field ' + index + ': ' + firstPascal[index] + ' vs ' + secondPascal[index]);
}

const names = [];
let cursor = 0;
const expectedCellWriteCounts = [1, 2, 1, 1];
for (let scenario = 1; scenario <= 4; scenario++) {
  names.push('scenario id', 'placement result', 'stat count', 'current stat tick', 'tile element',
    'tile color', 'draw callback count', 'stat 1 x', 'stat 1 y', 'stat 1 follower', 'stat 1 leader');
  const eventCount = firstPascal[cursor + 11];
  if (eventCount !== expectedCellWriteCounts[scenario - 1]) {
    throw new Error('Scenario ' + scenario + ' expected ' + expectedCellWriteCounts[scenario - 1]
      + ' ordered cell writes, got ' + eventCount);
  }
  names.push('scenario ' + scenario + ' ordered cell-write count');
  for (let event = 0; event < eventCount; event++) {
    names.push('scenario ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('scenario ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('scenario ' + scenario + ' draw ' + (event + 1) + ' DOS attribute');
    names.push('scenario ' + scenario + ' draw ' + (event + 1) + ' CP437 byte');
  }
  cursor += 12 + eventCount * 4;
}
const aliasFields = [
  'alias scenario id', 'placement result', 'stat count after prepare', 'current stat tick after prepare',
  'prepared tile element', 'prepared tile color', 'draw callbacks after prepare', 'survivor x after prepare',
  'survivor y after prepare', 'survivor script length after prepare', 'survivor retains original script after prepare',
  'survivor script byte after prepare', 'stat count after replacement', 'current stat tick after replacement',
  'draw callbacks after replacement', 'survivor retains original script after replacement',
  'survivor script length after replacement', 'survivor script byte after replacement', 'replacement x',
  'replacement y', 'replacement aliases original script', 'replacement script length', 'replacement script byte'];
names.push(...aliasFields.slice(0, 12));
const aliasEventCount = firstPascal[cursor + 12];
if (aliasEventCount !== 2) throw new Error('Aliased-script placement expected two ordered cell writes, got ' + aliasEventCount);
names.push('aliased-script placement ordered cell-write count');
for (let event = 0; event < aliasEventCount; event++) {
  names.push('aliased-script placement draw ' + (event + 1) + ' x');
  names.push('aliased-script placement draw ' + (event + 1) + ' y');
  names.push('aliased-script placement draw ' + (event + 1) + ' DOS attribute');
  names.push('aliased-script placement draw ' + (event + 1) + ' CP437 byte');
}
cursor += 13 + aliasEventCount * 4;
names.push(...aliasFields.slice(12));
cursor += aliasFields.length - 12;
if (cursor !== firstPascal.length) {
  throw new Error('Unexpected trailing placement capture fields: parsed ' + cursor + ' of ' + firstPascal.length);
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
const result = instance.exports.run_oop_board_prepare_capture_checks();
if (result !== 0) throw new Error('Production BoardPrepareTileForPlacement scenario returned ' + result);
const ptr = instance.exports.oop_board_prepare_output_ptr() >>> 0;
const production = new Int16Array(instance.exports.memory.buffer, ptr, 100);
for (let index = 0; index < firstPascal.length; index++) {
  if (firstPascal[index] !== production[index]) {
    const first = Math.max(0, index - 3);
    const last = Math.min(firstPascal.length, index + 6);
    const context = [];
    for (let field = first; field < last; field++) {
      context.push({ field, name: names[field], pascal: firstPascal[field], production: production[field] });
    }
    throw new Error('Direct Pascal/production mismatch at field ' + index + ' (' + names[index]
      + '): Pascal=' + firstPascal[index] + ' production=' + production[index]
      + '; context=' + JSON.stringify(context));
  }
}
console.log('Direct Pascal/production BoardPrepareTileForPlacement comparison matched all 100 fields over five real calls and seven ordered cell writes.');
console.log('Coverage: exact ordered video coordinates, DOS attributes, and CP437 bytes for player refusal, nested stat removal and outer redraw, solid clearing, placeable water preservation, and zero-length aliased-script removal.');
