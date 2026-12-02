import fs from 'node:fs';

const [firstPath, secondPath, wasmPath] = process.argv.slice(2);
if (!firstPath || !secondPath || !wasmPath) {
  throw new Error('usage: node compare-stat-bind-remove.js <pascal-1.out> <pascal-2.out> <oop_movement.wasm>');
}

const scenarioNames = ['SOURCE', 'RECIPIENT'];
const fieldsPerScenario = 39;
function readCapture(path) {
  const lines = fs.readFileSync(path, 'ascii').trim().split(/\r?\n/);
  if (lines.length !== scenarioNames.length) throw new Error(path + ': expected two scenario rows, got ' + lines.length);
  return lines.map((line, index) => {
    const tokens = line.trim().split(/\s+/);
    if (tokens.shift() !== scenarioNames[index]) throw new Error(path + ': unexpected scenario row ' + index);
    const values = tokens.map((token) => {
      if (!/^-?\d+$/.test(token)) throw new Error(path + ': invalid field ' + JSON.stringify(token));
      return Number(token);
    });
    if (values.length !== fieldsPerScenario) {
      throw new Error(path + ': ' + scenarioNames[index] + ' expected ' + fieldsPerScenario + ' fields, got ' + values.length);
    }
    return values;
  });
}

const firstPascal = readCapture(firstPath);
const secondPascal = readCapture(secondPath);
for (let scenario = 0; scenario < scenarioNames.length; scenario++) {
  if (firstPascal[scenario].some((value, i) => value !== secondPascal[scenario][i])) {
    const field = firstPascal[scenario].findIndex((value, i) => value !== secondPascal[scenario][i]);
    throw new Error('Fresh direct Pascal sessions differ in ' + scenarioNames[scenario] + ' field ' + field);
  }
}

const fieldNames = [
  'remaining stat count', 'current stat tick', 'removed tile element', 'removed tile color',
  'survivor x', 'survivor y', 'survivor step x', 'survivor step y', 'survivor cycle',
  'survivor follower', 'survivor leader', 'survivor under element', 'survivor under color',
  'survivor data position', 'survivor data length', 'survivor data present',
  'survivor still aliases target script',
];
for (let i = 0; i < 22; i++) fieldNames.push('survivor script byte ' + (i + 1));

const module = new WebAssembly.Module(fs.readFileSync(wasmPath));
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
const env = new Proxy({}, {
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
      if (instance) new Uint8Array(instance.exports.memory.buffer).copyWithin(nextPointer, pointer, pointer + oldLength);
      return nextPointer;
    };
    return () => 0;
  },
});
instance = new WebAssembly.Instance(module, { env });
const status = instance.exports.run_oop_bind_remove_checks();
if (status !== 0) throw new Error('Production bound-stat removal scenario returned ' + status);
const ptr = instance.exports.oop_bind_remove_output_ptr() >>> 0;
const production = new Int16Array(instance.exports.memory.buffer, ptr, scenarioNames.length * fieldsPerScenario);
let matched = 0;
for (let scenario = 0; scenario < scenarioNames.length; scenario++) {
  for (let field = 0; field < fieldsPerScenario; field++) {
    const expected = firstPascal[scenario][field];
    const actual = production[scenario * fieldsPerScenario + field];
    if (expected !== actual) {
      throw new Error(scenarioNames[scenario] + ' field ' + field + ' (' + fieldNames[field]
        + '): Pascal=' + expected + ' production=' + actual);
    }
    matched++;
  }
}
console.log('Direct Pascal/production #BIND stat-removal replay matched ' + matched + '/' + matched + ' fields across two byte-identical fresh Pascal sessions.');
console.log('Coverage: removing the binding source preserves the recipient script; removing the recipient first preserves the bound script and permits another original OopExecute; final-owner removal releases it.');
