# E2-03 current-source mapping: `GameWorldSave`

**Date:** 2026-12-11  
**Evidence class:** D + DP + P + S  
**Acceptance status:** E2-03-AC001 and AC004 remain partial; no case was added or closed.

## Source-to-production map

`GAME.PAS::GameWorldSave` prompts for a filename, returns without saving when Escape is pressed or the accepted name is empty, updates the caller's filename after acceptance, assigns the world name only for the `.ZZT` extension, then calls `WorldSave`. There is no single production function corresponding to this mixed prompt and engine operation:

- The `.SAV` prompt and filename operation is in `zoo_ui_save_world_cb`.
- The `.ZZT` short-string name assignment maps to `zoo_editor_set_world_name`.
- Both formats serialize and close/reopen the active board through `zoo_world_save` and `zoo_io_world_write`.
- Prompt drawing, physical input, file enumeration, and path choice stay with the platform frontend.

The original routine does **not** set `World.Info.IsSave` based on `.SAV` or `.ZZT`; it preserves the existing field and the serializer writes that state. The current engine must not infer or normalize that flag from the suffix.

## Current-tree verification

The focused command was rerun against the current source tree and the confirmed run exited 0:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorSaveChangedOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

The output reports 6/6 controlled editor save-gate routes and 204/204 captured fields matched. The accepted editor `.ZZT` route matched all 835 serialized bytes, and the accepted `GameWorldSave('.SAV')` route matched all 835 bytes. The production save-prompt harness matched all three accepted, empty, and Escape outcomes. The focused runner also completed its shared runtime and serializer checks. No unexplained mismatch remained in these selected routes.

The compiled Pascal outputs `EDSAVEPATHS.OUT`, `EDSAVESAV.SAV`, and `EDSAVESAV.ZZT` repeat byte-identically across two DOSBox-X sessions. The reconstructed `GAME.PAS` source remains SHA-256 `38ffcd9a3fd10af6ebfa7c457d957a3737bbdde69a081e3b3c3c7043aba09596`. Current production function-body hashes (including braces) are recorded in the frozen routine inventory for `zoo_world_save`, `zoo_editor_set_world_name`, and `zoo_ui_save_world_cb`.

## Limits

This mapping covers the selected accepted, empty, and cancelled prompt routes, the `.ZZT` editor save gate, and the serialized outputs. Disk-full and write-error cleanup, all prompt and caller paths, and the full E2-03 save matrix remain open. It adds no integrated-replay fixture, E2-11 clean-stage credit, acceptance closure, or blocker closure.
