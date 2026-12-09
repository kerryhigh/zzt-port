const fs = require('node:fs');

async function main() {
  const [oraclePath, wasmPath] = process.argv.slice(2);
  if (!oraclePath || !wasmPath) {
    throw new Error('usage: node compare-world-create-editor-defaults.js WCDIR.OUT world_reload.wasm');
  }

  const oracleText = fs.readFileSync(oraclePath, 'ascii').trim();
  const oracle = oracleText.length === 0 ? [] : oracleText.split(/\s+/).map(Number);
  if (oracle.some(value => !Number.isInteger(value) || value < -32768 || value > 32767)) {
    throw new Error('Pascal WorldCreate output contains a value outside signed Int16 range');
  }

  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const env = new Proxy({}, { get: () => () => 0 });
  const instance = await WebAssembly.instantiate(module, { env });
  const result = instance.exports.run_world_create_editor_defaults_check();
  if (result !== 0) throw new Error(`Production WorldCreate/editor-defaults check returned ${result}`);

  const count = instance.exports.world_create_editor_settings_output_count();
  if (oracle.length !== count) {
    throw new Error(`Pascal WorldCreate output has ${oracle.length} values; production exposes ${count}`);
  }
  const ptr = instance.exports.world_create_editor_settings_output_ptr();
  const production = new Int16Array(instance.exports.memory.buffer, ptr, count);
  const fieldNames = ['PlayerDirX', 'PlayerDirY', 'P1', 'P2', 'P3', 'StepX', 'StepY'];
  for (let i = 0; i < count; i++) {
    if (oracle[i] !== production[i]) {
      const label = i < 2
        ? fieldNames[i]
        : `EditorStatSettings[${Math.floor((i - 2) / 5)}].${fieldNames[2 + ((i - 2) % 5)]}`;
      throw new Error(`${label} mismatch: Pascal ${oracle[i]}, production ${production[i]}`);
    }
  }
  console.log(`WorldCreate editor defaults: ${count}/${count} direct Pascal/production values match across stale-aim reset and all element settings`);
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
