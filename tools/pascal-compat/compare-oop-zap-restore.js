const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-zap-restore.js OOPZR.OUT oop_label.wasm');
}

const source = "#ZAP FOO\r#IDLE\r:FOO\r:FOO\r'FOO\r#RESTORE FOO\r#IDLE\r#END\r";
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const expectedRowLength = 1 + 3 + Buffer.byteLength(source, 'ascii');
if (lines.length !== 2) throw new Error(`Expected 2 Pascal #ZAP/#RESTORE checkpoints, found ${lines.length}`);
const expected = lines.flatMap((line, row) => {
  const fields = line.trim().split(/\s+/).map(Number);
  if (fields.length !== expectedRowLength || fields[0] !== row + 1) {
    throw new Error(`Malformed Pascal #ZAP/#RESTORE checkpoint ${row + 1}: expected ${expectedRowLength} fields, received ${fields.length}`);
  }
  return fields;
});
const expectedLength = 2 * expectedRowLength;
if (expected.length !== expectedLength) {
  throw new Error(`Malformed Pascal #ZAP/#RESTORE capture: expected ${expectedLength} fields, received ${expected.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = instance.exports.run_oop_zap_restore_checks();
  if (result !== 0) throw new Error(`Production #ZAP/#RESTORE check returned ${result}`);
  const pointer = instance.exports.oop_zap_restore_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, pointer, expectedLength);
  for (let field = 0; field < expectedLength; field++) {
    if (production[field] !== expected[field]) {
      throw new Error(`#ZAP/#RESTORE field ${field + 1} differs: production ${production[field]}, Pascal ${expected[field]}`);
    }
  }
  console.log(`Turbo Pascal versus production #ZAP/#RESTORE: 2 execution checkpoints and ${expectedLength}/${expectedLength} position, stat, and object-code fields matched.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
