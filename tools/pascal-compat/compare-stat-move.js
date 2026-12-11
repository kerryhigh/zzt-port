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
  if (values.length < 70 || values[69] !== 4) {
    throw new Error(path + ': expected the 69-field base plus four player-movement cases, got ' + values.length + ' fields');
  }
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
names.push('player-movement case count');
const caseFields = [
  'case id', 'old x', 'old y', 'new x', 'new y', 'stat x', 'stat y',
  'under element', 'under color', 'old tile element', 'old tile color',
  'new tile element', 'new tile color', 'dark board', 'torch ticks',
  'draw callback count', 'ordered cell-write count',
];
let cursor = 70;
for (let scenario = 1; scenario <= 4; scenario++) {
  for (const field of caseFields) names.push('player scenario ' + scenario + ' ' + field);
  const eventCount = firstPascal[cursor + 16];
  if (!Number.isInteger(eventCount) || eventCount < 0 || cursor + 17 + eventCount * 4 > firstPascal.length) {
    throw new Error('Malformed ordered cell-write list for player scenario ' + scenario);
  }
  for (let event = 0; event < eventCount; event++) {
    names.push('player scenario ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('player scenario ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('player scenario ' + scenario + ' draw ' + (event + 1) + ' color');
    names.push('player scenario ' + scenario + ' draw ' + (event + 1) + ' character');
  }
  cursor += 17 + eventCount * 4;
}
if (firstPascal[cursor++] !== -606) {
  throw new Error('Missing inactive StatMove compatibility marker');
}
const inactiveCaseCount = firstPascal[cursor++];
if (inactiveCaseCount !== 3) throw new Error('Expected three inactive StatMove cases');
names.push('inactive StatMove marker', 'inactive StatMove case count');
const inactiveFields = [
  'case id', 'stat id', 'stat count', 'old x', 'old y', 'new x', 'new y',
  'stat x', 'stat y', 'step x', 'step y', 'cycle', 'follower', 'leader',
  'under element', 'under color', 'data position', 'data length', 'data present',
  'script byte', 'old tile element', 'old tile color', 'new tile element',
  'new tile color', 'draw callback count', 'ordered cell-write count',
];
for (let scenario = 1; scenario <= inactiveCaseCount; scenario++) {
  for (const field of inactiveFields) names.push('inactive StatMove ' + scenario + ' ' + field);
  const eventCount = firstPascal[cursor + 25];
  if (!Number.isInteger(eventCount) || eventCount < 0 || cursor + 26 + eventCount * 4 > firstPascal.length) {
    throw new Error('Malformed inactive StatMove draw list for case ' + scenario);
  }
  for (let event = 0; event < eventCount; event++) {
    names.push('inactive StatMove ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('inactive StatMove ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('inactive StatMove ' + scenario + ' draw ' + (event + 1) + ' color');
    names.push('inactive StatMove ' + scenario + ' draw ' + (event + 1) + ' character');
  }
  cursor += 26 + eventCount * 4;
}
if (firstPascal[cursor++] !== -707) {
  throw new Error('Missing inactive RemoveStat compatibility marker');
}
const inactiveRemoveCount = firstPascal[cursor++];
if (inactiveRemoveCount !== 2) throw new Error('Expected two inactive RemoveStat cases');
names.push('inactive RemoveStat marker', 'inactive RemoveStat case count');
const inactiveRemoveFields = [
  'case id', 'stat id', 'stat count', 'current stat tick',
  'active stat follower', 'active stat leader',
  'removed slot x', 'removed slot y', 'removed slot step x', 'removed slot step y',
  'removed slot cycle', 'removed slot follower', 'removed slot leader',
  'removed slot under element', 'removed slot under color',
  'removed slot data position', 'removed slot data length', 'removed slot data present',
  'restored tile element', 'restored tile color', 'draw callback count', 'ordered cell-write count',
];
for (let scenario = 1; scenario <= inactiveRemoveCount; scenario++) {
  for (const field of inactiveRemoveFields) names.push('inactive RemoveStat ' + scenario + ' ' + field);
  const eventCount = firstPascal[cursor + 21];
  if (!Number.isInteger(eventCount) || eventCount < 0 || cursor + 22 + eventCount * 4 > firstPascal.length) {
    throw new Error('Malformed inactive RemoveStat draw list');
  }
  for (let event = 0; event < eventCount; event++) {
    names.push('inactive RemoveStat ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('inactive RemoveStat ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('inactive RemoveStat ' + scenario + ' draw ' + (event + 1) + ' color');
    names.push('inactive RemoveStat ' + scenario + ' draw ' + (event + 1) + ' character');
  }
  cursor += 22 + eventCount * 4;
}
if (firstPascal[cursor++] !== -808) {
  throw new Error('Missing inactive RemoveStat/reuse compatibility marker');
}
const inactiveRemoveReuseCount = firstPascal[cursor++];
if (inactiveRemoveReuseCount !== 1) throw new Error('Expected one inactive RemoveStat/reuse case');
names.push('inactive RemoveStat/reuse marker', 'inactive RemoveStat/reuse case count');
const inactiveRemoveReuseFields = [
  'case id', 'stat id', 'stat count after remove', 'tick after remove',
  'removed slot data length', 'removed slot data present',
  'stat count after replacement AddStat', 'replacement data length',
  'replacement data present', 'replacement script byte',
  'freed block reused by replacement stat',
  'restored fringe tile element', 'restored fringe tile color',
  'replacement tile element', 'replacement tile color',
  'draw callback count', 'ordered cell-write count',
];
for (let scenario = 1; scenario <= inactiveRemoveReuseCount; scenario++) {
  for (const field of inactiveRemoveReuseFields) names.push('inactive RemoveStat/reuse ' + scenario + ' ' + field);
  const eventCount = firstPascal[cursor + 16];
  if (!Number.isInteger(eventCount) || eventCount < 0 || cursor + 17 + eventCount * 4 > firstPascal.length) {
    throw new Error('Malformed inactive RemoveStat/reuse draw list');
  }
  for (let event = 0; event < eventCount; event++) {
    names.push('inactive RemoveStat/reuse ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('inactive RemoveStat/reuse ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('inactive RemoveStat/reuse ' + scenario + ' draw ' + (event + 1) + ' color');
    names.push('inactive RemoveStat/reuse ' + scenario + ' draw ' + (event + 1) + ' character');
  }
  cursor += 17 + eventCount * 4;
}
if (firstPascal[cursor++] !== -809) {
  throw new Error('Missing inactive RemoveStat/active-alias compatibility marker');
}
const inactiveRemoveAliasCount = firstPascal[cursor++];
if (inactiveRemoveAliasCount !== 1) throw new Error('Expected one inactive RemoveStat/active-alias case');
names.push('inactive RemoveStat/active-alias marker', 'inactive RemoveStat/active-alias case count');
const inactiveRemoveAliasFields = [
  'case id', 'stat id', 'stat count after remove', 'tick after remove',
  'removed slot data length', 'removed slot data present', 'retained aliased byte after remove',
  'stat count after replacement AddStat', 'replacement data length',
  'replacement data present', 'replacement script byte',
  'freed block reused despite active alias',
  'restored fringe tile element', 'restored fringe tile color',
  'replacement tile element', 'replacement tile color',
  'draw callback count', 'ordered cell-write count',
];
for (let scenario = 1; scenario <= inactiveRemoveAliasCount; scenario++) {
  for (const field of inactiveRemoveAliasFields) names.push('inactive RemoveStat/active-alias ' + scenario + ' ' + field);
  const eventCount = firstPascal[cursor + 17];
  if (!Number.isInteger(eventCount) || eventCount < 0 || cursor + 18 + eventCount * 4 > firstPascal.length) {
    throw new Error('Malformed inactive RemoveStat/active-alias draw list');
  }
  for (let event = 0; event < eventCount; event++) {
    names.push('inactive RemoveStat/active-alias ' + scenario + ' draw ' + (event + 1) + ' x');
    names.push('inactive RemoveStat/active-alias ' + scenario + ' draw ' + (event + 1) + ' y');
    names.push('inactive RemoveStat/active-alias ' + scenario + ' draw ' + (event + 1) + ' color');
    names.push('inactive RemoveStat/active-alias ' + scenario + ' draw ' + (event + 1) + ' character');
  }
  cursor += 18 + eventCount * 4;
}
if (cursor !== firstPascal.length) {
  throw new Error('Unexpected trailing stat capture fields: parsed ' + cursor + ' of ' + firstPascal.length);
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
const outputCount = instance.exports.oop_stat_move_output_count() >>> 0;
const production = new Int16Array(instance.exports.memory.buffer, ptr, outputCount);
for (let index = 0; index < Math.min(firstPascal.length, outputCount); index++) {
  if (firstPascal[index] !== production[index]) {
    const first = Math.max(0, index - 3);
    const last = Math.min(firstPascal.length, index + 5);
    const context = [];
    for (let field = first; field < last; field++) {
      context.push({ field, name: names[field], pascal: firstPascal[field], production: production[field] });
    }
    throw new Error('Direct Pascal/production mismatch at field ' + index + ' (' + names[index]
      + '): Pascal=' + firstPascal[index] + ' production=' + production[index]
      + '; context=' + JSON.stringify(context));
  }
}
if (outputCount !== firstPascal.length) {
  const index = Math.min(firstPascal.length, outputCount);
  throw new Error('Stat output length differs after matching ' + index + ' fields: Pascal='
    + firstPascal.length + ' production=' + outputCount + '; next field='
    + (names[index] || '<unnamed>') + '; Pascal=' + (firstPascal[index] ?? '<end>')
    + ' production=' + (production[index] ?? '<end>'));
}
console.log('Direct Pascal/production stat comparison matched ' + outputCount + ' fields, including MoveStat redraw and inactive-slot paths plus inactive-slot RemoveStat.');
console.log('Coverage: object movement across empty/nonempty tiles; adjacent player movement on dark boards with active and expired torches; non-adjacent edge-to-edge dark movement; ordinary lit-board movement; allocated inactive stat slots; legal outer tile-array fringe; inactive-slot removal at IDs 2 and 151, including fringe tile (61,26), stat links, tick index, tile restoration, non-empty script release, immediate AddStat block reuse, preservation of a block shared with an active stat, and ordered draw writes.');
