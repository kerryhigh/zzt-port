const fs = require('fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) throw new Error('Usage: node compare-bullet-sound.js BULLETPR.OUT oop_movement.wasm');

const caseNames = [
  'bullet-move', 'bullet-water', 'bullet-direct-ricochet',
  'bullet-side-down', 'bullet-side-up', 'bullet-blocked', 'bullet-breakable',
  'bullet-score', 'bullet-object-shot', 'bullet-scroll-shot', 'bullet-object-no-shot',
];
const fields = [
  'stats', 'bullet.x', 'bullet.y', 'step.x', 'step.y',
  'old.element', 'old.color', 'target.element', 'target.color',
  'left.element', 'left.color', 'up.element', 'up.color',
  'down.element', 'down.color', 'under.element', 'under.color',
  'tick', 'world.score', 'event.data_pos', 'sound.priority', 'sound.length',
  ...Array.from({ length: 10 }, (_, i) => `sound.byte[${i}]`),
];

function parseRow(line, rowIndex) {
  const tokens = line.trim().split(/\s+/);
  const name = tokens[0];
  if (name !== caseNames[rowIndex]) {
    throw new Error(`Pascal row ${rowIndex + 1} is ${name || '<empty>'}; expected ${caseNames[rowIndex]}`);
  }
  let cursor = 1;
  const values = [];
  const read = (key, count) => {
    if (tokens[cursor++] !== key) throw new Error(`${name}: expected ${key} near token ${cursor}`);
    for (let i = 0; i < count; i++) {
      const token = tokens[cursor++];
      if (!/^-?\d+$/.test(token || '')) throw new Error(`${name}: invalid ${key} value ${token}`);
      values.push(Number(token));
    }
  };
  read('stats', 1);
  read('bullet', 2);
  read('step', 2);
  read('old', 2);
  read('target', 2);
  read('left', 2);
  read('up', 2);
  read('down', 2);
  read('under', 2);
  read('tick', 1);
  read('score', 1);
  read('event', 1);
  if (tokens[cursor++] !== 'sound') throw new Error(`${name}: expected sound near token ${cursor}`);
  const priority = Number(tokens[cursor++]);
  const length = Number(tokens[cursor++]);
  if (!Number.isInteger(priority) || !Number.isInteger(length) || length < 0 || length > 10) {
    throw new Error(`${name}: invalid sound priority/length ${priority}/${length}`);
  }
  values.push(priority, length);
  const bytes = [];
  for (let i = 0; i < length; i++) {
    const token = tokens[cursor++];
    if (!/^\d+$/.test(token || '')) throw new Error(`${name}: invalid sound byte ${token}`);
    bytes.push(Number(token));
  }
  if (cursor !== tokens.length) throw new Error(`${name}: unexpected trailing tokens ${tokens.slice(cursor).join(' ')}`);
  for (let i = 0; i < 10; i++) values.push(bytes[i] ?? -1);
  if (values.length !== fields.length) throw new Error(`${name}: parsed ${values.length} fields, expected ${fields.length}`);
  return values;
}

const rows = fs.readFileSync(pascalPath, 'utf8').split(/\r?\n/).filter((line) => line.trim());
if (rows.length !== caseNames.length) throw new Error(`Pascal output has ${rows.length} rows, expected ${caseNames.length}`);
const expected = rows.map(parseRow);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_bullet_tick_capture_checks();
  if (result !== 0) throw new Error(`Production bullet-tick capture returned ${result}`);
  const actual = new Int16Array(instance.exports.memory.buffer, instance.exports.bullet_tick_output_ptr(), caseNames.length * fields.length);
  let matchingFields = 0;
  for (let row = 0; row < caseNames.length; row++) {
    const offset = row * fields.length;
    for (let col = 0; col < fields.length; col++) {
      const want = expected[row][col], got = actual[offset + col];
      if (got !== want) {
        throw new Error(`First bullet sound divergence at ${caseNames[row]}, field ${fields[col]}: Pascal=${want}, production=${got}; row=${Array.from(actual.slice(offset, offset + fields.length)).join(',')}`);
      }
      matchingFields++;
    }
  }
  console.log(`Turbo Pascal versus production bullet tick: ${caseNames.length}/${caseNames.length} cases and ${matchingFields}/${matchingFields} state/sound fields match; movement, damage/score, Object/Scroll SHOT dispatch, and ricochet paths agree.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
