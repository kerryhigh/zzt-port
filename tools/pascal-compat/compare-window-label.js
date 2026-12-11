const fs = require('node:fs');

const [pascalPath, pascalCellsPath, pascalScreenPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !pascalCellsPath || !pascalScreenPath || !wasmPath) {
  throw new Error('Usage: node compare-window-label.js WINLAB.OUT WINLABCE.OUT WINLABSC.OUT window_label.wasm');
}

const cases = [
  { name: 'mixed', pascalLine: 2, productionLine: 1, rejected: 1, key: 0, link: '', closes: 0 },
  { name: 'prefix', pascalLine: 3, productionLine: 2, rejected: 1, key: 0, link: '', closes: 0 },
  // TextWindowSelect accepts Enter and leaves LinePos unchanged. Its modal
  // caller then dispatches the hyperlink, for which production requests close.
  { name: 'missing', pascalLine: 1, productionLine: 0, rejected: 0, key: 13, link: '', closes: 1 },
  { name: 'select', pascalLine: 1, productionLine: 0, rejected: 0, key: 13, link: 'mIxEd', closes: 1 },
];

const resultRows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== cases.length) {
  throw new Error(`Turbo Pascal label result output should contain ${cases.length} cases; got ${resultRows.length}`);
}
for (let i = 0; i < cases.length; i++) {
  const values = resultRows[i].trim().split(/\s+/);
  const expected = cases[i];
  if (values.length !== 6 || values[0] !== expected.name
      || Number(values[1]) !== expected.pascalLine
      || Number(values[2]) !== expected.rejected
      || Number(values[3]) !== expected.key
      || Number(values[4]) !== expected.link.length
      || values[5] !== (expected.link || '-')) {
    throw new Error(`Unexpected compiled-Pascal label result for ${expected.name}: ${resultRows[i]}`);
  }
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
      throw new Error(`Malformed Pascal label event terminator: ${row}`);
    }
    completed.set(caseName, count);
    continue;
  }
  const events = pascalEvents.get(name);
  const values = parts.map(Number);
  if (!events || completed.has(name) || values.length !== 4
      || values.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal label event: ${row}`);
  }
  events.push(values);
}
if (completed.size !== cases.length) throw new Error(`Pascal label capture closed ${completed.size}/${cases.length} cases`);

const screenRows = fs.readFileSync(pascalScreenPath, 'ascii').trim().split(/\r?\n/);
if (screenRows.length !== cases.length * 25) {
  throw new Error(`Pascal label screen output should contain ${cases.length * 25} rows; got ${screenRows.length}`);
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
      throw new Error(`Malformed Pascal label screen ${testCase.name} row ${y}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_window_label_render_checks();
  if (status !== 0) throw new Error(`Production label render check returned ${status}`);

  const results = new Int16Array(instance.exports.memory.buffer,
    instance.exports.window_label_render_results_ptr(), cases.length * 3);
  const eventCapacity = 8192;
  const productionEvents = new Int16Array(instance.exports.memory.buffer,
    instance.exports.window_label_render_events_ptr(), cases.length * eventCapacity * 4);
  const productionScreens = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_label_render_screens_ptr(), cases.length * 4000);
  const productionLinks = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_label_render_links_ptr(), cases.length * 21);

  let comparedEvents = 0;
  let comparedEventFields = 0;
  let comparedScreenBytes = 0;
  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const testCase = cases[caseIndex];
    const resultOffset = caseIndex * 3;
    const eventCount = results[resultOffset + 2];
    if (results[resultOffset] !== testCase.productionLine || results[resultOffset + 1] !== testCase.closes) {
      throw new Error(`Production ${testCase.name} label result differs: line=${results[resultOffset]}, closes=${results[resultOffset + 1]}`);
    }
    const linkBase = caseIndex * 21;
    let linkEnd = linkBase;
    while (linkEnd < linkBase + 21 && productionLinks[linkEnd] !== 0) linkEnd++;
    const productionLink = Buffer.from(productionLinks.slice(linkBase, linkEnd)).toString('ascii');
    if (productionLink !== testCase.link) {
      throw new Error(`Production ${testCase.name} hyperlink differs: ${JSON.stringify(productionLink)} vs ${JSON.stringify(testCase.link)}`);
    }
    if (eventCount !== completed.get(testCase.name)) {
      throw new Error(`Production ${testCase.name} emitted ${eventCount} cell writes; Pascal emitted ${completed.get(testCase.name)}`);
    }

    const productionEventBase = caseIndex * eventCapacity * 4;
    const expectedEvents = pascalEvents.get(testCase.name);
    for (let event = 0; event < eventCount; event++) {
      for (let field = 0; field < 4; field++) {
        const actual = productionEvents[productionEventBase + event * 4 + field];
        const expected = expectedEvents[event][field];
        if (actual !== expected) {
          const fieldName = ['x', 'y', 'attribute', 'CP437'][field];
          throw new Error(`First label cell-event divergence ${testCase.name}, event ${event + 1}, ${fieldName}: production ${actual}, Pascal ${expected}; Pascal event=${expectedEvents[event].join('/')}`);
        }
        comparedEventFields++;
      }
    }
    comparedEvents += eventCount;

    const screenBase = caseIndex * 4000;
    for (let byte = 0; byte < 4000; byte++) {
      const actual = productionScreens[screenBase + byte];
      const expected = pascalScreens[caseIndex][byte];
      if (actual !== expected) {
        const cell = Math.floor(byte / 2);
        throw new Error(`First label final-screen divergence ${testCase.name}, row ${Math.floor(cell / 80)}, column ${cell % 80}, ${byte % 2 === 0 ? 'CP437' : 'attribute'}: production ${actual}, Pascal ${expected}`);
      }
      comparedScreenBytes++;
    }
  }

  console.log(`Text-window label D/DP: ${cases.length}/${cases.length} compiled-Pascal cases matched (case-insensitive/prefix jumps, missing-label close request, and hyperlink-as-select); ${comparedEvents}/${comparedEvents} ordered cell writes (${comparedEventFields}/${comparedEventFields} fields) and ${comparedScreenBytes}/${comparedScreenBytes} final 80x25 character/attribute bytes matched.`);
})();
