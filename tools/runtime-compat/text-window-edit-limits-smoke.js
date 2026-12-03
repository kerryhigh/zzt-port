const fs = require('node:fs');

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) throw new Error('Usage: node text-window-edit-limits-smoke.js text_window_edit_limits.wasm');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_text_window_edit_limit_checks();
  if (result !== 0) throw new Error(`Shared text-window editor limit check returned ${result}`);
  const pointer = exports.text_window_edit_limit_output_ptr();
  const output = Array.from(new Int16Array(exports.memory.buffer, pointer, 14));
  const expected = [1024, 0, 0, 1, 65, 1, 65, 1024, 1, 65, 1, 65, 1, 65];
  if (output.some((value, index) => value !== expected[index])) {
    throw new Error(`Shared TextWindowEdit line-limit result differs: ${output.join(',')}`);
  }
  console.log('Shared TextWindowEdit: Enter splits at 1,023 lines and is ignored at the 1,024-line cap.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
