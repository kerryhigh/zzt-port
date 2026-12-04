const fs = require('node:fs');

const [pascalPath, pascalMissingPath, pascalMissingDiagnosticPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !pascalMissingPath || !pascalMissingDiagnosticPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-help-file.js EDHLP.OUT EDHLMIS.OUT EDHLMDG.OUT window_file.wasm');
}

(async () => {
  const expected = fs.readFileSync(pascalPath);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const {exports} = await WebAssembly.instantiate(module, {});
  const result = exports.run_editor_help_file_workflow_checks();
  if (result !== 0) throw new Error(`Shared EditorEditHelpFile route returned ${result}`);
  const length = exports.editor_help_file_workflow_output_len();
  const actual = Buffer.from(new Uint8Array(exports.memory.buffer,
    exports.editor_help_file_workflow_output_ptr(), length));
  if (expected.length !== actual.length) {
    throw new Error(`EditorEditHelpFile saved-byte count differs: Pascal ${expected.length}, production ${actual.length}`);
  }
  for (let i = 0; i < expected.length; i++) {
    if (expected[i] !== actual[i]) {
      throw new Error(`EditorEditHelpFile first saved-byte divergence at byte ${i + 1}: Pascal ${expected[i]}, production ${actual[i]}`);
    }
  }
  if (exports.editor_help_file_workflow_read_opens() !== 1 ||
      exports.editor_help_file_workflow_write_opens() !== 1 ||
      exports.editor_help_file_workflow_path_failures() !== 0 ||
      exports.editor_help_file_workflow_mode_failures() !== 0) {
    throw new Error('Shared help-file route used an unexpected filename, open count, or file mode');
  }
  console.log(`Direct compiled-Pascal EditorEditHelpFile versus shared LibZoo: ${expected.length}/${expected.length} saved bytes match; one external read and one write used TEST.HLP.`);

  const expectedMissing = fs.readFileSync(pascalMissingPath);
  const missingResult = exports.run_editor_help_file_missing_checks();
  if (missingResult !== 0) throw new Error(`Shared missing-file EditorEditHelpFile route returned ${missingResult}`);
  const missingLength = exports.editor_help_file_missing_output_len();
  const actualMissing = Buffer.from(new Uint8Array(exports.memory.buffer,
    exports.editor_help_file_missing_output_ptr(), missingLength));
  if (expectedMissing.length !== actualMissing.length) {
    throw new Error(`Missing-file saved-byte count differs: Pascal ${expectedMissing.length}, production ${actualMissing.length}`);
  }
  for (let i = 0; i < expectedMissing.length; i++) {
    if (expectedMissing[i] !== actualMissing[i]) {
      throw new Error(`Missing-file first saved-byte divergence at byte ${i + 1}: Pascal ${expectedMissing[i]}, production ${actualMissing[i]}`);
    }
  }
  const diagnosticLines = fs.readFileSync(pascalMissingDiagnosticPath, 'ascii')
    .split(/\r?\n/).filter(Boolean);
  const expectedDiagnostic = [
    '0 0 0 2 103 -1',
    '88 1 2 1 1 1 88',
    '27 1 2 1 1 1 88',
  ];
  if (diagnosticLines.length !== expectedDiagnostic.length ||
      diagnosticLines.some((line, index) => line !== expectedDiagnostic[index])) {
    throw new Error(`Direct Pascal missing-file diagnostic differed: ${diagnosticLines.join(' | ')}`);
  }
  if (exports.editor_help_file_missing_open_result() !== 0 ||
      exports.editor_help_file_missing_read_opens() !== 1 ||
      exports.editor_help_file_missing_write_opens() !== 1 ||
      exports.editor_help_file_missing_path_failures() !== 0 ||
      exports.editor_help_file_missing_mode_failures() !== 0) {
    throw new Error('Missing-file path did not continue from an empty window with the expected filename, opens, and modes');
  }
  console.log('Direct compiled-Pascal EditorEditHelpFile missing-file route versus shared LibZoo: the X/Escape edit tape, pending IOResult 103, empty Rewrite output, and one-shot error consumption match (0 saved bytes).');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
