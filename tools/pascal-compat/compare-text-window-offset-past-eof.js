const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-text-window-offset-past-eof.js TWTOFF.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  if (expected.length !== 7) throw new Error(`Direct Pascal offset-past-EOF capture has ${expected.length} bytes; expected 7`);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_resource_offset_past_eof_checks();
  if (result !== 0) throw new Error(`Production resource-offset-past-EOF capture returned ${result}`);
  const length = instance.exports.window_resource_offset_past_eof_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_offset_past_eof_output_ptr(), length));
  const names = [
    'open result', 'line count low byte', 'line count high byte',
    'cached entry count low byte', 'cached entry count high byte',
    'post-call IOResult low byte', 'post-call IOResult high byte'
  ];
  if (actual.length !== expected.length) {
    throw new Error(`Resource-offset-past-EOF capture length differs: Pascal ${expected.length}, production ${actual.length}`);
  }
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      throw new Error(`Direct Pascal/shared LibZoo offset-past-EOF first divergence at ${names[i]} (byte ${i + 1}): Pascal ${expected[i]}, production ${actual[i]}`);
    }
  }
  console.log(`Direct compiled-Pascal/shared LibZoo resource-offset-past-EOF capture: ${expected.length}/${expected.length} defined fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
