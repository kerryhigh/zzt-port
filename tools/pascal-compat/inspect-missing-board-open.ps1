param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$FixturePath = 'build\pascal-compat-verification\FULLFILE.ZZT',
    [Parameter(Mandatory = $true)]
    [string]$DosboxExecutable
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not [IO.Path]::IsPathRooted($PascalToolchain)) {
    $PascalToolchain = Join-Path $repoRoot $PascalToolchain
}
$toolchainDir = (Resolve-Path -LiteralPath $PascalToolchain).Path
$dosRoot = Split-Path -Parent $toolchainDir
$dosDir = Split-Path -Leaf $toolchainDir
if ($dosDir -ne 'Z') {
    throw 'PascalToolchain must name the DOS Z directory, such as build\pascal-compat-run\Z.'
}
if (-not [IO.Path]::IsPathRooted($FixturePath)) {
    $FixturePath = Join-Path $repoRoot $FixturePath
}
$FixturePath = (Resolve-Path -LiteralPath $FixturePath).Path
if (-not (Test-Path -LiteralPath (Join-Path $toolchainDir 'TPC.EXE') -PathType Leaf) -or
    -not (Test-Path -LiteralPath (Join-Path $toolchainDir 'TURBO.TPL') -PathType Leaf)) {
    throw 'Turbo Pascal 5.5 TPC.EXE and TURBO.TPL are required in PascalToolchain.'
}
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path
$probeSource = Join-Path $PSScriptRoot 'MISSOPEN.PAS'
$fixtureTarget = Join-Path $toolchainDir 'FULLFILE.ZZT'
Copy-Item -LiteralPath $probeSource -Destination (Join-Path $toolchainDir 'MISSOPEN.PAS') -Force
Copy-Item -LiteralPath $FixturePath -Destination $fixtureTarget -Force

$diagnosticRoot = Join-Path $repoRoot 'build\missing-board-open-diagnostic'
[IO.Directory]::CreateDirectory($diagnosticRoot) | Out-Null
$runStamp = [DateTime]::UtcNow.ToString('HHmm')

function Invoke-DosboxProbeSession([string]$Name, [string[]]$Commands) {
    $configPath = Join-Path $diagnosticRoot ($Name + '.conf')
    $commandText = [string]::Join("`r`n", $Commands)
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
mount c `"$dosRoot`"
C:
cd \$dosDir
$commandText
exit
"@
    Set-Content -LiteralPath $configPath -Value $config -Encoding ASCII
    $process = Start-Process -FilePath $DosboxExecutable `
        -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit(30000)) {
        $process.Kill()
        throw "DOSBox-X timed out in the $Name diagnostic session."
    }
    return $process.ExitCode
}

$compileExit = Invoke-DosboxProbeSession 'compile' @(
    'TPC.EXE /B /EBIN /UBIN MISSOPEN.PAS > MISSOPEN.LOG'
)
if ($compileExit -ne 0) { throw "Turbo Pascal compile session exited $compileExit." }

$cases = @(
    [pscustomobject]@{ mode = 'run-only'; bytes = 0; pattern = 'Z' },
    [pscustomobject]@{ mode = 'run-only'; bytes = 64; pattern = 'A' },
    [pscustomobject]@{ mode = 'run-only'; bytes = 256; pattern = 'B' },
    [pscustomobject]@{ mode = 'run-only'; bytes = 1024; pattern = 'Z' },
    [pscustomobject]@{ mode = 'run-only'; bytes = 4096; pattern = 'Q' }
)
$results = @()
for ($index = 0; $index -lt $cases.Count; $index++) {
    $case = $cases[$index]
    $tag = 'D' + $runStamp + ('{0:D2}' -f ($index + 1))
    $program = "BIN\MISSOPEN.EXE $tag $($case.bytes) $($case.pattern) > $tag.SCR"
    $exitCode = Invoke-DosboxProbeSession ($tag + 'run') @($program)
    $outPath = Join-Path $toolchainDir ($tag + '.OUT')
    $donePath = Join-Path $toolchainDir ($tag + '.DON')
    $preLoad = if (Test-Path -LiteralPath $outPath) { ([IO.File]::ReadAllText($outPath)).Trim() } else { $null }
    $postOpen = if (Test-Path -LiteralPath $donePath) { ([IO.File]::ReadAllText($donePath)).Trim() } else { $null }
    $results += [pscustomobject]@{
        tag = $tag
        mode = $case.mode
        retained_heap_fill_bytes = $case.bytes
        fill_pattern = $case.pattern
        dosbox_exit_code = $exitCode
        load_snapshot = $preLoad
        board_open_snapshot = $postOpen
        board_open_returned = ($null -ne $postOpen)
    }
}

$report = [pscustomobject]@{
    date_utc = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
    probe = 'tools/pascal-compat/MISSOPEN.PAS'
    probe_source_sha256 = (Get-FileHash -LiteralPath $probeSource -Algorithm SHA256).Hash.ToLowerInvariant()
    fixture_sha256 = (Get-FileHash -LiteralPath $FixturePath -Algorithm SHA256).Hash.ToLowerInvariant()
    tpc_version = 'Borland Turbo Pascal 5.5 (TPC.EXE/TURBO.TPL; external, not redistributed)'
    dosbox_version = (Get-Item -LiteralPath $DosboxExecutable).VersionInfo.FileVersion
    dosbox_sha256 = (Get-FileHash -LiteralPath $DosboxExecutable -Algorithm SHA256).Hash.ToLowerInvariant()
    results = $results
}
$reportPath = Join-Path $diagnosticRoot 'results.json'
$report | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $reportPath -Encoding UTF8
Write-Output (ConvertTo-Json $report -Depth 5)
Write-Output "Diagnostic result saved to $reportPath"
