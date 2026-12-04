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
if (-not $DosboxExecutable) {
	$dosboxCommand = Get-Command dosbox-x.exe -ErrorAction SilentlyContinue
	if ($dosboxCommand) { $DosboxExecutable = $dosboxCommand.Source }
}
if (-not $DosboxExecutable -or -not (Test-Path -LiteralPath $DosboxExecutable -PathType Leaf)) {
	throw 'Pass -DosboxExecutable with a DOSBox-X executable path.'
}
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path

$appendRunner = Join-Path $PSScriptRoot 'verify.ps1'
& $appendRunner -EditorAppendOnly -PascalToolchain $PascalToolchain -DosboxExecutable $DosboxExecutable
if ($LASTEXITCODE -ne 0) { throw "The baseline EditorAppendBoard verification failed with exit code $LASTEXITCODE." }

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$baseStage = [IO.Path]::GetFullPath((Join-Path $buildRoot 'pascal-compat-editor-append'))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
$repoPrefix = $repoRoot.TrimEnd('\') + '\'
if (-not $baseStage.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
	throw "Refusing to copy a Pascal staging directory outside build: $baseStage"
}
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$expectedAppendHash = '18FFB7C9FC73BC827F9249580D38F4437D07D68B0033F16E459346341AA081DB'
$sessionResults = @()

foreach ($runIndex in 1..2) {
	$stageRoot = Join-Path $buildRoot "pascal-compat-editor-append-oom-$timestamp-$runIndex"
	if (Test-Path -LiteralPath $stageRoot) { throw "Refusing to reuse existing OOM staging directory: $stageRoot" }
	New-Item -ItemType Directory -Path $stageRoot | Out-Null
	Copy-Item -Path (Join-Path $baseStage '*') -Destination $stageRoot -Recurse -Force
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDAPPOOM.PAS') -Destination (Join-Path $stageRoot 'EDAPPOOM.PAS')

	$savePath = Join-Path $stageRoot 'EDAPPSAV.ZZT'
	$seedSaveHash = (Get-FileHash -LiteralPath $savePath -Algorithm SHA256).Hash
	$configPath = Join-Path $stageRoot 'OOMRUN.conf'
	$config = @"
[sdl]
output=surface
[dosbox]
machine=svga_s3
memsize=16
[cpu]
core=normal
cycles=3000
[autoexec]
mount c "$stageRoot"
C:
CD \
TPC.EXE /B /EBIN /ISRC /USRC EDAPPOOM.PAS > OOMCMP.LOG
BIN\EDAPPOOM.EXE > OOMRUN.LOG
exit
"@
	[IO.File]::WriteAllText($configPath, $config, [Text.Encoding]::ASCII)
	$process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
	if (-not $process.WaitForExit(30000)) {
		Stop-Process -Id $process.Id -Force
		throw "DOSBox-X timed out in direct Pascal OOM run $runIndex."
	}

	$exePath = Join-Path $stageRoot 'BIN\EDAPPOOM.EXE'
	$compileLogPath = Join-Path $stageRoot 'OOMCMP.LOG'
	$runtimeLogPath = Join-Path $stageRoot 'OOMRUN.LOG'
	$preflightPath = Join-Path $stageRoot 'OOMPRE.OUT'
	$appendPath = Join-Path $stageRoot 'EDAPPEND.OUT'
foreach ($required in @($exePath, $compileLogPath, $runtimeLogPath, $preflightPath, $appendPath)) {
		if (-not (Test-Path -LiteralPath $required -PathType Leaf)) { throw "Pascal OOM run $runIndex did not produce $required" }
	}
	$runtimeLog = [IO.File]::ReadAllText($runtimeLogPath)
	if ($runtimeLog -notmatch 'Runtime error 203') { throw "Pascal OOM run $runIndex did not halt with runtime error 203: $runtimeLog" }
	$preflight = ([IO.File]::ReadAllText($preflightPath)).Trim()
	if ($preflight -notmatch 'BEFORE SAVE\s+\d+') { throw "Pascal OOM run $runIndex did not record heap availability before WorldSave: $preflight" }
	$appendHash = (Get-FileHash -LiteralPath $appendPath -Algorithm SHA256).Hash
	if ($appendHash -ne $expectedAppendHash) { throw "Pascal OOM run $runIndex did not complete the expected append path; EDAPPEND.OUT SHA-256 was $appendHash" }
	$finalSaveHash = (Get-FileHash -LiteralPath $savePath -Algorithm SHA256).Hash
	if ($finalSaveHash -ne $seedSaveHash) { throw "Pascal OOM run $runIndex changed the save file before the BoardClose allocation failure." }

	$sessionResults += [pscustomobject]@{
		Run = $runIndex
		DosboxExitCode = $process.ExitCode
		Preflight = $preflight
		RuntimeError = '203'
		AppendOutputSha256 = $appendHash
		SaveFileUnchanged = $true
		SaveFileSha256 = $finalSaveHash
		CompileLog = $compileLogPath.Substring($repoPrefix.Length).Replace('\', '/')
		RuntimeLog = $runtimeLogPath.Substring($repoPrefix.Length).Replace('\', '/')
	}
}

if (($sessionResults[0].Preflight -ne $sessionResults[1].Preflight) -or
		($sessionResults[0].AppendOutputSha256 -ne $sessionResults[1].AppendOutputSha256) -or
		($sessionResults[0].SaveFileSha256 -ne $sessionResults[1].SaveFileSha256)) {
	throw 'The two fresh direct Pascal OOM runs did not repeat the same controlled observations.'
}
$sessionResults | ConvertTo-Json -Depth 4
