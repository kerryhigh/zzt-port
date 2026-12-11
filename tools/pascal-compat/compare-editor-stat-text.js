const fs = require('node:fs');
const path = require('node:path');

const [pascalPath, wasmPath, mode = 'baseline'] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-stat-text.js EDTEXT.OUT editor_flood_fill.wasm');
}

const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== 1) throw new Error(`Expected one Pascal stat-text row, found ${lines.length}`);
const pascal = lines[0].trim().split(/\s+/).map(Number);
const branchRoute = mode === 'branches';
const expectedPascal = branchRoute ? [2, 79, 13] : [4, 88, 13, 89, 13];
const expectedStatText = [4, 88, 13, 89, 13];
if (pascal.length !== expectedPascal.length || pascal.some((value, index) => value !== expectedPascal[index])) {
  throw new Error(`Pascal Scroll text serialization/input-tape result differs from expected values: ${pascal.join(',')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {
    env: new Proxy({}, {get: () => () => 0})
  });
  const result = exports.run_editor_update_stat_text_checks();
  if (result !== 0) throw new Error(`Production shared stat-text update self-check returned ${result}`);
  const pointer = exports.editor_update_stat_text_output_ptr();
  const production = Array.from(new Int16Array(exports.memory.buffer, pointer, 6));
  const expectedProduction = [0, ...expectedStatText];
  if (production.some((value, index) => value !== expectedProduction[index])) {
    throw new Error(`Pascal/production Scroll text bytes differ: Pascal ${pascal.join(',')}, production ${production.join(',')}`);
  }
  const editResult = branchRoute
    ? exports.run_text_window_edit_branch_checks()
    : exports.run_text_window_edit_checks();
  if (editResult !== 0) throw new Error(`Production shared TextWindowEdit check returned ${editResult}`);
  const editPointer = branchRoute
    ? exports.text_window_edit_branch_output_ptr()
    : exports.text_window_edit_output_ptr();
  const edit = Array.from(new Int16Array(exports.memory.buffer, editPointer, 9));
  const expectedEdit = [0, ...expectedPascal];
  const allocationCount = branchRoute ? 3 : 2;
  if (edit.slice(0, expectedEdit.length).some((value, index) => value !== expectedEdit[index])
      || edit[6] !== 0 || edit[7] !== allocationCount || edit[8] !== allocationCount) {
    throw new Error(`Pascal/production Scroll TextWindowEdit result differs: Pascal ${pascal.join(',')}, production ${edit.join(',')}`);
  }
  console.log('Direct Turbo Pascal EditorLoop versus shared LibZoo Scroll text update: 5/5 length/byte fields match.');
  console.log(`Direct Turbo Pascal EditorLoop versus shared TextWindowEdit ${branchRoute ? 'branch tape' : 'baseline tape'}: ${expectedPascal.length}/${expectedPascal.length} final length/byte fields match; production line-record allocation/release regression: ${allocationCount}/${allocationCount} each.`);
  if (branchRoute) {
    const tracePath = path.join(path.dirname(pascalPath), 'EDTKEYS.OUT');
    const traceLines = fs.readFileSync(tracePath, 'ascii').trim().split(/\r?\n/);
    const checkpointCount = Number(traceLines[0]);
    const traceFields = 5 + 4 * (1 + 50);
    if (!Number.isInteger(checkpointCount) || checkpointCount !== 23 || traceLines.length !== checkpointCount + 1) {
      throw new Error(`Direct Pascal TextWindowEdit key trace has unexpected checkpoint count or rows: ${traceLines.length - 1}`);
    }
    const directTrace = traceLines.slice(1).flatMap((line, step) => {
      const row = line.trim().split(/\s+/).map(Number);
      if (row.length !== traceFields || row.some((value) => !Number.isInteger(value))) {
        throw new Error(`Direct Pascal key checkpoint ${step + 1} has ${row.length} fields; expected ${traceFields}`);
      }
      return row;
    });
    const tracePointer = exports.text_window_edit_branch_trace_output_ptr();
    const productionTrace = Array.from(new Int16Array(exports.memory.buffer, tracePointer, checkpointCount * traceFields));
    const firstDifference = directTrace.findIndex((value, index) => value !== productionTrace[index]);
    if (firstDifference >= 0) {
      const step = Math.floor(firstDifference / traceFields) + 1;
      const field = firstDifference % traceFields;
      throw new Error(`Pascal/shared TextWindowEdit first divergence at key checkpoint ${step}, state field ${field}: Pascal ${directTrace[firstDifference]}, production ${productionTrace[firstDifference]}`);
    }
    console.log(`Direct Turbo Pascal/shared TextWindowEdit branch trace: ${checkpointCount}/${checkpointCount} per-key checkpoints and ${directTrace.length}/${directTrace.length} cursor/mode/document fields match.`);

    const aliasPath = path.join(path.dirname(pascalPath), 'EDTALIAS.OUT');
    const aliasLine = fs.readFileSync(aliasPath, 'ascii').trim();
    const directAlias = aliasLine.split(/\s+/).map(Number);
    const expectedAlias = [2, 1, 0, 1, 2, 65, 66, 2, 65, 66, 3, 67, 68, 69];
    if (directAlias.length !== expectedAlias.length
        || directAlias.some((value, index) => value !== expectedAlias[index])) {
      throw new Error(`Direct Pascal TextWindowEdit split/alias output differs: ${directAlias.join(',')}`);
    }
    const aliasResult = exports.run_text_window_edit_alias_checks();
    if (aliasResult !== 0) throw new Error(`Shared TextWindowEdit split/alias check returned ${aliasResult}`);
    const aliasPointer = exports.text_window_edit_alias_output_ptr();
    const productionAlias = Array.from(new Int16Array(exports.memory.buffer, aliasPointer, expectedAlias.length));
    const aliasDifference = directAlias.findIndex((value, index) => value !== productionAlias[index]);
    if (aliasDifference >= 0) {
      throw new Error(`Pascal/shared TextWindowEdit first divergence at split/alias field ${aliasDifference + 1}: Pascal ${directAlias[aliasDifference]}, production ${productionAlias[aliasDifference]}`);
    }
    console.log(`Direct Turbo Pascal/shared TextWindowEdit Enter split: ${directAlias.length}/${directAlias.length} line, alias-identity, and exposed-byte fields match.`);

    const middleAliasPath = path.join(path.dirname(pascalPath), 'EDTMID.OUT');
    const middleAliasLine = fs.readFileSync(middleAliasPath, 'ascii').trim();
    const directMiddleAlias = middleAliasLine.split(/\s+/).map(Number);
    const expectedMiddleAlias = [4, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1,
      3, 79, 78, 69, 2, 65, 66, 3, 67, 68, 69, 5, 84, 72, 82, 69, 69];
    if (directMiddleAlias.length !== expectedMiddleAlias.length
        || directMiddleAlias.some((value, index) => value !== expectedMiddleAlias[index])) {
      throw new Error(`Direct Pascal TextWindowEdit middle-line split/alias output differs: ${directMiddleAlias.join(',')}`);
    }
    const middleAliasResult = exports.run_text_window_edit_middle_alias_checks();
    if (middleAliasResult !== 0) {
      throw new Error(`Shared TextWindowEdit middle-line split/alias check returned ${middleAliasResult}`);
    }
    const middleAliasPointer = exports.text_window_edit_middle_alias_output_ptr();
    const productionMiddleAlias = Array.from(new Int16Array(
      exports.memory.buffer,
      middleAliasPointer,
      expectedMiddleAlias.length
    ));
    const middleAliasDifference = directMiddleAlias.findIndex(
      (value, index) => value !== productionMiddleAlias[index]
    );
    if (middleAliasDifference >= 0) {
      throw new Error(`Pascal/shared TextWindowEdit middle split first divergence at field ${middleAliasDifference + 1}: Pascal ${directMiddleAlias[middleAliasDifference]}, production ${productionMiddleAlias[middleAliasDifference]}`);
    }
    console.log(`Direct Turbo Pascal/shared TextWindowEdit middle-line split: ${directMiddleAlias.length}/${directMiddleAlias.length} shifted allocation-identity and line-byte fields match.`);

    const splitEdgePath = path.join(path.dirname(pascalPath), 'EDTEDGE.OUT');
    const splitEdgeLines = fs.readFileSync(splitEdgePath, 'ascii').trim().split(/\r?\n/);
    const expectedSplitEdges = [
      [1, 2, 1, 0, 1, 0, 0, 0, 0, 0, 0, 5, 65, 66, 67, 68, 69],
      [2, 1, 1, 0, 1, 5, 65, 66, 67, 68, 69, 0, 0, 0, 0, 0, 0],
      [3, 2, 1, 0, 1, 5, 65, 66, 67, 68, 69, 0, 0, 0, 0, 0, 0]
    ];
    if (splitEdgeLines.length !== expectedSplitEdges.length) {
      throw new Error(`Direct Pascal TextWindowEdit split-edge output has ${splitEdgeLines.length} rows; expected ${expectedSplitEdges.length}`);
    }
    const directSplitEdges = splitEdgeLines.flatMap((line, row) => {
      const values = line.trim().split(/\s+/).map(Number);
      if (values.length !== expectedSplitEdges[row].length
          || values.some((value, index) => value !== expectedSplitEdges[row][index])) {
        throw new Error(`Direct Pascal TextWindowEdit split-edge case ${row + 1} differs: ${values.join(',')}`);
      }
      return values;
    });
    const splitEdgeResult = exports.run_text_window_edit_split_edge_checks();
    if (splitEdgeResult !== 0) {
      throw new Error(`Shared TextWindowEdit split-edge check returned ${splitEdgeResult}`);
    }
    const splitEdgePointer = exports.text_window_edit_split_edge_output_ptr();
    const productionSplitEdges = Array.from(new Int16Array(
      exports.memory.buffer,
      splitEdgePointer,
      directSplitEdges.length
    ));
    const splitEdgeDifference = directSplitEdges.findIndex(
      (value, index) => value !== productionSplitEdges[index]
    );
    if (splitEdgeDifference >= 0) {
      const row = Math.floor(splitEdgeDifference / expectedSplitEdges[0].length) + 1;
      const field = splitEdgeDifference % expectedSplitEdges[0].length + 1;
      throw new Error(`Pascal/shared TextWindowEdit split-edge first divergence at case ${row}, field ${field}: Pascal ${directSplitEdges[splitEdgeDifference]}, production ${productionSplitEdges[splitEdgeDifference]}`);
    }
    console.log(`Direct Turbo Pascal/shared TextWindowEdit split at line start/end and repeated end: ${directSplitEdges.length}/${directSplitEdges.length} final alias and content fields match; Escape removes one empty trailing line.`);
  }
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
