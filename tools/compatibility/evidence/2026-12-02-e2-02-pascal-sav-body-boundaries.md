# E2-02 supplemental: `.SAV` record boundaries and sampled payload interiors

**Result:** D+DP passed for all 96 derived prefix cuts across the 16 board records in a source-generated `.SAV`. The frozen acceptance inventory is unchanged. E2-02 remains partial and open.

## Source fixture and coverage

- Turbo Pascal 5.5 compiled the reconstructed Pascal engine and generated `HDSAVE.SAV` through `WorldCreate -> WorldLoad(DEMO.ZZT) -> IsSave := true -> WorldSave(HDSAVE.SAV)`.
- The 26,465-byte fixture has SHA-256 `956ffd4165a10113f2b1c9fb9a396018bfa1eb59c566dffb612285f93eb41f37`. The test derived 96 prefixes at each record start, within the two-byte length word, at payload start, and at selected payload positions (first byte, middle, and last byte), retaining earlier selected header/record cuts and the final one-byte-short file.
- The tested prefixes total **1,219,833 bytes**. Exact lengths and individual prefix SHA-256 values are in `tools/compatibility/serialization_fixture_manifest.json`.

## Direct Pascal and production results

- Compiled Pascal `WorldLoad` accepted all **96/96** prefixes. The production `run_world_load_sav_header_prefix -> zoo_world_load` comparison returned success for all 96.
- **324,960/324,960** comparable world, board, stat, key, and tile fields matched. This excludes `World.BoardLen[0]`, private internal buffer-length state that can differ at an absent record boundary. There were zero unexplained differences.
- Two aggregate Pascal capture files were byte-identical (SHA-256 `18db5bec229079b0f4a5f54a74664c010473e82bdda92e4230f9d791a7f8f77a`). Each aggregate capture used six fresh DOSBox-X sessions with no more than 16 cuts per session: **12 fresh sessions total**, all complete. The host terminated each process after the expected capture rows because the autoexec completion marker was not reached; the probe captures were complete and the runner exited 0.

## Repeatability note

Before splitting the oracle batch, two monolithic attempts produced incomplete captures at different points: 61/96 rows (next prefix 17,373 bytes) and 78/96 rows (next prefix 22,214 bytes). Neither reached the production comparison or produced a compatibility mismatch. The exact cause was not isolated. The committed runner now uses fresh 16-case DOSBox-X sessions; its two full aggregate captures completed and matched byte-for-byte. This is recorded as an earlier runner repeatability problem, not as evidence of a production behavior difference.

## Oracle interventions and reproduction

- Staged `GAME.PAS` changes only the `DisplayIOError` acknowledgement. `WorldLoad`, `WorldUnload`, `BlockRead`, and `BoardOpen` are compiled from the untouched reference source.
- `SAVBODY.PAS` seeds the eight `Board.Stats[0]` fields left uninitialized by `BoardCreate` to zero, matching the controlled production allocation.
- Reproduce with: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-sav-body-boundaries.ps1 -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe -WasmPath build/serializer-compatibility/world_roundtrip.wasm`
- Local source revision: `63571366b4ead6554e7eeda9497e791a76b7d799` (tree `1cf7241a3d62197c8efd6fcfcbe26d0be5903139`); verifier code is mirrored at [GitHub commit `6d3ff6492441e5d38464341b3da4b8673044c382`](https://github.com/kerryhigh/zzt-port/commit/6d3ff6492441e5d38464341b3da4b8673044c382). Tool versions: Turbo Pascal Version 5.5  Copyright (c) 1983,89 Borland International; DOSBox-X 2022.09.0; Node v22.19.0; PowerShell 7.6.9; Python 3.13.7.
- Compiler, runtime, DOSBox-X, reference-source manifest, `GAME.PAS`, and production WASM SHA-256 values are recorded in the serialization fixture manifest and `latest_verification.json`.

This matrix samples record boundaries and payload interiors; it does not test every possible `.SAV` body prefix or all malformed/error classes. The broader `.ZZT`, `.BRD`, and `.HI` requirements remain open. It adds no clean-suite or E2-10 credit and closes no acceptance case.
