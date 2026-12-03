const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-set-copy.js EDCOPY.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 5) throw new Error(`Expected five Pascal editor set/copy rows, found ${lines.length}`);
const semantic = lines[0].trim().split(/\s+/);
const coordinates = lines[1].trim().split(/\s+/);
const statTile = lines[2].trim().split(/\s+/);
const statFields = lines[3].trim().split(/\s+/);
const statData = lines[4].trim().split(/\s+/);
if (semantic.length !== 10 || semantic[0] !== 'S') {
  throw new Error(`Malformed Pascal editor set/copy semantic row: ${lines[0]}`);
}
if (coordinates.length !== 3 || coordinates[0] !== 'U') {
  throw new Error(`Malformed Pascal editor set/copy UI-coordinate row: ${lines[1]}`);
}
if (statTile.length !== 6 || statTile[0] !== 'T') {
  throw new Error(`Malformed Pascal copied-stat tile row: ${lines[2]}`);
}
if (statFields.length !== 15 || statFields[0] !== 'P') {
  throw new Error(`Malformed Pascal copied-stat field row: ${lines[3]}`);
}
if (statData.length !== 6 || statData[0] !== 'D') {
  throw new Error(`Malformed Pascal copied-stat data row: ${lines[4]}`);
}
const pascal = semantic.slice(1).map(Number);
const uiCoordinates = coordinates.slice(1).map(Number);
const pascalStat = statTile.slice(1).concat(statFields.slice(1), statData.slice(1)).map(Number);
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
  const statResult = exports.run_editor_stat_copy_checks();
  if (statResult !== 0) throw new Error(`Production editor stat-copy self-check returned ${statResult}`);
  const statPointer = exports.editor_stat_copy_output_ptr();
  const productionStat = Array.from(new Int16Array(exports.memory.buffer, statPointer, 24));
  const statNames = [
    'stat count', 'source tile element', 'source tile color', 'pasted tile element',
    'pasted tile color', 'pasted stat x', 'pasted stat y', 'pasted step x',
    'pasted step y', 'pasted cycle', 'pasted P1', 'pasted P2', 'pasted P3',
    'pasted follower', 'pasted leader', 'pasted under element', 'pasted under color',
    'pasted data position', 'pasted data length', 'source code byte after clone mutation',
    'copied code byte 0', 'copied code byte 1', 'copied code byte 2', 'copied code byte 3'
  ];
  for (let i = 0; i < statNames.length; i++) {
    if (productionStat[i] !== pascalStat[i]) {
      throw new Error(`EditorPlaceTile copied-stat ${statNames[i]} differs: Pascal ${pascalStat[i]}, production ${productionStat[i]}`);
    }
  }
  console.log('Turbo Pascal versus shared LibZoo editor copy/paste: '
    + `${names.length}/${names.length} tile fields and ${statNames.length}/${statNames.length} copied-stat fields match; `
    + `mutating the copy leaves Pascal source byte ${pascalStat[19]} unchanged; clipboard preview coordinates `
    + `${uiCoordinates[0]},${uiCoordinates[1]} remain UI-only evidence.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
