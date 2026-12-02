'use strict';

const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');

if (!process.argv[2] || !process.argv[3]) {
  throw new Error('Usage: compare-editor-brd-truncation.js <Pascal staging directory> <world_roundtrip.wasm>');
}
const stageRoot = path.resolve(process.argv[2]);
const wasmPath = path.resolve(process.argv[3]);
const sourceRecord = fs.readFileSync(path.join(stageRoot, 'BOARDENC.BRD'));
if (sourceRecord.length < 3) throw new Error('Pascal source-produced BOARDENC.BRD is too short.');
if (sourceRecord.readUInt16LE(0) !== sourceRecord.length - 2) {
  throw new Error('Pascal source-produced .BRD length word differs from its full record body.');
}

function readPascalSummary(base) {
  const text = fs.readFileSync(path.join(stageRoot, `${base}.OUT`), 'utf8').replace(/\r/g, '').trim();
  const match = /^board (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)$/.exec(text);
  if (!match) throw new Error(`${base}.OUT: malformed Pascal EditorTransferBoard state: ${text}`);
  const values = match.slice(1).map(Number);
  return {
    nameLength: values[0], maxShots: values[1], statCount: values[2],
    centerElement: values[3], centerColor: values[4], playerX: values[5],
    playerY: values[6], worldBoardLength: values[7], neighbors: values.slice(8, 12),
  };
}

function parseBoard(bytes) {
  if (bytes.length < 51 + 86 + 2) throw new Error(`serialized board body is too short (${bytes.length} bytes)`);
  const nameLength = Math.min(bytes[0], 50);
  const name = Buffer.from(bytes.subarray(1, 1 + nameLength));
  let position = 51;
  let cells = 0;
  let centerElement = -1;
  let centerColor = -1;
  while (cells < 60 * 25) {
    if (position + 3 > bytes.length) throw new Error(`truncated RLE at tile ${cells + 1}`);
    const count = bytes[position];
    const runLength = count === 0 ? 256 : count;
    const end = Math.min(60 * 25, cells + runLength);
    const target = 11 * 60 + 29;
    if (target >= cells && target < end) {
      centerElement = bytes[position + 1];
      centerColor = bytes[position + 2];
    }
    position += 3;
    cells = end;
  }
  const infoOffset = position;
  if (infoOffset + 88 > bytes.length) throw new Error('board info/stat count is truncated');
  const statCount = bytes.readInt16LE(infoOffset + 86);
  position = infoOffset + 88;
  if (position + 33 > bytes.length) throw new Error('player stat record is truncated');
  return {
    nameLength, name, maxShots: bytes[infoOffset],
    neighbors: Array.from(bytes.subarray(infoOffset + 2, infoOffset + 6)),
    statCount, centerElement, centerColor,
    playerX: bytes[position], playerY: bytes[position + 1],
  };
}

