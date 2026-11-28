const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: compare-sound-handoff.js SOUNDCNT.OUT game_clock.wasm');
}

const labels = [
  'first-sample-pit',
  'same-hundredth-pit',
  'seconds-change-same-hundredth-pit',
  'even-tick-odd-handoff-system',
  'changed-hundredth-below-threshold',
  'hundredth-wrap-handoff-system',
];
const rows = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== labels.length) {
  throw new Error(`Expected ${labels.length} sound handoff rows; found ${rows.length}`);
}
const expected = rows.map((row, index) => {
  const fields = row.trim().split(/\s+/);
  if (fields[0] !== labels[index] || fields.length !== 7) {
    throw new Error(`Malformed Pascal sound handoff row ${index + 1}: ${row}`);
  }
  return fields.slice(1).map(Number);
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_sound_handoff_checks();
  if (status !== 0) throw new Error(`Production sound handoff probe returned ${status}`);
  const pointer = instance.exports.sound_handoff_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, labels.length * 2);
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < 2; field++) {
      if (actual[row * 2 + field] !== expected[row][field]) {
        throw new Error(`${labels[row]} ${field === 0 ? 'elapsed' : 'counter'} differs: production=${actual[row * 2 + field]}, Pascal=${expected[row][field]}`);
      }
    }
  }
  console.log('Turbo Pascal BIOS/PIT elapsed results match the shared logical clock across six controlled first-sample, stable-hundredth, odd/even handoff, threshold, and hundredth-wrap cases.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
