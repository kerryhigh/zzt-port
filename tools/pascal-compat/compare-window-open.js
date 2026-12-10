const fs = require('node:fs');

const [resultPath, eventsPath, screenPath, wasmPath] = process.argv.slice(2);
if (![resultPath, eventsPath, screenPath, wasmPath].every(Boolean)) {
  throw new Error('Usage: node compare-window-open.js WNOPEN.OUT WNOPECE.OUT WNOPESC.OUT window_close.wasm');
}

const FRAME_COUNT = 10;
const WRITES_PER_FRAME = 196;

function parseScreen(path) {
  const rows = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 25) throw new Error(`${path} should contain 25 screen rows; got ${rows.length}`);
  const bytes = [];
  for (let y = 0; y < 25; y++) {
    const parts = rows[y].trim().split(/\s+/);
    const label = parts.shift();
    const rowY = Number(parts.shift());
    const rowBytes = parts.map(Number);
    if (label !== 'open' || rowY !== y || rowBytes.length !== 160
        || rowBytes.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
      throw new Error(`Malformed Pascal open screen row ${y} in ${path}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
}

const resultRows = fs.readFileSync(resultPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== 1) throw new Error(`Pascal open result should contain one row; got ${resultRows.length}`);
const result = resultRows[0].trim().split(/\s+/);
if (result.length !== 2 || result[0] !== 'open') throw new Error(`Malformed Pascal open result: ${resultRows[0]}`);
const expectedEventCount = Number(result[1]);
if (!Number.isInteger(expectedEventCount) || expectedEventCount < 0) throw new Error(`Invalid Pascal event count: ${resultRows[0]}`);

const expectedEvents = [];
let terminatorCount = null;
for (const row of fs.readFileSync(eventsPath, 'ascii').trim().split(/\r?\n/)) {
  const parts = row.trim().split(/\s+/);
  const label = parts.shift();
  if (label === 'END') {
    const caseName = parts.shift();
    const count = Number(parts.shift());
    if (caseName !== 'open' || parts.length !== 0 || terminatorCount !== null || count !== expectedEvents.length) {
      throw new Error(`Malformed Pascal open event terminator: ${row}`);
    }
    terminatorCount = count;
    continue;
  }
  const values = parts.map(Number);
  if (label !== 'open' || values.length !== 4
      || values.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal open cell event: ${row}`);
  }
  expectedEvents.push(values);
}
if (terminatorCount !== expectedEventCount || expectedEvents.length !== expectedEventCount) {
  throw new Error(`Pascal open counts disagree: result=${expectedEventCount}, events=${expectedEvents.length}, terminator=${terminatorCount}`);
}
if (expectedEventCount < FRAME_COUNT * WRITES_PER_FRAME) {
  throw new Error(`Pascal output lacks ten complete animation frames: ${expectedEventCount} events`);
}

const pascalScreen = parseScreen(screenPath);

function compareEvent(index, actual, expected) {
  for (let field = 0; field < 4; field++) {
    if (actual[field] !== expected[field]) {
      throw new Error(`Open event ${index} field ${field} differs: production=${actual.join(',')} Pascal=${expected.join(',')}`);
    }
  }
}

function compareScreen(actual, expected, label) {
  for (let offset = 0; offset < 4000; offset++) {
    if (actual[offset] !== expected[offset]) {
      const cell = Math.floor(offset / 2);
      throw new Error(`${label} differs at cell (${cell % 80},${Math.floor(cell / 80)}) byte ${offset % 2}: production=${actual[offset]} Pascal=${expected[offset]}`);
    }
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const memory = instance.exports.memory.buffer;
  const status = instance.exports.run_window_open_checks();
  if (status !== 0) throw new Error(`Production open-draw check returned ${status}`);

  const eventCount = new Int16Array(memory, instance.exports.window_open_event_count_ptr(), 1)[0];
  if (eventCount !== expectedEventCount) {
    throw new Error(`Production emitted ${eventCount} open writes; Pascal emitted ${expectedEventCount}`);
  }
  const productionEvents = new Int16Array(memory, instance.exports.window_open_events_ptr(), eventCount * 4);
  const productionFrameCounts = new Int16Array(memory, instance.exports.window_open_frame_counts_ptr(), FRAME_COUNT);
  const productionFrames = new Uint8Array(memory, instance.exports.window_open_frame_screens_ptr(), FRAME_COUNT * 4000);
  const productionFinal = new Uint8Array(memory, instance.exports.window_open_final_screen_ptr(), 4000);

  const replay = [];
  for (let y = 0; y < 25; y++) {
    for (let x = 0; x < 80; x++) {
      replay.push((x * 17 + y * 7) & 255, (x * 3 + y * 5) & 255);
    }
  }

  let frameScreenBytes = 0;
  for (let frame = 0; frame < FRAME_COUNT; frame++) {
    if (productionFrameCounts[frame] !== WRITES_PER_FRAME) {
      throw new Error(`Production animation frame ${frame} emitted ${productionFrameCounts[frame]} writes; expected ${WRITES_PER_FRAME}`);
    }
    const frameStart = frame * WRITES_PER_FRAME;
    for (let i = 0; i < WRITES_PER_FRAME; i++) {
      const eventIndex = frameStart + i;
      const actual = Array.from(productionEvents.slice(eventIndex * 4, eventIndex * 4 + 4));
      const expected = expectedEvents[eventIndex];
      compareEvent(eventIndex, actual, expected);
      const [x, y, color, chr] = expected;
      const offset = (y * 80 + x) * 2;
      replay[offset] = chr;
      replay[offset + 1] = color;
    }
    const actualScreen = productionFrames.subarray(frame * 4000, (frame + 1) * 4000);
    compareScreen(actualScreen, replay, `Animation frame ${frame}`);
    frameScreenBytes += 4000;
  }

  for (let eventIndex = FRAME_COUNT * WRITES_PER_FRAME; eventIndex < expectedEventCount; eventIndex++) {
    const actual = Array.from(productionEvents.slice(eventIndex * 4, eventIndex * 4 + 4));
    const expected = expectedEvents[eventIndex];
    compareEvent(eventIndex, actual, expected);
    const [x, y, color, chr] = expected;
    const offset = (y * 80 + x) * 2;
    replay[offset] = chr;
    replay[offset + 1] = color;
  }

  compareScreen(productionFinal, pascalScreen, 'Final open screen');
  compareScreen(replay, pascalScreen, 'Replayed Pascal final screen');
  console.log(`Text-window open D/DP: ${FRAME_COUNT}/${FRAME_COUNT} frames matched; ${eventCount}/${eventCount} ordered cell writes and ${eventCount * 4}/${eventCount * 4} event fields matched; ${frameScreenBytes}/${frameScreenBytes} per-frame screen bytes and 4000/4000 final screen bytes matched.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
