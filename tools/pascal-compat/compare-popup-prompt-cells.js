const fs = require('node:fs');

const [pascalOutputPath, productionWasmPath] = process.argv.slice(2);
if (!pascalOutputPath || !productionWasmPath) {
  throw new Error('Usage: node compare-popup-prompt-cells.js POPCEL.OUT world_reload.wasm');
}

const lines = fs.readFileSync(pascalOutputPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal PopupPromptString row; found ${lines.length}`);
const tokens = lines[0].trim().split(/\s+/);
if (tokens[0] !== 'trace' || tokens[2] !== 'restore') {
  throw new Error(`Malformed Pascal PopupPromptString trace: ${lines[0].slice(0, 160)}`);
}
const total = Number(tokens[1]);
const restoreCount = Number(tokens[3]);
const values = tokens.slice(4).map(Number);
if (!Number.isInteger(total) || !Number.isInteger(restoreCount)
    || values.some((value) => !Number.isInteger(value))
    || values.length !== total * 4) {
  throw new Error(`Invalid Pascal PopupPromptString trace dimensions: events=${total}, values=${values.length}`);
}
if (restoreCount !== 306 || total < restoreCount) {
  throw new Error(`Expected 306 final BoardDrawTile restores; trace=${total}, restore=${restoreCount}`);
}
const expected = values.slice((total - restoreCount) * 4);

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(productionWasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const exports = instance.exports;
  const status = exports.run_popup_prompt_cell_capture_checks();
  if (status !== 0) throw new Error(`Production PopupPromptString cell restore capture returned ${status}`);
  const actual = new Int16Array(exports.memory.buffer, exports.popup_prompt_cell_output_ptr(), 2 + 306 * 4);
  if (actual[0] !== restoreCount || actual[1] !== 0) {
    throw new Error(`Production restore count/overflow differs: count=${actual[0]}, overflow=${actual[1]}`);
  }
  for (let field = 0; field < expected.length; field++) {
    if (actual[field + 2] !== expected[field]) {
      const event = Math.floor(field / 4);
      const part = ['x', 'y', 'attribute', 'CP437'][field % 4];
      throw new Error(`PopupPromptString restore event ${event} ${part} differs: production=${actual[field + 2]}, Pascal=${expected[field]}`);
    }
  }
  console.log(`PopupPromptString restore D/DP: ${restoreCount}/${restoreCount} ordered BoardDrawTile events and ${expected.length}/${expected.length} coordinate/attribute/CP437 fields match.`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
