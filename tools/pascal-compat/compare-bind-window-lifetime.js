const fs = require('node:fs');

if (process.argv.length !== 5) {
  throw new Error('Usage: node compare-bind-window-lifetime.js BINDWLF1.OUT BINDWLF2.OUT oop_movement.wasm');
}

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
const fields = [
  'source allocation length', 'source #BIND cycle', 'window line count after append',
  'line 1 aliases source', 'line 1 length', 'line 1 first byte', 'line 1 last byte',
  'line 2 aliases source', 'line 2 length', 'line 2 first byte', 'line 2 last byte',
  'line 3 aliases source', 'line 3 length', 'line 3 first byte', 'line 3 last byte',
  'source raw length after append', 'source byte 1 after append', 'source byte 2 after append',
  'source byte 13 after append', 'source byte 48 after append',
  'window line count after free', 'source raw length after free', 'source byte 1 after free',
  'source byte 2 after free', 'source byte 13 after free', 'source byte 48 after free',
  'stat count after AddStat', 'new stat x', 'new stat y', 'new stat cycle', 'new stat data position',
  'new stat data length', 'new stat under element', 'new stat under color', 'new stat data non-null',
  'new stat data aliases source', 'new stat data aliases freed line 1',
  'new stat data aliases freed line 2', 'new stat data aliases freed line 3',
  'source raw length after AddStat', 'source byte 1 after AddStat', 'source byte 2 after AddStat',
  'source byte 13 after AddStat', 'source byte 48 after AddStat', 'new stat raw byte 0',
  'new stat raw byte 1', 'new stat raw byte 12', 'new stat raw byte 47', 'source #BIND cycle after AddStat',
];
const caseLengths = [50, 51];

function readCapture(path) {
  const bytes = fs.readFileSync(path);
  const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
  if (lines.length !== caseLengths.length) {
    throw new Error(`Expected ${caseLengths.length} capture rows in ${path}, found ${lines.length}`);
  }
  const values = lines.map((line, row) => {
    const parsed = line.trim().split(/\s+/).map(Number);
    if (parsed.length !== fields.length || parsed.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed row ${row + 1} in ${path}; expected ${fields.length} integers`);
    }
    if (parsed[0] !== caseLengths[row]) {
      throw new Error(`Unexpected source length in row ${row + 1} of ${path}: ${parsed[0]}`);
    }
    return parsed;
  });
  return { bytes, values };
}

(async () => {
  const direct = [readCapture(firstPath), readCapture(secondPath)];
  if (!direct[0].bytes.equals(direct[1].bytes)) {
    throw new Error('Two fresh Turbo Pascal BINDWLF sessions produced different capture bytes');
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
  const status = instance.exports.run_oop_bind_window_lifetime_checks();
  if (status !== 0) throw new Error(`Production BINDWLF capture returned ${status}`);
  const pointer = instance.exports.oop_bind_window_lifetime_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, fields.length * caseLengths.length);
  const expected = direct[0].values.flat();
  let matched = 0;
  const differences = [];
  for (let index = 0; index < expected.length; index++) {
    if (production[index] !== expected[index]) {
      const caseIndex = Math.floor(index / fields.length);
      const fieldIndex = index % fields.length;
      differences.push(`#BIND/TextWindow lifetime ${caseLengths[caseIndex]}-byte case, ${fields[fieldIndex]} differs: production ${production[index]}, Pascal ${expected[index]}`);
      continue;
    }
    matched++;
  }
  if (differences.length > 0) {
    console.error(`First divergence: ${differences[0]}`);
    for (const difference of differences.slice(1, 20)) console.error(`Additional divergence: ${difference}`);
    throw new Error(`${differences.length} field differences found; ${matched}/${expected.length} fields matched.`);
  }
  console.log(`Turbo Pascal versus production #BIND/TextWindow lifetime replay: 2/2 fresh Pascal captures are byte-identical; ${matched}/${expected.length} append, reverse-free, AddStat alias, and data fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
