const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-terrain-touch.js TERRAIN.OUT oop_movement.wasm');
}

const output = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const cases = [
  { label: 'invisible', count: 15 },
  { label: 'forest-first', count: 12 },
  { label: 'forest-repeat', count: 11 },
  { label: 'fake-first', count: 10 },
  { label: 'fake-repeat', count: 9 },
  { label: 'water', count: 13 }
];
const names = {
  invisible: ['element','color','message length','stat count','timer x','timer y','timer p2','sound priority','sound length','sound byte 1','sound byte 2','sound byte 3','sound byte 4','delta x','delta y'],
  'forest-first': ['element','color','message length','message flag','stat count','timer p2','sound priority','sound length','sound byte 1','sound byte 2','delta x','delta y'],
  'forest-repeat': ['element','color','message length','message flag','stat count','sound priority','sound length','sound byte 1','sound byte 2','delta x','delta y'],
  'fake-first': ['element','color','message length','message flag','stat count','timer p2','sound priority','sound length','delta x','delta y'],
  'fake-repeat': ['element','color','message length','message flag','stat count','sound priority','sound length','delta x','delta y'],
  water: ['element','color','message length','stat count','timer p2','sound priority','sound length','sound byte 1','sound byte 2','sound byte 3','sound byte 4','delta x','delta y']
};

const expected = [];
for (const item of cases) {
  const line = output.find((candidate) => candidate.startsWith(`${item.label} `));
  if (!line) throw new Error(`Turbo Pascal terrain output is missing the ${item.label} row`);
  const fields = line.trim().split(/\s+/).slice(1).map(Number);
  if (fields.length !== item.count || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${item.label} row: expected ${item.count} fields, got ${fields.length}`);
  }
  expected.push(...fields);
}
if (expected.length !== 70) throw new Error(`Terrain field manifest should contain 70 fields, got ${expected.length}`);
const cellCases = [
  { label: 'invisible-cell' },
  { label: 'forest-first-cell' },
  { label: 'forest-repeat-cell' }
];
const expectedCells = cellCases.map((item) => {
  const line = output.find((candidate) => candidate.startsWith(`${item.label} `));
  if (!line) throw new Error(`Turbo Pascal terrain output is missing the ${item.label} row`);
  const fields = line.trim().split(/\s+/).slice(1).map(Number);
  if (fields.length !== 5 || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${item.label} row: expected five integer fields, got ${fields.length}`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_terrain_touch_capture_checks();
  if (status !== 0) throw new Error(`Production terrain-touch capture returned ${status}`);
  const pointer = instance.exports.terrain_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  let offset = 0;
  for (const item of cases) {
    for (let i = 0; i < item.count; i++, offset++) {
      if (actual[offset] !== expected[offset]) {
        throw new Error(`Terrain-touch ${item.label} ${names[item.label][i]} differs: production=${actual[offset]}, Turbo Pascal=${expected[offset]}`);
      }
    }
  }
  const cellPointer = instance.exports.terrain_touch_cell_output_ptr();
  const cellNames = ['matching-coordinate write count', 'video x', 'video y', 'DOS color attribute', 'CP437 character'];
  let cellFields = 0;
  for (let rowIndex = 0; rowIndex < expectedCells.length; rowIndex++) {
    const actualCell = new Int16Array(instance.exports.memory.buffer, cellPointer + rowIndex * 5 * 2, 5);
    for (let fieldIndex = 0; fieldIndex < 5; fieldIndex++) {
      if (actualCell[fieldIndex] !== expectedCells[rowIndex][fieldIndex]) {
        throw new Error(`Terrain-touch ${cellCases[rowIndex].label} ${cellNames[fieldIndex]} differs: production=${actualCell[fieldIndex]}, Turbo Pascal=${expectedCells[rowIndex][fieldIndex]}`);
      }
      cellFields++;
    }
  }
  console.log(`Turbo Pascal versus production terrain touch: 6/6 state/sound routes and 70/70 fields; invisible and forest first/repeat match 3/3 ordered cell writes and ${cellFields}/15 event fields (85/85 fields total).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
