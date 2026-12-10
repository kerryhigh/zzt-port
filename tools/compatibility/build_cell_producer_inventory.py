#!/usr/bin/env python3
"""Build and audit the frozen E2-08 cell-output call-site inventory."""

from __future__ import annotations

import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "tools/compatibility/e2_08_cell_producer_inventory.json"
PAS = ROOT / "third_party/reconstruction-of-zzt/SRC"
SOURCE_MODULES = ("GAME.PAS", "ELEMENTS.PAS", "EDITOR.PAS", "OOP.PAS", "TXTWIND.PAS")
CALL_NAMES = {"VideoWriteText": "CELL", "BoardDrawTile": "DRAW"}
SOURCE_AUDIT = "tools/compatibility/evidence/2026-12-10-e2-08-cell-producer-source-audit.md"


def group(scope, status, evidence_class, implementations, fixtures, evidence, result, oracle_output=None):
    return {
        "scope": scope,
        "status": status,
        "evidence_class": evidence_class,
        "production_implementation": implementations,
        "test_fixture": fixtures,
        "oracle_output": oracle_output,
        "evidence": evidence,
        "verification_result": result,
    }


GROUPS = {
    "shared_board_draw_calls": group(
        "shared_engine_output", "partial", "D+DP+I",
        ["third_party/libzoo/src/libzoo/zoo_stat_move", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_conveyor_tick", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_torch_touch", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_invisible_touch", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_forest_touch", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_border", "tools/runtime-compat/oop_movement.c::test_video_write"],
        ["tools/pascal-compat/INTEGPRB.PAS", "tools/pascal-compat/STATMOVE.PAS", "tools/pascal-compat/STATPREP.PAS", "tools/pascal-compat/TORCHPR.PAS", "tools/pascal-compat/TERRAIN.PAS", "tools/pascal-compat/BORDRPR.PAS", "tools/pascal-compat/CONVPRB.PAS", "tools/pascal-compat/CENTIPR.PAS", "tools/pascal-compat/BLINKPRB.PAS", "tools/pascal-compat/compare-stat-move.js", "tools/pascal-compat/compare-stat-prepare.js", "tools/pascal-compat/compare-torch-touch.js", "tools/pascal-compat/compare-terrain-touch.js", "tools/pascal-compat/compare-board-border-output.js", "tools/pascal-compat/compare-conveyor-tick.js", "tools/pascal-compat/compare-centipede-tick.js", "tools/pascal-compat/compare-blink-wall-tick.js", "tools/pascal-compat/verify.ps1", "tools/runtime-compat/oop_movement.c", "tools/compatibility/integrated_replay_fixture_manifest.json"],
        ["tools/compatibility/evidence/2026-11-28-e2-08-draw-surroundings-cell-events.md", "tools/compatibility/evidence/2026-11-29-e2-04-player-draw-message-cross-reference.md", "tools/compatibility/evidence/2026-11-25-e2-10-dark-room-torch-energizer-timer-death.md", "tools/compatibility/evidence/2026-11-30-e2-04-conveyor-branch-matrix.md", "tools/compatibility/evidence/2026-12-10-e2-08-element-tick-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-conveyor-nested-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-border-output.md", "tools/compatibility/evidence/2026-12-10-e2-08-move-stat-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-add-remove-stat-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-board-prepare-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-torch-touch-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-terrain-touch-cell-writes.md", SOURCE_AUDIT],
        "The original BoardDrawTile caller set maps to zoo_board_draw_tile and the shared video callback. Existing D/DP/I captures exercise selected callers and ordered writes. Focused current-source captures cover BoardDrawBorder's four call sites (680 events), BlinkWall's two tick call sites (3082 writes), the Conveyor callback matrix including nested ring-copy/source-clear calls and CW/CCW wrapper redraws (53 writes), the Centipede head tick call (36 writes), MoveStat's player redraw/torch-difference sites (164 ordered writes), RemoveStat/AddStat restoration and reuse routes (six writes), and BoardPrepareTileForPlacement's five calls (seven writes), TorchTouch first-use/repeat (two writes), and InvisibleTouch/ForestTouch (three writes). The remaining caller/branch event matrix is still open.",
        ["tools/compatibility/evidence/2026-11-25-e2-10-dark-room-torch-energizer-timer-death.md", "tools/compatibility/evidence/2026-11-30-e2-04-conveyor-branch-matrix.md", "tools/compatibility/evidence/2026-11-30-e2-04-centipede-ordered-video-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-element-tick-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-conveyor-nested-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-cell-writes.md", "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-state.out", "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-cell-events.out", "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-border-output.out", "tools/compatibility/evidence/2026-12-10-e2-08-board-prepare-cell-events.out", "tools/compatibility/evidence/2026-12-10-e2-08-torch-touch-cell-events.out", "tools/compatibility/evidence/2026-12-10-e2-08-terrain-touch-cell-events.out", "tools/pascal-compat/CONV-TICK.EXPECTED", "tools/compatibility/evidence/2026-12-10-e2-08-move-stat-cell-events.out"],
    ),
    "editor_board_draw_calls": group(
        "presentation_adapter", "presentation_only", "S",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile", "third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_flood_fill"],
        ["tools/pascal-compat/INTEGPRB.PAS", "tools/compatibility/evidence/2026-11-24-editor-flood-fill-libzoo.md"],
        ["tools/compatibility/evidence/2026-12-03-e2-09-editor-source-scope-audit.md", SOURCE_AUDIT],
        "Editor tile-preview, stat-settings redraw, and flood-fill BoardDrawTile calls deliver presentation. Their tile/stat/flood-fill state operations are handled by shared engine APIs and inventoried separately; the per-action editor redraw sequence is frontend presentation.",
    ),
    "transition_board_draw": group(
        "shared_engine_output", "verified", "D+DP",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_transition", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_border", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile", "tools/runtime-compat/oop_movement.c::run_transition_cell_capture_checks"],
        ["tools/pascal-compat/TRNDRAW.PAS", "tools/pascal-compat/compare-transition-cells.js", "tools/runtime-compat/oop_movement.c"],
        ["tools/compatibility/evidence/2026-12-10-e2-08-transition-cell-events.md", SOURCE_AUDIT],
        "Compiled Pascal and production matched all 3170 ordered board-change writes, including 1500 fill writes, 170 border writes, 1500 board-tile writes, and repeated corners.",
        ["tools/compatibility/evidence/2026-12-10-e2-08-transition-cell-events.out"],
    ),
    "board_draw_tile_leaf": group(
        "shared_engine_output", "partial", "D+DP",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile", "tools/runtime-compat/oop_movement.c::run_board_tile_draw_capture_checks", "third_party/libzoo/src/libzoo/zoo.c::zoo_default_video_write"],
        ["tools/pascal-compat/INTEGPRB.PAS", "tools/pascal-compat/DRAWPRB.PAS", "tools/pascal-compat/TILEOUT.PAS", "tools/pascal-compat/compare-board-tile-output.js", "tools/runtime-compat/oop_movement.c"],
        ["tools/compatibility/evidence/2026-12-02-e2-06-stat-move-inactive-slots.md", "tools/compatibility/evidence/2026-12-01-e2-06-board-prepare.md", "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-tile-output.md", SOURCE_AUDIT],
        "Direct Pascal and production matched all 71 BoardDrawTile outputs: IDs 0..53 (including default slot 46), monochrome text, darkness/torch boundary branches, and valid outer tile coordinates; 639/639 output fields matched. This confirms the leaf branches in the tested contexts, not the complete source caller/event matrix or cross-product of all element states and colors; those remain open.",
        ["tools/compatibility/evidence/2026-12-02-e2-06-stat-move-inactive-slots.out", "tools/compatibility/evidence/2026-12-02-e2-06-stat-move-player-redraw.out", "tools/compatibility/evidence/2026-12-05-e2-04-draw-star-bomb-cells.out", "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-tile-output.out"],
    ),
    "message_timer": group(
        "shared_engine_output", "verified", "D+DP",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_message_timer_tick", "tools/runtime-compat/oop_movement.c::run_message_timer_capture_checks"],
        ["tools/pascal-compat/MSGTIK.PAS", "tools/pascal-compat/DRAWRNG.PAS", "tools/pascal-compat/compare-message-timer.js"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-player-draw-message-cross-reference.md", "tools/compatibility/evidence/2026-11-28-e2-08-message-row-cell-events.md", SOURCE_AUDIT],
        "The direct Pascal/production message-timer cell event comparison matches its seven configured routes, 157 ordered bottom-row writes, and 642 event fields.",
        ["tools/compatibility/evidence/2026-11-29-e2-04-player-draw-message-cross-reference.md"],
    ),
    "text_window_draw": group(
        "shared_engine_output", "partial", "D+DP",
        ["third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_line", "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_text", "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_open", "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_title", "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_close"],
        ["tools/pascal-compat/WNAPPEND.PAS", "tools/pascal-compat/WNLINE.PAS", "tools/pascal-compat/WNCLOSE.PAS", "tools/pascal-compat/SCROLLTH.PAS", "tools/pascal-compat/SCROLLTK.PAS", "tools/pascal-compat/compare-window-line.js", "tools/pascal-compat/verify.ps1", "tools/runtime-compat/window_append.c", "tools/runtime-compat/window_file_hints.c"],
        ["tools/compatibility/evidence/2026-11-28-e2-08-scroll-window-cell-events.md", "tools/compatibility/evidence/2026-11-28-e2-08-label-jump-cell-events.md", "tools/compatibility/evidence/2026-11-28-e2-08-text-window-append-cell-events.md", "tools/compatibility/evidence/2026-11-28-e2-08-text-window-close-restore.md", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches.md", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-call-sites.md", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-call-sites.md", SOURCE_AUDIT],
        "Direct Pascal/production text-window captures cover selected title, line, open, and close/restore routes. A supplemental three-case line probe matched 2592 ordered writes and 12000 final screen bytes in two identical captures, including no-formatting text, ! and : prefixes, and both file-view hint rows. Other callers and modal policies remain outside those focused cases.",
        ["tools/compatibility/evidence/2026-11-28-e2-08-scroll-window-cell-events.md", "tools/compatibility/evidence/2026-11-28-e2-08-text-window-append-cell-events.md", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-result.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-events.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-screens.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-result.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-events.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-open-screen.out", "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-frames.out"],
    ),
    "text_window_edit_presentation": group(
        "presentation_adapter", "presentation_only", "S",
        ["third_party/libzoo/src/libzoo/zoo_window.c::zoo_window_edit_key", "frontend-owned text-editor cursor and insert-mode presentation"],
        ["tools/pascal-compat/EDTBRCH.PAS::CaptureTextWindowEditKeyCheckpoints", "tools/pascal-compat/compare-text-window-edit-limits.js"],
        ["tools/compatibility/evidence/2026-12-03-e2-09-text-window-edit-key-checkpoints.md", "tools/compatibility/evidence/2026-12-03-e2-09-editor-source-scope-audit.md", SOURCE_AUDIT],
        "The four VideoWriteText callsites render the Insert indicator and current cursor. They occur in TextWindowEdit after its nested DeleteCurrLine helper ends; shared zoo_window_edit_key changes document/cursor state without video writes, leaving cell presentation to the frontend.",
    ),
    "sidebar_adapter": group(
        "presentation_adapter", "presentation_only", "S",
        ["third_party/libzoo/include/zoo.h::func_draw_sidebar", "third_party/libzoo/src/libzoo/zoo.c::zoo_default_draw_sidebar"],
        ["tools/runtime-compat/oop_movement.c::test_sidebar_update"],
        ["tools/compatibility/evidence/2026-11-28-e2-08-platform-neutral-cell-capture.md", "tools/compatibility/evidence/2026-12-02-e2-01-video-adapter-exclusions.md", SOURCE_AUDIT],
        "The listed Game/Editor sidebar routines write the 20-column presentation area. Shared production reports semantic sidebar updates; the portable cell-event stream is the 60x25 playfield.",
    ),
    "prompt_adapter": group(
        "presentation_adapter", "presentation_only", "S",
        ["DOS text-cell prompt output; shared APIs carry prompt results and normalized input state."],
        [],
        ["tools/compatibility/evidence/2026-12-02-e2-01-video-adapter-exclusions.md", SOURCE_AUDIT],
        "Sidebar prompts, loading text, save progress, and popup prompt glyphs are front-end output. Their shared state and input results remain governed by the corresponding engine acceptance cases.",
    ),
    "editor_help_adapter": group(
        "presentation_adapter", "presentation_only", "S",
        ["DOS editor help/menu cell output; shared editor mutations are tracked separately under E2-09."],
        [],
        ["tools/compatibility/evidence/2026-12-02-e2-01-video-adapter-exclusions.md", SOURCE_AUDIT],
        "Editor sidebar settings and text-editor help rows are menu presentation. Their engine mutations and script bytes are tested separately; physical display-cell delivery is excluded.",
    ),
    "editor_canvas_output": group(
        "presentation_adapter", "presentation_only", "S",
        ["third_party/libzoo/src/libzoo/zoo_editor.c::zoo_editor_flood_fill", "frontend-owned editor canvas/title/cursor/menu presentation"],
        ["tools/pascal-compat/INTEGPRB.PAS"],
        ["tools/compatibility/evidence/2026-11-24-editor-flood-fill-libzoo.md", "tools/compatibility/evidence/2026-12-03-e2-09-editor-source-scope-audit.md", SOURCE_AUDIT],
        "EditorFloodFill tile redraws, EditorDrawRefresh board title, cursor blink, and element-palette text are presentation output. Shared flood-fill/tile state mutations are separate E2-09 engine behavior; the C editor implementation exposes no video-cell writes.",
    ),
    "transition_fill_output": group(
        "shared_engine_output", "verified", "D+DP",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_fill_transition", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_transition", "tools/runtime-compat/oop_movement.c::run_transition_cell_capture_checks"],
        ["tools/pascal-compat/TRNDRAW.PAS", "tools/pascal-compat/compare-transition-cells.js", "tools/runtime-compat/oop_movement.c"],
        ["tools/compatibility/evidence/2026-12-10-e2-08-transition-cell-events.md", SOURCE_AUDIT],
        "Compiled Pascal and production matched all 1500 fill-load writes at color $44 and the $05 fill phase in the board-change capture. Transition ordering is pre-seeded to isolate cell output; GenerateTransitionTable has a separate D/DP comparison.",
        ["tools/compatibility/evidence/2026-12-10-e2-08-transition-cell-events.out"],
    ),
    "shutdown_message": group(
        "presentation_adapter", "presentation_only", "S",
        ["DOS resource-message output after VideoUninstall and SoundUninstall."],
        ["tools/pascal-compat/REGMSG.PAS"],
        ["tools/compatibility/evidence/2026-11-28-e2-07-register-message-rng.md", SOURCE_AUDIT],
        "GamePrintRegisterMessage runs after display/audio adapters are uninstalled. Its Random(4) state transition remains directly verified under E2-07; resource text, DOS output, and physical key wait are adapter scope.",
    ),
}


VIDEO_GROUPS = {
    ("GAME.PAS", "BoardDrawTile"): "board_draw_tile_leaf",
    ("ELEMENTS.PAS", "ElementMessageTimerTick"): "message_timer",
    ("TXTWIND.PAS", "TextWindowDrawTitle"): "text_window_draw",
    ("TXTWIND.PAS", "TextWindowDrawOpen"): "text_window_draw",
    ("TXTWIND.PAS", "TextWindowDrawClose"): "text_window_draw",
    ("TXTWIND.PAS", "TextWindowDrawLine"): "text_window_draw",
    ("TXTWIND.PAS", "TextWindowEdit"): "text_window_edit_presentation",
    ("GAME.PAS", "TransitionDrawToFill"): "transition_fill_output",
    ("GAME.PAS", "GamePrintRegisterMessage"): "shutdown_message",
    ("EDITOR.PAS", "EditorDrawSidebar"): "sidebar_adapter",
    ("EDITOR.PAS", "EditorUpdateSidebar"): "sidebar_adapter",
    ("EDITOR.PAS", "EditorDrawRefresh"): "editor_canvas_output",
    ("EDITOR.PAS", "EditorEditStatSettings"): "editor_help_adapter",
    ("EDITOR.PAS", "EditorFloodFill"): "editor_canvas_output",
    ("EDITOR.PAS", "EditorOpenEditTextWindow"): "editor_help_adapter",
    ("GAME.PAS", "SidebarClearLine"): "sidebar_adapter",
    ("GAME.PAS", "SidebarPromptCharacter"): "prompt_adapter",
    ("GAME.PAS", "SidebarPromptSlider"): "prompt_adapter",
    ("GAME.PAS", "SidebarPromptChoice"): "prompt_adapter",
    ("GAME.PAS", "PromptString"): "prompt_adapter",
    ("GAME.PAS", "SidebarPromptYesNo"): "prompt_adapter",
    ("GAME.PAS", "SidebarPromptString"): "prompt_adapter",
    ("GAME.PAS", "SidebarAnimateLoading"): "prompt_adapter",
    ("GAME.PAS", "WorldSave"): "prompt_adapter",
    ("GAME.PAS", "PopupPromptString"): "prompt_adapter",
    ("GAME.PAS", "GameUpdateSidebar"): "sidebar_adapter",
    ("GAME.PAS", "GameDrawSidebar"): "sidebar_adapter",
}

# TextWindowEdit declares a nested DeleteCurrLine helper. Its closing `end;`
# returns to the outer TextWindowEdit body; these following draw calls are
# consequently not part of the nested helper.
ROUTINE_OVERRIDES = {
    ("TXTWIND.PAS", 406): "TextWindowEdit",
    ("TXTWIND.PAS", 408): "TextWindowEdit",
    ("TXTWIND.PAS", 412): "TextWindowEdit",
    ("TXTWIND.PAS", 416): "TextWindowEdit",
}


DRAW_GROUPS = {
    ("EDITOR.PAS", "EditorDrawTileAndNeighborsAt"): "editor_board_draw_calls",
    ("EDITOR.PAS", "EditorEditStatSettings"): "editor_board_draw_calls",
    ("EDITOR.PAS", "EditorFloodFill"): "editor_board_draw_calls",
    ("GAME.PAS", "TransitionDrawToBoard"): "transition_board_draw",
}

BOARD_BORDER_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_border",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_board_border_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/BORDRPR.PAS",
        "tools/pascal-compat/compare-board-border-output.js",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-border-output.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-border-output.md",
    "verification_result": (
        "Verified in 2/2 repeatable fresh Pascal captures and 1 direct comparison: "
        "680/680 ordered events and 6120/6120 fields matched across four controlled passes. "
        "The pass covers the original top, bottom, left, and right BoardDrawBorder call sites, "
        "including duplicate corners, the strict torch boundary, ForceDarknessOff, and color/monochrome text."
    ),
}
BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_board_tile_draw_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/TILEOUT.PAS",
        "tools/pascal-compat/compare-board-tile-output.js",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-tile-output.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-board-draw-tile-output.md",
    "verification_result": (
        "The retained direct Pascal capture was generated twice in fresh sessions and repeated byte-identically. "
        "One current-producer D/DP comparison matched 71/71 cases and 639/639 values. Source-map cases reach all seven "
        "BoardDrawTile VideoWriteText leaves: Empty (case 0), DrawProc (case 4), ordinary element (case 1), white text "
        "(case 53), monochrome text (cases 54-60), color text (cases 47-52), and darkness (case 61). "
        "This verifies these leaf call sites only; AC002 remains partial and AC005 remains pending."
    ),
}
CONVEYOR_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_conveyor_cw_tick",
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_conveyor_ccw_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_conveyor_tick_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/CONVPRB.PAS",
        "tools/pascal-compat/compare-conveyor-tick.js",
        "tools/pascal-compat/verify.ps1 -ConveyorTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/pascal-compat/CONV-TICK.EXPECTED",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-element-tick-cell-writes.md",
    "verification_result": (
        "A fresh 2026-12-10 direct compiled-Pascal/production run exercises ElementConveyorCWTick's "
        "BoardDrawTile call at ELEMENTS.PAS:524 in routes 1 and 3-7, and ElementConveyorCCWTick's "
        "call at line 541 in route 2. The seven complete callback captures match 53/53 ordered "
        "VideoWriteText events and 265/265 event tuple fields, including coordinates, color, "
        "length, CP437 byte, and ordering, against the current shared renderer. No integrated "
        "fixture, clean-suite, or blocker closure is claimed."
    ),
}
CONVEYOR_TICK_NESTED_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_conveyor_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_conveyor_tick_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/CONVPRB.PAS",
        "tools/pascal-compat/compare-conveyor-tick.js",
        "tools/pascal-compat/verify.ps1 -ConveyorTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/pascal-compat/CONV-TICK.EXPECTED",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-conveyor-nested-cell-writes.md",
    "verification_result": (
        "A fresh current-source Pascal run matched the pinned 2794-byte capture; one D/DP comparison matched "
        "all seven conveyor routes, 1015 fixed fields, 53 ordered cell writes, and 265 event fields. "
        "The CW and CCW Boulder routes each execute the nested ring-copy BoardDrawTile at ELEMENTS.PAS:494 "
        "eight times; InitElementDefs sets Empty.Pushable=true, so the empty ring tiles follow the same source "
        "branch. The adjacent-Solid route executes the old-tile clear at :498, with the expected Boulder-destination "
        "write followed by the cleared-source write. No integrated, clean-suite, or blocker-closure credit is claimed."
    ),
}
CENTIPEDE_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_centipede_head_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_centipede_tick_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/CENTIPR.PAS",
        "tools/pascal-compat/compare-centipede-tick.js",
        "tools/pascal-compat/verify.ps1 -CentipedeTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/pascal-compat/CENTIP-TICK.EXPECTED",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-element-tick-cell-writes.md",
    "verification_result": (
        "A fresh 2026-12-10 direct compiled-Pascal/production run exercises the "
        "ElementCentipedeHeadTick BoardDrawTile site at ELEMENTS.PAS:260. Across 11 callback "
        "routes, 440/440 callback state fields and 36/36 ordered VideoWriteText events "
        "(180/180 event tuple fields) match the current shared renderer, including a preserved "
        "zero-write reversal route. No integrated fixture, clean-suite, or blocker closure is claimed."
    ),
}
BLINK_WALL_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_blink_wall_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_blink_wall_tick_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/BLINKPRB.PAS",
        "tools/pascal-compat/compare-blink-wall-tick.js",
        "tools/pascal-compat/verify.ps1 -BlinkWallTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-state.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-cell-events.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-blink-wall-tick-cell-writes.md",
    "verification_result": (
        "The corrected current-source direct Pascal/production run matched all 15 BlinkWall tick routes, "
        "600/600 callback state fields, and 3082/3082 ordered display-cell writes (12328/12328 tuple fields). "
        "The frozen source sites at ELEMENTS.PAS:825 and :861 are exercised by matching-ray clear and ray-growth routes. "
        "The fixture also captures downstream player movement and fatal-damage redraws. An initial test-harness-only "
        "glyph/capacity issue was corrected and documented; no production gameplay code changed. No integrated, clean-suite, "
        "or blocker closure credit is claimed."
    ),
}
DUPLICATOR_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_duplicator_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_duplicator_tick_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/PUSHDUP.PAS",
        "tools/pascal-compat/compare-pusher-duplicator-tick.js",
        "tools/pascal-compat/verify.ps1 -PusherDuplicatorTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": [
        "tools/pascal-compat/PUSHCEL.EXPECTED",
        "tools/compatibility/evidence/2026-12-10-e2-08-duplicator-tick-cell-events.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-duplicator-tick-cell-writes.md",
    "verification_result": (
        "Two fresh direct Pascal/DOSBox-X sessions repeated the same capture byte-for-byte. Two current D/DP comparisons "
        "matched all eight Duplicator routes and all 14 ordered writes (56 tuple fields); the enclosing Pusher/Duplicator "
        "matrix also matched its 12 callback state/sound rows. The routes exercise the cooldown draw at ELEMENTS.PAS:970, "
        "object-clone draw at :988, non-stat tile-copy draw at :993, and the final draw at :1003, including the production "
        "OOP continuation for the player-contact route. The focused production runtime suite passed 2/2 times."
    ),
}
DRAW_SURROUNDINGS_RNG_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_draw_player_surroundings",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_draw_surroundings_rng_caller_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/DRAWRNG.PAS",
        "tools/pascal-compat/compare-draw-surroundings-rng.js",
        "tools/pascal-compat/verify.ps1 -DrawSurroundingsRngOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-draw-surroundings-rng.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-draw-surroundings-cells.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-draw-surroundings-call-sites.md",
    "verification_result": (
        "Verified in 2/2 fresh, byte-identical direct Pascal captures and 1 current D/DP comparison: "
        "7/7 cases and 7035/7035 combined RNG/state and ordered-cell fields matched. "
        "The 1736 cell-write events matched in order across 6958 fields; the separate RNG/final-tile output matched 77 fields. "
        "The controlled Empty tile exercises the conditional BoardDrawTile at ELEMENTS.PAS:1291; the captured loop exercises "
        "the unconditional BoardDrawTile at ELEMENTS.PAS:1298. The production runtime suite also passed. "
        "This is caller-slice evidence only and provides no integrated-fixture or AC005 completion credit."
    ),
}
TEXT_WINDOW_APPEND_LINE_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_line",
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_text",
        "tools/runtime-compat/window_append.c::run_window_draw_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/WNAPPEND.PAS",
        "tools/pascal-compat/compare-window-append.js",
        "tools/pascal-compat/verify.ps1 -TextWindowAppendOnly",
        "tools/runtime-compat/window_append.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-append-result.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-append-events.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-append-screens.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-call-sites.md",
    "verification_result": (
        "Two fresh direct Pascal sessions repeated byte-identical four-case captures; two current D/DP comparisons passed: "
        "4/4 cases, 3403/3403 ordered cell writes, 13612/13612 event fields, and 16000/16000 final screen bytes matched. "
        "The runtime compatibility suite passed 2/2 runs. These cases verify the selected-row, unselected-row, "
        "formatted text, and boundary-separator writes at TXTWIND.PAS:155, 157, 185, and 190. Supplemental direct "
        "Pascal/D/DP evidence covers the no-formatting, ! arrow, and file-view hint sites at lines 160, 169, and 192-196. "
        "AC002 remains partial and AC005 remains pending."
    ),
}

TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_line",
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_text",
        "tools/runtime-compat/window_append.c::run_window_line_case",
    ],
    "test_fixture": [
        "tools/pascal-compat/WNLINE.PAS",
        "tools/pascal-compat/compare-window-line.js",
        "tools/pascal-compat/verify.ps1",
        "tools/runtime-compat/window_append.c",
        "tools/runtime-compat/window_file_hints.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-result.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-events.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches-screens.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-text-window-line-branches.md",
    "verification_result": (
        "Two independent direct Turbo Pascal/DOSBox-X sessions produced byte-identical captures. Both D/DP comparisons "
        "passed 3/3 cases per run: 2592/2592 ordered cell writes, 10368/10368 event fields, and 12000/12000 final "
        "screen bytes matched. The cases cover no-formatting text, the ! arrow, the : parser route, and file-view hint "
        "writes at TXTWIND.PAS:160, 169, and 192-196. The viewer rows now match Pascal at rows 8 and 9. Runtime suite "
        "passed 2/2 runs; AC002 remains partial and AC005 remains pending."
    ),
}

TEXT_WINDOW_OPEN_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_open",
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_open_finish",
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_title",
        "tools/runtime-compat/window_close.c::run_window_open_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/WNOPEN.PAS",
        "tools/pascal-compat/compare-window-open.js",
        "tools/pascal-compat/verify.ps1 -TextWindowOpenOnly",
        "tools/runtime-compat/window_close.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-open-result.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-open-events.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-open-screen.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-text-window-open-call-sites.md",
    "verification_result": (
        "Two fresh direct compiled-Pascal sessions repeated byte-identical captures; three current D/DP comparator invocations passed: 10/10 animation frames, "
        "2066/2066 ordered cell writes and 8264/8264 event fields, 40000/40000 replayed per-frame screen bytes, "
        "and 4000/4000 final screen bytes matched. The focused production runtime suite passed 2/2 runs. The seven "
        "TextWindowDrawTitle/TextWindowDrawOpen writes at TXTWIND.PAS:104-105, 117-120, and 124 are verified; "
        "AC002 remains partial and AC005 remains pending."
    ),
}

