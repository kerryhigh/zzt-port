const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-item-touch.js ITEMDIF.OUT oop_movement.wasm');
}

const output = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
const labels = ['ammo', 'ammo-overflow', 'gem', 'gem-overflow'];
const fieldNames = [
  'world ammo', 'world gems', 'world health', 'world score', 'tile element', 'tile color',
  'message unseen flag', 'sound priority', 'sound buffer length',
  'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
  'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8', 'delta x', 'delta y'
];

function parseRow(label) {
  const line = output.find((item) => item.startsWith(`${label} `));
  if (!line) throw new Error(`Turbo Pascal ItemTouch output is missing the ${label} row`);
  const fields = line.trim().split(/\s+/).slice(1).map(Number);
  if (fields.length !== fieldNames.length || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${label} row: expected ${fieldNames.length} fields, got ${fields.length}`);
  }
  return fields;
}

(async () => {
  const expected = labels.flatMap(parseRow);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_item_touch_capture_checks();
  if (status !== 0) throw new Error(`Production Ammo/Gem-touch capture returned ${status}`);

  const pointer = instance.exports.item_touch_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expected.length);
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < fieldNames.length; field++) {
      const index = row * fieldNames.length + field;
      if (actual[index] !== expected[index]) {
        throw new Error(`Element${row < 2 ? 'Ammo' : 'Gem'}Touch ${labels[row]} ${fieldNames[field]} differs: production=${actual[index]}, Turbo Pascal=${expected[index]}`);
      }
    }
  }
  console.log(`Turbo Pascal versus production ElementAmmoTouch/ElementGemTouch: ${labels.length}/${labels.length} normal and signed-wrap routes matched ${expected.length}/${expected.length} fields (including tile color, sound bytes, and retained message flags).`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
