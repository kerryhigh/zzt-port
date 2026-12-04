'use strict';

const fs = require('node:fs');
const path = require('node:path');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-game-save-gate.js SAVED.SAV world_roundtrip.wasm');
}

(async () => {
  const pascalSave = fs.readFileSync(path.resolve(pascalPath));
  const module = await WebAssembly.compile(fs.readFileSync(path.resolve(wasmPath)));
  const instance = await WebAssembly.instantiate(module, {});
  const e = instance.exports;
  if (typeof e.run_editor_game_save_gate_worldsave !== 'function') {
    throw new Error('world_roundtrip.wasm does not export run_editor_game_save_gate_worldsave');
  }
  const result = e.run_editor_game_save_gate_worldsave();
  if (result !== 0) throw new Error(`Production GameWorldSave .SAV fixture returned ${result}`);
  const productionSave = Buffer.from(
    new Uint8Array(e.memory.buffer, e.output_ptr(), e.output_len()).slice()
  );
  if (!productionSave.equals(pascalSave)) {
    let at = 0;
    while (at < Math.min(productionSave.length, pascalSave.length)
        && productionSave[at] === pascalSave[at]) at++;
    const start = Math.max(0, at - 8);
    const end = Math.min(Math.max(productionSave.length, pascalSave.length), at + 9);
    throw new Error(
      `Pascal/production GameWorldSave .SAV mismatch at byte ${at}; `
      + `lengths ${pascalSave.length}/${productionSave.length}; `
      + `Pascal=${pascalSave.subarray(start, end).toString('hex')}; `
      + `production=${productionSave.subarray(start, end).toString('hex')}`
    );
  }
  console.log(`Direct Pascal GameWorldSave → WorldSave and shared zoo_world_save .SAV bytes match exactly (${pascalSave.length} bytes).`);
})().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
