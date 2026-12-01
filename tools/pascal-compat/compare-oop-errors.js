const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-errors.js OOPERR.OUT oop_label.wasm');
}

const expectedIds = [
  'read-direction',
  'object-kind',
  'direction-argument',
  'become-tile',
  'put-zero-direction',
  'put-tile',
  'change-source-tile',
  'change-destination-tile',
  'unknown-command'
];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== expectedIds.length) {
  throw new Error(`Turbo Pascal OOPERR output should contain ${expectedIds.length} rows; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_error_checks();
  if (status !== 0) throw new Error(`Production OOP error harness returned ${status}`);

  const pointer = instance.exports.oop_error_output_ptr();
  const messageCapacity = 58;
  const rowSize = 16 + messageCapacity;
  const production = new Int32Array(instance.exports.memory.buffer, pointer, expectedIds.length * rowSize);
  let comparedFields = 0;

  for (let rowIndex = 0; rowIndex < expectedIds.length; rowIndex++) {
    const parts = rows[rowIndex].trim().split('|');
    if (parts.length !== 16 || parts[0] !== expectedIds[rowIndex]) {
      throw new Error(`Malformed Turbo Pascal OOPERR row ${rowIndex + 1}: ${rows[rowIndex]}`);
    }
    const values = [rowIndex + 1, ...parts.slice(2).map(Number)];
    if (values.slice(1).some((value) => !Number.isInteger(value))) {
      throw new Error(`Non-numeric field in Turbo Pascal OOPERR row ${rowIndex + 1}: ${rows[rowIndex]}`);
    }

    const base = rowIndex * rowSize;
    const messageLength = production[base + 15];
    if (messageLength < 0 || messageLength > messageCapacity) {
      throw new Error(`${expectedIds[rowIndex]} production message length is invalid: ${messageLength}`);
    }
    const message = String.fromCharCode(...production.slice(base + 16, base + 16 + messageLength));
    if (message !== parts[1]) {
      throw new Error(`${expectedIds[rowIndex]} message differs: production ${JSON.stringify(message)}, Turbo Pascal ${JSON.stringify(parts[1])}`);
    }
    comparedFields++;

    const productionFieldOffsets = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14];
    for (let field = 0; field < productionFieldOffsets.length; field++) {
      const expected = values[field];
      const actual = production[base + productionFieldOffsets[field]];
      if (actual !== expected) {
        throw new Error(`${expectedIds[rowIndex]} field ${field + 1} differs: production ${actual}, Turbo Pascal ${expected}`);
      }
      comparedFields++;
    }

    const expectedMessageBytes = Array.from(parts[1], (character) => character.charCodeAt(0));
    if (messageLength !== expectedMessageBytes.length) {
      throw new Error(`${expectedIds[rowIndex]} message length differs: production ${messageLength}, Turbo Pascal ${expectedMessageBytes.length}`);
    }
    for (let i = 0; i < expectedMessageBytes.length; i++) {
      if (production[base + 16 + i] !== expectedMessageBytes[i]) {
        throw new Error(`${expectedIds[rowIndex]} message byte ${i + 1} differs`);
      }
    }
  }

  console.log(`Turbo Pascal versus production OOP error paths: ${expectedIds.length}/${expectedIds.length} cases and ${comparedFields}/${expectedIds.length * 16} observable fields matched; message bytes were verified exactly.`);
})();
