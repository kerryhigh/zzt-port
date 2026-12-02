const fs = require('node:fs');

if (process.argv.length !== 6) {
  throw new Error('Usage: node compare-bind-world-unload.js first.out second.out UNLD.ZZT oop_movement.wasm');
}

const [firstPath, secondPath, worldPath, wasmPath] = process.argv.slice(2);
const fields = [
  'live board stat count', 'source x', 'source y', 'source cycle', 'source data position',
  'source data length', 'shared-script alias before unload', 'alias data position', 'alias data length',
  'script byte 1', 'script byte 2', 'script byte 13', 'source tile element', 'source tile color',
  'alias tile element', 'alias tile color',
  'loaded board count', 'loaded current board', 'return board id', 'loaded health', 'loaded ammo',
  'loaded IsSave', 'loaded stat count', 'player x', 'player y', 'player cycle', 'player under element',
  'player under color', 'player tile element', 'player tile color', 'board-name length',
  'board-name byte 1', 'board-name byte 5', 'board-name byte 12', 'board-message length',
  'board max shots', 'board darkness', 'board time limit', 'neighbor board 0', 'neighbor board 1',
  'neighbor board 2', 'neighbor board 3',
];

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
  if (!directA.bytes.equals(directB.bytes)) {
    throw new Error('Two fresh Turbo Pascal WorldUnload captures differ');
  }
  const world = fs.readFileSync(worldPath);
  if (world.length === 0 || world.length > 32768) throw new Error(`Unexpected UNLD.ZZT size ${world.length}`);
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
        return nextPointer;
      };
      return () => 0;
    },
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const fixturePointer = instance.exports.oop_bind_world_unload_fixture_ptr();
  new Uint8Array(instance.exports.memory.buffer, fixturePointer, world.length).set(world);
  const status = instance.exports.run_oop_bind_world_unload_checks(world.length);
  if (status !== 0) throw new Error(`Production WorldUnload replay returned ${status}`);
  const pointer = instance.exports.oop_bind_world_unload_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, fields.length);
  const expected = directA.values;
  const differences = [];
  for (let i = 0; i < fields.length; i++) {
    if (production[i] !== expected[i]) {
      differences.push(`${fields[i]}: Pascal ${expected[i]}, production ${production[i]}`);
    }
  }
  if (differences.length) {
    console.error(`First divergence: ${differences[0]}`);
    for (const item of differences.slice(1, 20)) console.error(`Additional divergence: ${item}`);
    throw new Error(`${differences.length} mismatches; ${fields.length - differences.length}/${fields.length} fields matched.`);
  }
  console.log(`Turbo Pascal vs production shared-script WorldUnload and valid reload: 2 fresh Pascal sessions were byte-identical; ${fields.length}/${fields.length} live alias and post-load fields matched.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
