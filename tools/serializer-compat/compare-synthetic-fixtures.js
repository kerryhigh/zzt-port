'use strict';

const fs = require('node:fs');
const path = require('node:path');

if (process.argv.length !== 27) {
	throw new Error('Usage: compare-synthetic-fixtures.js <world_roundtrip.wasm> <SYNTH.ZZT> <SYNTH.SAV> <SYNTH.BRD> <TILEBYTE.ZZT> <TILEBYTE.SAV> <TILEBYTE.BRD> <BINFO0..3.BRD> <BINFO3.ZZT> <BINFO3.SAV> <WHDR0..5.ZZT/SAV pairs>');
}

const args = process.argv.slice(2).map(value => path.resolve(value));
const [wasmPath, zztPath, savPath, brdPath, tileWorldPath, tileSavePath, tileBoardPath] = args;
const boardInfoBoardPaths = args.slice(7, 11);
const [boardInfoWorldPath, boardInfoSavePath] = args.slice(11, 13);
const worldHeaderPaths = args.slice(13, 25);

function compareBytes(expected, actual, label) {
  if (expected.equals(actual)) return;
  let at = 0;
  while (at < Math.min(expected.length, actual.length) && expected[at] === actual[at]) at++;
  const start = Math.max(0, at - 8);
  const end = Math.min(Math.max(expected.length, actual.length), at + 9);
  throw new Error(`${label} mismatch at byte ${at}; lengths Pascal=${expected.length}, production=${actual.length}; ` +
    `Pascal=${expected.subarray(start, end).toString('hex')}; production=${actual.subarray(start, end).toString('hex')}`);
}

function capture(e, input, call, label) {
  new Uint8Array(e.memory.buffer, e.input_ptr(), input.length).set(input);
  const result = call(input.length);
  if (result !== 0) throw new Error(`${label} returned ${result}`);
  return Buffer.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()).slice());
}

function parseBoardTiles(boardRecord, label) {
  let offset = 51;
  let cells = 0;
  const tiles = [];
  while (cells < 1500) {
    if (offset + 3 > boardRecord.length) throw new Error(`${label}: truncated RLE at cell ${cells}`);
    const count = boardRecord[offset];
    const element = boardRecord[offset + 1];
    const color = boardRecord[offset + 2];
    if (count === 0) throw new Error(`${label}: generated BoardClose output unexpectedly contains a zero run`);
    for (let i = 0; i < count && cells < 1500; i++, cells++) tiles.push({ element, color });
    offset += 3;
  }
  return { tiles, infoOffset: offset };
}

function boardRecordFromWorld(world, label) {
  if (world.length < 514) throw new Error(`${label}: world header/first record is truncated`);
  const length = world.readUInt16LE(512);
  if (514 + length > world.length) throw new Error(`${label}: first board record exceeds the world file`);
  return world.subarray(514, 514 + length);
}

function boardPayloadFromBrd(brd, label) {
  if (brd.length < 2 || brd.readUInt16LE(0) !== brd.length - 2) {
    throw new Error(`${label}: .BRD length word is invalid`);
  }
  return brd.subarray(2);
}

function boardInfoFromRecord(boardRecord, label) {
  const { infoOffset } = parseBoardTiles(boardRecord, label);
  if (infoOffset + 86 > boardRecord.length) throw new Error(`${label}: Board.Info record is truncated`);
  const info = boardRecord.subarray(infoOffset, infoOffset + 86);
  return {
    maxShots: info[0],
    isDark: info[1],
    neighbors: Array.from(info.subarray(2, 6)),
    reenterWhenZapped: info[6],
    messageLength: info[7],
    messageBytes: Array.from(info.subarray(8, 12)),
    startPlayerX: info[66],
    startPlayerY: info[67],
    timeLimitSec: info.readInt16LE(68),
    reserved: Array.from(info.subarray(70, 86)),
  };
}

function assertBoardInfoBoundary(boardRecord, tag, label) {
  const byteValues = [0, 1, 2, 255];
  const neighborValues = [0, 1, 99, 100];
  const expected = {
    maxShots: byteValues[tag],
    isDark: byteValues[tag],
    neighbors: neighborValues.map((_, i) => neighborValues[(tag + i) % 4]),
    reenterWhenZapped: byteValues[tag],
    messageLength: 4,
    messageBytes: [0, 0x80, 0x82, 0xff],
    startPlayerX: [0, 1, 60, 255][tag],
    startPlayerY: [1, 25, 0, 255][tag],
    timeLimitSec: [-32768, -1, 0, 1][tag],
    reserved: Array.from({ length: 16 }, (_, i) => byteValues[(i + tag) % 4]),
  };
  if (tag === 3) expected.neighbors[3] = 255;
  const actual = boardInfoFromRecord(boardRecord, label);
  if (JSON.stringify(actual) !== JSON.stringify(expected)) {
    throw new Error(`${label}: serialized Board.Info boundary values differ; expected ${JSON.stringify(expected)}, got ${JSON.stringify(actual)}`);
  }
}

