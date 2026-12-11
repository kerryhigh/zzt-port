const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-text-window-truncated-header.js TWTRNC.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_resource_truncated_header_checks();
  if (result !== 0) throw new Error(`Production truncated resource-header capture returned ${result}`);
  const length = instance.exports.window_resource_truncated_header_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_header_output_ptr(), length));
  if (expected.length !== actual.length) {
    throw new Error(`Truncated resource-header capture length differs: Pascal ${expected.length}, production ${actual.length}`);
  }
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      throw new Error(`Truncated resource-header first divergence at byte ${i + 1}: Pascal ${expected[i]}, production ${actual[i]}`);
    }
  }
  if (instance.exports.window_resource_truncated_header_resource_open_count() !== 1 ||
      instance.exports.window_resource_truncated_header_external_open_count() !== 1 ||
      instance.exports.window_resource_truncated_header_path_failures() !== 0 ||
      instance.exports.window_resource_truncated_header_open_result() !== 1 ||
      instance.exports.window_resource_truncated_header_io_result() !== 0 ||
      instance.exports.window_resource_truncated_header_entry_count() !== -1) {
    throw new Error('Truncated resource-header fallback, cached header, or final IOResult differs');
  }
  console.log(`Direct compiled-Pascal / shared LibZoo truncated ZZT.DAT header route: ${expected.length}/${expected.length} capture bytes match; the external HLP fallback succeeds with EntryCount=-1 and IOResult=0.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