TEXT_WINDOW_CLOSE_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_window_classic.c::zoo_window_draw_close",
        "third_party/libzoo/src/libzoo/zoo.c::zoo_store_display",
        "third_party/libzoo/src/libzoo/zoo.c::zoo_restore_display",
        "third_party/libzoo/src/libzoo/zoo.c::zoo_free_display",
        "tools/runtime-compat/window_close.c::run_window_close_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/WNCLOSE.PAS",
        "tools/pascal-compat/compare-window-close.js",
        "tools/pascal-compat/verify.ps1 -TextWindowCloseOnly",
        "tools/runtime-compat/window_close.c",
    ],
    "oracle_output": [
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-result.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-events.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-open-screen.out",
        "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-frames.out",
    ],
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-text-window-close-call-sites.md",
    "verification_result": (
        "One fresh direct compiled-Pascal capture and one current D/DP comparison passed: 10/10 close frames, "
        "1980/1980 ordered cell writes and 7920/7920 event fields, 40000/40000 frame-screen bytes, "
        "and 4000/4000 final restored-screen bytes matched. The focused production runtime suite passed once. "
        "Only the TextWindowDrawClose write sites at TXTWIND.PAS:136-137 are verified; AC002 remains partial "
        "and AC005 remains pending."
    ),
}

