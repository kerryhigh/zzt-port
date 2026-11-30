const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-damaging-touch.js DAMAGE.OUT oop_movement.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const line = lines.find(candidate => candidate.startsWith('damaging-touch '));
if (!line) throw new Error('Turbo Pascal DAMAGE.OUT is missing the damaging-touch row');

const match = line.match(/^damaging-touch health (-?\d+) player (-?\d+) (-?\d+) tile (-?\d+) (-?\d+) message "([^"]*)" stats (-?\d+)(?: (-?\d+))? sound (-?\d+) (-?\d+)((?: -?\d+)*) delta (-?\d+) (-?\d+)$/);
if (!match) throw new Error('Malformed Turbo Pascal damaging-touch row: ' + line);

const statCount = Number(match[7]);
const statP2 = match[8] === undefined ? -1 : Number(match[8]);
const soundBytes = match[11].trim() ? match[11].trim().split(/\s+/).map(Number) : [];
const soundLength = Number(match[10]);
if (statCount !== 1 || statP2 !== 20) {
  throw new Error('Expected the damage message timer to remain as the only stat with P2=20; got count ' + statCount + ', P2 ' + statP2);
}
if (soundBytes.length !== soundLength) {
  throw new Error('Turbo Pascal damaging-touch sound length says ' + soundLength + ', but the row contains ' + soundBytes.length + ' bytes');
}

const names = [
  'health', 'player element', 'player color', 'touched tile element', 'touched tile color',
  'message length', 'stat count', 'stat P2', 'sound priority', 'sound length',
  ...soundBytes.map((_, index) => 'sound byte ' + (index + 1)), 'delta x', 'delta y',
];
const expected = [
  Number(match[1]), Number(match[2]), Number(match[3]), Number(match[4]), Number(match[5]),
  match[6].length, statCount, statP2, Number(match[9]), soundLength,
  ...soundBytes, Number(match[12]), Number(match[13]),
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_damaging_touch_capture_checks();
  if (status !== 0) throw new Error('Production damaging-touch callback checks returned ' + status);

  const pointer = instance.exports.damaging_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  for (let index = 0; index < expected.length; index++) {
    if (actual[index] !== expected[index]) {
      throw new Error('ElementDamagingTouch ' + names[index] + ' differs: production=' + actual[index] + ', Turbo Pascal=' + expected[index]);
    }
  }
  console.log('Turbo Pascal versus production ElementDamagingTouch: the direct DAMAGE probe matches 1/1 case and ' + expected.length + '/' + expected.length + ' state, stat, sound, and touch-delta fields.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
