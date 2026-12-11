# Ammo and Gem Touch Differential — 2026-11-29

**Current status:** supplemental direct compiled-Pascal and direct production differential (D/DP), partial callback coverage. Eight controlled direct routes match 288/288 fields. Existing E2-10-F03 independently covers first-time Gem and Ammo pickups through integrated gameplay (I); this cross-reference adds no acceptance or fixture credit.

## Scope

The probes call the original `ElementDefs[E_AMMO].TouchProc` and `ElementDefs[E_GEM].TouchProc` from the reconstructed Pascal engine. They compare those callbacks with the shared LibZoo production callbacks for eight routes: ordinary and signed-wrap Ammo and Gem pickups with first-use messages suppressed, plus first-use and repeated Ammo and Gem pickups while the first-use message timer remains active.

Each `ITEMDIF` route compares 19 values: all four world counters, touched tile element and retained color, the corresponding first-message flag, sound priority, sound queue length and eight queue bytes, and caller deltas. `ITEMMSG` compares 25 state fields per first-use/repeat route plus each exact message byte. The production harness separately asserts that each callback requests exactly one expected sidebar update. That sidebar assertion is production-only for this probe; sidebar cell writes are not part of the 288 DP fields.

## Direct Pascal setup and interventions

- Rebuilt the unmodified reconstructed Pascal units from `third_party/reconstruction-of-zzt/SRC` with Turbo Pascal 5.5, then ran `ITEMDIF.PAS` in DOSBox-X.
- Used `$M` and runtime files from the local Turbo Pascal 5.5 installation; no proprietary toolchain binary is included in the repository.
- `ITEMDIF.PAS` allocates `IoTmpBuf`, calls `WorldCreate` and `BoardCreate`, sets `GameStateElement=E_PLAYER`, `TickSpeed=4`, and `TickTimeDuration=4`, and seeds the counters and pickup tile for each controlled route.
- To make each captured logical sound queue independent, the probe clears `SoundBuffer`, sets `SoundCurrentPriority=-1`, and sets `SoundIsPlaying=false` before the callback. It sets `SoundBlockQueueing=false` and `SoundEnabled=false`; sound hardware is suppressed, while the original `SoundQueue` still populates and exposes the logical queue bytes.
- `VideoWriteText` is redirected to a no-op probe procedure so sidebar rendering does not require DOS display hardware. The original callback, sidebar routine, sound queue, counter arithmetic, and tile mutations are not patched.
- In the four-route `ITEMDIF` capture, both message flags are false. The follow-up `ITEMMSG` capture sets the matching flag true for each item and directly calls the callback to capture the first-use message and timer stat.

## Results

`-ItemTouchOnly` completed with exit code 0. The compiled-Pascal/production comparator matched all four routes and all 76 fields. The production runtime compatibility suite also returned exit code 0.

```text
ammo          12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0
ammo-overflow -32766 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0
gem           0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0
gem-overflow  0 -32768 0 -32766 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0
```

`ITEMDIF.OUT` was 235 bytes, SHA-256 `F6DB9A73571E92A30BF286E87C276A15A1D55AFD0EFD35555186D3B3CA901875`. The production WASM capture was 198,021 bytes, SHA-256 `119412C2AD1480E7B9AA03DDA46BBFA97CDCC7EAA620AB6001CC0B8E04EDDDCE`.

## First-use message follow-up

The focused `-ItemTouchOnly` runner invokes both direct probes and both comparators. The original four routes match 76/76 fields. The first-use and repeated-pickup routes match 212/212 fields (Ammo: 120 fields; Gem: 92 fields). Across all eight routes, 288/288 fields match, and the shared runtime compatibility suite exits 0.

`ITEMMSG.PAS` directly calls the original callbacks with the corresponding `MessageAmmoNotShown` or `MessageGemNotShown` flag set. It then places a second pickup and calls the same callback while the first-use flag is false and the first message/timer stat remains active. Its controlled board places the player stat at `(3,3)` so timer allocation at `(0,0)` is not affected by a pre-existing stat. `VideoWriteText` is a no-op capture hook, hardware sound is disabled, and logical sound queue state is still recorded. The probe captures counters, touched tile/color, first-use flag, timer stat, deltas, sound state, and each retained message byte. These are setup and output-capture interventions; callback, message, timer, and sound-queue semantics remain the reconstructed Pascal routines.

