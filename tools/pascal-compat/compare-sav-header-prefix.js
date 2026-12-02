const fs = require('node:fs');
const path = require('node:path');

const pascalPath = process.argv[2];
const wasmPath = process.argv[3];
const fixtureDir = process.argv[4];
const fullHeaderPath = process.argv[5];
if (!pascalPath || !wasmPath || !fixtureDir || !fullHeaderPath) {
  throw new Error('Usage: compare-sav-header-prefix.js <CAPA.OUT> <world_roundtrip.wasm> <fixture-dir> <HDSAVE.SAV>');
}

const expectedFields = 3386;
const fixedNames = [
  'GameWorldLoad accepted', 'World.BoardCount', 'World.BoardLen[0]', 'ReturnBoardId',
  'World.Info.CurrentBoard', 'ammo', 'gems', 'health', 'torches', 'torch ticks',
  'energizer ticks', 'score', 'board time seconds', 'board time hundredths', 'save flag',
  'Board.StatCount', 'InputKeyPressed',
];
const statNames = [
  'x', 'y', 'step x', 'step y', 'cycle', 'p1', 'p2', 'p3',
  'follower', 'leader', 'under element', 'under color', 'data position', 'data length',
];
function describeField(index) {
  if (index < fixedNames.length) return fixedNames[index];
  if (index < 31) return `Board.Stats[0].${statNames[index - fixedNames.length]}`;
  if (index < 38) return `World.Info.Keys[${index - 30}]`;
  const tileIndex = Math.floor((index - 38) / 2);
  return `Board.Tiles[${Math.floor(tileIndex / 27)}][${tileIndex % 27}].${(index - 38) % 2 ? 'Color' : 'Element'}`;
}
function parseRows(filePath, channel) {
  const text = fs.readFileSync(filePath, 'ascii').trim();
  if (!text) throw new Error(`${channel} Pascal capture is empty: ${filePath}`);
  const rows = text.split(/\r?\n/).map((line, lineIndex) => {
    const values = line.trim().split(/\s+/).map(Number);
    if (values.length !== expectedFields + 1 || values.some(value => !Number.isInteger(value))) {
      throw new Error(`${channel} capture line ${lineIndex + 1} has ${values.length} integers; expected ${expectedFields + 1}.`);
    }
    const id = values[0];
    if (id !== lineIndex || id < 0 || id > 511) {
      throw new Error(`${channel} capture line ${lineIndex + 1} has unexpected case id ${id}.`);
    }
    return values.slice(1);
  });
  if (rows.length !== 512) throw new Error(`${channel} capture has ${rows.length} cases; expected 512.`);
  return rows;
}

(async () => {
  const captureA = parseRows(pascalPath, 'Pascal A');
  const captureBPath = path.join(path.dirname(pascalPath), 'CAPB.OUT');
  const captureB = parseRows(captureBPath, 'Pascal B');
  const header = fs.readFileSync(fullHeaderPath);
  if (header.length < 512) throw new Error(`Source-generated .SAV header is only ${header.length} bytes.`);
  for (let id = 0; id < 512; id++) {
    if (captureA[id].some((value, field) => value !== captureB[id][field])) {
      const field = captureA[id].findIndex((value, index) => value !== captureB[id][index]);
      throw new Error(`Fresh-session Pascal repeat mismatch at prefix ${id}, field ${field} (${describeField(field)}): A=${captureA[id][field]}, B=${captureB[id][field]}.`);
    }
    const prefixPath = path.join(fixtureDir, `P${String(id).padStart(4, '0')}.SAV`);
    const prefix = fs.readFileSync(prefixPath);
    if (prefix.length !== id || !prefix.equals(header.subarray(0, id))) {
      throw new Error(`Fixture ${path.basename(prefixPath)} is not the exact ${id}-byte source-generated header prefix.`);
    }
  }

  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(wasm, {});
  const { memory, input_ptr, output_ptr, output_len, run_world_load_sav_header_prefix } = instance.exports;
  if (!memory || !input_ptr || !output_ptr || !output_len || !run_world_load_sav_header_prefix) {
    throw new Error('Serializer WASM is missing the .SAV prefix differential exports.');
  }

  let comparedFields = 0;
  let comparedBytes = 0;
  for (let id = 0; id < 512; id++) {
    const prefix = fs.readFileSync(path.join(fixtureDir, `P${String(id).padStart(4, '0')}.SAV`));
    new Uint8Array(memory.buffer, input_ptr(), prefix.length).set(prefix);
    const captureRc = run_world_load_sav_header_prefix(prefix.length);
    if (captureRc !== 0) throw new Error(`Production capture wrapper failed at prefix ${id}: ${captureRc}.`);
    const byteLength = output_len();
    if (byteLength !== (expectedFields + 1) * 4) {
      throw new Error(`Production prefix ${id} emitted ${byteLength / 4} integers; expected ${expectedFields + 1}.`);
    }
    const actual = Array.from(new Int32Array(memory.buffer, output_ptr(), byteLength / 4));
    if (actual[0] !== -2) {
      throw new Error(`Production prefix ${id} returned ${actual[0]}; expected ZOO_ERROR_INVAL (-2) for a short 512-byte header.`);
    }
    const fields = actual.slice(1);
    const expected = captureA[id];
    if (expected[0] !== 0) throw new Error(`Pascal accepted the ${id}-byte short header.`);
    // BoardClose uses different private in-memory record lengths because
    // LibZoo keeps explicit Pascal string-tail metadata. DOS bytes and all
    // gameplay state are compared elsewhere; this private buffer size is not
    // an equivalent cross-implementation state field.
    if (fields[2] <= 0) throw new Error(`Production retained invalid internal board length ${fields[2]} after short-header refusal.`);
    const field = fields.findIndex((value, index) => index !== 2 && value !== expected[index]);
    if (field >= 0) {
      const from = Math.max(0, field - 2);
      const to = Math.min(expectedFields - 1, field + 2);
      const nearby = [];
      for (let near = from; near <= to; near++) {
        nearby.push({ field: describeField(near), pascal: expected[near], production: fields[near] });
      }
      throw new Error(`First Pascal/production divergence: .SAV prefix ${id} bytes; field ${field} (${describeField(field)}); Pascal=${expected[field]}, production=${fields[field]}; nearby=${JSON.stringify(nearby)}.`);
    }
    comparedFields += expectedFields - 1;
    comparedBytes += prefix.length;
  }

  console.log(`.SAV header-prefix direct compiled-Pascal differential: 512/512 prefixes (0..511 bytes) matched in two fresh DOSBox-X sessions; ${comparedFields.toLocaleString('en-US')}/${(512 * (expectedFields - 1)).toLocaleString('en-US')} comparable world/board/stat/tile fields matched; the private internal board-buffer length was excluded; production returned ZOO_ERROR_INVAL (-2) for all; ${comparedBytes.toLocaleString('en-US')} prefix bytes verified.`);
})().catch(error => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