MOVE_STAT_PLAYER_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_move",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_oop_stat_move_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/STATMOVE.PAS",
        "tools/pascal-compat/compare-stat-move.js",
        "tools/pascal-compat/verify.ps1 -StatMoveOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-move-stat-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-move-stat-cell-writes.md",
    "verification_result": (
        "Two fresh direct Turbo Pascal sessions repeated the 990-field STATMOVE capture byte-for-byte. "
        "One current D/DP comparison matched all 990 fields, including three player routes with 164 ordered "
        "cell writes (656 x/y/attribute/CP437 fields): 20 writes for adjacent dark-room movement with an "
        "active torch, 142 writes for the board-edge surroundings branch, and 2 writes for an unlit board. "
        "The adjacent route covers GAME.PAS:1034, :1035, and the 18 XOR-difference writes from :1045. "
        "The focused production runtime suite passed. This is caller-slice evidence only; AC002 remains partial, "
        "AC005 remains pending, and no integrated replay credit is claimed."
    ),
}

ADD_REMOVE_STAT_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_add",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_remove",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_oop_stat_move_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/STATMOVE.PAS",
        "tools/pascal-compat/compare-stat-move.js",
        "tools/pascal-compat/verify.ps1 -StatMoveOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-move-stat-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-add-remove-stat-cell-writes.md",
    "verification_result": (
        "Two fresh Turbo Pascal sessions repeated the 2,692-byte STATMOVE capture byte-for-byte. "
        "One current D/DP comparison matched all 990 fields. Four RemoveStat/AddStat routes matched "
        "six ordered writes (24 x/y/attribute/CP437 tuple fields): two standalone RemoveStat restores, "
        "one RemoveStat followed by AddStat reuse, and one shared-active-data alias route. The draw "
        "sites at GAME.PAS:947 and :923 are both observed in source order. The focused production "
        "runtime suite passed. This caller slice adds no acceptance or integrated-replay credit; "
        "AC002 remains partial, AC005 remains pending, and BoardPrepareTileForPlacement remains open."
    ),
}

BOARD_PREPARE_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_prepare_tile_for_placement",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_remove",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_oop_board_prepare_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/STATPREP.PAS",
        "tools/pascal-compat/compare-stat-prepare.js",
        "tools/pascal-compat/verify.ps1 -BoardPrepareOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-board-prepare-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-board-prepare-cell-writes.md",
    "verification_result": (
        "Two fresh compiled-Pascal sessions repeated the 262-byte STATPREP capture byte-for-byte. "
        "One current D/DP comparison matched all 100 fields over five real BoardPrepareTileForPlacement "
        "calls and seven ordered writes (28 x/y/DOS-attribute/CP437 fields). The routes cover player-stat "
        "refusal, nested RemoveStat plus unconditional redraw, solid clearing, placeable water, and the "
        "zero-length alias route. The focused runtime suite passed. This verifies GAME.PAS:1002 for these "
        "routes only; AC002 remains partial, AC005 remains pending, and no integrated replay credit is claimed."
    ),
}

TORCH_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_torch_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/TORCHPR.PAS",
        "tools/pascal-compat/compare-torch-touch.js",
        "tools/pascal-compat/verify.ps1 -TorchTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-torch-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-torch-touch-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the 184-byte TORCH capture byte-for-byte. "
        "Two final current D/DP comparisons passed 2/2 routes and 45/45 fields each: first-use and repeat "
        "state/sound fields plus one exact ordered cell write per route at (9,9), attribute $0F, CP437 space. "
        "The focused runtime suite passed on all three invocations. One earlier comparison exposed a stale "
        "test-harness state-field coordinate; it was corrected and is not an unexplained engine mismatch. "
        "This verifies ELEMENTS.PAS:1171 for these two routes only; AC002 remains partial, AC005 remains "
        "pending, and no integrated replay credit is claimed."
    ),
}

