# E2-09: EditorAppendBoard empty-title retry

**Result:** The reconstructed Pascal `EditorAppendBoard` repeat loop accepts an empty title result, prompts again, and completes the append with the next nonempty title. The focused shared-engine comparison matched all 28 final state fields in two runs. This is supplemental D/DP/P/S evidence for E2-09-AC002; the 54-case inventory is unchanged, AC002 remains partial, and no acceptance case or blocker closes.

## Source path and test intervention

`tools/pascal-compat/EDAPPEND.PAS` enters the original `EditorLoop` automatic-append branch and invokes the unmodified `EditorAppendBoard` routine at `third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:51-67`. The source executes `repeat PopupPromptString(...) until Length(Board.Name) <> 0` after `BoardCreate`.

For the focused staging copy only, the call to `PopupPromptString` returns an empty title the first time and `NEW` the second time. `BoardCreate` sets `Board.Info.TimeLimitSec` to zero (`GAME.PAS:278-287`); the deterministic hook temporarily changes that field to one as its call sentinel, then restores it to zero while returning `NEW`. The original repeat loop and append operations remain compiled and run as written. No Pascal gameplay statements are changed. The actual prompt drawing and physical key input are not exercised.

The resulting 28-field capture includes the final title length and bytes, active board/count/index, saved length, descriptor state, player/stat state, board tile attributes, and board information. A missing retry would leave the title empty and fail the pinned final-state comparison; the successful capture has title `NEW` and the original default time limit of zero.

## Verification

The focused command was run twice in separate Turbo Pascal 5.5 / DOSBox-X sessions:

```text
powershell -File tools/pascal-compat/verify.ps1 -EditorAppendOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:\DOSBox-X\dosbox-x.exe
```

Both runs exited 0. Each generated the same 67-byte DOS output with SHA-256 `18FFB7C9FC73BC827F9249580D38F4437D07D68B0033F16E459346341AA081DB`. The checked-in LF-normalized `EDAPPEND.OUT` is 66 bytes with SHA-256 `89ABFAE52BEF0404AAF185752DB76A10986A3B4FC81ABB5AAD20F32F924B4F99`. Each run's direct-Pascal/shared-LibZoo comparison matched 28/28 fields, and each ran the existing runtime, allocator-history, and serializer checks successfully.

The production comparison validates the final shared append state after the source loop reaches the valid title. The repeat itself belongs to the source editor's prompt flow; it is not counted as a production prompt-adapter test. This focused run adds no full-runner, E2-10 integrated-fixture, or E2-11 clean-stage credit. Other allocator histories and production allocation-failure behavior remain open.
