#!/usr/bin/env python3
"""Build and audit the frozen E2-08 SoundQueue call-site inventory."""

from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "tools/compatibility/e2_08_sound_producer_inventory.json"
PAS = ROOT / "third_party/reconstruction-of-zzt/SRC"


def evidence_group(group_id, producer, implementation, fixture, oracle, evidence,
                   result, status="verified", evidence_class="D+DP"):
    return {
        "id": group_id,
        "producer": producer,
        "production_implementation": implementation,
        "test_fixture": fixture,
        "oracle_output": oracle,
        "evidence": evidence,
        "evidence_class": evidence_class,
        "status": status,
        "verification_result": result,
    }


GROUPS = {
    "pause_on_error": evidence_group(
        "E2-08-SG-PAUSE-ON-ERROR", "Editor saved-world refusal cue",
        ["third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_parse_n", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PAUSERR.PAS", "tools/pascal-compat/compare-pause-on-error.js", "tools/runtime-compat/sound_tick.c::run_pause_on_error_sound_capture_checks", "third_party/reconstruction-of-zzt/SRC/EDITOR.PAS:746"],
        ["tools/pascal-compat/oracle-outputs/PAUSERR.OUT"],
        ["tools/compatibility/evidence/2026-12-10-e2-08-pause-on-error-sound.md"],
        "The unchanged direct Pascal PauseOnError callsite captures the cue at priority 1 with its 18 parsed bytes. After an explicit SoundUninstall timer-vector intervention to prevent its real two-second delay from consuming the queue, two fresh DOSBox-X captures repeat byte-identically. The shared production SoundParse+SoundQueue operation matches all eight queue fields and all 18 bytes (26/26). This verifies the sound producer effect; editor refusal UI and delay flow are not claimed.",
    ),
    "damage_stat": evidence_group(
        "E2-08-SG-DAMAGE-STAT", "GAME.PAS::DamageStat",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_damage_stat", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DAMAGE.PAS", "tools/pascal-compat/compare-player-damage-sound.js", "tools/runtime-compat/oop_movement.c::run_player_damage_sound_capture_checks"],
        ["build/pascal-compat-damaging-touch/DAMAGE.OUT (hash and normalization recorded in evidence)"],
        ["tools/compatibility/evidence/2026-12-01-e2-08-damage-stat-sound.md"],
        "6/6 player/non-player routes and 139/139 fields matched; all five DamageStat SoundQueue branches are represented.",
    ),
    "board_attack": evidence_group(
        "E2-08-SG-BOARD-ATTACK", "GAME.PAS::BoardAttack",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_attack_tile", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/BEARPROBE.PAS", "tools/pascal-compat/compare-bear-tick.js", "tools/runtime-compat/oop_movement.c::run_bear_tick_capture_checks"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-board-attack-current.out"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-board-attack-current-routine-mappings.md"],
        "The selected Breakable attack reaches the priority-2 attack cue after DamageStat; 6/6 Bear routes and 86/86 captured integers matched, including final sound priority/state.",
    ),
    "board_shoot": evidence_group(
        "E2-08-SG-BOARD-SHOOT", "GAME.PAS::BoardShoot",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_shoot", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/OOPBUL.PAS", "tools/pascal-compat/compare-oop-shoot-projectile.js", "tools/runtime-compat/board_shoot.c::run_oop_shoot_board_checks"],
        ["tools/compatibility/evidence/2026-12-01-e2-05-oop-shoot-projectile.out"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-board-shoot-current-routine-mapping.md", "tools/compatibility/evidence/2026-12-01-e2-05-oop-shoot-projectile.md"],
        "4/4 Empty, Water, Solid, and Breakable cases and 248/248 fields matched, including the Breakable sound cue and blocked/success queue outcomes.",
    ),
    "passage_teleport": evidence_group(
        "E2-08-SG-PASSAGE-TELEPORT", "GAME.PAS::BoardPassageTeleport",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_passage_teleport", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PASSAGE.PAS", "tools/pascal-compat/compare-passage-touch.js", "tools/runtime-compat/oop_movement.c::run_passage_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-board-passage-teleport.out"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-board-passage-teleport-current-routine-mapping.md"],
        "1/1 selected last-matching-passage route and 47/47 fields matched, including all 30 transition sound bytes.",
    ),
    "game_debug_prompt": evidence_group(
        "E2-08-SG-GAME-DEBUG-PROMPT", "GAME.PAS::GameDebugPrompt",
        ["third_party/libzoo/src/libzoo/zoo_game.c::zoo_game_debug_command", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DEBUGPR.PAS", "tools/pascal-compat/compare-game-debug-prompt.js", "tools/runtime-compat/oop_movement.c::run_game_debug_prompt_checks"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-game-debug-prompt.json (oracle output metadata)"],
        ["tools/compatibility/evidence/2026-12-09-e2-03-game-debug-prompt.md"],
        "16 controlled commands and 4,000 captured state fields matched; the original routine queues its common priority-10 cue after each command.",
    ),
    "bullet_tick": evidence_group(
        "E2-08-SG-BULLET-TICK", "ELEMENTS.PAS::ElementBulletTick",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bullet_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/BULLETPR.PAS", "tools/pascal-compat/compare-bullet-sound.js", "tools/runtime-compat/oop_movement.c::run_bullet_tick_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-bullet-tick-sound.out"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-bullet-tick-sound.md"],
        "6/6 bullet paths and 132/132 state/sound fields matched, including all three ricochet cues.",
    ),
    "bomb_tick": evidence_group(
        "E2-08-SG-BOMB-TICK", "ELEMENTS.PAS::ElementBombTick",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/BOMBPRB.PAS", "tools/pascal-compat/compare-bomb-tick.js", "tools/runtime-compat/oop_movement.c::run_bomb_tick_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-bomb-tick-sound.out"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-bomb-tick-sound.md"],
        "6/6 idle, odd/even countdown, warning melody, detonation, and byte-wrap routes matched 138/138 fields.",
    ),
    "bomb_touch": evidence_group(
        "E2-08-SG-BOMB-TOUCH", "ELEMENTS.PAS::ElementBombTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_bomb_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/BOMBPRB.PAS", "tools/pascal-compat/compare-bomb-touch.js", "tools/runtime-compat/oop_movement.c::run_bomb_touch_capture_checks"],
        ["build/pascal-compat-bomb-touch/BOMB.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-bomb-touch-producer.md"],
        "The activation producer route matched 1/1 case and 22/22 state/sound fields; push and blocked outcomes are separately source-reviewed.",
    ),
    "transporter_move": evidence_group(
        "E2-08-SG-TRANSPORTER-MOVE", "ELEMENTS.PAS::ElementTransporterMove",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_transporter_move", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TRANSPRT.PAS", "tools/pascal-compat/compare-transporter-touch.js", "tools/runtime-compat/transporter.c"],
        ["build/pascal-compat-transporter-touch/TRANSPRT.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-transporter-touch-direct-differential.md", "tools/compatibility/evidence/2026-11-30-e2-04-transporter-same-direction.md"],
        "5/5 routes and 62/62 printed player, delta, priority, length, and sound-byte fields matched.",
    ),
    "energizer_touch": evidence_group(
        "E2-08-SG-ENERGIZER-TOUCH", "ELEMENTS.PAS::ElementEnergizerTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_energizer_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/ENERGYPR.PAS", "tools/pascal-compat/compare-energizer-touch.js", "tools/runtime-compat/oop_movement.c::run_energizer_touch_capture_checks"],
        ["build/pascal-compat-energizer-touch/ENERGY.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-energizer-touch-producer.md", "tools/compatibility/evidence/2026-11-29-e2-04-energizer-broadcast.md"],
        "3/3 first, repeat, and broadcast routes and 484/484 captured fields matched, including the 112-byte queues.",
    ),
    "slime_touch": evidence_group(
        "E2-08-SG-SLIME-TOUCH", "ELEMENTS.PAS::ElementSlimeTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_slime_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DAMAGE.PAS", "tools/pascal-compat/compare-slime-touch.js", "tools/runtime-compat/oop_movement.c::run_slime_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-damaging-touch-differential.md (DAMAGE.OUT route)"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-slime-touch-differential.md"],
        "1/1 direct Slime-touch route and 19/19 fields matched, including priority interaction and all active queue bytes.",
    ),
    "duplicator_tick": evidence_group(
        "E2-08-SG-DUPLICATOR-TICK", "ELEMENTS.PAS::ElementDuplicatorTick",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_duplicator_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PUSHDUP.PAS", "tools/pascal-compat/compare-pusher-duplicator-tick.js", "tools/runtime-compat/oop_movement.c::capture_push_tick_state"],
        ["tools/compatibility/evidence/PUSHDUP-TICK.EXPECTED"],
        ["tools/compatibility/evidence/2026-12-01-e2-08-pusher-duplicator-sound-complete.md"],
        "The existing eight Duplicator routes are part of 12/12 Pusher/Duplicator cases; full queue capture matched 828/828 fields and 60 active bytes.",
    ),
    "scroll_touch": evidence_group(
        "E2-08-SG-SCROLL-TOUCH", "ELEMENTS.PAS::ElementScrollTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_scroll_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue", "third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute"],
        ["tools/pascal-compat/SCROLLTH.PAS", "tools/pascal-compat/compare-scroll-touch.js", "tools/runtime-compat/oop_movement.c::run_scroll_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-12-02-e2-08-scroll-touch-sound.out"],
        ["tools/compatibility/evidence/2026-12-02-e2-08-scroll-touch-sound.md"],
        "2/2 default-title and @Scroll routes matched 522/522 queue fields and 40/40 active bytes.",
    ),
    "key_touch": evidence_group(
        "E2-08-SG-KEY-TOUCH", "ELEMENTS.PAS::ElementKeyTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_key_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DOORPRB.PAS", "tools/pascal-compat/compare-key-touch-message.js", "tools/runtime-compat/oop_movement.c::run_key_touch_message_capture_checks"],
        ["tools/compatibility/evidence/2026-12-01-e2-08-key-touch-sound.out"],
        ["tools/compatibility/evidence/2026-12-01-e2-08-key-touch-sound.md"],
        "16/16 first/duplicate routes across all eight key indices matched 1,408/1,408 state, message, and sound fields.",
    ),
    "ammo_gem_touch": evidence_group(
        "E2-08-SG-AMMO-GEM-TOUCH", "ELEMENTS.PAS::ElementAmmoTouch / ElementGemTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_ammo_touch", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_gem_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/ITEMDIF.PAS", "tools/pascal-compat/ITEMMSG.PAS", "tools/pascal-compat/compare-item-touch.js", "tools/runtime-compat/oop_movement.c::run_item_touch_capture_checks"],
        ["build/pascal-compat-item-touch/ITEMDIF.OUT and ITEMMSG.OUT (hashes recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-ammo-gem-touch.md", "tools/compatibility/evidence/2026-11-25-e2-10-combat-keys-pickups.md"],
        "8/8 ordinary, signed-wrap, first-message, and repeated pickup routes matched 288/288 direct fields; E2-10-F03 also compares their ordered gameplay events.",
    ),
    "door_touch": evidence_group(
        "E2-08-SG-DOOR-TOUCH", "ELEMENTS.PAS::ElementDoorTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_door_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DOORPRB.PAS", "tools/pascal-compat/compare-door-sound.js", "tools/runtime-compat/oop_movement.c::run_door_sound_capture_checks"],
        ["build/pascal-compat-door-sound/DOORPRB.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-door-touch-sound.md"],
        "17/17 Black-key alias and colored locked/open routes matched 272/272 sound priority/length/byte fields.",
    ),
    "pushable_touch": evidence_group(
        "E2-08-SG-PUSHABLE-TOUCH", "ELEMENTS.PAS::ElementPushableTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_pushable_touch", "third_party/libzoo/src/libzoo/zoo_elements.c::zoo_element_push", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PUSHTCH.PAS", "tools/pascal-compat/compare-pushable-touch.js", "tools/runtime-compat/oop_movement.c::run_pushable_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-12-05-e2-04-pushable-breakable-target.out"],
        ["tools/compatibility/evidence/2026-11-29-e2-04-pushable-touch-direct-differential.md", "tools/compatibility/evidence/2026-12-05-e2-04-pushable-breakable-target.md"],
        "The 16-route current direct matrix matched 1,008/1,008 fields, including push and transporter sound queues.",
    ),
    "pusher_tick": evidence_group(
        "E2-08-SG-PUSHER-TICK", "ELEMENTS.PAS::ElementPusherTick",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_pusher_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PUSHDUP.PAS", "tools/pascal-compat/compare-pusher-duplicator-tick.js", "tools/runtime-compat/oop_movement.c::capture_push_tick_state"],
        ["tools/compatibility/evidence/PUSHDUP-TICK.EXPECTED"],
        ["tools/compatibility/evidence/2026-12-01-e2-08-pusher-duplicator-sound-complete.md"],
        "The four Pusher routes are part of 12/12 Pusher/Duplicator cases; full queue capture matched 828/828 fields and 60 active bytes.",
    ),
    "torch_touch": evidence_group(
        "E2-08-SG-TORCH-TOUCH", "ELEMENTS.PAS::ElementTorchTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_torch_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TORCHPR.PAS", "tools/pascal-compat/compare-torch-touch.js", "tools/runtime-compat/oop_movement.c::run_torch_touch_capture_checks"],
        ["build/pascal-compat-torch-touch/TORCH.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-torch-touch-producer.md"],
        "2/2 first/repeat routes matched 35/35 sound/state fields, including signed counter wrap.",
    ),
    "invisible_touch": evidence_group(
        "E2-08-SG-INVISIBLE-TOUCH", "ELEMENTS.PAS::ElementInvisibleTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_invisible_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TERRAIN.PAS", "tools/pascal-compat/compare-terrain-touch.js", "tools/runtime-compat/oop_movement.c::run_terrain_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        "Two Invisible routes are among the six terrain cases; all six cases and 70/70 fields matched.",
    ),
    "forest_touch": evidence_group(
        "E2-08-SG-FOREST-TOUCH", "ELEMENTS.PAS::ElementForestTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_forest_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TERRAIN.PAS", "tools/pascal-compat/compare-terrain-touch.js", "tools/runtime-compat/oop_movement.c::run_terrain_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        "Both first-use/repeat Forest routes are among the six terrain cases; all six cases and 70/70 fields matched.",
    ),
    "water_touch": evidence_group(
        "E2-08-SG-WATER-TOUCH", "ELEMENTS.PAS::ElementWaterTouch",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_water_touch", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TERRAIN.PAS", "tools/pascal-compat/compare-terrain-touch.js", "tools/runtime-compat/oop_movement.c::run_terrain_touch_capture_checks"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-terrain-touch-producers.md"],
        "The Water no-op touch sound route is among the six terrain cases; all six cases and 70/70 fields matched.",
    ),
    "player_shoot": evidence_group(
        "E2-08-SG-PLAYER-SHOOT", "ELEMENTS.PAS::ElementPlayerTick successful-shot cue",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_player_tick", "third_party/libzoo/src/libzoo/zoo_game.c::zoo_board_shoot", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/PLAYERST.PAS", "tools/pascal-compat/compare-player-tick.js", "tools/runtime-compat/oop_movement.c::run_player_tick_capture_checks"],
        ["build/pascal-compat-verification/PLAYERST.OUT (oracle hash recorded in latest_verification.json)"],
        ["tools/pascal-compat/PLAYERST.PAS", "tools/pascal-compat/compare-player-tick.js", "tools/compatibility/evidence/2026-12-09-e2-08-player-tick-sound.md"],
        "Existing PLAYERST direct/production comparison covers successful shot queues for held-direction and space-key routes, plus blocked/limit/no-direction cases.",
    ),
    "player_tick_cues": evidence_group(
        "E2-08-SG-PLAYER-TICK-CUES", "ELEMENTS.PAS::ElementPlayerTick torch expiry and Energizer warning",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_player_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/DRAWPRB.PAS::CapturePlayerSoundTick", "tools/pascal-compat/compare-element-draw.js", "tools/runtime-compat/oop_movement.c::run_element_draw_capture_checks"],
        ["tools/compatibility/evidence/2026-12-09-e2-08-player-tick-sound.out"],
        ["tools/compatibility/evidence/2026-12-09-e2-08-player-tick-sound.md"],
        "2/2 routes and 48/48 normalized state/sound fields matched in two fresh direct comparisons.",
    ),
    "player_time_limit": evidence_group(
        "E2-08-SG-PLAYER-TIME-LIMIT", "ELEMENTS.PAS::ElementPlayerTick time-limit warning",
        ["third_party/libzoo/src/libzoo/zoo_elements.c::zoo_e_player_tick", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/TIMLIM.PAS", "tools/pascal-compat/compare-player-tick.js::compareTimedBoardProbe", "tools/runtime-compat/oop_movement.c::run_player_time_limit_checks"],
        ["build/pascal-compat-verification/TIMLIM.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-28-e2-07-sound-timer-state.md"],
        "16/16 timed-board checkpoints and 1,584/1,584 fields matched, including exact warning cue and adjacent timer/damage boundaries.",
    ),
    "oop_error": evidence_group(
        "E2-08-SG-OOP-ERROR", "OOP.PAS::OopError",
        ["third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_error", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/OOPERR.PAS", "tools/pascal-compat/compare-oop-errors.js", "tools/runtime-compat/oop_errors.c"],
        ["tools/compatibility/evidence/2026-11-30-e2-05-oop-errors.out"],
        ["tools/compatibility/evidence/2026-11-30-e2-05-oop-errors-differential.md"],
        "All nine OopError call sites and 144/144 stable message, cursor, timer, and sound fields matched.",
    ),
    "oop_shoot": evidence_group(
        "E2-08-SG-OOP-SHOOT", "OOP.PAS::OopExecute #SHOOT",
        ["third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/OOPSHOOT.PAS", "tools/pascal-compat/compare-oop-shoot.js", "tools/runtime-compat/oop_label.c::run_oop_shoot_sound_checks"],
        ["build/pascal-compat-sound-shoot/OOPSHOT.OUT (hash recorded in evidence)"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-oop-shoot-producer.md", "tools/compatibility/evidence/2026-12-01-e2-05-oop-shoot-projectile.md"],
        "2/2 success/blocked producer cases and 24/24 queue/state fields matched; the real BoardShoot path is separately compared for four target classes.",
    ),
    "oop_play": evidence_group(
        "E2-08-SG-OOP-PLAY", "OOP.PAS::OopExecute #PLAY",
        ["third_party/libzoo/src/libzoo/zoo_oop.c::zoo_oop_execute", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_parse", "third_party/libzoo/src/libzoo/zoo_sound.c::zoo_sound_queue"],
        ["tools/pascal-compat/OOPPLAY.PAS", "tools/pascal-compat/compare-oop-play.js", "tools/runtime-compat/oop_label.c::run_oop_play_sound_checks"],
        ["build/pascal-compat-sound-play/OOPPLAY.OUT and tools/compatibility/evidence/2026-12-01-e2-08-oop-play-128-note-boundary.out"],
        ["tools/compatibility/evidence/2026-11-29-e2-08-oop-play-producer.md", "tools/compatibility/evidence/2026-12-01-e2-08-sound-parse-255-byte-overflow.md", "tools/compatibility/evidence/2026-12-01-e2-08-sound-parse-embedded-nul.md"],
        "6/6 producer routes and 337/337 queue/state fields matched at the parser boundary; grammar probes separately match 31/31 cases and 649/649 output bytes.",
    ),
}


ROUTINE_GROUP = {
    ("GAME.PAS", "PauseOnError"): "pause_on_error",
    ("GAME.PAS", "DamageStat"): "damage_stat",
    ("GAME.PAS", "BoardAttack"): "board_attack",
    ("GAME.PAS", "BoardShoot"): "board_shoot",
    ("GAME.PAS", "BoardPassageTeleport"): "passage_teleport",
    ("GAME.PAS", "GameDebugPrompt"): "game_debug_prompt",
    ("ELEMENTS.PAS", "ElementBulletTick"): "bullet_tick",
    ("ELEMENTS.PAS", "ElementBombTick"): "bomb_tick",
    ("ELEMENTS.PAS", "ElementBombTouch"): "bomb_touch",
    ("ELEMENTS.PAS", "ElementTransporterMove"): "transporter_move",
    ("ELEMENTS.PAS", "ElementEnergizerTouch"): "energizer_touch",
    ("ELEMENTS.PAS", "ElementSlimeTouch"): "slime_touch",
    ("ELEMENTS.PAS", "ElementDuplicatorTick"): "duplicator_tick",
    ("ELEMENTS.PAS", "ElementPusherTick"): "pusher_tick",
    ("ELEMENTS.PAS", "ElementScrollTouch"): "scroll_touch",
    ("ELEMENTS.PAS", "ElementKeyTouch"): "key_touch",
    ("ELEMENTS.PAS", "ElementAmmoTouch"): "ammo_gem_touch",
    ("ELEMENTS.PAS", "ElementGemTouch"): "ammo_gem_touch",
    ("ELEMENTS.PAS", "ElementDoorTouch"): "door_touch",
    ("ELEMENTS.PAS", "ElementPushableTouch"): "pushable_touch",
    ("ELEMENTS.PAS", "ElementTorchTouch"): "torch_touch",
    ("ELEMENTS.PAS", "ElementInvisibleTouch"): "invisible_touch",
    ("ELEMENTS.PAS", "ElementForestTouch"): "forest_touch",
    ("ELEMENTS.PAS", "ElementWaterTouch"): "water_touch",
    ("OOP.PAS", "OopError"): "oop_error",
}

LINE_GROUP = {
    ("ELEMENTS.PAS", "ElementPlayerTick", 1379): "player_shoot",
    ("ELEMENTS.PAS", "ElementPlayerTick", 1463): "player_tick_cues",
    ("ELEMENTS.PAS", "ElementPlayerTick", 1474): "player_tick_cues",
    ("ELEMENTS.PAS", "ElementPlayerTick", 1487): "player_time_limit",
    ("OOP.PAS", "OopExecute", 648): "oop_shoot",
    ("OOP.PAS", "OopExecute", 775): "oop_play",
}


def collect_callsites() -> tuple[list[dict], dict[str, str]]:
    callsites = []
    source_hashes = {}
    declaration = re.compile(r"\bprocedure\s+SoundQueue\s*\(", re.IGNORECASE)
    procedure = re.compile(r"\s*(?:procedure|function)\s+([A-Za-z0-9_]+)", re.IGNORECASE)
    invocation = re.compile(r"\bSoundQueue\s*\(", re.IGNORECASE)
    for module in ("GAME.PAS", "ELEMENTS.PAS", "OOP.PAS"):
        path = PAS / module
        text = path.read_text(encoding="cp437")
        source_hashes[f"third_party/reconstruction-of-zzt/SRC/{module}"] = hashlib.sha256(path.read_bytes()).hexdigest()
        current_routine = ""
        for line_number, line in enumerate(text.splitlines(), 1):
            match = procedure.match(line)
            if match:
                current_routine = match.group(1)
            if not invocation.search(line) or declaration.search(line):
                continue
            group_id = LINE_GROUP.get((module, current_routine, line_number))
            if group_id is None:
                group_id = ROUTINE_GROUP.get((module, current_routine))
            if group_id is None:
                raise ValueError(f"Unmapped SoundQueue call: {module}:{line_number} in {current_routine}")
            group = GROUPS[group_id]
            in_gameplay = group_id != "pause_on_error"
            callsites.append({
                "id": f"E2-08-SP-{module[:-4]}-{line_number:04d}",
                "acceptance_case_ids": ["E2-08-AC003", "E2-08-AC005"] if in_gameplay else ["E2-08-AC005"],
                "scope": "gameplay_runtime" if in_gameplay else "editor_only_world_refusal",
                "source_location": f"third_party/reconstruction-of-zzt/SRC/{module}:{line_number}",
                "routine": current_routine,
                "source_text": line.strip(),
                "evidence_group": group_id,
                "evidence_class": group["evidence_class"],
                "status": group["status"],
            })
    return callsites, source_hashes


def build_inventory() -> dict:
    callsites, source_hashes = collect_callsites()
    runtime = [item for item in callsites if item["scope"] == "gameplay_runtime"]
    verified_runtime = [item for item in runtime if item["status"] == "verified"]
    all_verified = [item for item in callsites if item["status"] == "verified"]
    pending = [item for item in callsites if item["status"] != "verified"]
    replay_manifest_path = ROOT / "tools/compatibility/integrated_replay_fixture_manifest.json"
    replay_manifest = json.loads(replay_manifest_path.read_text(encoding="utf-8"))
    replay_fixtures = replay_manifest.get("fixtures", [])
    replay_completed = [
        fixture for fixture in replay_fixtures
        if fixture.get("status") == "complete"
        and fixture.get("verification", {}).get("result") == "passed"
    ]
    sound_events = sum(
        fixture.get("verification", {}).get("logical_sound_events", 0)
        for fixture in replay_completed
    )
    sound_event_differences = sum(
        fixture.get("verification", {}).get(
            "logical_sound_event_differences",
            fixture.get("verification", {}).get("sound_event_differences", 0),
        )
        for fixture in replay_completed
    )
    return {
        "schema_version": 1,
        "inventory_id": "E2-08-SOUND-PRODUCER-CALLSITES-V1",
        "frozen_date": "2026-12-10",
        "acceptance_scope": "Existing E2-08-AC003 requirement; this is a subordinate source-call mapping, not a new acceptance case or scope expansion.",
        "related_acceptance_cases": ["E2-08-AC003", "E2-08-AC005"],
        "call_source": "Direct SoundQueue invocations in reconstructed GAME.PAS, ELEMENTS.PAS, and OOP.PAS. Sound/NoSound adapter calls and SoundQueue declaration are not part of this queue-producer list.",
        "reference_source_revision": "tools/compatibility/reference_source_hashes.sha256",
        "source_hashes": source_hashes,
        "summary": {
            "source_callsites_total": len(callsites),
            "runtime_gameplay_callsites_total": len(runtime),
            "runtime_gameplay_callsites_verified_D_DP": len(verified_runtime),
            "all_source_callsites_verified_D_DP": len(all_verified),
            "pending_callsites": len(pending),
            "AC003_scope_complete": len(runtime) > 0 and len(verified_runtime) == len(runtime),
            "AC005_sound_scope_complete": len(pending) == 0,
        },
        "groups": GROUPS,
        "callsites": callsites,
        "integrated_order_evidence": {
            "evidence_class": "I",
            "manifest": "tools/compatibility/integrated_replay_fixture_manifest.json",
            "required_fixtures": replay_manifest.get("required_fixture_count", 0),
            "completed_fixtures": len(replay_completed),
            "logical_sound_events": sound_events,
            "logical_sound_event_differences": sound_event_differences,
            "comparison": "Each required integrated replay compares ordered logical SoundQueue requests and queue state at its cycle/state-transition checkpoints; hardware sound is excluded.",
            "evidence": [
                "COMPATIBILITY_PROGRESS.md:E2-10 integrated replay results",
                "tools/compatibility/evidence/2026-11-25-e2-10-combat-keys-pickups.md",
                "tools/compatibility/evidence/2026-11-25-e2-10-sound-event-capture.md",
            ],
        },
        "remaining_limitations": [
            "The PauseOnError sound effect is directly compared through the shared SoundParse+SoundQueue APIs, but LibZoo has no equivalent editor refusal caller. This inventory does not verify the editor refusal screen or its two-second timing.",
            "This inventory covers logical SoundQueue calls only. Sound/NoSound device requests are adapter-level and are not counted in the AC003 queue-capture denominator.",
            "Sound-device waveform, PIT interrupt cadence, and audible output are environment-dependent and excluded; controlled logical timer ticks are directly compared in SOUNDTIK and TIMLIM probes.",
        ],
    }


def audit(inventory: dict) -> None:
    errors = []

    def base_artifact_path(value: str) -> str:
        value = re.sub(r"\s*\(.*$", "", value)
        value = value.split("::", 1)[0]
        value = re.sub(r":\d+$", "", value)
        return value

    for group in inventory["groups"].values():
        for relative in group["test_fixture"] + group["evidence"]:
            if not (ROOT / base_artifact_path(relative)).exists():
                errors.append(f"missing group artifact: {relative}")
        implementations = group["production_implementation"]
        if isinstance(implementations, str):
            implementations = [implementations]
        for implementation in implementations:
            if not implementation.startswith("third_party/libzoo/") or "::" not in implementation:
                continue
            source_path, symbol = implementation.split("::", 1)
            source_file = ROOT / source_path
            if not source_file.exists() or symbol not in source_file.read_text(encoding="utf-8"):
                errors.append(f"production symbol not found: {implementation}")
    pinned_hashes = {}
    hash_manifest = ROOT / "tools/compatibility/reference_source_hashes.sha256"
    for line in hash_manifest.read_text(encoding="utf-8").splitlines():
        digest, relative = line.split("  ", 1)
        pinned_hashes[relative] = digest
    for relative, digest in inventory["source_hashes"].items():
        if pinned_hashes.get(relative) != digest:
            errors.append(f"reference source hash mismatch: {relative}")
    for item in inventory["callsites"]:
        group = inventory["groups"][item["evidence_group"]]
        if item["evidence_class"] == "D+DP" and not group["evidence"]:
            errors.append(f"D+DP callsite has no evidence path: {item['id']}")
    if inventory["summary"]["source_callsites_total"] != 42:
        errors.append(f"expected 42 reconstructed SoundQueue call sites; found {inventory['summary']['source_callsites_total']}")
    if inventory["summary"]["runtime_gameplay_callsites_total"] != 41:
        errors.append(f"expected 41 runtime gameplay SoundQueue call sites; found {inventory['summary']['runtime_gameplay_callsites_total']}")
    if inventory["summary"]["runtime_gameplay_callsites_verified_D_DP"] != 41:
        errors.append("runtime gameplay callsite D/DP coverage is not complete")
    replay = inventory["integrated_order_evidence"]
    if replay["required_fixtures"] != 10 or replay["completed_fixtures"] != 10:
        errors.append("integrated sound-order evidence must retain the frozen 10/10 fixture corpus")
    if replay["logical_sound_events"] != 17 or replay["logical_sound_event_differences"] != 0:
        errors.append("integrated sound-event count or differential no longer matches the frozen evidence")
    if len({item["id"] for item in inventory["callsites"]}) != len(inventory["callsites"]):
        errors.append("duplicate stable callsite IDs")
    acceptance_inventory = json.loads((ROOT / "tools/compatibility/acceptance_inventory.json").read_text(encoding="utf-8"))
    acceptance_case = next(
        (item for item in acceptance_inventory["acceptance_cases"] if item.get("id") == "E2-08-AC003"),
        None,
    )
    if not acceptance_case or acceptance_case.get("status") != "complete":
        errors.append("main acceptance inventory does not record E2-08-AC003 complete")
    elif acceptance_case.get("source_callsite_inventory") != "tools/compatibility/e2_08_sound_producer_inventory.json":
        errors.append("main acceptance inventory does not reference the frozen sound callsite inventory")
    if errors:
        raise ValueError("\n".join(errors))


def main() -> int:
    inventory = build_inventory()
    audit(inventory)
    output = json.dumps(inventory, indent=2, ensure_ascii=False) + "\n"
    if len(sys.argv) > 1 and sys.argv[1] == "--check":
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != output:
            print("Sound producer inventory is stale; run python tools/compatibility/build_sound_producer_inventory.py")
            return 1
        print("Sound producer inventory audit passed: 41/41 gameplay call sites and 42/42 total call sites have D/DP evidence; the editor refusal sound call is verified through shared sound APIs.")
        return 0
    OUT.write_text(output, encoding="utf-8")
    print(f"Wrote {OUT.relative_to(ROOT)}: {inventory['summary']['runtime_gameplay_callsites_verified_D_DP']}/{inventory['summary']['runtime_gameplay_callsites_total']} gameplay call sites and {inventory['summary']['all_source_callsites_verified_D_DP']}/{inventory['summary']['source_callsites_total']} total call sites verified; {inventory['summary']['pending_callsites']} pending.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
