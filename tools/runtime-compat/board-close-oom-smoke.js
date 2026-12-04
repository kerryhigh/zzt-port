const fs = require('node:fs');

const [wasmPath] = process.argv.slice(2);
if (!wasmPath) throw new Error('Usage: node board-close-oom-smoke.js board_close_oom.wasm');

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {});
  const status = instance.exports.run_board_close_oom_checks();
  const pointer = instance.exports.board_close_oom_results_ptr() >>> 0;
  const fields = Array.from(new Int32Array(instance.exports.memory.buffer, pointer, 9));
  const [result, hasBoardData, oldLength, requestedBytes, frees, boardId, bytesWritten, firstByte, lastByte] = fields;
  if (status !== 0 || result !== -1 || hasBoardData !== 0 || oldLength !== 123
      || requestedBytes <= oldLength || frees !== 1 || boardId !== 1
      || bytesWritten !== 0 || firstByte !== 0xA5 || lastByte !== 0xA5) {
    throw new Error(`BoardClose allocation-failure result differs: ${JSON.stringify({ status, fields })}`);
  }
  process.stdout.write(`WorldSave OOM regression passed: NOMEM, freed descriptor cleared, length retained at ${oldLength}, requested ${requestedBytes} bytes, no save bytes written.\n`);
})().catch((error) => {
  process.stderr.write(`${error.stack || error}\n`);
  process.exitCode = 1;
});
