const fs = require('node:fs');

(async () => {
  if (!process.argv[2]) throw new Error('Expected a window-file WASM module path');
  const module = await WebAssembly.compile(fs.readFileSync(process.argv[2]));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_file_checks();
  if (result !== 0) throw new Error(`Window-file capture returned ${result}`);
  const pathFailures = instance.exports.window_file_path_failures();
  if (pathFailures !== 0) throw new Error(`Window-file path normalization had ${pathFailures} mismatch(es)`);

  const length = instance.exports.window_file_output_len();
  if (length <= 0) throw new Error('Window-file capture produced no bytes');
  const output = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_file_output_ptr(), length);
  const openResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_results_ptr(), 11);
  let offset = 0;
  let cases = 0;
  while (offset < output.length) {
    if (offset + 3 > output.length) throw new Error('Truncated window-file case header');
    const caseId = output[offset];
    const lineCount = output[offset + 1] | (output[offset + 2] << 8);
    const expectedOpenResult = lineCount > 0 ? 1 : 0;
    if (caseId !== cases || openResults[caseId] !== expectedOpenResult) {
      throw new Error(`Window-file open result for case ${caseId} was ${openResults[caseId]}; expected ${expectedOpenResult} from line count ${lineCount}`);
    }
    offset += 3;
    for (let line = 0; line < lineCount; line++) {
      if (offset >= output.length) throw new Error('Truncated window-file line length');
      const lineLength = output[offset++];
      if (offset + lineLength > output.length) throw new Error('Truncated window-file line data');
      offset += lineLength;
    }
    cases++;
  }
  if (cases !== 11) throw new Error(`Captured ${cases} window-file routes; expected 11`);
  console.log(`Shared LibZoo text-file smoke: ${cases} path and line captures completed`);
})().catch(error => { console.error(error); process.exitCode = 99; });
