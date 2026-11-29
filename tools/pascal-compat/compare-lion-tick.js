const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-lion-tick.js LION.OUT oop_movement.wasm');
}

const fieldNames = [
  'case id', 'Random call count', 'Random value 1', 'Random value 2', 'Random value 3',
  'Random max 1', 'Random max 2', 'Random max 3', 'RandSeed low word', 'RandSeed high word',
  'Lion x', 'Lion y', 'source element', 'source color', 'target x', 'target y',
  'target element', 'target color', 'under element', 'under color', 'health', 'stat count',
  'player color', 'message length', 'message byte 1', 'message byte 2', 'message byte 3',
  'message byte 4', 'message byte 5', 'current stat tick', 'board time'
];

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const caseNames = [
  'random horizontal movement', 'random vertical movement', 'seek movement',
  'blocked destination', 'player attack'
];
if (rows.length !== caseNames.length) {
  throw new Error(`Turbo Pascal Lion tick output should contain ${caseNames.length} cases; got ${rows.length}`);
}

const expected = [];
for (let i = 0; i < rows.length; i++) {
  const values = rows[i].trim().split(/\s+/).map(Number);
  if (values.length !== fieldNames.length || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Lion tick case ${i + 1}: ${rows[i]}`);
  }
  if (values[0] !== i + 1) {
    throw new Error(`Unexpected Turbo Pascal Lion case id at row ${i + 1}: ${values[0]}`);
  }
  expected.push(...values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_lion_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Lion tick capture returned ${status}`);

  const pointer = instance.exports.lion_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseNames.length * fieldNames.length);
  for (let i = 0; i < expected.length; i++) {
    if (productionValues[i] !== expected[i]) {
      const caseIndex = Math.floor(i / fieldNames.length);
      const field = i % fieldNames.length;
      throw new Error(
        `Lion case ${caseIndex + 1} (${caseNames[caseIndex]}) ${fieldNames[field]} differs: `
        + `production ${productionValues[i]}, Turbo Pascal ${expected[i]}`
      );
    }
  }

  console.log(`Turbo Pascal versus production Lion tick: ${caseNames.length}/${caseNames.length} cases and ${expected.length}/${expected.length} fields match, including walkable movement, blocked movement, and player attack.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
