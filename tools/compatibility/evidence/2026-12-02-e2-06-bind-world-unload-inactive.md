# E2-06 inactive-board `#BIND` alias through `WorldUnload`

Date: 2026-12-02  
Evidence: **D + DP**  
Related frozen cases: E2-06-AC001 through E2-06-AC004. Their status remains partial.

## Result

The probe establishes a shared script alias using the original Pascal `OopExecute` `#BIND` path on board 0, closes that board so its record is serialized, and makes board 1 active. It then loads the Pascal-generated two-board world through the original `WorldLoad`, which invokes `WorldUnload` on the old state. A subsequent `BoardChange(0)` reopens the serialized board and checks the source/recipient alias, script data, stats, and board cells; `BoardChange(1)` checks the other board. The caller-owned `ReturnBoardId` value is set to 55 before `WorldLoad` and checked afterward.

Two fresh Turbo Pascal sessions produced byte-identical 117-byte captures and byte-identical 1,268-byte `.ZZT` fixtures. The production differential consumed the Pascal-generated fixture and matched **42/42** compared fields. The focused verifier, including the production runtime compatibility suite and the earlier two-board active-board differential, exited 0. There were no unexplained mismatches in this probe.

This supplements existing evidence for the same frozen acceptance cases. It does not close an acceptance case, add an integrated E2-10 fixture, or earn clean-suite credit. No engine implementation was changed in this checkpoint.

## Probe and oracle setup

`tools/pascal-compat/BUNMA.PAS` constructs two distinct boards and creates the shared script alias by calling the original `OopExecute` with `#BIND TARGET0`. `BoardClose` serializes board 0 while board 1 remains active. The fixture then calls the original `WorldLoad` on the newly written two-board world, causing the prior board state and its inactive-board record to pass through `WorldUnload`, before it changes to both boards and captures their state.

The direct-probe interventions are controlled world/board/stat setup, `RandSeed := 0`, and a quiet `VideoWriteText` callback to suppress DOS output. Pascal gameplay routines are not modified, and the alias is established by the original `#BIND` command rather than manually injected. The reference source is identified by `tools/compatibility/reference_source_hashes.sha256`; `GAME.PAS` remains untouched (SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`).

The production capture compares logical alias relationships and the selected live script bytes; numeric host pointers are not compared. The first capture is also used to check that the two fresh Pascal runs are byte-for-byte repeatable.

## Captured artifacts

- Pascal capture: [`2026-12-02-e2-06-bind-world-unload-inactive.out`](2026-12-02-e2-06-bind-world-unload-inactive.out), 117 bytes, DOS CRLF, SHA-256 `773222f6fc0f141b3619917db843fa53a23ab5b793d21b3c695787e7ed4726e4`.
- Pascal-generated world: [`2026-12-02-e2-06-bind-world-unload-inactive.zzt`](2026-12-02-e2-06-bind-world-unload-inactive.zzt), 1,268 bytes, SHA-256 `6ea5f9ab42f4163ec002f5ee3746660c1438c18a725eba4967dd296a87f068aa`.
- Production capture: `build/runtime-compatibility/oop_movement.wasm`, 265,095 bytes, SHA-256 `b7d0f1588d244e2a6d73152a5eefaba9f077f5dea2744b2d9cde8e616ee59bad`.
- Oracle source: untouched reconstructed `GAME.PAS`, SHA-256 above; source hash manifest `tools/compatibility/reference_source_hashes.sha256`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWorldUnloadMultiOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused run used Borland Turbo Pascal 5.5 and DOSBox-X 2022.09.0. Both BUNMA capture sessions and fixtures were byte-identical; the new direct comparison passed 42/42 fields. The existing BUNML comparison in the same invocation passed 69/69 fields, and the production runtime compatibility suite passed. This was a focused run, not the full clean verification suite; the last recorded full clean suite remains dated 2026-11-29.
