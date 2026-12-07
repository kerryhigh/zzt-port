const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const [wasmPath, fixturePath, outputPath] = process.argv.slice(2);
  if (!wasmPath || !fixturePath || !outputPath)
    throw new Error('Usage: compare-forward-zero-alias.js <wasm> <Pascal .BRD> <Pascal .OUT>');
  const fixture = fs.readFileSync(fixturePath), capture = fs.readFileSync(outputPath);
  const pinned = path.join(__dirname, 'oracle-outputs');
  if (!fixture.equals(fs.readFileSync(path.join(pinned, 'FWDZERO.BRD'))) ||
      !capture.equals(fs.readFileSync(path.join(pinned, 'FWDZERO.OUT'))))
    throw new Error('Fresh Pascal forward-alias capture differs from the pinned oracle.');
  if (fixture.readUInt16LE(0) + 2 !== fixture.length) throw new Error('Invalid board length.');
  let offset = 2 + 51, tiles = 0;
  while (tiles < 1500 && offset + 3 <= fixture.length) { tiles += fixture[offset] || 256; offset += 3; }
  offset += 86;
  if (tiles < 1500 || offset + 2 + 4 * 33 > fixture.length || fixture.readInt16LE(offset) !== 3)
    throw new Error('Invalid board or stat count.');
  offset += 2;
  const lengths = Array.from({length: 4}, (_, i) => fixture.readInt16LE(offset + i * 33 + 23));
  if (lengths.join(',') !== '0,-2,0,0') throw new Error(`Unexpected DataLen sequence: ${lengths}.`);
  const parts = capture.toString('utf8').trim().split(/\s+/);
  if (parts.shift() !== 'loaded' || parts.length !== 16 || parts.some(value => !/^-?\d+$/.test(value)))
    throw new Error('Malformed Pascal forward-alias capture.');
  const expected = parts.map(Number);
  const {instance} = await WebAssembly.instantiate(fs.readFileSync(wasmPath), {}), e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  const rc = e.run_negative_zero_alias(fixture.length);
  if (rc !== 0) throw new Error(`Production BoardOpen rejected the Pascal forward-alias fixture with error ${rc}.`);
  const actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const mismatch = expected.findIndex((value, i) => value !== actual[i]);
  if (actual.length !== expected.length || mismatch >= 0)
    throw new Error(`Forward alias mismatch at field ${mismatch}: Pascal=[${expected}], production=[${actual}]`);
  console.log(`Pascal forward alias to a seeded nil stat matched production across ${expected.length} normalized fields.`);
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
