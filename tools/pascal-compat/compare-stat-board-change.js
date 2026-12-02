import crypto from 'node:crypto';
import fs from 'node:fs';

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('usage: compare-stat-board-change.js <pascal-1.out> <pascal-2.out> <oop_movement.wasm>');
}

function readCapture(path) {
  const bytes = fs.readFileSync(path);
  const tokens = bytes.toString('ascii').trim().split(/\s+/);
  if (tokens.shift() !== 'STATBRD') throw new Error(path + ': missing STATBRD marker');
  const values = tokens.map((token) => {
    if (!/^-?\d+$/.test(token)) throw new Error(path + ': nonnumeric capture token ' + JSON.stringify(token));
    return Number(token);
  });
  return { bytes, values };
}

const firstDirect = readCapture(firstPath);
const secondDirect = readCapture(secondPath);
if (!firstDirect.bytes.equals(secondDirect.bytes)) {
  throw new Error('Fresh compiled-Pascal BoardChange sessions produced different captures.');
}
const direct = firstDirect.values;

function parseCheckpoints(values, label) {
  const checkpoints = [];
  let offset = 0;
  while (offset < values.length) {
    if (offset + 43 > values.length) throw new Error(label + ': truncated fixed checkpoint at field ' + offset);
    const stateFields = values.slice(offset, offset + 42);
    offset += 42;
    const byteCount = values[offset++];
    if (byteCount < 0 || offset + byteCount > values.length) {
      throw new Error(label + ': invalid closed-board byte count ' + byteCount);
    }
    const boardBytes = values.slice(offset, offset + byteCount);
    offset += byteCount;
    checkpoints.push({ stateFields, worldBytes: boardBytes });
  }
  if (checkpoints.length !== 2) throw new Error(label + ': expected two BoardChange checkpoints, got ' + checkpoints.length);
  return checkpoints;
}

function locateWorldByte(worldBytes, index) {
  if (worldBytes.length < 512) return 'header';
  const boardCount = worldBytes[2] | (worldBytes[3] << 8);
  let cursor = 512;
  for (let boardId = 0; boardId <= boardCount; boardId++) {
    if (cursor + 2 > worldBytes.length) return `board ${boardId} length word`;
    const length = worldBytes[cursor] | (worldBytes[cursor + 1] << 8);
    const start = cursor + 2;
    if (index >= start && index < start + length) return `board ${boardId} record byte ${index - start}`;
    cursor = start + length;
  }
  return 'trailing file data';
}

function normalizeSerializedPointers(worldBytes, label) {
  const normalized = worldBytes.slice();
  if (normalized.length < 512) throw new Error(label + ': short .ZZT header');
  const boardCount = normalized[2] | (normalized[3] << 8);
  let cursor = 512;
  let pointerFields = 0;
  for (let boardId = 0; boardId <= boardCount; boardId++) {
    if (cursor + 2 > normalized.length) throw new Error(label + ': truncated board length word');
    const boardLength = normalized[cursor] | (normalized[cursor + 1] << 8);
    const boardStart = cursor + 2;
    const boardEnd = boardStart + boardLength;
    if (boardEnd > normalized.length) throw new Error(label + `: board ${boardId} exceeds saved file`);
    let position = boardStart + 51;
    let cells = 0;
    while (cells < 60 * 25) {
      if (position + 3 > boardEnd) throw new Error(label + `: truncated board ${boardId} RLE`);
      const run = normalized[position] || 256;
      position += 3;
      cells += run;
    }
    const statCountOffset = position + 86;
    if (statCountOffset + 2 > boardEnd) throw new Error(label + `: board ${boardId} stat count is truncated`);
    const statCount = normalized[statCountOffset] | (normalized[statCountOffset + 1] << 8);
    position = statCountOffset + 2;
    for (let statId = 0; statId <= statCount; statId++) {
      if (position + 33 > boardEnd) throw new Error(label + `: board ${boardId} stat ${statId} is truncated`);
      // Turbo Pascal writes the raw TStat.Data pointer field into BoardData.
      // The shared engine stores an address-independent alias; compare that
      // separately in the captured state and ignore only these four bytes.
      normalized.fill(0, position + 17, position + 21);
      pointerFields++;
      const dataLength = normalized.readInt16LE
        ? normalized.readInt16LE(position + 23)
        : ((normalized[position + 23] | (normalized[position + 24] << 8)) << 16) >> 16;
      position += 33;
      if (dataLength > 0) position += dataLength;
      if (position > boardEnd) throw new Error(label + `: board ${boardId} stat ${statId} script exceeds record`);
    }
    cursor = boardEnd;
  }
  return { bytes: normalized, pointerFields };
}

const module = new WebAssembly.Module(fs.readFileSync(wasmPath));
let instance;
let heapTop = 8 * 1024 * 1024;
const allocations = new Map();
const malloc = (size) => {
  const length = Math.max(1, Number(size) >>> 0);
  const pointer = heapTop;
  heapTop = (heapTop + length + 7) & ~7;
  if (heapTop > 15 * 1024 * 1024) return 0;
  allocations.set(pointer, length);
  return pointer;
};
const env = new Proxy({}, {
  get: (_target, name) => {
    if (name === 'malloc') return malloc;
    if (name === 'free') return (pointer) => { allocations.delete(Number(pointer)); };
    if (name === 'realloc') return (pointer, size) => {
      pointer = Number(pointer);
      const length = Math.max(1, Number(size) >>> 0);
      if (!pointer) return malloc(length);
      const oldLength = allocations.get(pointer) || 0;
      if (length <= oldLength) {
        allocations.set(pointer, length);
        return pointer;
      }
      const nextPointer = malloc(length);
      if (!nextPointer) return 0;
      if (instance) new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
      return nextPointer;
    };
    return () => 0;
  },
});
instance = new WebAssembly.Instance(module, { env });
const result = instance.exports.run_oop_stat_board_change_capture_checks();
if (result !== 0) throw new Error('Production BoardChange setup/transition returned ' + result);
const count = instance.exports.oop_stat_board_change_output_count() >>> 0;
const ptr = instance.exports.oop_stat_board_change_output_ptr() >>> 0;
const production = Array.from(new Int16Array(instance.exports.memory.buffer, ptr, count));
const directCheckpoints = parseCheckpoints(direct, 'Pascal');
const productionCheckpoints = parseCheckpoints(production, 'production');
if (directCheckpoints.length !== productionCheckpoints.length) {
  throw new Error('Pascal/production checkpoint count differs.');
}

