const fs = require('node:fs');
const path = require('node:path');

function locateStat(fixture) {
  let offset = 2 + 51;
  let cells = 0;
  while (cells < 1500) {
    if (offset + 3 > fixture.length) throw new Error('Truncated RLE map in self-alias fixture.');
    cells += fixture[offset] || 256;
    offset += 3;
  }
  if (cells !== 1500 || offset + 86 + 2 > fixture.length)
    throw new Error('Malformed RLE map or board-info block in self-alias fixture.');
  offset += 86;
  const count = fixture.readInt16LE(offset);
  if (count !== 1) throw new Error(`Expected one object stat, got ${count}.`);
  return offset + 2 + 33;
}

async function main() {
  const [wasmPath, fixturePath, outputPath] = process.argv.slice(2);
  if (!wasmPath || !fixturePath || !outputPath)
    throw new Error('Usage: compare-self-nonnil-alias.js <wasm> <Pascal .BRD> <Pascal .OUT>');

  const fixture = fs.readFileSync(fixturePath);
  const capture = fs.readFileSync(outputPath).toString('ascii').trim().split(/\s+/);
  if (fixture.readUInt16LE(0) + 2 !== fixture.length)
    throw new Error('Invalid self-alias board length.');

  const stat = locateStat(fixture);
  const pointerOffset = stat + 17;
  const dataLenOffset = stat + 23;
  const pointerBytes = fixture.subarray(pointerOffset, pointerOffset + 4);
  if (pointerBytes.every(value => value === 0))
    throw new Error('Pascal BoardClose did not capture a non-nil DOS pointer.');
  if (fixture.readInt16LE(dataLenOffset) !== -1)
    throw new Error('Expected a non-nil self-reference with DataLen=-1.');

  if (capture.join(' ') !== 'loaded 0 1 10 10 -1 1 1')
    throw new Error(`Direct Pascal self-alias state is unexpected: ${capture.join(' ')}`);

  // Numeric DOS pointers depend on the Turbo Pascal/DOS allocator. Pin all
  // deterministic bytes while separately requiring the raw pointer to be
  // nonzero and the Pascal probe to have observed the live allocation alias.
  const normalized = Buffer.from(fixture);
  normalized.fill(0, pointerOffset, pointerOffset + 4);
  const oracle = path.join(__dirname, 'oracle-outputs');
  if (!normalized.equals(fs.readFileSync(path.join(oracle, 'SELNNIL.BRD'))))
    throw new Error('Normalized Pascal self-alias .BRD differs from the pinned oracle.');
  if (fs.readFileSync(path.join(oracle, 'SELNNIL.OUT'), 'ascii').trim().split(/\s+/).join(' ') !== capture.join(' '))
    throw new Error('Pascal self-alias output differs from the pinned oracle.');

  const { instance } = await WebAssembly.instantiate(fs.readFileSync(wasmPath), {});
  const e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  let rc = e.run_self_nonnull_alias(fixture.length);
  if (rc !== 0) throw new Error(`Production zoo_board_open rejected the self-alias fixture: ${rc}.`);
  let actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const expected = [0, 1, 0, 10, 10, 0xff, 0xff, 1, 1, 1, 1];
  if (actual.length !== expected.length || actual.some((value, index) => value !== expected[index]))
    throw new Error(`BoardOpen self-alias fields differ: expected [${expected}], got [${actual}].`);

  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  rc = e.run_editor_brd_self_nonnull_alias(fixture.length);
  if (rc !== 0) throw new Error(`Production .BRD editor import rejected the self-alias fixture: ${rc}.`);
  actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const expectedEditor = [1, 0, 10, 10, 0xff, 0xff, 1, 1, 1, 1];
  if (actual.length !== expectedEditor.length || actual.some((value, index) => value !== expectedEditor[index]))
    throw new Error(`.BRD editor self-alias fields differ: expected [${expectedEditor}], got [${actual}].`);

  console.log('Direct Pascal retained a live non-nil self pointer; production BoardOpen and .BRD editor import matched its signed length and opaque alias identity.');
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
