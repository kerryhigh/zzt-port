const fs = require('node:fs');

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) throw new Error('Usage: node stat-add-oom-smoke.js stat_add_oom.wasm');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_stat_add_oom_checks();
  const pointer = instance.exports.stat_add_oom_results_ptr() >>> 0;
  const fields = Array.from(new Int32Array(instance.exports.memory.buffer, pointer, 21));
  const expected = [1, 1, 255, -1, 0, 0x35, 20, 10, 1, 0, 0x35, 0, 2, 255, 1, 255, 1, 0, 0x35, 2, 1];
  if (status !== 0 || fields.some((value, index) => value !== expected[index])) {
    throw new Error(`AddStat allocation-failure state differs: ${JSON.stringify({ status, fields, expected })}`);
  }
  process.stdout.write('AddStat OOM regression passed: terminal NOMEM latched after the partial stat append; both target tiles remain unchanged and later AddStat attempts stop.\n');
})().catch((error) => {
  process.stderr.write(`${error.stack || error}\n`);
  process.exitCode = 1;
});
