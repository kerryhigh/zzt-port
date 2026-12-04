const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-editor-help-file.js EDHLP.OUT window_file.wasm');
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
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
