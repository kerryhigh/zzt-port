# E2-03: `CopyStatDataToTextWindow` source-to-engine mapping

**Result:** The reconstructed Pascal routine and the new shared engine path match **8/8 controlled cases** and **139/139 serialized state fields**. The direct Pascal capture repeated byte-for-byte in two fresh DOSBox-X sessions. The focused production runtime suite passed. This maps the routine for its captured inputs; **E2-03-AC001 and E2-03-AC004 remain partial**, and no acceptance case, integrated fixture, clean-suite, or blocker-closure credit is added.

## Source behavior and nondeterministic byte

`GAME.PAS::CopyStatDataToTextWindow` initializes `LineCount`/`LinePos`, scans `i := 0 to DataLen` **inclusive**, appends the accumulated short string only when the byte equals `KEY_ENTER` (CR), and does not append a final unterminated string. Empty lines are appended. `TextWindowAppend` stores a Pascal `string[50]`; embedded NUL and CP437 bytes are data, not terminators.

The inclusive loop reads `Data[DataLen]`, one byte after the declared script payload. The direct fixture allocates `DataLen + 1` bytes and writes a selected lookahead byte there, so this read is valid and deterministic for these comparisons. The production API takes an explicit `has_lookahead`/`lookahead` pair and never reads beyond the host allocation. A separate production-only case passes an unknown lookahead and verifies the chosen zero-fill policy; this does not claim that Pascal's uninitialized allocator byte is always zero. Nil/opaque data pointers and uncontrolled allocator-tail values remain outside the direct differential because the Pascal routine may read invalid or allocator-dependent memory there.

## Direct compiled-Pascal evidence (D)

- Probe: [`EDTCOPY.PAS`](../../pascal-compat/EDTCOPY.PAS). It invokes the untouched reconstructed `CopyStatDataToTextWindow` and `TextWindowAppend` routines with controlled stat bytes; no Pascal gameplay source was patched.
- Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced the same raw capture. The preserved output is [`EDTCOPY.OUT`](../../pascal-compat/oracle-outputs/EDTCOPY.OUT), **379 bytes**, SHA-256 `2bbe2c9c5eb00ba841cda1095794a4a030bd731c732bccf3962f55ef96600821`.
- The eight direct cases cover an interior CR plus unterminated tail, controlled CR lookahead, consecutive empty lines, CP437/NUL preservation, 50-byte line truncation from 60 bytes, no CR, `DataLen=0` with a valid lookahead, and a 260-byte line body with controlled CR lookahead.
- The fixture supplies script bytes and their lookahead directly. It does not exercise file loading, nil pointers, arbitrary heap contents, or editor key input.

## Shared-engine differential (DP) and regression (P)

- Shared implementation: `zoo_editor_copy_stat_data_to_window` in `zoo_editor.c`, calling `zoo_window_append_pascal_bytes` in `zoo_window.c` so embedded NUL bytes retain their Pascal line length and line records use the modeled Pascal-style heap.
- [`compare-copy-stat-data-window.js`](../../pascal-compat/compare-copy-stat-data-window.js) compared all eight captured line-count, line-length, and byte cases: **139/139 fields matched**, zero unexplained differences.
- `tools/runtime-compat/editor_flood_fill.c::run_editor_copy_stat_text_window_checks` plus `editor-flood-fill-smoke.js` also checks a production-only unknown-lookahead fallback. The full focused `tools/runtime-compat/verify.ps1` run passed; this is P evidence, not another Pascal differential.
- Production function-body SHA-256: `zoo_editor_copy_stat_data_to_window` `d7b220b2481b294add6263021985dcb4b2b7afffe7aaee89f311236f6d2cd846`; `zoo_window_append_pascal_bytes` `2656a74a1dc28acfe36eeab9e210cac431925851b81d177ddae5704cfeefd485`.

## Reproduction and remaining limits

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; proprietary and not redistributed), DOSBox-X 2022.09.0 (executable SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beBA72a51970db33a88df2bf6`), Android NDK 27.2.12479018/Clang 18.0.3, Node v22.19.0, Python 3.13.7. The command ran the focused runtime suite and both the existing Scroll edit differential and this new importer differential.

The ordinary `DataLen` bytes are validated with normal and embedded-zero data, and the inclusive lookahead is verified only when explicitly controlled. The production unknown-byte zero policy is deliberately a deterministic platform-independent fallback. It does not reproduce every historical heap's uninitialized byte. Empty/null pointer dereference behavior and very large multi-line documents remain unverified. The frozen acceptance inventory has **59 cases** and no IDs were added or closed.

## Cross-platform consumer build sanity

The shared engine change also compiled through the native Windows x64 Release build and the offline Android debug/application-test build. Windows CTest passed all 3 tests (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, and `win32_pcm_pascal_drum_timing`). Android Gradle 8.11.1 completed `:app:assembleDebug` and `:app:assembleDebugAndroidTest` (64 tasks; 10 executed, 54 up-to-date). These are consumer build checks only: they add no engine acceptance, runtime-device, integrated replay, or blocker-closure credit.
