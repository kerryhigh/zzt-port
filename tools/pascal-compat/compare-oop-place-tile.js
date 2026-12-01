const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-place-tile.js OOPPLC.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
if (rows.length !== 261 || rows.some((row) => row.length !== 8)) {
  throw new Error(`Expected 261 eight-field OopPlaceTile rows; found ${rows.length}`);
}

const expectedRows = [];
for (let color = 0; color <= 255; color++) {
  const placedColor = ((((color === 0 ? 0x0F : color) - 8) * 0x10) + 0x0F) & 0xFF;
  expectedRows.push([color + 1, 0, color, 9, 0, 9, placedColor, 0]);
}
expectedRows.push(
  [257, 0, 0x2A, 9, 7, 9, 0xFF, 0],
  [258, 0, 0x2A, 21, 0, 21, 0x2A, 0],
  [259, 9, 0, 9, 0, 9, 0x7F, 0],
  [260, 9, 0x2A, 9, 0, 9, 0x2F, 0],
  [261, 4, 0x2A, 9, 0, 4, 0x2A, 0]
);
for (let rowIndex = 0; rowIndex < expectedRows.length; rowIndex++) {
  for (let field = 0; field < 8; field++) {
    if (rows[rowIndex][field] !== expectedRows[rowIndex][field]) {
      throw new Error(`Turbo Pascal OopPlaceTile case ${rowIndex + 1}, field ${field + 1} differs from its source-defined result: ${rows[rowIndex].join(' ')}`);
    }
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const { exports } = instance;
  const result = exports.run_oop_place_tile_capture_checks();
  if (result !== 0) throw new Error(`Production OopPlaceTile capture returned ${result}`);
  const pointer = exports.oop_place_tile_capture_output_ptr();
  const production = new Int16Array(exports.memory.buffer, pointer, 261 * 8);

  for (let rowIndex = 0; rowIndex < expectedRows.length; rowIndex++) {
    for (let field = 0; field < 8; field++) {
      const actual = production[rowIndex * 8 + field];
      if (actual !== rows[rowIndex][field]) {
        throw new Error(`OopPlaceTile case ${rowIndex + 1}, field ${field + 1} differs: production ${actual}, Turbo Pascal ${rows[rowIndex][field]}`);
      }
    }
  }

  console.log('Turbo Pascal versus production OopPlaceTile: 261/261 cases and 2,088/2,088 fields match, including color wrapping, special colors, same-element placement, and player protection.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
