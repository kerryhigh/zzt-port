param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable = 'C:\DOSBox-X\dosbox-x.exe'
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not [IO.Path]::IsPathRooted($PascalToolchain)) {
    $PascalToolchain = Join-Path $repoRoot $PascalToolchain
}
$PascalToolchain = (Resolve-Path -LiteralPath $PascalToolchain).Path
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path
foreach ($requiredFile in @('TPC.EXE', 'TURBO.TPL')) {
    if (-not (Test-Path -LiteralPath (Join-Path $PascalToolchain $requiredFile) -PathType Leaf)) {
        throw "Turbo Pascal toolchain file is missing: $(Join-Path $PascalToolchain $requiredFile)"
    }
}

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageName = 'pascal-compat-brd-truncation-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot $stageName))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
if (-not $stageRoot.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to stage outside the workspace build folder: $stageRoot"
}
New-Item -ItemType Directory -Path $stageRoot | Out-Null
$stageSource = Join-Path $stageRoot 'SRC'
$stageBin = Join-Path $stageRoot 'BIN'
New-Item -ItemType Directory -Path $stageSource, $stageBin | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $repoRoot 'third_party\reconstruction-of-zzt\SRC\*') -Destination $stageSource -Recurse -Force
Copy-Item -LiteralPath (Join-Path $repoRoot 'app\src\main\assets\DEMO.ZZT') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOARDENC.PAS') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BRDXFER.PAS') -Destination $stageRoot

$referenceHashPath = Join-Path $repoRoot 'tools\compatibility\reference_source_hashes.sha256'
$referenceHashManifestSha = (Get-FileHash -LiteralPath $referenceHashPath -Algorithm SHA256).Hash.ToLowerInvariant()
$verifiedReferenceSourceFiles = 0
foreach ($line in Get-Content -LiteralPath $referenceHashPath) {
    if ($line -notmatch '^([0-9a-fA-F]{64})\s+(.+)$') { continue }
    $expectedHash = $Matches[1].ToLowerInvariant()
    $sourcePath = Join-Path $repoRoot $Matches[2].Trim()
    if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) {
        throw "Reference source listed in the frozen hash manifest is missing: $sourcePath"
    }
    $actualHash = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $expectedHash) {
        throw "Reference source hash differs from the frozen manifest: $sourcePath"
    }
    $verifiedReferenceSourceFiles++
}
if ($verifiedReferenceSourceFiles -eq 0) { throw 'The frozen reference-source hash manifest contained no verifiable files.' }

function New-DosboxConfig([string]$Name, [string[]]$Commands, [string]$Cycles = '3000') {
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

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [string]$Cycles = '3000', [int]$TimeoutMs = 120000) {
    $configPath = New-DosboxConfig $Name $Commands $Cycles
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit($TimeoutMs)) {
        Stop-Process -Id $process.Id -Force
        throw "DOSBox-X timed out in the $Name session. Review $stageRoot\$Name.conf."
    }
    if ($process.ExitCode -ne 0) {
        throw "DOSBox-X exited with code $($process.ExitCode) in the $Name session."
    }
}

# Apply the established, reviewable input/output-only interventions used by
# the direct EditorTransferBoard probe. Reference file reads and gameplay
# routines remain untouched in the staged Pascal source.
$editorPath = Join-Path $stageSource 'EDITOR.PAS'
$editor = [IO.File]::ReadAllText($editorPath)
$choiceAnchor = "SidebarPromptChoice(true, 3, 'Transfer board:', 'Import Export', i);"
$filenameAnchor = "SidebarPromptString('Import board', '.BRD', SavedBoardFileName, PROMPT_ALPHANUM);"
if (-not $editor.Contains($choiceAnchor) -or -not $editor.Contains($filenameAnchor)) {
    throw 'Could not locate EditorTransferBoard prompt boundaries in the staged reference source.'
}
$editor = $editor.Replace($choiceAnchor, 'i := 0;')
$editor = $editor.Replace($filenameAnchor, 'SavedBoardFileName := World.Info.Name;')
$transferStart = $editor.IndexOf('procedure EditorTransferBoard;', [StringComparison]::Ordinal)
$transferEnd = $editor.IndexOf('TransferEnd:', $transferStart, [StringComparison]::Ordinal)
if ($transferStart -lt 0 -or $transferEnd -lt 0) {
    throw 'Could not isolate the staged EditorTransferBoard routine for modal-input capture.'
}
$errorAck = [regex]::new('TextWindowSelect\(textWindow, false, false\);')
$ackMatch = $errorAck.Match($editor, $transferStart, $transferEnd - $transferStart)
if (-not $ackMatch.Success) {
    # DisplayIOError lives in GAME.PAS; its user acknowledgement is replaced
    # below, leaving the original IOResult checks and error branches intact.
}
$callAnchor = 'copiedTile.Color := $0F;'
$callIndex = $editor.LastIndexOf($callAnchor, [StringComparison]::Ordinal)
if ($callIndex -lt 0) { throw 'Could not locate EditorLoop setup for the direct transfer invocation.' }
$editor = $editor.Insert($callIndex + $callAnchor.Length, "`r`n`t`tEditorTransferBoard;`r`n`t`tExit;")
[IO.File]::WriteAllText($editorPath, $editor, [Text.UTF8Encoding]::new($false))

