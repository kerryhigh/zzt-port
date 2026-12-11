param(
    [string]$PascalToolchain = 'build\pascal-compat-run\Z',
    [string]$DosboxExecutable,
    [switch]$OopErrorsOnly,
    [switch]$OopIfOnly,
    [switch]$OopThenOnly,
    [switch]$OopFlowOnly,
    [switch]$OopSendCursorOnly,
    [switch]$OopUnknownCounterOnly,
    [switch]$OopMissingValueOnly,
    [switch]$OopValueEdgeOnly,
    [switch]$OopCounterNonpositiveOnly,
    [switch]$OopFindStringBoundaryOnly,
    [switch]$OopFlagsAliasOnly,
    [switch]$OopBecomeDieOnly,
    [switch]$OopZapRestoreOnly,
    [switch]$OopThrowstarOnly,
    [switch]$OopPlaceTileOnly,
    [switch]$OopCharCellOnly,
    [switch]$OopPutPushOnly,
    [switch]$OopShootBoardOnly,
    [switch]$OopRestartLabelOnly,
    [switch]$OopScriptEntryOnly,
    [switch]$OopScriptEntryPushOnly,
    [switch]$OopTextWindowDispatchOnly,
    [switch]$OopDirectionsOnly,
    [switch]$OopParserOnly,
    [switch]$PauseOnErrorOnly,
    [switch]$SoundQueueOnly,
    [switch]$SoundParseOnly,
    [switch]$SoundTickOnly,
	[switch]$DefaultCallbacksOnly,
	[switch]$DamagingTouchOnly,
	[switch]$PassageTouchOnly,
	[switch]$TransporterTouchOnly,
	[switch]$PushableTouchOnly,
	[switch]$ElementDrawOnly,
	[switch]$BoardTileOnly,
	[switch]$BoardBorderOnly,
	[switch]$ElementDefinitionsOnly,
	[switch]$EditorElementsOnly,
    [switch]$TransitionCellsOnly,
	[switch]$ElementMoveOnly,
	[switch]$GamePromptEndPlayOnly,
	[switch]$DrawSurroundingsStarOnly,
	[switch]$DrawSurroundingsBreakableOnly,
	[switch]$DrawSurroundingsRngOnly,
	[switch]$DrawSurroundingsPhaseTwoOnly,
	[switch]$DrawSurroundingsPhaseTwoNonBreakableOnly,
	[switch]$TigerTickOnly,
	[switch]$StarTickOnly,
	[switch]$SlimeTickOnly,
	[switch]$BlinkWallTickOnly,
	[switch]$SpinningGunTickOnly,
	[switch]$ConveyorTickOnly,
	[switch]$PusherDuplicatorTickOnly,
	[switch]$CentipedeTickOnly,
	[switch]$BearTickOnly,
	[switch]$SharkTickOnly,
	[switch]$LionTickOnly,
	[switch]$RuffianTickOnly,
	[switch]$PlayerBranchesOnly,
    [switch]$PausePlayerCellOnly,
	[switch]$DebugPromptOnly,
	[switch]$PlayerMoveSoundOnly,
	[switch]$SoundPlayOnly,
	[switch]$SoundShootOnly,
	[switch]$BulletSoundOnly,
	[switch]$DoorSoundOnly,
	[switch]$BombTouchOnly,
	[switch]$ItemTouchOnly,
	[switch]$TorchTouchOnly,
	[switch]$EnergizerTouchOnly,
	[switch]$TerrainTouchOnly,
    [switch]$ScrollTickOnly,
    [switch]$ScrollTouchOnly,
    [switch]$TextWindowLabelOnly,
    [switch]$TextWindowAppendOnly,
    [switch]$TextWindowLineBranchesOnly,
    [switch]$TextWindowOpenOnly,
    [switch]$TextWindowTruncatedHeaderOnly,
    [switch]$TextWindowTruncatedRecordOnly,
    [switch]$TextWindowOffsetPastEofOnly,
    [switch]$TextWindowOffsetAtEofOnly,
    [switch]$TextWindowCloseOnly,
    [switch]$TextWindowModalOnly,
    [switch]$BindReuseOnly,
    [switch]$BindOrderOnly,
    [switch]$BindTailOnly,
    [switch]$BindRemoveOnly,
    [switch]$BindZeroRemoveOnly,
    [switch]$BindFitOnly,
    [switch]$BindRepeatOnly,
    [switch]$BindWindowOnly,
    [switch]$BindWindowLifetimeOnly,
    [switch]$BindWorldUnloadOnly,
    [switch]$BindWorldUnloadMultiOnly,
    [switch]$BindSelectorAliasOnly,
    [switch]$StatRemoveOnly,
    [switch]$StatMoveOnly,
    [switch]$StatHeapGrowthOnly,
    [switch]$StatAddOomOnly,
    [switch]$StatAdjacentFreeOnly,
    [switch]$StatBoardChangeOnly,
    [switch]$BoardEnterOnly,
    [switch]$BoardEdgeOnly,
    [switch]$BoardPrepareOnly,
    [switch]$BoardZeroAliasOnly,
    [switch]$NegativeZeroAliasOnly,
    [switch]$NegativeNonNullAliasOnly,
    [switch]$ForwardZeroAliasOnly,
    [switch]$ForwardNonNullAliasOnly,
    [switch]$SelfZeroAliasOnly,
    [switch]$SelfNonNullAliasOnly,
    [switch]$EditorAppendOnly,
    [switch]$EditorSetCopyOnly,
    [switch]$EditorClearBoardOnly,
    [switch]$EditorBoardSelectOnly,
    [switch]$EditorStatSettingsOnly,
    [switch]$WorldCreateEditorDefaultsOnly,
    [switch]$EditorStatDirectionOnly,
    [switch]$EditorStatBoardOnly,
    [switch]$EditorStatTextOnly,
    [switch]$EditorStatTextBranchesOnly,
    [switch]$EditorBoardNameOnly,
    [switch]$EditorSaveChangedOnly,
    [switch]$CaptureE2_03KeyboardOracle,
    [switch]$TextWindowFileOnly,
    [switch]$IntegratedF03Only
)

$ErrorActionPreference = 'Stop'
if ($CaptureE2_03KeyboardOracle -and -not $EditorSaveChangedOnly) {
    throw '-CaptureE2_03KeyboardOracle requires -EditorSaveChangedOnly.'
}
function Convert-BytesToHexString([byte[]]$Bytes) {
    return [BitConverter]::ToString($Bytes).Replace('-', '')
}
function Assert-OopIfOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-04-e2-05-oop-if-cursor-state.out'
    $expectedHash = '858AA4610C1FFF71CE7C9E0571F7578FACF2E1EBAD62D04875B43F387E4C558B'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP IF output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP IF output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP IF row $($row + 1) differs from the pinned oracle."
        }
    }
}
function Assert-OopThenOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-04-e2-05-oop-then-cursor-state.out'
    $expectedHash = 'BBBE87BF2715FA1C53622BFE2406BB02358B402E8BAF894E10DE8332FF6CD591'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP THEN output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP THEN output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP THEN row $($row + 1) differs from the pinned oracle."
        }
    }
}
function Assert-OopFlowOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-09-e2-05-oop-flow-compound-lock-loop.out'
    $expectedHash = '1DEBB544E56766B5F788FE11507ED996BDF5562117EF00D8792FFF3DCAD5289E'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP flow output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP flow output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP flow row $($row + 1) differs from the pinned oracle."
        }
    }
}
function Assert-OopFlagsAliasOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-05-e2-05-oop-flags-alias-state.out'
    $expectedHash = 'B0769C77998BAC793E290AF584B5FA4F5679A033E9309556E5DD98AE481CF593'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP flag alias output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP flag alias output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP flag alias row $($row + 1) differs from the pinned oracle."
        }
    }
}
function Assert-OopShootSoundAliasOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-05-e2-05-oop-shoot-sound-alias-state.out'
    $expectedHash = 'B24200B3913D71DE15EF7C2B6E1BFF9C3BF5E83182791A1BA45AE09D5E3D1D33'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP #SHOOT sound alias output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP #SHOOT sound alias output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP #SHOOT sound alias row $($row + 1) differs from the pinned oracle."
        }
    }
}
function Assert-OopPlaySoundAliasOracle([string]$OutputPath) {
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-05-e2-05-oop-play-sound-alias-state.out'
    $expectedHash = '7A5E4260DCD9EC4FE9B9374B8A4AF2BBAE017A5779B604BACC8B613C57333F21'
    $actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualHash -cne $expectedHash) {
        throw "Pinned direct-Pascal OOP #PLAY sound alias output hash changed: $actualHash"
    }
    $expectedRows = [IO.File]::ReadAllLines($oraclePath)
    $actualRows = [IO.File]::ReadAllLines($OutputPath)
    if ($actualRows.Count -ne $expectedRows.Count) {
        throw "Direct-Pascal OOP #PLAY sound alias output has $($actualRows.Count) rows; pinned oracle has $($expectedRows.Count)."
    }
    for ($row = 0; $row -lt $expectedRows.Count; $row++) {
        if ($actualRows[$row] -cne $expectedRows[$row]) {
            throw "Direct-Pascal OOP #PLAY sound alias row $($row + 1) differs from the pinned oracle."
        }
    }
}
$expectedSoundTickRows = @(
    'single 1 1 0 0 1 0',
    'odd-first 1 3 1 1 3 64', 'odd-end 2 3 0 0 3 64',
    'even-first 1 3 1 1 2 1', 'even-end 2 3 0 0 2 1',
    'zero-first 1 3 0 1 4 1', 'zero-wrapped 256 3 1 1 4 1',
    'zero-next 257 5 1 1 4 1',
    'parse-255-before-tail 127 255 1 1 255 48',
    'parse-255-lone-tail 128 255 0 0 255 48'
)
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path

$pythonCommand = Get-Command python -ErrorAction SilentlyContinue
if (-not $pythonCommand) {
    throw 'Python is required to audit shared platform sources and the frozen OOP inventory before Pascal compatibility verification.'
}
& $pythonCommand.Source (Join-Path $repoRoot 'tools\compatibility\audit_shared_platform_engine_sources.py')
if ($LASTEXITCODE -ne 0) {
    throw "Shared Android/Windows engine source audit failed with exit code $LASTEXITCODE."
}
& $pythonCommand.Source (Join-Path $repoRoot 'tools\compatibility\audit_oop_dispatch_inventory.py')
if ($LASTEXITCODE -ne 0) {
    throw "Frozen OOP source inventory audit failed with exit code $LASTEXITCODE."
}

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
    if ($dosboxCommand) {
        $DosboxExecutable = $dosboxCommand.Source
    }
}
if (-not $DosboxExecutable -or -not (Test-Path -LiteralPath $DosboxExecutable -PathType Leaf)) {
    throw 'Pass -DosboxExecutable with a DOSBox-X executable path.'
}
$DosboxExecutable = (Resolve-Path -LiteralPath $DosboxExecutable).Path

$buildRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'build'))
$stageName = if ($OopErrorsOnly) { 'pascal-compat-oop-errors' } elseif ($DebugPromptOnly) { 'pascal-compat-debug-prompt' } elseif ($OopThenOnly) { 'pascal-compat-oop-then' } elseif ($OopBecomeDieOnly) { 'pascal-compat-oop-become-die' } elseif ($OopZapRestoreOnly) { 'pascal-compat-oop-zap-restore' } elseif ($OopThrowstarOnly) { 'pascal-compat-oop-throwstar' } elseif ($OopPlaceTileOnly) { 'pascal-compat-oop-place-tile' } elseif ($OopPutPushOnly) { 'pascal-compat-oop-put-push' } elseif ($OopShootBoardOnly) { 'pascal-compat-oop-shoot-board' } elseif ($OopRestartLabelOnly) { 'pascal-compat-oop-restart-label' } elseif ($OopScriptEntryOnly) { 'pascal-compat-oop-script-entry' } elseif ($OopTextWindowDispatchOnly) { 'pascal-compat-oop-window-dispatch' } elseif ($OopDirectionsOnly) { 'pascal-compat-oop-directions' } elseif ($OopParserOnly) { 'pascal-compat-oop-parser' } elseif ($SoundQueueOnly) { 'pascal-compat-sound-queue' } elseif ($SoundParseOnly) { 'pascal-compat-sound-parse' } elseif ($SoundTickOnly) { 'pascal-compat-sound-tick' } elseif ($DefaultCallbacksOnly) { 'pascal-compat-default-callbacks' } elseif ($DamagingTouchOnly) { 'pascal-compat-damaging-touch' } elseif ($PassageTouchOnly) { 'pascal-compat-passage-touch' } elseif ($PushableTouchOnly) { 'pascal-compat-pushable-touch' } elseif ($ElementDrawOnly) { 'pascal-compat-element-draw' } elseif ($ElementDefinitionsOnly) { 'pascal-compat-element-definitions' } elseif ($DrawSurroundingsBreakableOnly) { 'pascal-compat-draw-breakable-bomb' } elseif ($DrawSurroundingsStarOnly) { 'pascal-compat-draw-star-damage' } elseif ($StarTickOnly) { 'pascal-compat-star-tick' } elseif ($BlinkWallTickOnly) { 'pascal-compat-blink-wall-tick' } elseif ($SpinningGunTickOnly) { 'pascal-compat-spinning-gun-tick' } elseif ($ConveyorTickOnly) { 'pascal-compat-conveyor-tick' } elseif ($PusherDuplicatorTickOnly) { 'pascal-compat-pusher-duplicator-tick' } elseif ($CentipedeTickOnly) { 'pascal-compat-centipede-tick' } elseif ($BearTickOnly) { 'pascal-compat-bear-tick' } elseif ($SharkTickOnly) { 'pascal-compat-shark-tick' } elseif ($LionTickOnly) { 'pascal-compat-lion-tick' } elseif ($RuffianTickOnly) { 'pascal-compat-ruffian-tick' } elseif ($PlayerBranchesOnly) { 'pascal-compat-player-branches' } elseif ($PlayerMoveSoundOnly) { 'pascal-compat-player-move-sound' } elseif ($SoundPlayOnly) { 'pascal-compat-sound-play' } elseif ($SoundShootOnly) { 'pascal-compat-sound-shoot' } elseif ($BulletSoundOnly) { 'pascal-compat-bullet-sound' } elseif ($DoorSoundOnly) { 'pascal-compat-door-sound' } elseif ($BombTouchOnly) { 'pascal-compat-bomb-touch' } elseif ($EnergizerTouchOnly) { 'pascal-compat-energizer-touch' } elseif ($TerrainTouchOnly) { 'pascal-compat-terrain-touch' } elseif ($TextWindowLineBranchesOnly) { 'pascal-compat-window-line-branches' } elseif ($TextWindowOpenOnly) { 'pascal-compat-window-open' } elseif ($TextWindowCloseOnly) { 'pascal-compat-window-close' } elseif ($TextWindowModalOnly) { 'pascal-compat-window-modal' } elseif ($TextWindowAppendOnly) { 'pascal-compat-window-append' } elseif ($TextWindowLabelOnly) { 'pascal-compat-window-label' } elseif ($ScrollTouchOnly) { 'pascal-compat-scroll-window' } elseif ($BoardEdgeOnly) { 'pascal-compat-board-edge' } elseif ($EditorAppendOnly) { 'pascal-compat-editor-append' } else { 'pascal-compat-verification' }
if ($OopCharCellOnly) { $stageName = 'pascal-compat-oop-char-cell' }
if ($BoardEnterOnly) { $stageName = 'pascal-compat-board-enter' }
if ($PausePlayerCellOnly) { $stageName = 'pascal-compat-pause-player-cell' }
if ($PauseOnErrorOnly) { $stageName = 'pascal-compat-pause-on-error' }
if ($BoardTileOnly) { $stageName = 'pascal-compat-board-tile' }
if ($EditorElementsOnly) { $stageName = 'pascal-compat-editor-elements' }
if ($BoardBorderOnly) { $stageName = 'pascal-compat-board-border' }
if ($OopIfOnly) { $stageName = 'pascal-compat-oop-if' }
if ($OopScriptEntryPushOnly) { $stageName = 'pascal-compat-oop-script-entry-push' }
if ($DrawSurroundingsPhaseTwoOnly) { $stageName = 'pascal-compat-draw-phase2-breakable' }
if ($DrawSurroundingsPhaseTwoNonBreakableOnly) { $stageName = 'pascal-compat-draw-phase2-nonbreakable' }
if ($DrawSurroundingsRngOnly) { $stageName = 'pascal-compat-draw-surroundings-rng' }
if ($OopFlowOnly) { $stageName = 'pascal-compat-oop-flow' }
if ($OopSendCursorOnly) { $stageName = 'pascal-compat-oop-send-cursor' }
if ($OopUnknownCounterOnly) { $stageName = 'pascal-compat-oop-unknown-counter' }
if ($OopMissingValueOnly) { $stageName = 'pascal-compat-oop-missing-value' }
if ($OopValueEdgeOnly) { $stageName = 'pascal-compat-oop-value-edge' }
if ($OopCounterNonpositiveOnly) { $stageName = 'pascal-compat-oop-counter-nonpositive' }
if ($OopFindStringBoundaryOnly) { $stageName = 'pascal-compat-oop-find-boundary' }
if ($OopFlagsAliasOnly) { $stageName = 'pascal-compat-oop-flags-alias' }
if ($BindReuseOnly) { $stageName = 'pascal-compat-bind-reuse' }
if ($BindOrderOnly) { $stageName = 'pascal-compat-bind-order' }
if ($BindTailOnly) { $stageName = 'pascal-compat-bind-tail' }
if ($BindRemoveOnly) { $stageName = 'pascal-compat-bind-remove' }
if ($BindZeroRemoveOnly) { $stageName = 'pascal-compat-bind-zero-remove' }
if ($BindFitOnly) { $stageName = 'pascal-compat-bind-fit' }
if ($BindRepeatOnly) { $stageName = 'pascal-compat-bind-repeat' }
if ($BindWindowOnly) { $stageName = 'pascal-compat-bind-window' }
if ($BindWindowLifetimeOnly) { $stageName = 'pascal-compat-bind-window-lifetime' }
if ($BindWorldUnloadOnly) { $stageName = 'pascal-compat-bind-world-unload' }
if ($BindWorldUnloadMultiOnly) { $stageName = 'pascal-compat-bind-world-unload-multi' }
if ($BindSelectorAliasOnly) { $stageName = 'pascal-compat-bind-selector-alias' }
if ($StatRemoveOnly) { $stageName = 'pascal-compat-stat-remove' }
if ($StatMoveOnly) { $stageName = 'pascal-compat-stat-move' }
if ($StatHeapGrowthOnly) { $stageName = 'pascal-compat-stat-heap-growth' }
if ($StatAddOomOnly) { $stageName = 'pascal-compat-stat-add-oom' }
if ($StatAdjacentFreeOnly) { $stageName = 'pascal-compat-stat-adjacent-free' }
if ($BoardPrepareOnly) { $stageName = 'pascal-compat-board-prepare' }
if ($BoardZeroAliasOnly) { $stageName = 'pascal-compat-board-zero-alias' }
if ($NegativeZeroAliasOnly) { $stageName = 'pascal-compat-negative-zero-alias' }
if ($NegativeNonNullAliasOnly) { $stageName = 'pascal-compat-negative-nonnull-alias' }
if ($ForwardZeroAliasOnly) { $stageName = 'pascal-compat-forward-zero-alias' }
if ($ForwardNonNullAliasOnly) { $stageName = 'pascal-compat-forward-nonnull-alias' }
if ($SelfZeroAliasOnly) { $stageName = 'pascal-compat-self-zero-alias' }
if ($SelfNonNullAliasOnly) { $stageName = 'pascal-compat-self-nonnull-alias' }
if ($EditorClearBoardOnly) { $stageName = 'pascal-compat-editor-clear' }
if ($EditorBoardSelectOnly) { $stageName = 'pascal-compat-editor-board-select' }
if ($EditorStatSettingsOnly) { $stageName = 'pascal-compat-editor-stat-settings' }
if ($WorldCreateEditorDefaultsOnly) { $stageName = 'pascal-compat-world-create-editor-defaults' }
if ($EditorStatDirectionOnly) { $stageName = 'pascal-compat-editor-stat-direction' }
if ($EditorStatBoardOnly) { $stageName = 'pascal-compat-editor-stat-board' }
if ($EditorStatTextOnly) { $stageName = 'pascal-compat-editor-stat-text' }
if ($EditorStatTextBranchesOnly) { $stageName = 'pascal-compat-editor-stat-text-branches' }
if ($EditorBoardNameOnly) { $stageName = 'pascal-compat-editor-board-name' }
if ($TextWindowFileOnly) { $stageName = 'pascal-compat-text-window-files' }
if ($TextWindowTruncatedHeaderOnly) { $stageName = 'pascal-compat-text-window-truncated-header' }
if ($TextWindowTruncatedRecordOnly) { $stageName = 'pascal-compat-text-window-truncated-record' }
if ($TextWindowOffsetPastEofOnly) { $stageName = 'pascal-compat-text-window-offset-eof' }
if ($TextWindowOffsetAtEofOnly) { $stageName = 'pascal-compat-text-window-offset-at-eof' }
if ($IntegratedF03Only) { $stageName = 'pascal-compat-integrated-f03' }
if ($GamePromptEndPlayOnly) { $stageName = 'pascal-compat-gameprompt-end-play' }
if ($ElementMoveOnly) { $stageName = 'pascal-compat-element-move' }
if ($TigerTickOnly) { $stageName = 'pascal-compat-tiger-tick' }
if ($SlimeTickOnly) { $stageName = 'pascal-compat-slime-tick' }
if ($ScrollTickOnly) { $stageName = 'pascal-compat-scroll-tick' }
if ($TransitionCellsOnly) { $stageName = 'pascal-compat-transition-cells' }
$stageRoot = [IO.Path]::GetFullPath((Join-Path $buildRoot $stageName))
$buildPrefix = $buildRoot.TrimEnd('\') + '\'
if (-not $stageRoot.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to use a Pascal staging directory outside the workspace build folder: $stageRoot"
}
if (Test-Path -LiteralPath $stageRoot) {
    $resolvedStage = (Resolve-Path -LiteralPath $stageRoot).Path
    if (-not $resolvedStage.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to replace a Pascal staging path outside the workspace build folder: $resolvedStage"
    }
    Remove-Item -LiteralPath $resolvedStage -Recurse -Force
}

$sourceRoot = Join-Path $repoRoot 'third_party\reconstruction-of-zzt'
$stageBin = Join-Path $stageRoot 'BIN'
$stageSource = Join-Path $stageRoot 'SRC'
New-Item -ItemType Directory -Force -Path $stageBin, $stageSource | Out-Null
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $stageRoot
Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $stageRoot
Copy-Item -Path (Join-Path $sourceRoot 'SRC\*') -Destination $stageSource -Recurse -Force

$applyPlayerMoveSoundHook = $PlayerMoveSoundOnly
if ($applyPlayerMoveSoundHook) {
	$stagedElementsPath = Join-Path $stageSource 'ELEMENTS.PAS'
	$stagedElements = [IO.File]::ReadAllText($stagedElementsPath)
	$elementsInterfaceAnchor = 'uses GameVars;'
	$elementsInterfaceHook = @'
	var
		PlayerMoveProbeEnabled: boolean;
		PlayerMoveProbeCallCount: integer;
		PlayerMoveProbeKind: array[1..2] of integer;
		PlayerMoveProbeValue: array[1..2] of integer;
	procedure PlayerMoveProbeReset;
'@
	$elementsImplementationAnchor = 'uses Crt, Video, Sounds, Input, TxtWind, Editor, Oop, Game;'
	$elementsImplementationHook = @'

procedure PlayerMoveProbeReset;
begin
	PlayerMoveProbeEnabled := true;
	PlayerMoveProbeCallCount := 0;
	PlayerMoveProbeKind[1] := 0;
	PlayerMoveProbeKind[2] := 0;
	PlayerMoveProbeValue[1] := 0;
	PlayerMoveProbeValue[2] := 0;
end;

procedure PlayerMoveProbeTone(frequency: word);
begin
	if PlayerMoveProbeEnabled then begin
		PlayerMoveProbeCallCount := PlayerMoveProbeCallCount + 1;
		if PlayerMoveProbeCallCount <= 2 then begin
			PlayerMoveProbeKind[PlayerMoveProbeCallCount] := 1;
			PlayerMoveProbeValue[PlayerMoveProbeCallCount] := frequency;
		end;
	end else
		Sound(frequency);
end;

procedure PlayerMoveProbeStop;
begin
	if PlayerMoveProbeEnabled then begin
		PlayerMoveProbeCallCount := PlayerMoveProbeCallCount + 1;
		if PlayerMoveProbeCallCount <= 2 then begin
			PlayerMoveProbeKind[PlayerMoveProbeCallCount] := 2;
			PlayerMoveProbeValue[PlayerMoveProbeCallCount] := 0;
		end;
	end else
		NoSound;
end;
'@
	$soundCallCount = [regex]::Matches($stagedElements, [regex]::Escape('Sound(110);')).Count
	$noSoundCallCount = [regex]::Matches($stagedElements, [regex]::Escape('NoSound;')).Count
	if (-not $stagedElements.Contains($elementsInterfaceAnchor) -or
	    -not $stagedElements.Contains($elementsImplementationAnchor) -or
	    $soundCallCount -ne 1 -or $noSoundCallCount -ne 2) {
	    throw "Could not locate the three PlayerTick speaker-output call sites in staged ELEMENTS.PAS (Sound=$soundCallCount, NoSound=$noSoundCallCount)."
	}
	$stagedElements = $stagedElements.Replace('Sound(110);', 'PlayerMoveProbeTone(110);')
	$stagedElements = $stagedElements.Replace('NoSound;', 'PlayerMoveProbeStop;')
	$stagedElements = $stagedElements.Replace($elementsInterfaceAnchor, $elementsInterfaceAnchor + "`r`n" + $elementsInterfaceHook.TrimEnd())
	$stagedElements = $stagedElements.Replace($elementsImplementationAnchor, $elementsImplementationAnchor + $elementsImplementationHook)
	[IO.File]::WriteAllText($stagedElementsPath, $stagedElements, [Text.UTF8Encoding]::new($false))
}

Copy-Item -LiteralPath (Join-Path $sourceRoot 'RES\DEMO.ZZT') -Destination $stageRoot
$demoBytes = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'DEMO.ZZT'))
if ($demoBytes.Length -lt 514) { throw 'DEMO.ZZT is too short to stage a title-only load fixture.' }
$declaredBoardCount = [BitConverter]::ToInt16($demoBytes, 2)
$firstBoardLength = [BitConverter]::ToUInt16($demoBytes, 512)
$titleOnlyLength = 514 + $firstBoardLength
if ($declaredBoardCount -le 0 -or $titleOnlyLength -ge $demoBytes.Length) {
    throw 'DEMO.ZZT does not contain a multi-board prefix suitable for the title-only load probe.'
}
$titleOnlyBytes = New-Object byte[] $titleOnlyLength
[Array]::Copy($demoBytes, $titleOnlyBytes, $titleOnlyLength)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'TITLE.ZZT'), $titleOnlyBytes)
$fullLoadBytes = New-Object byte[] $titleOnlyLength
[Array]::Copy($titleOnlyBytes, $fullLoadBytes, $titleOnlyLength)
# Keep the current board on the complete first record so the Pascal probe tests
# unchecked reads of missing trailing board records without opening stale data.
$fullLoadBytes[17] = 0
$fullLoadBytes[18] = 0
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'FULLFILE.ZZT'), $fullLoadBytes)
$partialPayloadBytes = New-Object byte[] ($titleOnlyLength + 2 + 4)
[Array]::Copy($fullLoadBytes, $partialPayloadBytes, $titleOnlyLength)
$partialBoardLengthPos = $titleOnlyLength
$partialPayloadBytes[$partialBoardLengthPos] = 16
$partialPayloadBytes[$partialBoardLengthPos + 1] = 0
$partialPayloadBytes[$partialBoardLengthPos + 2] = 0x11
$partialPayloadBytes[$partialBoardLengthPos + 3] = 0x22
$partialPayloadBytes[$partialBoardLengthPos + 4] = 0x33
$partialPayloadBytes[$partialBoardLengthPos + 5] = 0x44
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'PARTIAL.ZZT'), $partialPayloadBytes)
$partialLengthBytes = New-Object byte[] ($titleOnlyLength + 1)
[Array]::Copy($fullLoadBytes, $partialLengthBytes, $titleOnlyLength)
$partialLengthBytes[$titleOnlyLength] = 16
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'PARTLEN.ZZT'), $partialLengthBytes)
$unsignedLengthBytes = New-Object byte[] (514 + 65535)
[Array]::Copy($demoBytes, $unsignedLengthBytes, 514 + $firstBoardLength)
$unsignedLengthBytes[2] = 0
$unsignedLengthBytes[3] = 0
$unsignedLengthBytes[17] = 0
$unsignedLengthBytes[18] = 0
$unsignedLengthBytes[512] = 0xFF
$unsignedLengthBytes[513] = 0xFF
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'NEGLEN.ZZT'), $unsignedLengthBytes)
$unsignedBrdBytes = New-Object byte[] (2 + 65535)
$unsignedBrdBytes[0] = 0xFF
$unsignedBrdBytes[1] = 0xFF
[Array]::Copy($demoBytes, 514, $unsignedBrdBytes, 2, $firstBoardLength)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'NEGBRD.BRD'), $unsignedBrdBytes)

# Expose the otherwise-private short-string input buffer only in this isolated
# verification copy so a Pascal probe can seed it without changing runtime logic.
$stagedInputPath = Join-Path $stageSource 'INPUT.PAS'
$stagedInput = [IO.File]::ReadAllText($stagedInputPath)
$interfaceAnchor = "`t`tInputLastDeltaX, InputLastDeltaY: integer;"
$implementationAnchor = 'function InputInitMouse: boolean;'
$inputBufferAnchor = "`tInputKeyBuffer: string;"
if (-not $stagedInput.Contains($interfaceAnchor) -or -not $stagedInput.Contains($implementationAnchor) -or
    -not $stagedInput.Contains($inputBufferAnchor)) {
    throw 'Could not locate the Input unit probe insertion points.'
}
$stagedInput = $stagedInput.Replace(
    $interfaceAnchor,
    $interfaceAnchor + "`r`n`t`tprocedure InputProbeSetKeyBuffer(buffer: string);`r`n`t`tprocedure InputProbeSetReadKeys(keys: string);`r`n`t`tfunction InputProbeGetKeyBuffer: string;`r`n`t`tfunction InputProbeGetReadKeys: string;`r`n`t`tprocedure InputProbeArmFollowupEscape;`r`n`t`tfunction InputProbeTakeFollowupEscape: boolean;"
)
$probeHelper = @'
procedure InputProbeSetKeyBuffer(buffer: string);
begin
	InputKeyBuffer := buffer;
end;

function InputProbeGetKeyBuffer: string;
begin
	InputProbeGetKeyBuffer := InputKeyBuffer;
end;

procedure InputProbeSetReadKeys(keys: string);
begin
	InputProbeReadKeys := keys;
end;

function InputProbeGetReadKeys: string;
begin
	InputProbeGetReadKeys := InputProbeReadKeys;
end;

procedure InputProbeArmFollowupEscape;
begin
	InputProbeFollowupEscapeArmed := true;
end;

function InputProbeTakeFollowupEscape: boolean;
begin
	InputProbeTakeFollowupEscape := InputProbeFollowupEscapeArmed;
	InputProbeFollowupEscapeArmed := false;
end;

'@
$stagedInput = $stagedInput.Replace(
    $inputBufferAnchor,
    $inputBufferAnchor + "`r`n`tInputProbeReadKeys: string[50];`r`n`tInputProbeFollowupEscapeArmed: boolean;"
)
$stagedInput = $stagedInput.Replace($implementationAnchor, $probeHelper + $implementationAnchor)
$waitKeyPattern = '(?s)procedure InputReadWaitKey;\r?\n\s*begin\r?\n\s*repeat\r?\n\s*InputUpdate\r?\n\s*until InputKeyPressed <> #0;\r?\n\s*end;'
if (-not [regex]::IsMatch($stagedInput, $waitKeyPattern)) {
    throw 'Could not locate the InputReadWaitKey implementation for staged prompt-key injection.'
}
$waitKeyReplacement = @'
procedure InputReadWaitKey;
	begin
		if Length(InputProbeReadKeys) <> 0 then begin
			InputKeyBuffer := InputProbeReadKeys[1];
			if Length(InputProbeReadKeys) = 1 then
				InputProbeReadKeys := ''
			else
				InputProbeReadKeys := Copy(InputProbeReadKeys, 2, Length(InputProbeReadKeys) - 1);
		end;
		repeat
			InputUpdate
		until InputKeyPressed <> #0;
	end;
'@
$stagedInput = ([regex]::new($waitKeyPattern)).Replace($stagedInput, $waitKeyReplacement, 1)
$stagedInputWithoutNormalizedTape = $stagedInput
[IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))

$stagedOopPath = Join-Path $stageSource 'OOP.PAS'
$stagedOop = [IO.File]::ReadAllText($stagedOopPath)
$oopInterfaceAnchor = 'procedure OopExecute(statId: integer; var position: integer; name: TString50);'
$oopImplementationAnchor = 'procedure OopSkipLine(statId: integer; var position: integer);'
$oopInterfaceIndex = $stagedOop.IndexOf($oopInterfaceAnchor, [StringComparison]::Ordinal)
if ($oopInterfaceIndex -lt 0 -or -not $stagedOop.Contains($oopImplementationAnchor)) {
    throw 'Could not locate the OOP parser probe insertion points.'
}
$oopProbeDeclarations = "`r`n`tprocedure OopProbeReadWord(statId: integer; var position: integer);`r`n`tprocedure OopProbeReadValue(statId: integer; var position: integer);`r`n`tfunction OopProbeReadLineToEnd(statId: integer; var position: integer): string;"
$stagedOop = $stagedOop.Insert($oopInterfaceIndex + $oopInterfaceAnchor.Length, $oopProbeDeclarations)
$oopProbeWrappers = @'
procedure OopProbeReadWord(statId: integer; var position: integer);
begin
	OopReadWord(statId, position);
end;

procedure OopProbeReadValue(statId: integer; var position: integer);
begin
	OopReadValue(statId, position);
end;

function OopProbeReadLineToEnd(statId: integer; var position: integer): string;
begin
	OopProbeReadLineToEnd := OopReadLineToEnd(statId, position);
end;

'@
$oopSendImplementationAnchor = 'function OopSend(statId: integer; sendLabel: string; ignoreLock: boolean): boolean;'
$oopSendImplementationIndex = $stagedOop.LastIndexOf($oopSendImplementationAnchor, [StringComparison]::Ordinal)
if ($oopSendImplementationIndex -lt 0) {
    throw 'Could not locate the OOP line-reader probe implementation insertion point.'
}
$stagedOop = $stagedOop.Insert($oopSendImplementationIndex, $oopProbeWrappers)
[IO.File]::WriteAllText($stagedOopPath, $stagedOop, [Text.UTF8Encoding]::new($false))

function Set-ScrollPascalUnitHooks {
    # The Scroll text-window probe uses a deterministic virtual CGA framebuffer.
    # Its staged VideoMove models the original row copy and captures restored
    # cells, without touching host VGA memory or changing reference game logic.
    $stagedVideoPath = Join-Path $stageSource 'VIDEO.PAS'
    $stagedVideo = [IO.File]::ReadAllText($stagedVideoPath)
    $videoVarAnchor = "`t`tVideoWriteText: TVideoWriteTextProc;"
    $videoVarAddition = $videoVarAnchor + "`r`n`t`tVideoProbeEnabled: boolean;`r`n`t`tVideoProbeScreen: array[0 .. 3999] of byte;"
    if (-not $stagedVideo.Contains($videoVarAnchor)) {
        throw 'Could not locate the Video interface insertion points for virtual framebuffer hooks.'
    }
    $stagedVideo = $stagedVideo.Replace($videoVarAnchor, $videoVarAddition)
    $videoMoveAnchor = 'procedure VideoMove(x, y, chars: integer; data: pointer; toVideo: boolean);'
    $videoMoveStart = $stagedVideo.LastIndexOf($videoMoveAnchor, [StringComparison]::Ordinal)
    if ($videoMoveStart -lt 0) { throw 'Could not locate the Video unit VideoMove implementation for the Scroll probe.' }
    $videoMoveEnd = $stagedVideo.IndexOf('end;', $videoMoveStart, [StringComparison]::Ordinal)
    if ($videoMoveEnd -lt 0) { throw 'Could not locate the end of the Video unit VideoMove implementation.' }
    $videoMoveBody = $stagedVideo.Substring($videoMoveStart, $videoMoveEnd + 4 - $videoMoveStart)
    if (-not $videoMoveBody.Contains('VideoWriteTextCO80(0, 0, 0, ')) {
        throw 'The VideoMove implementation did not match the Scroll probe staging assumption.'
    }
    $videoMoveStub = @'
procedure VideoMove(x, y, chars: integer; data: pointer; toVideo: boolean);
var
  offset, i: integer;
  probeLine: TVideoLine;
begin
  if not VideoProbeEnabled then
    exit;
  if (x < 0) or (y < 0) or (x + chars > 80) or (y >= 25) then
    exit;
  offset := (y * 80 + x) * 2;
  if toVideo then begin
    Move(data^, VideoProbeScreen[offset], chars * 2);
    for i := 0 to chars - 1 do begin
      probeLine := '';
      probeLine := probeLine + Chr(VideoProbeScreen[offset + i * 2]);
      VideoWriteText(x + i, y, VideoProbeScreen[offset + i * 2 + 1], probeLine);
    end;
  end else
    Move(VideoProbeScreen[offset], data^, chars * 2);
end;
'@
    $videoNewline = if ($stagedVideo.Contains("`r`n")) { "`r`n" } else { "`n" }
    $videoMoveStub = $videoMoveStub -replace '\r?\n', $videoNewline
    $stagedVideo = $stagedVideo.Substring(0, $videoMoveStart) + $videoMoveStub + $stagedVideo.Substring($videoMoveEnd + 4)
    $videoMoveInitAnchor = "`tVideoBorderColor := 0;"
    if (-not $stagedVideo.Contains($videoMoveInitAnchor)) { throw 'Could not locate the Video unit probe default initialization point.' }
    $stagedVideo = $stagedVideo.Replace($videoMoveInitAnchor,
        $videoMoveInitAnchor + "`r`n`tVideoProbeEnabled := false;")
    [IO.File]::WriteAllText($stagedVideoPath, $stagedVideo, [Text.UTF8Encoding]::new($false))

    # Close the modal window after the original draw routines render its title
    # and body; this avoids a real DOS keyboard wait without changing the OOP path.
    $stagedTxtWindPath = Join-Path $stageSource 'TXTWIND.PAS'
    $stagedTxtWind = [IO.File]::ReadAllText($stagedTxtWindPath)
    $newline = if ($stagedTxtWind.Contains("`r`n")) { "`r`n" } else { "`n" }
    $textWindowFlagAnchor = "`t`tTextWindowRejected: boolean;"
    $textWindowSelectAnchor = 'procedure TextWindowSelect(var state: TTextWindowState; hyperlinkAsSelect, viewingFile: boolean);'
    if (-not $stagedTxtWind.Contains($textWindowFlagAnchor) -or
        -not $stagedTxtWind.Contains($textWindowSelectAnchor)) {
        throw 'Could not locate the text-window selection probe insertion points.'
    }
    $stagedTxtWind = $stagedTxtWind.Replace(
        $textWindowFlagAnchor,
        $textWindowFlagAnchor + $newline + "`t`tTextWindowProbeAutoEscape: boolean;"
    )
    $textWindowSelectStart = $stagedTxtWind.LastIndexOf($textWindowSelectAnchor, [StringComparison]::Ordinal)
    $textWindowDrawCall = 'TextWindowDraw(state, false, viewingFile);'
    $textWindowDrawIndex = $stagedTxtWind.IndexOf($textWindowDrawCall, $textWindowSelectStart, [StringComparison]::Ordinal)
    if ($textWindowDrawIndex -lt 0) { throw 'Could not locate the initial TextWindowSelect draw call.' }
    $textWindowDrawEnd = $textWindowDrawIndex + $textWindowDrawCall.Length
    $autoEscapeShim = $newline + "`t`t`tif TextWindowProbeAutoEscape then begin" + $newline +
        "`t`t`t`tInputKeyPressed := KEY_ESCAPE;" + $newline +
        "`t`t`t`tTextWindowRejected := true;" + $newline +
        "`t`t`t`tExit;" + $newline +
        "`t`t`tend;"
    $stagedTxtWind = $stagedTxtWind.Insert($textWindowDrawEnd, $autoEscapeShim)
    [IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))
}

function Set-TextWindowLabelPascalHooks {
    # Reuse the Scroll probe's deterministic virtual framebuffer. The input
    # sequence is injected only after the original InputUpdate routine runs.
    Set-ScrollPascalUnitHooks
    $stagedTxtWindPath = Join-Path $stageSource 'TXTWIND.PAS'
    $stagedTxtWind = [IO.File]::ReadAllText($stagedTxtWindPath)
    $newline = if ($stagedTxtWind.Contains("`r`n")) { "`r`n" } else { "`n" }
    $textWindowFlagAnchor = "`t`tTextWindowRejected: boolean;"
    $textWindowSelectAnchor = 'procedure TextWindowSelect(var state: TTextWindowState; hyperlinkAsSelect, viewingFile: boolean);'
    if (-not $stagedTxtWind.Contains($textWindowFlagAnchor) -or
        -not $stagedTxtWind.Contains($textWindowSelectAnchor)) {
        throw 'Could not locate the text-window label probe insertion points.'
    }
    $inputVars = $textWindowFlagAnchor + $newline +
        "`t`tTextWindowProbeInputEnabled: boolean;" + $newline +
        "`t`tTextWindowProbeInputStep: integer;"
    $stagedTxtWind = $stagedTxtWind.Replace($textWindowFlagAnchor, $inputVars)

    $textWindowSelectStart = $stagedTxtWind.LastIndexOf($textWindowSelectAnchor, [StringComparison]::Ordinal)
    $inputUpdateCall = 'InputUpdate;'
    $inputUpdateIndex = $stagedTxtWind.IndexOf($inputUpdateCall, $textWindowSelectStart, [StringComparison]::Ordinal)
    if ($inputUpdateIndex -lt 0) { throw 'Could not locate TextWindowSelect input polling for the label probe.' }
    $inputUpdateEnd = $inputUpdateIndex + $inputUpdateCall.Length
    $inputShim = $newline + "`t`t`t`tif TextWindowProbeInputEnabled and (TextWindowProbeInputStep < 2) then begin" + $newline +
        "`t`t`t`t`tInputDeltaX := 0;" + $newline +
        "`t`t`t`t`tInputDeltaY := 0;" + $newline +
        "`t`t`t`t`tInputShiftPressed := false;" + $newline +
        "`t`t`t`t`tInputJoystickMoved := false;" + $newline +
        "`t`t`t`t`tif TextWindowProbeInputStep = 0 then" + $newline +
        "`t`t`t`t`t`tInputKeyPressed := KEY_ENTER" + $newline +
        "`t`t`t`t`telse" + $newline +
        "`t`t`t`t`t`tInputKeyPressed := KEY_ESCAPE;" + $newline +
        "`t`t`t`t`tTextWindowProbeInputStep := TextWindowProbeInputStep + 1;" + $newline +
        "`t`t`t`tend;"
    $stagedTxtWind = $stagedTxtWind.Insert($inputUpdateEnd, $inputShim)
    [IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))
}

function Set-TextWindowModalPascalHooks {
    # Reuse the deterministic virtual screen and Enter/Escape tape. The probe
    # exercises original open/select/close routines, with only animation waits
    # omitted because elapsed DOS wall time is not part of this cell comparison.
    Set-TextWindowLabelPascalHooks
    $stagedTxtWindPath = Join-Path $stageSource 'TXTWIND.PAS'
    $stagedTxtWind = [IO.File]::ReadAllText($stagedTxtWindPath)
    $openDelay = 'Delay(TEXT_WINDOW_ANIM_SPEED);'
    $closeDelay = 'Delay(TEXT_WINDOW_ANIM_SPEED * 3 div 4);'
    if (-not $stagedTxtWind.Contains($openDelay) -or -not $stagedTxtWind.Contains($closeDelay)) {
        throw 'Could not locate the Pascal text-window animation waits for the modal probe.'
    }
    $stagedTxtWind = $stagedTxtWind.Replace($openDelay, '{ WNMODAL omits wall-clock animation wait }')
    $stagedTxtWind = $stagedTxtWind.Replace($closeDelay, '{ WNMODAL omits wall-clock animation wait }')
    [IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))
}

function Set-GameDebugPromptInputHook {
    # Replace only the PromptString keyboard wait with a fixed test command.
    # GameDebugPrompt and every command mutation remain original Pascal source.
    $stagedGamePath = Join-Path $stageSource 'GAME.PAS'
    $stagedGame = [IO.File]::ReadAllText($stagedGamePath)
    $newline = if ($stagedGame.Contains("`r`n")) { "`r`n" } else { "`n" }
    $interfaceAnchor = 'procedure GameDebugPrompt;'
    $interfaceIndex = $stagedGame.IndexOf($interfaceAnchor, [StringComparison]::Ordinal)
    if ($interfaceIndex -lt 0) { throw 'Could not find the GameDebugPrompt interface declaration.' }
    $interfaceInsert = $interfaceIndex + $interfaceAnchor.Length
    $stagedGame = $stagedGame.Insert($interfaceInsert, $newline + "`tprocedure GameDebugPromptSetProbeInput(input: TString50);")

    $usesAnchor = 'uses Dos, Crt, Video, Sounds, Input, Elements, Editor, Oop;'
    $implementationHook = @'
var
  GameDebugProbeInput: TString50;
  GameDebugProbeInputEnabled: boolean;

procedure GameDebugPromptSetProbeInput(input: TString50);
begin
  GameDebugProbeInput := input;
  GameDebugProbeInputEnabled := true;
end;
'@
    $implementationHook = $implementationHook -replace '\r?\n', $newline
    if (-not $stagedGame.Contains($usesAnchor)) { throw 'Could not find the Game implementation uses clause.' }
    $stagedGame = $stagedGame.Replace($usesAnchor, $usesAnchor + $newline + $implementationHook)

    $promptAnchor = 'procedure PromptString(x, y, arrowColor, color, width: integer; mode: byte; var buffer: TString50);'
    $promptImplementation = $stagedGame.LastIndexOf($promptAnchor, [StringComparison]::Ordinal)
    if ($promptImplementation -lt 0) { throw 'Could not find the PromptString implementation.' }
    $promptBegin = $stagedGame.IndexOf('begin', $promptImplementation, [StringComparison]::Ordinal)
    if ($promptBegin -lt 0) { throw 'Could not find the PromptString implementation body.' }
    $promptHook = @'
if GameDebugProbeInputEnabled then begin
  buffer := GameDebugProbeInput;
  GameDebugProbeInputEnabled := false;
  Exit;
end;
'@
    $promptHook = $promptHook -replace '\r?\n', $newline
    $stagedGame = $stagedGame.Insert($promptBegin + 5, $newline + $promptHook)
    [IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))
}

function Set-TitleRestoreEscapeInputHook {
    $stagedTxtWindPath = Join-Path $stageSource 'TXTWIND.PAS'
    $stagedTxtWind = [IO.File]::ReadAllText($stagedTxtWindPath)
    $newline = if ($stagedTxtWind.Contains("`r`n")) { "`r`n" } else { "`n" }
    $textWindowFlagAnchor = "`t`tTextWindowRejected: boolean;"
    $textWindowSelectAnchor = 'procedure TextWindowSelect(var state: TTextWindowState; hyperlinkAsSelect, viewingFile: boolean);'
    if (-not $stagedTxtWind.Contains($textWindowFlagAnchor) -or
        -not $stagedTxtWind.Contains($textWindowSelectAnchor)) {
        throw 'Could not locate title restore selector input staging points.'
    }
    $stagedTxtWind = $stagedTxtWind.Replace(
        $textWindowFlagAnchor,
        $textWindowFlagAnchor + $newline + "`t`tTextWindowProbeInjectEscape: boolean;"
    )
    $textWindowSelectStart = $stagedTxtWind.LastIndexOf($textWindowSelectAnchor, [StringComparison]::Ordinal)
    $textWindowDrawCall = 'TextWindowDraw(state, false, viewingFile);'
    $textWindowDrawIndex = $stagedTxtWind.IndexOf($textWindowDrawCall, $textWindowSelectStart, [StringComparison]::Ordinal)
    if ($textWindowDrawIndex -lt 0) { throw 'Could not locate title restore selector draw call.' }
    $textWindowDrawEnd = $textWindowDrawIndex + $textWindowDrawCall.Length
    $inputUpdateCall = 'InputUpdate;'
    $inputUpdateIndex = $stagedTxtWind.IndexOf($inputUpdateCall, $textWindowDrawEnd, [StringComparison]::Ordinal)
    if ($inputUpdateIndex -lt 0) { throw 'Could not locate title restore selector input poll.' }
    $inputUpdateEnd = $inputUpdateIndex + $inputUpdateCall.Length
    $selectorEscapeShim = $newline + "`t`t`tif TextWindowProbeInjectEscape then begin" + $newline +
        "`t`t`t`tTextWindowProbeInjectEscape := false;" + $newline +
        "`t`t`t`tInputKeyPressed := KEY_ESCAPE;" + $newline +
        "`t`t`tend;"
    $stagedTxtWind = $stagedTxtWind.Insert($inputUpdateEnd, $selectorEscapeShim)
    [IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))
}

$probeFiles = @(
    @{ Source = 'VALPROBE.PAS'; DosName = 'VALPROBE.PAS'; Program = 'VALPROBE'; CompileFlags = '/B /EBIN' },
    @{ Source = 'RNGVEC.PAS'; DosName = 'RNGVEC.PAS'; Program = 'RNGVEC'; CompileFlags = '/B /EBIN' },
    @{ Source = 'RANDTIM.PAS'; DosName = 'RANDTIM.PAS'; Program = 'RANDTIM'; CompileFlags = '/B /EBIN' },
    @{ Source = 'INPUTBUF.PAS'; DosName = 'INPUTBUF.PAS'; Program = 'INPUTBUF'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ELDEFPRB.PAS'; DosName = 'ELDEFPRB.PAS'; Program = 'ELDEFPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ELMODE.PAS'; DosName = 'ELMODE.PAS'; Program = 'ELMODE'; CompileFlags = '/B /EBIN /UBIN /ISRC /USRC' },
    @{ Source = 'DEFCB.PAS'; DosName = 'DEFCB.PAS'; Program = 'DEFCB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'WORLDSAV.PAS'; DosName = 'WORLDSAV.PAS'; Program = 'WORLDSAV'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PLRTORCH.PAS'; DosName = 'PLRTORCH.PAS'; Program = 'PLRTORCH'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PLAYERST.PAS'; DosName = 'PLAYERST.PAS'; Program = 'PLAYERST'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PLAYERBR.PAS'; DosName = 'PLAYERBR.PAS'; Program = 'PLAYERBR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PLAYERMV.PAS'; DosName = 'PLAYERMV.PAS'; Program = 'PLAYERMV'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PLAYERKEY.PAS'; DosName = 'PLAYERKY.PAS'; Program = 'PLAYERKY'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PAUSERR.PAS'; DosName = 'PAUSERR.PAS'; Program = 'PAUSERR'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'PAUSEMV.PAS'; DosName = 'PAUSEMV.PAS'; Program = 'PAUSEMV'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ZEROSPD.PAS'; DosName = 'ZEROSPD.PAS'; Program = 'ZEROSPD'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'PLAYERDE.PAS'; DosName = 'PLAYERDE.PAS'; Program = 'PLAYERDE'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BEARPROBE.PAS'; DosName = 'BEARPROB.PAS'; Program = 'BEARPROB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'MONPRB.PAS'; DosName = 'MONPRB.PAS'; Program = 'MONPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SHARKPRB.PAS'; DosName = 'SHARKPRB.PAS'; Program = 'SHARKPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'LIONPRB.PAS'; DosName = 'LIONPRB.PAS'; Program = 'LIONPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'RUFFPRB.PAS'; DosName = 'RUFFPRB.PAS'; Program = 'RUFFPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'STARPRB.PAS'; DosName = 'STARPRB.PAS'; Program = 'STARPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'STARBPRB.PAS'; DosName = 'STARBPRB.PAS'; Program = 'STARBPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'TIGRPRB.PAS'; DosName = 'TIGRPRB.PAS'; Program = 'TIGRPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'CENTIPR.PAS'; DosName = 'CENTIPR.PAS'; Program = 'CENTIPR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'CENTIRNG.PAS'; DosName = 'CENTIRNG.PAS'; Program = 'CENTIRNG'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DRAWRNG.PAS'; DosName = 'DRAWRNG.PAS'; Program = 'DRAWRNG'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'TRNDRAW.PAS'; DosName = 'TRNDRAW.PAS'; Program = 'TRNDRAW'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'DRAWSTAR.PAS'; DosName = 'DRAWSTAR.PAS'; Program = 'DRAWSTAR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DRAWBRK.PAS'; DosName = 'DRAWBRK.PAS'; Program = 'DRAWBRK'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DRAWPH2.PAS'; DosName = 'DRAWPH2.PAS'; Program = 'DRAWPH2'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DRAWPH2F.PAS'; DosName = 'DRAWPH2F.PAS'; Program = 'DRAWPH2F'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DRUMRNG.PAS'; DosName = 'DRUMRNG.PAS'; Program = 'DRUMRNG'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'REGMSG.PAS'; DosName = 'REGMSG.PAS'; Program = 'REGMSG'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'DRAWPRB.PAS'; DosName = 'DRAWPRB.PAS'; Program = 'DRAWPRB'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'TILEOUT.PAS'; DosName = 'TILEOUT.PAS'; Program = 'TILEOUT'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'BORDRPR.PAS'; DosName = 'BORDRPR.PAS'; Program = 'BORDRPR'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'MSGTIK.PAS'; DosName = 'MSGTIK.PAS'; Program = 'MSGTIK'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'PUSHDUP.PAS'; DosName = 'PUSHDUP.PAS'; Program = 'PUSHDUP'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'DOORPRB.PAS'; DosName = 'DOORPRB.PAS'; Program = 'DOORPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ITEMPRB.PAS'; DosName = 'ITEMPRB.PAS'; Program = 'ITEMPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ITEMDIF.PAS'; DosName = 'ITEMDIF.PAS'; Program = 'ITEMDIF'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ITEMMSG.PAS'; DosName = 'ITEMMSG.PAS'; Program = 'ITEMMSG'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ENERGYPR.PAS'; DosName = 'ENERGYPR.PAS'; Program = 'ENERGYPR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'TORCHPR.PAS'; DosName = 'TORCHPR.PAS'; Program = 'TORCHPR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOMBPRB.PAS'; DosName = 'BOMBPRB.PAS'; Program = 'BOMBPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'TERRAIN.PAS'; DosName = 'TERRAIN.PAS'; Program = 'TERRAIN'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'DAMAGE.PAS'; DosName = 'DAMAGE.PAS'; Program = 'DAMAGE'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PASSAGE.PAS'; DosName = 'PASSAGE.PAS'; Program = 'PASSAGE'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOARDENT.PAS'; DosName = 'BOARDENT.PAS'; Program = 'BOARDENT'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOARDIN.PAS'; DosName = 'BOARDIN.PAS'; Program = 'BOARDIN'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOARDENC.PAS'; DosName = 'BOARDENC.PAS'; Program = 'BOARDENC'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BRDALI.PAS'; DosName = 'BRDALI.PAS'; Program = 'BRDALI'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ZCLSALI.PAS'; DosName = 'ZCLSALI.PAS'; Program = 'ZCLSALI'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'ZNEGZERO.PAS'; DosName = 'ZNEGZERO.PAS'; Program = 'ZNEGZERO'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'NNEGZERO.PAS'; DosName = 'NNEGZERO.PAS'; Program = 'NNEGZERO'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'FWDZERO.PAS'; DosName = 'FWDZERO.PAS'; Program = 'FWDZERO'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'FWDNNIL.PAS'; DosName = 'FWDNNIL.PAS'; Program = 'FWDNNIL'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SELZERO.PAS'; DosName = 'SELZERO.PAS'; Program = 'SELZERO'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SELNNIL.PAS'; DosName = 'SELNNIL.PAS'; Program = 'SELNNIL'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOARDDEC.PAS'; DosName = 'BOARDDEC.PAS'; Program = 'BOARDDEC'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BOARDRLE.PAS'; DosName = 'BOARDRLE.PAS'; Program = 'BOARDRLE'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'WORLDTIT.PAS'; DosName = 'WORLDTIT.PAS'; Program = 'WORLDTIT'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'FULLLOAD.PAS'; DosName = 'FULLLOAD.PAS'; Program = 'FULLLOAD'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SHORTRD.PAS'; DosName = 'SHORTRD.PAS'; Program = 'SHORTRD'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SHORTLEN.PAS'; DosName = 'SHORTLEN.PAS'; Program = 'SHORTLEN'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'NEGLEN.PAS'; DosName = 'NEGLEN.PAS'; Program = 'NEGLEN'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'NEGBRD.PAS'; DosName = 'NEGBRD.PAS'; Program = 'NEGBRD'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'BRDIOPRB.PAS'; DosName = 'BRDIOPRB.PAS'; Program = 'BRDIOPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BLINKPRB.PAS'; DosName = 'BLINKPRB.PAS'; Program = 'BLINKPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SCROLLTK.PAS'; DosName = 'SCROLLTK.PAS'; Program = 'SCROLLTK'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SCROLLTH.PAS'; DosName = 'SCROLLTH.PAS'; Program = 'SCROLLTH'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'SPINGUN.PAS'; DosName = 'SPINGUN.PAS'; Program = 'SPINGUN'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'TRANSPRT.PAS'; DosName = 'TRANSPRT.PAS'; Program = 'TRANSPRT'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'PUSHTCH.PAS'; DosName = 'PUSHTCH.PAS'; Program = 'PUSHTCH'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'BULLETPR.PAS'; DosName = 'BULLETPR.PAS'; Program = 'BULLETPR'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SHOTPRB.PAS'; DosName = 'SHOTPRB.PAS'; Program = 'SHOTPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'BINDPROBE.PAS'; DosName = 'BINDPROB.PAS'; Program = 'BINDPROB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'CONVPRB.PAS'; DosName = 'CONVPRB.PAS'; Program = 'CONVPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'SLIMEPRB.PAS'; DosName = 'SLIMEPRB.PAS'; Program = 'SLIMEPRB'; CompileFlags = '/B /EBIN /ISRC /USRC' },
    @{ Source = 'HISAVPRB.PAS'; DosName = 'HISAVPRB.PAS'; Program = 'HISAVPRB'; CompileFlags = '/B /EBIN /UBIN' },
    @{ Source = 'HILOADPRB.PAS'; DosName = 'HILODPRB.PAS'; Program = 'HILODPRB'; CompileFlags = '/B /EBIN /UBIN' }
)
foreach ($probe in $probeFiles) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $probe.Source) -Destination (Join-Path $stageRoot $probe.DosName)
}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDALIA.PAS') -Destination (Join-Path $stageRoot 'BINDALIA.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDREUS.PAS') -Destination (Join-Path $stageRoot 'BINDREUS.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDORDR.PAS') -Destination (Join-Path $stageRoot 'BINDORDR.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDREM.PAS') -Destination (Join-Path $stageRoot 'BINDREM.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDSIZE.PAS') -Destination (Join-Path $stageRoot 'BINDSIZE.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SOUNDFRQ.PAS') -Destination (Join-Path $stageRoot 'SOUNDFRQ.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDTAIL.PAS') -Destination (Join-Path $stageRoot 'BINDTAIL.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPIFPRB.PAS') -Destination (Join-Path $stageRoot 'OOPIFPRB.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPANYPRB.PAS') -Destination (Join-Path $stageRoot 'OOPANYP.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDSEL.PAS') -Destination (Join-Path $stageRoot 'BINDSEL.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDWIN.PAS') -Destination (Join-Path $stageRoot 'BINDWIN.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIV.PAS') -Destination (Join-Path $stageRoot 'OOPGIV.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIVU.PAS') -Destination (Join-Path $stageRoot 'OOPGIVU.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPCHAR.PAS') -Destination (Join-Path $stageRoot 'OOPCHAR.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPCHARC.PAS') -Destination (Join-Path $stageRoot 'OOPCHARC.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PAUSECE.PAS') -Destination (Join-Path $stageRoot 'PAUSECE.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPPUT.PAS') -Destination (Join-Path $stageRoot 'OOPPUT.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPPUSH.PAS') -Destination (Join-Path $stageRoot 'OOPPUSH.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPBUL.PAS') -Destination (Join-Path $stageRoot 'OOPBUL.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPPLC.PAS') -Destination (Join-Path $stageRoot 'OOPPLC.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPRSTR.PAS') -Destination (Join-Path $stageRoot 'OOPRSTR.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPENT.PAS') -Destination (Join-Path $stageRoot 'OOPENT.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPCHG.PAS') -Destination (Join-Path $stageRoot 'OOPCHG.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPFLAGS.PAS') -Destination (Join-Path $stageRoot 'OOPFLAGS.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPSEND.PAS') -Destination (Join-Path $stageRoot 'OOPSEND.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OBJTIK.PAS') -Destination (Join-Path $stageRoot 'OBJTIK.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OBJTOUCH.PAS') -Destination (Join-Path $stageRoot 'OBJTOUCH.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPFLOW.PAS') -Destination (Join-Path $stageRoot 'OOPFLOW.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPRND.PAS') -Destination (Join-Path $stageRoot 'OOPRND.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TRNTBL.PAS') -Destination (Join-Path $stageRoot 'TRNTBL.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPPARSE.PAS') -Destination (Join-Path $stageRoot 'OOPPARSE.PAS')

# Seed the HighScoresLoad oracle with nonzero name payload bytes so a short
# typed-file Read can be compared after Pascal resets lengths and scores.
$hiSeed = New-Object byte[] (30 * 53)
for ($entry = 0; $entry -lt 30; $entry++) {
    $offset = $entry * 53
    $hiSeed[$offset] = 50
    for ($nameIndex = 0; $nameIndex -lt 50; $nameIndex++) {
        $hiSeed[$offset + 1 + $nameIndex] = [byte](65 + (($entry * 7 + $nameIndex) % 26))
    }
    $scoreBytes = [BitConverter]::GetBytes([int16](($entry * 101) - 1515))
    [Array]::Copy($scoreBytes, 0, $hiSeed, $offset + 51, 2)
}
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'HISEED.HI'), $hiSeed)
foreach ($case in @(
    @{ Name = 'HIEMPT'; Length = 0 },
    @{ Name = 'HIC001'; Length = 1 },
    @{ Name = 'HIC052'; Length = 52 },
    @{ Name = 'HIC053'; Length = 53 },
    @{ Name = 'HIC1589'; Length = 1589 },
    @{ Name = 'HIFULL'; Length = 1590 },
    @{ Name = 'HILONG'; Length = 1597 }
)) {
    $length = [int]$case.Length
    $bytes = New-Object byte[] $length
    if ($length -gt 0) { [Array]::Copy($hiSeed, 0, $bytes, 0, [Math]::Min($length, $hiSeed.Length)) }
    if ($length -gt $hiSeed.Length) { [Array]::Copy($hiSeed, 0, $bytes, $hiSeed.Length, $length - $hiSeed.Length) }
    [IO.File]::WriteAllBytes((Join-Path $stageRoot ($case.Name + '.HI')), $bytes)
}

function New-DosboxConfig([string]$Name, [string[]]$Commands, [string]$Cycles = '3000', [string]$MountRoot = $stageRoot) {
    $mountPath = [IO.Path]::GetFullPath($MountRoot)
    if (-not $mountPath.StartsWith($buildPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to mount a DOSBox-X directory outside the workspace build folder: $mountPath"
    }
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
    $lines.Add(('mount c ' + [char]34 + $mountPath + [char]34))
    $lines.Add('C:')
    $lines.Add('CD \')
    foreach ($command in $Commands) { $lines.Add($command) }
    $lines.Add('exit')
    $configPath = Join-Path $stageRoot ($Name + '.conf')
    [IO.File]::WriteAllLines($configPath, $lines, [Text.Encoding]::ASCII)
    return (Resolve-Path -LiteralPath $configPath).Path
}

function Invoke-DosboxSession([string]$Name, [string[]]$Commands, [string]$Cycles = '3000', [string]$MountRoot = $stageRoot, [int]$TimeoutMs = 30000) {
    $configPath = New-DosboxConfig $Name $Commands $Cycles $MountRoot
    $process = Start-Process -FilePath $DosboxExecutable -ArgumentList @('-conf', ('"{0}"' -f $configPath)) -WindowStyle Hidden -PassThru
    if (-not $process.WaitForExit($TimeoutMs)) {
        Stop-Process -Id $process.Id -Force
        throw "DOSBox-X timed out in the $Name session. Review $stageRoot\$Name.LOG."
    }
    if ($process.ExitCode -ne 0) {
        throw "DOSBox-X exited with code $($process.ExitCode) in the $Name session. Review $stageRoot\$Name.LOG."
    }
}

function Invoke-OopFlagsPascalProbe {
    Invoke-DosboxSession 'OOPFLAGS-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPFLAGS.PAS > OOPFLAGS.LOG') 'max'
    $compileLog = Join-Path $stageRoot 'OOPFLAGS.LOG'
    if (-not (Test-Path -LiteralPath $compileLog -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal OOP flag alias probe compilation failed. See $compileLog."
    }
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OOPFLAGS.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\OOPFLAGS.EXE. See $compileLog."
    }
    $outputPath = Join-Path $stageRoot 'OOPFLAGS.OUT'
    $captures = [Collections.Generic.List[byte[]]]::new()
    foreach ($runName in @('OOPFLAGS-RUN-A', 'OOPFLAGS-RUN-B')) {
        if (Test-Path -LiteralPath $outputPath -PathType Leaf) {
            Remove-Item -LiteralPath $outputPath -Force
        }
        Invoke-DosboxSession $runName @('BIN\OOPFLAGS.EXE') 'max'
        if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
            throw "Direct Turbo Pascal OOP flag alias probe did not write OOPFLAGS.OUT in $runName."
        }
        $captures.Add([IO.File]::ReadAllBytes($outputPath))
    }
    if ([Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String($captures[1])) {
        throw 'Direct Turbo Pascal OOP flag alias captures differ across two fresh DOSBox-X sessions.'
    }
    Assert-OopFlagsAliasOracle $outputPath
    Write-Host 'Direct Turbo Pascal OOP flag alias capture repeated byte-identically and matches all pinned rows.'
    return $outputPath
}

function Invoke-EditorBoardNameProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDGNAME.PAS') -Destination (Join-Path $stageRoot 'EDGNAME.PAS')
    Invoke-DosboxSession 'EDGNAME-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC EDGNAME.PAS > EDGNAME.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'EDGNAME.EXE'
    $compileLog = Join-Path $stageRoot 'EDGNAME.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal EditorGetBoardName probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'EDGNAME.OUT'
    $firstCapture = $null
    foreach ($runName in @('EDGNAME-RUN-A', 'EDGNAME-RUN-B')) {
        if (Test-Path -LiteralPath $probeOutput) { Remove-Item -LiteralPath $probeOutput -Force }
        Invoke-DosboxSession $runName @('BIN\EDGNAME.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal EditorGetBoardName probe did not write EDGNAME.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Direct Pascal EditorGetBoardName deterministic fields changed across two fresh DOSBox-X sessions.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\EDGNAME.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal EditorGetBoardName output is missing: $pinnedOutput"
    }
    if ([IO.File]::ReadAllText($probeOutput).Trim() -cne [IO.File]::ReadAllText($pinnedOutput).Trim()) {
        throw 'Direct Pascal EditorGetBoardName output differs from the pinned oracle capture.'
    }
    return $probeOutput
}

function Invoke-WorldCreateEditorDefaultsProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WCDIR.PAS') -Destination (Join-Path $stageRoot 'WCDIR.PAS')
    Invoke-DosboxSession 'WCDIR-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WCDIR.PAS > WCDIR.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'WCDIR.EXE'
    $compileLog = Join-Path $stageRoot 'WCDIR.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal WorldCreate editor-defaults probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'WCDIR.OUT'
    $firstCapture = $null
    foreach ($runName in @('WCDIR-RUN-A', 'WCDIR-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\WCDIR.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal WorldCreate probe did not write WCDIR.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Fresh DOSBox-X WorldCreate editor-default captures differ byte-for-byte.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\WCDIR.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal WorldCreate output is missing: $pinnedOutput"
    }
    $captureText = [IO.File]::ReadAllText($probeOutput, [Text.Encoding]::ASCII)
    $pinnedText = [IO.File]::ReadAllText($pinnedOutput, [Text.Encoding]::ASCII)
    if (($captureText -replace "`r`n", "`n") -cne ($pinnedText -replace "`r`n", "`n")) {
        throw 'Direct Pascal WorldCreate output differs from its pinned oracle after normalizing text line endings.'
    }
    return $probeOutput
}

function Invoke-WorldCreateForceDarknessProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WCFORCE.PAS') -Destination (Join-Path $stageRoot 'WCFORCE.PAS')
    Invoke-DosboxSession 'WCFORCE-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WCFORCE.PAS > WCFORCE.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'WCFORCE.EXE'
    $compileLog = Join-Path $stageRoot 'WCFORCE.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal WorldCreate ForceDarknessOff probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'WCFORCE.OUT'
    $firstCapture = $null
    foreach ($runName in @('WCFORCE-RUN-A', 'WCFORCE-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\WCFORCE.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal WorldCreate ForceDarknessOff probe did not write WCFORCE.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Fresh DOSBox-X WorldCreate ForceDarknessOff captures differ byte-for-byte.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\WCFORCE.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal WorldCreate ForceDarknessOff output is missing: $pinnedOutput"
    }
    $captureText = [IO.File]::ReadAllText($probeOutput, [Text.Encoding]::ASCII).Trim()
    $pinnedText = [IO.File]::ReadAllText($pinnedOutput, [Text.Encoding]::ASCII).Trim()
    if ($captureText -cne $pinnedText) {
        throw 'Direct Pascal WorldCreate ForceDarknessOff output differs from its pinned oracle.'
    }
    return $probeOutput
}

function Invoke-WorldCreateMessageFlagsProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WCMFLAGS.PAS') -Destination (Join-Path $stageRoot 'WCMFLAGS.PAS')
    Invoke-DosboxSession 'WCMFLAGS-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WCMFLAGS.PAS > WCMFLAGS.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'WCMFLAGS.EXE'
    $compileLog = Join-Path $stageRoot 'WCMFLAGS.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal WorldCreate message-flags probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'WCMFLAGS.OUT'
    $firstCapture = $null
    foreach ($runName in @('WCMFLAGS-RUN-A', 'WCMFLAGS-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\WCMFLAGS.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal WorldCreate message-flags probe did not write WCMFLAGS.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Fresh DOSBox-X WorldCreate message-flags captures differ byte-for-byte.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\WCMFLAGS.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal WorldCreate message-flags output is missing: $pinnedOutput"
    }
    $captureText = [IO.File]::ReadAllText($probeOutput, [Text.Encoding]::ASCII).Trim()
    $pinnedText = [IO.File]::ReadAllText($pinnedOutput, [Text.Encoding]::ASCII).Trim()
    if ($captureText -cne $pinnedText) {
        throw 'Direct Pascal WorldCreate message-flags output differs from its pinned oracle.'
    }
    return $probeOutput
}

function Invoke-WorldCreateStringTailsProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WCSSTR.PAS') -Destination (Join-Path $stageRoot 'WCSSTR.PAS')
    Invoke-DosboxSession 'WCSSTR-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WCSSTR.PAS > WCSSTR.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'WCSSTR.EXE'
    $compileLog = Join-Path $stageRoot 'WCSSTR.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal WorldCreate string-tail probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'WCSSTR.OUT'
    $firstCapture = $null
    foreach ($runName in @('WCSSTR-RUN-A', 'WCSSTR-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\WCSSTR.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal WorldCreate string-tail probe did not write WCSSTR.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Fresh DOSBox-X WorldCreate string-tail captures differ byte-for-byte.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\WCSSTR.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal WorldCreate string-tail output is missing: $pinnedOutput"
    }
    $captureText = [IO.File]::ReadAllText($probeOutput, [Text.Encoding]::ASCII).Trim()
    $pinnedText = [IO.File]::ReadAllText($pinnedOutput, [Text.Encoding]::ASCII).Trim()
    if ($captureText -cne $pinnedText) {
        throw 'Direct Pascal WorldCreate string-tail output differs from its pinned oracle.'
    }
    return $probeOutput
}

function Invoke-TextWindowFileProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWFILE.PAS') -Destination (Join-Path $stageRoot 'TWFILE.PAS')
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW0.HLP'), [byte[]]@())
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW1.HLP'), [Text.Encoding]::ASCII.GetBytes("A`r`n`r`nB`r`n"))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW2.HLP'), [Text.Encoding]::ASCII.GetBytes("A`r`nB"))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW3.HLP'), [Text.Encoding]::ASCII.GetBytes("A`nB`n"))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW4.HLP'), [Text.Encoding]::ASCII.GetBytes(('X' * 60) + "`r`nY`r`n"))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW5.HLP'), [byte[]]@(0x80, 0xFF, 0, 0x5A, 0x0D, 0x0A))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW8.HLP'), [Text.Encoding]::ASCII.GetBytes("A`rB`r"))
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'TW9.HLP'), [byte[]]@(0x58, 0x1A, 0x59, 0x0D, 0x0A))

    Invoke-DosboxSession 'TWFILE-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWFILE.PAS > TWFILE.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWFILE.EXE'
    $compileLog = Join-Path $stageRoot 'TWFILE.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal TextWindowOpenFile probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWFILE.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWFILE-RUN-A', 'TWFILE-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWFILE.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal TextWindowOpenFile probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowOpenFile probe did not write TWFILE.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'TextWindowOpenFile output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWFILE.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal TextWindowOpenFile output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowResourceProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWDAT.PAS') -Destination (Join-Path $stageRoot 'TWDAT.PAS')
    Invoke-DosboxSession 'TWDAT-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWDAT.PAS > TWDAT.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWDAT.EXE'
    $compileLog = Join-Path $stageRoot 'TWDAT.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal TextWindow resource-data probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWDAT.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWDAT-RUN-A', 'TWDAT-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWDAT.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal TextWindow resource-data probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindow resource-data probe did not write TWDAT.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'TextWindow resource-data output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWDAT.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal TextWindow resource-data output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowResourcePrecedenceProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWPRES.PAS') -Destination (Join-Path $stageRoot 'TWPRES.PAS')
    Invoke-DosboxSession 'TWPRES-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWPRES.PAS > TWPRES.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWPRES.EXE'
    $compileLog = Join-Path $stageRoot 'TWPRES.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal TextWindow resource-precedence probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWPRES.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWPRES-RUN-A', 'TWPRES-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWPRES.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal TextWindow resource-precedence probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindow resource-precedence probe did not write TWPRES.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'TextWindow resource-precedence output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWPRES.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal TextWindow resource-precedence output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowTruncatedHeaderProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWTRNC.PAS') -Destination (Join-Path $stageRoot 'TWTRNC.PAS')
    Invoke-DosboxSession 'TWTRNC-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWTRNC.PAS > TWTRNC.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWTRNC.EXE'
    $compileLog = Join-Path $stageRoot 'TWTRNC.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal truncated resource-header probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWTRNC.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWTRNC-RUN-A', 'TWTRNC-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWTRNC.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal truncated resource-header probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal truncated resource-header probe did not write TWTRNC.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Truncated resource-header output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWTRNC.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal truncated resource-header output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned truncated resource-header oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowTruncatedRecordProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWTRRD.PAS') -Destination (Join-Path $stageRoot 'TWTRRD.PAS')
    Invoke-DosboxSession 'TWTRRD-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWTRRD.PAS > TWTRRD.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWTRRD.EXE'
    $compileLog = Join-Path $stageRoot 'TWTRRD.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal truncated resource-record probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWTRRD.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWTRRD-RUN-A', 'TWTRRD-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWTRRD.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal truncated resource-record probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal truncated resource-record probe did not write TWTRRD.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Truncated resource-record output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWTRRD.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal truncated resource-record output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned truncated resource-record oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowTruncatedRecordMatrixProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWTRMX.PAS') -Destination (Join-Path $stageRoot 'TWTRMX.PAS')
    Invoke-DosboxSession 'TWTRMX-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWTRMX.PAS > TWTRMX.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWTRMX.EXE'
    $compileLog = Join-Path $stageRoot 'TWTRMX.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal truncated resource-record matrix compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWTRMX.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWTRMX-RUN-A', 'TWTRMX-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWTRMX.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal truncated resource-record matrix halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal truncated resource-record matrix did not write TWTRMX.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Truncated resource-record matrix output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWTRMX.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal truncated resource-record matrix output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned truncated resource-record matrix oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowOffsetPastEofProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWTOFF.PAS') -Destination (Join-Path $stageRoot 'TWTOFF.PAS')
    Invoke-DosboxSession 'TWTOFF-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWTOFF.PAS > TWTOFF.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWTOFF.EXE'
    $compileLog = Join-Path $stageRoot 'TWTOFF.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal resource-offset-past-EOF probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWTOFF.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWTOFF-RUN-A', 'TWTOFF-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWTOFF.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal resource-offset-past-EOF probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal resource-offset-past-EOF probe did not write TWTOFF.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Resource-offset-past-EOF output differed across two fresh DOSBox-X sessions.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWTOFF.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal resource-offset-past-EOF output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned resource-offset-past-EOF oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowOffsetAtEofProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWTOFE.PAS') -Destination (Join-Path $stageRoot 'TWTOFE.PAS')
    Invoke-DosboxSession 'TWTOFE-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWTOFE.PAS > TWTOFE.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWTOFE.EXE'
    $compileLog = Join-Path $stageRoot 'TWTOFE.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal resource-offset-at-EOF probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWTOFE.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWTOFE-RUN-A', 'TWTOFE-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWTOFE.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal resource-offset-at-EOF probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal resource-offset-at-EOF probe did not write TWTOFE.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Resource-offset-at-EOF output differed across two fresh DOSBox-X sessions.'
        }
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWTOFE.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal resource-offset-at-EOF output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned resource-offset-at-EOF oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowMissingFileProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWMISS.PAS') -Destination (Join-Path $stageRoot 'TWMISS.PAS')
    Invoke-DosboxSession 'TWMISS-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWMISS.PAS > TMCP.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWMISS.EXE'
    $compileLog = Join-Path $stageRoot 'TMCP.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal missing text-file probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWMISS.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWMISS-RUN-A', 'TWMISS-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWMISS.EXE > TMRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TMRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal missing-file probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal missing-file probe did not write TWMISS.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($capture.Length -ne 4 -or $capture[0] -ne 0 -or $capture[1] -ne 0 -or
            $capture[2] -ne 103 -or $capture[3] -ne 0) {
            throw "Missing-file Pascal state was unexpected in ${runName}: $([Convert]::ToHexString($capture))"
        }
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Missing-file TextWindowOpenFile state differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWMISS.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal missing-file state differs from its pinned output.'
        }
    } else {
        Write-Host "Pinned missing-file oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-TextWindowSaveFileProbe {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TWSAVE.PAS') -Destination (Join-Path $stageRoot 'TWSAVE.PAS')
    Invoke-DosboxSession 'TWSAVE-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TWSAVE.PAS > TWSAVE.LOG'
    ) 'max'
    $probeExe = Join-Path $stageBin 'TWSAVE.EXE'
    $compileLog = Join-Path $stageRoot 'TWSAVE.LOG'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal TextWindowSaveFile probe compilation failed. See $compileLog."
    }

    $probeOutput = Join-Path $stageRoot 'TWSAVF.OUT'
    $firstCapture = $null
    foreach ($runName in @('TWSAVE-RUN-A', 'TWSAVE-RUN-B')) {
        Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession $runName @('BIN\TWSAVE.EXE > TWSRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWSRUN.LOG'
        if ((Test-Path -LiteralPath $runLog -PathType Leaf) -and
            ([IO.File]::ReadAllText($runLog) -match 'Runtime error\s+\d+')) {
            throw "Direct Pascal TextWindowSaveFile probe halted in ${runName}: $([IO.File]::ReadAllText($runLog).Trim())"
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowSaveFile probe did not write TWSAVF.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'TextWindowSaveFile output differed across two fresh DOSBox-X sessions.'
        }
    }

    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWSAVF.OUT'
    if (Test-Path -LiteralPath $pinnedOutput -PathType Leaf) {
        if ([Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput))) {
            throw 'Direct Pascal TextWindowSaveFile output differs from the pinned oracle capture.'
        }
    } else {
        Write-Host "Pinned oracle not created yet; fresh direct output is at $probeOutput"
    }
    return $probeOutput
}

function Invoke-EditorSetCopyProbe {
    $stagedEditorPath = Join-Path $stageSource 'EDITOR.PAS'
    $editorSourceOriginal = [IO.File]::ReadAllText($stagedEditorPath)
    $anchor = "`t`tEditorDrawRefresh;`r`n`t	if World.BoardCount = 0 then"
    $anchorIndex = $editorSourceOriginal.IndexOf($anchor, [StringComparison]::Ordinal)
    if ($anchorIndex -lt 0) {
        throw 'Could not locate EditorLoop local initialization for the EditorSetAndCopyTile direct probe.'
    }
    $hook = @'
		if Board.StatCount = 0 then begin
		cursorPattern := EditorPatternCount + 1;
		if not EditorPrepareModifyTile(30, 12) then RunError(253);
		EditorSetAndCopyTile(30, 12, E_NORMAL, $FF);
		Board.Stats[0].Cycle := Ord(wasModified);
		Board.Stats[0].P1 := copiedTile.Element;
		Board.Stats[0].P2 := copiedTile.Color;
		Board.Stats[0].P3 := Ord(copiedHasStat);
		Board.Stats[0].StepX := copiedX;
		Board.Stats[0].StepY := copiedY;
		EditorPlaceTile(32, 12);
		Board.Stats[0].Follower := Board.Tiles[32][12].Element;
		Board.Stats[0].Leader := Board.Tiles[32][12].Color;
		Exit;
		end;

		if Board.StatCount = 1 then begin
			cursorPattern := EditorPatternCount + 1;
			copiedTile := Board.Tiles[30][12];
			copiedStat := Board.Stats[1];
			copiedHasStat := true;
			copiedX := 30;
			copiedY := 12;
			cursorX := 34;
			cursorY := 12;
			EditorPlaceTile(34, 12);
			if Board.Stats[2].Data = nil then RunError(254);
			Board.Stats[0].P3 := 204;
			Move(Board.Stats[0].P3, Board.Stats[2].Data^, 1);
			Exit;
		end;

		RunError(255);

'@
    $stagedEditor = $editorSourceOriginal.Insert($anchorIndex, $hook)
    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    try {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDCOPY.PAS') -Destination (Join-Path $stageRoot 'EDCOPY.PAS')
        Remove-Item -LiteralPath (Join-Path $stageRoot 'EDCOPY.OUT') -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath (Join-Path $stageBin 'EDCOPY.EXE') -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession 'EDCOPY-COMPILE' @(
            'TPC.EXE /B /EBIN /ISRC /USRC EDCOPY.PAS > EDCOPYCM.LOG'
        )
        $probeExe = Join-Path $stageBin 'EDCOPY.EXE'
        $compileLog = Join-Path $stageRoot 'EDCOPYCM.LOG'
        if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
            [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
            throw "Turbo Pascal EditorSetAndCopyTile probe compilation failed. See $compileLog."
        }
        Invoke-DosboxSession 'EDCOPY-RUN' @('BIN\EDCOPY.EXE')
        $probeOutput = Join-Path $stageRoot 'EDCOPY.OUT'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal EditorSetAndCopyTile probe did not write EDCOPY.OUT. See $stageRoot\EDCOPY-RUN.LOG."
        }
        $pinnedOracle = Join-Path $PSScriptRoot 'oracle-outputs\EDCOPY.OUT'
        $actualLines = [IO.File]::ReadAllLines($probeOutput)
        $pinnedLines = [IO.File]::ReadAllLines($pinnedOracle)
        if (($actualLines -join "`n") -cne ($pinnedLines -join "`n")) {
            throw "Direct Turbo Pascal EDCOPY.OUT differs from its pinned oracle: $pinnedOracle. Actual rows: $($actualLines -join ' | ')"
        }
        return $probeOutput
    } finally {
        [IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
    }
}

function Invoke-EditorClearBoardProbe {
    # Run the original EditorLoop Z command once. Only the two external key
    # reads are deterministic: inject Z for the editor command and Y inside the
    # actual SidebarPromptYesNo routine. Board removal, BoardCreate, and draw
    # refresh remain the reconstructed Pascal implementation.
    $clearStageRoot = Join-Path $stageRoot 'EDCLRCLEAN'
    $clearStageSource = Join-Path $clearStageRoot 'SRC'
    $clearStageBin = Join-Path $clearStageRoot 'BIN'
    if (Test-Path -LiteralPath $clearStageRoot) {
        $resolvedClearStage = (Resolve-Path -LiteralPath $clearStageRoot).Path
        if (-not $resolvedClearStage.StartsWith(($stageRoot.TrimEnd('\') + '\'), [StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to replace a clear-board staging directory outside the verification stage: $resolvedClearStage"
        }
        Remove-Item -LiteralPath $resolvedClearStage -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $clearStageSource, $clearStageBin | Out-Null
    Copy-Item -Path (Join-Path $sourceRoot 'SRC\*') -Destination $clearStageSource -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $clearStageRoot
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $clearStageRoot
    $stagedEditorPath = Join-Path $clearStageSource 'EDITOR.PAS'
    $stagedGamePath = Join-Path $clearStageSource 'GAME.PAS'
    $editorSourceOriginal = [IO.File]::ReadAllText($stagedEditorPath)
    $gameSourceOriginal = [IO.File]::ReadAllText($stagedGamePath)
    $editorLoopIndex = $editorSourceOriginal.LastIndexOf('procedure EditorLoop;', [StringComparison]::Ordinal)
    if ($editorLoopIndex -lt 0) { throw 'Could not locate the staged EditorLoop procedure for EDCLR.' }
    $editorLoop = $editorSourceOriginal.Substring($editorLoopIndex)
    $localAnchor = "`t`twasModified: boolean;"
    $inputAnchor = "`t`t`tInputUpdate;"
    $exitAnchor = "`t`tuntil editorExitRequested;"
    if (-not $editorLoop.Contains($localAnchor) -or
        -not $editorLoop.Contains($inputAnchor) -or
        -not $editorLoop.Contains($exitAnchor)) {
        throw 'Could not locate the EditorLoop variable, input, or exit anchors for EDCLR.'
    }
    $editorLoop = $editorLoop.Replace($localAnchor,
        $localAnchor + "`r`n`t`teditorClearBoardProbeExit: boolean;")
    $editorLoop = $editorLoop.Replace("`t`teditorExitRequested := false;",
        "`t`teditorExitRequested := false;`r`n`t`teditorClearBoardProbeExit := false;")
    $editorLoop = $editorLoop.Replace($inputAnchor,
        $inputAnchor + "`r`n`t`t`tif not editorClearBoardProbeExit then begin`r`n`t`t`t`tInputKeyPressed := 'Z';`r`n`t`t`t`teditorClearBoardProbeExit := true;`r`n`t`t`tend;")
    $editorLoop = $editorLoop.Replace($exitAnchor,
        "`t`tuntil editorExitRequested or editorClearBoardProbeExit;")
    $stagedEditor = $editorSourceOriginal.Substring(0, $editorLoopIndex) + $editorLoop

    $yesNoIndex = $gameSourceOriginal.LastIndexOf('function SidebarPromptYesNo(', [StringComparison]::Ordinal)
    if ($yesNoIndex -lt 0) { throw 'Could not locate SidebarPromptYesNo for deterministic EDCLR input.' }
    $gameHead = $gameSourceOriginal.Substring(0, $yesNoIndex)
    $gameTail = $gameSourceOriginal.Substring($yesNoIndex)
    $waitAnchor = "`t`t`tInputReadWaitKey;"
    if (-not $gameTail.Contains($waitAnchor)) { throw 'Could not locate the SidebarPromptYesNo key wait for EDCLR.' }
    $gameTail = $gameTail.Replace($waitAnchor, "`t`t`tInputKeyPressed := 'Y';")
    $stagedGame = $gameHead + $gameTail

    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))
    try {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDCLEAR.PAS') -Destination (Join-Path $clearStageRoot 'EDCLEAR.PAS')
        Remove-Item -LiteralPath (Join-Path $clearStageRoot 'EDCLR.OUT') -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath (Join-Path $clearStageBin 'EDCLEAR.EXE') -Force -ErrorAction SilentlyContinue
        Write-Host 'Compiling and running direct Turbo Pascal EditorLoop clear-board probe: EDCLEAR'
        Invoke-DosboxSession 'EDCLEAR' @(
            'TPC.EXE /B /EBIN /ISRC /USRC EDCLEAR.PAS > EDCLEAR.LOG',
            'BIN\EDCLEAR.EXE'
        ) '3000' $clearStageRoot
        $probeExe = Join-Path $clearStageBin 'EDCLEAR.EXE'
        $compileLog = Join-Path $clearStageRoot 'EDCLEAR.LOG'
        $probeOutput = Join-Path $clearStageRoot 'EDCLR.OUT'
        if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
            [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
            throw "Turbo Pascal EditorLoop clear-board probe compilation failed. See $compileLog."
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal EditorLoop clear-board probe did not write EDCLR.OUT. See $clearStageRoot\EDCLEAR.LOG."
        }
        $stageOutput = Join-Path $stageRoot 'EDCLR.OUT'
        Copy-Item -LiteralPath $probeOutput -Destination $stageOutput -Force
        return $stageOutput
    } finally {
        [IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedGamePath, $gameSourceOriginal, [Text.UTF8Encoding]::new($false))
    }
}

function Invoke-EditorSaveChangedProbe {
    # Keep the reference source untouched. A staged deterministic input tape and
    # prompt adapters supply only environmental inputs; the original EditorLoop,
    # GamePlayLoop, ElementPlayerTick, GameWorldSave, and WorldSave remain compiled.
    $saveStageRoot = Join-Path $stageRoot 'EDSAVECLEAN'
    $saveStageSource = Join-Path $saveStageRoot 'SRC'
    $saveStageBin = Join-Path $saveStageRoot 'BIN'
    if (Test-Path -LiteralPath $saveStageRoot) {
        $resolvedSaveStage = (Resolve-Path -LiteralPath $saveStageRoot).Path
        if (-not $resolvedSaveStage.StartsWith(($stageRoot.TrimEnd([char]92) + [string][char]92), [StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to replace an editor-save staging directory outside the verification stage: $resolvedSaveStage"
        }
        Remove-Item -LiteralPath $resolvedSaveStage -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $saveStageSource, $saveStageBin | Out-Null
    Copy-Item -Path (Join-Path (Join-Path $sourceRoot 'SRC') '*') -Destination $saveStageSource -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $saveStageRoot
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $saveStageRoot

    $stagedEditorPath = Join-Path $saveStageSource 'EDITOR.PAS'
    $stagedGamePath = Join-Path $saveStageSource 'GAME.PAS'
    $stagedVarsPath = Join-Path $saveStageSource 'GAMEVARS.PAS'
    $stagedInputPath = Join-Path $saveStageSource 'INPUT.PAS'
    $stagedSoundsPath = Join-Path $saveStageSource 'SOUNDS.PAS'
    $editorOriginal = [IO.File]::ReadAllText($stagedEditorPath)
    $gameOriginal = [IO.File]::ReadAllText($stagedGamePath)
    $varsOriginal = [IO.File]::ReadAllText($stagedVarsPath)
    $inputOriginal = [IO.File]::ReadAllText($stagedInputPath)
    $soundsOriginal = [IO.File]::ReadAllText($stagedSoundsPath)

    $saveSnapshotWriter = @'
procedure EditorSaveProbeCaptureState(checkpointKind: char; checkpointId: integer);
	var
		output: text;
		ix, iy, statId, aliasId, scriptByteIndex: integer;
		liveStatCount, totalScriptBytes, checkpointFieldCount: integer;
		scriptSegment, scriptOffset: word;
		scriptPointer: pointer;
		scriptByte: byte;
		scriptIsFirst: boolean;
	begin
		liveStatCount := Board.StatCount + 1;
		totalScriptBytes := 0;
		for statId := 0 to Board.StatCount do begin
			scriptIsFirst := (Board.Stats[statId].Data <> nil) and
				(Board.Stats[statId].DataLen > 0);
			if scriptIsFirst then begin
				for aliasId := 0 to statId - 1 do
					if (Board.Stats[aliasId].Data = Board.Stats[statId].Data) and
						(Board.Stats[aliasId].DataLen > 0) then
						scriptIsFirst := false;
				if scriptIsFirst then
					totalScriptBytes := totalScriptBytes + Board.Stats[statId].DataLen;
			end;
		end;
		checkpointFieldCount := 13 + (14 * liveStatCount) + 11 +
			((BOARD_WIDTH + 2) * (BOARD_HEIGHT + 2) * 2) + 2 +
			(liveStatCount * liveStatCount) + totalScriptBytes + 8 +
			Length(SoundBuffer) + 2 + 3 + Length(World.Info.Name) + Length(Board.Name);
		Assign(output, 'EDSTSTA.OUT');
		Append(output);
		Write(output, checkpointKind, ' ', checkpointId, ' ', checkpointFieldCount, ' ',
			World.Info.Ammo, ' ', World.Info.Gems, ' ', World.Info.Health,
			' ', World.Info.CurrentBoard, ' ', World.Info.Torches, ' ', World.Info.TorchTicks,
			' ', World.Info.EnergizerTicks, ' ', World.Info.Score,
			' ', World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec,
			' ', Ord(World.Info.IsSave), ' ', Board.StatCount, ' ');
		if GameStateElement = E_PLAYER then
			Write(output, 1, ' ')
		else if GameStateElement = E_MONITOR then
			Write(output, 2, ' ')
		else
			Write(output, 0, ' ');
		for statId := 0 to Board.StatCount do begin
			with Board.Stats[statId] do
				Write(output, X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
					' ', P1, ' ', P2, ' ', P3, ' ', Follower, ' ', Leader,
					' ', Under.Element, ' ', Under.Color, ' ', DataPos, ' ', DataLen, ' ');
		end;
		Write(output, CurrentTick, ' ', CurrentStatTicked, ' ', TickSpeed,
			' ', TickTimeDuration, ' ', TickTimeCounter, ' ', Ord(GamePaused),
			' ', Ord(GamePlayExitRequested), ' ', InputDeltaX, ' ', InputDeltaY,
			' ', Ord(InputKeyPressed), ' ', 0, ' ');
		for ix := 0 to BOARD_WIDTH + 1 do
			for iy := 0 to BOARD_HEIGHT + 1 do
				Write(output, Board.Tiles[ix][iy].Element, ' ', Board.Tiles[ix][iy].Color, ' ');
		Write(output, (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF), ' ');
		for statId := 0 to Board.StatCount do
			for aliasId := 0 to Board.StatCount do
				Write(output, Ord(Board.Stats[statId].Data = Board.Stats[aliasId].Data), ' ');
		for statId := 0 to Board.StatCount do begin
			scriptIsFirst := (Board.Stats[statId].Data <> nil) and
				(Board.Stats[statId].DataLen > 0);
			if scriptIsFirst then begin
				for aliasId := 0 to statId - 1 do
					if (Board.Stats[aliasId].Data = Board.Stats[statId].Data) and
						(Board.Stats[aliasId].DataLen > 0) then
						scriptIsFirst := false;
			end;
			if scriptIsFirst then begin
				scriptSegment := Seg(Board.Stats[statId].Data^);
				scriptOffset := Ofs(Board.Stats[statId].Data^);
				for scriptByteIndex := 0 to Board.Stats[statId].DataLen - 1 do begin
					scriptPointer := Ptr(scriptSegment, scriptOffset + scriptByteIndex);
					Move(scriptPointer^, scriptByte, 1);
					Write(output, scriptByte, ' ');
				end;
			end;
		end;
		Write(output, SoundCurrentPriority, ' ', SoundBufferPos, ' ', Length(SoundBuffer),
			' ', Ord(SoundIsPlaying), ' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing),
			' ', SoundDurationCounter, ' ', SoundDurationMultiplier, ' ');
		for scriptByteIndex := 1 to Length(SoundBuffer) do
			Write(output, Ord(SoundBuffer[scriptByteIndex]), ' ');
		Write(output, 0, ' ', 0, ' ', 0, ' ', Length(World.Info.Name), ' ');
		for scriptByteIndex := 1 to Length(World.Info.Name) do
			Write(output, Ord(World.Info.Name[scriptByteIndex]), ' ');
		Write(output, Length(Board.Name), ' ');
		for scriptByteIndex := 1 to Length(Board.Name) do
			Write(output, Ord(Board.Name[scriptByteIndex]), ' ');
		WriteLn(output);
		Close(output);
	end;
'@

    $varsAnchor = "`t`tLoadedGameFileName: TString50;"
    if (-not $varsOriginal.Contains($varsAnchor)) { throw 'Could not locate LoadedGameFileName for EDSAVE controlled setup.' }
    $stagedVars = $varsOriginal.Replace($varsAnchor,
        $varsAnchor + "`r`n`t`tEditorSaveProbeMode: integer;`r`n`t`tEditorSaveProbePromptCalls: integer;`r`n`t`tEditorSaveProbeSaveCalls: integer;`r`n`t`tEditorSaveProbeWorldSaveCalls: integer;`r`n`t`tEditorSaveProbeInputCalls: integer;`r`n`t`tEditorSaveProbeStartTick: integer;`r`n`t`tEditorSaveProbeCycles: integer;`r`n`t`tEditorSaveProbeKeyTape: string[50];")

    $soundsUsesAnchor = 'uses Crt, Dos;'
    if (-not $soundsOriginal.Contains($soundsUsesAnchor)) { throw 'Could not locate Sounds uses clause for the controlled E2-03 clock tape.' }
    $stagedSounds = $soundsOriginal.Replace($soundsUsesAnchor, 'uses Crt, Dos, GameVars;')
    $clockRoutineAnchor = 'function SoundHasTimeElapsed(var counter: integer; duration: integer): boolean;'
    $clockRoutineIndex = $stagedSounds.LastIndexOf($clockRoutineAnchor, [StringComparison]::Ordinal)
    $clockBeginIndex = if ($clockRoutineIndex -ge 0) { $stagedSounds.IndexOf('begin', $clockRoutineIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($clockRoutineIndex -lt 0 -or $clockBeginIndex -lt 0) { throw 'Could not locate SoundHasTimeElapsed for the controlled E2-03 clock tape.' }
    $clockTape = @'

	if EditorSaveProbeMode in [9, 10, 11] then begin
		{ Zero-speed save-route replay uses a fixed 24-hundredth clock sample. }
		counter := 24;
		SoundHasTimeElapsed := true;
		Exit;
	end;
'@ -replace '\\t', "`t"
    $stagedSounds = $stagedSounds.Insert($clockBeginIndex + 'begin'.Length, $clockTape)

    $editorLoopIndex = $editorOriginal.LastIndexOf('procedure EditorLoop;', [StringComparison]::Ordinal)
    if ($editorLoopIndex -lt 0) { throw 'Could not locate EditorLoop for EDSAVE.' }
    $editorLoop = $editorOriginal.Substring($editorLoopIndex)
    $modifiedAnchor = "`t`twasModified := false;"
    $inputAnchor = "`t`t`tInputUpdate;"
    $exitAnchor = "`t`t`tif editorExitRequested then begin"
    if (-not $editorLoop.Contains($modifiedAnchor) -or -not $editorLoop.Contains($inputAnchor) -or -not $editorLoop.Contains($exitAnchor)) {
        throw 'Could not locate EditorLoop setup/input/exit anchors for EDSAVE.'
    }
    $editorLoop = $editorLoop.Replace($modifiedAnchor, "`t`twasModified := EditorSaveProbeMode <> 0;")
    $editorLoop = $editorLoop.Replace($inputAnchor, $inputAnchor + "`r`n`t`t`tInputKeyPressed := 'Q';")
    $exitIndex = $editorLoop.IndexOf($exitAnchor, [StringComparison]::Ordinal)
    $askIndex = $editorLoop.IndexOf('EditorAskSaveChanged;', $exitIndex, [StringComparison]::Ordinal)
    if ($askIndex -lt 0) { throw 'Could not locate the exit save gate for EDSAVE capture.' }
    $askEnd = $askIndex + 'EditorAskSaveChanged;'.Length
    $editorLoop = $editorLoop.Insert($askEnd, "`r`n`t`t`t`tExit;")
    $stagedEditor = $editorOriginal.Substring(0, $editorLoopIndex) + $editorLoop

    $yesNoIndex = $gameOriginal.LastIndexOf('function SidebarPromptYesNo(', [StringComparison]::Ordinal)
    $yesNoEnd = if ($yesNoIndex -ge 0) { $gameOriginal.IndexOf('procedure SidebarPromptString(', $yesNoIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($yesNoIndex -lt 0 -or $yesNoEnd -lt 0) { throw 'Could not bound SidebarPromptYesNo for EDSAVE scripted prompt input.' }
    $yesNoStub = @'
function SidebarPromptYesNo(message: string; defaultReturn: boolean): boolean;
begin
	Inc(EditorSaveProbePromptCalls);
	case EditorSaveProbeMode of
		1: begin InputKeyPressed := 'N'; SidebarPromptYesNo := false; end;
		2, 4, 5, 6, 7, 8, 9, 10, 11: begin InputKeyPressed := 'Y'; SidebarPromptYesNo := true; end;
		3: begin InputKeyPressed := KEY_ESCAPE; SidebarPromptYesNo := true; end;
		else begin InputKeyPressed := 'N'; SidebarPromptYesNo := false; end;
	end;
end;

'@
    $stagedGame = $gameOriginal.Substring(0, $yesNoIndex) + $yesNoStub + $gameOriginal.Substring($yesNoEnd)
    $gamePlayLoopAnchorForSnapshot = 'procedure GamePlayLoop(boardChanged: boolean);'
    $gamePlayLoopSnapshotIndex = $stagedGame.LastIndexOf($gamePlayLoopAnchorForSnapshot, [StringComparison]::Ordinal)
    if ($gamePlayLoopSnapshotIndex -lt 0) { throw 'Could not locate GamePlayLoop to insert staged E2-03 snapshot writer.' }
    $stagedGame = $stagedGame.Insert($gamePlayLoopSnapshotIndex, $saveSnapshotWriter + "`r`n")

    $inputUsesAnchor = 'uses Dos, Crt, Keys, Sounds;'
    if (-not $inputOriginal.Contains($inputUsesAnchor)) { throw 'Could not locate Input implementation uses clause for EDSAVE deterministic tape.' }
    $inputOriginal = $inputOriginal.Replace($inputUsesAnchor, 'uses Dos, Crt, Keys, Sounds, GameVars;')
    $inputUpdateIndex = $inputOriginal.LastIndexOf('procedure InputUpdate;', [StringComparison]::Ordinal)
    $inputNextIndex = if ($inputUpdateIndex -ge 0) { $inputOriginal.IndexOf('function InputInitMouse:', $inputUpdateIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($inputUpdateIndex -lt 0 -or $inputNextIndex -lt 0) { throw 'Could not bound InputUpdate for EDSAVE deterministic input tape.' }
    $inputUpdateStub = @'
procedure InputUpdate;
begin
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	if EditorSaveProbeMode in [9, 10, 11] then begin
		Inc(EditorSaveProbeInputCalls);
		if Length(EditorSaveProbeKeyTape) = 0 then
			InputKeyPressed := #0
		else begin
			InputKeyPressed := EditorSaveProbeKeyTape[1];
			EditorSaveProbeKeyTape := Copy(EditorSaveProbeKeyTape, 2, Length(EditorSaveProbeKeyTape) - 1);
		end;
	end else if EditorSaveProbeMode in [6, 7, 8] then begin
		Inc(EditorSaveProbeInputCalls);
		if EditorSaveProbeInputCalls = 1 then
			InputKeyPressed := 'S'
		else
			InputKeyPressed := 'Q';
	end else
		InputKeyPressed := #0;
end;

'@
    $stagedInput = $inputOriginal.Substring(0, $inputUpdateIndex) + $inputUpdateStub + $inputOriginal.Substring($inputNextIndex)

    $promptStringIndex = $stagedGame.LastIndexOf('procedure SidebarPromptString(', [StringComparison]::Ordinal)
    $promptStringEnd = if ($promptStringIndex -ge 0) { $stagedGame.IndexOf('procedure PauseOnError;', $promptStringIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($promptStringIndex -lt 0 -or $promptStringEnd -lt 0) { throw 'Could not bound SidebarPromptString for EDSAVE deterministic filename input.' }
    $promptStringStub = @'
procedure SidebarPromptString(prompt: string; extension: TString50; var filename: string; promptMode: byte);
begin
	if EditorSaveProbeMode in [9, 10, 11] then begin
		PromptString(63, 5, $1E, $0F, 8, promptMode, filename);
	end else if EditorSaveProbeMode = 2 then begin
		filename := 'SAVED';
		InputKeyPressed := #0;
	end else if EditorSaveProbeMode = 5 then begin
		filename := '';
		InputKeyPressed := #0;
	end else if EditorSaveProbeMode = 6 then begin
		filename := 'PLYSAVE';
		InputKeyPressed := #0;
	end else if EditorSaveProbeMode = 7 then begin
		filename := '';
		InputKeyPressed := #0;
	end else if EditorSaveProbeMode = 8 then begin
		InputKeyPressed := KEY_ESCAPE;
	end else
		InputKeyPressed := KEY_ESCAPE;
end;

'@
    $stagedGame = $stagedGame.Substring(0, $promptStringIndex) + $promptStringStub + $stagedGame.Substring($promptStringEnd)
    $saveRoutineIndex = $stagedGame.LastIndexOf('procedure GameWorldSave(', [StringComparison]::Ordinal)
    $saveBeginIndex = if ($saveRoutineIndex -ge 0) { $stagedGame.IndexOf('begin', $saveRoutineIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($saveRoutineIndex -lt 0 -or $saveBeginIndex -lt 0) { throw 'Could not locate original GameWorldSave body for call-count instrumentation.' }
    $stagedGame = $stagedGame.Insert($saveBeginIndex + 'begin'.Length, "`r`n`t`tInc(EditorSaveProbeSaveCalls);")

    $worldSaveRoutineIndex = $stagedGame.LastIndexOf('procedure WorldSave(', [StringComparison]::Ordinal)
    $worldSaveBeginIndex = if ($worldSaveRoutineIndex -ge 0) { $stagedGame.IndexOf('begin', $worldSaveRoutineIndex, [StringComparison]::Ordinal) } else { -1 }
    if ($worldSaveRoutineIndex -lt 0 -or $worldSaveBeginIndex -lt 0) { throw 'Could not locate original WorldSave body for call-count instrumentation.' }
    $stagedGame = $stagedGame.Insert($worldSaveBeginIndex + 'begin'.Length, "`r`n`t`tInc(EditorSaveProbeWorldSaveCalls);")

    $gamePlayLoopStart = $stagedGame.LastIndexOf('procedure GamePlayLoop(boardChanged: boolean);', [StringComparison]::Ordinal)
    $gameTitleLoopStart = if ($gamePlayLoopStart -ge 0) { $stagedGame.IndexOf('procedure GameTitleLoop;', $gamePlayLoopStart, [StringComparison]::Ordinal) } else { -1 }
    if ($gamePlayLoopStart -lt 0 -or $gameTitleLoopStart -lt 0) { throw 'Could not isolate GamePlayLoop for EDSAVE logical-cycle capture.' }
    $gamePlayLoop = $stagedGame.Substring($gamePlayLoopStart, $gameTitleLoopStart - $gamePlayLoopStart)
    $randomStartAnchor = 'CurrentTick := Random(100);'
    $randomStartIndex = $gamePlayLoop.IndexOf($randomStartAnchor, [StringComparison]::Ordinal)
    if ($randomStartIndex -lt 0) { throw 'Could not locate GamePlayLoop RNG phase for EDSAVE cycle capture.' }
    $randomStartEnd = $randomStartIndex + $randomStartAnchor.Length
    # Mode 9 is the accepted keyboard-save route. Start it immediately before
    # the source-defined 420 -> 1 CurrentTick rollover so the existing real
    # GamePlayLoop checkpoints verify that boundary under the same input tape.
    $cycleStartCapture = "`r`n`t`tif EditorSaveProbeMode = 9 then CurrentTick := 419;`r`n`t`tif EditorSaveProbeMode in [9, 10, 11] then begin`r`n`t`t`tEditorSaveProbeStartTick := CurrentTick;`r`n`t`t`tEditorSaveProbeCycles := 0;`r`n`t`tend;"
    $gamePlayLoop = $gamePlayLoop.Substring(0, $randomStartEnd) + $cycleStartCapture + $gamePlayLoop.Substring($randomStartEnd)
    $statInitAnchor = 'CurrentStatTicked := Board.StatCount + 1;'
    $statInitIndex = $gamePlayLoop.IndexOf($statInitAnchor, $randomStartEnd + $cycleStartCapture.Length, [StringComparison]::Ordinal)
    if ($statInitIndex -lt 0) { throw 'Could not locate GamePlayLoop initial stat position for E2-03 state capture.' }
    $statInitEnd = $statInitIndex + $statInitAnchor.Length
    $gamePlayLoop = $gamePlayLoop.Insert($statInitEnd,
        "`r`n`t`tif EditorSaveProbeMode in [9, 10, 11] then EditorSaveProbeCaptureState('P', EditorSaveProbeMode);")
    $cycleBoundaryAnchor = "`t`t`t`t`tCurrentStatTicked := 0;"
    if ([regex]::Matches($gamePlayLoop, [regex]::Escape($cycleBoundaryAnchor)).Count -ne 1) {
        throw 'Could not uniquely locate the GamePlayLoop logical-cycle boundary for EDSAVE capture.'
    }
    $cycleBoundaryCapture = $cycleBoundaryAnchor + "`r`n`t`t`t`t`tif EditorSaveProbeMode in [9, 10, 11] then Inc(EditorSaveProbeCycles);"
    $gamePlayLoop = $gamePlayLoop.Replace($cycleBoundaryAnchor, $cycleBoundaryCapture)
    $cycleBoundaryIndex = $gamePlayLoop.IndexOf($cycleBoundaryCapture, [StringComparison]::Ordinal)
    $cycleInputIndex = if ($cycleBoundaryIndex -ge 0) { $gamePlayLoop.IndexOf('InputUpdate;', $cycleBoundaryIndex + $cycleBoundaryCapture.Length, [StringComparison]::Ordinal) } else { -1 }
    if ($cycleBoundaryIndex -lt 0 -or $cycleInputIndex -lt 0) { throw 'Could not locate GamePlayLoop cycle input update for E2-03 state capture.' }
    $cycleInputEnd = $cycleInputIndex + 'InputUpdate;'.Length
    $cycleStateCapture = @'

					if EditorSaveProbeMode in [9, 10, 11] then begin
						if EditorSaveProbeCycles = 1 then
							EditorSaveProbeCaptureState('C', EditorSaveProbeMode * 10 + 1)
						else if EditorSaveProbeCycles = 2 then
							EditorSaveProbeCaptureState('F', EditorSaveProbeMode);
					end;
'@ -replace '\\t', "`t"
    $gamePlayLoop = $gamePlayLoop.Insert($cycleInputEnd, $cycleStateCapture)
    $stagedGame = $stagedGame.Substring(0, $gamePlayLoopStart) + $gamePlayLoop + $stagedGame.Substring($gameTitleLoopStart)


    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedVarsPath, $stagedVars, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedSoundsPath, $stagedSounds, [Text.UTF8Encoding]::new($false))
    try {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDSAVE.PAS') -Destination (Join-Path $saveStageRoot 'EDSAVE.PAS')
        $probeExe = Join-Path $saveStageBin 'EDSAVE.EXE'
        $compileLog = Join-Path $saveStageRoot 'EDSAVE.LOG'
        $probeOutput = Join-Path $saveStageRoot 'EDSAVE.OUT'
        $firstOutput = Join-Path $stageRoot 'EDSAVE.FIRST.OUT'
        $savedWorldPath = Join-Path $saveStageRoot 'SAVED.ZZT'
        $firstSavedWorldPath = Join-Path $stageRoot 'EDSAVESAV.FIRST.ZZT'
        $finalSavedWorldPath = Join-Path $stageRoot 'EDSAVESAV.ZZT'
        $savedGamePath = Join-Path $saveStageRoot 'SAVED.SAV'
        $emptySavedGamePath = Join-Path $saveStageRoot 'EMPTY.SAV'
        $cancelledSavedGamePath = Join-Path $saveStageRoot 'CANCEL.SAV'
        $playerTickOutputPath = Join-Path $saveStageRoot 'EDSTICK.OUT'
        $playerTickSavePath = Join-Path $saveStageRoot 'PLYSAVE.SAV'
        $playerTickKeyboardOutputPath = Join-Path $saveStageRoot 'EDSTKEY.OUT'
        $playerTickKeyboardSavePath = Join-Path $saveStageRoot 'PLS.SAV'
        $playerTickKeyboardCycleOutputPath = Join-Path $saveStageRoot 'EDSTCYC.OUT'
        $playerTickKeyboardSnapshotOutputPath = Join-Path $saveStageRoot 'EDSTSTA.OUT'
        $firstSavedGamePath = Join-Path $stageRoot 'EDSAVESAV.FIRST.SAV'
        $firstPlayerTickOutputPath = Join-Path $stageRoot 'EDSTICK.FIRST.OUT'
        $firstPlayerTickSavePath = Join-Path $stageRoot 'EDSTICK.FIRST.SAV'
        $firstPlayerTickKeyboardOutputPath = Join-Path $stageRoot 'EDSTKEY.FIRST.OUT'
        $firstPlayerTickKeyboardSavePath = Join-Path $stageRoot 'EDSTKEY.FIRST.SAV'
        $firstPlayerTickKeyboardCycleOutputPath = Join-Path $stageRoot 'EDSTCYC.FIRST.OUT'
        $firstPlayerTickKeyboardSnapshotOutputPath = Join-Path $stageRoot 'EDSTSTA.FIRST.OUT'
        $finalSavedGamePath = Join-Path $stageRoot 'EDSAVESAV.SAV'
        $finalPlayerTickKeyboardOutputPath = Join-Path $stageRoot 'EDSTKEY.OUT'
        $finalPlayerTickKeyboardSavePath = Join-Path $stageRoot 'EDSTKEY.SAV'
        $finalPlayerTickKeyboardCycleOutputPath = Join-Path $stageRoot 'EDSTCYC.OUT'
        $finalPlayerTickKeyboardSnapshotOutputPath = Join-Path $stageRoot 'EDSTSTA.OUT'
        $saveGameOutputPath = Join-Path $saveStageRoot 'SAVEGAME.OUT'
        $firstSaveGameOutputPath = Join-Path $stageRoot 'SAVEGAME.FIRST.OUT'
        $sessionNames = @('EDSAVEA', 'EDSAVEB')
        foreach ($sessionName in $sessionNames) {
            Remove-Item -LiteralPath $probeOutput -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $savedWorldPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $savedGamePath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $emptySavedGamePath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $cancelledSavedGamePath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickOutputPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickSavePath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickKeyboardOutputPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickKeyboardSavePath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickKeyboardCycleOutputPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $playerTickKeyboardSnapshotOutputPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $saveGameOutputPath -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $probeExe -Force -ErrorAction SilentlyContinue
            Write-Host "Compiling and running direct Turbo Pascal EditorAskSaveChanged probe: $sessionName"
            Invoke-DosboxSession $sessionName @(
                'TPC.EXE /B /EBIN /ISRC /USRC EDSAVE.PAS > EDSAVE.LOG',
                ('BIN' + [char]92 + 'EDSAVE.EXE')
            ) '3000' $saveStageRoot
            if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
                [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
                throw "Turbo Pascal EditorAskSaveChanged probe compilation failed. See $compileLog."
            }
            if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
                throw "Direct Pascal EditorAskSaveChanged probe did not write EDSAVE.OUT. See $saveStageRoot\EDSAVE.LOG."
            }
            if (-not (Test-Path -LiteralPath $savedWorldPath -PathType Leaf) -or
                (Get-Item -LiteralPath $savedWorldPath).Length -le 514) {
                throw "Original GameWorldSave did not produce the accepted-mode SAVED.ZZT file. See $saveStageRoot\EDSAVE.LOG."
            }
            if (-not (Test-Path -LiteralPath $savedGamePath -PathType Leaf) -or
                (Get-Item -LiteralPath $savedGamePath).Length -le 514) {
                throw "Original GameWorldSave did not produce the accepted-mode SAVED.SAV file. See $saveStageRoot\EDSAVE.LOG."
            }
            if (-not (Test-Path -LiteralPath $playerTickOutputPath -PathType Leaf) -or
                -not (Test-Path -LiteralPath $playerTickSavePath -PathType Leaf) -or
                (Get-Item -LiteralPath $playerTickSavePath).Length -le 514 -or
                -not (Test-Path -LiteralPath $playerTickKeyboardOutputPath -PathType Leaf) -or
                -not (Test-Path -LiteralPath $playerTickKeyboardSavePath -PathType Leaf) -or
                -not (Test-Path -LiteralPath $playerTickKeyboardCycleOutputPath -PathType Leaf) -or
                -not (Test-Path -LiteralPath $playerTickKeyboardSnapshotOutputPath -PathType Leaf) -or
                (Get-Item -LiteralPath $playerTickKeyboardSavePath).Length -le 514) {
                throw "Original GamePlayLoop in-game S-key path did not produce its deterministic PLYSAVE.SAV output. See $saveStageRoot\EDSAVE.LOG."
            }
            $playerTickText = [IO.File]::ReadAllText($playerTickOutputPath) -replace "`r`n", "`n"
            $expectedPlayerTickText = @(
                'PLAYER-ACCEPT PLYSAVE ORIGINAL 1 1 1 100 30 12 2 1',
                'PLAYER-EMPTY OLDNAME ORIGINAL 1 1 0 100 30 12 2 1',
                'PLAYER-CANCEL OLDNAME ORIGINAL 1 1 0 100 30 12 2 1'
            ) -join "`n"
            $expectedPlayerTickText += "`n"
            if ($playerTickText -cne $expectedPlayerTickText) {
                throw "Unexpected original GamePlayLoop in-game S-key route output: $playerTickText"
            }
            $keyboardRouteText = [IO.File]::ReadAllText($playerTickKeyboardOutputPath) -replace "`r`n", "`n"
            $keyboardRouteLines = @($keyboardRouteText.TrimEnd().Split("`n"))
            $keyboardExpectedRoutes = @(
                @{ Label = 'PLAYER-KEYBOARD'; Filename = 'PLS'; WorldSaveCalls = '1'; StateLabel = 'PLAYER-KEYBOARD-STATE' },
                @{ Label = 'PLAYER-KEYBOARD-EMPTY'; Filename = 'OLDNAME'; WorldSaveCalls = '0'; StateLabel = 'PLAYER-KEYBOARD-EMPTY-STATE' },
                @{ Label = 'PLAYER-KEYBOARD-CANCEL'; Filename = 'OLDNAME'; WorldSaveCalls = '0'; StateLabel = 'PLAYER-KEYBOARD-CANCEL-STATE' }
            )
            if ($keyboardRouteLines.Count -ne 6) {
                throw "Expected three typed-key GamePlayLoop save routes and state rows, got $($keyboardRouteLines.Count) lines."
            }
            for ($routeIndex = 0; $routeIndex -lt $keyboardExpectedRoutes.Count; $routeIndex++) {
                $route = $keyboardExpectedRoutes[$routeIndex]
                $routeFields = $keyboardRouteLines[$routeIndex * 2] -split '\s+'
                $stateFields = $keyboardRouteLines[$routeIndex * 2 + 1] -split '\s+'
                $expectedState = @($route.StateLabel, '0', '1', '0', '1', '0', '0', '0', '0', '0', '0')
                if ($routeFields.Count -ne 11 -or $stateFields.Count -ne 11 -or
                    $routeFields[0] -cne $route.Label -or $routeFields[1] -cne $route.Filename -or
                    $routeFields[2] -cne 'ORIGINAL' -or $routeFields[3] -cne '1' -or
                    $routeFields[4] -cne '1' -or $routeFields[5] -cne $route.WorldSaveCalls -or
                    $routeFields[6] -cne '100' -or $routeFields[7] -cne '30' -or $routeFields[8] -cne '12' -or
                    $routeFields[9] -notmatch '^\d+$' -or $routeFields[10] -cne '1' -or
                    -not [Linq.Enumerable]::SequenceEqual([string[]]$stateFields, [string[]]$expectedState)) {
                    throw "Unexpected original typed-key GamePlayLoop $($route.Label) state: $($keyboardRouteLines[$routeIndex * 2]) | $($keyboardRouteLines[$routeIndex * 2 + 1])"
                }
            }
            if ((Test-Path -LiteralPath (Join-Path $saveStageRoot 'OLDNAME.SAV')) -or
                (Test-Path -LiteralPath (Join-Path $saveStageRoot '.SAV'))) {
                throw 'Original GamePlayLoop in-game S-key path created a save for an empty or cancelled filename.'
            }
            $saveGameRows = [IO.File]::ReadAllLines($saveGameOutputPath)
            $expectedSaveGameRows = @(
                'ACCEPT SAVED ORIGINAL 1 1 1',
                'EMPTY EMPTY ORIGINAL 1 1 0',
                'ESCAPE CANCEL ORIGINAL 1 1 0'
            )
            if ($saveGameRows.Count -ne $expectedSaveGameRows.Count -or
                -not [Linq.Enumerable]::SequenceEqual([string[]]$saveGameRows, [string[]]$expectedSaveGameRows)) {
                throw "Unexpected original GameWorldSave .SAV result: $([string]::Join('; ', $saveGameRows))"
            }
            if ((Test-Path -LiteralPath $emptySavedGamePath) -or (Test-Path -LiteralPath $cancelledSavedGamePath)) {
                throw 'Original GameWorldSave created an .SAV file for an empty name or an Escape cancellation.'
            }
            if ($sessionName -eq 'EDSAVEA') {
                Copy-Item -LiteralPath $probeOutput -Destination $firstOutput -Force
                Copy-Item -LiteralPath $savedWorldPath -Destination $firstSavedWorldPath -Force
                Copy-Item -LiteralPath $savedGamePath -Destination $firstSavedGamePath -Force
                Copy-Item -LiteralPath $saveGameOutputPath -Destination $firstSaveGameOutputPath -Force
                Copy-Item -LiteralPath $playerTickOutputPath -Destination $firstPlayerTickOutputPath -Force
                Copy-Item -LiteralPath $playerTickSavePath -Destination $firstPlayerTickSavePath -Force
                Copy-Item -LiteralPath $playerTickKeyboardOutputPath -Destination $firstPlayerTickKeyboardOutputPath -Force
                Copy-Item -LiteralPath $playerTickKeyboardSavePath -Destination $firstPlayerTickKeyboardSavePath -Force
                Copy-Item -LiteralPath $playerTickKeyboardCycleOutputPath -Destination $firstPlayerTickKeyboardCycleOutputPath -Force
                Copy-Item -LiteralPath $playerTickKeyboardSnapshotOutputPath -Destination $firstPlayerTickKeyboardSnapshotOutputPath -Force
            } else {
                $first = [IO.File]::ReadAllBytes($firstOutput)
                $second = [IO.File]::ReadAllBytes($probeOutput)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$first, [byte[]]$second)) {
                    throw 'EditorAskSaveChanged output differed across two fresh DOSBox-X sessions.'
                }
                $firstSave = [IO.File]::ReadAllBytes($firstSavedWorldPath)
                $secondSave = [IO.File]::ReadAllBytes($savedWorldPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstSave, [byte[]]$secondSave)) {
                    throw 'Original EditorAskSaveChanged .ZZT save bytes differed across two fresh DOSBox-X sessions.'
                }
                $firstGameSave = [IO.File]::ReadAllBytes($firstSavedGamePath)
                $secondGameSave = [IO.File]::ReadAllBytes($savedGamePath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstGameSave, [byte[]]$secondGameSave)) {
                    throw 'Original GameWorldSave .SAV bytes differed across two fresh DOSBox-X sessions.'
                }
                $firstSaveGameOutput = [IO.File]::ReadAllBytes($firstSaveGameOutputPath)
                $secondSaveGameOutput = [IO.File]::ReadAllBytes($saveGameOutputPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstSaveGameOutput, [byte[]]$secondSaveGameOutput)) {
                    throw 'Original GameWorldSave .SAV state output differed across two fresh DOSBox-X sessions.'
                }
                $firstPlayerTickOutput = [IO.File]::ReadAllBytes($firstPlayerTickOutputPath)
                $secondPlayerTickOutput = [IO.File]::ReadAllBytes($playerTickOutputPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstPlayerTickOutput, [byte[]]$secondPlayerTickOutput)) {
                    throw 'Original ElementPlayerTick S-key output differed across two fresh DOSBox-X sessions.'
                }
                $firstPlayerTickSave = [IO.File]::ReadAllBytes($firstPlayerTickSavePath)
                $secondPlayerTickSave = [IO.File]::ReadAllBytes($playerTickSavePath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstPlayerTickSave, [byte[]]$secondPlayerTickSave)) {
                    throw 'Original ElementPlayerTick S-key .SAV bytes differed across two fresh DOSBox-X sessions.'
                }
                $firstKeyboardRoute = [IO.File]::ReadAllBytes($firstPlayerTickKeyboardOutputPath)
                $secondKeyboardRoute = [IO.File]::ReadAllBytes($playerTickKeyboardOutputPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstKeyboardRoute, [byte[]]$secondKeyboardRoute)) {
                    throw 'Original typed-key GamePlayLoop output differed across two fresh DOSBox-X sessions.'
                }
                $firstKeyboardSave = [IO.File]::ReadAllBytes($firstPlayerTickKeyboardSavePath)
                $secondKeyboardSave = [IO.File]::ReadAllBytes($playerTickKeyboardSavePath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstKeyboardSave, [byte[]]$secondKeyboardSave)) {
                    throw 'Original typed-key GamePlayLoop save bytes differed across two fresh DOSBox-X sessions.'
                }
                $firstKeyboardCycles = [IO.File]::ReadAllBytes($firstPlayerTickKeyboardCycleOutputPath)
                $secondKeyboardCycles = [IO.File]::ReadAllBytes($playerTickKeyboardCycleOutputPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstKeyboardCycles, [byte[]]$secondKeyboardCycles)) {
                    throw 'Original typed-key GamePlayLoop cycle checkpoints differed across two fresh DOSBox-X sessions.'
                }
                $firstKeyboardSnapshots = [IO.File]::ReadAllBytes($firstPlayerTickKeyboardSnapshotOutputPath)
                $secondKeyboardSnapshots = [IO.File]::ReadAllBytes($playerTickKeyboardSnapshotOutputPath)
                if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstKeyboardSnapshots, [byte[]]$secondKeyboardSnapshots)) {
                    throw 'Original typed-key GamePlayLoop full state snapshots differed across two fresh DOSBox-X sessions.'
                }
            }
        }
        $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\EDSAVE.OUT'
        if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
            throw "Pinned direct-Pascal EditorAskSaveChanged output is missing: $pinnedOutput"
        }
        # Git normalizes text fixtures to LF while DOSBox writes CRLF. Compare
        # the captured rows independent of checkout line-ending conversion.
        $actualText = [IO.File]::ReadAllText($probeOutput) -replace "`r`n", "`n"
        $pinnedText = [IO.File]::ReadAllText($pinnedOutput) -replace "`r`n", "`n"
        if ($actualText -cne $pinnedText) {
            throw 'Direct Pascal EditorAskSaveChanged output differs from the pinned oracle capture.'
        }
        $pinnedGameSave = Join-Path $PSScriptRoot 'oracle-outputs\EDSAVESAV.SAV'
        if (-not (Test-Path -LiteralPath $pinnedGameSave -PathType Leaf)) {
            throw "Pinned direct-Pascal GameWorldSave output is missing: $pinnedGameSave"
        }
        $actualGameSave = [IO.File]::ReadAllBytes($savedGamePath)
        $expectedGameSave = [IO.File]::ReadAllBytes($pinnedGameSave)
        if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$actualGameSave, [byte[]]$expectedGameSave)) {
            throw 'Direct Pascal GameWorldSave .SAV bytes differ from the pinned oracle capture.'
        }
        $pinnedSavePaths = Join-Path $PSScriptRoot 'oracle-outputs\EDSAVEPATHS.OUT'
        if (-not (Test-Path -LiteralPath $pinnedSavePaths -PathType Leaf)) {
            throw "Pinned direct-Pascal GameWorldSave route output is missing: $pinnedSavePaths"
        }
        $actualSavePathsText = [IO.File]::ReadAllText($saveGameOutputPath) -replace "`r`n", "`n"
        $pinnedSavePathsText = [IO.File]::ReadAllText($pinnedSavePaths) -replace "`r`n", "`n"
        if ($actualSavePathsText -cne $pinnedSavePathsText) {
            throw 'Direct Pascal GameWorldSave accepted/empty/Escape route output differs from the pinned oracle capture.'
        }
        Copy-Item -LiteralPath $probeOutput -Destination (Join-Path $stageRoot 'EDSAVE.OUT') -Force
        Copy-Item -LiteralPath $savedWorldPath -Destination $finalSavedWorldPath -Force
        Copy-Item -LiteralPath $savedGamePath -Destination $finalSavedGamePath -Force
        Copy-Item -LiteralPath $saveGameOutputPath -Destination (Join-Path $stageRoot 'SAVEGAME.OUT') -Force
        Copy-Item -LiteralPath $playerTickOutputPath -Destination (Join-Path $stageRoot 'EDSTICK.OUT') -Force
        Copy-Item -LiteralPath $playerTickSavePath -Destination (Join-Path $stageRoot 'EDSTICK.SAV') -Force
        Copy-Item -LiteralPath $playerTickKeyboardOutputPath -Destination $finalPlayerTickKeyboardOutputPath -Force
        Copy-Item -LiteralPath $playerTickKeyboardSavePath -Destination $finalPlayerTickKeyboardSavePath -Force
        Copy-Item -LiteralPath $playerTickKeyboardCycleOutputPath -Destination $finalPlayerTickKeyboardCycleOutputPath -Force
        Copy-Item -LiteralPath $playerTickKeyboardSnapshotOutputPath -Destination $finalPlayerTickKeyboardSnapshotOutputPath -Force
        $pinnedPlayerTickOutput = Join-Path $PSScriptRoot 'oracle-outputs\EDSTICK.OUT'
        $pinnedPlayerTickSave = Join-Path $PSScriptRoot 'oracle-outputs\EDSTICK.SAV'
        if (-not (Test-Path -LiteralPath $pinnedPlayerTickOutput -PathType Leaf) -or
            -not (Test-Path -LiteralPath $pinnedPlayerTickSave -PathType Leaf)) {
            throw 'Pinned direct-Pascal ElementPlayerTick S-key output is missing.'
        }
        $actualPlayerTickText = [IO.File]::ReadAllText((Join-Path $stageRoot 'EDSTICK.OUT')) -replace "`r`n", "`n"
        $pinnedPlayerTickText = [IO.File]::ReadAllText($pinnedPlayerTickOutput) -replace "`r`n", "`n"
        if ($actualPlayerTickText -cne $pinnedPlayerTickText) {
            throw 'Direct Pascal ElementPlayerTick S-key output differs from the pinned oracle capture.'
        }
        if (-not [Linq.Enumerable]::SequenceEqual(
            [byte[]][IO.File]::ReadAllBytes((Join-Path $stageRoot 'EDSTICK.SAV')),
            [byte[]][IO.File]::ReadAllBytes($pinnedPlayerTickSave))) {
            throw 'Direct Pascal ElementPlayerTick S-key .SAV bytes differ from the pinned oracle capture.'
        }
        $pinnedKeyboardOutput = Join-Path $PSScriptRoot 'oracle-outputs\EDSTKEY.OUT'
        $pinnedKeyboardSave = Join-Path $PSScriptRoot 'oracle-outputs\EDSTKEY.SAV'
        $pinnedKeyboardCycles = Join-Path $PSScriptRoot 'oracle-outputs\EDSTCYC.OUT'
        if ($CaptureE2_03KeyboardOracle) {
            Write-Host "E2-03 typed-key oracle captured in two fresh DOSBox-X sessions; cycle output: $finalPlayerTickKeyboardCycleOutputPath; full save-route snapshots: $finalPlayerTickKeyboardSnapshotOutputPath"
        } else {
            if (-not (Test-Path -LiteralPath $pinnedKeyboardOutput -PathType Leaf) -or
                -not (Test-Path -LiteralPath $pinnedKeyboardSave -PathType Leaf)) {
                throw 'Pinned direct-Pascal typed-key player-save output is missing; use -CaptureE2_03KeyboardOracle to inspect a fresh two-session capture before pinning.'
            }
            $actualKeyboardText = [IO.File]::ReadAllText($finalPlayerTickKeyboardOutputPath) -replace "`r`n", "`n"
            $pinnedKeyboardText = [IO.File]::ReadAllText($pinnedKeyboardOutput) -replace "`r`n", "`n"
            if ($actualKeyboardText -cne $pinnedKeyboardText) {
                throw 'Direct Pascal typed-key player-save output differs from the pinned oracle capture.'
            }
            if (-not [Linq.Enumerable]::SequenceEqual(
                [byte[]][IO.File]::ReadAllBytes($finalPlayerTickKeyboardSavePath),
                [byte[]][IO.File]::ReadAllBytes($pinnedKeyboardSave))) {
                throw 'Direct Pascal typed-key player-save bytes differ from the pinned oracle capture.'
            }
            if (-not (Test-Path -LiteralPath $pinnedKeyboardCycles -PathType Leaf)) {
                throw 'Pinned direct-Pascal typed-key player-save cycle output is missing; use -CaptureE2_03KeyboardOracle to inspect a fresh two-session capture before pinning.'
            }
            $actualKeyboardCycles = [IO.File]::ReadAllText($finalPlayerTickKeyboardCycleOutputPath) -replace "`r`n", "`n"
            $pinnedKeyboardCyclesText = [IO.File]::ReadAllText($pinnedKeyboardCycles) -replace "`r`n", "`n"
            if ($actualKeyboardCycles -cne $pinnedKeyboardCyclesText) {
                throw 'Direct Pascal typed-key player-save cycle output differs from the pinned oracle capture.'
            }
            $pinnedKeyboardSnapshots = Join-Path $PSScriptRoot 'oracle-outputs\EDSTSTA.OUT'
            if (-not (Test-Path -LiteralPath $pinnedKeyboardSnapshots -PathType Leaf)) {
                throw 'Pinned direct-Pascal typed-key player-save full-state snapshots are missing.'
            }
            $actualKeyboardSnapshots = [IO.File]::ReadAllText($finalPlayerTickKeyboardSnapshotOutputPath) -replace "`r`n", "`n"
            $pinnedKeyboardSnapshotsText = [IO.File]::ReadAllText($pinnedKeyboardSnapshots) -replace "`r`n", "`n"
            if ($actualKeyboardSnapshots -cne $pinnedKeyboardSnapshotsText) {
                throw 'Direct Pascal typed-key player-save full-state snapshots differ from the pinned oracle capture.'
            }
        }
        $script:editorSaveChangedWorldOutput = $finalSavedWorldPath
        $script:editorGameSaveOutput = $finalSavedGamePath
        $script:playerTickGameSaveOutput = Join-Path $stageRoot 'EDSTICK.SAV'
        $script:e2_03PlayerSaveInputOutput = $finalPlayerTickKeyboardSavePath
        $script:e2_03PlayerSaveStateOutput = $finalPlayerTickKeyboardOutputPath
        $script:e2_03PlayerSaveCycleOutput = $finalPlayerTickKeyboardCycleOutputPath
        $script:e2_03PlayerSaveSnapshotOutput = $finalPlayerTickKeyboardSnapshotOutputPath
        return (Join-Path $stageRoot 'EDSAVE.OUT')
    } finally {
        [IO.File]::WriteAllText($stagedEditorPath, $editorOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedGamePath, $gameOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedVarsPath, $varsOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedInputPath, $inputOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedSoundsPath, $soundsOriginal, [Text.UTF8Encoding]::new($false))
    }
}

function Invoke-EditorBoardSelectProbe {
    # Keep the reference source untouched. A staged key tape supplies B, DOWN,
    # ENTER through the real InputUpdate/TextWindowSelect path, and a one-shot
    # exit is added only after the real EditorLoop board-switch branch returns.
    $boardStageRoot = Join-Path $stageRoot 'EDBSCLEAN'
    $boardStageSource = Join-Path $boardStageRoot 'SRC'
    $boardStageBin = Join-Path $boardStageRoot 'BIN'
    if (Test-Path -LiteralPath $boardStageRoot) {
        $resolvedBoardStage = (Resolve-Path -LiteralPath $boardStageRoot).Path
        if (-not $resolvedBoardStage.StartsWith(($stageRoot.TrimEnd([char]92) + [string][char]92), [StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to replace a board-select staging directory outside the verification stage: $resolvedBoardStage"
        }
        Remove-Item -LiteralPath $resolvedBoardStage -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $boardStageSource, $boardStageBin | Out-Null
    Copy-Item -Path (Join-Path (Join-Path $sourceRoot 'SRC') '*') -Destination $boardStageSource -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $boardStageRoot
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $boardStageRoot

    $stagedEditorPath = Join-Path $boardStageSource 'EDITOR.PAS'
    $stagedInputPath = Join-Path $boardStageSource 'INPUT.PAS'
    $editorOriginal = [IO.File]::ReadAllText($stagedEditorPath)
    $inputOriginal = [IO.File]::ReadAllText($stagedInputPath)
    $editorLoopIndex = $editorOriginal.LastIndexOf('procedure EditorLoop;', [StringComparison]::Ordinal)
    if ($editorLoopIndex -lt 0) { throw 'Could not locate staged EditorLoop for EDBSEL.' }
    $editorHead = $editorOriginal.Substring(0, $editorLoopIndex)
    $editorLoop = $editorOriginal.Substring($editorLoopIndex)
    $tab = [string][char]9
    $newline = [string][char]13 + [char]10
    $dirtyAnchor = ($tab * 2) + 'wasModified: boolean;'
    $exitAnchor = ($tab * 2) + 'editorExitRequested := false;'
    $boardChangeAnchor = 'BoardChange(i);'
    $loopExitAnchor = ($tab * 2) + 'until editorExitRequested;'
    if (-not $editorLoop.Contains($dirtyAnchor) -or -not $editorLoop.Contains($exitAnchor) -or
        -not $editorLoop.Contains($boardChangeAnchor) -or -not $editorLoop.Contains($loopExitAnchor)) {
        throw 'Could not locate the EditorLoop variable, initialization, B branch, or exit anchors for EDBSEL.'
    }
    $editorLoop = $editorLoop.Replace($dirtyAnchor, $dirtyAnchor + $newline + ($tab * 2) + 'editorBoardSelectProbeExit: boolean;')
    $exitIndex = $editorLoop.IndexOf($exitAnchor, [StringComparison]::Ordinal)
    $editorLoop = $editorLoop.Insert($exitIndex + $exitAnchor.Length, $newline + ($tab * 2) + 'editorBoardSelectProbeExit := false;')
    $boardChangeIndex = $editorLoop.IndexOf($boardChangeAnchor, [StringComparison]::Ordinal)
    $editorLoop = $editorLoop.Insert($boardChangeIndex + $boardChangeAnchor.Length, $newline + ($tab * 7) + 'editorBoardSelectProbeExit := true;')
    $editorLoop = $editorLoop.Replace($loopExitAnchor, ($tab * 2) + 'until editorExitRequested or editorBoardSelectProbeExit;')
    $stagedEditor = $editorHead + $editorLoop

    $interfaceAnchor = "`tprocedure InputUpdate;"
    if (-not $inputOriginal.Contains($interfaceAnchor)) { throw 'Could not locate INPUT.PAS interface for EDBSEL key tape.' }
    $stagedInput = $inputOriginal.Replace($interfaceAnchor,
        $interfaceAnchor + "`r`n`tprocedure InputProbeSetEditorTape(tape: string);`r`n`tfunction InputProbeGetEditorTape: string;")
    $bufferAnchor = "`tInputKeyBuffer: string;"
    if (-not $stagedInput.Contains($bufferAnchor)) { throw 'Could not locate INPUT.PAS key buffer for EDBSEL.' }
    $stagedInput = $stagedInput.Replace($bufferAnchor,
        $bufferAnchor + "`r`n`tInputProbeEditorTape: string;`r`n`tInputProbeEditorTapeEnabled: boolean;")
    $inputUpdateAnchor = 'procedure InputUpdate;'
    $inputUpdateIndex = $stagedInput.LastIndexOf($inputUpdateAnchor, [StringComparison]::Ordinal)
    if ($inputUpdateIndex -lt 0) { throw 'Could not locate implementation InputUpdate for EDBSEL.' }
    $inputHelpers = @'
procedure InputProbeSetEditorTape(tape: string);
begin
	InputProbeEditorTape := tape;
	InputProbeEditorTapeEnabled := true;
end;

function InputProbeGetEditorTape: string;
begin
	InputProbeGetEditorTape := InputProbeEditorTape;
end;

'@
    $stagedInput = $stagedInput.Insert($inputUpdateIndex, $inputHelpers)
    $inputUpdateIndex = $stagedInput.LastIndexOf($inputUpdateAnchor, [StringComparison]::Ordinal)
    $inputInitIndex = $stagedInput.IndexOf('function InputInitMouse: boolean;', $inputUpdateIndex, [StringComparison]::Ordinal)
    if ($inputUpdateIndex -lt 0 -or $inputInitIndex -lt 0) { throw 'Could not bound INPUT.PAS InputUpdate for EDBSEL.' }
    $inputUpdateText = $stagedInput.Substring($inputUpdateIndex, $inputInitIndex - $inputUpdateIndex)
    $inputEndOffset = $inputUpdateText.LastIndexOf('end;', [StringComparison]::Ordinal)
    if ($inputEndOffset -lt 0) { throw 'Could not locate INPUT.PAS InputUpdate end for EDBSEL.' }
    $inputTapeHook = @'
		if InputProbeEditorTapeEnabled then begin
			InputDeltaX := 0;
			InputDeltaY := 0;
			InputShiftPressed := false;
			if Length(InputProbeEditorTape) <> 0 then begin
				InputKeyPressed := InputProbeEditorTape[1];
				if Length(InputProbeEditorTape) = 1 then
					InputProbeEditorTape := ''
				else
					InputProbeEditorTape := Copy(InputProbeEditorTape, 2, Length(InputProbeEditorTape) - 1);
				case InputKeyPressed of
					KEY_UP: InputDeltaY := -1;
					KEY_DOWN: InputDeltaY := 1;
					KEY_LEFT: InputDeltaX := -1;
					KEY_RIGHT: InputDeltaX := 1;
				end;
			end else
				InputKeyPressed := #0;
		end;
'@
    $stagedInput = $stagedInput.Insert($inputUpdateIndex + $inputEndOffset, $inputTapeHook)

    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    try {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDBSEL.PAS') -Destination (Join-Path $boardStageRoot 'EDBSEL.PAS')
        Write-Host 'Compiling and running direct Pascal EditorLoop board-selection probe: EDBSEL'
        Invoke-DosboxSession 'EDBSEL' @(
            'TPC.EXE /B /EBIN /ISRC /USRC EDBSEL.PAS > EDBSEL.LOG',
            ('BIN' + [char]92 + 'EDBSEL.EXE')
        ) '3000' $boardStageRoot
        $probeExe = Join-Path $boardStageBin 'EDBSEL.EXE'
        $compileLog = Join-Path $boardStageRoot 'EDBSEL.LOG'
        $probeOutput = Join-Path $boardStageRoot 'EDBSEL.OUT'
        if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
            throw "Turbo Pascal EditorLoop board-selection probe compilation failed. See $compileLog."
        }
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal EditorLoop board-selection probe did not write EDBSEL.OUT. See $boardStageRoot\EDBSEL.LOG."
        }
        $stageOutput = Join-Path $stageRoot 'EDBSEL.OUT'
        Copy-Item -LiteralPath $probeOutput -Destination $stageOutput -Force
        return $stageOutput
    } finally {
        [IO.File]::WriteAllText($stagedEditorPath, $editorOriginal, [Text.UTF8Encoding]::new($false))
        [IO.File]::WriteAllText($stagedInputPath, $inputOriginal, [Text.UTF8Encoding]::new($false))
    }
}

function Set-TextWindowEditCheckpointHooks([string]$SourceDirectory) {
    $stagedTxtWindPath = Join-Path $SourceDirectory 'TXTWIND.PAS'
    $stagedTxtWind = [IO.File]::ReadAllText($stagedTxtWindPath)
    $newline = if ($stagedTxtWind.Contains("`r`n")) { "`r`n" } else { "`n" }

    $stateTypeAnchor = 'TTextWindowState = record'
    $probeType = @'
	TTextWindowEditProbeCheckpoint = record
		Key: byte;
		LinePos, CharPos, LineCount: integer;
		InsertMode: boolean;
		LineLength: array[1 .. 4] of byte;
		LineByte: array[1 .. 4, 1 .. 50] of byte;
	end;
'@
    if (-not $stagedTxtWind.Contains($stateTypeAnchor)) { throw 'Could not locate TTextWindowState for E2-09 key checkpoints.' }
    $stagedTxtWind = $stagedTxtWind.Replace($stateTypeAnchor, $probeType + $newline + $stateTypeAnchor)

    $probeVarAnchor = "`t`tTextWindowRejected: boolean;"
    $probeVarAddition = $probeVarAnchor + $newline + "`t`tTextWindowEditProbeEnabled: boolean;" + $newline +
        "`t`tTextWindowEditProbeCount: integer;" + $newline +
        "`t`tTextWindowEditProbeData: array[1 .. 23] of TTextWindowEditProbeCheckpoint;" + $newline +
        "`t`tTextWindowSaveProbeRewriteResult, TextWindowSaveProbeWriteResult: integer;"
    if (-not $stagedTxtWind.Contains($probeVarAnchor)) { throw 'Could not locate text-window globals for E2-09 key checkpoints.' }
    $stagedTxtWind = $stagedTxtWind.Replace($probeVarAnchor, $probeVarAddition)

    $interfaceEditAnchor = "`tprocedure TextWindowEdit(var state: TTextWindowState);"
    $interfaceEditIndex = $stagedTxtWind.IndexOf($interfaceEditAnchor, [StringComparison]::Ordinal)
    if ($interfaceEditIndex -lt 0) { throw 'Could not locate the TextWindowEdit interface for E2-09 key checkpoints.' }
    $stagedTxtWind = $stagedTxtWind.Insert($interfaceEditIndex + $interfaceEditAnchor.Length,
        $newline + "`tprocedure TextWindowEditProbeReset;")

    $implementationEditAnchor = 'procedure TextWindowEdit(var state: TTextWindowState);'
    $implementationEditIndex = $stagedTxtWind.LastIndexOf($implementationEditAnchor, [StringComparison]::Ordinal)
    if ($implementationEditIndex -lt 0) { throw 'Could not locate TextWindowEdit implementation for E2-09 key checkpoints.' }
    $probeImplementation = @'
procedure TextWindowEditProbeReset;
begin
	TextWindowEditProbeCount := 0;
	TextWindowEditProbeEnabled := true;
end;
'@
    $probeImplementation = $probeImplementation -replace '\r?\n', $newline
    $stagedTxtWind = $stagedTxtWind.Insert($implementationEditIndex, $probeImplementation)
    $implementationEditIndex = $stagedTxtWind.LastIndexOf($implementationEditAnchor, [StringComparison]::Ordinal)
    $localCharPosAnchor = "`t`tcharPos: integer;"
    $localCharPosIndex = $stagedTxtWind.IndexOf($localCharPosAnchor, $implementationEditIndex, [StringComparison]::Ordinal)
    if ($localCharPosIndex -lt 0) { throw 'Could not locate TextWindowEdit local variables for E2-09 key checkpoints.' }
    $stagedTxtWind = $stagedTxtWind.Insert($localCharPosIndex + $localCharPosAnchor.Length,
        $newline + "`t`tprobeStep, probeLine, probeChar: integer;")
    $implementationEditIndex = $stagedTxtWind.LastIndexOf($implementationEditAnchor, [StringComparison]::Ordinal)
    $probeUntilAnchor = 'until InputKeyPressed = KEY_ESCAPE;'
    $probeUntilIndex = $stagedTxtWind.IndexOf($probeUntilAnchor, $implementationEditIndex, [StringComparison]::Ordinal)
    if ($probeUntilIndex -lt 0) { throw 'Could not locate TextWindowEdit loop end for E2-09 key checkpoints.' }
    $probeUntilLineStart = $stagedTxtWind.LastIndexOf($newline, $probeUntilIndex, [StringComparison]::Ordinal) + $newline.Length
    $capture = @'
				if TextWindowEditProbeEnabled and (TextWindowEditProbeCount < 23) then begin
					TextWindowEditProbeCount := TextWindowEditProbeCount + 1;
					probeStep := TextWindowEditProbeCount;
					TextWindowEditProbeData[probeStep].Key := Ord(InputKeyPressed);
					TextWindowEditProbeData[probeStep].LinePos := state.LinePos;
					TextWindowEditProbeData[probeStep].CharPos := charPos;
					TextWindowEditProbeData[probeStep].LineCount := state.LineCount;
					TextWindowEditProbeData[probeStep].InsertMode := insertMode;
					for probeLine := 1 to 4 do begin
						TextWindowEditProbeData[probeStep].LineLength[probeLine] := 0;
						for probeChar := 1 to 50 do
							TextWindowEditProbeData[probeStep].LineByte[probeLine, probeChar] := 0;
						if probeLine <= state.LineCount then begin
							TextWindowEditProbeData[probeStep].LineLength[probeLine] := Length(state.Lines[probeLine]^);
						for probeChar := 1 to TextWindowEditProbeData[probeStep].LineLength[probeLine] do
							TextWindowEditProbeData[probeStep].LineByte[probeLine, probeChar] := Ord(state.Lines[probeLine]^[probeChar]);
						end;
					end;
				end;
'@
    $capture = $capture -replace '\r?\n', $newline
    $stagedTxtWind = $stagedTxtWind.Insert($probeUntilLineStart,
        $capture)

    # Preserve each original IOResult call while exposing its consumed value.
    # This lets the direct probe distinguish a failed Rewrite from a skipped edit.
    $saveImplementationAnchor = 'procedure TextWindowSaveFile(filename: TTextWindowLine; var state: TTextWindowState);'
    $saveImplementationIndex = $stagedTxtWind.LastIndexOf($saveImplementationAnchor, [StringComparison]::Ordinal)
    if ($saveImplementationIndex -lt 0) { throw 'Could not locate TextWindowSaveFile for its non-semantic IOResult capture.' }
    $rewriteResultAnchor = 'if IOResult <> 0 then exit;'
    $rewriteResultIndex = $stagedTxtWind.IndexOf($rewriteResultAnchor, $saveImplementationIndex, [StringComparison]::Ordinal)
    if ($rewriteResultIndex -lt 0) { throw 'Could not locate TextWindowSaveFile Rewrite IOResult for capture.' }
    $stagedTxtWind = $stagedTxtWind.Remove($rewriteResultIndex, $rewriteResultAnchor.Length).Insert(
        $rewriteResultIndex,
        "TextWindowSaveProbeRewriteResult := IOResult;" + $newline + "`t`t`tif TextWindowSaveProbeRewriteResult <> 0 then exit;")
    $writeResultIndex = $stagedTxtWind.IndexOf('WriteLn(f, Lines[i]^);', $saveImplementationIndex, [StringComparison]::Ordinal)
    if ($writeResultIndex -lt 0) { throw 'Could not locate TextWindowSaveFile WriteLn for its IOResult capture.' }
    $writeResultAnchorIndex = $stagedTxtWind.IndexOf($rewriteResultAnchor, $writeResultIndex, [StringComparison]::Ordinal)
    if ($writeResultAnchorIndex -lt 0) { throw 'Could not locate TextWindowSaveFile WriteLn IOResult for capture.' }
    $stagedTxtWind = $stagedTxtWind.Remove($writeResultAnchorIndex, $rewriteResultAnchor.Length).Insert(
        $writeResultAnchorIndex,
        "TextWindowSaveProbeWriteResult := IOResult;" + $newline + "`t`t`t`tif TextWindowSaveProbeWriteResult <> 0 then exit;")
    [IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))
}

function Invoke-EditorStatSettingsProbe {
    # Keep the oracle source untouched. The staged InputUpdate tape supplies
    # deterministic keys through the original EditorLoop and sidebar prompts;
    # capture and exit occur only after the original EditorEditStat returns.
    $probeName = if ($EditorStatTextBranchesOnly) { 'EDTBRCH' } elseif ($EditorStatTextOnly) { 'EDTEXT' } elseif ($EditorStatDirectionOnly) { 'EDDIR' } elseif ($EditorStatBoardOnly) { 'EDBOARD' } else { 'EDPARM' }
    $probeElement = if ($EditorStatTextOnly -or $EditorStatTextBranchesOnly) { 'E_SCROLL' } elseif ($EditorStatDirectionOnly) { 'E_DUPLICATOR' } elseif ($EditorStatBoardOnly) { 'E_PASSAGE' } else { 'E_TIGER' }
    $statStageRoot = Join-Path $stageRoot 'EDITORSTATSTAGE'
    $statStageSource = Join-Path $statStageRoot 'SRC'
    $statStageBin = Join-Path $statStageRoot 'BIN'
    if (Test-Path -LiteralPath $statStageRoot) {
        $resolvedStatStage = (Resolve-Path -LiteralPath $statStageRoot).Path
        if (-not $resolvedStatStage.StartsWith(($stageRoot.TrimEnd([char]92) + [string][char]92), [StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to replace an editor-stat staging directory outside the verification stage: $resolvedStatStage"
        }
        Remove-Item -LiteralPath $resolvedStatStage -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $statStageSource, $statStageBin | Out-Null
    Copy-Item -Path (Join-Path (Join-Path $sourceRoot 'SRC') '*') -Destination $statStageSource -Recurse -Force
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TPC.EXE') -Destination $statStageRoot
    Copy-Item -LiteralPath (Join-Path $PascalToolchain 'TURBO.TPL') -Destination $statStageRoot

    $stagedEditorPath = Join-Path $statStageSource 'EDITOR.PAS'
    $stagedInputPath = Join-Path $statStageSource 'INPUT.PAS'
    $stagedEditor = [IO.File]::ReadAllText($stagedEditorPath)
    $stagedInput = [IO.File]::ReadAllText($stagedInputPath)
    $editorLoopIndex = $stagedEditor.LastIndexOf('procedure EditorLoop;', [StringComparison]::Ordinal)
    $dirtyAnchor = "`t`twasModified: boolean;"
    $elementInitAnchor = 'InitElementsEditor;'
    $statEditAnchor = 'EditorEditStat(GetStatIdAt(cursorX, cursorY));'
    if ($editorLoopIndex -lt 0 -or -not $stagedEditor.Contains($dirtyAnchor)) {
        throw 'Could not locate EditorLoop local state for EDPARM capture.'
    }
    $newline = "`r`n"
    $stagedEditor = $stagedEditor.Replace($dirtyAnchor,
        $dirtyAnchor + $newline + "`t`teditorStatProbeOutput: text;" +
        $newline + "`t`teditorStatTextProbeI: integer;" +
        $newline + "`t`teditorStatTextProbePtr: pointer;" +
        $newline + "`t`teditorStatTextProbeByte: byte;" +
        $newline + "`t`teditorStatTextSeed: string[4];")
    $elementInitIndex = $stagedEditor.IndexOf($elementInitAnchor, $editorLoopIndex, [StringComparison]::Ordinal)
    if ($elementInitIndex -lt 0) { throw 'Could not locate EditorLoop element initialization for EDPARM.' }
    $statSetup = @'

		Board.StatCount := 0;
		Board.Stats[0].X := 29;
		Board.Stats[0].Y := 12;
		Board.Tiles[29][12].Element := E_PLAYER;
		Board.Tiles[29][12].Color := ElementDefs[E_PLAYER].Color;
		Board.Tiles[30][12].Element := E_EMPTY;
		Board.Tiles[30][12].Color := $0F;
		AddStat(30, 12, E_TIGER, ElementDefs[E_TIGER].Color, 8, StatTemplateDefault);
		Board.Stats[1].P1 := 0;
		Board.Stats[1].P2 := 0;
		Board.Stats[1].P3 := 77;
		Board.Stats[1].StepX := 1;
		Board.Stats[1].StepY := 0;
		World.EditorStatSettings[E_TIGER].P1 := 6;
		World.EditorStatSettings[E_TIGER].P2 := 8;
		World.EditorStatSettings[E_TIGER].P3 := 99;
		World.EditorStatSettings[E_TIGER].StepX := -1;
		World.EditorStatSettings[E_TIGER].StepY := 0;
'@
    if ($EditorStatTextOnly -or $EditorStatTextBranchesOnly) {
        $statSetup = $statSetup.Replace('E_TIGER', $probeElement)
        $scrollTextSeedSetup = @'
World.EditorStatSettings[E_SCROLL].StepY := 0;
		Board.Stats[1].DataLen := 4;
		GetMem(Board.Stats[1].Data, Board.Stats[1].DataLen);
		editorStatTextSeed := 'OLD'#13;
		editorStatTextProbePtr := Board.Stats[1].Data;
		for editorStatTextProbeI := 1 to 4 do begin
			editorStatTextProbeByte := Ord(editorStatTextSeed[editorStatTextProbeI]);
			Move(editorStatTextProbeByte, editorStatTextProbePtr^, 1);
			AdvancePointer(editorStatTextProbePtr, 1);
		end;
'@
        $statSetup = $statSetup.Replace('World.EditorStatSettings[E_SCROLL].StepY := 0;', $scrollTextSeedSetup)
    } elseif ($EditorStatBoardOnly) {
        $statSetup = @'

		{ Save the title board, then prepare two valid named boards. }
		BoardClose;
		World.BoardCount := 2;
		World.Info.CurrentBoard := 1;
		World.BoardLen[1] := 1;
		World.BoardData[1] := nil;
		BoardCreate;
		Board.Name := 'FIRST';
		Board.Stats[0].X := 29;
		Board.Stats[0].Y := 12;
		Board.Tiles[29][12].Element := E_PLAYER;
		Board.Tiles[29][12].Color := ElementDefs[E_PLAYER].Color;
		Board.Tiles[30][12].Element := E_EMPTY;
		Board.Tiles[30][12].Color := $0F;
		AddStat(30, 12, E_PASSAGE, ElementDefs[E_PASSAGE].Color, 8, StatTemplateDefault);
		Board.Stats[1].P1 := 31;
		Board.Stats[1].P2 := 42;
		Board.Stats[1].P3 := 1;
		Board.Stats[1].StepX := 0;
		Board.Stats[1].StepY := 1;
		World.EditorStatSettings[E_PASSAGE].P1 := 11;
		World.EditorStatSettings[E_PASSAGE].P2 := 22;
		World.EditorStatSettings[E_PASSAGE].P3 := 1;
		World.EditorStatSettings[E_PASSAGE].StepX := -1;
		World.EditorStatSettings[E_PASSAGE].StepY := 0;
		BoardClose;

		World.Info.CurrentBoard := 2;
		World.BoardLen[2] := 1;
		World.BoardData[2] := nil;
		BoardCreate;
		Board.Name := 'SECOND';
		BoardClose;

		World.Info.CurrentBoard := 1;
		BoardOpen(1);
'@
    } elseif ($EditorStatDirectionOnly) {
        $statSetup = $statSetup.Replace('E_TIGER', $probeElement)
        $statSetup = $statSetup.Replace('Board.Stats[1].P1 := 0;', 'Board.Stats[1].P1 := 45;')
        $statSetup = $statSetup.Replace('Board.Stats[1].P2 := 0;', 'Board.Stats[1].P2 := 5;')
        $statSetup = $statSetup.Replace('World.EditorStatSettings[E_DUPLICATOR].P2 := 8;', 'World.EditorStatSettings[E_DUPLICATOR].P2 := 3;')
        $statSetup = $statSetup.Replace('World.EditorStatSettings[E_DUPLICATOR].StepX := -1;', 'World.EditorStatSettings[E_DUPLICATOR].StepX := 1;')
        $statSetup = $statSetup.Replace('World.EditorStatSettings[E_DUPLICATOR].StepY := 0;', 'World.EditorStatSettings[E_DUPLICATOR].StepY := -1;')
    }
    $statSetup = $statSetup.Replace('`t', "`t").TrimEnd("`r", "`n")
    $stagedEditor = $stagedEditor.Insert($elementInitIndex + $elementInitAnchor.Length, $statSetup)
    $statEditIndex = $stagedEditor.IndexOf($statEditAnchor, $editorLoopIndex, [StringComparison]::Ordinal)
    if ($statEditIndex -lt 0) { throw 'Could not locate the EditorLoop stat-edit call for EDPARM.' }
    $statCapture = @'

										Assign(editorStatProbeOutput, 'EDPARM.OUT');
										Rewrite(editorStatProbeOutput);
										WriteLn(editorStatProbeOutput,
											Board.Stats[1].P1, ' ', Board.Stats[1].P2, ' ',
											Board.Stats[1].P3, ' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY, ' ',
											World.EditorStatSettings[E_TIGER].P1, ' ',
											World.EditorStatSettings[E_TIGER].P2, ' ',
											World.EditorStatSettings[E_TIGER].P3, ' ',
											World.EditorStatSettings[E_TIGER].StepX, ' ',
											World.EditorStatSettings[E_TIGER].StepY);
										Close(editorStatProbeOutput);
										Exit;
'@
    if ($EditorStatTextOnly -or $EditorStatTextBranchesOnly) {
        $statCapture = @'

									Assign(editorStatProbeOutput, 'EDTEXT.OUT');
									Rewrite(editorStatProbeOutput);
									Write(editorStatProbeOutput, Board.Stats[1].DataLen);
									editorStatTextProbePtr := Board.Stats[1].Data;
									for editorStatTextProbeI := 1 to Board.Stats[1].DataLen do begin
										Move(editorStatTextProbePtr^, editorStatTextProbeByte, 1);
										Write(editorStatProbeOutput, ' ', editorStatTextProbeByte);
										AdvancePointer(editorStatTextProbePtr, 1);
									end;
									WriteLn(editorStatProbeOutput);
									Close(editorStatProbeOutput);
									Exit;
'@
        $statCapture = $statCapture.Replace('EDTEXT.OUT', ($probeName + '.OUT'))
    } elseif ($EditorStatDirectionOnly) {
        $statCapture = $statCapture.Replace('EDPARM.OUT', 'EDDIR.OUT').Replace('E_TIGER', $probeElement)
    } elseif ($EditorStatBoardOnly) {
        $statCapture = $statCapture.Replace('EDPARM.OUT', 'EDBOARD.OUT').Replace('E_TIGER', $probeElement)
        $statCapture = $statCapture.Replace(
            'World.EditorStatSettings[E_PASSAGE].StepY);',
            'World.EditorStatSettings[E_PASSAGE].StepY, '' '', World.BoardCount, '' '', World.Info.CurrentBoard);')
    } else {
        $statCapture = $statCapture.Replace('E_TIGER', $probeElement)
    }
    $statCapture = $statCapture.Replace('`t', "`t").TrimEnd("`r", "`n")
    $stagedEditor = $stagedEditor.Insert($statEditIndex + $statEditAnchor.Length, $statCapture)

    $inputInterfaceAnchor = "`tprocedure InputUpdate;"
    $inputBufferAnchor = "`tInputKeyBuffer: string;"
    $inputUpdateAnchor = 'procedure InputUpdate;'
    $inputInitAnchor = 'function InputInitMouse: boolean;'
    if (-not $stagedInput.Contains($inputInterfaceAnchor) -or -not $stagedInput.Contains($inputBufferAnchor)) {
        throw 'Could not locate Input unit declarations for EDPARM input tape.'
    }
    $stagedInput = $stagedInput.Replace($inputInterfaceAnchor,
        $inputInterfaceAnchor + $newline + "`tprocedure InputProbeSetEditorTape(tape: string);")
    $stagedInput = $stagedInput.Replace($inputBufferAnchor,
        $inputBufferAnchor + $newline + "`tInputProbeEditorTape: string;`r`n`tInputProbeEditorTapeEnabled: boolean;")
    $inputUpdateIndex = $stagedInput.LastIndexOf($inputUpdateAnchor, [StringComparison]::Ordinal)
    if ($inputUpdateIndex -lt 0) { throw 'Could not locate InputUpdate for EDPARM tape helper.' }
    $inputProbeHelper = @'
procedure InputProbeSetEditorTape(tape: string);
begin
	InputProbeEditorTape := tape;
	InputProbeEditorTapeEnabled := true;
end;

'@
    $stagedInput = $stagedInput.Insert($inputUpdateIndex, $inputProbeHelper)
    $inputUpdateIndex = $stagedInput.LastIndexOf($inputUpdateAnchor, [StringComparison]::Ordinal)
    $inputInitIndex = $stagedInput.IndexOf($inputInitAnchor, $inputUpdateIndex, [StringComparison]::Ordinal)
    if ($inputInitIndex -lt 0) { throw 'Could not bound InputUpdate for EDPARM tape injection.' }
    $inputUpdateText = $stagedInput.Substring($inputUpdateIndex, $inputInitIndex - $inputUpdateIndex)
    $inputEndOffset = $inputUpdateText.LastIndexOf('end;', [StringComparison]::Ordinal)
    if ($inputEndOffset -lt 0) { throw 'Could not locate InputUpdate end for EDPARM tape injection.' }
    $inputTapeHook = @'

		if InputProbeEditorTapeEnabled then begin
			InputKeyBuffer := '';
			InputDeltaX := 0;
			InputDeltaY := 0;
			InputShiftPressed := false;
			if Length(InputProbeEditorTape) <> 0 then begin
				InputKeyPressed := InputProbeEditorTape[1];
				if Length(InputProbeEditorTape) = 1 then
					InputProbeEditorTape := ''
				else
					InputProbeEditorTape := Copy(InputProbeEditorTape, 2, Length(InputProbeEditorTape) - 1);
				case InputKeyPressed of
					KEY_UP: InputDeltaY := -1;
					KEY_DOWN: InputDeltaY := 1;
					KEY_LEFT: InputDeltaX := -1;
					KEY_RIGHT: InputDeltaX := 1;
				end;
			end else
				InputKeyPressed := #0;
		end;
'@
    $stagedInput = $stagedInput.Insert($inputUpdateIndex + $inputEndOffset, $inputTapeHook)
    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    if ($EditorStatTextBranchesOnly) { Set-TextWindowEditCheckpointHooks $statStageSource }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot ($probeName + '.PAS')) -Destination (Join-Path $statStageRoot ($probeName + '.PAS'))
    Write-Host "Compiling the direct Turbo Pascal EditorLoop stat-settings probe: $probeName"
    Invoke-DosboxSession ($probeName + '-COMPILE') @("TPC.EXE /B /EBIN /ISRC /USRC $probeName.PAS > $probeName.LOG") '3000' $statStageRoot
    $probeExe = Join-Path $statStageBin ($probeName + '.EXE')
    $compileLog = Join-Path $statStageRoot ($probeName + '.LOG')
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal EditorLoop stat-settings probe compilation failed for $probeName. See $compileLog."
    }
    Invoke-DosboxSession ($probeName + '-RUN-A') @("BIN\$probeName.EXE") 'max' $statStageRoot
    $firstOutput = Join-Path $statStageRoot ($probeName + '.OUT')
    if (-not (Test-Path -LiteralPath $firstOutput -PathType Leaf)) {
        throw "Direct Pascal EditorLoop stat-settings probe did not write $probeName.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
    }
    $firstCopy = Join-Path $stageRoot ($probeName + '-A.OUT')
    Copy-Item -LiteralPath $firstOutput -Destination $firstCopy -Force
    if ($EditorStatTextBranchesOnly) {
        $limitFirstOutput = Join-Path $statStageRoot 'EDTLMAX.OUT'
        if (-not (Test-Path -LiteralPath $limitFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit line-limit probe did not write EDTLMAX.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $limitFirstCopy = Join-Path $stageRoot 'EDTLMAX-A.OUT'
        Copy-Item -LiteralPath $limitFirstOutput -Destination $limitFirstCopy -Force
        $charLimitFirstOutput = Join-Path $statStageRoot 'EDTLEN.OUT'
        if (-not (Test-Path -LiteralPath $charLimitFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit character-limit probe did not write EDTLEN.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $charLimitFirstCopy = Join-Path $stageRoot 'EDTLEN-A.OUT'
        Copy-Item -LiteralPath $charLimitFirstOutput -Destination $charLimitFirstCopy -Force
        $emptyEscapeFirstOutput = Join-Path $statStageRoot 'EDTEMPT.OUT'
        if (-not (Test-Path -LiteralPath $emptyEscapeFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit empty-window Escape probe did not write EDTEMPT.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $emptyEscapeFirstCopy = Join-Path $stageRoot 'EDTEMPT-A.OUT'
        Copy-Item -LiteralPath $emptyEscapeFirstOutput -Destination $emptyEscapeFirstCopy -Force
        $cp437FirstOutput = Join-Path $statStageRoot 'EDTCP437.OUT'
        if (-not (Test-Path -LiteralPath $cp437FirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit CP437 probe did not write EDTCP437.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $cp437FirstCopy = Join-Path $stageRoot 'EDTCP437-A.OUT'
        Copy-Item -LiteralPath $cp437FirstOutput -Destination $cp437FirstCopy -Force
        $helpWorkflowFirstOutput = Join-Path $statStageRoot 'EDHLP.OUT'
        if (-not (Test-Path -LiteralPath $helpWorkflowFirstOutput -PathType Leaf)) {
            throw "Direct Pascal EditorEditHelpFile probe did not write EDHLP.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $helpWorkflowFirstCopy = Join-Path $stageRoot 'EDHLP-A.OUT'
        Copy-Item -LiteralPath $helpWorkflowFirstOutput -Destination $helpWorkflowFirstCopy -Force
        $helpMissingFirstOutput = Join-Path $statStageRoot 'EDHLMIS.OUT'
        if (-not (Test-Path -LiteralPath $helpMissingFirstOutput -PathType Leaf)) {
            throw "Direct Pascal EditorEditHelpFile missing-file probe did not write EDHLMIS.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $helpMissingFirstCopy = Join-Path $stageRoot 'EDHLMIS-A.OUT'
        Copy-Item -LiteralPath $helpMissingFirstOutput -Destination $helpMissingFirstCopy -Force
        $helpMissingDiagnosticFirstOutput = Join-Path $statStageRoot 'EDHLMDG.OUT'
        if (-not (Test-Path -LiteralPath $helpMissingDiagnosticFirstOutput -PathType Leaf)) {
            throw "Direct Pascal EditorEditHelpFile diagnostic output is missing. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $helpMissingDiagnosticFirstCopy = Join-Path $stageRoot 'EDHLMDG-A.OUT'
        Copy-Item -LiteralPath $helpMissingDiagnosticFirstOutput -Destination $helpMissingDiagnosticFirstCopy -Force
        $traceFirstOutput = Join-Path $statStageRoot 'EDTKEYS.OUT'
        if (-not (Test-Path -LiteralPath $traceFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit key-checkpoint probe did not write EDTKEYS.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $traceFirstCopy = Join-Path $stageRoot 'EDTKEYS-A.OUT'
        Copy-Item -LiteralPath $traceFirstOutput -Destination $traceFirstCopy -Force
        $aliasFirstOutput = Join-Path $statStageRoot 'EDTALIAS.OUT'
        if (-not (Test-Path -LiteralPath $aliasFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit split/alias probe did not write EDTALIAS.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $aliasFirstCopy = Join-Path $stageRoot 'EDTALIAS-A.OUT'
        Copy-Item -LiteralPath $aliasFirstOutput -Destination $aliasFirstCopy -Force
        $middleAliasFirstOutput = Join-Path $statStageRoot 'EDTMID.OUT'
        if (-not (Test-Path -LiteralPath $middleAliasFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit middle-line split/alias probe did not write EDTMID.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $middleAliasFirstCopy = Join-Path $stageRoot 'EDTMID-A.OUT'
        Copy-Item -LiteralPath $middleAliasFirstOutput -Destination $middleAliasFirstCopy -Force
        $splitEdgeFirstOutput = Join-Path $statStageRoot 'EDTEDGE.OUT'
        if (-not (Test-Path -LiteralPath $splitEdgeFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit split-edge probe did not write EDTEDGE.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $splitEdgeFirstCopy = Join-Path $stageRoot 'EDTEDGE-A.OUT'
        Copy-Item -LiteralPath $splitEdgeFirstOutput -Destination $splitEdgeFirstCopy -Force
        $splitEdgeTraceFirstOutput = Join-Path $statStageRoot 'EDGEDKEY.OUT'
        if (-not (Test-Path -LiteralPath $splitEdgeTraceFirstOutput -PathType Leaf)) {
            throw "Direct Pascal TextWindowEdit split-edge key trace did not write EDGEDKEY.OUT. See $statStageRoot\$probeName-RUN-A.LOG."
        }
        $splitEdgeTraceFirstCopy = Join-Path $stageRoot 'EDGEDKEY-A.OUT'
        Copy-Item -LiteralPath $splitEdgeTraceFirstOutput -Destination $splitEdgeTraceFirstCopy -Force
    }
    Invoke-DosboxSession ($probeName + '-RUN-B') @("BIN\$probeName.EXE") 'max' $statStageRoot
    $secondOutput = Join-Path $statStageRoot ($probeName + '.OUT')
    if (-not (Test-Path -LiteralPath $secondOutput -PathType Leaf)) {
        throw "Second direct Pascal stat-settings capture did not write $probeName.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
    }
    $firstHash = (Get-FileHash -LiteralPath $firstCopy -Algorithm SHA256).Hash
    $secondHash = (Get-FileHash -LiteralPath $secondOutput -Algorithm SHA256).Hash
    if ($firstHash -ne $secondHash) {
        throw "Fresh DOSBox-X stat-settings captures differ: $firstHash versus $secondHash."
    }
    if ($EditorStatTextBranchesOnly) {
        $limitSecondOutput = Join-Path $statStageRoot 'EDTLMAX.OUT'
        if (-not (Test-Path -LiteralPath $limitSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit line-limit capture did not write EDTLMAX.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $limitFirstHash = (Get-FileHash -LiteralPath $limitFirstCopy -Algorithm SHA256).Hash
        $limitSecondHash = (Get-FileHash -LiteralPath $limitSecondOutput -Algorithm SHA256).Hash
        if ($limitFirstHash -ne $limitSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit line-limit captures differ: $limitFirstHash versus $limitSecondHash."
        }
        $limitOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTLMAX.OUT'
        if (Test-Path -LiteralPath $limitOracleOutput -PathType Leaf) {
            $limitOracleHash = (Get-FileHash -LiteralPath $limitOracleOutput -Algorithm SHA256).Hash
            if ($limitSecondHash -ne $limitOracleHash) {
                throw "Direct Pascal TextWindowEdit line-limit output differs from its pinned oracle: $limitSecondHash versus $limitOracleHash."
            }
        }
        Copy-Item -LiteralPath $limitSecondOutput -Destination (Join-Path $stageRoot 'EDTLMAX.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit line-limit captures repeated identically: SHA-256 $limitSecondHash."

        $charLimitSecondOutput = Join-Path $statStageRoot 'EDTLEN.OUT'
        if (-not (Test-Path -LiteralPath $charLimitSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit character-limit capture did not write EDTLEN.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $charLimitFirstHash = (Get-FileHash -LiteralPath $charLimitFirstCopy -Algorithm SHA256).Hash
        $charLimitSecondHash = (Get-FileHash -LiteralPath $charLimitSecondOutput -Algorithm SHA256).Hash
        if ($charLimitFirstHash -ne $charLimitSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit character-limit captures differ: $charLimitFirstHash versus $charLimitSecondHash."
        }
        $charLimitOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTLEN.OUT'
        if (Test-Path -LiteralPath $charLimitOracleOutput -PathType Leaf) {
            $charLimitOracleHash = (Get-FileHash -LiteralPath $charLimitOracleOutput -Algorithm SHA256).Hash
            if ($charLimitSecondHash -ne $charLimitOracleHash) {
                throw "Direct Pascal TextWindowEdit character-limit output differs from its pinned oracle: $charLimitSecondHash versus $charLimitOracleHash."
            }
        }
        Copy-Item -LiteralPath $charLimitSecondOutput -Destination (Join-Path $stageRoot 'EDTLEN.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit character-limit captures repeated identically: SHA-256 $charLimitSecondHash."

        $emptyEscapeSecondOutput = Join-Path $statStageRoot 'EDTEMPT.OUT'
        if (-not (Test-Path -LiteralPath $emptyEscapeSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit empty-window Escape capture did not write EDTEMPT.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $emptyEscapeFirstHash = (Get-FileHash -LiteralPath $emptyEscapeFirstCopy -Algorithm SHA256).Hash
        $emptyEscapeSecondHash = (Get-FileHash -LiteralPath $emptyEscapeSecondOutput -Algorithm SHA256).Hash
        if ($emptyEscapeFirstHash -ne $emptyEscapeSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit empty-window Escape captures differ: $emptyEscapeFirstHash versus $emptyEscapeSecondHash."
        }
        $emptyEscapeOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTEMPT.OUT'
        if (Test-Path -LiteralPath $emptyEscapeOracleOutput -PathType Leaf) {
            $emptyEscapeOracleHash = (Get-FileHash -LiteralPath $emptyEscapeOracleOutput -Algorithm SHA256).Hash
            if ($emptyEscapeSecondHash -ne $emptyEscapeOracleHash) {
                throw "Direct Pascal TextWindowEdit empty-window Escape output differs from its pinned oracle: $emptyEscapeSecondHash versus $emptyEscapeOracleHash."
            }
        }
        Copy-Item -LiteralPath $emptyEscapeSecondOutput -Destination (Join-Path $stageRoot 'EDTEMPT.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit empty-window Escape captures repeated identically: SHA-256 $emptyEscapeSecondHash."

        $cp437SecondOutput = Join-Path $statStageRoot 'EDTCP437.OUT'
        if (-not (Test-Path -LiteralPath $cp437SecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit CP437 capture did not write EDTCP437.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $cp437FirstHash = (Get-FileHash -LiteralPath $cp437FirstCopy -Algorithm SHA256).Hash
        $cp437SecondHash = (Get-FileHash -LiteralPath $cp437SecondOutput -Algorithm SHA256).Hash
        if ($cp437FirstHash -ne $cp437SecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit CP437 captures differ: $cp437FirstHash versus $cp437SecondHash."
        }
        $cp437OracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTCP437.OUT'
        if (Test-Path -LiteralPath $cp437OracleOutput -PathType Leaf) {
            $cp437OracleHash = (Get-FileHash -LiteralPath $cp437OracleOutput -Algorithm SHA256).Hash
            if ($cp437SecondHash -ne $cp437OracleHash) {
                throw "Direct Pascal TextWindowEdit CP437 output differs from its pinned oracle: $cp437SecondHash versus $cp437OracleHash."
            }
        }
        Copy-Item -LiteralPath $cp437SecondOutput -Destination (Join-Path $stageRoot 'EDTCP437.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit CP437 captures repeated identically: SHA-256 $cp437SecondHash."

        $helpWorkflowSecondOutput = Join-Path $statStageRoot 'EDHLP.OUT'
        if (-not (Test-Path -LiteralPath $helpWorkflowSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal EditorEditHelpFile capture did not write EDHLP.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $helpWorkflowFirstHash = (Get-FileHash -LiteralPath $helpWorkflowFirstCopy -Algorithm SHA256).Hash
        $helpWorkflowSecondHash = (Get-FileHash -LiteralPath $helpWorkflowSecondOutput -Algorithm SHA256).Hash
        if ($helpWorkflowFirstHash -ne $helpWorkflowSecondHash) {
            throw "Fresh DOSBox-X EditorEditHelpFile captures differ: $helpWorkflowFirstHash versus $helpWorkflowSecondHash."
        }
        $helpWorkflowOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDHLP.OUT'
        if (Test-Path -LiteralPath $helpWorkflowOracleOutput -PathType Leaf) {
            $helpWorkflowOracleHash = (Get-FileHash -LiteralPath $helpWorkflowOracleOutput -Algorithm SHA256).Hash
            if ($helpWorkflowSecondHash -ne $helpWorkflowOracleHash) {
                throw "Direct Pascal EditorEditHelpFile output differs from its pinned oracle: $helpWorkflowSecondHash versus $helpWorkflowOracleHash."
            }
        }
        Copy-Item -LiteralPath $helpWorkflowSecondOutput -Destination (Join-Path $stageRoot 'EDHLP.OUT') -Force
        Write-Host "Direct Pascal EditorEditHelpFile captures repeated identically: SHA-256 $helpWorkflowSecondHash."

        $helpMissingSecondOutput = Join-Path $statStageRoot 'EDHLMIS.OUT'
        if (-not (Test-Path -LiteralPath $helpMissingSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal EditorEditHelpFile missing-file capture did not write EDHLMIS.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $helpMissingFirstHash = (Get-FileHash -LiteralPath $helpMissingFirstCopy -Algorithm SHA256).Hash
        $helpMissingSecondHash = (Get-FileHash -LiteralPath $helpMissingSecondOutput -Algorithm SHA256).Hash
        if ($helpMissingFirstHash -ne $helpMissingSecondHash) {
            throw "Fresh DOSBox-X missing-file EditorEditHelpFile captures differ: $helpMissingFirstHash versus $helpMissingSecondHash."
        }
        $helpMissingOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDHLMIS.OUT'
        if (Test-Path -LiteralPath $helpMissingOracleOutput -PathType Leaf) {
            $helpMissingOracleHash = (Get-FileHash -LiteralPath $helpMissingOracleOutput -Algorithm SHA256).Hash
            if ($helpMissingSecondHash -ne $helpMissingOracleHash) {
                throw "Direct Pascal EditorEditHelpFile missing-file output differs from its pinned oracle: $helpMissingSecondHash versus $helpMissingOracleHash."
            }
        }
        Copy-Item -LiteralPath $helpMissingSecondOutput -Destination (Join-Path $stageRoot 'EDHLMIS.OUT') -Force
        Write-Host "Direct Pascal EditorEditHelpFile missing-file captures repeated identically: SHA-256 $helpMissingSecondHash."

        $helpMissingDiagnosticSecondOutput = Join-Path $statStageRoot 'EDHLMDG.OUT'
        if (-not (Test-Path -LiteralPath $helpMissingDiagnosticSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal EditorEditHelpFile diagnostic output is missing. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $helpMissingDiagnosticFirstHash = (Get-FileHash -LiteralPath $helpMissingDiagnosticFirstCopy -Algorithm SHA256).Hash
        $helpMissingDiagnosticSecondHash = (Get-FileHash -LiteralPath $helpMissingDiagnosticSecondOutput -Algorithm SHA256).Hash
        if ($helpMissingDiagnosticFirstHash -ne $helpMissingDiagnosticSecondHash) {
            throw "Fresh DOSBox-X missing-file EditorEditHelpFile diagnostic captures differ: $helpMissingDiagnosticFirstHash versus $helpMissingDiagnosticSecondHash."
        }
        $helpMissingDiagnosticOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDHLMDG.OUT'
        if (Test-Path -LiteralPath $helpMissingDiagnosticOracleOutput -PathType Leaf) {
            $helpMissingDiagnosticOracleHash = (Get-FileHash -LiteralPath $helpMissingDiagnosticOracleOutput -Algorithm SHA256).Hash
            if ($helpMissingDiagnosticSecondHash -ne $helpMissingDiagnosticOracleHash) {
                throw "Direct Pascal EditorEditHelpFile diagnostic differs from its pinned oracle: $helpMissingDiagnosticSecondHash versus $helpMissingDiagnosticOracleHash."
            }
        }
        Copy-Item -LiteralPath $helpMissingDiagnosticSecondOutput -Destination (Join-Path $stageRoot 'EDHLMDG.OUT') -Force
        Write-Host "Direct Pascal EditorEditHelpFile missing-file diagnostics repeated identically: SHA-256 $helpMissingDiagnosticSecondHash."

        $traceSecondOutput = Join-Path $statStageRoot 'EDTKEYS.OUT'
        if (-not (Test-Path -LiteralPath $traceSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit key-checkpoint capture did not write EDTKEYS.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $traceFirstHash = (Get-FileHash -LiteralPath $traceFirstCopy -Algorithm SHA256).Hash
        $traceSecondHash = (Get-FileHash -LiteralPath $traceSecondOutput -Algorithm SHA256).Hash
        if ($traceFirstHash -ne $traceSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit key-checkpoint captures differ: $traceFirstHash versus $traceSecondHash."
        }
        $traceOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTKEYS.OUT'
        if (Test-Path -LiteralPath $traceOracleOutput -PathType Leaf) {
            $traceOracleHash = (Get-FileHash -LiteralPath $traceOracleOutput -Algorithm SHA256).Hash
            if ($traceSecondHash -ne $traceOracleHash) {
                throw "Direct Pascal TextWindowEdit key-checkpoint output differs from its pinned oracle: $traceSecondHash versus $traceOracleHash."
            }
        }
        Copy-Item -LiteralPath $traceSecondOutput -Destination (Join-Path $stageRoot 'EDTKEYS.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit per-key captures repeated identically: SHA-256 $traceSecondHash."

        $aliasSecondOutput = Join-Path $statStageRoot 'EDTALIAS.OUT'
        if (-not (Test-Path -LiteralPath $aliasSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit split/alias capture did not write EDTALIAS.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $aliasFirstHash = (Get-FileHash -LiteralPath $aliasFirstCopy -Algorithm SHA256).Hash
        $aliasSecondHash = (Get-FileHash -LiteralPath $aliasSecondOutput -Algorithm SHA256).Hash
        if ($aliasFirstHash -ne $aliasSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit split/alias captures differ: $aliasFirstHash versus $aliasSecondHash."
        }
        $aliasOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTALIAS.OUT'
        if (Test-Path -LiteralPath $aliasOracleOutput -PathType Leaf) {
            $aliasDirectText = [regex]::Replace([IO.File]::ReadAllText($aliasSecondOutput), "`r`n?", "`n")
            $aliasOracleText = [regex]::Replace([IO.File]::ReadAllText($aliasOracleOutput), "`r`n?", "`n")
            if ($aliasDirectText -cne $aliasOracleText) {
                $aliasOracleHash = (Get-FileHash -LiteralPath $aliasOracleOutput -Algorithm SHA256).Hash
                throw "Direct Pascal TextWindowEdit split/alias output differs from its pinned oracle after DOS text line-ending normalization: $aliasSecondHash versus $aliasOracleHash."
            }
        }
        Copy-Item -LiteralPath $aliasSecondOutput -Destination (Join-Path $stageRoot 'EDTALIAS.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit split/alias captures repeated identically: SHA-256 $aliasSecondHash."

        $middleAliasSecondOutput = Join-Path $statStageRoot 'EDTMID.OUT'
        if (-not (Test-Path -LiteralPath $middleAliasSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit middle-line split/alias capture did not write EDTMID.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $middleAliasFirstHash = (Get-FileHash -LiteralPath $middleAliasFirstCopy -Algorithm SHA256).Hash
        $middleAliasSecondHash = (Get-FileHash -LiteralPath $middleAliasSecondOutput -Algorithm SHA256).Hash
        if ($middleAliasFirstHash -ne $middleAliasSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit middle-line split/alias captures differ: $middleAliasFirstHash versus $middleAliasSecondHash."
        }
        $middleAliasOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTMID.OUT'
        if (Test-Path -LiteralPath $middleAliasOracleOutput -PathType Leaf) {
            $middleAliasDirectText = [regex]::Replace([IO.File]::ReadAllText($middleAliasSecondOutput), "`r`n?", "`n")
            $middleAliasOracleText = [regex]::Replace([IO.File]::ReadAllText($middleAliasOracleOutput), "`r`n?", "`n")
            if ($middleAliasDirectText -cne $middleAliasOracleText) {
                $middleAliasOracleHash = (Get-FileHash -LiteralPath $middleAliasOracleOutput -Algorithm SHA256).Hash
                throw "Direct Pascal TextWindowEdit middle-line split/alias output differs from its pinned oracle after DOS text line-ending normalization: $middleAliasSecondHash versus $middleAliasOracleHash."
            }
        }
        Copy-Item -LiteralPath $middleAliasSecondOutput -Destination (Join-Path $stageRoot 'EDTMID.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit middle-line split/alias captures repeated identically: SHA-256 $middleAliasSecondHash."

        $splitEdgeSecondOutput = Join-Path $statStageRoot 'EDTEDGE.OUT'
        if (-not (Test-Path -LiteralPath $splitEdgeSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit split-edge capture did not write EDTEDGE.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $splitEdgeFirstHash = (Get-FileHash -LiteralPath $splitEdgeFirstCopy -Algorithm SHA256).Hash
        $splitEdgeSecondHash = (Get-FileHash -LiteralPath $splitEdgeSecondOutput -Algorithm SHA256).Hash
        if ($splitEdgeFirstHash -ne $splitEdgeSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit split-edge captures differ: $splitEdgeFirstHash versus $splitEdgeSecondHash."
        }
        $splitEdgeOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTEDGE.OUT'
        if (Test-Path -LiteralPath $splitEdgeOracleOutput -PathType Leaf) {
            $splitEdgeDirectText = [regex]::Replace([IO.File]::ReadAllText($splitEdgeSecondOutput), "`r`n?", "`n")
            $splitEdgeOracleText = [regex]::Replace([IO.File]::ReadAllText($splitEdgeOracleOutput), "`r`n?", "`n")
            if ($splitEdgeDirectText -cne $splitEdgeOracleText) {
                $splitEdgeOracleHash = (Get-FileHash -LiteralPath $splitEdgeOracleOutput -Algorithm SHA256).Hash
                throw "Direct Pascal TextWindowEdit split-edge output differs from its pinned oracle after DOS text line-ending normalization: $splitEdgeSecondHash versus $splitEdgeOracleHash."
            }
        }
        Copy-Item -LiteralPath $splitEdgeSecondOutput -Destination (Join-Path $stageRoot 'EDTEDGE.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit split-edge captures repeated identically: SHA-256 $splitEdgeSecondHash."

        $splitEdgeTraceSecondOutput = Join-Path $statStageRoot 'EDGEDKEY.OUT'
        if (-not (Test-Path -LiteralPath $splitEdgeTraceSecondOutput -PathType Leaf)) {
            throw "Second direct Pascal TextWindowEdit split-edge key trace did not write EDGEDKEY.OUT. See $statStageRoot\$probeName-RUN-B.LOG."
        }
        $splitEdgeTraceFirstHash = (Get-FileHash -LiteralPath $splitEdgeTraceFirstCopy -Algorithm SHA256).Hash
        $splitEdgeTraceSecondHash = (Get-FileHash -LiteralPath $splitEdgeTraceSecondOutput -Algorithm SHA256).Hash
        if ($splitEdgeTraceFirstHash -ne $splitEdgeTraceSecondHash) {
            throw "Fresh DOSBox-X TextWindowEdit split-edge key traces differ: $splitEdgeTraceFirstHash versus $splitEdgeTraceSecondHash."
        }
        $splitEdgeTraceOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDGEDKEY.OUT'
        if (Test-Path -LiteralPath $splitEdgeTraceOracleOutput -PathType Leaf) {
            $splitEdgeTraceDirectText = [regex]::Replace([IO.File]::ReadAllText($splitEdgeTraceSecondOutput), "`r`n?", "`n")
            $splitEdgeTraceOracleText = [regex]::Replace([IO.File]::ReadAllText($splitEdgeTraceOracleOutput), "`r`n?", "`n")
            if ($splitEdgeTraceDirectText -cne $splitEdgeTraceOracleText) {
                $splitEdgeTraceOracleHash = (Get-FileHash -LiteralPath $splitEdgeTraceOracleOutput -Algorithm SHA256).Hash
                throw "Direct Pascal TextWindowEdit split-edge key trace differs from its pinned oracle after DOS text line-ending normalization: $splitEdgeTraceSecondHash versus $splitEdgeTraceOracleHash."
            }
        }
        Copy-Item -LiteralPath $splitEdgeTraceSecondOutput -Destination (Join-Path $stageRoot 'EDGEDKEY.OUT') -Force
        Write-Host "Direct Pascal TextWindowEdit split-edge key traces repeated identically: SHA-256 $splitEdgeTraceSecondHash."
    }
    $stageOutput = Join-Path $stageRoot ($probeName + '.OUT')
    Copy-Item -LiteralPath $secondOutput -Destination $stageOutput -Force
    $oracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') ($probeName + '.OUT')
    if (Test-Path -LiteralPath $oracleOutput -PathType Leaf) {
        $oracleHash = (Get-FileHash -LiteralPath $oracleOutput -Algorithm SHA256).Hash
        $directText = [regex]::Replace([IO.File]::ReadAllText($secondOutput), "`r`n?", "`n")
        $oracleText = [regex]::Replace([IO.File]::ReadAllText($oracleOutput), "`r`n?", "`n")
        if ($directText -cne $oracleText) {
            throw "Direct Pascal $probeName output differs from its pinned oracle after DOS text line-ending normalization: $secondHash versus $oracleHash."
        }
    }
    Write-Host "Direct Pascal EditorLoop stat-settings captures repeated identically: SHA-256 $secondHash."
    if ($EditorStatTextOnly) {
        $copyProbePath = Join-Path $statStageRoot 'EDTCOPY.PAS'
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDTCOPY.PAS') -Destination $copyProbePath
        Invoke-DosboxSession 'EDTCOPY-COMPILE' @('TPC.EXE /B /EBIN /ISRC /USRC EDTCOPY.PAS > EDTCOPY.LOG') '3000' $statStageRoot
        $copyProbeExe = Join-Path $statStageBin 'EDTCOPY.EXE'
        $copyProbeLog = Join-Path $statStageRoot 'EDTCOPY.LOG'
        if (-not (Test-Path -LiteralPath $copyProbeExe -PathType Leaf) -or
            [IO.File]::ReadAllText($copyProbeLog) -match 'Error\s+\d+:') {
            throw "Turbo Pascal CopyStatDataToTextWindow probe compilation failed. See $copyProbeLog."
        }
        Invoke-DosboxSession 'EDTCOPY-RUN-A' @('BIN\EDTCOPY.EXE') 'max' $statStageRoot
        $copyFirstOutput = Join-Path $statStageRoot 'EDTCOPY.OUT'
        if (-not (Test-Path -LiteralPath $copyFirstOutput -PathType Leaf)) {
            throw "Direct Pascal CopyStatDataToTextWindow probe did not write EDTCOPY.OUT. See $statStageRoot\EDTCOPY-RUN-A.LOG."
        }
        $copyFirst = Join-Path $stageRoot 'EDTCOPY-A.OUT'
        Copy-Item -LiteralPath $copyFirstOutput -Destination $copyFirst -Force
        Invoke-DosboxSession 'EDTCOPY-RUN-B' @('BIN\EDTCOPY.EXE') 'max' $statStageRoot
        $copySecondOutput = Join-Path $statStageRoot 'EDTCOPY.OUT'
        if (-not (Test-Path -LiteralPath $copySecondOutput -PathType Leaf)) {
            throw "Second direct Pascal CopyStatDataToTextWindow probe did not write EDTCOPY.OUT. See $statStageRoot\EDTCOPY-RUN-B.LOG."
        }
        $copyFirstText = [regex]::Replace([IO.File]::ReadAllText($copyFirst), "`r`n?", "`n")
        $copySecondText = [regex]::Replace([IO.File]::ReadAllText($copySecondOutput), "`r`n?", "`n")
        if ($copyFirstText -cne $copySecondText) {
            throw 'Fresh direct Pascal CopyStatDataToTextWindow captures differ.'
        }
        $copyOracleOutput = Join-Path (Join-Path $PSScriptRoot 'oracle-outputs') 'EDTCOPY.OUT'
        if (Test-Path -LiteralPath $copyOracleOutput -PathType Leaf) {
            $copyOracleText = [regex]::Replace([IO.File]::ReadAllText($copyOracleOutput), "`r`n?", "`n")
            if ($copySecondText -cne $copyOracleText) {
                throw 'Direct Pascal CopyStatDataToTextWindow output differs from its pinned oracle.'
            }
        }
        Copy-Item -LiteralPath $copySecondOutput -Destination (Join-Path $stageRoot 'EDTCOPY.OUT') -Force
        Write-Host "Direct Pascal CopyStatDataToTextWindow captures repeated identically: SHA-256 $((Get-FileHash -LiteralPath $copySecondOutput -Algorithm SHA256).Hash)."
    }
    return $stageOutput
}

if ($EditorAppendOnly) {
    # Preserve EditorAppendBoard and the real EditorLoop branch. The staged copy
    # supplies an empty title, then a nonempty title, and exits after the call.
    $stagedEditorPath = Join-Path $stageSource 'EDITOR.PAS'
    $stagedEditor = [IO.File]::ReadAllText($stagedEditorPath)
    $promptAnchor = "PopupPromptString('Room'#39's Title:', Board.Name);"
    $appendBranchPattern = '(?m)^\t\tif World\.BoardCount = 0 then\r?\n\t\t\tEditorAppendBoard;'
    if (-not $stagedEditor.Contains($promptAnchor)) {
        throw 'Could not locate the staged EditorAppendBoard title prompt.'
    }
    if (-not [regex]::IsMatch($stagedEditor, $appendBranchPattern)) {
        throw 'Could not locate the EditorLoop automatic append branch.'
    }
    # Model an empty prompt result followed by the first nonempty title while
    # retaining EditorAppendBoard's original repeat loop. BoardCreate sets the
    # time limit to zero; use it as a temporary call sentinel and restore it.
    $appendPromptReplacement = @(
        'if Board.Info.TimeLimitSec = 0 then begin',
        '    Board.Info.TimeLimitSec := 1;',
        "    Board.Name := '';",
        'end else begin',
        '    Board.Info.TimeLimitSec := 0;',
        "    Board.Name := 'NEW';",
        'end;'
    ) -join "`r`n"
    $stagedEditor = $stagedEditor.Replace($promptAnchor, $appendPromptReplacement)
    $historyReplacement = @'
		if World.BoardCount = 0 then begin
			EditorAppendBoard;
			Exit;
		end;
'@
    $historyEditor = [regex]::Replace($stagedEditor, $appendBranchPattern, $historyReplacement, 1)
    $replacement = @'
		if World.BoardCount = 0 then begin
			EditorAppendBoard;
			Exit;
		end else if World.BoardCount = MAX_BOARD then begin
			EditorAppendBoard;
			Exit;
		end;
'@
    $stagedEditor = [regex]::Replace($stagedEditor, $appendBranchPattern, $replacement, 1)
    [IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDAPPEND.PAS') -Destination (Join-Path $stageRoot 'EDAPPEND.PAS')

    Write-Host 'Compiling the direct Turbo Pascal EditorAppendBoard probe: EDAPPEND'
    Invoke-DosboxSession 'EDAPPEND-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC EDAPPEND.PAS > EDAPPCMP.LOG'
    )
    $appendExe = Join-Path $stageBin 'EDAPPEND.EXE'
    $appendCompileLog = Join-Path $stageRoot 'EDAPPCMP.LOG'
    if (-not (Test-Path -LiteralPath $appendExe -PathType Leaf) -or
        [IO.File]::ReadAllText($appendCompileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal EditorAppendBoard probe compilation failed. See $appendCompileLog."
    }
    Invoke-DosboxSession 'EDAPPEND-RUN' @('BIN\EDAPPEND.EXE')
    $appendOutput = Join-Path $stageRoot 'EDAPPEND.OUT'
    if (-not (Test-Path -LiteralPath $appendOutput -PathType Leaf)) {
        throw "Direct Pascal EditorAppendBoard probe did not write EDAPPEND.OUT. See $stageRoot\EDAPPEND-RUN.LOG."
    }
    $appendMaxOutput = Join-Path $stageRoot 'EDAPPMX.OUT'
    if (-not (Test-Path -LiteralPath $appendMaxOutput -PathType Leaf) -or
        (Get-Item -LiteralPath $appendMaxOutput).Length -eq 0) {
        throw "Direct Pascal maximum-board append probe did not write EDAPPMX.OUT. See $stageRoot\EDAPPEND-RUN.LOG."
    }
    $appendTailSaveOutput = Join-Path $stageRoot 'EDAPTASV.ZZT'
    if (-not (Test-Path -LiteralPath $appendTailSaveOutput -PathType Leaf) -or
        (Get-Item -LiteralPath $appendTailSaveOutput).Length -lt 514) {
        throw "Direct Pascal EditorAppendBoard stale-title-tail WorldSave did not write a complete EDAPTASV.ZZT file. See $stageRoot\EDAPPEND-RUN.LOG."
    }
    $appendMaxFirstHash = (Get-FileHash -LiteralPath $appendMaxOutput -Algorithm SHA256).Hash
    $appendTailFirstHash = (Get-FileHash -LiteralPath $appendTailSaveOutput -Algorithm SHA256).Hash
    Invoke-DosboxSession 'EDAPPEND-RUN-REPEAT' @('BIN\EDAPPEND.EXE')
    $appendMaxRepeatHash = (Get-FileHash -LiteralPath $appendMaxOutput -Algorithm SHA256).Hash
    if ($appendMaxRepeatHash -ne $appendMaxFirstHash) {
        throw "Direct Pascal maximum-board append snapshots varied across fresh DOSBox-X sessions: $appendMaxFirstHash versus $appendMaxRepeatHash."
    }
    $appendTailRepeatHash = (Get-FileHash -LiteralPath $appendTailSaveOutput -Algorithm SHA256).Hash
    if ($appendTailRepeatHash -ne $appendTailFirstHash) {
        throw "Direct Pascal stale-title-tail EditorAppendBoard saves varied across fresh DOSBox-X sessions: $appendTailFirstHash versus $appendTailRepeatHash."
    }
    Write-Host "Direct Pascal stale-title-tail EditorAppendBoard saves repeated identically: SHA-256 $appendTailRepeatHash."
    $cleanCloseOutput = Join-Path $stageRoot 'EDAPCLOS.OUT'
    if (-not (Test-Path -LiteralPath $cleanCloseOutput -PathType Leaf) -or
        (Get-Item -LiteralPath $cleanCloseOutput).Length -eq 0) {
        throw "Direct Pascal clean append BoardClose control did not write EDAPCLOS.OUT. See $stageRoot\EDAPPEND-RUN.LOG."
    }
    $appendSaveOutput = Join-Path $stageRoot 'EDAPPSAV.ZZT'
    if (-not (Test-Path -LiteralPath $appendSaveOutput -PathType Leaf) -or
        (Get-Item -LiteralPath $appendSaveOutput).Length -lt 514) {
        throw "Direct Pascal EditorAppendBoard WorldSave did not write a complete EDAPPSAV.ZZT file. See $stageRoot\EDAPPEND-RUN.LOG."
    }
    # Reuse the real EditorLoop and BoardClose routines after WorldUnload ->
    # WorldCreate leaves a freed higher-board descriptor in Pascal's array.
    [IO.File]::WriteAllText($stagedEditorPath, $historyEditor, [Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDAPHIST.PAS') -Destination (Join-Path $stageRoot 'EDAPHIST.PAS')
    Write-Host 'Compiling the direct Turbo Pascal append allocator-history probe: EDAPHIST'
    Invoke-DosboxSession 'EDAPHIST-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC EDAPHIST.PAS > EDAPHCMP.LOG'
    )
    $historyExe = Join-Path $stageBin 'EDAPHIST.EXE'
    $historyCompileLog = Join-Path $stageRoot 'EDAPHCMP.LOG'
    if (-not (Test-Path -LiteralPath $historyExe -PathType Leaf) -or
        [IO.File]::ReadAllText($historyCompileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal append allocator-history probe compilation failed. See $historyCompileLog."
    }
    $historyCopies = @('EDAHISTA.OUT', 'EDAHISTB.OUT', 'EDAHISTC.OUT')
    for ($historyIndex = 0; $historyIndex -lt $historyCopies.Count; $historyIndex++) {
        $historyRun = $historyIndex + 1
        Invoke-DosboxSession "EDAPHIST-RUN-$historyRun" @('BIN\EDAPHIST.EXE')
        $historyOutput = Join-Path $stageRoot 'EDAHIST.OUT'
        if (-not (Test-Path -LiteralPath $historyOutput -PathType Leaf) -or
            (Get-Item -LiteralPath $historyOutput).Length -eq 0) {
            throw "Direct Pascal append allocator-history run $historyRun did not write EDAHIST.OUT. See $stageRoot\EDAPHIST-RUN-$historyRun.LOG."
        }
        Copy-Item -LiteralPath $historyOutput -Destination (Join-Path $stageRoot $historyCopies[$historyIndex]) -Force
    }

    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-append.js' `
            $appendOutput `
            (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPPEND.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm') `
            $appendMaxOutput `
            (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPPMX.OUT')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorAppendBoard comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-append-history.js' `
            $cleanCloseOutput `
            (Join-Path $stageRoot 'EDAHISTA.OUT') `
            (Join-Path $stageRoot 'EDAHISTB.OUT') `
            (Join-Path $stageRoot 'EDAHISTC.OUT') `
            (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPHIST.OUT') `
            (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDAPCLOS.OUT')
        if ($LASTEXITCODE -ne 0) { throw "Direct Pascal append allocator-history comparison failed with exit code $LASTEXITCODE." }
        & (Join-Path $repoRoot 'tools\serializer-compat\verify.ps1') `
            -PascalEditorAppendSaveOutput $appendSaveOutput `
            -PascalEditorAppendTailSaveOutput $appendTailSaveOutput
        if ($LASTEXITCODE -ne 0) { throw "Pascal/production EditorAppendBoard full .ZZT save comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal/production EditorAppendBoard comparison passed. Output: $appendOutput"
    return
}

if ($EditorSetCopyOnly) {
    $copyOutput = Invoke-EditorSetCopyProbe
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-set-copy.js' `
            $copyOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorSetAndCopyTile comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal/production EditorSetAndCopyTile comparison passed. Output: $copyOutput"
    return
}

if ($EditorClearBoardOnly) {
    $clearOutput = Invoke-EditorClearBoardProbe
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-clear-board.js' `
            $clearOutput `
            (Join-Path $PSScriptRoot 'oracle-outputs\EDCLR.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorClearBoard comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal EditorLoop clear-board output: $clearOutput"
    Write-Host (Get-Content -LiteralPath $clearOutput -Raw).Trim()
    return
}

if ($EditorBoardSelectOnly) {
    $boardSelectOutput = Invoke-EditorBoardSelectProbe
    Write-Host "Focused direct-Pascal EditorLoop board-selection output: $boardSelectOutput"
    Write-Host (Get-Content -LiteralPath $boardSelectOutput -Raw).Trim()
    return
}

if ($EditorBoardNameOnly) {
    $boardNameOutput = Invoke-EditorBoardNameProbe
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-board-name.js' `
            $boardNameOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorGetBoardName comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal EditorGetBoardName output: $boardNameOutput"
    Write-Host (Get-Content -LiteralPath $boardNameOutput -Raw).Trim()
    return
}

if ($EditorSaveChangedOnly) {
    $saveChangedOutput = Invoke-EditorSaveChangedProbe
    $previousPlayerSaveFixture = [Environment]::GetEnvironmentVariable('ZZT_E2_03_PLAYER_SAVE_FIXTURE', 'Process')
    $previousPlayerSaveStateFixture = [Environment]::GetEnvironmentVariable('ZZT_E2_03_PLAYER_SAVE_STATE_FIXTURE', 'Process')
    $previousPlayerSaveCycleFixture = [Environment]::GetEnvironmentVariable('ZZT_E2_03_PLAYER_SAVE_CYCLE_FIXTURE', 'Process')
    $previousPlayerSaveSnapshotFixture = [Environment]::GetEnvironmentVariable('ZZT_E2_03_PLAYER_SAVE_SNAPSHOT_FIXTURE', 'Process')
    $env:ZZT_E2_03_PLAYER_SAVE_FIXTURE = $script:e2_03PlayerSaveInputOutput
    $env:ZZT_E2_03_PLAYER_SAVE_STATE_FIXTURE = $script:e2_03PlayerSaveStateOutput
    $env:ZZT_E2_03_PLAYER_SAVE_CYCLE_FIXTURE = $script:e2_03PlayerSaveCycleOutput
    $env:ZZT_E2_03_PLAYER_SAVE_SNAPSHOT_FIXTURE = $script:e2_03PlayerSaveSnapshotOutput
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-editor-save-changed.js' `
            $saveChangedOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorAskSaveChanged comparison failed with exit code $LASTEXITCODE." }
        & (Join-Path $repoRoot 'tools\serializer-compat\verify.ps1') `
            -PascalEditorSaveGateOutput $script:editorSaveChangedWorldOutput
        if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/production EditorAskSaveChanged save comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-game-save-gate.js' `
            $script:editorGameSaveOutput `
            (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/production in-game .SAV comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-game-save-gate.js' `
            $script:playerTickGameSaveOutput `
            (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Direct Pascal/production player-loop .SAV byte comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
        if ($null -eq $previousPlayerSaveFixture) {
            Remove-Item Env:ZZT_E2_03_PLAYER_SAVE_FIXTURE -ErrorAction SilentlyContinue
        } else {
            $env:ZZT_E2_03_PLAYER_SAVE_FIXTURE = $previousPlayerSaveFixture
        }
        if ($null -eq $previousPlayerSaveStateFixture) {
            Remove-Item Env:ZZT_E2_03_PLAYER_SAVE_STATE_FIXTURE -ErrorAction SilentlyContinue
        } else {
            $env:ZZT_E2_03_PLAYER_SAVE_STATE_FIXTURE = $previousPlayerSaveStateFixture
        }
        if ($null -eq $previousPlayerSaveCycleFixture) {
            Remove-Item Env:ZZT_E2_03_PLAYER_SAVE_CYCLE_FIXTURE -ErrorAction SilentlyContinue
        } else {
            $env:ZZT_E2_03_PLAYER_SAVE_CYCLE_FIXTURE = $previousPlayerSaveCycleFixture
        }
        if ($null -eq $previousPlayerSaveSnapshotFixture) {
            Remove-Item Env:ZZT_E2_03_PLAYER_SAVE_SNAPSHOT_FIXTURE -ErrorAction SilentlyContinue
        } else {
            $env:ZZT_E2_03_PLAYER_SAVE_SNAPSHOT_FIXTURE = $previousPlayerSaveSnapshotFixture
        }
    }
    Write-Host "Focused direct-Pascal EditorAskSaveChanged output: $saveChangedOutput"
    Write-Host (Get-Content -LiteralPath $saveChangedOutput -Raw).Trim()
    return
}

if ($TextWindowTruncatedHeaderOnly) {
    $textWindowTruncatedHeaderOutput = Invoke-TextWindowTruncatedHeaderProbe
    Write-Host "Focused direct-Pascal truncated resource-header output: $textWindowTruncatedHeaderOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowTruncatedHeaderOutput)))
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-truncated-header.js' `
            $textWindowTruncatedHeaderOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo truncated resource-header comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    return
}

if ($TextWindowTruncatedRecordOnly) {
    $textWindowTruncatedRecordOutput = Invoke-TextWindowTruncatedRecordProbe
    $textWindowTruncatedMatrixOutput = Invoke-TextWindowTruncatedRecordMatrixProbe
    Write-Host "Focused direct-Pascal truncated resource-record output: $textWindowTruncatedRecordOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowTruncatedRecordOutput)))
    Write-Host "Focused direct-Pascal truncated resource-record matrix output: $textWindowTruncatedMatrixOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowTruncatedMatrixOutput)))
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-truncated-record.js' `
            $textWindowTruncatedRecordOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo truncated resource-record comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-truncated-matrix.js' `
            $textWindowTruncatedMatrixOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo truncated resource-record matrix comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    return
}

if ($TextWindowOffsetPastEofOnly) {
    $textWindowOffsetPastEofOutput = Invoke-TextWindowOffsetPastEofProbe
    Write-Host "Focused direct-Pascal resource-offset-past-EOF output: $textWindowOffsetPastEofOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowOffsetPastEofOutput)))
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-offset-past-eof.js' `
            $textWindowOffsetPastEofOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo offset-past-EOF comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    return
}

if ($TextWindowOffsetAtEofOnly) {
    $textWindowOffsetAtEofOutput = Invoke-TextWindowOffsetAtEofProbe
    Write-Host "Focused direct-Pascal resource-offset-at-EOF output: $textWindowOffsetAtEofOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowOffsetAtEofOutput)))
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-offset-at-eof.js' `
            $textWindowOffsetAtEofOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo offset-at-EOF comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    return
}

if ($TextWindowFileOnly) {
    $textWindowFileOutput = Invoke-TextWindowFileProbe
    $textWindowMissingOutput = Invoke-TextWindowMissingFileProbe
    $textWindowSaveOutput = Invoke-TextWindowSaveFileProbe
    $textWindowResourceOutput = Invoke-TextWindowResourceProbe
    $textWindowResourcePrecedenceOutput = Invoke-TextWindowResourcePrecedenceProbe
    Write-Host "Focused direct-Pascal TextWindowOpenFile output: $textWindowFileOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowFileOutput)))
    Write-Host "Focused direct-Pascal missing-file IOResult output: $textWindowMissingOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowMissingOutput)))
    Write-Host "Focused direct-Pascal TextWindowSaveFile output: $textWindowSaveOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowSaveOutput)))
    Write-Host "Focused direct-Pascal resource-data output: $textWindowResourceOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowResourceOutput)))
    Write-Host "Focused direct-Pascal resource-precedence output: $textWindowResourcePrecedenceOutput"
    Write-Host (Convert-BytesToHexString ([IO.File]::ReadAllBytes($textWindowResourcePrecedenceOutput)))
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-resource.js' `
            $textWindowResourceOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo TextWindow resource-data comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-text-window-resource-precedence.js' `
            $textWindowResourcePrecedenceOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo TextWindow resource-precedence comparison failed with exit code $LASTEXITCODE." }
        $pinnedSaveOutput = Join-Path $PSScriptRoot 'oracle-outputs\TWSAVF.OUT'
        if (Test-Path -LiteralPath $pinnedSaveOutput -PathType Leaf) {
            & node 'tools/pascal-compat/compare-text-window-save-file.js' `
                $textWindowSaveOutput `
                (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo TextWindowSaveFile comparison failed with exit code $LASTEXITCODE." }
        } else {
            Write-Host 'Skipping the TextWindowSaveFile differential because its direct Pascal oracle has not been pinned.'
        }
    } finally {
        Pop-Location
    }
    return
}

if ($WorldCreateEditorDefaultsOnly) {
    $worldCreateOutput = Invoke-WorldCreateEditorDefaultsProbe
    $worldCreateForceOutput = Invoke-WorldCreateForceDarknessProbe
    $worldCreateMessageFlagsOutput = Invoke-WorldCreateMessageFlagsProbe
    $worldCreateStringTailsOutput = Invoke-WorldCreateStringTailsProbe
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-world-create-editor-defaults.js' `
            $worldCreateOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo WorldCreate editor-default comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-world-create-force-darkness.js' $worldCreateForceOutput (Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo WorldCreate ForceDarknessOff comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-world-create-message-flags.js' $worldCreateMessageFlagsOutput (Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo WorldCreate message-flags comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-world-create-string-tails.js' $worldCreateStringTailsOutput (Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo WorldCreate short-string comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal WorldCreate editor-default output: $worldCreateOutput"
    Write-Host "Focused direct-Pascal WorldCreate ForceDarknessOff output: $worldCreateForceOutput"
    Write-Host "Focused direct-Pascal WorldCreate message-flags output: $worldCreateMessageFlagsOutput"
    Write-Host "Focused direct-Pascal WorldCreate string-tail output: $worldCreateStringTailsOutput"
    return
}

if ($EditorStatSettingsOnly -or $EditorStatDirectionOnly -or $EditorStatBoardOnly -or $EditorStatTextOnly -or $EditorStatTextBranchesOnly) {
    $statSettingsOutput = Invoke-EditorStatSettingsProbe
    Push-Location $repoRoot
    try {
        & (Join-Path $repoRoot 'tools\runtime-compat\verify.ps1')
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        $statComparator = if ($EditorStatTextOnly -or $EditorStatTextBranchesOnly) {
            'tools/pascal-compat/compare-editor-stat-text.js'
        } elseif ($EditorStatDirectionOnly) {
            'tools/pascal-compat/compare-editor-stat-direction.js'
        } elseif ($EditorStatBoardOnly) {
            'tools/pascal-compat/compare-editor-stat-board.js'
        } else {
            'tools/pascal-compat/compare-editor-stat-settings.js'
        }
        & node $statComparator `
            $statSettingsOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm') `
            $(if ($EditorStatTextBranchesOnly) { 'branches' } else { 'baseline' })
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorEditStat comparison failed with exit code $LASTEXITCODE." }
        if ($EditorStatTextOnly) {
            & node 'tools/pascal-compat/compare-copy-stat-data-window.js' `
                (Join-Path $stageRoot 'EDTCOPY.OUT') `
                (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo CopyStatDataToTextWindow comparison failed with exit code $LASTEXITCODE." }
        }
        if ($EditorStatTextBranchesOnly) {
            & node 'tools/pascal-compat/compare-text-window-edit-limits.js' `
                (Join-Path $stageRoot 'EDTLMAX.OUT') `
                (Join-Path $repoRoot 'build\runtime-compatibility\text_window_edit_limits.wasm') `
                (Join-Path $stageRoot 'EDTLEN.OUT') `
                (Join-Path $stageRoot 'EDTEMPT.OUT') `
                (Join-Path $stageRoot 'EDTCP437.OUT')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo TextWindowEdit line-limit comparison failed with exit code $LASTEXITCODE." }
            & node 'tools/pascal-compat/compare-editor-help-file.js' `
                (Join-Path $stageRoot 'EDHLP.OUT') `
                (Join-Path $stageRoot 'EDHLMIS.OUT') `
                (Join-Path $stageRoot 'EDHLMDG.OUT') `
                (Join-Path $repoRoot 'build\runtime-compatibility\window_file.wasm')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorEditHelpFile comparison failed with exit code $LASTEXITCODE." }
        }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal EditorEditStat output: $statSettingsOutput"
    Write-Host (Get-Content -LiteralPath $statSettingsOutput -Raw).Trim()
    return
}

if ($SoundTickOnly) {
    # Expose the original timer body as an ordinary staged routine. Keep the
    # hook limited to direct invocation and prevent the unit initializer from
    # replacing DOSBox's hardware timer vector.
    $stagedSoundPath = Join-Path $stageSource 'SOUNDS.PAS'
    $stagedSound = [IO.File]::ReadAllText($stagedSoundPath)
    $newline = if ($stagedSound.Contains("`r`n")) { "`r`n" } else { "`n" }
    $soundInterfaceAnchor = "`tprocedure SoundQueue(priority: integer; pattern: string);"
    $soundHandlerAnchor = 'procedure SoundTimerHandler;' + $newline + "`tinterrupt;"
    $soundVectorAnchor = "`tSetIntVec(`$1C, SoundNewVector);"
    if ((-not $stagedSound.Contains($soundInterfaceAnchor)) -or
        (-not $stagedSound.Contains($soundHandlerAnchor)) -or
        (-not $stagedSound.Contains($soundVectorAnchor))) {
        throw 'Could not locate the direct sound-timer probe insertion points in staged SOUNDS.PAS.'
    }
    $stagedSound = $stagedSound.Replace(
        $soundInterfaceAnchor,
        $soundInterfaceAnchor + $newline + "`tprocedure SoundProbeTick;"
    )
    $stagedSound = $stagedSound.Replace($soundHandlerAnchor, 'procedure SoundTimerHandler;')
    $stagedSound = $stagedSound.Replace($soundVectorAnchor, '')
    $soundProbeHelper = @'
procedure SoundProbeTick;
begin
	SoundTimerHandler;
end;

'@
    $soundUninstallIndex = $stagedSound.LastIndexOf('procedure SoundUninstall;')
    if ($soundUninstallIndex -lt 0) {
        throw 'Could not locate SoundUninstall for the staged SoundProbeTick wrapper.'
    }
    $stagedSound = $stagedSound.Insert($soundUninstallIndex, $soundProbeHelper)
    [IO.File]::WriteAllText($stagedSoundPath, $stagedSound, [Text.UTF8Encoding]::new($false))
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SOUNDTIK.PAS') -Destination (Join-Path $stageRoot 'SOUNDTIK.PAS')

    Write-Host 'Compiling and running the focused direct Turbo Pascal sound-timer probe: SOUNDTIK'
    Invoke-DosboxSession 'SOUNDTIK' @(
        'TPC.EXE /B /EBIN /ISRC /USRC SOUNDTIK.PAS > SOUNDTIK.LOG',
        'BIN\SOUNDTIK.EXE'
    )
    $soundTickLog = Join-Path $stageRoot 'SOUNDTIK.LOG'
    $soundTickOutput = Join-Path $stageRoot 'SOUNDTIK.OUT'
    if (-not (Test-Path -LiteralPath $soundTickLog -PathType Leaf) -or
        [IO.File]::ReadAllText($soundTickLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal sound-timer probe compilation failed. See $soundTickLog."
    }
    if (-not (Test-Path -LiteralPath $soundTickOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal sound-timer probe did not write SOUNDTIK.OUT. See $soundTickLog."
    }
    $soundTickRows = [IO.File]::ReadAllLines($soundTickOutput)
    if ($soundTickRows.Count -ne $expectedSoundTickRows.Count) {
        throw "Direct Pascal sound-timer probe wrote $($soundTickRows.Count) rows; expected $($expectedSoundTickRows.Count)."
    }
    for ($i = 0; $i -lt $expectedSoundTickRows.Count; $i++) {
        if ($soundTickRows[$i] -cne $expectedSoundTickRows[$i]) {
            throw "Direct Pascal sound-timer row $i differs. Expected '$($expectedSoundTickRows[$i])'; received '$($soundTickRows[$i])'."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-sound-tick.js' `
            $soundTickOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production sound-timer comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused sound-timer direct Pascal and D/DP comparison passed.'
    return
}

function Add-OopPlaceTileProbeHook {
    # Expose the otherwise-private routine with a staged forwarding wrapper only.
    # This leaves the preserved source and its gameplay semantics unchanged.
    $stagedOopPath = Join-Path $stageSource 'OOP.PAS'
    $stagedOop = [IO.File]::ReadAllText($stagedOopPath)
    $oopInterfaceAnchor = 'procedure OopExecute(statId: integer; var position: integer; name: TString50);'
    $oopImplementationAnchor = 'function OopCheckCondition(statId: integer; var position: integer): boolean;'
    if (-not $stagedOop.Contains($oopInterfaceAnchor) -or -not $stagedOop.Contains($oopImplementationAnchor)) {
        throw 'Could not locate the private OopPlaceTile wrapper insertion points in the staged OOP.PAS copy.'
    }
    $oopInterfaceIndex = $stagedOop.IndexOf($oopInterfaceAnchor, [StringComparison]::Ordinal)
    $stagedOop = $stagedOop.Insert(
        $oopInterfaceIndex + $oopInterfaceAnchor.Length,
        "`r`n`tprocedure OopPlaceTileProbe(x, y: integer; var tile: TTile);"
    )
    $oopWrapper = @'
procedure OopPlaceTileProbe(x, y: integer; var tile: TTile);
begin
	OopPlaceTile(x, y, tile);
end;

'@
    $stagedOop = $stagedOop.Replace($oopImplementationAnchor, $oopWrapper + $oopImplementationAnchor)
    [IO.File]::WriteAllText($stagedOopPath, $stagedOop, [Text.UTF8Encoding]::new($false))
}

if ($OopZapRestoreOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPZR.PAS') -Destination (Join-Path $stageRoot 'OOPZR.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #ZAP/#RESTORE probe.'
    Invoke-DosboxSession 'OOPZR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPZR-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPZR.PAS > OOPZR.LOG',
        'BIN\OOPZR.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPZR.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OOP ZAP/RESTORE probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopZapRestoreOutput = Join-Path $stageRoot 'OOPZR.OUT'
    if (-not (Test-Path -LiteralPath $oopZapRestoreOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP ZAP/RESTORE probe did not write OOPZR.OUT. See $stageRoot\OOPZR-COMPILE-RUN.LOG."
    }
    $oopZapRestoreRows = [IO.File]::ReadAllLines($oopZapRestoreOutput)
    if ($oopZapRestoreRows.Count -ne 2) {
        throw "Direct Turbo Pascal OOP ZAP/RESTORE probe wrote $($oopZapRestoreRows.Count) checkpoints; expected 2."
    }
    Write-Host "Direct compiled-Pascal OOP ZAP/RESTORE probe captured $($oopZapRestoreRows.Count)/2 checkpoints in $oopZapRestoreOutput."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-zap-restore.js' `
            $oopZapRestoreOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP ZAP/RESTORE comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP ZAP/RESTORE direct Pascal and D/DP comparison passed.'
    return
}

if ($OopFindStringBoundaryOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPFND.PAS') -Destination (Join-Path $stageRoot 'OOPFND.PAS')
    Write-Host 'Compiling reconstructed Pascal and direct OopSend label-boundary cases.'
    Invoke-DosboxSession 'OOPFND-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPFND-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPFND.PAS > OOPFND.LOG',
        'BIN\OOPFND.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPFND.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal label-boundary probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopFindBoundaryOutput = Join-Path $stageRoot 'OOPFND.OUT'
    if (-not (Test-Path -LiteralPath $oopFindBoundaryOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP label-boundary probe did not write OOPFND.OUT. See $stageRoot\OOPFND-COMPILE-RUN.LOG."
    }
    $oopFindBoundaryRows = [IO.File]::ReadAllLines($oopFindBoundaryOutput)
    $oopFindBoundaryExpected = @('1 0 0', '2 0 0', '3 0 0', '4 1 5')
    if ($oopFindBoundaryRows.Count -ne $oopFindBoundaryExpected.Count) {
        throw "Direct Pascal label-boundary probe wrote $($oopFindBoundaryRows.Count) rows; expected $($oopFindBoundaryExpected.Count)."
    }
    for ($row = 0; $row -lt $oopFindBoundaryExpected.Count; $row++) {
        if ($oopFindBoundaryRows[$row].Trim() -cne $oopFindBoundaryExpected[$row]) {
            throw "Direct Pascal label-boundary route $($row + 1) differs: $($oopFindBoundaryRows[$row])"
        }
    }
    Write-Host "Direct compiled-Pascal OopSend label-boundary probe captured $($oopFindBoundaryRows.Count)/4 routes in $oopFindBoundaryOutput."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-find-boundary.js' `
            $oopFindBoundaryOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP label-boundary comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OopFindString identifier-continuation and delimiter routes passed direct Pascal and D/DP comparison.'
    return
}

if ($OopThrowstarOnly) {

	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPTHRW.PAS') -Destination (Join-Path $stageRoot 'OOPTHRW.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #THROWSTAR probe.'
	Invoke-DosboxSession 'OOPTHRW-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	Invoke-DosboxSession 'OOPTHRW-COMPILE-RUN' @(
		'TPC.EXE /B /EBIN /UBIN OOPTHRW.PAS > OOPTHRW.LOG',
		'BIN\OOPTHRW.EXE'
	) '5000'
	foreach ($logName in @('ENGINE.LOG', 'OOPTHRW.LOG')) {
		$logPath = Join-Path $stageRoot $logName
		if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
			throw "Turbo Pascal #THROWSTAR probe did not write $logName."
		}
		if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
			throw "Turbo Pascal reported a compile error. See $logPath."
		}
	}
	$oopThrowstarOutput = Join-Path $stageRoot 'OOPTHRW.OUT'
	if (-not (Test-Path -LiteralPath $oopThrowstarOutput -PathType Leaf)) {
		throw "Direct Turbo Pascal OOP #THROWSTAR probe did not write OOPTHRW.OUT. See $stageRoot\OOPTHRW-COMPILE-RUN.LOG."
	}
	$oopThrowstarRows = [IO.File]::ReadAllLines($oopThrowstarOutput)
	if ($oopThrowstarRows.Count -ne 3) {
		throw "Direct Pascal #THROWSTAR probe wrote $($oopThrowstarRows.Count) cases; expected 3."
	}
	Write-Host "Direct compiled-Pascal #THROWSTAR probe captured $($oopThrowstarRows.Count)/3 cases in $oopThrowstarOutput."
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-oop-throwstar.js' `
			$oopThrowstarOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\board_shoot.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #THROWSTAR comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused OOP #THROWSTAR direct Pascal and D/DP comparison passed.'
	return
}

if ($OopShootBoardOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #SHOOT projectile-state probe.'
	Invoke-DosboxSession 'OOPBUL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	Invoke-DosboxSession 'OOPBUL-COMPILE-RUN' @(
		'TPC.EXE /B /EBIN /UBIN OOPBUL.PAS > OOPBUL.LOG',
		'BIN\OOPBUL.EXE'
	) '5000'
	foreach ($logName in @('ENGINE.LOG', 'OOPBUL.LOG')) {
		$logPath = Join-Path $stageRoot $logName
		if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
			throw "Turbo Pascal OOP #SHOOT projectile probe did not write $logName."
		}
		if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
			throw "Turbo Pascal reported a compile error. See $logPath."
		}
	}
	$oopBulletOutput = Join-Path $stageRoot 'OOPBUL.OUT'
	if (-not (Test-Path -LiteralPath $oopBulletOutput -PathType Leaf)) {
		throw "Direct Turbo Pascal OOP #SHOOT probe did not write OOPBUL.OUT. See $stageRoot\OOPBUL-COMPILE-RUN.LOG."
	}
	$oopBulletRows = [IO.File]::ReadAllLines($oopBulletOutput)
	if ($oopBulletRows.Count -ne 4) {
		throw "Direct Pascal OOP #SHOOT probe wrote $($oopBulletRows.Count) cases; expected 4."
	}
	for ($row = 0; $row -lt $oopBulletRows.Count; $row++) {
		if ($oopBulletRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{61}}$' -f ($row + 1))) {
			throw "Malformed direct Pascal OOP #SHOOT row $($row + 1): $($oopBulletRows[$row])"
		}
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-oop-shoot-projectile.js' `
			$oopBulletOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\board_shoot.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #SHOOT projectile comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused OOP #SHOOT projectile-state direct Pascal and D/DP comparison passed.'
	return
}

if ($OopIfOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPIFPRB.PAS') -Destination (Join-Path $stageRoot 'OOPIFPRB.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #IF cursor/state probe.'
    Invoke-DosboxSession 'OOPIF-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $oopIfCommands = [Collections.Generic.List[string]]::new()
    $oopIfCommands.Add('TPC.EXE /B /EBIN /UBIN OOPIFPRB.PAS > OOPIFPRB.LOG')
    for ($caseId = 1; $caseId -le 55; $caseId++) {
        $oopIfCommands.Add(('BIN\OOPIFPRB.EXE {0}' -f $caseId))
    }
    Invoke-DosboxSession 'OOPIF-COMPILE-RUN' $oopIfCommands.ToArray()
    foreach ($logName in @('ENGINE.LOG', 'OOPIFPRB.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP IF state probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopIfRows = [Collections.Generic.List[string]]::new()
    for ($caseId = 1; $caseId -le 55; $caseId++) {
        $caseOutputPath = Join-Path $stageRoot ('OOPIF{0:D2}.OUT' -f $caseId)
        if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
            throw "Turbo Pascal OOP IF case $caseId did not create its output file."
        }
        $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
        if ($caseOutput.Count -ne 2 -or $caseOutput[0] -cne 'started') {
            throw "Unexpected Turbo Pascal OOP IF case $caseId output: $([string]::Join('; ', $caseOutput))"
        }
        $fields = $caseOutput[1].Trim() -split '\s+'
        if ($fields.Count -ne 28 -or $fields[0] -ne "$caseId") {
            throw "Turbo Pascal OOP IF case $caseId must contain its ID and 27 state fields: $($caseOutput[1])"
        }
        foreach ($field in $fields) {
            if ($field -notmatch '^-?\d+$') {
                throw "Non-numeric Turbo Pascal OOP IF field in case ${caseId}: $field"
            }
        }
        $oopIfRows.Add($caseOutput[1].Trim())
    }
    $oopIfOutput = Join-Path $stageRoot 'OOPIF.OUT'
    [IO.File]::WriteAllLines($oopIfOutput, $oopIfRows, [Text.Encoding]::ASCII)
    Assert-OopIfOracle $oopIfOutput
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-if.js' `
            $oopIfOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP IF state comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP IF cursor/state direct Pascal and D/DP comparison passed.'
    return
}

if ($OopThenOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPTHEN.PAS') -Destination (Join-Path $stageRoot 'OOPTHEN.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #IF THEN separator probe.'
    Invoke-DosboxSession 'OOPTHEN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPTHEN-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPTHEN.PAS > OOPTHEN.LOG',
        'BIN\OOPTHEN.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPTHEN.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP THEN probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopThenOutput = Join-Path $stageRoot 'OOPTHEN.OUT'
    if (-not (Test-Path -LiteralPath $oopThenOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP THEN probe did not write OOPTHEN.OUT. See $stageRoot\OOPTHEN-COMPILE-RUN.LOG."
    }
    Assert-OopThenOracle $oopThenOutput
    $oopThenRows = [IO.File]::ReadAllLines($oopThenOutput)
    if ($oopThenRows.Count -ne 2) {
        throw "Direct Turbo Pascal OOP THEN probe wrote $($oopThenRows.Count) cases; expected 2."
    }
    for ($caseId = 1; $caseId -le 2; $caseId++) {
        if ($oopThenRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{28}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP THEN case $caseId output: $($oopThenRows[$caseId - 1])"
        }
    }
    Write-Host "Direct compiled-Pascal OOP THEN probe captured $($oopThenRows.Count)/2 cases in $oopThenOutput."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-then.js' `
            $oopThenOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP THEN comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP THEN separator direct Pascal and D/DP comparison passed.'
    return
}

if ($OopSendCursorOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPSEND.PAS') -Destination (Join-Path $stageRoot 'OOPSEND.PAS')
    Write-Host 'Compiling reconstructed Pascal and the direct OOP #SEND cursor/lock probe.'
    Invoke-DosboxSession 'OOPSEND-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPSEND-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPSEND.PAS > OOPSEND.LOG',
        'BIN\OOPSEND.EXE'
    ) 'max'
    foreach ($logName in @('ENGINE.LOG', 'OOPSEND.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP SEND probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopSendOutput = Join-Path $stageRoot 'OOPSEND.OUT'
    if (-not (Test-Path -LiteralPath $oopSendOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP SEND probe did not write OOPSEND.OUT. See $stageRoot\OOPSEND-COMPILE-RUN.LOG."
    }
    $firstCapture = [IO.File]::ReadAllBytes($oopSendOutput)
    Invoke-DosboxSession 'OOPSEND-REPEAT' @('BIN\OOPSEND.EXE') 'max'
    $secondCapture = [IO.File]::ReadAllBytes($oopSendOutput)
    if ([Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($secondCapture)) {
        throw 'Direct Turbo Pascal OOP SEND output differs across two fresh DOSBox-X sessions.'
    }
    $layouts = @{ S = 4; E = 4; X = 5; D = 4; Q = 11; B = 4; I = 4; C = 8; J = 11; M = 12; N = 12; R = 20; F = 20; U = 3; V = 5; W = 22; Z = 21 }
    $oopSendRows = [IO.File]::ReadAllLines($oopSendOutput)
    if ($oopSendRows.Count -ne $layouts.Count) { throw "Direct OOP SEND probe wrote $($oopSendRows.Count) rows; expected $($layouts.Count)." }
    foreach ($line in $oopSendRows) {
        $parts = $line.Trim() -split '\s+'
        if (-not $layouts.ContainsKey($parts[0]) -or $parts.Count -ne ($layouts[$parts[0]] + 1)) {
            throw "Malformed direct OOP SEND row: $line"
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-send.js' `
            $oopSendOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP SEND cursor comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP SEND cursor, lock, length, and control-flow comparison passed.'
    return
}

if ($OopUnknownCounterOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIVU.PAS') -Destination (Join-Path $stageRoot 'OOPGIVU.PAS')
    Write-Host 'Compiling reconstructed Pascal and the direct OOP #GIVE/#TAKE unknown-counter nil-route probe.'
    Invoke-DosboxSession 'OOPGIVU-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPGIVU-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPGIVU.PAS > OOPGIVU.LOG',
        'BIN\OOPGIVU.EXE 1',
        'BIN\OOPGIVU.EXE 2'
    ) 'max'
    foreach ($logName in @('ENGINE.LOG', 'OOPGIVU.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Unknown-counter OOP probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopUnknownRows = [Collections.Generic.List[string]]::new()
    for ($caseId = 1; $caseId -le 2; $caseId++) {
        $caseOutputPath = Join-Path $stageRoot ('OOPGU{0:D2}.OUT' -f $caseId)
        if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
            throw "Direct Pascal unknown-counter case $caseId did not write its output."
        }
        $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
        if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^{0}(?:\s+-?\d+){{9}}$' -f $caseId)) {
            throw "Unexpected direct Pascal unknown-counter case $caseId output: $([string]::Join('; ', $caseOutput))"
        }
        $oopUnknownRows.Add($caseOutput[0])
    }
    $oopUnknownOutput = Join-Path $stageRoot 'OOPGIVU.OUT'
    [IO.File]::WriteAllLines($oopUnknownOutput, $oopUnknownRows, [Text.Encoding]::ASCII)
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-unknown-counter.js' `
            $oopUnknownOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP unknown-counter comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused unknown-counter OOP direct Pascal and D/DP comparison passed.'
    return
}

if ($OopMissingValueOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIVM.PAS') -Destination (Join-Path $stageRoot 'OOPGIVM.PAS')
    Write-Host 'Compiling reconstructed Pascal and the direct OOP #GIVE/#TAKE empty-value branch probe.'
    Invoke-DosboxSession 'OOPGIVM-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPGIVM-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPGIVM.PAS > OOPGIVM.LOG') 'max'
    foreach ($logName in @('ENGINE.LOG', 'OOPGIVM.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Empty-value OOP probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $probeOutput = Join-Path $stageRoot 'OOPGIVM.OUT'
    $firstCapture = $null
    foreach ($runName in @('OOPGIVM-RUN-A', 'OOPGIVM-RUN-B')) {
        if (Test-Path -LiteralPath $probeOutput) { Remove-Item -LiteralPath $probeOutput -Force }
        Invoke-DosboxSession $runName @('BIN\OOPGIVM.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal empty-value OOP probe did not write OOPGIVM.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Direct Pascal OOP empty-value output differed across two fresh DOSBox-X sessions.'
        }
    }
    $pinnedOracle = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-05-e2-05-oop-missing-value.out'
    $pinnedHash = 'E43E3D85CA522C712C0FCBEAB67C9C5DC808F7C05B9280946ADCF4A867D7F34B'
    if (-not (Test-Path -LiteralPath $pinnedOracle -PathType Leaf)) {
        throw "Pinned OOP empty-value Pascal oracle is missing: $pinnedOracle"
    }
    if ((Get-FileHash -LiteralPath $pinnedOracle -Algorithm SHA256).Hash -cne $pinnedHash -or
        [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOracle))) {
        throw 'Fresh direct Pascal OOP empty-value capture differs from the pinned oracle bytes.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-missing-value.js' `
            $probeOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP empty-value comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal OOP empty-value output: $probeOutput"
    Write-Host (Get-Content -LiteralPath $probeOutput -Raw).Trim()
    return
}

if ($OopValueEdgeOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIVX.PAS') -Destination (Join-Path $stageRoot 'OOPGIVX.PAS')
    Write-Host 'Compiling reconstructed Pascal and the direct OOP signed-looking/Integer-overflow counter probe.'
    Invoke-DosboxSession 'OOPGIVX-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPGIVX-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPGIVX.PAS > OOPGIVX.LOG') 'max'
    foreach ($logName in @('ENGINE.LOG', 'OOPGIVX.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP numeric-edge probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $probeOutput = Join-Path $stageRoot 'OOPGIVX.OUT'
    $firstCapture = $null
    foreach ($runName in @('OOPGIVX-RUN-A', 'OOPGIVX-RUN-B')) {
        if (Test-Path -LiteralPath $probeOutput) { Remove-Item -LiteralPath $probeOutput -Force }
        Invoke-DosboxSession $runName @('BIN\OOPGIVX.EXE') 'max'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Pascal OOP numeric-edge probe did not write OOPGIVX.OUT in $runName."
        }
        $capture = [IO.File]::ReadAllBytes($probeOutput)
        if ($null -eq $firstCapture) {
            $firstCapture = $capture
        } elseif ([Convert]::ToBase64String($capture) -ne [Convert]::ToBase64String($firstCapture)) {
            throw 'Direct Pascal OOP numeric-edge output differed across two fresh DOSBox-X sessions.'
        }
    }
    $pinnedOracle = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-05-e2-05-oop-value-edge.out'
    if (-not (Test-Path -LiteralPath $pinnedOracle -PathType Leaf)) {
        throw "Pinned OOP numeric-edge Pascal oracle is missing: $pinnedOracle; fresh output: $probeOutput"
    }
    $pinnedHash = '3DE057F0870E41FEF0C79E77766C709393ED5990B2CD0A7260CC2D6CA2F29EEB'
    if ((Get-FileHash -LiteralPath $pinnedOracle -Algorithm SHA256).Hash -cne $pinnedHash -or
        [Convert]::ToBase64String([IO.File]::ReadAllBytes($probeOutput)) -ne
            [Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOracle))) {
        throw 'Fresh direct Pascal OOP numeric-edge capture differs from the pinned oracle bytes.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-value-edge.js' `
            $probeOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP numeric-edge comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host "Focused direct-Pascal OOP numeric-edge output: $probeOutput"
    Write-Host (Get-Content -LiteralPath $probeOutput -Raw).Trim()
    return
}

if ($OopCounterNonpositiveOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPGIV.PAS') -Destination (Join-Path $stageRoot 'OOPGIV.PAS')
    Write-Host 'Compiling reconstructed Pascal and the direct OOP #GIVE/#TAKE zero-value route probe.'
    Invoke-DosboxSession 'OOPGIVZERO-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPGIVZERO-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPGIV.PAS > OOPGIV.LOG',
        'BIN\OOPGIV.EXE 25',
        'BIN\OOPGIV.EXE 26'
    ) 'max'
    foreach ($logName in @('ENGINE.LOG', 'OOPGIV.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Zero-value OOP counter probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopCounterRows = [Collections.Generic.List[string]]::new()
    foreach ($caseId in @(25, 26)) {
        $caseOutputPath = Join-Path $stageRoot ('OOPGIV{0:D2}.OUT' -f $caseId)
        if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
            throw "Direct Pascal zero-value counter case $caseId did not write its output."
        }
        $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
        if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^{0}(?:\s+-?\d+){{9}}$' -f $caseId)) {
            throw "Unexpected direct Pascal zero-value counter case $caseId output: $([string]::Join('; ', $caseOutput))"
        }
        $oopCounterRows.Add($caseOutput[0])
    }
    $oopCounterOutput = Join-Path $stageRoot 'OOPGIVZERO.OUT'
    [IO.File]::WriteAllLines($oopCounterOutput, $oopCounterRows, [Text.Encoding]::ASCII)
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-counter-nonpositive.js' `
            $oopCounterOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP zero-value counter comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused zero-value OOP #GIVE/#TAKE direct Pascal and D/DP comparison passed.'
    return
}

if ($OopFlowOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPFLOW.PAS') -Destination (Join-Path $stageRoot 'OOPFLOW.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP flow-control state probe.'
    Invoke-DosboxSession 'OOPFLOW-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPFLOW-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPFLOW.PAS > OOPFLOW.LOG',
        'BIN\OOPFLOW.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPFLOW.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP flow probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopFlowOutput = Join-Path $stageRoot 'OOPFLOW.OUT'
    if (-not (Test-Path -LiteralPath $oopFlowOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP flow probe did not write OOPFLOW.OUT. See $stageRoot\OOPFLOW-COMPILE-RUN.LOG."
    }
    $oopFlowRows = [IO.File]::ReadAllLines($oopFlowOutput)
    if ($oopFlowRows.Count -ne 30) {
        throw "Direct Turbo Pascal OOP flow probe wrote $($oopFlowRows.Count) cases; expected 30."
    }
    for ($caseId = 1; $caseId -le 30; $caseId++) {
        if ($oopFlowRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{27}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP flow case $caseId output: $($oopFlowRows[$caseId - 1])"
        }
    }
    Assert-OopFlowOracle $oopFlowOutput
    Write-Host "Direct compiled-Pascal OOP flow probe captured $($oopFlowRows.Count)/30 cases in $oopFlowOutput."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-flow.js' `
            $oopFlowOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP flow comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP flow-control direct Pascal and D/DP comparison passed.'
    return
}

if ($OopFlagsAliasOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPFLAGS.PAS') -Destination (Join-Path $stageRoot 'OOPFLAGS.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP flag-table cursor/state probe.'
    Invoke-DosboxSession 'OOPFLAGS-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $oopFlagsAliasOutput = Invoke-OopFlagsPascalProbe
    foreach ($logName in @('ENGINE.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP flag alias probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-flags.js' `
            $oopFlagsAliasOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP flag alias comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP flag table cursor/state direct Pascal and D/DP comparison passed.'
    return
}

if ($OopPutPushOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #PUT push cases.'
    Invoke-DosboxSession 'OOPPUSH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPPUSH-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPPUSH.PAS > OOPPUSH.LOG',
        'BIN\OOPPUSH.EXE 1',
        'BIN\OOPPUSH.EXE 2'
    ) '10000'
    foreach ($logName in @('ENGINE.LOG', 'OOPPUSH.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OOP #PUT push probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopPutPushRows = [Collections.Generic.List[string]]::new()
    for ($caseId = 1; $caseId -le 2; $caseId++) {
        $caseOutputPath = Join-Path $stageRoot ('OOPPS{0:D2}.OUT' -f $caseId)
        if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
            throw "Turbo Pascal OOP #PUT push case $caseId did not create its output file."
        }
        $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
        if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^\s*{0}(?:\s+-?\d+){{70}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP #PUT push case $caseId output: $([string]::Join('; ', $caseOutput))"
        }
        $oopPutPushRows.Add($caseOutput[0].Trim())
    }
    $oopPutPushOutput = Join-Path $stageRoot 'OOPPUSH.OUT'
    [IO.File]::WriteAllLines($oopPutPushOutput, $oopPutPushRows, [Text.Encoding]::ASCII)
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-put-push.js' `
            $oopPutPushOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #PUT push comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP #PUT push direct Pascal and D/DP comparison passed.'
    return
}

if ($OopCharCellOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #CHAR BoardDrawTile probe.'
    Invoke-DosboxSession 'OOPCHC-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Remove-Item -LiteralPath (Join-Path $stageBin 'OOPCHARC.EXE') -Force -ErrorAction SilentlyContinue
    Invoke-DosboxSession 'OOPCHC-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPCHARC.PAS > OOPCHARC.LOG') 'max'
    $compileLog = Join-Path $stageRoot 'OOPCHARC.LOG'
    if (-not (Test-Path -LiteralPath $compileLog -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal OOP #CHAR cell probe compilation failed. See $compileLog."
    }
    $probeExe = Join-Path $stageBin 'OOPCHARC.EXE'
    if (-not (Test-Path -LiteralPath $probeExe -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\OOPCHARC.EXE. See $compileLog."
    }

    $captures = [Collections.Generic.List[byte[]]]::new()
    foreach ($sessionIndex in 1..2) {
        foreach ($caseId in 1..8) {
            Remove-Item -LiteralPath (Join-Path $stageRoot ('OCHC{0:D2}.OUT' -f $caseId)) -Force -ErrorAction SilentlyContinue
        }
        $commands = [Collections.Generic.List[string]]::new()
        for ($caseId = 1; $caseId -le 8; $caseId++) {
            $commands.Add(('BIN\OOPCHARC.EXE {0}' -f $caseId))
        }
        Invoke-DosboxSession "OOPCHC-DIRECT-$sessionIndex" $commands.ToArray() 'max' $stageRoot 120000
        $rows = [Collections.Generic.List[string]]::new()
        for ($caseId = 1; $caseId -le 8; $caseId++) {
            $casePath = Join-Path $stageRoot ('OCHC{0:D2}.OUT' -f $caseId)
            if (-not (Test-Path -LiteralPath $casePath -PathType Leaf)) {
                throw "Direct Turbo Pascal OOP #CHAR cell case $caseId did not write $casePath."
            }
            $caseRows = [IO.File]::ReadAllLines($casePath)
            if ($caseRows.Count -ne 1) { throw "Unexpected OOP #CHAR cell output in $casePath." }
            $fields = $caseRows[0].Trim() -split '\s+'
            $expectedWrites = if ($caseId -ge 4 -and $caseId -le 6) { 1 } else { 0 }
            if ($fields.Count -ne (3 + 5 * $expectedWrites) -or $fields[0] -ne "$caseId" -or
                $fields[1] -ne "$expectedWrites" -or $fields[2] -ne '0') {
                throw "Unexpected Turbo Pascal OOP #CHAR cell case $caseId output: $($caseRows[0])"
            }
            $rows.Add($caseRows[0].Trim())
        }
        $capturePath = Join-Path $stageRoot "OOPCHARC$sessionIndex.OUT"
        [IO.File]::WriteAllLines($capturePath, $rows, [Text.Encoding]::ASCII)
        $captures.Add([IO.File]::ReadAllBytes($capturePath))
    }
    if ([Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String($captures[1])) {
        throw 'Direct Turbo Pascal OOP #CHAR cell captures differ across two fresh DOSBox-X sessions.'
    }
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\OOPCHARC.OUT'
    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal OOP #CHAR cell output is missing: $pinnedOutput"
    }
    if ([Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedOutput))) {
        throw 'Fresh direct Pascal OOP #CHAR cell capture differs from the pinned OOPCHARC.OUT oracle.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-char-cells.js' `
            (Join-Path $stageRoot 'OOPCHARC1.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_place_tile_cell.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #CHAR cell comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP #CHAR state and ordered cell-write direct Pascal and D/DP comparison passed.'
    return
}

if ($OopPlaceTileOnly) {
    Add-OopPlaceTileProbeHook
    Write-Host 'Compiling the reconstructed Pascal engine and direct OopPlaceTile color/branch probe.'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPCLL.PAS') -Destination (Join-Path $stageRoot 'OOPCLL.PAS')
    Invoke-DosboxSession 'OOPPLC-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPPLC-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPPLC.PAS > OOPPLC.LOG',
        'BIN\OOPPLC.EXE'
    ) '10000'
    foreach ($logName in @('ENGINE.LOG', 'OOPPLC.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OopPlaceTile probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopPlaceTileOutput = Join-Path $stageRoot 'OOPPLC.OUT'
    if (-not (Test-Path -LiteralPath $oopPlaceTileOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OopPlaceTile probe did not write OOPPLC.OUT. See $stageRoot\OOPPLC-COMPILE-RUN.LOG."
    }
    $oopPlaceTileRows = [IO.File]::ReadAllLines($oopPlaceTileOutput)
    if ($oopPlaceTileRows.Count -ne 261) {
        throw "Direct Turbo Pascal OopPlaceTile probe wrote $($oopPlaceTileRows.Count) rows; expected 261."
    }
    for ($row = 0; $row -lt $oopPlaceTileRows.Count; $row++) {
        if ($oopPlaceTileRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{7}}$' -f ($row + 1))) {
            throw "Unexpected Turbo Pascal OopPlaceTile case $($row + 1) output: $($oopPlaceTileRows[$row])"
        }
    }
    foreach ($sessionIndex in 1..2) {
        $cellOutputPath = Join-Path $stageRoot 'OOPCLL.OUT'
        if (Test-Path -LiteralPath $cellOutputPath -PathType Leaf) { Remove-Item -LiteralPath $cellOutputPath -Force }
        Invoke-DosboxSession "OOPCELL-$sessionIndex" @(
            'TPC.EXE /B /EBIN /UBIN OOPCLL.PAS > OOPCLL.LOG',
            'BIN\OOPCLL.EXE'
        ) 'max' $stageRoot 120000
        $cellCompileLog = Join-Path $stageRoot 'OOPCLL.LOG'
        if (-not (Test-Path -LiteralPath $cellCompileLog -PathType Leaf) -or
            [IO.File]::ReadAllText($cellCompileLog) -match 'Error\s+\d+:') {
            throw "Direct Turbo Pascal OopPlaceTile cell probe compilation failed in session $sessionIndex. See $cellCompileLog."
        }
        if (-not (Test-Path -LiteralPath $cellOutputPath -PathType Leaf)) {
            throw "Direct Turbo Pascal OopPlaceTile cell session $sessionIndex did not write OOPCLL.OUT."
        }
        Copy-Item -LiteralPath $cellOutputPath -Destination (Join-Path $stageRoot "OOPCLL$sessionIndex.OUT") -Force
    }
    $oopPlaceTileCellFirst = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'OOPCLL1.OUT'))
    $oopPlaceTileCellSecond = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'OOPCLL2.OUT'))
    if ($oopPlaceTileCellFirst.Length -ne $oopPlaceTileCellSecond.Length -or
        [Convert]::ToBase64String($oopPlaceTileCellFirst) -cne [Convert]::ToBase64String($oopPlaceTileCellSecond)) {
        throw 'Fresh direct Turbo Pascal OopPlaceTile cell captures differ.'
    }
    $oopPlaceTileCellOracle = Join-Path $PSScriptRoot 'oracle-outputs\OOPCLL.OUT'
    $oopPlaceTileCellOracleHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oopPlaceTileCellOracle).Hash
    if ($oopPlaceTileCellOracleHash -cne '53F282A15C57FFAFE8F249A7C97F3835625216C69EAAA9C149121C2F741161D4' -or
        $oopPlaceTileCellFirst.Length -ne 8620 -or
        [Convert]::ToBase64String($oopPlaceTileCellFirst) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($oopPlaceTileCellOracle))) {
        throw 'Fresh direct Turbo Pascal OopPlaceTile cell capture differs from the pinned OOPCLL.OUT oracle.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-place-tile.js' `
            $oopPlaceTileOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OopPlaceTile comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-place-tile-cells.js' `
            (Join-Path $stageRoot 'OOPCLL1.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_place_tile_cell.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OopPlaceTile cell comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OopPlaceTile state and cell-write direct Pascal and D/DP comparisons passed.'
    return
}

if ($OopRestartLabelOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPRSTR.PAS') -Destination (Join-Path $stageRoot 'OOPRSTR.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct targeted RESTART-label probe.'
    Invoke-DosboxSession 'OOPRSTR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPRSTR-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPRSTR.PAS > OOPRSTR.LOG',
        'BIN\OOPRSTR.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPRSTR.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal RESTART-label probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopRestartLabelOutput = Join-Path $stageRoot 'OOPRSTR.OUT'
    if (-not (Test-Path -LiteralPath $oopRestartLabelOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal RESTART-label probe did not write OOPRSTR.OUT. See $stageRoot\OOPRSTR-COMPILE-RUN.LOG."
    }
    $oopRestartLabelRows = [IO.File]::ReadAllLines($oopRestartLabelOutput)
    if ($oopRestartLabelRows.Count -ne 2) {
        throw "Direct Turbo Pascal RESTART-label probe wrote $($oopRestartLabelRows.Count) rows; expected 2."
    }
    for ($row = 0; $row -lt $oopRestartLabelRows.Count; $row++) {
        if ($oopRestartLabelRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{5}}$' -f ($row + 1))) {
            throw "Unexpected Turbo Pascal RESTART-label case $($row + 1) output: $($oopRestartLabelRows[$row])"
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-restart-label.js' `
            $oopRestartLabelOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production targeted RESTART-label comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused targeted RESTART-label direct Pascal and D/DP comparison passed.'
    return
}

if ($OopScriptEntryOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPENT.PAS') -Destination (Join-Path $stageRoot 'OOPENT.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP header/directional-entry probe.'
    Invoke-DosboxSession 'OOPENT-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPENT-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPENT.PAS > OOPENT.LOG',
        'BIN\OOPENT.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPENT.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OOP entry probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopEntryOutput = Join-Path $stageRoot 'OOPENT.OUT'
    if (-not (Test-Path -LiteralPath $oopEntryOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP entry probe did not write OOPENT.OUT. See $stageRoot\OOPENT-COMPILE-RUN.LOG."
    }
    $oopEntryRows = [IO.File]::ReadAllLines($oopEntryOutput)
    if ($oopEntryRows.Count -ne 5) {
        throw "Direct Turbo Pascal OOP entry probe wrote $($oopEntryRows.Count) rows; expected 5."
    }
    for ($row = 0; $row -lt $oopEntryRows.Count; $row++) {
        if ($oopEntryRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{10}}$' -f ($row + 1))) {
            throw "Unexpected Turbo Pascal OOP entry case $($row + 1) output: $($oopEntryRows[$row])"
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-script-entry.js' `
            $oopEntryOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP script-entry comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP header/directional-entry direct Pascal and D/DP comparison passed.'
    return
}

if ($OopScriptEntryPushOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPBENT.PAS') -Destination (Join-Path $stageRoot 'OOPBENT.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP slash/query push-entry cases.'
    Invoke-DosboxSession 'OOPBENT-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPBENT-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPBENT.PAS > OOPBENT.LOG',
        'BIN\OOPBENT.EXE 1',
        'BIN\OOPBENT.EXE 2',
        'BIN\OOPBENT.EXE 3',
        'BIN\OOPBENT.EXE 4',
        'BIN\OOPBENT.EXE 5',
        'BIN\OOPBENT.EXE 6'
    ) '10000'
    foreach ($logName in @('ENGINE.LOG', 'OOPBENT.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OOP entry-push probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopEntryPushRows = [Collections.Generic.List[string]]::new()
    for ($caseId = 1; $caseId -le 6; $caseId++) {
        $caseOutputPath = Join-Path $stageRoot ('OOPBE{0}T.OUT' -f $caseId)
        if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
            throw "Turbo Pascal OOP entry-push case $caseId did not create its output file."
        }
        $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
        if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^\s*{0}(?:\s+-?\d+){{24}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP entry-push case $caseId output: $([string]::Join('; ', $caseOutput))"
        }
        $oopEntryPushRows.Add($caseOutput[0].Trim())
    }
    $oopEntryPushOutput = Join-Path $stageRoot 'OOPBENT.OUT'
    [IO.File]::WriteAllLines($oopEntryPushOutput, $oopEntryPushRows, [Text.Encoding]::ASCII)
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-entry-push.js' `
            $oopEntryPushOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP directional entry-push comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP slash/query push-entry direct Pascal and D/DP comparison passed.'
    return
}

if ($OopTextWindowDispatchOnly) {
    Set-TextWindowLabelPascalHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPWIN.PAS') -Destination (Join-Path $stageRoot 'OOPWIN.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP text-window dispatch probe.'
    Invoke-DosboxSession 'OOPWIN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPWIN-COMPILE-RUN' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC OOPWIN.PAS > OOPWIN.LOG',
        'BIN\OOPWIN.EXE'
    ) '12000'
    foreach ($logName in @('ENGINE.LOG', 'OOPWIN.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Turbo Pascal OOP text-window probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopWindowOutput = Join-Path $stageRoot 'OOPWIN.OUT'
    if (-not (Test-Path -LiteralPath $oopWindowOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP text-window probe did not write OOPWIN.OUT. See $stageRoot\OOPWIN-COMPILE-RUN.LOG."
    }
    $oopWindowRows = [IO.File]::ReadAllLines($oopWindowOutput)
    if ($oopWindowRows.Count -ne 7) {
        throw "Direct Turbo Pascal OOP text-window probe wrote $($oopWindowRows.Count) rows; expected 7."
    }
    for ($row = 0; $row -lt $oopWindowRows.Count; $row++) {
        if (($oopWindowRows[$row].Trim() -split '\s+').Count -ne 108) {
            throw "Unexpected Turbo Pascal OOP text-window case $($row + 1) output shape."
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-text-window-dispatch.js' `
            $oopWindowOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP text-window dispatch comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP text-window dispatch direct Pascal and D/DP comparison passed.'
    return
}

if ($OopBecomeDieOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPBD.PAS') -Destination (Join-Path $stageRoot 'OOPBD.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP #BECOME/#DIE probe.'
    Invoke-DosboxSession 'OOPBD-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPBD-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPBD.PAS > OOPBD.LOG',
        'BIN\OOPBD.EXE'
    ) '5000'
    $oopBecomeDieOutput = Join-Path $stageRoot 'OOPBD.OUT'
    $oopBecomeDieFirstOutput = Join-Path $stageRoot 'OOPBD-FIRST.OUT'
    $oopBecomeDiePinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\OOPBD.OUT'
    if (-not (Test-Path -LiteralPath $oopBecomeDiePinnedOutput -PathType Leaf)) {
        throw "Pinned direct Pascal OOP BECOME/DIE output is missing: $oopBecomeDiePinnedOutput"
    }
    if (-not (Test-Path -LiteralPath $oopBecomeDieOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP BECOME/DIE probe did not write OOPBD.OUT. See $stageRoot\OOPBD-COMPILE-RUN.LOG."
    }
    Copy-Item -LiteralPath $oopBecomeDieOutput -Destination $oopBecomeDieFirstOutput
    Invoke-DosboxSession 'OOPBD-REPEAT' @('BIN\OOPBD.EXE') '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPBD.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP BECOME/DIE probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    if (-not (Test-Path -LiteralPath $oopBecomeDieOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP BECOME/DIE probe did not write OOPBD.OUT. See $stageRoot\OOPBD-COMPILE-RUN.LOG."
    }
    $oopBecomeDieRows = [IO.File]::ReadAllLines($oopBecomeDieOutput)
    if ($oopBecomeDieRows.Count -ne 3) {
        throw "Direct Turbo Pascal OOP BECOME/DIE probe wrote $($oopBecomeDieRows.Count) cases; expected 3."
    }
    for ($caseId = 1; $caseId -le 2; $caseId++) {
        if ($oopBecomeDieRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{6}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP BECOME/DIE case $caseId output: $($oopBecomeDieRows[$caseId - 1])"
        }
    }
    $oopDynamicBecomeFields = $oopBecomeDieRows[2].Trim() -split '\s+'
    $oopDynamicBecomeNonNumericFields = @($oopDynamicBecomeFields | Where-Object { $_ -notmatch '^-?\d+$' })
    if (($oopDynamicBecomeFields.Count -ne 22) -or ($oopDynamicBecomeFields[0] -ne '3') -or ($oopDynamicBecomeNonNumericFields.Count -ne 0)) {
        throw "Unexpected Turbo Pascal dynamic OOP BECOME case output: $($oopBecomeDieRows[2])"
    }
    $oopBecomeDieFirstBytes = [IO.File]::ReadAllBytes($oopBecomeDieFirstOutput)
    $oopBecomeDieSecondBytes = [IO.File]::ReadAllBytes($oopBecomeDieOutput)
    if ((Convert-BytesToHexString $oopBecomeDieFirstBytes) -cne (Convert-BytesToHexString $oopBecomeDieSecondBytes)) {
        throw 'Direct Turbo Pascal OOP BECOME/DIE output differs between two fresh DOSBox-X sessions.'
    }
    $oopBecomeDiePinnedBytes = [IO.File]::ReadAllBytes($oopBecomeDiePinnedOutput)
    if ((Convert-BytesToHexString $oopBecomeDieSecondBytes) -cne (Convert-BytesToHexString $oopBecomeDiePinnedBytes)) {
        throw "Direct Turbo Pascal OOP BECOME/DIE output differs from its pinned oracle: $oopBecomeDiePinnedOutput"
    }
    Write-Host "Direct compiled-Pascal OOP BECOME/DIE probe captured $($oopBecomeDieRows.Count)/3 routes in two byte-identical fresh sessions."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-become-die.js' `
            $oopBecomeDieOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BECOME/DIE comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP BECOME/DIE direct Pascal and D/DP comparison passed, including dynamic stat allocation.'
    return
}

if ($OopErrorsOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPERR.PAS') -Destination (Join-Path $stageRoot 'OOPERR.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP error-path probe.'
    Invoke-DosboxSession 'OOPERR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPERR-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPERR.PAS > OOPERR.LOG',
        'BIN\OOPERR.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPERR.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP error probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopErrorOutput = Join-Path $stageRoot 'OOPERR.OUT'
    if (-not (Test-Path -LiteralPath $oopErrorOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP error probe did not write OOPERR.OUT. See $stageRoot\OOPERR-COMPILE-RUN.LOG."
    }
    $oopErrorRows = [IO.File]::ReadAllLines($oopErrorOutput)
    if ($oopErrorRows.Count -ne 9) {
        throw "Direct Turbo Pascal OOP error probe wrote $($oopErrorRows.Count) cases; expected 9."
    }
    Write-Host "Direct compiled-Pascal OOP error probe passed setup: $($oopErrorRows.Count)/9 rows captured in $oopErrorOutput."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-errors.js' `
            $oopErrorOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_errors.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP error comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP error-path direct Pascal and D/DP comparison passed.'
    return
}

if ($OopDirectionsOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPDIR.PAS') -Destination (Join-Path $stageRoot 'OOPDIR.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and direct OOP direction-alias probe.'
    Invoke-DosboxSession 'OOPDIR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPDIR-COMPILE-RUN' @(
        'TPC.EXE /B /EBIN /UBIN OOPDIR.PAS > OOPDIR.LOG',
        'BIN\OOPDIR.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'OOPDIR.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP direction probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $oopDirectionOutput = Join-Path $stageRoot 'OOPDIR.OUT'
    if (-not (Test-Path -LiteralPath $oopDirectionOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP direction probe did not write OOPDIR.OUT. See $stageRoot\OOPDIR-COMPILE-RUN.LOG."
    }
    $oopDirectionRows = [IO.File]::ReadAllLines($oopDirectionOutput)
    if ($oopDirectionRows.Count -ne 28) {
        throw "Direct Turbo Pascal OOP direction probe wrote $($oopDirectionRows.Count) cases; expected 28."
    }
    for ($caseId = 1; $caseId -le 28; $caseId++) {
        if ($oopDirectionRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{14}}$' -f $caseId)) {
            throw "Unexpected Turbo Pascal OOP direction case $caseId output: $($oopDirectionRows[$caseId - 1])"
        }
    }
    $expectedDirectionOutput = Join-Path $repoRoot 'tools\compatibility\evidence\2026-11-30-e2-05-oop-directions.out'
    if (-not (Test-Path -LiteralPath $expectedDirectionOutput -PathType Leaf)) {
        throw "Pinned OOP direction oracle output is missing: $expectedDirectionOutput"
    }
    $actualDirectionHash = (Get-FileHash -LiteralPath $oopDirectionOutput -Algorithm SHA256).Hash
    $expectedDirectionHash = (Get-FileHash -LiteralPath $expectedDirectionOutput -Algorithm SHA256).Hash
    if ($actualDirectionHash -ne $expectedDirectionHash) {
        throw "OOP direction oracle output changed: generated SHA-256 $actualDirectionHash does not match the pinned $expectedDirectionHash."
    }
    Write-Host "Direct compiled-Pascal OOP direction probe captured $($oopDirectionRows.Count)/28 cases."
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-directions.js' `
            $oopDirectionOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_errors.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP direction comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP direction alias direct Pascal and D/DP comparison passed.'
    return
}

if ($OopParserOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine and focused OOP parser/line-reader probe.'
    Invoke-DosboxSession 'OOPPARSE-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    Invoke-DosboxSession 'OOPPARSE-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPPARSE.PAS > OOPPARSE.LOG') 'max'
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OOPPARSE.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\OOPPARSE.EXE. See $stageRoot\OOPPARSE.LOG and $stageRoot\OOPPARSE-COMPILE.LOG."
    }
    Invoke-DosboxSession 'OOPPARSEPRB' @('BIN\OOPPARSE.EXE') 'max'

    foreach ($logName in @('ENGINE.LOG', 'OOPPARSE.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "OOP parser probe did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }

    $oopParserOutput = Join-Path $stageRoot 'OOPPARSE.OUT'
    if (-not (Test-Path -LiteralPath $oopParserOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal OOP parser probe did not write OOPPARSE.OUT. See $stageRoot\OOPPARSEPRB.LOG."
    }
    $oopParserRows = [IO.File]::ReadAllLines($oopParserOutput)
    if ($oopParserRows.Count -ne 2837) {
        throw "Turbo Pascal OOP parser probe should contain 2,837 rows; found $($oopParserRows.Count)."
    }
    $expectedOopParserOutput = Join-Path $repoRoot 'tools\compatibility\evidence\2026-12-01-e2-05-oop-parser.out'
    if (-not (Test-Path -LiteralPath $expectedOopParserOutput -PathType Leaf)) {
        throw "Pinned OOP parser oracle output is missing: $expectedOopParserOutput"
    }
    # Turbo Pascal writes DOS CRLF text records; the checked-in oracle uses LF.
    # Normalize only record endings before hashing so this pin checks output
    # content instead of host-side text-file newline encoding.
    $actualOopParserCanonical = [Text.Encoding]::ASCII.GetBytes(
        ([IO.File]::ReadAllText($oopParserOutput)).Replace("`r`n", "`n")
    )
    $expectedOopParserCanonical = [IO.File]::ReadAllBytes($expectedOopParserOutput)
    $oopParserSha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $actualOopParserHash = Convert-BytesToHexString $oopParserSha256.ComputeHash($actualOopParserCanonical)
        $expectedOopParserHash = Convert-BytesToHexString $oopParserSha256.ComputeHash($expectedOopParserCanonical)
    } finally {
        $oopParserSha256.Dispose()
    }
    if ($actualOopParserHash -ne $expectedOopParserHash) {
        throw "OOP parser oracle output changed: generated SHA-256 $actualOopParserHash does not match the pinned $expectedOopParserHash."
    }
    Write-Host "Direct compiled-Pascal parser probe captured $($oopParserRows.Count)/2,837 rows."

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-parser.js' `
            $oopParserOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP parser comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused OOP parser/line-reader direct Pascal and D/DP comparison passed.'
    return
}

if ($SoundQueueOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SNDQUEUE.PAS') -Destination (Join-Path $stageRoot 'SNDQUEUE.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal SoundQueue matrix.'
    Invoke-DosboxSession 'SNDQUEUE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC SNDQUEUE.PAS > SNDQUEUE.LOG',
        'BIN\SNDQUEUE.EXE'
    ) '3000'

    $soundQueueOutput = Join-Path $stageRoot 'SNDQUE.OUT'
    if (-not (Test-Path -LiteralPath $soundQueueOutput -PathType Leaf)) {
        throw "Focused SoundQueue probe did not write SNDQUE.OUT. See $stageRoot\SNDQUEUE.LOG."
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-sound-queue.js' `
            $soundQueueOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production SoundQueue comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused SoundQueue direct Pascal and D/DP comparison passed.'
    return
}

if ($PauseOnErrorOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PAUSERR.PAS') -Destination (Join-Path $stageRoot 'PAUSERR.PAS')
    $firstOutput = Join-Path $stageRoot 'PAUSERR-A.OUT'
    $secondOutput = Join-Path $stageRoot 'PAUSERR-B.OUT'
    $captureOutput = Join-Path $stageRoot 'PAUSERR.OUT'
    $pinnedOutput = Join-Path $PSScriptRoot 'oracle-outputs\PAUSERR.OUT'

    Write-Host 'Compiling the direct Turbo Pascal PauseOnError call-site probe.'
    Invoke-DosboxSession 'PAUSERR-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC PAUSERR.PAS > PAUSERR.LOG'
    ) '3000'
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'PAUSERR.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\PAUSERR.EXE. See $stageRoot\PAUSERR.LOG."
    }

    foreach ($capture in @(@{ Name = 'PAUSERR-A'; Destination = $firstOutput }, @{ Name = 'PAUSERR-B'; Destination = $secondOutput })) {
        if (Test-Path -LiteralPath $captureOutput -PathType Leaf) { Remove-Item -LiteralPath $captureOutput -Force }
        Invoke-DosboxSession $capture.Name @('BIN\PAUSERR.EXE') '3000'
        if (-not (Test-Path -LiteralPath $captureOutput -PathType Leaf)) {
            throw "Direct Pascal PauseOnError run $($capture.Name) did not write PAUSERR.OUT."
        }
        Copy-Item -LiteralPath $captureOutput -Destination $capture.Destination -Force
    }

    $firstText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($firstOutput)).Replace("`r`n", "`n")
    $secondText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($secondOutput)).Replace("`r`n", "`n")
    if ($firstText -cne $secondText) {
        throw 'PauseOnError queue state differed across two fresh DOSBox-X sessions.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        foreach ($pascalCapture in @($firstOutput, $secondOutput)) {
            & node 'tools/pascal-compat/compare-pause-on-error.js' `
                $pascalCapture `
                (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PauseOnError sound comparison failed for $pascalCapture with exit code $LASTEXITCODE." }
        }
    } finally {
        Pop-Location
    }

    if (-not (Test-Path -LiteralPath $pinnedOutput -PathType Leaf)) {
        throw "Pinned PauseOnError oracle output is missing: $pinnedOutput"
    }
    $expectedText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($pinnedOutput)).Replace("`r`n", "`n")
    if ($secondText -cne $expectedText) {
        throw 'Direct Pascal PauseOnError output differs from the pinned compiled-oracle capture.'
    }
    Write-Host 'PauseOnError direct Pascal capture repeated byte-identically and matched the pinned oracle output.'
    return
}

if ($SoundParseOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SNDPRB.PAS') -Destination (Join-Path $stageRoot 'SNDPRB.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal SoundParse matrix.'
    Invoke-DosboxSession 'SNDPRB' @(
        'TPC.EXE /B /EBIN /ISRC /USRC SNDPRB.PAS > SNDPRB.LOG',
        'BIN\SNDPRB.EXE'
    ) '3000'

    $soundParseOutput = Join-Path $stageRoot 'SNDPRB.OUT'
    if (-not (Test-Path -LiteralPath $soundParseOutput -PathType Leaf)) {
        throw "Focused SoundParse probe did not write SNDPRB.OUT. See $stageRoot\SNDPRB.LOG."
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-sound-parse.js' `
            $soundParseOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\sound_parse.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production SoundParse comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused SoundParse direct Pascal and D/DP comparison passed.'
    return
}

if ($BoardEnterOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOARDIN.PAS') -Destination (Join-Path $stageRoot 'BOARDIN.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and focused BoardEnter probe.'
    Invoke-DosboxSession 'BOARDIN-COMPILE' @(
        'TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG',
        'TPC.EXE /B /EBIN /UBIN BOARDIN.PAS > BOARDIN.LOG'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'BOARDIN.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Focused BoardEnter compile did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }

    $boardEnterOutput = Join-Path $stageRoot 'BOARDIN.OUT'
    $captures = [Collections.Generic.List[byte[]]]::new()
    foreach ($runName in @('BOARDIN-RUN-A', 'BOARDIN-RUN-B')) {
        if (Test-Path -LiteralPath $boardEnterOutput -PathType Leaf) {
            Remove-Item -LiteralPath $boardEnterOutput -Force
        }
        Invoke-DosboxSession $runName @('BIN\BOARDIN.EXE') '5000'
        if (-not (Test-Path -LiteralPath $boardEnterOutput -PathType Leaf)) {
            throw "Direct Pascal BoardEnter probe did not write BOARDIN.OUT in $runName."
        }
        $captures.Add([IO.File]::ReadAllBytes($boardEnterOutput))
    }
    if ([Convert]::ToBase64String($captures[0]) -cne [Convert]::ToBase64String($captures[1])) {
        throw 'Direct Pascal BoardEnter output differs across two fresh DOSBox-X sessions.'
    }

    $pinnedBoardEnter = Join-Path $PSScriptRoot 'oracle-outputs\BOARDIN.OUT'
    if (-not (Test-Path -LiteralPath $pinnedBoardEnter -PathType Leaf)) {
        throw "Pinned direct-Pascal BoardEnter output is missing: $pinnedBoardEnter"
    }
    $expectedBoardEnter = [IO.File]::ReadAllLines($pinnedBoardEnter)
    $actualBoardEnter = [IO.File]::ReadAllLines($boardEnterOutput)
    if ($actualBoardEnter.Count -ne $expectedBoardEnter.Count) {
        throw "Direct Pascal BoardEnter output has $($actualBoardEnter.Count) rows; expected $($expectedBoardEnter.Count)."
    }
    for ($i = 0; $i -lt $expectedBoardEnter.Count; $i++) {
        if ($actualBoardEnter[$i] -cne $expectedBoardEnter[$i]) {
            throw "Direct Pascal BoardEnter row $($i + 1) differs from its pinned capture."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-board-enter.js' `
            $boardEnterOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\tick_exit.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardEnter differential failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused BoardEnter direct Pascal, repeatability, and production comparisons passed.'
    return
}

if ($BoardEdgeOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOARDENT.PAS') -Destination (Join-Path $stageRoot 'BOARDENT.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine and focused BoardEdgeTouch probe.'
    Invoke-DosboxSession 'BOARDENT' @(
        'TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG',
        'TPC.EXE /B /EBIN /UBIN BOARDENT.PAS > BOARDENT.LOG',
        'BIN\BOARDENT.EXE'
    ) '5000'
    foreach ($logName in @('ENGINE.LOG', 'BOARDENT.LOG')) {
        $logPath = Join-Path $stageRoot $logName
        if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
            throw "Focused BoardEdgeTouch compile did not write $logName."
        }
        if ([IO.File]::ReadAllText($logPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal reported a compile error. See $logPath."
        }
    }
    $boardEdgeOutput = Join-Path $stageRoot 'BOARDENT.OUT'
    if (-not (Test-Path -LiteralPath $boardEdgeOutput -PathType Leaf)) {
        throw "Focused BoardEdgeTouch probe did not write BOARDENT.OUT. See $stageRoot\BOARDENT.LOG."
    }
    $expectedBoardEdge = @(
        'edge-north board 1 player 30 25 tile 4 delta 0 0 start 30 25 time 0 paused 0',
        'edge-south board 2 player 30 1 tile 4 delta 0 0 start 30 1 time 0 paused 0',
        'edge-west board 3 player 60 12 tile 4 delta 0 0 start 60 12 time 0 paused 0',
        'edge-east board 4 player 1 12 tile 4 delta 0 0 start 1 12 time 0 paused 0',
        'edge-blocked board 0 player 30 1 tile 4 delta 0 -1 start 30 1 time 42 paused 0',
        'edge-existing-player board 1 player 30 25 tile 4 delta 0 0 start 30 25 time 0 paused 0',
        'edge-no-neighbor board 0 player 30 1 tile 4 delta 0 -1 start 30 1 time 42 paused 0'
    )
    $actualBoardEdge = [IO.File]::ReadAllLines($boardEdgeOutput)
    if ($actualBoardEdge.Count -ne $expectedBoardEdge.Count) {
        throw "Focused BoardEdgeTouch probe wrote $($actualBoardEdge.Count) rows; expected $($expectedBoardEdge.Count)."
    }
    for ($i = 0; $i -lt $expectedBoardEdge.Count; $i++) {
        if ($actualBoardEdge[$i] -cne $expectedBoardEdge[$i]) {
            throw "BoardEdgeTouch Pascal row $i differs. Expected '$($expectedBoardEdge[$i])'; received '$($actualBoardEdge[$i])'."
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-board-edge.js' `
            $boardEdgeOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\board_edge.wasm') `
            (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardEdgeTouch differential failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused BoardEdgeTouch Pascal, callback, and full-transition comparisons passed.'
    return
}

if ($DrawSurroundingsRngOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the DrawPlayerSurroundings seeded cell-event probe.'
	Invoke-DosboxSession 'DRAWRNG-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if (-not (Test-Path -LiteralPath $engineLogPath -PathType Leaf) -or
		[IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal DrawPlayerSurroundings probe twice.'
	Invoke-DosboxSession 'DRAWRNG-COMPILE' @('TPC.EXE /B /EBIN /UBIN DRAWRNG.PAS > DRAWRNG.LOG')
	$probeLogPath = Join-Path $stageRoot 'DRAWRNG.LOG'
	if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'DRAWRNG.EXE') -PathType Leaf) -or
		[IO.File]::ReadAllText($probeLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal DrawPlayerSurroundings probe compilation failed. See $probeLogPath."
	}
	Invoke-DosboxSession 'DRAWRNG-CAPTURE-A' @('BIN\DRAWRNG.EXE') 'max'
	$rngOutput = Join-Path $stageRoot 'DRAWRNG.OUT'
	$cellOutput = Join-Path $stageRoot 'DRAWCEL.OUT'
	$positionOutput = Join-Path $stageRoot 'DRAWPOS.BIN'
	$bombPositionOutput = Join-Path $stageRoot 'DRAWBOM.BIN'
	$phaseTwoMatrixOutput = Join-Path $stageRoot 'DRAWPH2M.BIN'
	if (-not (Test-Path -LiteralPath $rngOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $cellOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $positionOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $bombPositionOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $phaseTwoMatrixOutput -PathType Leaf)) {
		throw "First direct DrawPlayerSurroundings capture did not write all five output files. See $stageRoot\DRAWRNG-CAPTURE-A.LOG."
	}
	$rngFirst = [IO.File]::ReadAllBytes($rngOutput)
	$cellFirst = [IO.File]::ReadAllBytes($cellOutput)
	$positionFirst = [IO.File]::ReadAllBytes($positionOutput)
	$bombPositionFirst = [IO.File]::ReadAllBytes($bombPositionOutput)
	$phaseTwoMatrixFirst = [IO.File]::ReadAllBytes($phaseTwoMatrixOutput)
	Invoke-DosboxSession 'DRAWRNG-CAPTURE-B' @('BIN\DRAWRNG.EXE') 'max'
	$rngSecond = [IO.File]::ReadAllBytes($rngOutput)
	$cellSecond = [IO.File]::ReadAllBytes($cellOutput)
	$positionSecond = [IO.File]::ReadAllBytes($positionOutput)
	$bombPositionSecond = [IO.File]::ReadAllBytes($bombPositionOutput)
	$phaseTwoMatrixSecond = [IO.File]::ReadAllBytes($phaseTwoMatrixOutput)
	$rngFirstHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($rngFirst))
	$rngSecondHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($rngSecond))
	$cellFirstHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($cellFirst))
	$cellSecondHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($cellSecond))
	$positionFirstHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($positionFirst))
	$positionSecondHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($positionSecond))
	$bombPositionFirstHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bombPositionFirst))
	$bombPositionSecondHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bombPositionSecond))
	$phaseTwoMatrixFirstHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($phaseTwoMatrixFirst))
	$phaseTwoMatrixSecondHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($phaseTwoMatrixSecond))
	if ($rngFirstHash -cne $rngSecondHash -or $cellFirstHash -cne $cellSecondHash -or
		$positionFirstHash -cne $positionSecondHash -or $bombPositionFirstHash -cne $bombPositionSecondHash -or
		$phaseTwoMatrixFirstHash -cne $phaseTwoMatrixSecondHash) {
		throw 'Repeated direct Pascal DrawPlayerSurroundings captures were not byte-identical.'
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-draw-surroundings-rng.js' `
			$rngOutput `
			$cellOutput `
			$positionOutput `
			$bombPositionOutput `
			$phaseTwoMatrixOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings RNG comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused DrawPlayerSurroundings RNG, phase-0/1/2 origin matrices, repeatability, runtime suite, and D/DP comparisons passed.'
	return
}

if ($DrawSurroundingsStarOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the DrawPlayerSurroundings Star-damage probe.'
	Invoke-DosboxSession 'DRAWSTAR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Star-damage probe.'
	Invoke-DosboxSession 'DRAWSTAR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DRAWSTAR.PAS > DRAWSTAR.LOG',
		'BIN\DRAWSTAR.EXE'
	) '5000'
	$starOutput = Join-Path $stageRoot 'DRAWSTAR.OUT'
	$starCellOutput = Join-Path $stageRoot 'DRAWSTC.OUT'
	if (-not (Test-Path -LiteralPath $starOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $starCellOutput -PathType Leaf)) {
		throw "Focused DrawPlayerSurroundings Star probe did not write both output files. See $stageRoot\DRAWSTAR-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-draw-star-damage.js' `
			$starOutput `
			$starCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings Star-damage comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused DrawPlayerSurroundings Star-damage direct Pascal and D/DP comparison passed.'
	return
}

if ($DrawSurroundingsBreakableOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the DrawPlayerSurroundings Breakable bomb-phase probe.'
	Invoke-DosboxSession 'DRAWBRK-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Breakable bomb-phase probe.'
	Invoke-DosboxSession 'DRAWBRK-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DRAWBRK.PAS > DRAWBRK.LOG',
		'BIN\DRAWBRK.EXE'
	) '5000'
	$breakOutput = Join-Path $stageRoot 'DRAWBRK.OUT'
	$breakCellOutput = Join-Path $stageRoot 'DRWBCEL.OUT'
	if (-not (Test-Path -LiteralPath $breakOutput -PathType Leaf) -or
		-not (Test-Path -LiteralPath $breakCellOutput -PathType Leaf)) {
		throw "Focused DrawPlayerSurroundings Breakable probe did not write both output files. See $stageRoot\DRAWBRK-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-draw-breakable-bomb.js' `
			$breakOutput `
			$breakCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings Breakable comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused DrawPlayerSurroundings Breakable direct Pascal and D/DP comparison passed.'
	return
}

if ($DrawSurroundingsPhaseTwoOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the DrawPlayerSurroundings phase-two Breakable probe.'
	Invoke-DosboxSession 'DRAWPH2-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal phase-two Breakable probe.'
	Invoke-DosboxSession 'DRAWPH2-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DRAWPH2.PAS > DRAWPH2.LOG',
		'BIN\DRAWPH2.EXE'
	) '5000'
	$phase2Output = Join-Path $stageRoot 'DRAWPH2.OUT'
	$phase2CellOutput = Join-Path $stageRoot 'DRW2CEL.OUT'
	if (-not (Test-Path -LiteralPath $phase2Output -PathType Leaf) -or
		-not (Test-Path -LiteralPath $phase2CellOutput -PathType Leaf)) {
		throw "Focused DrawPlayerSurroundings phase-two Breakable probe did not write both output files. See $stageRoot\DRAWPH2-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-draw-phase2-breakable.js' `
			$phase2Output `
			$phase2CellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings phase-two Breakable comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused DrawPlayerSurroundings phase-two Breakable direct Pascal and D/DP comparison passed.'
	return
}

if ($DrawSurroundingsPhaseTwoNonBreakableOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the DrawPlayerSurroundings phase-two non-Breakable probe.'
	Invoke-DosboxSession 'DRAWPH2F-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal phase-two non-Breakable probe.'
	Invoke-DosboxSession 'DRAWPH2F-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DRAWPH2F.PAS > DRAWPH2F.LOG',
		'BIN\DRAWPH2F.EXE'
	) '5000'
	$phase2Output = Join-Path $stageRoot 'DRAWPH2F.OUT'
	$phase2CellOutput = Join-Path $stageRoot 'DRW2FCL.OUT'
	if (-not (Test-Path -LiteralPath $phase2Output -PathType Leaf) -or
		-not (Test-Path -LiteralPath $phase2CellOutput -PathType Leaf)) {
		throw "Focused DrawPlayerSurroundings phase-two non-Breakable probe did not write both output files. See $stageRoot\DRAWPH2F-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-draw-phase2-nonbreakable.js' `
			$phase2Output `
			$phase2CellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings phase-two non-Breakable comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused DrawPlayerSurroundings phase-two non-Breakable direct Pascal and D/DP comparison passed.'
	return
}

if ($DefaultCallbacksOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the default element callback probe.'
	Invoke-DosboxSession 'DEFCB-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal default-callback probe.'
	Invoke-DosboxSession 'DEFCB-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DEFCB.PAS > DEFCB.LOG',
		'BIN\DEFCB.EXE'
	) '5000'
	$defaultCallbackOutput = Join-Path $stageRoot 'DEFCB.OUT'
	if (-not (Test-Path -LiteralPath $defaultCallbackOutput -PathType Leaf)) {
		throw "Focused default element callback probe did not write DEFCB.OUT. See $stageRoot\DEFCB-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-default-element-callbacks.js' `
			$defaultCallbackOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production default element callback comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused default callback direct Pascal and D/DP comparison passed.'
	return
}

if ($DamagingTouchOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the ElementDamagingTouch probe.'
	Invoke-DosboxSession 'DAMTOUCH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling the direct Turbo Pascal damaging-touch probe.'
	Invoke-DosboxSession 'DAMTOUCH-COMPILE' @('TPC.EXE /B /EBIN /UBIN DAMAGE.PAS > DAMAGE-COMPILE.LOG')
	$damageOutput = Join-Path $stageRoot 'DAMAGE.OUT'
	$damageCellOutput = Join-Path $stageRoot 'DAMAGEC.OUT'
	$damageCaptures = [Collections.Generic.List[byte[]]]::new()
	$damageCellCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('DAMAGE-RUN-A', 'DAMAGE-RUN-B')) {
		if (Test-Path -LiteralPath $damageOutput -PathType Leaf) {
			Remove-Item -LiteralPath $damageOutput -Force
		}
		if (Test-Path -LiteralPath $damageCellOutput -PathType Leaf) {
			Remove-Item -LiteralPath $damageCellOutput -Force
		}
		Write-Host "Running direct Turbo Pascal damage/slime capture in fresh session $runName."
		Invoke-DosboxSession $runName @('BIN\DAMAGE.EXE') '5000'
		if (-not (Test-Path -LiteralPath $damageOutput -PathType Leaf)) {
			throw "Focused ElementDamagingTouch probe did not write DAMAGE.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		if (-not (Test-Path -LiteralPath $damageCellOutput -PathType Leaf)) {
			throw "Focused DamageStat reentry cell probe did not write DAMAGEC.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$damageCaptures.Add([IO.File]::ReadAllBytes($damageOutput))
		$damageCellCaptures.Add([IO.File]::ReadAllBytes($damageCellOutput))
	}
	if ([Convert]::ToBase64String($damageCaptures[0]) -cne [Convert]::ToBase64String($damageCaptures[1])) {
		throw 'Direct Turbo Pascal damage/slime captures differ across two fresh DOSBox-X sessions.'
	}
	Write-Host 'Direct Turbo Pascal damage/slime capture repeated byte-identically in two fresh DOSBox-X sessions.'
	if ([Convert]::ToBase64String($damageCellCaptures[0]) -cne [Convert]::ToBase64String($damageCellCaptures[1])) {
		throw 'Direct Turbo Pascal DamageStat reentry cell captures differ across two fresh DOSBox-X sessions.'
	}
	$damageCellHash = (Get-FileHash -LiteralPath $damageCellOutput -Algorithm SHA256).Hash
	if ($damageCellHash -cne '4FAA374C34E685CF1793597923E14F292A49C9E253507E573CF3AE2EBC0A1468') {
		throw "Direct Turbo Pascal DamageStat reentry cell capture differs from the pinned oracle (SHA-256 $damageCellHash)."
	}
	Write-Host 'Direct Turbo Pascal DamageStat reentry cell capture repeated byte-identically in two fresh DOSBox-X sessions.'
	Write-Host 'Direct Turbo Pascal DamageStat reentry cell capture matches its pinned 49-byte oracle output.'
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-damaging-touch.js' `
			$damageOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementDamagingTouch comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-damage-sound.js' `
			$damageOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GAME.PAS DamageStat sound comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-damage-reenter-cell.js' `
			$damageCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GAME.PAS DamageStat reentry cell comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-slime-touch.js' `
			$damageOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementSlimeTouch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused ElementDamagingTouch direct Pascal and D/DP comparison passed.'
	return
}

if ($PassageTouchOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the ElementPassageTouch probe.'
	Invoke-DosboxSession 'PASSTOUCH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Passage-touch probe.'
	Invoke-DosboxSession 'PASSTOUCH-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PASSAGE.PAS > PASSAGE.LOG',
		'BIN\PASSAGE.EXE'
	) '5000'
	$passageOutput = Join-Path $stageRoot 'PASSAGE.OUT'
	if (-not (Test-Path -LiteralPath $passageOutput -PathType Leaf)) {
		throw "Focused ElementPassageTouch probe did not write PASSAGE.OUT. See $stageRoot\PASSTOUCH-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-passage-touch.js' `
			$passageOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementPassageTouch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused ElementPassageTouch direct Pascal and D/DP comparison passed.'
	return
}

if ($TransporterTouchOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the ElementTransporterTouch probe.'
	Invoke-DosboxSession 'TRANSTOUCH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Transporter-touch probe.'
	Invoke-DosboxSession 'TRANSTOUCH-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN TRANSPRT.PAS > TRANSPRT.LOG',
		'BIN\TRANSPRT.EXE'
	) '5000'
	$transporterOutput = Join-Path $stageRoot 'TRANSPRT.OUT'
	if (-not (Test-Path -LiteralPath $transporterOutput -PathType Leaf)) {
		throw "Focused ElementTransporterTouch probe did not write TRANSPRT.OUT. See $stageRoot\TRANSTOUCH-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-transporter-touch.js' `
			$transporterOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\transporter.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementTransporterTouch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused ElementTransporterTouch direct Pascal and D/DP comparison passed.'
	return
}

if ($PushableTouchOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the ElementPushableTouch probe.'
	Invoke-DosboxSession 'PUSHTOUCH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Pushable-touch probe.'
	Invoke-DosboxSession 'PUSHTOUCH-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PUSHTCH.PAS > PUSHTCH.LOG',
		'BIN\PUSHTCH.EXE'
	) '5000'
	$pushableOutput = Join-Path $stageRoot 'PUSHTCH.OUT'
	if (-not (Test-Path -LiteralPath $pushableOutput -PathType Leaf)) {
		throw "Focused ElementPushableTouch probe did not write PUSHTCH.OUT. See $stageRoot\PUSHTOUCH-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-pushable-touch.js' `
			$pushableOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementPushableTouch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused ElementPushableTouch direct Pascal and D/DP comparison passed.'
	return
}

if ($ElementDrawOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused element-draw probe.'
	Invoke-DosboxSession 'ELEMENTDRAW-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DRAWPRB.PAS') -Destination (Join-Path $stageRoot 'DRAWPRB.PAS')
	Write-Host 'Compiling and running the direct Turbo Pascal element-draw probe.'
	Invoke-DosboxSession 'ELEMENTDRAW-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC DRAWPRB.PAS > DRAWPRB.LOG',
		'BIN\DRAWPRB.EXE'
	) '5000'
	$drawOutput = Join-Path $stageRoot 'DRAWPRB.OUT'
	if (-not (Test-Path -LiteralPath $drawOutput -PathType Leaf)) {
		throw "Focused element-draw probe did not write DRAWPRB.OUT. See $stageRoot\ELEMENTDRAW-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-element-draw.js' `
			$drawOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production element-draw comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused element-draw direct Pascal and D/DP comparison passed.'
	return
}

if ($ElementMoveOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ELMOVE.PAS') -Destination (Join-Path $stageRoot 'ELMOVE.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine for the ElementMove stat/tile branch probe.'
	Invoke-DosboxSession 'ELMOVE-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Invoke-DosboxSession 'ELMOVE-COMPILE' @('TPC.EXE /B /EBIN /UBIN ELMOVE.PAS > ELMOVE.LOG')
	$compileLogPath = Join-Path $stageRoot 'ELMOVE.LOG'
	if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal ElementMove probe compilation reported an error. See $compileLogPath."
	}
	foreach ($sessionIndex in 1..2) {
		Invoke-DosboxSession "ELMOVE-DP-$sessionIndex" @('BIN\ELMOVE.EXE')
		$capturePath = Join-Path $stageRoot 'ELMOVE.OUT'
		if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
			throw "Direct Pascal ElementMove session $sessionIndex did not write ELMOVE.OUT."
		}
		Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "ELMOVE$sessionIndex.OUT") -Force
	}
	$firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ELMOVE1.OUT'))
	$secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ELMOVE2.OUT'))
	if ($firstRun.Length -ne $secondRun.Length -or
		[Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
		throw 'Fresh direct Pascal ElementMove sessions did not produce byte-identical output.'
	}
	$oraclePath = Join-Path $PSScriptRoot 'oracle-outputs\ELMOVE.OUT'
	if (-not (Test-Path -LiteralPath $oraclePath -PathType Leaf)) {
		throw 'The preserved direct Pascal ElementMove oracle artifact is missing.'
	}
	$oracleBytes = [IO.File]::ReadAllBytes($oraclePath)
	if ($firstRun.Length -ne $oracleBytes.Length -or
		[Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($oracleBytes)) {
		throw 'The fresh direct Pascal ElementMove output differs from the preserved oracle artifact.'
	}
	$oracleHasher = [Security.Cryptography.SHA256]::Create()
	try {
		$oracleHash = [BitConverter]::ToString($oracleHasher.ComputeHash($oracleBytes)).Replace('-', '')
	} finally {
		$oracleHasher.Dispose()
	}
	if ($oracleHash -cne '821E2629E156A1EE16FF397DE3C41CFA8DB41437FE63E9E12A1FB8B9BA74E28C') {
		throw "Pinned direct-Pascal ELMOVE oracle hash changed: $oracleHash"
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-element-move.js' `
			(Join-Path $stageRoot 'ELMOVE1.OUT') `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementMove comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused direct Pascal repeat, runtime, and D/DP ElementMove stat/tile branch comparison passed.'
	return
}

if ($ElementDefinitionsOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the element-definition probe.'
	Invoke-DosboxSession 'ELEMENTDEFS-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ELDEFPRB.PAS') -Destination (Join-Path $stageRoot 'ELDEFPRB.PAS')
	Write-Host 'Compiling and running the direct Turbo Pascal element-definition probe.'
	Invoke-DosboxSession 'ELEMENTDEFS-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC ELDEFPRB.PAS > ELDEFPRB.LOG',
		'BIN\ELDEFPRB.EXE'
	) '5000'
	$elementDefsOutput = Join-Path $stageRoot 'ELDEFPRB.OUT'
	if (-not (Test-Path -LiteralPath $elementDefsOutput -PathType Leaf)) {
		throw "Focused element-definition probe did not write ELDEFPRB.OUT. See $stageRoot\ELEMENTDEFS-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& node 'tools/pascal-compat/compare-element-defs.js' `
			$elementDefsOutput `
			(Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_element_defs.inc')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production element-definition comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused element-definition direct Pascal and D/DP comparison passed.'
	return
}

if ($EditorElementsOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the editor element-mode probe.'
	Invoke-DosboxSession 'EDITORELEMENTS-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ELMODE.PAS') -Destination (Join-Path $stageRoot 'ELMODE.PAS')
	Invoke-DosboxSession 'EDITORELEMENTS-COMPILE' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC ELMODE.PAS > ELMODE.LOG'
	) 'max'
	$compileLog = Join-Path $stageRoot 'ELMODE.LOG'
	if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'ELMODE.EXE') -PathType Leaf) -or
		[IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal editor element-mode probe compilation failed. See $compileLog."
	}
	foreach ($sessionIndex in 1..2) {
		Invoke-DosboxSession "EDITORELEMENTS-RUN-$sessionIndex" @('BIN\ELMODE.EXE') 'max'
		$probeOutput = Join-Path $stageRoot 'ELMODE.OUT'
		if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
			throw "Direct Pascal editor element-mode session $sessionIndex did not write ELMODE.OUT."
		}
		Copy-Item -LiteralPath $probeOutput -Destination (Join-Path $stageRoot "ELMODE$sessionIndex.OUT") -Force
	}
	$firstCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ELMODE1.OUT'))
	$secondCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ELMODE2.OUT'))
	if ($firstCapture.Length -ne $secondCapture.Length -or
		[Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($secondCapture)) {
		throw 'Fresh direct Pascal editor element-mode captures differed.'
	}
	$oraclePath = Join-Path $PSScriptRoot 'oracle-outputs\ELMODE.OUT'
	if (-not (Test-Path -LiteralPath $oraclePath -PathType Leaf)) {
		throw 'Pinned direct Pascal editor element-mode oracle is missing.'
	}
	$oracleBytes = [IO.File]::ReadAllBytes($oraclePath)
	if ($firstCapture.Length -ne $oracleBytes.Length -or
		[Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($oracleBytes)) {
		throw 'Fresh direct Pascal editor element-mode output differs from the pinned oracle.'
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-editor-mode.js' `
			(Join-Path $stageRoot 'ELMODE1.OUT') `
			(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo editor element-mode comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Fresh direct Pascal repeat, shared runtime, and D/DP editor element-mode comparison passed.'
	return
}

if ($GamePromptEndPlayOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the GamePromptEndPlay decision probe.'
	Invoke-DosboxSession 'GAMEPROMPT-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ABORTIN.PAS') -Destination (Join-Path $stageRoot 'ABORTIN.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ABORTUP.PAS') -Destination (Join-Path $stageRoot 'ABORTUP.PAS')
	Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORT.OUT') -Force -ErrorAction SilentlyContinue
	Write-Host 'Compiling and running the direct Turbo Pascal GamePromptEndPlay decision probe.'
	Invoke-DosboxSession 'GAMEPROMPT-END-PLAY-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC ABORTIN.PAS > ABORTIN.LOG',
		'BIN\ABORTIN.EXE'
	) '5000'
	$abortOutput = Join-Path $stageRoot 'ABORT.OUT'
	if (-not (Test-Path -LiteralPath $abortOutput -PathType Leaf)) {
		throw "Focused GamePromptEndPlay probe did not write ABORT.OUT. See $stageRoot\GAMEPROMPT-END-PLAY-ONLY.LOG."
	}
	Write-Host 'Compiling and running the direct unpaused ElementPlayerTick/GamePlayLoop abort continuation probe: ABORTUP'
	Invoke-DosboxSession 'GAMEPROMPT-UNPAUSED-TICK' @(
		'TPC.EXE /B /EBIN /UBIN /ISRC /USRC ABORTUP.PAS > ABORTUP.LOG',
		'BIN\ABORTUP.EXE'
	) '5000'
	$abortUnpausedOutput = Join-Path $stageRoot 'ABORTUP.OUT'
	if (-not (Test-Path -LiteralPath $abortUnpausedOutput -PathType Leaf)) {
		throw "Focused unpaused player-abort probe did not write ABORTUP.OUT. See $stageRoot\GAMEPROMPT-UNPAUSED-TICK.LOG."
	}
	$abortUnpausedOracle = Join-Path $PSScriptRoot 'oracle-outputs\ABORTUP.OUT'
	$abortUnpausedBytes = [IO.File]::ReadAllBytes($abortUnpausedOutput)
	$abortUnpausedExpectedBytes = [IO.File]::ReadAllBytes($abortUnpausedOracle)
	if ([Convert]::ToBase64String($abortUnpausedBytes) -cne [Convert]::ToBase64String($abortUnpausedExpectedBytes)) {
		throw "Direct Pascal unpaused player-abort output differs from the pinned oracle capture: $abortUnpausedOracle."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-abort.js' `
			$abortOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GamePromptEndPlay comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-unpaused-abort.js' `
		$abortUnpausedOracle `
			(Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
			(Join-Path $stageRoot 'DEMO.ZZT')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production unpaused GamePlayLoop abort differential failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused GamePromptEndPlay direct Pascal and D/DP comparison passed.'
	return
}

if ($SoundPlayOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPPLAY.PAS') -Destination (Join-Path $stageRoot 'OOPPLAY.PAS')
	Write-Host 'Compiling and running the focused direct Turbo Pascal ZZT-OOP PLAY sound producer probe.'
	Invoke-DosboxSession 'OOPPLAY' @(
		'TPC.EXE /B /EBIN /ISRC /USRC OOPPLAY.PAS > OOPPLAY.LOG',
		'BIN\OOPPLAY.EXE'
	) '5000'

	$oopPlayOutput = Join-Path $stageRoot 'OOPPLAY.OUT'
	if (-not (Test-Path -LiteralPath $oopPlayOutput -PathType Leaf)) {
		throw "Focused OOP PLAY probe did not write OOPPLAY.OUT. See $stageRoot\OOPPLAY.LOG."
	}
	Assert-OopPlaySoundAliasOracle $oopPlayOutput

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-oop-play.js' `
			$oopPlayOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP PLAY sound comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused OOP PLAY producer direct Pascal and D/DP comparison passed.'
	return
}

if ($SoundShootOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOPSHOOT.PAS') -Destination (Join-Path $stageRoot 'OOPSHOOT.PAS')
	Write-Host 'Compiling and running the focused direct Turbo Pascal ZZT-OOP #SHOOT sound producer probe.'
	Invoke-DosboxSession 'OOPSHOOT' @(
		'TPC.EXE /B /EBIN /ISRC /USRC OOPSHOOT.PAS > OOPSHOOT.LOG',
		'BIN\OOPSHOOT.EXE'
	) '5000'

	$oopShootOutput = Join-Path $stageRoot 'OOPSHOT.OUT'
	if (-not (Test-Path -LiteralPath $oopShootOutput -PathType Leaf)) {
		throw "Focused OOP #SHOOT probe did not write OOPSHOT.OUT. See $stageRoot\OOPSHOOT.LOG."
	}
	Assert-OopShootSoundAliasOracle $oopShootOutput

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-oop-shoot.js' `
			$oopShootOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #SHOOT sound comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused OOP #SHOOT producer direct Pascal and D/DP comparison passed.'
	return
}

if ($DebugPromptOnly) {
	Set-GameDebugPromptInputHook
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DEBUGPR.PAS') -Destination (Join-Path $stageRoot 'DEBUGPR.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DEBUGCE.PAS') -Destination (Join-Path $stageRoot 'DEBUGCE.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'POPCEL.PAS') -Destination (Join-Path $stageRoot 'POPCEL.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERQ.PAS') -Destination (Join-Path $stageRoot 'PLAYERQ.PAS')
	Invoke-DosboxSession 'DEBUGPR-COMPILE' @(
		'TPC.EXE /B /EBIN /ISRC /USRC DEBUGPR.PAS > DEBUGPR.LOG'
	) 'max'
	$debugCompileLog = Join-Path $stageRoot 'DEBUGPR.LOG'
	$debugExe = Join-Path $stageBin 'DEBUGPR.EXE'
	if (-not (Test-Path -LiteralPath $debugExe -PathType Leaf) -or
		[IO.File]::ReadAllText($debugCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal GameDebugPrompt probe compilation failed. See $debugCompileLog."
	}
	$debugOutput = Join-Path $stageRoot 'DEBUGPR.OUT'
	$firstCapture = $null
	foreach ($runName in @('DEBUGPR-RUN-A', 'DEBUGPR-RUN-B')) {
		if (Test-Path -LiteralPath $debugOutput) { Remove-Item -LiteralPath $debugOutput -Force }
		Invoke-DosboxSession $runName @('BIN\DEBUGPR.EXE') 'max'
		if (-not (Test-Path -LiteralPath $debugOutput -PathType Leaf)) {
			throw "GameDebugPrompt probe did not write DEBUGPR.OUT in $runName."
		}
		$capture = [IO.File]::ReadAllBytes($debugOutput)
		if ($null -eq $firstCapture) {
			$firstCapture = $capture
		} elseif (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstCapture, [byte[]]$capture)) {
			throw 'Direct GameDebugPrompt captures differ between fresh DOSBox-X sessions.'
		}
	}
	$pinnedDebugOutput = Join-Path $PSScriptRoot 'oracle-outputs\DEBUGPR.OUT'
	if (-not (Test-Path -LiteralPath $pinnedDebugOutput -PathType Leaf)) {
		throw "Pinned direct-Pascal GameDebugPrompt oracle is missing: $pinnedDebugOutput."
	}
	$normalizedDebugCapture = [Text.Encoding]::ASCII.GetString([byte[]]$firstCapture).Replace("`r`n", "`n")
	$normalizedDebugCaptureBytes = [Text.Encoding]::ASCII.GetBytes($normalizedDebugCapture)
	$pinnedDebugBytes = [IO.File]::ReadAllBytes($pinnedDebugOutput)
	$debugOracleHasher = [Security.Cryptography.SHA256]::Create()
	$debugOracleHash = [BitConverter]::ToString($debugOracleHasher.ComputeHash([byte[]]$pinnedDebugBytes)).Replace('-', '')
	if ($debugOracleHash -ne 'E0B199F39BD303ED05F9037B68E0414CD108E7F75A437C8CD468DD79013C00E3') {
		throw "Pinned direct-Pascal GameDebugPrompt oracle hash changed: $debugOracleHash."
	}
	if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$normalizedDebugCaptureBytes, [byte[]]$pinnedDebugBytes)) {
		throw 'Direct GameDebugPrompt capture differs from the pinned Pascal oracle.'
	}
	Invoke-DosboxSession 'DEBUGCE-COMPILE' @(
		'TPC.EXE /B /EBIN /ISRC /USRC DEBUGCE.PAS > DEBUGCE.LOG'
	) 'max'
	$debugCellCompileLog = Join-Path $stageRoot 'DEBUGCE.LOG'
	$debugCellExe = Join-Path $stageBin 'DEBUGCE.EXE'
	if (-not (Test-Path -LiteralPath $debugCellExe -PathType Leaf) -or
		[IO.File]::ReadAllText($debugCellCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal GameDebugPrompt cell probe compilation failed. See $debugCellCompileLog."
	}
	$debugCellOutput = Join-Path $stageRoot 'DEBUGCE.OUT'
	$firstCellCapture = $null
	foreach ($runName in @('DEBUGCE-RUN-A', 'DEBUGCE-RUN-B')) {
		if (Test-Path -LiteralPath $debugCellOutput) { Remove-Item -LiteralPath $debugCellOutput -Force }
		Invoke-DosboxSession $runName @('BIN\DEBUGCE.EXE') 'max'
		if (-not (Test-Path -LiteralPath $debugCellOutput -PathType Leaf)) {
			throw "GameDebugPrompt cell probe did not write DEBUGCE.OUT in $runName."
		}
		$capture = [IO.File]::ReadAllBytes($debugCellOutput)
		if ($null -eq $firstCellCapture) {
			$firstCellCapture = $capture
		} elseif (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstCellCapture, [byte[]]$capture)) {
			throw 'Direct GameDebugPrompt cell captures differ between fresh DOSBox-X sessions.'
		}
	}
	$pinnedDebugCellOutput = Join-Path $PSScriptRoot 'oracle-outputs\DEBUGCE.OUT'
	if (-not (Test-Path -LiteralPath $pinnedDebugCellOutput -PathType Leaf)) {
		throw "Pinned direct-Pascal GameDebugPrompt ZAP cell oracle is missing: $pinnedDebugCellOutput."
	}
	$normalizedCellCapture = [Text.Encoding]::ASCII.GetString([byte[]]$firstCellCapture).Replace("`r`n", "`n")
	$normalizedCellCaptureBytes = [Text.Encoding]::ASCII.GetBytes($normalizedCellCapture)
	$pinnedDebugCellBytes = [IO.File]::ReadAllBytes($pinnedDebugCellOutput)
	$debugCellOracleHasher = [Security.Cryptography.SHA256]::Create()
	$debugCellOracleHash = [BitConverter]::ToString($debugCellOracleHasher.ComputeHash([byte[]]$pinnedDebugCellBytes)).Replace('-', '')
	if ($debugCellOracleHash -ne '6818654E0215E505FAE72ACFE3C1675D4F7CDE872E3B9F96973D10B8B2781FA2') {
		throw "Pinned direct-Pascal GameDebugPrompt ZAP cell oracle hash changed: $debugCellOracleHash."
	}
	if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$normalizedCellCaptureBytes, [byte[]]$pinnedDebugCellBytes)) {
		throw 'Direct GameDebugPrompt ZAP cell capture differs from the pinned Pascal oracle.'
	}
	Invoke-DosboxSession 'POPCEL-COMPILE' @(
		'TPC.EXE /B /EBIN /ISRC /USRC POPCEL.PAS > POPCEL.LOG'
	) 'max'
	$popupCellCompileLog = Join-Path $stageRoot 'POPCEL.LOG'
	$popupCellExe = Join-Path $stageBin 'POPCEL.EXE'
	if (-not (Test-Path -LiteralPath $popupCellExe -PathType Leaf) -or
		[IO.File]::ReadAllText($popupCellCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal PopupPromptString cell probe compilation failed. See $popupCellCompileLog."
	}
	$popupCellOutput = Join-Path $stageRoot 'POPCEL.OUT'
	$firstPopupCellCapture = $null
	foreach ($runName in @('POPCEL-RUN-A', 'POPCEL-RUN-B')) {
		if (Test-Path -LiteralPath $popupCellOutput) { Remove-Item -LiteralPath $popupCellOutput -Force }
		Invoke-DosboxSession $runName @('BIN\POPCEL.EXE') 'max'
		if (-not (Test-Path -LiteralPath $popupCellOutput -PathType Leaf)) {
			throw "PopupPromptString cell probe did not write POPCEL.OUT in $runName."
		}
		$capture = [IO.File]::ReadAllBytes($popupCellOutput)
		if ($null -eq $firstPopupCellCapture) {
			$firstPopupCellCapture = $capture
		} elseif (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstPopupCellCapture, [byte[]]$capture)) {
			throw 'Direct PopupPromptString cell captures differ between fresh DOSBox-X sessions.'
		}
	}
	$pinnedPopupCellOutput = Join-Path $PSScriptRoot 'oracle-outputs\POPCEL.OUT'
	if (-not (Test-Path -LiteralPath $pinnedPopupCellOutput -PathType Leaf)) {
		throw "Pinned direct-Pascal PopupPromptString cell oracle is missing: $pinnedPopupCellOutput."
	}
	$normalizedPopupCellCapture = [Text.Encoding]::ASCII.GetString([byte[]]$firstPopupCellCapture).Replace("`r`n", "`n")
	$normalizedPopupCellCaptureBytes = [Text.Encoding]::ASCII.GetBytes($normalizedPopupCellCapture)
	$pinnedPopupCellBytes = [IO.File]::ReadAllBytes($pinnedPopupCellOutput)
	$popupCellOracleHasher = [Security.Cryptography.SHA256]::Create()
	$popupCellOracleHash = [BitConverter]::ToString($popupCellOracleHasher.ComputeHash([byte[]]$pinnedPopupCellBytes)).Replace('-', '')
	if ($popupCellOracleHash -ne 'F85824447F94BE97C58969BE3CFB13F2625226CC0F09F603B4EBD5593FC22ED3') {
		throw "Pinned direct-Pascal PopupPromptString cell oracle hash changed: $popupCellOracleHash."
	}
	if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$normalizedPopupCellCaptureBytes, [byte[]]$pinnedPopupCellBytes)) {
		throw 'Direct PopupPromptString cell capture differs from the pinned Pascal oracle.'
	}
	Invoke-DosboxSession 'PLAYERQ-COMPILE' @(
		'TPC.EXE /B /EBIN /ISRC /USRC PLAYERQ.PAS > PLAYERQ.LOG'
	) 'max'
	$playerQCompileLog = Join-Path $stageRoot 'PLAYERQ.LOG'
	$playerQExe = Join-Path $stageBin 'PLAYERQ.EXE'
	if (-not (Test-Path -LiteralPath $playerQExe -PathType Leaf) -or
		[IO.File]::ReadAllText($playerQCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal ElementPlayerTick '?' probe compilation failed. See $playerQCompileLog."
	}
	$playerQOutput = Join-Path $stageRoot 'PLAYERQ.OUT'
	$firstPlayerQCapture = $null
	foreach ($runName in @('PLAYERQ-RUN-A', 'PLAYERQ-RUN-B')) {
		if (Test-Path -LiteralPath $playerQOutput) { Remove-Item -LiteralPath $playerQOutput -Force }
		Invoke-DosboxSession $runName @('BIN\PLAYERQ.EXE') 'max'
		if (-not (Test-Path -LiteralPath $playerQOutput -PathType Leaf)) {
			throw "ElementPlayerTick '?' probe did not write PLAYERQ.OUT in $runName."
		}
		$capture = [IO.File]::ReadAllBytes($playerQOutput)
		if ($null -eq $firstPlayerQCapture) {
			$firstPlayerQCapture = $capture
		} elseif (-not [Linq.Enumerable]::SequenceEqual([byte[]]$firstPlayerQCapture, [byte[]]$capture)) {
			throw "Direct ElementPlayerTick '?' captures differ between fresh DOSBox-X sessions."
		}
	}
	$pinnedPlayerQOutput = Join-Path $PSScriptRoot 'oracle-outputs\PLAYERQ.OUT'
	if (-not (Test-Path -LiteralPath $pinnedPlayerQOutput -PathType Leaf)) {
		throw "Pinned direct-Pascal ElementPlayerTick '?' oracle is missing: $pinnedPlayerQOutput."
	}
	$normalizedPlayerQCapture = [Text.Encoding]::ASCII.GetString([byte[]]$firstPlayerQCapture).Replace("`r`n", "`n")
	$normalizedPlayerQCaptureBytes = [Text.Encoding]::ASCII.GetBytes($normalizedPlayerQCapture)
	$pinnedPlayerQBytes = [IO.File]::ReadAllBytes($pinnedPlayerQOutput)
	$playerQOracleHasher = [Security.Cryptography.SHA256]::Create()
	$playerQOracleHash = [BitConverter]::ToString($playerQOracleHasher.ComputeHash([byte[]]$pinnedPlayerQBytes)).Replace('-', '')
	if ($playerQOracleHash -ne '5942CED8D72FF3EC696BF1C09916CD0D2DAED69D7A21A9F7578A9E340ACBB0CF') {
		throw "Pinned direct-Pascal ElementPlayerTick '?' oracle hash changed: $playerQOracleHash."
	}
	if (-not [Linq.Enumerable]::SequenceEqual([byte[]]$normalizedPlayerQCaptureBytes, [byte[]]$pinnedPlayerQBytes)) {
		throw "Direct ElementPlayerTick '?' capture differs from the pinned Pascal oracle."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-game-debug-prompt.js' `
			$debugOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GameDebugPrompt comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-game-debug-cells.js' `
			$debugCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GameDebugPrompt ZAP cell comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-popup-prompt-cells.js' `
			$popupCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PopupPromptString cell comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-debug-prompt.js' `
			$playerQOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementPlayerTick '?' comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host "Focused GameDebugPrompt, PopupPromptString cell, and ElementPlayerTick '?' direct Pascal and D/DP comparisons passed."
	return
}

if ($PlayerBranchesOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERBR.PAS') -Destination (Join-Path $stageRoot 'PLAYERBR.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERDE.PAS') -Destination (Join-Path $stageRoot 'PLAYERDE.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERTR.PAS') -Destination (Join-Path $stageRoot 'PLAYERTR.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERTH.PAS') -Destination (Join-Path $stageRoot 'PLAYERTH.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'KEYUPC.PAS') -Destination (Join-Path $stageRoot 'KEYUPC.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for focused PlayerTick branch probes.'
	Invoke-DosboxSession 'PLAYERBR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PLAYERBR probe.'
	Invoke-DosboxSession 'PLAYERBR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PLAYERBR.PAS > PLAYERBR.LOG',
		'BIN\PLAYERBR.EXE'
	) '5000'
	$playerBranchOutput = Join-Path $stageRoot 'PLAYERBR.OUT'
	if (-not (Test-Path -LiteralPath $playerBranchOutput -PathType Leaf)) {
		throw "Focused PlayerTick message-branch probe did not write PLAYERBR.OUT. See $stageRoot\PLAYERBR-ONLY.LOG."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PLAYERDE probe.'
	Invoke-DosboxSession 'PLAYERDE-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PLAYERDE.PAS > PLAYERDE.LOG',
		'BIN\PLAYERDE.EXE'
	) '5000'
	$playerDeathOutput = Join-Path $stageRoot 'PLAYERDE.OUT'
	if (-not (Test-Path -LiteralPath $playerDeathOutput -PathType Leaf)) {
		throw "Focused PlayerTick death probe did not write PLAYERDE.OUT. See $stageRoot\PLAYERDE-ONLY.LOG."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PLAYERTR transporter continuation probe.'
	Invoke-DosboxSession 'PLAYERTR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PLAYERTR.PAS > PLAYERTR.LOG',
		'BIN\PLAYERTR.EXE'
	) '5000'
	$playerTransporterOutput = Join-Path $stageRoot 'PLAYERTR.OUT'
	if (-not (Test-Path -LiteralPath $playerTransporterOutput -PathType Leaf)) {
		throw "Focused PlayerTick transporter probe did not write PLAYERTR.OUT. See $stageRoot\PLAYERTR-ONLY.LOG."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PLAYERTH Torch modulo-40 probe.'
	Invoke-DosboxSession 'PLAYERTH-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PLAYERTH.PAS > PLAYERTH.LOG',
		'BIN\PLAYERTH.EXE'
	) '5000'
	$playerTorchOutput = Join-Path $stageRoot 'PLAYERTH.OUT'
	if (-not (Test-Path -LiteralPath $playerTorchOutput -PathType Leaf)) {
		throw "Focused PlayerTick Torch modulo probe did not write PLAYERTH.OUT. See $stageRoot\PLAYERTH-ONLY.LOG."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal UpCase byte-table probe.'
	Invoke-DosboxSession 'KEYUPC-ONLY' @(
		'TPC.EXE /B /EBIN KEYUPC.PAS > KEYUPC.LOG',
		'BIN\KEYUPC.EXE'
	) '5000'
	$playerKeyUpcaseOutput = Join-Path $stageRoot 'KEYUPC.OUT'
	if (-not (Test-Path -LiteralPath $playerKeyUpcaseOutput -PathType Leaf)) {
		throw "Focused Pascal UpCase probe did not write KEYUPC.OUT. See $stageRoot\KEYUPC-ONLY.LOG."
	}
	$pinnedPlayerKeyUpcaseOutput = Join-Path $PSScriptRoot 'oracle-outputs\KEYUPC.OUT'
	if (-not (Test-Path -LiteralPath $pinnedPlayerKeyUpcaseOutput -PathType Leaf) -or
		-not [Linq.Enumerable]::SequenceEqual(
			[byte[]][IO.File]::ReadAllBytes($playerKeyUpcaseOutput),
			[byte[]][IO.File]::ReadAllBytes($pinnedPlayerKeyUpcaseOutput))) {
		throw 'Direct Turbo Pascal UpCase output differs from the pinned 256-byte oracle table.'
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-branches.js' `
			$playerBranchOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick branch comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-death.js' `
			$playerDeathOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick death comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-transporter.js' `
			$playerTransporterOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick transporter comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-torch-mod40.js' `
			$playerTorchOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick Torch modulo comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-key-upcase.js' `
			$playerKeyUpcaseOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production UpCase byte-table comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused PlayerTick branch routes and all 256 Pascal UpCase byte values passed direct Pascal and D/DP comparison.'
	return
}

if ($PlayerMoveSoundOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PLAYERMS.PAS') -Destination (Join-Path $stageRoot 'PLAYERMS.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused PlayerTick movement-sound probe.'
	Invoke-DosboxSession 'PLAYERMS-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PLAYERMS probe with speaker-output capture enabled.'
	Invoke-DosboxSession 'PLAYERMS-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PLAYERMS.PAS > PLAYERMS.LOG',
		'BIN\PLAYERMS.EXE'
	) '5000'
	$playerMoveSoundOutput = Join-Path $stageRoot 'PLAYERMS.OUT'
	if (-not (Test-Path -LiteralPath $playerMoveSoundOutput -PathType Leaf)) {
		throw "Focused PlayerTick movement-sound probe did not write PLAYERMS.OUT. See $stageRoot\PLAYERMS-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-player-movement-sound.js' `
			$playerMoveSoundOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick movement-sound comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused PlayerTick movement-sound direct Pascal and D/DP comparison passed.'
	return
}

if ($TigerTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TIGRPRB.PAS') -Destination (Join-Path $stageRoot 'TIGRPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Tiger callback branch probe.'
	Invoke-DosboxSession 'TIGERTICK-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Invoke-DosboxSession 'TIGERTICK-COMPILE' @('TPC.EXE /B /EBIN /UBIN TIGRPRB.PAS > TIGRPRB.LOG')
	$compileLogPath = Join-Path $stageRoot 'TIGRPRB.LOG'
	if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal Tiger probe compilation reported an error. See $compileLogPath."
	}
	foreach ($sessionIndex in 1..2) {
		Invoke-DosboxSession "TIGERTICK-DP-$sessionIndex" @('BIN\TIGRPRB.EXE') '5000'
		$capturePath = Join-Path $stageRoot 'TIGER.OUT'
		if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
			throw "Direct Pascal Tiger session $sessionIndex did not write TIGER.OUT."
		}
		Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "TIGER$sessionIndex.OUT") -Force
	}
	$firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'TIGER1.OUT'))
	$secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'TIGER2.OUT'))
	if ($firstRun.Length -ne $secondRun.Length -or
		[Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
		throw 'Fresh direct Pascal Tiger callback sessions did not produce byte-identical output.'
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-tiger-tick.js' `
			(Join-Path $stageRoot 'TIGER1.OUT') `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Tiger callback comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused TigerTick direct Pascal repeat, runtime, and D/DP branch comparison passed.'
	return
}

if ($SlimeTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SLIMEPRB.PAS') -Destination (Join-Path $stageRoot 'SLIMEPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Slime tick probe.'
	Invoke-DosboxSession 'SLIMETICK-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling the direct Turbo Pascal Slime tick probe.'
	Invoke-DosboxSession 'SLIMETICK-COMPILE' @('TPC.EXE /B /EBIN /UBIN SLIMEPRB.PAS > SLIMEPRB.LOG') 'max'
	$probeLogPath = Join-Path $stageRoot 'SLIMEPRB.LOG'
	if ([IO.File]::ReadAllText($probeLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal Slime probe compilation reported an error. See $probeLogPath."
	}
	$slimeStateOutput = Join-Path $stageRoot 'SLIMEPRB.OUT'
	$slimeCellOutput = Join-Path $stageRoot 'SLIMCE.OUT'
	$stateCaptures = [Collections.Generic.List[byte[]]]::new()
	$cellCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('SLIMETICK-RUN-A', 'SLIMETICK-RUN-B')) {
		foreach ($outputPath in @($slimeStateOutput, $slimeCellOutput)) {
			if (Test-Path -LiteralPath $outputPath -PathType Leaf) { Remove-Item -LiteralPath $outputPath -Force }
		}
		Write-Host "Running direct Turbo Pascal Slime state/cell capture in fresh session $runName."
		Invoke-DosboxSession $runName @('BIN\SLIMEPRB.EXE') '5000'
		if (-not (Test-Path -LiteralPath $slimeStateOutput -PathType Leaf) -or
			-not (Test-Path -LiteralPath $slimeCellOutput -PathType Leaf)) {
			throw "Slime tick probe omitted SLIMEPRB.OUT or SLIMCE.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$stateCaptures.Add([IO.File]::ReadAllBytes($slimeStateOutput))
		$cellCaptures.Add([IO.File]::ReadAllBytes($slimeCellOutput))
	}
	if ([Convert]::ToBase64String($stateCaptures[0]) -cne [Convert]::ToBase64String($stateCaptures[1]) -or
		[Convert]::ToBase64String($cellCaptures[0]) -cne [Convert]::ToBase64String($cellCaptures[1])) {
		throw 'Direct Turbo Pascal Slime state/cell captures differ across two fresh DOSBox-X sessions.'
	}
	Write-Host 'Slime state and cell captures repeated byte-identically in two fresh DOSBox-X sessions.'
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-slime-tick.js' `
			$slimeStateOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Slime tick state comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-slime-tick-cells.js' `
			$slimeCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Slime tick cell comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Slime tick state and cell-write comparisons passed.'
	return
}

if ($StarTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STARPRB.PAS') -Destination (Join-Path $stageRoot 'STARPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Star tick branch probe.'
	Invoke-DosboxSession 'STARTICK-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Star tick probe.'
	Invoke-DosboxSession 'STARTICK-COMPILE' @('TPC.EXE /B /EBIN /UBIN STARPRB.PAS > STARPRB.LOG') 'max'
	$starOutput = Join-Path $stageRoot 'STARPRB.OUT'
	$starCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('STARTICK-RUN-A', 'STARTICK-RUN-B')) {
		if (Test-Path -LiteralPath $starOutput -PathType Leaf) {
			Remove-Item -LiteralPath $starOutput -Force
		}
		Write-Host "Running direct Turbo Pascal Star tick capture in fresh session $runName."
		Invoke-DosboxSession $runName @('BIN\STARPRB.EXE') '5000'
		if (-not (Test-Path -LiteralPath $starOutput -PathType Leaf)) {
			throw "Focused Star tick probe did not write STARPRB.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$starCaptures.Add([IO.File]::ReadAllBytes($starOutput))
	}
	if ([Convert]::ToBase64String($starCaptures[0]) -cne [Convert]::ToBase64String($starCaptures[1])) {
		throw 'Direct Turbo Pascal Star tick captures differ across two fresh DOSBox-X sessions.'
	}
	Write-Host 'Direct Turbo Pascal Star tick capture repeated byte-identically in two fresh DOSBox-X sessions.'
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STARBPRB.PAS') -Destination (Join-Path $stageRoot 'STARBPRB.PAS')
	Write-Host 'Compiling the separate direct Turbo Pascal Star branch probe.'
	Invoke-DosboxSession 'STARTICK-BRANCH-COMPILE' @('TPC.EXE /B /EBIN /UBIN STARBPRB.PAS > STARBPRB.LOG') 'max'
	$branchCompileLog = [IO.File]::ReadAllText((Join-Path $stageRoot 'STARBPRB.LOG'))
	if ($branchCompileLog -match 'Error\s+\d+:') {
		throw "Turbo Pascal Star branch compilation reported an error. See $stageRoot\STARBPRB.LOG."
	}
	Write-Host 'Running the direct Turbo Pascal Star branch probe in a fresh DOSBox-X process.'
	Invoke-DosboxSession 'STARTICK-BRANCH-RUN' @('BIN\STARBPRB.EXE') 'max'
	$branchOutput = Join-Path $stageRoot 'STARBPRB.OUT'
	if (-not (Test-Path -LiteralPath $branchOutput -PathType Leaf)) {
		throw "Focused Star branch probe did not write STARBPRB.OUT. See $stageRoot\STARTICK-BRANCH-RUN.LOG."
	}
	$expectedBranchLines = [IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'STARBPRB.EXPECTED'))
	$actualBranchLines = [IO.File]::ReadAllLines($branchOutput)
	if ($actualBranchLines.Count -ne $expectedBranchLines.Count -or
		[string]::Join([char]10, $actualBranchLines) -cne [string]::Join([char]10, $expectedBranchLines)) {
		throw 'Direct Turbo Pascal Star branch output differs from the pinned oracle rows in STARBPRB.EXPECTED.'
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-star-tick.js' `
			$starOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
			$branchOutput
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementStarTick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused ElementStarTick direct Pascal and D/DP branch comparison passed.'
	return
}

if ($BlinkWallTickOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Blink Wall tick probe.'
	Invoke-DosboxSession 'BLINKWALL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Blink Wall tick probe.'
	Invoke-DosboxSession 'BLINKWALL-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN BLINKPRB.PAS > BLINKPRB.LOG',
		'BIN\BLINKPRB.EXE'
	) '5000'
	$blinkWallOutput = Join-Path $stageRoot 'BLINKPRB.OUT'
	if (-not (Test-Path -LiteralPath $blinkWallOutput -PathType Leaf)) {
		throw "Focused Blink Wall tick probe did not write BLINKPRB.OUT. See $stageRoot\BLINKWALL-ONLY.LOG."
	}
	$blinkWallCellOutput = Join-Path $stageRoot 'BLINKCEL.OUT'
	if (-not (Test-Path -LiteralPath $blinkWallCellOutput -PathType Leaf)) {
		throw "Focused Blink Wall tick probe did not write BLINKCEL.OUT. See $stageRoot\BLINKWALL-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-blink-wall-tick.js' `
			$blinkWallOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
			$blinkWallCellOutput
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Blink Wall tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Blink Wall tick direct Pascal and D/DP comparison passed.'
	return
}

if ($SpinningGunTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SPINGUN.PAS') -Destination (Join-Path $stageRoot 'SPINGUN.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Spinning Gun tick probe.'
	Invoke-DosboxSession 'SPINGUN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Spinning Gun tick probe.'
	Invoke-DosboxSession 'SPINGUN-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN SPINGUN.PAS > SPINGUN.LOG',
		'BIN\SPINGUN.EXE'
	) '5000'
	$spinningGunOutput = Join-Path $stageRoot 'SPINGUN.OUT'
	if (-not (Test-Path -LiteralPath $spinningGunOutput -PathType Leaf)) {
		throw "Focused Spinning Gun tick probe did not write SPINGUN.OUT. See $stageRoot\SPINGUN-ONLY.LOG."
	}
	$spinningGunCellOutput = Join-Path $stageRoot 'SPINCE.OUT'
	if (-not (Test-Path -LiteralPath $spinningGunCellOutput -PathType Leaf)) {
		throw "Focused Spinning Gun tick probe did not write SPINCE.OUT. See $stageRoot\SPINGUN.LOG."
	}
	$firstTracePath = Join-Path $stageRoot 'SPINGUN-FIRST.OUT'
	$firstCellTracePath = Join-Path $stageRoot 'SPINCE-FIRST.OUT'
	Copy-Item -LiteralPath $spinningGunOutput -Destination $firstTracePath -Force
	Copy-Item -LiteralPath $spinningGunCellOutput -Destination $firstCellTracePath -Force
	Write-Host 'Repeating the compiled Spinning Gun probe in a fresh DOSBox-X session to check deterministic output.'
	Invoke-DosboxSession 'SPINGUN-RERUN' @('BIN\SPINGUN.EXE') '5000'
	foreach ($capture in @(
		@{ First = $firstTracePath; Second = $spinningGunOutput; Label = 'SPINGUN.OUT' },
		@{ First = $firstCellTracePath; Second = $spinningGunCellOutput; Label = 'SPINCE.OUT' }
	)) {
		$firstHash = (Get-FileHash -LiteralPath $capture.First -Algorithm SHA256).Hash
		$secondHash = (Get-FileHash -LiteralPath $capture.Second -Algorithm SHA256).Hash
		if ($firstHash -ne $secondHash) {
			throw "Fresh Spinning Gun Pascal sessions produced different $($capture.Label) captures: $firstHash versus $secondHash."
		}
	}
	Write-Host 'Two fresh direct Pascal runs produced byte-identical state and first-cell-write captures.'
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-spinning-gun.js' `
			$spinningGunOutput `
			$spinningGunCellOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\spinning_gun.wasm') `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Spinning Gun tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Spinning Gun tick direct Pascal and D/DP comparison passed.'
	return
}

if ($CentipedeTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'CENTIPR.PAS') -Destination (Join-Path $stageRoot 'CENTIPR.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Centipede tick probe.'
	Invoke-DosboxSession 'CENTIPR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Centipede tick probe.'
	Invoke-DosboxSession 'CENTIPR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN CENTIPR.PAS > CENTIPR.LOG',
		'BIN\CENTIPR.EXE',
		'BIN\CENTIPR.EXE 1',
		'BIN\CENTIPR.EXE 2',
		'BIN\CENTIPR.EXE 3'
	) '5000'
	$centipedeOutput = Join-Path $stageRoot 'CENTIP.OUT'
	if (-not (Test-Path -LiteralPath $centipedeOutput -PathType Leaf)) {
		throw "Focused Centipede tick probe did not write CENTIP.OUT. See $stageRoot\CENTIPR-ONLY.LOG."
	}
	$centipedeExpectedOutput = Join-Path $PSScriptRoot 'CENTIP-TICK.EXPECTED'
	if (-not (Test-Path -LiteralPath $centipedeExpectedOutput -PathType Leaf)) {
		throw "Pinned Centipede tick output is missing: $centipedeExpectedOutput."
	}
	$centipedeActualLines = [IO.File]::ReadAllLines($centipedeOutput)
	$centipedeExpectedLines = [IO.File]::ReadAllLines($centipedeExpectedOutput)
	if ([string]::Join([char]10, $centipedeActualLines) -cne [string]::Join([char]10, $centipedeExpectedLines)) {
		throw "Focused Centipede tick output differs from CENTIP-TICK.EXPECTED. See $centipedeOutput."
	}
	$centipedeNoFollowerOutput = Join-Path $stageRoot 'CENTIA1.OUT'
	$centipedeFollowerOutput = Join-Path $stageRoot 'CENTIA2.OUT'
	$centipedeDevianceOutput = Join-Path $stageRoot 'CENTIA3.OUT'
	foreach ($attackOutput in @($centipedeNoFollowerOutput, $centipedeFollowerOutput, $centipedeDevianceOutput)) {
		if (-not (Test-Path -LiteralPath $attackOutput -PathType Leaf)) {
			throw "Focused Centipede player-attack probe did not write $attackOutput. See $stageRoot\CENTIPR-ONLY.LOG."
		}
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-centipede-tick.js' `
			$centipedeOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
			$centipedeNoFollowerOutput `
			$centipedeFollowerOutput `
			$centipedeDevianceOutput
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Centipede tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Centipede tick direct Pascal and D/DP comparison passed.'
	return
}

if ($ConveyorTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'CONVPRB.PAS') -Destination (Join-Path $stageRoot 'CONVPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Conveyor tick matrix.'
	Invoke-DosboxSession 'CONV-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal Conveyor tick matrix.'
	Invoke-DosboxSession 'CONV-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN CONVPRB.PAS > CONVPRB.LOG',
		'BIN\CONVPRB.EXE'
	) '5000'
	$conveyorOutput = Join-Path $stageRoot 'CONVPRB.OUT'
	if (-not (Test-Path -LiteralPath $conveyorOutput -PathType Leaf)) {
		throw "Focused Conveyor tick probe did not write CONVPRB.OUT. See $stageRoot\CONV-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-conveyor-tick.js' `
			$conveyorOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Conveyor tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	$conveyorExpectedOutput = Join-Path $PSScriptRoot 'CONV-TICK.EXPECTED'
	if (-not (Test-Path -LiteralPath $conveyorExpectedOutput -PathType Leaf)) {
		throw "Pinned Conveyor tick output is missing: $conveyorExpectedOutput."
	}
	$conveyorActualLines = [IO.File]::ReadAllLines($conveyorOutput)
	$conveyorExpectedLines = [IO.File]::ReadAllLines($conveyorExpectedOutput)
	if ([string]::Join([char]10, $conveyorActualLines) -cne [string]::Join([char]10, $conveyorExpectedLines)) {
		throw "Focused Conveyor tick output differs from CONV-TICK.EXPECTED. See $conveyorOutput."
	}
	Write-Host 'Focused Conveyor tick matrix direct Pascal, production differential, and pin passed.'
	return
}

if ($PusherDuplicatorTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PUSHDUP.PAS') -Destination (Join-Path $stageRoot 'PUSHDUP.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Pusher/Duplicator tick matrix.'
	Invoke-DosboxSession 'PUSHDUP-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal PUSHDUP matrix.'
	Invoke-DosboxSession 'PUSHDUP-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN PUSHDUP.PAS > PUSHDUP.LOG',
		'BIN\PUSHDUP.EXE'
	) '5000'
	$pushDupOutput = Join-Path $stageRoot 'PUSHDUP.OUT'
	if (-not (Test-Path -LiteralPath $pushDupOutput -PathType Leaf)) {
		throw "Focused Pusher/Duplicator probe did not write PUSHDUP.OUT. See $stageRoot\PUSHDUP-ONLY.LOG."
	}
	$pushDupCellOutput = Join-Path $stageRoot 'PUSHCEL.OUT'
	if (-not (Test-Path -LiteralPath $pushDupCellOutput -PathType Leaf)) {
		throw "Focused Pusher/Duplicator probe did not write PUSHCEL.OUT. See $stageRoot\PUSHDUP-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-pusher-duplicator-tick.js' `
			$pushDupOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
			$pushDupCellOutput
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Pusher and Duplicator tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	$pushDupExpectedPath = Join-Path $PSScriptRoot 'PUSHDUP-TICK.EXPECTED'
	if (-not (Test-Path -LiteralPath $pushDupExpectedPath -PathType Leaf)) {
		throw "Pinned Pusher/Duplicator tick output is missing: $pushDupExpectedPath."
	}
	$pushDupActualLines = [IO.File]::ReadAllLines($pushDupOutput)
	$pushDupExpectedLines = [IO.File]::ReadAllLines($pushDupExpectedPath)
	if ([string]::Join([char]10, $pushDupActualLines) -cne [string]::Join([char]10, $pushDupExpectedLines)) {
		throw "Focused Pusher/Duplicator tick output differs from PUSHDUP-TICK.EXPECTED. See $pushDupOutput."
	}
	$pushDupCellExpectedPath = Join-Path $PSScriptRoot 'PUSHCEL.EXPECTED'
	if (-not (Test-Path -LiteralPath $pushDupCellExpectedPath -PathType Leaf)) {
		throw "Pinned Pusher/Duplicator cell output is missing: $pushDupCellExpectedPath."
	}
	$pushDupCellActualBytes = [Convert]::ToBase64String([IO.File]::ReadAllBytes($pushDupCellOutput))
	$pushDupCellExpectedBytes = [Convert]::ToBase64String([IO.File]::ReadAllBytes($pushDupCellExpectedPath))
	if ($pushDupCellActualBytes -cne $pushDupCellExpectedBytes) {
		throw "Focused Pusher/Duplicator cell output differs byte-for-byte from PUSHCEL.EXPECTED. See $pushDupCellOutput."
	}
	Write-Host 'Focused Pusher/Duplicator direct Pascal, D/DP comparison, and output pin passed.'
	return
}

if ($BearTickOnly) {
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Bear-tick probe.'
	Invoke-DosboxSession 'BEAR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal BEARPROBE.'
	Invoke-DosboxSession 'BEAR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN BEARPROB.PAS > BEARPROB.LOG',
		'BIN\BEARPROB.EXE'
	) '5000'
	$bearOutput = Join-Path $stageRoot 'BEARPROB.OUT'
	if (-not (Test-Path -LiteralPath $bearOutput -PathType Leaf)) {
		throw "Focused Bear-tick probe did not write BEARPROB.OUT. See $stageRoot\BEAR-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-bear-tick.js' `
			$bearOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Bear-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Bear-tick direct Pascal and D/DP comparison passed.'
	return
}

if ($SharkTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SHARKPRB.PAS') -Destination (Join-Path $stageRoot 'SHARKPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Shark-tick probe.'
	Invoke-DosboxSession 'SHARK-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal SHARKPRB probe.'
	Invoke-DosboxSession 'SHARK-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN SHARKPRB.PAS > SHARKPRB.LOG',
		'BIN\SHARKPRB.EXE'
	) '5000'
	$sharkOutput = Join-Path $stageRoot 'SHARK.OUT'
	if (-not (Test-Path -LiteralPath $sharkOutput -PathType Leaf)) {
		throw "Focused Shark-tick probe did not write SHARK.OUT. See $stageRoot\SHARK-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-shark-tick.js' `
			$sharkOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Shark-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Shark-tick direct Pascal and D/DP comparison passed.'
	return
}

if ($LionTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LIONPRB.PAS') -Destination (Join-Path $stageRoot 'LIONPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Lion-tick probe.'
	Invoke-DosboxSession 'LION-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal LIONPRB probe.'
	Invoke-DosboxSession 'LION-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN LIONPRB.PAS > LIONPRB.LOG',
		'BIN\LIONPRB.EXE'
	) '5000'
	$lionOutput = Join-Path $stageRoot 'LION.OUT'
	if (-not (Test-Path -LiteralPath $lionOutput -PathType Leaf)) {
		throw "Focused Lion-tick probe did not write LION.OUT. See $stageRoot\LION-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-lion-tick.js' `
			$lionOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Lion-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Lion-tick direct Pascal and D/DP comparison passed.'
	return
}

if ($RuffianTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'RUFFPRB.PAS') -Destination (Join-Path $stageRoot 'RUFFPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Ruffian-tick probe.'
	Invoke-DosboxSession 'RUFFIAN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG') 'max'
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal RUFFPRB probe.'
	Invoke-DosboxSession 'RUFFIAN-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN RUFFPRB.PAS > RUFFPRB.LOG',
		'BIN\RUFFPRB.EXE'
	) 'max'
	$ruffianOutput = Join-Path $stageRoot 'RUFFIAN.OUT'
	if (-not (Test-Path -LiteralPath $ruffianOutput -PathType Leaf)) {
		throw "Focused Ruffian-tick probe did not write RUFFIAN.OUT. See $stageRoot\RUFFIAN-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-ruffian-tick.js' `
			$ruffianOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ruffian-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Ruffian-tick direct Pascal and D/DP comparison passed.'
	return
}

if ($BulletSoundOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BULLETPR.PAS') -Destination (Join-Path $stageRoot 'BULLETPR.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused bullet-tick probe.'
	Invoke-DosboxSession 'BULLET-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal BULLETPR probe.'
	Invoke-DosboxSession 'BULLET-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN BULLETPR.PAS > BULLETPR.LOG',
		'BIN\BULLETPR.EXE'
	) '5000'
	$bulletOutput = Join-Path $stageRoot 'BULLETPR.OUT'
	if (-not (Test-Path -LiteralPath $bulletOutput -PathType Leaf)) {
		throw "Focused bullet-tick probe did not write BULLETPR.OUT. See $stageRoot\BULLET-ONLY.LOG."
	}
	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-bullet-sound.js' `
			$bulletOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production bullet-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused bullet-tick direct Pascal and D/DP comparison passed.'
	return
}

if ($DoorSoundOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DOORPRB.PAS') -Destination (Join-Path $stageRoot 'DOORPRB.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DOORCEL.PAS') -Destination (Join-Path $stageRoot 'DOORCEL.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused colored-door sound probe.'
	Invoke-DosboxSession 'DOOR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the direct Turbo Pascal DOORPRB sound capture.'
	Invoke-DosboxSession 'DOOR-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN DOORPRB.PAS > DOORPRB.LOG',
		'BIN\DOORPRB.EXE'
	) '5000'
	$doorSoundOutput = Join-Path $stageRoot 'DOORSND.OUT'
	if (-not (Test-Path -LiteralPath $doorSoundOutput -PathType Leaf)) {
		throw "Focused door-sound probe did not write DOORSND.OUT. See $stageRoot\DOOR-ONLY.LOG."
	}
	$doorTextOutput = Join-Path $stageRoot 'DOORTXT.OUT'
	if (-not (Test-Path -LiteralPath $doorTextOutput -PathType Leaf)) {
		throw "Focused door probe did not write DOORTXT.OUT. See $stageRoot\DOOR-ONLY.LOG."
	}
	$blackKeyTextOutput = Join-Path $stageRoot 'BLKKEY.OUT'
	if (-not (Test-Path -LiteralPath $blackKeyTextOutput -PathType Leaf)) {
		throw "Focused Black-key probe did not write BLKKEY.OUT. See $stageRoot\DOOR-ONLY.LOG."
	}
	$keyTouchTextOutput = Join-Path $stageRoot 'KEYTXT.OUT'
	if (-not (Test-Path -LiteralPath $keyTouchTextOutput -PathType Leaf)) {
		throw "Focused key-touch probe did not write KEYTXT.OUT. See $stageRoot\DOOR-ONLY.LOG."
	}
	$firstDoorSoundHash = (Get-FileHash -LiteralPath $doorSoundOutput -Algorithm SHA256).Hash
	$firstDoorTextHash = (Get-FileHash -LiteralPath $doorTextOutput -Algorithm SHA256).Hash
	$firstBlackKeyTextHash = (Get-FileHash -LiteralPath $blackKeyTextOutput -Algorithm SHA256).Hash
	$firstKeyTouchTextHash = (Get-FileHash -LiteralPath $keyTouchTextOutput -Algorithm SHA256).Hash
	$doorTextFirstOutput = Join-Path $stageRoot 'DOORTXT-FIRST.OUT'
	$blackKeyTextFirstOutput = Join-Path $stageRoot 'BLKKEY-FIRST.OUT'
	$keyTouchTextFirstOutput = Join-Path $stageRoot 'KEYTXT-FIRST.OUT'
	Copy-Item -LiteralPath $doorTextOutput -Destination $doorTextFirstOutput
	Copy-Item -LiteralPath $blackKeyTextOutput -Destination $blackKeyTextFirstOutput
	Copy-Item -LiteralPath $keyTouchTextOutput -Destination $keyTouchTextFirstOutput
	Write-Host 'Repeating the compiled-Pascal key/door probes in a fresh DOSBox-X session to check message-byte stability.'
	Invoke-DosboxSession 'DOOR-REPEAT' @('BIN\DOORPRB.EXE') '5000'
	$repeatDoorSoundHash = (Get-FileHash -LiteralPath $doorSoundOutput -Algorithm SHA256).Hash
	$repeatDoorTextHash = (Get-FileHash -LiteralPath $doorTextOutput -Algorithm SHA256).Hash
	$repeatBlackKeyTextHash = (Get-FileHash -LiteralPath $blackKeyTextOutput -Algorithm SHA256).Hash
	$repeatKeyTouchTextHash = (Get-FileHash -LiteralPath $keyTouchTextOutput -Algorithm SHA256).Hash
	if ($firstDoorSoundHash -ne $repeatDoorSoundHash -or $firstDoorTextHash -ne $repeatDoorTextHash -or $firstBlackKeyTextHash -ne $repeatBlackKeyTextHash -or $firstKeyTouchTextHash -ne $repeatKeyTouchTextHash) {
		throw "Repeated Pascal key/door probe output changed between fresh sessions (sound $firstDoorSoundHash/$repeatDoorSoundHash; door text $firstDoorTextHash/$repeatDoorTextHash; Black-key text $firstBlackKeyTextHash/$repeatBlackKeyTextHash; colored-key text $firstKeyTouchTextHash/$repeatKeyTouchTextHash)."
	}
	Write-Host "Key/door probe outputs repeated exactly in separate DOSBox-X sessions (door text SHA-256 $firstDoorTextHash; Black-key text SHA-256 $firstBlackKeyTextHash; colored-key text SHA-256 $firstKeyTouchTextHash)."
	Write-Host 'Compiling the isolated direct Pascal door-cell callback probe.'
	Invoke-DosboxSession 'DOOR-CELL-COMPILE' @('TPC.EXE /B /EBIN /UBIN DOORCEL.PAS > DOORCEL.LOG') 'max'
	$doorCellCompileLog = Join-Path $stageRoot 'DOORCEL.LOG'
	if (-not (Test-Path -LiteralPath $doorCellCompileLog -PathType Leaf) -or
	    [IO.File]::ReadAllText($doorCellCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal door-cell probe compilation failed. See $doorCellCompileLog."
	}
	$doorCellOutput = Join-Path $stageRoot 'DOORCE.OUT'
	$doorCellCaptures = [Collections.Generic.List[byte[]]]::new()
	$doorCellFirstOutput = Join-Path $stageRoot 'DOORCE-FIRST.OUT'
	foreach ($runName in @('DOOR-CELL-A', 'DOOR-CELL-B')) {
		if (Test-Path -LiteralPath $doorCellOutput -PathType Leaf) {
			Remove-Item -LiteralPath $doorCellOutput -Force
		}
		Invoke-DosboxSession $runName @('BIN\DOORCEL.EXE') '5000'
		if (-not (Test-Path -LiteralPath $doorCellOutput -PathType Leaf)) {
			throw "Focused door-cell probe did not write DOORCE.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$doorCellCaptures.Add([IO.File]::ReadAllBytes($doorCellOutput))
		if ($runName -eq 'DOOR-CELL-A') {
			Copy-Item -LiteralPath $doorCellOutput -Destination $doorCellFirstOutput
		}
	}
	if ([Convert]::ToBase64String($doorCellCaptures[0]) -cne [Convert]::ToBase64String($doorCellCaptures[1])) {
		throw 'Direct Turbo Pascal door-cell captures differ across two fresh DOSBox-X sessions.'
	}
	$firstDoorCellHash = (Get-FileHash -LiteralPath $doorCellFirstOutput -Algorithm SHA256).Hash
	Write-Host "Direct Pascal door-cell outputs repeated exactly in separate sessions (SHA-256 $firstDoorCellHash)."

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-door-sound.js' `
			$doorSoundOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production door-touch sound comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-door-message.js' `
			$doorTextFirstOutput `
			$doorTextOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production door-touch message comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-black-key-message.js' `
			$blackKeyTextFirstOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Black-key message comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-key-touch-message.js' `
			$keyTouchTextFirstOutput `
			$keyTouchTextOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production key-touch message comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-door-touch-cells.js' `
			$doorCellFirstOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production door-touch cell comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused colored-door sound direct Pascal and D/DP comparison passed.'
	return
}

if ($BombTouchOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOMBPRB.PAS') -Destination (Join-Path $stageRoot 'BOMBPRB.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Bomb-touch probe.'
	Invoke-DosboxSession 'BOMB-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling the focused direct Turbo Pascal Bomb-touch probe.'
	Invoke-DosboxSession 'BOMB-COMPILE' @('TPC.EXE /B /EBIN /UBIN BOMBPRB.PAS > BOMB-COMPILE.LOG')
	$bombOutput = Join-Path $stageRoot 'BOMB.OUT'
	$bombCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('BOMB-RUN-A', 'BOMB-RUN-B')) {
		if (Test-Path -LiteralPath $bombOutput -PathType Leaf) {
			Remove-Item -LiteralPath $bombOutput -Force
		}
		Write-Host "Running direct Turbo Pascal Bomb-touch capture in fresh session $runName."
		Invoke-DosboxSession $runName @('BIN\BOMBPRB.EXE') '5000'
		if (-not (Test-Path -LiteralPath $bombOutput -PathType Leaf)) {
			throw "Focused Bomb-touch probe did not write BOMB.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$bombCaptures.Add([IO.File]::ReadAllBytes($bombOutput))
	}
	if ([Convert]::ToBase64String($bombCaptures[0]) -cne [Convert]::ToBase64String($bombCaptures[1])) {
		throw 'Direct Turbo Pascal Bomb-touch captures differ across two fresh DOSBox-X sessions.'
	}

	Write-Host 'Direct Turbo Pascal Bomb-touch capture repeated byte-identically in two fresh DOSBox-X sessions.'

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-bomb-touch.js' `
			$bombOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Bomb-touch comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-bomb-tick.js' `
			$bombOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Bomb-tick comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Bomb touch and tick direct Pascal and D/DP comparisons passed.'
	return
}

if ($ItemTouchOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ITEMDIF.PAS') -Destination (Join-Path $stageRoot 'ITEMDIF.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ITEMMSG.PAS') -Destination (Join-Path $stageRoot 'ITEMMSG.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Ammo/Gem-touch probe.'
	Invoke-DosboxSession 'ITEM-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the focused direct Turbo Pascal Ammo/Gem-touch probe.'
	Invoke-DosboxSession 'ITEM-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN ITEMDIF.PAS > ITEMDIF.LOG',
		'BIN\ITEMDIF.EXE'
	) '3000'
	$itemOutput = Join-Path $stageRoot 'ITEMDIF.OUT'
	if (-not (Test-Path -LiteralPath $itemOutput -PathType Leaf)) {
		throw "Focused Ammo/Gem-touch probe did not write ITEMDIF.OUT. See $stageRoot\ITEM-ONLY.LOG."
	}
	Invoke-DosboxSession 'ITEM-MESSAGE-ONLY' @(
		'TPC.EXE /B /EBIN /UBIN ITEMMSG.PAS > ITEMMSG.LOG',
		'BIN\ITEMMSG.EXE'
	) '3000'
	$itemMessageOutput = Join-Path $stageRoot 'ITEMMSG.OUT'
	if (-not (Test-Path -LiteralPath $itemMessageOutput -PathType Leaf)) {
		throw "Focused Ammo/Gem first-use-message probe did not write ITEMMSG.OUT. See $stageRoot\ITEM-MESSAGE-ONLY.LOG."
	}

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-item-touch.js' `
			$itemOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ammo/Gem-touch comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-item-message.js' `
			$itemMessageOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ammo/Gem first-use-message comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Ammo/Gem-touch direct Pascal and D/DP comparison passed.'
	return
}

if ($TorchTouchOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TORCHPR.PAS') -Destination (Join-Path $stageRoot 'TORCHPR.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Torch-touch probe.'
	Invoke-DosboxSession 'TORCH-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the focused direct Turbo Pascal Torch-touch probe.'
	Invoke-DosboxSession 'TORCH-COMPILE' @('TPC.EXE /B /EBIN /UBIN TORCHPR.PAS > TORCHPR.LOG') 'max'
	$torchOutput = Join-Path $stageRoot 'TORCH.OUT'
	$torchCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('TORCH-RUN-A', 'TORCH-RUN-B')) {
		if (Test-Path -LiteralPath $torchOutput -PathType Leaf) {
			Remove-Item -LiteralPath $torchOutput -Force
		}
		Invoke-DosboxSession $runName @('BIN\TORCHPR.EXE') 'max'
		if (-not (Test-Path -LiteralPath $torchOutput -PathType Leaf)) {
			throw "Focused Torch-touch probe did not write TORCH.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$torchCaptures.Add([IO.File]::ReadAllBytes($torchOutput))
	}
	if ([Convert]::ToBase64String($torchCaptures[0]) -cne [Convert]::ToBase64String($torchCaptures[1])) {
		throw 'Direct Turbo Pascal Torch-touch captures differ across two fresh DOSBox-X sessions.'
	}
	Write-Host 'Direct Turbo Pascal Torch-touch capture repeated byte-identically in two fresh DOSBox-X sessions.'

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-torch-touch.js' `
			$torchOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Torch-touch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Torch-touch direct Pascal and D/DP comparison passed.'
	return
}

if ($EnergizerTouchOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ENERGYPR.PAS') -Destination (Join-Path $stageRoot 'ENERGYPR.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Energizer-touch probe.'
	Invoke-DosboxSession 'ENERGY-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the focused direct Turbo Pascal Energizer-touch probe.'
	Invoke-DosboxSession 'ENERGY-COMPILE' @('TPC.EXE /B /EBIN /UBIN ENERGYPR.PAS > ENERGYPR.LOG') 'max'
	$energizerOutput = Join-Path $stageRoot 'ENERGY.OUT'
	$energizerCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('ENERGY-RUN-A', 'ENERGY-RUN-B')) {
		if (Test-Path -LiteralPath $energizerOutput -PathType Leaf) {
			Remove-Item -LiteralPath $energizerOutput -Force
		}
		Write-Host "Running direct Turbo Pascal Energizer-touch capture in fresh session $runName."
		Invoke-DosboxSession $runName @('BIN\ENERGYPR.EXE') '5000'
		if (-not (Test-Path -LiteralPath $energizerOutput -PathType Leaf)) {
			throw "Focused Energizer-touch probe did not write ENERGY.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$energizerCaptures.Add([IO.File]::ReadAllBytes($energizerOutput))
	}
	if ([Convert]::ToBase64String($energizerCaptures[0]) -cne [Convert]::ToBase64String($energizerCaptures[1])) {
		throw 'Direct Turbo Pascal Energizer-touch captures differ across two fresh DOSBox-X sessions.'
	}
	Write-Host 'Direct Turbo Pascal Energizer-touch capture repeated byte-identically in two fresh DOSBox-X sessions.'

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-energizer-touch.js' `
			$energizerOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Energizer-touch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Energizer-touch direct Pascal and D/DP comparison passed.'
	return
}

if ($TerrainTouchOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TERRAIN.PAS') -Destination (Join-Path $stageRoot 'TERRAIN.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused terrain-touch probes.'
	Invoke-DosboxSession 'TERRAIN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	$engineLogText = [IO.File]::ReadAllText($engineLogPath)
	if ($engineLogText -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling and running the focused direct Turbo Pascal terrain-touch probe.'
	Invoke-DosboxSession 'TERRAIN-COMPILE' @('TPC.EXE /B /EBIN /UBIN TERRAIN.PAS > TERRAIN.LOG') 'max'
	$terrainCompileLog = Join-Path $stageRoot 'TERRAIN.LOG'
	if ([IO.File]::ReadAllText($terrainCompileLog) -match 'Error\s+\d+:') {
		throw "Turbo Pascal terrain-touch probe compilation reported an error. See $terrainCompileLog."
	}

	$terrainOutput = Join-Path $stageRoot 'TERRAIN.OUT'
	$terrainCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('TERRAIN-RUN-A', 'TERRAIN-RUN-B')) {
		if (Test-Path -LiteralPath $terrainOutput -PathType Leaf) {
			Remove-Item -LiteralPath $terrainOutput -Force
		}
		Invoke-DosboxSession $runName @('BIN\TERRAIN.EXE') 'max'
		if (-not (Test-Path -LiteralPath $terrainOutput -PathType Leaf)) {
			throw "Focused terrain-touch probe did not write TERRAIN.OUT in $runName. See $stageRoot\$runName.LOG."
		}
		$terrainCaptures.Add([IO.File]::ReadAllBytes($terrainOutput))
	}
	if ([Convert]::ToBase64String($terrainCaptures[0]) -cne [Convert]::ToBase64String($terrainCaptures[1])) {
		throw 'Direct Turbo Pascal terrain-touch captures differ across two fresh DOSBox-X sessions.'
	}

	Write-Host 'Direct Turbo Pascal terrain-touch capture repeated byte-identically in two fresh DOSBox-X sessions.'

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-terrain-touch.js' `
			$terrainOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production terrain-touch comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused terrain-touch direct Pascal and D/DP comparison passed.'
	return
}

if ($BindSelectorAliasOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine units for repeatable #BIND selector alias and script-byte captures.'
    Invoke-DosboxSession 'BINDSEL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    $engineLogText = [IO.File]::ReadAllText($engineLogPath)
    if ($engineLogText -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }

    $bindSelectorExpected = @(
        '1 9 0 0 21',
        '2 0 7 0 21',
        '3 9 0 0 22',
        '4 5 0 0 28',
        '5 0 13 0 22'
    )
    $bindSelectorTargets = @(2, 1, 2, 0, 1)
    foreach ($sessionIndex in 1..2) {
        Write-Host "Running fresh direct Pascal #BIND selector capture $sessionIndex/2."
        Invoke-DosboxSession "BINDSEL-DP-$sessionIndex" @(
            'TPC.EXE /EBIN /UBIN BINDSEL.PAS > BINDSEL.LOG',
            'BIN\BINDSEL.EXE 1',
            'BIN\BINDSEL.EXE 2',
            'BIN\BINDSEL.EXE 3',
            'BIN\BINDSEL.EXE 4',
            'BIN\BINDSEL.EXE 5'
        )
        $rows = [Collections.Generic.List[string]]::new()
        for ($caseId = 1; $caseId -le $bindSelectorExpected.Count; $caseId++) {
            $caseOutputPath = Join-Path $stageRoot ('BINDSE{0}.OUT' -f $caseId)
            if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
                throw "Turbo Pascal BIND selector case $caseId did not create its output file."
            }
            $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
            if ($caseOutput.Count -ne 1) {
                throw "Unexpected Turbo Pascal BIND selector case $caseId row count: $($caseOutput.Count)."
            }
            $line = $caseOutput[0].Trim()
            $fields = [regex]::Split($line, '\s+')
            if ($fields.Count -ne 111 -or
                -not $line.StartsWith($bindSelectorExpected[$caseId - 1] + ' ', [StringComparison]::Ordinal) -or
                [int]$fields[5] -ne $bindSelectorTargets[$caseId - 1]) {
                throw "Unexpected direct Pascal selector capture for case ${caseId}: $line"
            }
            $rows.Add($line)
        }
        [IO.File]::WriteAllLines((Join-Path $stageRoot "BINDSEL$sessionIndex.OUT"), $rows, [Text.Encoding]::ASCII)
    }

    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDSEL1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDSEL2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BIND selector captures were not byte-identical.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-oop-bind.js' `
                (Join-Path $stageRoot "BINDSEL$sessionIndex.OUT") `
                (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND selector comparison $sessionIndex failed with exit code $LASTEXITCODE." }
        }
    } finally {
        Pop-Location
    }
    Write-Host 'All five #BIND selectors passed repeated direct Pascal captures, alias/script-byte differentials, and the production runtime suite.'
    return
}

if ($BindReuseOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDREUS.PAS') -Destination (Join-Path $stageRoot 'BINDREUS.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine units for the focused #BIND alias/AddStat trace.'
    Invoke-DosboxSession 'BINDREUS-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    $engineLogText = [IO.File]::ReadAllText($engineLogPath)
    if ($engineLogText -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Write-Host "Compiling and running fresh direct Pascal #BIND allocation trace $sessionIndex/2."
        Invoke-DosboxSession "BINDREUS-DP-$sessionIndex" @(
            'TPC.EXE /EBIN /UBIN BINDREUS.PAS > BINDREUS.LOG',
            'BIN\BINDREUS.EXE'
        )
        $capturePath = Join-Path $stageRoot 'BINDREUS.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINDREUS session $sessionIndex did not write BINDREUS.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINDREUS$sessionIndex.OUT") -Force
    }

    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDREUS1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDREUS2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDREUS sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-bind-reuse.js' `
            (Join-Path $stageRoot 'BINDREUS1.OUT') `
            (Join-Path $stageRoot 'BINDREUS2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND alias/AddStat comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal, repeat-session, runtime, and D/DP #BIND alias/AddStat comparison passed.'
    return
}

if ($BindOrderOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDORDR.PAS') -Destination (Join-Path $stageRoot 'BINDORDR.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine units for the focused #BIND FIFO-reuse state trace.'
    Invoke-DosboxSession 'BINDORDR-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    $engineLogText = [IO.File]::ReadAllText($engineLogPath)
    if ($engineLogText -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Write-Host "Compiling and running fresh direct Pascal #BIND reuse-order trace $sessionIndex/2."
        Invoke-DosboxSession "BINDORDR-DP-$sessionIndex" @(
            'TPC.EXE /EBIN /UBIN BINDORDR.PAS > BINDORDR.LOG',
            'BIN\BINDORDR.EXE'
        )
        $capturePath = Join-Path $stageRoot 'BINDORDR.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINDORDR session $sessionIndex did not write BINDORDR.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINDORDR$sessionIndex.OUT") -Force
    }

    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDORDR1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDORDR2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDORDR sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-bind-order.js' `
            (Join-Path $stageRoot 'BINDORDR1.OUT') `
            (Join-Path $stageRoot 'BINDORDR2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND reuse-order comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal, repeat-session, runtime, and D/DP #BIND FIFO-reuse comparison passed.'
    return
}

if ($BindTailOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDTAIL.PAS') -Destination (Join-Path $stageRoot 'BINDTAIL.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine units for the focused #BIND tail-split matrix.'
    Invoke-DosboxSession 'BINDTAIL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    $engineLogText = [IO.File]::ReadAllText($engineLogPath)
    if ($engineLogText -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }

    Invoke-DosboxSession 'BINDTAIL-COMPILE' @('TPC.EXE /EBIN /UBIN BINDTAIL.PAS > BINDTAIL.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINDTAIL.LOG'
    $compileLogText = [IO.File]::ReadAllText($compileLogPath)
    if ($compileLogText -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINDTAIL compilation reported an error. See $compileLogPath."
    }

    $tailRequestSizes = @(0, 1) + @(26..70) + @(255)
    $scenarioNames = @('N0') + @($tailRequestSizes | ForEach-Object { 'T{0}' -f $_ })
    foreach ($sessionIndex in 1..2) {
        Write-Host "Running direct Pascal #BIND tail-split matrix in fresh DOSBox-X session $sessionIndex/2."
        $commands = [Collections.Generic.List[string]]::new()
        foreach ($scenarioName in $scenarioNames) {
            $commands.Add(('BIN\BINDTAIL.EXE {0}' -f $scenarioName))
        }
        Invoke-DosboxSession "BINDTAIL-DP-$sessionIndex" $commands.ToArray()
        foreach ($scenarioName in $scenarioNames) {
            $capturePath = Join-Path $stageRoot ($scenarioName + '.OUT')
            if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
                throw "Direct Pascal BINDTAIL session $sessionIndex did not write $scenarioName.OUT."
            }
            Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot ("BINDTAIL{0}-{1}.OUT" -f $sessionIndex, $scenarioName)) -Force
        }
    }

    foreach ($scenarioName in $scenarioNames) {
        $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot ("BINDTAIL1-{0}.OUT" -f $scenarioName)))
        $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot ("BINDTAIL2-{0}.OUT" -f $scenarioName)))
        if ($firstRun.Length -ne $secondRun.Length -or
            [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
            throw "Fresh direct Pascal BINDTAIL outputs differ for $scenarioName."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-oop-bind-tail.js' `
            $stageRoot `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
            'repeat'
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND tail-split comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal, repeat-session, runtime, and D/DP #BIND tail-split matrix passed.'
    return
}

if ($StatRemoveOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATRMV.PAS') -Destination (Join-Path $stageRoot 'STATRMV.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused shared-script RemoveStat history.'
    Invoke-DosboxSession 'STATRMV-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'STATRMV-COMPILE' @('TPC.EXE /EBIN /UBIN STATRMV.PAS > STATRMV.LOG')
    $compileLogPath = Join-Path $stageRoot 'STATRMV.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal STATRMV compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "STATRMV-DP-$sessionIndex" @('BIN\STATRMV.EXE')
        $capturePath = Join-Path $stageRoot 'STATRMV.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal STATRMV session $sessionIndex did not write STATRMV.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "STATRMV$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATRMV1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATRMV2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal STATRMV sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-remove.js' (Join-Path $stageRoot 'STATRMV1.OUT') (Join-Path $stageRoot 'STATRMV2.OUT') (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production shared-script RemoveStat comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat and D/DP shared-script RemoveStat/allocator-reuse comparison passed.'
    return
}

if ($BindZeroRemoveOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BIND0RM.PAS') -Destination (Join-Path $stageRoot 'BIND0RM.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for zero-length stat-data alias removal orders.'
    Invoke-DosboxSession 'BIND0RM-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BIND0RM-COMPILE' @('TPC.EXE /EBIN /UBIN BIND0RM.PAS > BIND0RM.LOG')
    $compileLogPath = Join-Path $stageRoot 'BIND0RM.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BIND0RM compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BIND0RM-DP-$sessionIndex" @('BIN\BIND0RM.EXE Z', 'BIN\BIND0RM.EXE P')
        foreach ($scenario in @(@{ name = 'ZERO'; file = 'Z0RMZ.OUT' }, @{ name = 'POSITIVE'; file = 'Z0RMP.OUT' })) {
            $capturePath = Join-Path $stageRoot $scenario.file
            if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
                throw "Direct Pascal BIND0RM session $sessionIndex did not write $($scenario.file)."
            }
            Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot ("BIND0RM{0}-{1}.OUT" -f $sessionIndex, $scenario.name)) -Force
        }
    }
    foreach ($scenarioName in @('ZERO', 'POSITIVE')) {
        $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot ("BIND0RM1-{0}.OUT" -f $scenarioName)))
        $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot ("BIND0RM2-{0}.OUT" -f $scenarioName)))
        if ($firstRun.Length -ne $secondRun.Length -or
            [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
            throw "Fresh direct Pascal BIND0RM $scenarioName sessions did not produce byte-identical output."
        }
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-bind-zero-remove.js' `
            (Join-Path $stageRoot 'BIND0RM1-ZERO.OUT') `
            (Join-Path $stageRoot 'BIND0RM2-ZERO.OUT') `
            (Join-Path $stageRoot 'BIND0RM1-POSITIVE.OUT') `
            (Join-Path $stageRoot 'BIND0RM2-POSITIVE.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production zero-length alias removal comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and zero-length alias removal differential passed.'
    return
}

if ($BindRemoveOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDREM.PAS') -Destination (Join-Path $stageRoot 'BINDREM.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused #BIND source/recipient removal history.'
    Invoke-DosboxSession 'BINDREM-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BINDREM-COMPILE' @('TPC.EXE /EBIN /UBIN BINDREM.PAS > BINDREM.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINDREM.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINDREM compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINDREM-DP-$sessionIndex" @('BIN\BINDREM.EXE')
        $capturePath = Join-Path $stageRoot 'BINDREM.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINDREM session $sessionIndex did not write BINDREM.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINDREM$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDREM1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDREM2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDREM sessions did not produce byte-identical output.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-bind-remove.js' `
            (Join-Path $stageRoot 'BINDREM1.OUT') `
            (Join-Path $stageRoot 'BINDREM2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND source/recipient removal comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and D/DP #BIND source/recipient removal comparison passed.'
    return
}

if ($BindRepeatOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDRPT.PAS') -Destination (Join-Path $stageRoot 'BINDRPT.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused repeated-#BIND target-change lifetime trace.'
    Invoke-DosboxSession 'BINDRPT-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BINDRPT-COMPILE' @('TPC.EXE /EBIN /UBIN BINDRPT.PAS > BINDRPT.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINDRPT.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINDRPT compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINDRPT-DP-$sessionIndex" @('BIN\BINDRPT.EXE')
        $capturePath = Join-Path $stageRoot 'BINDRPT.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINDRPT session $sessionIndex did not write BINDRPT.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINDRPT$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDRPT1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDRPT2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDRPT sessions did not produce byte-identical output.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-bind-repeat.js' `
            (Join-Path $stageRoot 'BINDRPT1.OUT') `
            (Join-Path $stageRoot 'BINDRPT2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production repeated-#BIND lifetime comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and D/DP repeated-#BIND target-change lifetime comparison passed.'
    return
}

if ($BindWindowOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDWIN.PAS') -Destination (Join-Path $stageRoot 'BINDWIN.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused #BIND/TextWindow 50/51-byte allocation boundary.'
    Invoke-DosboxSession 'BINDWIN-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BINDWIN-COMPILE' @('TPC.EXE /EBIN /UBIN BINDWIN.PAS > BINDWIN.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINDWIN.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINDWIN compilation reported an error. See $compileLogPath."
    }

    $expectedRows = @('50 0 35 66 73 35 9', '51 1 50 48 49 50 9')
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINDWIN-DP-$sessionIndex" @('BIN\BINDWIN.EXE 50', 'BIN\BINDWIN.EXE 51')
        $sessionRows = [Collections.Generic.List[string]]::new()
        foreach ($caseIndex in 0..1) {
            $lineSize = 50 + $caseIndex
            $capturePath = Join-Path $stageRoot ('BW{0}.OUT' -f $lineSize)
            if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
                throw "Direct Pascal BINDWIN session $sessionIndex, size $lineSize, did not write its output."
            }
            $captureRows = [IO.File]::ReadAllLines($capturePath)
            if ($captureRows.Count -ne 1 -or $captureRows[0] -cne $expectedRows[$caseIndex]) {
                throw "Unexpected direct Pascal BINDWIN session $sessionIndex, size $lineSize output: $([string]::Join('; ', $captureRows))"
            }
            $sessionRows.Add($captureRows[0])
        }
        [IO.File]::WriteAllLines((Join-Path $stageRoot "BINDWIN$sessionIndex.OUT"), $sessionRows, [Text.Encoding]::ASCII)
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDWIN1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDWIN2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDWIN sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-bind-window-allocation.js' `
            (Join-Path $stageRoot 'BINDWIN1.OUT') `
            (Join-Path $stageRoot 'BINDWIN2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND/TextWindow allocation comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal, runtime, and D/DP #BIND/TextWindow 50/51-byte allocation comparison passed.'
    return
}

if ($BindWindowLifetimeOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINDWLF.PAS') -Destination (Join-Path $stageRoot 'BINDWLF.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for #BIND/TextWindow reverse-free and AddStat alias reuse.'
    Invoke-DosboxSession 'BINDWLF-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BINDWLF-COMPILE' @('TPC.EXE /EBIN /UBIN BINDWLF.PAS > BINDWLF.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINDWLF.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINDWLF compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINDWLF-DP-$sessionIndex" @('BIN\BINDWLF.EXE 50', 'BIN\BINDWLF.EXE 51')
        $sessionRows = [Collections.Generic.List[string]]::new()
        foreach ($caseIndex in 0..1) {
            $lineSize = 50 + $caseIndex
            $capturePath = Join-Path $stageRoot ('BWL{0}.OUT' -f $lineSize)
            if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
                throw "Direct Pascal BINDWLF session $sessionIndex, size $lineSize, did not write its output."
            }
            $captureRows = [IO.File]::ReadAllLines($capturePath)
            if ($captureRows.Count -ne 1) {
                throw "Direct Pascal BINDWLF session $sessionIndex, size $lineSize, produced $($captureRows.Count) rows instead of one."
            }
            $sessionRows.Add($captureRows[0])
        }
        [IO.File]::WriteAllLines((Join-Path $stageRoot "BINDWLF$sessionIndex.OUT"), $sessionRows, [Text.Encoding]::ASCII)
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDWLF1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINDWLF2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINDWLF sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-bind-window-lifetime.js' `
            (Join-Path $stageRoot 'BINDWLF1.OUT') `
            (Join-Path $stageRoot 'BINDWLF2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND/TextWindow lifetime comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and D/DP reverse-free/AddStat lifetime comparison passed.'
    return
}

if ($BindWorldUnloadOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BUNLD.PAS') -Destination (Join-Path $stageRoot 'BUNLD.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for shared-script WorldUnload and valid world reload.'
    Invoke-DosboxSession 'BUNLD-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BUNLD-COMPILE' @('TPC.EXE /EBIN /UBIN BUNLD.PAS > BUNLD.LOG')
    $compileLogPath = Join-Path $stageRoot 'BUNLD.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BUNLD compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BUNLD-DP-$sessionIndex" @('BIN\BUNLD.EXE')
        $capturePath = Join-Path $stageRoot 'BUNLD.OUT'
        $worldPath = Join-Path $stageRoot 'UNLD.ZZT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf) -or
            -not (Test-Path -LiteralPath $worldPath -PathType Leaf)) {
            throw "Direct Pascal BUNLD session $sessionIndex did not write both capture and world fixture."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BUNLD$sessionIndex.OUT") -Force
        Copy-Item -LiteralPath $worldPath -Destination (Join-Path $stageRoot "UNLD$sessionIndex.ZZT") -Force
    }
    $worldOne = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNLD1.ZZT'))
    $worldTwo = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNLD2.ZZT'))
    if ($worldOne.Length -ne $worldTwo.Length -or
        [Convert]::ToBase64String($worldOne) -cne [Convert]::ToBase64String($worldTwo)) {
        throw 'Fresh Pascal BUNLD sessions did not produce byte-identical UNLD.ZZT fixtures.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-bind-world-unload.js' `
            (Join-Path $stageRoot 'BUNLD1.OUT') `
            (Join-Path $stageRoot 'BUNLD2.OUT') `
            (Join-Path $stageRoot 'UNLD1.ZZT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production WorldUnload and reload comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and shared-script WorldUnload/reload differential passed.'
    return
}

if ($BindWorldUnloadMultiOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BUNML.PAS') -Destination (Join-Path $stageRoot 'BUNML.PAS')
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BUNMA.PAS') -Destination (Join-Path $stageRoot 'BUNMA.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for shared-script WorldUnload across two boards.'
    Invoke-DosboxSession 'BUNML-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BUNML-COMPILE' @('TPC.EXE /EBIN /UBIN BUNML.PAS > BUNML.LOG')
    $compileLogPath = Join-Path $stageRoot 'BUNML.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BUNML compilation reported an error. See $compileLogPath."
    }
    Invoke-DosboxSession 'BUNMA-COMPILE' @('TPC.EXE /EBIN /UBIN BUNMA.PAS > BUNMA.LOG')
    $compileLogPath = Join-Path $stageRoot 'BUNMA.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BUNMA compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BUNML-DP-$sessionIndex" @('BIN\BUNML.EXE')
        $capturePath = Join-Path $stageRoot 'BUNML.OUT'
        $worldPath = Join-Path $stageRoot 'UNML.ZZT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf) -or
            -not (Test-Path -LiteralPath $worldPath -PathType Leaf)) {
            throw "Direct Pascal BUNML session $sessionIndex did not write both capture and world fixture."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BUNML$sessionIndex.OUT") -Force
        Copy-Item -LiteralPath $worldPath -Destination (Join-Path $stageRoot "UNML$sessionIndex.ZZT") -Force
    }
    $worldOne = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNML1.ZZT'))
    $worldTwo = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNML2.ZZT'))
    if ($worldOne.Length -ne $worldTwo.Length -or
        [Convert]::ToBase64String($worldOne) -cne [Convert]::ToBase64String($worldTwo)) {
        throw 'Fresh Pascal BUNML sessions did not produce byte-identical two-board UNML.ZZT fixtures.'
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BUNMA-DP-$sessionIndex" @('BIN\BUNMA.EXE')
        $capturePath = Join-Path $stageRoot 'BUNMA.OUT'
        $worldPath = Join-Path $stageRoot 'UNMA.ZZT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf) -or
            -not (Test-Path -LiteralPath $worldPath -PathType Leaf)) {
            throw "Direct Pascal BUNMA session $sessionIndex did not write both capture and world fixture."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BUNMA$sessionIndex.OUT") -Force
        Copy-Item -LiteralPath $worldPath -Destination (Join-Path $stageRoot "UNMA$sessionIndex.ZZT") -Force
    }
    $inactiveWorldOne = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNMA1.ZZT'))
    $inactiveWorldTwo = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'UNMA2.ZZT'))
    if ($inactiveWorldOne.Length -ne $inactiveWorldTwo.Length -or
        [Convert]::ToBase64String($inactiveWorldOne) -cne [Convert]::ToBase64String($inactiveWorldTwo)) {
        throw 'Fresh Pascal BUNMA sessions did not produce byte-identical two-board UNMA.ZZT fixtures.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-bind-world-unload-multi.js' `
            (Join-Path $stageRoot 'BUNML1.OUT') `
            (Join-Path $stageRoot 'BUNML2.OUT') `
            (Join-Path $stageRoot 'UNML1.ZZT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production multi-board WorldUnload comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-bind-world-unload-inactive.js' `
            (Join-Path $stageRoot 'BUNMA1.OUT') `
            (Join-Path $stageRoot 'BUNMA2.OUT') `
            (Join-Path $stageRoot 'UNMA1.ZZT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production inactive-board WorldUnload comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and active/inactive multi-board WorldUnload differentials passed.'
    return
}

if ($BindFitOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINFIT.PAS') -Destination (Join-Path $stageRoot 'BINFIT.PAS')
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BINREV.PAS') -Destination (Join-Path $stageRoot 'BINREV.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused fragmented-stat-data first-fit traces.'
    Invoke-DosboxSession 'BINFIT-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'BINFIT-COMPILE' @('TPC.EXE /EBIN /UBIN BINFIT.PAS > BINFIT.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINFIT.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINFIT compilation reported an error. See $compileLogPath."
    }
    Invoke-DosboxSession 'BINREV-COMPILE' @('TPC.EXE /EBIN /UBIN BINREV.PAS > BINREV.LOG')
    $compileLogPath = Join-Path $stageRoot 'BINREV.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BINREV compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINFIT-DP-$sessionIndex" @('BIN\BINFIT.EXE')
        $capturePath = Join-Path $stageRoot 'BINFIT.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINFIT session $sessionIndex did not write BINFIT.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINFIT$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINFIT1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINFIT2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINFIT sessions did not produce byte-identical output.'
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BINREV-DP-$sessionIndex" @('BIN\BINREV.EXE')
        $capturePath = Join-Path $stageRoot 'BINREV.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal BINREV session $sessionIndex did not write BINREV.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINREV$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINREV1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BINREV2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal BINREV sessions did not produce byte-identical output.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-bind-fit.js' `
            (Join-Path $stageRoot 'BINFIT1.OUT') `
            (Join-Path $stageRoot 'BINFIT2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production fragmented AddStat reuse comparison failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-bind-fit.js' '--reverse' `
            (Join-Path $stageRoot 'BINREV1.OUT') `
            (Join-Path $stageRoot 'BINREV2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production reverse-release-order AddStat reuse comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and D/DP forward/reverse fragmented first-fit comparisons passed.'
    return
}

if ($StatAdjacentFreeOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ADJFRE.PAS') -Destination (Join-Path $stageRoot 'ADJFRE.PAS')
    Invoke-DosboxSession 'ADJFRE-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'ADJFRE-COMPILE' @('TPC.EXE /EBIN /UBIN ADJFRE.PAS > ADJFRE.LOG')
    $compileLogPath = Join-Path $stageRoot 'ADJFRE.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal ADJFRE compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Remove-Item -LiteralPath (Join-Path $stageRoot 'ADJFRE.OUT') -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession "ADJFRE-RUN-$sessionIndex" @('BIN\ADJFRE.EXE')
        $capturePath = Join-Path $stageRoot 'ADJFRE.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal ADJFRE session $sessionIndex did not write ADJFRE.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "ADJFRE$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ADJFRE1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ADJFRE2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal adjacent-free sessions did not produce byte-identical output.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-adjacent-free.js' `
            (Join-Path $stageRoot 'ADJFRE1.OUT') `
            (Join-Path $stageRoot 'ADJFRE2.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production adjacent-free coalescing comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Direct Pascal and production adjacent-free coalescing probe passed in two repeated sessions; all 26 fields matched.'
    return
}

if ($StatAddOomOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'OOMADD.PAS') -Destination (Join-Path $stageRoot 'OOMADD.PAS')
    Invoke-DosboxSession 'OOMADD-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLog = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLog."
    }
    Invoke-DosboxSession 'OOMADD-COMPILE' @('TPC.EXE /EBIN /UBIN OOMADD.PAS > OOMADD.LOG')
    $compileLog = Join-Path $stageRoot 'OOMADD.LOG'
    if ([IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal OOMADD compilation reported an error. See $compileLog."
    }

    foreach ($sessionIndex in 1..2) {
        Remove-Item -LiteralPath (Join-Path $stageRoot 'OOMADD.OUT') -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath (Join-Path $stageRoot 'OOMRET.OUT') -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath (Join-Path $stageRoot 'TWRUN.LOG') -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession "OOMADD-RUN-$sessionIndex" @('BIN\OOMADD.EXE > TWRUN.LOG') 'max'
        $runLog = Join-Path $stageRoot 'TWRUN.LOG'
        if (-not (Test-Path -LiteralPath $runLog -PathType Leaf)) {
            throw "Turbo Pascal OOMADD runtime log was not created in session $sessionIndex."
        }
        $runLogText = [IO.File]::ReadAllText($runLog)
        if ($runLogText -notmatch 'Runtime error\s+203') {
            throw "Original AddStat heap exhaustion did not terminate with Turbo Pascal runtime error 203 in session $sessionIndex. Log: $runLogText"
        }
        $capturePath = Join-Path $stageRoot 'OOMADD.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Turbo Pascal OOMADD did not capture its deterministic preflight state in session $sessionIndex."
        }
        $captureText = ([IO.File]::ReadAllText($capturePath)).Trim()
        if ($captureText -notmatch '^PRE\s+(\d+)\s+0\s+255\s+0\s+53$') {
            throw "Turbo Pascal OOMADD preflight state was unexpected in session ${sessionIndex}: $captureText"
        }
        if ([int]$Matches[1] -le 255) {
            throw "Turbo Pascal OOMADD preflight did not have enough heap to reserve a controlled sub-255-byte remainder in session ${sessionIndex}: $captureText"
        }
        if (Test-Path -LiteralPath (Join-Path $stageRoot 'OOMRET.OUT') -PathType Leaf) {
            throw "Original AddStat unexpectedly returned after the controlled heap exhaustion in session $sessionIndex."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "OOMADD$sessionIndex.OUT") -Force
    }

    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'OOMADD1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'OOMADD2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal OOMADD sessions did not produce byte-identical state captures.'
    }
    Write-Host "Direct Pascal AddStat OOM preflight (two repeated sessions): $([Text.Encoding]::ASCII.GetString($firstRun).Trim()); both stopped with runtime error 203."
    return
}

if ($StatHeapGrowthOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATGROW.PAS') -Destination (Join-Path $stageRoot 'STATGROW.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the AddStat heap-growth/aliased-template probe.'
    Invoke-DosboxSession 'STATGROW-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'STATGROW-COMPILE' @('TPC.EXE /EBIN /UBIN STATGROW.PAS > STATGROW.LOG')
    $compileLogPath = Join-Path $stageRoot 'STATGROW.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal STATGROW compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "STATGROW-DP-$sessionIndex" @('BIN\STATGROW.EXE')
        $capturePath = Join-Path $stageRoot 'STATGROW.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal STATGROW session $sessionIndex did not write STATGROW.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "STATGROW$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATGROW1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATGROW2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal STATGROW sessions did not produce byte-identical output.'
    }
    $oraclePath = Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-11-e2-06-stat-heap-growth.out'
    $expectedOracleHash = '7C4C0A31D1142314AE16D760D18CE4EC105AA183243BA36FACCC880FCAC8339B'
    $actualOracleHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualOracleHash -cne $expectedOracleHash) {
        throw "Pinned direct-Pascal STATGROW output hash changed: $actualOracleHash"
    }
    $oracleBytes = [IO.File]::ReadAllBytes($oraclePath)
    if ($firstRun.Length -ne $oracleBytes.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($oracleBytes)) {
        throw 'Direct Pascal STATGROW output differs from the pinned oracle capture.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-heap-growth.js' `
            (Join-Path $stageRoot 'STATGROW1.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production AddStat heap-growth comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, production runtime, and D/DP AddStat heap-growth comparison passed.'
    return
}

if ($StatMoveOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATMOVE.PAS') -Destination (Join-Path $stageRoot 'STATMOVE.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused MoveStat tile/color history.'
    Invoke-DosboxSession 'STATMOVE-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'STATMOVE-COMPILE' @('TPC.EXE /EBIN /UBIN STATMOVE.PAS > STATMOVE.LOG')
    $compileLogPath = Join-Path $stageRoot 'STATMOVE.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal STATMOVE compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "STATMOVE-DP-$sessionIndex" @('BIN\STATMOVE.EXE')
        $capturePath = Join-Path $stageRoot 'STATMOVE.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal STATMOVE session $sessionIndex did not write STATMOVE.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "STATMOVE$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATMOVE1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATMOVE2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal STATMOVE sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-move.js' (Join-Path $stageRoot 'STATMOVE1.OUT') (Join-Path $stageRoot 'STATMOVE2.OUT') (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production MoveStat comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat and D/DP stat movement/removal comparison passed.'
    return
}

if ($StatBoardChangeOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATBRD.PAS') -Destination (Join-Path $stageRoot 'STATBRD.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused BoardChange shared-script cleanup/reload history.'
    Invoke-DosboxSession 'STATBRD-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'STATBRD-COMPILE' @('TPC.EXE /EBIN /UBIN STATBRD.PAS > STATBRD.LOG')
    $compileLogPath = Join-Path $stageRoot 'STATBRD.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal STATBRD compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "STATBRD-DP-$sessionIndex" @('BIN\STATBRD.EXE')
        $capturePath = Join-Path $stageRoot 'STATBRD.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal STATBRD session $sessionIndex did not write STATBRD.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "STATBRD$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATBRD1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATBRD2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal STATBRD sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-board-change.js' (Join-Path $stageRoot 'STATBRD1.OUT') (Join-Path $stageRoot 'STATBRD2.OUT') (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardChange shared-script comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat and D/DP BoardChange shared-script cleanup/reload comparison passed.'
    return
}

if ($SelfZeroAliasOnly) {
    Write-Host 'Compiling the original Pascal engine for a controlled self-reference to a nil stat.'
    Invoke-DosboxSession 'SELZERO-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'SELZERO-COMPILE' @('TPC.EXE /B /EBIN /UBIN SELZERO.PAS > SELZERO.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'SELZERO.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\SELZERO.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "SELZERO-DP-$sessionIndex" @('BIN\SELZERO.EXE')
        foreach ($extension in @('OUT', 'BRD')) {
            $capture = Join-Path $stageRoot "SELZERO.$extension"
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                throw "Pascal session $sessionIndex did not write SELZERO.$extension."
            }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "SELZER$sessionIndex.$extension") -Force
        }
    }
    foreach ($extension in @('OUT', 'BRD')) {
        $first = [IO.File]::ReadAllBytes((Join-Path $stageRoot "SELZER1.$extension"))
        $second = [IO.File]::ReadAllBytes((Join-Path $stageRoot "SELZER2.$extension"))
        if ([Convert]::ToBase64String($first) -cne [Convert]::ToBase64String($second)) {
            throw "Fresh Pascal self-alias $extension captures differ."
        }
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-self-zero-alias.js' `
                (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
                (Join-Path $stageRoot "SELZER$sessionIndex.BRD") `
                (Join-Path $stageRoot "SELZER$sessionIndex.OUT")
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal self-nil-alias differential failed in capture $sessionIndex with exit code $LASTEXITCODE." }
        }
    } finally {
        Pop-Location
    }
    Write-Host 'Two fresh direct Pascal self-alias captures and both 19-field production comparisons passed.'
    return
}

if ($SelfNonNullAliasOnly) {
    Write-Host 'Compiling original Pascal for a controlled non-nil DataLen=-1 self-reference.'
    Invoke-DosboxSession 'SELNNIL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'SELNNIL-COMPILE' @('TPC.EXE /B /EBIN /UBIN SELNNIL.PAS > SELNNIL.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'SELNNIL.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\SELNNIL.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "SELNNIL-DP-$sessionIndex" @('BIN\SELNNIL.EXE')
        foreach ($extension in @('OUT', 'BRD')) {
            $capture = Join-Path $stageRoot "SELNNIL.$extension"
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                throw "Pascal session $sessionIndex did not write SELNNIL.$extension."
            }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "SELNNI$sessionIndex.$extension") -Force
        }
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-self-nonnil-alias.js' `
                (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
                (Join-Path $stageRoot "SELNNI$sessionIndex.BRD") `
                (Join-Path $stageRoot "SELNNI$sessionIndex.OUT")
            if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal non-nil self-alias differential failed in capture $sessionIndex with exit code $LASTEXITCODE." }
        }
    } finally {
        Pop-Location
    }
    Write-Host 'Two direct Pascal sessions and production BoardOpen/.BRD editor comparisons passed; numeric DOS pointer bytes were normalized.'
    return
}

if ($ForwardNonNullAliasOnly) {
    Write-Host 'Compiling the original Pascal for a forward alias to a controlled live zero-length stat.'
    Invoke-DosboxSession 'FWDNNIL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'FWDNNIL-COMPILE' @('TPC.EXE /B /EBIN /UBIN FWDNNIL.PAS > FWDNNIL.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'FWDNNIL.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\FWDNNIL.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "FWDNNIL-DP-$sessionIndex" @('BIN\FWDNNIL.EXE')
        foreach ($extension in @('OUT', 'BRD')) {
            $capture = Join-Path $stageRoot "FWDNNIL.$extension"
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                throw "Pascal session $sessionIndex did not write FWDNNIL.$extension."
            }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "FWDNNI$sessionIndex.$extension") -Force
        }
    }
    $firstOut = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'FWDNNI1.OUT'))
    $secondOut = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'FWDNNI2.OUT'))
    if ([Convert]::ToBase64String($firstOut) -cne [Convert]::ToBase64String($secondOut)) {
        throw 'Fresh direct-Pascal forward non-nil alias output captures differ.'
    }
    $normalizedBoards = @()
    foreach ($sessionIndex in 1..2) {
        $bytes = [IO.File]::ReadAllBytes((Join-Path $stageRoot "FWDNNI$sessionIndex.BRD"))
        $offset = 2 + 51
        $cells = 0
        while ($cells -lt 1500) {
            if ($offset + 3 -gt $bytes.Length) { throw 'Truncated FWDNNIL RLE map.' }
            $count = [int]$bytes[$offset]
            if ($count -eq 0) { $count = 256 }
            $cells += $count
            $offset += 3
        }
        if ($cells -ne 1500 -or $offset + 86 + 2 -gt $bytes.Length) { throw 'Malformed FWDNNIL board.' }
        $statCountOffset = $offset + 86
        if ([BitConverter]::ToInt16($bytes, $statCountOffset) -ne 3) { throw 'Expected three FWDNNIL object stats.' }
        $targetPointerOffset = $statCountOffset + 2 + (2 * 33) + 17
        if (($bytes[$targetPointerOffset..($targetPointerOffset + 3)] | Where-Object { $_ -ne 0 }).Count -eq 0) {
            throw 'Pascal BoardClose did not retain the live target pointer word.'
        }
        $normalized = [byte[]]$bytes.Clone()
        [Array]::Clear($normalized, $targetPointerOffset, 4)
        $normalizedBoards += ,$normalized
    }
    if ([Convert]::ToBase64String($normalizedBoards[0]) -cne [Convert]::ToBase64String($normalizedBoards[1])) {
        throw 'Fresh direct-Pascal forward non-nil alias boards differ outside the controlled pointer word.'
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-forward-nonnil-alias.js' `
                (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
                (Join-Path $stageRoot "FWDNNI$sessionIndex.BRD") `
                (Join-Path $stageRoot "FWDNNI$sessionIndex.OUT")
            if ($LASTEXITCODE -ne 0) { throw "Pascal/production forward non-nil alias differential failed in capture $sessionIndex with exit code $LASTEXITCODE." }
        }
    } finally { Pop-Location }
    Write-Host 'Two direct Pascal captures and BoardOpen/.BRD editor comparisons passed after pointer normalization.'
    return
}

if ($ForwardZeroAliasOnly) {
    Write-Host 'Compiling the original Pascal engine for a negative DataLen alias to a previously seeded nil stat.'
    Invoke-DosboxSession 'FWDZERO-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'FWDZERO-COMPILE' @('TPC.EXE /B /EBIN /UBIN FWDZERO.PAS > FWDZERO.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'FWDZERO.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\FWDZERO.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "FWDZERO-DP-$sessionIndex" @('BIN\FWDZERO.EXE')
        foreach ($extension in @('OUT', 'BRD')) {
            $capture = Join-Path $stageRoot "FWDZERO.$extension"
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                throw "Pascal session $sessionIndex did not write FWDZERO.$extension."
            }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "FWDZER$sessionIndex.$extension") -Force
        }
    }
    foreach ($extension in @('OUT', 'BRD')) {
        $first = [IO.File]::ReadAllBytes((Join-Path $stageRoot "FWDZER1.$extension"))
        $second = [IO.File]::ReadAllBytes((Join-Path $stageRoot "FWDZER2.$extension"))
        if ([Convert]::ToBase64String($first) -cne [Convert]::ToBase64String($second)) {
            throw "Fresh Pascal forward-nil-alias $extension captures differ."
        }
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-forward-zero-alias.js' `
                (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
                (Join-Path $stageRoot "FWDZER$sessionIndex.BRD") `
                (Join-Path $stageRoot "FWDZER$sessionIndex.OUT")
            if ($LASTEXITCODE -ne 0) { throw "Pascal/production forward nil-alias differential failed: $LASTEXITCODE." }
        }
    } finally { Pop-Location }
    Write-Host 'Focused direct Pascal repeat, production guard, .BRD import, and forward nil-alias differential passed.'
    return
}

if ($NegativeNonNullAliasOnly) {
    Write-Host 'Compiling the original Pascal engine for the non-nil zero-length alias chain.'
    Invoke-DosboxSession 'NNEGZERO-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'NNEGZERO-COMPILE' @('TPC.EXE /B /EBIN /UBIN NNEGZERO.PAS > NNEGZERO.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'NNEGZERO.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\NNEGZERO.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "NNEGZERO-DP-$sessionIndex" @('BIN\NNEGZERO.EXE')
        foreach ($name in @('NNEGZERO.OUT', 'NNEGZERO.BRD', 'NNEGCAN.BRD')) {
            $capture = Join-Path $stageRoot $name
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) { throw "Pascal session $sessionIndex did not write $name." }
            $copyName = if ($name -eq 'NNEGCAN.BRD') { "NNEGCAN$sessionIndex.BRD" } else { "NNEGZER$sessionIndex.$([IO.Path]::GetExtension($name).TrimStart('.'))" }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot $copyName) -Force
        }
    }
    $first = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'NNEGZER1.OUT'))
    $second = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'NNEGZER2.OUT'))
    if ([Convert]::ToBase64String($first) -cne [Convert]::ToBase64String($second)) {
        throw 'Fresh Pascal non-nil alias state captures differ.'
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        foreach ($sessionIndex in 1..2) {
            & node 'tools/pascal-compat/compare-negative-nonnull-alias.js' `
                (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
                (Join-Path $stageRoot "NNEGZER$sessionIndex.BRD") `
                (Join-Path $stageRoot "NNEGZER$sessionIndex.OUT") `
                (Join-Path $stageRoot "NNEGCAN$sessionIndex.BRD")
            if ($LASTEXITCODE -ne 0) { throw "Pascal/production non-nil alias differential failed: $LASTEXITCODE." }
        }
    } finally { Pop-Location }
    Write-Host 'Focused direct Pascal repeat and non-nil zero-length alias differential passed.'
    return
}

if ($NegativeZeroAliasOnly) {
    Write-Host 'Compiling the original Pascal engine for the negative-to-zero DataLen alias chain.'
    Invoke-DosboxSession 'ZNEGZERO-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ENGINE.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation failed. See $stageRoot\ENGINE.LOG."
    }
    Invoke-DosboxSession 'ZNEGZERO-COMPILE' @('TPC.EXE /B /EBIN /UBIN ZNEGZERO.PAS > ZNEGZERO.LOG')
    if ([IO.File]::ReadAllText((Join-Path $stageRoot 'ZNEGZERO.LOG')) -match 'Error\s+\d+:') {
        throw "Turbo Pascal probe compilation failed. See $stageRoot\ZNEGZERO.LOG."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "ZNEGZERO-DP-$sessionIndex" @('BIN\ZNEGZERO.EXE')
        foreach ($extension in @('OUT', 'BRD')) {
            $capture = Join-Path $stageRoot "ZNEGZERO.$extension"
            if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                throw "Pascal session $sessionIndex did not write ZNEGZERO.$extension."
            }
            Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "ZNEGZER$sessionIndex.$extension") -Force
        }
    }
    foreach ($extension in @('OUT', 'BRD')) {
        $first = [IO.File]::ReadAllBytes((Join-Path $stageRoot "ZNEGZER1.$extension"))
        $second = [IO.File]::ReadAllBytes((Join-Path $stageRoot "ZNEGZER2.$extension"))
        if ([Convert]::ToBase64String($first) -cne [Convert]::ToBase64String($second)) {
            throw "Fresh Pascal negative-to-zero alias $extension captures differ."
        }
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed: $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-negative-zero-alias.js' `
            (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
            (Join-Path $stageRoot 'ZNEGZER1.BRD') (Join-Path $stageRoot 'ZNEGZER1.OUT')
        if ($LASTEXITCODE -ne 0) { throw "Pascal/production negative-to-zero alias differential failed: $LASTEXITCODE." }
    } finally { Pop-Location }
    Write-Host 'Focused direct Pascal repeat and negative-to-zero alias differential passed.'
    return
}

if ($BoardZeroAliasOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ZCLSALI.PAS') -Destination (Join-Path $stageRoot 'ZCLSALI.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused zero-length BoardClose/BoardOpen/BoardChange alias trace.'
    Invoke-DosboxSession 'ZCLSALI-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'ZCLSALI-COMPILE' @('TPC.EXE /B /EBIN /UBIN ZCLSALI.PAS > ZCLSALI.LOG')
    $compileLogPath = Join-Path $stageRoot 'ZCLSALI.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal ZCLSALI compilation reported an error. See $compileLogPath."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "ZCLSALI-DP-$sessionIndex" @('BIN\ZCLSALI.EXE')
        $capturePath = Join-Path $stageRoot 'ZCLSALI.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal ZCLSALI session $sessionIndex did not write ZCLSALI.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "ZCLSALI$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ZCLSALI1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'ZCLSALI2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal ZCLSALI sessions did not produce byte-identical output.'
    }
    Push-Location $repoRoot
    try {
        & powershell -NoProfile -ExecutionPolicy Bypass -File 'tools/serializer-compat/verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Serializer verification failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-pascal-zero-close-alias.js' $stageRoot (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'ZCLSALI1.OUT')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal zero-length BoardClose/BoardOpen alias differential failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat and zero-length BoardClose/BoardOpen/BoardChange differential passed.'
    return
}

if ($BoardPrepareOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATPREP.PAS') -Destination (Join-Path $stageRoot 'STATPREP.PAS')
    Write-Host 'Compiling the reconstructed Pascal engine for the focused BoardPrepareTileForPlacement behavior matrix.'
    Invoke-DosboxSession 'STATPREP-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Invoke-DosboxSession 'STATPREP-COMPILE' @('TPC.EXE /EBIN /UBIN STATPREP.PAS > STATPREP.LOG')
    $compileLogPath = Join-Path $stageRoot 'STATPREP.LOG'
    if ([IO.File]::ReadAllText($compileLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal STATPREP compilation reported an error. See $compileLogPath."
    }

    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "STATPREP-DP-$sessionIndex" @('BIN\STATPREP.EXE')
        $capturePath = Join-Path $stageRoot 'STATPREP.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal STATPREP session $sessionIndex did not write STATPREP.OUT."
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "STATPREP$sessionIndex.OUT") -Force
    }
    $firstRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATPREP1.OUT'))
    $secondRun = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'STATPREP2.OUT'))
    if ($firstRun.Length -ne $secondRun.Length -or
        [Convert]::ToBase64String($firstRun) -cne [Convert]::ToBase64String($secondRun)) {
        throw 'Fresh direct Pascal STATPREP sessions did not produce byte-identical output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-stat-prepare.js' (Join-Path $stageRoot 'STATPREP1.OUT') (Join-Path $stageRoot 'STATPREP2.OUT') (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardPrepareTileForPlacement comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused direct Pascal repeat, runtime, and D/DP BoardPrepareTileForPlacement comparison passed.'
    return
}

if ($TransitionCellsOnly) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TRNDRAW.PAS') -Destination (Join-Path $stageRoot 'TRNDRAW.PAS')
    Write-Host 'Compiling and running the direct Turbo Pascal transition cell event probe.'
    Invoke-DosboxSession 'TRNDRAW-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TRNDRAW.PAS > TRNDRAW.LOG'
    ) 'max'
    $compileLog = Join-Path $stageRoot 'TRNDRAW.LOG'
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'TRNDRAW.EXE') -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal transition cell probe compilation failed. See $compileLog."
    }
    Invoke-DosboxSession 'TRNDRAW-RUN-A' @('BIN\TRNDRAW.EXE') 'max'
    $probeOutput = Join-Path $stageRoot 'TRNDRAW.OUT'
    if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
        throw "Direct Turbo Pascal transition cell probe did not write TRNDRAW.OUT. See $stageRoot\TRNDRAW-RUN-A.LOG."
    }
    $firstCapture = [IO.File]::ReadAllBytes($probeOutput)
    Invoke-DosboxSession 'TRNDRAW-RUN-B' @('BIN\TRNDRAW.EXE') 'max'
    $secondCapture = [IO.File]::ReadAllBytes($probeOutput)
    if ([Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($secondCapture)) {
        throw 'Direct Turbo Pascal transition cell capture differed across two fresh DOSBox-X sessions.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-transition-cells.js' $probeOutput `
            (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production transition cell comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Transition fill and board-change cells matched direct Turbo Pascal output and production D/DP.'
    return
}

if ($BoardTileOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine units for the focused BoardDrawTile probe.'
    Invoke-DosboxSession 'BOARDTILE-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TILEOUT.PAS') -Destination (Join-Path $stageRoot 'TILEOUT.PAS')
    Invoke-DosboxSession 'BOARDTILE-COMPILE' @(
        'TPC.EXE /B /EBIN /UBIN /ISRC /USRC TILEOUT.PAS > TILEOUT.LOG'
    ) 'max'
    $compileLog = Join-Path $stageRoot 'TILEOUT.LOG'
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'TILEOUT.EXE') -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BoardDrawTile probe compilation failed. See $compileLog."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BOARDTILE-RUN-$sessionIndex" @('BIN\TILEOUT.EXE') 'max' -TimeoutMs 120000
        $probeOutput = Join-Path $stageRoot 'TILEOUT.OUT'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Turbo Pascal BoardDrawTile session $sessionIndex did not write TILEOUT.OUT."
        }
        Copy-Item -LiteralPath $probeOutput -Destination (Join-Path $stageRoot "TILEOUT$sessionIndex.OUT") -Force
    }
    $firstCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'TILEOUT1.OUT'))
    $secondCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'TILEOUT2.OUT'))
    if ($firstCapture.Length -ne $secondCapture.Length -or
        [Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($secondCapture)) {
        throw 'Direct Pascal BoardDrawTile capture differed across two fresh DOSBox-X sessions.'
    }
    $oraclePath = Join-Path $PSScriptRoot 'oracle-outputs\TILEOUT.OUT'
    $oracleHash = '32EE13151520FD6B73A3517F433B8A3FD393F7397B734643D0129D9E11F029E0'
    if (-not (Test-Path -LiteralPath $oraclePath -PathType Leaf)) {
        throw "Pinned direct-Pascal BoardDrawTile output is missing: $oraclePath"
    }
    $actualOracleHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $oraclePath).Hash
    if ($actualOracleHash -cne $oracleHash) {
        throw "Pinned direct-Pascal BoardDrawTile output hash changed: $actualOracleHash"
    }
    $pinnedCapture = [IO.File]::ReadAllBytes($oraclePath)
    if ($pinnedCapture.Length -ne $firstCapture.Length -or
        [Convert]::ToBase64String($pinnedCapture) -cne [Convert]::ToBase64String($firstCapture)) {
        throw 'Fresh direct Pascal BoardDrawTile capture differed from the pinned oracle output.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-board-tile-output.js' `
            (Join-Path $stageRoot 'TILEOUT1.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardDrawTile comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'All 94,841 direct Pascal BoardDrawTile cases repeated and matched production D/DP.'
    return
}

if ($BoardBorderOnly) {
    Write-Host 'Compiling the reconstructed Pascal engine units for the focused BoardDrawBorder probe.'
    Invoke-DosboxSession 'BOARDBORDER-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
    $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
    if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
        throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BORDRPR.PAS') -Destination (Join-Path $stageRoot 'BORDRPR.PAS')
    Invoke-DosboxSession 'BOARDBORDER-COMPILE' @(
        'TPC.EXE /B /EBIN /UBIN /ISRC /USRC BORDRPR.PAS > BORDRPR.LOG'
    ) 'max'
    $compileLog = Join-Path $stageRoot 'BORDRPR.LOG'
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'BORDRPR.EXE') -PathType Leaf) -or
        [IO.File]::ReadAllText($compileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal BoardDrawBorder probe compilation failed. See $compileLog."
    }
    foreach ($sessionIndex in 1..2) {
        Invoke-DosboxSession "BOARDBORDER-RUN-$sessionIndex" @('BIN\BORDRPR.EXE') 'max'
        $probeOutput = Join-Path $stageRoot 'BORDRPR.OUT'
        if (-not (Test-Path -LiteralPath $probeOutput -PathType Leaf)) {
            throw "Direct Turbo Pascal BoardDrawBorder session $sessionIndex did not write BORDRPR.OUT."
        }
        Copy-Item -LiteralPath $probeOutput -Destination (Join-Path $stageRoot "BORDRPR$sessionIndex.OUT") -Force
    }
    $firstCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BORDRPR1.OUT'))
    $secondCapture = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'BORDRPR2.OUT'))
    if ($firstCapture.Length -ne $secondCapture.Length -or
        [Convert]::ToBase64String($firstCapture) -cne [Convert]::ToBase64String($secondCapture)) {
        throw 'Direct Pascal BoardDrawBorder capture differed across two fresh DOSBox-X sessions.'
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-board-border-output.js' `
            (Join-Path $stageRoot 'BORDRPR1.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardDrawBorder comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'All 680 ordered direct Pascal BoardDrawBorder events repeated and matched production D/DP.'
    return
}

if ($ScrollTickOnly) {
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SCROLLTK.PAS') -Destination (Join-Path $stageRoot 'SCROLLTK.PAS')
	Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SCRLCEL.PAS') -Destination (Join-Path $stageRoot 'SCRLCEL.PAS')
	Write-Host 'Compiling the reconstructed Pascal engine units for the focused Scroll tick cell probe.'
	Invoke-DosboxSession 'SCROLL-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
	$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
	if ([IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
		throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
	}
	Write-Host 'Compiling the unchanged Scroll state probe and isolated direct cell-output probe.'
	Invoke-DosboxSession 'SCROLL-COMPILE' @(
		'TPC.EXE /B /EBIN /UBIN SCROLLTK.PAS > SCROLTK.LOG',
		'TPC.EXE /B /EBIN /UBIN SCRLCEL.PAS > SCRLCEL.LOG'
	) 'max'
	foreach ($compileName in @('SCROLTK.LOG', 'SCRLCEL.LOG')) {
		$compilePath = Join-Path $stageRoot $compileName
		if (-not (Test-Path -LiteralPath $compilePath -PathType Leaf) -or
		    [IO.File]::ReadAllText($compilePath) -match 'Error\s+\d+:') {
			throw "Turbo Pascal Scroll probe compilation failed. See $compilePath."
		}
	}
	Write-Host 'Running the unchanged direct Pascal Scroll color-transition probe.'
	Invoke-DosboxSession 'SCROLL-STATE' @('BIN\SCROLLTK.EXE') '5000'
	$scrollStateOutput = Join-Path $stageRoot 'SCROLLTK.OUT'
	$scrollStateFirstOutput = Join-Path $stageRoot 'SCROLLTK-BASE.OUT'
	if (-not (Test-Path -LiteralPath $scrollStateOutput -PathType Leaf)) {
		throw "Direct Pascal Scroll state probe did not write SCROLLTK.OUT. See $stageRoot\SCROLL-STATE.LOG."
	}
	Copy-Item -LiteralPath $scrollStateOutput -Destination $scrollStateFirstOutput
	$baselineScrollState = [IO.File]::ReadAllBytes($scrollStateFirstOutput)
	$scrollCellOutput = Join-Path $stageRoot 'SCRLCE.OUT'
	$scrollCellFirstOutput = Join-Path $stageRoot 'SCRLCE-FIRST.OUT'
	$scrollCellCaptures = [Collections.Generic.List[byte[]]]::new()
	foreach ($runName in @('SCROLL-CELL-A', 'SCROLL-CELL-B')) {
		foreach ($outputPath in @($scrollStateOutput, $scrollCellOutput)) {
			if (Test-Path -LiteralPath $outputPath -PathType Leaf) {
				Remove-Item -LiteralPath $outputPath -Force
			}
		}
		Invoke-DosboxSession $runName @('BIN\SCRLCEL.EXE') '5000'
		foreach ($outputName in @('SCROLLTK.OUT', 'SCRLCE.OUT')) {
			if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
				throw "Direct Pascal Scroll cell session $runName did not write $outputName. See $stageRoot\$runName.LOG."
			}
		}
		$sessionState = [IO.File]::ReadAllBytes($scrollStateOutput)
		if ([Convert]::ToBase64String($sessionState) -cne [Convert]::ToBase64String($baselineScrollState)) {
			throw "The isolated Scroll cell capture changed SCROLLTK.OUT versus the unchanged baseline in $runName."
		}
		$scrollCellCaptures.Add([IO.File]::ReadAllBytes($scrollCellOutput))
		if ($runName -eq 'SCROLL-CELL-A') {
			Copy-Item -LiteralPath $scrollCellOutput -Destination $scrollCellFirstOutput
		}
	}
	if ([Convert]::ToBase64String($scrollCellCaptures[0]) -cne [Convert]::ToBase64String($scrollCellCaptures[1])) {
		throw 'Direct Pascal Scroll cell captures differ across two fresh DOSBox-X sessions.'
	}
	$scrollCellHash = (Get-FileHash -LiteralPath $scrollCellFirstOutput -Algorithm SHA256).Hash
	Write-Host "All 256 direct Scroll cell routes repeated byte-for-byte (SHA-256 $scrollCellHash); the cell-only probe preserved the legacy state output exactly."

	Push-Location $repoRoot
	try {
		& '.\tools\runtime-compat\verify.ps1'
		if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-scroll-tick.js' `
			$scrollStateFirstOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Scroll tick state comparison failed with exit code $LASTEXITCODE." }
		& node 'tools/pascal-compat/compare-scroll-tick-cells.js' `
			$scrollCellFirstOutput `
			(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
		if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Scroll tick cell comparison failed with exit code $LASTEXITCODE." }
	} finally {
		Pop-Location
	}
	Write-Host 'Focused Scroll tick state and ordered cell-write comparisons passed.'
	return
}

if ($ScrollTouchOnly) {
    Set-ScrollPascalUnitHooks
    Write-Host 'Compiling and running the focused direct Turbo Pascal Scroll text-window probe.'
    Invoke-DosboxSession 'SCROLLTH-ONLY' @(
        'TPC.EXE /B /EBIN /ISRC /USRC SCROLLTH.PAS > SCROLLTH.LOG',
        'BIN\SCROLLTH.EXE'
    ) '3000'

    foreach ($outputName in @('SCROLLTH.OUT', 'SCROLLCE.OUT', 'SCROLLSC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused Scroll probe did not write $outputName. See $stageRoot\SCROLLTH-ONLY.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-scroll-touch.js' `
            (Join-Path $stageRoot 'SCROLLTH.OUT') `
            (Join-Path $stageRoot 'SCROLLCE.OUT') `
            (Join-Path $stageRoot 'SCROLLSC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Scroll touch comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused Scroll direct Pascal, runtime, and D/DP comparison passed.'
    return
}

if ($TextWindowLineBranchesOnly) {
    Set-ScrollPascalUnitHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WNLINE.PAS') -Destination (Join-Path $stageRoot 'WNLINE.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal text-window line-branch probe.'
    Invoke-DosboxSession 'WNLINE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WNLINE.PAS > WNLINE.LOG',
        'BIN\WNLINE.EXE'
    ) '3000'

    foreach ($outputName in @('WNLINE.OUT', 'WNLICE.OUT', 'WNLISC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window line-branch probe did not write $outputName. See $stageRoot\WNLINE.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-line.js' `
            (Join-Path $stageRoot 'WNLINE.OUT') `
            (Join-Path $stageRoot 'WNLICE.OUT') `
            (Join-Path $stageRoot 'WNLISC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_append.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window line-branch comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window line-branch direct Pascal and D/DP comparison passed.'
    return
}

if ($TextWindowOpenOnly) {
    Set-ScrollPascalUnitHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WNOPEN.PAS') -Destination (Join-Path $stageRoot 'WNOPEN.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal text-window open probe.'
    Invoke-DosboxSession 'WNOPEN' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WNOPEN.PAS > WNOPEN.LOG',
        'BIN\WNOPEN.EXE'
    ) '3000'

    foreach ($outputName in @('WNOPEN.OUT', 'WNOPECE.OUT', 'WNOPESC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window open probe did not write $outputName. See $stageRoot\WNOPEN.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-open.js' `
            (Join-Path $stageRoot 'WNOPEN.OUT') `
            (Join-Path $stageRoot 'WNOPECE.OUT') `
            (Join-Path $stageRoot 'WNOPESC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_close.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window open comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window open animation direct Pascal and D/DP comparison passed.'
    return
}

if ($TextWindowCloseOnly) {
    Set-ScrollPascalUnitHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WNCLOSE.PAS') -Destination (Join-Path $stageRoot 'WNCLOSE.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal text-window close/restore probe.'
    Invoke-DosboxSession 'WNCLOSE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WNCLOSE.PAS > WNCLOSE.LOG',
        'BIN\WNCLOSE.EXE'
    ) '3000'

    foreach ($outputName in @('WNCLOSE.OUT', 'WNCLOCE.OUT', 'WNCLOOP.OUT', 'WNCLOSC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window close probe did not write $outputName. See $stageRoot\WNCLOSE.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-close.js' `
            (Join-Path $stageRoot 'WNCLOSE.OUT') `
            (Join-Path $stageRoot 'WNCLOCE.OUT') `
            (Join-Path $stageRoot 'WNCLOOP.OUT') `
            (Join-Path $stageRoot 'WNCLOSC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_close.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window close comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window close/restore direct Pascal and D/DP comparison passed.'
    return
}

if ($TextWindowAppendOnly) {
    Set-ScrollPascalUnitHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WNAPPEND.PAS') -Destination (Join-Path $stageRoot 'WNAPPEND.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal text-window append probe.'
    Invoke-DosboxSession 'WNAPPEND' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WNAPPEND.PAS > WNAPPEND.LOG',
        'BIN\WNAPPEND.EXE'
    ) '3000'

    foreach ($outputName in @('APPEND.OUT', 'APPENDCE.OUT', 'APPENDSC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window append probe did not write $outputName. See $stageRoot\WNAPPEND.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-append.js' `
            (Join-Path $stageRoot 'APPEND.OUT') `
            (Join-Path $stageRoot 'APPENDCE.OUT') `
            (Join-Path $stageRoot 'APPENDSC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_append.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window append comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window append direct Pascal and D/DP comparison passed.'
    return
}

if ($TextWindowLabelOnly) {
    Set-TextWindowLabelPascalHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WINLABEL.PAS') -Destination (Join-Path $stageRoot 'WINLABEL.PAS')
    Write-Host 'Compiling and running the focused direct Turbo Pascal text-window label probe.'
    Invoke-DosboxSession 'WINLABEL-ONLY' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WINLABEL.PAS > WINLABEL.LOG',
        'BIN\WINLABEL.EXE'
    ) '3000'

    foreach ($outputName in @('WINLAB.OUT', 'WINLABCE.OUT', 'WINLABSC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window label probe did not write $outputName. See $stageRoot\WINLABEL-ONLY.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-label.js' `
            (Join-Path $stageRoot 'WINLAB.OUT') `
            (Join-Path $stageRoot 'WINLABCE.OUT') `
            (Join-Path $stageRoot 'WINLABSC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_label.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window label comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window label direct Pascal and D/DP comparison passed.'
    return
}

if ($TextWindowModalOnly) {
    Set-TextWindowModalPascalHooks
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'WNMODAL.PAS') -Destination (Join-Path $stageRoot 'WNMODAL.PAS')
    Write-Host 'Compiling and running the focused original Pascal text-window modal caller probe.'
    Invoke-DosboxSession 'WNMODAL' @(
        'TPC.EXE /B /EBIN /ISRC /USRC WNMODAL.PAS > WNMODAL.LOG',
        'BIN\WNMODAL.EXE'
    ) '3000'

    foreach ($outputName in @('MODAL.OUT', 'MODALCE.OUT', 'MODALSC.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $outputName) -PathType Leaf)) {
            throw "Focused text-window modal probe did not write $outputName. See $stageRoot\WNMODAL.LOG."
        }
    }

    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-window-modal.js' `
            (Join-Path $stageRoot 'MODAL.OUT') `
            (Join-Path $stageRoot 'MODALCE.OUT') `
            (Join-Path $stageRoot 'MODALSC.OUT') `
            (Join-Path $repoRoot 'build\runtime-compatibility\window_close.wasm')
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production text-window modal comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Focused text-window modal caller direct Pascal and D/DP comparison passed.'
    return
}

$stagedGamePath = Join-Path $stageSource 'GAME.PAS'
$stagedGame = [IO.File]::ReadAllText($stagedGamePath)
$gameImplementationAnchor = 'implementation'
$gameImplementationIndex = $stagedGame.IndexOf($gameImplementationAnchor, [StringComparison]::Ordinal)
if ($gameImplementationIndex -lt 0) { throw 'Could not locate the Game unit implementation for zero-speed loop instrumentation.' }
$gameProbeDeclarations = @"
const
	GameLoopProbeCellWriteCapacity = 8192;
type
	TGameLoopProbeCellWriteEvent = packed record
		X, Y, Color, Character: byte;
	end;
	TGameLoopProbeCellWriteEventArray = array[1..GameLoopProbeCellWriteCapacity] of TGameLoopProbeCellWriteEvent;
	PGameLoopProbeCellWriteEventArray = ^TGameLoopProbeCellWriteEventArray;
var
	GameLoopProbeStopAfter, GameLoopProbeCycles, GameLoopProbeStartTick: integer;
	GameLoopProbeTransitionCount, GameLoopProbeLastBoard, GameLoopProbeLastState: integer;
	GameLoopProbeEnabled, GameLoopProbeSeedPauseBlink, GameLoopProbeCycleClockEnabled: boolean;
	GameLoopProbeLastPaused, GameLoopProbeCycleCompleted: boolean;
	GameLoopProbeCaptureNextBoardChange: boolean;
	GameLoopProbeTitleLifecycleEnabled, GameLoopProbeTitleLifecyclePlayerReturned: boolean;
	GameLoopProbeTitleAbortEnabled: boolean;
	GameLoopProbeTitleRestoreEnabled, GameLoopProbeTitleRestoreFailureEnabled: boolean;
	GameLoopProbeTitleRestoreEmptyEnabled: boolean;
	GameLoopProbeTitleRestoreCancelOnceEnabled, GameLoopProbeTitleRestoreCancelled: boolean;
	GameLoopProbeTitleWorldSelectEnabled: boolean;
	GameLoopProbeCellCaptureEnabled, GameLoopProbeCellWriteOverflow: boolean;
	GameLoopProbeCellWriteCount: longint;
	GameLoopProbeCellWriteEvents: PGameLoopProbeCellWriteEventArray;
	procedure GameLoopProbeCapture(checkpointKind: char; checkpointId: integer);

"@
$stagedGame = $stagedGame.Insert($gameImplementationIndex, $gameProbeDeclarations)
$aboutScreenCallAnchor = "TextWindowDisplayFile('ABOUT.HLP', 'About ZZT...');"
if ([regex]::Matches($stagedGame, [regex]::Escape($aboutScreenCallAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the startup About screen call for the title lifecycle probe.'
}
$stagedGame = $stagedGame.Replace($aboutScreenCallAnchor,
    'if not GameLoopProbeTitleLifecycleEnabled then ' + $aboutScreenCallAnchor)
$probeUsesAnchor = 'uses Dos, Crt, Video, Sounds, Input, Elements, Editor, Oop;'
$probeUsesIndex = $stagedGame.IndexOf($probeUsesAnchor, [StringComparison]::Ordinal)
if ($probeUsesIndex -lt 0) { throw 'Could not locate the staged Game implementation uses clause for integrated checkpoint instrumentation.' }
$probeWriter = @'

procedure GameLoopProbeCapture(checkpointKind: char; checkpointId: integer);
	var
		output: text;
		ix, iy, statId, aliasId, scriptByteIndex, liveStatCount, totalScriptBytes: integer;
		checkpointFieldCount: integer;
		scriptSegment, scriptOffset: word;
		scriptPointer: pointer;
		scriptByte: byte;
		scriptIsFirst: boolean;
	begin
		liveStatCount := Board.StatCount + 1;
		totalScriptBytes := 0;
		for statId := 0 to Board.StatCount do begin
			scriptIsFirst := (Board.Stats[statId].Data <> nil) and
				(Board.Stats[statId].DataLen > 0);
			if scriptIsFirst then begin
				for aliasId := 0 to statId - 1 do
					if (Board.Stats[aliasId].Data = Board.Stats[statId].Data) and
						(Board.Stats[aliasId].DataLen > 0) then
						scriptIsFirst := false;
				if scriptIsFirst then
					totalScriptBytes := totalScriptBytes +
						Board.Stats[statId].DataLen;
			end;
		end;
		checkpointFieldCount := 13 + (14 * liveStatCount) + 11 +
			((BOARD_WIDTH + 2) * (BOARD_HEIGHT + 2) * 2) + 2 +
			(liveStatCount * liveStatCount) + totalScriptBytes + 8 + Length(SoundBuffer) + 2;
		Assign(output, 'INTEGPR.OUT');
		Append(output);
		Write(output, checkpointKind, ' ', checkpointId, ' ', checkpointFieldCount, ' ',
			World.Info.Ammo, ' ', World.Info.Gems, ' ', World.Info.Health,
			' ', World.Info.CurrentBoard, ' ', World.Info.Torches, ' ', World.Info.TorchTicks,
			' ', World.Info.EnergizerTicks, ' ', World.Info.Score,
			' ', World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec,
			' ', Ord(World.Info.IsSave), ' ', Board.StatCount, ' ');
		if GameStateElement = E_PLAYER then
			Write(output, 1, ' ')
		else if GameStateElement = E_MONITOR then
			Write(output, 2, ' ')
		else
			Write(output, 0, ' ');
		for statId := 0 to Board.StatCount do begin
			with Board.Stats[statId] do begin
				Write(output, X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
					' ', P1, ' ', P2, ' ', P3, ' ', Follower, ' ', Leader,
					' ', Under.Element, ' ', Under.Color, ' ', DataPos, ' ', DataLen, ' ');
			end;
		end;
		Write(output, CurrentTick, ' ', CurrentStatTicked, ' ', TickSpeed,
			' ', TickTimeDuration, ' ', TickTimeCounter, ' ', Ord(GamePaused),
			' ', Ord(GamePlayExitRequested), ' ', InputDeltaX, ' ', InputDeltaY,
			' ', Ord(InputKeyPressed), ' ', Length(InputProbeGetKeyBuffer), ' ');
		for ix := 0 to BOARD_WIDTH + 1 do
			for iy := 0 to BOARD_HEIGHT + 1 do
				Write(output, Board.Tiles[ix][iy].Element, ' ', Board.Tiles[ix][iy].Color, ' ');
		Write(output, (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF), ' ');
		for statId := 0 to Board.StatCount do
			for aliasId := 0 to Board.StatCount do
				Write(output, Ord(Board.Stats[statId].Data = Board.Stats[aliasId].Data), ' ');
		for statId := 0 to Board.StatCount do begin
			scriptIsFirst := (Board.Stats[statId].Data <> nil) and
				(Board.Stats[statId].DataLen > 0);
			if scriptIsFirst then begin
				for aliasId := 0 to statId - 1 do
					if (Board.Stats[aliasId].Data = Board.Stats[statId].Data) and
						(Board.Stats[aliasId].DataLen > 0) then
						scriptIsFirst := false;
			end;
			if scriptIsFirst then begin
				scriptSegment := Seg(Board.Stats[statId].Data^);
				scriptOffset := Ofs(Board.Stats[statId].Data^);
				for scriptByteIndex := 0 to Board.Stats[statId].DataLen - 1 do begin
					scriptPointer := Ptr(scriptSegment, scriptOffset + scriptByteIndex);
					Move(scriptPointer^, scriptByte, 1);
					Write(output, scriptByte, ' ');
				end;
			end;
		end;
		Write(output, SoundCurrentPriority, ' ', SoundBufferPos, ' ', Length(SoundBuffer),
			' ', Ord(SoundIsPlaying), ' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing),
			' ', SoundDurationCounter, ' ', SoundDurationMultiplier, ' ');
		for scriptByteIndex := 1 to Length(SoundBuffer) do
			Write(output, Ord(SoundBuffer[scriptByteIndex]), ' ');
		Write(output, GameLoopProbeCellWriteCount, ' ', Ord(GameLoopProbeCellWriteOverflow), ' ');
		WriteLn(output);
		Close(output);
	end;
'@
$probeWriterInsertIndex = $probeUsesIndex + $probeUsesAnchor.Length
$stagedGame = $stagedGame.Insert($probeWriterInsertIndex, $probeWriter)
$boardChangeStart = $stagedGame.LastIndexOf('procedure BoardChange(boardId: integer);', [StringComparison]::Ordinal)
$boardCreateStart = $stagedGame.IndexOf('procedure BoardCreate;', $boardChangeStart, [StringComparison]::Ordinal)
if ($boardChangeStart -lt 0 -or $boardCreateStart -lt 0) { throw 'Could not isolate BoardChange for integrated board-transition capture.' }
$boardChangeBlock = $stagedGame.Substring($boardChangeStart, $boardCreateStart - $boardChangeStart)
$boardOpenAnchor = 'BoardOpen(boardId);'
if ([regex]::Matches($boardChangeBlock, [regex]::Escape($boardOpenAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate BoardOpen inside BoardChange for integrated transition capture.'
}
$boardChangeCapture = @'
if GameLoopProbeEnabled and GameLoopProbeCaptureNextBoardChange then begin
	GameLoopProbeCaptureNextBoardChange := false;
	GameLoopProbeLastBoard := World.Info.CurrentBoard;
	GameLoopProbeTransitionCount := GameLoopProbeTransitionCount + 1;
	GameLoopProbeCapture('T', GameLoopProbeTransitionCount);
end;
'@
$boardChangeBlock = $boardChangeBlock.Replace($boardOpenAnchor, $boardOpenAnchor + "`r`n`t" + $boardChangeCapture.Trim())
$stagedGame = $stagedGame.Substring(0, $boardChangeStart) + $boardChangeBlock + $stagedGame.Substring($boardCreateStart)
$gamePlayLoopStart = $stagedGame.LastIndexOf('procedure GamePlayLoop(boardChanged: boolean);', [StringComparison]::Ordinal)
$gameTitleLoopStart = $stagedGame.IndexOf('procedure GameTitleLoop;', $gamePlayLoopStart, [StringComparison]::Ordinal)
if ($gamePlayLoopStart -lt 0 -or $gameTitleLoopStart -lt 0) { throw 'Could not isolate GamePlayLoop for zero-speed instrumentation.' }
$gamePlayLoop = $stagedGame.Substring($gamePlayLoopStart, $gameTitleLoopStart - $gamePlayLoopStart)
$highScoreCaptureAnchor = 'HighScoresAdd(World.Info.Score);'
if ([regex]::Matches($gamePlayLoop, [regex]::Escape($highScoreCaptureAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the GamePlayLoop high-score insertion call for F10 presentation capture filtering.'
}
$highScoreCaptureHook = "if GameLoopProbeEnabled and (World.Info.Name = 'F10ROOM') then GameLoopProbeCellCaptureEnabled := false;`r`n`t`t`t`tHighScoresAdd(World.Info.Score);"
$gamePlayLoop = $gamePlayLoop.Replace($highScoreCaptureAnchor, $highScoreCaptureHook)
$startTickAnchor = 'CurrentTick := Random(100);'
$startTickIndex = $gamePlayLoop.IndexOf($startTickAnchor, [StringComparison]::Ordinal)
if ($startTickIndex -lt 0) { throw 'Could not locate GamePlayLoop tick initialization for the zero-speed probe.' }
$startStatAnchor = 'CurrentStatTicked := Board.StatCount + 1;'
$startStatIndex = $gamePlayLoop.IndexOf($startStatAnchor, $startTickIndex + $startTickAnchor.Length, [StringComparison]::Ordinal)
if ($startStatIndex -lt 0) { throw 'Could not locate GamePlayLoop stat initialization for the integrated snapshot.' }
$startStatEnd = $startStatIndex + $startStatAnchor.Length
# GAME.PAS leaves pauseBlink uninitialized. Only F05 opts into a controlled staging seed, matching LibZoo's zero-initialized pause blink state without changing earlier replay traces.
$gamePlayLoop = $gamePlayLoop.Substring(0, $startStatEnd) + "`r`n`t`tGameLoopProbeStartTick := CurrentTick;`r`n`t`tGameLoopProbeCycles := 0;`r`n`t`tGameLoopProbeTransitionCount := 0;`r`n`t`tGameLoopProbeCycleCompleted := false;`r`n`t`tif GameLoopProbeEnabled then begin`r`n`t`t`tif GameLoopProbeSeedPauseBlink then pauseBlink := false;`r`n`t`t`tGameLoopProbeCapture('S', 0);`r`n`t`t`tGameLoopProbeLastBoard := World.Info.CurrentBoard;`r`n`t`t`tGameLoopProbeLastState := GameStateElement;`r`n`t`t`tGameLoopProbeLastPaused := GamePaused;`r`n`t`t`tGameLoopProbeCellCaptureEnabled := true;`r`n`t`tend;" + $gamePlayLoop.Substring($startStatEnd)
$titleLifecycleStartAnchor = "GameLoopProbeCapture('S', 0);"
if ([regex]::Matches($gamePlayLoop, [regex]::Escape($titleLifecycleStartAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate GamePlayLoop start capture for title lifecycle checkpoints.'
}
$titleLifecycleStartProbe = @'
if GameLoopProbeTitleLifecycleEnabled then begin
	if GameStateElement = E_PLAYER then begin
		GameLoopProbeCapture('P', 0);
		if GameLoopProbeTitleAbortEnabled then begin
			GameLoopProbeStopAfter := 0;
			InputProbeSetKeyBuffer(Chr(27));
			InputProbeSetReadKeys('NY');
			InputProbeArmFollowupEscape;
		end else
			GameLoopProbeStopAfter := 1;
	end else if GameLoopProbeTitleLifecyclePlayerReturned then begin
		GameLoopProbeCapture('T', 0);
		GameLoopProbeTitleLifecyclePlayerReturned := false;
		GameLoopProbeEnabled := false;
		GamePlayExitRequested := true;
		GameTitleExitRequested := true;
	end;
end;
'@
$gamePlayLoop = $gamePlayLoop.Replace($titleLifecycleStartAnchor,
    $titleLifecycleStartAnchor + "`r`n`t`t`t" + $titleLifecycleStartProbe.Trim())
$cycleAdvancePattern = '(?s)(CurrentStatTicked := 0;\s*InputUpdate;)'
if ([regex]::Matches($gamePlayLoop, $cycleAdvancePattern).Count -ne 1) {
    throw 'Could not uniquely locate the completed GamePlayLoop cycle for zero-speed instrumentation.'
}
$cycleProbe = @'
GameLoopProbeCycleCompleted := true;
if GameLoopProbeTitleLifecycleEnabled and (GameStateElement = E_MONITOR)
	and ((InputKeyPressed = 'P') or (GameLoopProbeTitleRestoreEnabled and (InputKeyPressed = 'R'))) then
	GamePlayExitRequested := true;
{ Staging-only deterministic input tape: queue one Escape after a refused prompt reaches a zero-speed cycle boundary. }
if InputProbeTakeFollowupEscape then InputProbeSetKeyBuffer(Chr(27));
'@
$cycleProbeReplacement = '$1' + "`r`n`t`t`t`t`t" + $cycleProbe.Trim()
$gamePlayLoop = [regex]::Replace($gamePlayLoop, $cycleAdvancePattern, $cycleProbeReplacement, 1)
$unpauseTransitionPattern = '(?s)(GamePaused := false;\s*SidebarClearLine\(5\);\s*CurrentTick := Random\(100\);\s*CurrentStatTicked := Board.StatCount \+ 1;\s*World.Info.IsSave := true;)'
if ([regex]::Matches($gamePlayLoop, $unpauseTransitionPattern).Count -ne 1) {
    throw 'Could not uniquely locate the paused player-movement transition for the integrated replay.'
}
$unpauseTransitionProbe = @'
if GameLoopProbeEnabled then begin
	GameLoopProbeLastBoard := World.Info.CurrentBoard;
	GameLoopProbeLastState := GameStateElement;
	GameLoopProbeLastPaused := GamePaused;
	GameLoopProbeTransitionCount := GameLoopProbeTransitionCount + 1;
	GameLoopProbeCapture('T', GameLoopProbeTransitionCount);
end;
'@
$unpauseTransitionReplacement = '$1' + "`r`n`t`t`t`t`t" + $unpauseTransitionProbe.Trim()
$gamePlayLoop = [regex]::Replace($gamePlayLoop, $unpauseTransitionPattern, $unpauseTransitionReplacement, 1)
$loopEndAnchor = 'until (exitLoop or GamePlayExitRequested) and GamePlayExitRequested;'
if ([regex]::Matches($gamePlayLoop, [regex]::Escape($loopEndAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the GamePlayLoop iteration boundary for state-transition checkpoints.'
}
$iterationProbe = @'
if GameLoopProbeEnabled then begin
	if (World.Info.CurrentBoard <> GameLoopProbeLastBoard) or
		(GameStateElement <> GameLoopProbeLastState) or
		(GamePaused <> GameLoopProbeLastPaused) then begin
		GameLoopProbeLastBoard := World.Info.CurrentBoard;
		GameLoopProbeLastState := GameStateElement;
		GameLoopProbeLastPaused := GamePaused;
		GameLoopProbeTransitionCount := GameLoopProbeTransitionCount + 1;
		GameLoopProbeCapture('T', GameLoopProbeTransitionCount);
	end;
end;
if GameLoopProbeCycleCompleted then begin
	GameLoopProbeCycleCompleted := false;
	if GameLoopProbeEnabled or (GameLoopProbeStopAfter > 0) then begin
		GameLoopProbeCycles := GameLoopProbeCycles + 1;
		if GameLoopProbeCycleClockEnabled then
			TimerTicks := GameLoopProbeCycles * 2;
		if (GameLoopProbeStopAfter > 0) and
			(GameLoopProbeCycles >= GameLoopProbeStopAfter) then
			GamePlayExitRequested := true;
		if GameLoopProbeEnabled then
			GameLoopProbeCapture('C', GameLoopProbeCycles);
	end;
end;
'@
$loopEndReplacement = $iterationProbe.Trim() + "`r`n`t`t" + $loopEndAnchor
$gamePlayLoop = $gamePlayLoop.Replace($loopEndAnchor, $loopEndReplacement)
$stagedGame = $stagedGame.Substring(0, $gamePlayLoopStart) + $gamePlayLoop + $stagedGame.Substring($gameTitleLoopStart)
$gameTitleLoopStart = $stagedGame.IndexOf('procedure GameTitleLoop;', $gamePlayLoopStart + $gamePlayLoop.Length, [StringComparison]::Ordinal)
if ($gameTitleLoopStart -lt 0) { throw 'Could not relocate the GameTitleLoop implementation after staging GamePlayLoop hooks.' }
$gameTitleLoopEnd = $stagedGame.IndexOf('procedure GamePrintRegisterMessage;', $gameTitleLoopStart, [StringComparison]::Ordinal)
if ($gameTitleLoopEnd -lt 0) { throw 'Could not isolate GameTitleLoop for lifecycle return instrumentation.' }
$gameTitleLoop = $stagedGame.Substring($gameTitleLoopStart, $gameTitleLoopEnd - $gameTitleLoopStart)
$playerLoopAnchor = 'GamePlayLoop(true);'
if ([regex]::Matches($gameTitleLoop, [regex]::Escape($playerLoopAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the player-loop return in GameTitleLoop.'
}
$gameTitleLoop = $gameTitleLoop.Replace($playerLoopAnchor,
    $playerLoopAnchor + "`r`n`t`t`t`t`tif GameLoopProbeTitleLifecycleEnabled then GameLoopProbeTitleLifecyclePlayerReturned := true;")
$worldSelectAnchor = "if GameWorldLoad('.ZZT') then begin"
if ([regex]::Matches($gameTitleLoop, [regex]::Escape($worldSelectAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the GameTitleLoop world selector for deterministic W-route input.'
}
$worldSelectInputHook = "if GameLoopProbeTitleWorldSelectEnabled then InputProbeSetKeyBuffer(KEY_ENTER);`r`n`t`t`t`t"
$gameTitleLoop = $gameTitleLoop.Replace($worldSelectAnchor, $worldSelectInputHook + $worldSelectAnchor)
$worldSelectBranchPattern = "(?s)if GameWorldLoad\('\.ZZT'\) then begin\s+ReturnBoardId := World\.Info\.CurrentBoard;\s+boardChanged := true;\s+end;"
if ([regex]::Matches($gameTitleLoop, $worldSelectBranchPattern).Count -ne 1) {
    throw 'Could not uniquely locate the GameTitleLoop world-load result branch for deterministic W-route input.'
}
$worldSelectBranchReplacement = @'
if GameWorldLoad('.ZZT') then begin
							ReturnBoardId := World.Info.CurrentBoard;
							boardChanged := true;
						end;
						if GameLoopProbeTitleWorldSelectEnabled then InputProbeSetKeyBuffer('P');
'@
$gameTitleLoop = [regex]::Replace($gameTitleLoop, $worldSelectBranchPattern, $worldSelectBranchReplacement, 1)
$saveRestoreAnchor = "if GameWorldLoad('.SAV') then begin"
if ([regex]::Matches($gameTitleLoop, [regex]::Escape($saveRestoreAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the GameTitleLoop saved-game selector for deterministic restore input.'
}
# Test-only deterministic selector input. The reference GameWorldLoad and TextWindowSelect routines remain unchanged.
$restoreInputHook = "if GameLoopProbeTitleRestoreCancelOnceEnabled and not GameLoopProbeTitleRestoreCancelled then`r`n`t`t`t`t`t`tTextWindowProbeInjectEscape := true`r`n`t`t`t`t`telse if GameLoopProbeTitleRestoreEnabled then`r`n`t`t`t`t`t`tInputProbeSetKeyBuffer(KEY_ENTER);`r`n`t`t`t`t`t"
$gameTitleLoop = $gameTitleLoop.Replace($saveRestoreAnchor,
	$restoreInputHook + $saveRestoreAnchor)
$restoreFailurePattern = "(?s)if GameWorldLoad\('\.SAV'\) then begin\s+ReturnBoardId := World\.Info\.CurrentBoard;\s+BoardChange\(ReturnBoardId\);\s+startPlay := true;\s+end;"
if ([regex]::Matches($gameTitleLoop, $restoreFailurePattern).Count -ne 1) {
    throw 'Could not uniquely locate the GameTitleLoop restore result branch for malformed-save capture.'
}
$restoreFailureReplacement = @'
if GameWorldLoad('.SAV') then begin
							ReturnBoardId := World.Info.CurrentBoard;
							BoardChange(ReturnBoardId);
							startPlay := true;
						end else if GameLoopProbeTitleRestoreFailureEnabled then begin
							GameTitleExitRequested := true;
						end else if GameLoopProbeTitleRestoreCancelOnceEnabled and not GameLoopProbeTitleRestoreCancelled then begin
							GameLoopProbeTitleRestoreCancelled := true;
							GameLoopProbeCapture('X', 0);
							InputProbeSetKeyBuffer('R');
						end;
'@
$gameTitleLoop = [regex]::Replace($gameTitleLoop, $restoreFailurePattern, $restoreFailureReplacement, 1)
$stagedGame = $stagedGame.Substring(0, $gameTitleLoopStart) + $gameTitleLoop + $stagedGame.Substring($gameTitleLoopEnd)
$emptyRestoreReadAnchor = 'BlockRead(f, IoTmpBuf^, WORLD_FILE_HEADER_SIZE);'
if ([regex]::Matches($stagedGame, [regex]::Escape($emptyRestoreReadAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate WorldLoad header read for the empty-save error acknowledgement hook.'
}
$stagedGame = $stagedGame.Replace($emptyRestoreReadAnchor,
    $emptyRestoreReadAnchor + "`r`n`t`t`t`tif GameLoopProbeTitleRestoreEmptyEnabled then TextWindowProbeInjectEscape := true;")
$registerMessageRandomAnchor = "s := 'END' + Chr(49 + Random(4)) + '.MSG';"
if ([regex]::Matches($stagedGame, [regex]::Escape($registerMessageRandomAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate GamePrintRegisterMessage random selection for output capture.'
}
# Oracle-only output capture: retain the original Random(4) and string expression,
# then emit the selected resource name for the caller differential. The probe sets
# EntryCount=0 so the DOS resource-file and key-wait presentation path is not run.
$stagedGame = $stagedGame.Replace($registerMessageRandomAnchor,
    $registerMessageRandomAnchor + "`r`n`t`tWriteLn('REGISTER ', s);")
[IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))

Add-OopPlaceTileProbeHook
Set-TitleRestoreEscapeInputHook
Write-Host 'Compiling the reconstructed Pascal engine...'
Invoke-DosboxSession 'ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
$engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
$engineLogText = [IO.File]::ReadAllText($engineLogPath)
if ($engineLogText -match 'Error\s+\d+:') {
    throw "Turbo Pascal engine compilation reported an error. See $engineLogPath."
}
if ($PausePlayerCellOnly) {
    Write-Host 'Compiling the direct Pascal paused Player fallback cell-write probe...'
    Invoke-DosboxSession 'PAUSECE-COMPILE' @('TPC.EXE /EBIN /UBIN PAUSECE.PAS > PAUSECE.LOG') 'max'
    $pauseCellCompileLog = Join-Path $stageRoot 'PAUSECE.LOG'
    if (-not (Test-Path -LiteralPath $pauseCellCompileLog -PathType Leaf) -or
        [IO.File]::ReadAllText($pauseCellCompileLog) -match 'Error\s+\d+:') {
        throw "Turbo Pascal paused Player fallback cell probe compilation failed. See $pauseCellCompileLog."
    }
    $pauseCellProbeExe = Join-Path $stageBin 'PAUSECE.EXE'
    if (-not (Test-Path -LiteralPath $pauseCellProbeExe -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\PAUSECE.EXE. See $pauseCellCompileLog."
    }
    $pauseCellCaptures = [Collections.Generic.List[byte[]]]::new()
    foreach ($sessionIndex in 1..2) {
        Remove-Item -LiteralPath (Join-Path $stageRoot 'PAUSECE.OUT') -Force -ErrorAction SilentlyContinue
        Invoke-DosboxSession "PAUSECE-DP-$sessionIndex" @('BIN\PAUSECE.EXE') 'max'
        $capturePath = Join-Path $stageRoot 'PAUSECE.OUT'
        if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
            throw "Direct Pascal paused Player fallback session $sessionIndex did not write PAUSECE.OUT."
        }
        $rows = [IO.File]::ReadAllLines($capturePath)
        if ($rows.Count -lt 4 -or $rows[0] -notmatch '^([0-9]+) 0$' -or
            [int]$Matches[1] -ne ($rows.Count - 1)) {
            throw "Direct Pascal paused Player fallback session $sessionIndex has an invalid event count or overflow header."
        }
        foreach ($row in $rows[1..($rows.Count - 1)]) {
            if ($row -notmatch '^(9|10) 9 [0-9]+ [0-9]+$') {
                throw "Direct Pascal paused Player fallback session $sessionIndex emitted a malformed cell event: $row"
            }
        }
        Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "PAUSECE$sessionIndex.OUT") -Force
        $pauseCellCaptures.Add([IO.File]::ReadAllBytes($capturePath))
    }
    if ([Convert]::ToBase64String($pauseCellCaptures[0]) -cne [Convert]::ToBase64String($pauseCellCaptures[1])) {
        throw 'Direct Pascal paused Player fallback captures differ across two fresh DOSBox-X sessions.'
    }
    $pinnedPauseCellOutput = Join-Path $PSScriptRoot 'oracle-outputs\PAUSECE.OUT'
    if (-not (Test-Path -LiteralPath $pinnedPauseCellOutput -PathType Leaf) -or
        [Convert]::ToBase64String($pauseCellCaptures[0]) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($pinnedPauseCellOutput))) {
        throw 'Fresh direct Pascal paused Player fallback capture differs from the pinned PAUSECE.OUT oracle.'
    }
    Push-Location $repoRoot
    try {
        & '.\tools\runtime-compat\verify.ps1'
        if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        & node 'tools/pascal-compat/compare-player-tick.js' `
            $stageRoot `
            (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
            'pause-cell-only'
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production paused Player fallback cell comparison failed with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
    Write-Host 'Paused Player fallback redraws match in two direct Pascal sessions and D/DP cell-write comparison.'
    return
}
Write-Host 'Compiling and running the direct Turbo Pascal shared-#BIND-alias probe...'
# Compile against the freshly built engine units without /B. A forced unit rebuild produces
# Turbo Pascal 5.5 Error 70 (unit version mismatch) in this allocator-sensitive probe.
Invoke-DosboxSession 'BINDALIA-COMPILE' @('TPC.EXE /EBIN /UBIN BINDALIA.PAS > BINDALIA.LOG')
Invoke-DosboxSession 'BINDALIA-RUN' @('BIN\BINDALIA.EXE') 'max'
Write-Host 'Compiling and running direct Turbo Pascal #BIND allocator-reuse probe...'
Invoke-DosboxSession 'BINDREUS' @(
    'TPC.EXE /EBIN /UBIN BINDREUS.PAS > BINDREUS.LOG',
    'BIN\BINDREUS.EXE'
)
Write-Host 'Compiling and running direct Turbo Pascal #BIND source/recipient removal probe...'
Invoke-DosboxSession 'BINDREM-COMPILE' @('TPC.EXE /EBIN /UBIN BINDREM.PAS > BINDREM.LOG')
$bindRemoveCompileLog = [IO.File]::ReadAllText((Join-Path $stageRoot 'BINDREM.LOG'))
if ($bindRemoveCompileLog -match 'Error\s+\d+:') {
    throw "Turbo Pascal BINDREM compilation reported an error. See $(Join-Path $stageRoot 'BINDREM.LOG')."
}
foreach ($sessionIndex in 1..2) {
    Invoke-DosboxSession "BINDREM-DP-$sessionIndex" @('BIN\BINDREM.EXE')
    $capturePath = Join-Path $stageRoot 'BINDREM.OUT'
    if (-not (Test-Path -LiteralPath $capturePath -PathType Leaf)) {
        throw "Direct Pascal BINDREM session $sessionIndex did not write BINDREM.OUT."
    }
    Copy-Item -LiteralPath $capturePath -Destination (Join-Path $stageRoot "BINDREM$sessionIndex.OUT") -Force
}
Write-Host 'Compiling and running direct Turbo Pascal #BIND multi-buffer reuse-order probe...'
Invoke-DosboxSession 'BINDORDR-COMPILE' @('TPC.EXE /EBIN /UBIN BINDORDR.PAS > BINDORDR.LOG')
Invoke-DosboxSession 'BINDORDR-RUN' @('BIN\BINDORDR.EXE') 'max'
Write-Host 'Compiling and running direct Turbo Pascal #BIND allocation-size cases...'
Invoke-DosboxSession 'BINDSIZE-COMPILE' @('TPC.EXE /EBIN /UBIN BINDSIZE.PAS > BINDSIZE.LOG')
# Each case constructs its allocation graph from scratch. Running it after the
# compiler or another case reuses DOS memory that changes the observed block
# placement, so execute every deterministic scenario from a clean runtime.
$bindSizeScenarios = @('SML', 'MED', 'LRG', 'XL', 'F41', 'F45', 'F50', 'F55', 'F60', 'F63', 'F64')
foreach ($scenario in $bindSizeScenarios) {
    Invoke-DosboxSession "BINDSIZE-$scenario" @("BIN\BINDSIZE.EXE $scenario") 'max'
}
Write-Host 'Compiling and running direct Turbo Pascal #BIND small-tail allocation cases...'
$bindTailCommands = [Collections.Generic.List[string]]::new()
$bindTailCommands.Add('TPC.EXE /EBIN /UBIN BINDTAIL.PAS > BINDTAIL.LOG')
$bindTailRequestSizes = @(0, 1) + @(26..70) + @(255)
$bindTailScenarios = @($bindTailRequestSizes | ForEach-Object { 'T{0}' -f $_ })
foreach ($scenario in $bindTailScenarios) { $bindTailCommands.Add(('BIN\BINDTAIL.EXE {0}' -f $scenario)) }
Invoke-DosboxSession 'BINDTAIL' $bindTailCommands.ToArray()
$bindTailRows = [Collections.Generic.List[string]]::new()
foreach ($scenario in $bindTailScenarios) {
    $casePath = Join-Path $stageRoot ($scenario + '.OUT')
    if (-not (Test-Path -LiteralPath $casePath -PathType Leaf)) {
        throw "Turbo Pascal #BIND small-tail case $scenario did not write output."
    }
    $caseLines = [IO.File]::ReadAllLines($casePath)
    if ($caseLines.Count -ne 1 -or $caseLines[0] -notmatch ('^{0} [01] -?\d+ [01]$' -f $scenario)) {
        throw "Unexpected Turbo Pascal #BIND small-tail case $scenario output: $([string]::Join('; ', $caseLines))"
    }
    $caseFields = @($caseLines[0] -split '\s+')
    $requestSize = [int]$scenario.Substring(1)
    if ($requestSize -ge 26 -and $requestSize -le 63 -and $caseFields[1] -cne '1') {
        throw "Turbo Pascal #BIND small-block reuse did not match the established matrix at $scenario."
    }
    if ($requestSize -ge 64 -and $requestSize -le 70 -and $caseFields[1] -cne '0') {
        throw "Turbo Pascal #BIND small-block reuse did not match the established matrix at $scenario."
    }
    if ($requestSize -ge 26 -and $requestSize -le 70) {
        $expectedLargeReuse = if ($requestSize -eq 27) { '1' } else { '0' }
        if ($caseFields[3] -cne $expectedLargeReuse) {
            throw "Turbo Pascal #BIND follow-up allocation selected an unexpected original block at $scenario."
        }
        $expectedTailReuse = if ($requestSize -ge 26 -and $requestSize -le 62) { '1' } else { '0' }
        if ($caseFields[2] -cne $expectedTailReuse) {
            throw "Turbo Pascal #BIND follow-up allocation tail relationship changed at $scenario."
        }
    }
    $bindTailRows.Add($caseLines[0])
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'BINDTAIL.OUT'), $bindTailRows, [Text.Encoding]::ASCII)
Write-Host 'Turbo Pascal #BIND allocation cases: captured reuse relationships for requests 0, 1, 26 through 70, and 255; the established 26 through 70 expectations remain checked.'
Write-Host 'Running the zero-length #BIND allocation scenario in its own fresh DOSBox-X session...'
Invoke-DosboxSession 'BINDTAIL-N0' @('BIN\BINDTAIL.EXE N0') 'max'
$bindTailZeroOutputPath = Join-Path $stageRoot 'N0.OUT'
if (-not (Test-Path -LiteralPath $bindTailZeroOutputPath -PathType Leaf)) {
    throw 'Turbo Pascal #BIND zero-length allocation scenario did not write N0.OUT.'
}
$bindTailZeroOutput = [IO.File]::ReadAllLines($bindTailZeroOutputPath)
if ($bindTailZeroOutput.Count -ne 1 -or $bindTailZeroOutput[0] -notmatch '^N0 [01] [01] [0-7]$') {
    throw "Unexpected Turbo Pascal #BIND zero-length allocation output: $([string]::Join('; ', $bindTailZeroOutput))"
}
Write-Host "Turbo Pascal #BIND N0 result captured from a fresh session: $($bindTailZeroOutput[0]); allocator-dependent final state remains within the existing accepted range."
Write-Host 'Compiling and running direct Turbo Pascal #BIND selector cases...'
Invoke-DosboxSession 'BINDSEL' @(
    'TPC.EXE /EBIN /UBIN BINDSEL.PAS > BINDSEL.LOG',
    'BIN\BINDSEL.EXE 1',
    'BIN\BINDSEL.EXE 2',
    'BIN\BINDSEL.EXE 3',
    'BIN\BINDSEL.EXE 4',
    'BIN\BINDSEL.EXE 5'
)
$bindSelectorExpected = @(
    '1 9 0 0 21',
    '2 0 7 0 21',
    '3 9 0 0 22',
    '4 5 0 0 28',
    '5 0 13 0 22'
)
$bindSelectorTargets = @(2, 1, 2, 0, 1)
$bindSelectorRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le $bindSelectorExpected.Count; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('BINDSE{0}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal BIND selector case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1) {
        throw "Unexpected Turbo Pascal BIND selector case $caseId row count: $($caseOutput.Count)."
    }
    $line = $caseOutput[0].Trim()
    $fields = [regex]::Split($line, '\s+')
    if ($fields.Count -ne 111 -or
        -not $line.StartsWith($bindSelectorExpected[$caseId - 1] + ' ', [StringComparison]::Ordinal) -or
        [int]$fields[5] -ne $bindSelectorTargets[$caseId - 1]) {
        throw "Unexpected Turbo Pascal BIND selector case $caseId output: $line"
    }
    $bindSelectorRows.Add($line)
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'BINDSEL.OUT'), $bindSelectorRows, [Text.Encoding]::ASCII)
Write-Host 'Compiling and running direct Turbo Pascal #BIND/TextWindow allocation boundary cases...'
Invoke-DosboxSession 'BINDWIN' @(
    'TPC.EXE /EBIN /UBIN BINDWIN.PAS > BINDWIN.LOG',
    'BIN\BINDWIN.EXE 50',
    'BIN\BINDWIN.EXE 51'
)
$bindWindowExpected = @(
    '50 0 35 66 73 35 9',
    '51 1 50 48 49 50 9'
)
$bindWindowRows = [Collections.Generic.List[string]]::new()
foreach ($lineSize in @(50, 51)) {
    $bindWindowOutput = Join-Path $stageRoot ('BW{0}.OUT' -f $lineSize)
    if (-not (Test-Path -LiteralPath $bindWindowOutput -PathType Leaf)) {
        throw "Turbo Pascal #BIND/TextWindow line-size case $lineSize did not write output."
    }
    $bindWindowLine = [IO.File]::ReadAllLines($bindWindowOutput)
    if ($bindWindowLine.Count -ne 1 -or $bindWindowLine[0] -cne $bindWindowExpected[$bindWindowRows.Count]) {
        throw "Unexpected Turbo Pascal #BIND/TextWindow case $lineSize output: $([string]::Join('; ', $bindWindowLine))"
    }
    $bindWindowRows.Add($bindWindowLine[0])
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'BINDWIN.OUT'), $bindWindowRows, [Text.Encoding]::ASCII)
Write-Host 'Turbo Pascal #BIND/TextWindow: a 50-byte block is too short for the 51-byte short string; a 51-byte block is reused and overwritten.'
Write-Host 'Compiling and running the direct Turbo Pascal note-frequency probe...'
Invoke-DosboxSession 'SOUNDFRQ' @(
    'TPC.EXE /EBIN /UBIN SOUNDFRQ.PAS > SOUNDFRQ.LOG',
    'BIN\SOUNDFRQ.EXE'
)
Set-ScrollPascalUnitHooks
if (-not $IntegratedF03Only) {
foreach ($probe in $probeFiles) {
    if ($probe.Program -in @('SHARKPRB', 'LIONPRB', 'RUFFPRB')) {
        # These callback probes need the same isolated compiled-engine setup
        # used by their focused direct-Pascal/D/DP paths. Recompiling them in
        # this large suite leaves incomplete callback output files.
        continue
    }
    $baseName = [IO.Path]::GetFileNameWithoutExtension($probe.DosName)
    $compile = "TPC.EXE $($probe.CompileFlags) $($probe.DosName) > $baseName.LOG"
    Write-Host "Compiling and running Turbo Pascal probe: $baseName"
    # NEGLEN reads a 65,535-byte payload through the original signed-length path.
    # Compile and execute separately because the compiler's allocation history
    # can alter this unchecked malformed-file load result. Three fresh sessions
    # return the same -1 record length. Max cycles only reduces host wait time
    # for this non-clock-dependent file-load probe.
    if ($probe.Program -in @('NEGLEN', 'NEGBRD', 'SHORTRD', 'STARPRB', 'STARBPRB', 'CENTIPR', 'PUSHDUP', 'PUSHTCH', 'BINDPROB', 'SLIMEPRB', 'DRAWPRB', 'TILEOUT', 'ELMODE', 'BORDRPR', 'MSGTIK', 'TORCHPR', 'HILODPRB', 'BOARDRLE', 'PLAYERBR', 'BOARDENT', 'ZNEGZERO', 'NNEGZERO', 'FWDZERO', 'FWDNNIL', 'SELZERO', 'SELNNIL')) {
        $sessionPrefix = $probe.Program
        Invoke-DosboxSession "$sessionPrefix-COMPILE" @($compile) 'max'
        if (-not (Test-Path -LiteralPath (Join-Path $stageBin "$($probe.Program).EXE") -PathType Leaf)) {
            throw "Turbo Pascal did not produce BIN\$($probe.Program).EXE. See $stageRoot\$($probe.Program).LOG and $stageRoot\$sessionPrefix-COMPILE.LOG."
        }
        # Fresh maximum-speed runtime sessions avoid compiler allocation
        # history in malformed signed-length loads. STARPRB and CENTIPR also
        # need a clean DOS allocation image: SHORTRD's partial WorldLoad read
        # and allocator-dependent unread suffix must run independently of
        # compiler memory; STARPRB's seeded tick fixture
        # leaves StepX/StepY untouched before its first callback, while
        # CENTIPR performs a deterministic 100,001-candidate seed scan before
        # it opens the output file. PUSHDUP performs repeated board/stat
        # allocation and callback cycles, and BINDPROB checks #BIND pointer
        # alias state. SLIMEPRB rebuilds the board between five callback
        # cases, DRAWPRB repeatedly captures draw/tick output, TILEOUT captures
        # BoardDrawTile element/darkness branches, and BORDRPR captures ordered
        # BoardDrawBorder events. MSGTIK
        # captures seven message-timer render/decrement cases. TORCHPR writes
        # no output when run in the compiler's allocation history; a fresh
        # runtime session produces both expected rows. HILODPRB creates a world
        # and loads eight high-score files; the compiler's allocation history
        # likewise prevented its output files, while a fresh runtime writes all
        # eight. BOARDRLE's 256-run-count BoardOpen sweep writes no bytes in the
        # compiler's allocation history; a fresh runtime writes all 768,256.
        # PLAYERBR's repeated WorldCreate and PlayerTick callback cases also
        # wrote an empty output in the combined session; its fresh run produced
        # all nine rows and matched the production comparison. PUSHTCH resets
        # the board and exercises the compiled touch callback repeatedly.
        # BOARDENT builds and changes several serialized boards; when compiled
        # and run inside the long batch its output stayed empty, while the
        # focused direct-Pascal/production run captured all seven routes.
        # All are clock-independent.
        if ($probe.Program -in @('SELNNIL', 'FWDNNIL')) {
            $capturePrefix = if ($probe.Program -eq 'SELNNIL') { 'SELNNI' } else { 'FWDNNI' }
            foreach ($sessionIndex in 1..2) {
                Invoke-DosboxSession "$($probe.Program)-DP-$sessionIndex" @("BIN\$($probe.Program).EXE") 'max'
                foreach ($extension in @('OUT', 'BRD')) {
                    $capture = Join-Path $stageRoot "$($probe.Program).$extension"
                    if (-not (Test-Path -LiteralPath $capture -PathType Leaf)) {
                        throw "Pascal session $sessionIndex did not write $($probe.Program).$extension."
                    }
                    Copy-Item -LiteralPath $capture -Destination (Join-Path $stageRoot "$capturePrefix$sessionIndex.$extension") -Force
                }
            }
        } elseif ($probe.Program -eq 'CENTIPR') {
            Invoke-DosboxSession "$sessionPrefix-RUN" @(
                "BIN\$($probe.Program).EXE",
                "BIN\$($probe.Program).EXE 1",
                "BIN\$($probe.Program).EXE 2",
                "BIN\$($probe.Program).EXE 3"
            ) 'max'
        } else {
            $probeTimeoutMs = if ($probe.Program -eq 'TILEOUT') { 120000 } else { 30000 }
            Invoke-DosboxSession "$sessionPrefix-RUN" @("BIN\$($probe.Program).EXE") 'max' $stageRoot $probeTimeoutMs
        }
        if ($probe.Program -eq 'BINDPROB') {
            $bindSelfOutput = Join-Path $stageRoot 'BINDPROB.OUT'
            if (-not (Test-Path -LiteralPath $bindSelfOutput -PathType Leaf)) {
                throw 'Direct Pascal #BIND SELF probe did not write BINDPROB.OUT in its first fresh session.'
            }
            $firstBindSelfCapture = [IO.File]::ReadAllBytes($bindSelfOutput)
            Remove-Item -LiteralPath $bindSelfOutput -Force
            Invoke-DosboxSession 'BINDPROB-RUN-REPEAT' @("BIN\$($probe.Program).EXE") 'max'
            if (-not (Test-Path -LiteralPath $bindSelfOutput -PathType Leaf)) {
                throw 'Direct Pascal #BIND SELF probe did not write BINDPROB.OUT in its repeated fresh session.'
            }
            $secondBindSelfCapture = [IO.File]::ReadAllBytes($bindSelfOutput)
            if ([Convert]::ToBase64String($firstBindSelfCapture) -ne
                [Convert]::ToBase64String($secondBindSelfCapture)) {
                throw 'Direct Pascal #BIND SELF alias and visible script bytes differed across two fresh DOSBox-X sessions.'
            }
            $pinnedBindSelfOutput = Join-Path $PSScriptRoot 'oracle-outputs\BINDPROB.OUT'
            if (-not (Test-Path -LiteralPath $pinnedBindSelfOutput -PathType Leaf)) {
                throw 'Direct Pascal #BIND SELF alias and script-byte capture differs from the pinned oracle output.'
            }
            $pinnedBindSelfText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes($pinnedBindSelfOutput))
            $secondBindSelfText = [Text.Encoding]::ASCII.GetString($secondBindSelfCapture).Replace("`r`n", "`n")
            if ($pinnedBindSelfText -cne $secondBindSelfText) {
                throw 'Direct Pascal #BIND SELF alias and script-byte values differ from the pinned oracle output.'
            }
            Write-Host 'Direct Pascal #BIND SELF capture repeated byte-identically; values match the pinned output after DOS CRLF/repository LF normalization.'
        }
    } else {
        # DrawPlayerSurroundings evaluates its complete coordinate/phase matrix
        # in this session. Keep the same DOS execution path, but let DOSBox-X
        # use its uncapped cycle mode as the focused RNG probe already does.
        $probeCycles = if ($probe.Program -eq 'DRAWRNG') { 'max' } else { '3000' }
        Invoke-DosboxSession $baseName @($compile, "BIN\$($probe.Program).EXE") $probeCycles
    }
}

foreach ($focusedProbe in @(
    @{ Mode = 'SharkTickOnly'; Stage = 'pascal-compat-shark-tick'; Output = 'SHARK.OUT' },
    @{ Mode = 'LionTickOnly'; Stage = 'pascal-compat-lion-tick'; Output = 'LION.OUT' },
    @{ Mode = 'RuffianTickOnly'; Stage = 'pascal-compat-ruffian-tick'; Output = 'RUFFIAN.OUT' }
)) {
    $focusedArgs = @{
        PascalToolchain = $PascalToolchain
        DosboxExecutable = $DosboxExecutable
    }
    $focusedArgs[$focusedProbe.Mode] = $true
    Write-Host "Replaying $($focusedProbe.Output) with its focused Pascal engine build."
    & $PSCommandPath @focusedArgs
    if (-not $?) {
        throw "Focused direct Pascal verification failed while generating $($focusedProbe.Output)."
    }
    $focusedOutput = Join-Path (Join-Path $buildRoot $focusedProbe.Stage) $focusedProbe.Output
    if (-not (Test-Path -LiteralPath $focusedOutput -PathType Leaf)) {
        throw "Focused direct Pascal verification did not produce $focusedOutput."
    }
    Copy-Item -LiteralPath $focusedOutput -Destination (Join-Path $stageRoot $focusedProbe.Output) -Force
}

$registerMessageOutputPath = Join-Path $stageRoot 'REGMSG.OUT'
if (-not (Test-Path -LiteralPath $registerMessageOutputPath -PathType Leaf)) {
    throw 'Turbo Pascal GamePrintRegisterMessage caller probe did not create REGMSG.OUT.'
}
$registerMessageRows = [IO.File]::ReadAllLines($registerMessageOutputPath)
if ($registerMessageRows.Count -ne 32) {
    throw "GamePrintRegisterMessage probe should contain 32 selection/state rows; found $($registerMessageRows.Count)."
}
$registerMessageResults = [Collections.Generic.HashSet[int]]::new()
for ($caseId = 0; $caseId -lt 16; $caseId++) {
    $selectionRow = $registerMessageRows[$caseId * 2]
    $stateRow = $registerMessageRows[$caseId * 2 + 1]
    if ($selectionRow -notmatch '^REGISTER END([1-4])\.MSG$') {
        throw "Unexpected GamePrintRegisterMessage selection for seed $caseId`: $selectionRow"
    }
    [void]$registerMessageResults.Add([int]$Matches[1])
    if ($stateRow -notmatch ('^STATE {0} (?:\d+) (?:\d+)$' -f $caseId)) {
        throw "Unexpected GamePrintRegisterMessage RandSeed capture for seed $caseId`: $stateRow"
    }
}
if ($registerMessageResults.Count -ne 4) {
    throw "GamePrintRegisterMessage probe did not cover all four resource names; observed $($registerMessageResults.Count)."
}

Write-Host 'Comparing direct Turbo Pascal seeded RNG vectors with the production primitive...'
& node 'tools/pascal-compat/compare-rng-vector.js' `
    (Join-Path $stageRoot 'RNGVEC.OUT') `
    (Join-Path $repoRoot 'build\runtime-compatibility\rng.wasm')
if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production seeded RNG vector comparison failed with exit code $LASTEXITCODE." }
Write-Host 'Comparing the GamePrintRegisterMessage Random(4) caller with the shared production PRNG...'
& node 'tools/pascal-compat/compare-register-message.js' `
    $registerMessageOutputPath `
    (Join-Path $repoRoot 'build\runtime-compatibility\rng.wasm')
if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production register-message RNG caller comparison failed with exit code $LASTEXITCODE." }

Write-Host 'Compiling and running isolated direct Turbo Pascal OOP #IF cases: OOPIFPRB'
$oopIfCommands = [Collections.Generic.List[string]]::new()
$oopIfCommands.Add('TPC.EXE /B /EBIN /UBIN OOPIFPRB.PAS > OOPIFPRB.LOG')
for ($caseId = 1; $caseId -le 55; $caseId++) {
    $oopIfCommands.Add(('BIN\OOPIFPRB.EXE {0}' -f $caseId))
}
Invoke-DosboxSession 'OOPIFPRB' $oopIfCommands.ToArray()
$oopIfRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 55; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPIF{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP IF case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 2 -or $caseOutput[0] -cne 'started') {
        throw "Unexpected Turbo Pascal OOP IF case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $fields = $caseOutput[1].Trim() -split '\s+'
    if ($fields.Count -ne 28 -or $fields[0] -ne "$caseId") {
        throw "Turbo Pascal OOP IF case $caseId must contain its ID and 27 state fields: $($caseOutput[1])"
    }
    foreach ($field in $fields) {
        if ($field -notmatch '^-?\d+$') {
            throw "Non-numeric Turbo Pascal OOP IF field in case ${caseId}: $field"
        }
    }
    $oopIfRows.Add($caseOutput[1].Trim())
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPIF.OUT'), $oopIfRows, [Text.Encoding]::ASCII)
Assert-OopIfOracle (Join-Path $stageRoot 'OOPIF.OUT')

Write-Host 'Compiling and running isolated direct Turbo Pascal OOP #GIVE/#TAKE counter cases: OOPGIVPRB'
$oopGiveCommands = [Collections.Generic.List[string]]::new()
$oopGiveCommands.Add('TPC.EXE /B /EBIN /UBIN OOPGIV.PAS > OOPGIV.LOG')
for ($caseId = 1; $caseId -le 24; $caseId++) {
    $oopGiveCommands.Add(('BIN\OOPGIV.EXE {0}' -f $caseId))
}
Invoke-DosboxSession 'OOPGIVPRB' $oopGiveCommands.ToArray()
$oopGiveRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 24; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPGIV{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP #GIVE/#TAKE case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^{0} -?\d+ -?\d+$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP #GIVE/#TAKE case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopGiveRows.Add($caseOutput[0])
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPGIV.OUT'), $oopGiveRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal unknown OOP #GIVE/#TAKE counter cases: OOPGIVUPRB'
$oopUnknownCommands = @(
    'TPC.EXE /B /EBIN /UBIN OOPGIVU.PAS > OOPGIVU.LOG',
    'BIN\OOPGIVU.EXE 1',
    'BIN\OOPGIVU.EXE 2'
)
Invoke-DosboxSession 'OOPGIVUPRB' $oopUnknownCommands 'max'
$oopUnknownRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 2; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPGU{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal unknown-counter OOP case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^{0}(?:\s+-?\d+){{9}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal unknown-counter OOP case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopUnknownRows.Add($caseOutput[0])
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPGIVU.OUT'), $oopUnknownRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal OOP #CHAR boundary cases: OOPCHARPRB'
$oopCharCommands = [Collections.Generic.List[string]]::new()
$oopCharCommands.Add('TPC.EXE /B /EBIN /UBIN OOPCHAR.PAS > OOPCHAR.LOG')
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $oopCharCommands.Add(('BIN\OOPCHAR.EXE {0}' -f $caseId))
}
Invoke-DosboxSession 'OOPCHARPRB' $oopCharCommands.ToArray()
$oopCharRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPCH{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP #CHAR case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^\s*{0}\s+-?\d+\s+-?\d+\s+-?\d+$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP #CHAR case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopCharRows.Add($caseOutput[0].Trim())
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPCHAR.OUT'), $oopCharRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal OOP #CHAR BoardDrawTile cell cases: OOPCHARCPRB'
Remove-Item -LiteralPath (Join-Path $stageBin 'OOPCHARC.EXE') -Force -ErrorAction SilentlyContinue
foreach ($caseId in 1..8) {
    Remove-Item -LiteralPath (Join-Path $stageRoot ('OCHC{0:D2}.OUT' -f $caseId)) -Force -ErrorAction SilentlyContinue
}
$oopCharCellCommands = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $oopCharCellCommands.Add(('BIN\OOPCHARC.EXE {0}' -f $caseId))
}
Invoke-DosboxSession 'OOPCHARCPRB-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPCHARC.PAS > OOPCHARC.LOG') 'max'
$oopCharCellCompileLog = Join-Path $stageRoot 'OOPCHARC.LOG'
if (-not (Test-Path -LiteralPath $oopCharCellCompileLog -PathType Leaf) -or
    [IO.File]::ReadAllText($oopCharCellCompileLog) -match 'Error\s+\d+:') {
    throw "Turbo Pascal OOP #CHAR cell probe compilation failed. See $oopCharCellCompileLog."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OOPCHARC.EXE') -PathType Leaf)) {
    throw 'Turbo Pascal did not produce BIN\OOPCHARC.EXE for the OOP #CHAR cell probe.'
}
Invoke-DosboxSession 'OOPCHARCPRB' $oopCharCellCommands.ToArray() 'max' $stageRoot 120000
$oopCharCellRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OCHC{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP #CHAR cell case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    $expectedWrites = if ($caseId -ge 4 -and $caseId -le 6) { 1 } else { 0 }
    if ($caseOutput.Count -ne 1 -or $caseOutput[0].Trim() -notmatch ('^\s*{0}\s+{1}\s+0(?:\s+-?\d+){{{2}}}$' -f $caseId, $expectedWrites, (5 * $expectedWrites))) {
        throw "Unexpected Turbo Pascal OOP #CHAR cell case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopCharCellRows.Add($caseOutput[0].Trim())
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPCHARC.OUT'), $oopCharCellRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal OOP #PUT board-edge cases: OOPPUTPRB'
$oopPutCommands = [Collections.Generic.List[string]]::new()
$oopPutCommands.Add('TPC.EXE /B /EBIN /UBIN OOPPUT.PAS > OOPPUT.LOG')
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $oopPutCommands.Add(('BIN\OOPPUT.EXE {0}' -f $caseId))
}
Invoke-DosboxSession 'OOPPUTPRB' $oopPutCommands.ToArray()
$oopPutRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 8; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPPU{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP #PUT case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^\s*{0}(?:\s+-?\d+){{9}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP #PUT case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopPutRows.Add($caseOutput[0].Trim())
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPPUT.OUT'), $oopPutRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal OOP #PUT push cases: OOPPUSHPRB'
Invoke-DosboxSession 'OOPPUSHPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPPUSH.PAS > OOPPUSH.LOG',
    'BIN\OOPPUSH.EXE 1',
    'BIN\OOPPUSH.EXE 2'
) '10000'
$oopPutPushRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 2; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPPS{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP #PUT push case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or $caseOutput[0] -notmatch ('^\s*{0}(?:\s+-?\d+){{70}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP #PUT push case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $oopPutPushRows.Add($caseOutput[0].Trim())
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPPUSH.OUT'), $oopPutPushRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal OOP #SHOOT projectile-state cases: OOPBULPRB'
Invoke-DosboxSession 'OOPBULPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPBUL.PAS > OOPBUL.LOG',
    'BIN\OOPBUL.EXE'
) '5000'
$oopBulletOutput = Join-Path $stageRoot 'OOPBUL.OUT'
if (-not (Test-Path -LiteralPath $oopBulletOutput -PathType Leaf)) {
    throw 'Direct Turbo Pascal OOP #SHOOT projectile-state probe did not create OOPBUL.OUT.'
}
$oopBulletRows = [IO.File]::ReadAllLines($oopBulletOutput)
if ($oopBulletRows.Count -ne 4) {
    throw "Direct Turbo Pascal OOP #SHOOT projectile probe wrote $($oopBulletRows.Count) cases; expected 4."
}
for ($row = 0; $row -lt $oopBulletRows.Count; $row++) {
    if ($oopBulletRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{61}}$' -f ($row + 1))) {
        throw "Malformed direct Pascal OOP #SHOOT row $($row + 1): $($oopBulletRows[$row])"
    }
}

Write-Host 'Compiling and running direct Turbo Pascal OopPlaceTile color and same-element cases: OOPPLCPRB'
Invoke-DosboxSession 'OOPPLCPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPPLC.PAS > OOPPLC.LOG',
    'BIN\OOPPLC.EXE'
) '10000'
$oopPlaceTileOutput = Join-Path $stageRoot 'OOPPLC.OUT'
if (-not (Test-Path -LiteralPath $oopPlaceTileOutput -PathType Leaf)) {
    throw 'Turbo Pascal OopPlaceTile probe did not create OOPPLC.OUT.'
}
$oopPlaceTileRows = [IO.File]::ReadAllLines($oopPlaceTileOutput)
if ($oopPlaceTileRows.Count -ne 261) {
    throw "Turbo Pascal OopPlaceTile probe wrote $($oopPlaceTileRows.Count) rows; expected 261."
}
for ($row = 0; $row -lt $oopPlaceTileRows.Count; $row++) {
    if ($oopPlaceTileRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{7}}$' -f ($row + 1))) {
        throw "Unexpected Turbo Pascal OopPlaceTile case $($row + 1) output: $($oopPlaceTileRows[$row])"
    }
}
Write-Host 'Compiling and running the targeted direct Turbo Pascal OopFindLabel RESTART branch probe: OOPRSTR'
Invoke-DosboxSession 'OOPRSTR-COMPILE-RUN' @(
    'TPC.EXE /B /EBIN /UBIN OOPRSTR.PAS > OOPRSTR.LOG',
    'BIN\OOPRSTR.EXE'
) '5000'
$oopRestartLabelOutput = Join-Path $stageRoot 'OOPRSTR.OUT'
if (-not (Test-Path -LiteralPath $oopRestartLabelOutput -PathType Leaf)) {
    throw 'Turbo Pascal targeted OopFindLabel RESTART probe did not create OOPRSTR.OUT.'
}
$oopRestartLabelRows = [IO.File]::ReadAllLines($oopRestartLabelOutput)
if ($oopRestartLabelRows.Count -ne 2) {
    throw "Turbo Pascal targeted OopFindLabel RESTART probe wrote $($oopRestartLabelRows.Count) rows; expected 2."
}
for ($row = 0; $row -lt $oopRestartLabelRows.Count; $row++) {
    if ($oopRestartLabelRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{5}}$' -f ($row + 1))) {
        throw "Unexpected Turbo Pascal targeted OopFindLabel RESTART case $($row + 1) output: $($oopRestartLabelRows[$row])"
    }
}

Write-Host 'Compiling and running direct Turbo Pascal OOP header/directional-entry routes: OOPENT'
Invoke-DosboxSession 'OOPENT-COMPILE-RUN' @(
    'TPC.EXE /B /EBIN /UBIN OOPENT.PAS > OOPENT.LOG',
    'BIN\OOPENT.EXE'
) '5000'
$oopEntryOutput = Join-Path $stageRoot 'OOPENT.OUT'
if (-not (Test-Path -LiteralPath $oopEntryOutput -PathType Leaf)) {
    throw 'Direct Turbo Pascal OOP header/directional-entry probe did not create OOPENT.OUT.'
}
$oopEntryRows = [IO.File]::ReadAllLines($oopEntryOutput)
if ($oopEntryRows.Count -ne 5) {
    throw "Turbo Pascal OOP header/directional-entry probe wrote $($oopEntryRows.Count) rows; expected 5."
}
for ($row = 0; $row -lt $oopEntryRows.Count; $row++) {
    if ($oopEntryRows[$row] -notmatch ('^\s*{0}(?:\s+-?\d+){{10}}$' -f ($row + 1))) {
        throw "Unexpected Turbo Pascal OOP entry case $($row + 1) output: $($oopEntryRows[$row])"
    }
}

Write-Host 'Compiling and running direct Turbo Pascal OOP #CHANGE board-map case: OOPCHGPRB'
Invoke-DosboxSession 'OOPCHGPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPCHG.PAS > OOPCHG.LOG',
    'BIN\OOPCHG.EXE'
)
$oopChangeOutput = Join-Path $stageRoot 'OOPCHG.OUT'
if (-not (Test-Path -LiteralPath $oopChangeOutput -PathType Leaf)) {
    throw 'Turbo Pascal OOP #CHANGE probe did not create OOPCHG.OUT.'
}

Write-Host 'Compiling and running direct Turbo Pascal OOP flag storage cases: OOPFLAGPRB'
$oopFlagsOutput = Invoke-OopFlagsPascalProbe

Write-Host 'Compiling and running direct Turbo Pascal OOP #SEND lock and target-iteration cases: OOPSENDPRB'
Invoke-DosboxSession 'OOPSEND-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPSEND.PAS > OOPSEND.LOG') 'max'
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OOPSEND.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\OOPSEND.EXE. See $stageRoot\OOPSEND.LOG and $stageRoot\OOPSEND-COMPILE.LOG."
}
# The pointer-alias and target-iteration fixture writes no rows in the
# compiler's DOS allocation history; run the compiled direct Pascal probe in a
# fresh maximum-speed session to control allocator history.
Invoke-DosboxSession 'OOPSENDPRB' @('BIN\OOPSEND.EXE') 'max'
$oopSendOutput = Join-Path $stageRoot 'OOPSEND.OUT'
if (-not (Test-Path -LiteralPath $oopSendOutput -PathType Leaf)) {
    throw 'Turbo Pascal OOP #SEND probe did not create OOPSEND.OUT.'
}

Write-Host 'Compiling direct Turbo Pascal ElementObjectTick cases: OBJTIK'
Invoke-DosboxSession 'OBJTIK-COMPILE' @('TPC.EXE /B /EBIN /UBIN OBJTIK.PAS > OBJTIK.LOG') 'max'
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OBJTIK.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\OBJTIK.EXE. See $stageRoot\OBJTIK.LOG and $stageRoot\OBJTIK-COMPILE.LOG."
}
# Run each compiled direct handler case from a fresh DOSBox-X allocation
# history. Consecutive process exits in one DOSBox session made case 2 hang
# despite cases 2-4 completing and matching individually in isolated sessions.
# These direct ElementObjectTick calls do not consult the DOS clock.
for ($caseId = 1; $caseId -le 4; $caseId++) {
    $caseName = 'OBJTIK{0:D2}' -f $caseId
    Invoke-DosboxSession $caseName @(('BIN\OBJTIK.EXE {0}' -f $caseId)) 'max'
}
$objectTickRows = [Collections.Generic.List[string]]::new()
for ($caseId = 1; $caseId -le 4; $caseId++) {
    $caseOutputPath = Join-Path $stageRoot ('OBJTIK{0:D2}.OUT' -f $caseId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal ElementObjectTick case $caseId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 1 -or
        $caseOutput[0] -notmatch ('^{0} -?\d+ -?\d+ -?\d+ -?\d+ -?\d+ -?\d+ -?\d+ -?\d+$' -f $caseId)) {
        throw "Unexpected Turbo Pascal ElementObjectTick case $caseId output: $([string]::Join('; ', $caseOutput))"
    }
    $objectTickRows.Add($caseOutput[0])
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OBJTIK.OUT'), $objectTickRows, [Text.Encoding]::ASCII)

Write-Host 'Compiling and running direct Turbo Pascal Object TOUCH event cases: OBJTOUCHPRB'
Invoke-DosboxSession 'OBJTOUCHPRB' @(
    'TPC.EXE /B /EBIN /UBIN OBJTOUCH.PAS > OBJTOUCH.LOG',
    'BIN\OBJTOUCH.EXE'
)
$objectTouchOutputPath = Join-Path $stageRoot 'OBJTOUCH.OUT'
if (-not (Test-Path -LiteralPath $objectTouchOutputPath -PathType Leaf)) {
    throw 'Turbo Pascal Object TOUCH probe did not create OBJTOUCH.OUT.'
}
$objectTouchRows = [IO.File]::ReadAllLines($objectTouchOutputPath)
if ($objectTouchRows.Count -ne 4) {
    throw "Turbo Pascal Object TOUCH probe should contain four cases; found $($objectTouchRows.Count)."
}
for ($caseId = 1; $caseId -le 4; $caseId++) {
    if ($objectTouchRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{7}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal Object TOUCH case $caseId output: $($objectTouchRows[$caseId - 1])"
    }
}

Write-Host 'Compiling and running direct Turbo Pascal OOP flow-control and movement cases: OOPFLOWPRB'
Invoke-DosboxSession 'OOPFLOWPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPFLOW.PAS > OOPFLOW.LOG',
    'BIN\OOPFLOW.EXE'
)
$oopFlowOutputPath = Join-Path $stageRoot 'OOPFLOW.OUT'
if (-not (Test-Path -LiteralPath $oopFlowOutputPath -PathType Leaf)) {
    throw "Turbo Pascal OOP flow probe did not create OOPFLOW.OUT. See $stageRoot\OOPFLOW.LOG."
}
$oopFlowRows = [IO.File]::ReadAllLines($oopFlowOutputPath)
if ($oopFlowRows.Count -ne 30) {
    throw "Turbo Pascal OOP flow probe should contain 30 cases; found $($oopFlowRows.Count)."
}
for ($caseId = 1; $caseId -le 30; $caseId++) {
    if ($oopFlowRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{27}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP flow case $caseId output: $($oopFlowRows[$caseId - 1])"
    }
}
Assert-OopFlowOracle $oopFlowOutputPath

Write-Host 'Compiling and running direct Turbo Pascal random OOP-direction movement cases: OOPRNDPRB'
Invoke-DosboxSession 'OOPRNDPRB' @(
    'TPC.EXE /B /EBIN /UBIN OOPRND.PAS > OOPRND.LOG',
    'BIN\OOPRND.EXE'
)
$oopRandomOutputPath = Join-Path $stageRoot 'OOPRND.OUT'
if (-not (Test-Path -LiteralPath $oopRandomOutputPath -PathType Leaf)) {
    throw "Turbo Pascal OOP random-direction probe did not create OOPRND.OUT. See $stageRoot\OOPRND.LOG."
}
$oopRandomRows = [IO.File]::ReadAllLines($oopRandomOutputPath)
if ($oopRandomRows.Count -ne 6) {
    throw "Turbo Pascal OOP random-direction probe should contain six cases; found $($oopRandomRows.Count)."
}
for ($caseId = 1; $caseId -le 6; $caseId++) {
    if ($oopRandomRows[$caseId - 1] -notmatch ('^{0}(?:\s+-?\d+){{10}}$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP random-direction case $caseId output: $($oopRandomRows[$caseId - 1])"
    }
}

Write-Host 'Compiling and running the direct Turbo Pascal GenerateTransitionTable probe: TRNTBLPRB'
Invoke-DosboxSession 'TRNTBLPRB' @(
    'TPC.EXE /B /EBIN /UBIN TRNTBL.PAS > TRNTBL.LOG',
    'BIN\TRNTBL.EXE'
)
$transitionTableOutputPath = Join-Path $stageRoot 'TRNTBL.OUT'
if (-not (Test-Path -LiteralPath $transitionTableOutputPath -PathType Leaf)) {
    throw "Turbo Pascal transition-table probe did not create TRNTBL.OUT. See $stageRoot\TRNTBL.LOG."
}
$transitionTableRows = [IO.File]::ReadAllLines($transitionTableOutputPath)
if ($transitionTableRows.Count -ne 1501) {
    throw "Turbo Pascal transition-table probe should contain 1501 rows; found $($transitionTableRows.Count)."
}
for ($index = 1; $index -le 1500; $index++) {
    if ($transitionTableRows[$index - 1] -notmatch ('^{0}(?:\s+\d+){{2}}$' -f $index)) {
        throw "Unexpected Turbo Pascal transition-table row $index output: $($transitionTableRows[$index - 1])"
    }
}
if ($transitionTableRows[1500] -notmatch '^SEED(?:\s+\d+){2}$') {
    throw "Unexpected Turbo Pascal transition-table RandSeed output: $($transitionTableRows[1500])"
}

Write-Host 'Compiling and running direct Turbo Pascal OOP parser and line-reader cases: OOPPARSEPRB'
# The 2,837 direct parser/line-reader cases are clock-independent. Compile and
# execute separately so the compiler's DOS allocation history cannot leave the
# oracle process with an empty partial output file; use host speed for runtime.
Invoke-DosboxSession 'OOPPARSE-COMPILE' @('TPC.EXE /B /EBIN /UBIN OOPPARSE.PAS > OOPPARSE.LOG') 'max'
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'OOPPARSE.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\OOPPARSE.EXE. See $stageRoot\OOPPARSE.LOG and $stageRoot\OOPPARSE-COMPILE.LOG."
}
Invoke-DosboxSession 'OOPPARSEPRB' @('BIN\OOPPARSE.EXE') 'max'
$oopParserOutputPath = Join-Path $stageRoot 'OOPPARSE.OUT'
if (-not (Test-Path -LiteralPath $oopParserOutputPath -PathType Leaf)) {
    throw "Turbo Pascal OOP parser probe did not create OOPPARSE.OUT. See $stageRoot\OOPPARSE.LOG."
}
$oopParserRows = [IO.File]::ReadAllLines($oopParserOutputPath)
$oopWordCaseCount = 775
$oopValueCaseCount = 524
$oopLineCaseCount = 1538
if ($oopParserRows.Count -ne ($oopWordCaseCount + $oopValueCaseCount + $oopLineCaseCount)) {
    throw "Turbo Pascal OOP parser probe should contain $($oopWordCaseCount + $oopValueCaseCount + $oopLineCaseCount) rows; found $($oopParserRows.Count)."
}
for ($caseId = 1; $caseId -le $oopWordCaseCount; $caseId++) {
    if ($oopParserRows[$caseId - 1] -notmatch ('^W {0} -?\d+ \d+(?: \d+)*$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP word-parser output for case ${caseId}: $($oopParserRows[$caseId - 1])"
    }
}
for ($caseId = 1; $caseId -le $oopValueCaseCount; $caseId++) {
    $row = $oopParserRows[$oopWordCaseCount + $caseId - 1]
    if ($row -notmatch ('^V {0} -?\d+ -?\d+$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP value-parser output for case ${caseId}: $row"
    }
}
for ($caseId = 1; $caseId -le $oopLineCaseCount; $caseId++) {
    $row = $oopParserRows[$oopWordCaseCount + $oopValueCaseCount + $caseId - 1]
    if ($row -notmatch ('^L {0} \d+ -?\d+(?: \d+)*$' -f $caseId)) {
        throw "Unexpected Turbo Pascal OOP line-reader output for case ${caseId}: $row"
    }
}

Write-Host 'Compiling and running isolated direct Turbo Pascal OOP ANY element-name cases: OOPANYPRB'
$oopAnyCommands = [Collections.Generic.List[string]]::new()
$oopAnyCommands.Add('TPC.EXE /B /EBIN /UBIN OOPANYP.PAS > OOPANYP.LOG')
for ($elementId = 0; $elementId -le 53; $elementId++) {
    $oopAnyCommands.Add(('BIN\OOPANYP.EXE {0}' -f $elementId))
}
# All 54 named-element checks are clock-independent; keep the batch below the
# bounded DOSBox-X session window without changing the tested Pascal routines.
Invoke-DosboxSession 'OOPANYPRB' $oopAnyCommands.ToArray() 'max'
$oopAnyRows = [Collections.Generic.List[string]]::new()
$oopAnyNamedElementCount = 0
for ($elementId = 0; $elementId -le 53; $elementId++) {
    $caseOutputPath = Join-Path $stageRoot ('OOPANY{0:D2}.OUT' -f $elementId)
    if (-not (Test-Path -LiteralPath $caseOutputPath -PathType Leaf)) {
        throw "Turbo Pascal OOP ANY element case $elementId did not create its output file."
    }
    $caseOutput = [IO.File]::ReadAllLines($caseOutputPath)
    if ($caseOutput.Count -ne 2 -or $caseOutput[0] -cne 'started') {
        throw "Unexpected Turbo Pascal OOP ANY element case $elementId output: $([string]::Join('; ', $caseOutput))"
    }
    $fields = @($caseOutput[1] -split '\s+')
    if ($fields.Count -eq 2 -and $fields[0] -eq "$elementId" -and $fields[1] -ceq 'SKIP') {
        $oopAnyRows.Add("$elementId SKIP")
        continue
    }
    if ($fields.Count -ne 4 -or $fields[0] -ne "$elementId" -or
        $fields[1] -notmatch '^[A-Z0-9]{1,50}$' -or $fields[2] -cne '1' -or $fields[3] -cne '0') {
        throw "Turbo Pascal OOP ANY element $elementId did not produce a true match and false miss: $([string]::Join('; ', $caseOutput))"
    }
    $oopAnyNamedElementCount++
    $oopAnyRows.Add([string]::Join(' ', $fields))
}
if ($oopAnyNamedElementCount -ne 42) {
    throw "Expected 42 named Pascal tile elements in IDs 0 through 53, found $oopAnyNamedElementCount."
}
[IO.File]::WriteAllLines((Join-Path $stageRoot 'OOPANY.OUT'), $oopAnyRows, [Text.Encoding]::ASCII)
Write-Host "Turbo Pascal OOP ANY parsing: all $oopAnyNamedElementCount named tile elements match when present and miss when absent."

}
# Compile a non-interrupt wrapper around the original sound timer body only
# after the ordinary Pascal probes have run. This lets the SoundTick probe
# step the actual handler deterministically without installing its DOS vector.
$stagedSoundPath = Join-Path $stageSource 'SOUNDS.PAS'
$stagedSound = [IO.File]::ReadAllText($stagedSoundPath)
$newline = if ($stagedSound.Contains("`r`n")) { "`r`n" } else { "`n" }
$soundInterfaceAnchor = "`tprocedure SoundQueue(priority: integer; pattern: string);"
$soundTimeCallAnchor = 'GetTime(hour, minute, sec, hSec);'
$soundHandlerAnchor = 'procedure SoundTimerHandler;' + $newline + "`tinterrupt;"
$soundVectorAnchor = "`tSetIntVec(`$1C, SoundNewVector);"
if ((-not $stagedSound.Contains($soundInterfaceAnchor)) -or
    (-not $stagedSound.Contains($soundHandlerAnchor)) -or
    (-not $stagedSound.Contains($soundVectorAnchor))) {
    throw 'Could not locate the Sounds unit probe insertion points.'
}
$stagedSound = $stagedSound.Replace(
    $soundInterfaceAnchor,
    $soundInterfaceAnchor + $newline + "`tprocedure SoundProbeTick;" + $newline +
        "`tprocedure SoundProbeSetTime(hour, minute, sec, hSec: word);" + $newline +
        "`tprocedure SoundProbeSetSchedule(startHsecs, stallAfterPoll, stallExtraPits: integer);" + $newline +
        "`tprocedure SoundProbeQueueCapture(enabled: boolean);" + $newline +
        "`tprocedure SoundProbeWriteQueueEvents(filename: string);" + $newline +
        "`tfunction SoundProbeGetQueueEventCount: integer;" + $newline +
        "`tfunction SoundProbeGetScheduleCycleCount: integer;" + $newline +
        "`tfunction SoundProbeGetScheduleCycleHsec(index: integer): integer;"
)
$soundProbeVarAnchor = 'uses Crt, Dos;'
if (-not $stagedSound.Contains($soundProbeVarAnchor)) {
    throw 'Could not locate the Sounds implementation declaration for clock probes.'
}
$soundProbeTimeVars = @'
uses Crt, Dos;

const
    SoundProbeQueueEventCapacity = 64;

type
    TSoundProbeQueueEvent = record
        RequestPriority, RequestLength: integer;
        RequestBytes: array[1..255] of byte;
        ResultPriority, ResultPosition, ResultLength, ResultPlaying: integer;
        ResultBytes: array[1..255] of byte;
    end;
    TSoundProbeQueueEventArray = array[1..SoundProbeQueueEventCapacity] of TSoundProbeQueueEvent;
    PSoundProbeQueueEventArray = ^TSoundProbeQueueEventArray;

var
    SoundProbeTimeEnabled: boolean;
    SoundProbeScheduleEnabled: boolean;
    SoundProbeQueueCaptureEnabled: boolean;
    SoundProbeQueueEventCount: integer;
    SoundProbeQueueEventOverflow: boolean;
    SoundProbeQueueEvents: PSoundProbeQueueEventArray;
    SoundProbeHour, SoundProbeMinute, SoundProbeSecond, SoundProbeHsec: word;
    SoundProbeScheduleStartHsecs, SoundProbeScheduleCurrentHsecs,
        SoundProbeScheduleStallAfterPoll,
        SoundProbeScheduleStallExtraPits, SoundProbeSchedulePollCount,
        SoundProbeScheduleCycleCount: integer;
    SoundProbeScheduleElapsedNanos: longint;
    SoundProbeScheduleCycleHsecs: array[0..4] of integer;

procedure SoundProbeQueueCapture(enabled: boolean);
begin
    if enabled then begin
        if SoundProbeQueueEvents = nil then
            GetMem(SoundProbeQueueEvents, SizeOf(TSoundProbeQueueEventArray));
        SoundProbeQueueEventCount := 0;
        SoundProbeQueueEventOverflow := false;
    end;
    SoundProbeQueueCaptureEnabled := enabled;
end;

procedure SoundProbeCaptureQueue(priority: integer; pattern: string);
var
    i, eventIndex: integer;
begin
    if SoundProbeQueueCaptureEnabled then begin
        if (SoundProbeQueueEventCount < SoundProbeQueueEventCapacity) and
            (Length(pattern) <= 255) and (Length(SoundBuffer) <= 255) then begin
            SoundProbeQueueEventCount := SoundProbeQueueEventCount + 1;
            eventIndex := SoundProbeQueueEventCount;
            with SoundProbeQueueEvents^[eventIndex] do begin
                RequestPriority := priority;
                RequestLength := Length(pattern);
                for i := 1 to RequestLength do
                    RequestBytes[i] := Ord(pattern[i]);
                ResultPriority := SoundCurrentPriority;
                ResultPosition := SoundBufferPos;
                ResultLength := Length(SoundBuffer);
                ResultPlaying := Ord(SoundIsPlaying);
                for i := 1 to ResultLength do
                    ResultBytes[i] := Ord(SoundBuffer[i]);
            end;
        end else
            SoundProbeQueueEventOverflow := true;
    end;
end;

procedure SoundProbeWriteQueueEvents(filename: string);
var
    output: text;
    eventIndex, byteIndex: integer;
begin
    Assign(output, filename);
    Rewrite(output);
    WriteLn(output, SoundProbeQueueEventCount, ' ', Ord(SoundProbeQueueEventOverflow));
    for eventIndex := 1 to SoundProbeQueueEventCount do begin
        with SoundProbeQueueEvents^[eventIndex] do begin
            Write(output, RequestPriority, ' ', RequestLength, ' ');
            for byteIndex := 1 to RequestLength do Write(output, RequestBytes[byteIndex], ' ');
            Write(output, ResultPriority, ' ', ResultPosition, ' ', ResultLength, ' ', ResultPlaying, ' ');
            for byteIndex := 1 to ResultLength do Write(output, ResultBytes[byteIndex], ' ');
            WriteLn(output);
        end;
    end;
    Close(output);
    if SoundProbeQueueEvents <> nil then begin
        FreeMem(SoundProbeQueueEvents, SizeOf(TSoundProbeQueueEventArray));
        SoundProbeQueueEvents := nil;
    end;
end;

procedure SoundProbeSetTime(hour, minute, sec, hSec: word);
begin
    SoundProbeTimeEnabled := true;
    SoundProbeScheduleEnabled := false;
    SoundProbeHour := hour;
    SoundProbeMinute := minute;
    SoundProbeSecond := sec;
    SoundProbeHsec := hSec;
end;

procedure SoundProbeSetSchedule(startHsecs, stallAfterPoll, stallExtraPits: integer);
var
    i, hSecs: integer;
begin
    SoundProbeTimeEnabled := true;
    SoundProbeScheduleEnabled := true;
    SoundProbeScheduleStartHsecs := startHsecs;
    SoundProbeScheduleStallAfterPoll := stallAfterPoll;
    SoundProbeScheduleStallExtraPits := stallExtraPits;
    SoundProbeSchedulePollCount := 0;
    SoundProbeScheduleCycleCount := 0;
    SoundProbeScheduleElapsedNanos := 0;
    for i := 0 to 4 do SoundProbeScheduleCycleHsecs[i] := 0;
    hSecs := startHsecs mod 6000;
    if hSecs < 0 then hSecs := hSecs + 6000;
    SoundProbeScheduleStartHsecs := hSecs;
    SoundProbeScheduleCurrentHsecs := hSecs;
    SoundProbeHour := 0;
    SoundProbeMinute := 0;
    SoundProbeSecond := hSecs div 100;
    SoundProbeHsec := hSecs mod 100;
end;

function SoundProbeGetScheduleCycleCount: integer;
begin
    SoundProbeGetScheduleCycleCount := SoundProbeScheduleCycleCount;
end;

function SoundProbeGetScheduleCycleHsec(index: integer): integer;
begin
    if (index >= 0) and (index <= 4) then
        SoundProbeGetScheduleCycleHsec := SoundProbeScheduleCycleHsecs[index]
    else
        SoundProbeGetScheduleCycleHsec := 0;
end;
'@
$stagedSound = $stagedSound.Replace($soundProbeVarAnchor, $soundProbeTimeVars.TrimEnd())
$soundQueueImplementationStart = $stagedSound.LastIndexOf('procedure SoundQueue(priority: integer; pattern: string);', [StringComparison]::Ordinal)
$soundQueueImplementationEnd = $stagedSound.IndexOf('procedure SoundClearQueue;', $soundQueueImplementationStart, [StringComparison]::Ordinal)
if ($soundQueueImplementationStart -lt 0 -or $soundQueueImplementationEnd -lt 0) {
    throw 'Could not isolate the staged SoundQueue implementation for logical event capture.'
}
$soundQueueImplementation = $stagedSound.Substring($soundQueueImplementationStart, $soundQueueImplementationEnd - $soundQueueImplementationStart)
$soundQueueFinalEnd = $soundQueueImplementation.LastIndexOf('end;', [StringComparison]::Ordinal)
if ($soundQueueFinalEnd -lt 0) { throw 'Could not locate the staged SoundQueue body end for logical event capture.' }
$soundQueueImplementation = $soundQueueImplementation.Insert(
    $soundQueueFinalEnd,
    "`t`tif SoundProbeQueueCaptureEnabled then SoundProbeCaptureQueue(priority, pattern);" + $newline
)
$stagedSound = $stagedSound.Substring(0, $soundQueueImplementationStart) +
    $soundQueueImplementation + $stagedSound.Substring($soundQueueImplementationEnd)
$elapsedRoutineAnchor = 'function SoundHasTimeElapsed(var counter: integer; duration: integer): boolean;'
$elapsedRoutineStart = $stagedSound.LastIndexOf($elapsedRoutineAnchor, [StringComparison]::Ordinal)
if ($elapsedRoutineStart -lt 0) { throw 'Could not locate SoundHasTimeElapsed for deterministic clock injection.' }
$soundCheckRoutineStart = $stagedSound.LastIndexOf('procedure SoundCheckTimeIntr;', $elapsedRoutineStart, [StringComparison]::Ordinal)
if ($soundCheckRoutineStart -lt 0) { throw 'Could not locate SoundCheckTimeIntr for deterministic clock injection.' }
$soundCheckGetTimeIndex = $stagedSound.IndexOf($soundTimeCallAnchor, $soundCheckRoutineStart, [StringComparison]::Ordinal)
if ($soundCheckGetTimeIndex -lt 0) { throw 'Could not locate the BIOS/PIT handoff GetTime call for deterministic injection.' }
$soundCheckProbeGetTime = @'
if SoundProbeTimeEnabled then begin
                hour := SoundProbeHour;
                minute := SoundProbeMinute;
                sec := SoundProbeSecond;
                hSec := SoundProbeHsec;
            end else GetTime(hour, minute, sec, hSec);
'@
$stagedSound = $stagedSound.Remove($soundCheckGetTimeIndex, $soundTimeCallAnchor.Length).Insert(
    $soundCheckGetTimeIndex, $soundCheckProbeGetTime.TrimEnd()
)
$elapsedRoutineStart = $stagedSound.LastIndexOf($elapsedRoutineAnchor, [StringComparison]::Ordinal)
if ($elapsedRoutineStart -lt 0) { throw 'Could not relocate SoundHasTimeElapsed after injecting its paired clock source.' }
$elapsedGetTimeIndex = $stagedSound.IndexOf($soundTimeCallAnchor, $elapsedRoutineStart, [StringComparison]::Ordinal)
if ($elapsedGetTimeIndex -lt 0) { throw 'Could not locate the elapsed-check GetTime call for deterministic injection.' }
$soundProbeGetTime = @'
if SoundProbeTimeEnabled then begin
                hour := SoundProbeHour;
                minute := SoundProbeMinute;
                sec := SoundProbeSecond;
                hSec := SoundProbeHsec;
            end else GetTime(hour, minute, sec, hSec);
'@
$stagedSound = $stagedSound.Remove($elapsedGetTimeIndex, $soundTimeCallAnchor.Length).Insert(
    $elapsedGetTimeIndex, $soundProbeGetTime.TrimEnd()
)
$soundTimerStart = $stagedSound.IndexOf('procedure SoundTimerHandler;', $elapsedRoutineStart, [StringComparison]::Ordinal)
if ($soundTimerStart -lt 0) { throw 'Could not locate SoundTimerHandler after the elapsed-check routine.' }
$elapsedRoutine = $stagedSound.Substring($elapsedRoutineStart, $soundTimerStart - $elapsedRoutineStart)
$elapsedFinalEnd = $elapsedRoutine.LastIndexOf('end;', [StringComparison]::Ordinal)
if ($elapsedFinalEnd -lt 0) { throw 'Could not locate the end of SoundHasTimeElapsed for schedule instrumentation.' }
$elapsedHookLineStart = $elapsedRoutine.LastIndexOf($newline, $elapsedFinalEnd, [StringComparison]::Ordinal) + $newline.Length
$soundScheduleHook = @'
		if SoundProbeScheduleEnabled then begin
			SoundProbeSchedulePollCount := SoundProbeSchedulePollCount + 1;
			if hSecsDiff >= duration then begin
				if SoundProbeScheduleCycleCount <= 4 then
					SoundProbeScheduleCycleHsecs[SoundProbeScheduleCycleCount] := hSecsTotal;
				SoundProbeScheduleCycleCount := SoundProbeScheduleCycleCount + 1;
			end;
			SoundProbeScheduleElapsedNanos := SoundProbeScheduleElapsedNanos + 54924578;
			if (SoundProbeScheduleStallAfterPoll > 0) and
				(SoundProbeSchedulePollCount = SoundProbeScheduleStallAfterPoll) then
				SoundProbeScheduleElapsedNanos := SoundProbeScheduleElapsedNanos +
					(54924578 * SoundProbeScheduleStallExtraPits);
		SoundProbeScheduleCurrentHsecs :=
			(SoundProbeScheduleStartHsecs + (SoundProbeScheduleElapsedNanos div 10000000)) mod 6000;
		SoundProbeSecond := SoundProbeScheduleCurrentHsecs div 100;
		SoundProbeHsec := SoundProbeScheduleCurrentHsecs mod 100;
	end;
'@
$stagedSound = $stagedSound.Insert(
    $elapsedRoutineStart + $elapsedHookLineStart,
    $soundScheduleHook.TrimEnd() + $newline
)
$stagedSound = $stagedSound.Replace(
    $soundHandlerAnchor,
    'procedure SoundTimerHandler;'
)
$stagedSound = $stagedSound.Replace($soundVectorAnchor, '')
$soundProbeHelper = @'
procedure SoundProbeTick;
begin
	SoundTimerHandler;
end;

function SoundProbeGetQueueEventCount: integer;
begin
	SoundProbeGetQueueEventCount := SoundProbeQueueEventCount;
end;

'@
$soundUninstallIndex = $stagedSound.LastIndexOf('procedure SoundUninstall;')
if ($soundUninstallIndex -lt 0) { throw 'Could not locate the Sounds unit implementation insertion point.' }
$stagedSound = $stagedSound.Insert($soundUninstallIndex, $soundProbeHelper)
[IO.File]::WriteAllText($stagedSoundPath, $stagedSound, [Text.UTF8Encoding]::new($false))
$snapshotExt = @'
unit SnapExt;

interface

uses GameVars;

procedure SnapshotExtWriteLifecycleTail(var output: text);

implementation

uses Sounds;

procedure SnapshotExtWriteLifecycleTail(var output: text);
var
	byteIndex: integer;
begin
	Write(output, SoundProbeGetQueueEventCount, ' ', Length(World.Info.Name), ' ');
	for byteIndex := 1 to Length(World.Info.Name) do
		Write(output, Ord(World.Info.Name[byteIndex]), ' ');
	Write(output, Length(Board.Name), ' ');
	for byteIndex := 1 to Length(Board.Name) do
		Write(output, Ord(Board.Name[byteIndex]), ' ');
end;

end.
'@
$snapshotExtPath = Join-Path $stageSource 'SNAPEXT.PAS'
[IO.File]::WriteAllText($snapshotExtPath, $snapshotExt, [Text.UTF8Encoding]::new($false))
$stagedGamePath = Join-Path $stageSource 'GAME.PAS'
$stagedGame = [IO.File]::ReadAllText($stagedGamePath)
$gameUsesAnchor = 'uses Dos, Crt, Video, Sounds, Input, Elements, Editor, Oop;'
if ([regex]::Matches($stagedGame, [regex]::Escape($gameUsesAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the Game unit uses clause for the integrated snapshot extension.'
}
$stagedGame = $stagedGame.Replace($gameUsesAnchor, 'uses Dos, Crt, Video, Sounds, Input, Elements, Editor, Oop, SnapExt;')
$snapshotFieldCountAnchor = '(liveStatCount * liveStatCount) + totalScriptBytes + 8 + Length(SoundBuffer) + 2;'
if ([regex]::Matches($stagedGame, [regex]::Escape($snapshotFieldCountAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the Game snapshot field-count expression.'
}
$stagedGame = $stagedGame.Replace(
    $snapshotFieldCountAnchor,
    '(liveStatCount * liveStatCount) + totalScriptBytes + 8 + Length(SoundBuffer) + 2 + 3 +' +
        "`r`n`t`t`tLength(World.Info.Name) + Length(Board.Name);"
)
$snapshotTailAnchor = "Write(output, GameLoopProbeCellWriteCount, ' ', Ord(GameLoopProbeCellWriteOverflow), ' ');"
if ([regex]::Matches($stagedGame, [regex]::Escape($snapshotTailAnchor)).Count -ne 1) {
    throw 'Could not uniquely locate the Game snapshot lifecycle-tail insertion point.'
}
$stagedGame = $stagedGame.Replace(
    $snapshotTailAnchor,
    $snapshotTailAnchor + "`r`n`t`tSnapshotExtWriteLifecycleTail(output);"
)
[IO.File]::WriteAllText($stagedGamePath, $stagedGame, [Text.UTF8Encoding]::new($false))
if (-not $IntegratedF03Only) {
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SOUNDTIK.PAS') -Destination (Join-Path $stageRoot 'SOUNDTIK.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SOUNDCLK.PAS') -Destination (Join-Path $stageRoot 'SOUNDCLK.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SOUNDCNT.PAS') -Destination (Join-Path $stageRoot 'SOUNDCNT.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TIMLIM.PAS') -Destination (Join-Path $stageRoot 'TIMLIM.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'GAMESCHD.PAS') -Destination (Join-Path $stageRoot 'GAMESCHD.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'INTEGPRB.PAS') -Destination (Join-Path $stageRoot 'INTEGPRB.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'TITLEIN.PAS') -Destination (Join-Path $stageRoot 'TITLEIN.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DEMOINT.PAS') -Destination (Join-Path $stageRoot 'DEMOINT.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'MOTIONIN.PAS') -Destination (Join-Path $stageRoot 'MOTIONIN.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'COMBATIN.PAS') -Destination (Join-Path $stageRoot 'COMBATIN.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'STATORD.PAS') -Destination (Join-Path $stageRoot 'STATORD.PAS')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BOARDPASSIN.PAS') -Destination (Join-Path $stageRoot 'BRDPASS.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal time-limit countdown probe: TIMLIM'
Invoke-DosboxSession 'TIMLIM-COMPILE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC TIMLIM.PAS > TIMLIM-COMPILE.LOG'
) 'max'
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'TIMLIM.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\TIMLIM.EXE. See $stageRoot\TIMLIM-COMPILE.LOG."
}
Invoke-DosboxSession 'TIMLIM' @('BIN\TIMLIM.EXE') 'max'
Write-Host 'Compiling and running direct Turbo Pascal sound-tick probe: SOUNDTIK'
Invoke-DosboxSession 'SOUNDTIK' @(
    'TPC.EXE /B /EBIN /ISRC /USRC SOUNDTIK.PAS > SOUNDTIK.LOG',
    'BIN\SOUNDTIK.EXE'
)
Write-Host 'Compiling and running the direct Turbo Pascal sound-clock probe: SOUNDCLK'
Invoke-DosboxSession 'SOUNDCLK' @(
    'TPC.EXE /EBIN /ISRC /USRC SOUNDCLK.PAS > SOUNDCLK.LOG',
    'BIN\SOUNDCLK.EXE'
)
Write-Host 'Compiling and running the direct Turbo Pascal BIOS/PIT clock-handoff probe: SOUNDCNT'
Invoke-DosboxSession 'SOUNDCNT' @(
    'TPC.EXE /EBIN /ISRC /USRC SOUNDCNT.PAS > SOUNDCNT.LOG',
    'BIN\SOUNDCNT.EXE'
)
Write-Host 'Compiling and running direct Turbo Pascal game-scheduler probe: GAMESCHD'
Invoke-DosboxSession 'GAMESCHD-COMPILE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC GAMESCHD.PAS > GAMESCHD-COMPILE.LOG'
)
Invoke-DosboxSession 'GAMESCHD' @('BIN\GAMESCHD.EXE')
Write-Host 'Compiling and running integrated Turbo Pascal gameplay probe: INTEGPRB'
Invoke-DosboxSession 'INTEGPRB-COMPILE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC INTEGPRB.PAS > INTEGPRB-COMPILE.LOG'
)
# Run the heap-sensitive replay in a fresh DOSBox session. Leaving Turbo Pascal's
# compiler process in the same DOS session changes the inherited DOS allocator
# history and makes the probe's post-loop capture intermittently terminate.
Invoke-DosboxSession 'INTEGPRB' @('BIN\INTEGPRB.EXE')
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGPR.OUT') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEGPR.OUT. See $stageRoot\INTEGPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGSND.OUT') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEGSND.OUT. See $stageRoot\INTEGPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGCEL.OUT') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEGCEL.OUT. See $stageRoot\INTEGPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGSAV.SAV') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEGSAV.SAV. See $stageRoot\INTEGPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGLOD.OUT') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEGLOD.OUT. See $stageRoot\INTEGPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEG2SV.SAV') -PathType Leaf)) {
    throw "Integrated Pascal gameplay probe did not write INTEG2SV.SAV after reloading INTEGSAV.SAV. See $stageRoot\INTEGPRB.LOG."
}
$syntheticReplayRoot = Join-Path $stageRoot 'integrated-synthetic'
New-Item -ItemType Directory -Force -Path $syntheticReplayRoot | Out-Null
foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
    Copy-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Destination (Join-Path $syntheticReplayRoot $fixtureOutput)
}
Write-Host 'Compiling the direct Pascal DEMO traversal replay: DEMOINT'
Invoke-DosboxSession 'DEMOINT-COMPILE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC DEMOINT.PAS > DEMOINT-COMPILE.LOG'
)
Write-Host 'Running the heap-sensitive Pascal DEMO traversal replay in a fresh DOSBox-X session'
Invoke-DosboxSession 'DEMOINT' @('BIN\DEMOINT.EXE')
foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
        throw "Pascal DEMO traversal replay did not write $fixtureOutput. See $stageRoot\DEMOINT.LOG."
    }
}
$demoReplayRoot = Join-Path $stageRoot 'integrated-demo'
New-Item -ItemType Directory -Force -Path $demoReplayRoot | Out-Null
foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
    Copy-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Destination (Join-Path $demoReplayRoot $fixtureOutput)
}

# Exercise the original nested EditorFloodFill routine directly. The test-only
# EditorLoop insertion bypasses menu/input handling and returns immediately.
$stagedEditorPath = Join-Path $stageSource 'EDITOR.PAS'
$stagedEditor = [IO.File]::ReadAllText($stagedEditorPath)
$editorSourceOriginal = $stagedEditor
$editorFillCallAnchor = 'copiedTile.Color := $0F;'
$editorFillCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorFillCallIndex -lt 0) { throw 'Could not locate the EditorLoop state setup for the Pascal flood-fill probe.' }
$editorFillCallEnd = $editorFillCallIndex + $editorFillCallAnchor.Length
$stagedEditor = $stagedEditor.Insert(
    $editorFillCallEnd,
    "`r`n`t`tEditorFloodFill(30, 12, Board.Tiles[30][12]);`r`n`t`tExit;"
)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDITORFL.PAS') -Destination (Join-Path $stageRoot 'EDITORFL.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal editor flood-fill probe: EDITORFL'
Invoke-DosboxSession 'EDITORFL' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDITORFL.PAS > EDITORFL.LOG',
    'BIN\EDITORFL.EXE'
)

[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
$stagedEditor = $editorSourceOriginal
$editorFillCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorFillCallIndex -lt 0) { throw 'Could not locate the EditorLoop state setup for the Pascal queue-wrap probe.' }
$editorFillCallEnd = $editorFillCallIndex + $editorFillCallAnchor.Length
$stagedEditor = $stagedEditor.Insert(
    $editorFillCallEnd,
    "`r`n`t`tEditorFloodFill(30, 1, Board.Tiles[30][1]);`r`n`t`tExit;"
)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDFLDOVR.PAS') -Destination (Join-Path $stageRoot 'EDFLDOVR.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal editor queue-wrap probe: EDFLDOVR'
Invoke-DosboxSession 'EDFLDOVR' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDFLDOVR.PAS > EDFLDOVR.LOG',
    'BIN\EDFLDOVR.EXE'
)

[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
$stagedEditor = $editorSourceOriginal
$editorFillCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorFillCallIndex -lt 0) { throw 'Could not locate the EditorLoop state setup for the Pascal dense-queue probe.' }
$editorFillCallEnd = $editorFillCallIndex + $editorFillCallAnchor.Length
$stagedEditor = $stagedEditor.Insert(
    $editorFillCallEnd,
    "`r`n`t`tEditorFloodFill(28, 12, Board.Tiles[28][12]);`r`n`t`tExit;"
)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDFLDQ17.PAS') -Destination (Join-Path $stageRoot 'EDFLDQ17.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal dense editor queue probe: EDFLDQ17'
Invoke-DosboxSession 'EDFLDQ17' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDFLDQ17.PAS > EDFLDQ17.LOG',
    'BIN\EDFLDQ17.EXE'
)

[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
$stagedEditor = $editorSourceOriginal
$editorFillCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorFillCallIndex -lt 0) { throw 'Could not locate the EditorLoop state setup for the Pascal full-board fill probe.' }
$editorFillCallEnd = $editorFillCallIndex + $editorFillCallAnchor.Length
$stagedEditor = $stagedEditor.Insert(
    $editorFillCallEnd,
    "`r`n`t`tEditorFloodFill(30, 12, Board.Tiles[30][12]);`r`n`t`tExit;"
)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDFLDFUL.PAS') -Destination (Join-Path $stageRoot 'EDFLDFUL.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal full-board editor fill probe: EDFLDFUL'
Invoke-DosboxSession 'EDFLDFUL' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDFLDFUL.PAS > EDFLDFUL.LOG',
    'BIN\EDFLDFUL.EXE'
)
[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))

# Compare the actual nested EditorPlaceTile cases against extracted Android
# placement/paste helpers, using the same board-preparation path in both.
# Run after EditorLoop initializes its locals but before the full redraw so this
# helper probe does not depend on VGA/transition state or the interactive loop.
$editorPlacementAnchor = "`t`tEditorDrawRefresh;`r`n`t	if World.BoardCount = 0 then"
$editorPlacementIndex = $editorSourceOriginal.IndexOf($editorPlacementAnchor, [StringComparison]::Ordinal)
if ($editorPlacementIndex -lt 0) { throw 'Could not locate the EditorLoop setup for the Pascal editor-placement probe.' }
$stagedEditor = $editorSourceOriginal
$editorPlacementCode = @'
		cursorPattern := 2;
		cursorColor := $0E;
		wasModified := false;
		EditorPlaceTile(30, 12);
		Board.Stats[0].P1 := Ord(wasModified);

		wasModified := false;
		EditorPlaceTile(31, 12);
		Board.Stats[0].P2 := Ord(wasModified);

		cursorPattern := EditorPatternCount + 1;
		copiedHasStat := false;
		copiedTile.Element := E_WATER;
		copiedTile.Color := $7F;
		wasModified := false;
		EditorPlaceTile(32, 12);
		Board.Stats[0].P3 := Ord(wasModified);

		Board.StatCount := MAX_STAT;
		Board.Tiles[34][12].Element := E_SOLID;
		Board.Tiles[34][12].Color := $0F;
		cursorPattern := EditorPatternCount + 1;
		copiedHasStat := true;
		copiedTile.Element := E_WATER;
		copiedTile.Color := $17;
		wasModified := false;
		EditorPlaceTile(34, 12);
		Board.Stats[0].DataPos := Ord(wasModified);

		Exit;

'@
$editorPlacementIndex = $stagedEditor.IndexOf($editorPlacementAnchor, [StringComparison]::Ordinal)
$stagedEditor = $stagedEditor.Insert($editorPlacementIndex, $editorPlacementCode)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDPLACE.PAS') -Destination (Join-Path $stageRoot 'EDPLACE.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal editor placement/paste probe: EDPLACE'
Invoke-DosboxSession 'EDPLACE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDPLACE.PAS > EDPLACE.LOG',
    'BIN\EDPLACE.EXE'
)
[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))

# This separate probe calls the same Pascal board-preparation and AddStat
# routines that EditorPlaceTile invokes, keeping the successful script copy
# independent from EditorLoop's local fixture state.
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDSTAT.PAS') -Destination (Join-Path $stageRoot 'EDSTAT.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal successful stat/script paste probe: EDSTAT'
Invoke-DosboxSession 'EDSTAT' @(
    'TPC.EXE /B /EBIN /ISRC /USRC EDSTAT.PAS > EDSTAT.LOG',
    'BIN\EDSTAT.EXE'
)
[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
$editorSetCopyOutputPath = Invoke-EditorSetCopyProbe

# Exercise the original nested EditorTransferBoard routine through the real
# Pascal EditorLoop. The staging copy supplies menu/filename choices, releases
# a preallocated heap sink after BoardClose only for the one-byte header case,
# and substitutes the post-Escape state at the error-dialog boundary. The sink
# keeps error-window allocations out of the just-freed BoardData block; it does
# not modify EditorTransferBoard, IOResult checks, file reads, BoardCreate, or
# BoardOpen. The modal acknowledgement interaction is skipped.
$shortPayloadBrd = [byte[]]@(0x04, 0x00, 0x10, 0x20)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'SHORTPAY.BRD'), $shortPayloadBrd)
$emptyHeaderBrd = [byte[]]@()
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'EMPTY.BRD'), $emptyHeaderBrd)
$shortHeaderBrd = [byte[]]@(0x03)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'SHORTHD.BRD'), $shortHeaderBrd)
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'PAYZERO.BRD'), [byte[]]@(0x04, 0x00))
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'PAYONE.BRD'), [byte[]]@(0x04, 0x00, 0x10))
[IO.File]::WriteAllBytes((Join-Path $stageRoot 'PAYTHREE.BRD'), [byte[]]@(0x04, 0x00, 0x10, 0x20, 0x30))
$stagedEditor = $editorSourceOriginal
$transferChoiceAnchor = "SidebarPromptChoice(true, 3, 'Transfer board:', 'Import Export', i);"
$transferFilenameAnchor = "SidebarPromptString('Import board', '.BRD', SavedBoardFileName, PROMPT_ALPHANUM);"
if (-not $stagedEditor.Contains($transferChoiceAnchor) -or -not $stagedEditor.Contains($transferFilenameAnchor)) {
    throw 'Could not locate the EditorTransferBoard prompt inputs for controlled direct execution.'
}
$stagedEditor = $stagedEditor.Replace($transferChoiceAnchor, 'i := 0;')
$stagedEditor = $stagedEditor.Replace($transferFilenameAnchor, 'SavedBoardFileName := World.Info.Name;')
$transferRoutineStart = $stagedEditor.IndexOf('procedure EditorTransferBoard;', [StringComparison]::Ordinal)
if ($transferRoutineStart -lt 0) { throw 'Could not locate EditorTransferBoard for the controlled short-header allocation history.' }
$transferRoutineEnd = $stagedEditor.IndexOf('TransferEnd:', $transferRoutineStart, [StringComparison]::Ordinal)
if ($transferRoutineEnd -lt 0) { throw 'Could not isolate EditorTransferBoard for the controlled short-header allocation history.' }
$transferRoutine = $stagedEditor.Substring($transferRoutineStart, $transferRoutineEnd - $transferRoutineStart)
$sinkReleasePattern = [regex]::new('BoardClose;(\r?\n)([ \t]*)FreeMem\(World\.BoardData\[World\.Info\.CurrentBoard\], World\.BoardLen\[World\.Info\.CurrentBoard\]\);')
$sinkReleaseMatch = $sinkReleasePattern.Match($transferRoutine)
if (-not $sinkReleaseMatch.Success) {
    throw 'Could not locate the import BoardClose/free boundary for the short-header heap sink.'
}
$sinkReleaseIndent = $sinkReleaseMatch.Groups[2].Value
$sinkRelease = 'BoardClose;' + $sinkReleaseMatch.Groups[1].Value + $sinkReleaseIndent +
    "if (World.Info.Name = 'SHORTHD') or (World.Info.Name = 'EMPTY') then FreeMem(World.BoardData[1], 60000);" +
    $sinkReleaseMatch.Groups[1].Value + $sinkReleaseIndent + $sinkReleaseMatch.Groups[0].Value.Substring(
        ('BoardClose;' + $sinkReleaseMatch.Groups[1].Value + $sinkReleaseIndent).Length)
$transferRoutine = $transferRoutine.Remove($sinkReleaseMatch.Index, $sinkReleaseMatch.Length).Insert($sinkReleaseMatch.Index, $sinkRelease)
$stagedEditor = $stagedEditor.Remove($transferRoutineStart, $transferRoutineEnd - $transferRoutineStart).Insert($transferRoutineStart, $transferRoutine)
$editorTransferCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorTransferCallIndex -lt 0) { throw 'Could not locate the EditorLoop state setup for the direct board-transfer probe.' }
$editorTransferCallEnd = $editorTransferCallIndex + $editorFillCallAnchor.Length
$stagedEditor = $stagedEditor.Insert(
    $editorTransferCallEnd,
    "`r`n`t`tEditorTransferBoard;`r`n`t`tExit;"
)
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))
$stagedGamePath = Join-Path $stageSource 'GAME.PAS'
$stagedGameBeforeBrdProbe = [IO.File]::ReadAllText($stagedGamePath)
$errorDialogSelectAnchor = 'TextWindowSelect(textWindow, false, false);'
if (-not $stagedGameBeforeBrdProbe.Contains($errorDialogSelectAnchor)) {
    throw 'Could not locate the DisplayIOError acknowledgement input for the direct board-transfer probe.'
}
$stagedGameForBrdProbe = $stagedGameBeforeBrdProbe.Replace(
    $errorDialogSelectAnchor,
    'TextWindowRejected := true; InputKeyPressed := #0;'
)
[IO.File]::WriteAllText($stagedGamePath, $stagedGameForBrdProbe, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'BRDXFER.PAS') -Destination (Join-Path $stageRoot 'BRDXFER.PAS')
Write-Host 'Compiling and running the direct Turbo Pascal short-payload editor import probe: BRDXFER'
Invoke-DosboxSession 'BRDXFER-COMPILE' @(
    'TPC.EXE /B /EBIN /ISRC /USRC BRDXFER.PAS > BRDXFER.LOG'
)
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'BRDXFER.EXE') -PathType Leaf)) {
    throw "Turbo Pascal did not produce BIN\BRDXFER.EXE. See $stageRoot\BRDXFER.LOG and $stageRoot\BRDXFER-COMPILE.LOG."
}
# The imported board's deliberately short payload exercises original
# IOResult/BoardCreate behavior. The separate one-byte header run uses a
# controlled free sink so the error-window allocation history does not overwrite
# the just-freed board buffer before the original BoardOpen. Each run starts in
# a fresh maximum-speed DOSBox-X session.
Invoke-DosboxSession 'BRDXFER-RUN' @('BIN\BRDXFER.EXE SHORTPAY BRDXFER.OUT') 'max'
Write-Host 'Running the direct Turbo Pascal one-byte .BRD header import with controlled heap history: BRDXFER'
Invoke-DosboxSession 'BRDXFER-HEADER-RUN' @('BIN\BRDXFER.EXE SHORTHD BRDHDR.OUT') 'max'
Write-Host 'Running direct Turbo Pascal empty-header .BRD import with controlled heap history: BRDXFER'
Invoke-DosboxSession 'BRDXFER-EMPTY-HEADER-RUN' @('BIN\BRDXFER.EXE EMPTY EMPTY.OUT') 'max'
Write-Host 'Running direct Turbo Pascal zero-byte .BRD payload import: BRDXFER'
Invoke-DosboxSession 'BRDXFER-PAYLOAD-ZERO-RUN' @('BIN\BRDXFER.EXE PAYZERO PAYZERO.OUT') 'max'
Write-Host 'Running direct Turbo Pascal one-byte .BRD payload import: BRDXFER'
Invoke-DosboxSession 'BRDXFER-PAYLOAD-ONE-RUN' @('BIN\BRDXFER.EXE PAYONE PAYONE.OUT') 'max'
Write-Host 'Running direct Turbo Pascal three-byte .BRD payload import: BRDXFER'
Invoke-DosboxSession 'BRDXFER-PAYLOAD-THREE-RUN' @('BIN\BRDXFER.EXE PAYTHREE PAYTHREE.OUT') 'max'
[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($stagedGamePath, $stagedGameBeforeBrdProbe, [Text.UTF8Encoding]::new($false))

# Execute the original nested EditorEditBoardInfo routine using deterministic
# selection and prompt input. The routes cover rows 1-9, including the four
# board-neighbor selectors and the row-9 historical dirty-state omission. All
# board-info gameplay semantics stay compiled from Pascal.
$stagedEditor = [IO.File]::ReadAllText($stagedEditorPath)
$editorDirtyVarAnchor = "`t`twasModified: boolean;"
if (-not $stagedEditor.Contains($editorDirtyVarAnchor)) {
    throw 'Could not locate EditorLoop dirty-state declaration for EDBINFO capture.'
}
$stagedEditor = $stagedEditor.Replace($editorDirtyVarAnchor,
    $editorDirtyVarAnchor + "`r`n`t`teditorBoardInfoProbeFile: text;`r`n`t`teditorBoardInfoAppendNorth: integer;")
$neighborAppendPattern = '(?m)^(?<indent>[ \t]*)if Board\.Info\.NeighborBoards\[state\.LinePos - 4\] > World\.BoardCount then\r?\n(?<bodyIndent>[ \t]*)EditorAppendBoard;'
$neighborAppendMatch = [regex]::Match($stagedEditor, $neighborAppendPattern)
if (-not $neighborAppendMatch.Success) {
    throw 'Could not locate EditorEditBoardInfo neighbor-to-append branch for EDBAPP capture.'
}
$neighborAppendIndent = $neighborAppendMatch.Groups['bodyIndent'].Value
$neighborAppendReplacement = $neighborAppendMatch.Groups['indent'].Value +
    'if Board.Info.NeighborBoards[state.LinePos - 4] > World.BoardCount then begin' + "`r`n" +
    $neighborAppendIndent + 'editorBoardInfoAppendNorth := Board.Info.NeighborBoards[state.LinePos - 4];' + "`r`n" +
    $neighborAppendIndent + 'EditorAppendBoard;' + "`r`n" +
    $neighborAppendMatch.Groups['indent'].Value + 'end;'
$stagedEditor = $stagedEditor.Remove($neighborAppendMatch.Index, $neighborAppendMatch.Length).Insert($neighborAppendMatch.Index, $neighborAppendReplacement)
$editorInfoCallIndex = $stagedEditor.LastIndexOf($editorFillCallAnchor, [StringComparison]::Ordinal)
if ($editorInfoCallIndex -lt 0) { throw 'Could not locate EditorLoop state setup for EDBINFO.' }
$editorInfoCallEnd = $editorInfoCallIndex + $editorFillCallAnchor.Length
$editorInfoCapture = @'

		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoMode := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeAutoEscape := false;
		TextWindowProbeInjectEscape := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBINFO.OUT');
		Rewrite(editorBoardInfoProbeFile);
		WriteLn(editorBoardInfoProbeFile, Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle), ' ', Ord(Board.Info.ReenterWhenZapped));
		Close(editorBoardInfoProbeFile);
		Board.Info.MaxShots := 12;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 1;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBTIME.OUT');
		Rewrite(editorBoardInfoProbeFile);
		WriteLn(editorBoardInfoProbeFile, Board.Info.TimeLimitSec, ' ', Board.Info.MaxShots, ' ',
			Ord(Board.Info.IsDark), ' ', Ord(Board.Info.ReenterWhenZapped), ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		World.BoardCount := 3;
		World.Info.CurrentBoard := 0;
		Board.Name := 'SECOND';
		GetMem(World.BoardData[1], SizeOf(Board.Name));
		Move(Board.Name, World.BoardData[1]^, SizeOf(Board.Name));
		World.BoardLen[1] := SizeOf(Board.Name);
		Board.Name := 'THIRD';
		GetMem(World.BoardData[2], SizeOf(Board.Name));
		Move(Board.Name, World.BoardData[2]^, SizeOf(Board.Name));
		World.BoardLen[2] := SizeOf(Board.Name);
		Board.Name := 'FOURTH';
		GetMem(World.BoardData[3], SizeOf(Board.Name));
		Move(Board.Name, World.BoardData[3]^, SizeOf(Board.Name));
		World.BoardLen[3] := SizeOf(Board.Name);
		Board.Name := '';
		World.Info.CurrentBoard := 0;
		Board.Info.MaxShots := 12;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 0;
		Board.Info.NeighborBoards[0] := 3;
		Board.Info.NeighborBoards[1] := 3;
		Board.Info.NeighborBoards[2] := 3;
		Board.Info.NeighborBoards[3] := 3;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 2;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoSelectorStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeBoardInfoWrongSelectorTitle := false;
		for i := 1 to 5 do
			EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBNEI.OUT');
		Rewrite(editorBoardInfoProbeFile);
		WriteLn(editorBoardInfoProbeFile, Board.Info.NeighborBoards[0], ' ',
			Board.Info.NeighborBoards[1], ' ', Board.Info.NeighborBoards[2], ' ',
			Board.Info.NeighborBoards[3], ' ', Ord(wasModified), ' ', World.BoardCount, ' ',
			World.Info.CurrentBoard, ' ', TextWindowProbeBoardInfoStep, ' ',
			TextWindowProbeBoardInfoSelectorStep, ' ', Ord(TextWindowProbeBoardInfoWrongTitle), ' ',
			Ord(TextWindowProbeBoardInfoWrongSelectorTitle));
		Close(editorBoardInfoProbeFile);
		Board.Name := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwx';
		Board.Info.MaxShots := 37;
		Board.Info.IsDark := true;
		Board.Info.NeighborBoards[0] := 1;
		Board.Info.NeighborBoards[1] := 2;
		Board.Info.NeighborBoards[2] := 3;
		Board.Info.NeighborBoards[3] := 0;
		Board.Info.ReenterWhenZapped := true;
		Board.Info.TimeLimitSec := 321;
		World.Info.CurrentBoard := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 3;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBTITL.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, Length(Board.Name));
		for i := 1 to 50 do
			Write(editorBoardInfoProbeFile, ' ', Ord(Board.Name[i]));
		WriteLn(editorBoardInfoProbeFile, ' ', Ord(wasModified), ' ', Board.Info.MaxShots, ' ',
			Ord(Board.Info.IsDark), ' ', Board.Info.NeighborBoards[0], ' ',
			Board.Info.NeighborBoards[1], ' ', Board.Info.NeighborBoards[2], ' ',
			Board.Info.NeighborBoards[3], ' ', Ord(Board.Info.ReenterWhenZapped), ' ',
			Board.Info.TimeLimitSec, ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		Board.Name := 'PROBE';
		Board.Info.MaxShots := 37;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 4;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBCAN.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, Board.Info.MaxShots, ' ', Ord(wasModified), ' ',
			TextWindowProbeBoardInfoStep, ' ', Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.TimeLimitSec := 321;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 5;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.TimeLimitSec, ' ', Ord(wasModified), ' ',
			TextWindowProbeBoardInfoStep, ' ', Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		Board.Name := 'PROBE';
		Board.Info.MaxShots := 37;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 6;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBLIM.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.TimeLimitSec := -32768;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 7;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Write(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.TimeLimitSec := 32767;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 8;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 9;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBOOR.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 12;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Write(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.TimeLimitSec := 123;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 10;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Write(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.TimeLimitSec := -123;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 11;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 13;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		Write(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := 123;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 14;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		EditorEditBoardInfo;
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := 123;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 15;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeBoardInfoValCode := 0;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBVAL.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoValCode, ' ',
			TextWindowProbeBoardInfoStep, ' ', Ord(TextWindowProbeBoardInfoWrongTitle));
		Board.Info.MaxShots := 37;
		Board.Info.TimeLimitSec := -123;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 17;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeBoardInfoValCode := 0;
		EditorEditBoardInfo;
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Board.Info.TimeLimitSec, ' ',
			Ord(wasModified), ' ', TextWindowProbeBoardInfoValCode, ' ',
			TextWindowProbeBoardInfoStep, ' ', Ord(TextWindowProbeBoardInfoWrongTitle));
		Close(editorBoardInfoProbeFile);
		Board.Name := 'SOURCE00';
		Board.Info.MaxShots := 12;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 0;
		Board.Info.NeighborBoards[0] := 3;
		Board.Info.NeighborBoards[1] := 0;
		Board.Info.NeighborBoards[2] := 0;
		Board.Info.NeighborBoards[3] := 0;
		World.Info.CurrentBoard := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 16;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoSelectorStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeBoardInfoWrongSelectorTitle := false;
		editorBoardInfoAppendNorth := 0;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBAPP.OUT');
		Rewrite(editorBoardInfoProbeFile);
		Write(editorBoardInfoProbeFile, editorBoardInfoAppendNorth, ' ', World.BoardCount, ' ',
			World.Info.CurrentBoard, ' ', editorBoardInfoAppendNorth, ' ', World.BoardLen[4], ' ',
			Board.StatCount, ' ', Length(Board.Name));
		for i := 1 to Length(Board.Name) do
			Write(editorBoardInfoProbeFile, ' ', Ord(Board.Name[i]));
		WriteLn(editorBoardInfoProbeFile, ' ', Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
			Ord(Board.Info.ReenterWhenZapped), ' ', Board.Info.TimeLimitSec, ' ', Ord(wasModified), ' ',
			Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color, ' ',
			TextWindowProbeBoardInfoStep, ' ', TextWindowProbeBoardInfoSelectorStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle), ' ', Ord(TextWindowProbeBoardInfoWrongSelectorTitle));
		Close(editorBoardInfoProbeFile);
		World.BoardCount := 3;
		World.Info.CurrentBoard := 0;
		Board.Name := 'SOURCE00';
		Board.Info.MaxShots := 12;
		Board.Info.IsDark := false;
		Board.Info.ReenterWhenZapped := false;
		Board.Info.TimeLimitSec := 90;
		Board.Info.NeighborBoards[0] := 2;
		Board.Info.NeighborBoards[1] := 1;
		Board.Info.NeighborBoards[2] := 3;
		Board.Info.NeighborBoards[3] := 0;
		wasModified := false;
		TextWindowProbeBoardInfoMode := 18;
		TextWindowProbeBoardInfoStep := 0;
		TextWindowProbeBoardInfoSelectorStep := 0;
		TextWindowProbeBoardInfoWrongTitle := false;
		TextWindowProbeBoardInfoWrongSelectorTitle := false;
		EditorEditBoardInfo;
		Assign(editorBoardInfoProbeFile, 'EDBNCAN.OUT');
		Rewrite(editorBoardInfoProbeFile);
		WriteLn(editorBoardInfoProbeFile, Board.Info.NeighborBoards[0], ' ',
			Board.Info.NeighborBoards[1], ' ', Board.Info.NeighborBoards[2], ' ',
			Board.Info.NeighborBoards[3], ' ', World.BoardCount, ' ',
			World.Info.CurrentBoard, ' ', Ord(wasModified), ' ',
			TextWindowProbeBoardInfoStep, ' ', TextWindowProbeBoardInfoSelectorStep, ' ',
			Ord(TextWindowProbeBoardInfoWrongTitle), ' ',
			Ord(TextWindowProbeBoardInfoWrongSelectorTitle));
		Close(editorBoardInfoProbeFile);
		Exit;
'@
$stagedEditor = $stagedEditor.Insert($editorInfoCallEnd, $editorInfoCapture)
$maxShotsValAnchor = 'Val(numStr, Board.Info.MaxShots, i);'
$timeLimitValAnchor = 'Val(numStr, Board.Info.TimeLimitSec, i);'
if (-not $stagedEditor.Contains($maxShotsValAnchor) -or -not $stagedEditor.Contains($timeLimitValAnchor)) {
    throw 'Could not locate original EditorEditBoardInfo Val calls for EDBVAL output capture.'
}
$stagedEditor = $stagedEditor.Replace($maxShotsValAnchor,
    $maxShotsValAnchor + "`r`n`t`t`t`tTextWindowProbeBoardInfoValCode := i;")
$stagedEditor = $stagedEditor.Replace($timeLimitValAnchor,
    $timeLimitValAnchor + "`r`n`t`t`t`tTextWindowProbeBoardInfoValCode := i;")
[IO.File]::WriteAllText($stagedEditorPath, $stagedEditor, [Text.UTF8Encoding]::new($false))

$stagedTxtWindPath = Join-Path $stageSource 'TXTWIND.PAS'
$textWindowSourceForBoardInfoProbe = [IO.File]::ReadAllText($stagedTxtWindPath)
$boardInfoProbeVarAnchor = "`t`tTextWindowRejected: boolean;"
if (-not $textWindowSourceForBoardInfoProbe.Contains($boardInfoProbeVarAnchor)) {
    throw 'Could not locate TXTWIND probe state for deterministic EDBINFO selection.'
}
$stagedTxtWind = $textWindowSourceForBoardInfoProbe.Replace($boardInfoProbeVarAnchor,
    $boardInfoProbeVarAnchor + "`r`n`t`tTextWindowProbeBoardInfoMode: integer;`r`n`t`tTextWindowProbeBoardInfoStep: integer;`r`n`t`tTextWindowProbeBoardInfoSelectorStep: integer;`r`n`t`tTextWindowProbeBoardInfoValCode: integer;`r`n`t`tTextWindowProbeBoardInfoWrongTitle: boolean;`r`n`t`tTextWindowProbeBoardInfoWrongSelectorTitle: boolean;")
# EDBINFO compares editor state and scripted input, not window animation timing.
# Suppress only TextWindowDrawOpen/Close delays in this staging copy so the
# expanded route tape remains inside the DOSBox-X watchdog.
$boardInfoOpenDelay = 'Delay(TEXT_WINDOW_ANIM_SPEED);'
$boardInfoCloseDelay = 'Delay(TEXT_WINDOW_ANIM_SPEED * 3 div 4);'
if (-not $stagedTxtWind.Contains($boardInfoOpenDelay) -or -not $stagedTxtWind.Contains($boardInfoCloseDelay)) {
    throw 'Could not locate TextWindow animation delays for deterministic EDBINFO staging.'
}
$stagedTxtWind = $stagedTxtWind.Replace($boardInfoOpenDelay, '{ EDBINFO staging omits display animation delay }')
$stagedTxtWind = $stagedTxtWind.Replace($boardInfoCloseDelay, '{ EDBINFO staging omits display animation delay }')
$textWindowSelectAnchor = 'procedure TextWindowSelect(var state: TTextWindowState; hyperlinkAsSelect, viewingFile: boolean);'
$textWindowSelectStart = $stagedTxtWind.LastIndexOf($textWindowSelectAnchor, [StringComparison]::Ordinal)
$textWindowInputCall = 'InputUpdate;'
$textWindowInputIndex = $stagedTxtWind.IndexOf($textWindowInputCall, $textWindowSelectStart, [StringComparison]::Ordinal)
if ($textWindowSelectStart -lt 0 -or $textWindowInputIndex -lt 0) {
    throw 'Could not locate TextWindowSelect input polling for deterministic EDBINFO selection.'
}
$boardInfoInputHook = @'
				if TextWindowProbeBoardInfoMode = 0 then begin
					if TextWindowProbeBoardInfoStep < 4 then begin
						if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
						if TextWindowProbeBoardInfoStep = 0 then begin
							LinePos := 2;
							InputKeyPressed := KEY_ENTER;
						end else if TextWindowProbeBoardInfoStep = 1 then begin
							LinePos := 3;
							InputKeyPressed := KEY_ENTER;
						end else if TextWindowProbeBoardInfoStep = 2 then begin
							LinePos := 8;
							InputKeyPressed := KEY_ENTER;
						end else begin
							InputKeyPressed := KEY_ESCAPE;
						end;
						TextWindowProbeBoardInfoStep := TextWindowProbeBoardInfoStep + 1;
					end else begin
						InputUpdate;
					end;
				end else if TextWindowProbeBoardInfoMode = 1 then begin
					if TextWindowProbeBoardInfoStep < 2 then begin
						if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
						if TextWindowProbeBoardInfoStep = 0 then begin
							LinePos := 9;
							InputKeyPressed := KEY_ENTER;
						end else begin
							InputKeyPressed := KEY_ESCAPE;
						end;
						TextWindowProbeBoardInfoStep := TextWindowProbeBoardInfoStep + 1;
					end else begin
						InputUpdate;
					end;
				end else if TextWindowProbeBoardInfoMode = 2 then begin
						InputDeltaX := 0;
						InputDeltaY := 0;
						InputShiftPressed := false;
					if Title = 'Board Information' then begin
						if TextWindowProbeBoardInfoStep < 5 then begin
							if TextWindowProbeBoardInfoStep = 0 then begin
								LinePos := 4;
								InputKeyPressed := KEY_ENTER;
							end else if TextWindowProbeBoardInfoStep = 1 then begin
								LinePos := 5;
								InputKeyPressed := KEY_ENTER;
							end else if TextWindowProbeBoardInfoStep = 2 then begin
								LinePos := 6;
								InputKeyPressed := KEY_ENTER;
							end else if TextWindowProbeBoardInfoStep = 3 then begin
								LinePos := 7;
								InputKeyPressed := KEY_ENTER;
							end else begin
								InputKeyPressed := KEY_ESCAPE;
							end;
							TextWindowProbeBoardInfoStep := TextWindowProbeBoardInfoStep + 1;
						end else begin
							InputUpdate;
						end;
					end else if TextWindowProbeBoardInfoSelectorStep < 4 then begin
						InputDeltaX := 0;
						InputDeltaY := 0;
						InputShiftPressed := false;
						if TextWindowProbeBoardInfoSelectorStep = 0 then begin
							if Title <> '       Board '#24 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
						LinePos := 2;
						end else if TextWindowProbeBoardInfoSelectorStep = 1 then begin
							if Title <> '       Board '#25 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
							LinePos := 3;
						end else if TextWindowProbeBoardInfoSelectorStep = 2 then begin
							if Title <> '       Board '#27 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
							LinePos := 4;
						end else begin
							if Title <> '       Board '#26 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
							LinePos := 1;
						end;
						InputKeyPressed := KEY_ENTER;
						TextWindowProbeBoardInfoSelectorStep := TextWindowProbeBoardInfoSelectorStep + 1;
					end else begin
						InputUpdate;
					end;
				end else if TextWindowProbeBoardInfoMode = 3 then begin
					InputDeltaX := 0;
					InputDeltaY := 0;
					InputShiftPressed := false;
					if TextWindowProbeBoardInfoStep = 0 then begin
						if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
						LinePos := 1;
						InputKeyPressed := KEY_ENTER;
						TextWindowProbeBoardInfoStep := TextWindowProbeBoardInfoStep + 1;
					end else begin
						InputUpdate;
					end;
				end else if TextWindowProbeBoardInfoMode = 18 then begin
					InputDeltaX := 0;
					InputDeltaY := 0;
					InputShiftPressed := false;
					if Title = 'Board Information' then begin
						if TextWindowProbeBoardInfoStep = 0 then begin
							if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
							LinePos := 4;
							InputKeyPressed := KEY_ENTER;
							TextWindowProbeBoardInfoStep := 1;
						end else begin
							InputUpdate;
						end;
					end else begin
						if Title <> '       Board '#24 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
						InputKeyPressed := KEY_ESCAPE;
						TextWindowProbeBoardInfoSelectorStep := TextWindowProbeBoardInfoSelectorStep + 1;
					end;
				end else if TextWindowProbeBoardInfoMode = 16 then begin
					InputDeltaX := 0;
					InputDeltaY := 0;
					InputShiftPressed := false;
					if Title = 'Board Information' then begin
						if TextWindowProbeBoardInfoStep = 0 then begin
							if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
							LinePos := 4;
							InputKeyPressed := KEY_ENTER;
							TextWindowProbeBoardInfoStep := 1;
						end else begin
							InputUpdate;
						end;
					end else begin
						if Title <> '       Board '#24 then TextWindowProbeBoardInfoWrongSelectorTitle := true;
						LinePos := 5;
						InputKeyPressed := KEY_ENTER;
						TextWindowProbeBoardInfoSelectorStep := TextWindowProbeBoardInfoSelectorStep + 1;
					end;
				end else if (TextWindowProbeBoardInfoMode = 4) or (TextWindowProbeBoardInfoMode = 5)
					or (TextWindowProbeBoardInfoMode = 6) or (TextWindowProbeBoardInfoMode = 7)
					or (TextWindowProbeBoardInfoMode = 8) or (TextWindowProbeBoardInfoMode = 9)
					or (TextWindowProbeBoardInfoMode = 10) or (TextWindowProbeBoardInfoMode = 11)
					or (TextWindowProbeBoardInfoMode = 12) or (TextWindowProbeBoardInfoMode = 13)
				or (TextWindowProbeBoardInfoMode = 14) or (TextWindowProbeBoardInfoMode = 15)
				or (TextWindowProbeBoardInfoMode = 17) then begin
					if TextWindowProbeBoardInfoStep < 2 then begin
						if Title <> 'Board Information' then TextWindowProbeBoardInfoWrongTitle := true;
						if TextWindowProbeBoardInfoStep = 0 then begin
							if (TextWindowProbeBoardInfoMode = 4) or (TextWindowProbeBoardInfoMode = 6)
								or (TextWindowProbeBoardInfoMode = 9) or (TextWindowProbeBoardInfoMode = 12)
								or (TextWindowProbeBoardInfoMode = 13) or (TextWindowProbeBoardInfoMode = 15) then
								LinePos := 2
							else
								LinePos := 9;
							InputKeyPressed := KEY_ENTER;
						end else begin
							InputKeyPressed := KEY_ESCAPE;
						end;
						TextWindowProbeBoardInfoStep := TextWindowProbeBoardInfoStep + 1;
					end else begin
						InputUpdate;
					end;
				end else begin
					InputUpdate;
				end;
'@
$stagedTxtWind = $stagedTxtWind.Remove($textWindowInputIndex, $textWindowInputCall.Length).Insert($textWindowInputIndex, $boardInfoInputHook)
[IO.File]::WriteAllText($stagedTxtWindPath, $stagedTxtWind, [Text.UTF8Encoding]::new($false))

$stagedGamePathForBoardInfo = Join-Path $stageSource 'GAME.PAS'
$gameSourceForBoardInfoProbe = [IO.File]::ReadAllText($stagedGamePathForBoardInfo)
$boardInfoPromptInputAnchor = 'PromptString(63, 5, $1E, $0F, 8, promptMode, filename);'
if (-not $gameSourceForBoardInfoProbe.Contains($boardInfoPromptInputAnchor)) {
    throw 'Could not locate SidebarPromptString input for deterministic EDBINFO maximum-shots entry.'
}
$boardInfoPromptInputHook = @'
if prompt = 'Maximum shots?' then
	if TextWindowProbeBoardInfoMode = 4 then
		filename := ''
	else if TextWindowProbeBoardInfoMode = 6 then
		filename := '255'
	else if TextWindowProbeBoardInfoMode = 9 then
		filename := '256'
	else if TextWindowProbeBoardInfoMode = 12 then
		filename := '-1'
	else if TextWindowProbeBoardInfoMode = 13 then
		filename := '99999999'
	else if TextWindowProbeBoardInfoMode = 15 then
		filename := '12x'
	else
		filename := '31'
else if prompt = 'Time limit?' then
	if TextWindowProbeBoardInfoMode = 5 then
		filename := ''
	else if TextWindowProbeBoardInfoMode = 7 then
		filename := '-32768'
	else if TextWindowProbeBoardInfoMode = 8 then
		filename := '32767'
					else if TextWindowProbeBoardInfoMode = 10 then
						filename := '32768'
					else if TextWindowProbeBoardInfoMode = 11 then
						filename := '-32769'
	else if TextWindowProbeBoardInfoMode = 14 then
		filename := '99999999'
	else if TextWindowProbeBoardInfoMode = 17 then
		filename := '12x'
	else
		filename := '123'
else
	PromptString(63, 5, $1E, $0F, 8, promptMode, filename);
'@
$stagedGameForBoardInfo = $gameSourceForBoardInfoProbe.Replace($boardInfoPromptInputAnchor, $boardInfoPromptInputHook.TrimEnd())
$boardInfoPopupPromptAnchor = 'PromptString(10, 22, $4F, $4E, TextWindowWidth - 16, PROMPT_ANY, buffer);'
if (-not $stagedGameForBoardInfo.Contains($boardInfoPopupPromptAnchor)) {
    throw 'Could not locate PopupPromptString input for deterministic EDBINFO board-title entry.'
}
$boardInfoPopupPromptHook = @'
if question = 'Room''s Title:' then
	if TextWindowProbeBoardInfoMode = 16 then
		buffer := 'APPENDED'
	else
		buffer := 'WRONG'
else if question = 'New title for board:' then
	buffer := 'N'
else
	buffer := 'WRONG';
'@
$stagedGameForBoardInfo = $stagedGameForBoardInfo.Replace($boardInfoPopupPromptAnchor, $boardInfoPopupPromptHook.TrimEnd())
# The Pascal prompt redraw reaches beyond Board.Tiles for the right edge.
# EDBINFO verifies the title/data mutation, so capture that output-only
# path without evaluating unrelated out-of-range tile draw callbacks.
$boardInfoPromptRedrawAnchor = 'BoardDrawTile(x + 1, y + 1);'
if (-not $stagedGameForBoardInfo.Contains($boardInfoPromptRedrawAnchor)) {
    throw 'Could not locate PopupPromptString redraw for deterministic EDBINFO title capture.'
}
$stagedGameForBoardInfo = $stagedGameForBoardInfo.Replace($boardInfoPromptRedrawAnchor, "if question <> 'New title for board:' then BoardDrawTile(x + 1, y + 1);")
[IO.File]::WriteAllText($stagedGamePathForBoardInfo, $stagedGameForBoardInfo, [Text.UTF8Encoding]::new($false))
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDBINFO.PAS') -Destination (Join-Path $stageRoot 'EDBINFO.PAS')
Write-Host 'Compiling the direct Pascal EditorEditBoardInfo title, numeric, toggle, time-limit, and neighbor routes: EDBINFO'
Invoke-DosboxSession 'EDBINFO-COMPILE' @('TPC.EXE /B /EBIN /ISRC /USRC EDBINFO.PAS > EDBINFO.LOG') 'max'
$editorBoardInfoCompileLog = Join-Path $stageRoot 'EDBINFO.LOG'
if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'EDBINFO.EXE') -PathType Leaf) -or
    [IO.File]::ReadAllText($editorBoardInfoCompileLog) -match 'Error\s+\d+:') {
    throw "Turbo Pascal EditorEditBoardInfo probe compilation failed. See $editorBoardInfoCompileLog."
}
Write-Host 'Running the compiled EditorEditBoardInfo routes in a fresh DOSBox-X session: EDBINFO'
Invoke-DosboxSession 'EDBINFO' @('BIN\EDBINFO.EXE') 'max'
$editorBoardCancelPath = Join-Path $stageRoot 'EDBCAN.OUT'
$editorBoardCancelFirstHash = (Get-FileHash -LiteralPath $editorBoardCancelPath -Algorithm SHA256).Hash
$editorBoardLimitsPath = Join-Path $stageRoot 'EDBLIM.OUT'
$editorBoardLimitsFirstHash = (Get-FileHash -LiteralPath $editorBoardLimitsPath -Algorithm SHA256).Hash
$editorBoardOverflowPath = Join-Path $stageRoot 'EDBOOR.OUT'
$editorBoardOverflowFirstHash = (Get-FileHash -LiteralPath $editorBoardOverflowPath -Algorithm SHA256).Hash
$editorBoardValPath = Join-Path $stageRoot 'EDBVAL.OUT'
$editorBoardValFirstHash = (Get-FileHash -LiteralPath $editorBoardValPath -Algorithm SHA256).Hash
$editorBoardAppendPath = Join-Path $stageRoot 'EDBAPP.OUT'
$editorBoardAppendFirstHash = (Get-FileHash -LiteralPath $editorBoardAppendPath -Algorithm SHA256).Hash
$editorBoardNeighborCancelPath = Join-Path $stageRoot 'EDBNCAN.OUT'
$editorBoardNeighborCancelFirstHash = (Get-FileHash -LiteralPath $editorBoardNeighborCancelPath -Algorithm SHA256).Hash
Write-Host 'Repeating the compiled Pascal EditorEditBoardInfo capture in a fresh DOSBox-X session: EDBINFO'
Invoke-DosboxSession 'EDBINFO-REPEAT' @('BIN\EDBINFO.EXE') 'max'
$editorBoardCancelSecondHash = (Get-FileHash -LiteralPath $editorBoardCancelPath -Algorithm SHA256).Hash
$editorBoardLimitsSecondHash = (Get-FileHash -LiteralPath $editorBoardLimitsPath -Algorithm SHA256).Hash
$editorBoardOverflowSecondHash = (Get-FileHash -LiteralPath $editorBoardOverflowPath -Algorithm SHA256).Hash
$editorBoardValSecondHash = (Get-FileHash -LiteralPath $editorBoardValPath -Algorithm SHA256).Hash
$editorBoardAppendSecondHash = (Get-FileHash -LiteralPath $editorBoardAppendPath -Algorithm SHA256).Hash
$editorBoardNeighborCancelSecondHash = (Get-FileHash -LiteralPath $editorBoardNeighborCancelPath -Algorithm SHA256).Hash
if ($editorBoardCancelFirstHash -ne $editorBoardCancelSecondHash) {
    throw "Fresh compiled-Pascal board-info cancel captures differ: $editorBoardCancelFirstHash vs $editorBoardCancelSecondHash."
}
if ($editorBoardLimitsFirstHash -ne $editorBoardLimitsSecondHash) {
    throw "Fresh compiled-Pascal board-info limit captures differ: $editorBoardLimitsFirstHash vs $editorBoardLimitsSecondHash."
}
if ($editorBoardOverflowFirstHash -ne $editorBoardOverflowSecondHash) {
    throw "Fresh compiled-Pascal board-info overflow captures differ: $editorBoardOverflowFirstHash vs $editorBoardOverflowSecondHash."
}
if ($editorBoardValFirstHash -ne $editorBoardValSecondHash) {
    throw "Fresh compiled-Pascal malformed-Val captures differ: $editorBoardValFirstHash vs $editorBoardValSecondHash."
}
if ($editorBoardAppendFirstHash -ne $editorBoardAppendSecondHash) {
    throw "Fresh compiled-Pascal board-info append captures differ: $editorBoardAppendFirstHash vs $editorBoardAppendSecondHash."
}
if ($editorBoardNeighborCancelFirstHash -ne $editorBoardNeighborCancelSecondHash) {
    throw "Fresh compiled-Pascal board-info neighbor-cancel captures differ: $editorBoardNeighborCancelFirstHash vs $editorBoardNeighborCancelSecondHash."
}
$editorBoardNeighborCancelOraclePath = Join-Path $PSScriptRoot 'oracle-outputs\EDBNCAN.OUT'
if (-not (Test-Path -LiteralPath $editorBoardNeighborCancelOraclePath -PathType Leaf)) {
    throw 'The pinned direct Pascal EDBNCAN output is missing.'
}
$editorBoardNeighborCancelNormalized = [IO.File]::ReadAllText($editorBoardNeighborCancelPath).Replace("`r`n", "`n")
$editorBoardNeighborCancelOracle = [IO.File]::ReadAllText($editorBoardNeighborCancelOraclePath)
if ($editorBoardNeighborCancelNormalized -cne $editorBoardNeighborCancelOracle) {
    throw 'Direct Pascal EDBNCAN output differs from the pinned DOS capture after line-ending normalization.'
}
Write-Host "Direct Pascal EDBCAN captures repeat identically in two fresh DOSBox-X sessions: $editorBoardCancelSecondHash"
Write-Host "Direct Pascal EDBLIM captures repeat identically in two fresh DOSBox-X sessions: $editorBoardLimitsSecondHash"
Write-Host "Direct Pascal EDBOOR captures repeat identically in two fresh DOSBox-X sessions: $editorBoardOverflowSecondHash"
Write-Host "Direct Pascal EDBVAL malformed numeric captures repeat identically in two fresh DOSBox-X sessions: $editorBoardValSecondHash"
$editorBoardValOraclePath = Join-Path $PSScriptRoot 'oracle-outputs\EDBVAL.OUT'
$editorBoardValOracleHash = '027C988E162D709E3A475697DEE14668B68EC4BD992EF691631B0992365BBD9B'
if (-not (Test-Path -LiteralPath $editorBoardValOraclePath -PathType Leaf) -or
    (Get-FileHash -LiteralPath $editorBoardValOraclePath -Algorithm SHA256).Hash -cne $editorBoardValOracleHash -or
    $editorBoardValSecondHash -cne $editorBoardValOracleHash) {
    throw 'Direct Pascal EDBVAL output differs from the pinned raw DOS capture.'
}
$editorBoardAppendOraclePath = Join-Path $PSScriptRoot 'oracle-outputs\EDBAPP.OUT'
$editorBoardAppendOracleHash = '2C05AC0E329960D0F18BF93475F608CE26017E8995EC7E43D9E30D0270A1ECB7'
if (-not (Test-Path -LiteralPath $editorBoardAppendOraclePath -PathType Leaf) -or
    (Get-FileHash -LiteralPath $editorBoardAppendOraclePath -Algorithm SHA256).Hash -cne $editorBoardAppendOracleHash -or
    $editorBoardAppendSecondHash -cne $editorBoardAppendOracleHash) {
    throw 'Direct Pascal EDBAPP output differs from the pinned raw DOS capture.'
}
Write-Host "Direct Pascal EDBAPP captures repeat identically in two fresh DOSBox-X sessions: $editorBoardAppendSecondHash"
Write-Host "Direct Pascal EDBNCAN captures repeat identically in two fresh DOSBox-X sessions: raw $editorBoardNeighborCancelSecondHash; pin $((Get-FileHash -LiteralPath $editorBoardNeighborCancelOraclePath -Algorithm SHA256).Hash)"
[IO.File]::WriteAllText($stagedTxtWindPath, $textWindowSourceForBoardInfoProbe, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($stagedEditorPath, $editorSourceOriginal, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($stagedGamePathForBoardInfo, $gameSourceForBoardInfoProbe, [Text.UTF8Encoding]::new($false))
if ([IO.File]::ReadAllText($stagedEditorPath) -cne $editorSourceOriginal) {
    throw 'EDBINFO staging failed to restore the clean Editor.PAS source before later fixtures.'
}
if ([IO.File]::ReadAllText($stagedGamePathForBoardInfo) -cne $gameSourceForBoardInfoProbe) {
    throw 'EDBINFO staging failed to restore the clean GAME.PAS source before later fixtures.'
}

$editorClearBoardOutputPath = Invoke-EditorClearBoardProbe
$editorBoardSelectOutputPath = Invoke-EditorBoardSelectProbe

$editorWrapExpected = [Collections.Generic.List[string]]::new()
$editorWrapExpected.Add('queue-wrap filled 792 empty 0')
for ($y = 1; $y -le 25; $y++) {
    $row = [char[]]::new(60)
    for ($x = 1; $x -le 60; $x++) {
        $row[$x - 1] = if (($y % 2) -eq 1) { 'F' } else { 'S' }
    }
    if (($y % 2) -eq 0) {
        $connectorX = if (([int]($y / 2) % 2) -eq 1) { 60 } else { 1 }
        $row[$connectorX - 1] = 'F'
    }
    if ($y -eq 2) { $row[29] = 'P' }
    $editorWrapExpected.Add((-join $row))
}
$editorDenseExpected = [Collections.Generic.List[string]]::new()
$editorDenseExpected.Add('dense-queue filled 289 empty 0')
$editorDenseExpected.Add(('S' * 19))
for ($row = 0; $row -lt 17; $row++) {
    $editorDenseExpected.Add(('S' + ('F' * 17) + 'S'))
}
$editorDenseExpected.Add(('S' * 19))
$editorFullExpected = [Collections.Generic.List[string]]::new()
$editorFullExpected.Add('full-board filled 1334 empty 0')
$editorFullExpected.Add(('P' + ('?' * 59)))
for ($row = 0; $row -lt 23; $row++) {
    $editorFullExpected.Add(('?' + ('F' * 58) + '?'))
}
$editorFullExpected.Add(('?' * 60))

$expectedOutputs = [ordered]@{
    'VALPROBE.OUT' = @('-1 0', '0 10', '0 10', '0 10')
    'EDITORFL.OUT' = @('enclosed-fill 9 center 21 14 outside 21 15')
    'EDFLDOVR.OUT' = $editorWrapExpected.ToArray()
    'EDFLDQ17.OUT' = $editorDenseExpected.ToArray()
    'EDFLDFUL.OUT' = $editorFullExpected.ToArray()
    'EDBINFO.OUT' = @('31 1 1 4 0 1')
    'EDBTIME.OUT' = @('123 12 0 0 0 2 0')
    'EDBNEI.OUT' = @('1 2 3 0 1 3 0 5 4 0 0')
    'EDBTITL.OUT' = @('1 78 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 97 98 99 100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120 1 37 1 1 2 3 0 1 321 1 0')
    'EDBCAN.OUT' = @('37 1 2 0 321 0 2 0')
    'EDBLIM.OUT' = @('255 0 1 2 0 255 -32768 0 2 0 255 32767 0 2 0')
    'EDBAPP.OUT' = @('4 4 4 4 0 0 8 65 80 80 69 78 68 69 68 255 0 0 0 1 4 31 1 1 0 0')
    'EDBVAL.OUT' = @('0 123 1 3 2 0 37 0 0 3 2 0')
    'EDBNCAN.OUT' = @('2 1 3 0 3 0 1 1 1 0 0')
    'EDBOOR.OUT' = @(
        '0 0 1 2 0 255 0 1 2 0 255 -32768 0 2 0 255 32767 0 2 0',
        ' 255 0 1 2 0 37 -7937 0 2 0'
    )
    'EDCLR.OUT' = @('0 1 4321 0 0 30 12 1 4 31 0 0 0 0 0 0 22 14 255 0 0 0 0 0 0 0 0 0 11 101 201 45 12 102 202 46 13 103 203 47')
    'EDBSEL.OUT' = @('1 1 4321 1 0 30 12 1 4 31 36 46 19 23 17 1 1 99 0 2 3 4 6 11 7 101 202 203 0 0 0 0')
    'EDPLACE.OUT' = @('N 22 14 1', 'P 4 15 1', 'C 19 127 1', 'L 21 15 0 150')
    'EDCOPY.OUT' = @(
        'S 22 255 1 22 255 0 22 255 0',
        'U 30 12',
        'T 2 36 30 36 30',
        'P 34 12 -2 3 5 17 34 51 -4 8 0 15 0 4',
        'D 65 204 13 0 90'
    )
    'EDSTAT.OUT' = @(
        'S 13 23 1 1 35 12 9 2 3 77 88 99 255 255 0 47 0 0 0 0 0 0 0',
        'D 13 23 1 2 36 12 9 2 3 77 88 99 255 255 0 47 4 0 66 13 0 90 1'
    )
    'INPUTBUF.OUT' = @(
        'one 65', 'one 0',
        'two 65', 'two 65', 'two 0',
        'three 65', 'three 66', 'three 0',
        'four 65', 'four 67', 'four 0',
        'repeat-four 82', 'repeat-four 82', 'repeat-four 0',
        'cp437-high 130', 'cp437-top 255',
        'arrow-up 200 0 -1 0 -1', 'arrow-left 203 -1 0 -1 0',
        'arrow-right 205 1 0 1 0', 'arrow-down 208 0 1 0 1',
        'arrow-right-burst 205 1 0 1 0', 'arrow-right-burst 205 1 0 1 0',
        'arrow-right-burst 0 0 0 1 0',
        'order-tap-down-up-1 208 1 208 0 1 0 1',
        'order-tap-down-up-2 208 0 0 0 1 0 1',
        'order-tap-up-down-1 200 1 200 0 -1 0 -1',
        'order-tap-up-down-2 200 0 0 0 -1 0 -1',
        'order-held-up-down-1 200 1 200 0 -1 0 -1',
        'order-held-up-down-2 200 0 0 0 -1 0 -1',
        'order-held-down-up-1 208 1 208 0 1 0 1',
        'order-held-down-up-2 208 0 0 0 1 0 1',
        'order-nondirection-held-right-1 80 1 80 0 0 0 0',
        'order-nondirection-held-right-2 80 0 0 0 0 0 0',
        'numeric-up 56 0 -1 0 -1', 'numeric-left 52 -1 0 -1 0',
        'numeric-right 54 1 0 1 0', 'numeric-down 50 0 1 0 1',
        'neutral 53 0 0 0 1', 'empty 0 0 0 0 1',
        'wrap-burst 65 1 69 0 0', 'wrap-burst 69 0 0 0 0'
    )
    'SOUNDTIK.OUT' = $expectedSoundTickRows
    'SOUNDCLK.OUT' = @(
        'before-minute-wrap 0 5990',
        'last-centisecond 1 5999',
        'minute-rollover 1 1',
        'below-threshold 0 1',
        'at-threshold 1 6',
        'zero-duration 1 1',
        'backward-clock-step 1 90'
    )
    'SOUNDCNT.OUT' = @(
        'first-sample-pit 1 600 2 0 30 100',
        'same-hundredth-pit 1 606 2 0 30 101',
        'seconds-change-same-hundredth-pit 1 1800 2 0 30 300',
        'even-tick-odd-handoff-system 1 1260 0 1 60 208',
        'changed-hundredth-below-threshold 0 1259 0 1 60 208',
        'hundredth-wrap-handoff-system 1 2000 0 1 0 333'
    )
    'GAMESCHD.OUT' = @(
        'speed 0 start 0 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 21 times 0 5 10 16 21',
        'speed 0 start 5980 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 1 times 5980 5985 5990 5996 1',
        'speed 1 start 0 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 27 times 5 10 16 21 27',
        'speed 1 start 5980 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 7 times 5985 5990 5996 1 7',
        'speed 6 start 0 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 82 times 16 32 49 65 82',
        'speed 6 start 5980 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 62 times 5996 12 29 45 62',
        'speed 9 start 0 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 109 times 21 43 65 87 109',
        'speed 9 start 5980 stall 0 extra 0 cycles 5 delta 5 stat 0 counter 89 times 1 23 45 67 89',
        'speed 6 start 0 stall 2 extra 4 cycles 5 delta 5 stat 0 counter 98 times 32 49 65 82 98'
    )
    'ZEROSPD.OUT' = @('zero-speed cycles 5 delta 5 stat 0 timer 0 counter 0 exit 1')
    'BOARDENC.OUT' = @(
        'runs 255 255 255 255 255 225',
        'tiles 0 112 0 112 0 112 0 112 0 112 0 112',
        'signed 0 -32768',
        'signed 1 -1',
        'signed 2 0',
        'signed 3 1',
        'signed 4 32767',
        'boolean 0 0',
        'boolean 1 1',
        'boolean 2 2',
        'boolean 3 255',
        'string 0 0',
        'string 1 1',
        'string 2 49',
        'string 3 50',
        'string 4 51',
        'string 5 127',
        'string 6 255',
        'string 7 50',
        'stale 8 1'
    )
    'BOARDDEC.OUT' = @(
        'zero first 7 8 row-end 7 8 cell256 7 8 cell257 1 2 final 1 2',
        'overrun cell1275 5 15 cell1276 6 16 final 6 16 max-shots 77'
    )
    'WORLDTIT.OUT' = @('title-only 1 0 0 1 1')
    'SHORTLEN.OUT' = @('short-len 1 15 0 0 272 1')
    'NEGLEN.OUT' = @('negative-len 1 0 0 -1')
    'NEGBRD.OUT' = @('negative-brd 1 -1')
    'BRDIOPRB.OUT' = @(
        'empty-length 100 4660 next-IOResult 0',
        'partial-length 100 4610 next-IOResult 0',
        'short-payload 0 0 100 next-IOResult 0 165 165 165 165',
        'short-payload 1 0 100 next-IOResult 0 16 165 165 165',
        'short-payload 2 0 100 next-IOResult 0 16 32 165 165',
        'short-payload 3 0 100 next-IOResult 0 16 32 48 165'
    )
    'BRDXFER.OUT' = @('board 0 255 0 4 31 30 12 0 0 0 0 0')
    'BRDHDR.OUT' = @('board 6 41 0 21 47 30 12 259 0 0 0 0')
    'EMPTY.OUT' = @('board 6 41 0 21 47 30 12 319 0 0 0 0')
    'PAYZERO.OUT' = @('board 0 255 0 4 31 30 12 0 0 0 0 0')
    'PAYONE.OUT' = @('board 0 255 0 4 31 30 12 0 0 0 0 0')
    'PAYTHREE.OUT' = @('board 0 255 0 4 31 30 12 0 0 0 0 0')
    'PLRTORCH.OUT' = @('0 199 30 12')
    'PLAYERST.OUT' = @(
        'shoot-held-right ammo 1 input 0 0 dir 1 0 stats 1 target 18 15 sound 2 6 bullet 11 10 0 1 0 100 under 0 0 64 1 48 1 32 1',
        'shoot-space-down ammo 1 input 0 0 dir 0 1 stats 1 target 18 15 sound 2 6 bullet 10 11 0 0 1 100 under 0 0 64 1 48 1 32 1',
        'shoot-blocked ammo 2 input 1 0 dir 1 0 stats 0 target 21 31 sound -1 0',
        'shoot-limit ammo 2 input 1 0 dir 1 0 stats 1 target 0 0 sound -1 0',
        'shoot-space-no-direction ammo 2 input 0 0 dir 0 0 stats 0 target 0 0 sound -1 0'
    )
    'PLAYERBR.OUT' = @(
        'no-shoot-message 100 2 1 0 0 1 0 1 0 1 0 0 1 1 1 1 1 0 0 40 -1 0 2 26 67 97 110 39 116 32 115 104 111 111 116 32 105 110 32 116 104 105 115 32 112 108 97 99 101 33 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'no-shoot-hidden 100 2 1 0 0 1 0 1 0 1 0 0 1 1 1 0 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'no-ammo-message 100 0 1 0 0 1 0 1 0 1 0 1 0 1 1 1 1 0 0 40 -1 0 2 24 89 111 117 32 100 111 110 39 116 32 104 97 118 101 32 97 110 121 32 97 109 109 111 33 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'no-ammo-hidden 100 0 1 0 0 1 0 1 0 1 0 1 0 1 1 0 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'torch-light-message 100 2 1 0 0 0 0 0 116 0 0 1 1 0 1 1 1 0 0 40 -1 0 2 36 68 111 110 39 116 32 110 101 101 100 32 116 111 114 99 104 32 45 32 114 111 111 109 32 105 115 32 110 111 116 32 100 97 114 107 33 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'torch-light-hidden 100 2 1 0 0 0 0 0 116 0 0 1 1 0 1 0 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'torch-empty-message 100 2 0 0 0 0 0 0 116 0 0 1 1 1 0 1 1 0 0 40 -1 0 2 27 89 111 117 32 100 111 110 39 116 32 104 97 118 101 32 97 110 121 32 116 111 114 99 104 101 115 33 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'torch-empty-hidden 100 2 0 0 0 0 0 0 116 0 0 1 1 1 0 0 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'torch-already-active 100 2 1 1 0 0 0 0 116 0 0 1 1 1 1 0 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'enemy-bullet-ignored 100 1 1 0 0 0 0 1 0 1 0 1 1 1 1 2 -1 -1 -1 -1 2 6 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'mixed-bullet-count-at-limit 100 2 1 0 0 1 0 1 0 1 0 1 1 1 1 2 -1 -1 -1 -1 -1 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0'
    )
    'PLAYERMV.OUT' = @(
        'move-empty player 11 10 delta 1 0 dir 1 0 stats 0 t0 0 23 t1 4 31 t2 0 0 under 0 71 sound -1 0',
        'move-blocked player 10 10 delta 1 0 dir 1 0 stats 0 t0 4 31 t1 21 95 t2 0 0 under 0 23 sound -1 0',
        'move-push player 11 10 delta 1 0 dir 1 0 stats 0 t0 0 23 t1 4 31 t2 24 14 under 0 14 sound 2 2',
        'move-push-blocked player 10 10 delta 1 0 dir 1 0 stats 0 t0 4 31 t1 24 14 t2 21 95 under 0 23 sound 2 2'
    )
    'PLAYERKY.OUT' = @(
        'pause-key paused 1 health 100 torch 0 energizer 0 duration 4 color 31 char 1 key 112 sound 3 6 48 1',
        'sound-key paused 0 health 100 enabled 1 playing 0 buffer 0 priority 2 key 32'
    )
    'PAUSEMV.OUT' = @(
        'pause-open player 11 10 old 0 23 tile 4 31 under 0 70 delta 1 0 paused 0 save 1 exit 1 key 54 health 0',
        'pause-cycle player 11 10 old 0 23 tile 4 31 under 0 70 delta 0 0 paused 0 save 1 exit 1 key 0 health 0',
        'pause-blocked player 10 10 old 4 31 tile 21 95 under 0 23 delta 1 0 paused 1 save 0 exit 1 key 54 health 0'
    )
    'PLAYERDE.OUT' = @(
        'dead-space player 10 10 health 0 ammo 1 input 0 0 shift FALSE dir 1 0 stats 2 tick 0 block TRUE sound -1 0 tile0 2 0 p2 0 shot 18 paused FALSE',
        'dead-existing-stat player 10 10 health 0 ammo 2 input 0 0 shift FALSE dir 0 0 stats 1 tick 0 block TRUE sound -1 0 tile0 36 255 p2 0 shot 0 paused FALSE',
        'dead-pause-key player 10 10 health 0 ammo 2 input 0 0 shift FALSE dir 0 0 stats 1 tick 0 block TRUE sound -1 0 tile0 2 0 p2 0 shot 0 paused FALSE'
    )
    'TIMLIM.OUT' = @(
        'below-99 0 0 100 10 10 4 31 0 0 "" -1 0 0 4 0',
        'warn-at-100 1 100 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'below-next-199 1 100 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-200 2 200 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-300 3 300 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-400 4 400 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-500 5 500 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-600 6 600 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-700 7 700 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-800 8 800 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-900 9 900 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'advance-at-1000 10 1000 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'exact-limit-1100 11 1100 100 10 10 4 31 1 40 "Running out of time!" 3 1 14 64 6 69 6 64 6 53 6 64 6 69 6 64 10 4 0',
        'over-limit-1200 0 1200 90 10 10 4 127 1 20 "Ouch!" 4 1 8 16 1 32 1 19 1 35 1 4 0',
        'disabled-limit 0 0 100 10 10 4 31 0 0 "" -1 0 0 4 0',
        'already-dead 0 0 0 10 10 4 31 1 0 " Game over  -  Press ESCAPE" -1 0 0 0 1'
    )
    'BEARPROB.OUT' = @(
        '11 10 0 112 34 6',
        '10 11 0 112 0 0',
        '10 10 34 6 0 0',
        '10 10 34 6 21 47',
        '5 5 1 0 4 127 0 112 2 0 0 0 20 5 79 117 99 104 33 4 8 16 1 32 1 19 1 35 1',
        '6 15 0 0 0 58 0 112 1 0 10 10 0 0 0 0 0 0 0 3 8 64 1 16 1 80 1 48 1'
    )
    'MONPRB.OUT' = @(
        '27 1 27', '97 1 97', '101 1 101', '104 1 104', '110 1 110',
        '112 1 112', '113 1 113', '114 1 114', '115 1 115', '119 1 119',
        '65 1 65', '69 1 69', '72 1 72', '78 1 78', '80 1 80',
        '81 1 81', '82 1 82', '83 1 83', '87 1 87', '124 1 124',
        '32 0 32', '98 0 98', '102 0 102', '120 0 120', '48 0 48',
        '13 0 13', '200 0 200', '120 1 120'
    )
    'BLINKPRB.OUT' = @(
        '1 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 2 29 7 0 0 0 0 0 0 0 0 0 0 0 0 29 7 0 0 4 31',
        '2 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 2 1 2 29 7 0 0 0 0 0 0 0 0 0 0 0 0 29 7 0 0 4 31',
        '3 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 33 7 33 7 21 112 0 0 33 7 29 7 0 0 0 0 4 31',
        '4 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 0 7 0 7 21 112 0 0 0 7 29 7 0 0 0 0 4 31',
        '5 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 33 8 21 112 0 0 0 0 21 112 29 7 0 0 0 0 4 31',
        '6 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 33 7 21 112 0 0 0 0 21 112 29 7 0 0 0 0 4 31',
        '7 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 21 112 0 0 0 0 0 0 0 0 29 7 0 0 0 0 4 31',
        '8 21 9 90 2 1 11 5 79 117 99 104 33 0 0 20 10 0 1 3 29 7 33 7 21 112 0 0 0 0 21 112 29 7 4 127 21 112 4 127',
        '9 21 11 90 2 1 11 5 79 117 99 104 33 0 0 20 10 0 1 3 29 7 33 7 21 112 0 0 0 0 21 112 29 7 21 112 4 127 4 127',
        '10 21 10 0 2 1 11 5 79 117 99 104 33 0 112 20 10 0 1 3 29 7 4 127 0 0 0 0 0 0 0 0 29 7 21 112 21 112 4 127',
        '11 21 11 90 2 1 11 5 79 117 99 104 33 0 0 20 10 0 1 3 29 7 43 7 21 112 0 0 0 0 4 127 21 112 29 7 21 112 4 127',
        '12 21 11 90 2 1 11 5 79 117 99 104 33 21 112 20 10 0 1 3 29 7 43 7 21 112 0 0 0 0 4 127 0 0 29 7 21 112 4 127',
        '13 20 11 0 2 1 11 5 79 117 99 104 33 0 112 20 10 0 1 3 29 7 4 127 21 112 0 0 0 0 21 112 21 112 29 7 21 112 4 127',
        '14 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 0 7 0 7 21 112 0 0 0 0 0 0 29 7 0 7 4 31',
        '15 5 5 100 1 1 -1 0 -1 -1 -1 -1 -1 0 112 20 10 0 1 3 29 7 43 7 21 112 0 0 0 0 0 0 0 0 29 7 21 112 4 31'
    )
    'SPINGUN.OUT' = @(
        'aimed-vertical-bullet stats 2 player 10 20 gun 12 10 rng 134775814 projectile 18 12 11 step 0 1 p1 1 p2 100 under 0 0',
        'aimed-same-row-bullet stats 2 player 20 10 gun 10 12 rng 134775814 projectile 18 11 12 step 1 0 p1 1 p2 100 under 0 0',
        'aimed-no-axis stats 1 player 30 20 gun 12 10 rng 134775814 no-projectile',
        'vertical-bullet stats 2 player 10 20 gun 12 10 rng -596792289 projectile 18 13 10 step 1 0 p1 1 p2 100 under 0 0',
        'same-row-bullet stats 2 player 20 10 gun 10 12 rng -596792289 projectile 18 11 12 step 1 0 p1 1 p2 100 under 0 0',
        'vertical-star stats 2 player 10 20 gun 12 10 rng -596792289 projectile 15 13 10 step 1 0 p1 1 p2 100 under 0 0',
        'fire-rate-zero stats 1 player 10 20 gun 12 10 rng 1 no-projectile'
    )
    'SHARK.OUT' = @(
        '1 9 2 -2059928495 11 10 0 112 38 23 19 19 15 1 31 0 0 0 0 0 0 1 7 2 10 3 -1 9 2 -1',
        '2 0 0 134775814 11 10 0 112 38 23 19 19 15 1 31 0 0 0 0 0 0 1 7 2 10 2 -1 0 0 -1',
        '3 0 0 134775814 10 10 38 7 0 49 0 112 15 1 31 0 0 0 0 0 0 1 7 2 10 2 -1 0 0 -1',
        '4 0 0 134775814 0 0 0 112 4 127 1 0 5 1 127 5 79 117 99 104 33 0 0 2 10 2 -1 0 0 -1'
    )
    'LION.OUT' = @(
        '1 2 9 2 -1 10 3 -1 -943 -31433 11 10 0 112 11 10 41 12 0 49 15 1 31 0 0 0 0 0 0 1 7',
        '2 3 9 1 1 10 3 2 12497 -16981 10 11 0 112 10 11 41 12 0 49 15 1 31 0 0 0 0 0 0 1 7',
        '3 2 0 0 -1 10 2 -1 -31738 2056 11 10 0 112 11 10 41 12 0 49 15 1 31 0 0 0 0 0 0 1 7',
        '4 2 9 2 -1 10 3 -1 -943 -31433 10 10 41 12 11 10 21 49 0 112 15 1 31 0 0 0 0 0 0 1 7',
        '5 2 0 0 -1 10 2 -1 -31738 2056 0 0 0 112 11 10 4 127 1 0 5 1 127 5 79 117 99 104 33 0 0'
    )
    'RUFFIAN.OUT' = @(
        'seeds 1 85 454 0 925 0 0',
        'wake draws 16 8 0 player 20 10 ruffian 10 10 step 1 0 under 0 112 tiles 35 13 0 0 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'move-retain draws 0 0 0 player 20 10 ruffian 11 10 step 1 0 under 0 0 tiles 0 112 35 13 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'move-stop draws 8 16 player 20 10 ruffian 12 10 step 0 0 under 0 0 tiles 0 112 0 0 35 13 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'sleep draws 0 player 20 10 ruffian 10 10 step 0 0 under 0 112 tiles 35 13 0 0 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'wake-random draws 16 1 2 player 20 10 ruffian 10 10 step 1 0 under 0 112 tiles 35 13 0 0 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'blocked draws 0 0 player 20 10 ruffian 10 10 step 0 0 under 0 112 tiles 35 13 21 31 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8',
        'player-attack draws 0 0 player 11 10 ruffian 0 0 step 0 0 under 1 0 tiles 0 112 4 127 0 0 health 5 stats 1 playercolor 127 message 5 79 117 99 104 33 tick 0 time 0 timer 20',
        'unaligned-move draws 0 player 20 15 ruffian 11 10 step 1 0 under 0 0 tiles 0 112 35 13 0 0 health 15 stats 1 playercolor 31 message 0 0 0 0 0 0 tick 1 time 7 timer 8'
    )
    'STARPRB.OUT' = @(
        'tick1 p2 3 pos 10 10 step 0 0 under 0 112 tiles 15 9 19 19 count 1 seed 0',
        'tick2 p2 2 pos 11 10 step 1 0 under 19 19 tiles 0 112 15 9 count 1 seed 1',
        'tick3 p2 1 pos 11 10 step 1 0 under 19 19 tiles 0 112 15 10 count 1 seed 1',
        'tick4 count 0 tiles 0 112 19 19 seed 1'
    )
    'STARBPRB.OUT' = @(
        [IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'STARBPRB.EXPECTED'))
    )
    'TIGER.OUT' = @(
        'blocked-vertical seed 330 draws 0 0 0 count 1 tiger 11 10 tiles 0 112 21 255 42 11 final-seed -1860696767',
        'star-horizontal seed 330 draws 0 0 0 count 2 tiger 10 10 tiles 42 11 0 0 15 9 projectile 11 10 1 1 0 100 final-seed -1860696767'
    )
    'CENTIP.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'CENTIP-TICK.EXPECTED')))
    'CENTIA1.OUT' = @(
        'attack-no-follower 1 2 10 0 10 6 -1 -1 -1 -1 134775814 5 1 0 0 11 10 127 1 2 0 20 5 79 117 99 104 33 4 127 0 112 0 0 11 10 0 0 1 0 0 0 0 4 127 0 0 0 0 1 -1 -1 0 20 2 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 4 8 1 1 16 1 32 1 19 1 35 1 0 0 0 0 0 0 0 0'
    )
    'CENTIA2.OUT' = @(
        'attack-follower 2 2 10 0 10 6 -1 -1 -1 -1 134775814 5 2 0 0 11 10 127 2 2 0 20 5 79 117 99 104 33 4 127 0 112 44 255 11 10 0 0 1 0 0 0 0 4 127 9 10 1 0 1 -1 -1 4 0 44 255 0 0 0 0 1 -1 -1 0 20 2 0 4 8 1 1 16 1 32 1 19 1 35 1 0 0 0 0 0 0 0 0'
    )
    'CENTIA3.OUT' = @(
        'deviance-random 3 3 10 0 10 6 3 2 -1 -1 -596792289 5 1 0 0 11 10 127 1 2 0 20 5 79 117 99 104 33 4 127 0 112 0 0 11 10 0 0 1 0 0 0 0 4 127 0 0 0 0 1 -1 -1 0 20 2 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 4 8 1 1 16 1 32 1 19 1 35 1 0 0 0 0 0 0 0 0'
    )
    'CENTIRNG.OUT' = @(
        'x-aligned 0 0 1 10 0 1 0 10 9 0 -1 0 112 10 9 44 15',
        'y-aligned 0 0 1 10 0 1 0 9 10 -1 0 0 112 9 10 44 15'
    )
    'DRAWRNG.OUT' = @(
        'seed-0 0 0 1 7 0 1 0 23 9 21 90',
        'seed-1 1 0 1 7 5 33798 2056 23 14 21 90',
        'seed-2 2 0 1 7 4 2059 4113 23 13 21 90',
        'seed-3 3 0 1 7 2 35856 6169 23 11 21 90',
        'seed-4 4 0 1 7 1 4117 8226 23 10 21 90',
        'seed-5 5 0 1 7 6 37914 10282 23 15 21 90',
        'seed-7 7 0 1 7 3 39972 14395 23 12 21 90'
    )
    'DRUMRNG.OUT' = @(
        'drum-4 14 500 2556 1929 3776 3386 4517 1385 1103 4895 3396 874 1616 5124 606',
        'drum-5 14 1600 1514 1600 821 1600 1715 1600 911 1600 1968 1600 1490 1600 1722 unused16 1723',
        'drum-8 14 1207 1224 1163 1127 1159 1236 1269 1314 1127 1224 1320 1332 1257 1327',
        'drum-9 14 378 331 316 230 224 384 480 320 358 412 376 621 554 426',
        'random-calls 50',
        'randseed 32598 46406'
    )
    'PUSHDUP.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'PUSHDUP-TICK.EXPECTED')))
    'PUSHCEL.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'PUSHCEL.EXPECTED')))
    'PUSHTCH.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'PUSHTCH.EXPECTED')))
    'DOORPRB.OUT' = @(
        'black 1 9 1', 'black 257 0 1', 'black 513 0 1',
        'black-key pickup 1 257 0', 'black-key duplicate 257 8',
        'color 1 wrong 9 1', 'color 1 match 0 1 0 1',
        'color 2 wrong 9 1', 'color 2 match 0 1 0 1',
        'color 3 wrong 9 1', 'color 3 match 0 1 0 1',
        'color 4 wrong 9 1', 'color 4 match 0 1 0 1',
        'color 5 wrong 9 1', 'color 5 match 0 1 0 1',
        'color 6 wrong 9 1', 'color 6 match 0 1 0 1',
        'color 7 wrong 9 1', 'color 7 match 0 1 0 1'
    )
    'ITEMPRB.OUT' = @(
        'player-state', 'ammo 12 0', 'ammo-overflow -32766 0',
        'gem 8 101 60 0', 'gem-overflow -32768 0 -32766 0',
        'torch 6 0 0'
    )
    'ITEMDIF.OUT' = @(
        'ammo 12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0',
        'ammo-overflow -32766 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 0 0',
        'gem 0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0',
        'gem-overflow 0 -32768 0 -32766 0 47 0 2 8 64 1 55 1 52 1 48 1 0 0'
    )
    'ITEMMSG.OUT' = @(
        'ammo-message 12 0 100 50 0 47 0 2 6 48 1 49 1 50 1 0 0 35 2 0 0 0 40 3 -2',
        'ammo-message-text 35 65 109 109 117 110 105 116 105 111 110 32 45 32 53 32 115 104 111 116 115 32 112 101 114 32 99 111 110 116 97 105 110 101 114 46',
        'ammo-repeat 17 0 100 50 0 63 0 2 6 48 1 49 1 50 1 0 0 35 2 0 0 0 40 3 -2',
        'ammo-repeat-text 35 65 109 109 117 110 105 116 105 111 110 32 45 32 53 32 115 104 111 116 115 32 112 101 114 32 99 111 110 116 97 105 110 101 114 46',
        'gem-message 0 8 101 60 0 47 0 2 8 64 1 55 1 52 1 48 1 21 2 0 0 0 40 -4 7',
        'gem-message-text 21 71 101 109 115 32 103 105 118 101 32 121 111 117 32 72 101 97 108 116 104 33',
        'gem-repeat 0 9 102 70 0 63 0 2 8 64 1 55 1 52 1 48 1 21 2 0 0 0 40 -4 7',
        'gem-repeat-text 21 71 101 109 115 32 103 105 118 101 32 121 111 117 32 72 101 97 108 116 104 33'
    )
    'ENERGY.OUT' = @(
        'energizer-state',
        'energizer-broadcast 0 63 75 9 112 32 3 32 3 4 0 4 0 4 0 4 1 63 0 74 2 1',
        'energizer-broadcast-message 75 69 69 80 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0',
        'energizer-broadcast-sound 32 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3',
        'energizer 0 63 75 9 112 32 3 32 3 30 0 2 0 0 22 7 3 -2',
        'energizer-message 69 110 101 114 103 105 122 101 114 32 45 32 89 111 117 32 97 114 101 32 105 110 118 105 110 99 105 98 108 101',
        'energizer-sound 32 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3',
        'energizer-repeat 0 47 75 9 112 32 3 32 3 30 0 2 0 0 22 7 -4 7',
        'energizer-repeat-message 69 110 101 114 103 105 122 101 114 32 45 32 89 111 117 32 97 114 101 32 105 110 118 105 110 99 105 98 108 101',
        'energizer-repeat-sound 32 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3 48 3 35 3 36 3 37 3 53 3 37 3 35 3 32 3'
    )
    'TORCH.OUT' = @(
        'torch-state',
        'torch-message -32768 0 46 45 0 1 0 0 40 3 6 48 1 57 1 52 2 2 -1',
        'torch-silent 1 0 46 0 0 0 3 6 48 1 57 1 52 2 2 -1'
    )
    'BOMB.OUT' = @(
        'bomb-state',
        'bomb-start 9 2 10 10 13 40 0 49 0 112 15 0 0 40 4 10 48 1 53 1 64 1 69 1 80 1 1 0',
        'bomb-push 9 1 11 10 0 112 13 8 0 49 0 -1 -1 -1 -1 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 1 0',
        'bomb-blocked 9 1 10 10 13 40 22 14 0 112 0 -1 -1 -1 -1 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 1 0',
        'bomb-tick 1 1 0 0 112 13 40 0 80 -1 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1',
        'bomb-tick 2 1 3 0 112 13 40 0 80 1 2 245 1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1',
        'bomb-tick 3 1 2 0 112 13 40 0 80 1 2 248 1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1',
        'bomb-tick 4 1 1 0 112 13 40 23 13 1 12 96 1 80 1 64 1 48 1 32 1 16 1',
        'bomb-tick 5 0 -1 -1 -1 0 112 0 13 -1 0 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1',
        'bomb-tick 6 1 254 0 112 13 40 0 80 1 2 248 1 -1 -1 -1 -1 -1 -1 -1 -1 -1 -1'
    )
    'CONVPRB.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'CONV-TICK.EXPECTED')))
    'TERRAIN.OUT' = @(
        'terrain-state',
        'invisible 22 42 37 1 0 0 20 3 4 18 1 16 1 2 -1',
        'forest-first 0 43 37 0 1 40 3 2 57 1 2 -1',
        'forest-repeat 0 43 0 0 0 3 2 57 1 2 -1',
        'fake-first 27 44 29 0 1 30 -1 0 2 -1',
        'fake-repeat 27 44 0 0 0 -1 0 2 -1',
        'water 19 45 29 1 20 3 4 64 1 80 1 2 -1'
    )
    'PASSAGE.OUT' = @('passage 1 player 22 17 start 22 17 spawn 0 0 first 11 42 last 11 42 paused 1 time 0 delta 0 0 sound 4 30 48 1 52 1 55 1 49 1 53 1 56 1 50 1 54 1 57 1 51 1 55 1 58 1 52 1 56 1 64 1')
    'BOARDENT.OUT' = @(
        'edge-north board 1 player 30 25 tile 4 delta 0 0 start 30 25 time 0 paused 0',
        'edge-south board 2 player 30 1 tile 4 delta 0 0 start 30 1 time 0 paused 0',
        'edge-west board 3 player 60 12 tile 4 delta 0 0 start 60 12 time 0 paused 0',
        'edge-east board 4 player 1 12 tile 4 delta 0 0 start 1 12 time 0 paused 0',
        'edge-blocked board 0 player 30 1 tile 4 delta 0 -1 start 30 1 time 42 paused 0',
        'edge-existing-player board 1 player 30 25 tile 4 delta 0 0 start 30 25 time 0 paused 0',
        'edge-no-neighbor board 0 player 30 1 tile 4 delta 0 -1 start 30 1 time 42 paused 0'
    )
    'BOARDIN.OUT' = @(
        'light start 12 19 time 0 hint 1 stats 0 message-length 0',
        'dark-first start 13 17 time 0 hint 0 stats 1 stat 0 0 cycle 1 timer 22 cell 2 message Room is dark - you need to light a torch!',
        'dark-repeat start 20 12 time 0 hint 0 stats 1 stat 0 0 cycle 1 timer 22 cell 2 message Room is dark - you need to light a torch!'
    )
    'BULLETPR.OUT' = @(
        'bullet-move stats 1 bullet 11 10 step 1 0 old 0 112 target 18 14 left 0 112 up 0 112 down 0 112 under 0 112 tick 1 score 0 event -1 sound -1 0',
        'bullet-water stats 1 bullet 11 10 step 1 0 old 0 112 target 18 78 left 0 112 up 0 112 down 0 112 under 19 77 tick 1 score 0 event -1 sound -1 0',
        'bullet-direct-ricochet stats 1 bullet 9 10 step -1 0 old 0 112 target 32 15 left 18 14 up 0 112 down 0 112 under 0 112 tick 1 score 0 event -1 sound 1 2 249 1',
        'bullet-side-down stats 1 bullet 10 9 step 0 -1 old 0 112 target 21 15 left 0 112 up 18 14 down 32 15 under 0 112 tick 1 score 0 event -1 sound 1 2 249 1',
        'bullet-side-up stats 1 bullet 10 11 step 0 1 old 0 112 target 21 15 left 0 112 up 32 15 down 18 14 under 0 112 tick 1 score 0 event -1 sound 1 2 249 1',
        'bullet-blocked stats 0 bullet 10 10 step 1 0 old 0 112 target 21 15 left 0 112 up 0 112 down 0 112 under 0 112 tick 0 score 0 event -1 sound -1 0',
        'bullet-breakable stats 0 bullet 10 10 step 1 0 old 0 112 target 0 46 left 0 112 up 0 112 down 0 112 under 0 112 tick 0 score 0 event -1 sound 3 2 32 1',
        'bullet-score stats 0 bullet 11 10 step 0 0 old 0 112 target 0 0 left 0 112 up 0 112 down 0 112 under 0 0 tick 0 score 1 event -1 sound 3 8 64 1 16 1 80 1 48 1',
        'bullet-object-shot stats 1 bullet 11 10 step 0 0 old 0 112 target 36 42 left 0 112 up 0 112 down 0 112 under 0 0 tick 0 score 0 event 13 sound -1 0',
        'bullet-scroll-shot stats 1 bullet 11 10 step 0 0 old 0 112 target 10 31 left 0 112 up 0 112 down 0 112 under 0 0 tick 0 score 0 event 13 sound -1 0',
        'bullet-object-no-shot stats 1 bullet 11 10 step 0 0 old 0 112 target 36 42 left 0 112 up 0 112 down 0 112 under 0 0 tick 0 score 0 event 0 sound -1 0'
    )
    'SHOTPRB.OUT' = @(
        'shot-empty result 1 stats 2 target 18 15 health 100 sound -1 0 bullet 11 10 0 1 0 100 under 0 42',
        'shot-water result 1 stats 2 target 18 31 health 100 sound -1 0 bullet 11 10 1 1 0 100 under 19 23',
        'shot-solid result 0 stats 1 target 21 31 health 100 sound -1 0',
        'shot-breakable result 1 stats 1 target 0 46 health 100 sound 2 2 16 1',
        'shot-lion-player result 1 stats 1 target 0 12 health 100 sound 2 2 16 1',
        'shot-door-player result 0 stats 1 target 9 47 health 100 sound -1 0',
        'shot-player-friendly result 0 stats 1 target 4 31 health 100 sound -1 0',
        'shot-player-enemy result 1 stats 2 target 4 127 health 90 sound 4 8 16 1 32 1 19 1 35 1',
        'shot-player-energized result 0 stats 1 target 4 31 health 100 sound -1 0'
    )
    'BINDPROB.OUT' = @(
        '7 25 0 1 35 66 73 78 68 32 83 69 76 70 13 35 67 89 67 76 69 32 55 13 35 69 78 68 13',
        '9 22 0 1 64 84 65 82 71 69 84 13 35 67 89 67 76 69 32 57 13 35 69 78 68 13'
    )
    'BINDALIA.OUT' = @('before', 'returned 9 22 0 27', 'follower 5', 'follower 5')
    'SIZSML.OUT' = @('SML 14 1 0 0 88 35')
    'SIZMED.OUT' = @('MED 27 1 0 0 88 35')
    'SIZLRG.OUT' = @('LRG 36 1 0 0 88 69')
    'SIZXL.OUT' = @('XL 70 0 0 0 35 35')
    'SIZF41.OUT' = @('F41 41 1 0 0 88 88')
    'SIZF45.OUT' = @('F45 45 1 0 0 88 88')
    'SIZF50.OUT' = @('F50 50 1 0 0 88 88')
    'SIZF55.OUT' = @('F55 55 1 0 0 88 88')
    'SIZF60.OUT' = @('F60 60 1 0 0 88 88')
    'SIZF63.OUT' = @('F63 63 1 0 0 88 88')
    'SIZF64.OUT' = @('F64 64 0 0 0 35 35')
    'OOPRND.OUT' = @(
        '1 7 10 9 0 0 0 0 36 1 0',
        '2 7 10 11 0 0 0 0 36 2059 4113',
        '3 7 10 9 0 0 0 0 36 1 0',
        '4 7 11 10 0 0 0 0 36 2059 4113',
        '5 12 11 10 0 0 0 0 36 1 0',
        '6 12 9 10 0 0 0 0 36 2059 4113'
    )
    'OOPIF.OUT' = @([IO.File]::ReadAllLines((Join-Path $PSScriptRoot '..\compatibility\evidence\2026-12-04-e2-05-oop-if-cursor-state.out')))
}
# DAMAGE.PAS's complete eight-row direct-Pascal capture is preserved in the
# E2-08 evidence record. Normalize line endings so the fixed digest is portable
# across Windows and Unix worktrees, then use those rows as the exact oracle.
$damageOracle = Join-Path $repoRoot 'tools\compatibility\evidence\2026-12-01-e2-08-damage-stat-sound.out'
$damageOracleText = [IO.File]::ReadAllText($damageOracle).Replace("`r`n", "`n")
$damageHasher = [Security.Cryptography.SHA256]::Create()
try {
    $damageOracleHash = [BitConverter]::ToString($damageHasher.ComputeHash([Text.Encoding]::ASCII.GetBytes($damageOracleText))).Replace('-', '')
} finally {
    $damageHasher.Dispose()
}
if ($damageOracleHash -cne 'CB5D7767B3E3A4F5F09B8E6DE66649ED569A737D975CC9C8E1A84D6EB54090D7') {
    throw "Pinned direct-Pascal DAMAGE oracle hash changed: $damageOracleHash"
}
$expectedOutputs['DAMAGE.OUT'] = @([IO.File]::ReadAllLines($damageOracle))
$transporterOracle = Join-Path $PSScriptRoot 'oracle-outputs\TRANSPRT.OUT'
$transporterOracleText = [IO.File]::ReadAllText($transporterOracle).Replace("`r`n", "`n")
$transporterHasher = [Security.Cryptography.SHA256]::Create()
try {
    $transporterOracleHash = [BitConverter]::ToString($transporterHasher.ComputeHash([Text.Encoding]::ASCII.GetBytes($transporterOracleText))).Replace('-', '')
} finally {
    $transporterHasher.Dispose()
}
if ($transporterOracleHash -cne '145AC5FE9C769E77D60CC1DBB0E9C8E131D4BFD32EAC2F1389E2D3495DA1C9EC') {
    throw "Pinned direct-Pascal TRANSPRT oracle hash changed: $transporterOracleHash"
}
$expectedOutputs['TRANSPRT.OUT'] = @([IO.File]::ReadAllLines($transporterOracle))

# This direct compiled-Pascal capture was independently repeated in two fresh
# DOSBox-X sessions and is pinned by the E2-08 evidence record. The checked-in
# oracle is LF-normalized by Git, while the direct DOS capture uses CRLF.
$scrollTouchOracle = Join-Path $PSScriptRoot 'oracle-outputs\SCROLLTH.OUT'
$scrollTouchOracleText = [IO.File]::ReadAllText($scrollTouchOracle).Replace("`r`n", "`n")
$scrollTouchHasher = [Security.Cryptography.SHA256]::Create()
try {
    $scrollTouchOracleHash = [BitConverter]::ToString(
        $scrollTouchHasher.ComputeHash([Text.Encoding]::ASCII.GetBytes($scrollTouchOracleText))
    ).Replace('-', '')
} finally {
    $scrollTouchHasher.Dispose()
}
if ($scrollTouchOracleHash -cne '20F51D7EDA2528242CC8B24609AEE4EBEC681CCC449606CEBED9975076773B16') {
    throw "Pinned LF-normalized direct-Pascal SCROLLTH oracle hash changed: $scrollTouchOracleHash"
}
$expectedOutputs['SCROLLTH.OUT'] = @([IO.File]::ReadAllLines($scrollTouchOracle))

# BLINKPRB.WriteField appends a separator after every numeric field, including
# the last field on each direct-Pascal output row. Preserve those text bytes.
$expectedOutputs['BLINKPRB.OUT'] = @($expectedOutputs['BLINKPRB.OUT'] | ForEach-Object { $_ + ' ' })

foreach ($fileName in $expectedOutputs.Keys) {
    $outputPath = Join-Path $stageRoot $fileName
    if (-not (Test-Path -LiteralPath $outputPath -PathType Leaf)) {
        throw "Pascal probe did not write $fileName. See $stageRoot\$([IO.Path]::GetFileNameWithoutExtension($fileName)).LOG."
    }
    $actualLines = @([IO.File]::ReadAllLines($outputPath))
    $actualText = [string]::Join([char]10, $actualLines)
    $expectedText = [string]::Join([char]10, $expectedOutputs[$fileName])
    if ($actualText -cne $expectedText) {
        throw ("Unexpected Turbo Pascal output in {0}: {1}{2}" -f $fileName, [Environment]::NewLine, $actualText)
    }
    Write-Host "Turbo Pascal probe passed: $fileName"
}

$fullLoadPath = Join-Path $stageRoot 'FULLLOAD.OUT'
if (-not (Test-Path -LiteralPath $fullLoadPath -PathType Leaf)) {
    throw "Turbo Pascal absent-trailing-board probe did not write FULLLOAD.OUT. See $stageRoot\FULLLOAD.LOG."
}
$fullBoardPath = Join-Path $stageRoot 'FULLBORD.BIN'
if (-not (Test-Path -LiteralPath $fullBoardPath -PathType Leaf)) {
    throw "Turbo Pascal absent-trailing-board probe did not write FULLBORD.BIN. See $stageRoot\FULLLOAD.LOG."
}
$fullLoadLines = [IO.File]::ReadAllLines($fullLoadPath)
if ($fullLoadLines.Count -ne 1 -or $fullLoadLines[0] -notmatch '^full-load 1 15 0 0 1 missing-len 0 0 data-present ([01]) ([01])$') {
    throw "Unexpected Turbo Pascal absent-trailing-board output: $([string]::Join('; ', $fullLoadLines))"
}
$fullLoadBoardOnePresent = [int]$Matches[1]
$fullLoadLastBoardPresent = [int]$Matches[2]
Write-Host "Turbo Pascal absent-trailing-board state: deterministic fields matched expected values; zero-length BoardData[1]/[15] presence was $fullLoadBoardOnePresent/$fullLoadLastBoardPresent in this DOSBox-X allocation history."

$bindReuseOutput = [IO.File]::ReadAllLines((Join-Path $stageRoot 'BINDREUS.OUT'))
if ($bindReuseOutput.Count -ne 5 -or $bindReuseOutput[0] -cne 'started' -or $bindReuseOutput[1] -cne 'bound' -or
    $bindReuseOutput[4] -notmatch '^capture 4 ' -or
    -not (($bindReuseOutput[2] -ceq 'reused 1' -and $bindReuseOutput[3] -ceq 'follower 7') -or
        ($bindReuseOutput[2] -ceq 'reused 0' -and $bindReuseOutput[3] -ceq 'follower skipped'))) {
    throw ("Unexpected Turbo Pascal #BIND allocator trace: {0}" -f [string]::Join(' | ', $bindReuseOutput))
}
Write-Host ("Turbo Pascal #BIND allocator trace: {0} | {1}" -f $bindReuseOutput[2], $bindReuseOutput[3])

$bindOrderOutput = [IO.File]::ReadAllLines((Join-Path $stageRoot 'BINDORDR.OUT'))
if ($bindOrderOutput.Count -ne 5 -or $bindOrderOutput[0] -cne 'started' -or
    $bindOrderOutput[1] -cne 'bound' -or $bindOrderOutput[2] -cne 'reuse 1 0 0 1' -or
    $bindOrderOutput[3] -cne 'followers 7 8' -or $bindOrderOutput[4] -notmatch '^capture 7 ') {
    throw ("Unexpected Turbo Pascal #BIND FIFO reuse-order trace: {0}" -f [string]::Join(' | ', $bindOrderOutput))
}

$shortReadPath = Join-Path $stageRoot 'SHORTRD.OUT'
if (-not (Test-Path -LiteralPath $shortReadPath -PathType Leaf)) {
    throw "Turbo Pascal short-board-read probe did not write SHORTRD.OUT. See $stageRoot\SHORTRD.LOG."
}
$shortReadLines = [IO.File]::ReadAllLines($shortReadPath)
if ($shortReadLines.Count -ne 1 -or $shortReadLines[0] -notmatch '^short-read 1 15 0 0 16 1 data 17 34 51 68 tail ([0-9]{1,3})$') {
    throw "Unexpected Turbo Pascal short-board-read output: $([string]::Join('; ', $shortReadLines))"
}
$shortReadTailByte = [int]$Matches[1]
if ($shortReadTailByte -gt 255) { throw "Turbo Pascal short-read tail was outside byte range: $shortReadTailByte" }
Write-Host "Turbo Pascal short payload read succeeds; unread tail byte $shortReadTailByte is allocator-dependent."
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'SOUNDFRQ.OUT') -PathType Leaf)) {
    throw "Turbo Pascal sound-frequency probe did not write SOUNDFRQ.OUT. See $stageRoot\SOUNDFRQ.LOG."
}

if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'PASOUT.SAV') -PathType Leaf)) {
    throw "WorldSaveProbe did not write PASOUT.SAV. See $stageRoot\WORLDSAV.LOG."
}
foreach ($signedWorldFixture in @('WRS0.SAV', 'WRS1.SAV', 'WRS2.SAV', 'WRS3.SAV', 'WRS4.SAV')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $signedWorldFixture) -PathType Leaf)) {
        throw "WorldSaveProbe signed-field case did not write $signedWorldFixture. See $stageRoot\WORLDSAV.LOG."
    }
}
foreach ($booleanWorldFixture in @('BLS0.SAV', 'BLS1.SAV', 'BLS2.SAV', 'BLS3.SAV', 'BLS0.ZZT', 'BLS1.ZZT', 'BLS2.ZZT', 'BLS3.ZZT')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $booleanWorldFixture) -PathType Leaf)) {
        throw "WorldSaveProbe raw-Boolean case did not write $booleanWorldFixture. See $stageRoot\WORLDSAV.LOG."
    }
}
foreach ($staleTailWorldFixture in @('SAVTAIL.SAV', 'ZZTTAIL.ZZT')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $staleTailWorldFixture) -PathType Leaf)) {
        throw "WorldSaveProbe stale-tail case did not write $staleTailWorldFixture. See $stageRoot\WORLDSAV.LOG."
    }
}
foreach ($cp437WorldFixture in @('CP437.ZZT', 'CP437.SAV')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $cp437WorldFixture) -PathType Leaf)) {
        throw "WorldSaveProbe CP437 short-string case did not write $cp437WorldFixture. See $stageRoot\WORLDSAV.LOG."
    }
}
foreach ($worldBoardCountFixture in @('BCNT0.SAV', 'BCNT1.SAV', 'BCNT99.SAV', 'BCNT100.SAV', 'BCNT0.ZZT', 'BCNT1.ZZT', 'BCNT99.ZZT', 'BCNT100.ZZT')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $worldBoardCountFixture) -PathType Leaf)) {
        throw "WorldSaveProbe board-count case did not write $worldBoardCountFixture. See $stageRoot\WORLDSAV.LOG."
    }
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'PASPROBE.HI') -PathType Leaf)) {
    throw "HiSaveProbe did not write PASPROBE.HI. See $stageRoot\HISAVPRB.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'BOARDENC.BRD') -PathType Leaf)) {
    throw "BoardClose probe did not write BOARDENC.BRD. See $stageRoot\BOARDENC.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'BOARDENC.ZZT') -PathType Leaf)) {
    throw "BoardClose/WorldSave probe did not write BOARDENC.ZZT. See $stageRoot\BOARDENC.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'ALIAS.BRD') -PathType Leaf)) {
    throw "Direct Pascal BoardClose shared-DataLen probe did not write ALIAS.BRD. See $stageRoot\BRDALI.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'ALIAS2.BRD') -PathType Leaf)) {
    throw "Direct Pascal BoardClose chained-DataLen probe did not write ALIAS2.BRD. See $stageRoot\BRDALI.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'BRDALI.OUT') -PathType Leaf)) {
    throw "Direct Pascal BoardClose shared/chained-DataLen probe did not write BRDALI.OUT. See $stageRoot\BRDALI.LOG."
}
if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'ZCLSALI.OUT') -PathType Leaf)) {
    throw "Direct Pascal zero-length BoardClose/BoardOpen alias probe did not write ZCLSALI.OUT. See $stageRoot\ZCLSALI.LOG."
}
foreach ($negativeZeroFixture in @('ZNEGZERO.OUT', 'ZNEGZERO.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $negativeZeroFixture) -PathType Leaf)) {
        throw "Direct Pascal negative-to-zero alias probe did not write $negativeZeroFixture."
    }
}
foreach ($negativeNonNullFixture in @('NNEGZERO.OUT', 'NNEGZERO.BRD', 'NNEGCAN.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $negativeNonNullFixture) -PathType Leaf)) {
        throw "Direct Pascal non-nil zero-length alias probe did not write $negativeNonNullFixture."
    }
}
foreach ($aliasFixture in @('FWDZERO.OUT', 'FWDZERO.BRD', 'FWDNNI1.OUT', 'FWDNNI1.BRD', 'FWDNNI2.OUT', 'FWDNNI2.BRD', 'SELZERO.OUT', 'SELZERO.BRD', 'SELNNIL.OUT', 'SELNNIL.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $aliasFixture) -PathType Leaf)) {
        throw "Direct Pascal nil-alias probe did not write $aliasFixture."
    }
}
foreach ($signedFixture in @('SIG0.BRD', 'SIG1.BRD', 'SIG2.BRD', 'SIG3.BRD', 'SIG4.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $signedFixture) -PathType Leaf)) {
        throw "BoardClose signed-field probe did not write $signedFixture. See $stageRoot\BOARDENC.LOG."
    }
}
foreach ($booleanFixture in @('BOL0.BRD', 'BOL1.BRD', 'BOL2.BRD', 'BOL3.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $booleanFixture) -PathType Leaf)) {
        throw "BoardClose raw-Boolean probe did not write $booleanFixture. See $stageRoot\BOARDENC.LOG."
    }
}
foreach ($stringFixture in @('STR0.BRD', 'STR1.BRD', 'STR2.BRD', 'STR3.BRD', 'STR4.BRD', 'STR5.BRD', 'STR6.BRD', 'STR7.BRD', 'STR8.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $stringFixture) -PathType Leaf)) {
        throw "BoardClose short-string probe did not write $stringFixture. See $stageRoot\BOARDENC.LOG."
    }
}
foreach ($statCountFixture in @('STATC0.BRD', 'STATC1.BRD', 'STATC149.BRD', 'STATC150.BRD')) {
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $statCountFixture) -PathType Leaf)) {
        throw "BoardClose stat-count probe did not write $statCountFixture. See $stageRoot\BOARDENC.LOG."
    }
}

}
Push-Location $repoRoot
try {
if (-not $IntegratedF03Only) {
    & '.\tools\serializer-compat\verify.ps1' `
        -PascalShortLengthOutput (Join-Path $stageRoot 'SHORTLEN.OUT') `
        -PascalShortLengthFixture (Join-Path $stageRoot 'PARTLEN.ZZT') `
        -PascalShortPayloadOutput (Join-Path $stageRoot 'SHORTRD.OUT') `
        -PascalShortPayloadFixture (Join-Path $stageRoot 'PARTIAL.ZZT') `
        -PascalMissingTrailingOutput (Join-Path $stageRoot 'FULLLOAD.OUT') `
        -PascalMissingTrailingFixture (Join-Path $stageRoot 'FULLFILE.ZZT') `
        -PascalMissingTrailingBoardOutput (Join-Path $stageRoot 'FULLBORD.BIN')
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "Serializer compatibility suite failed with exit code $LASTEXITCODE." }
    & node 'tools/serializer-compat/compare-board-rle.js' `
        (Join-Path $stageRoot 'BOARDRLE.BIN') `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production board RLE count comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-boardenc.js' `
        (Join-Path $stageRoot 'BOARDENC.BRD') `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
        (Join-Path $repoRoot 'app\src\main\assets\DEMO.ZZT') `
        (Join-Path $stageRoot 'BOARDENC.ZZT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal BoardClose/WorldSave byte comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-signed-brd.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal signed .BRD field boundary differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-brd-stat-counts.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .BRD stat-count boundary differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-brd-strings.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .BRD short-string boundary differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-brd-booleans.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .BRD raw-Boolean/reserved-byte differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-brd-alias.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
        (Join-Path $stageRoot 'BRDALI.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal BoardClose/BoardOpen .BRD shared/chained-DataLen alias differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-zero-close-alias.js' $stageRoot (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'ZCLSALI.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal zero-length BoardClose/BoardOpen alias differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-negative-zero-alias.js' (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'ZNEGZERO.BRD') (Join-Path $stageRoot 'ZNEGZERO.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal negative-to-zero alias differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-negative-nonnull-alias.js' (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'NNEGZERO.BRD') (Join-Path $stageRoot 'NNEGZERO.OUT') (Join-Path $stageRoot 'NNEGCAN.BRD')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal non-nil zero-length alias differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-forward-zero-alias.js' (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'FWDZERO.BRD') (Join-Path $stageRoot 'FWDZERO.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal forward nil-alias differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-self-zero-alias.js' (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') (Join-Path $stageRoot 'SELZERO.BRD') (Join-Path $stageRoot 'SELZERO.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal self nil-alias differential failed with exit code $LASTEXITCODE." }
    foreach ($sessionIndex in 1..2) {
        & node 'tools/pascal-compat/compare-self-nonnil-alias.js' `
            (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
            (Join-Path $stageRoot "SELNNI$sessionIndex.BRD") `
            (Join-Path $stageRoot "SELNNI$sessionIndex.OUT")
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal non-nil self-alias differential failed in capture $sessionIndex with exit code $LASTEXITCODE." }
    }
    foreach ($sessionIndex in 1..2) {
        & node 'tools/pascal-compat/compare-forward-nonnil-alias.js' `
            (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
            (Join-Path $stageRoot "FWDNNI$sessionIndex.BRD") `
            (Join-Path $stageRoot "FWDNNI$sessionIndex.OUT")
        if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal forward non-nil alias differential failed in capture $sessionIndex with exit code $LASTEXITCODE." }
    }
    & node 'tools/pascal-compat/compare-editor-brd-transfer.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared-engine truncated .BRD editor-transfer comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-save.js' (Join-Path $stageRoot 'PASOUT.SAV')
    if ($LASTEXITCODE -ne 0) { throw "Pascal/C world-save comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-signed-world.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm') `
        (Join-Path $repoRoot 'app\src\main\assets\DEMO.ZZT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal signed world-field read/save differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-world-booleans.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .SAV/.ZZT Boolean/reserved-byte and short-string-tail differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-world-board-counts.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .SAV/.ZZT board-count boundary differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pascal-world-cp437.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\serializer-compatibility\world_roundtrip.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal .ZZT CP437 short-string differential failed with exit code $LASTEXITCODE." }
    $hiTruncationMatrix = Join-Path $stageRoot 'HITRUNC.MAT'
    $hiTruncationMatrixBytes = 1590 * 1590
    if (-not (Test-Path -LiteralPath $hiTruncationMatrix -PathType Leaf) -or
        (Get-Item -LiteralPath $hiTruncationMatrix).Length -ne $hiTruncationMatrixBytes) {
        throw "Turbo Pascal .HI truncation matrix is missing or has the wrong size; expected $hiTruncationMatrixBytes bytes."
    }
    Write-Host 'Turbo Pascal HighScoresLoad direct truncation matrix: 1,590 inputs, lengths 0..1,589.'
    & '.\tools\highscore-compat\verify.ps1' `
        -PascalHiPath (Join-Path $stageRoot 'PASPROBE.HI') `
        -PascalLoadDirectory $stageRoot `
        -PascalInsertionDirectory $stageRoot `
        -PascalTruncationMatrixPath $hiTruncationMatrix
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "High-score compatibility suite failed with exit code $LASTEXITCODE." }
    & '.\tools\runtime-compat\verify.ps1'
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pause-on-error.js' `
        (Join-Path $stageRoot 'PAUSERR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PauseOnError sound comparison failed with exit code $LASTEXITCODE." }
    $pauseOnErrorOracleText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'oracle-outputs\PAUSERR.OUT'))).Replace("`r`n", "`n")
    $pauseOnErrorActualText = [Text.Encoding]::ASCII.GetString([IO.File]::ReadAllBytes((Join-Path $stageRoot 'PAUSERR.OUT'))).Replace("`r`n", "`n")
    if ($pauseOnErrorActualText -cne $pauseOnErrorOracleText) { throw 'Standard PauseOnError probe differs from the pinned compiled-Pascal oracle output.' }
    Write-Host 'Standard PauseOnError probe matches the pinned Pascal output and shared production sound API.'
    Write-Host 'Comparing direct Turbo Pascal Randomize DOS-time seeds with the shared production conversion...'
    & node 'tools/pascal-compat/compare-randomize-time.js' `
        (Join-Path $stageRoot 'RNDMTIME.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\rng.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Randomize DOS-time comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-board-edge.js' `
        (Join-Path $stageRoot 'BOARDENT.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\board_edge.wasm') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production board-edge transition differential failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-spinning-gun.js' `
        (Join-Path $stageRoot 'SPINGUN.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\spinning_gun.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Spinning Gun comparison failed with exit code $LASTEXITCODE." }
    $inputMatrixPath = Join-Path $stageRoot 'INPUTMAT.OUT'
    if (-not (Test-Path -LiteralPath $inputMatrixPath -PathType Leaf)) {
        throw 'Direct Pascal input-length matrix was not produced.'
    }
    & node 'tools/pascal-compat/compare-input-buffer.js' `
        (Join-Path $stageRoot 'INPUTBUF.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\player_input.wasm') `
        $inputMatrixPath
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production queued-arrow comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-player-tick.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production player-tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-player-branches.js' `
        (Join-Path $stageRoot 'PLAYERBR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick message-branch comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-game-clock.js' `
        (Join-Path $stageRoot 'SOUNDCLK.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\game_clock.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production system-clock comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-sound-handoff.js' `
        (Join-Path $stageRoot 'SOUNDCNT.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\game_clock.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BIOS/PIT sound-clock handoff comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-sound-tick.js' `
        (Join-Path $stageRoot 'SOUNDTIK.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production sound-timer comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-zero-speed-loop.js' `
        (Join-Path $stageRoot 'ZEROSPD.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\tick_exit.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production zero-speed loop comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-game-schedule.js' `
        (Join-Path $stageRoot 'GAMESCHD.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\tick_exit.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production deterministic game schedule comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-editor-flood-fill.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo editor flood-fill comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-editor-placement.js' `
        (Join-Path $stageRoot 'EDPLACE.OUT') `
        (Join-Path $stageRoot 'EDSTAT.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/Android editor placement-adapter comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-editor-set-copy.js' `
        $editorSetCopyOutputPath `
        (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorSetAndCopyTile comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-editor-board-info.js' `
        (Join-Path $stageRoot 'EDBINFO.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm') `
        (Join-Path $stageRoot 'EDBTIME.OUT') `
        (Join-Path $stageRoot 'EDBNEI.OUT') `
        (Join-Path $stageRoot 'EDBTITL.OUT') `
        (Join-Path $stageRoot 'EDBCAN.OUT') `
        (Join-Path $stageRoot 'EDBLIM.OUT') `
        (Join-Path $stageRoot 'EDBOOR.OUT') `
        (Join-Path $stageRoot 'EDBAPP.OUT') `
        (Join-Path $stageRoot 'EDBVAL.OUT') `
        (Join-Path $stageRoot 'EDBNCAN.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorEditBoardInfo comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-editor-clear-board.js' `
        (Join-Path $stageRoot 'EDCLR.OUT') `
        (Join-Path $PSScriptRoot 'oracle-outputs\EDCLR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\editor_flood_fill.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo EditorClearBoard comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-element-defs.js' `
        (Join-Path $stageRoot 'ELDEFPRB.OUT') `
        (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_element_defs.inc')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production element-definition comparison failed with exit code $LASTEXITCODE." }
	$editorModeOracle = Join-Path $PSScriptRoot 'oracle-outputs\ELMODE.OUT'
	$editorModeOutput = Join-Path $stageRoot 'ELMODE.OUT'
	if (-not (Test-Path -LiteralPath $editorModeOracle -PathType Leaf) -or
		-not (Test-Path -LiteralPath $editorModeOutput -PathType Leaf)) {
		throw 'Pinned or fresh direct Pascal editor element-mode output is missing.'
	}
	$editorModeOracleBytes = [IO.File]::ReadAllBytes($editorModeOracle)
	$editorModeBytes = [IO.File]::ReadAllBytes($editorModeOutput)
	if ($editorModeBytes.Length -ne $editorModeOracleBytes.Length -or
		[Convert]::ToBase64String($editorModeBytes) -cne [Convert]::ToBase64String($editorModeOracleBytes)) {
		throw 'Direct Pascal editor element-mode output differs from its pinned oracle.'
	}
	& node 'tools/pascal-compat/compare-editor-mode.js' `
		(Join-Path $stageRoot 'ELMODE.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/shared LibZoo editor element-mode comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-default-element-callbacks.js' `
        (Join-Path $stageRoot 'DEFCB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production default element callback comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-sound-frequency.js' `
        (Join-Path $stageRoot 'SOUNDFRQ.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production sound-frequency comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-if.js' `
        (Join-Path $stageRoot 'OOPIF.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP IF comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-counter.js' `
        (Join-Path $stageRoot 'OOPGIV.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #GIVE/#TAKE comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-unknown-counter.js' `
        (Join-Path $stageRoot 'OOPGIVU.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP unknown-counter comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-char.js' `
        (Join-Path $stageRoot 'OOPCHAR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #CHAR comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-char-cells.js' `
        (Join-Path $stageRoot 'OOPCHARC.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_place_tile_cell.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #CHAR cell comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-put.js' `
        (Join-Path $stageRoot 'OOPPUT.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #PUT comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-put-push.js' `
        (Join-Path $stageRoot 'OOPPUSH.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #PUT push comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-shoot-projectile.js' `
        $oopBulletOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\board_shoot.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #SHOOT projectile comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-place-tile.js' `
        $oopPlaceTileOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OopPlaceTile comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-restart-label.js' `
        $oopRestartLabelOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production targeted OopFindLabel RESTART comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-script-entry.js' `
        $oopEntryOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP script-entry comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-change.js' `
        $oopChangeOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #CHANGE comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-flags.js' `
        $oopFlagsOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP flag-storage comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-send.js' `
        $oopSendOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP #SEND comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-object-tick.js' `
        (Join-Path $stageRoot 'OBJTIK.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementObjectTick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-object-touch.js' `
        (Join-Path $stageRoot 'OBJTOUCH.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementObjectTouch comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-flow.js' `
        (Join-Path $stageRoot 'OOPFLOW.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP flow comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-random-walk.js' `
        (Join-Path $stageRoot 'OOPRND.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP random-direction comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-transition-table.js' `
        (Join-Path $stageRoot 'TRNTBL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production GenerateTransitionTable comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-transition-cells.js' `
        (Join-Path $stageRoot 'TRNDRAW.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production transition cell rendering comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-parser.js' `
        (Join-Path $stageRoot 'OOPPARSE.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP parser comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-any.js' `
        (Join-Path $stageRoot 'OOPANY.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP ANY element-name comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-bind.js' `
        (Join-Path $stageRoot 'BINDSEL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BIND selector comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-bind-self.js' `
        (Join-Path $stageRoot 'BINDPROB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_label.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BIND SELF comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-bind-reuse.js' `
        (Join-Path $stageRoot 'BINDREUS.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BIND alias/AddStat comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-stat-bind-remove.js' `
        (Join-Path $stageRoot 'BINDREM1.OUT') `
        (Join-Path $stageRoot 'BINDREM2.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production #BIND source/recipient removal comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-bind-order.js' `
        (Join-Path $stageRoot 'BINDORDR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BIND FIFO reuse-order comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-oop-bind-tail.js' `
        $stageRoot `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production OOP BIND tail-split comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-slime-tick.js' `
        (Join-Path $stageRoot 'SLIMEPRB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Slime tick comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-slime-tick-cells.js' `
		(Join-Path $stageRoot 'SLIMCE.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Slime tick cell comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-slime-touch.js' `
		(Join-Path $stageRoot 'DAMAGE.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementSlimeTouch comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-damaging-touch.js' `
		(Join-Path $stageRoot 'DAMAGE.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementDamagingTouch comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-passage-touch.js' `
		(Join-Path $stageRoot 'PASSAGE.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementPassageTouch comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-transporter-touch.js' `
		(Join-Path $stageRoot 'TRANSPRT.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\transporter.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementTransporterTouch comparison failed with exit code $LASTEXITCODE." }
	& node 'tools/pascal-compat/compare-pushable-touch.js' `
		(Join-Path $stageRoot 'PUSHTCH.OUT') `
		(Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production ElementPushableTouch comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-bomb-tick.js' `
        (Join-Path $stageRoot 'BOMB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Bomb tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-conveyor-tick.js' `
        (Join-Path $stageRoot 'CONVPRB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Conveyor tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-star-tick.js' `
        (Join-Path $stageRoot 'STARPRB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
        (Join-Path $stageRoot 'STARBPRB.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Star tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-tiger-tick.js' `
        (Join-Path $stageRoot 'TIGER.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Tiger tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-centipede-tick.js' `
        (Join-Path $stageRoot 'CENTIP.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
        (Join-Path $stageRoot 'CENTIA1.OUT') `
        (Join-Path $stageRoot 'CENTIA2.OUT') `
        (Join-Path $stageRoot 'CENTIA3.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Centipede tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-centipede-rng.js' `
        (Join-Path $stageRoot 'CENTIRNG.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Centipede aligned-axis RNG comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-draw-surroundings-rng.js' `
        (Join-Path $stageRoot 'DRAWRNG.OUT') `
        (Join-Path $stageRoot 'DRAWCEL.OUT') `
		(Join-Path $stageRoot 'DRAWPOS.BIN') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings RNG comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-draw-star-damage.js' `
        (Join-Path $stageRoot 'DRAWSTAR.OUT') `
        (Join-Path $stageRoot 'DRAWSTC.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings Star-damage comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-draw-breakable-bomb.js' `
        (Join-Path $stageRoot 'DRAWBRK.OUT') `
        (Join-Path $stageRoot 'DRWBCEL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings Breakable comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-draw-phase2-breakable.js' `
        (Join-Path $stageRoot 'DRAWPH2.OUT') `
        (Join-Path $stageRoot 'DRW2CEL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings phase-two Breakable comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-draw-phase2-nonbreakable.js' `
        (Join-Path $stageRoot 'DRAWPH2F.OUT') `
        (Join-Path $stageRoot 'DRW2FCL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DrawPlayerSurroundings phase-two non-Breakable comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-drum-table.js' `
        (Join-Path $stageRoot 'DRUMRNG.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\sound_tick.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production SoundInitDrumTable RNG comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-element-draw.js' `
        (Join-Path $stageRoot 'DRAWPRB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production element draw comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-board-tile-output.js' `
        (Join-Path $stageRoot 'TILEOUT.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardDrawTile comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-board-border-output.js' `
        (Join-Path $stageRoot 'BORDRPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production BoardDrawBorder comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-message-timer.js' `
        (Join-Path $stageRoot 'MSGTIK.OUT') `
        (Join-Path $stageRoot 'MSGCEL.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production message timer comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-item-touch.js' `
        (Join-Path $stageRoot 'ITEMDIF.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ammo/Gem touch comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-item-message.js' `
        (Join-Path $stageRoot 'ITEMMSG.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ammo/Gem first-use-message comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-blink-wall-tick.js' `
        (Join-Path $stageRoot 'BLINKPRB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Blink Wall tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-scroll-tick.js' `
        (Join-Path $stageRoot 'SCROLLTK.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Scroll tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-scroll-touch.js' `
        (Join-Path $stageRoot 'SCROLLTH.OUT') `
        (Join-Path $stageRoot 'SCROLLCE.OUT') `
        (Join-Path $stageRoot 'SCROLLSC.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Scroll touch comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-pusher-duplicator-tick.js' `
        (Join-Path $stageRoot 'PUSHDUP.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm') `
        (Join-Path $stageRoot 'PUSHCEL.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Pusher and Duplicator tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-ruffian-tick.js' `
        (Join-Path $stageRoot 'RUFFIAN.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Ruffian tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-bear-tick.js' `
        (Join-Path $stageRoot 'BEARPROB.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Bear tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-shark-tick.js' `
        (Join-Path $stageRoot 'SHARK.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Shark tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-lion-tick.js' `
        (Join-Path $stageRoot 'LION.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\oop_movement.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production Lion tick comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $syntheticReplayRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $syntheticReplayRoot 'INTEGSND.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEGCEL.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEGSAV.SAV') `
        (Join-Path $syntheticReplayRoot 'INTEGLOD.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEG2SV.SAV') `
        'synthetic'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production integrated gameplay comparison failed with exit code $LASTEXITCODE." }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $demoReplayRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $demoReplayRoot 'INTEGSND.OUT') `
        (Join-Path $demoReplayRoot 'INTEGCEL.OUT') `
        (Join-Path $demoReplayRoot 'INTEGSAV.SAV') `
        (Join-Path $demoReplayRoot 'INTEGLOD.OUT') `
        (Join-Path $demoReplayRoot 'INTEG2SV.SAV') `
        'demo-traversal' `
        (Join-Path $stageRoot 'DEMO.ZZT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production DEMO traversal comparison failed with exit code $LASTEXITCODE." }
    Write-Host 'Compiling and running the F02 wall/pusher/duplicator gameplay replay: MOTIONIN'
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'MOTIONIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'MOTIONIN.EXE') -Force -ErrorAction SilentlyContinue
    Invoke-DosboxSession 'MOTIONINT-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC MOTIONIN.PAS > MOTCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'MOTIONIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\MOTIONIN.EXE. See $stageRoot\MOTCOMP.LOG and $stageRoot\MOTIONINT-COMPILE.LOG."
    }
    Invoke-DosboxSession 'MOTIONIN' @('BIN\MOTIONIN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F02 integrated replay did not write $fixtureOutput. See $stageRoot\MOTIONIN.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'walls-pushers-duplicators'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F02 walls/pushers/duplicators replay failed with exit code $LASTEXITCODE." }
}
    # The normalized tape is needed only by F03. Inject it for this fixture's
    # compilation alone: adding its static string to INPUT changes the Pascal
    # heap boundary and perturbs unrelated allocator-sensitive oracle probes.
    if ($IntegratedF03Only) {
        Write-Host 'Compiling the instrumented Pascal engine units for focused F03 replay.'
        Invoke-DosboxSession 'F03-ENGINE' @('TPC.EXE /B /EBIN /GD /ISRC /USRC SRC\ZZT.PAS > ENGINE.LOG')
        $engineLogPath = Join-Path $stageRoot 'ENGINE.LOG'
        if (-not (Test-Path -LiteralPath $engineLogPath -PathType Leaf) -or
            [IO.File]::ReadAllText($engineLogPath) -match 'Error\s+\d+:') {
            throw "Turbo Pascal F03 engine compilation reported an error. See $engineLogPath."
        }
    }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'COMBATIN.PAS') -Destination (Join-Path $stageRoot 'COMBATIN.PAS') -Force
    $stagedInput = $stagedInputWithoutNormalizedTape
    $normalizedInterfaceAnchor = 'function InputProbeGetKeyBuffer: string;'
    $normalizedInterfaceIndex = $stagedInput.IndexOf($normalizedInterfaceAnchor, [StringComparison]::Ordinal)
    if ($normalizedInterfaceIndex -lt 0) {
        throw 'Could not locate the staged Input unit interface for F03 normalized input tape injection.'
    }
    $stagedInput = $stagedInput.Insert(
        $normalizedInterfaceIndex + $normalizedInterfaceAnchor.Length,
        "`r`n`t`tprocedure InputProbeSetNormalizedTape(tape: string);`r`n`t`tfunction InputProbeGetNormalizedTape: string;"
    )
    $normalizedStateAnchor = "`tInputProbeReadKeys: string[50];"
    if (-not $stagedInput.Contains($normalizedStateAnchor)) {
        throw 'Could not locate the staged Input unit state for F03 normalized input tape injection.'
    }
    $stagedInput = $stagedInput.Replace(
        $normalizedStateAnchor,
        $normalizedStateAnchor + "`r`n`tInputProbeNormalizedTape: string[50];"
    )
    $normalizedProbeHelper = @'
procedure InputProbeSetNormalizedTape(tape: string);
begin
	InputProbeNormalizedTape := tape;
end;

function InputProbeGetNormalizedTape: string;
begin
	InputProbeGetNormalizedTape := InputProbeNormalizedTape;
end;

'@
    $stagedInput = $stagedInput.Replace($implementationAnchor, $normalizedProbeHelper + $implementationAnchor)
    $inputUpdateEndBoundary = $stagedInput.LastIndexOf('procedure InputProbeSetKeyBuffer(buffer: string);', [StringComparison]::Ordinal)
    $inputUpdateStart = if ($inputUpdateEndBoundary -ge 0) {
        $stagedInput.LastIndexOf('procedure InputUpdate;', $inputUpdateEndBoundary, [StringComparison]::Ordinal)
    } else { -1 }
    if ($inputUpdateStart -lt 0 -or $inputUpdateEndBoundary -lt 0) {
        throw 'Could not locate InputUpdate for deterministic F03 normalized input tape injection.'
    }
    $inputUpdateEnd = $stagedInput.LastIndexOf('end;', $inputUpdateEndBoundary, $inputUpdateEndBoundary - $inputUpdateStart, [StringComparison]::Ordinal)
    if ($inputUpdateEnd -lt $inputUpdateStart) { throw 'Could not locate the end of InputUpdate for F03 normalized input tape injection.' }
    $normalizedInputProbe = @'
	if Length(InputProbeNormalizedTape) <> 0 then begin
		InputDeltaX := 0;
		InputDeltaY := 0;
		InputShiftPressed := false;
		case UpCase(InputProbeNormalizedTape[1]) of
			'U': InputDeltaY := -1;
			'D': InputDeltaY := 1;
			'L': InputDeltaX := -1;
			'R': InputDeltaX := 1;
			'T': InputKeyPressed := 'T';
			'P': InputKeyPressed := 'P';
			'N': InputKeyPressed := #0;
			'F': begin
				InputDeltaX := 1;
				InputShiftPressed := true;
			end;
			'S': InputShiftPressed := true;
		end;
		if Length(InputProbeNormalizedTape) = 1 then
			InputProbeNormalizedTape := ''
		else
			InputProbeNormalizedTape := Copy(InputProbeNormalizedTape, 2, Length(InputProbeNormalizedTape) - 1);
	end else begin
		InputDeltaX := 0;
		InputDeltaY := 0;
		InputShiftPressed := false;
		InputKeyPressed := #0;
	end;
'@
    $stagedInput = $stagedInput.Insert($inputUpdateEnd, $normalizedInputProbe)
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Write-Host 'Compiling and running the F03 combat/key/door/pickup gameplay replay: COMBATIN'
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'COMBATIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'COMBATIN.EXE') -Force -ErrorAction SilentlyContinue
    Invoke-DosboxSession 'COMBAT-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC COMBATIN.PAS > COMBCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'COMBATIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\COMBATIN.EXE. See $stageRoot\COMBCOMP.LOG and $stageRoot\COMBAT-COMPILE.LOG."
    }
    [IO.File]::WriteAllText($stagedInputPath, $stagedInputWithoutNormalizedTape, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'COMBATIN' @('BIN\COMBATIN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F03 integrated replay did not write $fixtureOutput. See $stageRoot\COMBATIN.LOG."
        }
    }
    if ($IntegratedF03Only) {
        Push-Location $repoRoot
        try {
            & '.\tools\runtime-compat\verify.ps1'
            if ($LASTEXITCODE -ne 0) { throw "Runtime compatibility suite failed with exit code $LASTEXITCODE." }
        } finally {
            Pop-Location
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'combat-keys-pickups'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F03 combat/key/door/pickup replay failed with exit code $LASTEXITCODE." }
    if ($IntegratedF03Only) {
        Write-Host 'Focused F03 combat/key/door/repeated-pickup Pascal and production replay passed.'
        return
    }

    Write-Host 'Compiling and running the F04 stat-order/interacting-script gameplay replay: STATORD'
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'STATORD.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'STATORD.EXE') -Force -ErrorAction SilentlyContinue
    Invoke-DosboxSession 'STATORD-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC STATORD.PAS > STATORCP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'STATORD.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\STATORD.EXE. See $stageRoot\STATORCP.LOG and $stageRoot\STATORD-COMPILE.LOG."
    }
    Invoke-DosboxSession 'STATORD' @('BIN\STATORD.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F04 integrated replay did not write $fixtureOutput. See $stageRoot\STATORD.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'object-stat-order'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F04 object-stat-order replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F05 board-neighbor/passage gameplay replay: BOARDPASSIN'
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'BRDPASS.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'BRDPASS.EXE') -Force -ErrorAction SilentlyContinue
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'BOARDPASSIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC BRDPASS.PAS > BRDCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'BRDPASS.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\BRDPASS.EXE. See $stageRoot\BRDCOMP.LOG and $stageRoot\BOARDPASSIN-COMPILE.LOG."
    }
    [IO.File]::WriteAllText($stagedInputPath, $stagedInputWithoutNormalizedTape, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'BOARDPASSIN' @('BIN\BRDPASS.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F05 integrated replay did not write $fixtureOutput. See $stageRoot\BRDPASS.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'board-neighbors-passages'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F05 board-neighbor/passage replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F06 dark-room/torch/Energizer/timer/death gameplay replay: DARKIN'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'DARKIN.PAS') -Destination (Join-Path $stageRoot 'DARKIN.PAS')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'DARKIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'DARKIN.EXE') -Force -ErrorAction SilentlyContinue
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'DARKIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC DARKIN.PAS > DARKCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'DARKIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\DARKIN.EXE. See $stageRoot\DARKCOMP.LOG and $stageRoot\DARKIN-COMPILE.LOG."
    }
    [IO.File]::WriteAllText($stagedInputPath, $stagedInputWithoutNormalizedTape, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'DARKIN' @('BIN\DARKIN.EXE') 'max'
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F06 integrated replay did not write $fixtureOutput. See $stageRoot\DARKIN.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'dark-room-torch-energizer-timers-death'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F06 dark-room/timer/death replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F07 positive-speed/pause/delayed-input replay: PAUSEIN'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'PAUSEIN.PAS') -Destination (Join-Path $stageRoot 'PAUSEIN.PAS')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'PAUSEIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'PAUSEIN.EXE') -Force -ErrorAction SilentlyContinue
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'PAUSEIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC PAUSEIN.PAS > PAUSECOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'PAUSEIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\PAUSEIN.EXE. See $stageRoot\PAUSECOMP.LOG and $stageRoot\PAUSEIN-COMPILE.LOG."
    }
    [IO.File]::WriteAllText($stagedInputPath, $stagedInputWithoutNormalizedTape, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'PAUSEIN' @('BIN\PAUSEIN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F07 integrated replay did not write $fixtureOutput. See $stageRoot\PAUSEIN.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'pause-positive-scheduler-delayed-input'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F07 pause/scheduler/delayed-input replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F08 save/restore/world-reload/board-change replay: SAVEIN'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'SAVEIN.PAS') -Destination (Join-Path $stageRoot 'SAVEIN.PAS')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'INTEGWRL.ZZT', 'INTEGWRL.OUT')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'SAVECOMP.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'SAVEIN.EXE') -Force -ErrorAction SilentlyContinue
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'SAVEIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC SAVEIN.PAS > SAVECOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'SAVEIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\SAVEIN.EXE. See $stageRoot\SAVECOMP.LOG and $stageRoot\SAVEIN-COMPILE.LOG."
    }
    [IO.File]::WriteAllText($stagedInputPath, $stagedInputWithoutNormalizedTape, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'SAVEIN' @('BIN\SAVEIN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'INTEGWRL.ZZT', 'INTEGWRL.OUT')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F08 integrated replay did not write $fixtureOutput. See $stageRoot\SAVEIN.LOG."
        }
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'save-restore-world-reload-board-change' `
        (Join-Path $stageRoot 'INTEGWRL.ZZT') `
        (Join-Path $stageRoot 'INTEGWRL.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F08 save/restore/world-reload/board-change replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F09 editor/.BRD round-trip/gameplay replay: EDITORIN'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'EDITORIN.PAS') -Destination (Join-Path $stageRoot 'EDITORIN.PAS')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'ABCGH.BRD')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'EDITORIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'EDITORIN.EXE') -Force -ErrorAction SilentlyContinue

    $stagedInput = $stagedInputWithoutNormalizedTape
    $editorTapeInterfaceAnchor = 'function InputProbeGetKeyBuffer: string;'
    $editorTapeInterfaceIndex = $stagedInput.IndexOf($editorTapeInterfaceAnchor, [StringComparison]::Ordinal)
    if ($editorTapeInterfaceIndex -lt 0) {
        throw 'Could not locate the staged Input unit interface for the F09 editor key tape.'
    }
    $stagedInput = $stagedInput.Insert(
        $editorTapeInterfaceIndex + $editorTapeInterfaceAnchor.Length,
        "`r`n`t`tprocedure InputProbeSetEditorTape(tape: string);`r`n`t`tfunction InputProbeGetEditorTape: string;"
    )
    $editorTapeStateAnchor = "`tInputProbeReadKeys: string[50];"
    if (-not $stagedInput.Contains($editorTapeStateAnchor)) {
        throw 'Could not locate the staged Input unit state for the F09 editor key tape.'
    }
    $stagedInput = $stagedInput.Replace($editorTapeStateAnchor,
        $editorTapeStateAnchor + "`r`n`tInputProbeEditorTape: string[50];`r`n`tInputProbeEditorTapeEnabled: boolean;")
    $editorTapeHelpers = @'
procedure InputProbeSetEditorTape(tape: string);
begin
	InputProbeEditorTape := tape;
	InputProbeEditorTapeEnabled := Length(tape) <> 0;
end;

function InputProbeGetEditorTape: string;
begin
	InputProbeGetEditorTape := InputProbeEditorTape;
end;

'@
    $stagedInput = $stagedInput.Replace($implementationAnchor, $editorTapeHelpers + $implementationAnchor)
    $inputUpdateStart = $stagedInput.LastIndexOf('procedure InputUpdate;', [StringComparison]::Ordinal)
    $inputUpdateNextRoutine = $stagedInput.IndexOf('procedure InputProbeSetKeyBuffer(buffer: string);', $inputUpdateStart, [StringComparison]::Ordinal)
    if ($inputUpdateStart -lt 0 -or $inputUpdateNextRoutine -lt 0) {
        throw 'Could not locate staged InputUpdate for the F09 editor key tape.'
    }
    $inputUpdateSource = $stagedInput.Substring($inputUpdateStart, $inputUpdateNextRoutine - $inputUpdateStart)
    $inputUpdateEndOffset = $inputUpdateSource.LastIndexOf('end;', [StringComparison]::Ordinal)
    if ($inputUpdateEndOffset -lt 0) { throw 'Could not locate the end of staged InputUpdate for F09.' }
    $editorTapeHook = @'
		if InputProbeEditorTapeEnabled then begin
			InputDeltaX := 0;
			InputDeltaY := 0;
			InputShiftPressed := false;
			if Length(InputProbeEditorTape) <> 0 then begin
				InputKeyPressed := InputProbeEditorTape[1];
				if Length(InputProbeEditorTape) = 1 then
					InputProbeEditorTape := ''
				else
					InputProbeEditorTape := Copy(InputProbeEditorTape, 2, Length(InputProbeEditorTape) - 1);
				case InputKeyPressed of
					KEY_UP: InputDeltaY := -1;
					KEY_DOWN: InputDeltaY := 1;
					KEY_LEFT: InputDeltaX := -1;
					KEY_RIGHT: InputDeltaX := 1;
				end;
			end else
				InputKeyPressed := #0;
		end;
'@
    $stagedInput = $stagedInput.Insert($inputUpdateStart + $inputUpdateEndOffset, $editorTapeHook)
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'EDITORIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC EDITORIN.PAS > EDITORCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'EDITORIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\EDITORIN.EXE. See $stageRoot\EDITORCOMP.LOG and $stageRoot\EDITORIN-COMPILE.LOG."
    }
    Invoke-DosboxSession 'EDITORIN' @('BIN\EDITORIN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'ABCGH.BRD')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F09 editor/.BRD replay did not write $fixtureOutput. See $stageRoot\EDITORIN.LOG."
        }
    }
    $stagedInput = $stagedInputWithoutNormalizedTape
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'editor-brd-roundtrip-play' `
        (Join-Path $stageRoot 'ABCGH.BRD')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F09 editor/.BRD round-trip/gameplay replay failed with exit code $LASTEXITCODE." }

    & node 'tools/pascal-compat/check-integrated-diagnostics.js' `
        'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $syntheticReplayRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $syntheticReplayRoot 'INTEGSND.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEGCEL.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEGSAV.SAV') `
        (Join-Path $syntheticReplayRoot 'INTEGLOD.OUT') `
        (Join-Path $syntheticReplayRoot 'INTEG2SV.SAV') `
        (Join-Path $stageRoot 'INTEGPR_DIAG_MUTATION.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production integrated diagnostic negative control failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the F10 malformed-load/high-score/gameplay replay: F10IN'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'F10IN.PAS') -Destination (Join-Path $stageRoot 'F10IN.PAS')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'F10BAD.OUT', 'F10STAT.OUT', 'F10ROOM.HI')) {
        Remove-Item -LiteralPath (Join-Path $stageRoot $fixtureOutput) -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath (Join-Path $stageRoot 'F10IN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'F10IN.EXE') -Force -ErrorAction SilentlyContinue
    $malformedWorldBytes = New-Object byte[] 512
    $malformedWorldBytes[0] = 0xFE
    $malformedWorldBytes[1] = 0xFF
    [IO.File]::WriteAllBytes((Join-Path $stageRoot 'F10BAD.ZZT'), $malformedWorldBytes)
    $stagedInput = $stagedInputWithoutNormalizedTape
    [IO.File]::WriteAllText($stagedInputPath, $stagedInput, [Text.UTF8Encoding]::new($false))
    Invoke-DosboxSession 'F10IN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC F10IN.PAS > F10COMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'F10IN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\F10IN.EXE. See $stageRoot\F10COMP.LOG and $stageRoot\F10IN-COMPILE.LOG."
    }
    Invoke-DosboxSession 'F10IN-RUN' @('BIN\F10IN.EXE')
    foreach ($fixtureOutput in @('INTEGPR.OUT', 'INTEGSND.OUT', 'INTEGCEL.OUT', 'INTEGSAV.SAV', 'INTEGLOD.OUT', 'INTEG2SV.SAV', 'F10BAD.OUT', 'F10STAT.OUT', 'F10ROOM.HI')) {
        if (-not (Test-Path -LiteralPath (Join-Path $stageRoot $fixtureOutput) -PathType Leaf)) {
            throw "Pascal F10 malformed-load/high-score replay did not write $fixtureOutput. See $stageRoot\F10IN.LOG."
        }
    }
    if ((Get-Item -LiteralPath (Join-Path $stageRoot 'F10ROOM.HI')).Length -ne 1590) {
        throw 'Pascal F10 HighScoresAdd did not write the exact 1,590-byte HI record.'
    }
    & node 'tools/pascal-compat/compare-integrated-gameplay.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        (Join-Path $stageRoot 'INTEGSND.OUT') `
        (Join-Path $stageRoot 'INTEGCEL.OUT') `
        (Join-Path $stageRoot 'INTEGSAV.SAV') `
        (Join-Path $stageRoot 'INTEGLOD.OUT') `
        (Join-Path $stageRoot 'INTEG2SV.SAV') `
        'malformed-load-high-score-insertion' `
        (Join-Path $stageRoot 'F10BAD.ZZT') `
        (Join-Path $stageRoot 'F10BAD.OUT') `
        (Join-Path $stageRoot 'F10ROOM.HI') `
        (Join-Path $stageRoot 'F10STAT.OUT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production F10 malformed-load/high-score/gameplay replay failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the direct GameTitleLoop lifecycle replay: TITLEIN'
    Remove-Item -LiteralPath (Join-Path $stageRoot 'INTEGPR.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'TITLEIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'TITLEIN.EXE') -Force -ErrorAction SilentlyContinue
    Invoke-DosboxSession 'TITLEIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC TITLEIN.PAS > TITLECOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'TITLEIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\TITLEIN.EXE. See $stageRoot\TITLECOMP.LOG and $stageRoot\TITLEIN-COMPILE.LOG."
    }
    Invoke-DosboxSession 'TITLEIN' @('BIN\TITLEIN.EXE')
    if (-not (Test-Path -LiteralPath (Join-Path $stageRoot 'INTEGPR.OUT') -PathType Leaf)) {
        throw "Pascal GameTitleLoop lifecycle replay did not write INTEGPR.OUT. See $stageRoot\TITLEIN.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        (Join-Path $stageRoot 'INTEGPR.OUT') `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production title/menu lifecycle replay failed with exit code $LASTEXITCODE." }

    $titleAbortReturnRoot = Join-Path $stageRoot 'TITLABRT'
    New-Item -ItemType Directory -Force -Path $titleAbortReturnRoot | Out-Null
    Write-Host 'Running the actual refused-abort and return-to-title lifecycle: TITLABRT'
    Invoke-DosboxSession 'TITLEIN-REFUSED-ABORT-RETURN' @('CD \TITLABRT', '..\BIN\TITLEIN.EXE A')
    $titleAbortReturnOutput = Join-Path $titleAbortReturnRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleAbortReturnOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop refused-abort return replay did not write INTEGPR.OUT. See $stageRoot\TITLEIN-REFUSED-ABORT-RETURN.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleAbortReturnOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--player-abort-return'
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production refused-abort return-to-title lifecycle differential failed with exit code $LASTEXITCODE." }

    $titleSavedWorldPlayRoot = Join-Path $stageRoot 'TITLP'
    New-Item -ItemType Directory -Force -Path $titleSavedWorldPlayRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleSavedWorldPlayRoot 'DEMO.ZZT') -Force
    Write-Host 'Running the direct GameTitleLoop P reload through the original .ZZT: TITLPLAY'
    Invoke-DosboxSession 'TITLEIN-SAVED-WORLD-PLAY' @('CD \TITLP', '..\BIN\TITLEIN.EXE S')
    $titleSavedWorldPlayOutput = Join-Path $titleSavedWorldPlayRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleSavedWorldPlayOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop P reload replay did not write INTEGPR.OUT. See $stageRoot\TITLEIN-SAVED-WORLD-PLAY.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleSavedWorldPlayOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--saved-world-play' `
        (Join-Path $titleSavedWorldPlayRoot 'DEMO.ZZT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production title-P backing-world reload differential failed with exit code $LASTEXITCODE." }

    $titleWorldSelectRoot = Join-Path $stageRoot 'TITLWLD'
    New-Item -ItemType Directory -Force -Path $titleWorldSelectRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleWorldSelectRoot 'DEMO.ZZT') -Force
    Write-Host 'Running the direct GameTitleLoop W world-select, P play, and return route: TITLWLD'
    Invoke-DosboxSession 'TITLEIN-WORLD-SELECT-PLAY' @('CD \TITLWLD', '..\BIN\TITLEIN.EXE W')
    $titleWorldSelectOutput = Join-Path $titleWorldSelectRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleWorldSelectOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop W world selection did not write INTEGPR.OUT. See $stageRoot\TITLEIN-WORLD-SELECT-PLAY.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleWorldSelectOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--world-select-play' `
        (Join-Path $titleWorldSelectRoot 'DEMO.ZZT')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production title-W world-select differential failed with exit code $LASTEXITCODE." }

    $titleMissingTrailingRoot = Join-Path $stageRoot 'TITLMIS'
    New-Item -ItemType Directory -Force -Path $titleMissingTrailingRoot | Out-Null
    $titleMissingTrailingWorld = Join-Path $titleMissingTrailingRoot 'DEMO.ZZT'
    Copy-Item -LiteralPath (Join-Path $stageRoot 'FULLFILE.ZZT') -Destination $titleMissingTrailingWorld -Force
    Write-Host 'Running the original GameTitleLoop W/P route on a world with absent trailing board records: TITLMIS'
    Invoke-DosboxSession 'TITLEIN-MISSING-TRAILING-SELECT-PLAY' @('CD \TITLMIS', '..\BIN\TITLEIN.EXE M')
    $titleMissingTrailingOutput = Join-Path $titleMissingTrailingRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleMissingTrailingOutput -PathType Leaf)) {
        throw "Pascal missing-trailing-board title route did not write INTEGPR.OUT. See $stageRoot\TITLEIN-MISSING-TRAILING-SELECT-PLAY.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleMissingTrailingOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--world-select-play' `
        $titleMissingTrailingWorld
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production missing-trailing-board title W/P route differential failed with exit code $LASTEXITCODE." }

    $missingCurrentBoardBytes = [IO.File]::ReadAllBytes((Join-Path $stageRoot 'FULLFILE.ZZT'))
    $missingCurrentBoardBytes[17] = 1
    $missingCurrentBoardBytes[18] = 0
    $missingCurrentBoardFixture = Join-Path $stageRoot 'FULLBRD1.ZZT'
    [IO.File]::WriteAllBytes($missingCurrentBoardFixture, $missingCurrentBoardBytes)
    $titleMissingCurrentBoardRoot = Join-Path $stageRoot 'TITLBRD1'
    New-Item -ItemType Directory -Force -Path $titleMissingCurrentBoardRoot | Out-Null
    $titleMissingCurrentBoardWorld = Join-Path $titleMissingCurrentBoardRoot 'DEMO.ZZT'
    Copy-Item -LiteralPath $missingCurrentBoardFixture -Destination $titleMissingCurrentBoardWorld -Force
    Write-Host 'Running the original GameTitleLoop W/P route on a truncated world whose header names absent board 1: TITLBRD1'
    Invoke-DosboxSession 'TITLEIN-MISSING-CURRENT-BOARD-SELECT-PLAY' @('CD \TITLBRD1', '..\BIN\TITLEIN.EXE N')
    $titleMissingCurrentBoardOutput = Join-Path $titleMissingCurrentBoardRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleMissingCurrentBoardOutput -PathType Leaf)) {
        throw "Pascal missing-current-board title route did not write INTEGPR.OUT. See $stageRoot\TITLEIN-MISSING-CURRENT-BOARD-SELECT-PLAY.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleMissingCurrentBoardOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--world-select-play-empty' `
        $titleMissingCurrentBoardWorld
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production missing-current-board title W/P route differential failed with exit code $LASTEXITCODE." }

    $titleRestoreRoot = Join-Path $stageRoot 'TITLER'
    New-Item -ItemType Directory -Force -Path $titleRestoreRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleRestoreRoot 'DEMO.ZZT') -Force
    Write-Host 'Running the direct GameTitleLoop .SAV restore lifecycle replay: TITLER'
    Invoke-DosboxSession 'TITLEIN-SAVE' @('CD \TITLER', '..\BIN\TITLEIN.EXE G')
    $titleRestoreSave = Join-Path $titleRestoreRoot 'RESTORE.SAV'
    if (-not (Test-Path -LiteralPath $titleRestoreSave -PathType Leaf)) {
        throw "Pascal restore fixture generator did not create RESTORE.SAV. See $stageRoot\TITLEIN-SAVE.LOG."
    }
    Invoke-DosboxSession 'TITLEIN-RESTORE' @('CD \TITLER', '..\BIN\TITLEIN.EXE R')
    $titleRestoreOutput = Join-Path $titleRestoreRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleRestoreOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop .SAV restore replay did not write INTEGPR.OUT. See $stageRoot\TITLEIN-RESTORE.LOG."
    }
    if (-not (Test-Path -LiteralPath $titleRestoreSave -PathType Leaf)) {
        throw "Pascal GameTitleLoop .SAV restore replay did not create RESTORE.SAV. See $stageRoot\TITLEIN-RESTORE.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleRestoreOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        $titleRestoreSave
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production .SAV restore lifecycle replay failed with exit code $LASTEXITCODE." }

    # DOSBox's mounted DOS filesystem uses 8.3 directory names in these runs.
    $titleRetryRoot = Join-Path $stageRoot 'TITLRTY'
    New-Item -ItemType Directory -Force -Path $titleRetryRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleRetryRoot 'DEMO.ZZT') -Force
    $titleRetrySave = Join-Path $titleRetryRoot 'RESTORE.SAV'
    Copy-Item -LiteralPath $titleRestoreSave -Destination $titleRetrySave -Force
    Write-Host 'Running the direct GameTitleLoop restore-cancel-and-retry replay: TITLRETRY'
    Invoke-DosboxSession 'TITLEIN-RESTORE-CANCEL-RETRY' @('CD \TITLRTY', '..\BIN\TITLEIN.EXE C')
    $titleRetryOutput = Join-Path $titleRetryRoot 'INTEGPR.OUT'
    if (-not (Test-Path -LiteralPath $titleRetryOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop restore cancel/retry replay did not write INTEGPR.OUT. See $stageRoot\TITLEIN-RESTORE-CANCEL-RETRY.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleRetryOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--restore-retry' `
        $titleRetrySave
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production title restore cancel/retry differential failed with exit code $LASTEXITCODE." }

    $titleFailureRoot = Join-Path $stageRoot 'TITLFAIL'
    New-Item -ItemType Directory -Force -Path $titleFailureRoot | Out-Null
    Write-Host 'Running the direct GameTitleLoop unsupported-version .SAV refusal replay: TITLEFAIL'
    Invoke-DosboxSession 'TITLEIN-BAD-RESTORE' @('CD \TITLFAIL', '..\BIN\TITLEIN.EXE B')
    $titleFailureOutput = Join-Path $titleFailureRoot 'TITLFAIL.OUT'
    $titleFailureSave = Join-Path $titleFailureRoot 'RESTORE.SAV'
    if (-not (Test-Path -LiteralPath $titleFailureOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop malformed .SAV replay did not write TITLFAIL.OUT. See $stageRoot\TITLEIN-BAD-RESTORE.LOG."
    }
    if (-not (Test-Path -LiteralPath $titleFailureSave -PathType Leaf)) {
        throw "Pascal GameTitleLoop malformed .SAV replay did not create RESTORE.SAV. See $stageRoot\TITLEIN-BAD-RESTORE.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleFailureOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--restore-failure' `
        $titleFailureSave
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production malformed .SAV restore differential failed with exit code $LASTEXITCODE." }

    $titleEmptyRestoreRoot = Join-Path $stageRoot 'TILEMPT'
    New-Item -ItemType Directory -Force -Path $titleEmptyRestoreRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleEmptyRestoreRoot 'DEMO.ZZT') -Force
    Write-Host 'Running the direct GameTitleLoop empty .SAV refusal replay: TITLEEMPTY'
    Invoke-DosboxSession 'TITLEIN-EMPTY-RESTORE' @('CD \TILEMPT', '..\BIN\TITLEIN.EXE E')
    $titleEmptyRestoreOutput = Join-Path $titleEmptyRestoreRoot 'TITLFAIL.OUT'
    $titleEmptyRestoreSave = Join-Path $titleEmptyRestoreRoot 'RESTORE.SAV'
    if (-not (Test-Path -LiteralPath $titleEmptyRestoreOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop empty .SAV refusal did not write TITLFAIL.OUT. See $stageRoot\TITLEIN-EMPTY-RESTORE.LOG."
    }
    if (-not (Test-Path -LiteralPath $titleEmptyRestoreSave -PathType Leaf) -or
        (Get-Item -LiteralPath $titleEmptyRestoreSave).Length -ne 0) {
        throw "Pascal empty .SAV fixture was not an existing zero-byte file. See $stageRoot\TITLEIN-EMPTY-RESTORE.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleEmptyRestoreOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--restore-empty' `
        $titleEmptyRestoreSave
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production empty .SAV refusal differential failed with exit code $LASTEXITCODE." }

    $titleShortHeaderRestoreRoot = Join-Path $stageRoot 'TILSHRT'
    New-Item -ItemType Directory -Force -Path $titleShortHeaderRestoreRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $stageRoot 'DEMO.ZZT') -Destination (Join-Path $titleShortHeaderRestoreRoot 'DEMO.ZZT') -Force
    Write-Host 'Running the direct GameTitleLoop one-byte-short .SAV header refusal replay: TITLEIN'
    Invoke-DosboxSession 'TITLEIN-SHORT-HEADER-RESTORE' @('CD \TILSHRT', '..\BIN\TITLEIN.EXE T')
    $titleShortHeaderRestoreOutput = Join-Path $titleShortHeaderRestoreRoot 'TITLFAIL.OUT'
    $titleShortHeaderRestoreSave = Join-Path $titleShortHeaderRestoreRoot 'RESTORE.SAV'
    if (-not (Test-Path -LiteralPath $titleShortHeaderRestoreOutput -PathType Leaf)) {
        throw "Pascal GameTitleLoop short-header .SAV refusal did not write TITLFAIL.OUT. See $stageRoot\TITLEIN-SHORT-HEADER-RESTORE.LOG."
    }
    if (-not (Test-Path -LiteralPath $titleShortHeaderRestoreSave -PathType Leaf) -or
        (Get-Item -LiteralPath $titleShortHeaderRestoreSave).Length -ne 511) {
        throw "Pascal short-header .SAV fixture was not exactly 511 bytes. See $stageRoot\TITLEIN-SHORT-HEADER-RESTORE.LOG."
    }
    & node 'tools/pascal-compat/compare-title-lifecycle.js' `
        $titleShortHeaderRestoreOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        '--restore-short-header' `
        $titleShortHeaderRestoreSave
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production one-byte-short .SAV header differential failed with exit code $LASTEXITCODE." }

    Write-Host 'Compiling and running the direct Pascal player-abort decision replay: ABORTIN'
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORT.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'TQUIT.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTIN.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'ABORTIN.EXE') -Force -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ABORTIN.PAS') -Destination (Join-Path $stageRoot 'ABORTIN.PAS') -Force
    Invoke-DosboxSession 'ABORTIN-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC ABORTIN.PAS > ABORTCOMP.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'ABORTIN.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\ABORTIN.EXE. See $stageRoot\ABORTCOMP.LOG and $stageRoot\ABORTIN-COMPILE.LOG."
    }
    Invoke-DosboxSession 'ABORTIN-RUN' @('BIN\ABORTIN.EXE')
    $abortOutput = Join-Path $stageRoot 'ABORT.OUT'
    $titleQuitOutput = Join-Path $stageRoot 'TQUIT.OUT'
    Write-Host 'Compiling and running the direct Pascal accepted-abort gameplay-loop replay: ABORTLP'
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTLP.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTLP.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'ABORTLP.EXE') -Force -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ABORTLP.PAS') -Destination (Join-Path $stageRoot 'ABORTLP.PAS') -Force
    Invoke-DosboxSession 'ABORTLP-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC ABORTLP.PAS > ABORTLPCOM.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'ABORTLP.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\ABORTLP.EXE. See $stageRoot\ABORTLPCOM.LOG and $stageRoot\ABORTLP-COMPILE.LOG."
    }
    Invoke-DosboxSession 'ABORTLP-RUN' @('BIN\ABORTLP.EXE')
    $abortLoopOutput = Join-Path $stageRoot 'ABORTLP.OUT'
    if (-not (Test-Path -LiteralPath $abortOutput -PathType Leaf) -or
        -not (Test-Path -LiteralPath $titleQuitOutput -PathType Leaf) -or
        -not (Test-Path -LiteralPath $abortLoopOutput -PathType Leaf)) {
        throw "Pascal end-play/title-quit/accepted-abort-loop replay did not write all captures. See $stageRoot\ABORTIN-RUN.LOG and $stageRoot\ABORTLP-RUN.LOG."
    }
    Write-Host 'Compiling and running Pascal refused-abort loop follow-up replays: No and Escape'
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTN.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTE.OUT') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageRoot 'ABORTREF.LOG') -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $stageBin 'ABORTREF.EXE') -Force -ErrorAction SilentlyContinue
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'ABORTREF.PAS') -Destination (Join-Path $stageRoot 'ABORTREF.PAS') -Force
    Invoke-DosboxSession 'ABORTREF-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC ABORTREF.PAS > ABORTREFC.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'ABORTREF.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\ABORTREF.EXE. See $stageRoot\ABORTREFC.LOG and $stageRoot\ABORTREF-COMPILE.LOG."
    }
    Invoke-DosboxSession 'ABORTREF-NO-RUN' @('BIN\ABORTREF.EXE N')
    Invoke-DosboxSession 'ABORTREF-ESCAPE-RUN' @('BIN\ABORTREF.EXE E')
    $abortRefusedNoOutput = Join-Path $stageRoot 'ABORTN.OUT'
    $abortRefusedEscapeOutput = Join-Path $stageRoot 'ABORTE.OUT'
    if (-not (Test-Path -LiteralPath $abortRefusedNoOutput -PathType Leaf) -or
        -not (Test-Path -LiteralPath $abortRefusedEscapeOutput -PathType Leaf)) {
        throw "Pascal refused-abort loop replays did not write both captures. See $stageRoot\ABORTREF-NO-RUN.LOG and $stageRoot\ABORTREF-ESCAPE-RUN.LOG."
    }
    & node 'tools/pascal-compat/compare-player-abort.js' `
        $abortOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\integrated_gameplay.wasm') `
        $titleQuitOutput `
        $abortLoopOutput `
        (Join-Path $stageRoot 'DEMO.ZZT') `
        $abortRefusedNoOutput `
        $abortRefusedEscapeOutput
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production player-abort decision and lifecycle differential failed with exit code $LASTEXITCODE." }

    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'MISSLOAD.PAS') -Destination (Join-Path $stageRoot 'MISSLOAD.PAS') -Force
    Write-Host 'Compiling and running the direct Pascal missing-world reload capture: MISSLOAD'
    Invoke-DosboxSession 'MISSLOAD-COMPILE' @(
        'TPC.EXE /B /EBIN /ISRC /USRC MISSLOAD.PAS > MISSLOAD.LOG'
    )
    if (-not (Test-Path -LiteralPath (Join-Path $stageBin 'MISSLOAD.EXE') -PathType Leaf)) {
        throw "Turbo Pascal did not produce BIN\MISSLOAD.EXE. See $stageRoot\MISSLOAD.LOG and $stageRoot\MISSLOAD-COMPILE.LOG."
    }
    Invoke-DosboxSession 'MISSLOAD-RUN' @('BIN\MISSLOAD.EXE')
    $missingWorldOutput = Join-Path $stageRoot 'MISSLOAD.OUT'
    if (-not (Test-Path -LiteralPath $missingWorldOutput -PathType Leaf)) {
        throw "Pascal missing-world reload probe did not write MISSLOAD.OUT. See $stageRoot\MISSLOAD-RUN.LOG."
    }
    & node 'tools/pascal-compat/compare-missing-world-load.js' `
        $missingWorldOutput `
        (Join-Path $repoRoot 'build\runtime-compatibility\world_reload.wasm')
    if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production missing-world reload differential failed with exit code $LASTEXITCODE." }
}
finally {
    Pop-Location
}

$playerMoveSoundProbeCount = 0
if ($stageName -eq 'pascal-compat-verification') {
	Write-Host 'Running the isolated PlayerTick movement-sound oracle as the final default-manifest probe.'
	& $PSCommandPath -PlayerMoveSoundOnly -PascalToolchain $PascalToolchain -DosboxExecutable $DosboxExecutable
	if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal/production PlayerTick movement-sound comparison failed with exit code $LASTEXITCODE." }
	$playerMoveSoundProbeCount = 1
}

$directProbeCount = $probeFiles.Count + 111 + $playerMoveSoundProbeCount # Includes two extra fresh FWDNNIL compile/run sessions; isolated PlayerMS; BRDALI; short-header BRDXFER; EDBINFO/EDBTIME/EDBNEI/EDBTITL/EDBCAN including the fresh EDBINFO repeat; EDCLR, EDBSEL; fresh BINDTAIL N0; six-case OOPRND and TRNTBL; refused-abort replay; MISSLOAD; title-P reload and title-W/P play; missing-board W/P routes; empty/short SAV refusals; ABORTLP/ABORTREF; BIOS/PIT; and TIMLIM sessions.
Write-Host "Direct Pascal 5.5 probe sessions passed: $directProbeCount ($($probeFiles.Count) standard probes plus standalone compile/run and fixture sessions, including PLAYERMS, TIMLIM, SOUNDCNT, REGMSG, OOPRND, TRNTBL, ABORTLP/ABORTREF, and MISSLOAD-COMPILE/RUN)."
Write-Host "Pascal oracle and production compatibility suites passed. Staging output: $stageRoot"
