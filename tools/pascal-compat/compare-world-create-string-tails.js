const fs = require('node:fs');

function expectedBytes() {
  const expected = [0, ...Array.from({ length: 20 }, (_, i) => 65 + i)];
  for (let flag = 0; flag < 10; flag++) {
    expected.push(0, ...Array(20).fill(65 + flag));
  }
  return expected;
}

async function main() {
  const [oraclePath, wasmPath] = process.argv.slice(2);
  if (!oraclePath || !wasmPath) {
    throw new Error('usage: node compare-world-create-string-tails.js WCSSTR.OUT world_reload.wasm');
  }
  const oracle = fs.readFileSync(oraclePath, 'ascii').trim().split(/\s+/).map(Number);
  const expected = expectedBytes();
  if (oracle.length !== expected.length || oracle.some((value, i) => value !== expected[i])) {
    throw new Error('Pascal WorldCreate string-tail output differs from the controlled sentinel contract');
  }
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const env = new Proxy({}, { get: () => () => 0 });
  const instance = await WebAssembly.instantiate(module, { env });
  const result = instance.exports.run_world_create_string_tails_check();
  if (result !== 0) throw new Error(`Production WorldCreate short-string check returned ${result}`);
  const count = instance.exports.world_create_string_tails_output_count();
  if (count !== expected.length) throw new Error(`Production short-string capture has ${count} values, expected ${expected.length}`);
  const production = new Int16Array(instance.exports.memory.buffer,
    instance.exports.world_create_string_tails_output_ptr(), count);
  const differences = [];
  for (let i = 0; i < count; i++) {
    if (production[i] !== oracle[i]) differences.push(`${i}: Pascal ${oracle[i]}, production ${production[i]}`);
  }
  if (differences.length) throw new Error(`WorldCreate Pascal short-string bytes differ: ${differences.slice(0, 8).join('; ')}`);
  console.log('WorldCreate short-string reset: 231/231 direct Pascal/production bytes match; length clears and stale tails remain');
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
