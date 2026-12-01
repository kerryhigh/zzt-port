const fs = require('node:fs');

const args = process.argv.slice(2);
const repeatDirectPascal = args.length === 3;
const [firstPascalPath, secondPascalPath, wasmPath] = repeatDirectPascal
  ? args
  : [args[0], null, args[1]];
if (![2, 3].includes(args.length) || !firstPascalPath || !wasmPath || (repeatDirectPascal && !secondPascalPath)) {
  throw new Error('Usage: node compare-oop-bind-reuse.js BINDREUS1.OUT [BINDREUS2.OUT] oop_movement.wasm');
}

const statFields = [
  'x', 'y', 'step x', 'step y', 'cycle', 'p1', 'p2', 'p3', 'follower', 'leader',
  'under element', 'under color', 'data position', 'data length',
];
const aliases = [
  'bound source points to target',
  'bound source aliases target stat',
  'stale source alias still points to released block',
  'AddStat allocation reused released block',
  'stale alias and new stat expose same allocation',
];
const fieldNames = ['stat count'];
for (let statId = 1; statId <= 4; statId++) {
  fieldNames.push(...statFields.map((field) => `stat ${statId} ${field}`));
}
fieldNames.push(...aliases, 'AddStat tile element', 'AddStat tile color');
for (let statId = 1; statId <= 4; statId++) {
  fieldNames.push(...Array.from({ length: 27 }, (_, index) => `stat ${statId} data byte ${index + 1}`));
}
const fieldsPerCapture = fieldNames.length;
if (fieldsPerCapture !== 172) throw new Error(`Internal BIND capture schema has ${fieldsPerCapture} fields, expected 172`);

function readPascal(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (lines.length !== 5
    || lines[0] !== 'started'
    || lines[1] !== 'bound'
    || !['reused 1', 'reused 0'].includes(lines[2])
    || !['follower 7', 'follower skipped'].includes(lines[3])) {
    throw new Error(`Unexpected Turbo Pascal BINDREUS trace in ${path}: ${lines.join(' | ')}`);
  }
  if ((lines[2] === 'reused 1') !== (lines[3] === 'follower 7')) {
    throw new Error(`BINDREUS reuse/follower routes disagree in ${path}: ${lines[2]} / ${lines[3]}`);
  }
  const tokens = lines[4].trim().split(/\s+/);
  if (tokens[0] !== 'capture') throw new Error(`Missing BINDREUS capture row in ${path}`);
  const values = tokens.slice(1).map(Number);
  if (values.length !== fieldsPerCapture || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed BINDREUS capture in ${path}: expected ${fieldsPerCapture} integers, got ${values.length}`);
  }
  if (values[0] !== 4 || values[57] !== 1 || values[58] !== 1 || values[59] !== 1) {
    throw new Error(`Unexpected BINDREUS stat count or source/target alias graph in ${path}`);
  }
  if ((lines[2] === 'reused 1') !== (values[60] === 1 && values[61] === 1)) {
    throw new Error(`BINDREUS allocation result differs from the captured alias graph in ${path}`);
  }
  return { bytes, lines, values };
}

const directRuns = [readPascal(firstPascalPath)];
if (repeatDirectPascal) directRuns.push(readPascal(secondPascalPath));
if (repeatDirectPascal && !directRuns[0].bytes.equals(directRuns[1].bytes)) {
  throw new Error('The two fresh Turbo Pascal BINDREUS sessions produced different output bytes');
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
    const status = instance.exports.run_oop_bind_alias_reuse_capture_checks();
    if (status !== 0) throw new Error(`Production BIND alias/AddStat capture returned ${status} for Pascal run ${runIndex + 1}`);
    const pointer = instance.exports.oop_bind_alias_reuse_output_ptr();
    const production = new Int16Array(instance.exports.memory.buffer, pointer, fieldsPerCapture);
    const expected = directRuns[runIndex].values;
    for (let fieldIndex = 0; fieldIndex < fieldsPerCapture; fieldIndex++) {
      if (production[fieldIndex] !== expected[fieldIndex]) {
        throw new Error(`BIND alias/AddStat run ${runIndex + 1}, ${fieldNames[fieldIndex]} differs: production ${production[fieldIndex]}, Turbo Pascal ${expected[fieldIndex]}`);
      }
      comparedFields++;
    }
  }

  const repeatSummary = repeatDirectPascal ? 'two fresh direct sessions are byte-identical; ' : '';
  console.log(`Turbo Pascal versus production #BIND alias/AddStat: ${repeatSummary}${directRuns.length}/${directRuns.length} allocation traces and ${comparedFields}/${comparedFields} stat, alias, tile, and script-byte fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
