$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$gradleText = [IO.File]::ReadAllText((Join-Path $repoRoot 'app\build.gradle'))
$ndkMatch = [regex]::Match($gradleText, 'ndkVersion\s+[''"]([^''"]+)[''"]')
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
$node = Get-Command node -ErrorAction Stop
$python = Get-Command python -ErrorAction Stop
$buildDir = Join-Path $repoRoot 'build\runtime-compatibility'
New-Item -ItemType Directory -Force -Path $buildDir | Out-Null
$wasm = Join-Path $buildDir 'tick_exit.wasm'
$windowWasm = Join-Path $buildDir 'window_label.wasm'
$windowAppendWasm = Join-Path $buildDir 'window_append.wasm'
$windowFileWasm = Join-Path $buildDir 'window_file.wasm'
$windowCloseWasm = Join-Path $buildDir 'window_close.wasm'
$reloadWasm = Join-Path $buildDir 'world_reload.wasm'
$soundWasm = Join-Path $buildDir 'sound_parse.wasm'
$soundTickWasm = Join-Path $buildDir 'sound_tick.wasm'
$gameClockWasm = Join-Path $buildDir 'game_clock.wasm'
$soundPcmWasm = Join-Path $buildDir 'sound_pcm.wasm'
$oopWasm = Join-Path $buildDir 'oop_label.wasm'
$oopPlaceTileCellWasm = Join-Path $buildDir 'oop_place_tile_cell.wasm'
$oopErrorsWasm = Join-Path $buildDir 'oop_errors.wasm'
$rngWasm = Join-Path $buildDir 'rng.wasm'
$playerInputWasm = Join-Path $buildDir 'player_input.wasm'
$playerGlyphWasm = Join-Path $buildDir 'player_glyph.wasm'
$windowFileHintsWasm = Join-Path $buildDir 'window_file_hints.wasm'
$monitorWasm = Join-Path $buildDir 'monitor.wasm'
$spinningGunWasm = Join-Path $buildDir 'spinning_gun.wasm'
$blinkWallWasm = Join-Path $buildDir 'blink_wall.wasm'
$directionSeekWasm = Join-Path $buildDir 'direction_seek.wasm'
$boardShootWasm = Join-Path $buildDir 'board_shoot.wasm'
$oopMovementWasm = Join-Path $buildDir 'oop_movement.wasm'
$integratedGameplayWasm = Join-Path $buildDir 'integrated_gameplay.wasm'
$boardEdgeWasm = Join-Path $buildDir 'board_edge.wasm'
$uiSaveCallbackWasm = Join-Path $buildDir 'ui_save_callback.wasm'
$boardEdgeFunction = Join-Path $buildDir 'board_edge_production.inc'
$editorFloodWasm = Join-Path $buildDir 'editor_flood_fill.wasm'
$boardCloseOomWasm = Join-Path $buildDir 'board_close_oom.wasm'
$statAddOomWasm = Join-Path $buildDir 'stat_add_oom.wasm'
$editorWindowLimitsWasm = Join-Path $buildDir 'text_window_edit_limits.wasm'
$boardCreateFunction = Join-Path $buildDir 'zoo_board_create_production.inc'
$pascalStringHelpersFunction = Join-Path $buildDir 'zoo_pascal_string_helpers.inc'
$statAddFunction = Join-Path $buildDir 'zoo_stat_add_production.inc'
$oopDamageFunction = Join-Path $buildDir 'oop_damage_production.inc'
$transporterWasm = Join-Path $buildDir 'transporter.wasm'
$transporterMoveFunction = Join-Path $buildDir 'transporter_move_production.inc'
$transporterTouchFunction = Join-Path $buildDir 'transporter_touch_production.inc'
$oopTokenC = Join-Path $buildDir 'libzoo\zoo_oop_token.c'
$statMoveFunction = Join-Path $buildDir 'zoo_stat_move_production.inc'
$statMutationFunction = Join-Path $buildDir 'zoo_stat_mutation_production.inc'
$boardPrepareAdapterFunction = Join-Path $buildDir 'zoo_board_prepare_adapter.inc'
$source = Join-Path $PSScriptRoot 'tick_exit.c'
$windowSource = Join-Path $PSScriptRoot 'window_label.c'
$windowAppendSource = Join-Path $PSScriptRoot 'window_append.c'
$windowFileSource = Join-Path $PSScriptRoot 'window_file.c'
$windowCloseSource = Join-Path $PSScriptRoot 'window_close.c'
$windowDisplayFunction = Join-Path $buildDir 'window_display_production.inc'
$windowDisplayExtractor = Join-Path $PSScriptRoot 'extract_window_display.py'
$reloadSource = Join-Path $PSScriptRoot 'world_reload.c'
$zooCoreSource = Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo.c'
$zooGameSource = Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c'
$soundSource = Join-Path $PSScriptRoot 'sound_parse.c'
$soundTickSource = Join-Path $PSScriptRoot 'sound_tick.c'
$gameClockSource = Join-Path $PSScriptRoot 'game_clock.c'
$soundPcmSource = Join-Path $PSScriptRoot 'sound_pcm.c'
$oopSource = Join-Path $PSScriptRoot 'oop_label.c'
$oopPlaceTileCellSource = Join-Path $PSScriptRoot 'oop_place_tile_cell.c'
$zooElementsSource = Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_elements.c'
$oopErrorsSource = Join-Path $PSScriptRoot 'oop_errors.c'
$rngSource = Join-Path $PSScriptRoot 'rng.c'
$playerInputSource = Join-Path $PSScriptRoot 'player_input.c'
$playerGlyphSource = Join-Path $PSScriptRoot 'player_glyph.c'
$windowFileHintsSource = Join-Path $PSScriptRoot 'window_file_hints.c'
$monitorSource = Join-Path $PSScriptRoot 'monitor.c'
$spinningGunSource = Join-Path $PSScriptRoot 'spinning_gun.c'
$blinkWallSource = Join-Path $PSScriptRoot 'blink_wall.c'
$directionSeekSource = Join-Path $PSScriptRoot 'direction_seek.c'
$boardShootSource = Join-Path $PSScriptRoot 'board_shoot.c'
$oopMovementSource = Join-Path $PSScriptRoot 'oop_movement.c'
$boardEdgeSource = Join-Path $PSScriptRoot 'board_edge.c'
$boardEdgeExtractor = Join-Path $PSScriptRoot 'extract_board_edge.py'
$pascalStringHelpersExtractor = Join-Path $PSScriptRoot 'extract_pascal_string_helpers.py'
$statAddExtractor = Join-Path $PSScriptRoot 'extract_stat_add.py'
$boardCreateExtractor = Join-Path $PSScriptRoot 'extract_board_create.py'
$boardPrepareExtractor = Join-Path $PSScriptRoot 'extract_board_prepare.py'
$transporterExtractor = Join-Path $PSScriptRoot 'extract_transporter.py'
$clangArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-DZOO_CONFIG_USE_DOUBLE_FOR_MS', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $PSScriptRoot 'include'),
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'app\src\main\cpp'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_exit_tick_checks', '-Wl,--export=run_zero_speed_schedule_checks',
    '-Wl,--export=zero_speed_schedule_output_ptr', '-Wl,--export=run_game_schedule_checks',
    '-Wl,--export=game_schedule_output_ptr', '-Wl,--export=run_frame_scheduler_checks',
    '-Wl,--export=frame_scheduler_output_ptr', '-Wl,--export=run_frame_gameplay_checks',
    '-Wl,--export=frame_gameplay_output_ptr', '-Wl,--export=run_game_start_enter_checks',
    '-Wl,--export=board_enter_output_ptr', '-Wl,--export=board_enter_message_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $source, '-o', $wasm
)
& $clang @clangArgs
if ($LASTEXITCODE -ne 0) { throw "WASM game tick harness compilation failed with exit code $LASTEXITCODE." }
$windowArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_window_label_checks', '-Wl,--export=run_window_label_render_checks',
    '-Wl,--export=window_label_render_results_ptr', '-Wl,--export=window_label_render_events_ptr',
    '-Wl,--export=window_label_render_screens_ptr', '-Wl,--export=window_label_render_links_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $windowSource, '-o', $windowWasm
)
& $clang @windowArgs
if ($LASTEXITCODE -ne 0) { throw "WASM window-label harness compilation failed with exit code $LASTEXITCODE." }
$windowAppendArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_window_append_checks', '-Wl,--export=run_window_line_checks',
    '-Wl,--export=window_append_results_ptr', '-Wl,--export=window_append_events_ptr',
    '-Wl,--export=window_append_screens_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $windowAppendSource, '-o', $windowAppendWasm
)
& $clang @windowAppendArgs
if ($LASTEXITCODE -ne 0) { throw "WASM window-append harness compilation failed with exit code $LASTEXITCODE." }
$windowFileArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_window_file_checks', '-Wl,--export=window_file_output_ptr',
    '-Wl,--export=window_file_output_len', '-Wl,--export=window_file_path_failures',
    '-Wl,--export=window_file_open_results_ptr',
    '-Wl,--export=window_file_open_io_results_ptr', '-Wl,--export=window_file_open_io_cleared_results_ptr',
    '-Wl,--export=run_window_save_file_checks', '-Wl,--export=window_save_file_output_ptr',
    '-Wl,--export=window_save_file_output_len', '-Wl,--export=window_save_file_path_failures',
    '-Wl,--export=window_save_file_mode_failures', '-Wl,--export=window_save_file_results_ptr',
    '-Wl,--export=run_editor_help_file_workflow_checks',
    '-Wl,--export=editor_help_file_workflow_output_ptr',
    '-Wl,--export=editor_help_file_workflow_output_len',
    '-Wl,--export=editor_help_file_workflow_read_opens',
    '-Wl,--export=editor_help_file_workflow_write_opens',
    '-Wl,--export=editor_help_file_workflow_path_failures',
    '-Wl,--export=editor_help_file_workflow_mode_failures',
    '-Wl,--export=run_editor_help_file_missing_checks',
    '-Wl,--export=editor_help_file_missing_output_ptr',
    '-Wl,--export=editor_help_file_missing_output_len',
    '-Wl,--export=editor_help_file_missing_read_opens',
    '-Wl,--export=editor_help_file_missing_write_opens',
    '-Wl,--export=editor_help_file_missing_path_failures',
    '-Wl,--export=editor_help_file_missing_mode_failures',
    '-Wl,--export=editor_help_file_missing_open_result',
    '-Wl,--export=editor_help_file_missing_pending_io_result',
    '-Wl,--export=editor_help_file_missing_save_result',
    '-Wl,--export=editor_help_file_missing_io_result_after_save',
    '-Wl,--export=run_window_resource_file_checks', '-Wl,--export=window_resource_file_output_ptr',
    '-Wl,--export=window_resource_file_output_len', '-Wl,--export=window_resource_file_open_count',
    '-Wl,--export=window_resource_file_path_failures', '-Wl,--export=window_resource_file_open_result',
    '-Wl,--export=window_resource_file_io_result', '-Wl,--export=window_resource_file_entry_count',
    '-Wl,--export=run_window_resource_precedence_checks', '-Wl,--export=window_resource_precedence_output_ptr',
    '-Wl,--export=window_resource_precedence_output_len', '-Wl,--export=window_resource_precedence_resource_open_count',
    '-Wl,--export=window_resource_precedence_external_open_count', '-Wl,--export=window_resource_precedence_path_failures',
    '-Wl,--export=window_resource_precedence_open_result', '-Wl,--export=window_resource_precedence_io_result',
    '-Wl,--export=window_resource_precedence_entry_count',
    '-Wl,--export=run_window_resource_truncated_header_checks', '-Wl,--export=window_resource_truncated_header_output_ptr',
    '-Wl,--export=window_resource_truncated_header_output_len', '-Wl,--export=window_resource_truncated_header_resource_open_count',
    '-Wl,--export=window_resource_truncated_header_external_open_count', '-Wl,--export=window_resource_truncated_header_path_failures',
    '-Wl,--export=window_resource_truncated_header_open_result', '-Wl,--export=window_resource_truncated_header_io_result',
    '-Wl,--export=window_resource_truncated_header_entry_count',
    '-Wl,--export=run_window_resource_truncated_record_checks', '-Wl,--export=window_resource_truncated_record_output_ptr',
    '-Wl,--export=window_resource_truncated_record_output_len', '-Wl,--export=window_resource_truncated_record_resource_open_count',
    '-Wl,--export=window_resource_truncated_record_external_open_count', '-Wl,--export=window_resource_truncated_record_path_failures',
    '-Wl,--export=window_resource_truncated_record_open_result', '-Wl,--export=window_resource_truncated_record_io_result',
    '-Wl,--export=window_resource_truncated_record_entry_count',
    '-Wl,--export=run_window_resource_truncated_record_matrix_checks', '-Wl,--export=window_resource_truncated_matrix_output_ptr',
    '-Wl,--export=window_resource_truncated_matrix_output_len',
    '-Wl,--export=run_window_resource_offset_past_eof_checks', '-Wl,--export=window_resource_offset_past_eof_output_ptr',
    '-Wl,--export=window_resource_offset_past_eof_output_len',
    '-Wl,--export=run_window_resource_offset_at_eof_checks', '-Wl,--export=window_resource_offset_at_eof_output_ptr',
    '-Wl,--export=window_resource_offset_at_eof_output_len',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $windowFileSource,
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_window.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_io.c'),
    '-o', $windowFileWasm
)
& $clang @windowFileArgs
if ($LASTEXITCODE -ne 0) { throw "WASM window-file harness compilation failed with exit code $LASTEXITCODE." }
& python $windowDisplayExtractor $zooCoreSource $windowDisplayFunction
if ($LASTEXITCODE -ne 0) { throw "Could not extract the production display store/restore routines (exit $LASTEXITCODE)." }
$windowCloseArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
      '-Wl,--no-entry', '-Wl,--export=run_window_close_checks', '-Wl,--export=run_window_open_checks',
    '-Wl,--export=run_window_modal_checks', '-Wl,--export=window_modal_results_ptr',
    '-Wl,--export=window_modal_events_ptr', '-Wl,--export=window_modal_screens_ptr',
    '-Wl,--export=window_modal_links_ptr',
    '-Wl,--export=window_close_open_screen_ptr', '-Wl,--export=window_close_events_ptr',
    '-Wl,--export=window_close_frame_counts_ptr', '-Wl,--export=window_close_frame_screens_ptr',
      '-Wl,--export=window_close_final_screen_ptr', '-Wl,--export=window_close_event_count_ptr',
      '-Wl,--export=window_open_events_ptr', '-Wl,--export=window_open_frame_counts_ptr',
      '-Wl,--export=window_open_frame_screens_ptr', '-Wl,--export=window_open_final_screen_ptr',
      '-Wl,--export=window_open_event_count_ptr',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $windowCloseSource, '-o', $windowCloseWasm
)
& $clang @windowCloseArgs
if ($LASTEXITCODE -ne 0) { throw "WASM window-close harness compilation failed with exit code $LASTEXITCODE." }
& $python.Source $pascalStringHelpersExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game_io.c') $pascalStringHelpersFunction
if ($LASTEXITCODE -ne 0) { throw "Pascal-compatible string helper extraction failed with exit code $LASTEXITCODE." }
$reloadArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-DZOO_CONFIG_ENABLE_EDITOR_CONSTANTS', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $PSScriptRoot 'include'),
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_world_reload_checks',
    '-Wl,--export=run_world_create_editor_defaults_check',
    '-Wl,--export=run_world_create_force_darkness_check',
    '-Wl,--export=run_editor_elements_mode_check',
    '-Wl,--export=editor_mode_output_ptr',
    '-Wl,--export=editor_mode_output_count',
    '-Wl,--export=run_world_create_message_flags_check',
    '-Wl,--export=run_world_create_string_tails_check',
    '-Wl,--export=run_game_debug_command_checks',
    '-Wl,--export=game_debug_command_output_ptr',
    '-Wl,--export=game_debug_command_case_count',
    '-Wl,--export=game_debug_command_fields_per_case',
    '-Wl,--export=run_game_debug_cell_capture_checks',
    '-Wl,--export=game_debug_cell_output_ptr',
    '-Wl,--export=run_popup_prompt_cell_capture_checks',
    '-Wl,--export=popup_prompt_cell_output_ptr',
    '-Wl,--export=run_player_debug_prompt_check',
    '-Wl,--export=player_debug_prompt_output_ptr',
    '-Wl,--export=player_debug_prompt_output_count',
    '-Wl,--export=run_world_play_missing_reload_capture', '-Wl,--export=world_reload_missing_output_ptr',
    '-Wl,--export=world_reload_missing_output_count',
    '-Wl,--export=world_create_editor_settings_output_ptr',
    '-Wl,--export=world_create_editor_settings_output_count',
    '-Wl,--export=world_create_message_flags_output_ptr',
    '-Wl,--export=world_create_message_flags_output_count',
    '-Wl,--export=world_create_string_tails_output_ptr',
    '-Wl,--export=world_create_string_tails_output_count',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--allow-undefined',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $reloadSource, $zooGameSource,
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_callstack.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_oop.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_sound.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_editor.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_elements.c'), '-o', $reloadWasm
)
& $clang @reloadArgs
if ($LASTEXITCODE -ne 0) { throw "WASM world-reload harness compilation failed with exit code $LASTEXITCODE." }
$soundArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_sound_parse_checks', '-Wl,--export=sound_input_ptr',
    '-Wl,--export=sound_output_ptr', '-Wl,--export=run_sound_parse_from_input', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $soundSource, '-o', $soundWasm
)
& $clang @soundArgs
if ($LASTEXITCODE -ne 0) { throw "WASM sound parser harness compilation failed with exit code $LASTEXITCODE." }
$soundTickArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-Wl,--no-entry', '-Wl,--export=run_sound_tick_checks', '-Wl,--export=sound_tick_state_output_ptr', '-Wl,--export=run_sound_pitch_table_checks',
    '-Wl,--export=sound_pitch_output_ptr', '-Wl,--export=run_sound_drum_table_checks',
    '-Wl,--export=sound_drum_dispatch_output_ptr', '-Wl,--export=sound_drum_rng_output_ptr',
    '-Wl,--export=run_sound_queue_checks', '-Wl,--export=sound_queue_state_output_ptr',
	'-Wl,--export=run_pause_on_error_sound_capture_checks', '-Wl,--export=pause_on_error_sound_state_output_ptr',
	'-Wl,--export=run_sound_clear_queue_checks', '-Wl,--export=sound_clear_queue_state_output_ptr',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $soundTickSource, '-o', $soundTickWasm
)
& $clang @soundTickArgs
if ($LASTEXITCODE -ne 0) { throw "WASM sound-tick compatibility harness compilation failed with exit code $LASTEXITCODE." }
$soundPcmArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'app\src\main\cpp'),
    '-Wl,--no-entry', '-Wl,--export=run_sound_pcm_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $soundPcmSource, (Join-Path $repoRoot 'app\src\main\cpp\zzt_sound_pcm.c'), '-o', $soundPcmWasm
)
& $clang @soundPcmArgs
if ($LASTEXITCODE -ne 0) { throw "WASM sound PCM harness compilation failed with exit code $LASTEXITCODE." }
$oopTokenDir = Split-Path -Parent $oopTokenC
New-Item -ItemType Directory -Force -Path $oopTokenDir | Out-Null
& $python.Source (Join-Path $repoRoot 'third_party\libzoo\tools\tok2c.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_oop_token.tok') $oopTokenC
if ($LASTEXITCODE -ne 0) { throw "OOP token generation failed with exit code $LASTEXITCODE." }
& $python.Source (Join-Path $PSScriptRoot 'extract_stat_move.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $statMoveFunction
if ($LASTEXITCODE -ne 0) { throw "Production stat-move extraction failed with exit code $LASTEXITCODE." }
& $python.Source (Join-Path $PSScriptRoot 'extract_stat_mutation.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $statMutationFunction
if ($LASTEXITCODE -ne 0) { throw "Production stat-mutation extraction failed with exit code $LASTEXITCODE." }
& $python.Source $statAddExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $statAddFunction
if ($LASTEXITCODE -ne 0) { throw "Production stat-add extraction failed with exit code $LASTEXITCODE." }
& $python.Source (Join-Path $PSScriptRoot 'extract_oop_damage.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $oopDamageFunction
if ($LASTEXITCODE -ne 0) { throw "Production OOP tile-damage dependency extraction failed with exit code $LASTEXITCODE." }
& $python.Source $boardPrepareExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $boardPrepareAdapterFunction
if ($LASTEXITCODE -ne 0) { throw "Production board-prepare adapter extraction failed with exit code $LASTEXITCODE." }
$oopArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_oop_label_checks', '-Wl,--export=run_oop_flag_checks',
	'-Wl,--export=run_oop_window_title_checks', '-Wl,--export=run_oop_window_dispatch_checks', '-Wl,--export=oop_window_dispatch_output_ptr', '-Wl,--export=run_oop_try_command_checks',
	'-Wl,--export=run_oop_if_condition_checks', '-Wl,--export=oop_if_output_ptr',
	'-Wl,--export=run_oop_then_separator_checks', '-Wl,--export=oop_then_output_ptr',
	'-Wl,--export=run_oop_become_die_checks', '-Wl,--export=oop_become_die_output_ptr',
	'-Wl,--export=run_oop_dynamic_become_checks', '-Wl,--export=oop_dynamic_become_output_ptr',
	'-Wl,--export=run_oop_any_element_check', '-Wl,--export=oop_any_name_ptr',
	'-Wl,--export=oop_any_output_ptr',
	'-Wl,--export=run_oop_counter_overflow_checks',
	'-Wl,--export=oop_counter_output_ptr',
	'-Wl,--export=run_oop_unknown_counter_capture_checks',
	'-Wl,--export=oop_unknown_counter_output_ptr',
	'-Wl,--export=run_oop_missing_value_capture_checks',
	'-Wl,--export=oop_missing_value_output_ptr',
	'-Wl,--export=run_oop_value_edge_capture_checks',
	'-Wl,--export=oop_value_edge_output_ptr',
	'-Wl,--export=run_oop_counter_nonpositive_capture_checks',
	'-Wl,--export=oop_nonpositive_counter_output_ptr',
	'-Wl,--export=run_oop_zap_restore_checks',
	'-Wl,--export=oop_zap_restore_output_ptr',
	'-Wl,--export=run_oop_find_boundary_checks',
	'-Wl,--export=oop_find_boundary_output_ptr',
	'-Wl,--export=run_oop_bind_self_checks',
	'-Wl,--export=oop_bind_self_output_ptr',
	'-Wl,--export=run_oop_bind_selector_checks', '-Wl,--export=oop_bind_selector_output_ptr',
	'-Wl,--export=run_oop_flow_control_checks',
	'-Wl,--export=run_oop_flow_capture_checks', '-Wl,--export=oop_flow_output_ptr',
	'-Wl,--export=run_oop_random_walk_capture_checks', '-Wl,--export=oop_random_walk_output_ptr',
	'-Wl,--export=run_oop_direction_alias_checks', '-Wl,--export=oop_direction_alias_output_ptr',
	'-Wl,--export=run_oop_object_command_checks',
	'-Wl,--export=run_oop_char_capture_checks', '-Wl,--export=oop_char_output_ptr',
	'-Wl,--export=run_oop_put_capture_checks', '-Wl,--export=oop_put_output_ptr',
	'-Wl,--export=run_oop_change_capture_checks', '-Wl,--export=oop_change_output_ptr',
	'-Wl,--export=run_oop_flag_and_send_command_checks',
	'-Wl,--export=run_oop_send_capture_checks', '-Wl,--export=oop_send_capture_output_ptr',
	'-Wl,--export=run_oop_restart_label_capture_checks', '-Wl,--export=oop_restart_label_output_ptr',
	'-Wl,--export=run_oop_script_entry_capture_checks', '-Wl,--export=oop_script_entry_output_ptr',
	'-Wl,--export=run_oop_flag_state_capture_checks', '-Wl,--export=oop_flag_capture_output_ptr',
	'-Wl,--export=run_oop_combat_and_play_checks', '-Wl,--export=run_oop_shoot_sound_checks', '-Wl,--export=oop_shoot_sound_output_ptr',
	'-Wl,--export=run_oop_play_sound_checks', '-Wl,--export=oop_play_sound_output_ptr',
	'-Wl,--export=run_oop_direction_parser_checks', '-Wl,--export=run_oop_tile_parser_checks',
	'-Wl,--export=run_oop_place_tile_checks', '-Wl,--export=run_oop_place_tile_capture_checks', '-Wl,--export=oop_place_tile_capture_output_ptr',
	'-Wl,--export=run_oop_line_reader_checks', '-Wl,--allow-undefined',
    '-Wl,--export=run_oop_value_from_input',
    '-Wl,--export=run_oop_word_from_input', '-Wl,--export=oop_word_result_ptr',
    '-Wl,--export=oop_value_input_ptr', '-Wl,--export=oop_value_result_position',
    '-Wl,--export=run_oop_line_from_input', '-Wl,--export=oop_line_input_ptr',
    '-Wl,--export=oop_line_output_ptr', '-Wl,--export=oop_line_result_position',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $oopSource, '-o', $oopWasm
)
& $clang @oopArgs
if ($LASTEXITCODE -ne 0) { throw "WASM OOP-label harness compilation failed with exit code $LASTEXITCODE." }
$oopPlaceTileCellArgs = @(
	'--target=wasm32-unknown-unknown', '-std=c99', '-DZOO_CONFIG_USE_DOUBLE_FOR_MS', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
	'-ffunction-sections', '-fdata-sections',
	'-I', (Join-Path $PSScriptRoot 'include'),
	'-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
	'-I', $buildDir,
	'-Wl,--no-entry', '-Wl,--export=run_oop_place_tile_cell_capture_checks', '-Wl,--export=oop_place_tile_cell_output_ptr',
	'-Wl,--export=run_oop_char_cell_capture_checks', '-Wl,--export=oop_char_cell_output_ptr',
	'-Wl,--allow-undefined', '-Wl,--export-memory', '-Wl,--gc-sections',
	'-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
	$oopPlaceTileCellSource, $zooGameSource, $zooElementsSource, '-o', $oopPlaceTileCellWasm
)
& $clang @oopPlaceTileCellArgs
if ($LASTEXITCODE -ne 0) { throw "WASM OopPlaceTile cell-capture harness compilation failed with exit code $LASTEXITCODE." }
$oopErrorsArgs = @(
	'--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
	'-ffunction-sections', '-fdata-sections',
	'-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
	'-I', $buildDir,
	'-Wl,--no-entry', '-Wl,--export=run_oop_error_checks', '-Wl,--export=oop_error_output_ptr',
	'-Wl,--export=run_oop_direction_alias_checks', '-Wl,--export=oop_direction_output_ptr',
	'-Wl,--export-memory', '-Wl,--gc-sections', '-Wl,--allow-undefined',
	'-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
	$oopErrorsSource, '-o', $oopErrorsWasm
)
& $clang @oopErrorsArgs
if ($LASTEXITCODE -ne 0) { throw "WASM OOP error-path harness compilation failed with exit code $LASTEXITCODE." }
$rngArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_rng_checks',
    '-Wl,--export=rng_vector_set_seed', '-Wl,--export=rng_vector_seed_from_dos_time', '-Wl,--export=rng_vector_next',
    '-Wl,--export=rng_vector_seed_low', '-Wl,--export=rng_vector_seed_high',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $rngSource, '-o', $rngWasm
)
& $clang @rngArgs
if ($LASTEXITCODE -ne 0) { throw "Turbo Pascal RNG harness compilation failed with exit code $LASTEXITCODE." }
$playerInputArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src\ui'),
	'-Wl,--no-entry', '-Wl,--export=run_player_input_checks', '-Wl,--export=player_input_arrow_burst_output_ptr', '-Wl,--export=player_input_key_burst_output_ptr',
	'-Wl,--export=player_input_wrapped_burst_output_ptr', '-Wl,--export=run_input_length_matrix_checks',
	'-Wl,--export=player_input_length_matrix_output_ptr', '-Wl,--export=player_input_action_order_output_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $playerInputSource, `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_input.c'), `
    (Join-Path $repoRoot 'third_party\libzoo\src\ui\zoo_ui_input.c'), '-o', $playerInputWasm
)
& $clang @playerInputArgs
if ($LASTEXITCODE -ne 0) { throw "Player input compatibility harness compilation failed with exit code $LASTEXITCODE." }
$playerGlyphArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_player_glyph_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $playerGlyphSource, '-o', $playerGlyphWasm
)
& $clang @playerGlyphArgs
if ($LASTEXITCODE -ne 0) { throw "Player glyph compatibility harness compilation failed with exit code $LASTEXITCODE." }
$spinningGunArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_spinning_gun_checks', '-Wl,--export=get_spinning_gun_trace_count',
    '-Wl,--export=get_spinning_gun_trace', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $spinningGunSource, '-o', $spinningGunWasm
)
& $clang @spinningGunArgs
if ($LASTEXITCODE -ne 0) { throw "Spinning-gun compatibility harness compilation failed with exit code $LASTEXITCODE." }
$blinkWallArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_blink_wall_compat_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $blinkWallSource, '-o', $blinkWallWasm
)
& $clang @blinkWallArgs
if ($LASTEXITCODE -ne 0) { throw "Blink-wall compatibility harness compilation failed with exit code $LASTEXITCODE." }
$directionSeekArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_direction_seek_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $directionSeekSource, '-o', $directionSeekWasm
)
& $clang @directionSeekArgs
if ($LASTEXITCODE -ne 0) { throw "Direction-seeking compatibility harness compilation failed with exit code $LASTEXITCODE." }
$boardShootArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', $buildDir,
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
	'-Wl,--no-entry', '-Wl,--export=run_board_shoot_checks', '-Wl,--export=run_oop_throwstar_checks', '-Wl,--export=oop_throwstar_output_ptr', '-Wl,--export=oop_throwstar_debug_ptr', '-Wl,--export=run_oop_shoot_board_checks', '-Wl,--export=oop_shoot_board_output_ptr', '-Wl,--export-memory', '-Wl,--gc-sections', '-Wl,--allow-undefined',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $boardShootSource, '-o', $boardShootWasm
)
& $clang @boardShootArgs
if ($LASTEXITCODE -ne 0) { throw "Board-shoot compatibility harness compilation failed with exit code $LASTEXITCODE." }
$oopMovementArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin', '-DZZT_TEST_CALLSTACK',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_oop_production_movement_checks',
    '-Wl,--export=run_player_tick_capture_checks',
	'-Wl,--export=run_player_transporter_capture_checks', '-Wl,--export=player_transporter_output_ptr',
	'-Wl,--export=run_player_torch_mod40_capture_checks', '-Wl,--export=player_torch_mod40_output_ptr',
	'-Wl,--export=__heap_base',
	'-Wl,--export=run_player_movement_sound_capture_checks', '-Wl,--export=player_movement_sound_output_ptr',
    '-Wl,--export=run_player_branch_capture_checks', '-Wl,--export=player_branch_output_ptr',
	'-Wl,--export=run_player_key_upcase_capture_checks', '-Wl,--export=player_key_upcase_output_ptr',
    '-Wl,--export=run_player_death_capture_checks',
    '-Wl,--export=player_movement_output_ptr', '-Wl,--export=player_shoot_output_ptr',
    '-Wl,--export=player_key_output_ptr', '-Wl,--export=player_death_output_ptr',
    '-Wl,--export=player_paused_move_output_ptr',
	'-Wl,--export=paused_missing_player_cell_events_ptr',
	'-Wl,--export=paused_missing_player_cell_event_count',
	'-Wl,--export=paused_missing_player_cell_event_overflow',
	'-Wl,--export=run_player_time_limit_checks', '-Wl,--export=player_time_limit_output_ptr',
    '-Wl,--export=run_oop_bind_reuse_addstat_checks', '-Wl,--export=run_oop_bind_opaque_target_checks',
	'-Wl,--export=oop_bind_order_output_ptr',
	'-Wl,--export=oop_bind_tail_output_ptr',
	'-Wl,--export=run_oop_bind_alias_reuse_capture_checks', '-Wl,--export=oop_bind_alias_reuse_output_ptr',
	'-Wl,--export=run_oop_stat_remove_alias_checks', '-Wl,--export=oop_stat_remove_output_ptr',
	'-Wl,--export=run_oop_bind_remove_checks', '-Wl,--export=oop_bind_remove_output_ptr',
	'-Wl,--export=run_oop_bind_zero_remove_checks', '-Wl,--export=oop_bind_zero_remove_output_ptr',
	'-Wl,--export=run_oop_bind_fit_checks', '-Wl,--export=oop_bind_fit_output_ptr',
	'-Wl,--export=run_oop_bind_reverse_fit_checks', '-Wl,--export=oop_bind_reverse_fit_output_ptr',
	'-Wl,--export=run_oop_stat_adjacent_free_checks', '-Wl,--export=oop_stat_adjacent_free_output_ptr',
	'-Wl,--export=run_oop_bind_repeat_checks', '-Wl,--export=oop_bind_repeat_output_ptr',
	'-Wl,--export=run_oop_stat_move_capture_checks', '-Wl,--export=oop_stat_move_output_ptr', '-Wl,--export=oop_stat_move_output_count',
	'-Wl,--export=run_stat_heap_growth_capture_checks', '-Wl,--export=stat_heap_growth_output_ptr',
	'-Wl,--export=run_element_move_capture_checks', '-Wl,--export=element_move_output_ptr', '-Wl,--export=element_move_output_count',
	'-Wl,--export=run_oop_stat_board_change_capture_checks', '-Wl,--export=oop_stat_board_change_output_ptr', '-Wl,--export=oop_stat_board_change_output_count',
	'-Wl,--export=run_oop_board_prepare_capture_checks', '-Wl,--export=oop_board_prepare_output_ptr',
	'-Wl,--export=run_oop_bind_text_window_reuse_checks', '-Wl,--export=oop_bind_text_window_reuse_output_ptr',
	'-Wl,--export=run_oop_bind_window_lifetime_checks', '-Wl,--export=oop_bind_window_lifetime_output_ptr',
	'-Wl,--export=run_oop_bind_world_unload_checks', '-Wl,--export=oop_bind_world_unload_fixture_ptr', '-Wl,--export=oop_bind_world_unload_output_ptr',
	'-Wl,--export=run_oop_bind_world_unload_multi_checks', '-Wl,--export=oop_bind_world_unload_multi_fixture_ptr', '-Wl,--export=oop_bind_world_unload_multi_output_ptr',
	'-Wl,--export=run_oop_bind_world_unload_inactive_checks', '-Wl,--export=oop_bind_world_unload_inactive_fixture_ptr', '-Wl,--export=oop_bind_world_unload_inactive_output_ptr',
    '-Wl,--export=run_slime_tick_capture_checks', '-Wl,--export=slime_tick_output_ptr', '-Wl,--export=slime_tick_cell_output_ptr',
    '-Wl,--export=run_bullet_tick_capture_checks', '-Wl,--export=bullet_tick_output_ptr',
    '-Wl,--export=run_bomb_tick_capture_checks', '-Wl,--export=bomb_tick_output_ptr', '-Wl,--export=bomb_tick_cell_output_ptr',
	'-Wl,--export=run_bomb_touch_capture_checks', '-Wl,--export=bomb_touch_output_ptr', '-Wl,--export=bomb_touch_cell_output_ptr',
	'-Wl,--export=run_door_touch_sound_capture_checks', '-Wl,--export=door_touch_sound_output_ptr', '-Wl,--export=door_touch_message_output_ptr', '-Wl,--export=door_touch_cell_output_ptr',
	'-Wl,--export=run_black_key_message_capture_checks', '-Wl,--export=black_key_message_output_ptr',
	'-Wl,--export=run_key_touch_message_capture_checks', '-Wl,--export=key_touch_message_output_ptr',
	'-Wl,--export=run_torch_touch_capture_checks', '-Wl,--export=torch_touch_message_output_ptr', '-Wl,--export=torch_touch_repeat_output_ptr', '-Wl,--export=torch_touch_cell_output_ptr',
	'-Wl,--export=run_item_touch_capture_checks', '-Wl,--export=item_touch_output_ptr',
	'-Wl,--export=run_item_touch_message_capture_checks', '-Wl,--export=item_touch_message_state_output_ptr', '-Wl,--export=item_touch_message_text_output_ptr',
	'-Wl,--export=run_energizer_touch_capture_checks', '-Wl,--export=energizer_touch_state_output_ptr', '-Wl,--export=energizer_touch_message_output_ptr', '-Wl,--export=energizer_touch_sound_output_ptr',
	'-Wl,--export=energizer_touch_broadcast_state_output_ptr', '-Wl,--export=energizer_touch_broadcast_message_output_ptr', '-Wl,--export=energizer_touch_broadcast_sound_output_ptr', '-Wl,--export=energizer_touch_cell_output_ptr',
	'-Wl,--export=run_terrain_touch_capture_checks', '-Wl,--export=terrain_touch_output_ptr', '-Wl,--export=terrain_touch_cell_output_ptr',
	'-Wl,--export=run_slime_touch_capture_checks', '-Wl,--export=slime_touch_output_ptr', '-Wl,--export=slime_touch_cell_output_ptr',
	'-Wl,--export=run_damaging_touch_capture_checks', '-Wl,--export=damaging_touch_output_ptr',
	'-Wl,--export=run_player_damage_sound_capture_checks', '-Wl,--export=player_damage_sound_output_ptr',
	'-Wl,--export=damage_reenter_cell_output_ptr',
	'-Wl,--export=run_passage_touch_capture_checks', '-Wl,--export=passage_touch_output_ptr',
	'-Wl,--export=run_conveyor_tick_capture_checks', '-Wl,--export=conveyor_tick_output_ptr',
	'-Wl,--export=run_star_tick_capture_checks', '-Wl,--export=star_tick_output_ptr', '-Wl,--export=star_tick_cell_output_ptr',
	'-Wl,--export=run_star_tick_branch_capture_checks', '-Wl,--export=star_tick_branch_output_ptr',
	'-Wl,--export=run_tiger_tick_capture_checks', '-Wl,--export=tiger_tick_output_ptr',
	'-Wl,--export=run_centipede_tick_capture_checks', '-Wl,--export=centipede_tick_output_ptr',
	'-Wl,--export=run_centipede_attack_capture_checks', '-Wl,--export=centipede_attack_output_ptr',
	'-Wl,--export=run_centipede_rng_caller_checks', '-Wl,--export=centipede_rng_output_ptr',
	'-Wl,--export=run_draw_surroundings_rng_caller_checks', '-Wl,--export=draw_surroundings_rng_output_ptr', '-Wl,--export=draw_surroundings_cell_output_ptr',
	'-Wl,--export=run_draw_surroundings_position_check', '-Wl,--export=draw_surroundings_position_output_ptr',
	'-Wl,--export=run_draw_surroundings_bomb_position_check', '-Wl,--export=draw_surroundings_bomb_position_output_ptr',
	'-Wl,--export=run_draw_surroundings_phase2_matrix_check', '-Wl,--export=draw_surroundings_phase2_matrix_output_ptr',
	'-Wl,--export=run_draw_surroundings_phase2_matrix_check', '-Wl,--export=draw_surroundings_phase2_matrix_output_ptr',
	'-Wl,--export=run_draw_star_damage_check', '-Wl,--export=draw_star_damage_rng_output_ptr', '-Wl,--export=draw_star_damage_output_ptr', '-Wl,--export=draw_star_damage_cell_output_ptr',
	'-Wl,--export=run_draw_breakable_check', '-Wl,--export=draw_breakable_rng_output_ptr', '-Wl,--export=draw_breakable_output_ptr', '-Wl,--export=draw_breakable_cell_output_ptr',
	'-Wl,--export=run_draw_phase2_breakable_check', '-Wl,--export=draw_phase2_breakable_rng_output_ptr', '-Wl,--export=draw_phase2_breakable_output_ptr', '-Wl,--export=draw_phase2_breakable_cell_output_ptr',
	'-Wl,--export=run_draw_phase2_nonbreakable_check', '-Wl,--export=draw_phase2_nonbreakable_rng_output_ptr', '-Wl,--export=draw_phase2_nonbreakable_output_ptr', '-Wl,--export=draw_phase2_nonbreakable_cell_output_ptr',
	'-Wl,--export=run_element_draw_capture_checks', '-Wl,--export=element_draw_output_ptr',
	'-Wl,--export=run_board_tile_draw_capture_checks', '-Wl,--export=board_tile_draw_output_ptr',
	'-Wl,--export=run_board_border_capture_checks', '-Wl,--export=board_border_draw_output_ptr',
	'-Wl,--export=run_oop_object_tick_capture_checks', '-Wl,--export=object_tick_output_ptr',
	'-Wl,--export=run_default_element_callback_capture_checks', '-Wl,--export=default_element_callback_output_ptr',
	'-Wl,--export=run_oop_object_touch_capture_checks', '-Wl,--export=object_touch_output_ptr',
	'-Wl,--export=run_message_timer_capture_checks', '-Wl,--export=message_timer_output_ptr', '-Wl,--export=message_timer_cell_output_ptr',
	'-Wl,--export=run_blink_wall_tick_capture_checks', '-Wl,--export=blink_wall_tick_output_ptr', '-Wl,--export=blink_wall_tick_cell_output_ptr',
	'-Wl,--export=run_spinning_gun_cell_capture_checks', '-Wl,--export=spinning_gun_cell_output_ptr',
	'-Wl,--export=run_scroll_tick_capture_checks', '-Wl,--export=scroll_tick_output_ptr', '-Wl,--export=scroll_tick_cell_output_ptr',
	'-Wl,--export=run_scroll_touch_capture_checks', '-Wl,--export=scroll_touch_output_ptr',
	'-Wl,--export=scroll_window_cell_output_ptr', '-Wl,--export=scroll_window_screen_output_ptr',
	'-Wl,--export=run_ruffian_tick_capture_checks', '-Wl,--export=ruffian_tick_output_ptr',
	'-Wl,--export=run_bear_tick_capture_checks', '-Wl,--export=bear_tick_output_ptr',
	'-Wl,--export=run_bear_attack_capture_checks', '-Wl,--export=bear_attack_output_ptr',
	'-Wl,--export=run_shark_tick_capture_checks', '-Wl,--export=shark_tick_output_ptr',
	'-Wl,--export=run_lion_tick_capture_checks', '-Wl,--export=lion_tick_output_ptr',
	'-Wl,--export=run_pusher_tick_capture_checks', '-Wl,--export=pusher_tick_output_ptr',
	'-Wl,--export=run_duplicator_tick_capture_checks', '-Wl,--export=duplicator_tick_output_ptr', '-Wl,--export=duplicator_tick_cell_output_ptr',
	'-Wl,--export=run_pushable_touch_capture_checks', '-Wl,--export=pushable_touch_output_ptr', '-Wl,--export=pushable_touch_output_count',
	'-Wl,--export=run_oop_put_push_capture_checks', '-Wl,--export=oop_put_push_output_ptr',
	'-Wl,--export=run_oop_entry_push_capture_checks', '-Wl,--export=oop_entry_push_output_ptr',
    '-Wl,--export-memory', '-Wl,--gc-sections', '-Wl,--allow-undefined',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $oopMovementSource, '-o', $oopMovementWasm
)
& $clang @oopMovementArgs
if ($LASTEXITCODE -ne 0) { throw "OOP production-movement compatibility harness compilation failed with exit code $LASTEXITCODE." }
$integratedGameplayArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections', '-DZZT_INTEGRATED_GAMEPLAY_ONLY',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-I', (Join-Path $PSScriptRoot 'include'),
    '-I', $buildDir,
	'-Wl,--no-entry', '-Wl,--export=run_integrated_gameplay_checks',
	'-Wl,--export=run_integrated_player_save_action_checks', '-Wl,--export=integrated_player_save_action_output_ptr',
	'-Wl,--export=integrated_player_save_action_bytes_ptr', '-Wl,--export=integrated_player_save_action_bytes_length',
	'-Wl,--export=integrated_player_save_action_filename_ptr',
	'-Wl,--export=run_board_close_oom_terminal_checks', '-Wl,--export=board_close_oom_terminal_results_ptr',
	'-Wl,--export=run_integrated_title_lifecycle_checks',
	'-Wl,--export=run_integrated_title_refused_abort_checks',
	'-Wl,--export=run_integrated_title_saved_world_play_checks',
	'-Wl,--export=run_integrated_title_world_select_play_checks',
	'-Wl,--export=run_integrated_title_world_select_play_empty_start_checks',
	'-Wl,--export=run_integrated_end_play_checks',
	'-Wl,--export=integrated_end_play_output_ptr', '-Wl,--export=integrated_end_play_output_rows',
	'-Wl,--export=run_integrated_end_play_loop_check',
	'-Wl,--export=integrated_end_play_loop_output_ptr', '-Wl,--export=integrated_end_play_loop_output_count',
	'-Wl,--export=run_integrated_unpaused_end_play_check',
	'-Wl,--export=integrated_unpaused_end_play_output_ptr', '-Wl,--export=integrated_unpaused_end_play_output_count',
	'-Wl,--export=run_integrated_refused_end_play_loop_checks',
	'-Wl,--export=integrated_refused_end_play_loop_output_ptr', '-Wl,--export=integrated_refused_end_play_loop_output_count',
	'-Wl,--export=run_integrated_title_quit_checks',
	'-Wl,--export=integrated_title_quit_output_ptr', '-Wl,--export=integrated_title_quit_output_rows',
	'-Wl,--export=run_integrated_title_restore_checks',
	'-Wl,--export=run_integrated_title_restore_retry_checks',
	'-Wl,--export=run_integrated_title_restore_failure_checks',
	'-Wl,--export=integrated_title_restore_failure_fields_ptr',
	'-Wl,--export=integrated_title_restore_failure_field_count',
	'-Wl,--export=integrated_title_restore_failure_error',
	'-Wl,--export=integrated_demo_world_bytes_ptr', '-Wl,--export=integrated_demo_world_bytes_capacity',
	'-Wl,--export=run_integrated_demo_gameplay_checks',
	'-Wl,--export=run_integrated_wall_pusher_duplicator_checks',
	'-Wl,--export=run_integrated_combat_key_pickup_checks',
	'-Wl,--export=run_integrated_script_stat_order_checks',
	'-Wl,--export=run_integrated_board_neighbor_passage_checks',
	'-Wl,--export=run_integrated_board_edge_actual_transition_checks',
	'-Wl,--export=integrated_board_edge_actual_output_ptr',
	'-Wl,--export=integrated_board_edge_actual_output_rows',
	'-Wl,--export=integrated_board_edge_actual_output_columns',
	'-Wl,--export=run_transition_table_capture_checks', '-Wl,--export=transition_table_output_ptr',
	'-Wl,--export=run_transition_cell_capture_checks', '-Wl,--export=transition_cell_output_ptr',
	'-Wl,--export=transition_cell_counts_ptr', '-Wl,--export=transition_cell_overflows_ptr',
	'-Wl,--export=run_integrated_dark_room_torch_energizer_timers_death_checks',
	'-Wl,--export=run_integrated_pause_scheduler_checks',
	'-Wl,--export=run_integrated_save_restore_world_reload_checks',
	'-Wl,--export=run_integrated_editor_brd_roundtrip_checks',
	'-Wl,--export=integrated_editor_brd_bytes_ptr', '-Wl,--export=integrated_editor_brd_bytes_length',
	'-Wl,--export=integrated_f10_bad_world_bytes_ptr', '-Wl,--export=integrated_f10_bad_world_bytes_capacity',
	'-Wl,--export=run_integrated_f10_checks', '-Wl,--export=integrated_f10_bad_world_load_result',
	'-Wl,--export=integrated_f10_high_score_save_bytes_ptr', '-Wl,--export=integrated_f10_high_score_save_length',
    '-Wl,--export=integrated_gameplay_output_ptr', '-Wl,--export=integrated_gameplay_trace_ptr',
    '-Wl,--export=integrated_gameplay_snapshots_ptr', '-Wl,--export=integrated_gameplay_checkpoint_headers_ptr',
    '-Wl,--export=integrated_gameplay_snapshot_count', '-Wl,--export=integrated_gameplay_snapshot_lengths_ptr',
    '-Wl,--export=integrated_gameplay_snapshot_stride', '-Wl,--export=integrated_gameplay_output_length',
    '-Wl,--export=integrated_gameplay_sound_events_ptr', '-Wl,--export=integrated_gameplay_sound_event_count',
    '-Wl,--export=integrated_gameplay_sound_event_overflow', '-Wl,--export=integrated_gameplay_sound_event_stride',
	'-Wl,--export=integrated_gameplay_cell_events_ptr', '-Wl,--export=integrated_gameplay_cell_event_count',
	'-Wl,--export=integrated_gameplay_cell_event_overflow', '-Wl,--export=integrated_gameplay_cell_event_stride',
	'-Wl,--export=integrated_gameplay_cell_context_events_ptr', '-Wl,--export=integrated_gameplay_cell_context_stride',
	'-Wl,--export=integrated_gameplay_cell_idempotent_write_count',
	'-Wl,--export=integrated_gameplay_save_bytes_ptr', '-Wl,--export=integrated_gameplay_save_length',
	'-Wl,--export=integrated_gameplay_save_result', '-Wl,--export=integrated_gameplay_save_overflow',
	'-Wl,--export=integrated_gameplay_reload_input_bytes_ptr', '-Wl,--export=integrated_gameplay_reload_input_capacity',
	'-Wl,--export=integrated_gameplay_reload_from_pascal_save', '-Wl,--export=integrated_gameplay_reload_result',
	'-Wl,--export=integrated_gameplay_mutate_for_f08_restore',
	'-Wl,--export=integrated_gameplay_reload_f08_save_from_pascal',
	'-Wl,--export=integrated_gameplay_reload_f08_world_from_pascal',
	'-Wl,--export=integrated_gameplay_finish_roundtrip', '-Wl,--export=integrated_gameplay_roundtrip_save_bytes_ptr',
	'-Wl,--export=integrated_gameplay_roundtrip_save_length', '-Wl,--export=integrated_gameplay_roundtrip_save_result',
	'-Wl,--export=integrated_gameplay_roundtrip_save_overflow',
    '-Wl,--export-memory', '-Wl,--gc-sections', '-Wl,--allow-undefined',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $oopMovementSource, '-o', $integratedGameplayWasm
)
& $clang @integratedGameplayArgs
if ($LASTEXITCODE -ne 0) { throw "Integrated gameplay harness compilation failed with exit code $LASTEXITCODE." }
$boardEdgeArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_board_edge_compat_checks',
    '-Wl,--export=board_edge_output_ptr', '-Wl,--export=board_edge_output_rows',
    '-Wl,--export=board_edge_output_columns', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $boardEdgeSource, '-o', $boardEdgeWasm
)
& $python.Source $boardEdgeExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_elements.c') $boardEdgeFunction
if ($LASTEXITCODE -ne 0) { throw "Board-edge production function extraction failed with exit code $LASTEXITCODE." }
& $clang @boardEdgeArgs
if ($LASTEXITCODE -ne 0) { throw "Board-edge compatibility harness compilation failed with exit code $LASTEXITCODE." }
$uiSaveCallbackArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\ui'),
    '-Wl,--no-entry', '-Wl,--export=run_ui_save_callback_checks',
    '-Wl,--export=ui_save_callback_output_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--allow-undefined', '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216',
    '-Wl,-z,stack-size=1048576',
    (Join-Path $PSScriptRoot 'ui_save_callback.c'), '-o', $uiSaveCallbackWasm
)
& $clang @uiSaveCallbackArgs
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo save-callback harness compilation failed with exit code $LASTEXITCODE." }
& $python.Source $transporterExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_elements.c') `
    $transporterMoveFunction $transporterTouchFunction
