const fs = require('node:fs');
const path = require('node:path');

const [pascalPath, cellPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !cellPath || !wasmPath) {
  throw new Error('Usage: node compare-message-timer.js MSGTIK.OUT MSGCEL.OUT oop_movement.wasm');
}

function comparePinnedOutput(actualPath, pinnedName) {
  const actual = fs.readFileSync(actualPath);
  const pinnedPath = path.join(__dirname, 'oracle-outputs', pinnedName);
  const pinned = fs.readFileSync(pinnedPath);
  if (!actual.equals(pinned)) {
    let offset = 0;
    while (offset < actual.length && offset < pinned.length && actual[offset] === pinned[offset]) offset++;
    throw new Error(`${pinnedName} differs from the pinned direct-Pascal output at byte ${offset}: generated length ${actual.length}, pinned length ${pinned.length}`);
  }
}

comparePinnedOutput(pascalPath, 'MSGTIK.OUT');
comparePinnedOutput(cellPath, 'MSGCEL.OUT');

const caseNames = [
  'hold', 'expire-current', 'expire-before', 'nonzero-x', 'byte-wrap', 'zero-x-side-y', 'zero-wrap',
  'replace', 'clear'
];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== caseNames.length) {
  throw new Error(`Turbo Pascal message-timer output should contain ${caseNames.length} cases; got ${rows.length}`);
}

const cellRows = fs.readFileSync(cellPath, 'ascii').trim().split(/\r?\n/);
if (cellRows.length !== caseNames.length) {
  throw new Error(`Turbo Pascal message-row cell output should contain ${caseNames.length} cases; got ${cellRows.length}`);
}
const expectedCellEvents = cellRows.map((row, i) => {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  const eventCount = Number(parts.shift());
  const overflow = Number(parts.shift());
  const fields = parts.map(Number);
  if (name !== caseNames[i] || !Number.isInteger(eventCount) || eventCount < 0
    || overflow !== 0 || fields.length !== eventCount * 4
    || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed or overflowing Turbo Pascal message-row event case ${caseNames[i]}: ${row}`);
  }
  for (let event = 0; event < eventCount; event++) {
    const [x, y, color, character] = fields.slice(event * 4, event * 4 + 4);
    if (x < 0 || x >= 60 || y !== 24 || color < 0 || color > 255
      || character < 0 || character > 255) {
      throw new Error(`Out-of-range Turbo Pascal message-row event ${event + 1} in ${caseNames[i]}: ${fields.slice(event * 4, event * 4 + 4)}`);
    }
  }
  return { eventCount, fields };
});

const pascalValues = [];
for (let i = 0; i < caseNames.length; i++) {
  const parts = rows[i].trim().split(/\s+/);
  const name = parts.shift();
  const values = parts.map(Number);
  if (name !== caseNames[i] || values.length !== 138 || values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal message-timer case ${i + 1}: ${rows[i]}`);
  }
  const expectedHeaders = [
    [1, 1, 2, 2],
    [0, 0, 0, -1],
    [1, 0, 0, -1],
    [1, 1, 4, 2],
    [1, 1, 4, 254],
    [1, 1, 4, 1],
    [1, 1, 4, 255],
    [1, 1, 3, 200],
    [0, 1, 3, -1],
  ][i];
  if (values.slice(0, 4).some((value, index) => value !== expectedHeaders[index])) {
    throw new Error(`Unexpected Turbo Pascal message-timer header in case ${caseNames[i]}: ${values.slice(0, 4).join(' ')}`);
  }
  pascalValues.push(...values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_message_timer_capture_checks();
  if (status !== 0) throw new Error(`Production message-timer capture returned ${status}`);

  const pointer = instance.exports.message_timer_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, pascalValues.length);
  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / 138);
      const field = i % 138;
      throw new Error(`Message-timer case ${caseNames[caseIndex]} field ${field + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  const cellPointer = instance.exports.message_timer_cell_output_ptr();
  const cellStride = 2 + (512 * 4);
  const productionCellEvents = new Int16Array(instance.exports.memory.buffer, cellPointer, caseNames.length * cellStride);
  let comparedEvents = 0;
  let comparedEventFields = 0;
  for (let caseIndex = 0; caseIndex < caseNames.length; caseIndex++) {
    const base = caseIndex * cellStride;
    const expected = expectedCellEvents[caseIndex];
    const actualCount = productionCellEvents[base];
    const actualOverflow = productionCellEvents[base + 1];
    if (actualOverflow !== 0 || actualCount !== expected.eventCount) {
      throw new Error(`Message-row ${caseNames[caseIndex]} event count differs: production ${actualCount} (overflow ${actualOverflow}), Turbo Pascal ${expected.eventCount}`);
    }
    comparedEventFields += 2;
    for (let field = 0; field < expected.fields.length; field++) {
      const actual = productionCellEvents[base + 2 + field];
      const wanted = expected.fields[field];
      if (actual !== wanted) {
        const event = Math.floor(field / 4);
        const eventField = ['x', 'y', 'attribute', 'CP437 byte'][field % 4];
        const contextStart = Math.max(base + 2, base + 2 + field - 4);
        const contextEnd = Math.min(base + 2 + expected.fields.length, base + 2 + field + 8);
        const context = Array.from(productionCellEvents.slice(contextStart, contextEnd));
        throw new Error(`Message-row ${caseNames[caseIndex]} event ${event + 1} ${eventField} differs: production ${actual}, Turbo Pascal ${wanted}; nearby production fields=${JSON.stringify(context)}`);
      }
      comparedEventFields++;
    }
    comparedEvents += actualCount;
  }

  console.log(`Turbo Pascal versus production message timer: state and final row match across nine cases; ordered y=24 cell writes match (${comparedEvents} events, ${comparedEventFields} event fields), including attributes and CP437 bytes.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
