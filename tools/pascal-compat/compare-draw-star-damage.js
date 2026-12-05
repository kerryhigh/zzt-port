const fs = require('node:fs');

const [pascalPath, cellPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !cellPath || !wasmPath) {
  throw new Error('Usage: node compare-draw-star-damage.js DRAWSTAR.OUT DRAWSTC.OUT oop_movement.wasm');
}

function readRow(path, label, expectedFields) {
  const rows = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 1) throw new Error(`${label} should contain one row; got ${rows.length}`);
  const parts = rows[0].trim().split(/\s+/);
  if (parts.shift() !== 'star') throw new Error(`${label} row must start with "star"`);
  const values = parts.map(Number);
  if (values.length !== expectedFields || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`${label} should contain ${expectedFields} integer fields; got ${values.length}`);
  }
  return values;
}

const expected = readRow(pascalPath, 'Turbo Pascal state output', 30);
const cellParts = fs.readFileSync(cellPath, 'ascii').trim().split(/\s+/);
if (cellParts.shift() !== 'star') throw new Error('Turbo Pascal cell output row must start with "star"');
const expectedEventCount = Number(cellParts.shift());
const expectedOverflow = Number(cellParts.shift());
const expectedCellFields = cellParts.map(Number);
if (!Number.isInteger(expectedEventCount) || expectedEventCount < 0
  || expectedOverflow !== 0 || expectedCellFields.length !== expectedEventCount * 4
  || expectedCellFields.some((value) => !Number.isInteger(value))) {
  throw new Error('Malformed or overflowing Turbo Pascal star-damage cell output');
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_draw_star_damage_check();
  if (status !== 0) throw new Error(`Production DrawPlayerSurroundings Star-damage capture returned ${status}`);

  const rngPointer = instance.exports.draw_star_damage_rng_output_ptr();
  const rng = new Int32Array(instance.exports.memory.buffer, rngPointer, 3);
  const differences = [];
  if (rng[0] !== 1 || rng[1] !== 7) {
    differences.push(`production Random calls: ${rng[0]} call(s), max=${rng[1]}; Turbo Pascal seed/output shows one Random(7) result ${expected[1]}`);
  }
  if (rng[2] !== expected[1]) {
    differences.push(`Random(7) result: production ${rng[2]}, Turbo Pascal ${expected[1]}`);
  }

  const outputPointer = instance.exports.draw_star_damage_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, outputPointer, expected.length);
  const stateDifferences = [];
  for (let i = 0; i < expected.length; i++) {
    if (actual[i] !== expected[i]) {
      const fields = [
        'initial RandSeed', 'Random(7) result', 'RandSeed low', 'RandSeed high', 'stat count', 'current stat tick', 'health',
        'stat 1 x', 'stat 1 y', 'stat 1 cycle', 'stat 1 step x', 'stat 1 step y',
        'stat 1 under element', 'stat 1 under color', 'Star tile element', 'Star tile color',
        'Object tile element', 'Object tile color', 'sound priority', 'sound playing',
        'sound buffer position', 'sound buffer length', 'sound byte 1', 'sound byte 2',
        'sound byte 3', 'sound byte 4', 'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8'
      ];
      stateDifferences.push(`${fields[i]} production=${actual[i]} Pascal=${expected[i]}`);
    }
  }
  if (stateDifferences.length) {
    differences.push(`state differences (${stateDifferences.length}/${expected.length} fields): ${stateDifferences.join('; ')}`);
  }

  const stride = 2 + (512 * 4);
  const cellPointer = instance.exports.draw_star_damage_cell_output_ptr();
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

  console.log(`Turbo Pascal versus production DrawPlayerSurroundings Star-damage route: one Random(7) call and ${expected.length}/${expected.length} state fields matched; ${expectedEventCount} ordered cell writes / ${expectedCellFields.length} event fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
