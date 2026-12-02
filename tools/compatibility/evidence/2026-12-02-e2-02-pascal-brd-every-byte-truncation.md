# E2-02: `.BRD` every-byte short-record differential

**Date:** 2026-12-02  
**Evidence class:** D+DP  
**Acceptance cases:** E2-02-AC003, E2-02-AC004  
**Status effect:** supplemental subcase evidence only; both cases and E2-02 remain partial. No acceptance ID was added.

## Fixture and direct Pascal operation

`BOARDENC.PAS` ran against the reconstructed source and generated `BOARDENC.BRD` through the original `BoardClose` path. The fixture is 291 bytes: a two-byte declared body length of 289 followed by the serialized board. Its SHA-256 is `e97bfa7b3c33355f54bd04e8574bf5eb3e4d14ad834918d021e590ad04a7dddd`.

The focused runner generated every strict prefix from byte length 2 through 290, inclusive: 289 cases, with zero through 288 body bytes present. For every prefix it ran the compiled original `EditorLoop -> EditorTransferBoard` route, then captured the resulting state and original `BoardClose` bytes. The production comparison called the shared `zoo_editor_brd_transfer` route and serialized the resulting board through `zoo_editor_brd_serialize`.

The staged reference interventions are confined to prompt and output capture:

- Select the editor's existing import branch and supply the staged fixture name at the existing prompt boundaries.
- Replace only the modal `DisplayIOError` acknowledgement with its post-acknowledgement state (`TextWindowRejected := true`, `InputKeyPressed := #0`). The original `IOResult` checks, file reads, `BoardCreate`, and board transfer code remain intact.
- Invoke `EditorTransferBoard` directly from the existing editor loop setup, then capture its state. `BRDXFER.PAS` performs `BoardClose` only after writing the pre-capture state summary; the additional `.DAT` file is output capture.
- Build the fixture in a fresh copy of the reconstruction source. The original checked-in Pascal source was unchanged and its 11 files matched `reference_source_hashes.sha256`.

## Results

| Measure | Result |
|---|---:|
| Strict source-record prefixes compared | 289/289 |
| Transfer outcomes | 289/289 reset after the Pascal short-payload error path |
| Defined board/player state fields | 2,312/2,312 matched (8 per prefix) |
| Serialized `BoardClose` body bytes | 92,191/92,191 matched (319 per prefix) |
| Unexplained differences | 0 |
| Fresh DOSBox-X sessions | 2; direct Pascal aggregate captures were byte-identical |

Direct Pascal aggregate capture SHA-256: `f0ea432ffc975cf609645e07ca29b8354a903d4848e647e033024bc90686d3f0`. Production aggregate capture SHA-256: `c4e5ca3221d692a08a9c53adca4e5ca26db9301b0f0f64e802ae93c22060bb28`.

These prefixes all declare a 289-byte body, so each incomplete payload reaches the source `DisplayIOError`/`BoardCreate` branch. This establishes that route for every byte prefix of this fixture; it does not establish other `.BRD` import error classes, `.ZZT`/`.SAV` truncation behavior, or a complete E2-02 matrix.

## Reproduction

Run from the repository root with Turbo Pascal 5.5 and DOSBox-X available:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-brd-truncation.ps1 `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

The runner creates a timestamped staging directory under ignored `build/`, verifies the frozen reference-source hashes, compiles in Turbo Pascal 5.5, performs the matrix in two fresh DOSBox-X sessions, and compares every capture with the current production WASM harness. The completed run used Turbo Pascal `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909` and `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`; DOSBox-X 2022.09.0 SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`; production harness SHA-256 `8af88317e4a0d99f31efa4511b9bde6c3441af3363f786be79fd01cf0d7ccaa2`; and production source revision `e64e948c5240385e017c378c7ce326b90ff8ae38`. The reference-source hash manifest SHA-256 is `e9fcbb6ad5557c63cb07d884091d0e76bba22e58f136aaa120f1bcd9e3266538`.

The focused runner exited 0. This result is not part of the 2026-11-29 full clean-suite totals and does not close E2-02.
