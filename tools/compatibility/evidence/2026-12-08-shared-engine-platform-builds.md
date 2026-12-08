# Shared-engine platform build recheck — 2026-12-08

## Result

The Android and Windows frontends built from the same checkout, and both consume the shared LibZoo engine. This is a platform non-regression check for E2-11-AC004; it does not close an Engine 2.0 acceptance case or release blocker.

- Checkout: `d8ffc9ab15bc32a506fc6131f23d33916589a7e8`, tree `8302925ca8613ceee1056ced36a0b26ad65a3eaf`.
- Shared engine implementation: `41d1afed344bc18a43d9c5fe084ab2f11b729c17`; the intervening commits changed documentation and verification records, not engine/frontend source.
- The checkout tree was available on the `kerryhigh/zzt-port` public `main` branch at mapped commit `cb71fc435ab2678ebe3a4ad7e167c03520479a20` during verification.

## Android

- `powershell -NoProfile -ExecutionPolicy Bypass -File tools/android-compat/verify.ps1` — exit 0. All 256 CP437 bytes, DOS attributes/blink phases, monochrome mapping, and DOS keyboard mappings passed.
- `$env:GRADLE_USER_HOME='build/gradle-home'; .\gradlew.bat :app:assembleDebug :app:assembleDebugAndroidTest` — exit 0 with Gradle 8.11.1, Temurin JDK 17.0.20.1, and Android NDK 27.2.12479018. CMake configured and built both `arm64-v8a` and `x86_64` targets. The Android test APK also assembled.
- Debug APK: 1,124,046 bytes, SHA-256 `a6965fcb432b0e5c60a3edae86f516fdeb211b6ceeba3fc6ba2a69ab4508713d`.
- Android test APK: 67,144 bytes, SHA-256 `68e04cc2f2c2883442c141c7310f18f21c5fba4dd2a95977b2912cb8ed743ffa`.
- `adb devices -l` listed no connected device or emulator. No install or live-device smoke was performed.
- Gradle emitted non-fatal Android metrics-file access and SDK XML version warnings.

## Windows

- `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1` — exit 0. This configures and builds the native Release x64 executable, then runs CTest.
- CTest: 3/3 passed: `win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, and `win32_pcm_pascal_drum_timing`.
- Toolchain: Visual Studio 2022 MSBuild 17.14.19; Windows SDK 10.0.26100.0.
- Executable: `build/windows-stage1/Release/ZZT.exe`, 147,456 bytes, SHA-256 `a47f1396a17c9a1d0333aed7346dfe8a7c5e582940da779c57dfe58a15080d6c`.
- MSVC reported existing conversion, signedness, and unused-variable warnings; build and all tests passed.

## Milestone effect

The frozen inventory remains at 58 cases: 26 complete, 22 partial, 10 pending, and 0 failing. E2-07 and E2-10 remain the only closed blockers (2/11). This build recheck is not the E2-11 fresh-staging engine verification gate.