TERRAIN_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_invisible_touch",
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_forest_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/TERRAIN.PAS",
        "tools/pascal-compat/compare-terrain-touch.js",
        "tools/pascal-compat/verify.ps1 -TerrainTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-terrain-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-terrain-touch-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the 354-byte TERRAIN capture byte-for-byte. One current "
        "D/DP comparison matched all six existing state/sound routes (70/70 fields) and three ordered cell "
        "writes (15/15 event fields, 85/85 fields total): the invisible-wall normal-tile redraw and the forest "
        "first-use/repeat empty-tile redraws. The focused runtime suite passed. This verifies ELEMENTS.PAS:1186 "
        "and :1196 for these routes only; AC002 remains partial, AC005 remains pending, and no integrated replay "
        "credit is claimed."
    ),
}

ENERGIZER_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_energizer_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/ENERGYPR.PAS",
        "tools/pascal-compat/compare-energizer-touch.js",
        "tools/pascal-compat/verify.ps1 -EnergizerTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-energizer-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-energizer-touch-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the complete 1,579-byte ENERGY.OUT capture byte-for-byte. "
        "One current D/DP comparison matches all three actual ElementEnergizerTouch redraws across broadcast, "
        "first pickup, and repeat pickup (15/15 event fields): each emits one CP437 space ($20) at screen "
        "coordinates (10,9), (10,9), and (11,9), all with attribute $0F. Existing state/message/sound coverage "
        "also matches 484/484 fields. The focused runtime suite passes. This verifies ELEMENTS.PAS:713 for these "
        "three routes only; AC002 remains partial, AC005 remains pending, and no integrated replay credit is claimed."
    ),
}

STAR_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_star_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/STARPRB.PAS",
        "tools/pascal-compat/compare-star-tick.js",
        "tools/pascal-compat/verify.ps1 -StarTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-star-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-star-tick-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the complete 330-byte STARPRB.OUT capture byte-for-byte. "
        "One current D/DP comparison matches the two odd-countdown ElementStarTick redraws at ELEMENTS.PAS:697 "
        "(12/12 event fields), at screen coordinates (9,9) and (10,9), with attributes $09/$0A and CP437 glyph "
        "$B3. Existing cadence and six-branch comparisons match 226/226 fields. The focused runtime suite passes. "
        "AC002 remains partial, AC005 remains pending, and no integrated replay credit is claimed."
    ),
}

SPINNING_GUN_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_spinning_gun_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_spinning_gun_cell_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/SPINGUN.PAS",
        "tools/pascal-compat/compare-spinning-gun.js",
        "tools/pascal-compat/verify.ps1 -SpinningGunTickOnly",
        "tools/runtime-compat/spinning_gun.c",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-spinning-gun-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-spinning-gun-tick-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the complete 719-byte SPINGUN.OUT state capture and "
        "224-byte first-cell-write capture byte-for-byte. One current D/DP comparison matches all seven existing "
        "Spinning Gun trace rows (84/84 state fields) and all seven source-call redraws at ELEMENTS.PAS:420 "
        "(35/35 ordered event fields): screen (11,9), attribute $FF, CP437 $18 for five routes, and screen "
        "(9,11), attribute $FF, CP437 $18 for the two same-row routes. The focused runtime suite passes. "
        "AC002 remains partial, AC005 remains pending, and no integrated replay or blocker-closure credit is claimed."
    ),
}

TRANSPORTER_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_transporter_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_element_draw_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_transporter_tick_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/DRAWPRB.PAS",
        "tools/pascal-compat/compare-element-draw.js",
        "tools/pascal-compat/verify.ps1 -ElementDrawOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-transporter-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-transporter-tick-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeated the complete 3,661-byte DRAWPRB.OUT capture byte-for-byte. "
        "Two current D/DP comparisons each matched all 16 ElementTransporterTick direction/frame routes and "
        "112/112 values: 32 route identifiers and 80 ordered cell-event fields. Each route redraws exactly one "
        "cell at screen (9,9), attribute $0F, with its source-selected CP437 glyph. The shared runtime suite "
        "passed twice. This verifies the call at ELEMENTS.PAS:656 only; AC002 remains partial, AC005 remains "
        "pending, and no integrated replay or blocker-closure credit is claimed."
    ),
}

SLIME_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_slime_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_remove",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_slime_tick_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/SLIMEPRB.PAS",
        "tools/pascal-compat/compare-slime-tick.js",
        "tools/pascal-compat/compare-slime-tick-cells.js",
        "tools/pascal-compat/verify.ps1 -SlimeTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-slime-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-slime-tick-cell-writes.md",
    "verification_result": (
        "Two focused Slime tick verification runs each used two fresh TP 5.5/DOSBox-X sessions; each pair "
        "repeated the 557-byte SLIMEPRB.OUT state capture and 230-byte SLIMCE.OUT cell capture byte-for-byte. "
        "Both current D/DP comparisons matched the existing five state routes and all six cell routes: "
        "15 ordered writes and 78/78 cell-route/event fields. The three spread routes exercise the explicit "
        "BoardDrawTile at ELEMENTS.PAS:747; the trapped route preserves RemoveStat's empty-tile redraw before "
        "the explicit Breakable redraw at :762. Both shared runtime-suite runs passed. This verifies these "
        "two source call sites for the listed paths only; AC002 remains partial, AC005 remains pending, and no "
        "integrated replay, clean-suite, acceptance closure, or blocker closure is claimed."
    ),
}

DOOR_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_door_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_door_touch_sound_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/DOORCEL.PAS",
        "tools/pascal-compat/compare-door-touch-cells.js",
        "tools/pascal-compat/verify.ps1 -DoorSoundOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-door-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-door-touch-cell-writes.md",
    "verification_result": (
        "Two focused DoorSoundOnly runs each used two fresh TP 5.5/DOSBox-X sessions for the isolated door-cell "
        "probe; each pair repeated the 235-byte DOORCE.OUT capture byte-for-byte. Both D/DP comparisons matched "
        "all 17 route headers and nine ordered successful-open writes (87/87 fields per comparison). Each write "
        "is one empty-cell byte at screen (9,9), attribute $0F, CP437 $20. The unchanged DOORPRB sound/message "
        "checks and shared runtime suite passed in both runs. This verifies ELEMENTS.PAS:1105 for these routes; "
        "AC002 remains partial, AC005 remains pending, and no integrated replay or blocker-closure credit is claimed."
    ),
}

ELEMENT_MOVE_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_element_move",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_element_move_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/ELMOVE.PAS",
        "tools/pascal-compat/compare-element-move.js",
        "tools/pascal-compat/verify.ps1 -ElementMoveOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/pascal-compat/oracle-outputs/ELMOVE.OUT",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-element-move-cell-writes.md",
    "verification_result": (
        "Two fresh direct Pascal captures repeated the pinned 214-byte ELMOVE.OUT output byte-for-byte. "
        "The D/DP comparison matched both ElementMove routes and all 68/68 state/draw fields. In the tile-only "
        "route, the ordered BoardDrawTile calls at ELEMENTS.PAS:888 and :890 each emit one exact cell write: "
        "the moved Boulder at screen (11,9), attribute $2E and CP437 $FE, then the old cell at (10,9), "
        "attribute $0F and CP437 $20. The stat-present route and shared runtime suite also passed. This verifies "
        "these two call sites for the no-stat branch only; AC002 remains partial and AC005 remains pending."
    ),
}

SCROLL_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_scroll_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_scroll_tick_capture_checks",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/SCROLLTK.PAS",
        "tools/pascal-compat/SCRLCEL.PAS",
        "tools/pascal-compat/compare-scroll-tick.js",
        "tools/pascal-compat/compare-scroll-tick-cells.js",
        "tools/pascal-compat/verify.ps1 -ScrollTickOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-scroll-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-scroll-tick-cell-writes.md",
    "verification_result": (
        "Two fresh direct Pascal/DOSBox-X cell-probe sessions repeated the 5274-byte SCRLCE.OUT capture "
        "byte-for-byte, and its SCROLLTK.OUT state output matched the unchanged legacy probe byte-for-byte. "
        "One current D/DP comparison matched all 256 Scroll color routes and ordered cell writes, including "
        "1792/1792 route/header and cell values. Every callback writes exactly one CP437 byte at screen (9,9); "
        "the displayed attribute follows the increment, $0F-to-$09 reset, and $FF-to-$00 wrap. The legacy "
        "256-color state differential and shared runtime suite also passed. This verifies ELEMENTS.PAS:1017 "
        "for all input color bytes, while AC002 remains partial and AC005 remains pending."
    ),
}