$gamePath = Join-Path $stageSource 'GAME.PAS'
$gameOriginal = [IO.File]::ReadAllText($gamePath)
$errorAckAnchor = 'TextWindowSelect(textWindow, false, false);'
if (-not $gameOriginal.Contains($errorAckAnchor)) {
    throw 'Could not locate the DisplayIOError acknowledgement boundary in staged GAME.PAS.'
}
$gameInstrumented = $gameOriginal.Replace($errorAckAnchor, 'TextWindowRejected := true; InputKeyPressed := #0;')
[IO.File]::WriteAllText($gamePath, $gameInstrumented, [Text.UTF8Encoding]::new($false))

Write-Host "Compiling reconstructed Pascal units in fresh staging: $stageName"
Invoke-DosboxSession 'ENGINE-COMPILE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOARDENC.PAS') -Destination (Join-Path $stageRoot 'BOARDENC.PAS') -Force
Invoke-DosboxSession 'FIXTURE-COMPILE' @('TPC.EXE /B /EBIN /UBIN BOARDENC.PAS > BOARDENC-COMPILE.LOG')
Invoke-DosboxSession 'FIXTURE-RUN' @('BIN\BOARDENC.EXE') 'max'
$brdxferCompile = 'TPC.EXE /B /EBIN /ISRC /USRC BRDXFER.PAS > BRDXFER-COMPILE.LOG'
Invoke-DosboxSession 'TRANSFER-COMPILE' @($brdxferCompile)
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'BRDXFER.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\BRDXFER.EXE. See $stageRoot\BRDXFER-COMPILE.LOG."
}
$validRecordPath = Join-Path $stageRoot 'BOARDENC.BRD'
if (-not (Test-Path -LiteralPath $validRecordPath -PathType Leaf)) {
    throw 'The compiled Pascal BoardClose fixture did not write BOARDENC.BRD.'
}
$validRecord = [IO.File]::ReadAllBytes($validRecordPath)
if ($validRecord.Length -lt 3) { throw 'Pascal BoardClose fixture is too short to contain a board record.' }
$declaredLength = [BitConverter]::ToUInt16($validRecord, 0)
if ($declaredLength -ne ($validRecord.Length - 2)) {
    throw "Pascal BoardClose fixture length word $declaredLength differs from body length $($validRecord.Length - 2)."
}
$trailingBytes = [byte[]]@(0xDE, 0xAD, 0x00, 0xFF)
$trailingRecord = [byte[]]::new($validRecord.Length + $trailingBytes.Length)
[Array]::Copy($validRecord, 0, $trailingRecord, 0, $validRecord.Length)
[Array]::Copy($trailingBytes, 0, $trailingRecord, $validRecord.Length, $trailingBytes.Length)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'EXTRATRL.BRD'), $trailingRecord)

$prefixCases = [Collections.Generic.List[int]]::new()
$batchLines = [Collections.Generic.List[string]]::new()
$batchLines.Add('@ECHO OFF')
for ($cut = 2; $cut -lt $validRecord.Length; $cut++) {
    $base = 'P' + $cut.ToString('D4')
    $prefix = [byte[]]::new($cut)
    [Array]::Copy($validRecord, 0, $prefix, 0, $cut)
    [IO.File]::WriteAllBytes((Join-Path $stageRoot ($base + '.BRD')), $prefix)
    $batchLines.Add("BIN\BRDXFER.EXE $base $base.OUT")
    $prefixCases.Add($cut)
}
$batchLines.Add('BIN\BRDXFER.EXE EXTRATRL EXTRATRL.OUT')
$batchLines.Add('EXIT')
[IO.File]::WriteAllLines((Join-Path $stageRoot 'BRDTRUNC.BAT'), $batchLines, [Text.Encoding]::ASCII)
Write-Host "Running the original EditorTransferBoard route for $($prefixCases.Count) every-byte short .BRD prefix cases."
Invoke-DosboxSession 'BRDTRUNC-RUN' @('BRDTRUNC.BAT') 'max' 300000

