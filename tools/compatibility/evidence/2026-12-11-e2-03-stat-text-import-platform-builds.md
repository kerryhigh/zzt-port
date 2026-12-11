# E2-03 shared engine consumer build checks

These checks confirm that the new shared stat-to-text-window import API still compiles in both platform consumers. They do not establish Android device behavior, Windows frontend parity, an engine acceptance case, or Engine 2.0 completion.

## Android

- Command: `$env:GRADLE_USER_HOME='build\gradle-home'; .\gradlew.bat --offline :app:assembleDebug :app:assembleDebugAndroidTest`
- Result: exit 0; Gradle 8.11.1, Temurin JDK 17.0.20.1, Android NDK 27.2.12479018 / Clang 18.0.3; 64 actionable tasks, 10 executed and 54 up-to-date.
- The debug APK contains `arm64-v8a` and `x86_64` libraries. APKs: `app/build/outputs/apk/debug/app-debug.apk` (850,550 bytes; SHA-256 `1765b95a806f8882801539038d8197ad152081de3eec6ba9816ad203c9fa2a73`) and `app/build/outputs/apk/androidTest/debug/app-debug-androidTest.apk` (67,144 bytes; SHA-256 `68e04cc2f2c2883442c141c7310f18f21c5fba4dd2a95977b2912cb8ed743ffa`). No device or emulator test was run.

## Windows

- Command: `powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1 -BuildDirectory 'build/windows-e2-03-stat-data'`
- Result: exit 0; Release x64; Visual Studio 2022 MSVC 19.44.35215.0 / MSBuild 17.14.19, Windows SDK 10.0.26100.0, CMake 3.31.6.
- Direct CTest rerun through Visual Studio's bundled `ctest.exe` passed 3/3: `win32_engine_io_and_80x25`, `sharp_bilinear_integer_and_fractional`, and `win32_pcm_pascal_drum_timing`.
- Executable: `build/windows-e2-03-stat-data/Release/ZZT.exe` (147,968 bytes; SHA-256 `1e15d534a84a32f133bc42edac4c96e9996a95905c6e265281f679da5dc3f24b`). The program was not opened interactively in this check.

Both builds used local source revision `522f52d18d35208b2eae267ed962c5de0a926eac` plus the recorded worktree changes. The Windows compiler reported existing integer narrowing warnings; Android Clang reported the existing GCC-specific optimize pragma and unused-variable warnings. Build success adds consumer integration evidence only, not engine semantic verification.
