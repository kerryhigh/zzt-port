const fs = require('node:fs');

const [pascalPath, pascalCellsPath, pascalScreenPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !pascalCellsPath || !pascalScreenPath || !wasmPath) {
  throw new Error('Usage: node compare-scroll-touch.js SCROLLTH.OUT SCROLLCEL.OUT SCROLLSCR.OUT oop_movement.wasm');
}

const cases = [
  { name: 'default', title: 'Scroll' },
  { name: 'override', title: 'Scroll custom title' },
];
const expectedLines = ['First line', 'Second line'];
const expectedSoundBytes = [48, 1, 32, 1, 50, 1, 34, 1, 52, 1, 36, 1, 53, 1, 37, 1, 55, 1, 39, 1];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== cases.length) {
  throw new Error(`Turbo Pascal Scroll touch output should contain ${cases.length} cases; got ${rows.length}`);
}

function parsePascalRow(row, expectedCase) {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  const titleLength = Number(parts.shift());
  const titleBytes = parts.splice(0, titleLength).map(Number);
  const lineCount = Number(parts.shift());
  const lines = [];
  for (let i = 0; i < lineCount; i++) {
    const length = Number(parts.shift());
    lines.push(parts.splice(0, length).map(Number));
  }
  const tail = parts.map(Number);
  const expectedTitle = [...expectedCase.title].map((ch) => ch.charCodeAt(0));
  const expectedLineBytes = expectedLines.map((line) => [...line].map((ch) => ch.charCodeAt(0)));
  if (name !== expectedCase.name || titleLength !== expectedTitle.length
    || titleBytes.length !== expectedTitle.length || titleBytes.some((byte, i) => byte !== expectedTitle[i])
    || lineCount !== expectedLineBytes.length
    || lines.some((line, i) => line.length !== expectedLineBytes[i].length
      || line.some((byte, j) => byte !== expectedLineBytes[i][j]))
    || tail.length !== 266 || tail[0] !== 4 || tail[1] !== 0 || tail[2] !== 0 || tail[3] !== 2 || tail[4] !== -1) {
    throw new Error(`Unexpected Turbo Pascal Scroll touch case ${expectedCase.name}: ${row}`);
  }
  return { titleLength, titleBytes, lineCount, lines, tail };
}

const pascalValues = rows.map((row, i) => parsePascalRow(row, cases[i]));

const cellRows = fs.readFileSync(pascalCellsPath, 'ascii').trim().split(/\r?\n/);
const caseNames = new Set(cases.map((testCase) => testCase.name));
const eventsByCase = new Map(cases.map((testCase) => [testCase.name, []]));
const completedCases = new Map();
for (const row of cellRows) {
  const parts = row.trim().split(/\s+/);
  const first = parts.shift();
  if (first === 'END') {
    const name = parts.shift();
    const count = Number(parts.shift());
    const events = eventsByCase.get(name);
    if (!events || completedCases.has(name) || !Number.isInteger(count)
      || count !== events.length || parts.length !== 0) {
      throw new Error(`Malformed Turbo Pascal Scroll cell-case terminator: ${row}`);
    }
    completedCases.set(name, count);
    continue;
  }
  const name = first;
  const events = eventsByCase.get(name);
  const values = parts.map(Number);
  if (!events || completedCases.has(name) || values.length !== 4
    || values.some((value) => !Number.isInteger(value) || value < 0 || value > 255)) {
    throw new Error(`Malformed Turbo Pascal Scroll cell event: ${row}`);
  }
  events.push(values);
}
if (completedCases.size !== cases.length || [...caseNames].some((name) => !completedCases.has(name))) {
  throw new Error(`Turbo Pascal Scroll cell output closed ${completedCases.size}/${cases.length} cases`);
}
const pascalCellEvents = cases.map((testCase) => {
  const events = eventsByCase.get(testCase.name);
  return { count: completedCases.get(testCase.name), values: events.flat() };
});

