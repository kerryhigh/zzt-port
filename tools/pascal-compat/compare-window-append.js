const fs = require('node:fs');

const [pascalPath, pascalCellsPath, pascalScreenPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !pascalCellsPath || !pascalScreenPath || !wasmPath) {
  throw new Error('Usage: node compare-window-append.js APPEND.OUT APPENDCE.OUT APPENDSC.OUT window_append.wasm');
}

const cases = [
  { name: 'empty' },
  { name: 'full50' },
  { name: 'over50' },
  { name: 'multiple' },
];

const resultRows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== cases.length) {
  throw new Error(`Turbo Pascal append result output should contain ${cases.length} cases; got ${resultRows.length}`);
}
const pascalResults = new Map();
for (let i = 0; i < cases.length; i++) {
  const values = resultRows[i].trim().split(/\s+/);
  if (values.length !== 5 || values[0] !== cases[i].name) {
    throw new Error(`Malformed Turbo Pascal append result for ${cases[i].name}: ${resultRows[i]}`);
  }
  const numbers = values.slice(1).map(Number);
  if (numbers.some(value => !Number.isInteger(value) || value < 0 || value > 65535)) {
    throw new Error(`Invalid Turbo Pascal append result for ${cases[i].name}: ${resultRows[i]}`);
  }
  pascalResults.set(cases[i].name, numbers);
}

const eventRows = fs.readFileSync(pascalCellsPath, 'ascii').trim().split(/\r?\n/);
const pascalEvents = new Map(cases.map(({ name }) => [name, []]));
const completed = new Map();
for (const row of eventRows) {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  if (name === 'END') {
    const caseName = parts.shift();
    const count = Number(parts.shift());
    const events = pascalEvents.get(caseName);
    if (!events || completed.has(caseName) || parts.length !== 0 || count !== events.length) {
      throw new Error(`Malformed Pascal append event terminator: ${row}`);
    }
    completed.set(caseName, count);
    continue;
  }
  const events = pascalEvents.get(name);
  const values = parts.map(Number);
  if (!events || completed.has(name) || values.length !== 4
      || values.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal append cell event: ${row}`);
  }
  events.push(values);
}
if (completed.size !== cases.length) throw new Error(`Pascal append capture closed ${completed.size}/${cases.length} cases`);

const screenRows = fs.readFileSync(pascalScreenPath, 'ascii').trim().split(/\r?\n/);
if (screenRows.length !== cases.length * 25) {
  throw new Error(`Pascal append screen output should contain ${cases.length * 25} rows; got ${screenRows.length}`);
}
const pascalScreens = cases.map((testCase, caseIndex) => {
  const bytes = [];
  for (let y = 0; y < 25; y++) {
    const parts = screenRows[caseIndex * 25 + y].trim().split(/\s+/);
    const name = parts.shift();
    const rowY = Number(parts.shift());
    const rowBytes = parts.map(Number);
    if (name !== testCase.name || rowY !== y || rowBytes.length !== 160
        || rowBytes.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
      throw new Error(`Malformed Pascal append screen ${testCase.name} row ${y}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_window_append_checks();
  if (status !== 0) throw new Error(`Production append/render check returned ${status}`);

  const results = new Int16Array(instance.exports.memory.buffer,
    instance.exports.window_append_results_ptr(), cases.length * 5);
  const eventCapacity = 8192;
  const productionEvents = new Int16Array(instance.exports.memory.buffer,
    instance.exports.window_append_events_ptr(), cases.length * eventCapacity * 4);
  const productionScreens = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_append_screens_ptr(), cases.length * 4000);

  let comparedEvents = 0;
  let comparedEventFields = 0;
  let comparedScreenBytes = 0;
  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const testCase = cases[caseIndex];
    const expected = pascalResults.get(testCase.name);
    const productionBase = caseIndex * 5;
    const production = Array.from(results.slice(productionBase, productionBase + 5));
    const expectedProduction = [expected[0], expected[1] - 1, expected[2], expected[3], completed.get(testCase.name)];
    for (let field = 0; field < expectedProduction.length; field++) {
      if (production[field] !== expectedProduction[field]) {
        const fieldName = ['line_count', 'zero_based_line_pos', 'last_line_length', 'last_line_byte', 'cell_event_count'][field];
        throw new Error(`First append result divergence ${testCase.name}, ${fieldName}: production ${production[field]}, Pascal-normalized ${expectedProduction[field]}; raw Pascal=${expected.join('/')}`);
      }
    }

    const eventBase = caseIndex * eventCapacity * 4;
    const expectedEvents = pascalEvents.get(testCase.name);
    for (let event = 0; event < production[4]; event++) {
      for (let field = 0; field < 4; field++) {
        const actual = productionEvents[eventBase + event * 4 + field];
        const wanted = expectedEvents[event][field];
        if (actual !== wanted) {
          const fieldName = ['x', 'y', 'attribute', 'CP437'][field];
          throw new Error(`First append cell-event divergence ${testCase.name}, event ${event + 1}, ${fieldName}: production ${actual}, Pascal ${wanted}; Pascal event=${expectedEvents[event].join('/')}`);
        }
        comparedEventFields++;
      }
    }
    comparedEvents += production[4];

    const screenBase = caseIndex * 4000;
    for (let byte = 0; byte < 4000; byte++) {
      const actual = productionScreens[screenBase + byte];
      const wanted = pascalScreens[caseIndex][byte];
      if (actual !== wanted) {
        const cell = Math.floor(byte / 2);
        throw new Error(`First append final-screen divergence ${testCase.name}, row ${Math.floor(cell / 80)}, column ${cell % 80}, ${byte % 2 === 0 ? 'CP437' : 'attribute'}: production ${actual}, Pascal ${wanted}`);
      }
      comparedScreenBytes++;
    }
  }

  console.log(`Text-window append D/DP: ${cases.length}/${cases.length} compiled-Pascal cases matched (empty, 50-byte CP437 line, production 51-byte clamp, multiple formatted lines); ${comparedEvents}/${comparedEvents} ordered cell writes (${comparedEventFields}/${comparedEventFields} fields) and ${comparedScreenBytes}/${comparedScreenBytes} final 80x25 character/attribute bytes matched.`);
})();
