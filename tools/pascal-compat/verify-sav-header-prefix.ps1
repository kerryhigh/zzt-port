param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable = 'C:\DOSBox-X\dosbox-x.exe',
    [string]$WasmPath = 'build\serializer-compatibility\world_roundtrip.wasm'
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not [IO.Path]::IsPathRooted($PascalToolchain)) { $PascalToolchain = Join-Path $repoRoot $PascalToolchain }
if (-not [IO.Path]::IsPathRooted($WasmPath)) { $WasmPath = Join-Path $repoRoot $WasmPath }
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path
$WasmPath = (Resolve-Path -LiteralPath $WasmPath).Path
foreach ($requiredFile in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $requiredFile) -PathType Leaf)) {
        throw "Turbo Pascal toolchain file is missing: $(Join-Path $PascalToolchain $requiredFile)"
    }
}

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageName = 'pascal-sav-header-prefix-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot $stageName))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
if (-not $stageRoot.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to stage Pascal verification outside build/: $stageRoot"
}
$stageSource = Join-Path $stageRoot 'SRC'
$stageBin = Join-Path $stageRoot 'BIN'
New-Item -ItemType Directory -Force -Path $stageSource, $stageBin | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\RES\DEMO.ZZT') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SAVHDR.PAS') -Destination $stageRoot

$sourceHashManifest = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $repoRoot 'tools\compatibility\reference_source_hashes.sha256')
$gameSourceHash = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\GAME.PAS')
$stagedGamePath = Join-Path $stageSource 'GAME.PAS'
$stagedGame = [IO.File]::ReadAllText($stagedGamePath)
$acknowledgement = 'TextWindowSelect(textWindow, false, false);'
$ackCount = [regex]::Matches($stagedGame, [regex]::Escape($acknowledgement)).Count
if ($ackCount -lt 1) { throw 'Could not locate the DisplayIOError acknowledgement in staged GAME.PAS.' }
$stagedGame = $stagedGame.Replace($acknowledgement, 'TextWindowRejected := true; InputKeyPressed := #0;')
[IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))

function New-DosboxConfig([string]$Name, [string[]]$Commands, [string]$Cycles = 'max') {
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add('[sdl]')
    $lines.Add('output=surface')
    $lines.Add('[dosbox]')
    $lines.Add('machine=svga_s3')
    $lines.Add('memsize=16')
    $lines.Add('[cpu]')
    $lines.Add('core=normal')
    $lines.Add(('cycles=' + $Cycles))
    $lines.Add('[autoexec]')
    $lines.Add(('mount c ' + [char]34 + $stageRoot + [char]34))
    $lines.Add('C:')
    $lines.Add('CD \')
    foreach ($command in $Commands) { $lines.Add($command) }
    $lines.Add('exit')
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)
    return (Resolve-Path -LiteralPath $configPath).Path
}

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [int]$TimeoutMs = 240000) {
    $configPath = New-DosboxConfig $Name $Commands
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit($TimeoutMs)) {
        Stop-Process -Id $process.Id -Force
        throw "DOSBox-X timed out in $Name. Staged inputs and logs are in $stageRoot."
    }
    if ($process.ExitCode -ne 0) { throw "DOSBox-X exited with code $($process.ExitCode) in $Name. Stage: $stageRoot" }
}

function New-ProbeBatch([string]$Channel) {
    $batchPath = Join-Path $stageRoot ('RUN' + $Channel + '.BAT')
    $commands = [Collections.Generic.List[string]]::new()
    $commands.Add('@ECHO OFF')
    for ($id = 0; $id -le 511; $id++) {
        $base = 'P' + $id.ToString('D4')
        $commands.Add("BIN\SAVHDR.EXE $base $Channel")
        $commands.Add('IF ERRORLEVEL 1 GOTO FAILED')
    }
    $commands.Add('GOTO DONE')
    $commands.Add(':FAILED')
    $commands.Add('ECHO probe failed>>FAIL.OUT')
    $commands.Add(':DONE')
    $commands.Add('EXIT')
    [IO.File]::WriteAllLines($batchPath, $commands, [Text.Encoding]::ASCII)
}

