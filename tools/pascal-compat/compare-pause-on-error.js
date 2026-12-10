const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: node compare-pause-on-error.js PAUSERR.OUT sound_tick.wasm');
}

const fields = [
  'sound enabled',
  'queue blocked',
  'current priority',
  'playing state',
  'one-based buffer position',
  'duration multiplier',
  'duration counter',
  'buffer length',
];
const lines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) {
  throw new Error(`Expected one Pascal PauseOnError state row; found ${lines.length}`);
}
const tokens = lines[0].trim().split(/\s+/);
if (tokens[0] !== 'state' || tokens.length < 9) {
  throw new Error(`Malformed Pascal PauseOnError row: ${lines[0]}`);
}
const expected = tokens.slice(1).map(Number);
if (expected.some((value) => !Number.isInteger(value))) {
  throw new Error(`Non-integer PauseOnError state in: ${lines[0]}`);
}
const bufferLength = expected[7];
if (bufferLength < 0 || bufferLength > 255 || expected.length !== 8 + bufferLength) {
  throw new Error(`Invalid PauseOnError buffer length/payload: length=${bufferLength}, values=${expected.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_pause_on_error_sound_capture_checks();
  if (status !== 0) throw new Error(`Production SoundParse+SoundQueue route returned ${status}`);

  const pointer = instance.exports.pause_on_error_sound_state_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, 263);
  let compared = 0;
  for (let field = 0; field < fields.length; field++) {
    if (actual[field] !== expected[field]) {
      throw new Error(`PauseOnError ${fields[field]} differs: production=${actual[field]}, Pascal=${expected[field]}`);
    }
    compared++;
  }
  for (let byte = 0; byte < bufferLength; byte++) {
    const productionByte = actual[8 + byte];
    const pascalByte = expected[8 + byte];
    if (productionByte !== pascalByte) {
      throw new Error(`PauseOnError sound buffer byte ${byte + 1} differs: production=${productionByte}, Pascal=${pascalByte}`);
    }
    compared++;
  }
  console.log(`PauseOnError sound producer D/DP: 1/1 event and ${compared}/${compared} queue fields/bytes match through shared SoundParse+SoundQueue APIs; editor refusal UI and delay are excluded.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
