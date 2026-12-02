const fs = require('node:fs');

if (process.argv.length !== 5) {
  throw new Error('Usage: node compare-stat-bind-repeat.js BINDRPT1.OUT BINDRPT2.OUT oop_movement.wasm');
}

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
const statFields = ['x', 'y', 'cycle', 'data position', 'data length', 'follower', 'leader', 'under element', 'under color'];
const bindFields = [
  'stat count', 'source position',
  ...Array.from({ length: 4 }, (_, index) => `stat ${index + 1} cycle`),
  ...Array.from({ length: 5 }, (_, index) => `stat ${index + 1} data length`),
  'source uses target two data', 'source uses target one data',
  'target one data identity', 'target one alias data identity',
  'target one and alias share data', 'target two data identity',
  ...Array.from({ length: 5 }, (_, index) => `stat ${index + 1} first data byte`),
];
const finalFields = [
  'stat count',
  ...Array.from({ length: 6 }, (_, index) => statFields.map((field) => `stat ${index + 1} ${field}`)).flat(),
  ...['10,10', '11,10', '12,10', '13,10', '14,10', '20,10'].flatMap((tile) => [`tile ${tile} element`, `tile ${tile} color`]),
  'source uses target two data', 'source uses target one data',
  'target one data identity', 'target one alias data identity', 'replacement uses target one data',
  'target one and alias share data', 'alias and replacement share data',
  'source and target two share data', 'replacement uses target two data',
  'replacement uses original source data', 'target one and replacement share data',
  ...[23, 12, 37, 23, 37, 37].flatMap((length, statIndex) =>
    Array.from({ length }, (_, byteIndex) => `stat ${statIndex + 1} script byte ${byteIndex}`)),
];

function parseDirect(path) {
  const bytes = fs.readFileSync(path);
  const rows = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (rows.length !== 2 || !rows[0].startsWith('bind ') || !rows[1].startsWith('final ')) {
    throw new Error(`Expected bind/final rows in ${path}`);
  }
  const values = rows.map((row) => row.trim().split(/\s+/).slice(1).map(Number));
  for (const [index, row] of values.entries()) {
    const fields = index === 0 ? bindFields : finalFields;
    if (row.length !== fields.length || row.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed ${index === 0 ? 'bind' : 'final'} row in ${path}: ${row.length} integers, expected ${fields.length}`);
    }
  }
  if (values[0][0] !== 5 || values[1][0] !== 6) throw new Error(`Unexpected stat counts in ${path}`);
  const expectedBind = new Map([
    [2, 7], [3, 4], [4, 4], [5, 4],
    [6, 23], [7, 12], [8, 37], [9, 23], [10, 37],
    [11, 1], [12, 0], [13, 1], [14, 1], [15, 1], [16, 1],
    [17, 64], [18, 64], [19, 64], [20, 64], [21, 64],
  ]);
  for (const [fieldIndex, expected] of expectedBind) {
    if (values[0][fieldIndex] !== expected) {
      throw new Error(`Direct Pascal #BIND-repeat expectation ${bindFields[fieldIndex]} differs in ${path}: got ${values[0][fieldIndex]}, expected ${expected}`);
    }
  }
  const relationStart = 67;
  const expectedRelations = [1, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1];
  for (let index = 0; index < expectedRelations.length; index++) {
    if (values[1][relationStart + index] !== expectedRelations[index]) {
      throw new Error(`Direct Pascal post-allocation relationship ${finalFields[relationStart + index]} differs in ${path}`);
    }
  }
  const dataStart = 78;
  const expectedScripts = [
    Buffer.from('@TARGET2\r#CYCLE 7\r#END\r', 'ascii'),
    Buffer.from('@GUARD\r#END\r', 'ascii'),
    Buffer.alloc(37, 'R'),
    Buffer.from('@TARGET2\r#CYCLE 7\r#END\r', 'ascii'),
    Buffer.alloc(37, 'R'),
    Buffer.alloc(37, 'R'),
  ];
  let offset = dataStart;
  expectedScripts.forEach((script, statIndex) => {
    for (let byteIndex = 0; byteIndex < script.length; byteIndex++, offset++) {
      if (values[1][offset] !== script[byteIndex]) {
        throw new Error(`Direct Pascal ${finalFields[offset]} differs in ${path}`);
      }
    }
  });
  return { bytes, values };
}

(async () => {
  const direct = [parseDirect(firstPath), parseDirect(secondPath)];
  if (!direct[0].bytes.equals(direct[1].bytes)) {
    throw new Error('Two fresh Turbo Pascal BINDRPT sessions produced different capture bytes');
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
  const status = instance.exports.run_oop_bind_repeat_checks();
  if (status !== 0) throw new Error(`Production BINDRPT capture returned ${status}`);
  const pointer = instance.exports.oop_bind_repeat_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, bindFields.length + finalFields.length);
  const directValues = [...direct[0].values[0], ...direct[0].values[1]];
  const fields = [...bindFields, ...finalFields];
  let matched = 0;
  for (let index = 0; index < fields.length; index++) {
    if (production[index] !== directValues[index]) {
      throw new Error(`#BIND repeat ${fields[index]} differs: production ${production[index]}, Pascal ${directValues[index]}`);
    }
    matched++;
  }
  console.log(`Turbo Pascal versus production repeated #BIND lifetime replay: 2/2 fresh Pascal captures are byte-identical; ${matched}/${fields.length} source-switch, alias, stat, tile, allocation-reuse, and script-byte fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
