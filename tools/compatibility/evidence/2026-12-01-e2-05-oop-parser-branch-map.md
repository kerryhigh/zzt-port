# E2-05 OOP parser branch evidence

## Result

The focused direct Pascal parser probe was freshly compiled and run on
2026-12-01. Its 2,837 rows compare 775 `OopReadWord` inputs, 524
`OopReadValue` inputs, and 1,538 `OopReadLineToEnd` inputs against the
production OOP parser. All cases passed, including byte-value sweeps,
embedded NULs, line terminators, empty inputs, short-string truncation,
numeric boundaries, and cursor positions. The production runtime suite also
passed (exit 0).

The pinned Turbo Pascal output is
[`2026-12-01-e2-05-oop-parser.out`](2026-12-01-e2-05-oop-parser.out),
239,527 bytes, SHA-256
`524126fbbc57d3beb75783e87620ac70500780937d7325f91a6dcda7b8eb2766`.
The production capture was `build/runtime-compatibility/oop_label.wasm`,
66,655 bytes, SHA-256
`4c6981d41d0a3d271951896b1d3735a22cec61c7cbac45132866315d79bcc301`.
The comparator reported all 2,837 inputs matched.

This maps ten existing frozen branch rows in `OOP.PAS`: the input bounds
decision in `OopReadChar`; the repeat, digit classification, word-character
loop, and cursor rewind in `OopReadWord`; the repeat, digit loop, cursor rewind,
and empty-value decision in `OopReadValue`; and the terminator loop in
`OopReadLineToEnd`. `OopReadChar` is exercised by the direct wrappers for the
three parser routines. This is branch-site evidence for those exercised
routes, not a claim that every parser state or malformed OOP interaction is
exhaustively covered.

Two adjacent existing probes also cover the remaining small parser control
sites: `OOPTHEN.PAS` reaches `OopSkipLine` on a false `#IF ... THEN`, while
`OOPDIR.PAS` covers successful `OopReadDirection` routes and `OOPERR.PAS`
covers its invalid-direction error route. Their pinned output and prior
direct Pascal/production comparison records remain the source of evidence;
this note does not add or rerun those sessions.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopParserOnly `
  -PascalToolchain 'build/pascal-compat-run/Z' `
  -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The focused runner audits the frozen OOP inventory, compiles the untouched
reconstructed Pascal engine and parser probe, checks the exact pinned output,
rebuilds and runs the production compatibility suite, then runs
`compare-oop-parser.js`. The Turbo Pascal wrappers are inserted into a clean
staging copy of `OOP.PAS`; only test entry points are added. No Pascal gameplay
routine is changed. The probe initializes an object script and captures the
existing read routines' outputs and cursor positions.

- Turbo Pascal: Borland Turbo Pascal 5.5; `TPC.EXE` SHA-256
  `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- Emulator: DOSBox-X 2026.10.01; executable SHA-256
  `b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3`.
- Runtime compiler: Android NDK 27.2.12479018, Clang 18.0.3.
- Node.js: v22.19.0; Python 3.13.7.
- Untouched reconstructed `OOP.PAS` SHA-256:
  `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`.
- Probe SHA-256: `c9b8bf403c66d5dfe7a657d20fc7958bb3b158cc717f8d2f4f03e158a93207bd`.
- Comparator SHA-256: `20dd3616c7bf89de0f47c404ab2812ec6a40bec75675e27a45ba44fb8571f001`.

## Scope accounting

The direct parser rerun adds no top-level acceptance case and no integrated
fixture credit. It does not close E2-05. The source inventory rows for
`OopSkipLine` and `OopReadDirection` cite their existing dedicated direct
probes separately. E2-05 remains open for the broad command branch matrix,
interactions, and integrated OOP gameplay requirements.
