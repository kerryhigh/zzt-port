const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-text-window-resource-precedence.js TWPRES.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_resource_precedence_checks();
  if (result !== 0) throw new Error(`Production resource-precedence capture returned ${result}`);
  const length = instance.exports.window_resource_precedence_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_precedence_output_ptr(), length));
  if (expected.length !== actual.length) {
    throw new Error(`Resource-precedence capture length differs: Pascal ${expected.length}, production ${actual.length}`);
  }
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      throw new Error(`Resource-precedence first divergence at byte ${i + 1}: Pascal ${expected[i]}, production ${actual[i]}`);
    }
  }
  if (instance.exports.window_resource_precedence_resource_open_count() !== 2 ||
      instance.exports.window_resource_precedence_external_open_count() !== 2 ||
      instance.exports.window_resource_precedence_path_failures() !== 0 ||
      instance.exports.window_resource_precedence_open_result() !== 1 ||
      instance.exports.window_resource_precedence_io_result() !== 0 ||
      instance.exports.window_resource_precedence_entry_count() !== 2) {
    throw new Error('Resource-precedence file routes, cached header, or final IOResult differs');
  }
  console.log(`Direct compiled-Pascal / shared LibZoo TextWindow resource precedence: ${expected.length}/${expected.length} capture bytes match across embedded duplicate, forced external, and unmatched fallback routes.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
