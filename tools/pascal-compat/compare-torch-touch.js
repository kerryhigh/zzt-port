const fs = require('node:fs');

const [pascalPath, wasmPath] = process.argv.slice(2);
if (!pascalPath || !wasmPath) {
  throw new Error('Usage: node compare-torch-touch.js TORCH.OUT oop_movement.wasm');
}

const output = fs.readFileSync(pascalPath, 'ascii').split(/\r?\n/);
function parseRow(label, fieldCount) {
  const line = output.find((item) => item.startsWith(`${label} `));
  if (!line) throw new Error(`Turbo Pascal Torch output is missing the ${label} row`);
  const fields = line.trim().split(/\s+/).slice(1).map(Number);
  if (fields.length !== fieldCount || fields.some((value) => !Number.isInteger(value))) {
    throw new Error(`Malformed Turbo Pascal ${label} row: ${line}`);
  }
  return fields;
}

const expected = [parseRow('torch-message', 19), parseRow('torch-silent', 16)];
const expectedCells = [parseRow('torch-cell', 5), parseRow('torch-repeat-cell', 5)];
const names = [
  [
    'torch count', 'tile element', 'tile color', 'message length', 'first-message flag',
    'stat count', 'message timer x', 'message timer y', 'message timer p2',
    'sound priority', 'sound queue length', 'sound byte 1', 'sound byte 2',
    'sound byte 3', 'sound byte 4', 'sound byte 5', 'sound byte 6', 'delta x', 'delta y'
  ],
  [
    'torch count', 'tile element', 'tile color', 'message length', 'first-message flag',
    'stat count', 'sound priority', 'sound queue length', 'sound byte 1', 'sound byte 2',
    'sound byte 3', 'sound byte 4', 'sound byte 5', 'sound byte 6', 'delta x', 'delta y'
  ]
];

(async () => {
  const module = await WebAssembly.compile(fs.readFileSync(wasmPath));
  const instance = await WebAssembly.instantiate(module, {
    env: new Proxy({}, { get: () => () => 0 })
  });
  const status = instance.exports.run_torch_touch_capture_checks();
  if (status !== 0) throw new Error(`Production Torch-touch capture returned ${status}`);
  const pointers = [
    instance.exports.torch_touch_message_output_ptr(),
    instance.exports.torch_touch_repeat_output_ptr()
  ];
  let totalFields = 0;
  for (let rowIndex = 0; rowIndex < expected.length; rowIndex++) {
    const actual = new Int16Array(instance.exports.memory.buffer, pointers[rowIndex], expected[rowIndex].length);
    for (let i = 0; i < expected[rowIndex].length; i++) {
      if (actual[i] !== expected[rowIndex][i]) {
        throw new Error(`Torch-touch ${rowIndex === 0 ? 'first-use' : 'repeat'} ${names[rowIndex][i]} differs: production=${actual[i]}, Turbo Pascal=${expected[rowIndex][i]}`);
      }
      totalFields++;
    }
  }
  const cellPointer = instance.exports.torch_touch_cell_output_ptr();
  const cellNames = ['matching-coordinate write count', 'video x', 'video y', 'DOS color attribute', 'CP437 character'];
  for (let rowIndex = 0; rowIndex < expectedCells.length; rowIndex++) {
    const actual = new Int16Array(instance.exports.memory.buffer, cellPointer + rowIndex * 5 * 2, 5);
    for (let i = 0; i < 5; i++) {
      if (actual[i] !== expectedCells[rowIndex][i]) {
        throw new Error(`Torch-touch ${rowIndex === 0 ? 'first-use' : 'repeat'} cell ${cellNames[i]} differs: production=${actual[i]}, Turbo Pascal=${expectedCells[rowIndex][i]}`);
      }
      totalFields++;
    }
  }
  console.log(`Turbo Pascal versus production ElementTorchTouch: first-use and repeat state/sound/cell output match 2/2 routes and ${totalFields}/45 fields, including two exact BoardDrawTile writes.`);
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
