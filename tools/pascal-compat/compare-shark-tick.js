const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-shark-tick.js SHARK.OUT oop_movement.wasm');
}

const fieldNames = [
  'case id', 'Random(10)', 'direction Random', 'RNG seed low word', 'RNG seed high word',
  'stat 1 x', 'stat 1 y', 'source element', 'source color', 'destination element',
  'destination color', 'under element', 'under color', 'health', 'stat count',
  'player color', 'message length', 'message byte 1', 'message byte 2', 'message byte 3',
  'message byte 4', 'message byte 5', 'current stat tick', 'board time', 'random call count',
  'Random max 1', 'Random max 2', 'Random max 3', 'Random value 1', 'Random value 2',
  'Random value 3'
];

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 4) {
  throw new Error(`Turbo Pascal Shark probe should contain four cases; got ${rows.length}`);
}

const expected = [];
for (let i = 0; i < rows.length; i++) {
  const values = rows[i].trim().split(/\s+/).map(Number);
  if (values.length !== 30 || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Shark tick case ${i + 1}: ${rows[i]}`);
  }
  if (values[0] !== i + 1) {
    throw new Error(`Unexpected Turbo Pascal Shark case id at row ${i + 1}: ${values[0]}`);
  }
  const seed = BigInt.asUintN(32, BigInt(values[3]));
  const toSignedWord = (word) => (word >= 0x8000 ? word - 0x10000 : word);
  expected.push(
    ...values.slice(0, 3),
    toSignedWord(Number(seed & 0xFFFFn)),
    toSignedWord(Number((seed >> 16n) & 0xFFFFn)),
    ...values.slice(4)
  );
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_shark_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Shark tick capture returned ${status}`);

  const pointer = instance.exports.shark_tick_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, 4 * fieldNames.length);
  for (let i = 0; i < expected.length; i++) {
    if (production[i] !== expected[i]) {
      const caseIndex = Math.floor(i / fieldNames.length);
      const field = i % fieldNames.length;
      throw new Error(
        `Shark case ${caseIndex + 1} ${fieldNames[field]} differs: `
        + `production ${production[i]}, Turbo Pascal ${expected[i]}`
      );
    }
  }

  console.log('Turbo Pascal versus production Shark tick: random and seek movement, Water acceptance, empty blocking, and player attack match across four direct cases (124 fields).');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
