const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-passage-touch.js PASSAGE.OUT oop_movement.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const line = lines.find(candidate => candidate.startsWith('passage '));
if (!line) throw new Error('Turbo Pascal PASSAGE.OUT is missing the touch-transition row');

const expected = line.match(/-?\d+/g)?.map(Number) ?? [];
if (expected.length !== 47) {
  throw new Error('Expected 47 numeric fields in the direct Pascal Passage row; got ' + expected.length + ': ' + line);
}
if (expected[16] !== 30 || expected.length !== 17 + expected[16]) {
  throw new Error('Unexpected direct Pascal Passage sound length: ' + expected[16]);
}

const names = [
  'current board', 'player x', 'player y', 'start x', 'start y',
  'spawn element', 'spawn color', 'first passage element', 'first passage color',
  'last passage element', 'last passage color', 'paused', 'board time seconds',
  'delta x', 'delta y', 'sound priority', 'sound length',
  ...Array.from({ length: 30 }, (_, index) => 'sound byte ' + (index + 1)),
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let instance;
  let heapTop = 8 * 1024 * 1024;
  const allocations = new Map();
  const malloc = size => {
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
      if (name === 'free') return pointer => { allocations.delete(Number(pointer)); };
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
  const status = instance.exports.run_passage_touch_capture_checks();
  if (status !== 0) throw new Error('Production Passage touch checks returned ' + status);

  const pointer = instance.exports.passage_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  for (let index = 0; index < expected.length; index++) {
    if (actual[index] !== expected[index]) {
      throw new Error('ElementPassageTouch ' + names[index] + ' differs: production=' + actual[index] + ', Turbo Pascal=' + expected[index]);
    }
  }
  console.log('Turbo Pascal versus production ElementPassageTouch: the direct PASSAGE probe matches 1/1 case and ' + expected.length + '/' + expected.length + ' board, transition, and sound fields.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