const screenRows = fs.readFileSync(pascalScreenPath, 'ascii').trim().split(/\r?\n/);
if (screenRows.length !== cases.length * 25) {
  throw new Error(`Turbo Pascal Scroll screen output should contain ${cases.length * 25} rows; got ${screenRows.length}`);
}
const pascalScreens = cases.map((testCase, caseIndex) => {
  const bytes = [];
  for (let y = 0; y < 25; y++) {
    const parts = screenRows[caseIndex * 25 + y].trim().split(/\s+/);
    const name = parts.shift();
    const rowY = Number(parts.shift());
    const rowBytes = parts.map(Number);
    if (name !== testCase.name || rowY !== y || rowBytes.length !== 160
      || rowBytes.some((value) => !Number.isInteger(value) || value < 0 || value > 255)) {
      throw new Error(`Malformed Turbo Pascal Scroll screen ${testCase.name} row ${y}`);
    }
    bytes.push(...rowBytes);
  }
  return bytes;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let instance;
  let heapTop = 8 * 1024 * 1024;
  const allocations = new Map();
  const malloc = (size) => {
    const length = Math.max(1, Number(size) >>> 0);
    const pointer = heapTop;
    heapTop = (heapTop + length + 7) & ~7;
    if (heapTop > 15 * 1024 * 1024) return 0;
    allocations.set(pointer, length);
    return pointer;
  };
  const environment = new Proxy({}, {
    get: (_target, name) => {
      if (name === 'malloc') return malloc;
      if (name === 'free') return (pointer) => { allocations.delete(Number(pointer)); };
      if (name === 'realloc') return (pointer, size) => {
        pointer = Number(pointer);
        const length = Math.max(1, Number(size) >>> 0);
        if (!pointer) return malloc(length);
        const oldLength = allocations.get(pointer) || 0;
        if (length <= oldLength) {
          allocations.set(pointer, length);
          return pointer;
        }
        const nextPointer = malloc(length);
        if (!nextPointer) return 0;
        if (instance) {
          new Uint8Array(instance.exports.memory.buffer).copyWithin(
            nextPointer, pointer, pointer + oldLength
          );
        }
        return nextPointer;
      };
      return () => 0;
    }
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const status = instance.exports.run_scroll_touch_capture_checks();
  if (status !== 0) throw new Error(`Production Scroll touch capture returned ${status}`);

  const pointer = instance.exports.scroll_touch_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, 2 * 416);
  const cellPointer = instance.exports.scroll_window_cell_output_ptr();
  const cellStride = 2 + (8192 * 4);
  const productionCells = new Int16Array(instance.exports.memory.buffer, cellPointer, 2 * cellStride);
  const screenPointer = instance.exports.scroll_window_screen_output_ptr();
  const productionScreens = new Uint8Array(instance.exports.memory.buffer, screenPointer, 2 * 4000);
  let totalCellEvents = 0;
  let totalCellFields = 0;
  let comparedScreenFields = 0;
  let comparedSoundFields = 0;
  let comparedSoundBytes = 0;
  for (let caseIndex = 0; caseIndex < cases.length; caseIndex++) {
    const base = caseIndex * 416;
    const expected = pascalValues[caseIndex];
    const productionLineCount = production[base];
    const productionTitleLength = production[base + 1];
    if (productionLineCount !== expected.lineCount
      || productionTitleLength !== expected.titleLength) {
      throw new Error(`Scroll touch case ${cases[caseIndex].name} window shape differs: production ${productionLineCount}/${productionTitleLength}, Turbo Pascal ${expected.lineCount}/${expected.titleLength}`);
    }
    for (let i = 0; i < expected.titleBytes.length; i++) {
      if (production[base + 2 + i] !== expected.titleBytes[i]) {
        throw new Error(`Scroll touch case ${cases[caseIndex].name} title byte ${i + 1} differs: production ${production[base + 2 + i]}, Turbo Pascal ${expected.titleBytes[i]}`);
      }
    }
    const productionCapturedLineCount = production[base + 52];
    if (productionCapturedLineCount !== expected.lines.length) {
      throw new Error(`Scroll touch case ${cases[caseIndex].name} captured ${productionCapturedLineCount} lines, Turbo Pascal rendered ${expected.lines.length}`);
    }
    let lineOffset = base + 53;
    for (let lineIndex = 0; lineIndex < expected.lines.length; lineIndex++) {
      const productionLength = production[lineOffset++];
      const expectedLine = expected.lines[lineIndex];
      if (productionLength !== expectedLine.length) {
        throw new Error(`Scroll touch case ${cases[caseIndex].name} line ${lineIndex + 1} length differs: production ${productionLength}, Turbo Pascal ${expectedLine.length}`);
      }
      for (let charIndex = 0; charIndex < expectedLine.length; charIndex++) {
        const actual = production[lineOffset + charIndex];
        if (actual !== expectedLine[charIndex]) {
          throw new Error(`Scroll touch case ${cases[caseIndex].name} line ${lineIndex + 1} byte ${charIndex + 1} differs: production ${actual}, Turbo Pascal ${expectedLine[charIndex]}`);
        }
      }
      lineOffset += 50;
    }

    const expectedSound = expected.tail.slice(5);
    if (expectedSound.length !== 261
      || expectedSound[0] !== 2
      || expectedSound[1] !== 1
      || expectedSound[2] !== 1
      || expectedSound[3] !== 1
      || expectedSound[4] !== 1
      || expectedSound[5] !== expectedSoundBytes.length
      || expectedSound.slice(6, 6 + expectedSoundBytes.length).some((value, i) => value !== expectedSoundBytes[i])) {
      throw new Error(`Turbo Pascal Scroll touch case ${cases[caseIndex].name} has an unexpected logical sound state: ${expectedSound.slice(0, 6).join(' ')}`);
    }
    const soundBase = base + 155;
    const soundFieldNames = [
      'priority', 'playing', 'buffer position', 'duration multiplier', 'duration counter', 'queue length',
    ];
    for (let fieldIndex = 0; fieldIndex < expectedSound.length; fieldIndex++) {
      const actual = production[soundBase + fieldIndex];
      const value = expectedSound[fieldIndex];
      const field = fieldIndex < soundFieldNames.length
        ? soundFieldNames[fieldIndex]
        : `queue byte ${fieldIndex - soundFieldNames.length + 1}`;
      if (actual !== value) {
        throw new Error(`Scroll touch case ${cases[caseIndex].name} ${field} differs: production ${actual}, Turbo Pascal ${value}`);
      }
      if (fieldIndex >= soundFieldNames.length) {
        const queueIndex = fieldIndex - soundFieldNames.length;
        if (queueIndex < expectedSound[5]) {
          if (!Number.isInteger(value) || value < 0 || value > 255) {
            throw new Error(`Turbo Pascal Scroll touch case ${cases[caseIndex].name} queue byte ${queueIndex + 1} is outside 0..255: ${value}`);
          }
          comparedSoundBytes++;
        } else if (value !== -1) {
          throw new Error(`Turbo Pascal Scroll touch case ${cases[caseIndex].name} queue padding ${queueIndex + 1} is not excluded with -1: ${value}`);
        }
      }
    }
    comparedSoundFields += expectedSound.length;

    const cellBase = caseIndex * cellStride;
    const expectedCells = pascalCellEvents[caseIndex];
    const productionCount = productionCells[cellBase];
    const productionOverflow = productionCells[cellBase + 1];
    if (productionOverflow !== 0) {
      throw new Error(`Production Scroll text-window cell capture overflowed in case ${cases[caseIndex].name}`);
    }
    const fieldNames = ['x', 'y', 'color', 'character'];
    for (let eventIndex = 0; eventIndex < Math.min(productionCount, expectedCells.count); eventIndex++) {
      for (let fieldIndex = 0; fieldIndex < 4; fieldIndex++) {
        const expected = expectedCells.values[eventIndex * 4 + fieldIndex];
        const actual = productionCells[cellBase + 2 + eventIndex * 4 + fieldIndex];
        if (actual !== expected) {
          throw new Error(`Scroll text-window case ${cases[caseIndex].name} first cell-event difference at event ${eventIndex + 1}, ${fieldNames[fieldIndex]}: production ${actual}, Turbo Pascal ${expected}`);
        }
      }
    }
    if (productionCount !== expectedCells.count) {
      throw new Error(`Scroll text-window case ${cases[caseIndex].name} event count differs after ${Math.min(productionCount, expectedCells.count)} matching events: production ${productionCount}, Turbo Pascal ${expectedCells.count}`);
    }
    totalCellEvents += expectedCells.count;
    totalCellFields += expectedCells.values.length;

    const screenBase = caseIndex * 4000;
    const expectedScreen = pascalScreens[caseIndex];
    for (let byteIndex = 0; byteIndex < 4000; byteIndex++) {
      const actual = productionScreens[screenBase + byteIndex];
      const expected = expectedScreen[byteIndex];
      const cellIndex = byteIndex >> 1;
      const x = cellIndex % 80;
      const y = Math.floor(cellIndex / 80);
      const baseline = (byteIndex % 2 === 0)
        ? ((x * 17 + y * 7) & 0xff)
        : ((x * 3 + y * 5) & 0xff);
      if (x === 9 && y === 9) {
        const expectedRemoval = (byteIndex % 2 === 0) ? 32 : 15;
        if (actual !== expectedRemoval) {
          throw new Error(`Production Scroll removal draw differs at ${x},${y} byte ${byteIndex % 2}: got ${actual}, expected ${expectedRemoval}`);
        }
        if (expected !== expectedRemoval) {
          throw new Error(`Turbo Pascal Scroll-touch fixture did not draw the consumed scroll tile at ${x},${y}: byte ${byteIndex % 2} was ${expected}, expected ${expectedRemoval}`);
        }
        comparedScreenFields++;
        continue;
      }
      if (actual !== expected) {
        throw new Error(`Scroll text-window case ${cases[caseIndex].name} final framebuffer differs at byte ${byteIndex}: production ${actual}, Turbo Pascal ${expected}`);
      }
      if (actual !== baseline) {
        throw new Error(`Scroll text-window case ${cases[caseIndex].name} did not restore initial cell ${x},${y} byte ${byteIndex % 2}: got ${actual}, expected ${baseline}`);
      }
      comparedScreenFields++;
    }
  }

  console.log(`Turbo Pascal versus production Scroll touch: ${cases.length}/${cases.length} title/line cases and ${comparedSoundFields}/${comparedSoundFields} logical sound-queue fields (${comparedSoundBytes}/${comparedSoundBytes} active bytes) matched; ${totalCellEvents}/${totalCellEvents} ordered in-window cell events (${totalCellFields}/${totalCellFields} fields) matched; ${comparedScreenFields}/${comparedScreenFields} final screen bytes matched, including the Scroll removal draw.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
