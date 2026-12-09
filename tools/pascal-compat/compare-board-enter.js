const fs = require('fs');

function fail(message) {
  throw new Error(message);
}

function parseRow(line, rowIndex) {
  const match = line.match(/^([^ ]+) start (-?\d+) (-?\d+) time (-?\d+) hint ([01]) stats (\d+)(?: stat (-?\d+) (-?\d+) cycle (-?\d+) timer (-?\d+) cell (-?\d+))?(?: message-length (\d+)| message (.*))$/);
  if (!match) fail(`Malformed Pascal BoardEnter row ${rowIndex + 1}: ${line}`);
  const message = match[13] ?? '';
  return {
    label: match[1],
    fields: [
      Number(match[2]), Number(match[3]), Number(match[4]), Number(match[5]),
      Number(match[6]), Number(match[7] ?? 0), Number(match[8] ?? 0),
      Number(match[9] ?? 0), Number(match[10] ?? 0), Number(match[11] ?? 0),
      match[12] === undefined ? message.length : Number(match[12]),
    ],
    message,
  };
}

async function main() {
  const [oraclePath, wasmPath] = process.argv.slice(2);
  if (!oraclePath || !wasmPath) fail('Usage: node compare-board-enter.js BOARDIN.OUT tick_exit.wasm');
  const oracleLines = fs.readFileSync(oraclePath, 'utf8').replace(/\r?\n$/, '').split(/\r?\n/);
  if (oracleLines.length !== 3) fail(`Pascal BoardEnter output has ${oracleLines.length} rows; expected 3`);
  const oracle = oracleLines.map(parseRow);
  const labels = ['light', 'dark-first', 'dark-repeat'];
  for (let i = 0; i < labels.length; i++) {
    if (oracle[i].label !== labels[i]) fail(`Pascal BoardEnter row ${i + 1} is ${oracle[i].label}; expected ${labels[i]}`);
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_game_start_enter_checks();
  if (result !== 0) fail(`Production BoardEnter harness returned ${result}`);

  const view = new DataView(instance.exports.memory.buffer);
  const outputPtr = instance.exports.board_enter_output_ptr();
  let comparedFields = 0;
  for (let row = 0; row < 3; row++) {
    const production = [];
    for (let column = 0; column < 11; column++) {
      production.push(view.getInt16(outputPtr + (row * 11 + column) * 2, true));
    }
    const fields = row === 0 ? [0, 1, 2, 3, 4, 10] : [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    for (const column of fields) {
      if (production[column] !== oracle[row].fields[column]) {
        fail(`${labels[row]} field ${column + 1} differs: Pascal ${oracle[row].fields[column]}, production ${production[column]}`);
      }
      comparedFields++;
    }
  }

  const message = Buffer.from(oracle[1].message, 'ascii');
  if (message.length !== 41 || oracle[2].message !== oracle[1].message) {
    fail(`Pascal dark-room hint lengths/retained message differ: first ${message.length} bytes, repeated ${oracle[2].message.length} bytes`);
  }
  const messagePtr = instance.exports.board_enter_message_ptr();
  for (let row = 1; row <= 2; row++) {
    const expectedMessage = Buffer.from(oracle[row].message, 'ascii');
    const productionMessage = Buffer.from(instance.exports.memory.buffer, messagePtr + (row - 1) * 42, expectedMessage.length);
    if (!productionMessage.equals(expectedMessage)) {
      fail(`${labels[row]} hint bytes differ: Pascal "${expectedMessage.toString('ascii')}", production "${productionMessage.toString('ascii')}"`);
    }
  }

  console.log(`BoardEnter direct-Pascal differential: ${comparedFields} captured fields and ${message.length * 2} hint bytes match across light, first-dark, and repeated-dark entry.`);
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
