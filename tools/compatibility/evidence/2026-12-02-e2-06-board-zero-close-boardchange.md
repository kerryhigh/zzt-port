# E2-06: zero-length stat aliases across BoardChange

**Evidence:** direct compiled Pascal (**D**) plus direct Pascal/production differential (**DP**), supplemental to frozen acceptance case E2-06-AC001. The 54-case inventory remains frozen; AC001 and E2-06 remain partial.

## Result

This extends the zero-length Data lifecycle probe through the original two-board transition path. Board 0 contains a non-null zero-length object stat and a cloned stat sharing its Data pointer. Board 1 is created through the reconstructed engine. The probe then runs the unmodified GAME.PAS BoardChange routine three times: from board 1 to board 0, back to board 1, and to board 0 again.

At both captured board-0 checkpoints, both DataLen values remain zero, both Data pointers remain non-null, and the two stats retain the same logical alias. Two fresh Turbo Pascal sessions produced byte-identical seven-row output. Production matched **35/35 normalized fields**, including the original create/close/open/clone/reopen snapshots and the two BoardChange snapshots. The serializer and focused runtime suites exited 0.

The production sidecar remains runtime-only and per-board. It preserves logical zero-length alias groups through actual zoo_board_change calls without changing .ZZT, .SAV, or .BRD serialization. Numeric host pointers are not compared.

## Reproduction

    powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardZeroAliasOnly -PascalToolchain '<private Turbo Pascal 5.5 directory>' -DosboxExecutable '<DOSBox-X executable>'

Exit code: **0**. The runner compiles the unmodified reconstructed engine and ZCLSALI.PAS, runs two fresh DOSBox-X sessions, requires byte-identical captures, executes the serializer suite, and compares the capture with the shared-engine harness.

Direct-Pascal interventions were limited to deterministic WorldCreate/BoardCreate/zero-length AddStat setup, the quiet VideoWriteText callback, and output capture. BoardClose, BoardOpen, BoardChange, and AddStat gameplay routines were not changed or instrumented.

## Provenance

- Untouched GAME.PAS SHA-256: 38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596.
- Reference source manifest SHA-256: e9fcbb6ad5557c63cb07d884091d0e76bba22e58f136aaa120f1bcd9e3266538.
- Turbo Pascal 5.5 TPC.EXE SHA-256: 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; TURBO.TPL SHA-256: 98d24b53817139cb83b7f4ed2723de103772af93a43c9e1e9d8d6d01298b6949. These proprietary files remain local and are not distributed.
- DOSBox-X file version 2026.10.01; executable SHA-256: b8d6a5d0fb7c6c3bb4ce18bb3e306eed77f0865b898e262322ac94c7d11971d3.
- Node.js v22.19.0; Python 3.13.7.
- Production serializer harness: 53,045 bytes; SHA-256 8af88317e4a0d99f31efa4511b9bde6c3441af3363f786be79fd01cf0d7ccaa2 (ignored local build artifact).
- Captured Pascal output: [2026-12-02-e2-06-board-zero-close-boardchange.out](2026-12-02-e2-06-board-zero-close-boardchange.out), 134 bytes, seven DOS CRLF rows; two sessions were byte-identical.
- Production engine implementation is local commit df49eee55a0a2af17267df39b5898081221de63d. Tested probe checkpoint cf99d2632a33c0b287c00c994e3c6370201cda2d (tree 8149b26663284dce88186ea52d053f57ff44313e, parent 29aea189e8531120e334316a5eadea3e58dec70f); published through the connected GitHub integration as [99546f753e0616bd4b97463ef74a2fdfc3147a7c](https://github.com/kerryhigh/zzt-port/commit/99546f753e0616bd4b97463ef74a2fdfc3147a7c) with the exact local tree.

## Scope limit

This verifies the zero-length Data alias across three actual BoardChange calls. Other allocator/free histories, remaining AddStat/RemoveStat/MoveStat variants, #BIND selectors, board cleanup routes, and editor mutations remain open under AC001. It earns no clean-suite, E2-10 fixture, acceptance closure, or blocker-closure credit.
