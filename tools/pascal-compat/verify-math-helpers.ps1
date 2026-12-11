param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not [IO.Path]::IsPathRooted($PascalToolchain)) {
    $PascalToolchain = Join-Path $repoRoot $PascalToolchain
}
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
foreach ($requiredFile in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $requiredFile) -PathType Leaf)) {
        throw "Turbo Pascal toolchain file is missing: $(Join-Path $PascalToolchain $requiredFile)"
    }
}
if (-not $DosboxExecutable) {
    $dosboxCommand = Get-Command dosbox-x.exe -ErrorAction SilentlyContinue
    if ($dosboxCommand) { $DosboxExecutable = $dosboxCommand.Source }
}
if (-not $DosboxExecutable -or -not (Test-Path -LiteralPath $DosboxExecutable -PathType Leaf)) {
    throw 'Pass -DosboxExecutable with a DOSBox-X executable path.'
}
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot 'pascal-compat-math-helpers'))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
if (-not $stageRoot.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to use a verification stage outside build: $stageRoot"
}
if (Test-Path -LiteralPath $stageRoot) {
    $resolvedStage = (Resolve-Path -LiteralPath $stageRoot).Path
    if (-not $resolvedStage.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to replace a verification stage outside build: $resolvedStage"
    }
    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
}
$stageSource = Join-Path $stageRoot 'SRC'
$stageBin = Join-Path $stageRoot 'BIN'
New-Item -ItemType Directory -Force -Path $stageRoot, $stageSource, $stageBin | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'MATHPRB.PAS') -Destination (Join-Path $stageRoot 'MATHPRB.PAS')

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [string]$Cycles = 'max') {
    $lines = @(
        '[sdl]', 'output=surface', '[dosbox]', 'machine=svga_s3', 'memsize=16',
        '[cpu]', 'core=normal', ('cycles=' + $Cycles), '[autoexec]',
        ('mount c "' + $stageRoot + '"'), 'C:', 'CD \'
    ) + $Commands + @('exit')
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) {
        Stop-Process -Id $process.Id -Force
        throw "DOSBox-X timed out in $Name. Review $stageRoot\$Name.LOG."
    }
    if ($process.ExitCode -ne 0) { throw "DOSBox-X exited with code $($process.ExitCode) in $Name." }
}

Write-Host 'Compiling the untouched reconstructed Pascal engine and direct helper probe.'
Invoke-DosboxSession 'MATH-ENGINE-COMPILE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
    throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
}
Invoke-DosboxSession 'MATH-PROBE-COMPILE' @('TPC.EXE /B /EBIN /UBIN /ISRC /USRC MATHPRB.PAS > MATHPRB.LOG')
$probeExe = Join-Path $stageBin 'MATHPRB.EXE'
if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
    [IO.File]::ReadAllText((Join-Path $stageRoot 'MATHPRB.LOG')) -match 'Error\s+\d+:') {
    throw "Turbo Pascal math-helper probe compilation failed. See $stageRoot\MATHPRB.LOG."
}

$captures = [Collections.Generic.List[byte[]]]::new()
foreach ($runName in @('MATH-PROBE-RUN-A', 'MATH-PROBE-RUN-B')) {
    $outputPath = Join-Path $stageRoot 'MATHPRB.OUT'
    if (Test-Path -LiteralPath $outputPath) { Remove-Item -LiteralPath $outputPath -Force }
    Invoke-DosboxSession $runName @('BIN\MATHPRB.EXE')
    if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
        throw "Direct Turbo Pascal helper probe did not write MATHPRB.OUT in $runName."
    }
    $captures.Add([IO.File]::ReadAllBytes($outputPath))
}
if ([Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String($captures[1])) {
    throw 'Direct Pascal helper captures differed across fresh DOSBox-X sessions.'
}
$pinnedOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\MATHPRB.OUT'
if (-not (Test-Path -LiteralPath $pinnedOracle -PathType Leaf) -or
    [Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOracle))) {
    throw 'Fresh direct Pascal helper output differs from the pinned oracle capture.'
}

$gradleText = [IO.File]::ReadAllText((Join-Path $repoRoot 'app\build.gradle'))
$ndkMatch = [regex]::Match($gradleText, 'ndkVersion\s+[\x27\x22]([^\x27\x22]+)[\x27\x22]')
if (-not $ndkMatch.Success) { throw 'Could not read ndkVersion from app/build.gradle.' }
$ndkRoot = $env:ANDROID_NDK_HOME
if (-not $ndkRoot) {
    $sdkRoot = $env:ANDROID_SDK_ROOT
    if (-not $sdkRoot) { $sdkRoot = $env:ANDROID_HOME }
    if (-not $sdkRoot) { throw 'Set ANDROID_SDK_ROOT or ANDROID_HOME to locate the Android NDK.' }
    $ndkRoot = Join-Path (Join-Path $sdkRoot 'ndk') $ndkMatch.Groups[1].Value
}
$clang = Join-Path $ndkRoot 'toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe'
if (-not (Test-Path -LiteralPath $clang)) { throw "NDK clang not found: $clang" }
$wasmPath = Join-Path $stageRoot 'math_helpers.wasm'
$compileArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-Wl,--no-entry', '-Wl,--export=run_math_helper_capture_checks',
    '-Wl,--export=math_helper_capture_output_ptr', '-Wl,--export-memory',
    '-Wl,--initial-memory=1048576', '-Wl,--max-memory=1048576', '-Wl,-z,stack-size=65536',
    (Join-Path $PSScriptRoot '..\runtime-compat\math_helpers.c'), '-o', $wasmPath
)
& $clang @compileArgs
if ($LASTEXITCODE -ne 0) { throw "NDK clang math-helper harness compilation failed with exit code $LASTEXITCODE." }

Push-Location $repoRoot
try {
    & node 'tools/pascal-compat/compare-math-helpers.js' (Join-Path $stageRoot 'MATHPRB.OUT') $wasmPath
    if ($LASTEXITCODE -ne 0) { throw "Pascal/shared math-helper comparison failed with exit code $LASTEXITCODE." }
} finally { Pop-Location }

$oracleHash = (Get-FileHash -LiteralPath (Join-Path $stageRoot 'MATHPRB.OUT') -Algorithm SHA256).Hash.ToLowerInvariant()
$wasmHash = (Get-FileHash -LiteralPath $wasmPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host "Repeated direct Pascal helper capture SHA-256: $oracleHash"
Write-Host "Shared macro harness SHA-256: $wasmHash"
Write-Host 'Pinned oracle output matched both fresh direct Pascal captures.'
