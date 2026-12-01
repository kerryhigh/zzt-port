const fs = require('node:fs');
const path = require('node:path');

const args = process.argv.slice(2);
if (![2, 3].includes(args.length) || args.some((value, index) => index < 2 ? !value : value !== 'repeat')) {
  throw new Error('Usage: node compare-oop-bind-tail.js <capture-directory> oop_movement.wasm [repeat]');
}

const [captureDirectory, wasmPath] = args;
const repeatDirectPascal = args.length === 3;
const firstPrefix = repeatDirectPascal ? 'BINDTAIL1-' : '';
const secondPrefix = 'BINDTAIL2-';
const scenarios = [...[0, 1, ...Array.from({ length: 45 }, (_, index) => index + 26), 255].map((size) => `T${size}`), 'N0'];
const firstPascal = [];
const secondPascal = [];

function readRun(prefix) {
  const cases = [];
  for (const scenario of scenarios) {
    const requestSize = scenario === 'N0' ? 0 : Number(scenario.slice(1));
    const filePath = path.join(captureDirectory, `${prefix}${scenario}.OUT`);
    const bytes = fs.readFileSync(filePath);
    const lines = bytes.toString('ascii').split(/\r?\n/).filter((line) => line.length > 0);
    if (lines.length !== 1) throw new Error(`Expected one BINDTAIL row in ${filePath}, got ${lines.length}`);
    const tokens = lines[0].trim().split(/\s+/);
    if (tokens.length !== 4 || tokens[0] !== scenario) {
      throw new Error(`Malformed BINDTAIL output in ${filePath}: ${lines[0]}`);
    }
    const reusedSmall = Number(tokens[1]);
    const sameTailAllocation = Number(tokens[2]);
    const reusedLarge = Number(tokens[3]);
    if (![reusedSmall, sameTailAllocation, reusedLarge].every(Number.isInteger)
      || (reusedSmall !== 0 && reusedSmall !== 1)
      || (sameTailAllocation !== 0 && sameTailAllocation !== 1)
      || (scenario === 'N0' ? reusedLarge < 0 || reusedLarge > 7 : reusedLarge !== 0 && reusedLarge !== 1)) {
      throw new Error(`Non-integer or invalid allocation result in ${filePath}: ${lines[0]}`);
    }
    cases.push({ scenario, requestSize, reusedSmall, sameTailAllocation, reusedLarge, bytes });
  }
  return cases;
}

firstPascal.push(...readRun(firstPrefix));
if (repeatDirectPascal) {
  secondPascal.push(...readRun(secondPrefix));
  for (let i = 0; i < firstPascal.length; i++) {
    if (!firstPascal[i].bytes.equals(secondPascal[i].bytes)) {
      throw new Error(`Fresh Pascal BINDTAIL outputs differ for ${firstPascal[i].scenario}`);
    }
  }
}

async function compareRun(module, directCases, runLabel) {
  let instance;
  let heapTop = 8 * 1024 * 1024;
  const allocations = new Map();
  const malloc = (size) => {
    const length = Math.max(1, Number(size) >>> 0);
    const pointer = heapTop;
    heapTop = (heapTop + length + 7) & ~7;
    if (heapTop > 15 * 1024 * 1024) return 0;
    allocations.set(pointer, length);
    return pointer;
  };
  const environment = new Proxy({}, {
    get: (_target, name) => {
      if (name === 'malloc') return malloc;
      if (name === 'free') return (pointer) => { allocations.delete(Number(pointer)); };
      if (name === 'realloc') return (pointer, size) => {
        pointer = Number(pointer);
        const length = Math.max(1, Number(size) >>> 0);
        if (!pointer) return malloc(length);
        const oldLength = allocations.get(pointer) || 0;
        if (length <= oldLength) {
          allocations.set(pointer, length);
          return pointer;
        }
        const nextPointer = malloc(length);
        if (!nextPointer) return 0;
        new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
        return nextPointer;
      };
      return () => 0;
    },
  });
  instance = await WebAssembly.instantiate(module, { env: environment });
  const status = instance.exports.run_oop_bind_reuse_addstat_checks();
  if (status !== 0) throw new Error(`Production BIND allocation-matrix capture returned ${status} for ${runLabel}`);
  const pointer = instance.exports.oop_bind_tail_output_ptr();
  const production = new Int32Array(instance.exports.memory.buffer, pointer, directCases.length * 4);
  let fieldsMatched = 0;
  for (let index = 0; index < directCases.length; index++) {
    const direct = directCases[index];
    const offset = index * 4;
    if (production[offset] !== direct.requestSize) {
      throw new Error(`${runLabel} ${direct.scenario}: production capture ordering differs at request size ${production[offset]}`);
    }
    const fields = direct.scenario === 'N0' ? [
      ['zero-size AddStat returned a non-nil pointer', production[offset + 1], direct.reusedSmall],
      ['zero-size alias equals the following one-byte allocation', production[offset + 2], direct.sameTailAllocation],
      ['following one-byte AddStat length/pointer/copied-byte state mask', production[offset + 3], direct.reusedLarge],
    ] : [
      ['first AddStat reused small source block', production[offset + 1], direct.reusedSmall],
      ['second AddStat reused the requested tail position', production[offset + 2], direct.sameTailAllocation],
      ['second AddStat reused original large source block', production[offset + 3], direct.reusedLarge],
    ];
    for (const [name, actual, expected] of fields) {
      if (actual !== expected) {
        throw new Error(`${runLabel} ${direct.scenario}, ${name} differs: production ${actual}, Turbo Pascal ${expected}`);
      }
      fieldsMatched++;
    }
  }
  return fieldsMatched;
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  let fieldsMatched = await compareRun(module, firstPascal, 'Pascal run 1');
  if (repeatDirectPascal) fieldsMatched += await compareRun(module, secondPascal, 'Pascal run 2');
  const traceCount = repeatDirectPascal ? 2 : 1;
  const fieldsTotal = firstPascal.length * 3 * traceCount;
  const repeatSummary = repeatDirectPascal ? 'two fresh Pascal sessions are byte-identical; ' : '';
  console.log(`Turbo Pascal versus production #BIND tail split: ${repeatSummary}${traceCount} direct matrix trace(s), ${firstPascal.length}/${firstPascal.length} allocation scenarios each, ${fieldsMatched}/${fieldsTotal} allocator relationship and zero-size follow-up fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
