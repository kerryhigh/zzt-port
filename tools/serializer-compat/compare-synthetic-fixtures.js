'use strict';

const fs = require('node:fs');
const path = require('node:path');

if (process.argv.length !== 15) {
  throw new Error('Usage: compare-synthetic-fixtures.js <world_roundtrip.wasm> <SYNTH.ZZT> <SYNTH.SAV> <SYNTH.BRD> <TILEBYTE.ZZT> <TILEBYTE.SAV> <TILEBYTE.BRD> <BINFO0..3.BRD> <BINFO3.ZZT> <BINFO3.SAV>');
}

const args = process.argv.slice(2).map(value => path.resolve(value));
const [wasmPath, zztPath, savPath, brdPath, tileWorldPath, tileSavePath, tileBoardPath] = args;
const boardInfoBoardPaths = args.slice(7, 11);
const [boardInfoWorldPath, boardInfoSavePath] = args.slice(11, 13);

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

  console.log(`Synthetic Pascal/production routes passed: baseline 4, tile-boundary 4, Board.Info-boundary 7 (15 total). Tile coverage: raw .BRD elements/colors ${tileBrdCoverage.elements}/${tileBrdCoverage.colors}; world and save elements/colors ${tileWorldCoverage.elements}/${tileWorldCoverage.colors} and ${tileSaveCoverage.elements}/${tileSaveCoverage.colors}. Board.Info byte matrix: 4/4 .BRD records; MaxShots, both raw Boolean bytes, neighbor IDs 0/1/99/100/255 (MAX_BOARD=100), start coordinates, signed time limits, embedded NUL/CP437 message prefix, and all 16 reserved bytes matched source values. BINFO3 .ZZT/.SAV differ only at IsSave byte 264.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
