const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const [wasmPath, fixturePath, outputPath] = process.argv.slice(2);
  if (!wasmPath || !fixturePath || !outputPath)
    throw new Error('Usage: compare-negative-zero-alias.js <wasm> <Pascal .BRD> <Pascal .OUT>');
  const fixture = fs.readFileSync(fixturePath);
  const capture = fs.readFileSync(outputPath);
  for (const [name, actual] of [['ZNEGZERO.BRD', fixture], ['ZNEGZERO.OUT', capture]]) {
    const pinned = fs.readFileSync(path.join(__dirname, 'oracle-outputs', name));
    if (!actual.equals(pinned)) throw new Error(`Fresh Pascal ${name} differs from the pinned oracle.`);
  }
  if (fixture.readUInt16LE(0) + 2 !== fixture.length) throw new Error('Invalid Pascal board length.');
  let offset = 2 + 51, tiles = 0;
  while (tiles < 1500 && offset + 3 <= fixture.length) {
    tiles += fixture[offset] || 256;
    offset += 3;
  }
  offset += 86;
  if (tiles < 1500 || offset + 2 + 4 * 33 > fixture.length || fixture.readInt16LE(offset) !== 3)
    throw new Error('Invalid Pascal board or stat count.');
  offset += 2;
  const lengths = Array.from({length: 4}, (_, i) => fixture.readInt16LE(offset + i * 33 + 23));
  if (lengths.join(',') !== '0,0,-1,-2') throw new Error(`Unexpected Pascal DataLen chain: ${lengths}.`);
  for (let i = 0; i < 4; i++) {
    if (fixture.readUInt32LE(offset + i * 33 + 17) !== 0)
      throw new Error(`Stat ${i} has a non-nil Pascal wire pointer.`);
  }
  const parts = capture.toString('utf8').trim().split(/\s+/);
  if (parts.shift() !== 'loaded' || parts.length !== 16 || parts.some(v => !/^-?\d+$/.test(v)))
    throw new Error('Malformed Pascal negative-to-zero alias capture.');
  const expected = parts.map(Number);
  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(wasm, {});
  const e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  const rc = e.run_negative_zero_alias(fixture.length);
  if (rc !== 0) throw new Error(`Production BoardOpen rejected the Pascal fixture with error ${rc}.`);
  const actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  if (actual.length !== expected.length) throw new Error(`Expected ${expected.length} fields; production returned ${actual.length}.`);
  const index = expected.findIndex((value, i) => value !== actual[i]);
  if (index >= 0) throw new Error(`Field ${index}: Pascal=${expected[index]}, production=${actual[index]}; Pascal=[${expected}], production=[${actual}]`);
  console.log(`Pascal BoardOpen negative-to-zero alias chain matched production across ${expected.length} normalized fields.`);
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
