const fs = require('node:fs');
const path = require('node:path');

const oraclePath = path.resolve(process.argv[2]);
const wasmPath = path.resolve(process.argv[3]);
const timeLimitOraclePath = process.argv[4] ? path.resolve(process.argv[4]) : null;
const neighborsOraclePath = process.argv[5] ? path.resolve(process.argv[5]) : null;
const titleOraclePath = process.argv[6] ? path.resolve(process.argv[6]) : null;
const cancelOraclePath = process.argv[7] ? path.resolve(process.argv[7]) : null;
const limitsOraclePath = process.argv[8] ? path.resolve(process.argv[8]) : null;
const overflowOraclePath = process.argv[9] ? path.resolve(process.argv[9]) : null;
const appendOraclePath = process.argv[10] ? path.resolve(process.argv[10]) : null;
const malformedOraclePath = process.argv[11] ? path.resolve(process.argv[11]) : null;
const neighborCancelOraclePath = process.argv[12] ? path.resolve(process.argv[12]) : null;
if (!process.argv[2] || !process.argv[3]) {
	throw new Error('Usage: compare-editor-board-info.js <EDBINFO.OUT> <editor_flood_fill.wasm> [EDBTIME.OUT] [EDBNEI.OUT] [EDBTITL.OUT] [EDBCAN.OUT] [EDBLIM.OUT] [EDBOOR.OUT] [EDBAPP.OUT] [EDBVAL.OUT] [EDBNCAN.OUT]');
}

