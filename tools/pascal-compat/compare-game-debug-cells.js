const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: node compare-game-debug-cells.js DEBUGCE.OUT world_reload.wasm');
}

const lines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal ZAP cell row; found ${lines.length}`);
const tokens = lines[0].trim().split(/\s+/);
if (tokens[0] !== 'events') throw new Error(`Malformed Pascal ZAP cell row: ${lines[0]}`);
const expected = tokens.slice(1).map(Number);
if (expected.some((value) => !Number.isInteger(value))) {
  throw new Error(`Non-integer Pascal ZAP cell event in: ${lines[0]}`);
}
if (expected[0] !== 8 || expected.length !== 1 + expected[0] * 4) {
  throw new Error(`Expected eight ordered Pascal ZAP cell events; got count=${expected[0]}, values=${expected.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_game_debug_cell_capture_checks();
  if (status !== 0) throw new Error(`Production ZAP cell capture returned ${status}`);
  const output = new Int16Array(instance.exports.memory.buffer,
    instance.exports.game_debug_cell_output_ptr(), 66);
  if (output[0] !== expected[0] || output[1] !== 0) {
    throw new Error(`Production ZAP event count/overflow differs: count=${output[0]}, overflow=${output[1]}`);
  }
  let fieldsCompared = 0;
  for (let field = 0; field < expected.length - 1; field++) {
    if (output[field + 2] !== expected[field + 1]) {
      const event = Math.floor(field / 4);
      const part = ['x', 'y', 'attribute', 'CP437'][field % 4];
      throw new Error(`ZAP event ${event} ${part} differs: production=${output[field + 2]}, Pascal=${expected[field + 1]}`);
    }
    fieldsCompared++;
  }
  console.log(`GameDebugPrompt ZAP redraw D/DP: 8/8 ordered cell events and ${fieldsCompared}/${fieldsCompared} coordinate/attribute/CP437 fields match.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
