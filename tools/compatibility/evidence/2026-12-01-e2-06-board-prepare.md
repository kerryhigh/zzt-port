# E2-06 BoardPrepareTileForPlacement differential

**Evidence class:** direct compiled Pascal (**D**) plus direct Pascal/production differential (**DP**), supplemental to E2-06-AC001. AC001 and E2-06 remain partial.

## Finding and implementation

The reconstructed `GAME.PAS::BoardPrepareTileForPlacement` calls `BoardDrawTile(x, y)` unconditionally after choosing its result. The Android editor adapter previously returned immediately when the target was stat 0 (the player), skipping that redraw. The shared engine now implements `zoo_board_prepare_tile_for_placement`; the Android adapter delegates to it, preserving the Pascal branch order and unconditional redraw.

`STATPREP.PAS` calls the original compiled Pascal routine in four controlled board states. Its only instrumentation replaces `VideoWriteText` with a callback that counts draws. It sets deterministic board/stat fields, invokes the original routine, and captures the result, tile fields, stat count/order fields, tick index, and draw count. No reconstructed Pascal gameplay source or behavior was changed.

## Results

Two fresh Turbo Pascal 5.5 sessions emitted byte-identical 119-byte DOS-CRLF captures. The direct production comparison matched **44/44 fields** over four real routine calls, with no unexplained differences:

- Player/stat-0 target: placement refused, player tile preserved, one draw callback observed.
- Object/stat target: stat removed, under-water tile restored, follower/leader references adjusted, current stat tick decremented, and two draw callbacks observed (the `RemoveStat` draw plus the unconditional outer draw).
- Non-stat solid target: element cleared to empty while the original color byte remained unchanged; one draw callback observed.
- Non-stat water target: source-defined placeable-on-top water and color remained intact; one draw callback observed.

The full runtime compatibility suite passed with exit 0. Windows Release x64 builds of `zzt_core`, `ZZT.exe`, and all three test targets succeeded; CTest passed 3/3 (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, `win32_pcm_pascal_drum_timing`). Android `assembleDebug` passed using Gradle 8.11.1 and NDK 27.2.12479018 for arm64-v8a. No Android device/emulator run was performed.

This verifies only the four listed placement states. It does not verify the complete editor workflow, all callers, board cleanup, other stat IDs, or the broader E2-06 allocation/alias histories. It adds no acceptance case, does not close AC001/E2-06, and receives no clean-suite or E2-10 integrated-fixture credit.

## Reproduction and provenance

Focused Pascal/runtime command (supply a local DOSBox-X 2026.10.01 executable path):

    .\tools\pascal-compat\verify.ps1 -BoardPrepareOnly -PascalToolchain 'build\pascal-compat-run\Z' -DosboxExecutable '<DOSBox-X executable>'

The command compiled the untouched Pascal engine and probe, ran two fresh DOSBox-X sessions, rebuilt/ran the runtime compatibility suite, and performed the D/DP comparison. Exit code: **0**.

Platform build results were captured on the same source tree. Windows used Visual Studio 2022 / MSBuild 17.14.19, Release x64; build exit code 0 and CTest exit code 0 (3/3). Android used the workspace-cached Gradle 8.11.1 distribution with `assembleDebug --offline`; build exit code 0. The produced APK remains an ignored build artifact.

- Untouched reconstructed Pascal source manifest: `tools/compatibility/reference_source_hashes.sha256`, SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`.
- Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; `TURBO.TPL` SHA-256: `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`.
- DOSBox-X file version 2026.10.01; executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`.
- Node.js v22.19.0; Python 3.13.7.
- Tested source commit: local `3f03af82309d65fe421418caefc1bf7ecad05a9b`, tree `04c062428b565b781c977f6adcfbefb64aa2675c`; its code checkpoint is published on [zzt-port](https://github.com/kerryhigh/zzt-port/commit/cf3072e4fc2dce4a35dd82b2918f664dbbfa359f) with the exact same tree.
- Retained Pascal capture: [`2026-12-01-e2-06-board-prepare.out`](2026-12-01-e2-06-board-prepare.out), 119 bytes, DOS CRLF, SHA-256 `330CD7473B0E955695BB8BDB168BBD0D216CF33B4FA1350861C9043849272F82`.
- Generated production module: `build/runtime-compatibility/oop_movement.wasm`, 238,891 bytes, SHA-256 `2329BC770388E45C01AF3D17DB90C7A9A2C5B795AEA00745E4A9A44849B8B6CE` (local ignored artifact; regenerate with the focused command).
