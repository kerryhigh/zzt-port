# E2-08-AC001: platform-neutral engine cell-event capture

**Acceptance case:** E2-08-AC001 only; the frozen inventory remains at 54 cases.  
**Result:** complete for capture infrastructure (D+S+DP). E2-08 remains open.  
**Tested source:** local root `45e5536d22e36c54b0398dc913c0dba0a2a53840`, tree `1fc0e3839b75b55057784a40b2e8e80165586c76`; the matching published baseline is [`5e9eab5b2ff1c7e2ae31169a2904d0dad0e436cf`](https://github.com/kerryhigh/zzt-port/commit/5e9eab5b2ff1c7e2ae31169a2904d0dad0e436cf).  
**No fixture or acceptance ID was added.** The existing ten E2-10 fixtures are reused only as event-capture evidence; they retain their existing E2-10 credit.

## Capture boundary

The compiled Pascal probe assigns `VideoWriteText := CaptureCellWrite` in `tools/pascal-compat/INTEGPRB.PAS`. That observer records ordered `(x, y, color, character byte)` events while the original game loop and callbacks remain in control. Its engine playfield capture is bounded to x=0–59 and y=0–24. The shared LibZoo replay harness observes the production `zoo_video_driver.func_write` callback in `tools/runtime-compat/oop_movement.c::test_video_write` using the same logical coordinates, color byte, and CP437 character byte. These are logical event streams; neither side captures a window framebuffer, device pixels, scaling, or a platform raster.

The clean Turbo Pascal 5.5/DOSBox-X runner on 2026-11-28 passed 163 direct Pascal sessions (61 standard and 102 standalone), 87/87 configured Pascal-to-production comparisons, and the existing E2-10 F01–F10 corpus. The integrated corpus compared 238 checkpoints, 824,821 state fields, and 169 logical cycles with zero unexplained comparable mismatches. All fixture cell-event comparisons passed. The run used Turbo Pascal 5.5 (TPC.EXE and TURBO.TPL, external) and DOSBox-X 2026.10.01 (external executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`). Full run details are in [`latest_verification.json`](../latest_verification.json) and generated [`COMPATIBILITY_PROGRESS.md`](../../../COMPATIBILITY_PROGRESS.md).

## Sidebar scope diagnostic

A temporary, uncommitted experiment widened the Pascal and production cell counters to x<80. It was not part of the clean runner and is not counted as a failed compatibility comparison or as acceptance evidence. Its ignored staging output `build/pascal-compat-verification/integrated-synthetic/INTEGCEL.OUT` was 1,797 bytes, SHA-256 `f0ca0b38b521c42c583450730d61ac67e3df1af249101696b9496965809b2199`; the exploratory trace contained 145 events, 136 at x>=60 and 9 at x<60. The widened replay first diverged at transition T1's captured-cell count (Pascal 35, production 5), while the compared gameplay snapshot fields matched.

Source review classifies those extra columns as sidebar presentation output, not a shared engine cell-write stream. `third_party/reconstruction-of-zzt/SRC/GAME.PAS::SidebarClearLine` calls `VideoWriteText(60, y, $11, #179'                   ')`, producing the 20-cell right border and fill. LibZoo exposes sidebar state changes using `zoo_state.func_draw_sidebar` and `ZOO_SIDEBAR_UPDATE_*` flags (`third_party/libzoo/include/zoo.h`); frontend code renders that presentation. The production test adapter separately observes those semantic flags in `tools/runtime-compat/oop_movement.c::test_sidebar_update`. Comparing Pascal sidebar raster writes against LibZoo's semantic update callback as if both were cell events was an invalid boundary match. The diagnostic is therefore classified S (scope), excluded from clean-suite totals, acceptance pass counts, and unexplained mismatch counts.

This closes only the existence and correct use of the platform-neutral playfield event-capture infrastructure. E2-08-AC002 still owns broad logical cell coverage, including shared-engine draw/text-window behavior; AC003 still owns the full logical sound-producer matrix; AC005 still owns producer inventory and aggregate coverage. It does not assert an 80x25 raster comparison or complete display compatibility.

## Evidence classification

- **D:** the ordered Pascal observer runs from compiled original gameplay probes in the clean direct suite.
- **S:** source review maps the callback boundary and classifies Pascal sidebar drawing versus LibZoo's semantic sidebar callback.
- **DP:** existing integrated comparators compare the Pascal and production logical playfield event outputs; all configured F01–F10 cell-event comparisons passed.
- **I:** no new integrated replay credit is claimed. The ten required fixtures remain counted only under E2-10.
