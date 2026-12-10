const fs = require('node:fs');

const [pascalPath, pascalCellsPath, stateWasmPath, cellWasmPath] = process.argv.slice(2);
if (!pascalPath || !pascalCellsPath || !stateWasmPath || !cellWasmPath) {
  throw new Error('Usage: node compare-spinning-gun.js SPINGUN.OUT SPINCE.OUT spinning_gun.wasm oop_movement.wasm');
}

function parsePascalTrace(line) {
  const common = /^(.*?) stats (-?\d+) player (-?\d+) (-?\d+) gun (-?\d+) (-?\d+) rng (-?\d+) (.+)$/.exec(line);
  if (!common) throw new Error(`Unexpected Pascal Spinning Gun trace: ${line}`);

  const trace = [
    Number(common[2]), Number(common[3]), Number(common[4]),
    Number(common[5]), Number(common[6]), Number(common[7]),
    0, 0, 0, 0, 0, 0,
  ];
  if (common[8] === 'no-projectile') return { label: common[1], trace };

  const projectile = /^projectile (-?\d+) (-?\d+) (-?\d+) step (-?\d+) (-?\d+) p1 (-?\d+) p2 (-?\d+) under (-?\d+) (-?\d+)$/.exec(common[8]);
  if (!projectile) throw new Error(`Unexpected Pascal Spinning Gun projectile trace: ${line}`);
  trace[6] = Number(projectile[1]);
  trace[7] = Number(projectile[2]);
  trace[8] = Number(projectile[3]);
  trace[9] = Number(projectile[4]);
  trace[10] = Number(projectile[5]);
  trace[11] = Number(projectile[6]);
  return { label: common[1], trace };
}

function parsePascalCell(line) {
  const fields = line.trim().split(/\s+/);
  if (fields.length < 5) throw new Error(`Unexpected Pascal Spinning Gun cell event: ${line}`);
  const [label, xText, yText, colorText, lengthText, ...bytesText] = fields;
  const length = Number(lengthText);
  const bytes = bytesText.map(Number);
  if (!Number.isInteger(length) || bytes.length !== length
      || [xText, yText, colorText, ...bytesText].some((value) => !/^\d+$/.test(value))) {
    throw new Error(`Malformed Pascal Spinning Gun cell event: ${line}`);
  }
  return { label, values: [Number(xText), Number(yText), Number(colorText), ...bytes] };
}

async function main() {
  const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
  const cellLines = fs.readFileSync(pascalCellsPath, 'ascii').trim().split(/\r?\n/);
  const expectedCells = cellLines.map(parsePascalCell);
  const module = await WebAssembly.compile(fs.readFileSync(stateWasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const { exports } = instance;
  const result = exports.run_spinning_gun_checks();
  if (result !== 0) throw new Error(`Production Spinning Gun checks returned ${result}`);

  const count = exports.get_spinning_gun_trace_count();
  if (count !== lines.length) {
    throw new Error(`Production produced ${count} Spinning Gun cases; Pascal produced ${lines.length}.`);
  }
  if (expectedCells.length !== lines.length) {
    throw new Error(`Pascal produced ${expectedCells.length} cell events for ${lines.length} Spinning Gun cases.`);
  }
  const pointer = exports.get_spinning_gun_trace() >>> 0;
  const view = new Int32Array(exports.memory.buffer, pointer, count * 12);
  for (let index = 0; index < count; index++) {
    const actual = Array.from(view.subarray(index * 12, (index + 1) * 12));
    const { label, trace: expected } = parsePascalTrace(lines[index]);
    if (actual.some((value, field) => value !== expected[field])) {
      throw new Error(`Spinning Gun case ${index + 1} (${lines[index].split(' ')[0]}) differs: `
        + `production [${actual.join(', ')}], Pascal [${expected.join(', ')}]`);
    }
  }

  const cellModule = await WebAssembly.compile(fs.readFileSync(cellWasmPath));
  const cellInstance = await WebAssembly.instantiate(cellModule, {
    env: new Proxy({}, { get: () => () => 0 }),
  });
  const cellExports = cellInstance.exports;
  const cellResult = cellExports.run_spinning_gun_cell_capture_checks();
  if (cellResult !== 0) throw new Error(`Production Spinning Gun cell capture returned ${cellResult}`);
  const cellPointer = cellExports.spinning_gun_cell_output_ptr() >>> 0;
  const cellView = new Int16Array(cellExports.memory.buffer, cellPointer, count * 5);
  for (let index = 0; index < count; index++) {
    const { label } = parsePascalTrace(lines[index]);
    const event = expectedCells[index];
    if (event.label !== label) throw new Error(`Spinning Gun cell event ${index + 1} is ${event.label}; expected ${label}.`);
    const offset = index * 5;
    const actualCount = cellView[offset];
    const actual = Array.from(cellView.subarray(offset + 1, offset + 5));
    if (actualCount !== 1 || event.values.length !== 4) {
      throw new Error(`Spinning Gun case ${index + 1} (${event.label}) expected one first cell write; `
        + `production count ${actualCount}, Pascal fields [${event.values.join(', ')}].`);
    }
    if (actual.some((value, field) => value !== event.values[field])) {
      throw new Error(`Spinning Gun cell event ${index + 1} (${event.label}) differs: `
        + `production [${actual.join(', ')}], Pascal [${event.values.join(', ')}]`);
    }
  }
  console.log(`Compiled Turbo Pascal versus production Spinning Gun tick: ${count} complete trace rows match `
    + `${count * 12}/${count * 12} state fields; full shared gameplay harness also matches ${count}/${count} `
    + `first ordered BoardDrawTile writes (${count * 5}/${count * 5} fields: write count, coordinates, `
    + `DOS attribute, and CP437 character).`);
}

main().catch((error) => {
  process.stderr.write(`${error.stack || error}\n`);
  process.exitCode = 1;
});
