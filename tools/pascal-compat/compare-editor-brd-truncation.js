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
  throw new Error(`${prefix}: byte comparison differs at offset ${offset}; ` +
    `Pascal=${expected.subarray(from, to).toString('hex')}; ` +
    `production=${actual.subarray(from, to).toString('hex')}; ` +
    `lengths=${expected.length}/${actual.length}`);
}

function splitTransferOutput(output, label) {
  if (output.length < 5) throw new Error(`${label}: production output lacks transfer state and raw-data length.`);
  const rawLength = output.readUInt16LE(output.length - 2);
  const rawStart = output.length - 2 - rawLength;
  if (rawStart < 3) throw new Error(`${label}: production raw BoardData length exceeds output bounds.`);
  return {
    body: output.subarray(3, rawStart),
    rawCapture: Buffer.concat([output.subarray(1, 3), output.subarray(rawStart, output.length - 2)]),
  };
}

function extractFirstWorldBoard(worldBytes, label) {
  if (worldBytes.length < 514) throw new Error(`${label}: saved world is shorter than its header and first length word.`);
  const boardCount = worldBytes.readInt16LE(2);
  if (boardCount !== 0) throw new Error(`${label}: expected the controlled single-board save, got BoardCount=${boardCount}.`);
  const boardLength = worldBytes.readInt16LE(512);
  if (boardLength < 0 || 514 + boardLength > worldBytes.length) {
    throw new Error(`${label}: invalid first board record length ${boardLength}.`);
  }
  return worldBytes.subarray(514, 514 + boardLength);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const { memory, input_ptr, output_ptr, output_len, run_editor_brd_transfer,
    run_editor_brd_transfer_save_reopen } = instance.exports;
  if (typeof run_editor_brd_transfer !== 'function') {
    throw new Error('Production serializer harness lacks run_editor_brd_transfer.');
  }
  if (typeof run_editor_brd_transfer_save_reopen !== 'function') {
    throw new Error('Production serializer harness lacks run_editor_brd_transfer_save_reopen.');
  }

  const directHash = crypto.createHash('sha256');
  const productionHash = crypto.createHash('sha256');
  const directRawHash = crypto.createHash('sha256');
  const productionRawHash = crypto.createHash('sha256');
  const directBoardCloseHash = crypto.createHash('sha256');
  const productionBoardCloseHash = crypto.createHash('sha256');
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
    const pascalRaw = fs.readFileSync(path.join(stageRoot, `${base}.RAW`));
    if (pascalRecord.length < 2 || pascalRecord.readUInt16LE(0) !== pascalRecord.length - 2) {
      throw new Error(`${base}.DAT has an invalid Pascal BoardClose length prefix.`);
    }
    if (pascalRaw.length < 2 || pascalRaw.readInt16LE(0) !== expected.worldBoardLength) {
      throw new Error(`${base}.RAW has a different direct Pascal BoardData length.`);
    }

    new Uint8Array(memory.buffer, input_ptr(), prefix.length).set(prefix);
    const result = run_editor_brd_transfer(prefix.length);
    if (result !== 0) throw new Error(`${base}: production transfer returned ${result}.`);
    const output = Buffer.from(new Uint8Array(memory.buffer, output_ptr(), output_len()).slice());
    if (output.length < 5) throw new Error(`${base}: production output lacks transfer outcome and board bytes.`);
    if (output[0] !== 2) throw new Error(`${base}: expected Pascal BoardCreate/reset outcome 2, production returned ${output[0]}.`);
    const productionBoardLength = output.readInt16LE(1);
    if (productionBoardLength !== expected.worldBoardLength) {
      throw new Error(`${base}: board length differs; Pascal=${expected.worldBoardLength}, production=${productionBoardLength}.`);
    }

    const productionCapture = splitTransferOutput(output, base);
    if (!pascalRaw.equals(productionCapture.rawCapture)) {
      failAtByte(`${base} raw World.BoardData`, pascalRaw, productionCapture.rawCapture);
    }
    const actual = parseBoard(productionCapture.body);
    actual.worldBoardLength = productionBoardLength;
    const fields = [];
    for (const field of comparableFields) {
      if (expected[field] !== actual[field]) {
        throw new Error(`${base}: ${field} differs; Pascal=${expected[field]}, production=${actual[field]}.`);
      }
      fields.push(field);
    }
    if (!pascalRecord.subarray(2).equals(productionCapture.body)) {
      failAtByte(prefixLength, pascalRecord.subarray(2), productionCapture.body);
    }

    const key = Buffer.from(`${prefixLength}\0`);
    directHash.update(key).update(fs.readFileSync(path.join(stageRoot, `${base}.OUT`))).update(pascalRecord);
    productionHash.update(key).update(output);
    directRawHash.update(key).update(pascalRaw);
    productionRawHash.update(key).update(productionCapture.rawCapture);
    directBoardCloseHash.update(key).update(pascalRecord.subarray(2));
    productionBoardCloseHash.update(key).update(productionCapture.body);
    cases++;
    fieldsMatched += fields.length;
    serializedBytesMatched += productionCapture.body.length;
  }
  if (cases === 0) throw new Error('No source-produced .BRD truncation prefixes were tested.');

  const trailingInput = fs.readFileSync(path.join(stageRoot, 'EXTRATRL.BRD'));
  const trailingSuffix = Buffer.from([0xDE, 0xAD, 0x00, 0xFF]);
  const expectedTrailingInput = Buffer.concat([sourceRecord, trailingSuffix]);
  if (!trailingInput.equals(expectedTrailingInput)) {
    throw new Error('EXTRATRL.BRD does not contain the exact valid source record followed by DE AD 00 FF.');
  }
  const trailingExpected = readPascalSummary('EXTRATRL');
  const trailingPascalRecord = fs.readFileSync(path.join(stageRoot, 'EXTRATRL.DAT'));
  const trailingPascalRaw = fs.readFileSync(path.join(stageRoot, 'EXTRATRL.RAW'));
  if (trailingPascalRecord.length < 2 || trailingPascalRecord.readUInt16LE(0) !== trailingPascalRecord.length - 2) {
    throw new Error('EXTRATRL.DAT has an invalid Pascal BoardClose length prefix.');
  }
  if (trailingPascalRaw.length < 2 || trailingPascalRaw.readInt16LE(0) !== trailingExpected.worldBoardLength) {
    throw new Error('EXTRATRL.RAW has a different direct Pascal BoardData length.');
  }
  new Uint8Array(memory.buffer, input_ptr(), trailingInput.length).set(trailingInput);
  const trailingResult = run_editor_brd_transfer(trailingInput.length);
  if (trailingResult !== 0) throw new Error(`EXTRATRL: production transfer returned ${trailingResult}.`);
  const trailingOutput = Buffer.from(new Uint8Array(memory.buffer, output_ptr(), output_len()).slice());
  if (trailingOutput.length < 5) throw new Error('EXTRATRL: production output lacks transfer outcome and board bytes.');
  if (trailingOutput[0] !== 0) {
    throw new Error(`EXTRATRL: expected imported outcome 0, production returned ${trailingOutput[0]}.`);
  }
  const trailingProductionLength = trailingOutput.readInt16LE(1);
  if (trailingProductionLength !== trailingExpected.worldBoardLength) {
    throw new Error(`EXTRATRL: board length differs; Pascal=${trailingExpected.worldBoardLength}, production=${trailingProductionLength}.`);
  }
  const trailingProductionCapture = splitTransferOutput(trailingOutput, 'EXTRATRL');
  if (!trailingPascalRaw.equals(trailingProductionCapture.rawCapture)) {
    failAtByte('trailing-data raw World.BoardData', trailingPascalRaw, trailingProductionCapture.rawCapture);
  }
  if (!trailingPascalRaw.equals(trailingInput.subarray(0, sourceRecord.length))) {
    failAtByte('trailing-data Pascal BoardData versus declared source record',
      trailingInput.subarray(0, sourceRecord.length), trailingPascalRaw);
  }
  const trailingActual = parseBoard(trailingProductionCapture.body);
  trailingActual.worldBoardLength = trailingProductionLength;
  const trailingFields = [];
  for (const field of comparableFields) {
    if (trailingExpected[field] !== trailingActual[field]) {
      throw new Error(`EXTRATRL: ${field} differs; Pascal=${trailingExpected[field]}, production=${trailingActual[field]}.`);
    }
    trailingFields.push(field);
  }
  if (!trailingPascalRecord.subarray(2).equals(trailingProductionCapture.body)) {
    failAtByte('trailing-data', trailingPascalRecord.subarray(2), trailingProductionCapture.body);
  }
  const trailingDirectHash = crypto.createHash('sha256')
    .update(fs.readFileSync(path.join(stageRoot, 'EXTRATRL.OUT')))
    .update(trailingPascalRecord)
    .digest('hex');
  const trailingProductionHash = crypto.createHash('sha256').update(trailingOutput).digest('hex');

  const roundtripSummary = readPascalSummary('RNDTRP');
  const roundtripPascalRecord = fs.readFileSync(path.join(stageRoot, 'RNDTRP.DAT'));
  const roundtripPascalRaw = fs.readFileSync(path.join(stageRoot, 'RNDTRP.RAW'));
  const roundtripPascalWorld = fs.readFileSync(path.join(stageRoot, 'RNDTRP.ZZT'));
  if (roundtripPascalRecord.length < 2 || roundtripPascalRecord.readUInt16LE(0) !== roundtripPascalRecord.length - 2) {
    throw new Error('RNDTRP.DAT has an invalid Pascal BoardClose length prefix.');
  }
  if (roundtripPascalRaw.length < 2 || roundtripPascalRaw.readInt16LE(0) !== roundtripSummary.worldBoardLength) {
    throw new Error('RNDTRP.RAW has a different direct Pascal BoardData length.');
  }
  new Uint8Array(memory.buffer, input_ptr(), trailingInput.length).set(trailingInput);
  const roundtripResult = run_editor_brd_transfer_save_reopen(trailingInput.length);
  if (roundtripResult !== 0) throw new Error(`RNDTRP: production transfer/save/reopen returned ${roundtripResult}.`);
  const roundtripOutput = Buffer.from(new Uint8Array(memory.buffer, output_ptr(), output_len()).slice());
  if (roundtripOutput.length < 12) throw new Error('RNDTRP: production save/reopen output is truncated.');
  if (roundtripOutput[0] !== 0) throw new Error(`RNDTRP: expected imported outcome 0, got ${roundtripOutput[0]}.`);
  const savedWorldLength = roundtripOutput.readUInt32LE(roundtripOutput.length - 4);
  const savedWorldStart = roundtripOutput.length - 4 - savedWorldLength;
  if (savedWorldLength === 0 || savedWorldStart < 5) throw new Error('RNDTRP: invalid production saved-world length.');
  const rawLengthOffset = savedWorldStart - 2;
  const roundtripRawLength = roundtripOutput.readUInt16LE(rawLengthOffset);
  const roundtripRawStart = rawLengthOffset - roundtripRawLength;
  if (roundtripRawStart < 3) throw new Error('RNDTRP: production raw World.BoardData length exceeds output bounds.');
  const roundtripProductionBody = roundtripOutput.subarray(3, roundtripRawStart);
  const roundtripProductionRaw = Buffer.concat([
    roundtripOutput.subarray(1, 3),
    roundtripOutput.subarray(roundtripRawStart, rawLengthOffset),
  ]);
  const productionSavedWorld = roundtripOutput.subarray(savedWorldStart, roundtripOutput.length - 4);
  const pascalSavedWorldBody = extractFirstWorldBoard(roundtripPascalWorld, 'Pascal RNDTRP.ZZT');
  const productionSavedWorldBody = extractFirstWorldBoard(productionSavedWorld, 'production saved world');
  const roundtripActual = parseBoard(roundtripProductionBody);
  roundtripActual.worldBoardLength = roundtripOutput.readInt16LE(1);
  const roundtripFields = [];
  for (const field of comparableFields) {
    if (roundtripSummary[field] !== roundtripActual[field]) {
      throw new Error(`RNDTRP: ${field} differs after save/reopen; Pascal=${roundtripSummary[field]}, production=${roundtripActual[field]}.`);
    }
    roundtripFields.push(field);
  }
  if (!roundtripPascalRaw.equals(roundtripProductionRaw)) {
    failAtByte('save/reopen raw World.BoardData', roundtripPascalRaw, roundtripProductionRaw);
  }
  if (!roundtripPascalRecord.subarray(2).equals(roundtripProductionBody)) {
    failAtByte('save/reopen BoardClose body', roundtripPascalRecord.subarray(2), roundtripProductionBody);
  }
  if (!pascalSavedWorldBody.equals(productionSavedWorldBody)) {
    failAtByte('saved .ZZT first-board record', pascalSavedWorldBody, productionSavedWorldBody);
  }
  if (!pascalSavedWorldBody.equals(roundtripPascalRaw.subarray(2))
      || !productionSavedWorldBody.equals(roundtripProductionRaw.subarray(2))) {
    throw new Error('RNDTRP: saved world record and re-opened BoardData are not identical.');
  }
  const roundtripDirectHash = crypto.createHash('sha256')
    .update(fs.readFileSync(path.join(stageRoot, 'RNDTRP.OUT')))
    .update(roundtripPascalRecord)
    .update(roundtripPascalRaw)
    .update(roundtripPascalWorld)
    .digest('hex');
  const roundtripProductionHash = crypto.createHash('sha256').update(roundtripOutput).digest('hex');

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
    trailing_data: {
      appended_bytes_hex: trailingSuffix.toString('hex'),
      input_bytes: trailingInput.length,
      cases_matched: 1,
      cases_total: 1,
      expected_transfer_outcome: 'imported',
      comparable_state_fields_matched: trailingFields.length,
      comparable_state_fields_total: comparableFields.length,
      serialized_board_bytes_matched: trailingProductionCapture.body.length,
      serialized_board_bytes_total: trailingPascalRecord.length - 2,
      unexplained_differences: 0,
      direct_pascal_capture_sha256: trailingDirectHash,
      production_capture_sha256: trailingProductionHash,
      raw_board_data_bytes_matched: trailingPascalRaw.length,
      raw_board_data_bytes_total: trailingPascalRaw.length,
      direct_raw_capture_sha256: crypto.createHash('sha256').update(trailingPascalRaw).digest('hex'),
      production_raw_capture_sha256: crypto.createHash('sha256').update(trailingProductionCapture.rawCapture).digest('hex'),
    },
    direct_pascal_capture_sha256: directHash.digest('hex'),
    production_capture_sha256: productionHash.digest('hex'),
    direct_pascal_raw_board_data_sha256: directRawHash.digest('hex'),
    production_raw_board_data_sha256: productionRawHash.digest('hex'),
    direct_pascal_boardclose_body_sha256: directBoardCloseHash.digest('hex'),
    production_boardclose_body_sha256: productionBoardCloseHash.digest('hex'),
    save_reopen: {
      direct_compiled_pascal_operation: 'EditorLoop -> EditorTransferBoard -> WorldSave -> WorldLoad -> BoardClose capture',
      production_operation: 'zoo_editor_brd_transfer -> zoo_world_save -> zoo_world_load -> zoo_editor_brd_serialize',
      cases_matched: 1,
      cases_total: 1,
      comparable_state_fields_matched: roundtripFields.length,
      comparable_state_fields_total: comparableFields.length,
      raw_board_data_bytes_matched: roundtripPascalRaw.length,
      raw_board_data_bytes_total: roundtripPascalRaw.length,
      boardclose_body_bytes_matched: roundtripProductionBody.length,
      boardclose_body_bytes_total: roundtripPascalRecord.length - 2,
      saved_world_first_board_record_bytes_matched: productionSavedWorldBody.length,
      saved_world_first_board_record_bytes_total: pascalSavedWorldBody.length,
      saved_world_file_bytes: roundtripPascalWorld.length,
      production_saved_world_file_bytes: productionSavedWorld.length,
      unexplained_differences: 0,
      direct_pascal_capture_sha256: roundtripDirectHash,
      production_capture_sha256: roundtripProductionHash,
      direct_raw_board_data_sha256: crypto.createHash('sha256').update(roundtripPascalRaw).digest('hex'),
      production_raw_board_data_sha256: crypto.createHash('sha256').update(roundtripProductionRaw).digest('hex'),
      saved_world_board_record_sha256: crypto.createHash('sha256').update(pascalSavedWorldBody).digest('hex'),
    },
    milestone_effect: 'supplemental evidence only; acceptance cases and E2-02 remain partial',
  };
  const outputPath = path.join(stageRoot, 'brd-truncation-summary.json');
  fs.writeFileSync(outputPath, `${JSON.stringify(summary, null, 2)}\n`);
  console.log(`E2-02 .BRD every-byte truncation comparison: ${cases}/${cases} direct Pascal/production cases; ${fieldsMatched}/${cases * comparableFields.length} state fields; ${serializedBytesMatched}/${serializedBytesMatched} serialized BoardClose bytes; 0 unexplained differences.`);
  console.log(`E2-02 .BRD extra-trailing-data comparison: 1/1 direct Pascal/production case; ${trailingFields.length}/${comparableFields.length} state fields; ${trailingProductionCapture.body.length}/${trailingPascalRecord.length - 2} serialized BoardClose bytes; ${trailingPascalRaw.length}/${trailingPascalRaw.length} raw BoardData bytes; 0 unexplained differences.`);
  console.log(`E2-02 .ZZT save/reopen follow-up: 1/1 direct Pascal/production case; ${roundtripFields.length}/${comparableFields.length} state fields; ${roundtripPascalRaw.length}/${roundtripPascalRaw.length} raw BoardData bytes; ${productionSavedWorldBody.length}/${pascalSavedWorldBody.length} saved board-record bytes; 0 unexplained differences.`);
  console.log(`Evidence summary: ${outputPath}`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
