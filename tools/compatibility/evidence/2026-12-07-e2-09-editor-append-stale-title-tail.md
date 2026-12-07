# E2-09 supplemental `EditorAppendBoard` stale title tail

**Result:** The original Pascal append and save route preserves unused bytes in the fixed 50-byte board-title payload, and the shared LibZoo append/save path matches all 1,154 serialized bytes. This supplements E2-09-AC002; its status remains partial. No acceptance ID, integrated fixture, clean-suite credit, or blocker closure is added.

## Behavior under examination

Turbo Pascal short-string assignment updates the length byte and assigned prefix while retaining the unused fixed payload tail. `BoardCreate` assigns an empty title, and `EditorAppendBoard` then assigns the prompted title. This probe seeds the existing Pascal `Board.Name` payload with `0xC7` bytes before the original `EditorLoop` automatic-append route.

## Direct compiled-Pascal evidence (D)

- Probe: `tools/pascal-compat/EDAPPEND.PAS`, compiled with Turbo Pascal 5.5 and run under DOSBox-X 2022.09.0.
- The staging copy changes only the append prompt boundary to return an empty title once and `NEW` on retry, and the `EditorLoop` automatic append dispatch to exit after the real `EditorAppendBoard` returns. The original Pascal `EditorAppendBoard`, `BoardCreate`, `BoardClose`, and `WorldSave` routines remain unchanged.
- Setup clears the serialized board descriptors, runs `WorldCreate`, then sets `Board.Name` length to 50 and payload bytes to `0xC7`. The real append closes that board, creates the next board, retries the empty title, assigns `NEW`, and saves through the original `WorldSave` route.
- Two fresh DOSBox-X sessions emitted byte-identical 1,154-byte `EDAPTASV.ZZT` files. SHA-256: `5B3900B0A2F1DD1D0B7CE477A3699679AD919E4283462A9309D1AD5578785FFD`.
- The serialized board 0 name has length 50 and fifty `0xC7` payload bytes. The new board title has length 3, bytes `NEW`, then forty-seven retained `0xC7` bytes.

## Shared production comparison (DP/P)

- The serializer harness seeds the production Pascal-compatible raw name storage with the same length and payload, then calls `zoo_editor_append_board` and the real shared `zoo_world_save` / BoardClose path.
- Shared output matched the pinned direct-Pascal `.ZZT` file byte-for-byte: **1,154/1,154 bytes**, zero unexplained mismatches.
- The existing zero-tail append save still matches 1,154/1,154 bytes. The same focused run also retained the 28/28 append mutation comparison, 58/58 maximum-board snapshot comparison, and 3/3 allocator-history sessions against the clean 319-byte BoardClose control.
- The focused runtime and serializer compatibility suites passed with exit code 0. The full focused `-EditorAppendOnly` runner exited 0.

## Reproduction and scope

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -EditorAppendOnly -PascalToolchain 'build/pascal-compat-run/Z' -DosboxExecutable 'C:\DOSBox-X\dosbox-x.exe'
```

The scripted prompt is a deterministic boundary intervention; this does not test prompt drawing or physical keyboard input. The run reuses the focused staging path and is not E2-11 fresh-staging evidence. It adds no E2-10 integrated replay fixture and does not claim complete editor, allocator, or `.ZZT` serialization coverage.
