# E2-04 Tiger callback branch outcomes

## Result

The direct compiled-Pascal `ElementTigerTick` probe now covers four controlled routes. The two fresh DOSBox-X sessions produced byte-identical 493-byte captures. The production comparator matched all 100 captured fields across the four routes, and the shared runtime compatibility suite exited 0. The five existing frozen Tiger branch rows have updated source-derived true/false/not-reached route maps. No acceptance IDs were added; E2-04 remains partial, and no integrated-fixture or clean-suite credit is claimed.

| Route | Seed | First `Random(10)` | P2 | Outcome exercised |
| --- | ---: | ---: | ---: | --- |
| `blocked-vertical` | 330 | 0 | 0 | Chance true; vertical shot blocked; horizontal fallback runs |
| `star-horizontal` | 330 | 0 | 128 | Star selection; x-distance false; horizontal shot succeeds |
| `threshold-false` | 526 | 1 | 0 | `(Random(10) * 3) <= (P2 mod $80)` false; shot block skipped |
| `vertical-shot-success` | 330 | 0 | 0 | Vertical bullet succeeds; `shot=true` skips horizontal fallback |

The branch maps remain **S-derived**: the reconstructed Pascal routine does not expose its local Boolean values. The comparison evidence is direct compiled Pascal (**D**) plus a direct production differential (**DP**). The shared runtime regression is **P** evidence. This is selected callback coverage, not complete Tiger or integrated gameplay coverage.

## Captures and toolchain

- First raw oracle capture: [`2026-12-09-e2-04-tiger-branch-outcomes-1.out`](2026-12-09-e2-04-tiger-branch-outcomes-1.out), 493 bytes, SHA-256 `B5E899BC3D5006C44DACCE56240DA694BC61CEF49E7C245C3F317D464E1B2B2F`.
- Repeat raw oracle capture: [`2026-12-09-e2-04-tiger-branch-outcomes-2.out`](2026-12-09-e2-04-tiger-branch-outcomes-2.out), byte-identical to the first. Raw DOS CRLF line endings are preserved.
- Production capture: `build/runtime-compatibility/oop_movement.wasm` (ignored generated output), 292,013 bytes, SHA-256 `A6E23682764AF58EFCE90142E9EA1652A871BD820D495A1332553042C21C8526`.
- Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7; NDK 27.2.12479018 / Clang 18.0.3. Toolchain binaries are external and are not distributed with the repository.
- Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TigerTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'`. Exit code: 0.

## Oracle interventions

The probe compiles the preserved reconstructed Pascal units and calls the original `ElementDefs[E_TIGER].TickProc`. It sets deterministic `RandSeed`, board/player/Tiger state, and target occupancy, and redirects only `VideoWriteText` to a no-op to keep display output out of the capture. The callback and random routine are not replaced. `FindSeed3` deterministically selects seeds whose initial Pascal random results are recorded, then `RandSeed` is reset immediately before the actual callback. Each direct session runs separately in DOSBox-X. The production harness uses matching seeded callback inputs and captures stat, tile, projectile, and random-order fields.

## Remaining scope

All four routes match D/DP and cover both outcomes of the five mapped branch sites, including the previously missing threshold-false and successful vertical-shot outcomes. This does not prove untested Tiger interactions, full engine equivalence, the authentic shipped `ZZT.EXE` behavior, E2-10 replay coverage, or E2-11 clean-staging verification. E2-04-AC001 and AC003 remain partial.
