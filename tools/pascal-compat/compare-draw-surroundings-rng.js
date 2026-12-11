const fs = require('node:fs');

const [pascalPath, cellPath, positionPath, bombPositionPath, phaseTwoMatrixPath, wasmPath] = process.argv.slice(2);
if (![pascalPath, cellPath, positionPath, bombPositionPath, phaseTwoMatrixPath, wasmPath].every(Boolean)) {
	throw new Error('Usage: node compare-draw-surroundings-rng.js DRAWRNG.OUT DRAWCEL.OUT DRAWPOS.BIN DRAWBOM.BIN DRAWPH2M.BIN oop_movement.wasm');
}

const seeds = [0, 1, 2, 3, 4, 5, 7];
const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== seeds.length) {
  throw new Error(`Turbo Pascal DrawPlayerSurroundings output should have ${seeds.length} rows; got ${rows.length}`);
}

const expected = [];
for (let i = 0; i < seeds.length; i++) {
  const name = `seed-${seeds[i]}`;
  const match = rows[i].match(/^(seed-(?:0|1|2|3|4|5|7))(?:\s+-?\d+){11}$/);
  if (!match || match[1] !== name) {
    throw new Error(`Malformed Turbo Pascal DrawPlayerSurroundings RNG row ${i + 1}: ${rows[i]}`);
  }
  expected.push(...rows[i].split(/\s+/).slice(1).map(Number));
}

