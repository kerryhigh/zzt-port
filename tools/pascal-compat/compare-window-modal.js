const fs = require('node:fs');

const [resultPath, cellsPath, screenPath, wasmPath] = process.argv.slice(2);
if (![resultPath, cellsPath, screenPath, wasmPath].every(Boolean)) {
  throw new Error('Usage: node compare-window-modal.js MODAL.OUT MODALCE.OUT MODALSC.OUT window_close.wasm');
}

const cases = [
  { name: 'mixed', line: 2, rejected: 1, key: 0, link: '' },
  { name: 'prefix', line: 3, rejected: 1, key: 0, link: '' },
  { name: 'missing', line: 1, rejected: 0, key: 13, link: '' },
  { name: 'select', line: 1, rejected: 0, key: 13, link: 'mIxEd' },
];

const resultRows = fs.readFileSync(resultPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== cases.length) {
  throw new Error(`Pascal modal result should contain ${cases.length} cases; got ${resultRows.length}`);
}
for (let i = 0; i < cases.length; i++) {
  const values = resultRows[i].trim().split(/\s+/);
  const expected = cases[i];
  if (values.length !== 6 || values[0] !== expected.name
      || Number(values[1]) !== expected.line
      || Number(values[2]) !== expected.rejected
      || Number(values[3]) !== expected.key
      || Number(values[4]) !== expected.link.length
      || values[5] !== (expected.link || '-')) {
    throw new Error(`Unexpected direct-Pascal modal result for ${expected.name}: ${resultRows[i]}`);
  }
}

const pascalEvents = new Map(cases.map(({ name }) => [name, []]));
const ended = new Map();
for (const row of fs.readFileSync(cellsPath, 'ascii').trim().split(/\r?\n/)) {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  if (name === 'END') {
    const caseName = parts.shift();
    const count = Number(parts.shift());
    const events = pascalEvents.get(caseName);
    if (!events || ended.has(caseName) || parts.length !== 0 || count !== events.length) {
      throw new Error(`Malformed Pascal modal event terminator: ${row}`);
    }
    ended.set(caseName, count);
    continue;
  }
  const events = pascalEvents.get(name);
  const values = parts.map(Number);
  if (!events || ended.has(name) || values.length !== 4
      || values.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal modal cell event: ${row}`);
  }
  events.push(values);
}
if (ended.size !== cases.length) throw new Error(`Pascal modal capture ended ${ended.size}/${cases.length} cases`);

const screenRows = fs.readFileSync(screenPath, 'ascii').trim().split(/\r?\n/);
if (screenRows.length !== cases.length * 25) {
  throw new Error(`Pascal modal screen should contain ${cases.length * 25} rows; got ${screenRows.length}`);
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
      throw new Error(`Malformed Pascal modal screen ${testCase.name} row ${y}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_window_modal_checks();
  if (status !== 0) throw new Error(`Production classic-window callback returned ${status}`);

  const memory = instance.exports.memory.buffer;
  const results = new Int16Array(memory, instance.exports.window_modal_results_ptr(), cases.length * 5);
  const links = new Uint8Array(memory, instance.exports.window_modal_links_ptr(), cases.length * 21);
  const events = new Int16Array(memory, instance.exports.window_modal_events_ptr(), cases.length * 16000 * 4);
  const screens = new Uint8Array(memory, instance.exports.window_modal_screens_ptr(), cases.length * 4000);
  let comparedEventFields = 0;
  let comparedScreenBytes = 0;

  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const testCase = cases[caseIndex];
    const resultBase = caseIndex * 5;
    const eventCount = results[resultBase + 2];
    if (results[resultBase] !== testCase.line - 1
        || results[resultBase + 1] !== (testCase.rejected ? 0 : 1)
        || results[resultBase + 4] !== 3) {
      throw new Error(`Production modal state differs for ${testCase.name}: line=${results[resultBase]}, accepted=${results[resultBase + 1]}, exit=${results[resultBase + 4]}`);
    }
    const linkBase = caseIndex * 21;
    let linkEnd = linkBase;
    while (linkEnd < linkBase + 21 && links[linkEnd] !== 0) linkEnd++;
    const productionLink = Buffer.from(links.slice(linkBase, linkEnd)).toString('ascii');
    if (productionLink !== testCase.link) {
      throw new Error(`Production modal hyperlink differs for ${testCase.name}: ${JSON.stringify(productionLink)} vs ${JSON.stringify(testCase.link)}`);
    }

    const expectedEvents = pascalEvents.get(testCase.name);
    if (eventCount !== expectedEvents.length) {
      throw new Error(`Modal ${testCase.name} first event-count divergence: production ${eventCount}, Pascal ${expectedEvents.length}; production callback calls=${results[resultBase + 3]}`);
    }
    const eventBase = caseIndex * 16000 * 4;
    for (let event = 0; event < eventCount; event++) {
      for (let field = 0; field < 4; field++) {
        const actual = events[eventBase + event * 4 + field];
        const expected = expectedEvents[event][field];
        if (actual !== expected) {
          const names = ['x', 'y', 'attribute', 'CP437'];
          throw new Error(`First modal ${testCase.name} event divergence at write ${event + 1}, ${names[field]}: production ${actual}, Pascal ${expected}; production callback calls=${results[resultBase + 3]}`);
        }
        comparedEventFields++;
      }
    }

    const screenBase = caseIndex * 4000;
    for (let byte = 0; byte < 4000; byte++) {
      const actual = screens[screenBase + byte];
      const expected = pascalScreens[caseIndex][byte];
      if (actual !== expected) {
        const cell = Math.floor(byte / 2);
        throw new Error(`First modal ${testCase.name} final-screen divergence at row ${Math.floor(cell / 80)}, column ${cell % 80}, ${byte % 2 ? 'attribute' : 'CP437'}: production ${actual}, Pascal ${expected}`);
      }
      const x = (byte >> 1) % 80;
      const y = Math.floor((byte >> 1) / 80);
      const seeded = (byte & 1) ? ((x * 3 + y * 5) & 255) : ((x * 17 + y * 7) & 255);
      if (actual !== seeded) {
        throw new Error(`Modal ${testCase.name} did not restore seeded screen byte ${byte}: production ${actual}, expected ${seeded}`);
      }
      comparedScreenBytes++;
    }
  }

  const eventTotal = cases.reduce((sum, item) => sum + pascalEvents.get(item.name).length, 0);
  console.log(`Text-window modal caller D/DP: ${cases.length}/${cases.length} selector outcomes, ${eventTotal}/${eventTotal} ordered cell writes (${comparedEventFields}/${comparedEventFields} fields), and ${comparedScreenBytes}/${comparedScreenBytes} final 80x25 character/attribute bytes matched; all seeded screens restored.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
