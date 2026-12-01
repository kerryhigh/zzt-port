# E2-06 `#BIND` alias and `AddStat` reuse — 2026-12-02

**Evidence:** direct compiled Pascal (**D**) and direct Pascal/production comparison (**DP**). This is supplemental evidence for E2-06-AC003 and E2-06-AC004; both remain partial.

## Result

Two fresh Turbo Pascal 5.5 runs of the reconstructed `BINDREUS.PAS` probe emitted byte-identical 513-byte captures (SHA-256 `699FB61629BD3B4632707F47D497E00682790846BA740DAE402779EBB904A1C4`). Each run was compared with a fresh production WASM execution using the actual `zoo_oop_execute` and `zoo_stat_add` routines. Both traces matched all 172 comparable fields; combined result: **2/2 traces and 344/344 fields matched**.

The trace starts with a `#BIND TARGET` source sharing its script allocation with a follower stat. `AddStat` then reuses that allocation for a new object. The capture confirms the follower executes the replacement script and reaches cycle 7. It compares stat count and four stats' 14 defined fields each, five logical alias relationships, the new tile's element/color, and all 27 script bytes exposed through each stat. Numeric pointer values are deliberately excluded. The checked-in direct oracle output is [`2026-12-02-e2-06-bind-alias-addstat.out`](2026-12-02-e2-06-bind-alias-addstat.out); its original Turbo Pascal text bytes, including the five DOS CRLF record separators, are preserved.

## Controlled setup and source provenance

The probe calls the untouched reconstructed routines `GAME.PAS::AddStat` (line 898) and `OOP.PAS::OopExecute` / `#BIND` (lines 517 and 791–797). After `BoardCreate`, it zeroes the three seeded `TStat` records so the captured fields are defined, then uses the recorded `New(IoTmpBuf)` and `GetMem` script-allocation sequence. This tests one controlled allocation history; it is not evidence for all heap histories, allocation sizes, removal paths, or board cleanup.

The production comparison calls `zoo_game.c::zoo_stat_add` (line 515) and `zoo_oop.c::zoo_oop_execute` / `TOK_INS_BIND` (lines 692 and 1069–1075) through the production runtime harness. Only the harness and probe/capture tools changed; no shared engine or Pascal gameplay semantics changed. The Pascal reference-source hash manifest remains [`reference_source_hashes.sha256`](../reference_source_hashes.sha256), SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`. The captured `GAME.PAS` and `OOP.PAS` hashes match the manifest.

The deterministic production setup uses the existing bounded runtime-compatibility allocation arena. The comparison preserves alias relationships and script bytes rather than comparing host addresses. No allocator variability was observed across the two fresh Pascal runs.

## Reproduction

From the repository root, with the external Turbo Pascal 5.5 toolchain configured locally:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BindReuseOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Result: exit code 0. The focused runner compiled the Pascal units, captured two fresh DOSBox-X sessions, confirmed the direct outputs were byte-identical, ran `tools/runtime-compat/verify.ps1` (exit 0), and compared both direct traces against production. Turbo Pascal `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`. DOSBox-X file version `2022.09.0`, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`. The production capture WASM was 229,234 bytes, SHA-256 `52C8A4C327A21A1089C324AB8E9CDDF4AC56FF256D98D2AE9358CC888F9F7BD2`; Node.js `v22.19.0`, Python `3.13.7`, Android NDK `27.2.12479018` / Clang `18.0.3`.

The exact probe, comparator, harness, and runner hashes used are recorded in `latest_verification.json`. The previously published source baseline was local commit `d8c2a3cc5c97ed7a2ecd1dc48de4942d1f778eab`, tree `2e82670e922c1a861bf172d0ab89e79ba64e408a`; this focused run used the current uncommitted probe/harness files with the shared gameplay sources unchanged.

## Limits

This result supports only the selected `#BIND` plus `AddStat` alias/reuse trace. It adds no acceptance ID, does not close E2-06-AC003 or AC004, earns no integrated replay or clean-suite credit, and does not close E2-06. Remaining allocation requests, free histories, repeated binds, removal and board-change cleanup, malformed lengths, and other stat operations remain mandatory. The Engine 2.0 milestone stays in progress.
