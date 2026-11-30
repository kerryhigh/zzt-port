const fs = require('node:fs');

const [pascalPath, wasmPath, attackNoFollowerPath, attackFollowerPath, devianceRandomPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath || !attackNoFollowerPath || !attackFollowerPath || !devianceRandomPath) {
  throw new Error('Usage: node compare-centipede-tick.js CENTIP.OUT oop_movement.wasm CENTIA1.OUT CENTIA2.OUT CENTIA3.OUT');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .filter((row) => /^(follow|reverse|perpendicular-first-open|perpendicular-second-open|perpendicular-prior-open|segment-pending|segment-head|segment-linked|detached-first-neighbor|detached-second-neighbor|detached-third-neighbor) /.test(row));
const caseNames = ['follow', 'reverse', 'perpendicular-first-open', 'perpendicular-second-open', 'perpendicular-prior-open', 'segment-pending', 'segment-head', 'segment-linked', 'detached-first-neighbor', 'detached-second-neighbor', 'detached-third-neighbor'];
const tickStateFieldCount = 40;
const videoWriteCapacity = 16;
const videoWriteFieldCount = 5;
const tickOutputStride = tickStateFieldCount + 1 + videoWriteCapacity * videoWriteFieldCount;
if (rows.length !== caseNames.length) {
  throw new Error(`Turbo Pascal Centipede tick output should contain ${caseNames.length} cases; got ${rows.length}`);
}

const pascalValues = [];
let totalVideoWriteEvents = 0;
for (let i = 0; i < rows.length; i++) {
  const match = rows[i].match(/^(follow|reverse|perpendicular-first-open|perpendicular-second-open|perpendicular-prior-open|segment-pending|segment-head|segment-linked|detached-first-neighbor|detached-second-neighbor|detached-third-neighbor) seed (-?\d+) draws (.*?) count (-?\d+) (.*?) row (.*?) stat1-tile (-?\d+) (-?\d+) seed-after (-?\d+) writes (-?\d+)(.*)$/);
  if (!match) throw new Error(`Malformed Turbo Pascal Centipede tick case ${i + 1}: ${rows[i]}`);
  const expectedSeed = [0, 256, 256, 256, 256, 0, 0, 0, 0, 0, 0][i];
  const expectedSeedAfter = [1, 1260005663, 1260005663, 1260005663, 1260005663, 0, 0, 0, 1, 1, 1][i];
  if (match[1] !== caseNames[i]
      || Number(match[2]) !== expectedSeed
      || Number(match[9]) !== expectedSeedAfter) {
    throw new Error(`Unexpected Turbo Pascal Centipede fixture state in case ${i + 1}: ${rows[i]}`);
  }

  const drawText = match[3].trim();
  const draws = drawText ? drawText.split(/\s+/).map(Number) : [];
  const statCount = Number(match[4]);
  const statValues = Array.from({ length: 3 }, () => Array(8).fill(-1));
  const statPattern = /s([123]) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+)/g;
  let statMatch;
  let parsedStats = 0;
  let remainder = match[5];
  while ((statMatch = statPattern.exec(match[5])) !== null) {
    const statIndex = Number(statMatch[1]) - 1;
    statValues[statIndex] = statMatch.slice(2).map(Number);
    parsedStats++;
  }
  remainder = remainder.replace(statPattern, '').trim();
  if (remainder || parsedStats !== statCount) {
    throw new Error(`Malformed Centipede stat snapshot in case ${i + 1}: ${match[5]}`);
  }

  const tiles = match[6].trim().split(/\s+/).map(Number);
  if (tiles.length !== 8) throw new Error(`Expected four Centipede row tiles in case ${i + 1}`);
  const randomMaxima = i === 0 || i >= 8 ? [10, -1, -1]
    : i >= 1 && i <= 4 ? [10, 2, 2] : [-1, -1, -1];
  pascalValues.push(
    i + 1,
    draws.length,
    ...randomMaxima,
    statCount,
    ...statValues.flat(),
    ...tiles,
    Number(match[7]),
    Number(match[8]),
  );

  const writeCount = Number(match[10]);
  const writeFields = match[11].trim() ? match[11].trim().split(/\s+/).map(Number) : [];
  if (!Number.isInteger(writeCount) || writeCount < 0 || writeCount > videoWriteCapacity
      || writeFields.length !== writeCount * videoWriteFieldCount
      || writeFields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Centipede video-write capture in case ${i + 1}: ${rows[i]}`);
  }
  totalVideoWriteEvents += writeCount;
  for (let writeIndex = 0; writeIndex < writeCount; writeIndex++) {
    const writeOffset = writeIndex * videoWriteFieldCount;
    if (writeFields[writeOffset + 3] !== 1) {
      throw new Error(`Expected single-character BoardDrawTile write in case ${i + 1}, event ${writeIndex + 1}`);
    }
  }
  pascalValues.push(writeCount, ...writeFields);
  for (let writeIndex = writeCount; writeIndex < videoWriteCapacity; writeIndex++) {
    pascalValues.push(-1, -1, -1, -1, -1);
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_centipede_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Centipede tick capture returned ${status}`);

  const pointer = instance.exports.centipede_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseNames.length * tickOutputStride);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / tickOutputStride);
      const field = i % tickOutputStride;
      const label = field >= tickStateFieldCount
        ? `video-write capture field ${field - tickStateFieldCount + 1}`
        : `state field ${field + 1}`;
      throw new Error(`Centipede tick case ${caseIndex + 1} ${label} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  console.log(`Turbo Pascal versus production Centipede ticks: chain following, boxed reversal, perpendicular/prior-tile choices, detached-segment first/second/third neighbors, segment pending/head/linked states, RNG order, stat links, and tiles/colors match across ${caseNames.length} cases (${caseNames.length * tickStateFieldCount} state fields); ${totalVideoWriteEvents} ordered video writes match in the same cases.`);

  const attackRows = [attackNoFollowerPath, attackFollowerPath, devianceRandomPath]
    .map((path) => fs.readFileSync(path, 'ascii').trim());
  const attackCaseNames = ['attack-no-follower', 'attack-follower', 'deviance-random'];
  if (attackRows.length !== attackCaseNames.length) {
    throw new Error(`Turbo Pascal Centipede player-attack output should contain ${attackCaseNames.length} cases; got ${attackRows.length}`);
  }
  const attackValues = [];
  for (let i = 0; i < attackRows.length; i++) {
    const [name, ...rawValues] = attackRows[i].split(/\s+/);
    const values = rawValues.map(Number);
    if (name !== attackCaseNames[i] || values.length !== 87 || values.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal Centipede attack case ${i + 1}: ${attackRows[i]}`);
    }
    attackValues.push(...values);
  }
  const attackStatus = instance.exports.run_centipede_attack_capture_checks();
  if (attackStatus !== 0) throw new Error(`Production Centipede attack capture returned ${attackStatus}`);
  const attackPointer = instance.exports.centipede_attack_output_ptr();
  const attackProductionValues = new Int32Array(instance.exports.memory.buffer,
    attackPointer, attackCaseNames.length * 87);
  for (let i = 0; i < attackValues.length; i++) {
    if (attackProductionValues[i] !== attackValues[i]) {
      const caseIndex = Math.floor(i / 87);
      const field = i % 87;
      throw new Error(`Centipede player-attack case ${attackCaseNames[caseIndex]} field ${field + 1} differs: production ${attackProductionValues[i]}, Turbo Pascal ${attackValues[i]}`);
    }
  }
  console.log(`Turbo Pascal versus production Centipede Head routes: player attacks with/without a follower and P2 random-direction selection match state, RNG draw order, and sound across ${attackCaseNames.length} cases (${attackCaseNames.length * 87} fields).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
