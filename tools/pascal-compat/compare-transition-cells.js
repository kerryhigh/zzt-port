const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-transition-cells.js TRNDRAW.OUT integrated_gameplay.wasm');
}

const width = 60;
const height = 25;
const capacity = 3500;
const caseNames = ['fill-load', 'board-change'];
const expectedCounts = [width * height, (width * height * 2) + (width * 2) + (height * 2)];
const cases = new Map();
for (const name of caseNames) cases.set(name, []);

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
let lineIndex = 0;
for (const name of caseNames) {
  const header = lines[lineIndex++]?.trim().split(/\s+/);
  if (!header || header.length !== 2 || header[0] !== 'CASE' || header[1] !== name) {
    throw new Error(`Malformed/missing Pascal ${name} header at line ${lineIndex}: ${lines[lineIndex - 1]}`);
  }
  const count = expectedCounts[caseNames.indexOf(name)];
  const events = cases.get(name);
  for (let eventIndex = 0; eventIndex < count; eventIndex++) {
    const row = lines[lineIndex++]?.trim().split(/\s+/);
    if (!row || row.length !== 7 || row[0] !== 'EVENT' || row[1] !== name) {
      throw new Error(`Malformed Pascal ${name} event at line ${lineIndex}: ${lines[lineIndex - 1]}`);
    }
    const values = row.slice(2).map(Number);
    if (values.some((value) => !Number.isInteger(value)) || values[0] !== eventIndex + 1
        || values[1] < 0 || values[1] >= width || values[2] < 0 || values[2] >= height
        || values.slice(3).some((value) => value < 0 || value > 255)) {
      throw new Error(`Invalid Pascal ${name} event at line ${lineIndex}: ${lines[lineIndex - 1]}`);
    }
    events.push(values.slice(1));
  }
  const footer = lines[lineIndex++]?.trim().split(/\s+/);
  if (!footer || footer.length !== 4 || footer[0] !== 'END' || footer[1] !== name
      || Number(footer[2]) !== count || Number(footer[3]) !== 0) {
    throw new Error(`Pascal ${name} footer mismatch at line ${lineIndex}: ${lines[lineIndex - 1]}; expected count=${count}, overflow=0.`);
  }
}
if (lineIndex !== lines.length) throw new Error(`Unexpected trailing Pascal output at line ${lineIndex + 1}.`);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_transition_cell_capture_checks();
  if (status !== 0) throw new Error(`Production transition cell capture returned ${status}`);

  const view = new DataView(instance.exports.memory.buffer);
  const output = instance.exports.transition_cell_output_ptr();
  const counts = instance.exports.transition_cell_counts_ptr();
  const overflows = instance.exports.transition_cell_overflows_ptr();
  let compared = 0;
  for (let caseIndex = 0; caseIndex < caseNames.length; caseIndex++) {
    const name = caseNames[caseIndex];
    const count = view.getInt16(counts + caseIndex * 2, true);
    const overflow = view.getInt16(overflows + caseIndex * 2, true);
    const expected = cases.get(name);
    if (overflow !== 0 || count !== expected.length) {
      throw new Error(`Production ${name} emitted count=${count}, overflow=${overflow}; Pascal emitted ${expected.length}.`);
    }
    const actual = [];
    let firstDifference = -1;
    for (let eventIndex = 0; eventIndex < count; eventIndex++) {
      const base = output + ((caseIndex * capacity + eventIndex) * 4 * 2);
      const event = [0, 1, 2, 3].map((field) => view.getInt16(base + field * 2, true));
      actual.push(event);
      if (firstDifference < 0 && event.some((value, field) => value !== expected[eventIndex][field])) {
        firstDifference = eventIndex;
      }
    }
    if (firstDifference >= 0) {
      const start = Math.max(0, firstDifference - 2);
      const end = Math.min(count - 1, firstDifference + 2);
      const context = [];
      for (let eventIndex = start; eventIndex <= end; eventIndex++) {
        context.push(`#${eventIndex + 1} Pascal=${expected[eventIndex].join(',')} production=${actual[eventIndex].join(',')}`);
      }
      throw new Error(`Transition ${name} first differs at event ${firstDifference + 1}; surrounding events: ${context.join('; ')}`);
    }
    compared += count;
    console.log(`Transition ${name}: matched all ${count} ordered (x,y,color,CP437) writes.`);
  }
  console.log(`Turbo Pascal versus production transition rendering matched ${compared} ordered writes across both D/DP cases.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
