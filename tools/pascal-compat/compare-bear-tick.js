const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-bear-tick.js BEARPROB.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 6) throw new Error(`Turbo Pascal Bear output should contain 6 cases; got ${rows.length}`);
const pascalValues = [];
for (let i = 0; i < 4; i++) {
  const values = rows[i].trim().split(/\s+/).map(Number);
  if (values.length !== 6 || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Bear tick case ${i + 1}: ${rows[i]}`);
  }
  pascalValues.push(i + 1, ...values);
}
const attackPascalValues = [];
for (let i = 4; i < rows.length; i++) {
  const values = rows[i].trim().split(/\s+/).map(Number);
  if (values.length !== 29 || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Bear attack case ${i + 1}: ${rows[i]}`);
  }
  attackPascalValues.push(...values);
}

const attackFields = [
  'case id', 'health', 'stat count', 'current stat tick', 'target element', 'target color',
  'bear tile element', 'bear tile color', 'message-timer tile element', 'message-timer tile color',
  'stat 1 x', 'stat 1 y', 'stat 1 p2', 'message length',
  'message byte 1', 'message byte 2', 'message byte 3', 'message byte 4', 'message byte 5',
  'sound priority', 'sound length', 'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
  'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8'
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_bear_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Bear tick capture returned ${status}`);

  const pointer = instance.exports.bear_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, 4 * 7);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / 7);
      const field = i % 7;
      throw new Error(`Bear tick case ${caseIndex + 1} field ${field + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  const attackStatus = instance.exports.run_bear_attack_capture_checks();
  if (attackStatus !== 0) throw new Error(`Production Bear attack capture returned ${attackStatus}`);
  const attackPointer = instance.exports.bear_attack_output_ptr();
  const attackProductionValues = new Int16Array(instance.exports.memory.buffer, attackPointer, 2 * 29);
  for (let i = 0; i < attackPascalValues.length; i++) {
    if (attackProductionValues[i] !== attackPascalValues[i]) {
      const caseIndex = Math.floor(i / 29);
      const field = i % 29;
      throw new Error(`Bear attack case ${caseIndex + 5} ${attackFields[field]} differs: production ${attackProductionValues[i]}, Turbo Pascal ${attackPascalValues[i]}`);
    }
  }

  console.log('Turbo Pascal versus production Bear callback: horizontal-first chase, aligned vertical chase, range stop, solid-block stop, player attack, and breakable attack match across six cases (80 behavioral fields plus six case IDs).');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
