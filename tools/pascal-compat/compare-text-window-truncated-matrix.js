const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-text-window-truncated-matrix.js TWTRMX.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_resource_truncated_record_matrix_checks();
  if (result !== 0) throw new Error(`Production truncated resource-record matrix returned ${result}`);
  const length = instance.exports.window_resource_truncated_matrix_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_matrix_output_ptr(), length));
  if (expected.length !== actual.length) {
    throw new Error(`Truncated resource-record matrix length differs: Pascal ${expected.length}, production ${actual.length}`);
  }

  let offset = 0;
  const commonFields = [
    'available payload bytes', 'line count low byte', 'line count high byte',
    'cached entry count low byte', 'cached entry count high byte',
    'IOResult low byte', 'IOResult high byte', 'declared line length'
  ];
  for (let available = 0; available < 5; available++) {
    const rowLength = 8 + available;
    for (let i = 0; i < rowLength; i++) {
      if (expected[offset + i] !== actual[offset + i]) {
        const field = i < commonFields.length ? commonFields[i] : `payload byte ${i - commonFields.length + 1}`;
        throw new Error(`Truncated resource-record matrix first divergence at available=${available}, ${field}: Pascal ${expected[offset + i]}, production ${actual[offset + i]}`);
      }
    }
    if (expected[offset] !== available || expected[offset + 7] !== 5) {
      throw new Error(`Pascal truncated resource-record matrix row ${available} did not retain the declared length`);
    }
    offset += rowLength;
  }
  if (offset !== expected.length) throw new Error(`Truncated resource-record matrix has ${expected.length - offset} unexpected trailing bytes`);
  console.log(`Direct compiled-Pascal/shared LibZoo truncated resource-record matrix: 5/5 payload-prefix lengths and ${expected.length}/${expected.length} defined bytes match; unread tails are excluded.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
