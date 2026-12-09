# E2-04 WorldCreate message-not-shown flags

**Result:** `ResetMessageNotShownFlags` is verified for its WorldCreate call path; E2-03-AC001 and E2-04-AC001 remain partial.  
**Evidence:** S+D+DP+P.  
**Source checkpoint:** local `e0c8a6b3e3f256ee04e902fe27c643a51f3fbc2a` (tree `d9bcad582a566a90fa661a58c580f5178a7a6034`); published as [`0cd80b9e5b9f854186a9307bc6316d26649a6486`](https://github.com/kerryhigh/zzt-port/commit/0cd80b9e5b9f854186a9307bc6316d26649a6486).

## Probe and result

`tools/pascal-compat/WCMFLAGS.PAS` assigns false to all eleven original Pascal message flags, calls the untouched `WorldCreate`, and writes their values in source declaration order. Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced the same 13 bytes (`11111111111` plus DOS CRLF; SHA-256 `3B4AF406766F1EC915FFAA3B292913958A899A1A23BD4EDBD71A1C42E0668124`). The pinned output stores the normalized 12-byte LF form.

The direct comparison matched 11/11 values. The production runtime suite also starts with all eleven shared message flags false, calls the real `zoo_world_create`, and checks each resulting field. It passed with every flag true. There are no unexplained mismatches.

## Scope and limitations

Pascal `WorldCreate` calls `ResetMessageNotShownFlags` after `InitEditorStatSettings`; the routine assigns true to each of the eleven flags. Shared LibZoo calls `zoo_reset_message_flags` in `zoo_world_create`, which sets the corresponding message-state bytes to true. The probe intercepts video writes only and controls `IoTmpBuf`, `RandSeed`, and the transition table before invoking the original routine. It does not modify Pascal gameplay semantics.

This maps the existing frozen routine inventory row. It adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure. The wider WorldCreate lifecycle, other E2-04 element callbacks, and the still-open E2-03-AC001/E2-04-AC001 criteria remain outstanding.

## Verification record

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -WorldCreateEditorDefaultsOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'` (exit 0).
- The focused command repeated the prior WCDIR and WCFORCE probes, compiled and ran WCMFLAGS in two fresh sessions, rebuilt the runtime harness, ran the production runtime suite (exit 0), and executed the 11-field Pascal/production comparator.
- Oracle: [`WCMFLAGS.OUT`](../../pascal-compat/oracle-outputs/WCMFLAGS.OUT), Git blob `ecad2539117169ab5ca10f3b2035d4994c08fdf1`; the raw DOS capture was 13 bytes and repeated identically.
- Production capture: `build/runtime-compatibility/world_reload.wasm`, 15,033 bytes, SHA-256 `CC9722A6DAFF0E1D1535363B2B2A8C0F476208EA7E41331EAEF4EE86B0EF74DB` (ignored build output).
- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; PowerShell 7.6.9.
- Source hashes: `ELEMENTS.PAS` `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71`; `GAME.PAS` `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; `GAMEVARS.PAS` `95F0F75261840F15297465E23A40F7C7DF592292C810A53A4FAA144AC318E1E0`; `zoo_game.c` `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`.
