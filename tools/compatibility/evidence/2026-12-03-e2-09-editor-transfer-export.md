# E2-09 `EditorTransferBoard` Export route

## Result

The original `EditorLoop -> EditorTransferBoard` export branch ran under Turbo Pascal 5.5 and DOSBox-X. Its 321-byte `EXPRT.BRD` output matched the following original Pascal `BoardClose` capture byte-for-byte. The little-endian length word is 319, and the shared LibZoo `.BRD` parser/serializer matched all 319 body bytes. There were zero unexplained differences.

The direct Pascal output summary was:

```text
board 6 41 0 21 47 30 12 319 1 2 3 4
```

The exported record SHA-256 is `fc7a41e31f1311a988aff9e83f7c28e3374b1bb255f4d5169a0933e8b531e0a8`. The captured summary file SHA-256 is `6a8dcc1bc1829c21ad79d82ff1206479acd6df4b2a8706af84034fce1dae8c4a`. The output files are pinned as [`EXPRT.BRD`](../../pascal-compat/oracle-outputs/EXPRT.BRD) and [`EXPRT.OUT`](../../pascal-compat/oracle-outputs/EXPRT.OUT).

## Oracle route and interventions

The probe uses `BRDXFER.PAS` to initialize one board, enter the original `EditorLoop`, and invoke the original `EditorTransferBoard` routine. In a fresh staging copy, the existing menu-choice boundary selects Export and the existing filename prompt boundary supplies `World.Info.Name`. These two input substitutions select deterministic prompt results; no transfer, `BoardClose`, `BoardOpen`, or file-writing logic is replaced. Output capture records the returned board summary and the subsequent `BoardClose` bytes.

The same focused run repeated the existing import matrix in two fresh DOSBox-X sessions. Each session matched all 289 strict prefixes of a 291-byte `.BRD` fixture (2,312/2,312 defined fields and 92,191/92,191 `BoardClose` bytes), the trailing-data import (8/8 fields, 289/289 body bytes, 291/291 raw bytes), and one `.ZZT` save/reload (8/8 fields and 289/289 saved board-record bytes). The two direct Pascal capture hashes were identical. This is reused E2-02 evidence, with no new acceptance or integrated-replay credit.

## Verification record

- Focused command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-brd-truncation.ps1 -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe`
- Exit code: 0.
- Direct Pascal runtime sessions: 3 (two import-matrix sessions and one export session); the export was one new direct probe route.
- Differential invocations: 3 passed (two import matrix comparisons and one export comparison). The new export case matched 319/319 serialized body bytes.
- After pinning the two Pascal export outputs, `node tools/pascal-compat/compare-editor-brd-export.js` was rerun against the same staged DOSBox artifacts and exited 0, checking both pinned files, the subsequent `BoardClose` record, and the shared parser/serializer.
- Turbo Pascal 5.5: `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`.
- DOSBox-X 2022.09.0 executable SHA-256: `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`.
- Node.js: v22.19.0. Production serializer WASM SHA-256: `02effc9fb89faf82d9ee154ccdeb4ee378efb168afc7499badd04b5431759766`.
- The reference Pascal source manifest passed for all 11 checked source files. The staged source and generated build outputs remain outside the checked-in reference source and are not published.

## Scope limits

This captures one initialized-board export route and its file bytes. Board-field variations, export write failures, other DOS allocator histories, and the remaining editor mutations still require verification. The prompt substitutions do not establish prompt or menu presentation behavior. E2-09 remains open; no acceptance case, clean-suite gate, integrated fixture, or blocker receives closure credit from this probe.
