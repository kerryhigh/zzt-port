const fs = require('node:fs');

const [cleanPath, ...args] = process.argv.slice(2);
if (!cleanPath || args.length !== 5) {
  throw new Error('Usage: node compare-editor-append-history.js EDAPCLOS.OUT EDAHISTA.OUT EDAHISTB.OUT EDAHISTC.OUT EDAPHIST.OUT');
}
const [runAPath, runBPath, runCPath, historyOraclePath, cleanOraclePath] = args;
const read = (path) => fs.readFileSync(path, 'ascii').trim();
const historyOracle = read(historyOraclePath);
const cleanOracle = read(cleanOraclePath);
const historyRuns = [runAPath, runBPath, runCPath].map(read);

for (let index = 0; index < historyRuns.length; index++) {
  if (historyRuns[index] !== historyOracle) {
    throw new Error(`Direct Pascal allocator-history run ${index + 1} differs from the pinned oracle.`);
  }
}

const historyLines = historyOracle.split(/\r?\n/);
if (historyLines.length !== 2) {
  throw new Error(`EDAPHIST.OUT contains ${historyLines.length} rows; expected pre- and post-close snapshots.`);
}
const pre = historyLines[0].split(/\s+/);
const post = historyLines[1].split(/\s+/);
if (pre.slice(0, 8).join(' ') !== 'pre 1 1 319 1 0 1 0') {
  throw new Error(`Unexpected controlled stale-slot state: ${pre.slice(0, 8).join(' ')}`);
}
if (post.slice(0, 8).join(' ') !== 'post 1 1 319 1 319 1 0') {
  throw new Error(`Unexpected post-BoardClose state: ${post.slice(0, 8).join(' ')}`);
}
const declaredLength = Number(post[5]);
const serializedBytes = post.slice(8).map(Number);
if (serializedBytes.length !== declaredLength || serializedBytes.some((byte) => !Number.isInteger(byte) || byte < 0 || byte > 255)) {
  throw new Error(`Post-close board record has ${serializedBytes.length} byte values; declared length is ${declaredLength}.`);
}

const clean = read(cleanPath);
if (clean !== cleanOracle) throw new Error('Clean append BoardClose control differs from its pinned oracle.');
if (clean !== historyLines[1]) throw new Error('Stale-slot and clean-slot BoardClose records differ.');

console.log(`Three direct Pascal allocator-history runs matched; stale-slot BoardClose produced the same ${declaredLength}-byte record as the clean-slot control.`);
