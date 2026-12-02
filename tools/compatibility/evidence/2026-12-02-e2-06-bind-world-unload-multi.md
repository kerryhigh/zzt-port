# E2-06 multi-board `WorldUnload` alias differential

Date: 2026-12-02  
Evidence: **D + DP + S**  
Related frozen cases: E2-03-AC001, E2-06-AC001 through E2-06-AC004. Their checklist status is unchanged.

## Result

The original Pascal `WorldLoad`/`WorldUnload` route was exercised with a live shared-script alias on board 1 of a two-board world. Two fresh Turbo Pascal sessions produced byte-identical captures and fixtures. The production engine matched **69/69** compared fields after the caller-state correction. The focused Pascal/runtime command exited 0; the serializer suite exited 0; the Android debug build succeeded; and the Windows Release x64 build and CTest suite passed 3/3 tests.

The first production differential found one real mismatch: Pascal retained `ReturnBoardId=0`, while production changed it to `1` during `WorldLoad`. `GAME.PAS::WorldLoad` opens `World.Info.CurrentBoard` but does not assign `ReturnBoardId`; its title, play, and restore callers assign that field where required. Production now preserves that ownership boundary. Shared restore/reload helpers and the Android, Windows, and common UI callers set the field through their matching caller route. The follow-up differential has no unexplained mismatch.

## Probe and oracle setup

`tools/pascal-compat/BUNML.PAS` creates two distinct boards with marker tiles and names, sets a deterministic random seed, and writes a Pascal-generated `.ZZT` fixture. It then loads board 1, creates source and recipient objects, and calls the original `OopExecute` with `#BIND TARGET` so the shared alias is established by the real Pascal dispatcher. It captures alias identity and exposed script bytes before calling `WorldLoad` again, which runs the original `WorldUnload` cleanup and opens the saved board. It then switches to boards 0 and 1 and captures their state.

The only direct-probe interventions are controlled setup (`WorldCreate`, board/stat setup, `RandSeed := 0`, and a quiet `VideoWriteText` callback to suppress DOS output). The probe does not modify Pascal gameplay routines, manually inject the alias, or dereference freed script storage. `GAME.PAS` was unchanged; its SHA-256 is `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`.

The production comparator checks the same 69 ordered fields and requires both direct Pascal captures to match byte-for-byte. It compares logical alias identity rather than host pointer values. The failed pre-fix mismatch is retained in this record; expected output was not changed to fit production.

## Captured artifacts

- Pascal capture: [`2026-12-02-e2-06-bind-world-unload-multi.out`](2026-12-02-e2-06-bind-world-unload-multi.out), 186 bytes, DOS CRLF, SHA-256 `66759ebf1d8d8afc2e49e627105645d9a27c6d4b1aa0e6031ab40155306d5e75`.
- Pascal-generated world: [`2026-12-02-e2-06-bind-world-unload-multi.zzt`](2026-12-02-e2-06-bind-world-unload-multi.zzt), 1,166 bytes, SHA-256 `ca0ba203ba8fe4c37d677e18947787de283afd08d28d23418394522f8388eb18`.
- Production WASM capture: 263,383 bytes, SHA-256 `18d1631361a151d90db52845b17f3f7e6d54cc687a7351202a84a98099b5dbdd`.
- Source fix and probe: local commit `6239f2031a4ec201a2f2f086171982045d4fd371`, tree `467da1732745d148e929da2e7cfe6b189a9b46d2`.

## Reproduction and build checks

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindWorldUnloadMultiOnly -PascalToolchain 'build/pascal-compat-verification' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/serializer-compat/verify.ps1
$env:GRADLE_USER_HOME='build/gradle-home'; .\gradlew.bat assembleDebug
powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`, not redistributed; `TURBO.TPL` SHA-256 `98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949`); DOSBox-X 2022.09.0 (SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`, external); Node v22.19.0; Python 3.13.7; Android Gradle 8.11.1 and NDK 27.2.12479018; Windows MSBuild 17.14.19, Release x64.

The focused Pascal command includes the production runtime compatibility suite and the two-session comparator; both passed. `tools/serializer-compat/verify.ps1` exited 0. `assembleDebug` exited 0 (no Android device was tested). `windows/build.ps1` exited 0 and CTest passed 3/3: `win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, and `win32_pcm_pascal_drum_timing`.

This is supplemental focused evidence only. It does not add an acceptance case, close E2-03 or E2-06, add an E2-10 fixture, or replace the last full clean suite dated 2026-11-29. E2-06 still has 0/5 complete acceptance cases; additional allocation sizes, fragmentation histories, alias patterns, and cleanup paths remain to verify. No Android device smoke was available in this run.
