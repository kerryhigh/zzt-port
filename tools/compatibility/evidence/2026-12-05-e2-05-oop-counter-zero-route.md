# OOP counter nonpositive-value route

**Evidence:** direct compiled Pascal (**D**), Pascal/production differential (**DP**), and production regression (**P**). This adds evidence to the frozen `E2-05-BR-OOP-0679` branch route and E2-05-AC002; it creates no acceptance ID and closes no acceptance case.

## Result

Two direct cases pass through the original `OopExecute` routine: `#GIVE HEALTH 0 #CYCLE 5` and `#TAKE HEALTH 0 #CYCLE 5`. With `OopValue = 0`, the source condition at `OOP.PAS:679` takes the false route. Both direct Pascal outputs preserve all six initialized counters, leave `Cycle = 0`, return the aliased `DataPos = -1`, and retain `DataLen = 24`. The same-line `#CYCLE 5` does not change the cycle. The 60-byte raw DOS-CRLF output repeats byte-for-byte in two fresh DOSBox-X sessions; SHA-256 `6C65D475BDC69384A379AC1CCA714CF097B3DFC65442343DD6DF82AC72BDC3F6`.

The production harness calls the real shared `zoo_oop_execute` path with `Board.Stats[1].DataPos` passed by reference. Both comparisons matched **2/2 commands and 20/20 state fields**. The shared runtime compatibility suite passed in both focused runs. Unexplained compatibility mismatches: **0**.

Raw output: [`2026-12-05-e2-05-oop-counter-zero-route.out`](2026-12-05-e2-05-oop-counter-zero-route.out).

## Oracle and production paths

- The direct probe is `tools/pascal-compat/OOPGIV.PAS`, cases 25 and 26. It initializes one object and counters Health through Time to 91 through 96, then invokes unmodified `OOP.PAS::OopExecute` with the object's `DataPos` field by reference. `VideoWriteText` is replaced by a no-op only.
- The reconstructed `OOP.PAS` gameplay source was not instrumented or changed. Its recorded source SHA-256 is `D67E00AB15A25FCD95DA92D7297AB90BAD5D1F02D55C18327B8F952295998C50`.
- Production capture: `tools/runtime-compat/oop_label.c::run_oop_counter_nonpositive_capture_checks`; comparator: `tools/pascal-compat/compare-oop-counter-nonpositive.js`.

Reproduce with Borland Turbo Pascal 5.5 and DOSBox-X:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopCounterNonpositiveOnly `
  -PascalToolchain 'build/pascal-compat-verification' `
  -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The command exited 0 in two separate runs. Each run directly compiled the reconstructed engine and probe, compared both routes against the shared production engine, and ran the shared runtime compatibility suite. This focused result is not a clean-suite or integrated E2-10 fixture pass; E2-05-AC002 remains partial.

## Reproduction artifacts

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| Raw direct Pascal output | 60 | `6C65D475BDC69384A379AC1CCA714CF097B3DFC65442343DD6DF82AC72BDC3F6` |
| `tools/pascal-compat/OOPGIV.PAS` | 3,225 | `14C20765651B9D5848A0ECAA0D7B11691A8E1D9E92389CC23EEAC4510E5E5E8E` |
| `tools/pascal-compat/verify.ps1` | 575,934 | `8F8591359CDEB85011F7C5A2FE2329BF45EEF2DB64FC832003ED19122AF8C5A5` |
| `tools/pascal-compat/compare-oop-counter-nonpositive.js` | 2,567 | `C3F5045CEBFC2AA33DD6A0F6EB55C89933DAF365305F06DA3E47326802A163E4` |
| `tools/runtime-compat/oop_label.c` | 124,667 | `96A8EEB34D09FFA5C5EAF0890852ED50548C58D079B78A485023A58205D53156` |
| `tools/runtime-compat/verify.ps1` | 61,542 | `C1E8A70A72A97D202A736E4B9D592CF2D6943D3A59B200B82A189F5E0E749F38` |
| Production `oop_label.wasm` | 83,190 | `82B6F8FEC947F31CC9B49851CD3079986F9F4D37C6F0842D37CFF3BC1480309B` |

Toolchain: Borland Turbo Pascal 5.5 `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909` (proprietary; not redistributed); DOSBox-X 2022.09.0 SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node.js v22.19.0; Python 3.13.7.
