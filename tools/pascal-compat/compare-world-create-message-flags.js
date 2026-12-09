const fs = require('node:fs');

async function main() {
  const [oraclePath, wasmPath] = process.argv.slice(2);
  if (!oraclePath || !wasmPath) {
    throw new Error('usage: node compare-world-create-message-flags.js WCMFLAGS.OUT world_reload.wasm');
  }
  const oracleText = fs.readFileSync(oraclePath, 'ascii').trim();
  if (!/^1{11}$/.test(oracleText)) throw new Error('Pascal WorldCreate output is not eleven true message flags');
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const env = new Proxy({}, { get: () => () => 0 });
  const instance = await WebAssembly.instantiate(module, { env });
  const result = instance.exports.run_world_create_message_flags_check();
  if (result !== 0) throw new Error(`Production WorldCreate message flag check returned ${result}`);
  const count = instance.exports.world_create_message_flags_output_count();
  if (count !== 11) throw new Error(`Production message flag capture has ${count} fields, expected 11`);
  const production = new Int16Array(instance.exports.memory.buffer,
    instance.exports.world_create_message_flags_output_ptr(), count);
  const values = Array.from(production);
  if (values.some((value) => value !== 1)) {
    throw new Error(`WorldCreate message flags differ: Pascal ${oracleText}, production ${values.join('')}`);
  }
  console.log('WorldCreate ResetMessageNotShownFlags: 11/11 direct Pascal/production values match (all true after false sentinels)');
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
