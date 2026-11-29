# E2-08: DrawPlayerSurroundings logical cell writes

**Acceptance case:** E2-08-AC002 (partial; no new case or fixture)  
**Evidence:** D + DP  
**Verification date:** 2026-11-28  
**Verified local source commit:** `55a4d241814a136b79726fcc022f7489fc74f36b`  
**Verified tree:** `982789f0762d268474704252e85699197e1bf16c`  
**Published mirror commit:** [`cbef8d19c2e9da61fb7a5457cfcea983dc830805`](https://github.com/kerryhigh/zzt-port/commit/cbef8d19c2e9da61fb7a5457cfcea983dc830805)

## Scope

The existing seven-seed `DrawPlayerSurroundings` RNG caller probe now captures and compares every ordered logical playfield write made by the callback. Each event records zero-based x/y, the complete DOS color attribute byte, and the CP437 character byte. This directly verifies one draw path named by AC002; it does not cover the remaining logical cell and text-window paths and therefore leaves AC002 partial.

No gameplay implementation or reconstructed Pascal gameplay routine was changed. Pascal capture is a callback installed by `DRAWRNG.PAS`. Production capture uses the existing video callback in `oop_movement.c`; the capture flag is enabled only around this probe. The sidebar hook is a controlled no-op service callback, while logical cell writes remain captured.

## Controlled setup

Both sides use the same single-player board and seeds `0, 1, 2, 3, 4, 5, 7`. The fixture follows `WorldCreate`: health is 100, the player glyph is CP437 byte 2, and only player stat 0 is active (`StatCount=0`). During bomb phase 1, the player tile is damaged and emits the source-defined `0x7F` flash cell. An earlier exploratory harness had zero health/glyph and an invented active second stat; those setup errors caused a false mismatch and were corrected before the passing comparison. They are not engine discrepancies and are not counted as failures.

The Pascal gameplay source remained untouched. The probe and hooks are outside the reference gameplay units; their source hashes remain governed by [`reference_source_hashes.sha256`](../reference_source_hashes.sha256).

## Result

- Direct Pascal result file `DRAWRNG.OUT`: **279 bytes**, SHA-256 `67d816ab231ac99d29df8ebc467da6b29d2e17cef3d59701c4f700aee85e1005`.
- Direct Pascal ordered cell-event output `DRAWCEL.OUT`: **21,992 bytes**, SHA-256 `ab2a9ba4641b9671d9e26a742a300e5c90568c827db0f134640b13c05cdd2f6d`.
- Production capture module `oop_movement.wasm`: **173,114 bytes**, SHA-256 `8515786bc6e96292350b228a0474bce6afe52aca42fce849d6d66354e25a4c91`.
- The seven cases each captured 248 writes (1,736 ordered writes total). All **6,958** count, overflow, coordinate, attribute, and CP437 fields matched byte-for-byte; no overflow or out-of-range cells occurred.
- The pre-existing RNG/final-tile comparison also matched **77/77** fields.
- The full clean Pascal runner passed: **163** direct Turbo Pascal 5.5 sessions, **87/87** configured direct Pascal/production comparisons, and E2-10 F01-F10 at **238 checkpoints / 824,821 state fields / 169 logical cycles**, with zero unexplained comparable mismatches. Exit code: 0.
- `tools/runtime-compat/verify.ps1` passed after rebuilding the production WASM harnesses. Exit code: 0.

## Reproduction

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2026.10.01 executable>'
```

The clean Pascal command recreates `build/pascal-compat-verification`, compiles the direct Turbo Pascal probe, and invokes `compare-draw-surroundings-rng.js` against the production WASM harness. Turbo Pascal binaries and DOSBox-X are external verification dependencies and are not redistributed.

## Remaining AC002 work

Direct comparisons are still required for the other source-defined logical cell ranges and ordered writes, including message rows and Scroll/text-window title/body/append/label-jump/close-restore behavior. This probe covers only `DrawPlayerSurroundings` on the 60-column playfield and earns no E2-10 fixture credit.
