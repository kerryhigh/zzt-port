const fs = require('node:fs');

if (process.argv.length !== 5) {
  throw new Error('Usage: node compare-bind-window-allocation.js BINDWIN1.OUT BINDWIN2.OUT oop_movement.wasm');
}

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
const fields = [
  'source length',
  'TextWindow line aliases old block',
  'aliased short-string length',
  'aliased byte 1',
  'aliased byte 2',
  'aliased byte 13',
  'source object cycle',
];
const expectedCases = [
  [50, 0, 35, 66, 73, 35, 9],
  [51, 1, 50, 48, 49, 50, 9],
];

function parseDirect(path) {
  const bytes = fs.readFileSync(path);
  const rows = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (rows.length !== expectedCases.length) throw new Error(`Expected 2 rows in ${path}, found ${rows.length}`);
  const values = rows.map((row, rowIndex) => {
    const parsed = row.trim().split(/\s+/).map(Number);
    if (parsed.length !== fields.length || parsed.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed row ${rowIndex + 1} in ${path}`);
    }
    if (parsed.some((value, fieldIndex) => value !== expectedCases[rowIndex][fieldIndex])) {
      throw new Error(`Direct Pascal case ${rowIndex + 1} differs from its recorded expectation in ${path}: ${row}`);
    }
    return parsed;
  });
  return { bytes, values };
}

(async () => {
  const direct = [parseDirect(firstPath), parseDirect(secondPath)];
  if (!direct[0].bytes.equals(direct[1].bytes)) {
    throw new Error('Two fresh Turbo Pascal BINDWIN sessions produced different capture bytes');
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
  const status = instance.exports.run_oop_bind_text_window_reuse_checks();
  if (status !== 0) throw new Error(`Production BINDWIN capture returned ${status}`);
  const pointer = instance.exports.oop_bind_text_window_reuse_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, fields.length * expectedCases.length);
  const directValues = direct[0].values.flat();
  let matched = 0;
  for (let index = 0; index < directValues.length; index++) {
    if (production[index] !== directValues[index]) {
      const caseIndex = Math.floor(index / fields.length);
      const field = fields[index % fields.length];
      throw new Error(`#BIND/TextWindow ${expectedCases[caseIndex][0]}-byte case ${field} differs: production ${production[index]}, Pascal ${directValues[index]}`);
    }
    matched++;
  }
  console.log(`Turbo Pascal versus production #BIND/TextWindow allocation replay: 2/2 fresh Pascal captures are byte-identical; ${matched}/${directValues.length} alias, short-string, byte, and cycle fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
