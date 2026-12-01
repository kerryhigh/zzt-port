# E2-06 shared-script stat removal and allocator reuse

**Evidence:** direct compiled Turbo Pascal 5.5 (**D**) and direct Pascal/production comparison (**DP**), supplemental to E2-06-AC001 through AC004. The acceptance cases remain partial.

## Result

The new STATRMV.PAS probe calls the reconstructed engine's original RemoveStat and AddStat routines. It creates four ordered stats, with the first two sharing a 27-byte script block and the other two owning separate blocks. It removes one owner, captures the surviving alias and its script byte, ordering, link fields, tick index, and restored under-tile, then removes the last owner. A later 27-byte AddStat records whether allocation reused that released block and captures all replacement bytes.

Two fresh Pascal sessions produced byte-identical captures. The direct comparison against zoo_stat_remove and zoo_stat_add matched **95/95 fields**, including both removal transitions, all surviving stat fields, restored tiles, CurrentStatTicked, alias retention/release, the allocator reuse relationship, and all 27 copied bytes. The focused runtime compatibility suite also passed (exit 0). No numeric host pointers were compared.

This covers one controlled shared-alias history only. It does not close E2-06: other stat IDs and alias counts, MoveStat, board preparation/cleanup, alternate free orders, text-window allocations, and broader script-binding histories remain open. No clean-suite or E2-10 integrated-fixture credit is claimed. The reconstructed gameplay source was not modified; instrumentation is confined to the probe and production test harness.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -StatRemoveOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'

The command compiled the untouched Pascal engine, ran two fresh DOSBox-X Pascal sessions, ran the production runtime suite, and completed the D/DP comparison. Exit code: **0**.

- Turbo Pascal 5.5 TPC.EXE SHA-256: 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909.
- DOSBox-X 2022.09.0 executable SHA-256: B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6.
- Node.js v22.19.0; Python 3.13.7.
- Source checkpoint: local 899519cef915511c687bff652646a9e03fcd7e8e, tree 56a8c4c293856d1573696805e7bf0973a499e0b5; published on https://github.com/kerryhigh/zzt-port/commit/0196074d122184ad7237dff327757316709c0a94 with the exact same tree.
- Retained direct Pascal capture: 2026-12-02-e2-06-stat-remove-alias.out, 255 bytes, DOS CRLF, SHA-256 F218FF4FE1C7898C12E4C6E56DDBA6A98463CEF15F78B342A9C0E75F2B3054AE.
- Generated production capture: build/runtime-compatibility/oop_movement.wasm, 234,012 bytes, SHA-256 C14CB77B116B4043F7D6B4980E27611DBE3DE14DEB5A6FF8BDFE7C3ADB2104E1.
