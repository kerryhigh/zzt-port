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
  const charLimitResult = exports.run_text_window_edit_char_limit_checks();
  if (charLimitResult !== 0) throw new Error(`Shared text-window character-limit check returned ${charLimitResult}`);
  const charLimitPointer = exports.text_window_edit_char_limit_output_ptr();
  const charLimit = Array.from(new Int16Array(exports.memory.buffer, charLimitPointer, 135));
  const expectedCharLimit = [];
  for (const [caseId, length, finalByte] of [[1, 42, 66], [2, 42, 65], [3, 42, 66]]) {
    expectedCharLimit.push(caseId, 1, length);
    for (let index = 0; index < 42; index++) {
      expectedCharLimit.push(index < length - 1 ? 65 : finalByte);
    }
  }
  if (charLimit.some((value, index) => value !== expectedCharLimit[index])) {
    throw new Error(`Shared TextWindowEdit character-limit result differs: ${charLimit.join(',')}`);
  }
  console.log('Shared TextWindowEdit: 42-character insert cap and last-character overwrite behavior match the source-derived cases.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
