const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-shoot-projectile.js OOPBUL.OUT board_shoot.wasm');
}

const caseCount = 4;
const stride = 62;
const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
if (lines.length !== caseCount) {
  throw new Error(`Turbo Pascal OOP #SHOOT output should contain ${caseCount} rows; got ${lines.length}`);
}
const expected = lines.map((line, row) => {
  const values = line.trim().split(/\s+/).map(Number);
  if (values.length !== stride || values[0] !== row + 1) {
    throw new Error(`Malformed Turbo Pascal OOP #SHOOT row ${row + 1}: expected ${stride} fields; got ${values.length}`);
  }
  return values;
});

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const exports = instance.exports;
  const result = exports.run_oop_shoot_board_checks();
  if (result !== 0) throw new Error(`Production OOP #SHOOT board capture returned ${result}`);
  const pointer = exports.oop_shoot_board_output_ptr();
  const actual = new Int16Array(exports.memory.buffer, pointer, caseCount * stride);

  let fieldsMatched = 0;
  for (let row = 0; row < caseCount; row++) {
    for (let field = 0; field < stride; field++) {
      const value = actual[row * stride + field];
      if (value !== expected[row][field]) {
        throw new Error(`OOP #SHOOT case ${row + 1}, field ${field + 1} differs: production=${value}, Turbo Pascal=${expected[row][field]}`);
      }
      fieldsMatched++;
    }
  }

  const cases = expected;
  for (const row of cases) {
    if (row[3] !== 3) throw new Error(`#SHOOT did not stop before the following #CYCLE in case ${row[0]}`);
  }
  if (cases[0][4] !== 2 || cases[1][4] !== 2 || cases[0][42] !== 4 || cases[1][42] !== 4) {
    throw new Error('Empty and Water #SHOOT targets must create one Bullet stat and queue the four-byte shot cue.');
  }
  const shotCue = [48, 1, 38, 1];
  for (const index of [0, 1, 3]) {
    if (shotCue.some((byte, offset) => cases[index][45 + offset] !== byte)) {
      throw new Error(`#SHOOT case ${cases[index][0]} has an unexpected final sound cue.`);
    }
  }
  if (cases[2][4] !== 1 || cases[2][42] !== 0 || cases[2][38] !== -1) {
    throw new Error('Solid #SHOOT target must remain blocked without a projectile or sound.');
  }
  if (cases[3][4] !== 1 || cases[3][42] !== 4) {
    throw new Error('Breakable #SHOOT target must be damaged and not create a Bullet stat.');
  }

  console.log(`Turbo Pascal versus production OOP #SHOOT: ${caseCount}/${caseCount} Empty/Water/Solid/Breakable outcomes and ${fieldsMatched}/${fieldsMatched} fields match.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
