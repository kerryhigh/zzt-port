# Supplemental verification: resource entry offset exactly at EOF

**Evidence:** direct compiled Pascal (**D**), source-derived interpretation (**S**), direct Pascal/production differential (**DP**), and production runtime regression (**P**). This is supplemental E2-06-AC002/AC004 evidence. It adds no acceptance case, integrated replay fixture, clean-suite credit, or blocker closure.

## Result

`TWTOFE.PAS` writes a valid `ZZT.DAT` resource header whose one `TRUNC.HLP` entry points exactly to the file length. It calls the original, unmodified `TextWindowOpenFile`. Two fresh Turbo Pascal 5.5 / DOSBox-X sessions in each of two focused runs produced the same seven defined output bytes:

```text
01 01 00 01 00 00 00
```

That is `open=true`, `LineCount=1`, cached `EntryCount=1`, and `IOResult=0` after the call. The output deliberately excludes the allocated line's length and contents because the Pascal routine reads neither from the file at EOF; those bytes depend on allocator state.

Both direct Pascal/production comparisons matched all **7/7 defined fields**, and both complete production runtime compatibility suite runs passed. The production smoke now asserts the exact-EOF route alongside the earlier past-EOF case. No production engine semantic code changed: the shared routine already creates one empty line when the record-length byte read returns EOF. This direct case confirms that exact EOF and the existing beyond-EOF case share the same defined result.

## Scope and evidence limits

This covers one exact-EOF resource offset, where no byte is available for the one-byte record-length read. It does not cover records truncated after a length byte, other malformed offsets, non-EOF I/O errors, help-editor dispatch/edit/save routes, or the remaining E2-06 allocator matrix. E2-06-AC002 and AC004 remain partial; no inventory case or blocker closes. These focused runs are not the E2-11 clean verification gate.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -TextWindowOffsetAtEofOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

The command passed twice (exit code **0** each time). Each invocation compiled and ran two fresh DOSBox-X Pascal sessions, compared the pinned capture to the shared `zoo_window_open_file` execution, and ran `tools/runtime-compat/verify.ps1` to completion. `node --check` passed for both JavaScript comparators/smoke touched by this probe; `git diff --check` passed.

- Turbo Pascal 5.5; `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X 2022.09.0; executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`.
- Runtime WASM toolchain: Android NDK 27.2.12479018 / Clang 18.0.3; Node.js v22.19.0; Python 3.13.7; PowerShell 7.6.9.
- Reconstructed Pascal `TXTWIND.PAS` SHA-256: `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A`.
- Shared production `zoo_window.c` SHA-256: `4C6738C88F7DFC83FBD8208DD60F0D7594A4058CC40D16EF73C7FE784A9D5AD7` (unchanged by this probe).
- Direct probe [`TWTOFE.PAS`](../../pascal-compat/TWTOFE.PAS) SHA-256: `FB331835DD6CB474D08646C23193D084FD65201923A43AFB03073E29B816DF4C`.
- Comparator SHA-256: `0367BFE25D124B2EA37972D4F6A4AA9A00F43EEAFC694C9AFBD9F60CA6F6D071`.
- The pinned raw output [`TWTOFE.OUT`](../../pascal-compat/oracle-outputs/TWTOFE.OUT) is 7 bytes, SHA-256 `57A45C25A8FBDB03E35DC0D6AB7EB17DB06B9E6108B369700B420DBD7C0459D0`, Git blob `8c614a7d0e23a1e5dc810ffa099d3543a4043907`; raw bytes are not normalized.
- Final harness `build/runtime-compatibility/window_file.wasm`: 31,966 bytes, SHA-256 `2D8B6D1E9C1209C72D4AFBDEBF2D1C7DD6B6702529455987C178086829A053F0`.

Oracle interventions are limited to constructing a controlled resource header/file and capturing defined return/state fields. The Pascal gameplay and `TextWindowOpenFile` semantics are untouched; production calls the real shared `zoo_window_open_file` routine. Numeric pointers and undefined line allocation contents are not compared.
