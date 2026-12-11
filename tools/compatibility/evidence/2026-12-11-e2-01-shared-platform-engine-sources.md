# E2-01-AC004 — shared engine and canonical fixture path

Date: 2026-12-11  
Evidence class: S+P. The source audit establishes shared-source and fixture-path structure; the current-checkout platform builds are production build evidence. This does not claim direct Pascal gameplay comparison or close E2-01 as a whole.

## Shared implementation and test path

The new `tools/compatibility/audit_shared_platform_engine_sources.py` audit passes. Android's `app/src/main/cpp/CMakeLists.txt` and Windows' `windows/CMakeLists.txt` compile the same 14 `third_party/libzoo/src/libzoo` semantic engine sources and the same three `ZOO_*` definitions. Both generate the OOP token source using the same `third_party/libzoo/tools/tok2c.py` and `zoo_oop_token.tok` inputs. The frozen gameplay rules remain in LibZoo; neither frontend contains a copied engine implementation.

Six LibZoo UI sources are shared. Android also compiles `zoo_sidebar_slim.c`, which the source list audit classifies as its presentation adapter; it remains separate from the 14-source engine comparison. Physical I/O, sound output, rendering, and frontend input adapters are also kept outside the shared semantic source set.

The canonical F01 fixture is `third_party/reconstruction-of-zzt/RES/DEMO.ZZT`. The Android runtime asset has the same SHA-256, `B54610B5A52B125FA3083F38F6BEEC1CF2178655575FC0D60E999E2659253831`, and the Windows smoke test consumes that same app asset. Both platforms use the common [`integrated_replay_fixture_manifest.json`](../integrated_replay_fixture_manifest.json), [`tools/pascal-compat/verify.ps1`](../../pascal-compat/verify.ps1) oracle runner, and [`tools/runtime-compat/verify.ps1`](../../runtime-compat/verify.ps1) shared-engine runner. The Pascal runner now invokes the source-set audit before its probe suite.

## Current-checkout build verification

Both platform builds were run from local source commit `3f7e97e4659a7f10bde5630b0ccbbf44f9fe0118`, tree `d30b39250a38de12132d51f83b30ca95f27bbe2d`. The same checkpoint is published as integration commit `00c86e7e972d8f04a7ca77b44c16d9270a485bfd`, with the prior published checkpoint as parent and the identical tree.

| Platform | Command | Result |
|---|---|---|
| Windows x64 | `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1` | Exit 0; Release x64; CTest 3/3 passed (`win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, `win32_pcm_pascal_drum_timing`). MSBuild 17.14.19; Windows SDK 10.0.26100.0. |
| Android | `$zztGradleHome = Join-Path (Get-Location) 'build\gradle-home'; $env:GRADLE_USER_HOME = $zztGradleHome; .\gradlew.bat :app:assembleDebug` | Exit 0; Gradle 8.11.1, Temurin JDK 17.0.20.1, NDK 27.2.12479018; native ABIs `arm64-v8a` and `x86_64` built. |

Windows output: `build/windows-stage1/Release/ZZT.exe`, 147,968 bytes, SHA-256 `23DD124A7AA38DCE61819F4D5B9552DD3180ABE548AC169A267748788FC56A0D`. Android output: `app/build/outputs/apk/debug/app-debug.apk`, 1,125,294 bytes, SHA-256 `4F392CFB64E1A14B3AA75AFD9139C5B79F37A031AC29C975FB2AE9F4C71D181F`.

The Android build emitted non-fatal SDK XML-version and `.android` metrics-file permission warnings. No Android emulator or physical-device smoke was run. These builds establish source sharing and platform compilation, not gameplay compatibility; the frozen Engine 2.0 Pascal and integrated replay requirements remain in force.

## Acceptance effect

E2-01-AC004 is satisfied: the source audit confirms one shared LibZoo semantic engine and one canonical fixture/oracle path, and both platform builds passed. No acceptance IDs, denominator, engine behavior, or integrated fixture counts changed. E2-01 remains partial because its routine map, editor mutations, and state-mutating source inventory are still open.
