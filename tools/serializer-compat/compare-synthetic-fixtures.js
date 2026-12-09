'use strict';

const fs = require('node:fs');
const path = require('node:path');

if (process.argv.length !== 9) {
  throw new Error('Usage: compare-synthetic-fixtures.js <world_roundtrip.wasm> <SYNTH.ZZT> <SYNTH.SAV> <SYNTH.BRD> <TILEBYTE.ZZT> <TILEBYTE.SAV> <TILEBYTE.BRD>');
}

const [wasmPath, zztPath, savPath, brdPath, tileWorldPath, tileSavePath, tileBoardPath] =
  process.argv.slice(2).map(value => path.resolve(value));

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

  if (tileWorld.length !== tileSave.length) throw new Error('Tile-boundary .ZZT/.SAV lengths differ');
  const tileSaveDifferences = [];
  for (let i = 0; i < tileWorld.length; i++) if (tileWorld[i] !== tileSave[i]) tileSaveDifferences.push(i);
  if (tileSaveDifferences.length !== 1 || tileSaveDifferences[0] !== 264 || tileWorld[264] !== 0 || tileSave[264] !== 1) {
    throw new Error(`Tile-boundary .ZZT/.SAV should differ only at IsSave byte 264; differences=${tileSaveDifferences.slice(0, 8)}`);
  }

  console.log(`Synthetic Pascal/production routes passed: baseline .ZZT ${world.length} bytes, .SAV ${save.length} bytes on two routes, .BRD ${payload.length} bytes; tile-boundary .ZZT ${tileWorld.length} bytes, .SAV ${tileSave.length} bytes on two routes, .BRD ${tileBrdPayload.length} bytes. Tile coverage: raw .BRD elements/colors ${tileBrdCoverage.elements}/${tileBrdCoverage.colors}; world and save elements/colors ${tileWorldCoverage.elements}/${tileWorldCoverage.colors} and ${tileSaveCoverage.elements}/${tileSaveCoverage.colors}; paired world/save differ only at IsSave byte 264.`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
