# E2-06: `#BIND SELF` alias and script-byte capture

**Result:** focused D/DP/P evidence passed; E2-06-AC003 remains partial. No acceptance case or blocker is closed by this result.

## Scope

The probe records the existing `#BIND SELF` case and its cross-object control. For each route it captures Cycle, DataLen, DataPos, whether the resulting data pointer is logically identical to the expected Pascal pointer, and every byte visible through that pointer. It does not compare numeric addresses.

The self route retains Cycle 7, DataLen 25, DataPos 0, and logical alias identity, with all 25 script bytes captured. The cross-object control retains Cycle 9, DataLen 22, DataPos 0, and logical alias identity with the target, with all 22 target script bytes captured. Both routes match all **55/55 fields**.

## Evidence

- **D:** `BINDPROB.EXE` ran in two fresh DOSBox-X sessions. Both 161-byte DOS text captures were identical. The raw capture SHA-256 is `a0625236bcf9bf1c4dd7f5b091a4a2a54615121c6cbba523b4287932911c4425`. The pinned Git blob is 159 bytes after line-ending normalization and has blob SHA `f39d739769c820d052af17ac28eeea7b6dfb29d5`.
- **DP:** `compare-oop-bind-self.js` compared 2/2 rows and 55/55 fields, including logical pointer identity and the complete visible script blocks.
- **P:** `tools/runtime-compat/verify.ps1` passed. The production runtime harness separately asserts the expected self/cross aliases and captured bytes.
- **Regression rerun:** the reconstructed Pascal 5.5/DOSBox-X runner exited 0 with 178 direct Pascal sessions, 89/89 configured differentials, runtime suite exit 0, all ten existing integrated fixtures (238 checkpoints and 824,821 state fields), and zero unexplained comparable mismatches. This reused existing staging directories, so it is not the E2-11 fresh-staging release gate.

## TIMLIM harness correction

An earlier full-run attempt stopped at `TIMLIM.OUT below-99 field-7`. The comparator called the player-tick suite, which had already run the timed-board fixture, then invoked that fixture again in the same freestanding WASM instance. The fixture reset used `zoo_world_create`, which serializes and reopens board 0 and needs an allocator not provided by this isolated harness. That left the test instance in its sticky allocation-failure state and contaminated the repeat. The harness now initializes the isolated board directly through `zoo_board_create` and resets its test error latch before each scenario. The actual `zoo_e_player_tick` routine remains under test. The focused player-tick comparator then passed all 16 timed-board checkpoints, and the subsequent full regression rerun passed. No production engine gameplay code changed for this harness correction.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
node tools/pascal-compat/compare-oop-bind-self.js build/pascal-compat-verification/BINDPROB.OUT build/runtime-compatibility/oop_label.wasm
node tools/pascal-compat/compare-player-tick.js build/pascal-compat-verification build/runtime-compatibility/oop_movement.wasm
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The full runner command used Turbo Pascal 5.5 and DOSBox-X 2022.09.0. Its local machine paths are configured by the caller and are intentionally not part of the compatibility contract.

## Source and publication

- Tested implementation and probe checkpoint: local commit `6df1574015750f72a8fea82c34757bd3acc82473`, tree `76430b5c6f167cf48ba840edb18757738fc92aab`.
- Published mirror: [`78b146c04aab32a9cbd8dacb12c4dbdd5466fcfc`](https://github.com/kerryhigh/zzt-port/commit/78b146c04aab32a9cbd8dacb12c4dbdd5466fcfc), with the same tree SHA and the previous mapped checkpoint as its parent.
- The decompiled Pascal gameplay sources were not modified; `BINDPROBE.PAS` is a standalone test probe.
