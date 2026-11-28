# Missing trailing records through title selection and play

This is supplemental **D/DP** evidence for the existing E2-02-AC003, E2-02-AC004, and E2-03-AC001 cases. It does not add an acceptance ID, change any inventory status, or count as one of the ten E2-10 fixtures.

## Fixture and route

The generated `FULLFILE.ZZT` is 1,649 bytes. Its header declares 15 boards, its current board is board 0, and its only complete board record is board 0. The fixture SHA-256 is `82a6352e96c1cbe5f09f1f23bdc5696b9e63445191fb38159240b57e6ae22cdf`.

`TITLEIN.PAS` mode `M` reuses the existing title-world-selection probe setup. The verifier copies the fixture to the DOS working directory as `DEMO.ZZT`, then runs the original `GameTitleLoop` W selection, full `WorldLoad`, title-P play, one real paused gameplay cycle, and return-to-title. The staged `GAME.PAS` hooks inject Enter at the existing file-selector boundary and queue P after successful selection; the original `GameWorldLoad`, `TextWindowSelect`, `WorldLoad`, `BoardChange`/`BoardEnter`, `GamePlayLoop`, and `GameTitleLoop` bodies execute.

The production comparator receives the exact same file bytes through its memory I/O driver and executes the shared `zoo_world_load`, world selection/play, one gameplay cycle, and return-to-title path. It does not compare DOS directory enumeration or host filesystem access.

## Result

The direct Pascal output is 89,517 bytes with SHA-256 `066f0d665d57567d5c9765cfe673d5dfbc97fed2b4c72dfa161271b85940e7ec`. The existing title lifecycle comparator passed all three checkpoints and matched **10,278/10,278 comparable state fields**, with zero differences. The focused command was:

```text
node tools/pascal-compat/compare-title-lifecycle.js build/pascal-compat-verification/TITLMIS/INTEGPR.OUT build/runtime-compatibility/integrated_gameplay.wasm --world-select-play build/pascal-compat-verification/TITLMIS/DEMO.ZZT
```

This route starts on the complete board 0. It does **not** select or open absent board 1, and it compares no bytes read beyond a zero-length board record. The previously observed `GetMem(0)` allocation/pointer distinction and out-of-record heap bytes remain classified as allocator-dependent. Sound output, filesystem/path behavior, and the E2-10 fixture corpus receive no credit from this run.

## Reproduction inputs and environment

- Pascal probe source: `tools/pascal-compat/TITLEIN.PAS`, SHA-256 `4988b9970d9d4656ce6b7b72da359b0ed52a6db617257bcad197255321fb0f3d`.
- Integrated verifier source: `tools/pascal-compat/verify.ps1`, SHA-256 `89a8adafc5d08f688109ea098ca75daba850e8de25929d6e6896ec590b124ab5`.
- Compiler: the existing external Borland Turbo Pascal 5.5 `TPC.EXE` / `TURBO.TPL`; `TPC.EXE` SHA-256 `3155758683fc993653ad7076a0fa2b7d269d8838f4725f424b791f43dc56a909`.
- Focused DOS runner: `C:\DOSBox-X\dosbox-x.exe`, Windows file version `2022.09.0`, SHA-256 `b028a4d328302ea270722dec69f3ec3a10ebf76beba72a51970db33a88df2bf6`. This focused run used that installed executable. It is separate from the last completed clean suite, whose recorded DOSBox-X tool was `2026.10.01`.
- Published harness checkpoint: [local `56591f2`](https://github.com/kerryhigh/zzt-port/commit/1b2960a6fd702b45a4e3c67e85fe50fa417783e6), mirrored with the same tree in `kerryhigh/zzt-port`.
- Focused result is supplemental and outside the clean-suite session/differential totals. The clean suite was not rerun for this checkpoint.

