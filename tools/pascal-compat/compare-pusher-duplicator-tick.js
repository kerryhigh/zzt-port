const fs = require('node:fs');

const [pascalPath, wasmPath, pascalCellPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
	throw new Error('Usage: node compare-pusher-duplicator-tick.js PUSHDUP.OUT oop_movement.wasm [PUSHCEL.OUT]');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const cases = [
  ...Array.from({ length: 8 }, (_, i) => ['dup-tick', i + 1]),
  ...Array.from({ length: 4 }, (_, i) => ['pusher-tick', i + 1]),
];
const fieldsPerCase = 69;
if (rows.length !== cases.length) {
  throw new Error(`Turbo Pascal Pusher/Duplicator probe should contain ${cases.length} cases; got ${rows.length}`);
}

const pascalValues = rows.map((row, index) => {
  const [label, ...rawFields] = row.trim().split(/\s+/);
  const values = rawFields.map(Number);
  const [expectedLabel, expectedId] = cases[index];
  if (label !== expectedLabel || values.length !== fieldsPerCase
    || values.some((value) => !Number.isInteger(value)) || values[0] !== expectedId) {
    throw new Error(`Malformed or out-of-order Turbo Pascal case ${index + 1}: ${row}`);
  }
  return values;
});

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
          new Uint8Array(instance.exports.memory.buffer)
            .copyWithin(nextPointer, pointer, pointer + oldLength);
        }
        return nextPointer;
      };
      return () => 0;
    }
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const exports = instance.exports;

  const duplicateStatus = exports.run_duplicator_tick_capture_checks();
  if (duplicateStatus !== 0) throw new Error(`Production Duplicator tick capture returned ${duplicateStatus}`);
  const duplicatePointer = exports.duplicator_tick_output_ptr();
  const duplicateValues = new Int16Array(exports.memory.buffer, duplicatePointer, 8 * fieldsPerCase);

  let duplicateCellWrites = 0;
  if (pascalCellPath) {
    const cellRows = fs.readFileSync(pascalCellPath, 'ascii').trim().split(/\r?\n/);
    if (cellRows.length !== 8) {
		throw new Error(`Turbo Pascal PUSHCEL.OUT should contain 8 routes; got ${cellRows.length}`);
    }
    const cellCapacity = 256;
    const cellStride = 2 + (cellCapacity * 4);
    const cellPointer = exports.duplicator_tick_cell_output_ptr();
    const productionCells = new Int16Array(exports.memory.buffer, cellPointer, 8 * cellStride);
    for (let route = 0; route < 8; route++) {
      const tokens = cellRows[route].trim().split(/\s+/);
      const values = tokens.slice(1).map(Number);
      if (tokens[0] !== 'dup-cell' || values.some(value => !Number.isInteger(value))
        || values[0] !== route + 1) {
        throw new Error(`Malformed Turbo Pascal Duplicator cell route ${route + 1}: ${cellRows[route]}`);
      }
      const [, eventCount, overflow] = values;
      if (eventCount < 0 || eventCount > cellCapacity || overflow !== 0
        || values.length !== 3 + (eventCount * 4)) {
        throw new Error(`Invalid Duplicator cell capture for route ${route + 1}: count=${eventCount}, overflow=${overflow}`);
      }
      const base = route * cellStride;
      if (productionCells[base] !== eventCount || productionCells[base + 1] !== overflow) {
        throw new Error(
          `Duplicator route ${route + 1} cell count/overflow differs: production ` +
          `${productionCells[base]}/${productionCells[base + 1]}, Turbo Pascal ${eventCount}/${overflow}`
        );
      }
      for (let event = 0; event < eventCount; event++) {
        const expected = values.slice(3 + (event * 4), 7 + (event * 4));
        const offset = base + 2 + (event * 4);
        const actual = Array.from(productionCells.slice(offset, offset + 4));
        if (actual.some((value, index) => value !== expected[index])) {
          throw new Error(
            `Duplicator route ${route + 1} cell write ${event + 1}/${eventCount} differs: ` +
            `production [${actual.join(', ')}], Turbo Pascal [${expected.join(', ')}]`
          );
        }
      }
      duplicateCellWrites += eventCount;
    }
  }

  const pusherStatus = exports.run_pusher_tick_capture_checks();
  if (pusherStatus !== 0) throw new Error(`Production Pusher tick capture returned ${pusherStatus}`);
  const pusherPointer = exports.pusher_tick_output_ptr();
  const pusherValues = new Int16Array(exports.memory.buffer, pusherPointer, 4 * fieldsPerCase);

  const productionValues = [...duplicateValues, ...pusherValues];
  const fieldNames = [
    'case id', 'stat count',
    ...['stat 1', 'stat 2', 'new stat'].flatMap((stat) => [
      `${stat} x`, `${stat} y`, `${stat} step x`, `${stat} step y`, `${stat} cycle`,
      `${stat} p1`, `${stat} p2`, `${stat} p3`, `${stat} follower`, `${stat} leader`,
      `${stat} under element`, `${stat} under color`,
    ]),
    ...Array.from({ length: 6 }, (_, i) => [`tile ${i + 9} element`, `tile ${i + 9} color`]).flat(),
    'sound priority', 'sound playing', 'sound length',
    ...Array.from({ length: 16 }, (_, i) => `sound byte ${i + 1}`),
  ];

  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    for (let fieldIndex = 0; fieldIndex < fieldsPerCase; fieldIndex++) {
      const flatIndex = caseIndex * fieldsPerCase + fieldIndex;
      if (productionValues[flatIndex] !== pascalValues[caseIndex][fieldIndex]) {
        throw new Error(`${cases[caseIndex][0]} ${cases[caseIndex][1]} ${fieldNames[fieldIndex]} differs: production ${productionValues[flatIndex]}, Turbo Pascal ${pascalValues[caseIndex][fieldIndex]}`);
      }
    }
  }

  console.log('Turbo Pascal versus production Pusher/Duplicator ticks: cooldown, stat cloning/copy, player touch continuation, source-player handling, target blocking, stat limits, recursive push, blocked-chain behavior, and both StepX and StepY predecessor mismatches match across twelve cases.');
  if (pascalCellPath) {
    console.log(`Duplicator tick ordered cell writes also match: 8/8 routes, ${duplicateCellWrites} events (${duplicateCellWrites * 4} tuple fields).`);
  }
})();
