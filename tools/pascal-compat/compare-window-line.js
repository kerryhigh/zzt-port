const fs = require('node:fs');

const [resultPath, eventsPath, screenPath, wasmPath] = process.argv.slice(2);
if (![resultPath, eventsPath, screenPath, wasmPath].every(Boolean)) {
  throw new Error('Usage: node compare-window-line.js WNLINE.OUT WNLICE.OUT WNLISC.OUT window_append.wasm');
}

const cases = [
  { name: 'raw', linePos: 1, noFormatting: 1, viewingFile: 0 },
  { name: 'formatted', linePos: 1, noFormatting: 0, viewingFile: 0 },
  { name: 'view', linePos: 1, noFormatting: 0, viewingFile: 1 },
];

const resultRows = fs.readFileSync(resultPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== cases.length) throw new Error(`Pascal line result should have ${cases.length} rows; got ${resultRows.length}`);
const expectedResults = new Map();
for (let i = 0; i < cases.length; i++) {
  const values = resultRows[i].trim().split(/\s+/);
  if (values.length !== 6 || values[0] !== cases[i].name) throw new Error(`Malformed Pascal result: ${resultRows[i]}`);
  const fields = values.slice(1).map(Number);
  if (fields.some(value => !Number.isInteger(value) || value < 0 || value > 65535)) throw new Error(`Invalid Pascal result: ${resultRows[i]}`);
  if (fields[0] !== 2 || fields[1] !== cases[i].linePos || fields[2] !== cases[i].noFormatting || fields[3] !== cases[i].viewingFile) {
    throw new Error(`Unexpected Pascal setup for ${cases[i].name}: ${fields.join(',')}`);
  }
  expectedResults.set(cases[i].name, { fields, events: [] });
}

const completed = new Map();
for (const row of fs.readFileSync(eventsPath, 'ascii').trim().split(/\r?\n/)) {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  if (name === 'END') {
    const caseName = parts.shift();
    const count = Number(parts.shift());
    const item = expectedResults.get(caseName);
    if (!item || completed.has(caseName) || parts.length !== 0 || count !== item.events.length) throw new Error(`Malformed event terminator: ${row}`);
    completed.set(caseName, count);
    continue;
  }
  const item = expectedResults.get(name);
  const event = parts.map(Number);
  if (!item || completed.has(name) || event.length !== 4 || event.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal line event: ${row}`);
  }
  item.events.push(event);
}
for (const { name } of cases) {
  const item = expectedResults.get(name);
  if (completed.get(name) !== item.events.length || item.fields[4] !== item.events.length) {
    throw new Error(`Pascal ${name} event counts disagree: result=${item.fields[4]}, events=${item.events.length}, terminator=${completed.get(name)}`);
  }
}

function parseScreens(path) {
  const rows = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== cases.length * 25) throw new Error(`${path} should contain ${cases.length * 25} rows; got ${rows.length}`);
  const screens = new Map(cases.map(({ name }) => [name, []]));
  for (let i = 0; i < rows.length; i++) {
    const parts = rows[i].trim().split(/\s+/);
    const name = parts.shift();
    const y = Number(parts.shift());
    const screen = screens.get(name);
    const bytes = parts.map(Number);
    if (!screen || y !== screen.length / 160 || bytes.length !== 160 || bytes.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
      throw new Error(`Malformed Pascal screen row ${i}: ${rows[i]}`);
    }
    screen.push(...bytes);
  }
  return screens;
}
const pascalScreens = parseScreens(screenPath);

function compareScreen(caseName, actual, expected) {
  for (let offset = 0; offset < 4000; offset++) {
    if (actual[offset] !== expected[offset]) {
      const cell = Math.floor(offset / 2);
      throw new Error(`${caseName} screen differs at (${cell % 80},${Math.floor(cell / 80)}) byte ${offset % 2}: production=${actual[offset]} Pascal=${expected[offset]}`);
    }
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const memory = instance.exports.memory.buffer;
  const status = instance.exports.run_window_line_checks();
  if (status !== 0) throw new Error(`Production text-window line check returned ${status}`);
  const results = new Int16Array(memory, instance.exports.window_append_results_ptr(), 20);
  const events = new Int16Array(memory, instance.exports.window_append_events_ptr(), 4 * 8192 * 4);
  const screens = new Uint8Array(memory, instance.exports.window_append_screens_ptr(), 4 * 4000);
  let totalWrites = 0;
  let totalScreenBytes = 0;

  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const { name } = cases[caseIndex];
    const expected = expectedResults.get(name);
    const base = caseIndex * 5;
    const productionMeta = Array.from(results.slice(base, base + 5));
    const normalizedPascal = [...expected.fields];
    normalizedPascal[1] -= 1;
    for (let field = 0; field < 5; field++) {
      if (productionMeta[field] !== normalizedPascal[field]) {
        throw new Error(`${name} state field ${field} differs: production=${productionMeta[field]} Pascal-normalized=${normalizedPascal[field]} Pascal=${expected.fields[field]}`);
      }
    }
    const productionCount = productionMeta[4];
    for (let eventIndex = 0; eventIndex < productionCount; eventIndex++) {
      const actual = Array.from(events.slice(caseIndex * 8192 * 4 + eventIndex * 4, caseIndex * 8192 * 4 + eventIndex * 4 + 4));
      const expectedEvent = expected.events[eventIndex];
      for (let field = 0; field < 4; field++) {
        if (actual[field] !== expectedEvent[field]) {
          throw new Error(`${name} event ${eventIndex} field ${field} differs: production=${actual.join(',')} Pascal=${expectedEvent.join(',')}`);
        }
      }
    }
    const actualScreen = screens.subarray(caseIndex * 4000, (caseIndex + 1) * 4000);
    compareScreen(name, actualScreen, pascalScreens.get(name));
    totalWrites += productionCount;
    totalScreenBytes += 4000;
  }

  console.log(`Text-window line D/DP: ${cases.length}/${cases.length} cases matched; ${totalWrites}/${totalWrites} ordered cell writes, ${totalWrites * 4}/${totalWrites * 4} event fields, and ${totalScreenBytes}/${totalScreenBytes} final screen bytes matched.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
