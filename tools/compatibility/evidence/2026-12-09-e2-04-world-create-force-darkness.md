# E2-04 WorldCreate ForceDarknessOff reset

**Result:** the captured WorldCreate reset passes; E2-03-AC001 and E2-04-AC001 remain partial.  
**Evidence:** D+DP+P+S.  
**Code revision:** local ce70b75eb00b536d412ee50d05c342e009bc778e (tree 980bd966f61036ac3a872e622644df141de6e3b8); published mirror [936dbb77050461a98730028ab602c8bdd661f83a](https://github.com/kerryhigh/zzt-port/commit/936dbb77050461a98730028ab602c8bdd661f83a).

## Probe and result

The new direct Pascal probe tools/pascal-compat/WCFORCE.PAS seeds ForceDarknessOff to true, then calls the original WorldCreate. WorldCreate calls InitElementsGame, whose source sets ForceDarknessOff to false. The probe writes the resulting Boolean as 0/1.

Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced identical three-byte DOS text output (0 plus CRLF; SHA-256 13BF7B3039C63BF5A50491FA3CFD8EB4E699D1BA1436315AEF9CBE5711530354). The checked-in oracle output stores the normalized two-byte LF form. One direct Pascal/production comparison matched 1/1 values: Pascal false, production false. The full focused runtime compatibility suite passed with the production reset assertion enabled.

## Compatibility change

Source review found that Pascal InitElementsGame resets ForceDarknessOff during WorldCreate, while the previous zoo_world_create left the corresponding shared state unchanged. The shared engine now resets it to false at the matching point. No Pascal gameplay semantics or expected compiled-Pascal output were changed. The probe suppresses video writes only, initializes IoTmpBuf and the transition table, seeds the flag, and then calls the original WorldCreate.

InitElementsGame is also called from the original editor return path; that separate route remains outside this captured comparison. Other WorldCreate fields and lifecycle effects remain partial. The new evidence adds no acceptance ID, integrated replay fixture, clean-suite credit, or blocker closure.

## Verification record

- Focused command: powershell -NoProfile -ExecutionPolicy Bypass -File tools/pascal-compat/verify.ps1 -WorldCreateEditorDefaultsOnly -PascalToolchain build/pascal-compat-run/Z -DosboxExecutable C:/DOSBox-X/dosbox-x.exe (exit 0). This reran the existing editor-default oracle and captured the new ForceDarknessOff probe in two fresh sessions.
- Direct differential: node tools/pascal-compat/compare-world-create-force-darkness.js ... (1/1 value matched).
- Runtime suite: tools/runtime-compat/verify.ps1 exited 0.
- DOS toolchain: Turbo Pascal 5.5, TPC.EXE SHA-256 3155758683FC993653AD7076A0FA2B7D269D8838F4725F424B791F43DC56A909; DOSBox-X 2022.09.0, dosbox-x.exe SHA-256 B028A4D328302EA270722DEC69F3EC3A10EBF76BEBA72A51970DB33A88DF2BF6.
- Windows regression build: Visual Studio 2022 MSBuild 17.14.19 Release x64 target succeeded; CTest passed 3/3. The executable was 147,456 bytes, SHA-256 41719255B1C75DF5B23F4AB271AA8A1A917F43D102FED80613BD0581C5009DD0.
- Android regression build: Gradle 8.11.1 offline assembleDebug succeeded for arm64-v8a and x86_64; APK 848,502 bytes, SHA-256 E7F4188693D2312D155C27BDA5A197C3BC7D0B30BAB4EEFEC70E0EEB0400652B. No Android device execution is claimed.
- Tool versions: Android NDK 27.2.12479018 / Clang 18.0.3; Node 22.19.0; Python 3.13.7; PowerShell 7.6.9.

