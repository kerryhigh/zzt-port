const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-black-key-message.js BLKKEY.OUT oop_movement.wasm');
}

const caseCount = 2;
const fieldsPerCase = 63;
const names = ['case id', 'duplicate branch', 'gems', 'resulting tile', 'message length',
  ...Array.from({ length: 58 }, (_, index) => `message byte ${index + 1}`)];
const rows = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/)
  .filter((row) => row.startsWith('black-key-text '));
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal Black-key output should contain ${caseCount} cases; got ${rows.length}`);
}

const pascalValues = [];
for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
  const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
  const values = fields.map(Number);
  if (label !== 'black-key-text' || values.length !== fieldsPerCase
    || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Black-key case ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  if (values[0] !== caseIndex + 1 || values[1] !== caseIndex || values[2] !== 257
    || values[4] !== 58 || values.slice(5 + values[4]).some((value) => value !== 0)) {
    throw new Error(`Unexpected Turbo Pascal Black-key state/message in case ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  pascalValues.push(...values);
}

function hexMessage(values, offset) {
  const length = values[offset + 4];
  return Array.from(values.slice(offset + 5, offset + 5 + length))
    .map((value) => value.toString(16).padStart(2, '0')).join(' ');
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_black_key_message_capture_checks();
  if (status !== 0) throw new Error(`Production Black-key capture returned ${status}`);
  const pointer = instance.exports.black_key_message_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, pascalValues.length);
  for (let i = 0; i < pascalValues.length; i++) {
    if (production[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const fieldIndex = i % fieldsPerCase;
      throw new Error(`Black-key message case ${caseIndex + 1}, ${names[fieldIndex]} differs: `
        + `production=${production[i]}, Turbo Pascal=${pascalValues[i]}`);
    }
  }
  console.log('Turbo Pascal versus production Black-key pickup/duplicate messages match exactly: 2/2 cases, 126/126 fields.');
  for (let index = 0; index < caseCount; index++) {
    console.log(`Black-key case ${index + 1} (${index ? 'duplicate' : 'first pickup'}): `
      + `58 bytes [${hexMessage(pascalValues, index * fieldsPerCase)}].`);
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
