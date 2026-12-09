param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable = 'C:\DOSBox-X\dosbox-x.exe',
    [string]$WasmPath = 'build\serializer-compatibility\world_roundtrip.wasm',
    [switch]$UpdateFixtures
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
foreach ($pathName in @('PascalToolchain', 'DosboxExecutable', 'WasmPath')) {
    $value = Get-Variable -Name $pathName -ValueOnly
    if (-not [IO.Path]::IsPathRooted($value)) {
        Set-Variable -Name $pathName -Value (Join-Path $repoRoot $value)
    }
}
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path
$WasmPath = (Resolve-Path -LiteralPath $WasmPath).Path

foreach ($name in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $name) -PathType Leaf)) {
        throw "Turbo Pascal dependency is missing: $(Join-Path $PascalToolchain $name)"
    }
}

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot ('pascal-synthetic-fixtures-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + [Guid]::NewGuid().ToString('N'))))
if (-not $stageRoot.StartsWith($buildRoot.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to stage Pascal fixture verification outside build/: $stageRoot"
}
$stageSource = Join-Path $stageRoot 'SRC'
$stageBin = Join-Path $stageRoot 'BIN'
New-Item -ItemType Directory -Path $stageRoot, $stageSource, $stageBin -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SYNTHFIX.PAS') -Destination $stageRoot

function New-DosboxConfig([string]$Name, [string[]]$Commands, [string]$DoneMarker) {
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add('[sdl]')
    $lines.Add('output=surface')
    $lines.Add('[dosbox]')
    $lines.Add('machine=svga_s3')
    $lines.Add('memsize=16')
    $lines.Add('[cpu]')
    $lines.Add('core=normal')
    $lines.Add('cycles=max')
    $lines.Add('[autoexec]')
    $lines.Add(('mount c ' + [char]34 + $stageRoot + [char]34))
    $lines.Add('C:')
    $lines.Add('CD \')
    foreach ($command in $Commands) { $lines.Add($command) }
    $lines.Add(('ECHO COMPLETED>' + $DoneMarker))
    $lines.Add('exit')
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)
    return (Resolve-Path -LiteralPath $configPath).Path
}

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [string]$DoneMarker, [int]$TimeoutMs = 120000) {
    $marker = Join-Path $stageRoot $DoneMarker
    Remove-Item -LiteralPath $marker -Force -ErrorAction SilentlyContinue
    $config = New-DosboxConfig $Name $Commands $DoneMarker
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $config)) `
        -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $stageRoot ($Name + '.stdout.log')) `
        -RedirectStandardError (Join-Path $stageRoot ($Name + '.stderr.log'))
    $deadline = [DateTime]::UtcNow.AddMilliseconds($TimeoutMs)
    while ([DateTime]::UtcNow -lt $deadline) {
        if (Test-Path -LiteralPath $marker -PathType Leaf) { break }
        if ($process.HasExited) { break }
        Start-Sleep -Milliseconds 100
    }
    if (-not (Test-Path -LiteralPath $marker -PathType Leaf)) {
        if (-not $process.HasExited) { Stop-Process -Id $process.Id -Force }
        throw "DOSBox-X session '$Name' did not finish within $TimeoutMs ms. Stage: $stageRoot"
    }
    if (-not $process.HasExited) {
        try { $process.WaitForExit(5000) | Out-Null } catch { }
    }
    return [pscustomobject]@{ name = $Name; marker = $DoneMarker; processExitCode = $(if ($process.HasExited) { $process.ExitCode } else { $null }) }
}

$compile = @(
    'TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'TPC.EXE /B /EBIN /ISRC /USRC SYNTHFIX.PAS > SYNTHFIX.LOG',
    'IF ERRORLEVEL 1 EXIT'
)
$sessions = [Collections.Generic.List[object]]::new()
$sessions.Add((Invoke-DosboxSession 'COMPILE' $compile 'COMPILE.DON'))
foreach ($logName in @('ENGINE.LOG', 'SYNTHFIX.LOG')) {
    $logPath = Join-Path $stageRoot $logName
    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) { throw "Turbo Pascal did not create $logName. Stage: $stageRoot" }
    $log = [IO.File]::ReadAllText($logPath)
    if ($log -match 'Error [0-9]+|Fatal:') { throw "Turbo Pascal compile error in $logName`:`n$log`nStage: $stageRoot" }
}

