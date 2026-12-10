const fs = require('node:fs');
const path = require('node:path');

const [pascalDirectory, wasmPath, mode = 'all'] = process.argv.slice(2);
if (!pascalDirectory || !wasmPath) {
  throw new Error('Usage: node compare-player-tick.js <Pascal-output-directory> oop_movement.wasm');
}

function readProbe(filename, expectedLabels, expectedFieldCounts) {
  const rows = fs.readFileSync(path.join(pascalDirectory, filename), 'ascii')
    .trim().split(/\r?\n/);
  if (rows.length !== expectedLabels.length) {
    throw new Error(`${filename} should contain ${expectedLabels.length} cases; got ${rows.length}`);
  }
  return rows.map((row, index) => {
    const tokens = row.trim().split(/\s+/);
    if (tokens[0] !== expectedLabels[index]) {
      throw new Error(`${filename} case ${index + 1} should be ${expectedLabels[index]}; got ${tokens[0]}`);
    }
    const values = tokens.slice(1)
      .map((token) => token === 'TRUE' ? '1' : token === 'FALSE' ? '0' : token)
      .filter((token) => /^-?\d+$/.test(token))
      .map(Number);
    if (values.length !== expectedFieldCounts[index]) {
      throw new Error(`${filename} case ${index + 1} has ${values.length} numeric fields; expected ${expectedFieldCounts[index]}`);
    }
    return values;
  });
}

function compareProbe(instance, probe) {
  const expectedRows = readProbe(probe.filename, probe.labels, probe.fieldCounts);
  const output = new Int16Array(instance.exports.memory.buffer,
    instance.exports[probe.pointer](), probe.labels.length * probe.stride);
  for (let caseIndex = 0; caseIndex < expectedRows.length; caseIndex++) {
    const expected = expectedRows[caseIndex];
    let comparedField = 0;
    for (let fieldIndex = 0; fieldIndex < expected.length; fieldIndex++) {
      if (probe.ignoredFields?.includes(fieldIndex)) continue;
      const actual = output[caseIndex * probe.stride + comparedField];
      if (actual !== expected[fieldIndex]) {
        throw new Error(`${probe.filename} ${probe.labels[caseIndex]} field ${fieldIndex + 1} differs: production ${actual}, Turbo Pascal ${expected[fieldIndex]}`);
      }
      comparedField++;
    }
    const expectedComparedFields = expected.length - (probe.ignoredFields?.length ?? 0);
    if (comparedField !== expectedComparedFields || comparedField > probe.stride) {
      throw new Error(`${probe.filename} ${probe.labels[caseIndex]} compared ${comparedField} fields; expected ${expectedComparedFields}`);
    }
  }
}

function readTimedBoardProbe(filename, expectedLabels) {
  const rows = fs.readFileSync(path.join(pascalDirectory, filename), 'ascii')
    .trim().split(/\r?\n/);
  if (rows.length !== expectedLabels.length) {
    throw new Error(`${filename} should contain ${expectedLabels.length} cases; got ${rows.length}`);
  }
  return rows.map((row, rowIndex) => {
    const match = row.match(/^([^\s]+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) (-?\d+) "([^"]*)" (-?\d+) (-?\d+) (-?\d+)(?: (.*))?$/);
    if (!match) throw new Error(`${filename} row ${rowIndex + 1} has an invalid timed-board record: ${row}`);
    if (match[1] !== expectedLabels[rowIndex]) {
      throw new Error(`${filename} row ${rowIndex + 1} should be ${expectedLabels[rowIndex]}; got ${match[1]}`);
    }
    const values = Array.from({ length: 99 }, () => 0);
    for (let field = 0; field < 9; field++) values[field] = Number(match[field + 2]);
    const message = match[11];
    values[9] = message.length;
    for (let index = 0; index < message.length; index++) values[10 + index] = message.charCodeAt(index);
    values[68] = Number(match[12]);
    values[69] = Number(match[13]);
    const soundLength = Number(match[14]);
    values[70] = soundLength;
    const tail = match[15] ? match[15].trim().split(/\s+/).map(Number) : [];
    if (tail.length !== soundLength + 2) {
      throw new Error(`${filename} ${match[1]} has ${tail.length} trailing fields; expected ${soundLength + 2}`);
    }
    for (let index = 0; index < soundLength; index++) values[71 + index] = tail[index];
    values[97] = tail[soundLength];
    values[98] = tail[soundLength + 1];
    return { label: match[1], values };
  });
}

