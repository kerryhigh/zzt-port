const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-blink-wall-tick.js BLINKPRB.OUT oop_movement.wasm');
}

const CASE_COUNT = 15;
const STRIDE = 40;
const fieldNames = [
  'case id', 'player x', 'player y', 'health', 'stat count', 'current stat tick',
  'message timer p2', 'message length', 'message byte 1', 'message byte 2',
  'message byte 3', 'message byte 4', 'message byte 5', 'player under element',
  'player under color', 'wall x', 'wall y', 'wall p1', 'wall p2', 'wall p3',
  'ray cell 0 element', 'ray cell 0 color', 'ray cell 1 element', 'ray cell 1 color',
  'ray cell 2 element', 'ray cell 2 color', 'ray cell 3 element', 'ray cell 3 color',
  'ray cell 4 element', 'ray cell 4 color', 'first-target right element',
  'first-target right color', 'first-target left element', 'first-target left color',
  'first-target up element', 'first-target up color', 'first-target down element',
  'first-target down color', 'player tile element', 'player tile color',
];
const caseNames = [
  'delay countdown', 'P1-derived delay', 'horizontal ray growth',
  'matching horizontal ray clear', 'wrong-color ray target', 'horizontal destructible Gem target',
  'horizontal solid target', 'horizontal player push up', 'horizontal player push down',
  'horizontal trapped player damage', 'vertical player push right',
  'vertical fallback left-check/right-move quirk', 'vertical trapped player damage',
  'matching vertical ray clear', 'vertical destructible Gem target',
];

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== CASE_COUNT) {
  throw new Error(`Turbo Pascal Blink Wall output should contain ${CASE_COUNT} cases; got ${rows.length}`);
}

const pascalValues = [];
for (let rowIndex = 0; rowIndex < rows.length; rowIndex++) {
  const values = rows[rowIndex].trim().split(/\s+/).map(Number);
  if (values.length !== STRIDE || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Blink Wall case ${rowIndex + 1}: expected ${STRIDE} integers, got ${values.length}`);
  }
  if (values[0] !== rowIndex + 1) {
    throw new Error(`Unexpected Turbo Pascal Blink Wall case id ${values[0]} at row ${rowIndex + 1}`);
  }
  pascalValues.push(...values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_blink_wall_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Blink Wall tick capture returned ${status}`);

  const pointer = instance.exports.blink_wall_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, CASE_COUNT * STRIDE);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / STRIDE);
      const field = i % STRIDE;
      throw new Error(
        `Blink Wall case ${caseIndex + 1} (${caseNames[caseIndex]}), ${fieldNames[field]} differs: ` +
        `production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`
      );
    }
  }

  console.log(
    `Turbo Pascal versus production Blink Wall tick: ${CASE_COUNT} cases and ${pascalValues.length} fields match, ` +
    'including countdown, ray clearing/growth, destructible targets, both player-push orientations, trapped-player damage, ' +
    'and the left-check/right-move quirk.'
  );
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
