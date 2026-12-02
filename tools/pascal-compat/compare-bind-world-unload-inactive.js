const fs = require('node:fs');

if (process.argv.length !== 6) {
  throw new Error('Usage: node compare-bind-world-unload-inactive.js first.out second.out UNMA.ZZT oop_movement.wasm');
}

const [firstPath, secondPath, worldPath, wasmPath] = process.argv.slice(2);
const fields = [
  'loaded board count', 'loaded current board', 'caller-owned ReturnBoardId',
  'loaded board 0 record length', 'loaded board 1 record length',
  'loaded board 0 buffer exists', 'loaded board 1 buffer exists',
  'reopened board 0 current id', 'ReturnBoardId after board change', 'board 0 stat count',
  'source x', 'source y', 'source cycle', 'source data position', 'source data length',
  'target x', 'target y', 'target cycle', 'target data position', 'target data length',
  'source/target logical alias', 'script byte 1', 'script byte 2', 'script byte 8',
  'script byte 10', 'script byte 17', 'script byte 18', 'script byte 22', 'script byte 23',
  'source tile element', 'source tile color', 'target tile element', 'target tile color',
  'board 0 name length', 'reopened board 1 current id', 'ReturnBoardId after second board change',
  'board 1 stat count', 'board 1 player x', 'board 1 player y', 'board 1 name length',
  'board 1 marker element', 'board 1 marker color',
];
if (fields.length !== 42) throw new Error(`Internal schema has ${fields.length} fields, expected 42`);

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
  if (!directA.bytes.equals(directB.bytes)) throw new Error('Two fresh Pascal inactive-board captures differ');
  const world = fs.readFileSync(worldPath);
  if (world.length === 0 || world.length > 32768) throw new Error(`Unexpected UNMA.ZZT size ${world.length}`);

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
  const fixturePointer = instance.exports.oop_bind_world_unload_inactive_fixture_ptr();
  new Uint8Array(instance.exports.memory.buffer, fixturePointer, world.length).set(world);
  const status = instance.exports.run_oop_bind_world_unload_inactive_checks(world.length);
  if (status !== 0) throw new Error(`Production inactive-board WorldUnload replay returned ${status}`);
  const pointer = instance.exports.oop_bind_world_unload_inactive_output_ptr();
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
  console.log(`Turbo Pascal vs production inactive-board WorldUnload: 2 fresh captures and Pascal-generated fixtures were byte-identical; ${fields.length}/${fields.length} fields matched through alias reload and board changes.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