const fixedNames = [
  'checkpoint', 'current board', 'stat count', 'player x', 'player y',
  'player tile element', 'player tile color', 'script alias relation',
];
for (let statId = 1; statId <= 2; statId++) {
  fixedNames.push(
    `stat ${statId} x`, `stat ${statId} y`, `stat ${statId} cycle`,
    `stat ${statId} follower`, `stat ${statId} leader`,
    `stat ${statId} under element`, `stat ${statId} under color`,
    `stat ${statId} data position`, `stat ${statId} data length`, `stat ${statId} data present`,
    ...Array.from({ length: 7 }, (_, index) => `stat ${statId} script byte ${index + 1}`),
  );
}

let comparedFields = 0;
let totalBoardBytes = 0;
let totalNormalizedPointerFields = 0;
const boardDigests = [];
for (let checkpointIndex = 0; checkpointIndex < directCheckpoints.length; checkpointIndex++) {
  const expected = directCheckpoints[checkpointIndex];
  const actual = productionCheckpoints[checkpointIndex];
  for (let index = 0; index < expected.stateFields.length; index++) {
    if (expected.stateFields[index] !== actual.stateFields[index]) {
      const name = fixedNames[index] || `state field ${index}`;
      throw new Error(`BoardChange checkpoint ${checkpointIndex + 1}, ${name} differs: Pascal=${expected.stateFields[index]} production=${actual.stateFields[index]}`);
    }
    comparedFields++;
  }
  const normalizedExpected = normalizeSerializedPointers(expected.worldBytes, 'Pascal checkpoint ' + (checkpointIndex + 1));
  const normalizedActual = normalizeSerializedPointers(actual.worldBytes, 'production checkpoint ' + (checkpointIndex + 1));
  if (normalizedExpected.pointerFields !== normalizedActual.pointerFields) {
    throw new Error(`BoardChange checkpoint ${checkpointIndex + 1}, serialized stat pointer-field count differs: Pascal=${normalizedExpected.pointerFields} production=${normalizedActual.pointerFields}`);
  }
  if (normalizedExpected.bytes.length !== normalizedActual.bytes.length) {
    const overlap = Math.min(normalizedExpected.bytes.length, normalizedActual.bytes.length);
    let firstDifference = -1;
    for (let index = 0; index < overlap; index++) {
      if (normalizedExpected.bytes[index] !== normalizedActual.bytes[index]) { firstDifference = index; break; }
    }
    const contextAt = firstDifference < 0 ? overlap : firstDifference;
    const context = (values, index) => values.slice(Math.max(0, index - 8), Math.min(values.length, index + 16)).join(',');
    throw new Error(`BoardChange checkpoint ${checkpointIndex + 1}, normalized saved .ZZT length differs: Pascal=${normalizedExpected.bytes.length} production=${normalizedActual.bytes.length}; first differing byte=${firstDifference < 0 ? 'none in common prefix' : firstDifference}; Pascal context=[${context(normalizedExpected.bytes, contextAt)}]; production context=[${context(normalizedActual.bytes, contextAt)}]`);
  }
  comparedFields += 1;
  for (let index = 0; index < normalizedExpected.bytes.length; index++) {
    if (normalizedExpected.bytes[index] !== normalizedActual.bytes[index]) {
      const context = (values) => values.slice(Math.max(0, index - 12), Math.min(values.length, index + 20)).join(',');
      throw new Error(`BoardChange checkpoint ${checkpointIndex + 1}, normalized saved .ZZT ${locateWorldByte(normalizedExpected.bytes, index)} (file byte ${index}) differs: Pascal=${normalizedExpected.bytes[index]} production=${normalizedActual.bytes[index]}; Pascal context=[${context(normalizedExpected.bytes)}]; production context=[${context(normalizedActual.bytes)}]`);
    }
    comparedFields++;
  }
  totalBoardBytes += normalizedExpected.bytes.length;
  totalNormalizedPointerFields += normalizedExpected.pointerFields;
  boardDigests.push(`checkpoint ${checkpointIndex + 1} normalized saved .ZZT ${normalizedExpected.bytes.length} bytes SHA-256 ${crypto.createHash('sha256').update(Buffer.from(normalizedExpected.bytes)).digest('hex').toUpperCase()}`);
}

console.log(`Direct Pascal/production BoardChange differential matched ${comparedFields}/${comparedFields} fields across two board switches; ${totalBoardBytes} serialized bytes matched.`);
console.log(`Coverage: player and stat order/fields, shared-script aliases and bytes, and saved .ZZT bytes after each real board transition; ${totalNormalizedPointerFields} raw TP pointer fields normalized across the two snapshots.`);
console.log(boardDigests.join('; '));
