const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: compare-transporter-touch.js TRANSPRT.OUT transporter.wasm');
}

const caseNames = ['transport-open', 'transport-reverse-chain', 'transport-wrong-way', 'transport-blocked', 'transport-same-way-chain'];
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== caseNames.length) {
  throw new Error(`Turbo Pascal Transporter output should contain ${caseNames.length} rows; got ${lines.length}`);
}

const expected = lines.map((line, index) => {
  const tokens = line.trim().split(/\s+/);
  const expectedPrefix = [caseNames[index], 'player'];
  if (tokens[0] !== expectedPrefix[0] || tokens[1] !== expectedPrefix[1]
      || tokens[4] !== 'delta' || tokens[7] !== 'sound') {
    throw new Error(`Turbo Pascal Transporter row ${index + 1} has an unexpected shape: ${line}`);
  }
  const playerX = Number(tokens[2]);
  const playerY = Number(tokens[3]);
  const deltaX = Number(tokens[5]);
  const deltaY = Number(tokens[6]);
  const priority = Number(tokens[8]);
  const soundLength = Number(tokens[9]);
  const sound = tokens.slice(10).map(Number);
  if (![playerX, playerY, deltaX, deltaY, priority, soundLength, ...sound].every(Number.isInteger)) {
    throw new Error(`Turbo Pascal Transporter row ${index + 1} contains a non-integer field`);
  }
  if (sound.length !== soundLength) {
    throw new Error(`Turbo Pascal Transporter row ${index + 1} declares ${soundLength} sound bytes, got ${sound.length}`);
  }
  return { name: caseNames[index], playerX, playerY, deltaX, deltaY, priority, soundLength, sound };
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_transporter_compat_checks();
  if (status !== 0) throw new Error(`Production Transporter capture returned ${status}`);

  const stride = 46;
  const output = new Int16Array(instance.exports.memory.buffer, instance.exports.transporter_output_ptr(), stride * caseNames.length);
  let comparedFields = 0;
  for (let caseIndex = 0; caseIndex < expected.length; caseIndex++) {
    const actual = expected[caseIndex];
    const offset = caseIndex * stride;
    const productionCase = output[offset];
    const playerX = output[offset + 1];
    const playerY = output[offset + 2];
    const deltaX = output[offset + 3];
    const deltaY = output[offset + 4];
    const moveCount = output[offset + 5];
    const movedFromX = output[offset + 6];
    const movedFromY = output[offset + 7];
    const movedToX = output[offset + 8];
    const movedToY = output[offset + 9];
    const pushCount = output[offset + 10];
    const soundCount = output[offset + 11];
    const priority = output[offset + 12];
    const soundLength = output[offset + 13];
    const sound = Array.from(output.slice(offset + 14, offset + 14 + actual.soundLength));

    const moved = actual.playerX !== 10 || actual.playerY !== 10;
    const expectedMoveCount = moved ? 1 : 0;
    // ElementTransporterMove tries the first non-walkable exit tile before it
    // recognizes a reverse-facing transporter, rejects a same-way chain, or
    // rejects a solid exit. The Pascal probe does not print this call count.
    const expectedPushCount = caseIndex === 1 || caseIndex === 3 || caseIndex === 4 ? 1 : 0;
    const expectedSoundCount = actual.priority >= 0 ? 1 : 0;
    const routeFields = [
      [productionCase, caseIndex, 'case index'],
      [playerX, actual.playerX, 'player x'],
      [playerY, actual.playerY, 'player y'],
      [deltaX, actual.deltaX, 'delta x'],
      [deltaY, actual.deltaY, 'delta y'],
      [moveCount, expectedMoveCount, 'move calls'],
      [movedFromX, moved ? 10 : -1, 'move source x'],
      [movedFromY, moved ? 10 : -1, 'move source y'],
      [movedToX, moved ? actual.playerX : -1, 'move destination x'],
      [movedToY, moved ? actual.playerY : -1, 'move destination y'],
      [pushCount, expectedPushCount, 'push calls'],
      [soundCount, expectedSoundCount, 'sound calls'],
      [priority, actual.priority, 'sound priority'],
      [soundLength, actual.soundLength, 'sound length'],
    ];
    for (const [got, want, field] of routeFields) {
      if (got !== want) {
        throw new Error(`${actual.name} ${field} differs: production ${got}, Turbo Pascal ${want}`);
      }
    }
    comparedFields += 6 + actual.sound.length;
    for (let byteIndex = 0; byteIndex < actual.sound.length; byteIndex++) {
      if (sound[byteIndex] !== actual.sound[byteIndex]) {
        throw new Error(`${actual.name} sound byte ${byteIndex} differs: production ${sound[byteIndex]}, Turbo Pascal ${actual.sound[byteIndex]}`);
      }
    }
  }

  console.log(`Turbo Pascal versus production ElementTransporterTouch: ${expected.length}/${expected.length} cases and ${comparedFields}/${comparedFields} direct player/delta/sound fields match; captured movement routes and sound call counts agree.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
