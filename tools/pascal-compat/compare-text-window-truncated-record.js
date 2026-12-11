const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-text-window-truncated-record.js TWTRRD.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  if (expected.length !== 9) {
    throw new Error(`Direct Pascal truncated resource-record capture has ${expected.length} bytes; expected 9 defined fields`);
  }
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_resource_truncated_record_checks();
  if (result !== 0) throw new Error(`Production truncated resource-record capture returned ${result}`);
  const length = instance.exports.window_resource_truncated_record_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_record_output_ptr(), length));
  if (expected.length !== actual.length) {
    throw new Error(`Truncated resource-record capture length differs: Pascal ${expected.length}, production ${actual.length}`);
  }
  const fieldNames = [
    'line count low byte', 'line count high byte',
    'cached entry count low byte', 'cached entry count high byte',
    'IOResult low byte', 'IOResult high byte',
    'declared line length', 'first payload byte', 'second payload byte'
  ];
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      throw new Error(`Direct Pascal/shared LibZoo truncated resource-record first divergence at ${fieldNames[i]} (byte ${i + 1}): Pascal ${expected[i]}, production ${actual[i]}`);
    }
  }
  console.log(`Direct compiled-Pascal/shared LibZoo truncated resource-record capture: ${expected.length}/${expected.length} defined bytes match; the incomplete three-byte tail is not compared.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
