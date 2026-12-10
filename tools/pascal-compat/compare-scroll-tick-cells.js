const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-scroll-tick-cells.js SCROLLCE.OUT oop_movement.wasm');
}

const routeCount = 256;
const maximumEventsPerRoute = 4;
const eventFields = 4;
const productionStride = 3 + maximumEventsPerRoute * eventFields;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== routeCount) {
  throw new Error(`Turbo Pascal Scroll cell capture should contain ${routeCount} routes; got ${lines.length}`);
}

const oracleRoutes = lines.map((line, index) => {
  const values = line.trim().split(/\s+/).map(Number);
  if (values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal Scroll cell route ${index + 1}: ${line}`);
  }
  const [routeId, eventCount, overflow] = values;
  if (routeId !== index + 1 || eventCount !== 1 || overflow !== 0) {
    throw new Error(`Invalid Turbo Pascal Scroll cell route header ${index + 1}: ${line}`);
  }
  if (values.length !== 8) {
    throw new Error(`Scroll cell route ${routeId} has ${values.length - 3} event values; expected one five-field direct capture`);
  }
  const [x, y, color, length, character] = values.slice(3);
  if (x !== 9 || y !== 9 || length !== 1 || character < 0 || character > 255) {
    throw new Error(`Scroll cell route ${routeId} has an invalid one-byte screen write: ${values.slice(3)}`);
  }
  return { routeId, eventCount, overflow, x, y, color, character };
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_scroll_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Scroll tick capture returned ${status}`);
  const pointer = instance.exports.scroll_tick_cell_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, routeCount * productionStride);

  let fieldsMatched = 0;
  for (let routeIndex = 0; routeIndex < routeCount; routeIndex++) {
    const oracle = oracleRoutes[routeIndex];
    const base = routeIndex * productionStride;
    const header = [production[base], production[base + 1], production[base + 2]];
    const expectedHeader = [oracle.routeId, oracle.eventCount, oracle.overflow];
    for (let field = 0; field < expectedHeader.length; field++) {
      if (header[field] !== expectedHeader[field]) {
        throw new Error(`Scroll cell route ${oracle.routeId} header field ${field + 1} differs: production ${header[field]}, Pascal ${expectedHeader[field]}`);
      }
      fieldsMatched++;
    }
    const offset = base + 3;
    const actual = Array.from(production.slice(offset, offset + eventFields));
    const expected = [oracle.x, oracle.y, oracle.color, oracle.character];
    for (let field = 0; field < expected.length; field++) {
      if (actual[field] !== expected[field]) {
        throw new Error(`Scroll cell route ${oracle.routeId} field ${field + 1} differs: production ${actual[field]}, Pascal ${expected[field]}; event [${expected}]`);
      }
      fieldsMatched++;
    }
  }

  console.log(`Turbo Pascal versus production Scroll tick cell writes: ${routeCount}/${routeCount} color routes, ${routeCount} ordered writes, ${fieldsMatched}/${fieldsMatched} route/header and cell values; every Pascal output is exactly one CP437 byte.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
