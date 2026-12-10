const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-damage-reenter-cell.js DAMAGEC.OUT oop_movement.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const line = lines.find(candidate => candidate.startsWith('damage-reenter-cell '));
if (!line) throw new Error('Turbo Pascal DAMAGEC.OUT is missing the damage-reenter-cell row');
const expected = line.trim().split(/\s+/).slice(1).map(Number);
if (expected.length !== 10 || expected.some(value => !Number.isInteger(value))) {
  throw new Error('Malformed Turbo Pascal damage-reenter-cell row: ' + line);
}
if (expected[0] !== 2 || expected[1] !== 0) {
  throw new Error('Turbo Pascal damage-reenter capture expected two writes without overflow; got '
    + expected[0] + ' writes and overflow=' + expected[1]);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_player_damage_sound_capture_checks();
  if (status !== 0) throw new Error('Production DamageStat capture returned ' + status);

  const pointer = instance.exports.damage_reenter_cell_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  const names = [
    'write count', 'overflow',
    'first write x', 'first write y', 'first write DOS color', 'first write CP437 character',
    'second write x', 'second write y', 'second write DOS color', 'second write CP437 character',
  ];
  for (let index = 0; index < expected.length; index++) {
    if (actual[index] !== expected[index]) {
      throw new Error('GAME.PAS DamageStat reentry ' + names[index]
        + ' differs: production=' + actual[index] + ', Turbo Pascal=' + expected[index]);
    }
  }
  console.log('Turbo Pascal versus production GAME.PAS:1184 DamageStat reentry cell trace matched '
    + '2/2 writes and ' + expected.length + '/' + expected.length + ' event fields.');
})().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
