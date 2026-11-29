const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-shoot.js OOPSHOT.OUT oop_label.wasm');
}

const caseCount = 2;
const stride = 265;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== caseCount) {
  throw new Error(`Turbo Pascal OOP SHOOT output should contain ${caseCount} rows; got ${lines.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_shoot_sound_checks();
  if (status !== 0) throw new Error(`Production OOP SHOOT harness returned ${status}`);
  const pointer = instance.exports.oop_shoot_sound_output_ptr();
  const production = new Int32Array(instance.exports.memory.buffer, pointer, caseCount * stride);
  let comparedFields = 0;

  for (let row = 0; row < caseCount; row++) {
    const expected = lines[row].trim().split(/\s+/).map(Number);
    if (expected.length < 10 || expected[0] !== row + 1) {
      throw new Error(`Malformed Turbo Pascal OOP SHOOT row ${row + 1}: ${lines[row]}`);
    }
    const bufferLength = expected[7];
    if (bufferLength < 0 || bufferLength > 255 || expected.length !== 10 + bufferLength) {
      throw new Error(`Turbo Pascal OOP SHOOT row ${row + 1} has invalid buffer length ${bufferLength}`);
    }

    const base = row * stride;
    const fields = [
      ['case', 0], ['position', 1], ['cycle', 2], ['priority', 3],
      ['playing', 4], ['buffer position', 5], ['duration counter', 6],
      ['buffer length', 7], ['queue blocked', 8], ['sound enabled', 9]
    ];
    for (const [name, offset] of fields) {
      if (production[base + offset] !== expected[offset]) {
        throw new Error(`OOP SHOOT case ${row + 1} ${name} differs: production=${production[base + offset]}, Pascal=${expected[offset]}`);
      }
      comparedFields++;
    }
    for (let i = 0; i < bufferLength; i++) {
      const actual = production[base + 10 + i];
      const wanted = expected[10 + i];
      if (actual !== wanted) {
        throw new Error(`OOP SHOOT case ${row + 1} queue byte ${i + 1} differs: production=${actual}, Pascal=${wanted}`);
      }
      comparedFields++;
    }
  }

  console.log(`Turbo Pascal versus production OOP #SHOOT sound producer: ${caseCount}/${caseCount} success/blocked cases match (${comparedFields} state and active queue fields).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
