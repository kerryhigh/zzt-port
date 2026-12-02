# E2-06 board preparation with a zero-length script alias

**Evidence class:** direct compiled Pascal (**D**) plus direct Pascal/production differential (**DP**), supplemental to the frozen E2-06-AC001 case. The 54-case acceptance inventory is unchanged; AC001 and E2-06 remain partial.

## Probe and result

The existing `STATPREP.PAS` probe now adds a fifth scene. Original `GAME.PAS::AddStat` creates an object with `DataLen = 0`, followed by a one-byte object whose script pointer aliases that allocation. The probe calls the original `BoardPrepareTileForPlacement` on the zero-length object, then adds a replacement script and checks the surviving script byte and logical pointer relationships. No numeric host pointer is recorded. The only Pascal instrumentation is deterministic scene setup, `VideoWriteText` callback counting, and capture to a text file; reconstructed gameplay routines remain untouched.

Two fresh Turbo Pascal sessions emitted identical captures. The D/DP comparator matched **67/67 fields across five calls** to `BoardPrepareTileForPlacement`. In the new alias scene, both sides removed the zero-length stat through the real caller, retained the positive-length `Q` script, and allocated the replacement `R` without aliasing or overwriting that script. The captured draw counts, tile state, stat order, coordinates, tick counter, script lengths, bytes, and normalized alias flags all matched. The runtime compatibility suite exited 0. There were no unexplained mismatches.

This is supplemental coverage inside AC001, not acceptance closure. It earns no clean-suite or E2-10 fixture credit. Other stat allocation/free histories, board cleanup, remaining `BoardPrepareTileForPlacement` routes, and the full editor workflow remain open. Windows and Android builds and device testing were not rerun for this probe-only change.

## Reproduction and provenance

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardPrepareOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

Exit code: **0**. The focused runner compiled the untouched reconstructed engine and probe, ran two fresh DOSBox-X sessions, required byte-identical Pascal output, rebuilt and ran the runtime compatibility suite, and performed the direct comparison.

- Untouched reconstructed Pascal source: `GAME.PAS` SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; full source hash manifest SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`.
- Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X file version `2022.09.0`; executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Node.js `v22.19.0`; Python `3.13.7`; Clang `18.0.3`.
- Generated production module: `build/runtime-compatibility/oop_movement.wasm`, 268,494 bytes, SHA-256 `2252320C5C28D05F6B21EBBA331BBFDCCF0F8804C5D6D83CB5F4C9649D7255D4` (local ignored build artifact).
- Capture: [`2026-12-02-e2-06-board-prepare-alias.out`](2026-12-02-e2-06-board-prepare-alias.out), 172 bytes; two session files were byte-identical.
- Tested implementation commit `758597c854de8349f7f8046467fb3d280abadaea`, tree `19d4c6ec4b34ef8a4f1e02cbdff7715b60be5c49`, parent `dbc20256ba62a8de33a6a6d14686e4299fbe6ef1`; published through the connected GitHub integration as [`97905f216ce20b70d30065ace96c40b1b7b4ccb8`](https://github.com/kerryhigh/zzt-port/commit/97905f216ce20b70d30065ace96c40b1b7b4ccb8) with the exact tree and remote parent `e6a4e173c27a3f6b987d882eb36cc5ba2d898d24`.
