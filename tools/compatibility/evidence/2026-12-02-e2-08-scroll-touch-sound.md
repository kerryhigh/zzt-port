# E2-08 `ElementScrollTouch` logical sound queue differential

## Result

The focused direct compiled-Pascal/production comparison passed for both existing Scroll title routes. It matches **522/522 logical sound-queue fields**, including all **40/40 active queue bytes** across the two cases. The existing Scroll checks also match **9,782/9,782 ordered in-window cell events** (39,128 event fields) and **8,000/8,000 final screen bytes**.

The default and `@Scroll` title routes both emit priority 2, a playing logical queue at position 1, duration multiplier/counter 1, and the same 20-byte pattern:

```text
48,1 32,1 50,1 34,1 52,1 36,1 53,1 37,1 55,1 39,1
```

Every route captures all 255 Pascal `SoundBuffer` positions; inactive positions are represented as `-1` and compared as such. The pinned direct Pascal `SCROLLTH.OUT` is 1,849 bytes, two DOS-CRLF rows, SHA-256 `452CA9BBF44FA961CD12868CFD05CB102AF0CE176283F15735891C882CA7E24B`. Two fresh direct Pascal runs produced byte-identical output. The production comparator also passed after adding the fixed cue assertion.

This is supplemental **D/DP** evidence for E2-08-AC003. It adds no acceptance ID, clean-suite credit, integrated fixture credit, or blocker closure. AC003 remains partial because other gameplay sound producers, event ordering, timer progression, and stop interactions remain in scope.

## Deterministic capture boundary

`SCROLLTH.PAS` directly calls the reconstructed `ElementDefs[E_SCROLL].TouchProc`; it does not patch that callback or `SoundQueue`. The probe disables hardware sound output but retains the logical queue. It calls the existing `SoundUninstall` routine after the `Sounds` unit initializes, restoring the prior DOS INT 1Ch vector so the asynchronous `SoundTimerHandler` cannot clear `SoundIsPlaying` during the longer modal Scroll callback. That timer is covered separately by direct timer probes. This controls only the environmental timer input for this immediate queue snapshot.

The existing staged `TxtWind` `TextWindowProbeAutoEscape` hook supplies Escape after the window draw, and `VideoWriteText` is redirected to capture the same ordered cell and screen output as the earlier Scroll differential. No reconstructed Pascal gameplay source or shared production engine routine was edited. Production uses `zoo_e_scroll_touch`, the normal `zoo_sound_parse` and `zoo_sound_queue` path, and the real shared text-window code; the harness captures the sound state after the callback.

## Verification

Focused command (run three times; all three final runner invocations exited 0):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -ScrollTouchOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable '<external DOSBox-X 2022.09.0 executable>'
```

The focused runner compiled and executed the direct Turbo Pascal probe, ran the production runtime compatibility suite (exit 0), and ran the D/DP comparator. A final standalone invocation of `compare-scroll-touch.js` also exited 0 after the expected 20-byte cue was pinned in the comparator. No full clean Pascal suite or E2-10 fixture run was performed.

Toolchain: Borland Turbo Pascal 5.5, `TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`; DOSBox-X 2022.09.0, executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`; Node v22.19.0; Python 3.13.7; NDK 27.2.12479018 / Clang 18.0.3.

The direct Pascal cell-event and screen outputs remain in ignored build staging: `SCROLLCE.OUT`, 212,997 bytes, SHA-256 `EA6E0CF491B95C7025155F09659578721090A15670B188BD48A90A8DDF878DF2`; `SCROLLSC.OUT`, 29,293 bytes, SHA-256 `D78F8DB3A6040A62E14785C95532681CADAA84C17B50FEF34A92738835DFEAB2`. The production capture was `oop_movement.wasm`, 227,406 bytes, SHA-256 `8140DF7161EF4A7D45C871CC3C0BDE7C36F82FD5B18F3D081F19F44325B6E265`.

## Source provenance

The tested engine baseline is local commit `24b5e9ce068a9feff709741cafb91921a40aeb64`, tree `4d7904a0516c4dc00e28e5fe97e4002cb1ea7a9f`; this probe changes only test capture and comparison code. The untouched reference-source manifest is `tools/compatibility/reference_source_hashes.sha256`, SHA-256 `E9FCBB6AD5557C63CB07D884091D0E76BBA22E58F136AAA120F1BCD9E3266538`.

| File | SHA-256 |
|---|---|
| `tools/pascal-compat/SCROLLTH.PAS` | `D5F7F0B70CCC125B6C25E197E27B35BB2C143CD94A3B3CA4E85D242DD2A7E85E` |
| `tools/pascal-compat/compare-scroll-touch.js` | `72A095DCB65AA2F55F43377B965773CEBCC57D7121AA8DFA91478974A9C8D5F6` |
| `tools/runtime-compat/oop_movement.c` | `C1DBA5669664C4F51B93CE801CCAD2C27823E7F4DBCC173CA50EC0C32A2711F7` |
| `third_party/libzoo/src/libzoo/zoo_elements.c` | `4EEFE794F77C28219EBE4090E39B2BA61173B514808351DF88B465E5D3894747` |
| `third_party/libzoo/src/libzoo/zoo_sound.c` | `3F5839A2D70E31A0C3684100F396A19168086B97EE9DA97C9FAF16E1312FB5BA` |
| `third_party/reconstruction-of-zzt/SRC/ELEMENTS.PAS` | `9850C7C2F3B8BFA16B2D4842BB85B1FE5100630C3C7D3C73C5007EBC095C4F71` |
| `third_party/reconstruction-of-zzt/SRC/SOUNDS.PAS` | `9A24453F13EA86CF832719F204BEF135B41A0FD6FED4C1D80657551516406378` |
