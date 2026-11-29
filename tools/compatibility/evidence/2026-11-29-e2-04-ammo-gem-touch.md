# Ammo and Gem Touch Differential — 2026-11-29

**Status:** supplemental direct compiled-Pascal and direct production differential (D/DP), partial callback coverage. No acceptance case, release blocker, or E2-10 fixture is closed by this evidence.

## Scope

The probe calls the original `ElementDefs[E_AMMO].TouchProc` and `ElementDefs[E_GEM].TouchProc` from the reconstructed Pascal engine. It compares those callbacks with the shared LibZoo production element callbacks for four routes: ordinary Ammo pickup, signed-16-bit Ammo overflow, ordinary Gem pickup, and signed-16-bit Gem/health/score boundary behavior.

Each route compares 19 values: all four world counters, touched tile element and retained color, the corresponding first-message flag, sound priority, sound queue length and eight queue bytes, and caller deltas. The production harness separately asserts that each callback requests exactly one expected sidebar update. That sidebar assertion is production-only for this probe; sidebar cell writes are not part of the 76 DP fields.

## Direct Pascal setup and interventions

- Rebuilt the unmodified reconstructed Pascal units from `third_party/reconstruction-of-zzt/SRC` with Turbo Pascal 5.5, then ran `ITEMDIF.PAS` in DOSBox-X.
- Used `$M` and runtime files from the local Turbo Pascal 5.5 installation; no proprietary toolchain binary is included in the repository.
- `ITEMDIF.PAS` allocates `IoTmpBuf`, calls `WorldCreate` and `BoardCreate`, sets `GameStateElement=E_PLAYER`, `TickSpeed=4`, and `TickTimeDuration=4`, and seeds the counters and pickup tile for each controlled route.
- To make each captured logical sound queue independent, the probe clears `SoundBuffer`, sets `SoundCurrentPriority=-1`, and sets `SoundIsPlaying=false` before the callback. It sets `SoundBlockQueueing=false` and `SoundEnabled=false`; sound hardware is suppressed, while the original `SoundQueue` still populates and exposes the logical queue bytes.
- `VideoWriteText` is redirected to a no-op probe procedure so sidebar rendering does not require DOS display hardware. The original callback, sidebar routine, sound queue, counter arithmetic, and tile mutations are not patched.
- Both `MessageAmmoNotShown` and `MessageGemNotShown` are set false. This captures the no-first-use-message path only; the message-producing true branch remains unverified.

## Results

`-ItemTouchOnly` completed with exit code 0. The compiled-Pascal/production comparator matched all four routes and all 76 fields. The production runtime compatibility suite also returned exit code 0.

```text
ammo          12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0
ammo-overflow -32766 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0
gem           0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0
gem-overflow  0 -32768 0 -32766 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0
```

`ITEMDIF.OUT` was 235 bytes, SHA-256 `F6DB9A73571E92A30BF286E87C276A15A1D55AFD0EFD35555186D3B3CA901875`. The production WASM capture was 198,021 bytes, SHA-256 `119412C2AD1480E7B9AA03DDA46BBFA97CDCC7EAA620AB6001CC0B8E04EDDDCE`.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ItemTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X file version `2022.09.0`; Node.js `v22.19.0`; Android NDK `27.2.12479018` / Clang `18.0.3`. The tested production/test harness source revision is `9447abca7c045c2cde928433ec8a3fe10895639b`, tree `ef461682abec08241d6f5c5afc236b1615a7c30d`. Relevant reconstructed Pascal source hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

`ITEMDIF.PAS`, its expected output rows, and its comparison are also included in the default clean verification manifest at local revision `8bf4bf1d5bb7935fa622bbd325097377940f6606`. That manifest integration has not yet been rerun in a full clean suite; the result above is from the focused command.

## Remaining limits

- The `MessageAmmoNotShown=true` and `MessageGemNotShown=true` paths, their message bytes, timer-stat allocation, and repeated touch after first-use message remain open.
- This direct callback capture does not exercise the callbacks through integrated gameplay or compare real gameplay timing, collision order, or caller-specific source-stat behavior.
- No authentic shipped `ZZT.EXE` comparison was performed.
- The focused result does not alter the 54-case acceptance inventory, provide integrated fixture credit, or close E2-04.
