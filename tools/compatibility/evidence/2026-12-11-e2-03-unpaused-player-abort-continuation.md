# E2-03 unpaused player-abort continuation

Date: 2026-12-11  
Classification: D+DP+P supplemental evidence for E2-03-AC001. The frozen 58-case acceptance inventory is unchanged; AC001 remains partial.

## Result

The active, unpaused player callback handles Q by opening the end-play confirmation, then resumes the original `ElementPlayerTick` / `GamePlayLoop` path after the answer. The production frontends had previously taken Q/Esc before `zoo_tick`, which skipped the rest of the callback after the prompt. The shared engine now carries that pending action and continuation through the frontend confirmation.

The focused run compiled and executed two Turbo Pascal probes: the existing seven-case paused/unpaused/death decision probe, and the added actual unpaused `GamePlayLoop` replay. The new replay queued Q and then Y, retained one active player stat, started with `TorchTicks=2`, used zero game speed, and disabled sound/system-clock use. After the prompt the game-exit flag was set, the key input was cleared, the player remained at (30,12), and the torch timer advanced to 1. The Pascal capture matched the production `zoo_tick` replay in **24/24 named state fields**. The exact 55-byte Pascal capture is pinned as [`ABORTUP.OUT`](../../pascal-compat/oracle-outputs/ABORTUP.OUT), SHA-256 `A4B9EB2826DABC46B2BBC51E89C11D26E8C4A81DC5D916D7274371983C6051FE`.

The accepted Q/Yes route is one additional focused route under AC001. The companion probe also re-ran its seven existing decision cases. Across this invocation, two direct Pascal program sessions completed, two Pascal/production comparator invocations passed, the shared runtime suite exited 0, and there were zero unexplained mismatches. This is a focused check, not a clean E2-11 suite or an E2-10 integrated fixture.

## Oracle and production setup

The oracle is the unmodified reconstructed `GAME.PAS` and `ELEMENTS.PAS`, compiled with Borland Turbo Pascal 5.5 and run under DOSBox-X. `ABORTUP.PAS` calls the actual Pascal `WorldLoad`, `BoardChange`, `BoardEnter`, `ElementPlayerTick`, and `GamePlayLoop`. It sets `RandSeed=0`, fixes the tick/logical-clock inputs, disables sound, limits unrelated autonomous stats, and supplies the deterministic Q/Y key tape. `VideoWriteText` is redirected to an empty callback only to suppress screen output. No gameplay routine or expected result in the Pascal reference was changed.

The production comparator loads the same 26,465-byte `DEMO.ZZT` fixture and invokes the actual shared `zoo_tick` path through `run_integrated_unpaused_end_play_check`; it compares the 24 named state values and reports the first differing field with nearby values. The run's production WebAssembly harness was 180,528 bytes, SHA-256 `C6CF402AEBEAB6A3E132D1C6576715DEAF3F8BD3DB2F843C93A6B5A46CEB4187`.

The companion `ABORTIN.PAS` probe is also direct compiled-Pascal evidence for the existing seven prompt/death cases. It was not modified by this change. The focus remains the unpaused callback continuation; input-device and frontend presentation behavior are not Engine 2.0 evidence.

## Commands and verification

| Command or check | Result |
|---|---|
| `tools/pascal-compat/verify.ps1 -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe -GamePromptEndPlayOnly` | Exit 0; two direct Pascal sessions, pinned output check, two direct comparisons, and focused runtime suite passed. |
| `windows/build.ps1` | Passed after the engine patch; all 3/3 Windows CTest checks passed. |
| `gradlew.bat :app:assembleDebug` | Passed after the engine patch for arm64-v8a and x86_64. |

The Windows/Android checks are build/regression evidence only. No physical Android device or emulator interaction was performed in this verification.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the production WebAssembly harness; Node v22.19.0; Python 3.13.7.

## Source fingerprints

| Source or fixture | SHA-256 |
|---|---|
| Untouched reconstructed `GAME.PAS` | `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596` |
| Untouched reconstructed `ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| Direct Pascal probe `ABORTUP.PAS` | `611C4171D7199BC4EEC4658036E4AF2B02AE3C77757794D8EAFC063A55F5CA35` |
| Direct Pascal companion `ABORTIN.PAS` | `7F6F8F59E880ECA61589736947A2307042DF30617C02387C866C312705F42DDD` |
| Shared production `zoo_elements.c` | `E6DA99DBA746390EBA44CA5F446ACEB2D1EC10E66FFDECF4C36E1CFF5110C4F4` |
| Shared production `zoo_game.c` | `EC4A9BD35180B5E5E6FA53172C060A66BCAA0F493FCE0067432931071A6AC741` |
| Runtime replay `oop_movement.c` | `221DA620FF734F53BC1FFE5EC1632BB02064EFAB38D8F061BFE469BBFCA09E68` |
| Unpaused comparator | `D29BC0CDD7185EAF219EC5D55DEE530C81EC704CE8C7316C67FDC8F172A9E78B` |
| Pinned Pascal output | `A4B9EB2826DABC46B2BBC51E89C11D26E8C4A81DC5D916D7274371983C6051FE` |
| `DEMO.ZZT` source fixture, 26,465 bytes | `B54610B5A52B125FA3083F38F6BEEC1CF2178655575FC0D60E999E2659253831` |

## Scope and remaining work

This evidence supports one additional unpaused abort/confirmation transition under E2-03-AC001. It does not verify every confirmation answer, every paused/unpaused transition combination, save/restore, failed-load retries, or the complete world transition matrix. It adds no acceptance IDs, inventory denominator, E2-10 fixture credit, clean-suite credit, or blocker closure. E2-03-AC001 remains partial. The next focused verification should continue through the remaining frozen `GamePlayLoop` transition routes rather than widening the acceptance inventory.

The implementation checkpoint is local `c1eae8c35a2b7e10a75d705f22d7cdb2ee6b43b6` (tree `ee052742cc138dbe71458fc486683fff8a86311b`, parent `e4e8a39ef05d8c037eb1ec91af3eac53f10c0f2d`) and is published on [`main`](https://github.com/kerryhigh/zzt-port/commit/e38fa021b5ea0b7b1ebb3f728c9b6cb1e9d24085) through the connected GitHub integration. The published tree matches the local tree; the remote commit parent is the mapped prior checkpoint `fd8efc89ef271f4670ddb44bef803ab2b8b901ae`.
