const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-flow.js OOPFLOW.OUT oop_label.wasm');
}

const rows = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
const expectedCaseCount = 30;
const stateFieldsPerCase = 27;
const rowFields = stateFieldsPerCase + 1;
if (rows.length !== expectedCaseCount) {
  throw new Error(`Turbo Pascal OOP flow probe should contain ${expectedCaseCount} cases; got ${rows.length}`);
}

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_oop_flow_capture_checks();
  if (status !== 0) throw new Error(`Production OOP flow capture returned ${status}`);

  const pointer = instance.exports.oop_flow_output_ptr();
  const view = new DataView(instance.exports.memory.buffer);
  let comparedStateFields = 0;
  for (let caseIndex = 0; caseIndex < expectedCaseCount; caseIndex++) {
    const fields = rows[caseIndex].trim().split(/\s+/).map(Number);
    if (fields.length !== rowFields || fields.some((value) => !Number.isInteger(value))) {
      throw new Error(`Malformed Turbo Pascal OOP flow case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    if (fields[0] !== caseIndex + 1) {
      throw new Error(`Turbo Pascal OOP flow output is out of order at case ${caseIndex + 1}: ${rows[caseIndex]}`);
    }
    const actualId = view.getInt16(pointer + caseIndex * rowFields * 2, true);
    if (actualId !== fields[0]) {
      throw new Error(`Production OOP flow case id ${actualId} differs from Turbo Pascal ${fields[0]} at row ${caseIndex + 1}`);
    }
    for (let field = 0; field < stateFieldsPerCase; field++) {
      const actual = view.getInt16(pointer + (caseIndex * rowFields + field + 1) * 2, true);
      const expected = fields[field + 1];
      if (actual !== expected) {
        throw new Error(`OOP flow case ${caseIndex + 1}, state field ${field + 1} differs: production ${actual}, Turbo Pascal ${expected}`);
      }
      comparedStateFields++;
    }
    const boundedLoopExpectations = {
      12: { dataPos: 21, p2: 0, score: 17 },
      13: { dataPos: 0, p2: 0, score: 33 },
      14: { dataPos: 5, p2: 1, score: 16 },
      15: { dataPos: 26, p2: 1, score: 33 }
    }[caseIndex + 1];
    if (boundedLoopExpectations) {
      if (fields[2] !== boundedLoopExpectations.dataPos || fields[6] !== boundedLoopExpectations.p2 || fields[19] !== boundedLoopExpectations.score) {
        throw new Error(`OOP flow case ${caseIndex + 1} exceeded or failed to reach Pascal's bounded self-label loop state: DataPos ${fields[2]}, P2 ${fields[6]}, Score ${fields[19]}`);
      }
    }
    if (caseIndex + 1 >= 16 && caseIndex + 1 <= 19 && (fields[1] !== 3 || fields[2] !== -1 || fields[6] !== 0)) {
      throw new Error(`OOP flow case ${caseIndex + 1} failed the nonpositive #CYCLE state contract: Cycle ${fields[1]}, DataPos ${fields[2]}, P2 ${fields[6]}`);
    }
    if (caseIndex + 1 === 18 && fields[19] !== 0) {
      throw new Error(`OOP flow case 18 changed Score after the same-line #GIVE SCORE 7 suffix following #CYCLE 0: Score ${fields[19]}`);
    }
    if (caseIndex + 1 === 19 && fields[19] !== 0) {
      throw new Error(`OOP flow case 19 changed Score after the same-line #GIVE SCORE 8 suffix following #CYCLE -5: Score ${fields[19]}`);
    }

    const positiveSuffixExpectations = {
      20: { cycle: 5, score: 0 },
      21: { cycle: 1, score: 0 }
    }[caseIndex + 1];
    if (positiveSuffixExpectations && (fields[1] !== positiveSuffixExpectations.cycle || fields[2] !== -1 || fields[6] !== 0 || fields[19] !== positiveSuffixExpectations.score)) {
      throw new Error('OOP flow case ' + (caseIndex + 1) + ' failed the positive #CYCLE same-line suffix contract: Cycle ' + fields[1] + ', DataPos ' + fields[2] + ', P2 ' + fields[6] + ', Score ' + fields[19]);
    }

    const terminationExpectations = {
      22: { cycle: 3, dataPos: -1, health: 10 },
      23: { cycle: 3, dataPos: -1, health: 0 },
      24: { cycle: 3, dataPos: 21, health: 10 }
    }[caseIndex + 1];

    const restartExpectation = caseIndex + 1 === 25;
    if (restartExpectation && (fields[1] !== 3 || fields[2] !== 0 || fields[13] !== 10 || fields[19] !== 0)) {
      throw new Error('OOP flow case 25 failed same-line #RESTART instruction-cap behavior: Cycle ' + fields[1] + ', DataPos ' + fields[2] + ', Health ' + fields[13] + ', Score ' + fields[19]);
    }
    const cycleBoundaryExpectations = {
      26: { cycle: 32767, dataPos: -1 },
      27: { cycle: 3, dataPos: -1 },
      28: { cycle: 1, dataPos: -1 },
      29: { cycle: 3, dataPos: -1 }
    }[caseIndex + 1];
    if (cycleBoundaryExpectations && (fields[1] !== cycleBoundaryExpectations.cycle || fields[2] !== cycleBoundaryExpectations.dataPos)) {
      throw new Error('OOP flow case ' + (caseIndex + 1) + ' failed Pascal #CYCLE numeric-width behavior: Cycle ' + fields[1] + ', DataPos ' + fields[2]);
    }
    if (caseIndex + 1 === 30 && (fields[1] !== 3 || fields[2] !== -1 || fields[6] !== 1 || fields[19] !== 2)) {
      throw new Error('OOP flow case 30 failed locked #IF/#SEND self-label termination: Cycle ' + fields[1] + ', DataPos ' + fields[2] + ', P2 ' + fields[6] + ', Score ' + fields[19]);
    }
    if (terminationExpectations && (fields[1] !== terminationExpectations.cycle || fields[2] !== terminationExpectations.dataPos || fields[13] !== terminationExpectations.health || fields[19] !== 0)) {
      throw new Error('OOP flow case ' + (caseIndex + 1) + ' failed same-line END/ENDGAME/IDLE semantics: Cycle ' + fields[1] + ', DataPos ' + fields[2] + ', Health ' + fields[13] + ', Score ' + fields[19]);
    }
  }

  console.log(`Turbo Pascal versus production OOP flow: IDLE, END, ENDGAME, LOCK/UNLOCK, RESTART, blocked/open GO and TRY, capped unlocked/locked self-label loops, positive/nonpositive and boundary #CYCLE, same-line termination suffixes, and a locked #IF/#SEND self-label loop with termination match across ${expectedCaseCount} aliased-cursor snapshots and ${comparedStateFields}/${expectedCaseCount * stateFieldsPerCase} state fields.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