$missing = [Collections.Generic.List[string]]::new()
foreach ($cut in $prefixCases) {
    $base = 'P' + $cut.ToString('D4')
    foreach ($extension in @('.OUT', '.DAT', '.RAW')) {
        $path = Join-Path $stageRoot ($base + $extension)
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $missing.Add($path) }
    }
}
foreach ($extension in @('.OUT', '.DAT', '.RAW')) {
    $path = Join-Path $stageRoot ('EXTRATRL' + $extension)
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $missing.Add($path) }
}
foreach ($extension in @('.OUT', '.DAT', '.RAW', '.ZZT')) {
    $path = Join-Path $stageRoot ('RNDTRP' + $extension)
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { $missing.Add($path) }
}
if ($missing.Count -ne 0) {
    throw "Pascal truncation run omitted $($missing.Count) output files; first missing: $($missing[0])"
}

$wasm = Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm'
if (-not (Test-Path -LiteralPath $wasm -PathType Leaf)) {
    throw 'The production serializer harness is missing; run tools/serializer-compat/verify.ps1 first.'
}
$node = Get-Command node -ErrorAction Stop
& $node.Source (Join-Path $PSScriptRoot 'compare-editor-brd-truncation.js') $stageRoot $wasm
if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/production .BRD prefix comparison failed with exit code $LASTEXITCODE." }
$summaryPath = Join-Path $stageRoot 'brd-truncation-summary.json'
$firstSummary = Get-Content -LiteralPath $summaryPath -Raw | ConvertFrom-Json
$firstPascalHash = $firstSummary.direct_pascal_capture_sha256
$firstProductionHash = $firstSummary.production_capture_sha256
$firstPascalRawHash = $firstSummary.direct_pascal_raw_board_data_sha256
$firstProductionRawHash = $firstSummary.production_raw_board_data_sha256
$firstRoundtripPascalHash = $firstSummary.save_reopen.direct_pascal_capture_sha256
$firstRoundtripProductionHash = $firstSummary.save_reopen.production_capture_sha256
$firstRoundtripPascalRawHash = $firstSummary.save_reopen.direct_raw_board_data_sha256
$firstRoundtripProductionRawHash = $firstSummary.save_reopen.production_raw_board_data_sha256

Write-Host 'Repeating the source capture in a second fresh DOSBox-X session to check allocator-history stability.'
Invoke-DosboxSession 'BRDTRUNC-REPEAT' @('BRDTRUNC.BAT') 'max' 300000
& $node.Source (Join-Path $PSScriptRoot 'compare-editor-brd-truncation.js') $stageRoot $wasm
if ($LASTEXITCODE -ne 0) { throw "Repeated direct Pascal/production .BRD prefix comparison failed with exit code $LASTEXITCODE." }
$summary = Get-Content -LiteralPath $summaryPath -Raw | ConvertFrom-Json
if ($summary.direct_pascal_capture_sha256 -ne $firstPascalHash) {
    throw 'Direct Pascal .BRD prefix captures changed across the two fresh DOSBox-X sessions.'
}
if ($summary.production_capture_sha256 -ne $firstProductionHash) {
    throw 'Production .BRD prefix capture changed across the repeated comparison.'
}
if ($summary.direct_pascal_raw_board_data_sha256 -ne $firstPascalRawHash) {
    throw 'Direct Pascal raw .BRD BoardData captures changed across the two fresh DOSBox-X sessions.'
}
if ($summary.production_raw_board_data_sha256 -ne $firstProductionRawHash) {
    throw 'Production raw .BRD BoardData capture changed across the repeated comparison.'
}
if ($summary.trailing_data.direct_pascal_capture_sha256 -ne $firstSummary.trailing_data.direct_pascal_capture_sha256) {
    throw 'Direct Pascal .BRD trailing-data capture changed across the two fresh DOSBox-X sessions.'
}
if ($summary.trailing_data.production_capture_sha256 -ne $firstSummary.trailing_data.production_capture_sha256) {
    throw 'Production .BRD trailing-data capture changed across the repeated comparison.'
}
if ($summary.trailing_data.direct_raw_capture_sha256 -ne $firstSummary.trailing_data.direct_raw_capture_sha256) {
    throw 'Direct Pascal .BRD trailing-data raw capture changed across fresh DOSBox-X sessions.'
}
if ($summary.trailing_data.production_raw_capture_sha256 -ne $firstSummary.trailing_data.production_raw_capture_sha256) {
    throw 'Production .BRD trailing-data raw capture changed across repeated comparisons.'
}
if ($summary.save_reopen.direct_pascal_capture_sha256 -ne $firstRoundtripPascalHash) {
    throw 'Direct Pascal .ZZT save/reopen capture changed across fresh DOSBox-X sessions.'
}
if ($summary.save_reopen.production_capture_sha256 -ne $firstRoundtripProductionHash) {
    throw 'Production .ZZT save/reopen capture changed across repeated comparisons.'
}
if ($summary.save_reopen.direct_raw_board_data_sha256 -ne $firstRoundtripPascalRawHash) {
    throw 'Direct Pascal reopened World.BoardData changed across fresh DOSBox-X sessions.'
}
if ($summary.save_reopen.production_raw_board_data_sha256 -ne $firstRoundtripProductionRawHash) {
    throw 'Production reopened World.BoardData changed across repeated comparisons.'
}
$summary | Add-Member -NotePropertyName fresh_dosbox_sessions -NotePropertyValue 2
$summary | Add-Member -NotePropertyName identical_direct_pascal_capture_hash_across_sessions -NotePropertyValue $true

