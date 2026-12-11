# ZZT Engine Port

This repository contains a shared C implementation of the original ZZT game engine, an Android frontend, a native Windows frontend, and a reconstructed Pascal reference tree with compatibility probes. The project preserves the observable behavior of DOS ZZT, including file-format oddities and gameplay bugs.

## Engine 2.0 compatibility milestone

The LibZoo implementation at [`7fb3e89a8467e66a4b8cbc290c708b9fa5290886`](third_party/libzoo) is the project's version 1.0 baseline. Engine 2.0 is a finite verification milestone for a stable, platform-independent engine. It does not authorize gameplay changes or new features. The release blockers and acceptance rules are in [`ENGINE_2.0_CHECKLIST.md`](ENGINE_2.0_CHECKLIST.md); live counts and latest evidence are in [`COMPATIBILITY_PROGRESS.md`](COMPATIBILITY_PROGRESS.md). The fixed ten-scenario E2-10 corpus is recorded in [`integrated_replay_fixture_manifest.json`](tools/compatibility/integrated_replay_fixture_manifest.json).

Engine 2.0 covers shared world and board state, gameplay timing, element and object behavior, ZZT-OOP, file semantics, editor mutations, high-score behavior, logical text-cell writes, and logical sound events. Windows and Android presentation, device adapters, rendering, physical input, audio output, packaging, and distribution are outside that milestone.

## Current status

Engine 2.0 is still in progress. The frozen inventory has 58 acceptance cases: 26 complete, 22 partial, 10 pending, and none failing. E2-07 and E2-10 are the only closed blockers (2 of 11). E2-02 remains partial after the focused AC009 fix for a controlled nonnil forward `.BRD` script alias. The [generated progress report](COMPATIBILITY_PROGRESS.md) has current blocker counts, evidence classes, known differences, and remaining work.

The latest full Turbo Pascal 5.5/DOSBox-X compatibility run, on 2026-12-08 at source `41d1afed344bc18a43d9c5fe084ab2f11b729c17`, passed 190 direct Pascal sessions (78 standard probes and 112 standalone/fixture sessions), 94/94 configured differential routes, and 96/96 actual comparison executions. All ten integrated gameplay fixtures passed: 238 checkpoints, 824,821 state fields, 169 logical cycles, and 587,560 per-cycle fields; there were zero unexplained comparable mismatches. The run reused staging, so it does not meet E2-11's fresh-staging release gate.

The AC009 direct differential passes in two fresh Pascal sessions: production BoardOpen matches 18/18 fields and shared `.BRD` editor import matches 17/17 fields per capture. The focused serializer suite passes. The [current platform recheck](tools/compatibility/evidence/2026-12-08-shared-engine-platform-builds.md) rebuilt Android debug/androidTest for arm64-v8a and x86_64 and passed Windows x64 CTest 3/3. No Android device or emulator smoke was run. The supplemental `.ZZT` strict-prefix matrix now verifies 15,360/26,465 prefixes; 11,105 remain, and this matrix adds no acceptance-case or blocker-closure credit.

Android retains its portrait 60×25 playfield; Windows presents the DOS 80×25 grid. Both frontends use the shared engine. Device testing remains pending where noted by the platform checklists and is outside the Engine 2.0 compatibility gate.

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

For the focused `DisplayMessage` empty/replacement differential, first run
`./tools/runtime-compat/verify.ps1` to build the shared production WebAssembly
harness, then run
`./tools/pascal-compat/verify-message-timer.ps1 -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable "<path-to-dosbox-x.exe>"`.
It compiles the direct Pascal probe, repeats it in two fresh DOSBox-X sessions,
checks the pinned raw oracle files, and compares all nine message-timer routes.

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

Engine 2.0 remains unfinished: nine blockers are still open, and partial compatibility cases remain across engine subsystems. The generated [progress report](COMPATIBILITY_PROGRESS.md) is the current source for acceptance counts, source-audit status, and remaining mandatory work. Toolchain-dependent Pascal verification requires Turbo Pascal 5.5 and DOSBox-X obtained separately; proprietary binaries are not redistributed. Platform UI, device testing, and distribution requirements are tracked separately from the shared engine milestone.
