param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable = 'C:\DOSBox-X\dosbox-x.exe',
    [string]$WasmPath = 'build\serializer-compatibility\world_roundtrip.wasm',
    [ValidateSet('SAV', 'ZZT')]
    [string]$Format = 'SAV',
    [switch]$EveryBodyPrefix,
    [switch]$EveryFilePrefix,
    [int]$FirstPrefix = -1,
    [int]$LastPrefix = -1
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not [IO.Path]::IsPathRooted($PascalToolchain)) { $PascalToolchain = Join-Path $repoRoot $PascalToolchain }
if (-not [IO.Path]::IsPathRooted($WasmPath)) { $WasmPath = Join-Path $repoRoot $WasmPath }
$fileExtension = '.' + $Format
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path
$WasmPath = (Resolve-Path -LiteralPath $WasmPath).Path
foreach ($requiredFile in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $requiredFile) -PathType Leaf)) {
        throw "Turbo Pascal toolchain file is missing: $(Join-Path $PascalToolchain $requiredFile)"
    }
}

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageName = 'pascal-' + $Format.ToLowerInvariant() + '-body-boundaries-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + [Guid]::NewGuid().ToString('N')
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot $stageName))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
if (-not $stageRoot.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to stage Pascal verification outside build/: $stageRoot"
}
$stageSource = Join-Path $stageRoot 'SRC'
$stageBin = Join-Path $stageRoot 'BIN'
New-Item -ItemType Directory -Path $stageRoot -ErrorAction Stop | Out-Null
New-Item -ItemType Directory -Path $stageSource, $stageBin -ErrorAction Stop | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\RES\DEMO.ZZT') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SAVHDR.PAS') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SAVBODY.PAS') -Destination $stageRoot

$sourceHashManifest = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $repoRoot 'tools\compatibility\reference_source_hashes.sha256')
$gameSourceHash = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\GAME.PAS')
$stagedGamePath = Join-Path $stageSource 'GAME.PAS'
$stagedGame = [IO.File]::ReadAllText($stagedGamePath)
$acknowledgement = 'TextWindowSelect(textWindow, false, false);'
$ackCount = [regex]::Matches($stagedGame, [regex]::Escape($acknowledgement)).Count
if ($ackCount -lt 1) { throw 'Could not locate the DisplayIOError acknowledgement in staged GAME.PAS.' }
$stagedGame = $stagedGame.Replace($acknowledgement, 'TextWindowRejected := true; InputKeyPressed := #0;')
[IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))

function New-DosboxConfig([string]$Name, [string[]]$Commands, [string]$DoneMarker, [string]$Cycles = 'max') {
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
    $lines.Add(('ECHO COMPLETED>' + $DoneMarker))
    $lines.Add('exit')
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)
    return (Resolve-Path -LiteralPath $configPath).Path
}

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [string]$DoneMarker, [string]$CaptureName = '', [int]$ExpectedRows = 0, [int]$TimeoutMs = 300000, [string]$FailureMarker = '') {
    $markerPath = Join-Path $stageRoot $DoneMarker
    Remove-Item -LiteralPath $markerPath -Force -ErrorAction SilentlyContinue
    $configPath = New-DosboxConfig $Name $Commands $DoneMarker
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) `
        -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $stageRoot ($Name + '.stdout.log')) `
        -RedirectStandardError (Join-Path $stageRoot ($Name + '.stderr.log'))
    $deadline = [DateTime]::UtcNow.AddMilliseconds($TimeoutMs)
    $markerObserved = $false
    $captureComplete = $false
    $probeFailed = $false
    $capturePath = if ($CaptureName) { Join-Path $stageRoot $CaptureName } else { $null }
    $failurePath = if ($FailureMarker) { Join-Path $stageRoot $FailureMarker } else { $null }
    while ([DateTime]::UtcNow -lt $deadline) {
        if (Test-Path -LiteralPath $markerPath -PathType Leaf) { $markerObserved = $true; break }
        if ($failurePath -and (Test-Path -LiteralPath $failurePath -PathType Leaf)) { $probeFailed = $true; break }
        if ($capturePath -and (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            try {
                if ([IO.File]::ReadAllLines($capturePath).Length -ge $ExpectedRows) { $captureComplete = $true; break }
            } catch [IO.IOException] {
                # The Pascal probe may briefly hold its append-only capture file open.
            }
        }
        if ($process.HasExited) { break }
        Start-Sleep -Milliseconds 100
    }
    if (-not $markerObserved -and -not $captureComplete -and -not $probeFailed) {
        if (-not $process.HasExited) {
            try {
                Stop-Process -Id $process.Id -Force -ErrorAction Stop
            } catch {
                $process.Refresh()
                if (-not $process.HasExited) { throw }
            }
        }
        throw "DOSBox-X did not complete $Name (marker $DoneMarker; capture rows $ExpectedRows). Staged inputs and logs are in $stageRoot."
    }
    $stoppedAfterCompletion = $false
    if (-not $process.HasExited) {
        Start-Sleep -Milliseconds 250
        if (-not $process.HasExited) {
            try {
                Stop-Process -Id $process.Id -Force -ErrorAction Stop
                $stoppedAfterCompletion = $true
            } catch {
                $process.Refresh()
                if (-not $process.HasExited) { throw }
            }
        }
    }
    $exitCode = $null
    if ($process.HasExited) { try { $exitCode = $process.ExitCode } catch { $exitCode = $null } }
    return [pscustomobject]@{ name = $Name; marker = $DoneMarker; markerObserved = $markerObserved; captureComplete = $captureComplete; captureRows = $ExpectedRows; failed = $probeFailed; failureMarker = $FailureMarker; stoppedAfterCaptureOrMarker = $stoppedAfterCompletion; processExitCode = $exitCode }
}

