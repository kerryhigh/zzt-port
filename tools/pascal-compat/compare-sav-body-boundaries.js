const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const pascalAPath = process.argv[2];
const pascalBPath = process.argv[3];
const wasmPath = process.argv[4];
const fixtureDir = process.argv[5];
const fullSavePath = process.argv[6];
const summaryPath = process.argv[7];
const cutsPath = process.argv[8];
const matrixScope = process.argv[9] || 'all_board_record_boundaries_and_selected_payload_interiors';
if (![pascalAPath, pascalBPath, wasmPath, fixtureDir, fullSavePath, summaryPath, cutsPath].every(Boolean)) {
  throw new Error('Usage: compare-sav-body-boundaries.js <CAPA.OUT> <CAPB.OUT> <world_roundtrip.wasm> <fixture-dir> <HDSAVE.SAV> <summary.json> <cuts.json>');
}

const cuts = JSON.parse(fs.readFileSync(cutsPath, 'utf8'));
if (!Array.isArray(cuts) || cuts.length === 0 || cuts.some((cut, index) => !Number.isInteger(cut) || cut < 512 || (index > 0 && cut <= cuts[index - 1]))) {
  throw new Error('The .SAV boundary cut list must contain increasing integer prefixes of at least 512 bytes.');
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
function sha256(buffer) {
  return crypto.createHash('sha256').update(buffer).digest('hex');
}
function parseRows(filePath, label) {
  const text = fs.readFileSync(filePath, 'ascii').trim();
  if (!text) throw new Error(`${label} capture is empty: ${filePath}`);
  const lines = text.split(/\r?\n/);
  if (lines.length !== cuts.length) throw new Error(`${label} has ${lines.length} rows; expected ${cuts.length}.`);
  return lines.map((line, rowIndex) => {
    const values = line.trim().split(/\s+/).map(Number);
    if (values.length !== expectedFields + 1 || values.some(value => !Number.isInteger(value))) {
      throw new Error(`${label} line ${rowIndex + 1} has ${values.length} integers; expected ${expectedFields + 1}.`);
    }
    if (values[0] !== rowIndex) throw new Error(`${label} line ${rowIndex + 1} has case id ${values[0]}, expected ${rowIndex}.`);
    return values.slice(1);
  });
}

(async () => {
  const captureABytes = fs.readFileSync(pascalAPath);
  const captureBBytes = fs.readFileSync(pascalBPath);
  const captureA = parseRows(pascalAPath, 'Pascal session A');
  const captureB = parseRows(pascalBPath, 'Pascal session B');
  const fullSave = fs.readFileSync(fullSavePath);
  const fixtureHashes = [];
  for (let row = 0; row < cuts.length; row++) {
    const name = `P${String(row).padStart(5, '0')}.SAV`;
    const prefix = fs.readFileSync(path.join(fixtureDir, name));
    if (prefix.length !== cuts[row] || !prefix.equals(fullSave.subarray(0, cuts[row]))) {
      throw new Error(`${name} is not the exact ${cuts[row]}-byte source-generated .SAV prefix.`);
    }
    fixtureHashes.push(sha256(prefix));
    const field = captureA[row].findIndex((value, index) => value !== captureB[row][index]);
    if (field >= 0) {
      throw new Error(`Fresh-session Pascal mismatch at prefix ${cuts[row]}, field ${field} (${describeField(field)}): A=${captureA[row][field]}, B=${captureB[row][field]}.`);
    }
  }
  if (!captureABytes.equals(captureBBytes)) throw new Error('Fresh-session Pascal capture files differ byte-for-byte.');

  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(wasm, {});
  const { memory, input_ptr, output_ptr, output_len, run_world_load_sav_header_prefix } = instance.exports;
  if (!memory || !input_ptr || !output_ptr || !output_len || !run_world_load_sav_header_prefix) {
    throw new Error('Serializer WASM is missing the shared WorldLoad prefix differential export.');
  }

  let comparedFields = 0;
  let comparedBytes = 0;
  const caseResults = [];
  for (let row = 0; row < cuts.length; row++) {
    const prefix = fs.readFileSync(path.join(fixtureDir, `P${String(row).padStart(5, '0')}.SAV`));
    new Uint8Array(memory.buffer, input_ptr(), prefix.length).set(prefix);
    const captureRc = run_world_load_sav_header_prefix(prefix.length);
    if (captureRc !== 0) throw new Error(`Production capture wrapper failed at prefix ${cuts[row]}: ${captureRc}.`);
    const byteLength = output_len();
    if (byteLength !== (expectedFields + 1) * 4) {
      throw new Error(`Production prefix ${cuts[row]} emitted ${byteLength / 4} integers; expected ${expectedFields + 1}.`);
    }
    const actual = Array.from(new Int32Array(memory.buffer, output_ptr(), byteLength / 4));
    if (actual[0] !== 0) throw new Error(`Production WorldLoad returned ${actual[0]} for ${cuts[row]}-byte prefix; source accepted it.`);
    if (captureA[row][0] !== 1) throw new Error(`Compiled Pascal WorldLoad rejected ${cuts[row]}-byte prefix.`);
    const expected = captureA[row];
    const fields = actual.slice(1);
    const field = fields.findIndex((value, index) => index !== 2 && value !== expected[index]);
    if (field >= 0) {
      const nearby = [];
      for (let near = Math.max(0, field - 2); near <= Math.min(expectedFields - 1, field + 2); near++) {
        nearby.push({ field: describeField(near), pascal: expected[near], production: fields[near] });
      }
      throw new Error(`First Pascal/production divergence: .SAV prefix ${cuts[row]} bytes; field ${field} (${describeField(field)}); Pascal=${expected[field]}, production=${fields[field]}; nearby=${JSON.stringify(nearby)}.`);
    }
    comparedFields += expectedFields - 1;
    comparedBytes += prefix.length;
    caseResults.push({ prefixBytes: cuts[row], sourceLoaded: true, productionResult: 0, comparableFieldsMatched: expectedFields - 1, fixtureSha256: fixtureHashes[row] });
  }

  const summary = {
    scenario: 'supplemental E2-02 .SAV body-prefix WorldLoad differential',
    matrixScope,
    acceptanceCases: ['E2-02-AC003', 'E2-02-AC004', 'E2-02-AC005'],
    evidenceClass: 'D+DP',
    sourceGeneratedSaveSha256: sha256(fullSave),
    sourceGeneratedSaveBytes: fullSave.length,
    prefixRange: {
      firstBytes: cuts[0],
      lastBytes: cuts[cuts.length - 1],
      consecutive: cuts.every((cut, index) => index === 0 || cut === cuts[index - 1] + 1),
    },
    cuts,
    casesMatched: caseResults.length,
    casesTotal: caseResults.length,
    comparedFields,
    comparableFieldsTotal: cuts.length * (expectedFields - 1),
    excludedField: 'World.BoardLen[0] private internal board-buffer length (source and production may retain different in-memory buffer lengths at an absent record boundary)',
    prefixBytesVerified: comparedBytes,
    pascalFreshSessionCaptureSha256: sha256(captureABytes),
    pascalFreshSessionCapturesIdentical: true,
    unexplainedDifferences: 0,
    caseResults,
  };
  fs.writeFileSync(summaryPath, `${JSON.stringify(summary, null, 2)}\n`, 'utf8');
  const cutDescription = matrixScope === 'consecutive_body_prefix_shard' || matrixScope === 'every_body_prefix_512_through_last_strict_prefix'
    ? `consecutive body-prefix cuts ${cuts[0]}..${cuts[cuts.length - 1]}`
    : 'board-record boundary/interior cuts';
  console.log(`.SAV direct Pascal differential: ${caseResults.length}/${caseResults.length} ${cutDescription} matched in two fresh DOSBox-X captures; ${comparedFields.toLocaleString('en-US')}/${(cuts.length * (expectedFields - 1)).toLocaleString('en-US')} comparable world/board/stat/tile fields matched; ${comparedBytes.toLocaleString('en-US')} prefix bytes verified; private internal board-buffer length excluded; zero unexplained differences.`);
})().catch(error => {
  console.error(error.stack || error);
  process.exitCode = 1;
});
