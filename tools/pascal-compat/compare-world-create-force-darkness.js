const fs = require('node:fs');

async function main() {
  const [oraclePath, wasmPath] = process.argv.slice(2);
  if (!oraclePath || !wasmPath) {
    throw new Error('usage: node compare-world-create-force-darkness.js WCFORCE.OUT world_reload.wasm');
  }
  const oracleText = fs.readFileSync(oraclePath, 'ascii').trim();
  if (!/^-?\d+$/.test(oracleText)) throw new Error('Pascal WorldCreate output is not one integer');
  const oracle = Number(oracleText);
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const env = new Proxy({}, { get: () => () => 0 });
  const instance = await WebAssembly.instantiate(module, { env });
  const production = instance.exports.run_world_create_force_darkness_check();
  if (oracle !== production) {
    throw new Error('ForceDarknessOff mismatch: Pascal ' + oracle + ', production ' + production);
  }
  if (oracle !== 0) throw new Error('WorldCreate did not clear ForceDarknessOff: Pascal=' + oracle + ', production=' + production);
  console.log('WorldCreate ForceDarknessOff: 1/1 direct Pascal/production values match (true sentinel reset to false)');
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
