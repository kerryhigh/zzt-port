const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-oop-send.js OOPSEND.OUT oop_label.wasm');
}

function parseRows() {
  const lines = fs.readFileSync(pascalPath, 'ascii').trim().split(/\r?\n/);
  const layouts = [
    ['S', 4],
    ['E', 4],
    ['X', 5],
    ['D', 4],
    ['Q', 11],
    ['B', 4],
    ['I', 4],
    ['C', 8],
    ['J', 11],
    ['M', 12],
    ['N', 12],
    ['R', 20],
    ['F', 20],
    ['U', 3],
    ['V', 5],
    ['W', 22],
    ['Z', 21],
  ];
  if (lines.length !== layouts.length) {
    throw new Error(`Expected ${layouts.length} Pascal OOP SEND rows, found ${lines.length}`);
  }
  return lines.map((line, index) => {
    const fields = line.trim().split(/\s+/);
    const [prefix, valueCount] = layouts[index];
    if (fields.length !== valueCount + 1 || fields[0] !== prefix) {
      throw new Error(`Malformed Pascal OOP SEND row ${index + 1}: ${line}`);
    }
    return fields.slice(1).map(Number);
  });
}

function readSigned16(bytes, offset) {
  const value = bytes[offset] | (bytes[offset + 1] << 8);
  return value & 0x8000 ? value - 0x10000 : value;
}

(async () => {
  const wasm = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const { exports } = await WebAssembly.instantiate(wasm, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const result = exports.run_oop_send_capture_checks();
  if (result !== 0) throw new Error(`Production OOP SEND capture returned ${result}`);

  const pointer = exports.oop_send_capture_output_ptr();
  const actual = new Uint8Array(exports.memory.buffer, pointer, 340);
  let outputIndex = 0;
  const production = [4, 4, 5, 4, 11, 4, 4, 8, 11, 12, 12, 20, 20, 3, 5, 22, 21].map((count) => {
    const row = [];
    for (let field = 0; field < count; field++) {
      row.push(readSigned16(actual, outputIndex));
      outputIndex += 2;
    }
    return row;
  });
  const pascal = parseRows();
  const expected = [
    [1, 7, 17, 1], // Positive object self-send ignores the object's own lock.
    [0, 0, 17, 1], // Negative event send respects the locked receiver.
    [0, 0, 1, 8, 0], // A locked duplicate is skipped; the later name match receives the label.
    [17, -1, 43, 1], // Parsed self-send redirects the aliased cursor and ends the script.
    [5, -1, 34, 0, 0, 1, 8, -1, 9, 30, 0], // Cross-send continues locally; the target starts at its label.
    [0, 0, 29, 0], // Initial script state before implicit-label dispatch.
    [17, -1, 29, 0], // An unknown # command successfully falls through to its same-object label.
    [0, 0, 29, 0, 0, 1, 0, 0], // Initial sender and duplicate target state for cross-object fallback.
    [5, -1, 29, 0, 0, 1, 8, -1, 9, 30, 0], // Unknown #OBJECT:LABEL skips the locked duplicate and runs sender/target scripts.
    [0, 0, 29, 0, 0, 0, 0, 30, 0, 0, 0, 30], // Initial sender and duplicate named-object states before missing-label fallback.
    [7, -1, 29, 0, 0, 0, 0, 30, 0, 0, 0, 30], // Missing :HELLO on duplicate VILLAIN objects is ignored; sender reaches #CYCLE 7 and #END.
    [3, 0, 41, 0, 4, 0, 27, 0, 1, 5, -1, 41, 0, 8, -1, 9, 27, 0, 2, 91], // True #IF executes a cross-object #SEND and the target label.
    [3, 0, 41, 0, 4, 0, 27, 0, 0, 5, -1, 41, 0, 0, 0, 4, 27, 0, 2, 91], // False #IF skips #SEND while the sender continues on the next line.
    [1, 23, 62], // Direct OopSend selects the first matching same-object label.
    [17, -1, 62, 0, 1], // Parsed self-send executes that first label and terminates there.
    [5, -1, 34, 0, 0, 3, 30, 1, 8, -1, 7, 30, 0, 8, -1, 9, 30, 0, 4, 91, 1234, 0], // Named send skips a locked duplicate and runs both unlocked case-insensitive duplicates.
    [5, -1, 31, 0, 0, 3, 30, 0, 0, 4, 27, 1, 8, -1, 9, 27, 0, 4, 91, 1234, 0], // Search passes an unlocked name with no label and a locked matching label before the later eligible duplicate.
  ];

  for (let row = 0; row < expected.length; row++) {
    for (let column = 0; column < expected[row].length; column++) {
      const p = pascal[row][column];
      const c = production[row][column];
      if (p !== expected[row][column] || c !== p) {
        throw new Error(`OOP SEND row ${row + 1}, field ${column + 1} differs: Pascal ${p}, production ${c}, expected ${expected[row][column]}; row states: ${JSON.stringify({pascal:pascal[row],production:production[row],expected:expected[row]})}`);
      }
    }
  }
  console.log('Turbo Pascal versus production OOP SEND: 13 original rows plus four duplicate/interleaved target routes match across 170 state fields.');
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