const worldSignedValues = [-32768, -1, 0, 1, 32767];
const worldByteValues = [0, 1, 2, 255];
const worldStringLengths = [0, 1, 19, 20, 127, 255];
const worldTextBytes = [0, 0x80, 0x82, 0xff];
const worldSignedFields = [
  ['Ammo', 0], ['Gems', 2], ['Health', 11], ['Torches', 15], ['TorchTicks', 17],
  ['EnergizerTicks', 19], ['unk1', 21], ['Score', 23], ['BoardTimeSec', 256], ['BoardTimeHsec', 258],
];

function expectedWorldShortString(tag, fieldId) {
  const bytes = Buffer.alloc(21);
  bytes[0] = worldStringLengths[(tag + fieldId) % worldStringLengths.length];
  for (let index = 1; index <= 20; index++) {
    bytes[index] = worldTextBytes[(tag + fieldId + index) % worldTextBytes.length];
  }
  return bytes;
}

function assertWorldInfoBoundary(fileBytes, tag, isSaveByte, label) {
  if (fileBytes.length < 512) throw new Error(`${label}: world header is truncated`);
  if (fileBytes.readInt16LE(0) !== -1) throw new Error(`${label}: expected source version word -1`);
  if (fileBytes.readInt16LE(2) !== 1) throw new Error(`${label}: expected one neighboring board`);
  const infoOffset = 4;
  const infoSize = 275;
  if (infoOffset + infoSize > 512) throw new Error(`${label}: TWorldInfo exceeds fixed world header`);

  for (let fieldIndex = 0; fieldIndex < worldSignedFields.length; fieldIndex++) {
    const [name, offset] = worldSignedFields[fieldIndex];
    const expected = worldSignedValues[(tag + fieldIndex) % worldSignedValues.length];
    const actual = fileBytes.readInt16LE(infoOffset + offset);
    if (actual !== expected) throw new Error(`${label}: ${name} expected ${expected}, got ${actual}`);
  }

  const currentBoard = tag % 2;
  if (fileBytes.readInt16LE(infoOffset + 13) !== currentBoard) {
    throw new Error(`${label}: CurrentBoard expected valid board ${currentBoard}`);
  }
  for (let key = 1; key <= 7; key++) {
    const expected = worldByteValues[(tag + key) % worldByteValues.length];
    const actual = fileBytes[infoOffset + 4 + key - 1];
    if (actual !== expected) throw new Error(`${label}: Keys[${key}] expected raw byte ${expected}, got ${actual}`);
  }
  if (fileBytes[infoOffset + 260] !== isSaveByte) {
    throw new Error(`${label}: IsSave expected raw byte ${isSaveByte}, got ${fileBytes[infoOffset + 260]}`);
  }

  const name = expectedWorldShortString(tag, 0);
  if (!fileBytes.subarray(infoOffset + 25, infoOffset + 46).equals(name)) {
    throw new Error(`${label}: Name bytes differ from the raw short-string boundary pattern`);
  }
  for (let flag = 1; flag <= 10; flag++) {
    const expected = expectedWorldShortString(tag, flag);
    const offset = infoOffset + 46 + ((flag - 1) * 21);
    if (!fileBytes.subarray(offset, offset + 21).equals(expected)) {
      throw new Error(`${label}: Flags[${flag}] bytes differ from the raw short-string boundary pattern`);
    }
  }
  for (let index = 0; index < 14; index++) {
    const expected = worldByteValues[(tag + index) % worldByteValues.length];
    const actual = fileBytes[infoOffset + 261 + index];
    if (actual !== expected) throw new Error(`${label}: unkPad[${index}] expected ${expected}, got ${actual}`);
  }
}

function assertWorldSavePair(worldFile, saveFile, tag, label) {
  if (worldFile.length !== saveFile.length) throw new Error(`${label}: .ZZT/.SAV lengths differ`);
  const differences = [];
  for (let index = 0; index < worldFile.length; index++) {
    if (worldFile[index] !== saveFile[index]) differences.push(index);
  }
  const expectedWorldIsSave = worldByteValues[tag % worldByteValues.length];
  const expectedDifferences = expectedWorldIsSave === 1 ? [] : [264];
  if (JSON.stringify(differences) !== JSON.stringify(expectedDifferences)
      || worldFile[264] !== expectedWorldIsSave || saveFile[264] !== 1) {
    throw new Error(`${label}: .ZZT/.SAV IsSave byte behavior differs; changed positions=${differences.slice(0, 8)}`);
  }
}

