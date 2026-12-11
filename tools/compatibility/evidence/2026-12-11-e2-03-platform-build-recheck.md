# Shared engine platform build recheck

The shared Pascal-width helper change built through both platform frontends from local source `9f919f809bc3a628211eb25c72b7411e9cc211fd` plus the recorded worktree changes.

| Build | Result | Artifact |
| --- | --- | --- |
| Android `assembleDebug` | Passed, exit 0; arm64-v8a and x86_64 native targets | `app/build/outputs/apk/debug/app-debug.apk`, 846,782 bytes; SHA-256 `65839d663c0f69d79a2c7b9e9a482009e2b5ddf5041f40f08ad7fc6496468dab` |
| Windows Release x64 | Passed, exit 0; CTest 3/3 | `build/windows-math-helpers/Release/ZZT.exe`, 147,968 bytes; SHA-256 `851d824a81028d8f0e57a7b00a9ce88a2f574712c710a9f3d77bd51a54c443ca` |
| Shared runtime compatibility | Passed, exit 0 | `tools/runtime-compat/verify.ps1` |

Reproduction commands:

```powershell
.\gradlew.bat assembleDebug
powershell -NoProfile -ExecutionPolicy Bypass -File windows/build.ps1 -BuildDirectory 'build/windows-math-helpers'
powershell -NoProfile -ExecutionPolicy Bypass -File tools/runtime-compat/verify.ps1
```

The build used the preconfigured Gradle 8.11.1 wrapper cache; another machine may let the wrapper download this pinned distribution. Toolchain: Gradle 8.11.1, Temurin JDK 17.0.20.1, Android NDK 27.2.12479018 / Clang 18.0.3; Visual Studio 2022 C compiler 19.44.35215.0 / MSBuild 17.14.19, Windows SDK 10.0.26100.0, CMake 3.31.6. Android compilation emitted existing warnings for unused variables and a GCC-specific optimization pragma; the build passed. No Android emulator or device smoke was run. These builds confirm shared-source integration and regression health, not front-end behavior parity or Engine 2.0 completion.