if ($LASTEXITCODE -ne 0) { throw "Transporter production function extraction failed with exit code $LASTEXITCODE." }
$transporterArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_transporter_compat_checks', '-Wl,--export=transporter_output_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    (Join-Path $PSScriptRoot 'transporter.c'), '-o', $transporterWasm
)
& $clang @transporterArgs
if ($LASTEXITCODE -ne 0) { throw "Transporter compatibility harness compilation failed with exit code $LASTEXITCODE." }
$windowFileHintsArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_window_file_hint_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $windowFileHintsSource, '-o', $windowFileHintsWasm
)
& $clang @windowFileHintsArgs
if ($LASTEXITCODE -ne 0) { throw "Window file-hint compatibility harness compilation failed with exit code $LASTEXITCODE." }
$monitorArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_monitor_compat_checks', '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $monitorSource, '-o', $monitorWasm
)
& $clang @monitorArgs
if ($LASTEXITCODE -ne 0) { throw "Monitor compatibility harness compilation failed with exit code $LASTEXITCODE." }
$gameClockArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $PSScriptRoot 'include'),
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
    '-Wl,--no-entry', '-Wl,--export=run_game_clock_checks', '-Wl,--export=game_clock_output_ptr',
    '-Wl,--export=run_sound_handoff_checks', '-Wl,--export=sound_handoff_output_ptr',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    $gameClockSource, '-o', $gameClockWasm
)
& $clang @gameClockArgs
if ($LASTEXITCODE -ne 0) { throw "Production game-clock compatibility harness compilation failed with exit code $LASTEXITCODE." }
$editorFloodArgs = @(
    '--target=wasm32-unknown-unknown', '-std=c99', '-DZOO_CONFIG_ENABLE_EDITOR_CONSTANTS', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
    '-ffunction-sections', '-fdata-sections',
    '-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
    '-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
    '-I', $buildDir,
    '-Wl,--no-entry', '-Wl,--export=run_editor_fill_self_checks',
    '-Wl,--export=run_editor_fill_case', '-Wl,--export=editor_fill_snapshot_ptr',
    '-Wl,--export=editor_fill_tile_element', '-Wl,--export=editor_fill_tile_color',
    '-Wl,--export=run_editor_placement_checks', '-Wl,--export=editor_placement_output_ptr',
    '-Wl,--export=run_editor_set_copy_checks', '-Wl,--export=editor_set_copy_output_ptr',
    '-Wl,--export=run_editor_stat_copy_checks', '-Wl,--export=editor_stat_copy_output_ptr',
    '-Wl,--export=run_editor_update_stat_checks', '-Wl,--export=editor_update_stat_output_ptr',
    '-Wl,--export=run_editor_update_stat_direction_checks', '-Wl,--export=editor_update_stat_direction_output_ptr',
    '-Wl,--export=run_editor_update_stat_board_checks', '-Wl,--export=editor_update_stat_board_output_ptr',
    '-Wl,--export=run_editor_update_stat_text_checks', '-Wl,--export=editor_update_stat_text_output_ptr',
	'-Wl,--export=run_editor_copy_stat_text_window_checks',
	'-Wl,--export=editor_copy_stat_text_window_output_ptr',
	'-Wl,--export=editor_copy_stat_text_window_output_length',
	'-Wl,--export=run_text_window_edit_checks', '-Wl,--export=text_window_edit_output_ptr',
	'-Wl,--export=run_text_window_edit_branch_checks', '-Wl,--export=text_window_edit_branch_output_ptr',
	'-Wl,--export=run_text_window_edit_alias_checks', '-Wl,--export=text_window_edit_alias_output_ptr',
	'-Wl,--export=run_text_window_edit_middle_alias_checks', '-Wl,--export=text_window_edit_middle_alias_output_ptr',
	'-Wl,--export=run_text_window_edit_split_edge_checks', '-Wl,--export=text_window_edit_split_edge_output_ptr',
	'-Wl,--export=text_window_edit_branch_trace_output_ptr',
    '-Wl,--export=run_editor_board_info_checks', '-Wl,--export=run_editor_append_board_checks',
    '-Wl,--export=run_editor_clear_board_checks',
    '-Wl,--export=run_editor_clear_board_differential', '-Wl,--export=editor_clear_board_output_ptr',
    '-Wl,--export=run_editor_switch_board_checks',
    '-Wl,--export=run_editor_board_info_action_probe', '-Wl,--export=editor_board_info_action_output_ptr',
    '-Wl,--export=run_editor_board_info_time_probe', '-Wl,--export=editor_board_info_time_output_ptr',
    '-Wl,--export=run_editor_board_info_neighbors_probe', '-Wl,--export=editor_board_info_neighbors_output_ptr',
    '-Wl,--export=run_editor_board_info_title_probe', '-Wl,--export=editor_board_info_title_output_ptr',
    '-Wl,--export=run_editor_board_info_cancel_probe', '-Wl,--export=editor_board_info_cancel_output_ptr',
    '-Wl,--export=run_editor_board_info_limits_probe', '-Wl,--export=editor_board_info_limits_output_ptr',
    '-Wl,--export=run_editor_board_info_overflow_probe', '-Wl,--export=editor_board_info_overflow_output_ptr',
    '-Wl,--export=run_editor_board_info_malformed_probe', '-Wl,--export=editor_board_info_malformed_output_ptr',
    '-Wl,--export=zoo_editor_parse_pascal_val',
    '-Wl,--export=run_editor_board_info_append_probe', '-Wl,--export=editor_board_info_append_output_ptr',
    '-Wl,--export=run_editor_board_info_neighbor_cancel_probe', '-Wl,--export=editor_board_info_neighbor_cancel_output_ptr',
    '-Wl,--export=editor_append_success_output_ptr',
    '-Wl,--export=editor_append_max_output_ptr',
    '-Wl,--export=run_editor_get_board_name_checks', '-Wl,--export=editor_board_name_output_ptr',
    '-Wl,--export=run_editor_save_changed_checks', '-Wl,--export=editor_save_changed_output_ptr',
    '-Wl,--export-memory', '-Wl,--gc-sections',
    '-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
    (Join-Path $PSScriptRoot 'editor_flood_fill.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_editor.c'),
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_window.c'),
    '-o', $editorFloodWasm
)
& $python.Source $boardCreateExtractor `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') $boardCreateFunction
if ($LASTEXITCODE -ne 0) { throw "Production board-create extraction failed with exit code $LASTEXITCODE." }
& $python.Source (Join-Path $PSScriptRoot 'extract_board_change.py') `
    (Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game.c') `
    (Join-Path $buildDir 'zoo_board_change_production.inc')
if ($LASTEXITCODE -ne 0) { throw "Production board-change extraction failed with exit code $LASTEXITCODE." }
& $clang @editorFloodArgs
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo editor flood-fill harness compilation failed with exit code $LASTEXITCODE." }
$boardCloseOomArgs = @(
	'--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
	'-ffunction-sections', '-fdata-sections',
	'-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
	'-Wl,--no-entry', '-Wl,--export=run_board_close_oom_checks',
	'-Wl,--export=board_close_oom_results_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
	'-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
	(Join-Path $PSScriptRoot 'board_close_oom.c'),
	(Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_game_io.c'),
	(Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_io.c'),
	'-o', $boardCloseOomWasm
)
& $clang @boardCloseOomArgs
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo BoardClose OOM harness compilation failed with exit code $LASTEXITCODE." }
$statAddOomArgs = @(
	'--target=wasm32-unknown-unknown', '-std=c99', '-O1', '-nostdlib', '-ffreestanding', '-fno-builtin',
	'-ffunction-sections', '-fdata-sections',
	'-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\src\libzoo'),
	'-I', $buildDir,
	'-Wl,--no-entry', '-Wl,--export=run_stat_add_oom_checks',
	'-Wl,--export=stat_add_oom_results_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
	'-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
	(Join-Path $PSScriptRoot 'stat_add_oom.c'),
	'-o', $statAddOomWasm
)
& $clang @statAddOomArgs
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo AddStat OOM harness compilation failed with exit code $LASTEXITCODE." }
$editorWindowLimitsArgs = @(
	'--target=wasm32-unknown-unknown', '-std=c99', '-DZOO_CONFIG_ENABLE_EDITOR_CONSTANTS',
	'-DEDITOR_ALLOCATION_POOL_SIZE=4194304', '-DEDITOR_ALLOCATION_RECORDS=4096',
	'-O1', '-nostdlib', '-ffreestanding', '-fno-builtin', '-ffunction-sections', '-fdata-sections',
	'-I', (Join-Path $repoRoot 'tools\serializer-compat\include'),
	'-I', (Join-Path $repoRoot 'third_party\libzoo\include'),
	'-I', $buildDir,
	'-Wl,--no-entry', '-Wl,--export=run_text_window_edit_limit_checks',
	'-Wl,--export=text_window_edit_limit_output_ptr',
	'-Wl,--export=run_text_window_edit_char_limit_checks',
	'-Wl,--export=text_window_edit_char_limit_output_ptr',
	'-Wl,--export=run_text_window_edit_empty_escape_checks',
	'-Wl,--export=text_window_edit_empty_escape_output_ptr',
	'-Wl,--export=run_text_window_edit_cp437_checks',
	'-Wl,--export=text_window_edit_cp437_output_ptr', '-Wl,--export-memory', '-Wl,--gc-sections',
	'-Wl,--initial-memory=16777216', '-Wl,--max-memory=16777216', '-Wl,-z,stack-size=1048576',
	(Join-Path $PSScriptRoot 'editor_flood_fill.c'),
	(Join-Path $repoRoot 'third_party\libzoo\src\libzoo\zoo_window.c'),
	'-o', $editorWindowLimitsWasm
)
& $clang @editorWindowLimitsArgs
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo text-window line-limit harness compilation failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'text-window-edit-limits-smoke.js') $editorWindowLimitsWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo text-window line-limit check failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'run.js') $wasm $windowWasm $reloadWasm $soundWasm $oopWasm $rngWasm $playerInputWasm $spinningGunWasm $blinkWallWasm $directionSeekWasm $boardEdgeWasm $transporterWasm $soundPcmWasm $playerGlyphWasm $windowFileHintsWasm $monitorWasm $boardShootWasm $oopMovementWasm $soundTickWasm $gameClockWasm $integratedGameplayWasm
if ($LASTEXITCODE -ne 0) { throw "Game tick exit checks failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'editor-flood-fill-smoke.js') $editorFloodWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo editor flood-fill self-check failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'board-close-oom-smoke.js') $boardCloseOomWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo BoardClose OOM regression failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'stat-add-oom-smoke.js') $statAddOomWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo AddStat OOM regression failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'stat-adjacent-free-smoke.js') $oopMovementWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo adjacent-free coalescing regression failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'window-file-smoke.js') $windowFileWasm
if ($LASTEXITCODE -ne 0) { throw "Shared LibZoo window-file self-check failed with exit code $LASTEXITCODE." }
& $node.Source (Join-Path $PSScriptRoot 'ui-save-callback-smoke.js') $uiSaveCallbackWasm `
    (Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDSAVEPATHS.OUT')
if ($LASTEXITCODE -ne 0) { throw "Pascal/production save-callback differential failed with exit code $LASTEXITCODE." }
$editorBoardInfoOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBINFO.OUT'
$editorBoardTimeOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBTIME.OUT'
$editorBoardNeighborsOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBNEI.OUT'
$editorBoardTitleOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBTITL.OUT'
$editorBoardCancelOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBCAN.OUT'
$editorBoardLimitsOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBLIM.OUT'
    $editorBoardOverflowOracle = Join-Path $repoRoot 'tools\pascal-compat\oracle-outputs\EDBOOR.OUT'
if ((Test-Path -LiteralPath $editorBoardInfoOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardTimeOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardNeighborsOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardTitleOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardCancelOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardLimitsOracle -PathType Leaf) -and
        (Test-Path -LiteralPath $editorBoardOverflowOracle -PathType Leaf)) {
    & $node.Source (Join-Path $repoRoot 'tools\pascal-compat\compare-editor-board-info.js') `
        $editorBoardInfoOracle $editorFloodWasm $editorBoardTimeOracle $editorBoardNeighborsOracle $editorBoardTitleOracle $editorBoardCancelOracle $editorBoardLimitsOracle $editorBoardOverflowOracle
    if ($LASTEXITCODE -ne 0) { throw "Direct-Pascal/shared board-info comparison failed with exit code $LASTEXITCODE." }
} else {
    Write-Host 'Skipping the board-info differential because one or more EDBINFO/EDBTIME/EDBNEI/EDBTITL/EDBCAN/EDBLIM/EDBOOR captures are not pinned yet.'
}
$javac = Get-Command javac -ErrorAction Stop
$java = Get-Command java -ErrorAction Stop
$videoAdapter = Join-Path $repoRoot 'app\src\main\java\com\kerry\zzt\VideoAttributes.java'
$videoHarness = Join-Path $PSScriptRoot 'VideoAttributesCompat.java'
& $javac.Source '-encoding' 'UTF-8' '-d' $buildDir $videoAdapter $videoHarness
if ($LASTEXITCODE -ne 0) { throw "Video-attribute compatibility harness compilation failed with exit code $LASTEXITCODE." }
& $java.Source '-cp' $buildDir 'com.kerry.zzt.VideoAttributesCompat'
if ($LASTEXITCODE -ne 0) { throw "Video-attribute compatibility checks failed with exit code $LASTEXITCODE." }
