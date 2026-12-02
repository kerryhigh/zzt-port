const fs = require('node:fs');

if (process.argv.length !== 6) {
  throw new Error('Usage: node compare-bind-world-unload-multi.js first.out second.out UNML.ZZT oop_movement.wasm');
}

const [firstPath, secondPath, worldPath, wasmPath] = process.argv.slice(2);
const fields = [
  'live board stat count', 'source x', 'source y', 'source cycle', 'source data position',
  'source data length', 'shared-script alias before unload', 'alias data position', 'alias data length',
  'script byte 1', 'script byte 2', 'script byte 13', 'source tile element', 'source tile color',
  'alias tile element', 'alias tile color', 'live world board count', 'live current board',
  'live board 0 record length', 'live board 1 record length', 'live board 0 buffer exists',
  'live board 1 buffer exists', 'reloaded world board count', 'reloaded current board',
  'return board id', 'health', 'ammo', 'is save', 'reloaded stat count', 'player x', 'player y',
  'player cycle', 'player under element', 'player under color', 'player tile element',
  'player tile color', 'board name length', 'board name byte 1', 'board name byte 5',
  'board name byte 12', 'board message length', 'board max shots', 'board darkness',
  'board time limit', 'neighbor board 0', 'neighbor board 1', 'neighbor board 2', 'neighbor board 3',
  'reloaded board 0 record length', 'reloaded board 1 record length',
  'reloaded board 0 buffer exists', 'reloaded board 1 buffer exists',
  'active board marker element', 'active board marker color', 'board 0 after change current id',
  'board 0 stat count', 'board 0 player x', 'board 0 player y', 'board 0 name length',
  'board 0 message length', 'board 0 marker element', 'board 0 marker color',
  'board 1 after change current id', 'board 1 stat count', 'board 1 player x',
  'board 1 player y', 'board 1 name length', 'board 1 marker element', 'board 1 marker color',
];
if (fields.length !== 69) throw new Error(`Internal schema has ${fields.length} fields, expected 69`);

function readCapture(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter(Boolean);
  if (lines.length !== 1) throw new Error(`Expected one capture row in ${path}`);
  const values = lines[0].trim().split(/\s+/).map(Number);
  if (values.length !== fields.length || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed ${path}: expected ${fields.length} integer fields, found ${values.length}`);
  }
  return { bytes, values };
}

(async () => {
  const directA = readCapture(firstPath);
  const directB = readCapture(secondPath);
  if (!directA.bytes.equals(directB.bytes)) throw new Error('Two fresh Turbo Pascal multi-board captures differ');
  const world = fs.readFileSync(worldPath);
  if (world.length === 0 || world.length > 32768) throw new Error(`Unexpected UNML.ZZT size ${world.length}`);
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
  instance = await WebAssembly.instantiate(module, { env: environment });
  const fixturePointer = instance.exports.oop_bind_world_unload_multi_fixture_ptr();
  new Uint8Array(instance.exports.memory.buffer, fixturePointer, world.length).set(world);
  const status = instance.exports.run_oop_bind_world_unload_multi_checks(world.length);
  if (status !== 0) throw new Error(`Production multi-board WorldUnload replay returned ${status}`);
  const pointer = instance.exports.oop_bind_world_unload_multi_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, fields.length);
  const differences = [];
  for (let i = 0; i < fields.length; i++) {
    if (production[i] !== directA.values[i]) {
      differences.push(`${fields[i]}: Pascal ${directA.values[i]}, production ${production[i]}`);
    }
  }
  if (differences.length) {
    console.error(`First divergence: ${differences[0]}`);
    for (const item of differences.slice(1, 20)) console.error(`Additional divergence: ${item}`);
    throw new Error(`${differences.length} mismatches; ${fields.length - differences.length}/${fields.length} fields matched.`);
  }
  console.log(`Turbo Pascal vs production two-board WorldUnload: 2 fresh Pascal captures and fixtures were byte-identical; ${fields.length}/${fields.length} live-alias, reload, and subsequent board-change fields matched.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
