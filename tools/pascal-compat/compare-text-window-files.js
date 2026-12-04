const fs = require('node:fs');

function parseCases(bytes) {
  const records = [];
  let offset = 0;
  while (offset < bytes.length) {
    const start = offset;
    if (offset + 3 > bytes.length) throw new Error(`Truncated case header at byte ${offset}`);
    const caseId = bytes[offset++];
    const lineCount = bytes[offset] | (bytes[offset + 1] << 8);
    offset += 2;
    const lines = [];
    for (let line = 0; line < lineCount; line++) {
      if (offset >= bytes.length) throw new Error(`Truncated line length in case ${caseId}`);
      const length = bytes[offset++];
      if (offset + length > bytes.length) throw new Error(`Truncated line data in case ${caseId}`);
      lines.push(bytes.subarray(offset, offset + length));
      offset += length;
    }
    records.push({ caseId, start, end: offset, lines });
  }
  return records;
}

function firstDifferentByte(left, right) {
  const length = Math.min(left.length, right.length);
  for (let i = 0; i < length; i++) if (left[i] !== right[i]) return i;
  return left.length === right.length ? -1 : length;
}

(async () => {
  if (!process.argv[2] || !process.argv[3] || !process.argv[4]) {
    throw new Error('Usage: node compare-text-window-files.js <Pascal-output> <Pascal-missing-output> <window-file.wasm>');
  }
  const expected = fs.readFileSync(process.argv[2]);
  const missingExpected = fs.readFileSync(process.argv[3]);
  const module = await WebAssembly.compile(fs.readFileSync(process.argv[4]));
  const instance = await WebAssembly.instantiate(module, {});
  const runResult = instance.exports.run_window_file_checks();
  if (runResult !== 0) throw new Error(`Production window-file capture returned ${runResult}`);
  const outputLength = instance.exports.window_file_output_len();
  const actual = Buffer.from(new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_file_output_ptr(), outputLength));
  const openResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_results_ptr(), 11);
  const openIoResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_io_results_ptr(), 11);
  const openIoClearedResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_io_cleared_results_ptr(), 11);
  const expectedCases = parseCases(expected);
  const actualCases = parseCases(actual);
  if (expectedCases.length !== 10 || actualCases.length !== 11) {
    throw new Error(`Case count differs: Pascal content corpus=${expectedCases.length}, production=${actualCases.length}`);
  }
  let compared = 0;
  for (let index = 0; index < expectedCases.length; index++) {
    const oracle = expectedCases[index];
    const production = actualCases[index];
    if (oracle.caseId !== production.caseId) {
      throw new Error(`Case order differs at index ${index}: Pascal=${oracle.caseId}, production=${production.caseId}`);
    }
    if (oracle.lines.length !== production.lines.length) {
      throw new Error(`Case ${oracle.caseId} line count differs: Pascal=${oracle.lines.length}, production=${production.lines.length}`);
    }
    const expectedOpenResult = oracle.lines.length > 0 ? 1 : 0;
    if (openResults[oracle.caseId] !== expectedOpenResult) {
      throw new Error(`Case ${oracle.caseId} file-view route differs: production returned ${openResults[oracle.caseId]}, expected ${expectedOpenResult} from the Pascal line count`);
    }
    for (let line = 0; line < oracle.lines.length; line++) {
      const byte = firstDifferentByte(oracle.lines[line], production.lines[line]);
      if (byte >= 0) {
        throw new Error(`Case ${oracle.caseId}, line ${line + 1}, byte ${byte + 1} differs: Pascal=${oracle.lines[line][byte]}, production=${production.lines[line][byte]}`);
      }
      compared++;
    }
  }
  const expectedEnd = expectedCases[expectedCases.length - 1].end;
  const actualContentPrefix = actual.subarray(0, actualCases[actualCases.length - 2].end);
  const firstByte = firstDifferentByte(expected, actualContentPrefix);
  if (firstByte >= 0) throw new Error(`Serialized capture differs at byte ${firstByte + 1}: Pascal=${expected[firstByte]}, production=${actual[firstByte]}`);

  const missingCase = actualCases[actualCases.length - 1];
  if (missingCase.caseId !== 10 || missingCase.lines.length !== 0 || openResults[10] !== 0) {
    throw new Error(`Missing-file production route differs: id=${missingCase.caseId}, lines=${missingCase.lines.length}, open=${openResults[10]}`);
  }
  if (missingExpected.length !== 4 || missingExpected[0] !== 0 || missingExpected[1] !== 0) {
    throw new Error(`Malformed direct-Pascal missing-file output: ${missingExpected.toString('hex')}`);
  }
  const pascalIoResult = missingExpected[2] | (missingExpected[3] << 8);
  if (pascalIoResult !== 103) throw new Error(`Expected the pinned Pascal missing-file IOResult 103; got ${pascalIoResult}`);
  if (openIoResults[missingCase.caseId] !== pascalIoResult) {
    throw new Error(`Missing-file IOResult differs: Pascal=${pascalIoResult}, production=${openIoResults[missingCase.caseId]}`);
  }
  if (openIoClearedResults[missingCase.caseId] !== 0) {
    throw new Error(`Production IOResult was not cleared after observation: ${openIoClearedResults[missingCase.caseId]}`);
  }
  const pathFailures = instance.exports.window_file_path_failures();
  if (pathFailures !== 0) throw new Error(`Production path normalization failed ${pathFailures} route(s)`);
  if (expectedEnd !== expected.length) throw new Error('Unparsed bytes remain in the Pascal text-file corpus');
  console.log(`Direct Pascal / shared LibZoo text-file comparison: ${expectedCases.length}/${expectedCases.length} content routes and ${compared}/${compared} lines match; missing-file line_count and IOResult=${pascalIoResult} match 1/1; production IOResult clears to 0; ${pathFailures === 0 ? 11 : 0}/11 paths normalized`);
})().catch(error => { console.error(error); process.exitCode = 99; });
