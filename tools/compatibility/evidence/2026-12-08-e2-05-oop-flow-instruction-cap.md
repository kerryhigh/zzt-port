# E2-05 AC002: bounded OOP self-label loop

Date: 2026-12-08 UTC  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial and E2-05 remains open.  
Evidence class: D+DP, with the shared production runtime regression suite (P).

## Case and result

The existing `OOPFLOW.PAS` probe now includes a bounded self-label loop:

```text
\r:LOOP\r#GIVE SCORE 1\r#SEND LOOP\r
```

`OopExecute` runs twice with `Board.Stats[1].DataPos` passed by reference. Reconstructed Pascal `OOP.PAS:823` ends its command loop after `insCount > 32`, so each execution may dispatch 33 commands. The first call reaches Score 17 with `DataPos=21`; the next call resumes the loop, resets its local command count, and reaches Score 33 with `DataPos=0`.

Two complete focused runs each passed direct compiled-Pascal capture, production differential, and the shared runtime compatibility suite. All **13/13 cases and 351/351 captured fields** matched on each run. The two Pascal outputs were byte-identical; SHA-256: `B3536D8B269FAB955F02E0BCE01BB1CE146C3EAEBC0CC8677B19D2FC63F984D9`. The original eleven flow rows are unchanged from the pinned 2026-12-05 output, which remains preserved separately.

The first attempt exposed a test-harness setup gap: production `#GIVE` invokes the sidebar callback. The flow capture now initializes the normal no-op sidebar callback, matching the Pascal probe's `QuietWrite` display suppression. No gameplay implementation or expected Pascal behavior was changed.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopFlowOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Run the command twice. Both invocations exited 0. Each captured 13 direct-Pascal rows, compared them against actual shared `zoo_oop_execute`, and ran `tools/runtime-compat/verify.ps1` successfully.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Node.js v22.19.0; Python 3.13.7. Reconstructed `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. Production comparison module `oop_label.wasm` SHA-256: `46D2DEBFB4A8C4C5B1980675267B461073099EC78BF7F8AE8E1CE0EEAE84F913`.

The only oracle intervention was deterministic probe setup and suppressed display output. The preserved Pascal gameplay source was untouched; the production harness invokes real LibZoo OOP execution. No RNG, clock, allocator-history, sound, or integrated-game-loop behavior is claimed by this case.

This extends only the existing finite E2-05-AC002 requirement. It adds no acceptance ID, integrated fixture, clean-suite credit, or blocker-closure credit; the full command/state and compound-interaction matrix remains outstanding.
