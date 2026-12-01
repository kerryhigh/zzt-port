const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-sound-parse.js SNDPRB.OUT sound_parse.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const caseCount = 31;
if (lines.length !== caseCount) {
  throw new Error(`Turbo Pascal SoundParse output should contain ${caseCount} rows; got ${lines.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const inputPointer = instance.exports.sound_input_ptr();
  const outputPointer = instance.exports.sound_output_ptr();
  const inputMemory = new Uint8Array(instance.exports.memory.buffer);
  const outputMemory = new Uint8Array(instance.exports.memory.buffer);
  let matchedInputBytes = 0;
  let matchedOutputBytes = 0;

  for (let row = 0; row < caseCount; row++) {
    const values = lines[row].trim().split(/\s+/).map(Number);
    if (values.length < 3 || values[0] !== row + 1) {
      throw new Error(`Malformed Turbo Pascal SoundParse row ${row + 1}: ${lines[row]}`);
    }
    const inputLength = values[1];
    const outputLengthIndex = 2 + inputLength;
    if (inputLength < 0 || inputLength > 255 || values.length <= outputLengthIndex) {
      throw new Error(`Turbo Pascal SoundParse row ${row + 1} has invalid input length ${inputLength}`);
    }
    const inputBytes = values.slice(2, outputLengthIndex);
    const outputLength = values[outputLengthIndex];
    const expectedOutput = values.slice(outputLengthIndex + 1);
    if (inputBytes.length !== inputLength || outputLength < 0 || outputLength > 255
        || expectedOutput.length !== outputLength) {
      throw new Error(`Turbo Pascal SoundParse row ${row + 1} has inconsistent lengths`);
    }

    inputMemory.set(inputBytes, inputPointer);
    const actualLength = instance.exports.run_sound_parse_from_input(inputLength);
    if (actualLength !== outputLength) {
      throw new Error(`SoundParse case ${row + 1} output length differs: production=${actualLength}, Turbo Pascal=${outputLength}`);
    }
    const actualOutput = outputMemory.slice(outputPointer, outputPointer + actualLength);
    for (let index = 0; index < outputLength; index++) {
      if (actualOutput[index] !== expectedOutput[index]) {
        throw new Error(`SoundParse case ${row + 1} output byte ${index + 1} differs: production=${actualOutput[index]}, Turbo Pascal=${expectedOutput[index]}`);
      }
      matchedOutputBytes++;
    }
    matchedInputBytes += inputLength;
  }

  console.log(`Direct Turbo Pascal versus production SoundParse: ${caseCount}/${caseCount} grammar and boundary cases match; ${matchedInputBytes} input bytes staged and ${matchedOutputBytes}/${matchedOutputBytes} parsed bytes match, including embedded NUL bytes.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
