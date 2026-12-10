const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-slime-touch.js DAMAGE.OUT oop_movement.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const line = lines.find(candidate => candidate.startsWith('slime-touch '));
if (!line) throw new Error('Turbo Pascal DAMAGE.OUT is missing the slime-touch row');
const cellLine = lines.find(candidate => candidate.startsWith('slime-touch-cell '));
if (!cellLine) throw new Error('Turbo Pascal DAMAGE.OUT is missing the slime-touch-cell row');
const expectedCell = cellLine.trim().split(/\s+/).slice(1).map(Number);
if (expectedCell.length !== 9 || expectedCell.some(value => !Number.isInteger(value))) {
  throw new Error('Malformed Turbo Pascal slime-touch-cell row: ' + cellLine);
}

const match = line.match(/^slime-touch health (-?\d+) player (-?\d+) (-?\d+) tile (-?\d+) (-?\d+) message "([^"]*)" stats (-?\d+)(?: (-?\d+))? sound (-?\d+) (-?\d+)((?: -?\d+)*) delta (-?\d+) (-?\d+)$/);
if (!match) throw new Error('Malformed Turbo Pascal slime-touch row: ' + line);

const statCount = Number(match[7]);
if (statCount !== 0) {
  throw new Error('Expected this direct Slime touch case to remove the only stat; got stat count ' + statCount);
}
const soundBytes = match[11].trim() ? match[11].trim().split(/\s+/).map(Number) : [];
const soundLength = Number(match[10]);
if (soundBytes.length !== soundLength) {
  throw new Error('Turbo Pascal slime sound length says ' + soundLength + ', but the row contains ' + soundBytes.length + ' bytes');
}

const names = [
  'health',
  'player element',
  'player color',
  'touched tile element',
  'touched tile color',
  'message length',
  'stat count',
  'sound priority',
  'sound length',
  ...soundBytes.map((_, index) => 'sound byte ' + (index + 1)),
  'delta x',
  'delta y',
];
const expected = [
  Number(match[1]),
  Number(match[2]),
  Number(match[3]),
  Number(match[4]),
  Number(match[5]),
  match[6].length,
  statCount,
  Number(match[9]),
  soundLength,
  ...soundBytes,
  Number(match[12]),
  Number(match[13]),
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_slime_touch_capture_checks();
  if (status !== 0) throw new Error('Production damage/Slime callback checks returned ' + status);

  const pointer = instance.exports.slime_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  for (let index = 0; index < expected.length; index++) {
    if (actual[index] !== expected[index]) {
      throw new Error('ElementSlimeTouch ' + names[index] + ' differs: production=' + actual[index] + ', Turbo Pascal=' + expected[index]);
    }
  }
  const cellPointer = instance.exports.slime_touch_cell_output_ptr();
  const actualCell = new Int16Array(instance.exports.memory.buffer, cellPointer, expectedCell.length);
  const cellNames = [
    'target-coordinate write count',
    'RemoveStat video x', 'RemoveStat video y', 'RemoveStat DOS color attribute', 'RemoveStat CP437 character',
    'ElementSlimeTouch video x', 'ElementSlimeTouch video y', 'ElementSlimeTouch DOS color attribute', 'ElementSlimeTouch CP437 character',
  ];
  for (let index = 0; index < expectedCell.length; index++) {
    if (actualCell[index] !== expectedCell[index]) {
      throw new Error('ElementSlimeTouch ordered cell event ' + cellNames[index]
        + ' differs: production=' + actualCell[index] + ', Turbo Pascal=' + expectedCell[index]);
    }
  }
  console.log('Turbo Pascal versus production ElementSlimeTouch: the direct DAMAGE probe matches 1/1 case and ' + expected.length + '/' + expected.length + ' state, stat, sound, and touch-delta fields.');
  console.log('ElementSlimeTouch nested redraw order matches: ' + expectedCell[0] + ' writes and ' + expectedCell.length + '/' + expectedCell.length + ' ordered event fields.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
