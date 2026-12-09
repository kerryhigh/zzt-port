const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-element-move.js ELMOVE.OUT oop_movement.wasm');
}

const caseNames = ['stat-present', 'tile-only'];
const stride = 34;
const labels = [
  'case id', 'stat present', 'stat count', 'stat 0 x', 'stat 0 y', 'stat 1 x', 'stat 1 y',
  'stat 1 under element', 'stat 1 under color',
  ...Array.from({ length: 4 }, (_, i) => [`tile ${i + 10} element`, `tile ${i + 10} color`]).flat(),
  'draw count',
  ...Array.from({ length: 4 }, (_, i) => [`draw ${i + 1} x`, `draw ${i + 1} y`, `draw ${i + 1} color`, `draw ${i + 1} character`]).flat(),
];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== caseNames.length) {
  throw new Error(`Direct Pascal ElementMove output should contain ${caseNames.length} rows; got ${rows.length}`);
}

const expected = rows.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens.shift() !== 'element-move') throw new Error(`ElementMove row ${index + 1} has no header`);
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(`ElementMove row ${index + 1} has nonnumeric token ${JSON.stringify(token)}`);
    return Number(token);
  });
  if (values.length !== stride) throw new Error(`ElementMove row ${index + 1} has ${values.length} fields; expected ${stride}`);
  if (values[0] !== index + 1 || values[1] !== (index === 0 ? 1 : 0)) {
    throw new Error(`ElementMove row ${index + 1} did not capture its intended statId branch`);
  }
  return values;
});

(async () => {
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
        if (instance) {
          new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
        }
        return nextPointer;
      };
      return () => 0;
    }
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const status = instance.exports.run_element_move_capture_checks();
  if (status !== 0) throw new Error(`Production ElementMove capture returned ${status}`);
  const count = instance.exports.element_move_output_count();
  if (count !== stride * caseNames.length) throw new Error(`Production ElementMove capture has ${count} fields; expected ${stride * caseNames.length}`);
  const ptr = instance.exports.element_move_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, ptr, count);
  let fields = 0;
  for (let caseIndex = 0; caseIndex < caseNames.length; caseIndex++) {
    for (let field = 0; field < stride; field++) {
      const got = actual[caseIndex * stride + field];
      const want = expected[caseIndex][field];
      if (got !== want) {
        throw new Error(`${caseNames[caseIndex]} ${labels[field]} differs: production ${got}, Turbo Pascal ${want}`);
      }
      fields++;
    }
  }
  console.log(`Turbo Pascal versus production ElementMove: ${caseNames.length}/${caseNames.length} routes and ${fields}/${fields} state/draw fields match (stat-move and tile-copy branches).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
