const fs = require('node:fs');
const path = require('node:path');

function boardInfo(bytes) {
  if (bytes.length < 2 || bytes.readUInt16LE(0) + 2 !== bytes.length) throw new Error('Invalid board length.');
  let offset = 2 + 51, tiles = 0;
  while (tiles < 1500 && offset + 3 <= bytes.length) {
    tiles += bytes[offset] || 256;
    offset += 3;
  }
  offset += 86;
  if (tiles < 1500 || offset + 2 + 4 * 33 > bytes.length || bytes.readInt16LE(offset) !== 3)
    throw new Error('Invalid board or stat count.');
  offset += 2;
  return {
    lengths: Array.from({length: 4}, (_, i) => bytes.readInt16LE(offset + i * 33 + 23)),
    pointers: Array.from({length: 4}, (_, i) => bytes.subarray(offset + i * 33 + 17, offset + i * 33 + 21)),
    normalized: (() => { const copy = Buffer.from(bytes); for (let i = 0; i < 4; i++) copy.fill(0, offset + i * 33 + 17, offset + i * 33 + 21); return copy; })(),
  };
}
function nonzero(bytes) { return bytes.some(value => value !== 0); }
async function main() {
  const [wasmPath, fixturePath, outputPath, canonicalPath] = process.argv.slice(2);
  if (!canonicalPath) throw new Error('Usage: compare-negative-nonnull-alias.js <wasm> <input .BRD> <Pascal .OUT> <canonical .BRD>');
  const fixture = fs.readFileSync(fixturePath), capture = fs.readFileSync(outputPath), canonical = fs.readFileSync(canonicalPath);
  const pinnedDir = path.join(__dirname, 'oracle-outputs');
  const pinnedInput = boardInfo(fs.readFileSync(path.join(pinnedDir, 'NNEGZERO.BRD')));
  const pinnedCanonical = boardInfo(fs.readFileSync(path.join(pinnedDir, 'NNEGCAN.BRD')));
  const input = boardInfo(fixture), final = boardInfo(canonical);
  if (!capture.equals(fs.readFileSync(path.join(pinnedDir, 'NNEGZERO.OUT')))) throw new Error('Pascal normalized state differs from the pinned oracle.');
  if (!input.normalized.equals(pinnedInput.normalized) || !final.normalized.equals(pinnedCanonical.normalized))
    throw new Error('Pascal board differs from the pinned oracle outside environment-dependent pointer bytes.');
  if (input.lengths.join(',') !== '0,0,-1,-2' || final.lengths.join(',') !== '0,0,0,0')
    throw new Error('Unexpected Pascal DataLen sequence.');
  if (nonzero(input.pointers[0]) || !nonzero(input.pointers[1]) || nonzero(input.pointers[2]) || nonzero(input.pointers[3]))
    throw new Error('Unexpected initial DOS pointer nullness.');
  if (nonzero(final.pointers[0]) || final.pointers.slice(1).some(pointer => !pointer.equals(input.pointers[1])))
    throw new Error('Pascal BoardClose did not preserve the original DOS pointer alias topology.');
  const parts = capture.toString('utf8').trim().split(/\s+/);
  if (parts.shift() !== 'loaded' || parts.length !== 16 || parts.some(v => !/^-?\d+$/.test(v))) throw new Error('Malformed Pascal state capture.');
  const expected = parts.map(Number);
  const {instance} = await WebAssembly.instantiate(fs.readFileSync(wasmPath), {}), e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  const rc = e.run_negative_nonnull_alias(fixture.length);
  if (rc !== 0) throw new Error(`Production BoardOpen/BoardClose returned ${rc}.`);
  const actual = Buffer.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  if (actual.length < 16) throw new Error('Production output is too short.');
  const mismatch = expected.findIndex((value, i) => value !== actual[i]);
  if (mismatch >= 0) throw new Error(`State field ${mismatch}: Pascal=${expected[mismatch]}, production=${actual[mismatch]}; Pascal=[${expected}], production=[${Array.from(actual.subarray(0,16))}]`);
  const board = actual.subarray(16);
  if (!board.equals(canonical)) {
    let i = 0; while (i < Math.min(board.length, canonical.length) && board[i] === canonical[i]) i++;
    throw new Error(`Canonical BoardClose byte ${i}: Pascal=${canonical[i]}, production=${board[i]}; lengths ${canonical.length}/${board.length}.`);
  }
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  const safety = e.run_opaque_alias_safety(fixture.length);
  if (safety !== 0) throw new Error(`Production opaque-pointer lifecycle/safety regression returned ${safety}.`);
  console.log(`Pascal non-nil zero-length alias chain matched ${expected.length} state fields and ${canonical.length}/${canonical.length} BoardClose bytes.`);
  console.log('Production token regression: distinct identities, board reopen, editor replacement and .BRD cleanup avoid invalid frees.');
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
