# ZZT Engine Port

This repository contains a shared C implementation of the original ZZT game engine, an Android frontend, a native Windows frontend, and a reconstructed Pascal reference tree with compatibility probes. The project preserves the observable behavior of DOS ZZT, including file-format oddities and gameplay bugs.

## Engine 2.0 compatibility milestone

The LibZoo implementation at [`7fb3e89a8467e66a4b8cbc290c708b9fa5290886`](third_party/libzoo) is the project's version 1.0 baseline. Engine 2.0 is a finite verification milestone for a stable, platform-independent engine. It does not authorize gameplay changes or new features. The release blockers and acceptance rules are in [`ENGINE_2.0_CHECKLIST.md`](ENGINE_2.0_CHECKLIST.md); live counts and latest evidence are in [`COMPATIBILITY_PROGRESS.md`](COMPATIBILITY_PROGRESS.md). The fixed ten-scenario E2-10 corpus is recorded in [`integrated_replay_fixture_manifest.json`](tools/compatibility/integrated_replay_fixture_manifest.json).

Engine 2.0 covers shared world and board state, gameplay timing, element and object behavior, ZZT-OOP, file semantics, editor mutations, high-score behavior, logical text-cell writes, and logical sound events. Windows and Android presentation, device adapters, rendering, physical input, audio output, packaging, and distribution are outside that milestone.

## Current status

The shared engine is used by both frontends. The latest clean Turbo Pascal 5.5/DOSBox-X suite (2026-11-29, local source commit `c785d2a46b359879cbfacc6fda45af4d128beb6d`) passed 167 direct sessions (64 standard, 103 standalone), 87/87 configured Pascal/production comparisons, and integrated fixtures F01–F10 at 238 checkpoints / 824,821 state-field comparisons / 169 logical cycles, with zero unexplained comparable mismatches. E2-07 and E2-10 are closed. E2-08 remains partial: platform-neutral playfield cell-event capture and the Player tick glyph/cell-write comparison are verified, while broad cell/text-window and logical-sound comparisons remain open. The frozen inventory has 54 cases (19 complete, 21 partial, 14 pending); 2/11 blockers are closed. Since that clean run, focused OOP dispatch work closed E2-05-AC005: all 178 executable OOP branch sites now have D+DP route evidence, enforced by the source audit. AC002/AC003 and the E2-05 blocker remain open; this does not claim exhaustive command-state or compound-predicate coverage. Android `assembleDebug` and `assembleDebugAndroidTest` plus the host CP437/key checks passed on 2026-12-01. ADB could not start its local server during the fresh device check, so the current package has not been verified on a device. Windows x64 build plus CTest (3/3) also pass. These results do not claim complete ZZT compatibility; see [COMPATIBILITY_PROGRESS.md](COMPATIBILITY_PROGRESS.md) for blocker counts and remaining work. A focused E2-06 direct-Pascal differential compares both inactive slot 151 release paths: without an active alias, `RemoveStat` frees the one-byte script and the next `AddStat` reuses it; with active stat 1 sharing the block, the byte `Q` is retained and `AddStat` gets a distinct block containing `R`. Two fresh Pascal sessions were byte-identical; production matched 990/990 fields across thirteen scenarios and 176 ordered writes, and the runtime compatibility suite passed. This is supplemental evidence for E2-06-AC001 through AC004 only; those cases and the blocker remain partial/open. A separate 2026-12-02 D/DP sweep compares every strict prefix of one Pascal-produced .BRD record through EditorTransferBoard: 289/289 cases, 2,312/2,312 state fields, and 92,191/92,191 serialized board bytes matched with zero unexplained differences in two identical fresh DOSBox-X sessions; E2-02 remains partial. See [the focused evidence](tools/compatibility/evidence/2026-12-02-e2-02-pascal-brd-every-byte-truncation.md). The latest full clean Engine 2.0 suite remains 2026-11-29. Windows Release x64/CTest (3/3) and Android debug/test APK builds previously passed for the same engine source revision; device testing remains pending.

The Android app keeps its portrait 60×25 playfield. The native Windows frontend presents the DOS 80×25 grid, but its available command and editor coverage is still partial; consult the platform checklists for those remaining frontend requirements. Platform UI, device, and distribution requirements do not gate Engine 2.0.
## Build

### Android

Install JDK 17, Android SDK Platform 35, and Android NDK 27.2.12479018. The checked-in Gradle wrapper uses Gradle 8.11.1 and Android Gradle Plugin 8.10.0. From the repository root:

