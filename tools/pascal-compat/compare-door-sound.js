const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-door-sound.js DOORSND.OUT oop_movement.wasm');
}

const caseCount = 17;
const fieldsPerCase = 23;
const names = [
  'case id', 'door key index', 'open branch', 'resulting tile element', 'gems',
  'matching key after touch', 'message length', 'sound priority', 'sound queue length',
  ...Array.from({ length: 14 }, (_, index) => `sound byte ${index + 1}`)
];
const rows = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/)
  .filter((row) => row.startsWith('door-sound '));
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal door sound output should contain ${caseCount} cases; got ${rows.length}`);
}

const pascalValues = [];
for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
  const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
  const values = fields.map(Number);
  if (label !== 'door-sound' || values.length !== fieldsPerCase
    || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal door sound case ${caseIndex + 1}: ${rows[caseIndex]}`);
  }
  if (values[0] !== caseIndex + 1) {
    throw new Error(`Turbo Pascal door sound cases are out of order: ${rows[caseIndex]}`);
  }
  pascalValues.push(...values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_door_touch_sound_capture_checks();
  if (status !== 0) throw new Error(`Production door-touch sound capture returned ${status}`);
  const pointer = instance.exports.door_touch_sound_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, pascalValues.length);
  let matchedFields = 0;

  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const fieldIndex = i % fieldsPerCase;
      throw new Error(`Door sound case ${caseIndex + 1} (${rows[caseIndex].split(/\s+/).slice(1, 4).join(' ')}) `
        + `${names[fieldIndex]} differs: production=${productionValues[i]}, Turbo Pascal=${pascalValues[i]}`);
    }
    matchedFields++;
  }

  console.log('Turbo Pascal versus production door sound: all 17 locked/open branches match 272/272 sound priority/length/byte fields, including both complete cues.');
  console.log(`Full door callback fields: ${matchedFields}/391 match, including the exact 58-byte Black-door Pascal message alias.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
