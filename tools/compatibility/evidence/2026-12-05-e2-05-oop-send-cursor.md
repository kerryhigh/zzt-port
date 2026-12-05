# E2-05 AC002: `#SEND` cursor, length, and lock state

**Status:** supplemental evidence; AC002 remains partial.  
**Evidence classes:** direct compiled Pascal (D), direct differential (DP), shared runtime regressions (P).

The existing five-route `OOPSEND.PAS` probe now captures script cursor, data length, and lock state alongside its send result and cycle values. The routes cover positive self-send, negative locked event send, duplicate locked/open named targets, parsed self-send through `OopExecute` with its real `DataPos` passed by reference, and parsed cross-object send followed by target execution. Production uses `zoo_oop_send` and `zoo_oop_execute` directly.

Two independent focused runs passed. Each run compared all five routes and 28 values with zero unexplained mismatches. The raw compiled-Pascal output was byte-identical between runs: 80 bytes, SHA-256 `7891AD37D66A0C016DA192CE5E46150C34DF89B6E8151DED0DCB1AF9F4108304`. The shared runtime suite passed in both runs (exit code 0).

```text
S 1 7 17 1
E 0 0 17 1
X 0 0 1 8 0
D 17 -1 43 1
Q 5 -1 34 0 0 1 8 -1 9 30 0
```

The exact oracle bytes are preserved in [`2026-12-05-e2-05-oop-send-cursor.out`](2026-12-05-e2-05-oop-send-cursor.out). Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`. DOSBox-X 2022.09.0 executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`. The production capture was `oop_label.wasm`, SHA-256 `3B724AE5D1DF6FE66517A1B18A4CED0EA6547D457715CA93294CD5FEC54331A2`.

Reference gameplay source was unchanged: `OOP.PAS` SHA-256 `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. Probe setup selects fixed scripts and lock states, silences video output, and captures defined state after the original Pascal call. No expected gameplay values or Pascal semantics were altered.

Reproduce with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This expands the existing `#SEND` route evidence only. It does not close the full per-command matrix or the remaining compound parser, lock, recursion, termination, malformed-input, RNG/sound, and interaction requirements, and earns no E2-10 fixture or clean-suite credit.
