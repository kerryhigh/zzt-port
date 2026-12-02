const fs = require('fs');

function fail(message) {
  throw new Error(message);
}

function readPascalRows(outputPath) {
  const labels = ['created', 'closed', 'opened', 'clone', 'reopened', 'switch0', 'switch0back'];
  const rows = fs.readFileSync(outputPath, 'utf8').replace(/\r/g, '').trim().split('\n');
  if (rows.length !== labels.length) {
    fail(`Expected ${labels.length} zero-length close snapshots, found ${rows.length}.`);
  }
  return rows.flatMap((row, index) => {
    const fields = row.trim().split(/\s+/);
    if (fields.shift() !== labels[index]) fail(`Unexpected zero-length close snapshot label at row ${index + 1}: ${row}`);
    return fields.map(value => {
      if (!/^-?\d+$/.test(value)) fail(`Non-numeric zero-length close snapshot field: ${value}`);
      return Number(value);
    });
  });
}

async function main() {
  const [stage, wasmPath, outputPath] = process.argv.slice(2);
  if (!stage || !wasmPath || !outputPath) {
    fail('Usage: compare-pascal-zero-close-alias.js <Pascal staging directory> <world_roundtrip.wasm> <expected output file>');
  }
  const expected = readPascalRows(outputPath);
  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instantiated = await WebAssembly.instantiate(wasm, {});
  const e = instantiated.instance || instantiated;
  const run = e.exports.run_zero_length_board_reopen_alias;
  if (typeof run !== 'function') fail('Shared engine harness lacks run_zero_length_board_reopen_alias.');
  const result = run();
  if (result !== 0) fail(`Production zero-length BoardClose/BoardOpen probe returned ${result}.`);
  const actual = Array.from(new Uint8Array(e.exports.memory.buffer, e.exports.output_ptr(), e.exports.output_len()));
  if (actual.length !== expected.length) {
    fail(`Zero-length BoardClose/BoardOpen produced ${actual.length} production fields; Pascal produced ${expected.length}.`);
  }
  const mismatch = expected.findIndex((value, index) => value !== actual[index]);
  if (mismatch >= 0) {
    fail(`First zero-length BoardClose/BoardOpen difference at normalized field ${mismatch}: Pascal=${expected[mismatch]}, production=${actual[mismatch]}; Pascal fields=[${expected.join(',')}], production fields=[${actual.join(',')}].`);
  }
  console.log(`Pascal zero-length BoardClose/BoardOpen/AddStat/BoardChange trace matched production across ${expected.length} normalized fields.`);
}

main().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
