const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: compare-sound-queue.js SNDQUE.OUT sound_tick.wasm');
}

const cases = [
  'blocked_idle',
  'idle_minus1',
  'equal_preempt',
  'higher_preempt',
  'lower_reject',
  'append_trim',
  'append_254',
  'append_255_block',
  'negative_append',
  'minus1_overrides_priority',
  'idle_minus2',
  'disabled_empty_append',
];
const clearCases = [
  'clear_active',
  'clear_disabled_blocked',
  'clear_empty_stale',
  'clear_stale_cursor',
];
const allCases = cases.concat(clearCases);
const stateFields = [
  'enabled',
  'block queueing',
  'current priority',
  'playing state',
  'one-based buffer position',
  'duration multiplier',
  'duration counter',
  'buffer length',
];
const lines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== allCases.length) {
  throw new Error(`Expected ${allCases.length} Pascal sound queue/clear cases; found ${lines.length}`);
}

const expectedCases = lines.map((line, index) => {
  const fields = line.trim().split(/\s+/);
  if (fields[0] !== allCases[index] || fields.length < 9) {
    throw new Error(`Malformed Pascal sound-queue row ${index + 1}: ${line.slice(0, 160)}`);
  }
  const values = fields.slice(1, 9).map(Number);
  if (values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Non-integer Pascal state in ${allCases[index]}: ${line.slice(0, 160)}`);
  }
  const bufferLength = values[7];
  if (bufferLength < 0 || bufferLength > 255 || fields.length !== 9 + bufferLength) {
    throw new Error(`Invalid buffer length/payload for ${allCases[index]}: length=${bufferLength}, fields=${fields.length}`);
  }
  const buffer = fields.slice(9).map(Number);
  if (buffer.some((value) => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Invalid Pascal queue byte in ${allCases[index]}`);
  }
  return { values, buffer };
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_sound_queue_checks();
  if (status !== 0) throw new Error(`Production sound-queue checks returned ${status}`);

  const pointer = instance.exports.sound_queue_state_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, cases.length * 263);
  let comparedFields = 0;
  let comparedBytes = 0;
  for (let row = 0; row < cases.length; row++) {
    const { values: expected, buffer } = expectedCases[row];
    const base = row * 263;
    for (let field = 0; field < stateFields.length; field++) {
      if (actual[base + field] !== expected[field]) {
        throw new Error(`${cases[row]} ${stateFields[field]} differs: production=${actual[base + field]}, Pascal=${expected[field]}`);
      }
      comparedFields++;
    }
    for (let byte = 0; byte < buffer.length; byte++) {
      const productionByte = actual[base + 8 + byte];
      if (productionByte !== buffer[byte]) {
        throw new Error(`${cases[row]} buffer byte ${byte + 1} differs: production=${productionByte}, Pascal=${buffer[byte]}`);
      }
      comparedFields++;
      comparedBytes++;
    }
  }
  const clearStatus = instance.exports.run_sound_clear_queue_checks();
  if (clearStatus !== 0) throw new Error(`Production SoundClearQueue checks returned ${clearStatus}`);
  const clearPointer = instance.exports.sound_clear_queue_state_output_ptr();
  const actualClear = new Int32Array(instance.exports.memory.buffer, clearPointer, clearCases.length * 263);
  let clearFields = 0;
  for (let row = 0; row < clearCases.length; row++) {
    const { values: expected, buffer } = expectedCases[cases.length + row];
    const base = row * 263;
    for (let field = 0; field < stateFields.length; field++) {
      if (actualClear[base + field] !== expected[field]) {
        throw new Error(`${clearCases[row]} ${stateFields[field]} differs: production=${actualClear[base + field]}, Pascal=${expected[field]}`);
      }
      clearFields++;
    }
    for (let byte = 0; byte < buffer.length; byte++) {
      const productionByte = actualClear[base + 8 + byte];
      if (productionByte !== buffer[byte]) {
        throw new Error(`${clearCases[row]} buffer byte ${byte + 1} differs: production=${productionByte}, Pascal=${buffer[byte]}`);
      }
      clearFields++;
    }
  }
  console.log(`Turbo Pascal versus production SoundQueue: ${cases.length}/${cases.length} cases, ${comparedFields}/${comparedFields} fields, and ${comparedBytes}/${comparedBytes} active bytes matched.`);
  console.log(`Turbo Pascal versus production SoundClearQueue: ${clearCases.length}/${clearCases.length} cases, ${clearFields}/${clearFields} state/active-byte fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
