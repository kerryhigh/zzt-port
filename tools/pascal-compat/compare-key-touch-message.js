const fs = require('node:fs');

const [firstPascalPath, repeatPascalPath, wasmPath] = process.argv.slice(2);
if (!firstPascalPath || !repeatPascalPath || !wasmPath) {
  throw new Error('Usage: node compare-key-touch-message.js KEYTXT-FIRST.OUT KEYTXT.OUT oop_movement.wasm');
}

const caseCount = 16;
const fieldsPerCase = 88;
const names = ['case id', 'key index', 'duplicate branch', 'gems', 'resulting tile', 'key owned',
  'message length', ...Array.from({ length: 58 }, (_, index) => `message byte ${index + 1}`),
  'sound priority', 'sound playing', 'sound length',
  ...Array.from({ length: 20 }, (_, index) => `sound byte ${index + 1}`)];

function readPascal(path) {
  const rows = fs.readFileSync(path, 'ascii').split(/\r?\n/)
    .filter((row) => row.startsWith('key-text '));
  if (rows.length !== caseCount) {
    throw new Error(`${path} should contain ${caseCount} key-touch cases; got ${rows.length}`);
  }
  const values = [];
  for (let caseIndex = 0; caseIndex < caseCount; caseIndex++) {
    const [label, ...fields] = rows[caseIndex].trim().split(/\s+/);
    const record = fields.map(Number);
    const keyIndex = Math.floor(caseIndex / 2);
    const duplicate = caseIndex % 2;
    if (label !== 'key-text' || record.length !== fieldsPerCase
      || record.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed ${path} case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    if (record[0] !== caseIndex + 1 || record[1] !== keyIndex || record[2] !== duplicate
      || record[3] !== (keyIndex === 0 ? 257 : 42)
      || record[4] !== (duplicate ? 8 : 0) || record[5] !== 1) {
      throw new Error(`Unexpected key-touch state in ${path} case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    const messageLength = record[6];
    if (messageLength < 0 || messageLength > 58
      || record.slice(7 + messageLength, 65).some((value) => value !== 0)) {
      throw new Error(`Invalid message length or nonzero padded tail in ${path} case ${caseIndex + 1}`);
    }
    if (record.slice(7, 65).some((value) => value < 0 || value > 255)) {
      throw new Error(`Message byte outside 0..255 in ${path} case ${caseIndex + 1}`);
    }
    if (keyIndex === 0 && messageLength !== 58) {
      throw new Error(`Black-key case ${caseIndex + 1} should retain the 58-byte Pascal alias.`);
    }
    const soundLength = duplicate ? 4 : 20;
    if (record[65] !== 2 || record[66] !== 1 || record[67] !== soundLength) {
      throw new Error(`Unexpected key-touch sound state in ${path} case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    if (record.slice(68, 68 + soundLength).some((value) => value < 0 || value > 255)
      || record.slice(68 + soundLength).some((value) => value !== -1)) {
      throw new Error(`Invalid key-touch sound bytes or padded queue tail in ${path} case ${caseIndex + 1}`);
    }
    values.push(...record);
  }
  return values;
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
  const status = instance.exports.run_key_touch_message_capture_checks();
  if (status !== 0) throw new Error(`Production key-touch capture returned ${status}`);
  const pointer = instance.exports.key_touch_message_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, first.length);
  for (let i = 0; i < first.length; i++) {
    if (production[i] !== first[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const fieldIndex = i % fieldsPerCase;
      throw new Error(`Key-touch case ${caseIndex + 1}, ${names[fieldIndex]} differs: `
        + `production=${production[i]}, Turbo Pascal=${first[i]}`);
    }
  }
  console.log(`Compiled-Pascal key-touch outputs repeat exactly across fresh DOSBox-X sessions: ${first.length}/${first.length} fields.`);
  console.log(`Turbo Pascal versus production key-touch state/messages match: ${caseCount}/${caseCount} branches, ${first.length}/${first.length} fields.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
