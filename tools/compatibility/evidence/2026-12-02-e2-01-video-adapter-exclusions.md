# E2-01/E2-08: reconstructed VIDEO routines are presentation adapters

**Evidence class:** S (source-derived classification). This is not a compiled-Pascal output capture or a direct differential.

**Reference source:** `third_party/reconstruction-of-zzt/SRC/VIDEO.PAS`, SHA-256 `79becdf46717af20002048c916a4f6274027f8ff6825dfebb0f012e778e601cc`.

The twelve frozen routine IDs beginning `E2-08-ROUTINE-VIDEO-` are explicitly classified as `excluded_presentation_adapter` in `tools/compatibility/acceptance_inventory.json`. Their declaration and implementation locations remain in the frozen source inventory.

The routines configure or control the physical DOS display: `VideoConfigure` chooses a display mode and may cancel that adapter configuration; `VideoInstall`/`VideoUninstall` establish or restore video state; cursor and border routines issue display controls; `VideoMove` copies bytes to or from video memory; and the four `VideoWriteText*` routines write the supplied character/color cells to CGA text memory. The `BW40`/`BW80` variants additionally map color attributes for the monochrome display adapter. These routines operate on video globals, BIOS state, or text memory. The source contains no references to `Board`, `World`, `Stats`, random state, or sound state.

The classification excludes only physical display output and mode handling. Shared engine code that decides which character, attribute, coordinate, and write order to produce remains in scope under E2-08; these exclusions do not satisfy its cell-write acceptance cases.

**Reproduction:** `python tools/compatibility/audit_pascal_routine_inventory.py` checks that each indexed declaration site still matches the reconstructed source and reports the source hashes. This is a declaration/scope audit, not a gameplay test. No D, DP, or I evidence is claimed for these adapter routines.

**Audit result (2026-12-02):** command exit 0; all 326 declaration sites in the eleven Pascal units matched the 223 frozen routine records, with no missing or stale locations. The audit validated all 12 video-adapter exclusion records and their evidence references. The full source-routine inventory still has 152 records requiring shared-production mappings or additional adapter decisions; E2-01-AC001 remains partial. This source-only classification adds no Pascal probe, production differential, integrated fixture, or blocker-closure credit.

## Classified source routines

| Routine | Source locations | Adapter responsibility |
|---|---|---|
| `VideoConfigure` | `VIDEO.PAS:43`, `VIDEO.PAS:316` | Display-mode selection and adapter-level cancel result |
| `VideoInstall` | `VIDEO.PAS:44`, `VIDEO.PAS:340` | Video mode, function selection, cursor and border setup |
| `VideoUninstall` | `VIDEO.PAS:45`, `VIDEO.PAS:383` | Restore display state and border |
| `VideoShowCursor` | `VIDEO.PAS:46`, `VIDEO.PAS:409` | BIOS text cursor visibility/shape |
| `VideoHideCursor` | `VIDEO.PAS:47`, `VIDEO.PAS:415` | BIOS text cursor visibility/shape |
| `VideoSetBorderColor` | `VIDEO.PAS:48`, `VIDEO.PAS:421` | CGA border hardware register |
| `VideoSetCursorShape` | `VIDEO.PAS:400` | BIOS text cursor scan lines |
| `VideoMove` | `VIDEO.PAS:49`, `VIDEO.PAS:427` | Byte transfer to/from the active text-memory segment |
| `VideoWriteTextCO80` | `VIDEO.PAS:56` | 80-column color text-memory writes |
| `VideoWriteTextCO40` | `VIDEO.PAS:115` | 40-column color text-memory writes |
| `VideoWriteTextBW80` | `VIDEO.PAS:174` | 80-column monochrome attribute mapping and text-memory writes |
| `VideoWriteTextBW40` | `VIDEO.PAS:244` | 40-column monochrome attribute mapping and text-memory writes |
