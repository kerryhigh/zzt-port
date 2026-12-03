const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-set-copy.js EDCOPY.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 2) throw new Error(`Expected two Pascal editor set/copy rows, found ${lines.length}`);
const semantic = lines[0].trim().split(/\s+/);
const coordinates = lines[1].trim().split(/\s+/);
if (semantic.length !== 10 || semantic[0] !== 'S') {
  throw new Error(`Malformed Pascal editor set/copy semantic row: ${lines[0]}`);
}
if (coordinates.length !== 3 || coordinates[0] !== 'U') {
  throw new Error(`Malformed Pascal editor set/copy UI-coordinate row: ${lines[1]}`);
}
const pascal = semantic.slice(1).map(Number);
const uiCoordinates = coordinates.slice(1).map(Number);
if (uiCoordinates[0] !== 30 || uiCoordinates[1] !== 12) {
  throw new Error(`Pascal clipboard preview coordinates changed: ${uiCoordinates.join(',')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_set_copy_checks();
  if (result !== 0) throw new Error(`Production editor set/copy/paste self-check returned ${result}`);
  const pointer = exports.editor_set_copy_output_ptr();
  const production = Array.from(new Uint8Array(exports.memory.buffer, pointer, 9));
  const names = [
    'placed element', 'placed color', 'modified flag', 'clipboard element',
    'clipboard color', 'clipboard has-stat flag', 'pasted element',
    'pasted color', 'stat count'
  ];
  for (let i = 0; i < names.length; i++) {
    if (production[i] !== pascal[i]) {
      throw new Error(`EditorSetAndCopyTile ${names[i]} differs: Pascal ${pascal[i]}, production ${production[i]}`);
    }
  }
  console.log('Turbo Pascal versus shared LibZoo EditorSetAndCopyTile semantics: '
    + `${names.length}/${names.length} state fields match; direct Pascal preview coordinates `
    + `${uiCoordinates[0]},${uiCoordinates[1]} retained as UI-only evidence.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
