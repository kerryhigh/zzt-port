const fs = require('node:fs');

function parseCases(bytes) {
  const records = [];
  let offset = 0;
  while (offset < bytes.length) {
    if (offset + 4 > bytes.length) throw new Error(`Truncated save header at byte ${offset}`);
    const start = offset;
    const caseId = bytes[offset++];
    const success = bytes[offset++];
    const length = bytes[offset] | (bytes[offset + 1] << 8);
    offset += 2;
    if (offset + length > bytes.length) throw new Error(`Truncated save data in case ${caseId}`);
    records.push({ caseId, success, data: bytes.subarray(offset, offset + length), start, end: offset + length });
    offset += length;
  }
  return records;
}

function firstDifferentByte(left, right) {
  const length = Math.min(left.length, right.length);
  for (let i = 0; i < length; i++) if (left[i] !== right[i]) return i;
  return left.length === right.length ? -1 : length;
}

(async () => {
  if (!process.argv[2] || !process.argv[3]) {
    throw new Error('Usage: node compare-text-window-save-file.js <Pascal-output> <window-file.wasm>');
  }
  const expectedBytes = fs.readFileSync(process.argv[2]);
  const module = await WebAssembly.compile(fs.readFileSync(process.argv[3]));
  const instance = await WebAssembly.instantiate(module, {});
  const runResult = instance.exports.run_window_save_file_checks();
  if (runResult !== 0) throw new Error(`Production window-save capture returned ${runResult}`);
  const outputLength = instance.exports.window_save_file_output_len();
  const actualBytes = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_save_file_output_ptr(), outputLength));
  const expected = parseCases(expectedBytes);
  const actual = parseCases(actualBytes);
  if (expected.length !== 7 || actual.length !== 7) {
    throw new Error(`Save case count differs: Pascal=${expected.length}, production=${actual.length}`);
  }
  let comparedBytes = 0;
  for (let index = 0; index < expected.length; index++) {
    const oracle = expected[index];
    const production = actual[index];
    if (oracle.caseId !== production.caseId) throw new Error(`Save case order differs at ${index}: Pascal=${oracle.caseId}, production=${production.caseId}`);
    const expectedSuccess = oracle.caseId === 6 ? 0 : 1;
    if (oracle.success !== expectedSuccess || production.success !== expectedSuccess) {
      throw new Error(`Save case ${oracle.caseId} success differs: Pascal=${oracle.success}, production=${production.success}, expected=${expectedSuccess}`);
    }
    const byte = firstDifferentByte(oracle.data, production.data);
    if (byte >= 0) {
      throw new Error(`Save case ${oracle.caseId}, byte ${byte + 1} differs: Pascal=${oracle.data[byte]}, production=${production.data[byte]}; lengths ${oracle.data.length}/${production.data.length}`);
    }
    comparedBytes += oracle.data.length;
  }
  const pathFailures = instance.exports.window_save_file_path_failures();
  const modeFailures = instance.exports.window_save_file_mode_failures();
  if (pathFailures !== 0 || modeFailures !== 0) {
    throw new Error(`Production write route mismatches: paths=${pathFailures}, modes=${modeFailures}`);
  }
  if (firstDifferentByte(expectedBytes, actualBytes) >= 0) {
    throw new Error('Serialized Pascal and production save-corpus records differ.');
  }
  console.log(`Direct Pascal / shared LibZoo TextWindowSaveFile comparison: ${expected.length}/${expected.length} cases match, including failed open of an empty save; ${comparedBytes} successful output bytes and 7/7 filenames/MODE_WRITE routes match.`);
})().catch(error => { console.error(error); process.exitCode = 99; });