```text
ammo-message 12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 35 2 0 0 0 40 3 -2
ammo-message-text 35 65 109 109 117 110 105 116 105 111 110 32 45 32 53 32 115 104 111 116 115 32 112 101 114 32 99 111 110 116 97 105 110 101 114 46
ammo-repeat 17 0 100 50 0 63 0 2 6 48 1 49 1 50 1 0 0 35 2 0 0 0 40 3 -2
ammo-repeat-text 35 65 109 109 117 110 105 116 105 111 110 32 45 32 53 32 115 104 111 116 115 32 112 101 114 32 99 111 110 116 97 105 110 101 114 46
gem-message 0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 21 2 0 0 0 40 -4 7
gem-message-text 21 71 101 109 115 32 103 105 118 101 32 121 111 117 32 72 101 97 108 116 104 33
gem-repeat 0 9 102 70 0 63 0 2 8 64 1 55 1 52 1 48 1 21 2 0 0 0 40 -4 7
gem-repeat-text 21 71 101 109 115 32 103 105 118 101 32 121 111 117 32 72 101 97 108 116 104 33
```

The full `ITEMMSG.OUT` also includes the matching `ammo-repeat` and `ammo-repeat-text` rows. It was 792 bytes, SHA-256 `5B11E90AE9200045ECE1DB93F939BF2042880D1DF09DA5E3448322B53FF6B491`. The updated production WASM capture was 200,606 bytes, SHA-256 `02CBDAAD9FC00ED182D5BCF910D8EB8CCA178C654C0B01AE3834CE3BA63697A0`.

## Existing integrated pickup replay

The fixed E2-10-F03 `combat-keys-pickups` fixture already exercises the player path through reconstructed Pascal `GamePlayLoop` and production `zoo_tick`. `COMBATIN.PAS` calls `WorldCreate`, which resets both first-use flags to true, then drives normalized input `RFRRRRR`: collect the red key, fire through the Lion, open the matching door, collect a Gem, and collect Ammo. Its `VideoWriteText` hook captures ordered in-playfield cell writes, including the two first-use message displays.

The latest recorded clean-run comparison (2026-11-28 source revision `b2a2b55c65dc13aa8858b9e0afd6f86c0090682b`, tree `9052a861b47fd9446bd1e6e0a5c2ce7ade5a2017`) passed 12 checkpoints / 41,158 state fields, 7 logical sound events / 186 fields, 664 ordered cell writes / 2,656 fields, 558 stable generated-save bytes, and 876 round-trip bytes, with zero comparable differences. This is existing E2-10-F03 evidence, not credit from the direct focused run. See [E2-10-F03 evidence](2026-11-25-e2-10-combat-keys-pickups.md).

The focused run used the command below and passed the runtime suite, no-message comparison, and first-use/repeated-message comparison. The current probe/comparator and production capture sources are at local code revision `aed8ac06ac6d2eba84d0b346f3c4fdc60786b2ec`, tree `9253e48398d3605b6572248420309eef8e0d6a7d`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ItemTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ItemTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X file version `2022.09.0`; Node.js `v22.19.0`; Android NDK `27.2.12479018` / Clang `18.0.3`. The tested production/test harness source revision is `9447abca7c045c2cde928433ec8a3fe10895639b`, tree `ef461682abec08241d6f5c5afc236b1615a7c30d`. Relevant reconstructed Pascal source hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

Both probes, expected outputs, and comparators are included in the default clean verification manifest at local revision `aed8ac06ac6d2eba84d0b346f3c4fdc60786b2ec`. That manifest integration has not yet been rerun in a full clean suite; results above are from the focused command.

## Remaining limits

- Integrated repeat-pickup while the first message timer is active is now covered by the focused seven-cycle E2-10-F03 follow-up. Timer progression/expiry, sidebar cell-write capture for these direct callback routes, and other callback interaction paths remain open. See [the integrated F03 follow-up](2026-12-11-e2-10-f03-repeated-ammo-timer.md).
- This direct callback capture does not exercise the callbacks through integrated gameplay or compare real gameplay timing, collision order, or caller-specific source-stat behavior.
- No authentic shipped `ZZT.EXE` comparison was performed.
- The 2026-11-29 direct-callback result does not alter the 54-case acceptance inventory or close E2-04. The later seven-cycle integrated follow-up is recorded separately and does not add a fixture ID or acceptance case.
