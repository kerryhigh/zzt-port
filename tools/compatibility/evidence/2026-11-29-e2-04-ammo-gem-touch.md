# Ammo and Gem Touch Differential — 2026-11-29

**Current status:** supplemental direct compiled-Pascal and direct production differential (D/DP), partial callback coverage. Six controlled routes match 182/182 fields across the no-message and first-use-message probes. No acceptance case, release blocker, or E2-10 fixture is closed by this evidence.

## Scope

The probes call the original `ElementDefs[E_AMMO].TouchProc` and `ElementDefs[E_GEM].TouchProc` from the reconstructed Pascal engine. They compare those callbacks with the shared LibZoo production callbacks for six routes: ordinary and signed-wrap Ammo and Gem pickups with first-use messages suppressed, plus first-use Ammo and Gem messages.

Each route compares 19 values: all four world counters, touched tile element and retained color, the corresponding first-message flag, sound priority, sound queue length and eight queue bytes, and caller deltas. The production harness separately asserts that each callback requests exactly one expected sidebar update. That sidebar assertion is production-only for this probe; sidebar cell writes are not part of the 76 DP fields.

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

The focused `-ItemTouchOnly` runner now invokes both direct probes and both comparators. The original four routes still match 76/76 fields; the new first-use routes match 106/106 fields (Ammo: 60 fields; Gem: 46 fields). Across the six routes, 182/182 fields match, and the shared runtime compatibility suite exits 0.

`ITEMMSG.PAS` directly calls the original callbacks with the corresponding `MessageAmmoNotShown` or `MessageGemNotShown` flag set. Its controlled board places the player stat at `(3,3)` so timer allocation at `(0,0)` is not affected by a pre-existing stat. `VideoWriteText` is a no-op capture hook, hardware sound is disabled, and logical sound queue state is still recorded. The probe captures counters, touched tile/color, first-use flag, timer stat, deltas, sound state, and each message byte. These are setup and output-capture interventions; callback, message, timer, and sound-queue semantics remain the reconstructed Pascal routines.

```text
ammo-message 12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 35 2 0 0 0 40 3 -2
ammo-message-text 35 65 109 109 117 110 105 116 105 111 110 32 45 32 53 32 115 104 111 116 115 32 112 101 114 32 99 111 110 116 97 105 110 101 114 46
gem-message 0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 21 2 0 0 0 40 -4 7
gem-message-text 21 71 101 109 115 32 103 105 118 101 32 121 111 117 32 72 101 97 108 116 104 33
```

`ITEMMSG.OUT` was 398 bytes, SHA-256 `A309CB07A36CD7EBC7181B9C8272FD12B39854ED9A327D01CF4AF22D98394B1A`. The updated production WASM capture was 199,691 bytes, SHA-256 `00A1DD0999D098F23E3C9BEBD7E959FD212E04CF28B40889605D6C61FC26ABF6`.

The focused run used the command below and passed the runtime suite, no-message comparison, and message comparison. The current probe/comparator and production capture sources are at local code revision `130d6c7e06f133d9cf263ffe804fbfda7bad442b`, tree `a57d8a889d180172c039a2304650fe8a3b071e88`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ItemTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ItemTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X file version `2022.09.0`; Node.js `v22.19.0`; Android NDK `27.2.12479018` / Clang `18.0.3`. The tested production/test harness source revision is `9447abca7c045c2cde928433ec8a3fe10895639b`, tree `ef461682abec08241d6f5c5afc236b1615a7c30d`. Relevant reconstructed Pascal source hashes are recorded in [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

Both probes, expected outputs, and comparators are included in the default clean verification manifest at local revision `130d6c7e06f133d9cf263ffe804fbfda7bad442b`. That manifest integration has not yet been rerun in a full clean suite; results above are from the focused command.

## Remaining limits

- Repeated touch after first-use message, live message timer progression/expiration, and corresponding ordered sidebar/display cell writes remain open.
- This direct callback capture does not exercise the callbacks through integrated gameplay or compare real gameplay timing, collision order, or caller-specific source-stat behavior.
- No authentic shipped `ZZT.EXE` comparison was performed.
- The focused result does not alter the 54-case acceptance inventory, provide integrated fixture credit, or close E2-04.
