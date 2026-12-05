# E2-05 unknown OOP counter route

**Acceptance case:** E2-05-AC002 remains partial. This verifies the existing `counterPtr <> nil` false route at `OOP.PAS:677`; it adds no acceptance ID, integrated-replay credit, clean-suite credit, or blocker closure.

## Result

Two direct Turbo Pascal 5.5 sessions produced byte-identical output (SHA-256 `A1AF48CFEB82DB0BC5217CB52A7E0890E630CED7515BE47DD404454875BDFF6D`). The production comparison passed in both focused runs: 2/2 commands and 20/20 captured counter, cycle, and cursor fields per run. Both complete shared-runtime verification invocations exited 0.

```text
1 91 92 93 94 95 96 5 -1 35
2 91 92 93 94 95 96 5 -1 35
```

Case 1 executes `#GIVE MYSTERY 9 #CYCLE 77`; case 2 executes `#TAKE MYSTERY 9 #CYCLE 77`. Each has a following `#CYCLE 5` line. All six seeded world counters remain unchanged, the command on the same line is skipped, and execution reaches the next line. The captured `DataPos` is `-1` and `DataLen` is `35` in both cases.

## Reproduction and interventions

Run from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopUnknownCounterOnly -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

The focused runner compiles the untouched reconstructed `SRC\ZZT.PAS` with Borland Turbo Pascal 5.5 and runs `tools/pascal-compat/OOPGIVU.PAS` under DOSBox-X 2022.09.0. The probe creates a world and board, sets one Object stat with `DataPos` passed by reference, seeds the six counters to 91 through 96, and fixes the two script byte strings. Its `VideoWriteText` hook suppresses display writes only. No reference gameplay source was modified; no RNG or hardware sound output is used. The production side calls the actual shared `zoo_oop_execute` routine with equivalent state and compares all ten captured fields per case.

The raw Pascal output is preserved at [`2026-12-05-e2-05-oop-unknown-counter.out`](2026-12-05-e2-05-oop-unknown-counter.out). The probe source SHA-256 is `12FB33B4F8CD90A3646E8911225B38D2298102DDAE716F119D9B794AA4A6272C`. The production capture used `build/runtime-compatibility/oop_label.wasm` (80,351 bytes; SHA-256 `6578BB9579072260FAFA4FF03BFC08FC962DCB7AAD14C897AECAD61301B114BB`).

The verifier command above also runs the complete shared-runtime regression suite; both focused invocations passed. This focused result does not establish complete OOP parser/state compatibility or cover other malformed values, counter spellings, allocations, or compound command interactions.
