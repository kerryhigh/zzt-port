'use strict';

const fs = require('node:fs');
const path = require('node:path');

if (process.argv.length !== 6) {
  throw new Error('Usage: compare-synthetic-fixtures.js <world_roundtrip.wasm> <SYNTH.ZZT> <SYNTH.SAV> <SYNTH.BRD>');
}

const [wasmPath, zztPath, savPath, brdPath] = process.argv.slice(2).map(value => path.resolve(value));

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

(async () => {
  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instantiated = await WebAssembly.instantiate(wasm, {});
  const e = instantiated.instance || instantiated;
  const world = fs.readFileSync(zztPath);
  const save = fs.readFileSync(savPath);
  const brd = fs.readFileSync(brdPath);

  compareBytes(world, capture(e.exports, world, e.exports.run_roundtrip, 'production .ZZT load/open/close/write'),
    'Pascal .ZZT versus shared production load/open/close/write');
  compareBytes(save, capture(e.exports, save, e.exports.run_roundtrip, 'production .SAV load/open/close/write'),
    'Pascal .SAV versus shared production load/open/close/write');
  compareBytes(save, capture(e.exports, world, e.exports.run_game_save_roundtrip, 'production game .SAV save'),
    'Pascal WorldSave .SAV versus shared production game save');

  if (brd.length < 2 || brd.readUInt16LE(0) !== brd.length - 2) {
    throw new Error(`Pascal .BRD record length word is invalid: file=${brd.length}, word=${brd.length >= 2 ? brd.readUInt16LE(0) : 'missing'}`);
  }
  const payload = brd.subarray(2);
  const exported = capture(e.exports, brd, e.exports.run_editor_brd_record_roundtrip, 'production .BRD import/export');
  compareBytes(payload, exported, 'Pascal BoardClose .BRD payload versus shared production import/export');

  console.log(`Synthetic Pascal/production .ZZT bytes match (${world.length}); .SAV load/resave and game-save bytes match (${save.length}); .BRD payload bytes match (${payload.length}).`);
})().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
