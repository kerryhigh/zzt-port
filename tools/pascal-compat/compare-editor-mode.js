#!/usr/bin/env node
const fs = require('node:fs');

function fail(message) {
  console.error(message);
  process.exit(1);
}

if (process.argv.length !== 4) {
  fail('usage: compare-editor-mode.js ELMODE.OUT world_reload.wasm');
}

const output = fs.readFileSync(process.argv[2], 'utf8').trim().split(/\r?\n/);
const modes = [];
const draws = [];
let drawCount = 0;
for (const line of output) {
  const parts = line.trim().split(/\s+/);
  if (parts[0] === 'mode' && parts.length === 4) {
    modes.push(...parts.slice(1).map(Number));
  } else if (parts[0] === 'draw' && parts.length === 6) {
    drawCount++;
    if (Number(parts[1]) !== 1) fail(`Pascal BoardDrawTile produced ${parts[1]} writes for one tile`);
    draws.push(...parts.slice(2).map(Number));
  } else {
    fail(`unrecognized Pascal editor-mode output line: ${line}`);
  }
}
if (modes.length !== 18 || drawCount !== 9) {
  fail(`Pascal editor-mode output has ${modes.length / 3} definition states and ${drawCount} draws; expected 6 states and 9 draws.`);
}

(async () => {
  const bytes = fs.readFileSync(process.argv[3]);
  const module = await WebAssembly.compile(bytes);
  const imports = { env: new Proxy({}, { get: () => () => 0 }) };
  const instance = await WebAssembly.instantiate(module, imports);
  const result = instance.exports.run_editor_elements_mode_check();
  if (result !== 0) fail(`production editor-mode check returned ${result}`);
  const count = instance.exports.editor_mode_output_count();
  if (count !== 55) fail(`production editor-mode capture count is ${count}; expected 55`);
  const capture = new Int16Array(instance.exports.memory.buffer,
    instance.exports.editor_mode_output_ptr(), count);
  const production = Array.from(capture);
  const mappedPascal = [...modes, drawCount, ...draws];
  if (mappedPascal.length !== production.length) {
    fail(`normalized Pascal capture has ${mappedPascal.length} values; production has ${production.length}`);
  }
  for (let i = 0; i < production.length; i++) {
    if (mappedPascal[i] !== production[i]) {
      fail(`editor-mode D/DP mismatch at normalized field ${i}: Pascal=${mappedPascal[i]}, production=${production[i]}`);
    }
  }
  console.log(`Editor mode D/DP passed: 6 game/editor definition states, 9 ordered dark/lit BoardDrawTile writes, ${production.length}/${production.length} normalized fields matched.`);
})().catch((error) => fail(error.stack || String(error)));
