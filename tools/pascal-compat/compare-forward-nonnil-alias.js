const fs = require('node:fs');
const path = require('node:path');

function locateStats(bytes) {
  let offset = 2 + 51;
  let cells = 0;
  while (cells < 1500) {
    if (offset + 3 > bytes.length) throw new Error('Truncated RLE map in forward-alias fixture.');
    cells += bytes[offset] || 256;
    offset += 3;
  }
  if (cells !== 1500 || offset + 86 + 2 > bytes.length)
    throw new Error('Malformed RLE map or board-info block in forward-alias fixture.');
  offset += 86;
  const count = bytes.readInt16LE(offset);
  if (count !== 3) throw new Error(`Expected three object stats, got ${count}.`);
  const stats = Array.from({ length: count + 1 }, (_, id) => offset + 2 + id * 33);
  if (stats[count] + 33 > bytes.length) throw new Error('Truncated stat table in forward-alias fixture.');
  return stats;
}

function compare(actual, expected, label) {
  if (actual.length !== expected.length)
    throw new Error(`${label} field count differs: expected ${expected.length}, got ${actual.length}.`);
  const index = actual.findIndex((value, i) => value !== expected[i]);
  if (index !== -1)
    throw new Error(`${label} first differing field ${index}: Pascal=${expected[index]}, production=${actual[index]}.`);
}

async function main() {
  const [wasmPath, fixturePath, outputPath] = process.argv.slice(2);
  if (!wasmPath || !fixturePath || !outputPath)
    throw new Error('Usage: compare-forward-nonnil-alias.js <wasm> <Pascal .BRD> <Pascal .OUT>');

  const fixture = fs.readFileSync(fixturePath);
  const capture = fs.readFileSync(outputPath).toString('ascii').trim();
  if (fixture.readUInt16LE(0) + 2 !== fixture.length)
    throw new Error('Invalid forward-alias board length.');
  const stats = locateStats(fixture);
  const dataLengthOffset = stats[1] + 23;
  const targetPointerOffset = stats[2] + 17;
  if (fixture.readInt16LE(dataLengthOffset) !== -2 || fixture.readInt16LE(stats[2] + 23) !== 0)
    throw new Error('Expected stat 1 DataLen=-2 and stat 2 DataLen=0.');
  const targetPointer = fixture.subarray(targetPointerOffset, targetPointerOffset + 4);
  if (targetPointer.every(value => value === 0))
    throw new Error('Direct Pascal BoardClose did not retain the target allocation pointer.');
  if (capture !== 'loaded 0 3 10 10 0 11 10 0 1 1 1 1')
    throw new Error(`Direct Pascal forward-alias output is unexpected: ${capture}`);

  const normalized = Buffer.from(fixture);
  normalized.fill(0, targetPointerOffset, targetPointerOffset + 4);
  const oracleDir = path.join(__dirname, 'oracle-outputs');
  if (!normalized.equals(fs.readFileSync(path.join(oracleDir, 'FWDNNIL.BRD'))))
    throw new Error('Normalized Pascal forward-alias .BRD differs from the pinned oracle.');
  if (fs.readFileSync(path.join(oracleDir, 'FWDNNIL.OUT'), 'ascii').trim() !== capture)
    throw new Error('Pascal forward-alias output differs from the pinned oracle.');

  const { instance } = await WebAssembly.instantiate(fs.readFileSync(wasmPath), {});
  const e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  let rc = e.run_forward_nonnull_alias(fixture.length);
  if (rc !== 0)
    throw new Error(`Production zoo_board_open rejected the Pascal-accepted forward alias: ${rc}.`);
  let actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const expectedBoard = [0, 3, 0, 10, 10, 0, 0, 1, 1, 11, 10, 0, 0, 1, 1, 1, 1, 0];
  compare(actual, expectedBoard, 'BoardOpen');

  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  rc = e.run_editor_brd_forward_nonnull_alias(fixture.length);
  if (rc !== 0)
    throw new Error(`Production .BRD editor import rejected the Pascal-accepted forward alias: ${rc}.`);
  actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const expectedEditor = [3, 0, 10, 10, 0, 0, 1, 1, 11, 10, 0, 0, 1, 1, 1, 1, 1];
  compare(actual, expectedEditor, '.BRD editor import');
  console.log('Direct Pascal and production BoardOpen/editor import match the controlled non-nil forward alias.');
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
