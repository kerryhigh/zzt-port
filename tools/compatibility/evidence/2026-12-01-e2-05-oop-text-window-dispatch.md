# E2-05 OOP text-window dispatch differential

**Result:** seven compiled Pascal `OopExecute` cases matched the shared production interpreter across **756/756 captured fields**. The probe covers every currently pending executable branch row at the end of `OOP.PAS`, lines 814–851: CR accumulation, the one-line message route, multi-line window route, `@` title override and empty-title fallback, and both outcomes of selected hyperlink dispatch. It maps eight existing frozen branch IDs and adds no acceptance cases or integrated fixtures. E2-05 remains open.

## Frozen branch rows mapped

| Branch ID | Direct case(s) | Observed route |
|---|---:|---|
| `E2-05-BR-OOP-0814` | 1–7 | CR dispatch is exercised while consuming line endings. |
| `E2-05-BR-OOP-0815` | 1, 2 | No prior lines skips append; a nonempty window appends the CR line. |
| `E2-05-BR-OOP-0831` | 2, 3 | One line selects message; two lines select the text window. |
| `E2-05-BR-OOP-0834` | 3–5 | Initial `@` title read is exercised both present and absent. |
| `E2-05-BR-OOP-0838` | 4, 5 | A supplied title is kept; an empty `@` name falls back to `Interaction`. |
| `E2-05-BR-OOP-0847` | 3–7 | Empty hyperlink skips send; `!` selection supplies a nonempty hyperlink. |
| `E2-05-BR-OOP-0848` | 6, 7 | Missing target returns false; matching `:GO` label dispatches and changes cycle to 13. |
| `E2-05-BR-OOP-0850` | 2, 3 | Exactly one line calls `DisplayMessage`; multi-line text takes the window branch. |

These are route observations for the listed clauses, not exhaustive truth-table coverage of every OOP condition or hyperlink format.

## Compared fields and result

The fixed record compares case ID, OOP cursor, object cycle, window request, title length and 50 title bytes, `DisplayMessage` call count, duration, message length, and 50 message bytes. Every configured field matched:

| Case | Scenario | Cursor | Cycle | Window/title | Message |
|---:|---|---:|---:|---|---|
| 1 | CR before any accumulated text | -1 | 3 | none | none |
| 2 | One line | -1 | 3 | none | `One line`, 200 ticks |
| 3 | Two lines, implicit title | -1 | 3 | `Scroll` | none |
| 4 | Explicit `@Custom title` | -1 | 3 | `Custom title` | none |
| 5 | Empty `@` title | -1 | 3 | `Interaction` | none |
| 6 | Selected `MISSING` hyperlink | -1 | 3 | `Scroll` | none |
| 7 | Selected `GO` hyperlink | -1 | 13 | `Scroll` | none |

The pinned direct Pascal capture is [`2026-12-01-e2-05-oop-text-window-dispatch.out`](2026-12-01-e2-05-oop-text-window-dispatch.out), **1,622 bytes**, SHA-256 `f60a7fbb78898d48a77f78eff3e000a0d20562aa0cad9224e39d0fb7937f979e`. Production capture was `build/runtime-compatibility/oop_label.wasm`, **71,713 bytes**, SHA-256 `f381311a6957fd8b310afd50e13a4e2f2d2e542b5bb39b327bcbd58b06e813b0`; that generated binary remains ignored and is not retained.

## Oracle and production setup

`tools/pascal-compat/OOPWIN.PAS` calls the untouched reconstructed `OopExecute` against seven deterministic scripts. Reference `OOP.PAS` remained unchanged at SHA-256 `d67e00ab15a25fcd95da92d7297ab90bad5d1f02d55c18327b8f952295998c50`. The staged copy uses the existing virtual CGA framebuffer hook in `VIDEO.PAS`; staged `TXTWIND.PAS` injects Enter after the original `InputUpdate` to close/select the displayed window. This controls input only. The original OOP parser, text-window routines, `DisplayMessage`, and `OopSend` execute in the compiled Pascal oracle.

The production differential invokes the actual `zoo_oop_execute` implementation. The harness captures `zoo_display_message` arguments instead of linking the full game-message renderer; its message timer, board mutation, and displayed-cell side effects are outside this probe and remain covered by their separate runtime tests. The object-window handoff is completed using deterministic test input: the harness provides the selected hyperlink and calls the actual OOP continuation. Its text-line storage is a capture seam; the tested result is the OOP request title, cursor, cycle, and follow-up route. No host pointer equality is compared.

## Reproduction

From the repository root, with Turbo Pascal 5.5 staged in `build/pascal-compat-run/Z` and DOSBox-X 2026.10.01 available:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 `
  -OopTextWindowDispatchOnly `
  -PascalToolchain build/pascal-compat-run/Z `
  -DosboxExecutable 'C:\path\to\dosbox-x.exe'
```

The focused runner compiles/runs the direct Pascal probe, rebuilds and runs `tools/runtime-compat/verify.ps1`, and invokes `compare-oop-text-window-dispatch.js`. Observed results: one Turbo Pascal session passed; runtime suite exit code 0; seven cases and 756 fields matched; comparator exit code 0. This focused run does not count as a clean-suite or E2-10 integrated-fixture rerun.

## Tested revision and toolchain

The probe and comparator code are committed at `c3217e6a299e291a5ce1623dc1878c7f8304abeb` (tree `50034a1c175076be9c2bb1d4505fbabd49823b61`). Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`; DOSBox-X 2026.10.01, executable SHA-256 `B8D6A5D0FB7C6C3BB4CE18BB3E306EED77F0865B898E262322AC94C7D11971D3`; Android NDK 27.2.12479018 / Clang 18.0.3; Node `v22.19.0`; Python 3.13.7. Compiler and emulator binaries are external and are not included in the repository.
