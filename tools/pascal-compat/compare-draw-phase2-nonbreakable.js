const fs = require('node:fs');

const [pascalPath, cellPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !cellPath || !wasmPath) {
  throw new Error('Usage: node compare-draw-phase2-nonbreakable.js DRAWPH2F.OUT DRW2FCL.OUT oop_movement.wasm');
}

function readRow(path, label, expectedFields) {
  const rows = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 1) throw new Error(`${label} should contain one row; got ${rows.length}`);
  const parts = rows[0].trim().split(/\s+/);
  if (parts.shift() !== 'phase2') throw new Error(`${label} row must start with "phase2"`);
  const values = parts.map(Number);
  if (values.length !== expectedFields || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`${label} should contain ${expectedFields} integer fields; got ${values.length}`);
  }
  return values;
}

const expected = readRow(pascalPath, 'Turbo Pascal state output', 30);
const cellParts = fs.readFileSync(cellPath, 'ascii').trim().split(/\s+/);
if (cellParts.shift() !== 'phase2') throw new Error('Turbo Pascal cell output row must start with "phase2"');
const expectedEventCount = Number(cellParts.shift());
const expectedOverflow = Number(cellParts.shift());
const expectedCellFields = cellParts.map(Number);
if (!Number.isInteger(expectedEventCount) || expectedEventCount < 0
  || expectedOverflow !== 0 || expectedCellFields.length !== expectedEventCount * 4
  || expectedCellFields.some((value) => !Number.isInteger(value))) {
  throw new Error('Malformed or overflowing Turbo Pascal phase-two non-Breakable cell output');
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_draw_phase2_nonbreakable_check();
  if (status !== 0) throw new Error(`Production DrawPlayerSurroundings non-Breakable capture returned ${status}`);

  const rngPointer = instance.exports.draw_phase2_nonbreakable_rng_output_ptr();
  const rng = new Int32Array(instance.exports.memory.buffer, rngPointer, 3);
  const differences = [];
  if (rng[0] !== 0 || rng[1] !== -1 || rng[2] !== -1 || expected[1] !== -1) {
    differences.push(`phase-two route should make no Random calls; production count/max/value=${rng[0]}/${rng[1]}/${rng[2]}, Pascal marker=${expected[1]}`);
  }

  const outputPointer = instance.exports.draw_phase2_nonbreakable_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, outputPointer, expected.length);
  const fields = [
    'initial RandSeed', 'Random(7) result', 'RandSeed low', 'RandSeed high', 'stat count', 'current stat tick', 'health',
    'Player stat 0 x', 'Player stat 0 y', 'Player stat 0 cycle', 'Player stat 0 step x', 'Player stat 0 step y',
    'Player under element', 'Player under color', 'phase-two target tile element', 'phase-two target tile color',
    'neighbor tile element', 'neighbor tile color', 'sound priority', 'sound playing',
    'sound buffer position', 'sound buffer length', 'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
    'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8'
  ];
  const stateDifferences = [];
  let comparedStateFields = 0;
  for (let i = 0; i < expected.length; i++) {
    // Pascal's cursor and stale bytes are not observable while the logical sound queue is empty.
    if (expected[21] === 0 && (i === 20 || i >= 22)) continue;
    comparedStateFields++;
    if (actual[i] !== expected[i]) stateDifferences.push(`${fields[i]} production=${actual[i]} Pascal=${expected[i]}`);
  }
  if (stateDifferences.length) differences.push(`state differences (${stateDifferences.length}/${comparedStateFields} observable fields): ${stateDifferences.join('; ')}`);

  const stride = 2 + (512 * 4);
  const cellPointer = instance.exports.draw_phase2_nonbreakable_cell_output_ptr();
  const actualCells = new Int16Array(instance.exports.memory.buffer, cellPointer, stride);
  if (actualCells[0] !== expectedEventCount || actualCells[1] !== 0) {
    differences.push(`cell-event count: production ${actualCells[0]} (overflow ${actualCells[1]}), Turbo Pascal ${expectedEventCount}`);
  } else {
    for (let i = 0; i < expectedCellFields.length; i++) {
      if (actualCells[i + 2] !== expectedCellFields[i]) {
        const event = Math.floor(i / 4);
        const field = ['x', 'y', 'attribute', 'CP437 byte'][i % 4];
        const tupleOffset = event * 4;
        differences.push(`first cell difference event ${event + 1} ${field}: production ${actualCells[i + 2]}, Turbo Pascal ${expectedCellFields[i]}; production tuple=${JSON.stringify(Array.from(actualCells.slice(tupleOffset + 2, tupleOffset + 6)))}, Pascal tuple=${JSON.stringify(expectedCellFields.slice(tupleOffset, tupleOffset + 4))}`);
        break;
      }
    }
  }
  if (differences.length) throw new Error(differences.join('\n'));
  console.log(`Turbo Pascal versus production DrawPlayerSurroundings phase-two non-Breakable route: zero Random(7) calls and ${comparedStateFields}/${comparedStateFields} observable state fields matched (${expected.length - comparedStateFields} inactive sound cursor/byte fields excluded); ${expectedEventCount} ordered cell writes / ${expectedCellFields.length} event fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
