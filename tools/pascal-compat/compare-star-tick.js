const fs = require('node:fs');

const [pascalPath, wasmPath, branchPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath || !branchPath) {
  throw new Error('Usage: node compare-star-tick.js STARPRB.OUT oop_movement.wasm STARBPRB.OUT');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/)
  .filter((row) => /^tick[1-4] /.test(row));
const branchLabels = [
  'branch-empty', 'branch-breakable', 'branch-wall', 'branch-player',
  'branch-push-open', 'branch-push-blocked'
];
const allRows = fs.readFileSync(branchPath, 'ascii').trim().split(/\r?\n/);
const branchRows = branchLabels.map((label) => {
  const row = allRows.find((candidate) => candidate.startsWith(`${label} `));
  if (!row) throw new Error(`Missing Turbo Pascal Star branch case ${label}`);
  const values = row.slice(label.length).trim().split(/\s+/).map(Number);
  if (values.length !== 30 || values.some(Number.isNaN)) {
    throw new Error(`Malformed Turbo Pascal Star branch case ${label}: ${row}`);
  }
  return { label, values };
});
const caseCount = 4;
const fieldsPerCase = 13;
if (rows.length !== caseCount) {
  throw new Error(`Turbo Pascal Star tick output should contain ${caseCount} cases; got ${rows.length}`);
}

const pascalValues = [];
for (let caseIndex = 0; caseIndex < 3; caseIndex++) {
  const match = rows[caseIndex].match(/^tick([1-3]) p2 (-?\d+) pos (-?\d+) (-?\d+) step (-?\d+) (-?\d+) under (-?\d+) (-?\d+) tiles (-?\d+) (-?\d+) (-?\d+) (-?\d+) count (-?\d+) seed -?\d+$/);
  if (!match) throw new Error(`Malformed Turbo Pascal Star tick case ${caseIndex + 1}: ${rows[caseIndex]}`);
  pascalValues.push(...match.slice(1).map(Number));
}
const removedMatch = rows[3].match(/^tick4 count (-?\d+) tiles (-?\d+) (-?\d+) (-?\d+) (-?\d+) seed -?\d+$/);
if (!removedMatch) throw new Error(`Malformed Turbo Pascal Star tick case 4: ${rows[3]}`);
pascalValues.push(4, -1, -1, -1, -1, -1, -1, -1,
  ...removedMatch.slice(2).map(Number), Number(removedMatch[1]));

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_star_tick_capture_checks();
  if (status !== 0) throw new Error(`Production Star tick capture returned ${status}`);
  const pointer = instance.exports.star_tick_output_ptr();
  const productionValues = new Int16Array(instance.exports.memory.buffer, pointer, caseCount * fieldsPerCase);

  for (let i = 0; i < pascalValues.length; i++) {
    if (productionValues[i] !== pascalValues[i]) {
      const caseIndex = Math.floor(i / fieldsPerCase);
      const field = i % fieldsPerCase;
      throw new Error(`Star tick case ${caseIndex + 1} field ${field + 1} differs: production ${productionValues[i]}, Turbo Pascal ${pascalValues[i]}`);
    }
  }

  const branchStatus = instance.exports.run_star_tick_branch_capture_checks();
  if (branchStatus !== 0) throw new Error(`Production Star branch capture returned ${branchStatus}`);
  const branchFieldsPerCase = 29;
  const branchPointer = instance.exports.star_tick_branch_output_ptr();
  const productionBranchValues = new Int32Array(
    instance.exports.memory.buffer,
    branchPointer,
    branchLabels.length * branchFieldsPerCase
  );
  const branchFieldNames = [
    'caseId', 'P2', 'X', 'Y', 'StepX', 'StepY', 'UnderElement', 'UnderColor',
    'HomeElement', 'HomeColor', 'TargetElement', 'TargetColor', 'StatCount',
    'SoundPlaying', 'SoundPriority', 'SoundBufferPos',
    'SoundBufferLength', 'SoundByte1', 'SoundByte2', 'SoundByte3', 'SoundByte4',
    'SoundByte5', 'SoundByte6', 'SoundByte7', 'SoundByte8', 'Health', 'Score',
    'PushedTileElement', 'PushedTileColor'
  ];
  for (let caseIndex = 0; caseIndex < branchRows.length; caseIndex++) {
    const { label, values } = branchRows[caseIndex];
    for (let field = 0; field < branchFieldsPerCase; field++) {
      const offset = caseIndex * branchFieldsPerCase + field;
      const pascalField = field < 27 ? field : field + 1;
      if (productionBranchValues[offset] !== values[pascalField]) {
        const productionRow = Array.from(productionBranchValues.slice(
          caseIndex * branchFieldsPerCase,
          (caseIndex + 1) * branchFieldsPerCase
        ));
        const pascalComparedRow = branchFieldNames.map((_, fieldIndex) =>
          values[fieldIndex < 27 ? fieldIndex : fieldIndex + 1]
        );
        throw new Error(
          `Star branch ${label} ${branchFieldNames[field]} differs: production ${productionBranchValues[offset]}, Turbo Pascal ${values[pascalField]}\n` +
          `  compared fields (${branchFieldNames.join(', ')}):\n` +
          `  production=${JSON.stringify(productionRow)}\n` +
          `  Pascal=${JSON.stringify(pascalComparedRow)}`
        );
      }
    }
  }

  console.log('Turbo Pascal versus production Star tick: 10/10 cases and 226/226 fields match; cadence, water, empty movement, Player and Breakable attacks, successful and blocked Boulder pushes, Wall blocking, sound queue state, color, under-tile, and expiry are covered.');
})();
