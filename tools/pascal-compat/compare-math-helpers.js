const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-math-helpers.js MATHPRB.OUT math_helpers.wasm');
}

const names = [
  'S_ZERO', 'S_POS', 'S_NEG', 'S_MAX', 'S_MIN', 'S_WRAP_NEG', 'S_WRAP_POS',
  'D_NORMAL', 'D_MAX_MIN', 'D_MIN_MAX', 'D_WRAP_POS', 'D_WRAP_NEG', 'D_ZERO'
];
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== names.length) {
  throw new Error(`Direct Pascal helper capture should contain ${names.length} rows; got ${lines.length}.`);
}
const pascalValues = lines.map((line, index) => {
  const match = line.trim().match(/^(\S+)\s+(-?\d+)$/);
  if (!match || match[1] !== names[index]) {
    throw new Error(`Malformed direct Pascal helper row ${index + 1}: ${line}`);
  }
  return Number(match[2]);
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, { env: new Proxy({}, { get: () => () => 0 }) });
  const status = instance.exports.run_math_helper_capture_checks();
  if (status !== 0) throw new Error(`Production math-helper capture returned ${status}.`);
  const pointer = instance.exports.math_helper_capture_output_ptr();
  const productionValues = new Int32Array(instance.exports.memory.buffer, pointer, names.length);
  const differences = [];
  for (let i = 0; i < names.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      differences.push(`${names[i]} production=${productionValues[i]} Pascal=${pascalValues[i]}`);
    }
  }
  if (differences.length) {
    const first = names.findIndex((name) => differences.some((difference) => difference.startsWith(`${name} `)));
    throw new Error(`Pascal/shared first divergence at helper case ${names[first]}: ${differences[0]}; adjacent Pascal cases ${names[Math.max(0, first - 1)]}=${pascalValues[Math.max(0, first - 1)]}, ${names[Math.min(names.length - 1, first + 1)]}=${pascalValues[Math.min(names.length - 1, first + 1)]}. All mismatches: ${differences.join('; ')}.`);
  }
  console.log(`Turbo Pascal/shared Signum and Difference match for all ${names.length} cases, including 16-bit overflow boundaries.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
