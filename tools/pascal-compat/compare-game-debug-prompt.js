const fs = require('node:fs');

const [pascalOutput, wasmPath] = process.argv.slice(2);
if (!pascalOutput || !wasmPath) {
  throw new Error('Usage: node compare-game-debug-prompt.js DEBUGPR.OUT world_reload.wasm');
}

const labels = [
  'health', 'ammo', 'keys', 'torches', 'time', 'gems', 'dark-on', 'dark-off',
  'zap', 'debug-off', 'debug-on', 'lowercase-health', 'plus-health',
  'clear-middle-flag', 'duplicate-middle-flag', 'unknown'
];
const fieldsPerCase = 250;
const rows = fs.readFileSync(pascalOutput, 'ascii').trim().split(/\r?\n/);
if (rows.length !== labels.length) {
  throw new Error(`DEBUGPR.OUT should contain ${labels.length} cases; got ${rows.length}`);
}
const expected = rows.map((row, index) => {
  const tokens = row.trim().split(/\s+/);
  if (tokens[0] !== labels[index]) {
    throw new Error(`DEBUGPR.OUT case ${index + 1} should be ${labels[index]}; got ${tokens[0]}`);
  }
  const fields = tokens.slice(1).map(Number);
  if (fields.length !== fieldsPerCase || fields.some((field) => !Number.isInteger(field))) {
    throw new Error(`DEBUGPR.OUT ${labels[index]} has ${fields.length} numeric fields; expected ${fieldsPerCase}`);
  }
  return fields;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const exports = instance.exports;
  if (exports.run_game_debug_command_checks() !== 0) {
    throw new Error('Production game debug-command capture failed');
  }
  const count = exports.game_debug_command_case_count();
  const width = exports.game_debug_command_fields_per_case();
  if (count !== labels.length || width !== fieldsPerCase) {
    throw new Error(`Production capture dimensions ${count}x${width} differ from ${labels.length}x${fieldsPerCase}`);
  }
  const actual = new Int16Array(exports.memory.buffer,
    exports.game_debug_command_output_ptr(), count * width);
  let comparisons = 0;
  for (let row = 0; row < count; row++) {
    for (let field = 0; field < width; field++) {
      const got = actual[(row * width) + field];
      if (got !== expected[row][field]) {
        throw new Error(`GameDebugPrompt ${labels[row]} field ${field + 1} differs: production ${got}, Turbo Pascal ${expected[row][field]}`);
      }
      comparisons++;
    }
  }
  console.log(`Turbo Pascal GameDebugPrompt versus production zoo_game_debug_command: ${count}/${count} cases and ${comparisons}/${comparisons} state fields match.`);
})().catch((error) => { console.error(error); process.exitCode = 1; });
