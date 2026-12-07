# E2-05 supplemental `#BECOME` dynamic-stat differential

**Result:** Passed for the frozen `E2-05-BR-OOP-0430` `Cycle >= 0` route. `E2-05-AC002` remains partial; this adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure.

## What was verified

The direct Pascal probe now runs three real `OopExecute` commands: `#BECOME SOLID`, `#DIE`, and `#BECOME TIGER`. The third case resets `Board.Stats[1]` to `StatTemplateDefault`, captures the empty under-tile, places an object at (10,10), sets a 3-cycle script stat with nonzero P1/P2 values, and executes `#BECOME TIGER`. It captures the resulting element/color, stat count, cursor, new stat fields, under-tile, and player position.

Two fresh DOSBox-X sessions produced byte-identical 93-byte output. The raw output is pinned at [`OOPBD.OUT`](../../pascal-compat/oracle-outputs/OOPBD.OUT), SHA-256 `E25AD6A366C28E560E529ED6887AA679874280D38EBF94BC2F0F9D01A8D0F89A`:

```text
1 21 15 0 14 30 12
2 0 112 0 5 30 12
3 42 11 1 14 10 10 2 0 0 0 0 0 -1 -1 0 0 1 0 0 30 12
```

The production comparator matched 3/3 routes and 36/36 fields, including all 22 fields in the dynamic Tiger case. The runtime suite also passed with hard assertions for the Tiger element 42, color 11, one stat at (10,10), cycle 2, default zeroed parameters, follower/leader -1, nil script data, empty under-tile, cursor 14, and player position (30,12).

## Harness setup and intervention

An initial production capture appeared to delete the object without creating a Tiger. Inspection showed the focused C harness was resolving `zoo_stat_add` and tile damage as no-op WebAssembly imports, and it did not provide the production default stat template. This was a harness limitation, not an engine differential. The harness now source-extracts the production `zoo_stat_add`, `zoo_stat_get_id`, `zoo_board_damage_tile`, `zoo_board_damage_stat`, and `zoo_stat_remove` functions. Its `zoo_stat_template_default` initializer matches `zoo_game.c`; Tiger test metadata uses the source-defined color 11 and cycle 2. Tile drawing remains a no-op capture boundary. No Pascal gameplay semantics or expected oracle values were changed.

The Pascal probe's only interventions are a quiet `VideoWriteText` callback, a fixed `TickSpeed`, controlled in-memory board/stat/script setup, and writing the selected state fields to `OOPBD.OUT`. `WorldCreate`, `BoardCreate`, `OopExecute`, `OopPlaceTile`, and the production allocation/removal path execute from their respective source implementations. This is direct compiled-Pascal plus source-derived setup, direct differential, and a production-only regression assertion (D+S+DP+P). It is not integrated replay evidence.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopBecomeDieOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused verifier compiles the reconstructed Pascal engine and probe with Borland Turbo Pascal 5.5, repeats the capture in a fresh DOSBox-X session, checks the pinned raw output, runs the shared runtime suite, then compares against the production OOP harness. The recorded run exited 0. Tool versions/hashes: TPC 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); `TURBO.TPL` SHA-256 `98D24B53817139CB83B7F4ED2723DE103772AF93A43C9E1E9D8D6D01298B6949`; DOSBox-X 2022.09.0 (SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

The production WASM capture was 88,333 bytes, SHA-256 `94955C95CFF03E9ED57E7B10C81AD9B31A8B2101EA983BC74D3869D759A51059`. Tested code is local checkpoint `9c7a4bd692928d1ef7d74bc405d80d4022b0deea`, tree `05b7f79e58a189d7792e856ecc54671af61d49bb`; publication through the authorized GitHub integration is pending. Reference source hashes: `OOP.PAS` `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`; `zoo_oop.c` `A0FE2B6FE61DB75957BD0306334D56875022B686F106623B1E8C0F4570315300`; `zoo_game.c` `818A946B962E9B8ABACC88303316D996B75C86C64131F9A4C6B6C9D165F1F9C7`.

This verifies the static and dynamic `OopPlaceTile` cycle branches for the tested `SOLID` and `TIGER` targets. Other dynamic elements, allocator histories, and integrated script interactions remain within the existing partial E2-05 requirements.
