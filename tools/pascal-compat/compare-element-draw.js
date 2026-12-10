const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-element-draw.js DRAWPRB.OUT oop_movement.wasm');
}

const starChars = [179, 47, 196, 92];
const transporterChars = [
  [94, 126, 94, 45],
  [118, 95, 118, 45],
  [40, 60, 40, 179],
  [41, 62, 41, 179],
];
const expectedRows = [];
const pascalValues = [];
for (const [label, startColor, phases] of [['15', 15, 4], ['14', 14, 4], ['255', 255, 1]]) {
  let color = startColor;
  for (let phase = 0; phase < phases; phase++) {
    color = (color + 1) & 0xff;
    if (color > 15) color = 9;
    const character = starChars[phase];
    expectedRows.push(`star-${label} ${phase} ${character} ${color}`);
    pascalValues.push(character, color);
  }
}
for (let direction = 0; direction < transporterChars.length; direction++) {
  for (let phase = 0; phase < 4; phase++) {
    const character = transporterChars[direction][phase];
    expectedRows.push(`transporter ${direction} ${phase} ${character}`);
    pascalValues.push(character);
  }
}
for (let direction = 0; direction < transporterChars.length; direction++) {
  for (let phase = 0; phase < 4; phase++) {
    const character = transporterChars[direction][phase];
    expectedRows.push(`transporter-tick ${direction} ${phase} 1 9 9 15 ${character}`);
    pascalValues.push(direction, phase, 1, 9, 9, 15, character);
  }
}
const playerGlyphCases = [];
for (let phase = 0; phase < 14; phase++) {
  const initialCharacter = phase % 2 === 0 ? 2 : 1;
  const character = initialCharacter === 2 ? 1 : 2;
  const color = phase % 2 === 1 ? 15 : (((phase % 7) + 1) << 4) | 15;
  playerGlyphCases.push({
    name: `phase-${String(phase).padStart(2, '0')}`,
    character,
    color,
    remaining: 1,
    writes: [[9, 9, color, character]],
  });
}
playerGlyphCases.push(
  { name: 'energized-expires', character: 1, color: 31, remaining: 0, writes: [[9, 9, 31, 1], [9, 9, 31, 1]] },
  { name: 'normal-character-reset', character: 2, color: 31, remaining: 0, writes: [[9, 9, 31, 2]] },
  { name: 'normal-color-reset', character: 2, color: 31, remaining: 0, writes: [[9, 9, 31, 2]] },
  { name: 'normal-stable', character: 2, color: 31, remaining: 0, writes: [] },
);
for (const playerCase of playerGlyphCases) {
  const fields = [playerCase.character, playerCase.color, playerCase.remaining, playerCase.writes.length,
    ...playerCase.writes.flat()];
  expectedRows.push(`player ${playerCase.name} ${fields.join(' ')}`);
  pascalValues.push(...fields);
}
for (const [name, torchTicks, energizerTicks, priority, bytes] of [
  ['torch-expiry', 0, 0, 3, [48, 1, 32, 1, 16, 1]],
  ['energizer-warning', 0, 10, 9, [32, 3, 26, 3, 23, 3, 22, 3, 21, 3, 19, 3, 16, 3]],
]) {
  const fields = [torchTicks, energizerTicks, 1, 0, priority, 1, 1, 1, 1, bytes.length,
    ...bytes, ...Array.from({ length: 14 - bytes.length }, () => 0)];
  expectedRows.push(`player-sound ${name} ${fields.join(' ')}`);
  pascalValues.push(...fields);
}
for (const [name, timerTicks, finalBoardTimeSec, finalBoardTimeHsec, priority, bytes] of [
  ['countdown-before-due', 16, 9, 0, -1, []],
  ['countdown-warning', 17, 10, 102, 3, [64, 6, 69, 6, 64, 6, 53, 6, 64, 6, 69, 6, 64, 10]],
]) {
  const fields = [timerTicks, finalBoardTimeSec, finalBoardTimeHsec, 20, 100, 1, 0, priority,
    bytes.length > 0 ? 1 : 0, 1, 1, 1, bytes.length,
    ...bytes, ...Array.from({ length: 14 - bytes.length }, () => 0)];
  expectedRows.push(`player-countdown-sound ${name} ${fields.join(' ')}`);
  pascalValues.push(...fields);
}
for (const [direction, character] of [[0, 16], [1, 17], [2, 30], [3, 31]]) {
  expectedRows.push(`pusher ${direction} ${character}`);
  pascalValues.push(direction, character);
}
for (const [p1, character] of [[0, 250], [1, 250], [2, 249], [3, 248], [4, 111], [5, 79]]) {
  expectedRows.push(`duplicator ${p1} ${character}`);
  pascalValues.push(p1, character);
}
for (const p1 of [0, 1, 65, 130, 255, 256, -1]) {
  const character = p1 & 0xFF;
  expectedRows.push(`object ${p1} ${character}`);
  pascalValues.push(p1, character);
}
const lineChars = [249, 208, 210, 186, 181, 188, 187, 185, 198, 200, 201, 204, 205, 202, 203, 206];
for (let mask = 0; mask < lineChars.length; mask++) {
  expectedRows.push(`line ${mask} ${lineChars[mask]}`);
  pascalValues.push(mask, lineChars[mask]);
}
for (const p1 of [-1, 0, 1, 2, 8, 207, 208, 255, 256]) {
  const storedP1 = p1 & 0xFF;
  const character = storedP1 <= 1 ? 11 : (48 + storedP1) & 0xFF;
  expectedRows.push(`bomb ${p1} ${storedP1} ${character}`);
  pascalValues.push(p1, storedP1, character);
}
const spinningGunChars = [24, 24, 26, 26, 25, 25, 27, 27];
for (let tick = 0; tick < 16; tick++) {
  const character = spinningGunChars[tick % 8];
  expectedRows.push(`spinning ${tick} ${character}`);
  pascalValues.push(tick, character);
}
expectedRows.push('blink-wall 206');
pascalValues.push(206);
const conveyorCWChars = [179, 47, 196, 92];
const conveyorCCWChars = [92, 196, 47, 179];
for (let tick = 0; tick < 24; tick++) {
  const cwCharacter = conveyorCWChars[Math.floor(tick / 3) % 4];
  expectedRows.push(`conveyor-cw ${tick} ${cwCharacter}`);
  pascalValues.push(tick, cwCharacter);
  const ccwCharacter = conveyorCCWChars[Math.floor(tick / 2) % 4];
  expectedRows.push(`conveyor-ccw ${tick} ${ccwCharacter}`);
  pascalValues.push(tick, ccwCharacter);
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== expectedRows.length) {
  throw new Error(`Turbo Pascal element draw output should contain ${expectedRows.length} rows; got ${rows.length}`);
}
for (let i = 0; i < rows.length; i++) {
  if (rows[i] !== expectedRows[i]) {
    throw new Error(`Turbo Pascal element draw row ${i + 1} differs: got "${rows[i]}", expected "${expectedRows[i]}"`);
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_element_draw_capture_checks();
  if (status !== 0) throw new Error(`Production element draw capture returned ${status}`);

  const pointer = instance.exports.element_draw_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, pascalValues.length);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const start = Math.max(0, i - 3);
      const end = Math.min(pascalValues.length, i + 4);
      throw new Error(`Element draw value ${i + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}; expected[${start}..${end - 1}]=[${pascalValues.slice(start, end)}], production=[${Array.from(productionValues.slice(start, end))}]`);
    }
  }

  console.log('Turbo Pascal versus production element behavior: Star/Transporter/Player drawing, Player torch-expiry, energizer, and time-limit countdown sound queues, Pusher, Duplicator, Object, Bomb byte behavior, all Line masks, Spinning Gun, Blink Wall, and 24 Conveyor ticks match.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
