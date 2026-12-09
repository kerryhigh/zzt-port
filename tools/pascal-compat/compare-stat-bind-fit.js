const fs = require('node:fs');

const reverseReleaseOrder = process.argv[2] === '--reverse';
if ((!reverseReleaseOrder && process.argv.length !== 5)
  || (reverseReleaseOrder && process.argv.length !== 6)) {
  throw new Error('Usage: node compare-stat-bind-fit.js [--reverse] CAPTURE1.OUT CAPTURE2.OUT oop_movement.wasm');
}

const [firstPath, secondPath, wasmPath] = process.argv.slice(reverseReleaseOrder ? 3 : 2);
const fields = ['stat count'];
const statFields = ['x', 'y', 'cycle', 'data position', 'data length', 'under element', 'under color'];
for (let statId = 1; statId <= 4; statId++) {
  fields.push(...statFields.map((field) => `stat ${statId} ${field}`));
}
fields.push(
  'removed small block tile element', 'removed small block tile color',
  'removed large block tile element', 'removed large block tile color',
  'large replacement tile element', 'large replacement tile color',
  'small replacement tile element', 'small replacement tile color',
  'large request reuses original large block',
  'large request reuses original small block',
  'small request reuses original small block',
  'small request reuses original large block',
  'replacement allocations alias each other',
  'large request aliases live guard one',
  'small request aliases live guard one',
  'small request aliases live guard two',
  'stat one retains live guard one',
  'stat two retains live guard two',
  'large replacement first byte', 'small replacement first byte',
  'guard one first byte', 'guard two first byte',
);
if (fields.length !== 51) throw new Error(`Internal BINFIT schema has ${fields.length} fields, expected 51`);

function readCapture(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (lines.length !== 1) throw new Error(`Expected one BINFIT capture record in ${path}, got ${lines.length}`);
  const tokens = lines[0].trim().split(/\s+/);
  if (tokens[0] !== 'capture') throw new Error(`Missing BINFIT capture marker in ${path}`);
  const values = tokens.slice(1).map(Number);
  if (values.length !== fields.length || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed BINFIT capture in ${path}: expected ${fields.length} integer values, got ${values.length}`);
  }
  if (values[0] !== 4) throw new Error(`Expected four final stats in ${path}, got ${values[0]}`);
  const expected = new Map([
    [19, reverseReleaseOrder ? 20 : 40], // first replacement's requested length
    [26, reverseReleaseOrder ? 40 : 20], // second replacement's requested length
    [37, 1],  // larger request skips the 24-byte block and reuses the 48-byte block
    [38, 0],
    [39, 1],  // smaller request later reuses the still-free 24-byte block
    [40, 0],
    [41, 0],
    [42, 0],
    [43, 0],
    [44, 0],
    [45, 1],
    [46, 1],
  ]);
  for (const [index, value] of expected) {
    if (values[index] !== value) {
      throw new Error(`Pascal BINFIT expectation ${fields[index]} differs in ${path}: got ${values[index]}, expected ${value}`);
    }
  }
  return { bytes, values };
}

(async () => {
  const direct = [readCapture(firstPath), readCapture(secondPath)];
  if (!direct[0].bytes.equals(direct[1].bytes)) {
    throw new Error('Two fresh Turbo Pascal BINFIT sessions produced different capture bytes');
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
  const status = reverseReleaseOrder
    ? instance.exports.run_oop_bind_reverse_fit_checks()
    : instance.exports.run_oop_bind_fit_checks();
  if (status !== 0) throw new Error(`Production BINFIT capture returned ${status}`);
  const pointer = reverseReleaseOrder
    ? instance.exports.oop_bind_reverse_fit_output_ptr()
    : instance.exports.oop_bind_fit_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, fields.length);
  let matched = 0;
  for (let index = 0; index < fields.length; index++) {
    if (production[index] !== direct[0].values[index]) {
      throw new Error(`BINFIT ${fields[index]} differs: production ${production[index]}, Pascal ${direct[0].values[index]}`);
    }
    matched++;
  }
  const traceName = reverseReleaseOrder ? 'reverse-release-order fragmented' : 'fragmented';
  console.log(`Turbo Pascal versus production ${traceName} AddStat reuse: 2/2 fresh Pascal captures are byte-identical; ${matched}/${fields.length} stat, tile, reuse-identity, and script-byte fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