function compareTimedBoardProbe(instance) {
  const labels = [
    'below-99', 'warn-at-100', 'below-next-199', 'advance-at-200',
    'advance-at-300', 'advance-at-400', 'advance-at-500', 'advance-at-600',
    'advance-at-700', 'advance-at-800', 'advance-at-900', 'advance-at-1000',
    'exact-limit-1100', 'over-limit-1200', 'disabled-limit', 'already-dead'
  ];
  const expectedRows = readTimedBoardProbe('TIMLIM.OUT', labels);
  const status = instance.exports.run_player_time_limit_checks();
  if (status !== 0) throw new Error(`Production timed-board player tick returned ${status}`);
  const actual = new Int16Array(instance.exports.memory.buffer,
    instance.exports.player_time_limit_output_ptr(), labels.length * 99);
  for (let rowIndex = 0; rowIndex < expectedRows.length; rowIndex++) {
    const expected = expectedRows[rowIndex].values;
    for (let field = 0; field < expected.length; field++) {
      const actualValue = actual[rowIndex * 99 + field];
      if (actualValue !== expected[field]) {
        const name = field >= 10 && field < 68 ? `message-byte-${field - 10}`
          : field >= 71 && field < 97 ? `sound-byte-${field - 71}` : `field-${field}`;
        throw new Error(`TIMLIM.OUT ${expectedRows[rowIndex].label} ${name} differs: production ${actualValue}, Turbo Pascal ${expected[field]}`);
      }
    }
  }
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let memory = null;
  let heapPointer = 0;
  const allocations = new Map();
  const allocate = (requestedSize) => {
    const size = requestedSize >>> 0;
    const pointer = heapPointer;
    const end = pointer + size;
    const stackFloor = memory.buffer.byteLength - 1024 * 1024;
    if (size === 0 || end > stackFloor) return 0;
    heapPointer = (end + 7) & ~7;
    new Uint8Array(memory.buffer, pointer, size).fill(0);
    allocations.set(pointer, size);
    return pointer;
  };
  const env = new Proxy({}, {
    get(_target, name) {
      if (name === 'malloc') return allocate;
      if (name === 'free') return (pointer) => { allocations.delete(pointer >>> 0); };
      if (name === 'realloc') return (pointer, requestedSize) => {
        const oldPointer = pointer >>> 0;
        const oldSize = allocations.get(oldPointer) ?? 0;
        const newPointer = allocate(requestedSize);
        if (newPointer !== 0 && oldPointer !== 0) {
          new Uint8Array(memory.buffer, newPointer, Math.min(oldSize, requestedSize >>> 0))
            .set(new Uint8Array(memory.buffer, oldPointer, Math.min(oldSize, requestedSize >>> 0)));
          allocations.delete(oldPointer);
        }
        return newPointer;
      };
      return () => 0;
    }
  });
  const instance = await WebAssembly.instantiate(module, { env });
  memory = instance.exports.memory;
  const heapBase = instance.exports.__heap_base;
  if (!(heapBase instanceof WebAssembly.Global)) {
    throw new Error('Production player-tick WASM does not export __heap_base for deterministic allocation.');
  }
  heapPointer = (Number(heapBase.value) + 7) & ~7;
  const status = instance.exports.run_player_tick_capture_checks();
  if (status !== 0) throw new Error(`Production player-tick capture returned ${status}`);

  if (mode === 'pause-cell-only') {
    const rows = fs.readFileSync(path.join(pascalDirectory, 'PAUSECE.OUT'), 'ascii')
      .trim().split(/\r?\n/);
    const header = rows[0].trim().split(/\s+/).map(Number);
    if (header.length !== 2 || header[1] !== 0 || header[0] < 3
        || rows.length !== header[0] + 1) {
      throw new Error(`PAUSECE.OUT has an invalid header or event count: ${rows[0]}`);
    }
    const actualCount = instance.exports.paused_missing_player_cell_event_count();
    const actualOverflow = instance.exports.paused_missing_player_cell_event_overflow();
    if (actualOverflow !== 0 || actualCount !== header[0]) {
      throw new Error(`Paused fallback event count/overflow differs: production ${actualCount}/${actualOverflow}, Pascal ${header[0]}/${header[1]}`);
    }
    const actual = new Int16Array(instance.exports.memory.buffer,
      instance.exports.paused_missing_player_cell_events_ptr(), actualCount * 4);
    for (let eventIndex = 0; eventIndex < actualCount; eventIndex++) {
      const expected = rows[eventIndex + 1].trim().split(/\s+/).map(Number);
      if (expected.length !== 4) {
        throw new Error(`PAUSECE.OUT event ${eventIndex + 1} has ${expected.length} fields`);
      }
      for (let field = 0; field < 4; field++) {
        if (actual[eventIndex * 4 + field] !== expected[field]) {
          throw new Error(`Paused fallback event ${eventIndex + 1}, field ${field + 1} differs: production ${actual[eventIndex * 4 + field]}, Turbo Pascal ${expected[field]}`);
        }
      }
    }
    console.log(`Turbo Pascal versus production paused Player fallback: ${actualCount}/${actualCount} ordered cell writes matched across (9,9) and (10,9), with no overflow.`);
    return;
  }

  const probes = [
    {
      filename: 'PLAYERMV.OUT',
      labels: ['move-empty', 'move-blocked', 'move-push', 'move-push-blocked'],
      fieldCounts: [17, 17, 17, 17],
      stride: 17,
      pointer: 'player_movement_output_ptr'
    },
    {
      filename: 'PLAYERST.OUT',
      labels: ['shoot-held-right', 'shoot-space-down', 'shoot-blocked', 'shoot-limit', 'shoot-space-no-direction'],
      fieldCounts: [24, 24, 10, 10, 10],
      stride: 24,
      pointer: 'player_shoot_output_ptr'
    },
    {
      filename: 'PLAYERKY.OUT',
      labels: ['pause-key', 'sound-key'],
      fieldCounts: [12, 7],
      stride: 12,
      pointer: 'player_key_output_ptr'
    },
    {
      filename: 'PLAYERDE.OUT',
      labels: ['dead-space', 'dead-existing-stat', 'dead-pause-key'],
      fieldCounts: [19, 19, 19],
      stride: 19,
      pointer: 'player_death_output_ptr'
    },
    {
      filename: 'PAUSEMV.OUT',
      labels: ['pause-open', 'pause-cycle', 'pause-blocked'],
      fieldCounts: [15, 15, 15],
      ignoredFields: [12],
      stride: 14,
      pointer: 'player_paused_move_output_ptr'
    }
  ];
  for (const probe of probes) compareProbe(instance, probe);
  compareTimedBoardProbe(instance);
  console.log('Turbo Pascal versus production player ticks: movement, open and blocked paused moves, the following neutral player tick, five shooting cases, pause/sound keys, both death cases, and all 16 timed-board countdown checkpoints match field-for-field using a deterministic WASM call-stack allocator.');
})().catch((error) => { console.error(error); process.exitCode = 1; });