$cuts = @(512, 513, 514, 515, 1648, 1649, 1650, 26464)
$compileCommands = @(
    'TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'TPC.EXE /B /EBIN /ISRC /USRC SAVHDR.PAS > SAVHDRC.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'TPC.EXE /B /EBIN /ISRC /USRC SAVBODY.PAS > SAVBODYC.LOG',
    'IF ERRORLEVEL 1 EXIT',
    'BIN\SAVHDR.EXE G',
    'IF ERRORLEVEL 1 EXIT'
)
$sessionResults = [Collections.Generic.List[object]]::new()
$sessionResults.Add((Invoke-DosboxSession 'COMPILE-GENERATE' $compileCommands 'CGEN.DON'))

foreach ($logName in @('ENGINE.LOG', 'SAVHDRC.LOG', 'SAVBODYC.LOG')) {
    $logPath = Join-Path $stageRoot $logName
    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) { throw "Turbo Pascal did not create $logName. Stage: $stageRoot" }
    $log = [IO.File]::ReadAllText($logPath)
    if ($log -match 'Error [0-9]+|Fatal:') { throw "Turbo Pascal compile error in $logName`:`n$log`nStage: $stageRoot" }
}
$turboPascalBanner = (([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -split "`r?`n")[0]).Trim()
if ($Format -eq 'ZZT') {
    $sessionResults.Add((Invoke-DosboxSession 'GENERATE-ZZT' @('BIN\SAVBODY.EXE G .ZZT', 'IF ERRORLEVEL 1 EXIT') 'ZGEN.DON'))
}
$fullFileName = if ($Format -eq 'SAV') { 'HDSAVE.SAV' } else { 'HDWORLD.ZZT' }
$fullSavePath = Join-Path $stageRoot $fullFileName
if (-not (Test-Path -LiteralPath $fullSavePath -PathType Leaf)) { throw "Turbo Pascal did not generate $fullFileName." }
$fullSave = [IO.File]::ReadAllBytes($fullSavePath)
$minimumFixtureBytes = if ($Format -eq 'SAV') { 26465 } else { 25928 }
if ($fullSave.Length -lt $minimumFixtureBytes) { throw "Source-produced $fileExtension fixture has only $($fullSave.Length) bytes." }

$cutsSet = [Collections.Generic.SortedSet[int]]::new()
$recordOffset = 512
$recordCount = 0
while ($recordOffset + 2 -le $fullSave.Length) {
    $recordLength = [int][BitConverter]::ToUInt16($fullSave, $recordOffset)
    $payloadStart = $recordOffset + 2
    $recordEnd = $payloadStart + $recordLength
    if ($recordEnd -gt $fullSave.Length) { throw "Source-produced board record $recordCount extends past the $fileExtension fixture." }

    if (-not $EveryBodyPrefix -and -not $EveryFilePrefix) {
        foreach ($cut in @($recordOffset, ($recordOffset + 1), $payloadStart)) {
            if ($cut -lt $fullSave.Length) { $null = $cutsSet.Add([int]$cut) }
        }
        if ($recordLength -gt 1) {
            $null = $cutsSet.Add([int]($payloadStart + 1))
            $middle = $payloadStart + [Math]::Floor($recordLength / 2)
            if ($middle -gt $payloadStart -and $middle -lt $recordEnd) { $null = $cutsSet.Add([int]$middle) }
            $null = $cutsSet.Add([int]($recordEnd - 1))
        }
        if ($recordEnd -lt $fullSave.Length) { $null = $cutsSet.Add([int]$recordEnd) }
    }
    $recordOffset = $recordEnd
    $recordCount++
}
if ($recordOffset -ne $fullSave.Length) { throw "Source-produced .SAV has an incomplete trailing board record at byte $recordOffset." }
if ($recordCount -ne ([int][BitConverter]::ToInt16($fullSave, 2) + 1)) {
    throw "Parsed $recordCount board records, but the source $fileExtension header declares $([int][BitConverter]::ToInt16($fullSave, 2) + 1)."
}
$matrixScope = 'all_board_record_boundaries_and_selected_payload_interiors'
if ($EveryBodyPrefix -and $EveryFilePrefix) { throw 'Choose only one of EveryBodyPrefix and EveryFilePrefix.' }
if (($FirstPrefix -lt 0) -xor ($LastPrefix -lt 0)) { throw 'Specify both FirstPrefix and LastPrefix for a prefix shard, or omit both for the complete selected prefix matrix.' }
$hasExplicitRange = $FirstPrefix -ge 0 -and $LastPrefix -ge 0
if ($EveryBodyPrefix -or $EveryFilePrefix) {
    if ($hasExplicitRange) { $firstCut = $FirstPrefix; $lastCut = $LastPrefix }
    elseif ($EveryFilePrefix) { $firstCut = 0; $lastCut = $fullSave.Length - 1 }
    else { $firstCut = 512; $lastCut = $fullSave.Length - 1 }
    $minimumCut = if ($EveryFilePrefix) { 0 } else { 512 }
    if ($firstCut -lt $minimumCut -or $lastCut -ge $fullSave.Length -or $lastCut -lt $firstCut) {
        throw "Invalid $fileExtension prefix range $firstCut..$lastCut for a $($fullSave.Length)-byte source file."
    }
    $cutsSet.Clear()
    for ($cut = $firstCut; $cut -le $lastCut; $cut++) { $null = $cutsSet.Add([int]$cut) }
    if ($EveryFilePrefix -and $firstCut -eq 0 -and $lastCut -eq ($fullSave.Length - 1)) {
        $matrixScope = 'every_file_prefix_0_through_last_strict_prefix'
    } elseif ($EveryBodyPrefix -and $firstCut -eq 512 -and $lastCut -eq ($fullSave.Length - 1)) {
        $matrixScope = 'every_body_prefix_512_through_last_strict_prefix'
    } else {
        $matrixScope = 'consecutive_file_prefix_shard'
    }
} else {
    if ($hasExplicitRange) { throw 'FirstPrefix and LastPrefix require EveryBodyPrefix or EveryFilePrefix.' }
    $sampleCuts = if ($Format -eq 'SAV') { @(512, 513, 514, 515, 1648, 1649, 1650, ($fullSave.Length - 1)) } else { @(0, 1, 511, 512, 513, 514, 515, 1648, 1649, 1650, ($fullSave.Length - 1)) }
    foreach ($cut in $sampleCuts) {
        if ($cut -lt $fullSave.Length) { $null = $cutsSet.Add([int]$cut) }
    }
}
$cuts = @($cutsSet)
$cutsPath = Join-Path $stageRoot 'SAVCUTS.JSON'
[IO.File]::WriteAllText($cutsPath, (ConvertTo-Json -InputObject $cuts -Compress), [Text.Encoding]::ASCII)

for ($id = 0; $id -lt $cuts.Count; $id++) {
    $prefix = [byte[]]::new($cuts[$id])
    [Array]::Copy($fullSave, 0, $prefix, 0, $prefix.Length)
    [IO.File]::WriteAllBytes((Join-Path $stageRoot ('P' + $id.ToString('D5') + $fileExtension)), $prefix)
}
[IO.File]::WriteAllText((Join-Path $stageRoot 'CAPA.OUT'), '', [Text.Encoding]::ASCII)
[IO.File]::WriteAllText((Join-Path $stageRoot 'CAPB.OUT'), '', [Text.Encoding]::ASCII)

function New-ProbeBatch([string]$Channel, [int]$ChunkIndex, [int]$FirstId, [int]$LastId) {
    $suffix = $ChunkIndex.ToString('D2')
    $batchName = 'RUN' + $Channel + $suffix + '.BAT'
    $failureName = 'FAIL' + $Channel + $suffix + '.OUT'
    $batchPath = Join-Path $stageRoot $batchName
    $commands = [Collections.Generic.List[string]]::new()
    $commands.Add('@ECHO OFF')
    for ($id = $FirstId; $id -le $LastId; $id++) {
        $base = 'P' + $id.ToString('D5')
        $commands.Add("BIN\SAVBODY.EXE $base $Channel $fileExtension")
        $commands.Add('IF ERRORLEVEL 1 GOTO FAILED')
    }
    $commands.Add('GOTO DONE')
    $commands.Add(':FAILED')
    $commands.Add("ECHO probe failed>>$failureName")
    $commands.Add(':DONE')
    [IO.File]::WriteAllLines($batchPath, $commands, [Text.Encoding]::ASCII)
    return [pscustomobject]@{ name = $batchName; failureMarker = $failureName }
}

function Get-AppendedLineStats([string]$Path, [long]$StartOffset) {
    $stream = [IO.File]::Open($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
    try {
        if ($StartOffset -gt $stream.Length) { throw "Capture file shrank before line scan: $Path" }
        $stream.Position = $StartOffset
        $buffer = [byte[]]::new(16384)
        $lineCount = 0
        while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            for ($i = 0; $i -lt $read; $i++) {
                if ($buffer[$i] -eq 10) { $lineCount++ }
            }
        }
        return [pscustomobject]@{ lineCount = $lineCount; endOffset = $stream.Position }
    } finally {
        $stream.Dispose()
    }
}

$captureChunkSize = 16
$chunkCount = [int][Math]::Ceiling($cuts.Count / $captureChunkSize)
$captureOffsets = @{ A = [long]0; B = [long]0 }
$captureRows = @{ A = 0; B = 0 }
for ($chunkIndex = 0; $chunkIndex -lt $chunkCount; $chunkIndex++) {
    $firstId = $chunkIndex * $captureChunkSize
    $lastId = [Math]::Min($cuts.Count - 1, $firstId + $captureChunkSize - 1)
    $cumulativeRows = $lastId + 1
    $suffix = $chunkIndex.ToString('D2')
    foreach ($channel in @('A', 'B')) {
        $batch = New-ProbeBatch $channel $chunkIndex $firstId $lastId
        $doneMarker = 'DONE' + $channel + $suffix + '.DON'
        $captureName = 'CAP' + $channel + '.OUT'
        $sessionName = 'PROBES-' + $channel + '-' + $suffix
        $result = Invoke-DosboxSession $sessionName @("CALL $($batch.name)") $doneMarker '' 0 60000 $batch.failureMarker
        $sessionResults.Add($result)
        if ($result.failed) { throw "Pascal probe batch $sessionName returned an error before completing rows $($firstId + 1)-$cumulativeRows. Stage: $stageRoot" }
        $capturePath = Join-Path $stageRoot $captureName
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) { throw "Pascal probe batch $sessionName did not create $captureName. Stage: $stageRoot" }
        $scan = Get-AppendedLineStats $capturePath $captureOffsets[$channel]
        $expectedAddedRows = $cumulativeRows - $captureRows[$channel]
        if ($scan.lineCount -ne $expectedAddedRows) {
            throw "Pascal probe batch $sessionName added $($scan.lineCount) complete rows; expected $expectedAddedRows. Stage: $stageRoot"
        }
        $captureOffsets[$channel] = $scan.endOffset
        $captureRows[$channel] = $cumulativeRows
    }
}
foreach ($channel in @('A', 'B')) {
    $capturePath = Join-Path $stageRoot ("CAP$channel.OUT")
    if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) { throw "Pascal capture $channel is missing. Stage: $stageRoot" }
    $capturedRows = $captureRows[$channel]
    if ($capturedRows -ne $cuts.Count) { throw "Pascal capture $channel has $capturedRows rows; expected $($cuts.Count). Stage: $stageRoot" }
    if ((Get-Item -LiteralPath $capturePath).Length -ne $captureOffsets[$channel]) {
        throw "Pascal capture $channel contains an unterminated trailing row. Stage: $stageRoot"
    }
}

