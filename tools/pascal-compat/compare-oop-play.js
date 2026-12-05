const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-play.js OOPPLAY.OUT oop_label.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const caseCount = 6;
const stride = 266;
if (lines.length !== caseCount) {
  throw new Error(`Turbo Pascal OOP PLAY output should contain ${caseCount} rows; got ${lines.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const runResult = instance.exports.run_oop_play_sound_checks();
  if (runResult !== 0) throw new Error(`Production OOP PLAY harness returned ${runResult}`);
  const outputPointer = instance.exports.oop_play_sound_output_ptr();
  const production = new Int32Array(instance.exports.memory.buffer, outputPointer, caseCount * stride);
  let comparedFields = 0;

  for (let rowIndex = 0; rowIndex < caseCount; rowIndex++) {
    const expected = lines[rowIndex].trim().split(/\s+/).map(Number);
    if (expected.length < 11 || expected[0] !== rowIndex + 1) {
      throw new Error(`Malformed Turbo Pascal OOP PLAY row ${rowIndex + 1}: ${lines[rowIndex]}`);
    }
    const bufferLength = expected[8];
    if (bufferLength < 0 || bufferLength > 255 || expected.length !== 11 + bufferLength) {
      throw new Error(`Turbo Pascal OOP PLAY row ${rowIndex + 1} has invalid buffer length ${bufferLength}`);
    }
    const base = rowIndex * stride;
    const stateFields = expected.slice(0, 11);
    for (let field = 0; field < stateFields.length; field++) {
      const actual = production[base + field];
      if (actual !== stateFields[field]) {
        throw new Error(`OOP PLAY case ${rowIndex + 1} state field ${field}: production ${actual}, Pascal ${stateFields[field]}`);
      }
      comparedFields++;
    }
    for (let byte = 0; byte < bufferLength; byte++) {
      const actual = production[base + 11 + byte];
      const wanted = expected[11 + byte];
      if (actual !== wanted) {
        throw new Error(`OOP PLAY case ${rowIndex + 1} queue byte ${byte}: production ${actual}, Pascal ${wanted}`);
      }
      comparedFields++;
    }
    for (let byte = bufferLength; byte < 255; byte++) {
      if (production[base + 11 + byte] !== -1) {
        throw new Error(`Production OOP PLAY case ${rowIndex + 1} has an unnormalized inactive queue byte ${byte}`);
      }
    }
  }

  console.log(`Direct Turbo Pascal versus production OOP PLAY sound path: ${caseCount}/${caseCount} cases and ${comparedFields}/${comparedFields} state/queue fields match (normal, empty, sequential append, active-buffer trim, blocked queue, and the 128-note short-string boundary).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