OOP_PLACE_TILE_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_place_tile",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_damage_tile",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_place_tile_cell.c::capture_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/OOPCLL.PAS",
        "tools/pascal-compat/compare-oop-place-tile-cells.js",
        "tools/pascal-compat/verify.ps1 -OopPlaceTileOnly",
        "tools/runtime-compat/oop_place_tile_cell.c",
    ],
    "oracle_output": "tools/pascal-compat/oracle-outputs/OOPCLL.OUT",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-oop-place-tile-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions each compiled and ran OOPCLL.PAS, repeated the pinned 8620-byte "
        "oracle byte-for-byte (SHA-256 53F282A15C57FFAFE8F249A7C97F3835625216C69EAAA9C149121C2F741161D4), "
        "and the existing state probe still matched 261/261 routes and 2088/2088 fields. One D/DP comparison "
        "matched 261/261 cell routes, 518 ordered writes and 2855/2855 route/header/cell values: changed tiles "
        "draw the cleared old tile before the placed tile (two writes), same-element placement redraws once, and "
        "the protected player tile emits no write. The complete focused runtime suite passed. This verifies "
        "GAME.PAS:1220 for its no-stat branch and OOP.PAS:438 for the existing placement routes; E2-08-AC002 "
        "remains partial and AC005 remains pending, "
        "with no integrated replay or blocker-closure credit."
    ),
}

OOP_CHAR_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_object_draw",
        "tools/runtime-compat/oop_place_tile_cell.c::capture_oop_char_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/OOPCHAR.PAS",
        "tools/pascal-compat/OOPCHARC.PAS",
        "tools/pascal-compat/compare-oop-char.js",
        "tools/pascal-compat/compare-oop-char-cells.js",
        "tools/pascal-compat/verify.ps1 -OopCharCellOnly",
        "tools/runtime-compat/oop_place_tile_cell.c",
    ],
    "oracle_output": "tools/pascal-compat/oracle-outputs/OOPCHARC.OUT",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-oop-char-cell-writes.md",
    "verification_result": (
        "Two fresh DOSBox-X runs of the Turbo Pascal 5.5-compiled OOPCHARC.PAS probe repeated the pinned "
        "93-byte capture byte-for-byte (SHA-256 8dd9b0a5befc7e14db869e4b556ab7a0fa320e54f9fd9f366d970e79ed5bddff). "
        "The direct Pascal/production comparison matched 8/8 #CHAR routes, 24/24 route/header fields, "
        "12/12 ordered cell fields, and all 3 one-byte lengths: only values 1, 127, and 255 redraw Object "
        "tile (10,10) at screen (9,9), attribute $0F, with the selected CP437 byte; the five other values "
        "emit no cell write. The full focused runtime suite passed. This verifies OOP.PAS:785 for these "
        "existing boundary cases; AC002 remains partial, AC005 pending, with no integrated-fixture or "
        "blocker-closure credit."
    ),
}

BOMB_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/BOMBPRB.PAS",
        "tools/pascal-compat/compare-bomb-touch.js",
        "tools/pascal-compat/verify.ps1 -BombTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-bomb-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-bomb-touch-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeat the complete BOMB.OUT capture byte-for-byte. One current "
        "D/DP comparison matches the three existing activation/push/blocked state routes (84/84 fields) and "
        "the bomb activation BoardDrawTile output (5/5 event fields, one ordered write at screen coordinate "
        "(9,9), attribute $28, CP437 bomb glyph). The focused runtime suite and BombTick comparison pass. "
        "This verifies ELEMENTS.PAS:587 for the activation route only; AC002 remains partial, AC005 remains "
        "pending, and no integrated replay or blocker closure credit is claimed."
    ),
}

BOMB_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/BOMBPRB.PAS",
        "tools/pascal-compat/compare-bomb-tick.js",
        "tools/pascal-compat/verify.ps1 -BombTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-bomb-tick-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-bomb-tick-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeat the complete BOMB.OUT capture byte-for-byte. One current "
        "D/DP comparison matches six BombTick cases across 138/138 existing state fields plus one fuse-4 "
        "BoardDrawTile write (5/5 event fields, 143/143 fields total) at screen coordinate (9,9), attribute "
        "$28, CP437 character $33. The focused runtime suite and BombTouch comparison pass. This verifies "
        "ELEMENTS.PAS:562 for the fuse-4 decrement route only; AC002 remains partial, AC005 remains pending, "
        "and no integrated replay or blocker closure credit is claimed."
    ),
}

SLIME_TOUCH_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_slime_touch",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_damage_stat",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_stat_remove",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/DAMAGE.PAS",
        "tools/pascal-compat/compare-slime-touch.js",
        "tools/pascal-compat/verify.ps1 -DamagingTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-slime-touch-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-slime-touch-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeat the complete DAMAGE.OUT capture byte-for-byte. One current "
        "D/DP comparison matches the existing SlimeTouch state route (19/19 fields) and both ordered writes "
        "(9/9 event fields, 28/28 total): RemoveStat restores the underlying empty tile before the explicit "
        "ElementSlimeTouch Breakable redraw at ELEMENTS.PAS:776. The focused runtime suite, ElementDamagingTouch, "
        "and six DamageStat sound routes pass. AC002 remains partial, AC005 remains pending, and no integrated "
        "replay or blocker closure credit is claimed."
    ),
}

DAMAGE_STAT_REENTER_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_damage_stat",
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_draw_player_surroundings",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/DAMAGE.PAS",
        "tools/pascal-compat/compare-damage-reenter-cell.js",
        "tools/pascal-compat/verify.ps1 -DamagingTouchOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-damage-reenter-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-damage-reenter-cell-writes.md",
    "verification_result": (
        "Two fresh TP 5.5/DOSBox-X sessions repeat the pinned 49-byte DAMAGEC.OUT capture byte-for-byte. "
        "The current direct D/DP comparison matches both ordered writes at screen (29,11), attribute $0F, "
        "CP437 space $20 (10/10 event fields): DamageStat's direct redraw at GAME.PAS:1184 is followed "
        "by DrawPlayerSurroundings' redraw of the old player cell. The existing six DamageStat state/sound "
        "routes and shared runtime suite pass. AC002 remains partial, AC005 remains pending; no integrated "
        "replay or blocker closure is claimed."
    ),
}


PLAYER_TICK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_player_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/oop_movement.c::run_element_draw_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/DRAWPRB.PAS",
        "tools/pascal-compat/compare-element-draw.js",
        "tools/pascal-compat/verify.ps1 -ElementDrawOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": (
        "build/pascal-compat-element-draw/DRAWPRB.OUT; 3661 bytes; SHA-256 "
        "4fcc13da1b6b8aaa8adacd4a908631507bdd05066b57531dbf067d261b26066a; generated, not committed"
    ),
    "evidence": [
        "tools/compatibility/evidence/2026-12-10-e2-08-player-tick-cell-callsite-cross-reference.md",
        "tools/compatibility/evidence/2026-11-28-e2-08-player-tick-draw.md",
    ],
    "verification_result": (
        "Two fresh current-source ElementDrawOnly runs produced byte-identical 3661-byte Pascal captures; "
        "the production element-draw differential and shared runtime suite passed in both runs. The frozen "
        "AC004 probe covers 18 original Player tick routes, including all 14 energized CurrentTick residues, "
        "energizer expiry duplicate redraws, both normal-reset predicates, and stable no-redraw; its recorded "
        "direct D/DP result is 144/144 Player state/write fields. This maps only ELEMENTS.PAS:1333, :1337, "
        "and :1477 to direct D/DP evidence. No integrated fixture credit or acceptance-status change; AC002 "
        "remains partial and AC005 remains pending."
    ),
}


