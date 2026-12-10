const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-entry-push.js OOPBENT.OUT oop_movement.wasm');
}

const labels = [
  'slash entry pushes Boulder into open tile and moves object',
  'question entry pushes Boulder into open tile and moves object',
  'blocked slash entry retains object position and rewinds cursor',
  'blocked question entry retains object position and advances cursor',
  '#TRY pushes Boulder and moves object',
  'blocked #TRY push continues into same-line #CYCLE',
];
const fieldNames = [
  'case id', 'instruction cursor', 'stat count', 'object x', 'object y',
  'object DataPos', 'object cycle', 'object under element', 'object under color',
  'tile 10 element', 'tile 10 color', 'tile 11 element', 'tile 11 color',
  'tile 12 element', 'tile 12 color', 'tile 13 element', 'tile 13 color',
  'Boulder stat x', 'Boulder stat y', 'Boulder step x', 'Boulder step y',
  'Boulder cycle', 'Boulder DataPos', 'Boulder under element', 'Boulder under color',
];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
if (rows.length !== labels.length || rows.some((row, index) => row.length !== fieldNames.length || row[0] !== index + 1)) {
  throw new Error(`Expected ${labels.length} ${fieldNames.length}-field direct Pascal snapshots; found ${rows.length} rows.`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const { exports } = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 }),
  });
  const result = exports.run_oop_entry_push_capture_checks();
  if (result !== 0) throw new Error(`Production OOP entry-push capture returned ${result}.`);
  const pointer = exports.oop_entry_push_output_ptr();
  const production = new Int16Array(exports.memory.buffer, pointer, labels.length * fieldNames.length);
  let comparisons = 0;
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < fieldNames.length; field++) {
      comparisons++;
      const actual = production[row * fieldNames.length + field];
      const expected = rows[row][field];
      if (actual !== expected) {
        const start = row * fieldNames.length;
        throw new Error(`${labels[row]}: ${fieldNames[field]} differs: production ${actual}, compiled Pascal ${expected}; production=[${Array.from(production.subarray(start, start + fieldNames.length)).join(' ')}], Pascal=[${rows[row].join(' ')}]`);
      }
    }
  }

  const openTileBoulder = 24;
  const blockedTileSolid = 21;
  for (const row of [0, 1]) {
    const start = row * fieldNames.length;
    if (production[start + 3] !== 11 || production[start + 17] !== 12
        || production[start + 9] !== 0 || production[start + 11] !== 36
        || production[start + 13] !== openTileBoulder) {
      throw new Error(`${labels[row]} did not move the object and Boulder east: ${Array.from(production.subarray(start, start + fieldNames.length)).join(' ')}`);
    }
  }
  for (const row of [2, 3]) {
    const start = row * fieldNames.length;
    if (production[start + 3] !== 10 || production[start + 11] !== openTileBoulder
        || production[start + 13] !== blockedTileSolid) {
      throw new Error(`${labels[row]} changed the blocked arrangement: ${Array.from(production.subarray(start, start + fieldNames.length)).join(' ')}`);
    }
  }
  if (production[2 * fieldNames.length + 1] !== 0 || production[3 * fieldNames.length + 1] === 0) {
    throw new Error('Blocked slash/query cursor distinction was not preserved.');
  }

  const tryPush = 4 * fieldNames.length;
  if (production[tryPush + 3] !== 11 || production[tryPush + 17] !== 12
      || production[tryPush + 11] !== 36 || production[tryPush + 13] !== openTileBoulder) {
    throw new Error(`${labels[4]} did not move the object and Boulder east: ${Array.from(production.subarray(tryPush, tryPush + fieldNames.length)).join(' ')}`);
  }
  const blockedTryPush = 5 * fieldNames.length;
  if (production[blockedTryPush + 3] !== 10 || production[blockedTryPush + 17] !== 11
      || production[blockedTryPush + 13] !== blockedTileSolid || production[blockedTryPush + 6] !== 5) {
    throw new Error(`${labels[5]} failed blocked board or same-line continuation: ${Array.from(production.subarray(blockedTryPush, blockedTryPush + fieldNames.length)).join(' ')}`);
  }

  console.log(`OOP directional entry and #TRY push: ${labels.length}/${labels.length} direct compiled-Pascal cases match production across ${comparisons}/${comparisons} fields.`);
  labels.forEach((label, index) => {
    const start = index * fieldNames.length;
    console.log(`  ${index + 1}. ${label}: ${Array.from(production.subarray(start, start + fieldNames.length)).join(' ')}`);
  });
})().catch((error) => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
