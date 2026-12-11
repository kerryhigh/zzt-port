const fs = require('node:fs');

(async () => {
  if (!process.argv[2]) throw new Error('Expected a window-file WASM module path');
  const module = await WebAssembly.compile(fs.readFileSync(process.argv[2]));
  const instance = await WebAssembly.instantiate(module, {});
  const result = instance.exports.run_window_file_checks();
  if (result !== 0) throw new Error(`Window-file capture returned ${result}`);
  const pathFailures = instance.exports.window_file_path_failures();
  if (pathFailures !== 0) throw new Error(`Window-file path normalization had ${pathFailures} mismatch(es)`);

  const resourceResult = instance.exports.run_window_resource_file_checks();
  if (resourceResult !== 0) throw new Error(`Resource-data window capture returned ${resourceResult}`);
  const resourceLength = instance.exports.window_resource_file_output_len();
  const resourceOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_file_output_ptr(), resourceLength);
  const expectedResourceOutput = Uint8Array.from([
    0, 3, 0, 2, 0, 6, 83, 69, 67, 79, 78, 68, 0, 0
  ]);
  if (resourceLength !== expectedResourceOutput.length ||
      resourceOutput.some((byte, index) => byte !== expectedResourceOutput[index])) {
    throw new Error(`Resource-data output differs: ${Array.from(resourceOutput).join(',')}`);
  }
  if (instance.exports.window_resource_file_open_count() !== 2 ||
      instance.exports.window_resource_file_path_failures() !== 0 ||
      instance.exports.window_resource_file_open_result() !== 1 ||
      instance.exports.window_resource_file_io_result() !== 0 ||
      instance.exports.window_resource_file_entry_count() !== 2) {
    throw new Error('Resource-data lookup did not load the cached header and matching resource entry');
  }
  console.log('Shared TextWindowOpenFile: ZZT.DAT header, case-insensitive lookup, last duplicate entry, blank line, and retained @ terminator match the captured route.');

  const precedenceResult = instance.exports.run_window_resource_precedence_checks();
  if (precedenceResult !== 0) throw new Error(`Resource-data precedence capture returned ${precedenceResult}`);
  const precedenceLength = instance.exports.window_resource_precedence_output_len();
  const precedenceOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_precedence_output_ptr(), precedenceLength);
  const expectedPrecedenceOutput = Uint8Array.from([
    0, 3, 0, 2, 0, 6, 83, 69, 67, 79, 78, 68, 0, 0,
    1, 1, 0, 2, 0, 8, 69, 88, 84, 69, 82, 78, 65, 76,
    2, 1, 0, 2, 0, 8, 70, 65, 76, 76, 66, 65, 67, 75
  ]);
  if (precedenceLength !== expectedPrecedenceOutput.length ||
      precedenceOutput.some((byte, index) => byte !== expectedPrecedenceOutput[index])) {
    throw new Error(`Resource-data precedence output differs: ${Array.from(precedenceOutput).join(',')}`);
  }
  if (instance.exports.window_resource_precedence_resource_open_count() !== 2 ||
      instance.exports.window_resource_precedence_external_open_count() !== 2 ||
      instance.exports.window_resource_precedence_path_failures() !== 0 ||
      instance.exports.window_resource_precedence_open_result() !== 1 ||
      instance.exports.window_resource_precedence_io_result() !== 0 ||
      instance.exports.window_resource_precedence_entry_count() !== 2) {
    throw new Error('Resource-data precedence routes opened unexpected files or left an IOResult');
  }
  console.log('Shared TextWindowOpenFile: last embedded duplicate wins; * forces the matching external file; an unmatched resource name falls back to an external file.');

  const truncatedHeaderResult = instance.exports.run_window_resource_truncated_header_checks();
  if (truncatedHeaderResult !== 0) {
    throw new Error(`Truncated resource-header capture returned ${truncatedHeaderResult}`);
  }
  const truncatedHeaderLength = instance.exports.window_resource_truncated_header_output_len();
  const truncatedHeaderOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_header_output_ptr(), truncatedHeaderLength);
  const expectedTruncatedHeaderOutput = Uint8Array.from([
    1, 0, 0xFF, 0xFF, 0, 0, 8, 69, 88, 84, 69, 82, 78, 65, 76
  ]);
  if (truncatedHeaderLength !== expectedTruncatedHeaderOutput.length ||
      truncatedHeaderOutput.some((byte, index) => byte !== expectedTruncatedHeaderOutput[index])) {
    throw new Error(`Truncated resource-header output differs: ${Array.from(truncatedHeaderOutput).join(',')}`);
  }
  if (instance.exports.window_resource_truncated_header_resource_open_count() !== 1 ||
      instance.exports.window_resource_truncated_header_external_open_count() !== 1 ||
      instance.exports.window_resource_truncated_header_path_failures() !== 0 ||
      instance.exports.window_resource_truncated_header_open_result() !== 1 ||
      instance.exports.window_resource_truncated_header_io_result() !== 0 ||
      instance.exports.window_resource_truncated_header_entry_count() !== -1) {
    throw new Error('Truncated resource-header fallback or final IOResult differs');
  }
  console.log('Shared TextWindowOpenFile: one-byte ZZT.DAT header sets EntryCount=-1 and falls back to TRUNC.HLP with IOResult=0.');

  const truncatedRecordResult = instance.exports.run_window_resource_truncated_record_checks();
  if (truncatedRecordResult !== 0) {
    throw new Error(`Truncated resource-record capture returned ${truncatedRecordResult}`);
  }
  const truncatedRecordLength = instance.exports.window_resource_truncated_record_output_len();
  const truncatedRecordOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_record_output_ptr(), truncatedRecordLength);
  const expectedTruncatedRecordOutput = Uint8Array.from([1, 0, 1, 0, 0, 0, 5, 65, 66]);
  if (truncatedRecordLength !== expectedTruncatedRecordOutput.length ||
      truncatedRecordOutput.some((byte, index) => byte !== expectedTruncatedRecordOutput[index])) {
    throw new Error(`Truncated resource-record output differs: ${Array.from(truncatedRecordOutput).join(',')}`);
  }
  if (instance.exports.window_resource_truncated_record_resource_open_count() !== 2 ||
      instance.exports.window_resource_truncated_record_external_open_count() !== 0 ||
      instance.exports.window_resource_truncated_record_path_failures() !== 0 ||
      instance.exports.window_resource_truncated_record_open_result() !== 1 ||
      instance.exports.window_resource_truncated_record_io_result() !== 0 ||
      instance.exports.window_resource_truncated_record_entry_count() !== 1) {
    throw new Error('Truncated resource-record lookup, retained length, or post-read IOResult differs');
  }
  console.log('Shared TextWindowOpenFile: truncated resource payload preserves the Pascal length byte and defined prefix; unavailable tail bytes use defined zero fill.');

  const truncatedMatrixResult = instance.exports.run_window_resource_truncated_record_matrix_checks();
  if (truncatedMatrixResult !== 0) {
    throw new Error(`Truncated resource-record matrix returned ${truncatedMatrixResult}`);
  }
  const truncatedMatrixLength = instance.exports.window_resource_truncated_matrix_output_len();
  const truncatedMatrixOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_truncated_matrix_output_ptr(), truncatedMatrixLength);
  const expectedTruncatedMatrixOutput = Uint8Array.from([
    0,1,0,1,0,0,0,5,
    1,1,0,1,0,0,0,5,65,
    2,1,0,1,0,0,0,5,65,66,
    3,1,0,1,0,0,0,5,65,66,67,
    4,1,0,1,0,0,0,5,65,66,67,68
  ]);
  if (truncatedMatrixLength !== expectedTruncatedMatrixOutput.length ||
      truncatedMatrixOutput.some((byte, index) => byte !== expectedTruncatedMatrixOutput[index])) {
    throw new Error(`Truncated resource-record matrix differs: ${Array.from(truncatedMatrixOutput).join(',')}`);
  }
  console.log('Shared TextWindowOpenFile: zero through four available resource payload bytes preserve the declared five-byte line and captured prefix.');

  const offsetPastEofResult = instance.exports.run_window_resource_offset_past_eof_checks();
  if (offsetPastEofResult !== 0) {
    throw new Error(`Resource-offset-past-EOF capture returned ${offsetPastEofResult}`);
  }
  const offsetPastEofLength = instance.exports.window_resource_offset_past_eof_output_len();
  const offsetPastEofOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_offset_past_eof_output_ptr(), offsetPastEofLength);
  const expectedOffsetPastEofOutput = Uint8Array.from([1, 1, 0, 1, 0, 0, 0]);
  if (offsetPastEofLength !== expectedOffsetPastEofOutput.length ||
      offsetPastEofOutput.some((byte, index) => byte !== expectedOffsetPastEofOutput[index])) {
    throw new Error(`Resource-offset-past-EOF output differs: ${Array.from(offsetPastEofOutput).join(',')}`);
  }
  console.log('Shared TextWindowOpenFile: an out-of-file resource offset preserves the Pascal line allocation and open result.');

  const offsetAtEofResult = instance.exports.run_window_resource_offset_at_eof_checks();
  if (offsetAtEofResult !== 0) {
    throw new Error(`Resource-offset-at-EOF capture returned ${offsetAtEofResult}`);
  }
  const offsetAtEofLength = instance.exports.window_resource_offset_at_eof_output_len();
  const offsetAtEofOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_resource_offset_at_eof_output_ptr(), offsetAtEofLength);
  const expectedOffsetAtEofOutput = Uint8Array.from([1, 1, 0, 1, 0, 0, 0]);
  if (offsetAtEofLength !== expectedOffsetAtEofOutput.length ||
      offsetAtEofOutput.some((byte, index) => byte !== expectedOffsetAtEofOutput[index])) {
    throw new Error(`Resource-offset-at-EOF output differs: ${Array.from(offsetAtEofOutput).join(',')}`);
  }
  console.log('Shared TextWindowOpenFile: a resource offset exactly at EOF produces the Pascal line allocation and open result.');

  const length = instance.exports.window_file_output_len();
  if (length <= 0) throw new Error('Window-file capture produced no bytes');
  const output = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_file_output_ptr(), length);
  const openResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_results_ptr(), 11);
  const openIoResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_io_results_ptr(), 11);
  const openIoClearedResults = new Int32Array(instance.exports.memory.buffer,
    instance.exports.window_file_open_io_cleared_results_ptr(), 11);
  let offset = 0;
  let cases = 0;
  while (offset < output.length) {
    if (offset + 3 > output.length) throw new Error('Truncated window-file case header');
    const caseId = output[offset];
    const lineCount = output[offset + 1] | (output[offset + 2] << 8);
    const expectedOpenResult = lineCount > 0 ? 1 : 0;
    if (caseId !== cases || openResults[caseId] !== expectedOpenResult) {
      throw new Error(`Window-file open result for case ${caseId} was ${openResults[caseId]}; expected ${expectedOpenResult} from line count ${lineCount}`);
    }
    const expectedIoResult = caseId === 10 ? 103 : 0;
    if (openIoResults[caseId] !== expectedIoResult || openIoClearedResults[caseId] !== 0) {
      throw new Error(`Window-file IOResult for case ${caseId} was ${openIoResults[caseId]} then ${openIoClearedResults[caseId]}; expected ${expectedIoResult} then 0`);
    }
    offset += 3;
    for (let line = 0; line < lineCount; line++) {
      if (offset >= output.length) throw new Error('Truncated window-file line length');
      const lineLength = output[offset++];
      if (offset + lineLength > output.length) throw new Error('Truncated window-file line data');
      offset += lineLength;
    }
    cases++;
  }
  if (cases !== 11) throw new Error(`Captured ${cases} window-file routes; expected 11`);

  const saveResult = instance.exports.run_window_save_file_checks();
  if (saveResult !== 0) throw new Error(`Window-save capture returned ${saveResult}`);
  if (instance.exports.window_save_file_path_failures() !== 0 ||
      instance.exports.window_save_file_mode_failures() !== 0) {
    throw new Error('Window-save capture used an unexpected path or file mode');
  }
  const saveLength = instance.exports.window_save_file_output_len();
  const saveOutput = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.window_save_file_output_ptr(), saveLength);
  let saveOffset = 0;
  let saveCases = 0;
  while (saveOffset < saveOutput.length) {
    if (saveOffset + 4 > saveOutput.length) throw new Error('Truncated window-save case header');
    const caseId = saveOutput[saveOffset++];
    const success = saveOutput[saveOffset++];
    const fileLength = saveOutput[saveOffset] | (saveOutput[saveOffset + 1] << 8);
    saveOffset += 2;
    const expectedSuccess = caseId === 6 ? 0 : 1;
    if (caseId !== saveCases || success !== expectedSuccess || saveOffset + fileLength > saveOutput.length) {
      throw new Error(`Window-save case ${caseId} returned success=${success} or malformed output`);
    }
    saveOffset += fileLength;
    saveCases++;
  }
  if (saveCases !== 7) throw new Error(`Captured ${saveCases} window-save cases; expected 7`);
  const helpWorkflowResult = instance.exports.run_editor_help_file_workflow_checks();
  if (helpWorkflowResult !== 0) throw new Error(`Editor help-file workflow returned ${helpWorkflowResult}`);
  const helpLength = instance.exports.editor_help_file_workflow_output_len();
  const helpBytes = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.editor_help_file_workflow_output_ptr(), helpLength);
  const expectedHelp = [0x58, 0x41, 0x5A, 0x0D, 0x0A];
  if (helpLength !== expectedHelp.length || helpBytes.some((value, index) => value !== expectedHelp[index])) {
    throw new Error(`Shared editor help-file edit/save bytes differ: ${Array.from(helpBytes).join(',')}`);
  }
  if (instance.exports.editor_help_file_workflow_read_opens() !== 1 ||
      instance.exports.editor_help_file_workflow_write_opens() !== 1 ||
      instance.exports.editor_help_file_workflow_path_failures() !== 0 ||
      instance.exports.editor_help_file_workflow_mode_failures() !== 0) {
    throw new Error('Shared editor help-file workflow used an unexpected path, open count, or mode');
  }
  console.log('Shared EditorEditHelpFile semantics: external HLP load, text insertion, and CRLF save match the selected path.');
  const missingResult = instance.exports.run_editor_help_file_missing_checks();
  if (missingResult !== 0) throw new Error(`Missing editor help-file workflow returned ${missingResult}`);
  const missingLength = instance.exports.editor_help_file_missing_output_len();
  const missingBytes = new Uint8Array(instance.exports.memory.buffer,
    instance.exports.editor_help_file_missing_output_ptr(), missingLength);
  if (missingLength !== 0 || missingBytes.length !== 0) {
    throw new Error(`Shared missing-help-file edit/save bytes differ: ${Array.from(missingBytes).join(',')}`);
  }
  if (instance.exports.editor_help_file_missing_open_result() !== 0 ||
      instance.exports.editor_help_file_missing_pending_io_result() !== 103 ||
      instance.exports.editor_help_file_missing_save_result() !== 0 ||
      instance.exports.editor_help_file_missing_io_result_after_save() !== 0 ||
      instance.exports.editor_help_file_missing_read_opens() !== 1 ||
      instance.exports.editor_help_file_missing_write_opens() !== 1 ||
      instance.exports.editor_help_file_missing_path_failures() !== 0 ||
      instance.exports.editor_help_file_missing_mode_failures() !== 0) {
    throw new Error('Missing help-file route did not continue from an empty window with the expected path and modes');
  }
  console.log('Shared EditorEditHelpFile missing-file path: Pascal IOResult 103 survives the editable empty window; Rewrite truncates but emits no line, then consumes the error.');
  console.log(`Shared LibZoo text-file smoke: ${cases} load paths/line captures and ${saveCases} save routes completed`);
})().catch(error => { console.error(error); process.exitCode = 99; });
