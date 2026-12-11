const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-board-tile-output.js TILEOUT.OUT oop_movement.wasm');
}

const cases = [];
const baseCaseId = 54 * 256;
const boardWidth = 60;
const boardHeight = 25;
for (let element = 0; element <= 53; element++) {
  for (let color = 0; color <= 0xFF; color++) {
    cases.push({ id: (element * 256) + color, x: 10, y: 10, element, color, dark: 0, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 });
  }
}
let branchBaseCaseId = baseCaseId;
for (let element = 0; element <= 53; element++) {
  for (let y = 1; y <= boardHeight; y++) {
    for (let x = 1; x <= boardWidth; x++) {
      cases.push({ id: branchBaseCaseId++, x, y, element, color: 0xA6, dark: 0, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 });
    }
  }
}
for (let element = 47; element <= 53; element++) {
  cases.push({ id: branchBaseCaseId + element - 47, x: 10, y: 10, element, color: 0xA6, dark: 0, torch: 0, px: 1, py: 1, force: 0, mono: 1, tick: 7, p1: 5, sx: 1, sy: -1 });
}
cases.push(
  { id: branchBaseCaseId + 7, x: 12, y: 12, element: 22, color: 0xA6, dark: 1, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 8, x: 12, y: 12, element: 4, color: 0xA6, dark: 1, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 9, x: 12, y: 12, element: 11, color: 0xA6, dark: 1, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 10, x: 12, y: 12, element: 6, color: 0xA6, dark: 1, torch: 0, px: 1, py: 1, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 11, x: 14, y: 10, element: 22, color: 0xA6, dark: 1, torch: 1, px: 10, py: 10, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 12, x: 10, y: 15, element: 22, color: 0xA6, dark: 1, torch: 1, px: 10, py: 10, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 13, x: 14, y: 10, element: 22, color: 0xA6, dark: 1, torch: 0, px: 10, py: 10, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 14, x: 14, y: 10, element: 22, color: 0xA6, dark: 1, torch: 0, px: 10, py: 10, force: 1, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 15, x: 0, y: 0, element: 22, color: 0xD4, dark: 0, torch: 0, px: 10, py: 10, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
  { id: branchBaseCaseId + 16, x: 61, y: 26, element: 22, color: 0xD4, dark: 0, torch: 0, px: 10, py: 10, force: 0, mono: 0, tick: 7, p1: 5, sx: 1, sy: -1 },
);
if (cases.length !== branchBaseCaseId + 17) throw new Error(`Internal BoardDrawTile case count is ${cases.length}, expected ${branchBaseCaseId + 17}.`);

function expectedEvent(test, observed) {
  if (test.dark) {
    const dx = test.px - test.x;
    const dy = test.py - test.y;
    const visibleInDark = [4, 6, 11].includes(test.element);
    const lit = test.torch > 0 && (dx * dx + 2 * dy * dy) < 50;
    if (!visibleInDark && !lit && !test.force) return [1, 1, test.x - 1 < 0 ? 255 : test.x - 1, test.y - 1 < 0 ? 255 : test.y - 1, 0x07, 176];
  }

  if (test.element === 0) return [1, 1, test.x - 1 < 0 ? 255 : test.x - 1, test.y - 1 < 0 ? 255 : test.y - 1, 0x0F, 32];
  let attr;
  let character;
  if (test.element >= 47) {
    character = test.color;
    attr = test.element === 53 ? 0x0F : ((((test.element - 47 + 1) << 4) | (test.mono ? 0 : 0x0F)) & 0xFF);
  } else {
    const drawCallbackElements = new Set([12, 13, 15, 16, 17, 29, 30, 31, 36, 39, 40]);
    attr = drawCallbackElements.has(test.element) ? observed[8] : test.color;
    // Element callbacks and defaults are compared from the compiled source below;
    // the direct output is retained as the expectation for this shared run.
    character = null;
  }
  return [1, 1, test.x - 1 < 0 ? 255 : test.x - 1, test.y - 1 < 0 ? 255 : test.y - 1, attr, character];
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== cases.length) throw new Error(`Pascal output should contain ${cases.length} rows; got ${lines.length}.`);
const pascalRows = [];
for (let i = 0; i < cases.length; i++) {
  const fields = lines[i].trim().split(/\s+/);
  if (fields.length !== 10 || fields[0] !== 'tile') throw new Error(`Malformed Pascal row ${i + 1}: ${lines[i]}`);
  const values = fields.slice(1).map(Number);
  if (values.some((value) => !Number.isInteger(value)) || values[0] !== cases[i].id) {
    throw new Error(`Unexpected Pascal BoardDrawTile row ${i + 1}: ${lines[i]}`);
  }
  pascalRows.push(values);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, { env: new Proxy({}, { get: () => () => 0 }) });
  const status = instance.exports.run_board_tile_draw_capture_checks();
  if (status !== 0) throw new Error(`Production BoardDrawTile capture returned ${status}.`);
  const pointer = instance.exports.board_tile_draw_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, cases.length * 9);
  let compared = 0;
  for (let i = 0; i < cases.length; i++) {
    const expected = pascalRows[i];
    const production = Array.from(actual.slice(i * 9, (i + 1) * 9));
    const diff = expected.findIndex((value, field) => value !== production[field]);
    if (diff >= 0) {
      const contextStart = Math.max(0, i - 2);
      const contextEnd = Math.min(cases.length - 1, i + 2);
      const context = [];
      for (let j = contextStart; j <= contextEnd; j++) {
        context.push(`#${j} Pascal=[${pascalRows[j]}] production=[${Array.from(actual.slice(j * 9, (j + 1) * 9))}]`);
      }
      throw new Error(`BoardDrawTile case ${cases[i].id} first differs at field ${diff + 1}; context: ${context.join('; ')}`);
    }
    const branchExpected = expectedEvent(cases[i], expected);
    for (let field = 0; field < branchExpected.length; field++) {
      if (branchExpected[field] !== null && expected[field + 1] !== branchExpected[field]) {
        throw new Error(`Pascal BoardDrawTile case ${cases[i].id} violates source-derived branch expectation at field ${field + 1}: got ${expected[field + 1]}, expected ${branchExpected[field]}.`);
      }
    }
    compared++;
  }
  console.log(`Turbo Pascal versus production BoardDrawTile matched ${compared}/${cases.length} cases across every tile color byte and all 1,500 playable coordinates for every ElementDefs slot, plus monochrome, darkness, torch, and fringe cases.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
