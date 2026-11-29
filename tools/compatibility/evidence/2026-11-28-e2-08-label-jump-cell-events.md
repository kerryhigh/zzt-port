# E2-08 text-window label-jump cell events

**Result:** focused D/DP pass for two internal label-jump paths. E2-08-AC002 remains partial; this probe adds no integrated replay credit and does not close any acceptance case.

## Compared behavior

The direct Turbo Pascal 5.5 probe calls the reconstructed `TextWindowSelect` routine with two controlled Enter/Escape inputs. It covers a mixed-case target (`!mIxEd` matching `:MiXeD`) and a prefix target (`!prefix` matching `:PrefixRoom`). It records the original routine's initial text draw, matched-line redraw, ordered character/attribute writes, resulting selected line, and final 80×25 virtual screen.

Production executes `zoo_window_hyperlink` and `zoo_window_draw_text` from `zoo_window_classic.c` on the same three document lines and deterministic initial screen. The harness supplies only `zoo_window_line_at`'s small bounds-checked line-array lookup and stubs unrelated modal close/file-I/O paths. This is a focused routine comparison, not an integrated game-loop fixture.

## Verification

- Case-insensitive target: 1/1 selector case matched.
- Prefix target: 1/1 selector case matched.
- Ordered cell writes: **3,408/3,408**; event fields `(x, y, attribute, CP437 byte)`: **13,632/13,632**.
- Final 80×25 character and attribute bytes: **8,000/8,000**.
- First divergences: none. Unexplained mismatches: **0**.
- The existing production-only missing-label-close and selection-link regressions remain P evidence; this probe does not add Pascal evidence for those branches.

The first probe attempt stopped on a test-fixture row expectation error (the test placed its mixed-case destination one line below the expected row). The fixture was corrected before the successful run; that setup error is not counted as a compatibility mismatch.

## Staging interventions

`verify.ps1 -TextWindowLabelOnly` copies the reconstructed Pascal source into ignored `build/pascal-compat-window-label/SRC`. In that staged copy only, it:

1. Replaces `VideoMove` with the existing deterministic 80×25 byte-array framebuffer hook used by the Scroll probe.
2. Adds an opt-in input tape immediately after the original `InputUpdate` call in `TextWindowSelect`. The tape supplies Enter, then Escape; the original Pascal selector, label scan, title/body drawing, and line-cell writes execute unchanged.
3. Uses a program-level `VideoWriteText` callback to capture ordered CP437/attribute writes. No expected outputs or reference gameplay semantics were edited.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowLabelOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command compiles and runs `WINLABEL.PAS` in a fresh DOSBox-X session, rebuilds and runs `tools/runtime-compat/verify.ps1`, then invokes `compare-window-label.js`. The focused direct probe, runtime suite, and differential all exited 0.

Toolchain used for this run: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0. The DOSBox-X version is taken from the executable's Windows version resource. Proprietary tools are external and are not redistributed.

## Output hashes

Generated files are in ignored build staging and are not committed:

| Output | Bytes | SHA-256 |
|---|---:|---|
| `WINLAB.OUT` | 27 | `6835A9FE5935BB654C51FB20D18309C40DFE099713E10FB5DCF417E99BA7FC90` |
| `WINLABCE.OUT` | 65,377 | `2E2B1EF179466320544CC763F68295C512F408C5695B86772D7BEC2A3F667406` |
| `WINLABSC.OUT` | 27,191 | `FC65FEB8C7DFA93E4AB127E240EE01AE762F69E53E802A86D194002093B9F6A7` |
| `window_label.wasm` | 5,335 | `8100E4B39D531F1E0085DDDFA478BCAB96D2F72F3E39D010D170388675DCB2BB` |

Clean reference source hashes: `TXTWIND.PAS` `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`; `VIDEO.PAS` `79BECDF46717AF20002048C916A4F6274027F8FF6825DFEBB0F012E778E601CC`. The staged, instrumented copies are generated locally and are not substituted for the untouched checked-in oracle.