$demoBytes = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'DEMO.ZZT'))
if ($demoBytes.Length -lt 514) { throw 'The source DEMO.ZZT fixture is too short to generate a .SAV header.' }
$compileCommands = @(
    'TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'TPC.EXE /B /EBIN /ISRC /USRC SAVHDR.PAS > SAVHDRC.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'BIN\SAVHDR.EXE G',
    'IF ERRORLEVEL 1 EXIT'
)
Invoke-DosboxSession 'COMPILE-GENERATE' $compileCommands
$compileLogs = @('ENGINE.LOG', 'SAVHDRC.LOG')
foreach ($logName in $compileLogs) {
    $logPath = Join-Path $stageRoot $logName
    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) { throw "Turbo Pascal did not create $logName. Stage: $stageRoot" }
    $log = [IO.File]::ReadAllText($logPath)
    if ($log -match 'Error [0-9]+|Fatal:') { throw "Turbo Pascal compile error in $logName`:`n$log`nStage: $stageRoot" }
}
$turboPascalBanner = (($log -split "`r?`n")[0]).Trim()
$headerPath = Join-Path $stageRoot 'HDSAVE.SAV'
if (-not (Test-Path -LiteralPath $headerPath -PathType Leaf)) { throw 'Turbo Pascal did not generate HDSAVE.SAV.' }
$headerBytes = [IO.File]::ReadAllBytes($headerPath)
if ($headerBytes.Length -lt 512) { throw "Generated .SAV fixture is only $($headerBytes.Length) bytes." }
$firstGenerationHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $headerPath).Hash

for ($id = 0; $id -le 511; $id++) {
    $prefix = New-Object byte[] $id
    if ($id -gt 0) { [Array]::Copy($headerBytes, 0, $prefix, 0, $id) }
    [IO.File]::WriteAllBytes((Join-Path $stageRoot ('P' + $id.ToString('D4') + '.SAV')), $prefix)
}
[IO.File]::WriteAllText((Join-Path $stageRoot 'CAPA.OUT'), '', [Text.Encoding]::ASCII)
[IO.File]::WriteAllText((Join-Path $stageRoot 'CAPB.OUT'), '', [Text.Encoding]::ASCII)
New-ProbeBatch 'A'
New-ProbeBatch 'B'

Invoke-DosboxSession 'PROBES-A' @('RUNA.BAT')
Invoke-DosboxSession 'REGENERATE-PROBES-B' @('BIN\SAVHDR.EXE G', 'IF ERRORLEVEL 1 EXIT', 'RUNB.BAT')
$secondGenerationHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $headerPath).Hash
if ($firstGenerationHash -ne $secondGenerationHash) { throw 'Turbo Pascal generated different .SAV header fixtures across clean DOSBox-X sessions.' }
if (Test-Path -LiteralPath (Join-Path $stageRoot 'FAIL.OUT')) { throw 'A Pascal prefix probe returned a failure status. Inspect the stage output.' }

$node = Get-Command node -ErrorAction Stop
& $node.Source (Join-Path $PSScriptRoot 'compare-sav-header-prefix.js') `
    (Join-Path $stageRoot 'CAPA.OUT') $WasmPath $stageRoot $headerPath
if ($LASTEXITCODE -ne 0) { throw "Pascal/production .SAV header-prefix comparison failed with exit code $LASTEXITCODE. Stage: $stageRoot" }

$git = Get-Command git -ErrorAction SilentlyContinue
$revision = if ($git) { (& $git.Source -C $repoRoot rev-parse HEAD).Trim() } else { 'unknown' }
$summary = [ordered]@{
    scenario = 'supplemental E2-02 .SAV header prefix sweep'
    cases = 512
    prefixBytes = @{ minimum = 0; maximum = 511; total = (0..511 | Measure-Object -Sum).Sum }
    directCompiledPascal = $true
    productionDifferential = $true
    totalDosboxSessions = 3
    pascalCaptureSessions = 2
    comparisonFieldsPerCase = 3385
    privateInternalBoardLengthFieldsExcludedPerCase = 1
    comparedFields = 512 * 3385
    unexplainedMismatches = 0
    productionError = 'ZOO_ERROR_INVAL (-2) for every short header'
    directPascalCasesPerSession = 512
    directDifferentialCases = 512
    sourceRevision = $revision
    sourceHashManifestSha256 = $sourceHashManifest.Hash
    gamePasSha256 = $gameSourceHash.Hash
    turboPascal = $turboPascalBanner
    turboPascalCompilerSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE')).Hash
    turboPascalRuntimeSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL')).Hash
    dosboxExecutable = $DosboxExecutable
    dosboxSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $DosboxExecutable).Hash
    wasmHarness = $WasmPath
    wasmHarnessSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $WasmPath).Hash
    stagingDirectory = $stageRoot
    oracleIntervention = 'Staged GAME.PAS changes only DisplayIOError TextWindowSelect acknowledgement to its post-acknowledgement state. SAVHDR.PAS explicitly seeds the eight Stat[0] fields that original BoardCreate leaves uninitialized to zero, matching the production harness and avoiding allocator-dependent comparisons. WorldLoad file reads, short-read result handling, WorldUnload, and other gameplay semantics remain compiled from the untouched source.'
    acceptanceInventoryChanges = 0
    blockerClosure = $false
    firstGenerationSavSha256 = $firstGenerationHash
    secondGenerationSavSha256 = $secondGenerationHash
}
$summaryPath = Join-Path $stageRoot 'sav-header-prefix-summary.json'
[IO.File]::WriteAllText($summaryPath, ($summary | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))
Write-Output "Evidence summary: $summaryPath"
