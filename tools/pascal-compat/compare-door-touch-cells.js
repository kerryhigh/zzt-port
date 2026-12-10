const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-door-touch-cells.js DOORCE.OUT oop_movement.wasm');
}

const routeCount = 17;
const maximumEventsPerRoute = 4;
const productionEventFields = 4;
const productionStride = 3 + maximumEventsPerRoute * productionEventFields;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== routeCount) {
  throw new Error(`Turbo Pascal door-touch cell capture should contain ${routeCount} routes; got ${lines.length}`);
}

const oracleRoutes = lines.map((line, index) => {
  const values = line.trim().split(/\s+/).map(Number);
  if (values.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal door-touch cell route ${index + 1}: ${line}`);
  }
  const [routeId, eventCount, overflow] = values;
  if (routeId !== index + 1 || eventCount < 0 || eventCount > maximumEventsPerRoute || overflow !== 0) {
    throw new Error(`Invalid Turbo Pascal door-touch cell route header ${index + 1}: ${line}`);
  }
  if (values.length !== 3 + eventCount * 5) {
    throw new Error(`Door-touch cell route ${routeId} has ${values.length - 3} event values for ${eventCount} writes`);
  }
  const events = [];
  for (let eventIndex = 0; eventIndex < eventCount; eventIndex++) {
    const start = 3 + eventIndex * 5;
    const [x, y, color, length, character] = values.slice(start, start + 5);
    if (length !== 1 || character < 0 || character > 255) {
      throw new Error(`Door-touch cell route ${routeId} write ${eventIndex + 1} is not one CP437 byte: ${values.slice(start, start + 5)}`);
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
  const status = instance.exports.run_door_touch_sound_capture_checks();
  if (status !== 0) throw new Error(`Production door-touch capture returned ${status}`);
  const pointer = instance.exports.door_touch_cell_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, routeCount * productionStride);

  let writes = 0;
  let fieldsMatched = 0;
  for (let routeIndex = 0; routeIndex < routeCount; routeIndex++) {
    const oracle = oracleRoutes[routeIndex];
    const base = routeIndex * productionStride;
    const header = [production[base], production[base + 1], production[base + 2]];
    const expectedHeader = [oracle.routeId, oracle.eventCount, oracle.overflow];
    for (let field = 0; field < expectedHeader.length; field++) {
      if (header[field] !== expectedHeader[field]) {
        throw new Error(`Door-touch cell route ${oracle.routeId} header field ${field + 1} differs: production ${header[field]}, Pascal ${expectedHeader[field]}`);
      }
      fieldsMatched++;
    }
    for (let eventIndex = 0; eventIndex < oracle.eventCount; eventIndex++) {
      const event = oracle.events[eventIndex];
      const offset = base + 3 + eventIndex * productionEventFields;
      const actual = Array.from(production.slice(offset, offset + productionEventFields));
      const expected = [event.x, event.y, event.color, event.character];
      for (let field = 0; field < expected.length; field++) {
        if (actual[field] !== expected[field]) {
          throw new Error(`Door-touch cell route ${oracle.routeId} write ${eventIndex + 1} field ${field + 1} differs: production ${actual[field]}, Pascal ${expected[field]}; write [${expected}]`);
        }
        fieldsMatched++;
      }
      writes++;
    }
  }

  console.log(`Turbo Pascal versus production door-touch cell writes: ${routeCount}/${routeCount} routes, ${writes} ordered writes, ${fieldsMatched}/${fieldsMatched} compared values; every Pascal cell write is exactly one CP437 byte.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
