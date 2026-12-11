param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable = 'C:\DOSBox-X\dosbox-x.exe',
    [string]$WasmPath = 'build\runtime-compatibility\oop_movement.wasm'
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

if (-not [IO.Path]::IsPathRooted($PascalToolchain)) {
    $PascalToolchain = Join-Path $repoRoot $PascalToolchain
}
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
if (-not [IO.Path]::IsPathRooted($WasmPath)) {
    $WasmPath = Join-Path $repoRoot $WasmPath
}
$WasmPath = (Resolve-Path -LiteralPath $WasmPath).Path

foreach ($requiredFile in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $requiredFile) -PathType Leaf)) {
        throw "Turbo Pascal toolchain file is missing: $(Join-Path $PascalToolchain $requiredFile)"
    }
}
if (-not (Test-Path -LiteralPath $DosboxExecutable -PathType Leaf)) {
    throw "DOSBox-X executable is missing: $DosboxExecutable"
}
if (-not (Test-Path -LiteralPath $WasmPath -PathType Leaf)) {
    throw "Production runtime WASM is missing; run tools/runtime-compat/verify.ps1 first: $WasmPath"
}

$stageRoot = Join-Path $repoRoot 'build\pascal-compat-message-timer'
$buildRoot = (Join-Path $repoRoot 'build').TrimEnd('\') + '\'
$resolvedStage = [IO.Path]::GetFullPath($stageRoot)
if (-not $resolvedStage.StartsWith($buildRoot, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to replace a message-timer staging path outside build: $resolvedStage"
}
if (Test-Path -LiteralPath $resolvedStage) {
    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
}
$stageBin = Join-Path $stageRoot 'BIN'
$stageSource = Join-Path $stageRoot 'SRC'
New-Item -ItemType Directory -Force -Path $stageBin, $stageSource | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'MSGTIK.PAS') -Destination $stageRoot

function Invoke-MessageTimerDosboxSession([string]$Name, [string[]]$Commands) {
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add('[sdl]')
    $lines.Add('output=surface')
    $lines.Add('[dosbox]')
    $lines.Add('machine=svga_s3')
    $lines.Add('memsize=16')
    $lines.Add('[cpu]')
    $lines.Add('core=normal')
    $lines.Add('cycles=3000')
    $lines.Add('[autoexec]')
    $lines.Add(('mount c ' + [char]34 + $stageRoot + [char]34))
    $lines.Add('C:')
    $lines.Add('CD \')
    foreach ($command in $Commands) { $lines.Add($command) }
    $lines.Add('exit')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)

    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(60000)) {
        Stop-Process -Id $process.Id -Force
        throw "DOSBox-X timed out in the $Name message-timer session."
    }
    if ($process.ExitCode -ne 0) {
        throw "DOSBox-X exited with code $($process.ExitCode) in the $Name message-timer session."
    }
}

Invoke-MessageTimerDosboxSession 'MSGTIK-COMPILE-A' @(
    'TPC.EXE /B /EBIN /ISRC /USRC MSGTIK.PAS > MSGTIK.LOG',
    'BIN\MSGTIK.EXE'
)
$compileLog = Get-Content (Join-Path $stageRoot 'MSGTIK.LOG') -Raw
if ($compileLog -match 'Error\s+\d+:') {
    throw "Turbo Pascal message-timer probe compilation failed: $compileLog"
}
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'MSGTIK.EXE') -PathType Leaf)) {
    throw 'Turbo Pascal did not produce BIN\MSGTIK.EXE.'
}

foreach ($outputName in @('MSGTIK.OUT', 'MSGCEL.OUT')) {
    $outputPath = Join-Path $stageRoot $outputName
    if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
        throw "The first direct-Pascal run did not create $outputName."
    }
    Copy-Item -LiteralPath $outputPath -Destination (Join-Path $stageRoot ($outputName + '.A')) -Force
}

Invoke-MessageTimerDosboxSession 'MSGTIK-RUN-B' @('BIN\MSGTIK.EXE')
foreach ($outputName in @('MSGTIK.OUT', 'MSGCEL.OUT')) {
    $actual = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $stageRoot $outputName)))
    $repeat = [Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $stageRoot ($outputName + '.A'))))
    if ($actual -cne $repeat) {
        throw "Fresh direct-Pascal sessions produced different $outputName bytes."
    }
}

$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) { throw 'Node.js is required to compare the direct-Pascal capture with production.' }
& $node.Source (Join-Path $PSScriptRoot 'compare-message-timer.js') `
    (Join-Path $stageRoot 'MSGTIK.OUT') `
    (Join-Path $stageRoot 'MSGCEL.OUT') `
    $WasmPath
if ($LASTEXITCODE -ne 0) {
    throw "Turbo Pascal/production message-timer comparison failed with exit code $LASTEXITCODE."
}

foreach ($outputName in @('MSGTIK.OUT', 'MSGCEL.OUT')) {
    $hash = Get-FileHash -LiteralPath (Join-Path $stageRoot $outputName) -Algorithm SHA256
    Write-Host "$outputName $($hash.Hash)"
}
Write-Host 'Direct Pascal outputs repeated byte-identically in two fresh DOSBox-X sessions.'
