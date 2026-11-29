const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-default-element-callbacks.js DEFCB.OUT oop_movement.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (rows.length !== 1) {
  throw new Error(`Turbo Pascal default callback probe should contain one row; got ${rows.length}`);
}

const expected = rows[0].trim().split(/\s+/).map(Number);
const pinned = [63, 7, -5, 123, 73, 178, 0];
if (expected.length !== pinned.length || expected.some((value, index) => value !== pinned[index])) {
  throw new Error(`DEFCB.OUT differs from pinned direct-Pascal values: ${rows[0]}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_default_element_callback_capture_checks();
  if (status !== 0) throw new Error(`Production default callback capture returned ${status}`);

  const pointer = instance.exports.default_element_callback_output_ptr();
  const view = new DataView(instance.exports.memory.buffer);
  const fields = expected.map((value, index) => {
    const actual = view.getInt16(pointer + index * 2, true);
    if (actual !== value) {
      throw new Error(`Default element callback field ${index + 1} differs: production ${actual}, Turbo Pascal ${value}`);
    }
    return actual;
  });

  console.log(`Turbo Pascal versus production default element callbacks match: draw='?' (${fields[0]}), touch deltas unchanged (${fields[1]}, ${fields[2]}), tick and state canaries unchanged, Empty HasDrawProc=false.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
