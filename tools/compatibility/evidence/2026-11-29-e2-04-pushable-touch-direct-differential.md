# E2-04 pushable touch: direct Pascal differential

Date: 2026-11-29  
Result: **passed for the three captured routes; E2-04 remains partial**

## Probe and comparison

`PUSHTCH.PAS` was freshly compiled with Borland Turbo Pascal 5.5 and invoked the original `ElementDefs[E_BOULDER].TouchProc` for an open push, a Solid-blocked push, and a recursively pushed two-Boulder chain. The oracle wrote 373 bytes to `PUSHTCH.OUT` (SHA-256 `4DE63BE96375E4BE674735672E6325AB18B9BCAE4D57A104DFC63B9F6E799458`). The comparison reported **3/3 routes and 123/123 numeric fields matching**.

The comparator compared each captured route’s input delta, player coordinates, element and color values for four board cells, sound priority/play state/buffer length and first eight sound bytes, plus ordered `VideoWriteText` cell writes. The production capture invokes the actual `zoo_element_defs[ZOO_E_BOULDER].touch_func`, which delegates to `zoo_element_push` and the shared production board operations. Its WASM capture was 210,066 bytes (SHA-256 `0D2E35565677FF8FC492AAAD75AA245C3A2BB64E2EEF0435AEFF15C41DBC6076`). The direct comparator exited 0. The shared runtime-compatibility suite also exited 0.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PushableTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The focused command freshly compiles and runs the Pascal probe, builds the production runtime capture, runs the runtime compatibility suite, and performs the direct comparison. Final command exit code: 0. The nested runtime suite and differential comparator each exited 0.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`); DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`); Node v22.19.0; Python 3.13.7; Android NDK 27.2.12479018 for the existing shared-runtime build harness. The wasm comparator uses its documented deterministic bump allocator (8 MiB start, 8-byte alignment, 15 MiB limit).

## Oracle interventions and provenance

The reference gameplay implementation in `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` was not edited or instrumented. Its SHA-256 is `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`. The production `third_party/libzoo/src/libzoo/zoo_elements.c` source was not modified; SHA-256 `AE2F714BC522959CAC500CB792442EB266A736567FD3AB6E76A727358A73E9DA`.

The Pascal probe prepares a fixed board, allocates `IoTmpBuf` before `WorldCreate`, initializes the player and Boulder tiles, resets the sound queue, and overrides only `VideoWriteText` with a capture callback so ordered screen writes are observable. The production harness builds the equivalent fixed state, uses the normal production Boulder touch callback, and captures board/sound/video results. No gameplay-semantic hooks, clock/RNG substitutions, or pointer comparisons were used. The setup is deterministic and uses no randomized behavior. The final command uses the unmodified oracle gameplay semantics.

The probe and production harness/comparator are local commit `1c5a6ab2cb17545c0d88e10f6e4922e9a4907105`, tree `bafca2a76f0809cac76c52e5947d9a5af1d37d53`. That source checkpoint was published through the connected GitHub integration to the new `kerryhigh/zzt-port` repository as mirror commit [`dcd373ae8d206b145f4f8f24ced2705503e8a926`](https://github.com/kerryhigh/zzt-port/commit/dcd373ae8d206b145f4f8f24ced2705503e8a926); the remote commit message records the local revision/tree mapping.

## Interpretation and remaining coverage

This is direct compiled-Pascal plus direct production comparison evidence (D+DP), with the passing production runtime suite recorded separately. It supports partial mapping of `ElementPushablePush`, `ElementPushableTouch`, the Boulder touch callback, and only those branch outcomes listed in the acceptance inventory. It does not close E2-04 or add an acceptance case.

Still open: slider-only eligibility, alternate pushable/slider orientations, transporter targets, destructible chains and damage, board edges, other target classes, and integrated player movement through the actual game loop. The complete clean Engine 2.0 suite was not rerun for this checkpoint, and no E2-10 integrated fixture receives credit.

During probe development, an initial Pascal harness build referenced non-existent global delta variables, and the first comparator attempt omitted host imports needed by the WASM module. Those were harness/tooling errors corrected before the final command. The final direct Pascal and production results matched; no engine differential failure was observed.