const expected = fs.readFileSync(oraclePath, 'ascii').trim().split(/\s+/).map(Number);
if (expected.length !== 6 || expected.some((value) => !Number.isInteger(value))) {
  throw new Error(`Malformed direct-Pascal board-info capture: ${expected.join(' ')}`);
}
if (expected[3] !== 4 || expected[4] !== 0) {
  throw new Error(`Board-info input staging did not exercise the expected title and four key events: ${expected.join(' ')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const e = instance.exports;
  if (typeof e.run_editor_board_info_action_probe !== 'function'
      || typeof e.editor_board_info_action_output_ptr !== 'function') {
    throw new Error('Shared editor harness lacks the board-info action probe.');
  }
  const result = e.run_editor_board_info_action_probe();
  if (result !== 0) throw new Error(`Shared board-info action probe returned ${result}.`);
  const actual = Array.from(new Uint8Array(
    e.memory.buffer, e.editor_board_info_action_output_ptr(), 4));
  const directState = [expected[0], expected[1], expected[2], expected[5]];
  if (actual.some((value, index) => value !== directState[index])) {
    throw new Error(`Direct Pascal board-info max-shots/dark/dirty/re-enter state ${directState.join(' ')} differs from shared LibZoo ${actual.join(' ')}.`);
  }
  console.log(`Direct Pascal EditorEditBoardInfo row-2 numeric update and row-3/row-8 toggles match shared LibZoo: max-shots/dark/dirty/re-enter state ${actual.join(' ')} (${actual.length}/4 fields); title and four-key injection checks passed.`);

  if (timeLimitOraclePath) {
    const timeExpected = fs.readFileSync(timeLimitOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    if (timeExpected.length !== 7 || timeExpected.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed direct-Pascal time-limit capture: ${timeExpected.join(' ')}`);
    }
    if (timeExpected[0] !== 123 || timeExpected[1] !== 12 || timeExpected[2] !== 0
        || timeExpected[3] !== 0 || timeExpected[4] !== 0 || timeExpected[5] !== 2
        || timeExpected[6] !== 0) {
      throw new Error(`The row-9 tape or initial board-info state changed: ${timeExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_time_probe !== 'function'
        || typeof e.editor_board_info_time_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info time-limit probe.');
    }
    const timeResult = e.run_editor_board_info_time_probe(timeExpected[0]);
    if (timeResult !== 0) throw new Error(`Shared board-info time-limit probe returned ${timeResult}.`);
    const timeActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_time_output_ptr(), 5));
    const directTimeState = timeExpected.slice(0, 5);
    if (timeActual.some((value, index) => value !== directTimeState[index])) {
      throw new Error(`Direct Pascal board-info row-9 time/dirty state ${directTimeState.join(' ')} differs from shared LibZoo ${timeActual.join(' ')}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo row-9 time-limit edit preserves the unmodified dirty flag; shared LibZoo matched ${timeActual.length}/5 state fields (${timeActual.join(' ')}).`);
  }

  if (neighborsOraclePath) {
    const neighborExpected = fs.readFileSync(neighborsOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const directNeighborTape = [1, 2, 3, 0, 1, 3, 0, 5, 4, 0, 0];
    if (neighborExpected.length !== directNeighborTape.length
        || neighborExpected.some((value, index) => !Number.isInteger(value)
          || value !== directNeighborTape[index])) {
      throw new Error(`The four-direction selector tape or controlled board setup changed: ${neighborExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_neighbors_probe !== 'function'
        || typeof e.editor_board_info_neighbors_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info neighbor probe.');
    }
    const neighborResult = e.run_editor_board_info_neighbors_probe(
      neighborExpected[0], neighborExpected[1], neighborExpected[2], neighborExpected[3]);
    if (neighborResult !== 0) throw new Error(`Shared board-info neighbor probe returned ${neighborResult}.`);
    const neighborActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_neighbors_output_ptr(), 5));
    const directNeighborState = neighborExpected.slice(0, 5);
    if (neighborActual.some((value, index) => value !== directNeighborState[index])) {
      throw new Error(`Direct Pascal board-info neighbor/dirty state ${directNeighborState.join(' ')} differs from shared LibZoo ${neighborActual.join(' ')}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo North/South/West/East selector routes match shared LibZoo: four neighbors plus dirty state ${neighborActual.join(' ')} (${neighborActual.length}/5 fields); selector titles and four-board input tape passed.`);
  }

  if (titleOraclePath) {
    const titleExpected = fs.readFileSync(titleOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const initialName = Buffer.from('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwx', 'ascii');
    const directNameRecord = [1, 78, ...initialName.subarray(1)];
    const directTitleState = [1, 37, 1, 1, 2, 3, 0, 1, 321];
    if (titleExpected.length !== 62 || titleExpected.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed direct-Pascal board-title capture: ${titleExpected.join(' ')}`);
    }
    if (titleExpected.slice(0, 51).some((value, index) => value !== directNameRecord[index])
        || titleExpected.slice(51, 60).some((value, index) => value !== directTitleState[index])
        || titleExpected[60] !== 1 || titleExpected[61] !== 0) {
      throw new Error(`The title route, Pascal short-string tail, or preserved board-info fields changed: ${titleExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_title_probe !== 'function'
        || typeof e.editor_board_info_title_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-title mutation probe.');
    }
    const titleResult = e.run_editor_board_info_title_probe();
    if (titleResult !== 0) throw new Error(`Shared board-title mutation probe returned ${titleResult}.`);
    const titleActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_title_output_ptr(), 60));
    if (titleActual.some((value, index) => value !== titleExpected[index])) {
      const mismatch = titleActual.findIndex((value, index) => value !== titleExpected[index]);
      throw new Error(`Direct Pascal board-title and preserved state differ from shared LibZoo at field ${mismatch}: ${titleExpected[mismatch]} vs ${titleActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo row-1 title update matches shared LibZoo: 51 Pascal short-string bytes plus 9 preserved board/dirty fields (${titleActual.length}/60 fields); stale tail and one-key route validated.`);
  }

  if (cancelOraclePath) {
    const cancelExpected = fs.readFileSync(cancelOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const directCancelTape = [37, 1, 2, 0, 321, 0, 2, 0];
    if (cancelExpected.length !== directCancelTape.length
        || cancelExpected.some((value, index) => !Number.isInteger(value)
          || value !== directCancelTape[index])) {
      throw new Error(`The board-info numeric-cancel routes or input tape changed: ${cancelExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_cancel_probe !== 'function'
        || typeof e.editor_board_info_cancel_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info numeric-cancel probe.');
    }
    const cancelResult = e.run_editor_board_info_cancel_probe();
    if (cancelResult !== 0) throw new Error(`Shared board-info numeric-cancel probe returned ${cancelResult}.`);
    const cancelActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_cancel_output_ptr(), 4));
    const directCancelState = [cancelExpected[0], cancelExpected[1], cancelExpected[4], cancelExpected[5]];
    if (cancelActual.some((value, index) => value !== directCancelState[index])) {
      throw new Error(`Direct Pascal empty numeric-prompt state ${directCancelState.join(' ')} differs from shared LibZoo ${cancelActual.join(' ')}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo empty numeric prompts match shared LibZoo: row-2 cancel preserves 37 shots but marks dirty; row-9 cancel preserves 321 seconds without marking dirty (${cancelActual.length}/4 state fields).`);
  }

  if (limitsOraclePath) {
    const limitsExpected = fs.readFileSync(limitsOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const directLimitsTape = [255, 0, 1, 2, 0, 255, -32768, 0, 2, 0, 255, 32767, 0, 2, 0];
    if (limitsExpected.length !== directLimitsTape.length
        || limitsExpected.some((value, index) => !Number.isInteger(value)
          || value !== directLimitsTape[index])) {
      throw new Error(`The board-info numeric-limit routes or input tape changed: ${limitsExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_limits_probe !== 'function'
        || typeof e.editor_board_info_limits_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info numeric-limit probe.');
    }
    const limitsResult = e.run_editor_board_info_limits_probe();
    if (limitsResult !== 0) throw new Error(`Shared board-info numeric-limit probe returned ${limitsResult}.`);
    const limitsActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_limits_output_ptr(), 9));
    const directLimitsState = [
      limitsExpected[0], limitsExpected[1], limitsExpected[2],
      limitsExpected[5], limitsExpected[6], limitsExpected[7],
      limitsExpected[10], limitsExpected[11], limitsExpected[12],
    ];
    if (limitsActual.some((value, index) => value !== directLimitsState[index])) {
      const mismatch = limitsActual.findIndex((value, index) => value !== directLimitsState[index]);
      throw new Error(`Direct Pascal board-info numeric limits differ from shared LibZoo at field ${mismatch}: ${directLimitsState[mismatch]} vs ${limitsActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo legal numeric boundaries match shared LibZoo: MaxShots=255 and TimeLimitSec=-32768/32767, preserving the original dirty states (${limitsActual.length}/9 fields).`);
  }

  if (overflowOraclePath) {
    const overflowExpected = fs.readFileSync(overflowOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    if (overflowExpected.length !== 30 || overflowExpected.some((value) => !Number.isInteger(value))) {
      throw new Error(`The board-info overflow capture must contain six five-value routes: ${overflowExpected.join(' ')}`);
    }
    for (const stepIndex of [3, 8, 13, 18, 23, 28]) {
      if (overflowExpected[stepIndex] !== 2 || overflowExpected[stepIndex + 1] !== 0) {
        throw new Error(`The board-info overflow route at value ${stepIndex} missed its two-step/title assertions: ${overflowExpected.join(' ')}`);
      }
    }
    if (typeof e.run_editor_board_info_overflow_probe !== 'function'
        || typeof e.editor_board_info_overflow_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info overflow probe.');
    }
    const overflowResult = e.run_editor_board_info_overflow_probe();
    if (overflowResult !== 0) throw new Error(`Shared board-info overflow probe returned ${overflowResult}.`);
    const overflowActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_overflow_output_ptr(), 18));
    const directOverflowState = [
      overflowExpected[0], overflowExpected[1], overflowExpected[2],
      overflowExpected[5], overflowExpected[6], overflowExpected[7],
      overflowExpected[10], overflowExpected[11], overflowExpected[12],
      overflowExpected[15], overflowExpected[16], overflowExpected[17],
      overflowExpected[20], overflowExpected[21], overflowExpected[22],
      overflowExpected[25], overflowExpected[26], overflowExpected[27],
    ];
    if (overflowActual.some((value, index) => value !== directOverflowState[index])) {
      const mismatch = overflowActual.findIndex((value, index) => value !== directOverflowState[index]);
      throw new Error(`Direct Pascal board-info overflow differs from shared LibZoo at field ${mismatch}: ${directOverflowState[mismatch]} vs ${overflowActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo numeric overflow wraps to the declared Pascal widths and matches shared LibZoo (${overflowActual.length}/18 state fields); two-step/title checks passed in six routes, including the maximum eight-digit prompt value.`);
  }

  if (appendOraclePath) {
    const appendExpected = fs.readFileSync(appendOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const appendedName = Buffer.from('APPENDED', 'ascii');
    if (appendExpected.length !== 26 || appendExpected.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed board-info neighbor-append capture: ${appendExpected.join(' ')}`);
    }
    if (appendExpected[0] !== 4 || appendExpected[1] !== 4 || appendExpected[2] !== 4
        || appendExpected[3] !== 4 || appendExpected[4] !== 0 || appendExpected[5] !== 0
        || appendExpected[6] !== appendedName.length
        || appendedName.some((byte, index) => appendExpected[7 + index] !== byte)
        || appendExpected.slice(22).some((value, index) => value !== [1, 1, 0, 0][index])) {
      throw new Error(`Board-info Add-new-board selector, title, or routed field changed: ${appendExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_append_probe !== 'function'
        || typeof e.editor_board_info_append_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info neighbor-append probe.');
    }
    const appendResult = e.run_editor_board_info_append_probe();
    if (appendResult !== 0) throw new Error(`Shared board-info neighbor-append probe returned ${appendResult}.`);
    const appendActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_append_output_ptr(), 22));
    if (appendActual.some((value, index) => value !== appendExpected[index])) {
      const mismatch = appendActual.findIndex((value, index) => value !== appendExpected[index]);
      throw new Error(`EditorEditBoardInfo -> EditorAppendBoard field ${mismatch + 1} differs: Pascal ${appendExpected[mismatch]} vs shared LibZoo ${appendActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo North -> Add new board -> EditorAppendBoard matches shared LibZoo on 22/22 state fields; the selector route and dialog assertions also pass.`);
  }

  if (neighborCancelOraclePath) {
    const cancelExpected = fs.readFileSync(neighborCancelOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const expectedCancelRoute = [2, 1, 3, 0, 3, 0, 1, 1, 1, 0, 0];
    if (cancelExpected.length !== expectedCancelRoute.length
        || cancelExpected.some((value, index) => !Number.isInteger(value)
          || value !== expectedCancelRoute[index])) {
      throw new Error(`The board-info North-selector Escape route changed: ${cancelExpected.join(' ')}`);
    }
    if (typeof e.run_editor_board_info_neighbor_cancel_probe !== 'function'
        || typeof e.editor_board_info_neighbor_cancel_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the board-info neighbor-cancel probe.');
    }
    const cancelResult = e.run_editor_board_info_neighbor_cancel_probe();
    if (cancelResult !== 0) throw new Error(`Shared board-info neighbor-cancel probe returned ${cancelResult}.`);
    const cancelActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_neighbor_cancel_output_ptr(), expectedCancelRoute.length));
    if (cancelActual.some((value, index) => value !== cancelExpected[index])) {
      const mismatch = cancelActual.findIndex((value, index) => value !== cancelExpected[index]);
      throw new Error(`EditorEditBoardInfo North-selector Escape field ${mismatch + 1} differs: Pascal ${cancelExpected[mismatch]} vs shared LibZoo ${cancelActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo North selector Escape matches shared LibZoo on 11/11 defined fields; TextWindowSelect consumes Escape, so the selector returns its preselected board 2 and the dialog still marks the board modified.`);
  }

  if (malformedOraclePath) {
    const malformedExpected = fs.readFileSync(malformedOraclePath, 'ascii').trim().split(/\s+/).map(Number);
    const directMalformedTape = [0, 123, 1, 3, 2, 0, 37, 0, 0, 3, 2, 0];
    if (malformedExpected.length !== directMalformedTape.length
        || malformedExpected.some((value, index) => !Number.isInteger(value)
          || value !== directMalformedTape[index])) {
      throw new Error(`The malformed board-info Val routes or input tape changed: ${malformedExpected.join(' ')}`);
    }
    if (typeof e.zoo_editor_parse_pascal_val !== 'function'
        || typeof e.run_editor_board_info_malformed_probe !== 'function'
        || typeof e.editor_board_info_malformed_output_ptr !== 'function') {
      throw new Error('Shared editor harness lacks the Turbo Pascal Val behavior probe.');
    }
    const malformedResult = e.run_editor_board_info_malformed_probe();
    if (malformedResult !== 0) throw new Error(`Shared malformed board-info Val probe returned ${malformedResult}.`);
    const malformedActual = Array.from(new Int32Array(
      e.memory.buffer, e.editor_board_info_malformed_output_ptr(), 8));
    const directMalformedState = [
      malformedExpected[3], malformedExpected[0], malformedExpected[1], malformedExpected[2],
      malformedExpected[9], malformedExpected[6], malformedExpected[7], malformedExpected[8],
    ];
    if (malformedActual.some((value, index) => value !== directMalformedState[index])) {
      const mismatch = malformedActual.findIndex((value, index) => value !== directMalformedState[index]);
      throw new Error(`Direct Pascal malformed Val field ${mismatch} differs from shared LibZoo: ${directMalformedState[mismatch]} vs ${malformedActual[mismatch]}.`);
    }
    console.log(`Direct Pascal EditorEditBoardInfo malformed numeric input matches shared LibZoo: Val('12x') reports error position 3 and assigns zero; row-2 dirty state and row-9 clean state match (${malformedActual.length}/8 fields).`);
  }
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
