const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-board-border-output.js BORDRPR.OUT oop_movement.wasm');
}

const passCount = 4;
const eventsPerPass = 170;
const stride = 9;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const expectedCount = passCount * eventsPerPass;
if (lines.length !== expectedCount) {
  throw new Error(`Pascal BoardDrawBorder output should contain ${expectedCount} rows; got ${lines.length}.`);
}

const rows = [];
for (let i = 0; i < lines.length; i++) {
  const fields = lines[i].trim().split(/\s+/);
  if (fields.length !== stride + 1 || fields[0] !== 'border') {
    throw new Error(`Malformed Pascal border row ${i + 1}: ${lines[i]}`);
  }
  const values = fields.slice(1).map(Number);
  const pass = Math.floor(i / eventsPerPass);
  const event = i % eventsPerPass;
  if (values.some((value) => !Number.isInteger(value)) || values[0] !== pass || values[1] !== event) {
    throw new Error(`Unexpected BoardDrawBorder event index at row ${i + 1}: ${lines[i]}`);
  }
  let cellX;
  let cellY;
  if (event < 120) {
    cellX = Math.floor(event / 2) + 1;
    cellY = event % 2 === 0 ? 1 : 25;
  } else {
    const sideEvent = event - 120;
    cellX = sideEvent % 2 === 0 ? 1 : 60;
    cellY = Math.floor(sideEvent / 2) + 1;
  }
  if (values[2] !== cellX - 1 || values[3] !== cellY - 1 || values[4] !== 1) {
    throw new Error(`BoardDrawBorder source-order mismatch at pass ${pass}, event ${event}: ${values.slice(2, 5)}`);
  }
  rows.push(values);
}

function requireField(pass, event, field, expected, label) {
  const actual = rows[pass * eventsPerPass + event][field];
  if (actual !== expected) {
    throw new Error(`${label}: pass ${pass}, event ${event}, field ${field + 1} was ${actual}; expected ${expected}.`);
  }
}

// The torch boundary is strict: pass 0 has distance squared 50, while pass 1 is inside it.
requireField(0, 18, 5, 0x07, 'Dark torch-boundary attribute');
requireField(0, 18, 6, 176, 'Dark torch-boundary glyph');
if (rows[eventsPerPass + 18][5] === 0x07 && rows[eventsPerPass + 18][6] === 176) {
  throw new Error('Torch interior remained dark in the next pass.');
}
requireField(2, 14, 5, 0x1F, 'Color text attribute');
requireField(2, 14, 6, 0xE7, 'Color text glyph');
requireField(3, 14, 5, 0x10, 'Monochrome text attribute');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, { env: new Proxy({}, { get: () => () => 0 }) });
  const status = instance.exports.run_board_border_capture_checks();
  if (status !== 0) throw new Error(`Production BoardDrawBorder capture returned ${status}.`);
  const pointer = instance.exports.board_border_draw_output_ptr();
  const actual = new Int16Array(instance.exports.memory.buffer, pointer, expectedCount * stride);
  for (let i = 0; i < rows.length; i++) {
    const production = Array.from(actual.slice(i * stride, (i + 1) * stride));
    const diff = rows[i].findIndex((value, field) => value !== production[field]);
    if (diff >= 0) {
      const contextStart = Math.max(0, i - 2);
      const contextEnd = Math.min(rows.length - 1, i + 2);
      const context = [];
      for (let j = contextStart; j <= contextEnd; j++) {
        context.push(`#${j} Pascal=[${rows[j]}] production=[${Array.from(actual.slice(j * stride, (j + 1) * stride))}]`);
      }
      throw new Error(`BoardDrawBorder first differs at pass ${Math.floor(i / eventsPerPass)}, event ${i % eventsPerPass}, field ${diff + 1}; context: ${context.join('; ')}`);
    }
  }
  console.log(`Turbo Pascal versus production BoardDrawBorder matched ${expectedCount}/${expectedCount} ordered events, including duplicate corners, darkness boundary, and color/monochrome text.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
