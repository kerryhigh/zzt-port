const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-player-damage-sound.js DAMAGE.OUT oop_movement.wasm');
}

const labels = [
  'damage-nonlethal', 'damage-lethal', 'damage-reenter',
  'damage-stat-bullet', 'damage-stat-object', 'damage-stat-other',
];
const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const soundCapacity = 26;
const rowStride = 10 + soundCapacity + 2 + 5;
const stateFieldNames = [
  'health', 'player element', 'player color', 'touched tile element', 'touched tile color',
  'message length', 'stat count', 'message timer P2', 'sound priority', 'sound length',
];
const expectedRows = [];

for (const label of labels) {
  const line = lines.find(candidate => candidate.startsWith(label + ' '));
  if (!line) throw new Error('Turbo Pascal DAMAGE.OUT is missing the ' + label + ' row');
  const pattern = new RegExp('^' + label
    + ' health (-?\\d+) player (-?\\d+) (-?\\d+) tile (-?\\d+) (-?\\d+)'
    + ' message "([^"]*)" stats (-?\\d+)(?: (-?\\d+))?'
    + ' sound (-?\\d+) (-?\\d+)((?: -?\\d+)*) delta (-?\\d+) (-?\\d+)$');
  const match = line.match(pattern);
  if (!match) throw new Error('Malformed Turbo Pascal ' + label + ' row: ' + line);

  const message = match[6];
  const soundBytes = match[11].trim() ? match[11].trim().split(/\s+/).map(Number) : [];
  const soundLength = Number(match[10]);
  if (soundBytes.length !== soundLength) {
    throw new Error(label + ' sound length says ' + soundLength + ', but the row contains ' + soundBytes.length + ' bytes');
  }
  if (soundBytes.length > soundCapacity || message.length > 5) {
    throw new Error(label + ' exceeds the fixed capture capacity');
  }
  const statCount = Number(match[7]);
  const statP2 = match[8] === undefined ? -1 : Number(match[8]);
  expectedRows.push({
    label,
    state: [
      Number(match[1]), Number(match[2]), Number(match[3]), Number(match[4]), Number(match[5]),
      message.length, statCount, statP2, Number(match[9]), soundLength,
    ],
    soundBytes,
    delta: [Number(match[12]), Number(match[13])],
    messageBytes: Array.from(message, character => character.charCodeAt(0)),
  });
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_damage_sound_capture_checks();
  if (status !== 0) throw new Error('Production player DamageStat capture returned ' + status);

  const pointer = instance.exports.player_damage_sound_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, labels.length * rowStride);
  let fieldsCompared = 0;
  const compare = (rowIndex, row, offset, expectedValue, fieldName) => {
    const actualValue = actual[rowIndex * rowStride + offset];
    fieldsCompared++;
    if (actualValue !== expectedValue) {
      throw new Error(row.label + ' ' + fieldName
        + ' differs: production=' + actualValue + ', Turbo Pascal=' + expectedValue);
    }
  };
  for (let rowIndex = 0; rowIndex < expectedRows.length; rowIndex++) {
    const row = expectedRows[rowIndex];
    row.state.forEach((value, index) => compare(rowIndex, row, index, value, stateFieldNames[index]));
    row.soundBytes.forEach((value, index) => compare(rowIndex, row, 10 + index, value, 'sound byte ' + (index + 1)));
    compare(rowIndex, row, 10 + soundCapacity, row.delta[0], 'delta x');
    compare(rowIndex, row, 11 + soundCapacity, row.delta[1], 'delta y');
    row.messageBytes.forEach((value, index) => compare(rowIndex, row, 12 + soundCapacity + index,
      value, 'message byte ' + (index + 1)));
  }
  console.log('Turbo Pascal versus production GAME.PAS::DamageStat sound routes: '
    + expectedRows.length + '/' + expectedRows.length + ' cases and '
    + fieldsCompared + '/' + fieldsCompared + ' source fields matched.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
