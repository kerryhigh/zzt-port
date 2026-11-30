# E2-04 ElementSlimeTouch direct differential

## Result

**One focused direct Pascal/production route passed: 1/1 case and 19/19 compared fields.** This is partial D/DP/P callback evidence. No acceptance ID, clean-suite run, E2-10 fixture, or blocker closure was added.

The existing DAMAGE.PAS probe directly calls the reconstructed Pascal E_SLIME TouchProc. Its preserved output from clean run 2026-11-29-c785d2a-clean-suite is DAMAGE.OUT, 385 bytes, SHA-256 52b148b5f0f1d2155348ddfd6a1921f050208bb99cecbf96ae73e9677839faed.

The fresh comparator called the production zoo_e_slime_touch through the LibZoo element table and matched:

- Player health, player element and color.
- Replaced tile element and retained color.
- Message length and remaining stat count.
- Sound priority, length, and all eight queued bytes.
- Both touch deltas.

The resulting row is health 100, player element/color 4/31, touched tile element/color 23/58, empty message, zero remaining non-player stats, priority-3 sound bytes [64,1,16,1,80,1,48,1], and deltas (2,-1). The callback queues its priority-2 scrape after DamageStat; the higher-priority damage sound remains selected, matching Pascal.

The production runtime compatibility suite passed with exit code 0. Its production snapshot was built from source/harness commit b29841e8b62962be86e2222d25a5d6402df6f88e (tree a729cdc6949962c9af3d8f08930a77cf9f47f139): oop_movement.wasm, 207,474 bytes, SHA-256 9d1f4291ce2fa20d2078963940f559e7fbb25844a80605e8edc6050fcf1013de.

## Controlled setup and limits

The production capture mirrors DAMAGE.PAS ResetScene: player state, player tile color $1F, default health 100, Slime at (11,10) with color $3A, its stat under-tile Empty/$70, sound priority -1, and touch deltas (2,-1). The capture and comparator are test infrastructure; no shared gameplay implementation changed.

This verifies one Slime-touch route and its sound-priority interaction. Other Slime contexts, source-stat arrangements, and integrated interactions remain open. DAMAGE.PAS also retains its nonlethal/lethal DamageStat regressions; those are not counted as additional direct differentials for ElementSlimeTouch.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
    node tools/pascal-compat/compare-slime-touch.js build/pascal-compat-verification/DAMAGE.OUT build/runtime-compatibility/oop_movement.wasm

The complete Pascal clean suite was not rerun for this focused comparison. The existing direct Pascal output was reused; the focused comparator was added to tools/pascal-compat/verify.ps1 for future suite runs.