$node = Get-Command node -ErrorAction Stop
$summaryPath = Join-Path $stageRoot ($Format.ToLowerInvariant() + '-body-boundaries-summary.json')
& $node.Source (Join-Path $PSScriptRoot 'compare-sav-body-boundaries.js') `
    (Join-Path $stageRoot 'CAPA.OUT') (Join-Path $stageRoot 'CAPB.OUT') $WasmPath $stageRoot $fullSavePath $summaryPath $cutsPath $matrixScope $fileExtension
if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/production $fileExtension boundary comparison failed with exit code $LASTEXITCODE. Stage: $stageRoot" }

$git = Get-Command git -ErrorAction SilentlyContinue
$revision = if ($git) { (& $git.Source -C $repoRoot rev-parse HEAD).Trim() } else { 'unknown' }
$summary = Get-Content -LiteralPath $summaryPath -Raw | ConvertFrom-Json
$summary | Add-Member -NotePropertyName sourceRevision -NotePropertyValue $revision -Force
$summary | Add-Member -NotePropertyName sourceHashManifestSha256 -NotePropertyValue $sourceHashManifest.Hash -Force
$summary | Add-Member -NotePropertyName gamePasSha256 -NotePropertyValue $gameSourceHash.Hash -Force
$summary | Add-Member -NotePropertyName verificationScriptSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath $PSCommandPath).Hash -Force
$summary | Add-Member -NotePropertyName comparatorScriptSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PSScriptRoot 'compare-sav-body-boundaries.js')).Hash -Force
$summary | Add-Member -NotePropertyName pascalProbeSourceSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PSScriptRoot 'SAVBODY.PAS')).Hash -Force
$summary | Add-Member -NotePropertyName turboPascal -NotePropertyValue $turboPascalBanner -Force
$summary | Add-Member -NotePropertyName turboPascalCompilerSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE')).Hash -Force
$summary | Add-Member -NotePropertyName turboPascalRuntimeSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL')).Hash -Force
$summary | Add-Member -NotePropertyName dosboxExecutable -NotePropertyValue $DosboxExecutable -Force
$summary | Add-Member -NotePropertyName dosboxSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath $DosboxExecutable).Hash -Force
$summary | Add-Member -NotePropertyName wasmHarnessSha256 -NotePropertyValue (Get-FileHash -Algorithm SHA256 -LiteralPath $WasmPath).Hash -Force
$summary | Add-Member -NotePropertyName stagingDirectory -NotePropertyValue $stageRoot -Force
$summary | Add-Member -NotePropertyName dosboxSessions -NotePropertyValue @($sessionResults) -Force
$summary | Add-Member -NotePropertyName oracleIntervention -NotePropertyValue 'The staged GAME.PAS changes only the DisplayIOError modal acknowledgement. SAVBODY.PAS seeds the eight Board.Stats[0] fields left uninitialized by BoardCreate to zero, matching production allocation. WorldLoad, WorldUnload, BlockRead and BoardOpen semantics are compiled from the untouched source.' -Force
$summary | Add-Member -NotePropertyName acceptanceInventoryChanges -NotePropertyValue 0 -Force
$summary | Add-Member -NotePropertyName blockerClosure -NotePropertyValue $false -Force
[IO.File]::WriteAllText($summaryPath, ($summary | ConvertTo-Json -Depth 8), [Text.UTF8Encoding]::new($false))
Write-Output "Evidence summary: $summaryPath"