$captureNames = @(
    'SYNTH.ZZT', 'SYNTH.SAV', 'SYNTH.BRD',
    'TILEBYTE.ZZT', 'TILEBYTE.SAV', 'TILEBYTE.BRD',
    'BINFO0.BRD', 'BINFO1.BRD', 'BINFO2.BRD', 'BINFO3.BRD', 'BINFO3.ZZT', 'BINFO3.SAV'
)
foreach ($tag in 0..5) {
    $captureNames += ('WHDR{0}.ZZT' -f $tag)
    $captureNames += ('WHDR{0}.SAV' -f $tag)
}
$probeExecutable = Join-Path $stageBin 'SYNTHFIX.EXE'
if (-not (Test-Path -LiteralPath $probeExecutable -PathType Leaf)) {
    throw "Turbo Pascal did not create BIN\SYNTHFIX.EXE. Stage: $stageRoot"
}
$captures = [Collections.Generic.List[string]]::new()
foreach ($index in 1..2) {
    $sessions.Add((Invoke-DosboxSession "CAPTURE-$index" @('BIN\SYNTHFIX.EXE', 'IF ERRORLEVEL 1 EXIT') "CAPTURE$index.DON"))
    $captureDir = Join-Path $stageRoot "capture$index"
    New-Item -ItemType Directory -Path $captureDir -ErrorAction Stop | Out-Null
    foreach ($name in $captureNames) {
        $source = Join-Path $stageRoot $name
        if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Pascal did not generate $name during capture $index. Stage: $stageRoot" }
        Move-Item -LiteralPath $source -Destination (Join-Path $captureDir $name)
    }
    $captures.Add($captureDir)
}

$fixtureDir = Join-Path $PSScriptRoot 'oracle-outputs'
$results = [Collections.Generic.List[object]]::new()
foreach ($name in $captureNames) {
    $first = [IO.File]::ReadAllBytes((Join-Path $captures[0] $name))
    $second = [IO.File]::ReadAllBytes((Join-Path $captures[1] $name))
    if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$first, [byte[]]$second)) {
        throw "Fresh DOSBox-X source captures disagree for $name; the output depends on uncontrolled state. Stage: $stageRoot"
    }
    $results.Add([pscustomobject]@{
        file = $name
        sizeBytes = $first.Length
        sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $captures[0] $name)).Hash.ToLowerInvariant()
    })
}

$compareArgs = @(
    $WasmPath,
    (Join-Path $captures[0] 'SYNTH.ZZT'), (Join-Path $captures[0] 'SYNTH.SAV'), (Join-Path $captures[0] 'SYNTH.BRD'),
    (Join-Path $captures[0] 'TILEBYTE.ZZT'), (Join-Path $captures[0] 'TILEBYTE.SAV'), (Join-Path $captures[0] 'TILEBYTE.BRD')
)
foreach ($tag in 0..3) { $compareArgs += (Join-Path $captures[0] ('BINFO' + $tag + '.BRD')) }
$compareArgs += (Join-Path $captures[0] 'BINFO3.ZZT')
$compareArgs += (Join-Path $captures[0] 'BINFO3.SAV')
foreach ($tag in 0..5) {
    $compareArgs += (Join-Path $captures[0] ('WHDR' + $tag + '.ZZT'))
    $compareArgs += (Join-Path $captures[0] ('WHDR' + $tag + '.SAV'))
}
$nodeResult = & node (Join-Path $repoRoot 'tools\serializer-compat\compare-synthetic-fixtures.js') @compareArgs 2>&1
if ($LASTEXITCODE -ne 0) { throw "Shared production serializer differential failed:`n$($nodeResult -join "`n")`nStage: $stageRoot" }

if ($UpdateFixtures) {
    foreach ($name in $captureNames) {
        Copy-Item -LiteralPath (Join-Path $captures[0] $name) -Destination (Join-Path $fixtureDir $name) -Force
    }
} else {
    foreach ($name in $captureNames) {
        $checkedIn = Join-Path $fixtureDir $name
        if (-not (Test-Path -LiteralPath $checkedIn -PathType Leaf)) {
            throw "Checked-in $name is missing. After reviewing the synthetic setup and both captures, rerun with -UpdateFixtures."
        }
        $expected = [IO.File]::ReadAllBytes($checkedIn)
        $actual = [IO.File]::ReadAllBytes((Join-Path $captures[0] $name))
        if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$expected, [byte[]]$actual)) {
            throw "Pascal $name differs from its checked-in source fixture. Stage: $stageRoot"
        }
    }
}

$report = [pscustomobject]@{
    result = 'passed'
    directPascalCaptures = 2
    repeatedCapturesIdentical = $true
    productionDifferential = ($nodeResult -join "`n").Trim()
    fixtures = @($results)
    turboPascalCompilerSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE')).Hash.ToLowerInvariant()
    gameSourceSha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\GAME.PAS')).Hash.ToLowerInvariant()
    sourceProbe = 'tools/pascal-compat/SYNTHFIX.PAS'
    stage = $stageRoot
    updatedCheckedInFixtures = [bool]$UpdateFixtures
}
$report | ConvertTo-Json -Depth 5
