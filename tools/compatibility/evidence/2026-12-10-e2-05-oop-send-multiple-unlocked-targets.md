# E2-05 AC002: multiple unlocked duplicate #SEND targets

Date: 2026-12-10 UTC  
Status: supplemental direct-Pascal/production evidence; AC002 remains partial and E2-05 remains open.  
Evidence classes: direct compiled Pascal (D), direct differential (DP), and shared runtime regressions (P).

## Case and result

The existing `OOPSEND.PAS` fixture now adds a named `#SEND VILLAIN:HELLO` route with four stats: the sender, a locked `@VILLAIN` target, then two unlocked duplicate `VILLAIN` targets. The unlocked names and labels use mixed case. The original scan in `OOP.PAS:487-513` continues through all matching labels; it skips the locked target and assigns byte position 8 to both eligible targets. The sender then reaches `#CYCLE 5`; each target executes its own label and reaches cycles 7 and 9.

The added `W` row compares 22 fields: sender cursor/cycle/length/lock; locked-target cursor/cycle/length/lock; both unlocked targets' starting and final cursors, cycles, lengths, and lock values; stat count; health; and both words of `RandSeed`. It matches the pinned expected row exactly. The full existing comparator now checks **149/149 fields** across 16 rows. The locked target remains at `DataPos=0`, `Cycle=3`, `P2=1`; both unlocked targets start at `DataPos=8` and finish at `-1`, with cycles 7 and 9; the sender finishes at `Cycle=5`, `DataPos=-1`.

Two complete focused verifier runs passed. Each run executed the direct Pascal probe in two fresh DOSBox-X sessions and confirmed the captures were byte-identical. Across both runs this is **4/4 direct Pascal sessions**, **2/2 repeatability pairs**, **2/2 focused Pascal/production comparisons**, and **2/2 shared runtime-suite executions**. A separate comparator replay also passed, for **3/3 total differential invocations** at 149/149 fields. The preserved 400-byte direct output SHA-256 is `775B68396E1A7042373757E92CD20678351BFFB32822F7A9F8F4D7C7AB6DA818`. The production capture WASM is 102,447 bytes, SHA-256 `F49E19020BD792B68341F0284C719010B1C982530197D6A893079449E9266566`.

No gameplay source changed: reconstructed `OOP.PAS` remains SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; shared `zoo_oop.c` remains SHA-256 `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`. The only oracle interventions are deterministic board/stat/script setup, a fixed `RandSeed=1234`, and the existing no-op `VideoWriteText` callback. No sound, clock, allocator, or gameplay behavior was patched. The seed is unchanged by this route.

## Reproduction

Run the focused verifier twice:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe
```

Each invocation exited 0. The verifier compiles the unchanged reconstructed Pascal source with Borland Turbo Pascal 5.5, repeats the output in a fresh DOSBox-X session, runs the shared production runtime suite, and calls `compare-oop-send.js`. An additional independent replay used:

```powershell
node tools/pascal-compat/compare-oop-send.js build/pascal-compat-oop-send-cursor/OOPSEND.OUT build/runtime-compatibility/oop_label.wasm
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7.

The tested source checkpoint is local commit `9d0629df1ae4362c852e79013f4d23dc1fdd4aa9` (tree `e87fe507b06e321f234d9cde1e71a15d745ed8da`), published through the connected GitHub integration as [`9698049ea3124fcd9f19c40f7a15db4029b9aadb`](https://github.com/kerryhigh/zzt-port/commit/9698049ea3124fcd9f19c40f7a15db4029b9aadb) with the same tree and mapped parent.

This fills the previously noted second-unlocked-duplicate layout within existing AC002 scope. It adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker-closure credit. The complete OOP command/state matrix and other malformed-input, parser, sound/RNG, recursion, termination, and compound interactions remain outstanding.

The exact direct-Pascal output is preserved in [`2026-12-10-e2-05-oop-send-multiple-unlocked-targets.out`](2026-12-10-e2-05-oop-send-multiple-unlocked-targets.out).
