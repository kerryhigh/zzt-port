const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-item-message.js ITEMMSG.OUT oop_movement.wasm');
}

const rows = new Map(fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/).map((line) => {
  const space = line.indexOf(' ');
  return [space < 0 ? line : line.slice(0, space), space < 0 ? '' : line.slice(space + 1)];
}));
const labels = ['ammo-message', 'ammo-repeat', 'gem-message', 'gem-repeat'];
const fieldNames = [
  'world ammo', 'world gems', 'world health', 'world score', 'tile element', 'tile color',
  'message unseen flag', 'sound priority', 'sound buffer length',
  'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
  'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8', 'message length',
  'stat count', 'object script position', 'message timer x', 'message timer y',
  'message timer p2', 'delta x', 'delta y'
];

function parseFields(rowName, expectedLength, stripLabel = true) {
  const line = rows.get(rowName);
  if (line === undefined) throw new Error(`Turbo Pascal ItemMessage output is missing ${rowName}`);
  const values = (stripLabel ? line : rowName).trim().split(/\s+/).map(Number);
  if (values.length !== expectedLength || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${rowName}: expected ${expectedLength} integer fields, got ${values.length}`);
  }
  return values;
}

(async () => {
  const expected = labels.map((label) => parseFields(label, fieldNames.length));
  const expectedText = labels.map((label) => {
    const textFields = parseFields(`${label}-text`, 1 + (Number(rows.get(`${label}-text`).trim().split(/\s+/)[0]) || 0));
    const length = textFields[0];
    const bytes = textFields.slice(1);
    if (expected[labels.indexOf(label)][17] !== length) {
      throw new Error(`${label} message length row differs: state=${expected[labels.indexOf(label)][17]}, text=${length}`);
    }
    return bytes;
  });

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_item_touch_message_capture_checks();
  const statePointer = instance.exports.item_touch_message_state_output_ptr();
    const actualState = new Int16Array(instance.exports.memory.buffer, statePointer, 4 * fieldNames.length);
  if (status !== 0) {
    const stride = fieldNames.length;
    const partialRows = labels.map((label, row) => ({
      label,
      fields: Object.fromEntries(fieldNames.map((name, field) => [name, actualState[row * stride + field]]))
    }));
    throw new Error(`Production Ammo/Gem message capture returned ${status}; captured state before the assertion: ${JSON.stringify(partialRows)}`);
  }

  const textPointer = instance.exports.item_touch_message_text_output_ptr();
  const actualText = new Int16Array(instance.exports.memory.buffer, textPointer, 4 * 60);
  let comparedFields = 0;
  for (let row = 0; row < labels.length; row++) {
    for (let field = 0; field < fieldNames.length; field++) {
      const index = row * fieldNames.length + field;
      if (actualState[index] !== expected[row][field]) {
        throw new Error(`${labels[row]} ${fieldNames[field]} differs: production=${actualState[index]}, Turbo Pascal=${expected[row][field]}`);
      }
      comparedFields++;
    }
    for (let byte = 0; byte < expectedText[row].length; byte++) {
      const index = row * 60 + byte;
      if (actualText[index] !== expectedText[row][byte]) {
        throw new Error(`${labels[row]} message byte ${byte + 1} differs: production=${actualText[index]}, Turbo Pascal=${expectedText[row][byte]}`);
      }
      comparedFields++;
    }
  }
  console.log(`Turbo Pascal versus production Ammo/Gem first-use/repeat-message routes: 4/4 routes matched ${comparedFields}/${comparedFields} state, sound, message, and timer-stat fields.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
