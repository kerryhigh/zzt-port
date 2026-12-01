# E2-05 OOP parser error-path differential

## Result

On 2026-11-30, the direct compiled-Pascal and production comparison passed for all nine existing `OopError` call sites. The comparator reports **9/9 cases** and **144/144 stable observable fields** matched, with exact error-message bytes. The nine rows retain their frozen IDs in `tools/compatibility/acceptance_inventory.json`; no acceptance case was added or closed, and E2-05 remains open.

The direct oracle output is retained at [`2026-11-30-e2-05-oop-errors.out`](2026-11-30-e2-05-oop-errors.out) (625 bytes, SHA-256 `e7b1ffa47ef82518b1376f35483d2615d50df0d1fad5233acb94c816565a20cb`). It records the error message, interpreter position, object `DataPos`/cycle, stat count, message-timer stat fields, and the queued sound priority, length, and two error-sound bytes.

## Reproduction and toolchain

Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopErrorsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The command exited **0**. It compiled the clean reconstructed Pascal engine and `OOPERR.PAS` with Borland Turbo Pascal 5.5, ran the nine-case oracle, rebuilt and passed `tools/runtime-compat/verify.ps1`, then ran `compare-oop-errors.js` against the dedicated production capture.

- Turbo Pascal `TPC.EXE`: SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- DOSBox-X 2026.10.01 executable: SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Node.js: v22.19.0.
- Runtime harness compiler: Android NDK 27.2.12479018, Clang 18.0.3.
- Untouched reconstructed `OOP.PAS`: SHA-256 `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`, matching `tools/compatibility/reference_source_hashes.sha256`.
- Production capture `build/runtime-compatibility/oop_errors.wasm`: 71,911 bytes, SHA-256 `95c0c870d58116f436b60e6e2c3e5bbd829bd7b63a3499caa1661943dadf3119`.

The direct harness invokes the reconstructed `OopExecute` routine. Its only environment interventions are a controlled board/script setup, a quiet video write hook, zero tick duration for the message timer, and `SoundEnabled := false` so the asynchronous PIT handler cannot consume the error sound while the probe records it. It does not alter Pascal gameplay routines. The output intentionally excludes sound playback cursor and remaining duration: those values vary with timer-interrupt timing, while the queued sound bytes and priority are stable.

The production harness runs the actual LibZoo `zoo_oop_execute`, `zoo_display_message`, board/stat, element, and sound routines. Its dedicated C/WASM file supplies deterministic C library shims and a no-op video driver for the test environment; it does not substitute another OOP behavioral model. The comparator covers the same nine scripts listed in the frozen inventory: bad `OopReadDirection`, bad `#IF ANY` object kind, invalid command direction, invalid `#BECOME`, zero and invalid-tile `#PUT`, invalid source and destination `#CHANGE`, and an unknown command.

## Nondeterministic Pascal local residue

`OopParseTile` sets the tile color before parsing but leaves the element unchanged when a tile name is rejected. `#CHANGE` reports an error and continues scanning with `argTile`/`argTile2`; the initial element bytes of those Pascal locals are not defined by the reconstructed source. Production initializes both locals to `EMPTY` once per `zoo_oop_execute`, preventing a C indeterminate read while preserving a successful earlier parse if a later parse in that same execution fails.

The differential therefore verifies the defined error/message/timer/script/sound result, but does **not** compare board mutations that depend on unseeded Pascal stack residue. A DOS run with a different stack or allocator history could select different tiles in those malformed `#CHANGE` cases; this remains an environment-dependent compatibility limitation, not evidence that the malformed mutation behavior matches universally. Valid tile parsing and defined `#CHANGE` behavior remain in scope and separately tested.

## Files and verification results

- Pascal fixture: `tools/pascal-compat/OOPERR.PAS`.
- Production fixture: `tools/runtime-compat/oop_errors.c`.
- Production build integration: `tools/runtime-compat/verify.ps1`.
- Direct/differential runner: `tools/pascal-compat/verify.ps1 -OopErrorsOnly`.
- Comparator: `tools/pascal-compat/compare-oop-errors.js`.
- Direct Pascal capture: `tools/compatibility/evidence/2026-11-30-e2-05-oop-errors.out`.
- Direct Pascal result: **9/9 rows captured**.
- Production runtime suite: **passed**, exit code 0.
- Differential: **9/9 cases; 144/144 stable fields; zero unexplained differences**.
- Integrated replay credit: none. Acceptance-case closures: none. Release blockers closed: none.