PAUSED_PLAYER_FALLBACK_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_tick",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_draw_player_surroundings",
        "tools/runtime-compat/oop_movement.c::check_paused_missing_player_cell_writes",
        "tools/runtime-compat/oop_movement.c::test_video_write",
    ],
    "test_fixture": [
        "tools/pascal-compat/PAUSECE.PAS",
        "tools/pascal-compat/compare-player-tick.js",
        "tools/pascal-compat/verify.ps1 -PausePlayerCellOnly",
        "tools/runtime-compat/oop_movement.c",
    ],
    "oracle_output": "tools/compatibility/evidence/2026-12-10-e2-08-paused-player-cell-events.out",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-paused-player-cell-writes.md",
    "verification_result": (
        "Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 82-byte PAUSECE.OUT captures. "
        "One direct production comparison matched all 7 ordered cell writes and 28/28 event fields, with no "
        "overflow; the host runtime compatibility suite passed. The controlled rightward resume path includes "
        "the paused blink-off draw at GAME.PAS:1530, old-cell and Player draws at :1551/:1556, and four "
        "surroundings redraw writes. This verifies these three source call sites for this route only; AC002 "
        "remains partial and AC005 remains pending, with no integrated replay or blocker closure credit."
    ),
}


GAME_DEBUG_PROMPT_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_game_debug_command",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_damage_tile",
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/world_reload.c::run_game_debug_cell_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/DEBUGCE.PAS::GameDebugPrompt ZAP cell capture",
        "tools/pascal-compat/compare-game-debug-cells.js",
        "tools/pascal-compat/verify.ps1 -DebugPromptOnly",
        "tools/runtime-compat/world_reload.c",
    ],
    "oracle_output": "tools/pascal-compat/oracle-outputs/DEBUGCE.OUT",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-game-debug-zap-cell-writes.md",
    "verification_result": (
        "Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 106-byte raw captures; "
        "the normalized 105-byte output is pinned. A direct production comparison matched all 8 ordered "
        "cell events and 32/32 coordinate, attribute, and CP437 fields. The eight events include the "
        "BoardDamageTile redraw followed by the explicit BoardDrawTile redraw for each of four neighbors. "
        "The shared runtime suite passed. This verifies the GAME.PAS:1401 callsite for this controlled "
        "ZAP route only. AC002 remains partial; this focused probe adds no integrated-fixture or clean-suite credit."
    ),
}


POPUP_PROMPT_CELL_DIRECT_VERIFICATION = {
    "evidence_class": "D+DP",
    "production_implementation": [
        "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_draw_tile",
        "tools/runtime-compat/world_reload.c::run_popup_prompt_cell_capture_checks",
    ],
    "test_fixture": [
        "tools/pascal-compat/POPCEL.PAS::PopupPromptString restore cell capture",
        "tools/pascal-compat/compare-popup-prompt-cells.js",
        "tools/pascal-compat/verify.ps1 -DebugPromptOnly",
        "tools/runtime-compat/world_reload.c",
    ],
    "oracle_output": "tools/pascal-compat/oracle-outputs/POPCEL.OUT",
    "evidence": "tools/compatibility/evidence/2026-12-10-e2-08-popup-prompt-cell-writes.md",
    "verification_result": (
        "Two fresh Turbo Pascal 5.5/DOSBox-X sessions produced byte-identical 7,696-byte raw captures; "
        "the normalized 7,695-byte output is pinned. Direct production comparison matched all 306 ordered "
        "restored BoardDrawTile events and 1,224 coordinate/attribute/CP437 fields. This verifies the "
        "GAME.PAS:1070 restoration callsite for this controlled PopupPromptString route. Together with "
        "the frozen inventory's 79 other D/DP cell rows, 184 source-classified presentation-only rows, "
        "and 42/42 directly compared sound producers, this accounts for every AC005 cell/sound source row. "
        "AC002 remains partial; no integrated fixture or clean-suite credit is claimed."
    ),
}


DRAW_SITE_VERIFICATION = {
    ("ELEMENTS.PAS", 888): ELEMENT_MOVE_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 890): ELEMENT_MOVE_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 747): SLIME_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 762): SLIME_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1105): DOOR_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1017): SCROLL_TICK_CELL_DIRECT_VERIFICATION,
    ("OOP.PAS", 438): OOP_PLACE_TILE_CELL_DIRECT_VERIFICATION,
    ("OOP.PAS", 785): OOP_CHAR_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1220): OOP_PLACE_TILE_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 656): TRANSPORTER_TICK_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 923): ADD_REMOVE_STAT_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 947): ADD_REMOVE_STAT_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1002): BOARD_PREPARE_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1171): TORCH_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1186): TERRAIN_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1196): TERRAIN_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 587): BOMB_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 562): BOMB_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 776): SLIME_TOUCH_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1184): DAMAGE_STAT_REENTER_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1530): PAUSED_PLAYER_FALLBACK_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1551): PAUSED_PLAYER_FALLBACK_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1556): PAUSED_PLAYER_FALLBACK_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1401): GAME_DEBUG_PROMPT_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1070): POPUP_PROMPT_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1333): PLAYER_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1337): PLAYER_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1477): PLAYER_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 713): ENERGIZER_TOUCH_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 697): STAR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 420): SPINNING_GUN_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 494): CONVEYOR_TICK_NESTED_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 498): CONVEYOR_TICK_NESTED_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1034): MOVE_STAT_PLAYER_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1035): MOVE_STAT_PLAYER_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 1045): MOVE_STAT_PLAYER_CELL_DIRECT_VERIFICATION,
    ("GAME.PAS", 406): BOARD_BORDER_DIRECT_VERIFICATION,
    ("GAME.PAS", 407): BOARD_BORDER_DIRECT_VERIFICATION,
    ("GAME.PAS", 411): BOARD_BORDER_DIRECT_VERIFICATION,
    ("GAME.PAS", 412): BOARD_BORDER_DIRECT_VERIFICATION,
    ("GAME.PAS", 379): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 382): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 384): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 388): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 390): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 392): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("GAME.PAS", 396): BOARD_DRAW_TILE_LEAF_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1291): DRAW_SURROUNDINGS_RNG_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1298): DRAW_SURROUNDINGS_RNG_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 524): CONVEYOR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 541): CONVEYOR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 260): CENTIPEDE_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 825): BLINK_WALL_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 861): BLINK_WALL_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 970): DUPLICATOR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 988): DUPLICATOR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 993): DUPLICATOR_TICK_CELL_DIRECT_VERIFICATION,
    ("ELEMENTS.PAS", 1003): DUPLICATOR_TICK_CELL_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 155): TEXT_WINDOW_APPEND_LINE_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 157): TEXT_WINDOW_APPEND_LINE_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 160): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 169): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 192): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 193): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 195): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 196): TEXT_WINDOW_LINE_BRANCH_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 185): TEXT_WINDOW_APPEND_LINE_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 190): TEXT_WINDOW_APPEND_LINE_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 104): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 105): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 117): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 118): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 119): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 120): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 124): TEXT_WINDOW_OPEN_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 136): TEXT_WINDOW_CLOSE_DIRECT_VERIFICATION,
    ("TXTWIND.PAS", 137): TEXT_WINDOW_CLOSE_DIRECT_VERIFICATION,
}


def collect_callsites() -> tuple[list[dict], dict[str, str]]:
    sites = []
    source_hashes = {}
    declarations = re.compile(r"^\s*(?:procedure|function)\s+([A-Za-z0-9_]+)", re.IGNORECASE)
    for module in SOURCE_MODULES:
        path = PAS / module
        source = path.read_text(encoding="cp437")
        source_hashes[f"third_party/reconstruction-of-zzt/SRC/{module}"] = hashlib.sha256(path.read_bytes()).hexdigest()
        routine = ""
        for line_number, line in enumerate(source.splitlines(), 1):
            match = declarations.match(line)
            if match:
                routine = match.group(1)
            stripped = line.lstrip()
            if stripped.startswith(("//", "{", "(*")):
                continue
            for call_name, prefix in CALL_NAMES.items():
                invocation = re.compile(r"\b" + call_name + r"\s*\(", re.IGNORECASE)
                if not invocation.search(line):
                    continue
                if re.match(r"^\s*(?:procedure|function)\s+" + call_name + r"\b", line, re.IGNORECASE):
                    continue
                key = (module, routine)
                if call_name == "VideoWriteText":
                    effective_routine = ROUTINE_OVERRIDES.get((module, line_number), routine)
                    key = (module, effective_routine)
                    group_id = VIDEO_GROUPS.get(key)
                else:
                    effective_routine = routine
                    group_id = DRAW_GROUPS.get(key, "shared_board_draw_calls")
                if group_id is None:
                    raise ValueError(f"Unmapped {call_name} call: {module}:{line_number} in {routine}")
                record = GROUPS[group_id]
                acceptance_ids = ["E2-08-AC005"]
                if record["scope"] == "shared_engine_output" or record["scope"] in ("pending_gameplay_output", "pending_text_window_output"):
                    acceptance_ids.insert(0, "E2-08-AC002")
                site = {
                    "id": f"E2-08-{prefix}-{module[:-4]}-{line_number:04d}",
                    "source_kind": call_name,
                    "source_location": f"third_party/reconstruction-of-zzt/SRC/{module}:{line_number}",
                    "routine": effective_routine,
                    "source_text": line.strip(),
                    "acceptance_case_ids": acceptance_ids,
                    "evidence_group": group_id,
                    "scope": record["scope"],
                    "evidence_class": record["evidence_class"],
                    "status": record["status"],
                }
                direct_verification = DRAW_SITE_VERIFICATION.get((module, line_number))
                if direct_verification:
                    site["evidence_class"] = direct_verification["evidence_class"]
                    site["status"] = "verified"
                    site["direct_verification"] = direct_verification
                sites.append(site)
    return sites, source_hashes


