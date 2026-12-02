# E2-06: zero-length Data alias across BoardClose and BoardOpen

**Evidence:** direct compiled Pascal (**D**) plus direct Pascal/production differential (**DP**), supplemental to frozen acceptance case E2-06-AC001. The 54-case inventory remains frozen; AC001 and E2-06 remain partial.

## Result

GAME.PAS::AddStat accepts a template with non-null Data and DataLen = 0. In the original engine, that pointer remains non-null after BoardClose and BoardOpen; cloning the stat with AddStat preserves the logical alias through another close/reopen. Production previously cleared this zero-length pointer when resetting the board data heap.

The shared engine now records logical zero-length alias groups in runtime-only zoo_world metadata and restores them after board reopen. The sidecar is not serialized and does not change .ZZT, .SAV, or .BRD layouts. The comparison tests alias relationships and nullness; it never compares numeric host pointers.

Two fresh Turbo Pascal sessions emitted identical five-row captures. The production comparator matched **21/21 normalized fields** in the created, closed, opened, clone, and reopened snapshots. The focused serializer suite and runtime compatibility suite exited 0. The Android debug and Android test APK builds passed; the Windows Release x64 build and all three CTest checks passed. These are focused regressions and platform build checks, not a clean Engine 2.0 suite or integrated replay credit.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardZeroAliasOnly -PascalToolchain '<private Turbo Pascal 5.5 directory>' -DosboxExecutable '<DOSBox-X executable>'

Exit code: **0**. The focused stage compiles the unmodified reconstructed engine and ZCLSALI.PAS, runs two fresh DOSBox-X sessions, requires byte-identical output, runs the serializer suite, and compares the first capture against the production C harness.

Direct-Pascal interventions were limited to deterministic setup (New(IoTmpBuf), WorldCreate, the zero-length stat template), quiet VideoWriteText, and writing the capture file. No reconstructed gameplay routine or behavior was modified.

## Provenance

- Untouched GAME.PAS SHA-256: 38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596.
- Reference source manifest SHA-256: e9fcbb6ad5557c63cb07d884091d0e76bba22e58f136aaa120f1bcd9e3266538.
- Turbo Pascal 5.5 TPC.EXE SHA-256: 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; TURBO.TPL SHA-256: 98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949. These proprietary files remain local and are not distributed.
- DOSBox-X file version 2026.10.01; executable SHA-256: b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3.
- Node.js v22.19.0; Python 3.13.7.
- Production serializer harness: 52,452 bytes; SHA-256 0638e0ff1066c863c21dbb84b4cbd7a2271ff1a867d3b6d732b4a7450b31cded (ignored local build artifact).
- Captured Pascal output: [2026-12-02-e2-06-board-zero-close-alias.out](2026-12-02-e2-06-board-zero-close-alias.out), 84 bytes, five DOS CRLF rows; two sessions were byte-identical.
- Tested local source commit df49eee55a0a2af17267df39b5898081221de63d (tree 5d0ccbabc4c38618f08f5aa696c347132504473c, parent 7007114c517324735f888aa35bff4f698c6180b1); published through the connected GitHub integration as [bb577a2d9c16ab3d6f2d911772c3f4959ea27037](https://github.com/kerryhigh/zzt-port/commit/bb577a2d9c16ab3d6f2d911772c3f4959ea27037) with the exact local tree.

## Scope limit

This verifies one zero-length Data lifecycle and alias path. Other allocator/free histories, BIND selectors, AddStat/RemoveStat variants, board cleanup routes, and editor mutations remain open under AC001. It earns no clean-suite, E2-10 fixture, acceptance closure, or blocker-closure credit.
