const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');

const stageRoot = path.resolve(process.argv[2]);
const wasmPath = path.resolve(process.argv[3]);
const expectedRecordPath = path.resolve(process.argv[4]);
const expectedSummaryPath = path.resolve(process.argv[5]);
if (!process.argv[2] || !process.argv[3] || !process.argv[4] || !process.argv[5]) {
  throw new Error('Usage: compare-editor-brd-export.js <stage-root> <world_roundtrip.wasm> <EXPRT.BRD> <EXPRT.OUT>');
}

const recordPath = path.join(stageRoot, 'EXPRT.BRD');
const boardClosePath = path.join(stageRoot, 'EXPRT.DAT');
const record = fs.readFileSync(recordPath);
const boardClose = fs.readFileSync(boardClosePath);
const expectedRecord = fs.readFileSync(expectedRecordPath);
const summary = fs.readFileSync(path.join(stageRoot, 'EXPRT.OUT'));
const expectedSummary = fs.readFileSync(expectedSummaryPath);
if (!record.equals(boardClose)) {
  throw new Error('EditorTransferBoard Export output differs from the following direct Pascal BoardClose capture.');
}
if (!record.equals(expectedRecord)) {
  throw new Error('Current EditorTransferBoard Export differs from pinned direct-Pascal EXPRT.BRD bytes.');
}
if (!summary.equals(expectedSummary)) {
  throw new Error('Current EditorTransferBoard Export state differs from pinned direct-Pascal EXPRT.OUT bytes.');
}
if (record.length < 3) throw new Error(`Exported Pascal .BRD is too short (${record.length} bytes).`);
const declaredLength = record.readUInt16LE(0);
if (declaredLength !== record.length - 2) {
  throw new Error(`Exported record declares ${declaredLength} bytes; file contains ${record.length - 2}.`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const e = instance.exports;
  if (typeof e.run_editor_brd_record_roundtrip !== 'function') {
    throw new Error('Shared serializer harness lacks run_editor_brd_record_roundtrip.');
  }
  new Uint8Array(e.memory.buffer, e.input_ptr(), record.length).set(record);
  const result = e.run_editor_brd_record_roundtrip(record.length);
  if (result !== 0) throw new Error(`Shared .BRD parse/serialize returned ${result}.`);
  const productionBody = Buffer.from(new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()).slice());
  const pascalBody = record.subarray(2);
  if (!productionBody.equals(pascalBody)) {
    const mismatch = productionBody.findIndex((byte, index) => byte !== pascalBody[index]);
    throw new Error(`Pascal EditorTransferBoard export differs after shared parse/serialize at body byte ${mismatch}; Pascal=${pascalBody[mismatch]}, production=${productionBody[mismatch]}.`);
  }
  const digest = crypto.createHash('sha256').update(record).digest('hex');
  console.log(`Direct Pascal EditorTransferBoard Export: current output matches pinned Pascal files and its subsequent BoardClose capture; shared LibZoo parse/serialize matched ${productionBody.length}/${pascalBody.length} body bytes (${record.length}-byte record; SHA-256 ${digest}).`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
