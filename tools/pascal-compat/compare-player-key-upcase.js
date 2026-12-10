const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-player-key-upcase.js KEYUPC.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 256) throw new Error(`KEYUPC.OUT has ${rows.length} rows; expected 256`);
const expected = rows.map((line, index) => {
  const fields = line.trim().split(/\s+/).map(Number);
  if (fields.length !== 2 || fields.some(value => !Number.isInteger(value)) || fields[0] !== index) {
    throw new Error(`Malformed KEYUPC.OUT row ${index + 1}: ${line}`);
  }
  if (fields[1] < 0 || fields[1] > 255) throw new Error(`UpCase result out of byte range at input ${index}`);
  return fields[1];
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_player_key_upcase_capture_checks();
  if (result !== 0) throw new Error(`Production UpCase byte-table capture returned ${result}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_key_upcase_output_ptr(), 256);
  for (let value = 0; value < 256; value++) {
    if (actual[value] !== expected[value]) {
      throw new Error(`UpCase first difference at input byte ${value}: production=${actual[value]}, Turbo Pascal=${expected[value]}`);
    }
  }
  console.log('Turbo Pascal UpCase versus shared production normalization: 256/256 input-byte mappings match.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
