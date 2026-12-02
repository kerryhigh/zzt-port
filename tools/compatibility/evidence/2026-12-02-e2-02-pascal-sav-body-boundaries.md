# E2-02 supplemental: selected `.SAV` body boundaries

**Result:** D+DP passed for eight selected prefixes. This is supplemental evidence for E2-02-AC003, AC004, and AC005. The frozen acceptance inventory is unchanged; E2-02 remains partial and open.

## Source fixture and operations

- Turbo Pascal 5.5 compiled the reconstructed Pascal engine and generated `HDSAVE.SAV` by `WorldCreate -> WorldLoad(DEMO.ZZT) -> IsSave := true -> WorldSave(HDSAVE.SAV)`.
- The source-generated save is 26,465 bytes with SHA-256 `956ffd4165a10113f2b1c9fb9a396018bfa1eb59c566dffb612285f93eb41f37`.
- Each Pascal case ran the original `WorldLoad` on an exact prefix of that save after the same controlled pre-load state. The production comparison used the shared `zoo_world_load` path with equivalent state.
- Prefix lengths were 512, 513, 514, 515, 1648, 1649, 1650, and 26464 bytes. These cover the end of the fixed header, a partial and complete first board-length word, first payload bytes, both sides of the first board-record boundary, the next record-length word, and a final-byte truncation.

## Results

- Compiled Pascal `WorldLoad` accepted all eight inputs; production returned success for all eight.
- **8/8** cases matched across two fresh DOSBox-X sessions. The captures were byte-identical between sessions (SHA-256 `aea32069cfc36fea35777ff8797dda675d319b9426c123414d6f61a14b057bf9`).
- **27,080/27,080** comparable world, board, stat, key, and tile fields matched; **33,465** source-prefix bytes were verified; zero unexplained differences occurred in this selected matrix.
- `World.BoardLen[0]` was excluded from the state comparison because it is private in-memory buffer-length state and can retain implementation-specific capacity at an absent record boundary. Serialized bytes and all remaining compared state fields were checked.

The probe captures state after each compiled Pascal `WorldLoad` call. DOSBox-X did not return to the autoexec completion marker after the two probe batches, so the host runner stopped each emulator only after all eight output rows had been written. Each capture completed, both repeated captures matched, and the runner exited 0. This shutdown handling does not alter the compiled Pascal loader.

## Oracle interventions and reproduction

- The staged copy of `GAME.PAS` changes only the `DisplayIOError` modal acknowledgement to its post-acknowledgement state. `WorldLoad`, `WorldUnload`, `BlockRead`, and `BoardOpen` are compiled from the untouched reference source.
- `SAVBODY.PAS` seeds the eight `Board.Stats[0]` fields that `BoardCreate` leaves uninitialized to zero, matching the production harness's controlled initial allocation. It writes the captured state before exiting the standalone probe.
- Run `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify-sav-body-boundaries.ps1 -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe -WasmPath build/serializer-compatibility/world_roundtrip.wasm`.
- The runner returned exit code 0 on 2026-12-02. Turbo Pascal was Version 5.5; DOSBox-X was 2022.09.0. Compiler, runtime, emulator, source-hash-manifest, GAME.PAS, and WASM SHA-256 values are recorded in `tools/compatibility/serialization_fixture_manifest.json` and `tools/compatibility/latest_verification.json`.

This result does not cover every `.SAV` body prefix, malformed length class, the full `.ZZT` truncation matrix, or remaining `.BRD`/`.HI` malformed classes. It adds no clean-suite or E2-10 credit and does not close any acceptance case.
