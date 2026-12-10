const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-place-tile-cells.js OOPCLL.OUT oop_place_tile_cell.wasm');
}

const routeCount = 261;
const maximumEventsPerRoute = 4;
const eventFields = 4;
const productionStride = 3 + maximumEventsPerRoute * eventFields;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== routeCount) {
  throw new Error(`Turbo Pascal OopPlaceTile cell probe should contain ${routeCount} routes; got ${lines.length}`);
}

const routes = lines.map((line, index) => {
  const values = line.trim().split(/\s+/).map(Number);
  if (values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal OopPlaceTile cell route ${index + 1}: ${line}`);
  }
  const [routeId, eventCount, overflow] = values;
  const expectedEvents = index < 258 ? 2 : (index < 260 ? 1 : 0);
  if (routeId !== index + 1 || eventCount !== expectedEvents || overflow !== 0) {
    throw new Error(`Unexpected Turbo Pascal OopPlaceTile route ${index + 1} header: ${line}`);
  }
  if (values.length !== 3 + eventCount * 5) {
    throw new Error(`OopPlaceTile route ${routeId} has malformed cell event fields: ${line}`);
  }
  const events = [];
  for (let eventIndex = 0; eventIndex < eventCount; eventIndex++) {
    const base = 3 + eventIndex * 5;
    const event = values.slice(base, base + 5);
    const [x, y, color, length, character] = event;
    if (x !== 9 || y !== 9 || color < 0 || color > 255 || length !== 1 || character < 0 || character > 255) {
      throw new Error(`Invalid one-byte Pascal cell event on route ${routeId}: ${event}`);
    }
    events.push({ x, y, color, character });
  }
  return { routeId, eventCount, overflow, events };
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_place_tile_cell_capture_checks();
  if (status !== 0) throw new Error(`Production OopPlaceTile cell capture returned ${status}`);
  const pointer = instance.exports.oop_place_tile_cell_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, routeCount * productionStride);

  let fieldsMatched = 0;
  let orderedWrites = 0;
  for (let routeIndex = 0; routeIndex < routeCount; routeIndex++) {
    const oracle = routes[routeIndex];
    const base = routeIndex * productionStride;
    const expectedHeader = [oracle.routeId, oracle.eventCount, oracle.overflow];
    for (let field = 0; field < expectedHeader.length; field++) {
      if (production[base + field] !== expectedHeader[field]) {
        throw new Error(`OopPlaceTile route ${oracle.routeId} header field ${field + 1} differs: production ${production[base + field]}, Pascal ${expectedHeader[field]}`);
      }
      fieldsMatched++;
    }
    for (let eventIndex = 0; eventIndex < oracle.eventCount; eventIndex++) {
      const event = oracle.events[eventIndex];
      const offset = base + 3 + eventIndex * eventFields;
      const expected = [event.x, event.y, event.color, event.character];
      for (let field = 0; field < expected.length; field++) {
        if (production[offset + field] !== expected[field]) {
          throw new Error(`OopPlaceTile route ${oracle.routeId} cell field ${field + 1} differs: production ${production[offset + field]}, Pascal ${expected[field]}`);
        }
        fieldsMatched++;
      }
      orderedWrites++;
    }
  }

  console.log(`Turbo Pascal versus production OopPlaceTile cell writes: ${routeCount}/${routeCount} routes, ${orderedWrites} ordered writes, ${fieldsMatched}/${fieldsMatched} route/header and cell values; damage redraws both old and new tile, same-element replacement redraws once, and player protection emits no cell write.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
