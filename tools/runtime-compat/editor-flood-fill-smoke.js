const fs = require('node:fs');

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) throw new Error('Usage: node editor-flood-fill-smoke.js editor_flood_fill.wasm');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_editor_fill_self_checks();
  if (result !== 0) throw new Error(`Extracted editorFloodFill production self-check failed: ${result}`);
  const placementResult = instance.exports.run_editor_placement_checks();
  if (placementResult !== 0) {
    throw new Error(`Extracted editor placement/paste production self-check failed: ${placementResult}`);
  }
  const placementPointer = instance.exports.editor_placement_output_ptr();
  const placement = Array.from(new Uint8Array(instance.exports.memory.buffer, placementPointer, 20));
  const expectedPlacement = [
    0, 22, 14, 1, 0,
    1, 4, 15, 1, 0,
    0, 19, 127, 1, 0,
    1, 21, 15, 0, 150,
  ];
  if (placement.some((value, index) => value !== expectedPlacement[index])) {
    throw new Error(`Editor placement production state differs: ${placement.join(',')}`);
  }
  const setCopyResult = instance.exports.run_editor_set_copy_checks();
  if (setCopyResult !== 0) {
    throw new Error(`Editor set/copy/paste production self-check failed: ${setCopyResult}`);
  }
  const setCopyPointer = instance.exports.editor_set_copy_output_ptr();
  const setCopy = Array.from(new Uint8Array(instance.exports.memory.buffer, setCopyPointer, 9));
  const expectedSetCopy = [22, 255, 1, 22, 255, 0, 22, 255, 0];
  if (setCopy.some((value, index) => value !== expectedSetCopy[index])) {
    throw new Error(`Editor set/copy/paste production state differs: ${setCopy.join(',')}`);
  }
  const statCopyResult = instance.exports.run_editor_stat_copy_checks();
  if (statCopyResult !== 0) {
    throw new Error(`Shared LibZoo editor stat-copy self-check failed: ${statCopyResult}`);
  }
  const statCopyPointer = instance.exports.editor_stat_copy_output_ptr();
  const statCopy = Array.from(new Int16Array(instance.exports.memory.buffer, statCopyPointer, 24));
  const expectedStatCopyTail = [0, 4, 65, 204, 13, 0, 90];
  if (statCopy[0] !== 2 || statCopy[5] !== 34 || statCopy[6] !== 12
      || expectedStatCopyTail.some((value, index) => statCopy[17 + index] !== value)) {
    throw new Error(`Editor stat-copy data/position state differs: ${statCopy.join(',')}`);
  }
  const updateStatResult = instance.exports.run_editor_update_stat_checks();
  if (updateStatResult !== 0) {
    throw new Error(`Shared LibZoo editor stat-update self-check failed: ${updateStatResult}`);
  }
  const updateStatPointer = instance.exports.editor_update_stat_output_ptr();
  const updateStat = Array.from(new Int16Array(instance.exports.memory.buffer, updateStatPointer, 11));
  const expectedUpdateStat = [0, 2, 130, 77, 1, 0, 2, 130, 99, -1, 0];
  if (updateStat.some((value, index) => value !== expectedUpdateStat[index])) {
    throw new Error(`Editor stat-update production state differs: ${updateStat.join(',')}`);
  }
  const directionStatResult = instance.exports.run_editor_update_stat_direction_checks();
  if (directionStatResult !== 0) {
    throw new Error(`Shared LibZoo editor stat-direction checks failed: ${directionStatResult}`);
  }
  const directionStatPointer = instance.exports.editor_update_stat_direction_output_ptr();
  const directionStat = Array.from(new Int16Array(instance.exports.memory.buffer, directionStatPointer, 11));
  const expectedDirectionStat = [0, 45, 6, 77, -1, 0, 6, 6, 99, -1, 0];
  if (directionStat.some((value, index) => value !== expectedDirectionStat[index])) {
    throw new Error(`Editor Duplicator stat-direction state differs: ${directionStat.join(',')}`);
  }
  const boardStatResult = instance.exports.run_editor_update_stat_board_checks();
  if (boardStatResult !== 0) {
    throw new Error('Shared LibZoo Passage stat-update checks failed: ' + boardStatResult);
  }
  const boardStatPointer = instance.exports.editor_update_stat_board_output_ptr();
  const boardStat = Array.from(new Int16Array(instance.exports.memory.buffer, boardStatPointer, 11));
  const expectedBoardStat = [0, 31, 42, 2, 0, 1, 11, 22, 2, -1, 0];
  if (boardStat.some((value, index) => value !== expectedBoardStat[index])) {
    throw new Error('Editor Passage stat/default state differs: ' + boardStat.join(','));
  }
  const statTextResult = instance.exports.run_editor_update_stat_text_checks();
  if (statTextResult !== 0) {
    throw new Error('Shared LibZoo Scroll program-text update checks failed: ' + statTextResult);
  }
  const statTextPointer = instance.exports.editor_update_stat_text_output_ptr();
  const statText = Array.from(new Int16Array(instance.exports.memory.buffer, statTextPointer, 6));
  const expectedStatText = [0, 4, 88, 13, 89, 13];
  if (statText.some((value, index) => value !== expectedStatText[index])) {
    throw new Error('Editor Scroll program-text bytes differ: ' + statText.join(','));
  }
  const statTextWindowResult = instance.exports.run_editor_copy_stat_text_window_checks();
  if (statTextWindowResult !== 0) {
    throw new Error('Shared LibZoo stat-data-to-text-window checks failed: ' + statTextWindowResult);
  }
  const statTextWindowPointer = instance.exports.editor_copy_stat_text_window_output_ptr();
  const statTextWindowCount = instance.exports.editor_copy_stat_text_window_output_length();
  const statTextWindow = Array.from(new Int16Array(
    instance.exports.memory.buffer, statTextWindowPointer, statTextWindowCount
  ));
  const expectedStatTextWindow = [
    1, 1, 1, 65, -1,
    2, 2, 1, 65, 1, 66, -1,
    3, 2, 0, 0, -1,
    4, 1, 3, 128, 0, 255, -1,
    5, 1, 50, ...Array(50).fill(65), -1,
    6, 0, -1,
    7, 1, 0, -1,
    8, 1, 50, ...Array(50).fill(65), -1,
    9, 1, 1, 65, -1
  ];
  if (statTextWindow.length !== expectedStatTextWindow.length
      || statTextWindow.some((value, index) => value !== expectedStatTextWindow[index])) {
    throw new Error('Shared LibZoo stat-data-to-text-window state differs: ' + statTextWindow.join(','));
  }
  const textWindowEditResult = instance.exports.run_text_window_edit_checks();
  if (textWindowEditResult !== 0) {
    throw new Error('Shared TextWindowEdit production check failed: ' + textWindowEditResult);
  }
  const textWindowEditPointer = instance.exports.text_window_edit_output_ptr();
  const textWindowEdit = Array.from(new Int16Array(instance.exports.memory.buffer, textWindowEditPointer, 9));
  const expectedTextWindowEdit = [0, 4, 88, 13, 89, 13, 0, 2, 2];
  if (textWindowEdit.some((value, index) => value !== expectedTextWindowEdit[index])) {
    throw new Error('Shared TextWindowEdit line/edit/heap result differs: ' + textWindowEdit.join(','));
  }
  const textWindowEditBranchResult = instance.exports.run_text_window_edit_branch_checks();
  if (textWindowEditBranchResult !== 0) {
    throw new Error('Shared TextWindowEdit branch production check failed: ' + textWindowEditBranchResult);
  }
  const textWindowEditBranchPointer = instance.exports.text_window_edit_branch_output_ptr();
  const textWindowEditBranch = Array.from(new Int16Array(instance.exports.memory.buffer, textWindowEditBranchPointer, 9));
  const expectedTextWindowEditBranch = [0, 2, 79, 13, 0, 0, 0, 3, 3];
  if (textWindowEditBranch.some((value, index) => value !== expectedTextWindowEditBranch[index])) {
    throw new Error('Shared TextWindowEdit branch state/heap result differs: ' + textWindowEditBranch.join(','));
  }
  const textWindowEditTracePointer = instance.exports.text_window_edit_branch_trace_output_ptr();
  const textWindowEditTraceFields = 5 + 4 * (1 + 50);
  const textWindowEditTrace = Array.from(new Int16Array(
    instance.exports.memory.buffer,
    textWindowEditTracePointer,
    23 * textWindowEditTraceFields
  ));
  const expectedTextWindowEditKeys = [205, 210, 88, 210, 8, 211, 203, 13, 208, 209, 205, 205, 200, 65, 208, 201, 209, 203, 13, 200, 8, 25, 27];
  for (let step = 0; step < expectedTextWindowEditKeys.length; step++) {
    if (textWindowEditTrace[step * textWindowEditTraceFields] !== expectedTextWindowEditKeys[step]) {
      throw new Error(`Shared TextWindowEdit checkpoint ${step + 1} has unexpected input byte`);
    }
  }
  const textWindowEditAliasResult = instance.exports.run_text_window_edit_alias_checks();
  if (textWindowEditAliasResult !== 0) {
    throw new Error('Shared TextWindowEdit split/alias production check failed: ' + textWindowEditAliasResult);
  }
  const textWindowEditAliasPointer = instance.exports.text_window_edit_alias_output_ptr();
  const textWindowEditAlias = Array.from(new Int16Array(
    instance.exports.memory.buffer,
    textWindowEditAliasPointer,
    14
  ));
  const expectedTextWindowEditAlias = [2, 1, 0, 1, 2, 65, 66, 2, 65, 66, 3, 67, 68, 69];
  if (textWindowEditAlias.some((value, index) => value !== expectedTextWindowEditAlias[index])) {
    throw new Error('Shared TextWindowEdit split/alias state differs: ' + textWindowEditAlias.join(','));
  }
  const middleAliasResult = instance.exports.run_text_window_edit_middle_alias_checks();
  if (middleAliasResult !== 0) {
    throw new Error('Shared TextWindowEdit middle-line split/alias production check failed: ' + middleAliasResult);
  }
  const middleAliasPointer = instance.exports.text_window_edit_middle_alias_output_ptr();
  const middleAlias = Array.from(new Int16Array(
    instance.exports.memory.buffer,
    middleAliasPointer,
    28
  ));
  const expectedMiddleAlias = [4, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1,
    3, 79, 78, 69, 2, 65, 66, 3, 67, 68, 69, 5, 84, 72, 82, 69, 69];
  if (middleAlias.some((value, index) => value !== expectedMiddleAlias[index])) {
    throw new Error('Shared TextWindowEdit middle-line split/alias state differs: ' + middleAlias.join(','));
  }
  const splitEdgeResult = instance.exports.run_text_window_edit_split_edge_checks();
  if (splitEdgeResult !== 0) {
    throw new Error('Shared TextWindowEdit split-edge production check failed: ' + splitEdgeResult);
  }
  const splitEdgePointer = instance.exports.text_window_edit_split_edge_output_ptr();
  const splitEdge = Array.from(new Int16Array(instance.exports.memory.buffer, splitEdgePointer, 51));
  const expectedSplitEdge = [
    1, 2, 1, 0, 1, 0, 0, 0, 0, 0, 0, 5, 65, 66, 67, 68, 69,
    2, 1, 1, 0, 1, 5, 65, 66, 67, 68, 69, 0, 0, 0, 0, 0, 0,
    3, 2, 1, 0, 1, 5, 65, 66, 67, 68, 69, 0, 0, 0, 0, 0, 0
  ];
  if (splitEdge.some((value, index) => value !== expectedSplitEdge[index])) {
    throw new Error('Shared TextWindowEdit split-edge state differs: ' + splitEdge.join(','));
  }
  const boardInfoResult = instance.exports.run_editor_board_info_checks();
  if (boardInfoResult !== 0) {
    throw new Error('Shared editor board-info production checks failed: ' + boardInfoResult);
  }
  const appendBoardResult = instance.exports.run_editor_append_board_checks();
  if (appendBoardResult !== 0) {
    throw new Error('Shared editor append-board production checks failed: ' + appendBoardResult);
  }
  const boardInfoAppendResult = instance.exports.run_editor_board_info_append_probe();
  if (boardInfoAppendResult !== 0) {
    throw new Error('Shared board-info neighbor-append production checks failed: ' + boardInfoAppendResult);
  }
  const boardInfoAppendPointer = instance.exports.editor_board_info_append_output_ptr();
  const boardInfoAppend = Array.from(new Int32Array(
    instance.exports.memory.buffer, boardInfoAppendPointer, 22));
  const appendedTitle = [65, 80, 80, 69, 78, 68, 69, 68];
  if (boardInfoAppend[0] !== 4 || boardInfoAppend[1] !== 4 || boardInfoAppend[2] !== 4
      || boardInfoAppend[3] !== 4 || boardInfoAppend[4] !== 0 || boardInfoAppend[5] !== 0
      || boardInfoAppend[6] !== 8
      || appendedTitle.some((value, index) => boardInfoAppend[7 + index] !== value)
      || boardInfoAppend[15] !== 255 || boardInfoAppend[18] !== 0 || boardInfoAppend[19] !== 1) {
    throw new Error('Shared board-info neighbor-append state differs: ' + boardInfoAppend.join(','));
  }
  const boardInfoCancelResult = instance.exports.run_editor_board_info_neighbor_cancel_probe();
  if (boardInfoCancelResult !== 0) {
    throw new Error('Shared board-info neighbor-cancel production checks failed: ' + boardInfoCancelResult);
  }
  const boardInfoCancelPointer = instance.exports.editor_board_info_neighbor_cancel_output_ptr();
  const boardInfoCancel = Array.from(new Int32Array(
    instance.exports.memory.buffer, boardInfoCancelPointer, 11));
  const expectedBoardInfoCancel = [2, 1, 3, 0, 3, 0, 1, 1, 1, 0, 0];
  if (boardInfoCancel.some((value, index) => value !== expectedBoardInfoCancel[index])) {
    throw new Error('Shared board-info neighbor-cancel state differs: ' + boardInfoCancel.join(','));
  }
  const clearBoardResult = instance.exports.run_editor_clear_board_checks();
  if (clearBoardResult !== 0) {
    throw new Error('Shared editor clear-board production checks failed: ' + clearBoardResult);
  }
  const switchBoardResult = instance.exports.run_editor_switch_board_checks();
  if (switchBoardResult !== 0) {
    throw new Error('Shared editor switch-board production checks failed: ' + switchBoardResult);
  }
  const boardNameResult = instance.exports.run_editor_get_board_name_checks();
  if (boardNameResult !== 0) {
    throw new Error('Shared editor board-name production checks failed: ' + boardNameResult);
  }
  const boardNamePointer = instance.exports.editor_board_name_output_ptr();
  const boardName = Array.from(new Uint8Array(instance.exports.memory.buffer, boardNamePointer, 26));
  const expectedBoardName = [
    4, 78, 111, 110, 101,
    6, 65, 67, 84, 73, 86, 69,
    5, 66, 79, 65, 82, 68,
    7, 83, 69, 86, 69, 78, 33, 33,
  ];
  if (boardName.some((value, index) => value !== expectedBoardName[index])) {
    throw new Error('Shared editor board-name bytes differ: ' + boardName.join(','));
  }
  const saveChangedResult = instance.exports.run_editor_save_changed_checks();
  if (saveChangedResult !== 0) {
    throw new Error('Shared editor save-changed gate/name checks failed: ' + saveChangedResult);
  }
  const saveChangedPointer = instance.exports.editor_save_changed_output_ptr();
  const saveChanged = Array.from(new Int16Array(instance.exports.memory.buffer, saveChangedPointer, 204));
  const expectedSaveChanged = [];
  const initialName = Array.from(Buffer.from('ABCDEFGHIJKLMNOPQRST'));
  const originalName = Array.from(Buffer.from('ORIGINAL'));
  const savedName = Array.from(Buffer.from('SAVED'));
  for (let mode = 0; mode < 6; mode++) {
    const saveCalled = mode === 2 || mode === 4 || mode === 5;
    const worldSaveCalled = mode === 2;
    const finalName = mode === 2 ? savedName : originalName;
    const worldBytes = [...(mode === 2 ? savedName : originalName), ...initialName.slice(finalName.length)];
    expectedSaveChanged.push(mode, mode === 0 ? 0 : 1, saveCalled ? 1 : 0, worldSaveCalled ? 1 : 0,
      finalName.length, ...worldBytes, finalName.length, ...finalName, ...new Array(8 - finalName.length).fill(0));
  }
  if (saveChanged.some((value, index) => value !== expectedSaveChanged[index])) {
    throw new Error('Shared editor save-changed state differs: ' + saveChanged.join(','));
  }
  console.log('Shared LibZoo editor checks pass: four flood-fill maps, pattern/player/tile paste, direct set/copy/paste, copied-stat script deep-copy behavior, Tiger parameter/default updates, Duplicator parameter/direction caching, Passage board-parameter/default caching, Scroll program-text replacement, MAX_STAT refusal, shallow legacy clipboard aliasing, CP437 board-info updates, append/clear mutation paths, shared BoardChange same/other/invalid-positive routes, board-name lookups, and EditorAskSaveChanged/GameWorldSave empty-filename refusal before WorldSave.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