const cellRows = fs.readFileSync(cellPath, 'ascii').trim().split(/\r?\n/);
if (cellRows.length !== seeds.length) {
  throw new Error(`Turbo Pascal DrawPlayerSurroundings cell output should contain ${seeds.length} rows; got ${cellRows.length}`);
}
const expectedCellEvents = cellRows.map((row, i) => {
  const parts = row.trim().split(/\s+/);
  const name = parts.shift();
  const eventCount = Number(parts.shift());
  const overflow = Number(parts.shift());
  const fields = parts.map(Number);
  if (name !== `seed-${seeds[i]}` || !Number.isInteger(eventCount) || eventCount < 0
    || overflow !== 0 || fields.length !== eventCount * 4
    || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed or overflowing Turbo Pascal DrawPlayerSurroundings cell row ${i + 1}: ${row}`);
  }
  for (let event = 0; event < eventCount; event++) {
    const [x, y, color, character] = fields.slice(event * 4, event * 4 + 4);
    if (x < 0 || x >= 60 || y < 0 || y >= 25
      || color < 0 || color > 255 || character < 0 || character > 255) {
      throw new Error(`Out-of-range Turbo Pascal cell event ${event + 1} for seed ${seeds[i]}: ${fields.slice(event * 4, event * 4 + 4)}`);
    }
  }
  return { eventCount, fields };
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_draw_surroundings_rng_caller_checks();
  if (status !== 0) throw new Error(`Production DrawPlayerSurroundings RNG capture returned ${status}`);

  const pointer = instance.exports.draw_surroundings_rng_output_ptr();
  const actual = new Int32Array(instance.exports.memory.buffer, pointer, seeds.length * 11);
  for (let i = 0; i < expected.length; i++) {
    if (actual[i] !== expected[i]) {
      const caseIndex = Math.floor(i / 11);
      const field = i % 11;
      throw new Error(`DrawPlayerSurroundings seed ${seeds[caseIndex]}, field ${field + 1} differs: production ${actual[i]}, Turbo Pascal ${expected[i]}; preceding fields=${JSON.stringify(Array.from(actual.slice(Math.max(0, i - 3), i + 4)))}`);
    }
  }

  const cellStride = 2 + (512 * 4);
  const cellPointer = instance.exports.draw_surroundings_cell_output_ptr();
  const actualCellEvents = new Int16Array(instance.exports.memory.buffer, cellPointer, seeds.length * cellStride);
  let cellFieldsCompared = 0;
  let cellEventsCompared = 0;
  for (let caseIndex = 0; caseIndex < seeds.length; caseIndex++) {
    const base = caseIndex * cellStride;
    const expectedCase = expectedCellEvents[caseIndex];
    const actualCount = actualCellEvents[base];
    const actualOverflow = actualCellEvents[base + 1];
    if (actualOverflow !== 0 || actualCount !== expectedCase.eventCount) {
      throw new Error(`DrawPlayerSurroundings seed ${seeds[caseIndex]} cell-event count differs: production ${actualCount} (overflow ${actualOverflow}), Turbo Pascal ${expectedCase.eventCount}`);
    }
    cellFieldsCompared += 2;
    for (let field = 0; field < expectedCase.fields.length; field++) {
      const actual = actualCellEvents[base + 2 + field];
      const expectedValue = expectedCase.fields[field];
      if (actual !== expectedValue) {
        const event = Math.floor(field / 4);
        const cellField = ['x', 'y', 'attribute', 'CP437 byte'][field % 4];
        throw new Error(`DrawPlayerSurroundings seed ${seeds[caseIndex]} event ${event + 1} ${cellField} differs: production ${actual}, Turbo Pascal ${expectedValue}; preceding event fields=${JSON.stringify(Array.from(actualCellEvents.slice(Math.max(base + 2, base + 2 + field - 4), base + 2 + field + 5)))}`);
      }
      cellFieldsCompared++;
    }
    cellEventsCompared += actualCount;
  }

  const positionBytes = fs.readFileSync(positionPath);
  const positionPointer = instance.exports.draw_surroundings_position_output_ptr();
  const positionStride = 4 + (247 * 4);
  const actualPosition = new Int16Array(instance.exports.memory.buffer, positionPointer, positionStride);
  let positionOffset = 0;
  let positionCasesCompared = 0;
  let positionEventsCompared = 0;
  let positionFieldsCompared = 0;
  for (let x = 1; x <= 60; x++) {
    for (let y = 1; y <= 25; y++) {
      const caseLabel = `origin (${x},${y})`;
      if (positionOffset + 8 > positionBytes.length) {
        throw new Error(`Turbo Pascal DrawPlayerSurroundings position matrix ended before ${caseLabel}; byte offset=${positionOffset}`);
      }
      const expectedX = positionBytes.readInt16LE(positionOffset);
      const expectedY = positionBytes.readInt16LE(positionOffset + 2);
      const expectedCount = positionBytes.readInt16LE(positionOffset + 4);
      const expectedOverflow = positionBytes.readInt16LE(positionOffset + 6);
      if (expectedX !== x || expectedY !== y || expectedCount < 0 || expectedCount > 247
        || expectedOverflow !== 0 || positionOffset + 8 + (expectedCount * 8) > positionBytes.length) {
        throw new Error(`Malformed Turbo Pascal DrawPlayerSurroundings ${caseLabel} header at byte ${positionOffset}: ${[expectedX, expectedY, expectedCount, expectedOverflow]}`);
      }

      const status = instance.exports.run_draw_surroundings_position_check(x, y);
      if (status !== 0) throw new Error(`Production DrawPlayerSurroundings ${caseLabel} returned ${status}`);
      const actualX = actualPosition[0];
      const actualY = actualPosition[1];
      const actualCount = actualPosition[2];
      const actualOverflow = actualPosition[3];
      if (actualX !== expectedX || actualY !== expectedY || actualCount !== expectedCount || actualOverflow !== expectedOverflow) {
        throw new Error(`DrawPlayerSurroundings ${caseLabel} event header differs: production ${[actualX, actualY, actualCount, actualOverflow]}, Turbo Pascal ${[expectedX, expectedY, expectedCount, expectedOverflow]}`);
      }
      positionFieldsCompared += 4;
      for (let field = 0; field < expectedCount * 4; field++) {
        const expectedValue = positionBytes.readInt16LE(positionOffset + 8 + (field * 2));
        const actualValue = actualPosition[4 + field];
        if (actualValue !== expectedValue) {
          const event = Math.floor(field / 4);
          const cellField = ['x', 'y', 'attribute', 'CP437 byte'][field % 4];
          const precedingExpected = [];
          const firstField = Math.max(0, field - 4);
          for (let i = firstField; i < Math.min(expectedCount * 4, field + 5); i++) {
            precedingExpected.push(positionBytes.readInt16LE(positionOffset + 8 + (i * 2)));
          }
          throw new Error(`DrawPlayerSurroundings ${caseLabel} event ${event + 1} ${cellField} differs: production ${actualValue}, Turbo Pascal ${expectedValue}; nearby expected event fields=${JSON.stringify(precedingExpected)}`);
        }
        positionFieldsCompared++;
      }
      positionEventsCompared += expectedCount;
      positionCasesCompared++;
      positionOffset += 8 + (expectedCount * 8);
    }
  }
  if (positionOffset !== positionBytes.length) {
    throw new Error(`Turbo Pascal DrawPlayerSurroundings position matrix has ${positionBytes.length - positionOffset} trailing byte(s) after ${positionCasesCompared} origins`);
  }

  const bombPositionBytes = fs.readFileSync(bombPositionPath);
  const bombPositionPointer = instance.exports.draw_surroundings_bomb_position_output_ptr();
  const bombPositionEventCapacity = 512;
  const bombDamageStateFieldCount = 37;
  const bombPositionStride = 8 + (bombPositionEventCapacity * 4) + bombDamageStateFieldCount;
  const bombDamageStateNames = [
    'health', 'board time seconds', 'stat count', 'message length',
    'message byte 1', 'message byte 2', 'message byte 3', 'message byte 4', 'message byte 5',
    'player stat x', 'player stat y', 'player tile element', 'player tile attribute',
    'message-tile element', 'message-tile attribute',
    'message stat x', 'message stat y', 'message stat cycle', 'message stat P1', 'message stat P2', 'message stat P3',
    'message stat step x', 'message stat step y', 'message stat follower', 'message stat leader',
    'message stat under element', 'message stat under attribute',
    'sound priority', 'sound buffer length',
    'sound byte 1', 'sound byte 2', 'sound byte 3', 'sound byte 4',
    'sound byte 5', 'sound byte 6', 'sound byte 7', 'sound byte 8'
  ];
  const actualBombPosition = new Int16Array(instance.exports.memory.buffer, bombPositionPointer, bombPositionStride);
  let bombOffset = 0;
  let bombCasesCompared = 0;
  let bombEventsCompared = 0;
  let bombFieldsCompared = 0;
  let bombRandomStatesChanged = 0;
  for (let x = 1; x <= 60; x++) {
    for (let y = 1; y <= 25; y++) {
      const caseLabel = `phase-1 origin (${x},${y})`;
      if (bombOffset + 16 > bombPositionBytes.length) {
        throw new Error(`Turbo Pascal DrawPlayerSurroundings bomb-phase matrix ended before ${caseLabel}; byte offset=${bombOffset}`);
      }
      const expectedHeader = [];
      for (let field = 0; field < 8; field++) expectedHeader.push(bombPositionBytes.readInt16LE(bombOffset + field * 2));
      const [expectedX, expectedY, expectedCount, expectedOverflow] = expectedHeader;
      if (expectedX !== x || expectedY !== y || expectedCount < 0 || expectedCount > bombPositionEventCapacity
        || expectedOverflow !== 0 || bombOffset + 16 + (expectedCount * 8) > bombPositionBytes.length) {
        throw new Error(`Malformed Turbo Pascal DrawPlayerSurroundings ${caseLabel} header at byte ${bombOffset}: ${expectedHeader}`);
      }

      const status = instance.exports.run_draw_surroundings_bomb_position_check(x, y);
      if (status !== 0) throw new Error(`Production DrawPlayerSurroundings ${caseLabel} returned ${status}`);
      for (let field = 0; field < 8; field++) {
        const actual = actualBombPosition[field];
        const expectedValue = expectedHeader[field];
        if (actual !== expectedValue) {
          const names = ['x', 'y', 'write count', 'overflow', 'RandSeed low', 'RandSeed high', 'empty-tile element', 'empty-tile attribute'];
          throw new Error(`DrawPlayerSurroundings ${caseLabel} ${names[field]} differs: production ${actual}, Turbo Pascal ${expectedValue}`);
        }
        bombFieldsCompared++;
      }
      if (expectedHeader[4] !== 0 || expectedHeader[5] !== 0) bombRandomStatesChanged++;
      for (let field = 0; field < expectedCount * 4; field++) {
        const expectedValue = bombPositionBytes.readInt16LE(bombOffset + 16 + field * 2);
        const actual = actualBombPosition[8 + field];
        if (actual !== expectedValue) {
          const event = Math.floor(field / 4);
          const cellField = ['x', 'y', 'attribute', 'CP437 byte'][field % 4];
          throw new Error(`DrawPlayerSurroundings ${caseLabel} event ${event + 1} ${cellField} differs: production ${actual}, Turbo Pascal ${expectedValue}`);
        }
        if (field % 4 === 0 && (actual < 0 || actual >= 60)) throw new Error(`Out-of-range production column ${actual} in ${caseLabel}`);
        if (field % 4 === 1 && (actual < 0 || actual >= 25)) throw new Error(`Out-of-range production row ${actual} in ${caseLabel}`);
        if (field % 4 >= 2 && (actual < 0 || actual > 255)) throw new Error(`Out-of-range production byte ${actual} in ${caseLabel}`);
        bombFieldsCompared++;
      }
      const damageStateOffset = bombOffset + 16 + (expectedCount * 8);
      const actualDamageStateOffset = 8 + (expectedCount * 4);
      for (let field = 0; field < bombDamageStateFieldCount; field++) {
        const expectedValue = bombPositionBytes.readInt16LE(damageStateOffset + field * 2);
        const actual = actualBombPosition[actualDamageStateOffset + field];
        if (actual !== expectedValue) {
          throw new Error(`DrawPlayerSurroundings ${caseLabel} ${bombDamageStateNames[field]} differs: production ${actual}, Turbo Pascal ${expectedValue}`);
        }
        bombFieldsCompared++;
      }
      const expectedPlayerDamage = bombPositionBytes.readInt16LE(damageStateOffset);
      const expectedMessageLength = bombPositionBytes.readInt16LE(damageStateOffset + 6);
      const expectedTimerElement = bombPositionBytes.readInt16LE(damageStateOffset + 26);
      const expectedSoundLength = bombPositionBytes.readInt16LE(damageStateOffset + 56);
      if (expectedPlayerDamage !== 90 || expectedMessageLength !== 5 || expectedTimerElement < 0
        || expectedSoundLength !== 8) {
        throw new Error(`Turbo Pascal ${caseLabel} did not exercise the expected player-damage/message/sound path: health=${expectedPlayerDamage}, message length=${expectedMessageLength}, timer tile element=${expectedTimerElement}, sound length=${expectedSoundLength}`);
      }
      bombEventsCompared += expectedCount;
      bombCasesCompared++;
      bombOffset += 16 + (expectedCount * 8) + (bombDamageStateFieldCount * 2);
    }
  }
  if (bombOffset !== bombPositionBytes.length) {
    throw new Error(`Turbo Pascal DrawPlayerSurroundings bomb-phase matrix has ${bombPositionBytes.length - bombOffset} trailing byte(s) after ${bombCasesCompared} origins`);
  }

  const phaseTwoBytes = fs.readFileSync(phaseTwoMatrixPath);
  const phaseTwoPointer = instance.exports.draw_surroundings_phase2_matrix_output_ptr();
  const phaseTwoRegionCapacity = 247;
  const phaseTwoEventCapacity = 247;
  const phaseTwoStride = 7 + (phaseTwoEventCapacity * 4) + (phaseTwoRegionCapacity * 2);
  const actualPhaseTwo = new Int16Array(instance.exports.memory.buffer, phaseTwoPointer, phaseTwoStride);
  let phaseTwoOffset = 0;
  let phaseTwoCasesCompared = 0;
  let phaseTwoEventsCompared = 0;
  let phaseTwoEventFieldsCompared = 0;
  let phaseTwoTileFieldsCompared = 0;
  for (let x = 1; x <= 60; x++) {
    for (let y = 1; y <= 25; y++) {
      const caseLabel = `phase-2 origin (${x},${y})`;
      if (phaseTwoOffset + 14 > phaseTwoBytes.length) {
        throw new Error(`Turbo Pascal DrawPlayerSurroundings phase-2 matrix ended before ${caseLabel}; byte offset=${phaseTwoOffset}`);
      }
      const expectedX = phaseTwoBytes.readInt16LE(phaseTwoOffset);
      const expectedY = phaseTwoBytes.readInt16LE(phaseTwoOffset + 2);
      const expectedCount = phaseTwoBytes.readInt16LE(phaseTwoOffset + 4);
      const expectedOverflow = phaseTwoBytes.readInt16LE(phaseTwoOffset + 6);
      const expectedSeedLow = phaseTwoBytes.readInt16LE(phaseTwoOffset + 8);
      const expectedSeedHigh = phaseTwoBytes.readInt16LE(phaseTwoOffset + 10);
      const expectedRegionCount = phaseTwoBytes.readInt16LE(phaseTwoOffset + 12);
      const minX = Math.max(1, x - 9);
      const maxX = Math.min(60, x + 9);
      const minY = Math.max(1, y - 6);
      const maxY = Math.min(25, y + 6);
      const regionCount = (maxX - minX + 1) * (maxY - minY + 1);
      const rowBytes = 14 + (expectedCount * 8) + (expectedRegionCount * 4);
      if (expectedX !== x || expectedY !== y || expectedCount < 0 || expectedCount > phaseTwoEventCapacity
        || expectedOverflow !== 0 || expectedRegionCount !== regionCount
        || phaseTwoOffset + rowBytes > phaseTwoBytes.length) {
        throw new Error(`Malformed Turbo Pascal ${caseLabel} header at byte ${phaseTwoOffset}: ${[expectedX, expectedY, expectedCount, expectedOverflow, expectedSeedLow, expectedSeedHigh, expectedRegionCount]}`);
      }

      const status = instance.exports.run_draw_surroundings_phase2_matrix_check(x, y);
      if (status !== 0) throw new Error(`Production ${caseLabel} returned ${status}`);
      const actualHeader = Array.from(actualPhaseTwo.slice(0, 7));
      const expectedHeader = [expectedX, expectedY, expectedCount, expectedOverflow, expectedSeedLow, expectedSeedHigh, expectedRegionCount];
      for (let field = 0; field < expectedHeader.length; field++) {
        if (actualHeader[field] !== expectedHeader[field]) {
          throw new Error(`DrawPlayerSurroundings ${caseLabel} header field ${field + 1} differs: production ${actualHeader[field]}, Turbo Pascal ${expectedHeader[field]}; headers=${JSON.stringify({ production: actualHeader, pascal: expectedHeader })}`);
        }
      }
      for (let field = 0; field < expectedCount * 4; field++) {
        const expected = phaseTwoBytes.readInt16LE(phaseTwoOffset + 14 + field * 2);
        const actual = actualPhaseTwo[7 + field];
        if (actual !== expected) {
          const event = Math.floor(field / 4);
          const eventField = ['x', 'y', 'attribute', 'CP437 byte'][field % 4];
          throw new Error(`DrawPlayerSurroundings ${caseLabel} event ${event + 1} ${eventField} differs: production ${actual}, Turbo Pascal ${expected}`);
        }
      }
      const stateOffset = phaseTwoOffset + 14 + expectedCount * 8;
      const actualStateOffset = 7 + expectedCount * 4;
      for (let field = 0; field < expectedRegionCount * 2; field++) {
        const expected = phaseTwoBytes.readInt16LE(stateOffset + field * 2);
        const actual = actualPhaseTwo[actualStateOffset + field];
        if (actual !== expected) {
          const cellIndex = Math.floor(field / 2);
          const stateField = field % 2 === 0 ? 'tile element' : 'tile color';
          const tileX = minX + Math.floor(cellIndex / (maxY - minY + 1));
          const tileY = minY + (cellIndex % (maxY - minY + 1));
          throw new Error(`DrawPlayerSurroundings ${caseLabel} final tile (${tileX},${tileY}) ${stateField} differs: production ${actual}, Turbo Pascal ${expected}`);
        }
      }
      phaseTwoEventFieldsCompared += expectedCount * 4;
      phaseTwoTileFieldsCompared += expectedRegionCount * 2;
      phaseTwoEventsCompared += expectedCount;
      phaseTwoCasesCompared++;
      phaseTwoOffset += rowBytes;
    }
  }
  if (phaseTwoOffset !== phaseTwoBytes.length) {
    throw new Error(`Turbo Pascal DrawPlayerSurroundings phase-2 matrix has ${phaseTwoBytes.length - phaseTwoOffset} trailing byte(s) after ${phaseTwoCasesCompared} origins`);
  }

  console.log(`Turbo Pascal versus production DrawPlayerSurroundings: all seven centered Random(7) outcomes and final tile fields match (77/77 fields); phase 0 matches ${positionCasesCompared}/1500 origins (${positionEventsCompared} writes, ${positionFieldsCompared} fields), including clipped coordinates, attributes, and CP437 bytes; centered seed writes also match (${cellEventsCompared} writes, ${cellFieldsCompared} fields).`);
  console.log(`Phase 1 bomb-origin matrix: ${bombCasesCompared}/1500 origins match (${bombEventsCompared} ordered writes, ${bombEventsCompared * 4} event fields, ${bombDamageStateFieldCount * bombCasesCompared} player-damage/message/stat/sound state fields, ${bombFieldsCompared} total fields); controlled RandSeed changed at ${bombRandomStatesChanged} origins; tile outcomes, attributes, and CP437 bytes match.`);
  console.log(`Phase 2 origin matrix: ${phaseTwoCasesCompared}/1500 origins match (${phaseTwoEventsCompared} ordered writes, ${phaseTwoEventFieldsCompared} event fields, ${phaseTwoTileFieldsCompared} final tile element/color fields); no random draws occurred.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
