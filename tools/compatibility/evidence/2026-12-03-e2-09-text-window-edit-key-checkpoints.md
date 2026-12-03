# E2-09 supplemental: `TextWindowEdit` per-key checkpoints

## Result

The existing Scroll editor tape first exposed a cursor mismatch after Ctrl+Y: compiled Pascal reported cursor position 2 and shared LibZoo reported 50. The reference `TXTWIND.PAS::TextWindowEdit` clamps `charPos` to the current line end at the start of every input cycle, before reading the next key. The shared implementation had omitted that between-key clamp. `zoo_window_edit_key` now applies the same source-ordered clamp before processing each key.

After the correction, the same deterministic tape matches **23/23 key checkpoints and 4,807/4,807 captured fields**. The original nested Scroll-editor final text still matches 3/3 fields, the line-cap comparison still matches 14/14 selected fields, and the focused shared runtime suite exits 0. The initial mismatch is explained by the missing source behavior and is no longer an unexplained difference.

This closes no frozen acceptance case. E2-09-AC002, AC004, and AC005 remain partial; the editor operation inventory is broader than this tape. No E2-10 fixture, clean-suite credit, or blocker closure is claimed.

## Direct compiled-Pascal evidence (D)

- `tools/pascal-compat/EDTBRCH.PAS::CaptureTextWindowEditKeyCheckpoints` seeds a real `TTextWindowState` with `OLD` and calls the original compiled `TextWindowEdit` with the 23-key sequence: Right, Insert, `X`, Insert, Backspace, Delete, Left, Enter, Down, Page Down, Right, Right, Up, `A`, Down, Page Up, Page Down, Left, Enter, Up, Backspace, Ctrl+Y, Escape.
- The clean staging copy adds an explicit, inline observer after each original key transition. It records key byte, one-based line position, cursor position, insert mode, line count, and the length plus 50 CP437 byte slots for each of four lines. The observer does not call back into or alter the Pascal routine. The staged `InputUpdate` tape is deterministic and `QuietWrite` suppresses screen writes.
- Two fresh Turbo Pascal 5.5 / DOSBox-X sessions produced the same 9,718-byte CRLF `EDTKEYS.OUT`, pinned at `tools/pascal-compat/oracle-outputs/EDTKEYS.OUT` (SHA-256 `5C04218CBD3E14ABAF6A6197E900741E5759558272687540CE73DCA33EE7439A`). The verifier now checks both fresh-session repeatability and this pinned output.
- `.gitattributes` explicitly preserves the raw bytes of `EDTKEYS.OUT` and the earlier `EDTLMAX.OUT` (`-text -eol whitespace=cr-at-eol`). Their indexed blobs retain 9,718 and 51 bytes respectively, and the per-key oracle hash matches after staging. This prevents a clean checkout from normalizing away the DOS CRLF bytes. The pin-preservation checkpoint is [`f5dd46b63f75c2a3ef8aaa8cc073c6b8128ac9ff`](https://github.com/kerryhigh/zzt-port/commit/f5dd46b63f75c2a3ef8aaa8cc073c6b8128ac9ff), whose tree was verified through the connected GitHub integration.
- The untouched reconstructed source hash is `F389F2E73CC764933AC16F7A247841B955AF4B7519025D96586FB0A04A9C509A` for `third_party/reconstruction-of-zzt/SRC/TXTWIND.PAS`.

## Source-derived mapping (S)

The original `TextWindowEdit` loop performs its cursor-to-line-end clamp before `InputReadWaitKey`, then applies the selected key branch. The captured tape reaches navigation and page movement, both insert modes, overwrite, character Backspace and Delete, Enter splitting, blank-line Backspace deletion, Ctrl+Y deletion, and Escape. The differential gave direct evidence for the cursor-clamp omission and its correction.

## Production differential and regression (DP/P)

- `tools/pascal-compat/compare-editor-stat-text.js` compares the direct trace with the actual shared `zoo_window_edit_begin` / `zoo_window_edit_key` route: **23/23 checkpoints and 4,807/4,807 fields match**. The existing nested Scroll `EditorLoop` output also matches **3/3** final text fields.
- `tools/runtime-compat/editor_flood_fill.c::run_text_window_edit_branch_checks` records production state after each real `zoo_window_edit_key` call. The existing Pascal-shaped allocation/release assertions remain production-only; no numeric Pascal pointer equality or host allocator identity is required.
- The focused verifier, including the shared runtime compatibility suite, exited 0:

  ```text
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorStatTextBranchesOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
  ```

- Toolchain: Turbo Pascal 5.5 (`TPC.EXE` SHA-256 `3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909`); DOSBox-X 2022.09.0 (executable SHA-256 `B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6`); Android NDK 27.2.12479018 / Clang 18.0.3 for the shared WASM runtime suite; Node v22.19.0; Python 3.13.7.

## Remaining limits

This trace covers one 23-key tape and captures four lines with 50 bytes per line. Other editor mutation branches, longer-document scrolling, malformed states, allocation failure, and the rest of the frozen E2-09 cases remain. Windows and Android frontend builds were not rerun; the change is in shared engine code and the focused shared runtime suite passed. This is not a clean Engine 2.0 suite.

## Checkpoint provenance

The shared engine fix, direct trace harness, and pinned oracle are local commit `fdd13a44e1f6fe299246bf33937695ac9e29110d`, tree `737cf2ea0d3b527f32715a792973d5a211179997`, parent `7a6949dce504c00da46dcb1ea86e9d44daef1a73`. The connected GitHub integration published the same tree as [`de3d0b53415d0aecc8bcc691a91ce704c3114856`](https://github.com/kerryhigh/zzt-port/commit/de3d0b53415d0aecc8bcc691a91ce704c3114856), parented to published checkpoint `a7fde2c53cfc1c5e07bfa421ed7e79f3ee23e692`.

The CRLF pin-preservation follow-up is local commit `df8d8d0e7b622ee89dccefa9de8c9e29e6d68614`, tree `d047fc6efd04cb758d19f4662416f0c2a3873acd`, parent `fdd13a44e1f6fe299246bf33937695ac9e29110d`. It was published as [`f5dd46b63f75c2a3ef8aaa8cc073c6b8128ac9ff`](https://github.com/kerryhigh/zzt-port/commit/f5dd46b63f75c2a3ef8aaa8cc073c6b8128ac9ff), parented to the engine checkpoint. GitHub file lookup confirmed the exact raw oracle blob IDs.