function failAtByte(prefix, expected, actual) {
  let offset = 0;
  while (offset < Math.min(expected.length, actual.length) && expected[offset] === actual[offset]) offset++;
  const from = Math.max(0, offset - 8);
  const to = Math.min(Math.max(expected.length, actual.length), offset + 9);
  throw new Error(`prefix ${prefix}: serialized BoardClose body differs at byte ${offset}; ` +
    `Pascal=${expected.subarray(from, to).toString('hex')}; ` +
    `production=${actual.subarray(from, to).toString('hex')}; ` +
    `lengths=${expected.length}/${actual.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const { memory, input_ptr, output_ptr, output_len, run_editor_brd_transfer } = instance.exports;
  if (typeof run_editor_brd_transfer !== 'function') {
    throw new Error('Production serializer harness lacks run_editor_brd_transfer.');
  }

  const directHash = crypto.createHash('sha256');
  const productionHash = crypto.createHash('sha256');
  const comparableFields = [
    'nameLength', 'maxShots', 'statCount', 'centerElement', 'centerColor',
    'playerX', 'playerY', 'worldBoardLength',
  ];
  let cases = 0;
  let fieldsMatched = 0;
  let serializedBytesMatched = 0;
  for (let prefixLength = 2; prefixLength < sourceRecord.length; prefixLength++) {
    const base = `P${String(prefixLength).padStart(4, '0')}`;
    const fixturePath = path.join(stageRoot, `${base}.BRD`);
    const prefix = fs.readFileSync(fixturePath);
    if (prefix.length !== prefixLength || !prefix.equals(sourceRecord.subarray(0, prefixLength))) {
      throw new Error(`${base}.BRD does not equal the exact source-produced record prefix.`);
    }
    const expected = readPascalSummary(base);
    const pascalRecord = fs.readFileSync(path.join(stageRoot, `${base}.DAT`));
    if (pascalRecord.length < 2 || pascalRecord.readUInt16LE(0) !== pascalRecord.length - 2) {
      throw new Error(`${base}.DAT has an invalid Pascal BoardClose length prefix.`);
    }

    new Uint8Array(memory.buffer, input_ptr(), prefix.length).set(prefix);
    const result = run_editor_brd_transfer(prefix.length);
    if (result !== 0) throw new Error(`${base}: production transfer returned ${result}.`);
    const output = Buffer.from(new Uint8Array(memory.buffer, output_ptr(), output_len()).slice());
    if (output.length < 4) throw new Error(`${base}: production output lacks transfer outcome and board bytes.`);
    if (output[0] !== 2) throw new Error(`${base}: expected Pascal BoardCreate/reset outcome 2, production returned ${output[0]}.`);
    const productionBoardLength = output.readInt16LE(1);
    if (productionBoardLength !== expected.worldBoardLength) {
      throw new Error(`${base}: board length differs; Pascal=${expected.worldBoardLength}, production=${productionBoardLength}.`);
    }

    const actual = parseBoard(output.subarray(3));
    actual.worldBoardLength = productionBoardLength;
    const fields = [];
    for (const field of comparableFields) {
      if (expected[field] !== actual[field]) {
        throw new Error(`${base}: ${field} differs; Pascal=${expected[field]}, production=${actual[field]}.`);
      }
      fields.push(field);
    }
    if (!pascalRecord.subarray(2).equals(output.subarray(3))) {
      failAtByte(prefixLength, pascalRecord.subarray(2), output.subarray(3));
    }

    const key = Buffer.from(`${prefixLength}\0`);
    directHash.update(key).update(fs.readFileSync(path.join(stageRoot, `${base}.OUT`))).update(pascalRecord);
    productionHash.update(key).update(output);
    cases++;
    fieldsMatched += fields.length;
    serializedBytesMatched += output.length - 3;
  }
  if (cases === 0) throw new Error('No source-produced .BRD truncation prefixes were tested.');

  const summary = {
    acceptance_cases: ['E2-02-AC003', 'E2-02-AC004'],
    evidence_class: 'D+DP',
    source_fixture: {
      file: 'BOARDENC.BRD',
      size_bytes: sourceRecord.length,
      declared_body_bytes: sourceRecord.length - 2,
      sha256: crypto.createHash('sha256').update(sourceRecord).digest('hex'),
    },
    direct_compiled_pascal_operation: 'EditorLoop -> EditorTransferBoard -> BoardCreate on short payload -> BoardClose capture',
    production_operation: 'zoo_editor_brd_transfer -> ZOO_EDITOR_BRD_TRANSFER_RESET_AFTER_SHORT_PAYLOAD -> zoo_editor_brd_serialize',
    prefix_lengths_inclusive: [2, sourceRecord.length - 1],
    cases_total: cases,
    cases_matched: cases,
    expected_transfer_outcome: 'reset_after_short_payload',
    comparable_state_fields_per_case: comparableFields.length,
    state_fields_matched: fieldsMatched,
    state_fields_total: cases * comparableFields.length,
    serialized_board_bytes_matched: serializedBytesMatched,
    serialized_board_bytes_total: serializedBytesMatched,
    unexplained_differences: 0,
    direct_pascal_capture_sha256: directHash.digest('hex'),
    production_capture_sha256: productionHash.digest('hex'),
    milestone_effect: 'supplemental evidence only; acceptance cases and E2-02 remain partial',
  };
  const outputPath = path.join(stageRoot, 'brd-truncation-summary.json');
  fs.writeFileSync(outputPath, `${JSON.stringify(summary, null, 2)}\n`);
  console.log(`E2-02 .BRD every-byte truncation comparison: ${cases}/${cases} direct Pascal/production cases; ${fieldsMatched}/${cases * comparableFields.length} state fields; ${serializedBytesMatched}/${serializedBytesMatched} serialized BoardClose bytes; 0 unexplained differences.`);
  console.log(`Evidence summary: ${outputPath}`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
