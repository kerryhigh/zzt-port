# E2-05 AC002: duplicate same-object label dispatch

**Status:** supplemental D/DP/P evidence; E2-05-AC002 remains partial. No frozen acceptance case, integrated fixture, clean-suite result, or blocker closure is credited.

## Result

The direct probe installs one object with this script:

```text
#SEND GO
#CYCLE 13
#END
:GO
#CYCLE 17
#END
:GO
#CYCLE 23
#END
```

The compiled Pascal `OopSend(1, 'GO', false)` returns true and leaves `DataPos=23`, the carriage-return byte before the first matching `:GO` label. `OopExecute` then runs the real self-send from byte zero; it takes that first label, sets `Cycle=17`, and terminates with `DataPos=-1`. The later duplicate label's `Cycle=23` body and the pre-send `Cycle=13` body do not run. This pins first-match behavior for duplicate labels inside the same object's script, which the existing duplicate-target cases across objects did not cover.

Production invokes `zoo_oop_send` and `zoo_oop_execute` on the same script and matches the two new rows exactly:

```text
U 1 23 62
V 17 -1 62 0 1
```

The two new routes account for 8/8 fields per comparison. The full focused comparator also rechecks its 13 prior rows: all 15 rows and 127/127 fields match in each of two runs. The two direct Pascal output files are byte-identical (342 bytes; SHA-256 `92DF662E57B9614072910A544F8198F5E339741CFFED6138F75736004038B537`). The shared runtime compatibility suite passes 2/2 runs, exit code 0.

## Verification

Each run used:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -OopSendCursorOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

This compiled the unchanged reconstructed Pascal engine, ran the direct `OOPSEND.PAS` probe in DOSBox-X, compiled and ran the production runtime suite, and compared the Pascal rows with the real shared production OOP routines. The Pascal fixture only initializes the object script and invokes `OopSend`/`OopExecute`; neither reference gameplay semantics nor shared engine semantics were patched for this check. No clock, RNG, allocator order, audio hardware, or UI behavior was substituted.

Toolchain: Borland Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (`dosbox-x.exe` SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3; Node v22.19.0; Python 3.13.7.

The production WebAssembly harness was 100,897 bytes, SHA-256 `9172E463D4F968F9FA9DC67269DF8D9DFB0F4468D7BBD6127528C3BD57DD475C`. Reference `OOP.PAS` SHA-256: `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`. Shared engine `zoo_oop.c` SHA-256: `25C4EA0B5865ED67D6B8A78032A47CDE138D932C623BD5FDD6EFB0C35971211F`.

The acceptance inventory remains at 58 cases, revision `engine-2.0-initial-freeze-correction-24`, SHA-256 `4FC3BE8BA61447F89C7215A6C92BE865EE9FA8A22A4026877F7A85CC1F38C4A4`. AC002 still lacks its complete per-command cursor/state matrix and remaining parser/lock/recursion/termination interactions. This focused work adds no E2-10 fixture or E2-11 clean-suite credit.

The byte-for-byte direct capture is [`2026-12-09-e2-05-oop-send-duplicate-labels.out`](2026-12-09-e2-05-oop-send-duplicate-labels.out).

## Checkpoint provenance

The tested harness and capture are in local commit `a4f01b26a4b274026120e95dd770c7d4a8cb08d2` (tree `62d5d77dbd76a7a4c4fa9f86000495b5c46edb1b`), parent `81792aadffe7d762d0803f2a7a52c0166425d298`. The connected GitHub integration published the same tree as [`8f0eea0fafc915f37344b312d10b7f7706f08983`](https://github.com/kerryhigh/zzt-port/commit/8f0eea0fafc915f37344b312d10b7f7706f08983), parented by the matching published predecessor `86d41a0f51706ecc5ce3e7df02d654f138e4af3e`. The `main` ref and exact raw output blob (`db0a8e37a23e1c542761a7e1a7eca3f7936c7520`) were read back through the integration and verified.
