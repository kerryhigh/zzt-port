# E2-04-AC003: Bear tick solid-block differential

**Result:** direct reconstructed-Pascal and production D/DP comparison passed on committed source `c2ec35c0fda1682b8febdef511a76ec865941fb8`. E2-04 remains partial; this focused probe adds no acceptance ID and no E2-10 fixture credit.

## Scope

Source routine: `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS::ElementBearTick`; production routine: `third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bear_tick`.

The probe invokes `ElementDefs[E_BEAR].TickProc(1)` from reconstructed `ELEMENTS.PAS` and the actual `zoo_element_defs[ZOO_E_BEAR].tick_func`. It compares four deterministic inputs: horizontal-first chase, aligned vertical chase, out-of-range stop, and an in-range horizontal chase blocked by a solid tile. The blocked case confirms the Bear and the solid tile remain in place with the solid tile's color unchanged.

Each row compares six behavioral fields: Bear stat X/Y, the original Bear cell's element/color, and the right-adjacent tile's element/color. The comparator also checks the row identifier. All **4/4 cases** and **28/28 captured integers** matched: 24 behavior fields plus four case identifiers, with zero unexplained differences.

| Case | Setup and observed result |
|---|---|
| `horizontal_first` | Player `(15,13)`, Bear `(10,10)`, `P1=0`; Bear advances to `(11,10)`. |
| `aligned_vertical` | Player `(10,13)`, Bear `(10,10)`, `P1=0`; Bear advances to `(10,11)`. |
| `range_stop` | Player `(15,13)`, Bear `(10,10)`, `P1=6`; both axis differences exceed `8-P1`, so Bear remains at `(10,10)`. |
| `solid_block` | Same in-range horizontal chase as the first case, with `E_SOLID` color `$2F` at `(11,10)`; Bear remains at `(10,10)` and the destination remains element 21/color 47. |

Captured Turbo Pascal rows (`stat X Y`, source cell element/color, right-adjacent cell element/color):

```text
11 10 0 112 34 6
10 11 0 112 0 0
10 10 34 6 0 0
10 10 34 6 21 47
```

## Verification

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BearTickOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'`
- Runner exit code: `0`. It rebuilt the reconstructed Pascal engine, compiled and ran `BEARPROBE.PAS` under DOSBox-X, rebuilt the shared runtime probes, and ran `compare-bear-tick.js` against the production WASM callback.
- Shared runtime compatibility suite exit code: `0`.
- Direct output: `BEARPROB.OUT`, 69 bytes, SHA-256 `C7E40BD4BBFB00120C297C24F9309197C8AE7C7D9EEFB4FD4C6C10B06C173596`.
- Production harness module: `oop_movement.wasm`, 196,497 bytes, SHA-256 `D33F10494D5CAEF1798853A4DC38073619CA1B4E7E58603AF50C410CBC7C813E`.
- Compiler: Borland Turbo Pascal 5.5 `TPC.EXE`, SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`.
- DOSBox-X executable SHA-256: `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6` (the verification toolchain record identifies this build as `2026.10.01`).
- Runtime tools: Node `v22.19.0`, Python `3.13.7`, Android NDK Clang `18.0.3` (SHA-256 `DCDDC0336730B1053998E305CC41B93614C62209ACB96B4875D44FC3A2B2D522`).

## Limits

This probe does not cover the Bear's player-attack or breakable-attack branches, all Bear tick interactions, the authentic shipped `ZZT.EXE`, or integrated replay. It compares the selected deterministic state only; it does not establish complete callback coverage. The standard runtime suite pass is recorded as P evidence and is not a clean Engine 2.0 suite result.
