const fs = require('node:fs');

const [resultPath, cellsPath, openScreenPath, finalScreenPath, wasmPath] = process.argv.slice(2);
if (![resultPath, cellsPath, openScreenPath, finalScreenPath, wasmPath].every(Boolean)) {
  throw new Error('Usage: node compare-window-close.js WNCLOSE.OUT WNCLOCE.OUT WNCLOOP.OUT WNCLOSC.OUT window_close.wasm');
}

function parseScreen(path, expectedLabel) {
  const rows = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (rows.length !== 25) throw new Error(`${path} should contain 25 screen rows; got ${rows.length}`);
  const bytes = [];
  for (let y = 0; y < 25; y++) {
    const parts = rows[y].trim().split(/\s+/);
    const label = parts.shift();
    const rowY = Number(parts.shift());
    const rowBytes = parts.map(Number);
    if (label !== expectedLabel || rowY !== y || rowBytes.length !== 160
        || rowBytes.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
      throw new Error(`Malformed ${expectedLabel} Pascal screen row ${y} in ${path}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
}

const resultRows = fs.readFileSync(resultPath, 'ascii').trim().split(/\r?\n/);
if (resultRows.length !== 1) throw new Error(`Pascal close result should contain one row; got ${resultRows.length}`);
const resultValues = resultRows[0].trim().split(/\s+/);
if (resultValues.length !== 2 || resultValues[0] !== 'close') throw new Error(`Malformed Pascal close result: ${resultRows[0]}`);
const expectedEventCount = Number(resultValues[1]);
if (!Number.isInteger(expectedEventCount) || expectedEventCount < 0) throw new Error(`Invalid Pascal close event count: ${resultRows[0]}`);

const events = [];
let terminatorCount = null;
for (const row of fs.readFileSync(cellsPath, 'ascii').trim().split(/\r?\n/)) {
  const parts = row.trim().split(/\s+/);
  const label = parts.shift();
  if (label === 'END') {
    const caseName = parts.shift();
    const count = Number(parts.shift());
    if (caseName !== 'close' || parts.length !== 0 || terminatorCount !== null || count !== events.length) {
      throw new Error(`Malformed Pascal close event terminator: ${row}`);
    }
    terminatorCount = count;
    continue;
  }
  const values = parts.map(Number);
  if (label !== 'close' || values.length !== 4
      || values.some(value => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Pascal close cell event: ${row}`);
  }
  events.push(values);
}
if (terminatorCount !== expectedEventCount || events.length !== expectedEventCount) {
  throw new Error(`Pascal close capture count disagrees: result=${expectedEventCount}, events=${events.length}, terminator=${terminatorCount}`);
}
if (expectedEventCount !== 1980) throw new Error(`Expected ten original close frames with 198 writes each; got ${expectedEventCount} writes`);

const pascalOpenScreen = parseScreen(openScreenPath, 'open');
const pascalFinalScreen = parseScreen(finalScreenPath, 'final');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const memory = instance.exports.memory.buffer;
  const openInput = new Uint8Array(memory, instance.exports.window_close_open_screen_ptr(), 4000);
  openInput.set(pascalOpenScreen);
  const status = instance.exports.run_window_close_checks();
  if (status !== 0) throw new Error(`Production window-close check returned ${status}`);

  const eventCount = new Int16Array(memory, instance.exports.window_close_event_count_ptr(), 1)[0];
  if (eventCount !== expectedEventCount) {
    throw new Error(`Production close emitted ${eventCount} cell writes; Pascal emitted ${expectedEventCount}`);
  }
  const productionEvents = new Int16Array(memory,
    instance.exports.window_close_events_ptr(), eventCount * 4);
  const productionFrameCounts = new Int16Array(memory,
    instance.exports.window_close_frame_counts_ptr(), 10);
  const productionFrames = new Uint8Array(memory,
    instance.exports.window_close_frame_screens_ptr(), 10 * 4000);
  const productionFinal = new Uint8Array(memory,
    instance.exports.window_close_final_screen_ptr(), 4000);

  let comparedEventFields = 0;
  let comparedFrameBytes = 0;
  const writesPerFrame = expectedEventCount / 10;
  if (!Number.isInteger(writesPerFrame)) throw new Error(`Pascal close writes do not divide into ten frames: ${expectedEventCount}`);
  const reconstructed = Uint8Array.from(pascalOpenScreen);
  for (let frame = 0; frame < 10; frame++) {
    if (productionFrameCounts[frame] !== writesPerFrame) {
      throw new Error(`Production close frame ${frame} emitted ${productionFrameCounts[frame]} writes; Pascal emitted ${writesPerFrame}`);
    }
    for (let i = 0; i < writesPerFrame; i++) {
      const event = frame * writesPerFrame + i;
      for (let field = 0; field < 4; field++) {
        const actual = productionEvents[event * 4 + field];
        const expected = events[event][field];
        if (actual !== expected) {
          const name = ['x', 'y', 'attribute', 'CP437'][field];
          throw new Error(`First close divergence at frame ${frame}, event ${event + 1}, ${name}: production ${actual}, Pascal ${expected}; Pascal event=${events[event].join('/')}`);
        }
        comparedEventFields++;
      }
      const [x, y, attribute, cp437] = events[event];
      const offset = (y * 80 + x) * 2;
      reconstructed[offset] = cp437;
      reconstructed[offset + 1] = attribute;
    }
    const frameBase = frame * 4000;
    for (let byte = 0; byte < 4000; byte++) {
      const actual = productionFrames[frameBase + byte];
      const expected = reconstructed[byte];
      if (actual !== expected) {
        const cell = Math.floor(byte / 2);
        throw new Error(`First close frame-screen divergence at frame ${frame}, row ${Math.floor(cell / 80)}, column ${cell % 80}, ${byte % 2 === 0 ? 'CP437' : 'attribute'}: production ${actual}, Pascal-reconstructed ${expected}`);
      }
      comparedFrameBytes++;
    }
  }

  for (let byte = 0; byte < 4000; byte++) {
    if (productionFinal[byte] !== pascalFinalScreen[byte]) {
      const cell = Math.floor(byte / 2);
      throw new Error(`First final close-screen divergence, row ${Math.floor(cell / 80)}, column ${cell % 80}, ${byte % 2 === 0 ? 'CP437' : 'attribute'}: production ${productionFinal[byte]}, Pascal ${pascalFinalScreen[byte]}`);
    }
    const cell = Math.floor(byte / 2);
    const x = cell % 80;
    const y = Math.floor(cell / 80);
    const expectedInitial = byte % 2 === 0 ? ((x * 17 + y * 7) & 255) : ((x * 3 + y * 5) & 255);
    if (pascalFinalScreen[byte] !== expectedInitial) {
      throw new Error(`Pascal close failed to restore initial framebuffer byte ${byte}: got ${pascalFinalScreen[byte]}, expected ${expectedInitial}`);
    }
  }

  console.log(`Text-window close D/DP: 10/10 close frames matched; ${expectedEventCount}/${expectedEventCount} ordered cell writes (${comparedEventFields}/${comparedEventFields} fields), ${comparedFrameBytes}/${comparedFrameBytes} per-frame screen bytes, and 4,000/4,000 final bytes restored to the initial framebuffer.`);
})();
