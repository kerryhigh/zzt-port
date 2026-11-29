const fs = require('node:fs');

const [firstPascalPath, repeatPascalPath, wasmPath] = process.argv.slice(2);
if (!firstPascalPath || !repeatPascalPath || !wasmPath) {
  throw new Error('Usage: node compare-door-message.js DOORTXT-FIRST.OUT DOORTXT-REPEAT.OUT oop_movement.wasm');
}

const caseCount = 17;
const fieldsPerCase = 62;
const names = ['case id', 'door key index', 'open branch', 'message length',
  ...Array.from({ length: 58 }, (_, index) => `message byte ${index + 1}`)];

function readPascal(path) {
  const rows = fs.readFileSync(path, 'ascii').split(/\r?\n/)
    .filter((row) => row.startsWith('door-text '));
  if (rows.length !== caseCount) {
    throw new Error(`${path} should contain ${caseCount} door text cases; got ${rows.length}`);
  }
  const values = [];
  for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
    const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
    const record = fields.map(Number);
    if (label !== 'door-text' || record.length !== fieldsPerCase
      || record.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed ${path} case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    if (record[0] !== caseIndex + 1 || record[1] !== (caseIndex < 3 ? 0 : 1 + Math.floor((caseIndex - 3) / 2))
      || record[2] !== (caseIndex < 3 ? Number(caseIndex !== 0) : Number(caseIndex % 2 === 0))) {
      throw new Error(`Unexpected door text case identity/order in ${path}: ${rows[caseIndex]}`);
    }
    if (record[3] < 0 || record[3] > 58
      || record.slice(4 + record[3]).some((value) => value !== 0)) {
      throw new Error(`Invalid length or nonzero padded message tail in ${path} case ${caseIndex + 1}`);
    }
    if (record.slice(4).some((value) => value < 0 || value > 255)) {
      throw new Error(`Message byte outside 0..255 in ${path} case ${caseIndex + 1}`);
    }
    values.push(...record);
  }
  return values;
}

function hexMessage(values, offset) {
  const length = values[offset + 3];
  return Array.from(values.slice(offset + 4, offset + 4 + length))
    .map((value) => value.toString(16).padStart(2, '0')).join(' ');
}

(async () => {
  const first = readPascal(firstPascalPath);
  const repeat = readPascal(repeatPascalPath);
  for (let i = 0; i < first.length; i++) {
    if (first[i] !== repeat[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const fieldIndex = i % fieldsPerCase;
      throw new Error(`Direct compiled-Pascal output changed between fresh sessions at case ${caseIndex + 1}, `
        + `${names[fieldIndex]}: first=${first[i]}, repeat=${repeat[i]}`);
    }
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_door_touch_sound_capture_checks();
  if (status !== 0) throw new Error(`Production door-touch capture returned ${status}`);
  const pointer = instance.exports.door_touch_message_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, first.length);
  let matchedFields = 0;

  for (let i = 0; i < first.length; i++) {
    if (production[i] !== first[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const fieldIndex = i % fieldsPerCase;
      throw new Error(`Door message case ${caseIndex + 1}, ${names[fieldIndex]} differs: `
        + `production=${production[i]}, Turbo Pascal=${first[i]}`);
    }
    matchedFields++;
  }

  for (let index = 0; index < 3; index++) {
    const offset = index * fieldsPerCase;
    if (first[offset + 3] !== 58 || production[offset + 3] !== 58) {
      throw new Error(`Black-door message case ${index + 1} is not the captured 58-byte Pascal value.`);
    }
  }

  console.log(`Direct compiled-Pascal messages repeat exactly across fresh DOSBox-X sessions: ${first.length}/${first.length} fields.`);
  console.log(`Direct compiled-Pascal versus production door messages match exactly: ${matchedFields}/${matchedFields} fields (17/17 branches).`);
  console.log(`Black-door Pascal alias bytes: [${hexMessage(first, 0)}]; locked and both open cases match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
