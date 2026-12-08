param(
    [string]$PascalShortLengthOutput,
    [string]$PascalShortLengthFixture,
    [string]$PascalShortPayloadOutput,
    [string]$PascalShortPayloadFixture,
    [string]$PascalMissingTrailingOutput,
    [string]$PascalMissingTrailingFixture,
    [string]$PascalMissingTrailingBoardOutput,
    [string]$PascalMissingTrailingOpenOutput,
    [string]$PascalMissingTrailingOpenFixture,
    [string]$PascalEditorAppendSaveOutput,
    [string]$PascalEditorAppendTailSaveOutput,
    [string]$PascalEditorSaveGateOutput
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$gradleText = [IO.File]::ReadAllText((Join-Path $repoRoot 'app\build.gradle'))
$ndkMatch = [regex]::Match($gradleText, 'ndkVersion\s+[''\"]([^''\"]+)[''\"]')
if (-not $ndkMatch.Success) { throw 'Could not read ndkVersion from app/build.gradle.' }
$ndkVersion = $ndkMatch.Groups[1].Value
$ndkRoot = $env:ANDROID_NDK_HOME
if (-not $ndkRoot) {
    $sdkRoot = $env:ANDROID_SDK_ROOT
    if (-not $sdkRoot) { $sdkRoot = $env:ANDROID_HOME }
    if (-not $sdkRoot) {
        $properties = Join-Path $repoRoot 'local.properties'
        if (Test-Path -LiteralPath $properties) {
            $sdkLine = Get-Content -LiteralPath $properties | Where-Object { $_ -match '^sdk\.dir=' } | Select-Object -First 1
            if ($sdkLine) { $sdkRoot = ($sdkLine -replace '^sdk\.dir=', '').Replace('\:', ':').Replace('\\', '\') }
        }
    }
    if (-not $sdkRoot) { throw 'Set ANDROID_SDK_ROOT or ANDROID_HOME to locate the Android NDK.' }
    $ndkRoot = Join-Path (Join-Path $sdkRoot 'ndk') $ndkVersion
}
$clang = Join-Path $ndkRoot 'toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe'
if (-not (Test-Path -LiteralPath $clang)) { throw "NDK clang not found: $clang" }
$node = Get-Command node -ErrorAction Stop
$buildDir = Join-Path $repoRoot 'build\serializer-compatibility'
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
$oopTokenDir = Join-Path $buildDir 'libzoo'
New-Item -ItemType Directory -Force -Path $oopTokenDir | Out-Null
$oopTokenC = Join-Path $oopTokenDir 'zoo_oop_token.c'
$python = Get-Command python -ErrorAction Stop
& $python.Source (Join-Path $repoRoot 'third_party\libzoo\tools\tok2c.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_oop_token.tok') $oopTokenC
if ($LASTEXITCODE -ne 0) { throw "OOP token generation failed with exit code $LASTEXITCODE." }
$wasm = Join-Path $buildDir 'world_roundtrip.wasm'
$source = Join-Path $PSScriptRoot 'world_roundtrip.c'
$clangArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-DZOO_CONFIG_ENABLE_EDITOR_CONSTANTS',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $PSScriptRoot 'include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=input_ptr', '-Wl,--export=output_ptr', '-Wl,--export=output_len', '-Wl,--export=run_negative_zero_alias', '-Wl,--export=run_self_zero_alias', '-Wl,--export=run_self_nonnull_alias', '-Wl,--export=run_forward_nonnull_alias', '-Wl,--export=run_editor_brd_forward_nonnull_alias', '-Wl,--export=run_forward_alias_safety', '-Wl,--export=run_negative_nonnull_alias', '-Wl,--export=run_opaque_alias_safety',
    '-Wl,--export=run_roundtrip', '-Wl,--export=run_zero_length_board_reopen_alias', '-Wl,--export=run_signed_serialization_codec', '-Wl,--export=run_pascal_boardclose_worldsave', '-Wl,--export=run_game_save_roundtrip', '-Wl,--export=run_editor_append_worldsave', '-Wl,--export=run_world_signed_field_read', '-Wl,--export=run_game_signed_world_save', '-Wl,--export=run_world_read', '-Wl,--export=run_world_load_sav_header_prefix', '-Wl,--export=run_world_read_preserves_tail', '-Wl,--export=run_world_read_title_only', '-Wl,--export=run_world_load_missing_trailing', '-Wl,--export=run_world_load_missing_trailing_open', '-Wl,--export=run_world_load_partial_length', '-Wl,--export=run_world_load_short_payload', '-Wl,--export=run_world_load_unsigned_board_length', '-Wl,--export=run_flag_save_roundtrip', '-Wl,--export=run_repeated_pstring_assignment_roundtrip', '-Wl,--export=run_pstring_matches_pascal_checks', '-Wl,--export=run_world_reset_string_roundtrip', '-Wl,--export=run_board_roundtrip',
    '-Wl,--export=run_zero_count_rle', '-Wl,--export=run_final_rle_overrun', '-Wl,--export=run_board_rle_count',
    '-Wl,--export=run_board_rle_writer_boundary',
    '-Wl,--export=run_editor_brd_roundtrip', '-Wl,--export=run_editor_brd_record_roundtrip', '-Wl,--export=run_editor_brd_chained_alias_topology', '-Wl,--export=run_editor_brd_self_nonnull_alias',
    '-Wl,--export=run_editor_brd_signed_field_roundtrip',
    '-Wl,--export=run_editor_brd_zero_count_rle', '-Wl,--export=run_editor_brd_reject_truncated', '-Wl,--export=run_editor_brd_transfer', '-Wl,--export=run_editor_brd_transfer_save_reopen',
    '-Wl,--export=run_shared_stat_data_alias', '-Wl,--export=run_editor_save_gate_worldsave', '-Wl,--export=run_editor_game_save_gate_worldsave',
    '-Wl,--export-memory', '-Wl,--gc-sections', '-Wl,--initial-memory=16777216',
    '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576', $source, '-o', $wasm
)
& $clang @clangArgs
if ($LASTEXITCODE -ne 0) { throw "WASM serializer harness compilation failed with exit code $LASTEXITCODE." }
$runArgs = @($wasm)
if ($PascalShortLengthOutput -or $PascalShortLengthFixture) {
    if (-not $PascalShortLengthOutput -or -not $PascalShortLengthFixture) {
        throw 'Pass both PascalShortLengthOutput and PascalShortLengthFixture for the direct WorldLoad comparison.'
    }
    foreach ($path in @($PascalShortLengthOutput, $PascalShortLengthFixture)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Pascal partial-length comparison input is missing: $path"
        }
    }
    $runArgs += @('--pascal-short-length', $PascalShortLengthOutput, $PascalShortLengthFixture)
}
if ($PascalShortPayloadOutput -or $PascalShortPayloadFixture) {
    if (-not $PascalShortPayloadOutput -or -not $PascalShortPayloadFixture) {
        throw 'Pass both PascalShortPayloadOutput and PascalShortPayloadFixture for the direct short-payload WorldLoad comparison.'
    }
    foreach ($path in @($PascalShortPayloadOutput, $PascalShortPayloadFixture)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Pascal short-payload comparison input is missing: $path"
        }
    }
    $runArgs += @('--pascal-short-payload', $PascalShortPayloadOutput, $PascalShortPayloadFixture)
}
if ($PascalMissingTrailingOutput -or $PascalMissingTrailingFixture -or $PascalMissingTrailingBoardOutput) {
    if (-not $PascalMissingTrailingOutput -or -not $PascalMissingTrailingFixture -or -not $PascalMissingTrailingBoardOutput) {
        throw 'Pass PascalMissingTrailingOutput, PascalMissingTrailingFixture, and PascalMissingTrailingBoardOutput for the direct missing-trailing-record WorldLoad comparison.'
    }
    foreach ($path in @($PascalMissingTrailingOutput, $PascalMissingTrailingFixture, $PascalMissingTrailingBoardOutput)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Pascal missing-trailing comparison input is missing: $path"
        }
    }
    $runArgs += @('--pascal-missing-trailing', $PascalMissingTrailingOutput, $PascalMissingTrailingFixture, $PascalMissingTrailingBoardOutput)
}
if ($PascalMissingTrailingOpenOutput -or $PascalMissingTrailingOpenFixture) {
    if (-not $PascalMissingTrailingOpenOutput -or -not $PascalMissingTrailingOpenFixture) {
        throw 'Pass both PascalMissingTrailingOpenOutput and PascalMissingTrailingOpenFixture for the supplemental direct BoardOpen control-flow comparison.'
    }
    foreach ($path in @($PascalMissingTrailingOpenOutput, $PascalMissingTrailingOpenFixture)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "Pascal missing-trailing BoardOpen input is missing: $path"
        }
    }
    $runArgs += @('--pascal-missing-trailing-open', $PascalMissingTrailingOpenOutput, $PascalMissingTrailingOpenFixture)
}
if ($PascalEditorAppendSaveOutput) {
    if (-not (Test-Path -LiteralPath $PascalEditorAppendSaveOutput -PathType Leaf)) {
        throw "Pascal EditorAppendBoard .ZZT save output is missing: $PascalEditorAppendSaveOutput"
    }
    $pinnedPascalEditorAppendSave = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPPSAV.ZZT'
    if (-not (Test-Path -LiteralPath $pinnedPascalEditorAppendSave -PathType Leaf)) {
        throw "Pinned Pascal EditorAppendBoard .ZZT oracle fixture is missing: $pinnedPascalEditorAppendSave"
    }
    $runArgs += @('--pascal-editor-append-save', $PascalEditorAppendSaveOutput, $pinnedPascalEditorAppendSave)
}
if ($PascalEditorAppendTailSaveOutput) {
    if (-not (Test-Path -LiteralPath $PascalEditorAppendTailSaveOutput -PathType Leaf)) {
        throw "Pascal EditorAppendBoard stale-title-tail save output is missing: $PascalEditorAppendTailSaveOutput"
    }
    $pinnedPascalEditorAppendTailSave = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPTASV.ZZT'
    if (-not (Test-Path -LiteralPath $pinnedPascalEditorAppendTailSave -PathType Leaf)) {
        throw "Pinned Pascal EditorAppendBoard stale-title-tail oracle fixture is missing: $pinnedPascalEditorAppendTailSave"
    }
    $runArgs += @('--pascal-editor-append-tail-save', $PascalEditorAppendTailSaveOutput, $pinnedPascalEditorAppendTailSave)
}
if ($PascalEditorSaveGateOutput) {
    if (-not (Test-Path -LiteralPath $PascalEditorSaveGateOutput -PathType Leaf)) {
        throw "Pascal EditorAskSaveChanged save output is missing: $PascalEditorSaveGateOutput"
    }
    $pinnedPascalEditorSaveGate = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDSAVESAV.ZZT'
    if (-not (Test-Path -LiteralPath $pinnedPascalEditorSaveGate -PathType Leaf)) {
        throw "Pinned Pascal EditorAskSaveChanged .ZZT oracle fixture is missing: $pinnedPascalEditorSaveGate"
    }
    $pascalSave = [IO.File]::ReadAllBytes($PascalEditorSaveGateOutput)
    $pinnedSave = [IO.File]::ReadAllBytes($pinnedPascalEditorSaveGate)
    if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$pascalSave, [byte[]]$pinnedSave)) {
        throw 'Direct Pascal EditorAskSaveChanged .ZZT output differs from the pinned oracle fixture.'
    }
    $runArgs += @('--pascal-editor-save-gate', $PascalEditorSaveGateOutput)
}
& $node.Source (Join-Path $PSScriptRoot 'run.js') @runArgs
if ($LASTEXITCODE -ne 0) { throw "Serializer compatibility checks failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $repoRoot 'tools\pascal-compat\compare-negative-zero-alias.js') `
    $wasm (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\ZNEGZERO.BRD') `
    (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\ZNEGZERO.OUT')
if ($LASTEXITCODE -ne 0) { throw "Pinned Pascal negative-to-zero alias differential failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $repoRoot 'tools\pascal-compat\compare-negative-nonnull-alias.js') `
    $wasm (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\NNEGZERO.BRD') `
    (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\NNEGZERO.OUT') `
    (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\NNEGCAN.BRD')
if ($LASTEXITCODE -ne 0) { throw "Pinned Pascal non-nil zero-length alias differential failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $repoRoot 'tools\pascal-compat\compare-forward-zero-alias.js') `
    $wasm (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\FWDZERO.BRD') `
    (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\FWDZERO.OUT')
if ($LASTEXITCODE -ne 0) { throw "Pinned Pascal forward nil-alias differential failed with exit code $LASTEXITCODE." }
