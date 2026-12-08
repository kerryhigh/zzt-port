const fs = require('node:fs');
const path = require('node:path');

async function main() {
  const [wasmPath, fixturePath, outputPath] = process.argv.slice(2);
  if (!wasmPath || !fixturePath || !outputPath)
    throw new Error('Usage: compare-self-zero-alias.js <wasm> <Pascal .BRD> <Pascal .OUT>');
  const fixture = fs.readFileSync(fixturePath);
  const captureBytes = fs.readFileSync(outputPath);
  const oracle = path.join(__dirname, 'oracle-outputs');
  if (!fixture.equals(fs.readFileSync(path.join(oracle, 'SELZERO.BRD'))) ||
      !captureBytes.equals(fs.readFileSync(path.join(oracle, 'SELZERO.OUT'))))
    throw new Error('Fresh Pascal self-alias capture differs from the pinned oracle.');
  const capture = captureBytes.toString('utf8').trim().split(/\s+/);
  if (fixture.readUInt16LE(0) + 2 !== fixture.length)
    throw new Error('Invalid self-alias board length.');
  let offset = 2 + 51, cells = 0;
  while (cells < 1500 && offset + 3 <= fixture.length) {
    cells += fixture[offset] || 256;
    offset += 3;
  }
  offset += 86;
  if (cells < 1500 || offset + 2 + 4 * 33 > fixture.length || fixture.readInt16LE(offset) !== 3)
    throw new Error('Invalid self-alias board or stat count.');
  offset += 2;
  const lengths = Array.from({length: 4}, (_, i) => fixture.readInt16LE(offset + i * 33 + 23));
  if (lengths.join(',') !== '0,-1,0,0')
    throw new Error(`Expected a self-reference to stat 1; got DataLen values ${lengths}.`);
  if (capture.length !== 17 || capture[0] !== 'loaded' || capture.slice(1).some(value => !/^-?\d+$/.test(value)))
    throw new Error(`Malformed Pascal self-alias capture: ${capture.join(' ')}`);
  const values = capture.slice(1).map(Number);
  if (values[4] !== -1 || values[5] !== 0 || values[14] !== 1 || values[15] !== 1)
    throw new Error(`Pascal did not retain the controlled nil self-alias state: ${values}.`);

  const expected = [values[0], values[1]];
  for (let i = 0; i < 3; i++) {
    const at = 2 + i * 4;
    expected.push(values[at], values[at + 1]);
    const dataLen = values[at + 2] & 0xffff;
    expected.push(dataLen & 0xff, dataLen >>> 8, values[at + 3]);
  }
  expected.push(values[14], values[15]);

  const {instance} = await WebAssembly.instantiate(fs.readFileSync(wasmPath), {});
  const e = instance.exports;
  new Uint8Array(e.memory.buffer, e.input_ptr(), fixture.length).set(fixture);
  const rc = e.run_self_zero_alias(fixture.length);
  if (rc !== 0)
    throw new Error(`Production zoo_board_open rejected the Pascal self-alias fixture with error ${rc}.`);
  const actual = Array.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()));
  const mismatch = expected.findIndex((value, i) => value !== actual[i]);
  if (actual.length !== expected.length || mismatch >= 0)
    throw new Error(`Self-alias mismatch at field ${mismatch}: Pascal=[${expected}], production=[${actual}]`);
  console.log(`Pascal self-alias to a seeded nil stat matched production across ${expected.length} normalized fields.`);
}

main().catch(error => { console.error(error.message); process.exitCode = 1; });
