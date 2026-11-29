# E2-04 ElementEnergizerTouch repeated-pickup differential

**Date:** 2026-11-29  
**Acceptance status:** E2-04-AC003 remains partial; no frozen acceptance case or blocker is closed.  
**Evidence:** directly compiled reconstructed Pascal (**D**) compared with shared production (**DP**); production-only assertions are recorded as **P**.

## Coverage

The focused fixture invokes the original `ElementDefs[E_ENERGIZER].TouchProc` twice in one controlled world. The first tile at `(11,10)` takes the `MessageEnergizerNotShown = true` path. A second Energizer at `(12,10)` is then picked up with the flag already false, exercising the repeated-pickup path without resetting the world or the active sound queue.

Each pickup compares the existing 18 state fields, all 30 active message bytes, and the complete 112-byte logical sound queue. The two rows therefore compare **320/320 fields**: 36 state fields, 60 message bytes, and 224 sound bytes. The repeat row confirms the first message and timer stat remain unchanged, the one-time-message flag stays false, the Energizer duration is set to 75, and the priority-9 tune is queued again. The fixed object receives `ALL:ENERGIZE`; its script position remains captured after both calls. Device audio is outside this evidence.

| Pascal output row | Production route | Compared fields |
| --- | --- | ---: |
| `energizer` / `energizer-message` / `energizer-sound` | First pickup; one-time message displayed | 160 |
| `energizer-repeat` / `energizer-repeat-message` / `energizer-repeat-sound` | Second pickup; existing message retained | 160 |

The direct reference gameplay source `ELEMENTS.PAS` was not changed. Production gameplay source `zoo_elements.c` was not changed. The edits add only a direct-Pascal fixture, test-harness capture, comparator, and WASM test export.

## Run history

The focused verifier was run three times. All three direct Pascal sessions, engine-unit builds, and runtime compatibility suites exited 0. The first comparator invocation stopped before comparing because the new production message-capture pointer had not yet been exported by the test WASM build. After adding that test export, both corrected comparisons passed, including the post-commit run. This harness wiring failure is retained in the attempt record and is not counted as a compatibility mismatch.

| Attempt | Direct Pascal | Runtime compatibility suite | Differential | Result |
| --- | ---: | ---: | ---: | --- |
| Initial test wiring | 0 | 0 | 1 | Comparator stopped because `energizer_touch_message_output_ptr` was not exported. |
| After export, before commit | 0 | 0 | 0 | First and repeat pickups match 320/320 fields. |
| Tested local commit | 0 | 0 | 0 | First and repeat pickups match 320/320 fields. |

Latest tested code: local commit `d23f0e17fee6f00ee096d9db616a5cfe98cda34f` (tree `e6162d09625778455b0759ef9edc6884da46783f`), published code mirror `b2163b770bc0139011393796924cefbeb5206e21` (same tree). Command:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EnergizerTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

## Captures and provenance

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `build/pascal-compat-energizer-touch/ENERGY.OUT` | 1,002 | `31E3A4F8AB4D3620D97853031C93A1149FDCDF251EC58AD655ED02A1FE113888` |
| `build/runtime-compatibility/oop_movement.wasm` | 193,566 | `148382C4CC4EF3D898ABF142A5184765631E0ADE9877C54793E3B400C92B9464` |
| `tools/pascal-compat/ENERGYPR.PAS` | 3,573 | `3022181F39FC68A07BA921976C21AA7A14DF635CADC8295BB146A44F45106835` |
| `tools/pascal-compat/compare-energizer-touch.js` | 3,776 | `EA85EA2E2324901CA3D74B6C4D218062C8DB24401AA9EA8925C40BACC26217F3` |
| `tools/runtime-compat/oop_movement.c` | 314,489 | `8A0ABFAD9A802C96BAA5A4B9767C54636B8650F902968A34EA602298FEB21D31` |
| `tools/runtime-compat/run.js` | 49,559 | `86E00E49B5E74B4F5E1B748838FB8021E26D0B5CFA5DEDBEA554861DAB04F648` |
| `tools/runtime-compat/verify.ps1` | 40,717 | `889516BFBFAC380AB25606413460DD32021A20B5AB6CD6F8869FB933F9A9425C` |

Reference `ELEMENTS.PAS` SHA-256: `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. Production `zoo_elements.c` SHA-256: `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`. Both are unchanged by this probe.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`), DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`), Node v22.19.0, Python 3.13.7. Proprietary compiler binaries remain external and are not included in the repository.

## Limits

This original two-route comparison was not an integrated gameplay replay or a complete callback inventory. Its recipient gap was later covered by the [Energizer broadcast-recipient differential](2026-11-29-e2-04-energizer-broadcast.md), which compares two unlocked matches, a locked match, a nonmatch, and all message/sound output. Source review shows the callback ignores `sourceStatId` and deltas, and source call paths supply zero; the direct follow-up does not independently replay every duplicator, paused-movement, and board-edge call chain. The callback discards the Boolean from `OopSend(0, 'ALL:ENERGIZE', false)`, so the test compares its observable recipient side effects rather than asserting that unused return value. Exact ordered screen-cell writes, physical sound output, an authentic shipped `ZZT.EXE`, and the remaining E2-04 callback/integrated inventory remain open. No clean-suite or E2-10 fixture credit is added.
