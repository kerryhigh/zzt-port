# E2-03 BoardEnter dark-room hint differential

**Result: focused D/DP/P pass; E2-03-AC001 remains partial.** This verifies the existing `BoardEnter` normal-light, first-dark, and repeated-dark routes against the compiled reconstructed Pascal engine. It adds no acceptance case, E2-10 replay fixture, clean-suite credit, or blocker closure.

## Compared behavior

The direct `BOARDIN.PAS` probe calls the unchanged Pascal `WorldCreate`, `BoardCreate`, and `BoardEnter` routines. Two fresh DOSBox-X executions produced byte-identical 317-byte captures. The pinned direct-Pascal output is [`BOARDIN.OUT`](../../pascal-compat/oracle-outputs/BOARDIN.OUT), SHA-256 `C902A3131074D817739A8D81E9ABC60FEE5ECA9B700F5977A5C0DB441186A5A1`.

The production capture runs the actual shared `zoo_board_enter`, `zoo_display_message`, `zoo_display_message_bytes`, and stat mutation code from `zoo_game.c`. This also maps the nested `GAME.PAS::DisplayMessage` routine to its shared implementation for this captured path. It compares:

- **Light entry:** start coordinates, board timer reset, retained one-time hint flag, zero message stats, and zero message length.
- **First dark entry:** start coordinates, board timer reset, consumed hint flag, stat count and `(0,0)` location, cycle `1`, timer `22`, tile element `E_MESSAGE_TIMER` (`2`), and all 41 message bytes.
- **Repeated dark entry:** the same state values and all 41 retained message bytes, showing the one-time hint does not replace or duplicate the existing message stat.

The direct differential matched **28 captured fields and 82 message bytes across 3/3 routes**. The production assertions additionally verify the message tile, one-stat count, timer, and the sidebar update callback. This covers `DisplayMessage`'s nonempty creation path; replacement of an existing message stat, an empty message, and timer expiry remain unverified for this routine. Sidebar drawing and `VideoWriteText` are suppressed/captured adapters; no gameplay routine is replaced.

## Reproduction and evidence classification

Command:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -BoardEnterOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:/DOSBox-X/dosbox-x.exe'
```

This focused command compiled the reconstructed Pascal engine and probe in one DOSBox-X session, then ran the compiled Pascal probe in two fresh sessions. It ran `tools/runtime-compat/verify.ps1` (exit `0`) and `tools/pascal-compat/compare-board-enter.js` against the compiled production capture. Turbo Pascal 5.5 `TPC.EXE` SHA-256: `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X `2022.09.0`; Android NDK `27.2.12479018` / Clang `18.0.3`; Node `v22.19.0`; Python `3.13.7`.

Evidence classes: **D+DP+P+S**. D is the unchanged compiled Pascal behavior and repeated direct output. DP is the current shared production comparison. P is the full runtime compatibility suite passing once. S maps the Pascal routine to `zoo_board_enter` and identifies the stubbed presentation boundary. The direct reference source is [`GAME.PAS`](../../../third_party/reconstruction-of-zzt/SRC/GAME.PAS), SHA-256 `38FFCD9A3FD10AF6EBFA7C457D957A3737BBDDE69A081E3B3C3C7043ABA09596`; the production file is [`zoo_game.c`](../../../third_party/libzoo/src/libzoo/zoo_game.c), SHA-256 `7B72235BA2F1E87C793FC5A307827EC29D85AD48F4A89939A7BD46C781798CF9`. The `zoo_board_enter` body remains 462 bytes with SHA-256 `B811336EB1D325BB19134FF3D008974C691FAD978EABA1609EF97891E90B4C78`.

The production engine source was the local checkpoint `c26915aa56e34f05a076654a21837547516019ef` (tree `3ce6121096445f7ea9520a29f629b702dabe9e6a`), mirrored by connected-integration commit `6bd082c5b05c663403274de6bb20b6adbe19af96`. The probe source, C capture harness, comparator, and raw oracle are separately hashed in the machine-readable record [`2026-12-09-e2-03-board-enter-dark-hint-differential.json`](2026-12-09-e2-03-board-enter-dark-hint-differential.json).

An initial freestanding harness build exposed an unprovided libc `strlen`; the capture now uses a bounded scan. The successful verification above includes the corrected harness. There were no Pascal/production behavioral mismatches. Other file-backed transition callers, transition failure routes, and long-running world lifecycle sequences remain open under E2-03.