# The existing boundary matrix selects Import. Reuse the real EditorLoop and
# EditorTransferBoard again with only the menu choice changed to Export, then
# compare the file produced by that original route with BoardClose and the
# shared LibZoo .BRD parser/serializer.
$exportEditor = [IO.File]::ReadAllText($editorPath)
$exportTransferStart = $exportEditor.IndexOf('procedure EditorTransferBoard;', [StringComparison]::Ordinal)
if ($exportTransferStart -lt 0) {
    throw 'Could not locate EditorTransferBoard in the staged Pascal source for export verification.'
}
$exportChoiceAt = $exportEditor.IndexOf('i := 0;', $exportTransferStart, [StringComparison]::Ordinal)
if ($exportChoiceAt -lt 0) {
    throw 'Could not locate the controlled Import choice in the staged EditorTransferBoard source.'
}
$exportEditor = $exportEditor.Remove($exportChoiceAt, 'i := 0;'.Length).Insert($exportChoiceAt, 'i := 1;')
$exportFilenameAnchor = "SidebarPromptString('Export board', '.BRD', SavedBoardFileName, PROMPT_ALPHANUM);"
if (-not $exportEditor.Contains($exportFilenameAnchor)) {
    throw 'Could not locate the Export filename prompt boundary in the staged EditorTransferBoard source.'
}
$exportEditor = $exportEditor.Replace($exportFilenameAnchor, 'SavedBoardFileName := World.Info.Name;')
[IO.File]::WriteAllText($editorPath, $exportEditor, [Text.UTF8Encoding]::new($false))
Remove-Item -LiteralPath (Join-Path $stageBin 'BRDXFER.EXE') -Force -ErrorAction SilentlyContinue
Invoke-DosboxSession 'EXPORT-ENGINE-COMPILE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > EXPCOMP.LOG')
if ([IO.File]::ReadAllText((Join-Path $stageRoot 'EXPCOMP.LOG')) -match 'Error\s+\d+:') {
    throw 'Turbo Pascal reported an error while compiling the export-route engine units.'
}
Invoke-DosboxSession 'EXPORT-PROBE-COMPILE' @('TPC.EXE /B /EBIN /ISRC /USRC BRDXFER.PAS > EXPPROBE.LOG')
if ([IO.File]::ReadAllText((Join-Path $stageRoot 'EXPPROBE.LOG')) -match 'Error\s+\d+:') {
    throw 'Turbo Pascal reported an error while compiling the export-route probe.'
}
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'BRDXFER.EXE') -PathType Leaf)) {
    throw 'Turbo Pascal did not produce the export-route BRDXFER.EXE.'
}
Invoke-DosboxSession 'EXPORT-RUN' @('BIN\BRDXFER.EXE EXPRT EXPRT.OUT') 'max'
foreach ($exportFile in @('EXPRT.BRD', 'EXPRT.DAT', 'EXPRT.OUT')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $exportFile) -PathType Leaf)) {
        throw "Original EditorTransferBoard Export route did not write $exportFile."
    }
}
$exportComparatorOutput = & $node.Source (Join-Path $PSScriptRoot 'compare-editor-brd-export.js') `
    $stageRoot $wasm `
    (Join-Path $PSScriptRoot 'oracle-outputs\EXPRT.BRD') `
    (Join-Path $PSScriptRoot 'oracle-outputs\EXPRT.OUT')
if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/shared .BRD export differential failed with exit code $LASTEXITCODE." }
$exportCapture = Get-Content -LiteralPath (Join-Path $stageRoot 'EXPRT.OUT') -Raw
if ($exportCapture -notmatch '^board 6 41 0 21 47 30 12 ') {
    throw "EditorTransferBoard Export did not return the expected initialized board state: $exportCapture"
}
$exportFileHash = (Get-FileHash -LiteralPath (Join-Path $stageRoot 'EXPRT.BRD') -Algorithm SHA256).Hash.ToLowerInvariant()
$summary | Add-Member -NotePropertyName editor_export -NotePropertyValue ([ordered]@{
    original_editor_transfer_board_export_route = 'passed'
    exported_file_sha256 = $exportFileHash
    pascal_boardclose_bytes_match = $true
    shared_libzoo_parse_serialize_match = $true
    comparator_output = ($exportComparatorOutput -join ' ')
})

$dosboxVersion = (Get-Item -LiteralPath $DosboxExecutable).VersionInfo.FileVersion
$dosboxSha = (Get-FileHash -LiteralPath $DosboxExecutable -Algorithm SHA256).Hash.ToLowerInvariant()
$tpHashes = @{}
foreach ($name in @('TPC.EXE', 'TURBO.TPL')) {
    $tpHashes[$name] = (Get-FileHash -LiteralPath (Join-Path $stageRoot $name) -Algorithm SHA256).Hash.ToLowerInvariant()
}
$wasmSha = (Get-FileHash -LiteralPath $wasm -Algorithm SHA256).Hash.ToLowerInvariant()
$git = Get-Command git -ErrorAction Stop
$engineSourceRevision = (& $git.Source -C $repoRoot show -s --format=%H HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or -not $engineSourceRevision) {
    throw 'Could not record the local engine source commit.'
}
$engineSourceTreeSha = (& $git.Source -C $repoRoot show -s --format=%T HEAD).Trim()
if ($LASTEXITCODE -ne 0 -or -not $engineSourceTreeSha) {
    throw 'Could not record the local engine source tree.'
}
$enginePaths = @(
    'third_party/libzoo/src/libzoo/zoo_editor_brd.c',
    'tools/pascal-compat/BRDXFER.PAS',
    'tools/pascal-compat/compare-editor-brd-export.js',
    'tools/pascal-compat/compare-editor-brd-truncation.js',
    'tools/pascal-compat/verify-brd-truncation.ps1',
    'tools/serializer-compat/world_roundtrip.c'
)
$engineDirtyPaths = @(& $git.Source -C $repoRoot status --short -- $enginePaths)
if ($LASTEXITCODE -ne 0) {
    throw 'Could not check whether the verified engine sources are modified.'
}
$summary | Add-Member -NotePropertyName toolchain -NotePropertyValue ([ordered]@{
    compiler = 'Turbo Pascal 5.5'
    compiler_file_sha256 = $tpHashes
    dosbox_x_file_version = $dosboxVersion
    dosbox_x_sha256 = $dosboxSha
    production_wasm_sha256 = $wasmSha
    reference_source_hash_manifest = 'tools/compatibility/reference_source_hashes.sha256'
    reference_source_hash_manifest_sha256 = $referenceHashManifestSha
    reference_source_files_verified = $verifiedReferenceSourceFiles
    engine_source_revision = $engineSourceRevision
    engine_source_tree_sha = $engineSourceTreeSha
    engine_source_dirty = ($engineDirtyPaths.Count -ne 0)
})
[IO.File]::WriteAllText($summaryPath, ($summary | ConvertTo-Json -Depth 8) + "`n", [Text.UTF8Encoding]::new($false))
Write-Host "Direct Pascal/production .BRD import matrix and EditorTransferBoard Export route passed; summary: $summaryPath"