```powershell
./gradlew :app:assembleDebug
```

The debug APK is written under `app/build/outputs/apk/debug/`. Android Studio can also open this Gradle project. A connected Android device is required for live device checks; a successful build is not device validation.

### Native Windows

On 64-bit Windows, install Visual Studio 2022 C++ build tools, CMake 3.22 or later, and Python 3:

```powershell
cmake -S windows -B build/windows-x64 -G "Visual Studio 17 2022" -A x64
cmake --build build/windows-x64 --config Release
ctest --test-dir build/windows-x64 -C Release --output-on-failure
```

Run `build/windows-x64/Release/ZZT.exe`. CTest covers the Windows engine/I/O smoke path, renderer scaling, and logical PCM timing; it does not prove full DOS compatibility.

## Compatibility verification

Run the platform-independent production and serializer checks from PowerShell:

```powershell
./tools/serializer-compat/verify.ps1
./tools/highscore-compat/verify.ps1
./tools/runtime-compat/verify.ps1
./tools/android-compat/verify.ps1
```

The shared high-score harness also requires Node.js, Java 17, and the Android NDK used by this project; it compiles the actual LibZoo C implementation to WASM and separately checks Android CP437 name encoding. The direct Pascal suite needs a private local Turbo Pascal 5.5 installation containing `TPC.EXE` and `TURBO.TPL`, plus DOSBox-X. Those proprietary toolchain binaries are intentionally excluded from this repository. Configure a local copy of Turbo Pascal under `build/pascal-compat-run/Z` or pass `-PascalToolchain`; then run:

```powershell
./tools/pascal-compat/verify.ps1 -DosboxExecutable "<path-to-dosbox-x.exe>"
```

The reconstructed source documents Turbo Pascal 5.5 acquisition and build requirements in [`third_party/reconstruction-of-zzt/README.MD`](third_party/reconstruction-of-zzt/README.MD). Node.js is required for JavaScript differential comparators. Verification staging, generated objects, APKs, local compiler binaries, and caches are ignored by Git. Turbo Pascal 5.5 must be obtained separately and configured locally; do not add its executables to commits.

Evidence labels used in the checklist and reports:

- **D** — direct probe of compiled Pascal source, with environmental hooks recorded.
- **S** — expectation derived from Pascal source but not executed by the compiled oracle.
- **P** — production-only regression with no matching Pascal output.
- **DP** — direct Pascal output compared with production output.
- **I** — integrated gameplay replay from shared initial state through named cycle and transition checkpoints.

These categories are reported separately; focused probe counts are not a substitute for integrated gameplay coverage.

For each frozen acceptance case, `required_evidence_classes` lists the evidence types that case needs; this is a plan and does not imply completion. `evidence_class` records evidence attached to the case so far. The progress report shows missing evidence classifications and required-class mappings separately.

## Source and licensing

Project-specific original code is licensed under the root [MIT license](LICENSE). The LibZoo baseline and reconstructed Pascal source retain their own MIT notices and the reconstruction's Epic MegaGames attribution; see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) and the license files under `third_party/`. The reconstruction repository identifies `TOOLS/LZEXE.EXE` and `TOOLS/LZEXE.DOC` as separately licensed; they are excluded from publication. Turbo Pascal and DOSBox-X executables are external verification dependencies and are not bundled.

Upstream sources:

- [LibZoo](https://github.com/asiekierka/libzoo), baseline commit `7fb3e89a8467e66a4b8cbc290c708b9fa5290886`.
- [Reconstruction of ZZT](https://github.com/asiekierka/reconstruction-of-zzt), pinned in [`PORT_CHECKLIST.md`](PORT_CHECKLIST.md).

## Known gaps

The high-score table's initialization, load/reset, save, ranking, and insertion semantics live in shared LibZoo; Android keeps file access and CP437 name encoding in its frontend adapter. Direct Pascal and production evidence now includes a six-case `.BRD` editor-transfer matrix with controlled DOS allocator history, but the complete four-format serialization/error-boundary matrix remains open. Broader editor mutations still need shared implementation and direct comparison; 814 source-inventory entries remain unclassified and 76 adapter/presentation entries are explicitly excluded. E2-07 and E2-10 are closed; E2-01–E2-06, E2-08–E2-09, and E2-11 remain partial/open. Physical Android device testing is not part of Engine 2.0, but remains an open Android port validation item.
