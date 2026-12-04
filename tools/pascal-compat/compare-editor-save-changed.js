const fs = require('node:fs');

const [oraclePath, wasmPath] = process.argv.slice(2);
if (!oraclePath || !wasmPath) {
  throw new Error('Usage: node compare-editor-save-changed.js EDSAVE.OUT editor_flood_fill.wasm');
}

const oracle = fs.readFileSync(oraclePath, 'utf8').trim().split(/\r?\n/)
  .map((line) => line.trim().split(/\s+/).map(Number));
if (oracle.length !== 6 || oracle.some((row) => row.length !== 34 || row.some((n) => !Number.isInteger(n)))) {
  throw new Error(`Pascal EditorAskSaveChanged capture has an unexpected shape: ${oracle.map((r) => r.length).join(',')}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_editor_save_changed_checks();
  if (result !== 0) throw new Error(`Shared editor save-changed checks failed: ${result}`);
  const pointer = instance.exports.editor_save_changed_output_ptr();
  const actual = Array.from(new Int16Array(instance.exports.memory.buffer, pointer, 204));
  const expected = oracle.flat();
  const mismatch = actual.findIndex((value, index) => value !== expected[index]);
  if (mismatch !== -1) {
    const row = Math.floor(mismatch / 34);
    const column = mismatch % 34;
    throw new Error(`Pascal/shared EditorAskSaveChanged differs at mode ${row}, field ${column}: Pascal=${expected[mismatch]}, production=${actual[mismatch]}`);
  }
  console.log('Direct Pascal EditorAskSaveChanged/GameWorldSave comparison passed: 6/6 controlled routes, 204/204 captured fields, including empty filename refusal before WorldSave; the accepted named route also exercises the original WorldSave body.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