function checkTileByteCoverage(tiles, expectedElementMax, label) {
  const elements = new Set(tiles.map(tile => tile.element));
  const colors = new Set(tiles.map(tile => tile.color));
  for (let value = 0; value <= expectedElementMax; value++) {
    if (!elements.has(value)) throw new Error(`${label}: defined element byte ${value} was not present`);
  }
  for (let value = 0; value <= 255; value++) {
    if (!colors.has(value)) throw new Error(`${label}: color byte ${value} was not present`);
  }
  return { elements: elements.size, colors: colors.size };
}

(async () => {
  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instantiated = await WebAssembly.instantiate(wasm, {});
  const e = instantiated.instance || instantiated;
  const world = fs.readFileSync(zztPath);
  const save = fs.readFileSync(savPath);
  const brd = fs.readFileSync(brdPath);
  const tileWorld = fs.readFileSync(tileWorldPath);
  const tileSave = fs.readFileSync(tileSavePath);
  const tileBrd = fs.readFileSync(tileBoardPath);
  const boardInfoBoards = boardInfoBoardPaths.map(file => fs.readFileSync(file));
  const boardInfoWorld = fs.readFileSync(boardInfoWorldPath);
  const boardInfoSave = fs.readFileSync(boardInfoSavePath);
  if (worldHeaderPaths.length !== 12) throw new Error(`expected 12 world-header fixture paths, got ${worldHeaderPaths.length}`);
  const worldHeaders = worldHeaderPaths.map(file => fs.readFileSync(file));

  compareBytes(world, capture(e.exports, world, e.exports.run_roundtrip, 'production .ZZT load/open/close/write'),
    'Pascal .ZZT versus shared production load/open/close/write');
  compareBytes(save, capture(e.exports, save, e.exports.run_roundtrip, 'production .SAV load/open/close/write'),
    'Pascal .SAV versus shared production load/open/close/write');
  compareBytes(save, capture(e.exports, world, e.exports.run_game_save_roundtrip, 'production game .SAV save'),
    'Pascal WorldSave .SAV versus shared production game save');

  const payload = boardPayloadFromBrd(brd, 'SYNTH.BRD');
  const exported = capture(e.exports, brd, e.exports.run_editor_brd_record_roundtrip, 'production .BRD import/export');
  compareBytes(payload, exported, 'Pascal BoardClose .BRD payload versus shared production import/export');

  compareBytes(tileWorld, capture(e.exports, tileWorld, e.exports.run_roundtrip, 'production tile-boundary .ZZT load/open/close/write'),
    'Pascal tile-boundary .ZZT versus shared production load/open/close/write');
  compareBytes(tileSave, capture(e.exports, tileSave, e.exports.run_roundtrip, 'production tile-boundary .SAV load/open/close/write'),
    'Pascal tile-boundary .SAV versus shared production load/open/close/write');
  compareBytes(tileSave, capture(e.exports, tileWorld, e.exports.run_game_save_roundtrip, 'production tile-boundary game .SAV save'),
    'Pascal tile-boundary WorldSave .SAV versus shared production game save');

  const tileBrdPayload = boardPayloadFromBrd(tileBrd, 'TILEBYTE.BRD');
  const tileBrdExport = capture(e.exports, tileBrd, e.exports.run_editor_brd_record_roundtrip, 'production tile-boundary .BRD import/export');
  compareBytes(tileBrdPayload, tileBrdExport, 'Pascal all-byte .BRD tile record versus production import/export');

  const tileBrdParsed = parseBoardTiles(tileBrdPayload, 'TILEBYTE.BRD');
  const tileBrdCoverage = checkTileByteCoverage(tileBrdParsed.tiles, 255, 'TILEBYTE.BRD');
  const tileWorldParsed = parseBoardTiles(boardRecordFromWorld(tileWorld, 'TILEBYTE.ZZT'), 'TILEBYTE.ZZT');
  const tileWorldCoverage = checkTileByteCoverage(tileWorldParsed.tiles, 53, 'TILEBYTE.ZZT');
  const tileSaveParsed = parseBoardTiles(boardRecordFromWorld(tileSave, 'TILEBYTE.SAV'), 'TILEBYTE.SAV');
  const tileSaveCoverage = checkTileByteCoverage(tileSaveParsed.tiles, 53, 'TILEBYTE.SAV');

  for (let tag = 0; tag < boardInfoBoards.length; tag++) {
    const label = `BINFO${tag}.BRD`;
    const raw = boardPayloadFromBrd(boardInfoBoards[tag], label);
    const actual = capture(e.exports, boardInfoBoards[tag], e.exports.run_editor_brd_record_roundtrip, `production ${label} import/export`);
    compareBytes(raw, actual, `Pascal ${label} versus shared production import/export`);
    assertBoardInfoBoundary(raw, tag, label);
  }
  const boardInfoWorldRecord = boardRecordFromWorld(boardInfoWorld, 'BINFO3.ZZT');
  const boardInfoSaveRecord = boardRecordFromWorld(boardInfoSave, 'BINFO3.SAV');
  assertBoardInfoBoundary(boardInfoWorldRecord, 3, 'BINFO3.ZZT');
  assertBoardInfoBoundary(boardInfoSaveRecord, 3, 'BINFO3.SAV');
  compareBytes(boardInfoWorld, capture(e.exports, boardInfoWorld, e.exports.run_roundtrip, 'production BINFO3 .ZZT load/open/close/write'),
    'Pascal BINFO3 .ZZT versus shared production load/open/close/write');
  compareBytes(boardInfoSave, capture(e.exports, boardInfoSave, e.exports.run_roundtrip, 'production BINFO3 .SAV load/open/close/write'),
    'Pascal BINFO3 .SAV versus shared production load/open/close/write');
  compareBytes(boardInfoSave, capture(e.exports, boardInfoWorld, e.exports.run_game_save_roundtrip, 'production BINFO3 game .SAV save'),
    'Pascal BINFO3 WorldSave .SAV versus shared production game save');
  const boardInfoWorldSaveDifferences = [];
  if (boardInfoWorld.length !== boardInfoSave.length) throw new Error('BINFO3 .ZZT/.SAV lengths differ');
  for (let i = 0; i < boardInfoWorld.length; i++) if (boardInfoWorld[i] !== boardInfoSave[i]) boardInfoWorldSaveDifferences.push(i);
  if (boardInfoWorldSaveDifferences.length !== 1 || boardInfoWorldSaveDifferences[0] !== 264 || boardInfoWorld[264] !== 0 || boardInfoSave[264] !== 1) {
    throw new Error(`BINFO3 .ZZT/.SAV should differ only at IsSave byte 264; differences=${boardInfoWorldSaveDifferences.slice(0, 8)}`);
  }

  if (tileWorld.length !== tileSave.length) throw new Error('Tile-boundary .ZZT/.SAV lengths differ');
  const tileSaveDifferences = [];
  for (let i = 0; i < tileWorld.length; i++) if (tileWorld[i] !== tileSave[i]) tileSaveDifferences.push(i);
  if (tileSaveDifferences.length !== 1 || tileSaveDifferences[0] !== 264 || tileWorld[264] !== 0 || tileSave[264] !== 1) {
    throw new Error(`Tile-boundary .ZZT/.SAV should differ only at IsSave byte 264; differences=${tileSaveDifferences.slice(0, 8)}`);
  }

  for (let tag = 0; tag < 6; tag++) {
    const world = worldHeaders[tag * 2];
    const save = worldHeaders[tag * 2 + 1];
    const worldLabel = `WHDR${tag}.ZZT`;
    const saveLabel = `WHDR${tag}.SAV`;
    const worldIsSave = worldByteValues[tag % worldByteValues.length];
    assertWorldInfoBoundary(world, tag, worldIsSave, worldLabel);
    assertWorldInfoBoundary(save, tag, 1, saveLabel);
    compareBytes(world, capture(e.exports, world, e.exports.run_roundtrip, `production ${worldLabel} load/open/close/write`),
      `Pascal ${worldLabel} versus shared production load/open/close/write`);
    compareBytes(save, capture(e.exports, save, e.exports.run_roundtrip, `production ${saveLabel} load/open/close/write`),
      `Pascal ${saveLabel} versus shared production load/open/close/write`);
    compareBytes(save, capture(e.exports, world, e.exports.run_game_save_roundtrip, `production ${worldLabel} game save`),
      `Pascal ${saveLabel} versus shared production game save from ${worldLabel}`);
    assertWorldSavePair(world, save, tag, `WHDR${tag}`);
  }

  console.log(`Synthetic Pascal/production routes passed: baseline 4, tile-boundary 4, Board.Info-boundary 7, world-header-boundary 18 (33 total). Tile coverage: raw .BRD elements/colors ${tileBrdCoverage.elements}/${tileBrdCoverage.colors}; world and save elements/colors ${tileWorldCoverage.elements}/${tileWorldCoverage.colors} and ${tileSaveCoverage.elements}/${tileSaveCoverage.colors}. Board.Info matrix: 4/4 .BRD records matched raw Boolean/byte boundaries, neighbor IDs 0/1/99/100/255, coordinates, signed time values, NUL/CP437 payload, and reserved bytes. TWorldInfo matrix: six .ZZT/.SAV pairs matched all ten signed numeric fields, valid CurrentBoard values 0/1, seven raw key bytes, all 11 short strings (length bytes 0/1/19/20/127/255 plus stale tails), raw IsSave values 0/1/2/255, and all 14 reserved bytes. Each .ZZT roundtrip and .SAV roundtrip matched; game-save output matched the companion .SAV. World/save pair changes were limited to IsSave byte 264.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
