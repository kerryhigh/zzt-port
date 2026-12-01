const fs = require('node:fs');

const args = process.argv.slice(2);
if (![2, 3].includes(args.length) || args.some((value) => !value)) {
  throw new Error('Usage: node compare-oop-bind-order.js BINDORDR.OUT [BINDORDR2.OUT] oop_movement.wasm');
}

const repeatDirectPascal = args.length === 3;
const [firstPascalPath, secondPascalPath, wasmPath] = repeatDirectPascal
  ? args
  : [args[0], null, args[1]];
const statFields = [
  'x', 'y', 'step x', 'step y', 'cycle', 'p1', 'p2', 'p3', 'follower', 'leader',
  'under element', 'under color', 'data position', 'data length',
];
const aliases = [
  'stat 1 data aliases original target',
  'stat 2 data aliases original target',
  'target stat retains original data',
  'bound sources alias each other',
  'first stale source retains original allocation',
  'second stale source retains original allocation',
  'first stale source aliases first replacement',
  'second stale source aliases second replacement',
  'replacement allocations are distinct',
];
const fieldNames = ['stat count'];
for (let statId = 1; statId <= 7; statId++) {
  fieldNames.push(...statFields.map((field) => `stat ${statId} ${field}`));
}
fieldNames.push(...aliases, 'replacement 1 tile element', 'replacement 1 tile color',
  'replacement 2 tile element', 'replacement 2 tile color');
for (let statId = 1; statId <= 7; statId++) {
  fieldNames.push(...Array.from({ length: 27 }, (_, index) => `stat ${statId} script byte ${index + 1}`));
}
const fieldsPerCapture = fieldNames.length;
if (fieldsPerCapture !== 301) throw new Error(`Internal BINDORDR capture schema has ${fieldsPerCapture} fields, expected 301`);

function readPascal(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (lines.length !== 5
    || lines[0] !== 'started'
    || lines[1] !== 'bound'
    || lines[2] !== 'reuse 1 0 0 1'
    || lines[3] !== 'followers 7 8') {
    throw new Error(`Unexpected Turbo Pascal BINDORDR trace in ${path}: ${lines.join(' | ')}`);
  }
  const tokens = lines[4].trim().split(/\s+/);
  if (tokens[0] !== 'capture') throw new Error(`Missing BINDORDR capture row in ${path}`);
  const values = tokens.slice(1).map(Number);
  if (values.length !== fieldsPerCapture || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed BINDORDR capture in ${path}: expected ${fieldsPerCapture} integers, got ${values.length}`);
  }
  if (values[0] !== 7) throw new Error(`Unexpected BINDORDR stat count in ${path}: ${values[0]}`);
  if (values.slice(99, 108).some((value) => value !== 0 && value !== 1)) {
    throw new Error(`Malformed BINDORDR pointer-alias flags in ${path}`);
  }
  return { bytes, values };
}

const directRuns = [readPascal(firstPascalPath)];
if (repeatDirectPascal) directRuns.push(readPascal(secondPascalPath));
if (repeatDirectPascal && !directRuns[0].bytes.equals(directRuns[1].bytes)) {
  throw new Error('The two fresh Turbo Pascal BINDORDR sessions produced different output bytes');
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let comparedFields = 0;
  for (let runIndex = 0; runIndex < directRuns.length; runIndex++) {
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
    const status = instance.exports.run_oop_bind_reuse_addstat_checks();
    if (status !== 0) throw new Error(`Production BIND reuse-order capture returned ${status} for Pascal run ${runIndex + 1}`);
    const pointer = instance.exports.oop_bind_order_output_ptr();
    const production = new Int16Array(instance.exports.memory.buffer, pointer, fieldsPerCapture);
    const expected = directRuns[runIndex].values;
    for (let fieldIndex = 0; fieldIndex < fieldsPerCapture; fieldIndex++) {
      if (production[fieldIndex] !== expected[fieldIndex]) {
        throw new Error(`BINDORDR run ${runIndex + 1}, ${fieldNames[fieldIndex]} differs: production ${production[fieldIndex]}, Turbo Pascal ${expected[fieldIndex]}`);
      }
      comparedFields++;
    }
  }

  const repeatSummary = repeatDirectPascal ? 'two fresh direct sessions are byte-identical; ' : '';
  console.log(`Turbo Pascal versus production #BIND FIFO reuse order: ${repeatSummary}${directRuns.length}/${directRuns.length} trace(s) and ${comparedFields}/${comparedFields} stat, alias, tile, and script-byte fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