def build_inventory() -> dict:
    sites, source_hashes = collect_callsites()
    status_counts = Counter(site["status"] for site in sites)
    kind_counts = Counter(site["source_kind"] for site in sites)
    sound_inventory = json.loads((ROOT / "tools/compatibility/e2_08_sound_producer_inventory.json").read_text(encoding="utf-8"))
    sound_summary = sound_inventory.get("summary", {})
    sound_sites = sound_inventory.get("callsites", [])
    sound_verified_direct = sum(
        site.get("status") == "verified"
        and "D" in site.get("evidence_class", "").split("+")
        and "DP" in site.get("evidence_class", "").split("+")
        for site in sound_sites
    )
    sound_pending = sum(site.get("status") == "pending" for site in sound_sites)
    if len(sound_sites) != sound_summary.get("source_callsites_total"):
        raise ValueError("Sound producer rows do not match the frozen source-call denominator")
    if sound_verified_direct != sound_summary.get("all_source_callsites_verified_D_DP"):
        raise ValueError("Sound producer D/DP rows do not match the sound inventory summary")
    if sound_pending != sound_summary.get("pending_callsites"):
        raise ValueError("Sound producer pending rows do not match the sound inventory summary")
    cell_scope_complete = status_counts["pending"] == 0 and status_counts["partial"] == 0
    sound_scope_complete = bool(sound_sites) and sound_pending == 0 and sound_verified_direct == len(sound_sites)
    return {
        "schema_version": 1,
        "inventory_id": "E2-08-CELL-PRODUCER-CALLSITES-V1",
        "frozen_date": "2026-12-10",
        "acceptance_scope": "Existing E2-08-AC002/AC005 source-output requirements; subordinate call-site inventory only, with no added acceptance cases.",
        "reference_source_revision": "tools/compatibility/reference_source_hashes.sha256",
        "source_hashes": source_hashes,
        "summary": {
            "source_callsites_total": len(sites),
            "board_draw_tile_callsites": kind_counts["BoardDrawTile"],
            "video_write_text_callsites": kind_counts["VideoWriteText"],
            "verified_direct_D_DP": status_counts["verified"],
            "partial_direct_evidence": status_counts["partial"],
            "presentation_only_S": status_counts["presentation_only"],
            "pending": status_counts["pending"],
            "AC005_cell_scope_complete": cell_scope_complete,
            "AC005_sound_scope_complete": sound_scope_complete,
            "AC005_sound_source_callsites_total": len(sound_sites),
            "AC005_sound_verified_direct_D_DP": sound_verified_direct,
            "AC005_sound_pending": sound_pending,
            "AC005_complete": cell_scope_complete and sound_scope_complete,
        },
        "groups": GROUPS,
        "callsites": sites,
        "limitations": [
            "Source-derived presentation classifications are S evidence, not direct compiled-Pascal output or D/DP results.",
            "Partial rows reference existing D/DP probes but do not claim exhaustive caller or branch coverage.",
            "Partial source rows remain explicit even when related leaf behavior is tested; AC002 remains open while any in-scope caller branch row is partial.",
            "AC005 closes only when every frozen cell row is direct D/DP or S presentation-only and the sound inventory reports all source producers directly compared.",
            "This inventory counts both BoardDrawTile requests and direct VideoWriteText leaves as separate source layers; its call-site counts are not test-run counts and are not added to D/DP totals.",
        ],
    }


def audit(inventory: dict) -> None:
    errors = []

    def base_artifact_path(value: str) -> str:
        value = re.sub(r"\s*\(.*$", "", value)
        value = value.split("::", 1)[0]
        value = re.sub(r":\d+$", "", value)
        return value

    for group_id, record in inventory["groups"].items():
        for relative in record["test_fixture"] + record["evidence"]:
            if not (ROOT / base_artifact_path(relative)).exists():
                errors.append(f"missing {group_id} artifact: {relative}")
        for relative in record["oracle_output"] or []:
            if not (ROOT / base_artifact_path(relative)).exists():
                errors.append(f"missing {group_id} oracle output: {relative}")
        for implementation in record["production_implementation"]:
            if not implementation.startswith("third_party/libzoo/") or "::" not in implementation:
                continue
            source_path, symbol = implementation.split("::", 1)
            source_file = ROOT / source_path
            if not source_file.exists() or symbol not in source_file.read_text(encoding="utf-8"):
                errors.append(f"production symbol not found: {implementation}")
    pinned_hashes = {}
    for line in (ROOT / "tools/compatibility/reference_source_hashes.sha256").read_text(encoding="utf-8").splitlines():
        digest, relative = line.split("  ", 1)
        pinned_hashes[relative] = digest
    for relative, digest in inventory["source_hashes"].items():
        if pinned_hashes.get(relative) != digest:
            errors.append(f"reference source hash mismatch: {relative}")
    if inventory["summary"]["source_callsites_total"] != 264:
        errors.append(f"expected 264 source cell-output call sites; found {inventory['summary']['source_callsites_total']}")
    if inventory["summary"]["board_draw_tile_callsites"] != 58:
        errors.append("BoardDrawTile call-site count changed; review and freeze the new denominator")
    if inventory["summary"]["video_write_text_callsites"] != 206:
        errors.append("VideoWriteText call-site count changed; review and freeze the new denominator")
    if len({site["id"] for site in inventory["callsites"]}) != len(inventory["callsites"]):
        errors.append("duplicate stable cell-output call-site IDs")
    if inventory["summary"]["AC005_sound_source_callsites_total"] != 42:
        errors.append("expected 42 frozen sound producer call sites for AC005")
    unclassified = [site for site in inventory["callsites"] if site["evidence_group"] not in inventory["groups"]]
    if unclassified:
        errors.append(f"unclassified source call sites: {[site['id'] for site in unclassified]}")
    acceptance_path = ROOT / "tools/compatibility/acceptance_inventory.json"
    acceptance_inventory = json.loads(acceptance_path.read_text(encoding="utf-8"))
    ac005 = next((item for item in acceptance_inventory["acceptance_cases"] if item.get("id") == "E2-08-AC005"), None)
    expected_ac005_status = "complete" if inventory["summary"]["AC005_complete"] else "pending"
    if not ac005 or ac005.get("status") != expected_ac005_status:
        errors.append(f"AC005 status must be {expected_ac005_status} based on the frozen cell and sound inventories")
    if errors:
        raise ValueError("\n".join(errors))


def main() -> int:
    inventory = build_inventory()
    audit(inventory)
    output = json.dumps(inventory, indent=2, ensure_ascii=False) + "\n"
    if len(sys.argv) > 1 and sys.argv[1] == "--check":
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != output:
            print("Cell producer inventory is stale; run python tools/compatibility/build_cell_producer_inventory.py")
            return 1
        print(f"Cell producer inventory audit passed: 264 source locations (58 BoardDrawTile, 206 VideoWriteText); {inventory['summary']['verified_direct_D_DP']} directly verified, {inventory['summary']['partial_direct_evidence']} partial, {inventory['summary']['presentation_only_S']} presentation-only.")
        return 0
    OUT.write_text(output, encoding="utf-8")
    summary = inventory["summary"]
    print(f"Wrote {OUT.relative_to(ROOT)}: {summary['source_callsites_total']} call sites; {summary['verified_direct_D_DP']} verified, {summary['partial_direct_evidence']} partial, {summary['presentation_only_S']} source-classified presentation, {summary['pending']} pending.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
