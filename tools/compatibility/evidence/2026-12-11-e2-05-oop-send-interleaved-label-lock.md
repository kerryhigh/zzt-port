# E2-05 AC002: interleaved duplicate `#SEND` search

**Result:** Supplemental direct compiled-Pascal and production differential passed. E2-05-AC002 remains partial; no acceptance case, integrated fixture, clean-suite, or blocker-closure credit is added.

The new route sets up four object stats and executes a real `#SEND VILLAIN:GO` through `OopExecute`. The first matching object name has no `:GO` label. The next duplicate has the label but is locked. The final, case-insensitive duplicate is unlocked and has the requested label. The sender continues through `#CYCLE 5` and `#END`; the eligible recipient enters at byte position 8 and executes `#CYCLE 9` and `#END`. The unmatched and locked objects retain their initial cursor and cycle values.

The captured Pascal row is:

```text
Z 5 -1 31 0 0 3 30 0 0 4 27 1 8 -1 9 27 0 4 91 1234 0
```

The first 21 fields describe the new route. The comparator also checked all prior `#SEND` routes. **Two fresh DOSBox-X oracle sessions** produced identical 455-byte `OOPSEND.OUT` files (SHA-256 `C01A58AA6C2B2A728B4516D2DC1B046B0E2EA971D832BB5C989A0C575EB8E732`). The D/DP comparator matched all **17 rows and 170/170 fields**, including the new route's 21/21 fields, with zero unexplained differences. The focused shared runtime suite exited 0. The source-inventory audit passed with the frozen 58 acceptance IDs and 178/178 executable OOP branch routes unchanged.

The direct probe compiles the unchanged reconstructed `OOP.PAS` (SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`). `OOPSEND.PAS` controls scripts, stat values, lock state, health, and RNG seed, replaces only `VideoWriteText` with a no-op callback, and captures state. No Pascal gameplay semantics were patched. Production runs the shared `zoo_oop_execute` and `zoo_oop_send` code; the comparison observes cursor, cycle, script length, lock, stat count, health, and RNG fields.

## Verification record

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe`
- Exit: 0; two fresh oracle runs were byte-identical, runtime suite passed, and D/DP comparison passed.
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Production capture: ignored build artifact `build/runtime-compatibility/oop_label.wasm`, 103,906 bytes, SHA-256 `9ABAD17FCB491645296EF9BC24314CEA33620A6EC803001F1B09DE15E0F84170`.
- Source revision: local `78a931dd37ebfbfa0764f850044a256ae95f6fab` (tree `5b0c815dfdc11185b320007f78e18b9e528fcf9c`); published checkpoint [`6a33bbec1c9a1b9eb871c6a05e1cfa6b3bbccf59`](https://github.com/kerryhigh/zzt-port/commit/6a33bbec1c9a1b9eb871c6a05e1cfa6b3bbccf59).

The raw oracle output is checked in as [`2026-12-11-e2-05-oop-send-interleaved-label-lock.out`](2026-12-11-e2-05-oop-send-interleaved-label-lock.out). This focused result does not replace the E2-11 fresh-staging verification gate.
