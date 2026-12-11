#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "zoo_internal.h"
#include "zoo_editor_brd.h"
#include "zoo_high_scores.h"
#include "zoo_random.h"

char *strcpy(char *destination, const char *source) {
	char *result = destination;
	do {
		*destination++ = *source;
	} while (*source++ != '\0');
	return result;
}

static zoo_state state;
static int32_t board_close_oom_terminal_results[18];
static int board_close_oom_test_fail_next_malloc;
static int board_close_oom_test_malloc_calls;
static size_t board_close_oom_test_last_malloc_size;
static int16_t oop_put_push_outputs[2 * 71];
static int16_t oop_entry_push_outputs[6 * 25];
static int16_t stat_heap_growth_outputs[382];
static zoo_video_driver video;
static int video_write_count;
#define TRANSITION_CELL_CASE_COUNT 2
#define TRANSITION_CELL_EVENT_CAPACITY 3500
static int transition_cell_capture_enabled;
static int transition_cell_case_index;
static int transition_cell_event_count;
static int transition_cell_event_overflow;
static int16_t transition_cell_events[TRANSITION_CELL_CASE_COUNT * TRANSITION_CELL_EVENT_CAPACITY * 4];
static int16_t transition_cell_counts[TRANSITION_CELL_CASE_COUNT];
static int16_t transition_cell_overflows[TRANSITION_CELL_CASE_COUNT];
static int sidebar_update_count;
static uint16_t sidebar_update_flags;
static bool test_enable_production_callstack;
static int centipede_random_count;
static int16_t centipede_random_max[4];
static int16_t centipede_random_value[4];
static int creature_random_count;
static int16_t creature_random_max[4];
static int16_t creature_random_value[4];
static int16_t slime_touch_output[19];
static int16_t slime_touch_cell_outputs[9];
static bool slime_touch_cell_capture_enabled;
static int slime_touch_cell_event_count;
static int slime_touch_cell_event_overflow;
static int16_t damaging_touch_output[20];
#define PLAYER_DAMAGE_SOUND_CASE_COUNT 6
#define PLAYER_DAMAGE_SOUND_BYTES 26
#define PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE (10 + PLAYER_DAMAGE_SOUND_BYTES + 2 + 5)
static int16_t player_damage_sound_outputs[PLAYER_DAMAGE_SOUND_CASE_COUNT * PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE];
#define DAMAGE_REENTER_CELL_MAX_EVENTS 2
static bool damage_reenter_cell_capture_enabled;
static int damage_reenter_cell_event_count;
static int damage_reenter_cell_event_overflow;
static int16_t damage_reenter_cell_outputs[2 + DAMAGE_REENTER_CELL_MAX_EVENTS * 4];
static int16_t passage_touch_output[47];
static bool force_elapsed_for_tick_check;
static bool integrated_fixed_clock_enabled;
static int16_t integrated_fixed_clock_hsecs;
static int16_t slime_compat_outputs[5 * 40];
#define SLIME_TICK_CELL_CASE_COUNT 6
#define SLIME_TICK_CELL_MAX_EVENTS 16
#define SLIME_TICK_CELL_EVENT_FIELDS 4
#define SLIME_TICK_CELL_OUTPUT_STRIDE (3 + SLIME_TICK_CELL_MAX_EVENTS * SLIME_TICK_CELL_EVENT_FIELDS)
static int16_t slime_tick_cell_outputs[SLIME_TICK_CELL_CASE_COUNT * SLIME_TICK_CELL_OUTPUT_STRIDE];
static bool slime_tick_cell_capture_enabled;
static int slime_tick_cell_capture_case_index;
static int slime_tick_cell_event_count;
static int slime_tick_cell_event_overflow;
static int16_t bomb_tick_outputs[6 * 23];
static int16_t bullet_tick_outputs[11 * 32];
static int16_t bomb_touch_outputs[3 * 28];
static int16_t bomb_touch_cell_outputs[5];
static bool bomb_touch_cell_capture_enabled;
static int bomb_touch_cell_event_count;
static int bomb_touch_cell_event_overflow;
static int16_t bomb_tick_cell_outputs[5];
static bool bomb_tick_cell_capture_enabled;
static int bomb_tick_cell_event_count;
static int bomb_tick_cell_event_overflow;
static int16_t torch_touch_message_outputs[19];
static int16_t torch_touch_repeat_outputs[16];
static int16_t torch_touch_cell_outputs[2 * 5];
static bool torch_touch_cell_capture_enabled;
static int torch_touch_cell_case_index;
static int torch_touch_cell_event_count;
static int torch_touch_cell_event_overflow;
static int16_t item_touch_outputs[4 * 19];
static int16_t item_touch_message_state_outputs[4 * 25];
static int16_t item_touch_message_text_outputs[4 * 60];
static int16_t energizer_touch_state_outputs[2 * 18];
static int16_t energizer_touch_message_outputs[2 * 30];
static int16_t energizer_touch_sound_outputs[2 * 112];
static int16_t energizer_touch_broadcast_state_outputs[22];
static int16_t energizer_touch_broadcast_message_outputs[30];
static int16_t energizer_touch_broadcast_sound_outputs[112];
static int16_t energizer_touch_cell_outputs[3 * 5];
static bool energizer_touch_cell_capture_enabled;
static int energizer_touch_cell_case_index;
static int energizer_touch_cell_event_count;
static int energizer_touch_cell_event_overflow;
#define SPINNING_GUN_CELL_CASE_COUNT 7
static int16_t spinning_gun_cell_outputs[SPINNING_GUN_CELL_CASE_COUNT * 5];
static bool spinning_gun_cell_capture_enabled;
static int16_t spinning_gun_cell_target_x;
static int16_t spinning_gun_cell_target_y;
static int spinning_gun_cell_case_index;
static int spinning_gun_cell_event_count;
static int spinning_gun_cell_event_overflow;
static int16_t terrain_touch_outputs[70];
static int16_t terrain_touch_cell_outputs[3 * 5];
static bool terrain_touch_cell_capture_enabled;
static int terrain_touch_cell_case_index;
static int terrain_touch_cell_event_count;
static int terrain_touch_cell_event_overflow;
#define DOOR_TOUCH_CELL_CASE_COUNT 17
#define DOOR_TOUCH_CELL_MAX_EVENTS 4
#define DOOR_TOUCH_CELL_EVENT_FIELDS 4
#define DOOR_TOUCH_CELL_OUTPUT_STRIDE (3 + DOOR_TOUCH_CELL_MAX_EVENTS * DOOR_TOUCH_CELL_EVENT_FIELDS)
static int16_t door_touch_cell_outputs[DOOR_TOUCH_CELL_CASE_COUNT * DOOR_TOUCH_CELL_OUTPUT_STRIDE];
static bool door_touch_cell_capture_enabled;
static int door_touch_cell_case_index;
static int door_touch_cell_event_count;
static int door_touch_cell_event_overflow;
static int16_t door_touch_sound_outputs[17 * 23];
static int16_t door_touch_message_outputs[17 * 62];
static int16_t black_key_message_outputs[2 * 63];
#define KEY_TOUCH_MESSAGE_CASE_COUNT 16
#define KEY_TOUCH_MESSAGE_OUTPUT_STRIDE 88
#define KEY_TOUCH_MESSAGE_SOUND_BYTES 20
static int16_t key_touch_message_outputs[KEY_TOUCH_MESSAGE_CASE_COUNT * KEY_TOUCH_MESSAGE_OUTPUT_STRIDE];
#define CONVEYOR_TICK_CASE_COUNT 7
#define CONVEYOR_TICK_STAT_COUNT 3
#define CONVEYOR_TICK_STAT_FIELD_COUNT 14
#define CONVEYOR_TICK_WRITE_CAPACITY 16
#define CONVEYOR_TICK_WRITE_FIELD_COUNT 5
#define CONVEYOR_TICK_OUTPUT_STRIDE (3 + (CONVEYOR_TICK_STAT_COUNT * CONVEYOR_TICK_STAT_FIELD_COUNT) + 2 + 16 + 2 + (CONVEYOR_TICK_WRITE_CAPACITY * CONVEYOR_TICK_WRITE_FIELD_COUNT))
static int16_t conveyor_tick_outputs[CONVEYOR_TICK_CASE_COUNT * CONVEYOR_TICK_OUTPUT_STRIDE];
static int conveyor_tick_write_capture_enabled;
static int conveyor_tick_write_count;
static int conveyor_tick_write_overflow;
static int16_t conveyor_tick_write_events[CONVEYOR_TICK_WRITE_CAPACITY * CONVEYOR_TICK_WRITE_FIELD_COUNT];
#define STAR_TICK_BRANCH_CASE_COUNT 6
#define STAR_TICK_BRANCH_OUTPUT_STRIDE 29
#define STAR_TICK_CELL_CASE_COUNT 2
#define STAR_TICK_CELL_EVENT_CAPACITY 8
#define STAR_TICK_CELL_OUTPUT_STRIDE (2 + (STAR_TICK_CELL_EVENT_CAPACITY * 4))
static int16_t star_tick_outputs[4 * 13];
static int32_t star_tick_branch_outputs[STAR_TICK_BRANCH_CASE_COUNT * STAR_TICK_BRANCH_OUTPUT_STRIDE];
static int16_t star_tick_cell_outputs[STAR_TICK_CELL_CASE_COUNT * STAR_TICK_CELL_OUTPUT_STRIDE];
static bool star_tick_cell_capture_enabled;
static int star_tick_cell_case_index;
static int star_tick_cell_event_count;
static int star_tick_cell_event_overflow;
static int16_t tiger_tick_outputs[4 * 25];
#define CENTIPEDE_TICK_CASE_COUNT 11
#define CENTIPEDE_TICK_STATE_FIELD_COUNT 40
#define CENTIPEDE_TICK_WRITE_CAPACITY 16
#define CENTIPEDE_TICK_WRITE_FIELD_COUNT 5
#define CENTIPEDE_TICK_OUTPUT_STRIDE (CENTIPEDE_TICK_STATE_FIELD_COUNT + 1 + (CENTIPEDE_TICK_WRITE_CAPACITY * CENTIPEDE_TICK_WRITE_FIELD_COUNT))
static int16_t centipede_tick_outputs[CENTIPEDE_TICK_CASE_COUNT * CENTIPEDE_TICK_OUTPUT_STRIDE];
static int centipede_tick_write_capture_enabled;
static int centipede_tick_write_count;
static int centipede_tick_write_overflow;
static int16_t centipede_tick_write_events[CENTIPEDE_TICK_WRITE_CAPACITY * CENTIPEDE_TICK_WRITE_FIELD_COUNT];
#define CENTIPEDE_ATTACK_CASE_COUNT 3
#define CENTIPEDE_ATTACK_STAT_STRIDE 11
#define CENTIPEDE_ATTACK_OUTPUT_STRIDE 87
static int32_t centipede_attack_outputs[CENTIPEDE_ATTACK_CASE_COUNT * CENTIPEDE_ATTACK_OUTPUT_STRIDE];
static int32_t centipede_rng_outputs[2 * 17];
static int draw_surroundings_random_count;
static int16_t draw_surroundings_random_max[2];
static int16_t draw_surroundings_random_value[2];
static int32_t draw_surroundings_rng_outputs[7 * 11];
static int32_t draw_star_damage_rng_outputs[3];
static int32_t draw_star_damage_outputs[30];
static int32_t draw_breakable_rng_outputs[3];
static int32_t draw_breakable_outputs[30];
static int32_t draw_phase2_breakable_rng_outputs[3];
static int32_t draw_phase2_nonbreakable_rng_outputs[3];
static int32_t draw_phase2_breakable_outputs[30];
static int32_t draw_phase2_nonbreakable_outputs[30];
#define DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY 512
#define DRAW_SURROUNDINGS_CELL_CASE_COUNT 7
#define DRAW_SURROUNDINGS_CELL_STRIDE (2 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4))
#define DRAW_SURROUNDINGS_POSITION_EVENT_CAPACITY 247
#define DRAW_SURROUNDINGS_POSITION_OUTPUT_STRIDE (4 + (DRAW_SURROUNDINGS_POSITION_EVENT_CAPACITY * 4))
#define DRAW_SURROUNDINGS_BOMB_DAMAGE_STATE_FIELDS 37
#define DRAW_SURROUNDINGS_BOMB_POSITION_OUTPUT_STRIDE (8 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4) + DRAW_SURROUNDINGS_BOMB_DAMAGE_STATE_FIELDS)
#define DRAW_SURROUNDINGS_PHASE2_REGION_CELLS 247
#define DRAW_SURROUNDINGS_PHASE2_MATRIX_OUTPUT_STRIDE (7 + (DRAW_SURROUNDINGS_POSITION_EVENT_CAPACITY * 4) + (DRAW_SURROUNDINGS_PHASE2_REGION_CELLS * 2))
static int16_t draw_surroundings_cell_outputs[DRAW_SURROUNDINGS_CELL_CASE_COUNT * DRAW_SURROUNDINGS_CELL_STRIDE];
static int16_t draw_surroundings_position_outputs[DRAW_SURROUNDINGS_POSITION_OUTPUT_STRIDE];
static int16_t draw_surroundings_bomb_position_outputs[DRAW_SURROUNDINGS_BOMB_POSITION_OUTPUT_STRIDE];
static int16_t draw_surroundings_phase2_matrix_outputs[DRAW_SURROUNDINGS_PHASE2_MATRIX_OUTPUT_STRIDE];
static int16_t draw_star_damage_cell_outputs[2 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4)];
static int16_t draw_breakable_cell_outputs[2 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4)];
static int16_t draw_phase2_breakable_cell_outputs[2 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4)];
static int16_t draw_phase2_nonbreakable_cell_outputs[2 + (DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4)];
static int16_t draw_surroundings_cell_events[DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY * 4];
static int draw_surroundings_cell_capture_enabled;
static int draw_surroundings_cell_event_count;
static int draw_surroundings_cell_event_overflow;
static int16_t ruffian_tick_outputs[8 * 34];
static int16_t bear_tick_outputs[4 * 7];
#define BEAR_ATTACK_CASE_COUNT 2
#define BEAR_ATTACK_OUTPUT_STRIDE 29
static int16_t bear_attack_outputs[BEAR_ATTACK_CASE_COUNT * BEAR_ATTACK_OUTPUT_STRIDE];
#define SHARK_TICK_CASE_COUNT 4
#define SHARK_TICK_OUTPUT_STRIDE 31
static int16_t shark_tick_outputs[SHARK_TICK_CASE_COUNT * SHARK_TICK_OUTPUT_STRIDE];
static uint32_t shark_random_seed;
static int shark_random_count;
static int16_t shark_random_max[3];
static int16_t shark_random_value[3];
static int16_t lion_tick_outputs[5 * 31];
static uint32_t lion_random_seed;
static int lion_random_count;
static int16_t lion_random_max[3];
static int16_t lion_random_value[3];
#define PUSH_DUP_TICK_OUTPUT_STRIDE 69
static int16_t pusher_tick_outputs[4 * PUSH_DUP_TICK_OUTPUT_STRIDE];
static int16_t duplicator_tick_outputs[8 * PUSH_DUP_TICK_OUTPUT_STRIDE];
#define DUPLICATOR_TICK_CELL_CASE_COUNT 8
#define DUPLICATOR_TICK_CELL_EVENT_CAPACITY 256
#define DUPLICATOR_TICK_CELL_OUTPUT_STRIDE (2 + (DUPLICATOR_TICK_CELL_EVENT_CAPACITY * 4))
static int16_t duplicator_tick_cell_outputs[DUPLICATOR_TICK_CELL_CASE_COUNT * DUPLICATOR_TICK_CELL_OUTPUT_STRIDE];
static int duplicator_tick_cell_case_index;
static int duplicator_tick_cell_event_count;
static int duplicator_tick_cell_event_overflow;
static bool duplicator_tick_cell_capture_enabled;
#define PUSHABLE_TOUCH_CASE_COUNT 16
#define PUSHABLE_TOUCH_OUTPUT_STRIDE 63
static const uint8_t pushable_touch_elements[PUSHABLE_TOUCH_CASE_COUNT] = {
	ZOO_E_BOULDER, ZOO_E_BOULDER, ZOO_E_BOULDER,
	ZOO_E_SLIDER_NS, ZOO_E_SLIDER_NS, ZOO_E_SLIDER_EW, ZOO_E_SLIDER_EW,
	ZOO_E_BOULDER, ZOO_E_BOULDER, ZOO_E_BOULDER,
	ZOO_E_BOULDER, ZOO_E_BOULDER,
	ZOO_E_BOULDER, ZOO_E_BOULDER,
	ZOO_E_BOULDER,
	ZOO_E_BOULDER,
};
static const int16_t pushable_touch_deltas_x[PUSHABLE_TOUCH_CASE_COUNT] = { 1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 };
static const int16_t pushable_touch_deltas_y[PUSHABLE_TOUCH_CASE_COUNT] = { 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
static int16_t pushable_touch_outputs[PUSHABLE_TOUCH_CASE_COUNT * PUSHABLE_TOUCH_OUTPUT_STRIDE];
static int16_t pushable_touch_video_outputs[PUSHABLE_TOUCH_CASE_COUNT * 16];
static int pushable_touch_cell_capture_enabled;
static int pushable_touch_case_index;
static int pushable_touch_cell_event_count;
static int pushable_touch_cell_event_overflow;
#define PLAYER_GLYPH_PHASE_COUNT 14
#define PLAYER_GLYPH_CASE_COUNT 18
#define PLAYER_GLYPH_WRITE_CAPACITY 4
#define PLAYER_GLYPH_OUTPUT_COUNT ((PLAYER_GLYPH_PHASE_COUNT * 8) + 12 + 8 + 8 + 4)
#define PLAYER_TICK_SOUND_CASE_COUNT 2
#define PLAYER_TICK_SOUND_OUTPUT_STRIDE 24
static int16_t element_draw_outputs[34 + (4 * 4 * 7) + PLAYER_GLYPH_OUTPUT_COUNT + (PLAYER_TICK_SOUND_CASE_COUNT * PLAYER_TICK_SOUND_OUTPUT_STRIDE) + (4 * 2) + (6 * 2) + (7 * 2) + (16 * 2) + (9 * 3) + (16 * 2) + 1 + (24 * 2 * 2)];
#define BOARD_TILE_DRAW_COLOR_CASE_COUNT ((ZOO_MAX_ELEMENT + 1) * 256)
#define BOARD_TILE_DRAW_COORD_CASE_COUNT ((ZOO_MAX_ELEMENT + 1) * ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT)
#define BOARD_TILE_DRAW_EXTRA_CASE_COUNT 17
#define BOARD_TILE_DRAW_CASE_COUNT (BOARD_TILE_DRAW_COLOR_CASE_COUNT + BOARD_TILE_DRAW_COORD_CASE_COUNT + BOARD_TILE_DRAW_EXTRA_CASE_COUNT)
#define BOARD_TILE_DRAW_OUTPUT_STRIDE 9
static int32_t board_tile_draw_outputs[BOARD_TILE_DRAW_CASE_COUNT * BOARD_TILE_DRAW_OUTPUT_STRIDE];
static int board_tile_draw_write_count;
static int16_t board_tile_draw_write_values[4];
#define BOARD_BORDER_DRAW_PASS_COUNT 4
#define BOARD_BORDER_DRAW_EVENTS_PER_PASS 170
#define BOARD_BORDER_DRAW_OUTPUT_STRIDE 9
static int16_t board_border_draw_outputs[BOARD_BORDER_DRAW_PASS_COUNT * BOARD_BORDER_DRAW_EVENTS_PER_PASS * BOARD_BORDER_DRAW_OUTPUT_STRIDE];
static int16_t board_border_draw_write_count;
static int16_t board_border_draw_current_pass;
static int16_t player_glyph_write_count;
static int16_t player_glyph_write_events[PLAYER_GLYPH_WRITE_CAPACITY * 4];
static int16_t object_tick_outputs[4 * 9];
static int16_t object_touch_outputs[4 * 8];
static int16_t default_element_callback_outputs[13];
static int16_t transporter_tick_write_count;
static int16_t transporter_tick_write_x;
static int16_t transporter_tick_write_y;
static int16_t transporter_tick_write_color;
static int16_t transporter_tick_write_character;
static int16_t message_timer_outputs[9 * 138];
#define MESSAGE_TIMER_CELL_EVENT_CAPACITY 512
#define MESSAGE_TIMER_CELL_CASE_COUNT 9
#define MESSAGE_TIMER_CELL_STRIDE (2 + (MESSAGE_TIMER_CELL_EVENT_CAPACITY * 4))
static int16_t message_timer_cell_outputs[MESSAGE_TIMER_CELL_CASE_COUNT * MESSAGE_TIMER_CELL_STRIDE];
static int16_t message_row_event_fields[MESSAGE_TIMER_CELL_EVENT_CAPACITY * 4];
static int message_row_event_count;
static int message_row_event_overflow;
static bool message_row_event_capture_enabled;
#define BLINK_WALL_TICK_CASE_COUNT 15
#define BLINK_WALL_TICK_OUTPUT_STRIDE 40
static int16_t blink_wall_tick_outputs[BLINK_WALL_TICK_CASE_COUNT * BLINK_WALL_TICK_OUTPUT_STRIDE];
#define BLINK_WALL_TICK_CELL_EVENT_CAPACITY 2048
#define BLINK_WALL_TICK_CELL_OUTPUT_STRIDE (2 + (BLINK_WALL_TICK_CELL_EVENT_CAPACITY * 4))
static int16_t blink_wall_tick_cell_outputs[BLINK_WALL_TICK_CASE_COUNT * BLINK_WALL_TICK_CELL_OUTPUT_STRIDE];
static int blink_wall_tick_cell_case_index;
static int blink_wall_tick_cell_event_count;
static int blink_wall_tick_cell_event_overflow;
static bool blink_wall_tick_cell_capture_enabled;
static int16_t scroll_tick_outputs[256 * 2];
#define SCROLL_TICK_CELL_CASE_COUNT 256
#define SCROLL_TICK_CELL_MAX_EVENTS 4
#define SCROLL_TICK_CELL_EVENT_FIELDS 4
#define SCROLL_TICK_CELL_OUTPUT_STRIDE (3 + SCROLL_TICK_CELL_MAX_EVENTS * SCROLL_TICK_CELL_EVENT_FIELDS)
static int16_t scroll_tick_cell_outputs[SCROLL_TICK_CELL_CASE_COUNT * SCROLL_TICK_CELL_OUTPUT_STRIDE];
static int scroll_tick_cell_case_index;
static int scroll_tick_cell_event_count;
static int scroll_tick_cell_event_overflow;
static bool scroll_tick_cell_capture_enabled;
static int16_t scroll_touch_outputs[2 * 416];
#define OOP_BIND_ALIAS_REUSE_DATA_BYTES 27
#define OOP_BIND_ALIAS_REUSE_STAT_FIELDS 14
#define OOP_BIND_ALIAS_REUSE_STRIDE (1 + (4 * OOP_BIND_ALIAS_REUSE_STAT_FIELDS) + 5 + 2 + (4 * OOP_BIND_ALIAS_REUSE_DATA_BYTES))
static int16_t oop_bind_alias_reuse_outputs[OOP_BIND_ALIAS_REUSE_STRIDE];
#define OOP_BIND_ORDER_STAT_COUNT 7
#define OOP_BIND_FIT_FIELDS 51
#define OOP_STAT_ADJACENT_FREE_FIELDS 26
#define OOP_BIND_ORDER_STAT_FIELDS 14
#define OOP_BIND_ORDER_ALIAS_FIELDS 9
#define OOP_BIND_ORDER_TILE_FIELDS 4
#define OOP_BIND_ORDER_DATA_BYTES 27
#define OOP_BIND_ORDER_STRIDE (1 + (OOP_BIND_ORDER_STAT_COUNT * OOP_BIND_ORDER_STAT_FIELDS) + OOP_BIND_ORDER_ALIAS_FIELDS + OOP_BIND_ORDER_TILE_FIELDS + (OOP_BIND_ORDER_STAT_COUNT * OOP_BIND_ORDER_DATA_BYTES))
static int16_t oop_bind_order_outputs[OOP_BIND_ORDER_STRIDE];
static int16_t oop_bind_fit_outputs[OOP_BIND_FIT_FIELDS];
static int16_t oop_bind_reverse_fit_outputs[OOP_BIND_FIT_FIELDS];
static int16_t oop_stat_adjacent_free_outputs[OOP_STAT_ADJACENT_FREE_FIELDS];
#define OOP_BIND_REPEAT_PRE_FIELDS 22
#define OOP_BIND_REPEAT_STAT_COUNT 6
#define OOP_BIND_REPEAT_STAT_FIELDS 9
#define OOP_BIND_REPEAT_DATA_BYTES (23 + 12 + 37 + 23 + 37 + 37)
#define OOP_BIND_REPEAT_FINAL_FIELDS (1 + (OOP_BIND_REPEAT_STAT_COUNT * OOP_BIND_REPEAT_STAT_FIELDS) + 12 + 11 + OOP_BIND_REPEAT_DATA_BYTES)
#define OOP_BIND_REPEAT_FIELDS (OOP_BIND_REPEAT_PRE_FIELDS + OOP_BIND_REPEAT_FINAL_FIELDS)
static int16_t oop_bind_repeat_outputs[OOP_BIND_REPEAT_FIELDS];
#define OOP_BIND_TEXT_WINDOW_FIELDS 14
#define OOP_BIND_TEXT_WINDOW_CASE_FIELDS 7
static int16_t oop_bind_text_window_outputs[OOP_BIND_TEXT_WINDOW_FIELDS];
#define OOP_BIND_WINDOW_LIFETIME_CASE_COUNT 2
#define OOP_BIND_WINDOW_LIFETIME_FIELD_COUNT 49
static int16_t oop_bind_window_lifetime_outputs[
	OOP_BIND_WINDOW_LIFETIME_CASE_COUNT * OOP_BIND_WINDOW_LIFETIME_FIELD_COUNT];
#define OOP_BIND_TAIL_REQUEST_COUNT 48
#define OOP_BIND_TAIL_CASE_COUNT (OOP_BIND_TAIL_REQUEST_COUNT + 1)
#define OOP_BIND_TAIL_FIELDS 4
static const uint16_t oop_bind_tail_request_sizes[OOP_BIND_TAIL_REQUEST_COUNT] = {
	0, 1,
	26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43,
	44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61,
	62, 63, 64, 65, 66, 67, 68, 69, 70, 255
};
static int32_t oop_bind_tail_outputs[OOP_BIND_TAIL_CASE_COUNT * OOP_BIND_TAIL_FIELDS];
#define SCROLL_WINDOW_CELL_CAPACITY 8192
#define SCROLL_WINDOW_CELL_STRIDE (2 + (SCROLL_WINDOW_CELL_CAPACITY * 4))
static int16_t scroll_window_cell_outputs[2 * SCROLL_WINDOW_CELL_STRIDE];
static uint8_t scroll_window_screen_outputs[2 * 80 * 25 * 2];
static uint8_t scroll_window_screen[80 * 25 * 2];
static uint8_t scroll_window_initial_screen[80 * 25 * 2];
static uint8_t scroll_window_display_copy[50 * 19 * 2];
static int scroll_window_cell_count;
static int scroll_window_cell_overflow;
static int scroll_window_case_index;
static bool scroll_window_capture_enabled;
static int16_t player_movement_outputs[4 * 17];
static int16_t player_transporter_outputs[23];
static int16_t player_torch_mod40_outputs[2 * 15];
#define OOP_STAT_REMOVE_OUTPUT_FIELDS 95
static int16_t oop_stat_remove_outputs[OOP_STAT_REMOVE_OUTPUT_FIELDS];
#define OOP_BIND_REMOVE_SCRIPT_BYTES 22
#define OOP_BIND_REMOVE_FIELDS (17 + OOP_BIND_REMOVE_SCRIPT_BYTES)
#define OOP_BIND_REMOVE_SCENARIO_COUNT 2
static int16_t oop_bind_remove_outputs[OOP_BIND_REMOVE_SCENARIO_COUNT * OOP_BIND_REMOVE_FIELDS];
#define OOP_BIND_ZERO_REMOVE_OUTPUT_FIELDS 43
static int16_t oop_bind_zero_remove_outputs[OOP_BIND_ZERO_REMOVE_OUTPUT_FIELDS];
#define OOP_STAT_MOVE_BASE_FIELDS 69
#define OOP_STAT_MOVE_OUTPUT_CAPACITY 8192
#define OOP_STAT_MOVE_CELL_EVENT_CAPACITY 1000
static int16_t oop_stat_move_outputs[OOP_STAT_MOVE_OUTPUT_CAPACITY];
static int oop_stat_move_output_count_value;
static int stat_move_cell_capture_enabled;
static int stat_move_cell_event_count;
static int stat_move_cell_event_overflow;
static int16_t stat_move_cell_events[OOP_STAT_MOVE_CELL_EVENT_CAPACITY * 4];
#define ELEMENT_MOVE_CASE_COUNT 2
#define ELEMENT_MOVE_WRITE_CAPACITY 4
#define ELEMENT_MOVE_OUTPUT_STRIDE 34
static int16_t element_move_outputs[ELEMENT_MOVE_CASE_COUNT * ELEMENT_MOVE_OUTPUT_STRIDE];
#define OOP_STAT_BOARD_CHANGE_OUTPUT_CAPACITY 4096
static int16_t oop_stat_board_change_outputs[OOP_STAT_BOARD_CHANGE_OUTPUT_CAPACITY];
static int oop_stat_board_change_output_count_value;
#define OOP_BOARD_PREPARE_CELL_EVENT_CAPACITY 16
#define OOP_BOARD_PREPARE_OUTPUT_FIELDS 100
static int16_t oop_board_prepare_outputs[OOP_BOARD_PREPARE_OUTPUT_FIELDS];
static int oop_board_prepare_cell_capture_enabled;
static int oop_board_prepare_cell_event_count;
static int oop_board_prepare_cell_event_overflow;
static int16_t oop_board_prepare_cell_events[OOP_BOARD_PREPARE_CELL_EVENT_CAPACITY * 4];
// 16 live shared-script fields followed by 26 fields from the valid world reloaded after WorldUnload.
#define OOP_BIND_WORLD_UNLOAD_OUTPUT_FIELDS 42
static int16_t oop_bind_world_unload_outputs[OOP_BIND_WORLD_UNLOAD_OUTPUT_FIELDS];
static uint8_t oop_bind_world_unload_fixture[32768];
#define OOP_BIND_WORLD_UNLOAD_MULTI_OUTPUT_FIELDS 69
static int16_t oop_bind_world_unload_multi_outputs[OOP_BIND_WORLD_UNLOAD_MULTI_OUTPUT_FIELDS];
static uint8_t oop_bind_world_unload_multi_fixture[32768];
#define OOP_BIND_WORLD_UNLOAD_INACTIVE_OUTPUT_FIELDS 42
static int16_t oop_bind_world_unload_inactive_outputs[OOP_BIND_WORLD_UNLOAD_INACTIVE_OUTPUT_FIELDS];
static uint8_t oop_bind_world_unload_inactive_fixture[32768];
#define PLAYER_MOVEMENT_SOUND_CASE_COUNT 3
#define PLAYER_MOVEMENT_SOUND_STRIDE 22
static int16_t player_movement_sound_outputs[PLAYER_MOVEMENT_SOUND_CASE_COUNT * PLAYER_MOVEMENT_SOUND_STRIDE];
static int player_movement_sound_event_count;
static int16_t player_movement_sound_event_kind[2];
static int16_t player_movement_sound_event_value[2];
static int player_movement_sound_event_invalid;
static void capture_player_movement_sound(zoo_sound_driver *driver, const uint16_t *freqs,
	uint16_t len, bool clear) {
	int event_index = player_movement_sound_event_count++;
	if (clear || event_index >= 2) {
		player_movement_sound_event_invalid = 1;
		return;
	}
	if (len == 0 && freqs == NULL) {
		player_movement_sound_event_kind[event_index] = 2;
		player_movement_sound_event_value[event_index] = 0;
	} else if (len == 1 && freqs != NULL) {
		player_movement_sound_event_kind[event_index] = 1;
		player_movement_sound_event_value[event_index] = (int16_t) freqs[0];
	} else {
		player_movement_sound_event_invalid = 1;
	}
}
static zoo_sound_driver player_movement_sound_driver = {
	capture_player_movement_sound
};
static int16_t player_shoot_outputs[5 * 24];
static int16_t player_branch_outputs[11 * 82];
static int16_t player_key_outputs[2 * 12];
static int16_t player_key_upcase_outputs[256];
static int16_t player_death_outputs[3 * 19];
static int16_t player_paused_move_output[3 * 14];
#define PAUSED_MISSING_PLAYER_CELL_MAX_EVENTS 256
static int16_t paused_missing_player_cell_events[PAUSED_MISSING_PLAYER_CELL_MAX_EVENTS * 4];
static int paused_missing_player_cell_event_count_value;
static int paused_missing_player_cell_event_overflow_value;
static bool paused_missing_player_cell_capture_enabled;
#define PLAYER_TIME_LIMIT_CASE_COUNT 16
#define PLAYER_TIME_LIMIT_STRIDE 99
static int16_t player_time_limit_outputs[PLAYER_TIME_LIMIT_CASE_COUNT * PLAYER_TIME_LIMIT_STRIDE];
static uint8_t message_row_chars[60];
static uint8_t message_row_colors[60];
static bool capture_scroll_touch_lines;
static int scroll_touch_line_count;
static char scroll_touch_lines[2][51];
#define INTEGRATED_GAMEPLAY_CHECKPOINT_CAPACITY 160
#define INTEGRATED_GAMEPLAY_MAX_FIELDS 8192
#define INTEGRATED_GAMEPLAY_SOUND_EVENT_CAPACITY 64
#define INTEGRATED_GAMEPLAY_SOUND_EVENT_STRIDE 516
#define INTEGRATED_GAMEPLAY_CELL_EVENT_CAPACITY 16384
#define INTEGRATED_GAMEPLAY_CELL_EVENT_STRIDE 4
#define INTEGRATED_GAMEPLAY_SAVE_CAPACITY 65536
#define INTEGRATED_TITLE_RESTORE_FAILURE_FIELD_CAPACITY 4000
static int32_t integrated_gameplay_snapshots[
	INTEGRATED_GAMEPLAY_CHECKPOINT_CAPACITY][INTEGRATED_GAMEPLAY_MAX_FIELDS];
static int32_t integrated_gameplay_snapshot_lengths[INTEGRATED_GAMEPLAY_CHECKPOINT_CAPACITY];
static int16_t integrated_gameplay_checkpoint_headers[INTEGRATED_GAMEPLAY_CHECKPOINT_CAPACITY * 2];
static int32_t integrated_gameplay_snapshot_count_value;
static int16_t integrated_gameplay_trace[24 * 15];
static int32_t integrated_gameplay_sound_events[
	INTEGRATED_GAMEPLAY_SOUND_EVENT_CAPACITY][INTEGRATED_GAMEPLAY_SOUND_EVENT_STRIDE];
static int32_t integrated_gameplay_sound_event_count_value;
static int32_t integrated_gameplay_sound_event_overflow_value;
static bool integrated_gameplay_sound_capture_enabled;
static int32_t integrated_gameplay_cell_events[
	INTEGRATED_GAMEPLAY_CELL_EVENT_CAPACITY][INTEGRATED_GAMEPLAY_CELL_EVENT_STRIDE];
static int32_t integrated_gameplay_cell_context_events[
	INTEGRATED_GAMEPLAY_CELL_EVENT_CAPACITY][8];
static int32_t integrated_gameplay_cell_event_count_value;
static int32_t integrated_gameplay_cell_event_overflow_value;
static bool integrated_gameplay_cell_capture_enabled;
static bool integrated_gameplay_cell_coalesce_idempotent_writes;
static int32_t integrated_gameplay_cell_idempotent_write_count_value;
static uint8_t integrated_gameplay_cell_screen_valid[60 * 25];
static uint8_t integrated_gameplay_cell_screen_color[60 * 25];
static uint8_t integrated_gameplay_cell_screen_character[60 * 25];
static uint8_t integrated_gameplay_save_bytes[INTEGRATED_GAMEPLAY_SAVE_CAPACITY];
static int32_t integrated_gameplay_save_length_value;
static int32_t integrated_gameplay_save_result_value;
static int32_t integrated_gameplay_save_overflow_value;
static uint8_t integrated_gameplay_reload_input_bytes[INTEGRATED_GAMEPLAY_SAVE_CAPACITY];
static int32_t integrated_gameplay_reload_result_value;
static uint8_t integrated_gameplay_roundtrip_save_bytes[INTEGRATED_GAMEPLAY_SAVE_CAPACITY];
static int32_t integrated_gameplay_roundtrip_save_length_value;
static int32_t integrated_gameplay_roundtrip_save_result_value;
static int32_t integrated_gameplay_roundtrip_save_overflow_value;
static uint8_t integrated_demo_world_bytes[INTEGRATED_GAMEPLAY_SAVE_CAPACITY];
static zoo_io_driver integrated_title_world_io;
static int32_t integrated_title_world_length;
static int32_t integrated_title_restore_failure_fields[INTEGRATED_TITLE_RESTORE_FAILURE_FIELD_CAPACITY];
static int32_t integrated_title_restore_failure_field_count_value;
static int32_t integrated_title_restore_failure_error_value;
static int32_t integrated_end_play_output[7][5];
static int32_t integrated_end_play_loop_output[22];
static int32_t integrated_unpaused_end_play_output[24];
static int32_t integrated_refused_end_play_loop_output[2][22];
static int32_t integrated_title_quit_output[3][2];
static uint8_t integrated_editor_brd_bytes[INTEGRATED_GAMEPLAY_SAVE_CAPACITY];
static int32_t integrated_editor_brd_length_value;
static uint8_t integrated_f10_bad_world_bytes[512];
static int32_t integrated_f10_bad_world_load_result_value;
static zoo_high_score_table integrated_f10_high_score_table;
static uint8_t integrated_f10_high_score_save_bytes[ZOO_HIGH_SCORE_TABLE_BYTES];
#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
static int32_t integrated_board_edge_actual_output[7][10];
#endif
static bool integrated_gameplay_initial_paused = true;
static uint16_t integrated_gameplay_post_loop_key_pressed;
static bool integrated_schedule_enabled;
static int32_t integrated_elapsed_nanos;
static int16_t integrated_configured_tick_speed;
static const char *integrated_normalized_input_tape;
static int16_t integrated_normalized_input_tape_length;
static int16_t integrated_normalized_input_tape_position;
static bool integrated_normalized_input_at_update;
static bool integrated_player_save_prompt_active;
static bool integrated_torch_action_pending;
static bool integrated_cycle_clock_enabled;
static bool integrated_capture_first_board_change_checkpoint;
static bool integrated_board_change_checkpoint_captured;
static bool integrated_board_change_checkpoint_failed;
static bool integrated_pause_transition_checkpoint_pending;

static int capture_integrated_gameplay_snapshot(int checkpoint_index, int16_t checkpoint_kind, int16_t checkpoint_id);

static void capture_player_shoot_state(int case_index, int target_x, int target_y, bool has_bullet);
static void capture_player_death_state(int case_index);

static int16_t test_zero_random(zoo_state *test_state, int16_t max) {
	(void) test_state;
	(void) max;
	return 0;
}

static int16_t test_four_random(zoo_state *test_state, int16_t max) {
	(void) test_state;
	return (max > 4) ? 4 : (max > 0 ? (int16_t) (max - 1) : 0);
}

static int16_t integrated_gameplay_random(zoo_state *test_state, int16_t max) {
	return (int16_t) zoo_random_next(&test_state->random_seed, max);
}

static zoo_io_handle integrated_title_world_open_file(zoo_io_driver *io,
		const char *filename, zoo_io_mode mode) {
	(void) io;
	if (mode != MODE_READ || strcmp(filename, "DEMO.ZZT") != 0
			|| integrated_title_world_length <= 0) {
		return zoo_io_open_file_empty();
	}
	return zoo_io_open_file_mem(integrated_demo_world_bytes,
		(size_t) integrated_title_world_length, MODE_READ);
}

static int16_t test_centipede_random(zoo_state *test_state, int16_t max) {
	(void) test_state;
	if (centipede_random_count < (int) (sizeof(centipede_random_max) / sizeof(centipede_random_max[0]))) {
		centipede_random_max[centipede_random_count] = max;
		centipede_random_value[centipede_random_count] = 0;
	}
	centipede_random_count++;
	return 0;
}

static int16_t centipede_seeded_random(zoo_state *test_state, int16_t max) {
	int index = centipede_random_count++;
	int16_t value = (int16_t) zoo_random_next(&test_state->random_seed, max);
	if (index < (int) (sizeof(centipede_random_max) / sizeof(centipede_random_max[0]))) {
		centipede_random_max[index] = max;
		centipede_random_value[index] = value;
	}
	return value;
}

static int16_t draw_surroundings_seeded_random(zoo_state *test_state, int16_t max) {
	int index = draw_surroundings_random_count++;
	int16_t value = (int16_t) zoo_random_next(&test_state->random_seed, max);
	if (index < (int) (sizeof(draw_surroundings_random_max) / sizeof(draw_surroundings_random_max[0]))) {
		draw_surroundings_random_max[index] = max;
		draw_surroundings_random_value[index] = value;
	}
	return value;
}

static int16_t test_creature_random(zoo_state *test_state, int16_t max) {
	int index = creature_random_count++;
	(void) test_state;
	if (index < (int) (sizeof(creature_random_max) / sizeof(creature_random_max[0]))) {
		creature_random_max[index] = max;
		return creature_random_value[index];
	}
	return 0;
}

uint32_t board_close_oom_terminal_results_ptr(void) {
	return (uint32_t) (uintptr_t) board_close_oom_terminal_results;
}

int32_t run_board_close_oom_terminal_checks(void) {
	zoo_state test_state;
	uint8_t output_bytes[32];
	uint8_t *previous_board_data;
	zoo_io_handle output;
	int first_save_result, repeated_save_result, world_play_result;
	int allocations_after_failure, allocations_after_repeat;
	zoo_tick_retval tick_result;
	int32_t status = 0;

	memset(&test_state, 0, sizeof(test_state));
	memset(output_bytes, 0xA5, sizeof(output_bytes));
	previous_board_data = (uint8_t *) malloc(256);
	if (previous_board_data == NULL) return 1;
	memset(previous_board_data, 0, 256);
	test_state.world.info.current_board = 1;
	test_state.world.board_data[1] = previous_board_data;
	test_state.world.board_len[1] = 123;
	test_state.board.info.max_shots = 255;
	test_state.game_state = GS_PLAY;
	test_state.current_tick = 17;
	test_state.tick_counter = 29;
	test_state.error_value = 0;
	output = zoo_io_open_file_mem(output_bytes, sizeof(output_bytes), MODE_WRITE);
	board_close_oom_test_malloc_calls = 0;
	board_close_oom_test_last_malloc_size = 0;
	board_close_oom_test_fail_next_malloc = 1;

	first_save_result = zoo_world_save(&test_state, &output);
	allocations_after_failure = board_close_oom_test_malloc_calls;
	repeated_save_result = zoo_world_save(&test_state, &output);
	allocations_after_repeat = board_close_oom_test_malloc_calls;
	world_play_result = zoo_world_play(&test_state);
	tick_result = zoo_tick(&test_state);
	int game_state_after_tick = test_state.game_state;
	int current_tick_after_tick = test_state.current_tick;
	zoo_game_start(&test_state, GS_TITLE);
	int game_state_after_restart = test_state.game_state;

	board_close_oom_terminal_results[0] = first_save_result;
	board_close_oom_terminal_results[1] = zoo_state_terminal_error(&test_state);
	board_close_oom_terminal_results[2] = repeated_save_result;
	board_close_oom_terminal_results[3] = world_play_result;
	board_close_oom_terminal_results[4] = tick_result;
	board_close_oom_terminal_results[5] = game_state_after_tick;
	board_close_oom_terminal_results[6] = current_tick_after_tick;
	board_close_oom_terminal_results[7] = game_state_after_restart;
	board_close_oom_terminal_results[8] = allocations_after_failure;
	board_close_oom_terminal_results[9] = allocations_after_repeat;
	board_close_oom_terminal_results[10] = (int32_t) output.func_tell(&output);
	board_close_oom_terminal_results[11] = output_bytes[0];
	board_close_oom_terminal_results[12] = output_bytes[sizeof(output_bytes) - 1];
	board_close_oom_terminal_results[13] = test_state.world.board_data[1] == NULL;
	board_close_oom_terminal_results[14] = test_state.world.board_len[1];
	board_close_oom_terminal_results[15] = (int32_t) board_close_oom_test_last_malloc_size;
	board_close_oom_terminal_results[16] = test_state.error_value;
	board_close_oom_terminal_results[17] = (int32_t) test_state.world.info.current_board;

	status = first_save_result == ZOO_ERROR_NOMEM
		&& zoo_state_terminal_error(&test_state) == ZOO_ERROR_NOMEM
		&& repeated_save_result == ZOO_ERROR_NOMEM
		&& world_play_result == ZOO_ERROR_NOMEM
		&& tick_result == ERROR
		&& game_state_after_tick == GS_PLAY
		&& current_tick_after_tick == 17
		&& game_state_after_restart == GS_PLAY
		&& allocations_after_failure == 1
		&& allocations_after_repeat == allocations_after_failure
		&& output.func_tell(&output) == 0
		&& output_bytes[0] == 0xA5
		&& output_bytes[sizeof(output_bytes) - 1] == 0xA5
		&& test_state.world.board_data[1] == NULL
		&& test_state.world.board_len[1] == 123
		&& test_state.error_value == 0
		&& test_state.world.info.current_board == 1 ? 0 : 1;
	return status;
}

static int16_t test_shark_random(zoo_state *test_state, int16_t max) {
	int index = shark_random_count++;
	int16_t value = (int16_t) zoo_random_next(&shark_random_seed, max);
	(void) test_state;
	if (index < (int) (sizeof(shark_random_max) / sizeof(shark_random_max[0]))) {
		shark_random_max[index] = max;
		shark_random_value[index] = value;
	}
	return value;
}

static int16_t test_lion_random(zoo_state *test_state, int16_t max) {
	int index = lion_random_count++;
	int16_t value = (int16_t) zoo_random_next(&lion_random_seed, max);
	(void) test_state;
	if (index < (int) (sizeof(lion_random_max) / sizeof(lion_random_max[0]))) {
		lion_random_max[index] = max;
		lion_random_value[index] = value;
	}
	return value;
}

static int16_t lion_signed_word(uint16_t value) {
	return value <= INT16_MAX ? (int16_t) value : (int16_t) ((int32_t) value - 65536);
}

static int16_t shark_signed_word(uint16_t value) {
	return value <= INT16_MAX ? (int16_t) value : (int16_t) ((int32_t) value - 65536);
}

static void test_video_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	(void) driver;
	if (paused_missing_player_cell_capture_enabled && y == 9 && (x == 9 || x == 10)) {
		int offset;
		if (paused_missing_player_cell_event_count_value < PAUSED_MISSING_PLAYER_CELL_MAX_EVENTS) {
			offset = paused_missing_player_cell_event_count_value * 4;
			paused_missing_player_cell_events[offset] = x;
			paused_missing_player_cell_events[offset + 1] = y;
			paused_missing_player_cell_events[offset + 2] = color;
			paused_missing_player_cell_events[offset + 3] = character;
		} else {
			paused_missing_player_cell_event_overflow_value = 1;
		}
		paused_missing_player_cell_event_count_value++;
	}
	if (damage_reenter_cell_capture_enabled && x == 29 && y == 11) {
		if (damage_reenter_cell_event_count < DAMAGE_REENTER_CELL_MAX_EVENTS) {
			int offset = 2 + damage_reenter_cell_event_count * 4;
			damage_reenter_cell_outputs[offset] = x;
			damage_reenter_cell_outputs[offset + 1] = y;
			damage_reenter_cell_outputs[offset + 2] = color;
			damage_reenter_cell_outputs[offset + 3] = character;
		} else {
			damage_reenter_cell_event_overflow = 1;
		}
		damage_reenter_cell_event_count++;
	}
	if (slime_tick_cell_capture_enabled) {
		int offset = slime_tick_cell_capture_case_index * SLIME_TICK_CELL_OUTPUT_STRIDE;
		if (slime_tick_cell_event_count < SLIME_TICK_CELL_MAX_EVENTS) {
			int event_offset = offset + 3 + slime_tick_cell_event_count * SLIME_TICK_CELL_EVENT_FIELDS;
			slime_tick_cell_outputs[event_offset] = x;
			slime_tick_cell_outputs[event_offset + 1] = y;
			slime_tick_cell_outputs[event_offset + 2] = color;
			slime_tick_cell_outputs[event_offset + 3] = character;
		} else {
			slime_tick_cell_event_overflow = 1;
		}
		slime_tick_cell_event_count++;
		slime_tick_cell_outputs[offset + 1] = (int16_t) slime_tick_cell_event_count;
		slime_tick_cell_outputs[offset + 2] = (int16_t) slime_tick_cell_event_overflow;
	}
	/* BoardDrawTile(10, 10) emits the controlled cell at screen coordinate (9, 9). */
	if (door_touch_cell_capture_enabled && x == 9 && y == 9) {
		int offset = door_touch_cell_case_index * DOOR_TOUCH_CELL_OUTPUT_STRIDE;
		if (door_touch_cell_event_count < DOOR_TOUCH_CELL_MAX_EVENTS) {
			int event_offset = offset + 3 + door_touch_cell_event_count * DOOR_TOUCH_CELL_EVENT_FIELDS;
			door_touch_cell_outputs[event_offset] = x;
			door_touch_cell_outputs[event_offset + 1] = y;
			door_touch_cell_outputs[event_offset + 2] = color;
			door_touch_cell_outputs[event_offset + 3] = character;
		} else {
			door_touch_cell_event_overflow = 1;
		}
		door_touch_cell_event_count++;
		door_touch_cell_outputs[offset + 1] = (int16_t) door_touch_cell_event_count;
		door_touch_cell_outputs[offset + 2] = (int16_t) door_touch_cell_event_overflow;
	}
	/* BoardDrawTile(10, 10) emits the Scroll tile at screen coordinate (9, 9). */
	if (scroll_tick_cell_capture_enabled && x == 9 && y == 9) {
		int offset = scroll_tick_cell_case_index * SCROLL_TICK_CELL_OUTPUT_STRIDE;
		if (scroll_tick_cell_event_count < SCROLL_TICK_CELL_MAX_EVENTS) {
			int event_offset = offset + 3 + scroll_tick_cell_event_count * SCROLL_TICK_CELL_EVENT_FIELDS;
			scroll_tick_cell_outputs[event_offset] = x;
			scroll_tick_cell_outputs[event_offset + 1] = y;
			scroll_tick_cell_outputs[event_offset + 2] = color;
			scroll_tick_cell_outputs[event_offset + 3] = character;
		} else {
			scroll_tick_cell_event_overflow = 1;
		}
		scroll_tick_cell_event_count++;
		scroll_tick_cell_outputs[offset + 1] = (int16_t) scroll_tick_cell_event_count;
		scroll_tick_cell_outputs[offset + 2] = (int16_t) scroll_tick_cell_event_overflow;
	}
	if (spinning_gun_cell_capture_enabled
		&& x == spinning_gun_cell_target_x && y == spinning_gun_cell_target_y) {
		int offset = spinning_gun_cell_case_index * 5;
		if (spinning_gun_cell_event_count == 0) {
			spinning_gun_cell_outputs[offset + 1] = x;
			spinning_gun_cell_outputs[offset + 2] = y;
			spinning_gun_cell_outputs[offset + 3] = color;
			spinning_gun_cell_outputs[offset + 4] = character;
		} else {
			spinning_gun_cell_event_overflow = 1;
		}
		spinning_gun_cell_event_count++;
	}
	if (bomb_touch_cell_capture_enabled && x == 9 && y == 9) {
		if (bomb_touch_cell_event_count == 0) {
			bomb_touch_cell_outputs[1] = x;
			bomb_touch_cell_outputs[2] = y;
			bomb_touch_cell_outputs[3] = color;
			bomb_touch_cell_outputs[4] = character;
		} else {
			bomb_touch_cell_event_overflow = 1;
		}
		bomb_touch_cell_event_count++;
	}
	if (bomb_tick_cell_capture_enabled && x == 9 && y == 9) {
		if (bomb_tick_cell_event_count == 0) {
			bomb_tick_cell_outputs[1] = x;
			bomb_tick_cell_outputs[2] = y;
			bomb_tick_cell_outputs[3] = color;
			bomb_tick_cell_outputs[4] = character;
		} else {
			bomb_tick_cell_event_overflow = 1;
		}
		bomb_tick_cell_event_count++;
	}
	if (slime_touch_cell_capture_enabled && x == 10 && y == 9) {
		if (slime_touch_cell_event_count < 2) {
			int offset = 1 + slime_touch_cell_event_count * 4;
			slime_touch_cell_outputs[offset] = x;
			slime_touch_cell_outputs[offset + 1] = y;
			slime_touch_cell_outputs[offset + 2] = color;
			slime_touch_cell_outputs[offset + 3] = character;
		} else {
			slime_touch_cell_event_overflow = 1;
		}
		slime_touch_cell_event_count++;
	}
	if (torch_touch_cell_capture_enabled && x == 9 && y == 9) {
		int offset = torch_touch_cell_case_index * 5;
		if (torch_touch_cell_event_count == 0) {
			torch_touch_cell_outputs[offset + 1] = x;
			torch_touch_cell_outputs[offset + 2] = y;
			torch_touch_cell_outputs[offset + 3] = color;
			torch_touch_cell_outputs[offset + 4] = character;
		} else {
			torch_touch_cell_event_overflow = 1;
		}
		torch_touch_cell_event_count++;
	}
	if (terrain_touch_cell_capture_enabled && x == 10 && y == 9) {
		int offset = terrain_touch_cell_case_index * 5;
		if (terrain_touch_cell_event_count == 0) {
			terrain_touch_cell_outputs[offset + 1] = x;
			terrain_touch_cell_outputs[offset + 2] = y;
			terrain_touch_cell_outputs[offset + 3] = color;
			terrain_touch_cell_outputs[offset + 4] = character;
		} else {
			terrain_touch_cell_event_overflow = 1;
		}
		terrain_touch_cell_event_count++;
	}
	if (energizer_touch_cell_capture_enabled) {
		int expected_x = energizer_touch_cell_case_index == 2 ? 11 : 10;
		if (x == expected_x && y == 9) {
			int offset = energizer_touch_cell_case_index * 5;
			if (energizer_touch_cell_event_count == 0) {
				energizer_touch_cell_outputs[offset + 1] = x;
				energizer_touch_cell_outputs[offset + 2] = y;
				energizer_touch_cell_outputs[offset + 3] = color;
				energizer_touch_cell_outputs[offset + 4] = character;
			} else {
				energizer_touch_cell_event_overflow = 1;
			}
			energizer_touch_cell_event_count++;
		}
	}
	if (star_tick_cell_capture_enabled) {
		int base = star_tick_cell_case_index * STAR_TICK_CELL_OUTPUT_STRIDE;
		if (star_tick_cell_event_count < STAR_TICK_CELL_EVENT_CAPACITY) {
			int offset = base + 2 + (star_tick_cell_event_count * 4);
			star_tick_cell_outputs[offset] = x;
			star_tick_cell_outputs[offset + 1] = y;
			star_tick_cell_outputs[offset + 2] = color;
			star_tick_cell_outputs[offset + 3] = character;
		} else {
			star_tick_cell_event_overflow = 1;
		}
		star_tick_cell_event_count++;
	}
	if (duplicator_tick_cell_capture_enabled) {
		int case_base = duplicator_tick_cell_case_index * DUPLICATOR_TICK_CELL_OUTPUT_STRIDE;
		if (duplicator_tick_cell_event_count < DUPLICATOR_TICK_CELL_EVENT_CAPACITY) {
			int offset = case_base + 2 + (duplicator_tick_cell_event_count * 4);
			duplicator_tick_cell_outputs[offset] = x;
			duplicator_tick_cell_outputs[offset + 1] = y;
			duplicator_tick_cell_outputs[offset + 2] = color;
			duplicator_tick_cell_outputs[offset + 3] = character;
		} else {
			duplicator_tick_cell_event_overflow = 1;
		}
		duplicator_tick_cell_event_count++;
	}
	if (blink_wall_tick_cell_capture_enabled) {
		int case_base = blink_wall_tick_cell_case_index * BLINK_WALL_TICK_CELL_OUTPUT_STRIDE;
		if (blink_wall_tick_cell_event_count < BLINK_WALL_TICK_CELL_EVENT_CAPACITY) {
			int offset = case_base + 2 + (blink_wall_tick_cell_event_count * 4);
			blink_wall_tick_cell_outputs[offset] = x;
			blink_wall_tick_cell_outputs[offset + 1] = y;
			blink_wall_tick_cell_outputs[offset + 2] = color;
			blink_wall_tick_cell_outputs[offset + 3] = character;
		} else {
			blink_wall_tick_cell_event_overflow = 1;
		}
		blink_wall_tick_cell_event_count++;
	}
	if (transition_cell_capture_enabled) {
		if (transition_cell_case_index >= 0 && transition_cell_case_index < TRANSITION_CELL_CASE_COUNT
			&& transition_cell_event_count < TRANSITION_CELL_EVENT_CAPACITY) {
			int offset = ((transition_cell_case_index * TRANSITION_CELL_EVENT_CAPACITY)
				+ transition_cell_event_count) * 4;
			transition_cell_events[offset] = x;
			transition_cell_events[offset + 1] = y;
			transition_cell_events[offset + 2] = color;
			transition_cell_events[offset + 3] = character;
		} else {
			transition_cell_event_overflow = 1;
		}
		transition_cell_event_count++;
	}
	if (stat_move_cell_capture_enabled) {
		if (stat_move_cell_event_count < OOP_STAT_MOVE_CELL_EVENT_CAPACITY) {
			int offset = stat_move_cell_event_count * 4;
			stat_move_cell_events[offset] = x;
			stat_move_cell_events[offset + 1] = y;
			stat_move_cell_events[offset + 2] = color;
			stat_move_cell_events[offset + 3] = character;
		} else {
			stat_move_cell_event_overflow = 1;
		}
		stat_move_cell_event_count++;
	}
	if (oop_board_prepare_cell_capture_enabled) {
		if (oop_board_prepare_cell_event_count < OOP_BOARD_PREPARE_CELL_EVENT_CAPACITY) {
			int offset = oop_board_prepare_cell_event_count * 4;
			oop_board_prepare_cell_events[offset] = x;
			oop_board_prepare_cell_events[offset + 1] = y;
			oop_board_prepare_cell_events[offset + 2] = color;
			oop_board_prepare_cell_events[offset + 3] = character;
		} else {
			oop_board_prepare_cell_event_overflow = 1;
		}
		oop_board_prepare_cell_event_count++;
	}
	if (conveyor_tick_write_capture_enabled) {
		if (conveyor_tick_write_count < CONVEYOR_TICK_WRITE_CAPACITY) {
			int offset = conveyor_tick_write_count * CONVEYOR_TICK_WRITE_FIELD_COUNT;
			conveyor_tick_write_events[offset] = x;
			conveyor_tick_write_events[offset + 1] = y;
			conveyor_tick_write_events[offset + 2] = color;
			conveyor_tick_write_events[offset + 3] = 1;
			conveyor_tick_write_events[offset + 4] = character;
		} else {
			conveyor_tick_write_overflow = 1;
		}
		conveyor_tick_write_count++;
	}
	if (centipede_tick_write_capture_enabled) {
		if (centipede_tick_write_count < CENTIPEDE_TICK_WRITE_CAPACITY) {
			int offset = centipede_tick_write_count * CENTIPEDE_TICK_WRITE_FIELD_COUNT;
			centipede_tick_write_events[offset] = x;
			centipede_tick_write_events[offset + 1] = y;
			centipede_tick_write_events[offset + 2] = color;
			centipede_tick_write_events[offset + 3] = 1;
			centipede_tick_write_events[offset + 4] = character;
		} else {
			centipede_tick_write_overflow = 1;
		}
		centipede_tick_write_count++;
	}
	if (pushable_touch_cell_capture_enabled) {
		if (pushable_touch_cell_event_count < 4) {
			int offset = (pushable_touch_case_index * 16) + (pushable_touch_cell_event_count * 4);
			pushable_touch_video_outputs[offset] = x;
			pushable_touch_video_outputs[offset + 1] = y;
			pushable_touch_video_outputs[offset + 2] = color;
			pushable_touch_video_outputs[offset + 3] = character;
		} else {
			pushable_touch_cell_event_overflow = 1;
		}
		pushable_touch_cell_event_count++;
	}
	if (scroll_window_capture_enabled) {
		int case_base = scroll_window_case_index * SCROLL_WINDOW_CELL_STRIDE;
		if (x >= 0 && x < 80 && y >= 0 && y < 25) {
			int offset = ((int) y * 80 + x) * 2;
			scroll_window_screen[offset] = color;
			scroll_window_screen[offset + 1] = character;
		}
		if (scroll_window_cell_count < SCROLL_WINDOW_CELL_CAPACITY) {
			int base = 2 + (scroll_window_cell_count * 4);
			scroll_window_cell_outputs[case_base + base] = x;
			scroll_window_cell_outputs[case_base + base + 1] = y;
			scroll_window_cell_outputs[case_base + base + 2] = color;
			scroll_window_cell_outputs[case_base + base + 3] = character;
			scroll_window_cell_count++;
		} else {
			scroll_window_cell_overflow = 1;
		}
	}
	if (draw_surroundings_cell_capture_enabled) {
		if (draw_surroundings_cell_event_count < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY) {
			int offset = draw_surroundings_cell_event_count * 4;
			draw_surroundings_cell_events[offset] = x;
			draw_surroundings_cell_events[offset + 1] = y;
			draw_surroundings_cell_events[offset + 2] = color;
			draw_surroundings_cell_events[offset + 3] = character;
		} else {
			draw_surroundings_cell_event_overflow = 1;
		}
		draw_surroundings_cell_event_count++;
	}
	#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
	if (integrated_gameplay_cell_capture_enabled && x >= 0 && x < 60 && y >= 0 && y < 25) {
		int cell = (y * 60) + x;
		bool capture = true;
		if (integrated_gameplay_cell_coalesce_idempotent_writes) {
			if (integrated_gameplay_cell_screen_valid[cell]
				&& integrated_gameplay_cell_screen_color[cell] == color
				&& integrated_gameplay_cell_screen_character[cell] == character) {
				integrated_gameplay_cell_idempotent_write_count_value++;
				capture = false;
			} else {
				integrated_gameplay_cell_screen_valid[cell] = 1;
				integrated_gameplay_cell_screen_color[cell] = color;
				integrated_gameplay_cell_screen_character[cell] = character;
			}
		}
		if (!capture) {
			/* The screen already contains this exact attribute/glyph pair. */
		} else if (integrated_gameplay_cell_event_count_value < INTEGRATED_GAMEPLAY_CELL_EVENT_CAPACITY) {
			int32_t *event = integrated_gameplay_cell_events[
				integrated_gameplay_cell_event_count_value++];
			event[0] = x;
			event[1] = y;
			event[2] = color;
			event[3] = character;
			int32_t *context = integrated_gameplay_cell_context_events[
				integrated_gameplay_cell_event_count_value - 1];
			context[0] = state.world.info.current_board;
			context[1] = state.board.stats[0].x;
			context[2] = state.board.stats[0].y;
			context[3] = state.game_paused ? 1 : 0;
			context[4] = state.game_paused_blink ? 1 : 0;
			context[5] = state.game_tick_state;
			context[6] = state.current_stat_tick;
			context[7] = state.current_tick;
		} else {
			integrated_gameplay_cell_event_overflow_value = 1;
		}
	}
	#else
	(void) x;
	(void) y;
	(void) color;
	(void) character;
	#endif
	video_write_count++;
}

static void test_video_read(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t *color, uint8_t *character) {
	(void) driver;
	if (x < 0 || x >= 80 || y < 0 || y >= 25) {
		*color = 0;
		*character = 0;
		return;
	}
	*color = scroll_window_screen[((int) y * 80 + x) * 2];
	*character = scroll_window_screen[((int) y * 80 + x) * 2 + 1];
}

static void *test_video_store_display(zoo_video_driver *driver, int16_t x, int16_t y,
	int16_t width, int16_t height) {
	int16_t ix, iy;
	uint8_t *dst = scroll_window_display_copy;
	if (width != 50 || height != 19) return NULL;
	for (iy = 0; iy < height; iy++) {
		for (ix = 0; ix < width; ix++, dst += 2) {
			test_video_read(driver, x + ix, y + iy, dst, dst + 1);
		}
	}
	return scroll_window_display_copy;
}

#ifndef ZZT_INTEGRATED_GAMEPLAY_ONLY
/*
 * Test-only screen storage adapters. These mirror the default func_read/
 * func_write paths in zoo.c's zoo_store_display/zoo_restore_display helpers;
 * the window state machine and draw routines below are included directly from
 * LibZoo. They isolate the oracle from a host display device.
 */
void *zoo_store_display(zoo_state *test_state, int16_t x, int16_t y,
	int16_t width, int16_t height) {
	int16_t ix, iy;
	uint8_t *data, *dp;
	if (test_state->d_video->func_store_display != NULL) {
		return test_state->d_video->func_store_display(test_state->d_video, x, y, width, height);
	}
	if (test_state->d_video->func_read == NULL) return NULL;
	data = malloc(width * height * 2);
	if (data == NULL) return NULL;
	dp = data;
	for (iy = 0; iy < height; iy++) {
		for (ix = 0; ix < width; ix++, dp += 2) {
			test_state->d_video->func_read(test_state->d_video, x + ix, y + iy, dp, dp + 1);
		}
	}
	return data;
}

void zoo_restore_display(zoo_state *test_state, void *data, int16_t width, int16_t height,
	int16_t srcx, int16_t srcy, int16_t srcwidth, int16_t srcheight, int16_t dstx, int16_t dsty) {
	int16_t ix, iy;
	uint8_t *data8;
	if (test_state->d_video->func_restore_display != NULL) {
		return test_state->d_video->func_restore_display(test_state->d_video, data, width, height,
			srcx, srcy, srcwidth, srcheight, dstx, dsty);
	}
	if (data != NULL && test_state->d_video->func_write != NULL) {
		data8 = ((uint8_t *) data) + (srcy * width * 2) + (srcx * 2);
		for (iy = 0; iy < srcheight; iy++) {
			for (ix = 0; ix < srcwidth; ix++, data8 += 2) {
				test_state->d_video->func_write(test_state->d_video, dstx + ix, dsty + iy, data8[0], data8[1]);
			}
		}
	} else {
		for (iy = 1; iy <= srcheight; iy++) {
			for (ix = 1; ix <= srcwidth; ix++) {
				zoo_board_draw_tile(test_state, dstx + ix, dsty + iy);
			}
		}
	}
}

void zoo_free_display(zoo_state *test_state, void *data) {
	(void) test_state;
	if (data != NULL && data != scroll_window_display_copy) free(data);
}
#endif

static void test_transporter_tick_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	(void) driver;
	transporter_tick_write_count++;
	transporter_tick_write_x = x;
	transporter_tick_write_y = y;
	transporter_tick_write_color = color;
	transporter_tick_write_character = character;
}

static void test_player_glyph_tick_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	int offset;
	(void) driver;
	offset = player_glyph_write_count * 4;
	if (player_glyph_write_count < PLAYER_GLYPH_WRITE_CAPACITY) {
		player_glyph_write_events[offset] = x;
		player_glyph_write_events[offset + 1] = y;
		player_glyph_write_events[offset + 2] = color;
		player_glyph_write_events[offset + 3] = character;
	}
	player_glyph_write_count++;
}

static void test_message_video_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	(void) driver;
	if (y == 24 && x >= 0 && x < 60) {
		message_row_chars[x] = character;
		message_row_colors[x] = color;
		if (message_row_event_capture_enabled) {
			if (message_row_event_count < MESSAGE_TIMER_CELL_EVENT_CAPACITY) {
				int offset = message_row_event_count * 4;
				message_row_event_fields[offset] = x;
				message_row_event_fields[offset + 1] = y;
				message_row_event_fields[offset + 2] = color;
				message_row_event_fields[offset + 3] = character;
			} else {
				message_row_event_overflow = 1;
			}
			message_row_event_count++;
		}
	}
	video_write_count++;
}

static void test_sidebar_update(zoo_state *test_state, uint16_t flags) {
	(void) test_state;
	sidebar_update_count++;
	sidebar_update_flags = flags;
}

static void capture_window_append(const char *text) {
	if (capture_scroll_touch_lines && scroll_touch_line_count < 2) {
		strncpy(scroll_touch_lines[scroll_touch_line_count], text, 50);
		scroll_touch_lines[scroll_touch_line_count][50] = '\0';
		scroll_touch_line_count++;
	}
}

static void *board_close_oom_test_malloc(size_t size) {
	board_close_oom_test_malloc_calls++;
	board_close_oom_test_last_malloc_size = size;
	if (board_close_oom_test_fail_next_malloc) {
		board_close_oom_test_fail_next_malloc = 0;
		return NULL;
	}
	return malloc(size);
}

#define malloc board_close_oom_test_malloc
#include "../../third_party/libzoo/src/libzoo/zoo_game_io.c"
#undef malloc
#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
#include "../../third_party/libzoo/src/libzoo/zoo_callstack.c"
#include "../../third_party/libzoo/src/libzoo/zoo_editor_brd.c"
#include "../../third_party/libzoo/src/libzoo/zoo_high_scores.c"
#elif defined(ZZT_TEST_CALLSTACK)
#define zoo_call_push zoo_call_push_production
#define zoo_call_pop zoo_call_pop_production
#include "../../third_party/libzoo/src/libzoo/zoo_callstack.c"
#undef zoo_call_push
#undef zoo_call_pop
zoo_call *zoo_call_push_production(zoo_call_stack *stack, zoo_call_type type, uint8_t call_state);
void zoo_call_pop_production(zoo_call_stack *stack);
zoo_call *zoo_call_push(zoo_call_stack *stack, zoo_call_type type, uint8_t call_state) {
	return test_enable_production_callstack
		? zoo_call_push_production(stack, type, call_state) : NULL;
}
void zoo_call_pop(zoo_call_stack *stack) {
	zoo_call_pop_production(stack);
}
#endif
#include "../../third_party/libzoo/src/libzoo/zoo_io.c"
#define zoo_board_change zoo_board_change_actual
#include "../../third_party/libzoo/src/libzoo/zoo_game.c"
#undef zoo_board_change

/* Keep the Pascal BoardChange checkpoint at the same point in the touch path:
   after the target board opens and before the board-edge callback clears dx. */
void zoo_board_change_actual(zoo_state *test_state, int16_t board_id);
void zoo_board_change(zoo_state *test_state, int16_t board_id) {
	zoo_board_change_actual(test_state, board_id);
	if (integrated_capture_first_board_change_checkpoint && test_state == &state) {
		integrated_capture_first_board_change_checkpoint = false;
		if (capture_integrated_gameplay_snapshot(
				integrated_gameplay_snapshot_count_value, 'T', 2)) {
			integrated_board_change_checkpoint_captured = true;
		} else {
			integrated_board_change_checkpoint_failed = true;
		}
	}
}

#define zoo_window_append zoo_window_append_actual
#define zoo_window_append_pascal zoo_window_append_pascal_actual
#include "../../third_party/libzoo/src/libzoo/zoo_window.c"
#undef zoo_window_append_pascal
#undef zoo_window_append

#define zoo_window_open zoo_window_open_classic_actual
#include "../../third_party/libzoo/src/libzoo/zoo_window_classic.c"
#undef zoo_window_open

void zoo_window_append(zoo_text_window *window, const char *text) {
	capture_window_append(text);
	zoo_window_append_actual(window, text);
}

void zoo_window_append_pascal(zoo_state *test_state, zoo_text_window *window, const char *text) {
	capture_window_append(text);
	zoo_window_append_pascal_actual(test_state, window, text);
}

void zoo_window_open(zoo_state *test_state, zoo_text_window *window) {
	test_state->object_window = *window;
	test_state->object_window_request = true;
}

#include "../../third_party/libzoo/src/libzoo/zoo_elements.c"
#define zoo_input_update zoo_input_update_actual
#include "../../third_party/libzoo/src/libzoo/zoo_input.c"
#undef zoo_input_update

/* Test-only equivalent of the Pascal InputUpdate tape override. The hook is
   inactive for ordinary probes and changes only deterministic test input. */
void zoo_input_update(zoo_input_state *input) {
	char command;
	zoo_input_update_actual(input);
	if (integrated_player_save_prompt_active) {
		/* Prompt keys use the real UI/input queue; stop overriding after the
		   accepted/cancelled key so the next game-cycle poll can use its tape. */
		if (input->key_pressed == ZOO_KEY_ENTER || input->key_pressed == ZOO_KEY_ESCAPE)
			integrated_player_save_prompt_active = false;
		return;
	}
	if (!integrated_normalized_input_at_update
			|| integrated_normalized_input_tape == NULL
			|| integrated_normalized_input_tape_position >= integrated_normalized_input_tape_length) return;
	command = integrated_normalized_input_tape[integrated_normalized_input_tape_position];
	if (integrated_pause_transition_checkpoint_pending && state.game_paused && command == 'R') return;
	integrated_normalized_input_tape_position++;
	input->delta_x = 0;
	input->delta_y = 0;
	switch (command) {
		case 'U': input->delta_y = -1; break;
		case 'D': input->delta_y = 1; break;
		case 'L': input->delta_x = -1; break;
		case 'R': input->delta_x = 1; break;
		case 'T':
			/* Preserve Pascal's observable key byte in snapshots while translating
			   the same logical input to LibZoo's mapped torch action. */
			input->key_pressed = 'T';
			integrated_torch_action_pending = true;
			break;
		case 'N': input->key_pressed = 0; break;
		case 'P': input->key_pressed = 'P'; break;
		case 'S': case 'Q': input->key_pressed = command; break;
	}
}
#include "../../third_party/libzoo/src/libzoo/zoo_oop.c"
#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
#define zoo_sound_queue zoo_sound_queue_untraced
#endif
#include "../../third_party/libzoo/src/libzoo/zoo_sound.c"
#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
#undef zoo_sound_queue
void zoo_sound_queue(zoo_sound_state *sound, int16_t priority, const uint8_t *data, int16_t len) {
	int32_t *event;
	int index;
	zoo_sound_queue_untraced(sound, priority, data, len);
	if (!integrated_gameplay_sound_capture_enabled) return;
	if (integrated_gameplay_sound_event_count_value >= INTEGRATED_GAMEPLAY_SOUND_EVENT_CAPACITY
			|| len < 0 || len > 255 || sound->buffer_len < 0 || sound->buffer_len > 255) {
		integrated_gameplay_sound_event_overflow_value = 1;
		return;
	}
	event = integrated_gameplay_sound_events[integrated_gameplay_sound_event_count_value++];
	event[0] = priority;
	event[1] = len;
	for (index = 0; index < len; index++) event[2 + index] = data[index];
	event[257] = sound->current_priority;
	event[258] = sound->buffer_pos + 1;
	event[259] = sound->buffer_len;
	event[260] = sound->is_playing ? 1 : 0;
	for (index = 0; index < sound->buffer_len; index++) event[261 + index] = sound->buffer[index];
}
#endif
#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
/* Exercise the same public lifecycle calls used by the frontends. */
#define zoo_has_hsecs_elapsed zoo_has_hsecs_elapsed_host
#include "../../third_party/libzoo/src/libzoo/zoo.c"
#undef zoo_has_hsecs_elapsed

#include "../../third_party/libzoo/src/ui/zoo_ui_input.c"
#include "../../third_party/libzoo/src/ui/zoo_ui.c"
#include "../../third_party/libzoo/src/ui/zoo_ui_prompt.c"

static zoo_ui_state integrated_player_save_ui;
static zoo_io_driver integrated_player_save_io;
static uint8_t integrated_player_save_bytes[65536];
static int32_t integrated_player_save_action_output[4 * 36];
static char integrated_player_save_filename[ZOO_PATH_MAX + 1];
static size_t integrated_player_save_byte_count;
static int integrated_player_save_open_count;
static int integrated_player_save_close_count;

static size_t integrated_player_save_write(zoo_io_handle *handle, const uint8_t *bytes, size_t length) {
	size_t available = sizeof(integrated_player_save_bytes) - integrated_player_save_byte_count;
	if (length > available) {
		handle->io_result = ZOO_IO_ERROR_ACCESS_DENIED;
		return 0;
	}
	memcpy(integrated_player_save_bytes + integrated_player_save_byte_count, bytes, length);
	integrated_player_save_byte_count += length;
	return length;
}

static size_t integrated_player_save_putc(zoo_io_handle *handle, uint8_t value) {
	uint8_t byte = (uint8_t) value;
	return integrated_player_save_write(handle, &byte, 1);
}

static void integrated_player_save_close(zoo_io_handle *handle) {
	handle->opened = false;
	integrated_player_save_close_count++;
}

static zoo_io_handle integrated_player_save_open(zoo_io_driver *driver, const char *filename, zoo_io_mode mode) {
	zoo_io_handle handle;
	size_t length = 0;
	(void) driver;
	memset(&handle, 0, sizeof(handle));
	while (length < ZOO_PATH_MAX && filename[length] != '\0') {
		integrated_player_save_filename[length] = filename[length];
		length++;
	}
	integrated_player_save_filename[length] = '\0';
	if (mode != MODE_WRITE) {
		handle.io_result = ZOO_IO_ERROR_ACCESS_DENIED;
		return handle;
	}
	integrated_player_save_open_count++;
	handle.len_orig = sizeof(integrated_player_save_bytes);
	handle.len = handle.len_orig;
	handle.func_write = integrated_player_save_write;
	handle.func_putc = integrated_player_save_putc;
	handle.func_close = integrated_player_save_close;
	handle.opened = true;
	return handle;
}

static zoo_tick_retval integrated_player_save_host_frame(void) {
	zoo_tick_retval result;
	int immediate_count = 0;
	int16_t frame_start_tick = state.current_tick;
	zoo_ui_tick(&integrated_player_save_ui);
	do {
		result = zoo_tick(&state);
		/* Return at each original zero-speed cycle boundary so the deterministic
		   S/Q tape and direct-Pascal cycle checkpoints share the same schedule. */
		if (result == RETURN_IMMEDIATE && state.current_tick != frame_start_tick) {
			return RETURN_NEXT_CYCLE;
		}
		if (result == RETURN_IMMEDIATE && ++immediate_count >= 32) return ERROR;
	} while (result == RETURN_IMMEDIATE);
	return result;
}

static void integrated_player_save_queue_key(uint16_t key) {
	zoo_ui_input_key(&state, &integrated_player_save_ui.input, key, true);
	zoo_ui_input_key(&state, &integrated_player_save_ui.input, key, false);
}

static int integrated_player_save_case(int case_index, bool escape, bool empty, bool edit) {
	static const char save_name[] = "PLY";
	static const char edited_save_name[] = "PLS";
	const char *expected_save_name = edit ? edited_save_name : save_name;
	zoo_tick_retval first_result, action_result, prompt_result, final_result;
	zoo_tick_retval post_save_cycle_result;
	int32_t *row = integrated_player_save_action_output + case_index * 36;
	int16_t initial_tick;
	int16_t oracle_route_id = case_index == 3 ? 9 : (case_index == 1 ? 10 : 11);
	int key_index;
	int expected_saves = (!escape && !empty) ? 1 : 0;
	int expected_name = (!escape && !empty) ? 1 : 0;

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(&integrated_player_save_io, 0, sizeof(integrated_player_save_io));
	memset(integrated_player_save_bytes, 0, sizeof(integrated_player_save_bytes));
	memset(integrated_player_save_filename, 0, sizeof(integrated_player_save_filename));
	integrated_player_save_byte_count = 0;
	integrated_player_save_open_count = 0;
	integrated_player_save_close_count = 0;
	integrated_normalized_input_at_update = false;
	integrated_normalized_input_tape = NULL;
	integrated_normalized_input_tape_length = 0;
	force_elapsed_for_tick_check = true;
	state.d_video = &video;
	state.d_io = &integrated_player_save_io;
	state.d_io->func_open_file = integrated_player_save_open;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	/* EDSAVE explicitly seeds the Pascal sound globals before entering the
	   original loop; mirror those inputs for the full-state differential. */
	zoo_sound_state_init(&state.sound);
	state.sound.enabled = false;
	state.sound.current_priority = -1;
	state.sound.duration_counter = 1;
	video.func_write = test_video_write;
	if (edit) {
		/* The Pascal probe enters this route after assigning a 20-byte name,
		 * then WorldCreate and a shorter assignment retain the string tail. */
		zoo_io_pstring_assign_pascal(state.world.info.name,
			sizeof(state.world.info.name) - 1, state.world.info.io_name_data,
			&state.world.info.io_name_length, &state.world.info.io_name_valid,
			"ABCDEFGHIJKLMNOPQRST", 20);
	}
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.game_state = GS_PLAY;
	state.world.info.health = 100;
	/* Keep a distinct production-only resume assertion in the first route; the
	   three Pascal differentials use WorldCreate's zero torch-tick default. */
	state.world.info.torch_ticks = (case_index == 0) ? 1 : 0;
	state.world.info.is_save = edit;
	if (edit) {
		/* Match EDSAVE's second empty board record and Pascal short-string tail. */
		state.world.board_count = 1;
		state.world.board_len[1] = 0;
		state.world.board_data[1] = NULL;
		state.world.board_external[1] = true;
		zoo_io_pstring_assign_pascal(state.world.info.name,
			sizeof(state.world.info.name) - 1, state.world.info.io_name_data,
			&state.world.info.io_name_length, &state.world.info.io_name_valid,
			"ORIGINAL", 8);
	} else {
		strncpy(state.world.info.name, "ORIGINAL", sizeof(state.world.info.name) - 1);
	}
	strncpy(state.saved_game_filename, edit ? "OLDNAME" : "SAVED", sizeof(state.saved_game_filename) - 1);
	if (!edit) {
		state.board.stat_count = 0;
		state.board.stats[0].x = 10;
		state.board.stats[0].y = 10;
		state.board.stats[0].cycle = 1;
		state.board.stats[0].under.element = ZOO_E_EMPTY;
		state.board.stats[0].under.color = 0;
		state.board.tiles[10][10].element = ZOO_E_PLAYER;
		state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	}
	state.tick_speed = 0;
	zoo_ui_init(&integrated_player_save_ui, &state);
	zoo_game_start(&state, GS_PLAY);
	if (case_index == 3) {
		/* Match the direct-Pascal controlled boundary setup for the keyboard
		 * save route; two real host frames cross CurrentTick 420 -> 1. */
		state.current_tick = 419;
	}
	state.game_paused = false;
	initial_tick = state.current_tick;
	if (case_index != 0 && !capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'P', oracle_route_id)) return 4;
	if (case_index != 0) {
		integrated_fixed_clock_enabled = true;
		integrated_fixed_clock_hsecs = 24;
	}
	integrated_normalized_input_at_update = true;
	integrated_normalized_input_tape = "SQ";
	integrated_normalized_input_tape_length = 2;
	integrated_normalized_input_tape_position = 0;
	integrated_player_save_prompt_active = false;

	first_result = integrated_player_save_host_frame();
	if (case_index != 0 && !capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'C', oracle_route_id * 10 + 1)) return 5;
	action_result = integrated_player_save_host_frame();
	row[0] = case_index;
	row[1] = first_result;
	row[2] = action_result;
	row[3] = state.game_action_requested;
	row[4] = state.game_tick_state;
	row[5] = state.call_stack.call != NULL ? state.call_stack.call->type : -1;
	if (first_result != RETURN_NEXT_CYCLE || action_result != RETURN_NEXT_FRAME
		|| state.game_action_requested != ZOO_GAME_ACTION_SAVE_WORLD
		|| state.game_tick_state != 2 || state.call_stack.call == NULL) return 10 + case_index;

	integrated_player_save_prompt_active = true;
	prompt_result = integrated_player_save_host_frame();
	row[6] = prompt_result;
	row[7] = state.game_action_requested;
	row[8] = state.call_stack.call != NULL ? state.call_stack.call->type : -1;
	if (prompt_result != RETURN_NEXT_FRAME || state.game_action_requested != ZOO_GAME_ACTION_NONE
		|| state.call_stack.call == NULL || state.call_stack.call->type != CALLBACK) return 20 + case_index;

	if (escape) {
		integrated_player_save_queue_key(ZOO_KEY_ESCAPE);
		post_save_cycle_result = integrated_player_save_host_frame();
	} else {
		if (empty) {
			for (key_index = 0; key_index < 8; key_index++) {
				integrated_player_save_queue_key(ZOO_KEY_BACKSPACE);
				if (integrated_player_save_host_frame() != RETURN_NEXT_FRAME) return 30 + case_index;
			}
		} else {
			for (key_index = 0; save_name[key_index] != '\0'; key_index++) {
				integrated_player_save_queue_key((uint8_t) save_name[key_index]);
				if (integrated_player_save_host_frame() != RETURN_NEXT_FRAME) return 40 + case_index;
			}
			if (edit) {
				integrated_player_save_queue_key(ZOO_KEY_LEFT);
				if (integrated_player_save_host_frame() != RETURN_NEXT_FRAME) return 45 + case_index;
				integrated_player_save_queue_key('S');
				if (integrated_player_save_host_frame() != RETURN_NEXT_FRAME) return 46 + case_index;
			}
		}
		integrated_player_save_queue_key(ZOO_KEY_ENTER);
		post_save_cycle_result = integrated_player_save_host_frame();
	}
	if (case_index != 0 && !capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'F', oracle_route_id)) return 6;
	/* The direct Pascal tape continues with Q after the second-cycle snapshot.
	   The native frontends consume that key while opening the confirmation and
	   report its accepted result through this shared engine resolver. */
	zoo_game_resolve_end_play(&state, true, state.game_paused);
	final_result = post_save_cycle_result;
	row[9] = final_result;
	row[10] = integrated_player_save_open_count;
	row[11] = integrated_player_save_close_count;
	row[12] = (int32_t) integrated_player_save_byte_count;
	row[13] = state.current_stat_tick;
	row[14] = state.world.info.torch_ticks;
	row[15] = state.input.key_pressed;
	row[16] = state.input.key_buffer_count;
	row[17] = state.current_tick;
	row[18] = state.world.info.is_save ? 1 : 0;
	row[19] = state.world.info.health;
	row[20] = state.board.stats[0].x;
	row[21] = state.board.stats[0].y;
	row[22] = state.world.info.current_board;
	row[23] = state.world.board_count;
	row[24] = state.game_paused ? 1 : 0;
	row[25] = state.board.stats[0].cycle;
	row[26] = state.world.info.score;
	row[27] = state.world.info.ammo;
	row[28] = state.world.info.gems;
	row[29] = state.world.info.torches;
	row[30] = state.world.info.torch_ticks;
	row[31] = state.world.info.energizer_ticks;
	row[32] = initial_tick;
	row[33] = state.current_tick >= initial_tick
		? state.current_tick - initial_tick : (420 - initial_tick) + state.current_tick;
	row[34] = state.game_play_exit_requested ? 1 : 0;
	row[35] = post_save_cycle_result;
	if (final_result != RETURN_NEXT_CYCLE) return 150 + (int) final_result;
	if (integrated_player_save_open_count != expected_saves
		|| integrated_player_save_close_count != expected_saves) return 54 + case_index;
	if (expected_saves && integrated_player_save_byte_count <= 514) return 58 + case_index;
	if (expected_saves && strcmp(integrated_player_save_filename, edit ? "PLS.SAV" : "PLY.SAV") != 0)
		return 62 + case_index;
	if (expected_saves && strcmp(state.saved_game_filename, expected_save_name) != 0)
		return 66 + case_index;
	if (!expected_name && strcmp(state.saved_game_filename, edit ? "OLDNAME" : "SAVED") != 0)
		return 60 + case_index;
	if (strcmp(state.world.info.name, "ORIGINAL") != 0
		|| state.current_stat_tick != 0 || row[33] != 2 || !state.game_play_exit_requested
		|| post_save_cycle_result != RETURN_NEXT_CYCLE || state.world.info.torch_ticks != 0
		|| state.input.key_buffer_count != 0
		|| state.call_stack.call != NULL) return 70 + case_index;
	integrated_fixed_clock_enabled = false;
	return 0;
}

int32_t run_integrated_player_save_action_checks(void) {
	int result;
	memset(integrated_player_save_action_output, 0, sizeof(integrated_player_save_action_output));
	/* The preceding main replay owns the same generic snapshot buffer. Reuse its
	   full state schema here after that replay has already been consumed. */
	memset(integrated_gameplay_snapshots, 0, sizeof(integrated_gameplay_snapshots));
	memset(integrated_gameplay_snapshot_lengths, 0, sizeof(integrated_gameplay_snapshot_lengths));
	memset(integrated_gameplay_checkpoint_headers, 0, sizeof(integrated_gameplay_checkpoint_headers));
	integrated_gameplay_snapshot_count_value = 0;
	integrated_gameplay_cell_event_count_value = 0;
	integrated_gameplay_cell_event_overflow_value = 0;
	integrated_gameplay_sound_event_count_value = 0;
	integrated_gameplay_sound_event_overflow_value = 0;
	integrated_gameplay_cell_capture_enabled = false;
	integrated_gameplay_sound_capture_enabled = false;
	result = integrated_player_save_case(0, false, false, false);
	if (result != 0) return result;
	result = integrated_player_save_case(1, false, true, true);
	if (result != 0) return result;
	result = integrated_player_save_case(2, true, false, true);
	if (result != 0) return result;
	result = integrated_player_save_case(3, false, false, true);
	if (result != 0) return result;
	return 0;
}

uint32_t integrated_player_save_action_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_player_save_action_output;
}

uint32_t integrated_player_save_action_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_player_save_bytes;
}

uint32_t integrated_player_save_action_bytes_length(void) {
	return (uint32_t) integrated_player_save_byte_count;
}

uint32_t integrated_player_save_action_filename_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_player_save_filename;
}

static uint16_t transition_table_outputs[2 * ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT + 2];

uint32_t transition_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) transition_cell_events;
}

uint32_t transition_cell_counts_ptr(void) {
	return (uint32_t) (uintptr_t) transition_cell_counts;
}

uint32_t transition_cell_overflows_ptr(void) {
	return (uint32_t) (uintptr_t) transition_cell_overflows;
}

int32_t run_transition_cell_capture_checks(void) {
	int16_t x, y, index;
	uint16_t cell;
	static const uint8_t elements[4] = {
		ZOO_E_EMPTY, ZOO_E_NORMAL, ZOO_E_SOLID, ZOO_E_TEXT_WHITE
	};

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(transition_cell_events, 0, sizeof(transition_cell_events));
	memset(transition_cell_counts, 0, sizeof(transition_cell_counts));
	memset(transition_cell_overflows, 0, sizeof(transition_cell_overflows));
	state.d_video = &video;
	video.func_write = test_video_write;
	video.monochrome = false;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.board.info.is_dark = false;
	state.world.info.torch_ticks = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	for (x = 1; x <= ZOO_BOARD_WIDTH; x++) {
		for (y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			zoo_tile *tile = &state.board.tiles[x][y];
			tile->element = elements[(x * 7 + y * 13) % 4];
			tile->color = (uint8_t) ((x * 3 + y * 5) & 0xFF);
		}
	}
	for (index = 0; index < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; index++) {
		cell = (uint16_t) ((index * 37) % (ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT));
		state.transition_order[index] = cell;
	}

	transition_cell_capture_enabled = 1;
	transition_cell_case_index = 0;
	transition_cell_event_count = 0;
	transition_cell_event_overflow = 0;
	zoo_board_draw_fill_transition(&state, 0x44);
	transition_cell_counts[0] = (int16_t) transition_cell_event_count;
	transition_cell_overflows[0] = (int16_t) transition_cell_event_overflow;

	transition_cell_case_index = 1;
	transition_cell_event_count = 0;
	transition_cell_event_overflow = 0;
	zoo_board_draw_transition(&state);
	transition_cell_counts[1] = (int16_t) transition_cell_event_count;
	transition_cell_overflows[1] = (int16_t) transition_cell_event_overflow;
	transition_cell_capture_enabled = 0;
	return 0;
}

uint32_t transition_table_output_ptr(void) {
	return (uint32_t) (uintptr_t) transition_table_outputs;
}

int32_t run_transition_table_capture_checks(void) {
	int16_t index;
	uint16_t cell;

	memset(&state, 0, sizeof(state));
	state.random_seed = 0;
	zoo_transition_table_init(&state);
	for (index = 0; index < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; index++) {
		cell = state.transition_order[index];
		transition_table_outputs[index * 2] = (uint16_t) (cell % ZOO_BOARD_WIDTH + 1);
		transition_table_outputs[index * 2 + 1] = (uint16_t) (cell / ZOO_BOARD_WIDTH + 1);
	}
	transition_table_outputs[2 * ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT] =
		(uint16_t) (state.random_seed & 0xFFFFu);
	transition_table_outputs[2 * ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT + 1] =
		(uint16_t) (state.random_seed >> 16);
	return 0;
}
#endif

bool zoo_has_hsecs_elapsed(zoo_state *test_state, int16_t *counter, int16_t value) {
	if (!force_elapsed_for_tick_check) return false;
	if (integrated_fixed_clock_enabled) {
		int16_t difference = (int16_t) ((integrated_fixed_clock_hsecs - *counter + 6000) % 6000);
		if (difference < value) return false;
		*counter = integrated_fixed_clock_hsecs;
	} else if (integrated_schedule_enabled) {
		int16_t current_hsecs = (int16_t) ((integrated_elapsed_nanos / 10000000) % 6000);
		int16_t difference = (int16_t) ((current_hsecs - *counter + 6000) % 6000);
		integrated_elapsed_nanos += 54924578;
		/* Existing zero-speed replay fixtures deliberately model immediate
		   polling; positive-speed F07 uses the staged Pascal clock threshold. */
		if (integrated_configured_tick_speed == 0) {
			*counter = current_hsecs;
			return true;
		}
		if (difference < value) return false;
		*counter = current_hsecs;
	} else {
		*counter = (int16_t) (test_state->time_elapsed / 10);
	}
	(void) value;
	return true;
}

void *memcpy(void *dest, const void *src, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	const uint8_t *s = (const uint8_t *) src;
	size_t i;
	for (i = 0; i < count; i++) d[i] = s[i];
	return dest;
}

void *memset(void *dest, int value, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	size_t i;
	for (i = 0; i < count; i++) d[i] = (uint8_t) value;
	return dest;
}

void *memmove(void *dest, const void *src, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	const uint8_t *s = (const uint8_t *) src;
	size_t i;
	if (d < s) {
		for (i = 0; i < count; i++) d[i] = s[i];
	} else if (d > s) {
		for (i = count; i > 0; i--) d[i - 1] = s[i - 1];
	}
	return dest;
}

size_t strlen(const char *text) {
	const char *end = text;
	while (*end != '\0') end++;
	return (size_t) (end - text);
}

size_t strnlen(const char *text, size_t limit) {
	size_t length = 0;
	while (length < limit && text[length] != '\0') length++;
	return length;
}

int strcmp(const char *left, const char *right) {
	while (*left == *right && *left != '\0') {
		left++;
		right++;
	}
	return (int) (uint8_t) *left - (int) (uint8_t) *right;
}

int strncmp(const char *left, const char *right, size_t count) {
	size_t i;
	for (i = 0; i < count; i++) {
		uint8_t a = (uint8_t) left[i];
		uint8_t b = (uint8_t) right[i];
		if (a != b || a == 0) return (int) a - (int) b;
	}
	return 0;
}

int memcmp(const void *left, const void *right, size_t count) {
	const uint8_t *a = (const uint8_t *) left;
	const uint8_t *b = (const uint8_t *) right;
	size_t i;
	for (i = 0; i < count; i++) {
		if (a[i] != b[i]) return (int) a[i] - (int) b[i];
	}
	return 0;
}

char *strncpy(char *dest, const char *src, size_t count) {
	size_t i = 0;
	while (i < count && src[i] != '\0') {
		dest[i] = src[i];
		i++;
	}
	while (i < count) dest[i++] = '\0';
	return dest;
}

char *strncat(char *dest, const char *src, size_t count) {
	size_t end = strlen(dest);
	size_t i = 0;
	while (i < count && src[i] != '\0') {
		dest[end + i] = src[i];
		i++;
	}
	dest[end + i] = '\0';
	return dest;
}

char *strchr(const char *text, int value) {
	while (*text != '\0') {
		if ((uint8_t) *text == (uint8_t) value) return (char *) text;
		text++;
	}
	return value == 0 ? (char *) text : NULL;
}

static void reset_movement_state(const char *script) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	stat_move_cell_capture_enabled = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	state.d_video = &video;
	state.board.stat_count = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[1].data = (char *) script;
	state.board.stats[1].data_len = (int16_t) strlen(script);
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[10][10].color = 0x2A;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	video_write_count = 0;
}

static int check_move(const char *script) {
	int16_t position = 0;
	reset_movement_state(script);
	zoo_oop_execute(&state, 1, &position, "Test");
	if (state.board.stats[1].x != 11) return 100 + state.board.stats[1].x;
	if (state.board.stats[1].y != 10) return 200 + state.board.stats[1].y;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 2;
	if (state.board.tiles[11][10].element != ZOO_E_OBJECT
		|| state.board.tiles[11][10].color != 0x0A) return 3;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x31) return 4;
	if (video_write_count != 2) return 5;
	if (state.board.stats[1].cycle != 0) return 6;
	return 0;
}

static int check_push_move(const char *script) {
	int16_t position = 0;
	reset_movement_state(script);
	state.board.tiles[11][10].element = ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x0E;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0x70;
	zoo_oop_execute(&state, 1, &position, "Test");
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 2;
	if (state.board.tiles[11][10].element != ZOO_E_OBJECT
		|| state.board.tiles[11][10].color != 0x0A) return 3;
	if (state.board.tiles[12][10].element != ZOO_E_BOULDER
		|| state.board.tiles[12][10].color != 0x0E) return 4;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x0E) return 5;
	if (video_write_count != 4 || state.board.stats[1].cycle != 0) return 6;
	return 0;
}

static int check_boulder_chain(const char *script) {
	int16_t position = 0;
	reset_movement_state(script);
	state.board.tiles[11][10].element = ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x0E;
	state.board.tiles[12][10].element = ZOO_E_BOULDER;
	state.board.tiles[12][10].color = 0x0E;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0x70;
	zoo_oop_execute(&state, 1, &position, "Test");
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 2;
	if (state.board.tiles[11][10].element != ZOO_E_OBJECT
		|| state.board.tiles[11][10].color != 0x0A) return 3;
	if (state.board.tiles[12][10].element != ZOO_E_BOULDER
		|| state.board.tiles[13][10].element != ZOO_E_BOULDER) return 4;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x0E) return 5;
	if (video_write_count != 6 || state.board.stats[1].cycle != 0) return 6;
	return 0;
}

static int check_blocked_boulder_chain(const char *script, bool is_try) {
	int16_t position = 0;
	reset_movement_state(script);
	state.board.tiles[11][10].element = ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x0E;
	state.board.tiles[12][10].element = ZOO_E_SOLID;
	state.board.tiles[12][10].color = 0x0F;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0x70;
	zoo_oop_execute(&state, 1, &position, "Test");
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_OBJECT
		|| state.board.tiles[11][10].element != ZOO_E_BOULDER
		|| state.board.tiles[12][10].element != ZOO_E_SOLID) return 2;
	if (video_write_count != 0) return 3;
	if (is_try) {
		if (state.board.stats[1].cycle != 5) return 4;
	} else if (state.board.stats[1].cycle != 0 || position != 0) {
		return 5;
	}
	return 0;
}

static int check_slider_move(const char *script, uint8_t slider_element, int16_t dx, int16_t dy, bool should_push) {
	int16_t position = 0;
	int16_t target_x = (int16_t) (10 + dx);
	int16_t target_y = (int16_t) (10 + dy);
	int16_t next_x = (int16_t) (target_x + dx);
	int16_t next_y = (int16_t) (target_y + dy);
	reset_movement_state(script);
	state.board.tiles[target_x][target_y].element = slider_element;
	state.board.tiles[target_x][target_y].color = 0x0E;
	state.board.tiles[next_x][next_y].element = ZOO_E_EMPTY;
	state.board.tiles[next_x][next_y].color = 0x70;
	zoo_oop_execute(&state, 1, &position, "Test");
	if (should_push) {
		if (state.board.stats[1].x != target_x || state.board.stats[1].y != target_y) return 1;
		if (state.board.tiles[10][10].element != ZOO_E_EMPTY
			|| state.board.tiles[10][10].color != 0x70) return 2;
		if (state.board.tiles[target_x][target_y].element != ZOO_E_OBJECT
			|| state.board.tiles[target_x][target_y].color != 0x0A) return 3;
		if (state.board.tiles[next_x][next_y].element != slider_element
			|| state.board.tiles[next_x][next_y].color != 0x0E) return 4;
		if (state.board.stats[1].under.element != ZOO_E_EMPTY
			|| state.board.stats[1].under.color != 0x0E) return 5;
		if (video_write_count != 4 || state.board.stats[1].cycle != 0) return 6;
	} else {
		if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10) return 7;
		if (state.board.tiles[10][10].element != ZOO_E_OBJECT
			|| state.board.tiles[10][10].color != 0x2A) return 8;
		if (state.board.tiles[target_x][target_y].element != slider_element
			|| state.board.tiles[next_x][next_y].element != ZOO_E_EMPTY) return 9;
		if (video_write_count != 0 || state.board.stats[1].cycle != 5) return 10;
	}
	return 0;
}

static void reset_duplicator_limit_state(int16_t stat_count) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.sound.current_priority = -1;
	state.board.stat_count = stat_count;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].p1 = 5;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].cycle = 4;
	state.board.stats[2].under.element = ZOO_E_EMPTY;
	state.board.stats[2].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_DUPLICATOR;
	state.board.tiles[10][10].color = 0x0E;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].color = 0x2A;
	state.board.tiles[9][10].element = ZOO_E_EMPTY;
	state.board.tiles[9][10].color = 0x70;
	video_write_count = 0;
}

static int check_duplicator_stat_limit(void) {
	reset_duplicator_limit_state(ZOO_MAX_STAT - 1);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	if (state.board.stat_count != ZOO_MAX_STAT) return 1;
	if (state.board.tiles[9][10].element != ZOO_E_OBJECT
		|| state.board.tiles[9][10].color != 0x2A) return 2;
	if (state.board.stats[ZOO_MAX_STAT].x != 9
		|| state.board.stats[ZOO_MAX_STAT].y != 10
		|| state.board.stats[ZOO_MAX_STAT].cycle != 4) return 3;

	reset_duplicator_limit_state(ZOO_MAX_STAT);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	if (state.board.stat_count != ZOO_MAX_STAT) return 4;
	if (state.board.tiles[9][10].element != ZOO_E_EMPTY
		|| state.board.tiles[9][10].color != 0x70) return 5;
	return 0;
}

static void reset_pusher_chain_state(bool blocked) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.board.stat_count = 2;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].step_x = 1;
	state.board.stats[2].follower = -1;
	state.board.stats[2].leader = -1;
	state.board.stats[2].under.element = ZOO_E_EMPTY;
	state.board.stats[2].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_PUSHER;
	state.board.tiles[10][10].color = 0x0F;
	state.board.tiles[11][10].element = ZOO_E_PUSHER;
	state.board.tiles[11][10].color = 0x0F;
	state.board.tiles[12][10].element = ZOO_E_BOULDER;
	state.board.tiles[12][10].color = 0x0E;
	state.board.tiles[13][10].element = blocked ? ZOO_E_SOLID : ZOO_E_EMPTY;
	state.board.tiles[13][10].color = blocked ? 0x0F : 0x70;
	state.board.tiles[14][10].element = ZOO_E_EMPTY;
	state.board.tiles[14][10].color = 0x70;
	video_write_count = 0;
}

static int check_pusher_chain(void) {
	reset_pusher_chain_state(false);
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	if (state.board.stats[1].x != 11 || state.board.stats[2].x != 12) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].element != ZOO_E_PUSHER
		|| state.board.tiles[12][10].element != ZOO_E_PUSHER
		|| state.board.tiles[13][10].element != ZOO_E_BOULDER) return 2;

	reset_pusher_chain_state(true);
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	if (state.board.stats[1].x != 10 || state.board.stats[2].x != 11) return 3;
	if (state.board.tiles[10][10].element != ZOO_E_PUSHER
		|| state.board.tiles[11][10].element != ZOO_E_PUSHER
		|| state.board.tiles[12][10].element != ZOO_E_BOULDER
		|| state.board.tiles[13][10].element != ZOO_E_SOLID) return 4;
	return 0;
}

static void capture_push_tick_state(int16_t *out, int16_t case_id, int16_t extra_stat_id) {
	int16_t stat_id, x, i;
	*out++ = case_id;
	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 3; stat_id++) {
		const zoo_stat *stat = stat_id == 3 && extra_stat_id > 0
			? &state.board.stats[extra_stat_id] : &state.board.stats[stat_id];
		bool present = stat_id <= state.board.stat_count
			&& (stat_id != 3 || extra_stat_id > 0);
		if (present) {
			*out++ = stat->x;
			*out++ = stat->y;
			*out++ = stat->step_x;
			*out++ = stat->step_y;
			*out++ = stat->cycle;
			*out++ = stat->p1;
			*out++ = stat->p2;
			*out++ = stat->p3;
			*out++ = stat->follower;
			*out++ = stat->leader;
			*out++ = stat->under.element;
			*out++ = stat->under.color;
		} else {
			for (i = 0; i < 12; i++) *out++ = -1;
		}
	}
	for (x = 9; x <= 14; x++) {
		*out++ = state.board.tiles[x][10].element;
		*out++ = state.board.tiles[x][10].color;
	}
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 16; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
}

static void reset_duplicator_capture_state(int16_t stat_count, uint8_t source_element) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.sound.current_priority = -1;
	state.board.stat_count = stat_count;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].cycle = 9;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.stats[1].p1 = 5;
	state.board.stats[1].p2 = 2;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_DUPLICATOR;
	state.board.tiles[10][10].color = 0x0E;
	state.board.tiles[11][10].element = source_element;
	state.board.tiles[11][10].color = 0x2A;
	state.board.tiles[9][10].element = ZOO_E_EMPTY;
	state.board.tiles[9][10].color = 0x70;
	if (source_element == ZOO_E_OBJECT) {
		state.board.stats[2].x = 11;
		state.board.stats[2].y = 10;
		state.board.stats[2].cycle = 4;
		state.board.stats[2].p1 = 6;
		state.board.stats[2].p2 = 7;
		state.board.stats[2].p3 = 8;
		state.board.stats[2].step_x = -1;
		state.board.stats[2].step_y = 1;
		state.board.stats[2].follower = -1;
		state.board.stats[2].leader = -1;
		state.board.stats[2].under.element = ZOO_E_EMPTY;
		state.board.stats[2].under.color = 0x70;
	}
	video_write_count = 0;
}

static void begin_duplicator_tick_cell_capture(int case_index) {
	duplicator_tick_cell_case_index = case_index;
	duplicator_tick_cell_event_count = 0;
	duplicator_tick_cell_event_overflow = 0;
	duplicator_tick_cell_capture_enabled = true;
}

static void end_duplicator_tick_cell_capture(void) {
	int base = duplicator_tick_cell_case_index * DUPLICATOR_TICK_CELL_OUTPUT_STRIDE;
	duplicator_tick_cell_capture_enabled = false;
	duplicator_tick_cell_outputs[base] = duplicator_tick_cell_event_count;
	duplicator_tick_cell_outputs[base + 1] = duplicator_tick_cell_event_overflow;
}

int32_t run_duplicator_tick_capture_checks(void) {
	memset(duplicator_tick_cell_outputs, 0, sizeof(duplicator_tick_cell_outputs));
	reset_duplicator_capture_state(2, ZOO_E_OBJECT);
	state.board.stats[1].p1 = 4;
	begin_duplicator_tick_cell_capture(0);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[0], 1, 0);

	reset_duplicator_capture_state(2, ZOO_E_OBJECT);
	begin_duplicator_tick_cell_capture(1);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[PUSH_DUP_TICK_OUTPUT_STRIDE], 2, 3);

	reset_duplicator_capture_state(1, ZOO_E_BOULDER);
	begin_duplicator_tick_cell_capture(2);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[2 * PUSH_DUP_TICK_OUTPUT_STRIDE], 3, 0);

	reset_duplicator_capture_state(ZOO_MAX_STAT - 1, ZOO_E_OBJECT);
	begin_duplicator_tick_cell_capture(3);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[3 * PUSH_DUP_TICK_OUTPUT_STRIDE], 4, ZOO_MAX_STAT);

	reset_duplicator_capture_state(ZOO_MAX_STAT, ZOO_E_OBJECT);
	begin_duplicator_tick_cell_capture(4);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[4 * PUSH_DUP_TICK_OUTPUT_STRIDE], 5, 0);

	reset_duplicator_capture_state(1, ZOO_E_PLAYER);
	state.board.stats[0].x = 11;
	state.board.stats[0].y = 10;
	begin_duplicator_tick_cell_capture(5);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[5 * PUSH_DUP_TICK_OUTPUT_STRIDE], 6, 0);

	reset_duplicator_capture_state(2, ZOO_E_OBJECT);
	state.board.tiles[9][10].element = ZOO_E_SOLID;
	state.board.tiles[9][10].color = 0x0F;
	begin_duplicator_tick_cell_capture(6);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	end_duplicator_tick_cell_capture();
	capture_push_tick_state(&duplicator_tick_outputs[6 * PUSH_DUP_TICK_OUTPUT_STRIDE], 7, 0);

	reset_duplicator_capture_state(2, ZOO_E_OBJECT);
	state.board.stats[0].x = 9;
	state.board.stats[0].y = 10;
	state.board.tiles[9][10].element = ZOO_E_PLAYER;
	state.board.tiles[9][10].color = 0x1F;
	test_enable_production_callstack = true;
	begin_duplicator_tick_cell_capture(7);
	zoo_element_defs[ZOO_E_DUPLICATOR].tick_func(&state, 1);
	if (state.error_value != 0) {
		end_duplicator_tick_cell_capture();
		test_enable_production_callstack = false;
		return 100 - state.error_value;
	}
	{
		zoo_tick_retval tick_result = zoo_tick(&state);
		test_enable_production_callstack = false;
		/* Match Pascal's completed callback draw after its production OOP continuation. */
		end_duplicator_tick_cell_capture();
		if (tick_result != RETURN_IMMEDIATE) return 10 + (int32_t) tick_result;
	}
	if (state.error_value != 0) return 200 - state.error_value;
	if (state.call_stack.call != NULL || state.call_stack.curr_call != NULL) return 2;
	capture_push_tick_state(&duplicator_tick_outputs[7 * PUSH_DUP_TICK_OUTPUT_STRIDE], 8, 0);
	return 0;
}

int32_t run_pusher_tick_capture_checks(void) {
	reset_pusher_chain_state(false);
	state.sound.current_priority = -1;
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	capture_push_tick_state(&pusher_tick_outputs[0], 1, 0);

	reset_pusher_chain_state(true);
	state.sound.current_priority = -1;
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	capture_push_tick_state(&pusher_tick_outputs[PUSH_DUP_TICK_OUTPUT_STRIDE], 2, 0);

	reset_pusher_chain_state(false);
	state.sound.current_priority = -1;
	state.board.stats[1].step_x = -1;
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	capture_push_tick_state(&pusher_tick_outputs[2 * PUSH_DUP_TICK_OUTPUT_STRIDE], 3, 0);

	reset_pusher_chain_state(false);
	state.sound.current_priority = -1;
	state.board.stats[1].step_y = 1;
	zoo_element_defs[ZOO_E_PUSHER].tick_func(&state, 2);
	capture_push_tick_state(&pusher_tick_outputs[3 * PUSH_DUP_TICK_OUTPUT_STRIDE], 4, 0);
	return 0;
}

uint32_t pusher_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) pusher_tick_outputs;
}

uint32_t duplicator_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) duplicator_tick_outputs;
}

uint32_t duplicator_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) duplicator_tick_cell_outputs;
}

static void reset_pushable_touch_capture_state(int case_index, uint8_t element,
	bool blocked, bool recursive, bool transporter, bool destructible_stat,
	bool player_exclusion, bool water_target) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.sound.current_priority = -1;
	state.world.info.health = 100;
	state.board.stats[0].x = 10;
	state.board.stats[0].y = 10;
	state.board.stats[1].x = 255;
	state.board.stats[1].y = 255;
	state.board.tiles[10][10].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].color = 0x1F;
	state.board.tiles[11][10].element = element;
	state.board.tiles[11][10].color = element == ZOO_E_BOULDER ? 0x0E : 0x0F;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0x70;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0x70;
	state.board.tiles[15][10].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[11][11].element = ZOO_E_EMPTY;
	state.board.tiles[11][11].color = 0x70;
	if (transporter) {
		state.board.stat_count = (case_index == 9 || case_index == 10) ? 2 : 1;
		state.board.stats[1].x = 12;
		state.board.stats[1].y = 10;
		state.board.stats[1].step_x = case_index == 8 ? -1 : 1;
		state.board.stats[1].step_y = 0;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0;
		state.board.tiles[12][10].element = ZOO_E_TRANSPORTER;
		state.board.tiles[12][10].color = 0x2A;
		if (case_index == 9 || case_index == 10) {
			state.board.stats[2].x = 13;
			state.board.stats[2].y = 10;
			state.board.stats[2].step_x = case_index == 9 ? -1 : 1;
			state.board.stats[2].step_y = 0;
			state.board.stats[2].under.element = ZOO_E_EMPTY;
			state.board.stats[2].under.color = 0;
			state.board.tiles[13][10].element = ZOO_E_TRANSPORTER;
			state.board.tiles[13][10].color = 0x2A;
		} else if (case_index == 11) {
			state.board.tiles[13][10].element = ZOO_E_SOLID;
			state.board.tiles[13][10].color = 0x0F;
		}
	}
	if (destructible_stat) {
		state.board.stat_count = 1;
		state.board.stats[1].x = 12;
		state.board.stats[1].y = 10;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0x70;
		state.board.tiles[12][10].element = ZOO_E_BULLET;
		state.board.tiles[12][10].color = zoo_element_defs[ZOO_E_BULLET].color;
	}
	if (player_exclusion) {
		state.board.stats[0].x = 12;
		state.board.stats[0].y = 10;
		state.board.stats[0].under.element = ZOO_E_EMPTY;
		state.board.stats[0].under.color = 0x70;
		state.board.tiles[10][10].element = ZOO_E_EMPTY;
		state.board.tiles[10][10].color = 0x70;
		state.board.tiles[12][10].element = ZOO_E_PLAYER;
		state.board.tiles[12][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
		state.board.tiles[13][10].element = ZOO_E_SOLID;
		state.board.tiles[13][10].color = 0x0F;
	}
	if (water_target) {
		state.board.tiles[12][10].element = ZOO_E_WATER;
		state.board.tiles[12][10].color = zoo_element_defs[ZOO_E_WATER].color;
	}
	if (blocked) {
		state.board.tiles[12][10].element = ZOO_E_SOLID;
		state.board.tiles[12][10].color = 0x0F;
	} else if (recursive) {
		state.board.tiles[12][10].element = ZOO_E_BOULDER;
		state.board.tiles[12][10].color = 0x0E;
	}
	video_write_count = 0;
	pushable_touch_case_index = case_index;
	pushable_touch_cell_event_count = 0;
}

static void capture_pushable_touch_state(int16_t *out, int16_t case_id,
	int16_t delta_x, int16_t delta_y) {
	int16_t x, i;
	*out++ = case_id;
	*out++ = delta_x;
	*out++ = delta_y;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.world.info.health;
	for (x = 10; x <= 14; x++) {
		*out++ = state.board.tiles[x][10].element;
		*out++ = state.board.tiles[x][10].color;
	}
	*out++ = state.board.tiles[11][11].element;
	*out++ = state.board.tiles[11][11].color;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].step_x;
	*out++ = state.board.stats[1].step_y;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].step_x;
	*out++ = state.board.stats[2].step_y;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 16; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
	*out++ = video_write_count;
	for (i = 0; i < 16; i++) {
		*out++ = i / 4 < pushable_touch_cell_event_count
			? pushable_touch_video_outputs[(pushable_touch_case_index * 16) + i] : -1;
	}
}

int32_t run_pushable_touch_capture_checks(void) {
	int case_index;
	pushable_touch_cell_event_overflow = 0;
	for (case_index = 0; case_index < PUSHABLE_TOUCH_CASE_COUNT; case_index++) {
		int16_t delta_x = pushable_touch_deltas_x[case_index];
		int16_t delta_y = pushable_touch_deltas_y[case_index];
		bool blocked = case_index == 1;
		bool recursive = case_index == 2;
		bool transporter = case_index >= 7 && case_index <= 11;
		bool destructible_stat = case_index == 12;
		bool player_exclusion = case_index == 13;
		bool water_target = case_index == 14;
		int16_t *out;
		uint8_t element = pushable_touch_elements[case_index];
		reset_pushable_touch_capture_state(case_index, element, blocked, recursive,
			transporter, destructible_stat, player_exclusion, water_target);
		if (case_index == 15) {
			state.board.tiles[12][10].element = ZOO_E_BREAKABLE;
			state.board.tiles[12][10].color = zoo_element_defs[ZOO_E_BREAKABLE].color;
		}
		pushable_touch_cell_capture_enabled = 1;
		if (zoo_element_defs[element].touch_func == NULL) {
			pushable_touch_cell_capture_enabled = 0;
			return 1;
		}
		zoo_element_defs[element].touch_func(&state, 11, 10, 0,
			&delta_x, &delta_y);
		pushable_touch_cell_capture_enabled = 0;
		out = &pushable_touch_outputs[case_index * PUSHABLE_TOUCH_OUTPUT_STRIDE];
		capture_pushable_touch_state(out, (int16_t) (case_index + 1), delta_x, delta_y);
	}
	return pushable_touch_cell_event_overflow ? 2 : 0;
}

uint32_t pushable_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) pushable_touch_outputs;
}

int32_t pushable_touch_output_count(void) {
	return PUSHABLE_TOUCH_CASE_COUNT * PUSHABLE_TOUCH_OUTPUT_STRIDE;
}

static void reset_bullet_tick_state(uint8_t target_element, uint8_t target_color) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.board.stat_count = 1;
	state.current_stat_tick = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].p1 = 1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_BULLET;
	state.board.tiles[10][10].color = 0x2E;
	state.sound.current_priority = -1;
	state.sound.is_playing = false;
	state.sound.block_queueing = false;
	state.board.tiles[11][10].element = target_element;
	state.board.tiles[11][10].color = target_color;
	state.board.tiles[9][10].element = ZOO_E_EMPTY;
	state.board.tiles[9][10].color = 0x70;
	state.board.tiles[10][9].element = ZOO_E_EMPTY;
	state.board.tiles[10][9].color = 0x70;
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0x70;
	video_write_count = 0;
}

static void set_bullet_stat_target(uint8_t element, uint8_t color, char *script) {
	zoo_stat *target = &state.board.stats[2];
	*target = zoo_stat_template_default;
	target->x = 11;
	target->y = 10;
	target->p2 = 0;
	target->data_pos = 0;
	target->data = script;
	target->data_len = script != NULL ? (int16_t) strlen(script) : 0;
	state.board.stat_count = 2;
	state.current_stat_tick = 2;
	state.board.tiles[11][10].element = element;
	state.board.tiles[11][10].color = color;
}

static void capture_bullet_tick_output(int row, int event_stat_id) {
	int16_t *out = &bullet_tick_outputs[row * 32];
	int i;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].step_x;
	*out++ = state.board.stats[1].step_y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.tiles[9][10].element;
	*out++ = state.board.tiles[9][10].color;
	*out++ = state.board.tiles[10][9].element;
	*out++ = state.board.tiles[10][9].color;
	*out++ = state.board.tiles[10][11].element;
	*out++ = state.board.tiles[10][11].color;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.score;
	*out++ = event_stat_id > 0 ? state.board.stats[event_stat_id].data_pos : -1;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 10; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
}

static int check_bullet_tick(void) {
	static char shot_script[] = "#CYCLE 3\r#END\r:SHOT\r#CYCLE 9\r#END\r";
	static char no_shot_script[] = "#CYCLE 3\r#END\r";
	reset_bullet_tick_state(ZOO_E_EMPTY, 0x70);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(0, -1);
	if (state.board.stats[1].x != 11 || state.board.stats[1].step_x != 1) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 2;
	if (state.board.tiles[11][10].element != ZOO_E_BULLET
		|| state.board.tiles[11][10].color != 0x0E) return 3;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x70) return 4;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 5;

	reset_bullet_tick_state(ZOO_E_WATER, 0x4D);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(1, -1);
	if (state.board.stats[1].x != 11) return 5;
	if (state.board.tiles[11][10].element != ZOO_E_BULLET
		|| state.board.tiles[11][10].color != 0x4E) return 6;
	if (state.board.stats[1].under.element != ZOO_E_WATER
		|| state.board.stats[1].under.color != 0x4D) return 7;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 8;

	reset_bullet_tick_state(ZOO_E_RICOCHET, 0x0F);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(2, -1);
	if (state.board.stats[1].x != 9 || state.board.stats[1].step_x != -1) return 8;
	if (state.board.tiles[11][10].element != ZOO_E_RICOCHET
		|| state.board.tiles[9][10].element != ZOO_E_BULLET) return 9;
	if (state.sound.current_priority != 1 || state.sound.buffer_len != 2
		|| state.sound.buffer[0] != 249 || state.sound.buffer[1] != 1) return 22;

	reset_bullet_tick_state(ZOO_E_SOLID, 0x0F);
	state.board.tiles[10][11].element = ZOO_E_RICOCHET;
	state.board.tiles[10][11].color = 0x0F;
	state.board.tiles[10][9].color = 0x70;
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(3, -1);
	if (state.board.stats[1].x != 10) return 10;
	if (state.board.stats[1].y != 9) return 11;
	if (state.board.stats[1].step_x != 0) return 12;
	if (state.board.stats[1].step_y != -1) return 13;
	if (state.board.tiles[10][11].element != ZOO_E_RICOCHET
		|| state.board.tiles[10][9].element != ZOO_E_BULLET) return 14;
	if (state.sound.current_priority != 1 || state.sound.buffer_len != 2
		|| state.sound.buffer[0] != 249 || state.sound.buffer[1] != 1) return 23;

	reset_bullet_tick_state(ZOO_E_SOLID, 0x0F);
	state.board.tiles[10][9].element = ZOO_E_RICOCHET;
	state.board.tiles[10][9].color = 0x0F;
	state.board.tiles[10][11].color = 0x70;
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(4, -1);
	if (state.board.stats[1].x != 10) return 15;
	if (state.board.stats[1].y != 11) return 16;
	if (state.board.stats[1].step_x != 0) return 17;
	if (state.board.stats[1].step_y != 1) return 18;
	if (state.board.tiles[10][9].element != ZOO_E_RICOCHET
		|| state.board.tiles[10][11].element != ZOO_E_BULLET) return 19;
	if (state.sound.current_priority != 1 || state.sound.buffer_len != 2
		|| state.sound.buffer[0] != 249 || state.sound.buffer[1] != 1) return 24;

	reset_bullet_tick_state(ZOO_E_SOLID, 0x0F);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(5, -1);
	if (state.board.stat_count != 0 || state.current_stat_tick != 0) return 20;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].element != ZOO_E_SOLID) return 21;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 25;

	reset_bullet_tick_state(ZOO_E_BREAKABLE, 0x2E);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(6, -1);
	if (state.board.stat_count != 0 || state.board.tiles[11][10].element != ZOO_E_EMPTY) return 26;

	reset_bullet_tick_state(ZOO_E_LION, 0x0C);
	state.board.stats[1].p1 = 0;
	set_bullet_stat_target(ZOO_E_LION, 0x0C, NULL);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(7, -1);
	if (state.world.info.score != zoo_element_defs[ZOO_E_LION].score_value
		|| state.board.stat_count != 0) return 27;

	reset_bullet_tick_state(ZOO_E_OBJECT, 0x2A);
	set_bullet_stat_target(ZOO_E_OBJECT, 0x2A, shot_script);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(8, 1);
	if (state.board.stat_count != 1 || state.board.stats[1].data_pos <= 0) return 28;

	reset_bullet_tick_state(ZOO_E_SCROLL, 0x1F);
	set_bullet_stat_target(ZOO_E_SCROLL, 0x1F, shot_script);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(9, 1);
	if (state.board.stat_count != 1 || state.board.stats[1].data_pos <= 0) return 29;

	reset_bullet_tick_state(ZOO_E_OBJECT, 0x2A);
	set_bullet_stat_target(ZOO_E_OBJECT, 0x2A, no_shot_script);
	zoo_element_defs[ZOO_E_BULLET].tick_func(&state, 1);
	capture_bullet_tick_output(10, 1);
	if (state.board.stat_count != 1 || state.board.stats[1].data_pos != 0) return 30;
	return 0;
}

int32_t run_bullet_tick_capture_checks(void) {
	return check_bullet_tick();
}

uint32_t bullet_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) bullet_tick_outputs;
}

static void reset_conveyor_state(uint8_t conveyor_element, int boulder_index, uint8_t boulder_color) {
	static const int8_t diagonal_x[8] = {-1, 0, 1, 1, 1, 0, -1, -1};
	static const int8_t diagonal_y[8] = {1, 1, 1, 0, -1, -1, -1, 0};
	int i;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.board.stat_count = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = conveyor_element;
	state.board.tiles[10][10].color = 0x07;
	for (i = 0; i < 8; i++) {
		state.board.tiles[10 + diagonal_x[i]][10 + diagonal_y[i]].element = ZOO_E_EMPTY;
		state.board.tiles[10 + diagonal_x[i]][10 + diagonal_y[i]].color = 0x70;
	}
	state.board.tiles[10 + diagonal_x[boulder_index]][10 + diagonal_y[boulder_index]].element = ZOO_E_BOULDER;
	state.board.tiles[10 + diagonal_x[boulder_index]][10 + diagonal_y[boulder_index]].color = boulder_color;
	video_write_count = 0;
	conveyor_tick_write_capture_enabled = 0;
	conveyor_tick_write_count = 0;
	conveyor_tick_write_overflow = 0;
	memset(conveyor_tick_write_events, 0, sizeof(conveyor_tick_write_events));
}

static int check_conveyor_rotation(void) {
	reset_conveyor_state(ZOO_E_CONVEYOR_CW, 0, 0x1E);
	zoo_element_defs[ZOO_E_CONVEYOR_CW].tick_func(&state, 1);
	if (state.board.tiles[9][10].element != ZOO_E_BOULDER
		|| state.board.tiles[9][10].color != 0x1E) return 1;
	if (state.board.tiles[9][11].element != ZOO_E_EMPTY) return 2;
	/* The adjacent empty tile rotates into the boulder's old slot. */
	if (state.board.tiles[9][11].color != 0x70) return 3;

	reset_conveyor_state(ZOO_E_CONVEYOR_CCW, 7, 0x2E);
	zoo_element_defs[ZOO_E_CONVEYOR_CCW].tick_func(&state, 1);
	if (state.board.tiles[9][11].element != ZOO_E_BOULDER
		|| state.board.tiles[9][11].color != 0x2E) return 4;
	if (state.board.tiles[9][10].element != ZOO_E_EMPTY) return 5;
	if (state.board.tiles[9][10].color != 0x70) return 6;
	return 0;
}

static uint8_t setup_conveyor_matrix_case(int16_t case_id) {
	static const int8_t diagonal_x[8] = {-1, 0, 1, 1, 1, 0, -1, -1};
	static const int8_t diagonal_y[8] = {1, 1, 1, 0, -1, -1, -1, 0};
	uint8_t conveyor_element = ZOO_E_CONVEYOR_CW;
	int16_t i;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.current_tick = 0;
	state.board.stat_count = 1;
	for (i = 0; i < CONVEYOR_TICK_STAT_COUNT; i++) {
		state.board.stats[i].follower = -1;
		state.board.stats[i].leader = -1;
		state.board.stats[i].under.element = ZOO_E_EMPTY;
		state.board.stats[i].under.color = 0x70;
	}
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].cycle = zoo_element_defs[conveyor_element].cycle;
	state.board.tiles[10][10].element = conveyor_element;
	state.board.tiles[10][10].color = 0x07;
	for (i = 0; i < 8; i++) {
		int16_t x = 10 + diagonal_x[i];
		int16_t y = 10 + diagonal_y[i];
		state.board.tiles[x][y].element = ZOO_E_EMPTY;
		state.board.tiles[x][y].color = 0x70;
	}
	if (case_id == 1 || case_id == 4 || case_id == 5) {
		state.board.tiles[10 + diagonal_x[0]][10 + diagonal_y[0]].element = ZOO_E_BOULDER;
		state.board.tiles[10 + diagonal_x[0]][10 + diagonal_y[0]].color = 0x1E;
	}
	if (case_id == 2) {
		conveyor_element = ZOO_E_CONVEYOR_CCW;
		state.board.tiles[10][10].element = conveyor_element;
		state.board.stats[1].cycle = zoo_element_defs[conveyor_element].cycle;
		state.board.tiles[10 + diagonal_x[7]][10 + diagonal_y[7]].element = ZOO_E_BOULDER;
		state.board.tiles[10 + diagonal_x[7]][10 + diagonal_y[7]].color = 0x2E;
	}
	if (case_id == 3) {
		zoo_stat *bomb = &state.board.stats[2];
		state.board.stat_count = 2;
		bomb->x = 10 + diagonal_x[0];
		bomb->y = 10 + diagonal_y[0];
		bomb->cycle = zoo_element_defs[ZOO_E_BOMB].cycle;
		bomb->p1 = 2;
		bomb->p2 = 3;
		bomb->p3 = 4;
		state.board.tiles[bomb->x][bomb->y].element = ZOO_E_BOMB;
		state.board.tiles[bomb->x][bomb->y].color = 0x2A;
	}
	if (case_id == 4) {
		state.board.tiles[10 + diagonal_x[1]][10 + diagonal_y[1]].element = ZOO_E_SOLID;
		state.board.tiles[10 + diagonal_x[1]][10 + diagonal_y[1]].color = 0x1F;
	}
	if (case_id == 5) {
		state.board.tiles[10 + diagonal_x[7]][10 + diagonal_y[7]].element = ZOO_E_SOLID;
		state.board.tiles[10 + diagonal_x[7]][10 + diagonal_y[7]].color = 0x0B;
	}
	if (case_id == 6) {
		for (i = 0; i < 8; i++) {
			int16_t x = 10 + diagonal_x[i];
			int16_t y = 10 + diagonal_y[i];
			state.board.tiles[x][y].element = ZOO_E_SOLID;
			state.board.tiles[x][y].color = 0x10 + i;
		}
	}
	if (case_id == 7) {
		state.board.tiles[10 + diagonal_x[0]][10 + diagonal_y[0]].element = ZOO_E_BOULDER;
		state.board.tiles[10 + diagonal_x[0]][10 + diagonal_y[0]].color = 0x1E;
		state.board.tiles[10 + diagonal_x[1]][10 + diagonal_y[1]].element = ZOO_E_BOULDER;
		state.board.tiles[10 + diagonal_x[1]][10 + diagonal_y[1]].color = 0x2E;
	}
	video_write_count = 0;
	conveyor_tick_write_capture_enabled = 0;
	conveyor_tick_write_count = 0;
	conveyor_tick_write_overflow = 0;
	memset(conveyor_tick_write_events, 0, sizeof(conveyor_tick_write_events));
	return conveyor_element;
}

static void capture_conveyor_tick_state(int16_t case_id, int16_t direction) {
	static const int8_t diagonal_x[8] = {-1, 0, 1, 1, 1, 0, -1, -1};
	static const int8_t diagonal_y[8] = {1, 1, 1, 0, -1, -1, -1, 0};
	int16_t *out = &conveyor_tick_outputs[(case_id - 1) * CONVEYOR_TICK_OUTPUT_STRIDE];
	int16_t i, stat_id;
	*out++ = case_id;
	*out++ = direction;
	*out++ = state.board.stat_count;
	for (stat_id = 0; stat_id < CONVEYOR_TICK_STAT_COUNT; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->step_x;
		*out++ = stat->step_y;
		*out++ = stat->cycle;
		*out++ = stat->p1;
		*out++ = stat->p2;
		*out++ = stat->p3;
		*out++ = stat->follower;
		*out++ = stat->leader;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	for (i = 0; i < 8; i++) {
		int16_t x = 10 + diagonal_x[i];
		int16_t y = 10 + diagonal_y[i];
		*out++ = state.board.tiles[x][y].element;
		*out++ = state.board.tiles[x][y].color;
	}
	*out++ = conveyor_tick_write_overflow;
	*out++ = conveyor_tick_write_count;
	for (i = 0; i < CONVEYOR_TICK_WRITE_CAPACITY; i++) {
		int field;
		for (field = 0; field < CONVEYOR_TICK_WRITE_FIELD_COUNT; field++) {
			*out++ = i < conveyor_tick_write_count && !conveyor_tick_write_overflow
				? conveyor_tick_write_events[i * CONVEYOR_TICK_WRITE_FIELD_COUNT + field] : -1;
		}
	}
}

int32_t run_conveyor_tick_capture_checks(void) {
	int16_t case_id;
	for (case_id = 1; case_id <= CONVEYOR_TICK_CASE_COUNT; case_id++) {
		int16_t direction = case_id == 2 ? -1 : 1;
		uint8_t conveyor_element = setup_conveyor_matrix_case(case_id);
		conveyor_tick_write_capture_enabled = 1;
		zoo_element_defs[conveyor_element].tick_func(&state, 1);
		conveyor_tick_write_capture_enabled = 0;
		if (conveyor_tick_write_overflow || conveyor_tick_write_count > CONVEYOR_TICK_WRITE_CAPACITY) {
			return 60 + case_id;
		}
		capture_conveyor_tick_state(case_id, direction);
	}
	return 0;
}

uint32_t conveyor_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) conveyor_tick_outputs;
}

static int check_bomb_countdown(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_random = test_zero_random;
	state.board.stat_count = 1;
	state.current_stat_tick = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].p1 = 2;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_BOMB;
	state.board.tiles[10][10].color = 0x0E;
	video_write_count = 0;

	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	if (state.board.stats[1].p1 != 1 || state.board.stat_count != 1) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_BOMB) return 2;
	if (state.sound.buffer_len != 12 || state.sound.buffer[0] != 96) return 3;

	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	if (state.board.stat_count != 0 || state.current_stat_tick != 1) return 4;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 5;
	return 0;
}

static void reset_bomb_tick_capture_state(int16_t fuse) {
	int16_t x, y;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_random = test_four_random;
	state.current_stat_tick = 1;
	for (x = 5; x <= 15; x++) {
		for (y = 5; y <= 15; y++) {
			state.board.tiles[x][y].element = ZOO_E_SOLID;
			state.board.tiles[x][y].color = 0x46;
		}
	}
	state.board.stat_count = 1;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].cycle = 6;
	state.board.stats[1].p1 = fuse;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_BOMB;
	state.board.tiles[10][10].color = 0x28;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x50;
	state.sound.current_priority = -1;
	video_write_count = 0;
}

static void capture_bomb_tick_state(int16_t case_id) {
	int16_t *out = &bomb_tick_outputs[(case_id - 1) * 23];
	int i;
	*out++ = case_id;
	*out++ = state.board.stat_count;
	if (state.board.stat_count > 0) {
		*out++ = state.board.stats[1].p1;
		*out++ = state.board.stats[1].under.element;
		*out++ = state.board.stats[1].under.color;
	} else {
		*out++ = -1;
		*out++ = -1;
		*out++ = -1;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 12; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
}

int32_t run_bomb_tick_capture_checks(void) {
	reset_bomb_tick_capture_state(0);
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	capture_bomb_tick_state(1);

	reset_bomb_tick_capture_state(4);
	bomb_tick_cell_event_count = 0;
	bomb_tick_cell_event_overflow = 0;
	bomb_tick_cell_capture_enabled = true;
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	bomb_tick_cell_capture_enabled = false;
	bomb_tick_cell_outputs[0] = bomb_tick_cell_event_count;
	if (bomb_tick_cell_event_count != 1 || bomb_tick_cell_event_overflow) return 80;
	capture_bomb_tick_state(2);

	reset_bomb_tick_capture_state(3);
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	capture_bomb_tick_state(3);
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	state.sound.is_playing = false;
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	capture_bomb_tick_state(4);
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	capture_bomb_tick_state(5);

	reset_bomb_tick_capture_state(-1);
	zoo_element_defs[ZOO_E_BOMB].tick_func(&state, 1);
	capture_bomb_tick_state(6);
	return 0;
}

uint32_t bomb_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) bomb_tick_outputs;
}

uint32_t bomb_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) bomb_tick_cell_outputs;
}

static void capture_bomb_touch_state(int row, int16_t dx, int16_t dy) {
	int16_t *out = &bomb_touch_outputs[row * 28];
	int i;
	*out++ = state.board.stats[1].p1;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.stat_count > 1 ? state.board.stats[2].x : -1;
	*out++ = state.board.stat_count > 1 ? state.board.stats[2].y : -1;
	*out++ = state.board.stat_count > 1 ? state.board.stats[2].p2 : -1;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 10; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
	*out++ = dx;
	*out++ = dy;
}

static int check_bomb_touch(void) {
	static const char expected_message[] = "Bomb activated!";
	static const uint8_t expected_sound[] = { 0x30, 0x01, 0x35, 0x01, 0x40, 0x01, 0x45, 0x01, 0x50, 0x01 };
	int16_t dx = 1;
	int16_t dy = 0;
	int i;
	reset_movement_state("");
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.board.stats[1].p1 = 0;
	state.board.stats[1].data = NULL;
	state.board.stats[1].data_len = 0;
	state.board.tiles[10][10].element = ZOO_E_BOMB;
	state.board.tiles[10][10].color = 0x28;
	state.tick_duration = 4;
	state.sound.current_priority = -1;

	bomb_touch_cell_event_count = 0;
	bomb_touch_cell_event_overflow = 0;
	bomb_touch_cell_capture_enabled = true;
	zoo_element_defs[ZOO_E_BOMB].touch_func(&state, 10, 10, 0, &dx, &dy);
	bomb_touch_cell_capture_enabled = false;
	bomb_touch_cell_outputs[0] = bomb_touch_cell_event_count;
	if (bomb_touch_cell_event_count != 1 || bomb_touch_cell_event_overflow) return 80;
	if (state.board.stats[1].p1 != 9) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_BOMB
		|| state.board.tiles[10][10].color != 0x28) return 2;
	if (state.board.info.io_message_length != sizeof(expected_message) - 1)
		return 100 + state.board.info.io_message_length;
	for (i = 0; i < (int) sizeof(expected_message) - 1; i++) {
		if (state.board.info.message[i] != expected_message[i]) return 20 + i;
	}
	if (state.board.info.message[sizeof(expected_message) - 1] != '\0') return 40;
	if (state.board.stat_count != 2 || state.board.stats[2].x != 0
		|| state.board.stats[2].y != 0 || state.board.stats[2].p2 != 40) return 3;
	if (state.sound.current_priority != 4 || state.sound.buffer_len != sizeof(expected_sound)) return 4;
	for (i = 0; i < (int) sizeof(expected_sound); i++) {
		if (state.sound.buffer[i] != expected_sound[i]) return 50 + i;
	}
	if (dx != 1 || dy != 0) return 5;
	capture_bomb_touch_state(0, dx, dy);

	reset_movement_state("");
	state.board.stats[1].p1 = 9;
	state.board.stats[1].data = NULL;
	state.board.stats[1].data_len = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_BOMB;
	state.board.tiles[10][10].color = 0x28;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	state.sound.current_priority = -1;
	dx = 1;
	dy = 0;

	zoo_element_defs[ZOO_E_BOMB].touch_func(&state, 10, 10, 0, &dx, &dy);
	if (state.board.stats[1].p1 != 9 || state.board.stats[1].x != 11
		|| state.board.stats[1].y != 10) return 6;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 7;
	if (state.board.tiles[11][10].element != ZOO_E_BOMB
		|| state.board.tiles[11][10].color != 0x08) return 8;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x31) return 9;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 10;
	if (dx != 1 || dy != 0) return 11;
	capture_bomb_touch_state(1, dx, dy);

	reset_movement_state("");
	state.board.stats[1].p1 = 9;
	state.board.stats[1].data = NULL;
	state.board.stats[1].data_len = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_BOMB;
	state.board.tiles[10][10].color = 0x28;
	state.board.tiles[11][10].element = ZOO_E_NORMAL;
	state.board.tiles[11][10].color = 0x0E;
	state.sound.current_priority = -1;

	zoo_element_defs[ZOO_E_BOMB].touch_func(&state, 10, 10, 0, &dx, &dy);
	if (state.board.stats[1].p1 != 9 || state.board.stats[1].x != 10
		|| state.board.stats[1].y != 10) return 12;
	if (state.board.tiles[10][10].element != ZOO_E_BOMB
		|| state.board.tiles[10][10].color != 0x28) return 13;
	if (state.board.tiles[11][10].element != ZOO_E_NORMAL
		|| state.board.tiles[11][10].color != 0x0E) return 14;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 15;
	if (dx != 1 || dy != 0) return 16;
	capture_bomb_touch_state(2, dx, dy);
	return 0;
}

int32_t run_bomb_touch_capture_checks(void) {
	return check_bomb_touch();
}

uint32_t bomb_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) bomb_touch_outputs;
}

uint32_t bomb_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) bomb_touch_cell_outputs;
}

static int check_slime_reproduction_interval(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.board.stat_count = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].p1 = 2;
	state.board.stats[1].p2 = 2;
	state.board.stats[1].cycle = zoo_element_defs[ZOO_E_SLIME].cycle;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_SLIME;
	state.board.tiles[10][10].color = 0x2A;
	state.board.tiles[10][9].element = ZOO_E_EMPTY;
	state.board.tiles[10][9].color = 0x70;
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0x70;
	state.board.tiles[9][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	video_write_count = 0;

	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	if (state.board.stat_count != 2) return 1;
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 9
		|| state.board.stats[1].p1 != 0 || state.board.stats[1].p2 != 2) return 2;
	if (state.board.stats[2].x != 10 || state.board.stats[2].y != 11
		|| state.board.stats[2].p1 != 0 || state.board.stats[2].p2 != 2) return 3;
	if (state.board.tiles[10][10].element != ZOO_E_BREAKABLE
		|| state.board.tiles[10][9].element != ZOO_E_SLIME
		|| state.board.tiles[10][11].element != ZOO_E_SLIME) return 4;

	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 2);
	if (state.board.stat_count != 2 || state.board.stats[2].p1 != 1
		|| state.board.stats[2].p2 != 2) return 5;
	return 0;
}

static void reset_slime_compat_state(int16_t p1, int16_t p2, uint8_t open_mask) {
	static const int16_t neighbor_x[4] = {10, 10, 9, 11};
	static const int16_t neighbor_y[4] = {9, 11, 10, 10};
	int i;

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.board.stat_count = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].cycle = zoo_element_defs[ZOO_E_SLIME].cycle;
	state.board.stats[1].p1 = p1;
	state.board.stats[1].p2 = p2;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_SLIME;
	state.board.tiles[10][10].color = 0x2A;
	for (i = 0; i < 4; i++) {
		zoo_tile *tile = &state.board.tiles[neighbor_x[i]][neighbor_y[i]];
		if ((open_mask & (1u << i)) != 0) {
			tile->element = ZOO_E_EMPTY;
			tile->color = (uint8_t) (0x30 + i);
		} else {
			tile->element = ZOO_E_SOLID;
			tile->color = (uint8_t) (0x40 + i);
		}
	}
	video_write_count = 0;
}

static void capture_slime_compat_state(int16_t case_id) {
	static const int16_t tile_x[5] = {10, 10, 10, 9, 11};
	static const int16_t tile_y[5] = {10, 9, 11, 10, 10};
	int16_t *out = &slime_compat_outputs[(case_id - 1) * 40];
	int i;
	*out++ = case_id;
	*out++ = state.board.stat_count;
	for (i = 1; i <= 4; i++) {
		if (i <= state.board.stat_count) {
			const zoo_stat *stat = &state.board.stats[i];
			*out++ = stat->x;
			*out++ = stat->y;
			*out++ = stat->cycle;
			*out++ = stat->p1;
			*out++ = stat->p2;
			*out++ = stat->under.element;
			*out++ = stat->under.color;
		} else {
			int field;
			for (field = 0; field < 7; field++) *out++ = -1;
		}
	}
	for (i = 0; i < 5; i++) {
		const zoo_tile *tile = &state.board.tiles[tile_x[i]][tile_y[i]];
		*out++ = tile->element;
		*out++ = tile->color;
	}
}

static void begin_slime_tick_cell_capture(int route_id) {
	int offset = (route_id - 1) * SLIME_TICK_CELL_OUTPUT_STRIDE;
	slime_tick_cell_capture_case_index = route_id - 1;
	slime_tick_cell_event_count = 0;
	slime_tick_cell_event_overflow = 0;
	slime_tick_cell_outputs[offset] = (int16_t) route_id;
	slime_tick_cell_outputs[offset + 1] = 0;
	slime_tick_cell_outputs[offset + 2] = 0;
	slime_tick_cell_capture_enabled = true;
}

static void end_slime_tick_cell_capture(void) {
	slime_tick_cell_capture_enabled = false;
}

int32_t run_slime_tick_capture_checks(void) {
	reset_slime_compat_state(1, 2, 0x0F);
	begin_slime_tick_cell_capture(1);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	end_slime_tick_cell_capture();
	capture_slime_compat_state(1);

	reset_slime_compat_state(2, 2, 0x0F);
	begin_slime_tick_cell_capture(2);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	end_slime_tick_cell_capture();
	capture_slime_compat_state(2);

	reset_slime_compat_state(3, 2, 0x08);
	begin_slime_tick_cell_capture(3);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	end_slime_tick_cell_capture();
	capture_slime_compat_state(3);

	reset_slime_compat_state(2, 2, 0x00);
	begin_slime_tick_cell_capture(4);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	end_slime_tick_cell_capture();
	capture_slime_compat_state(4);

	reset_slime_compat_state(2, 2, 0x03);
	begin_slime_tick_cell_capture(5);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 1);
	end_slime_tick_cell_capture();
	begin_slime_tick_cell_capture(6);
	zoo_element_defs[ZOO_E_SLIME].tick_func(&state, 2);
	end_slime_tick_cell_capture();
	capture_slime_compat_state(5);
	return 0;
}

uint32_t slime_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) slime_compat_outputs;
}

uint32_t slime_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) slime_tick_cell_outputs;
}

static void reset_centipede_state(int chain_length) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_random = test_centipede_random;
	state.board.stat_count = (int16_t) chain_length;
	state.board.stats[0].x = 2;
	state.board.stats[0].y = 2;
	state.board.stats[0].cycle = 1;
	state.board.tiles[2][2].element = ZOO_E_PLAYER;
	state.board.tiles[2][2].color = zoo_element_defs[ZOO_E_PLAYER].color;
	for (int i = 1; i <= chain_length; i++) {
		zoo_stat *stat = &state.board.stats[i];
		stat->x = (uint8_t) (10 - (i - 1));
		stat->y = 10;
		stat->cycle = 1;
		stat->step_x = 1;
		stat->p1 = 4;
		stat->p2 = 0;
		stat->leader = (i == 1) ? -1 : (int16_t) (i - 1);
		stat->follower = (i == chain_length) ? -1 : (int16_t) (i + 1);
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = 0x70;
		state.board.tiles[stat->x][stat->y].element =
			(i == 1) ? ZOO_E_CENTIPEDE_HEAD : ZOO_E_CENTIPEDE_SEGMENT;
		state.board.tiles[stat->x][stat->y].color =
			zoo_element_defs[state.board.tiles[stat->x][stat->y].element].color;
	}
	centipede_random_count = 0;
	memset(centipede_random_max, 0, sizeof(centipede_random_max));
	centipede_tick_write_capture_enabled = 0;
	centipede_tick_write_count = 0;
	centipede_tick_write_overflow = 0;
	memset(centipede_tick_write_events, 0, sizeof(centipede_tick_write_events));
	video_write_count = 0;
}

static int check_centipede_chain_and_reversal(void) {
	reset_centipede_state(2);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x70;
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	if (centipede_random_count != 1 || centipede_random_max[0] != 10) return 1;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10
		|| state.board.stats[1].follower != 2 || state.board.stats[1].leader != -1) return 2;
	if (state.board.stats[2].x != 10 || state.board.stats[2].y != 10
		|| state.board.stats[2].leader != 1 || state.board.stats[2].follower != -1
		|| state.board.stats[2].step_x != 1 || state.board.stats[2].step_y != 0
		|| state.board.stats[2].p1 != state.board.stats[1].p1
		|| state.board.stats[2].p2 != state.board.stats[1].p2) return 3;
	if (state.board.tiles[11][10].element != ZOO_E_CENTIPEDE_HEAD
		|| state.board.tiles[10][10].element != ZOO_E_CENTIPEDE_SEGMENT
		|| state.board.tiles[9][10].element != ZOO_E_EMPTY) return 4;
	if (state.board.tiles[8][10].element != ZOO_E_EMPTY
		|| state.board.tiles[8][10].color != 0
		|| state.board.tiles[9][10].color != 0x70
		|| state.board.tiles[10][10].color != 0x0F
		|| state.board.tiles[11][10].color != 0x0F) return 10;

	reset_centipede_state(3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[10][9].element = ZOO_E_SOLID;
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	if (centipede_random_count != 3 || centipede_random_max[0] != 10
		|| centipede_random_max[1] != 2 || centipede_random_max[2] != 2) return 5;
	if (state.board.stats[1].x != 10 || state.board.stats[1].leader != 2
		|| state.board.stats[1].follower != -1) return 6;
	if (state.board.stats[2].x != 9 || state.board.stats[2].leader != 3
		|| state.board.stats[2].follower != 1) return 7;
	if (state.board.stats[3].x != 8 || state.board.stats[3].leader != 2
		|| state.board.stats[3].follower != 2) return 8;
	if (state.board.tiles[10][10].element != ZOO_E_CENTIPEDE_SEGMENT
		|| state.board.tiles[9][10].element != ZOO_E_CENTIPEDE_SEGMENT
		|| state.board.tiles[8][10].element != ZOO_E_CENTIPEDE_HEAD) return 9;
	if (state.board.tiles[8][10].color != ZOO_COLOR_CHOICE_ON_BLACK
		|| state.board.tiles[9][10].color != ZOO_COLOR_CHOICE_ON_BLACK
		|| state.board.tiles[10][10].color != ZOO_COLOR_CHOICE_ON_BLACK
		|| state.board.tiles[11][10].color != 0) return 11;

	reset_centipede_state(1);
	state.board.stats[1].leader = -1;
	state.board.stats[1].follower = -1;
	state.board.tiles[10][10].element = ZOO_E_CENTIPEDE_SEGMENT;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].color;
	zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].tick_func(&state, 1);
	if (state.board.stats[1].leader != -2
		|| state.board.tiles[10][10].element != ZOO_E_CENTIPEDE_SEGMENT
		|| state.board.tiles[10][10].color != ZOO_COLOR_CHOICE_ON_BLACK) return 12;
	zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].tick_func(&state, 1);
	if (state.board.stats[1].leader != -2
		|| state.board.tiles[10][10].element != ZOO_E_CENTIPEDE_HEAD
		|| state.board.tiles[10][10].color != ZOO_COLOR_CHOICE_ON_BLACK) return 13;
	return 0;
}

static void capture_centipede_tick_state(int16_t case_id) {
	int16_t *out = &centipede_tick_outputs[(case_id - 1) * CENTIPEDE_TICK_OUTPUT_STRIDE];
	int16_t i, stat_id;
	*out++ = case_id;
	*out++ = centipede_random_count;
	for (i = 0; i < 3; i++) {
		*out++ = i < centipede_random_count ? centipede_random_max[i] : -1;
	}
	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 3; stat_id++) {
		if (stat_id <= state.board.stat_count) {
			zoo_stat *stat = &state.board.stats[stat_id];
			*out++ = stat->x;
			*out++ = stat->y;
			*out++ = stat->step_x;
			*out++ = stat->step_y;
			*out++ = stat->leader;
			*out++ = stat->follower;
			*out++ = stat->p1;
			*out++ = stat->p2;
		} else {
			for (i = 0; i < 8; i++) *out++ = -1;
		}
	}
	for (i = 8; i <= 11; i++) {
		*out++ = state.board.tiles[i][10].element;
		*out++ = state.board.tiles[i][10].color;
	}
	*out++ = state.board.tiles[state.board.stats[1].x][state.board.stats[1].y].element;
	*out++ = state.board.tiles[state.board.stats[1].x][state.board.stats[1].y].color;
	*out++ = (int16_t) centipede_tick_write_count;
	for (i = 0; i < CENTIPEDE_TICK_WRITE_CAPACITY; i++) {
		int field;
		for (field = 0; field < CENTIPEDE_TICK_WRITE_FIELD_COUNT; field++) {
			*out++ = i < centipede_tick_write_count && !centipede_tick_write_overflow
				? centipede_tick_write_events[i * CENTIPEDE_TICK_WRITE_FIELD_COUNT + field] : -1;
		}
	}
}

static int tick_centipede_and_capture(int16_t element_id, int16_t stat_id, int16_t case_id) {
	centipede_tick_write_count = 0;
	centipede_tick_write_overflow = 0;
	centipede_tick_write_capture_enabled = 1;
	zoo_element_defs[element_id].tick_func(&state, stat_id);
	centipede_tick_write_capture_enabled = 0;
	if (centipede_tick_write_overflow || centipede_tick_write_count > CENTIPEDE_TICK_WRITE_CAPACITY) return 1;
	capture_centipede_tick_state(case_id);
	return 0;
}

int32_t run_centipede_tick_capture_checks(void) {
	memset(centipede_tick_outputs, 0, sizeof(centipede_tick_outputs));
	reset_centipede_state(2);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x70;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 1)) return 20;

	reset_centipede_state(3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[10][9].element = ZOO_E_SOLID;
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 2)) return 20;

	reset_centipede_state(3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[10][9].element = ZOO_E_EMPTY;
	state.board.tiles[10][9].color = 0x70;
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 3)) return 20;

	reset_centipede_state(3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[10][9].element = ZOO_E_SOLID;
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0x70;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 4)) return 20;

	reset_centipede_state(1);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[10][9].element = ZOO_E_SOLID;
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	state.board.tiles[9][10].element = ZOO_E_EMPTY;
	state.board.tiles[9][10].color = 0x70;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 5)) return 20;

	reset_centipede_state(1);
	state.board.stats[1].leader = -1;
	state.board.stats[1].follower = -1;
	state.board.tiles[10][10].element = ZOO_E_CENTIPEDE_SEGMENT;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].color;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x70;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_SEGMENT, 1, 6)) return 20;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_SEGMENT, 1, 7)) return 20;

	reset_centipede_state(1);
	state.board.stats[1].leader = 0;
	state.board.stats[1].follower = -1;
	state.board.tiles[10][10].element = ZOO_E_CENTIPEDE_SEGMENT;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].color;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x70;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_SEGMENT, 1, 8)) return 20;

	reset_centipede_state(3);
	state.board.stats[2].follower = -1;
	state.board.stats[3].leader = -1;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 9)) return 20;

	reset_centipede_state(3);
	state.board.stats[2].follower = -1;
	state.board.stats[3].leader = -1;
	state.board.stats[3].x = 9;
	state.board.stats[3].y = 9;
	state.board.tiles[8][10].element = ZOO_E_EMPTY;
	state.board.tiles[8][10].color = 0x70;
	state.board.tiles[9][9].element = ZOO_E_CENTIPEDE_SEGMENT;
	state.board.tiles[9][9].color = zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].color;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 10)) return 20;

	reset_centipede_state(3);
	state.board.stats[2].follower = -1;
	state.board.stats[3].leader = -1;
	state.board.stats[3].x = 9;
	state.board.stats[3].y = 11;
	state.board.tiles[8][10].element = ZOO_E_EMPTY;
	state.board.tiles[8][10].color = 0x70;
	state.board.tiles[9][11].element = ZOO_E_CENTIPEDE_SEGMENT;
	state.board.tiles[9][11].color = zoo_element_defs[ZOO_E_CENTIPEDE_SEGMENT].color;
	if (tick_centipede_and_capture(ZOO_E_CENTIPEDE_HEAD, 1, 11)) return 20;
	return 0;
}

uint32_t centipede_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) centipede_tick_outputs;
}

static void reset_centipede_attack_state(int chain_length) {
	reset_centipede_state(chain_length);
	state.func_random = centipede_seeded_random;
	state.random_seed = 0;
	state.board.tiles[2][2].element = ZOO_E_EMPTY;
	state.board.tiles[2][2].color = 0x70;
	state.board.stats[0].x = 11;
	state.board.stats[0].y = 10;
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].p1 = 0;
	state.board.stats[1].p2 = 0;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].step_y = 0;
	state.world.info.health = 15;
	state.world.info.board_time_sec = 7;
	state.world.info.energizer_ticks = 0;
	state.board.info.reenter_when_zapped = false;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.current_stat_tick = 1;
	state.sound.enabled = true;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	state.sound.buffer_pos = 0;
	state.sound.is_playing = false;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	video_write_count = 0;
}

static void capture_centipede_attack_state(int16_t case_id) {
	int32_t *out = &centipede_attack_outputs[(case_id - 1) * CENTIPEDE_ATTACK_OUTPUT_STRIDE];
	int16_t stat_id, message_stat_id, message_length, i;
	*out++ = case_id;
	*out++ = centipede_random_count;
	for (i = 0; i < 4; i++) {
		*out++ = i < centipede_random_count ? centipede_random_max[i] : -1;
		*out++ = i < centipede_random_count ? centipede_random_value[i] : -1;
	}
	*out++ = (int32_t) state.random_seed;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.board_time_sec;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	message_stat_id = zoo_stat_get_id(&state, 0, 0);
	*out++ = message_stat_id;
	*out++ = state.board.tiles[0][0].element;
	*out++ = state.board.tiles[0][0].color;
	*out++ = message_stat_id >= 0 ? state.board.stats[message_stat_id].p2 : -1;
	message_length = (int16_t) strlen(state.board.info.message);
	*out++ = message_length;
	for (i = 0; i < 5; i++) {
		*out++ = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	}
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[9][10].element;
	*out++ = state.board.tiles[9][10].color;
	for (stat_id = 0; stat_id <= 2; stat_id++) {
		if (stat_id <= state.board.stat_count) {
			zoo_stat *stat = &state.board.stats[stat_id];
			*out++ = stat->x;
			*out++ = stat->y;
			*out++ = stat->step_x;
			*out++ = stat->step_y;
			*out++ = stat->cycle;
			*out++ = stat->leader;
			*out++ = stat->follower;
			*out++ = stat->p1;
			*out++ = stat->p2;
			*out++ = state.board.tiles[stat->x][stat->y].element;
			*out++ = state.board.tiles[stat->x][stat->y].color;
		} else {
			for (i = 0; i < CENTIPEDE_ATTACK_STAT_STRIDE; i++) *out++ = -1;
		}
	}
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	/* Normalize C's zero-based byte offset to Pascal's one-based string index. */
	*out++ = state.sound.buffer_pos + 1;
	*out++ = state.sound.is_playing ? 1 : 0;
	for (i = 0; i < 16; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	}
}

int32_t run_centipede_attack_capture_checks(void) {
	reset_centipede_attack_state(1);
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	capture_centipede_attack_state(1);

	reset_centipede_attack_state(2);
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	capture_centipede_attack_state(2);

	reset_centipede_attack_state(1);
	state.board.stats[1].p2 = 40;
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	capture_centipede_attack_state(3);
	return 0;
}

uint32_t centipede_attack_output_ptr(void) {
	return (uint32_t) (uintptr_t) centipede_attack_outputs;
}

static void reset_centipede_rng_state(int16_t player_x, int16_t player_y) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_random = centipede_seeded_random;
	state.random_seed = 0;
	state.board.stat_count = 1;
	state.current_stat_tick = 1;
	state.board.stats[0].x = (uint8_t) player_x;
	state.board.stats[0].y = (uint8_t) player_y;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x70;
	state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
	state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].cycle = 1;
	state.board.stats[1].step_x = 1;
	state.board.stats[1].step_y = 0;
	state.board.stats[1].p1 = 4;
	state.board.stats[1].p2 = 0;
	state.board.stats[1].leader = -1;
	state.board.stats[1].follower = -1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_CENTIPEDE_HEAD;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].color;
	centipede_random_count = 0;
	memset(centipede_random_max, 0, sizeof(centipede_random_max));
	memset(centipede_random_value, 0, sizeof(centipede_random_value));
	video_write_count = 0;
}

static void capture_centipede_rng_state(int32_t case_id, int16_t destination_x,
		int16_t destination_y) {
	int32_t *out = &centipede_rng_outputs[(case_id - 1) * 17];
	int index;
	*out++ = 0; /* initial seed low word */
	*out++ = 0; /* initial seed high word */
	*out++ = centipede_random_count;
	index = centipede_random_count > 0 ? 0 : -1;
	*out++ = index >= 0 ? centipede_random_max[index] : -1;
	*out++ = index >= 0 ? centipede_random_value[index] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].step_x;
	*out++ = state.board.stats[1].step_y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = destination_x;
	*out++ = destination_y;
	*out++ = state.board.tiles[destination_x][destination_y].element;
	*out++ = state.board.tiles[destination_x][destination_y].color;
}

int32_t run_centipede_rng_caller_checks(void) {
	reset_centipede_rng_state(10, 6);
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	capture_centipede_rng_state(1, 10, 9);

	reset_centipede_rng_state(2, 10);
	zoo_element_defs[ZOO_E_CENTIPEDE_HEAD].tick_func(&state, 1);
	capture_centipede_rng_state(2, 9, 10);
	return 0;
}

uint32_t centipede_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) centipede_rng_outputs;
}

static void reset_draw_surroundings_rng_state(uint32_t initial_seed) {
	int16_t x, y;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = draw_surroundings_seeded_random;
	state.random_seed = initial_seed;
	/* Match WorldCreate's player damage precondition and Pascal's initial glyph;
	   the bomb phase damages player stat 0 and emits the 0x7F flash cell. */
	state.world.info.health = 100;
	state.player_character = '\x02';
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x70;
	/* Match BoardCreate's out-of-board ring; SetupBoard overwrites the interior. */
	for (x = 0; x <= ZOO_BOARD_WIDTH + 1; x++) {
		state.board.tiles[x][0].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[x][0].color = 0;
		state.board.tiles[x][ZOO_BOARD_HEIGHT + 1].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[x][ZOO_BOARD_HEIGHT + 1].color = 0;
	}
	for (y = 0; y <= ZOO_BOARD_HEIGHT + 1; y++) {
		state.board.tiles[0][y].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[0][y].color = 0;
		state.board.tiles[ZOO_BOARD_WIDTH + 1][y].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[ZOO_BOARD_WIDTH + 1][y].color = 0;
	}
	for (x = 1; x <= ZOO_BOARD_WIDTH; x++) {
		for (y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			state.board.tiles[x][y].element = ZOO_E_SOLID;
			state.board.tiles[x][y].color = 0x17;
		}
	}
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[31][12].element = ZOO_E_EMPTY;
	state.board.tiles[31][12].color = 0x70;
	state.board.tiles[31][13].element = ZOO_E_SOLID;
	state.board.tiles[31][13].color = 0x5A;
	draw_surroundings_random_count = 0;
	memset(draw_surroundings_random_max, 0, sizeof(draw_surroundings_random_max));
	memset(draw_surroundings_random_value, 0, sizeof(draw_surroundings_random_value));
	draw_surroundings_cell_capture_enabled = 0;
	draw_surroundings_cell_event_count = 0;
	draw_surroundings_cell_event_overflow = 0;
	video_write_count = 0;
}

static void capture_draw_surroundings_rng_state(int case_index, uint32_t initial_seed) {
	int32_t *out = &draw_surroundings_rng_outputs[(case_index - 1) * 11];
	int index = draw_surroundings_random_count > 0 ? 0 : -1;
	*out++ = (int32_t) (initial_seed & 0xFFFFu);
	*out++ = (int32_t) (initial_seed >> 16);
	*out++ = draw_surroundings_random_count;
	*out++ = index >= 0 ? draw_surroundings_random_max[index] : -1;
	*out++ = index >= 0 ? draw_surroundings_random_value[index] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	*out++ = state.board.tiles[31][13].element;
	*out++ = state.board.tiles[31][13].color;
}

int32_t run_draw_surroundings_rng_caller_checks(void) {
	static const uint32_t seeds[7] = { 0, 1, 2, 3, 4, 5, 7 };
	int case_index;
	for (case_index = 0; case_index < 7; case_index++) {
		int16_t *cell_out;
		int event_index;
		reset_draw_surroundings_rng_state(seeds[case_index]);
		draw_surroundings_cell_capture_enabled = 1;
		zoo_draw_player_surroundings(&state, 30, 12, 1);
		draw_surroundings_cell_capture_enabled = 0;
		capture_draw_surroundings_rng_state(case_index + 1, seeds[case_index]);
		cell_out = draw_surroundings_cell_outputs + (case_index * DRAW_SURROUNDINGS_CELL_STRIDE);
		*cell_out++ = (int16_t) draw_surroundings_cell_event_count;
		*cell_out++ = (int16_t) draw_surroundings_cell_event_overflow;
		for (event_index = 0; event_index < draw_surroundings_cell_event_count
			&& event_index < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY; event_index++) {
			int event_offset = event_index * 4;
			int field;
			for (field = 0; field < 4; field++)
				*cell_out++ = draw_surroundings_cell_events[event_offset + field];
		}
	}
	return 0;
}

uint32_t draw_surroundings_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_surroundings_rng_outputs;
}

uint32_t draw_surroundings_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_surroundings_cell_outputs;
}

int32_t run_draw_surroundings_position_check(int32_t x, int32_t y) {
	int16_t *out = draw_surroundings_position_outputs;
	int event_index;
	if (x < 1 || x > ZOO_BOARD_WIDTH || y < 1 || y > ZOO_BOARD_HEIGHT) return 1;
	reset_draw_surroundings_rng_state(0);
	state.board.tiles[30][12].element = ZOO_E_SOLID;
	state.board.tiles[30][12].color = 0x17;
	state.board.stats[0].x = (int16_t) x;
	state.board.stats[0].y = (int16_t) y;
	state.board.tiles[x][y].element = ZOO_E_PLAYER;
	state.board.tiles[x][y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, (int16_t) x, (int16_t) y, 0);
	draw_surroundings_cell_capture_enabled = 0;
	if (draw_surroundings_cell_event_overflow
		|| draw_surroundings_cell_event_count > DRAW_SURROUNDINGS_POSITION_EVENT_CAPACITY) return 2;
	*out++ = (int16_t) x;
	*out++ = (int16_t) y;
	*out++ = (int16_t) draw_surroundings_cell_event_count;
	*out++ = (int16_t) draw_surroundings_cell_event_overflow;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*out++ = draw_surroundings_cell_events[event_offset + field];
	}
	return 0;
}

uint32_t draw_surroundings_position_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_surroundings_position_outputs;
}

int32_t run_draw_surroundings_phase2_matrix_check(int32_t x, int32_t y) {
	int16_t *out = draw_surroundings_phase2_matrix_outputs;
	int16_t ix, iy;
	int min_x, max_x, min_y, max_y;
	int event_index;
	int state_count;
	if (x < 1 || x > ZOO_BOARD_WIDTH || y < 1 || y > ZOO_BOARD_HEIGHT) return 1;
	reset_draw_surroundings_rng_state(0);
	for (ix = 1; ix <= ZOO_BOARD_WIDTH; ix++) {
		for (iy = 1; iy <= ZOO_BOARD_HEIGHT; iy++) {
			int cell_kind = (ix * 3 + iy * 5) % 4;
			state.board.tiles[ix][iy].element = cell_kind == 0 ? ZOO_E_BREAKABLE
				: cell_kind == 1 ? ZOO_E_EMPTY : ZOO_E_SOLID;
			state.board.tiles[ix][iy].color = (uint8_t) ((ix * 13 + iy * 7) % 256);
		}
	}
	state.board.stats[0].x = (int16_t) x;
	state.board.stats[0].y = (int16_t) y;
	state.board.stats[0].under.element = state.board.tiles[x][y].element;
	state.board.stats[0].under.color = state.board.tiles[x][y].color;
	state.board.tiles[x][y].element = ZOO_E_PLAYER;
	state.board.tiles[x][y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, (int16_t) x, (int16_t) y, 2);
	draw_surroundings_cell_capture_enabled = 0;
	if (draw_surroundings_cell_event_overflow
		|| draw_surroundings_cell_event_count > DRAW_SURROUNDINGS_POSITION_EVENT_CAPACITY) return 2;
	min_x = x - ZOO_TORCH_DX - 1;
	max_x = x + ZOO_TORCH_DX + 1;
	min_y = y - ZOO_TORCH_DY - 1;
	max_y = y + ZOO_TORCH_DY + 1;
	if (min_x < 1) min_x = 1;
	if (max_x > ZOO_BOARD_WIDTH) max_x = ZOO_BOARD_WIDTH;
	if (min_y < 1) min_y = 1;
	if (max_y > ZOO_BOARD_HEIGHT) max_y = ZOO_BOARD_HEIGHT;
	state_count = (max_x - min_x + 1) * (max_y - min_y + 1);
	*out++ = (int16_t) x;
	*out++ = (int16_t) y;
	*out++ = (int16_t) draw_surroundings_cell_event_count;
	*out++ = (int16_t) draw_surroundings_cell_event_overflow;
	*out++ = (int16_t) (state.random_seed & 0xFFFFu);
	*out++ = (int16_t) (state.random_seed >> 16);
	*out++ = (int16_t) state_count;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*out++ = draw_surroundings_cell_events[event_offset + field];
	}
	for (ix = (int16_t) min_x; ix <= max_x; ix++) {
		for (iy = (int16_t) min_y; iy <= max_y; iy++) {
			*out++ = state.board.tiles[ix][iy].element;
			*out++ = state.board.tiles[ix][iy].color;
		}
	}
	return 0;
}

uint32_t draw_surroundings_phase2_matrix_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_surroundings_phase2_matrix_outputs;
}

int32_t run_draw_surroundings_bomb_position_check(int32_t x, int32_t y) {
	int16_t *out = draw_surroundings_bomb_position_outputs;
	int event_index;
	int state_index;
	size_t message_length;
	if (x < 1 || x > ZOO_BOARD_WIDTH || y < 1 || y > ZOO_BOARD_HEIGHT) return 1;
	reset_draw_surroundings_rng_state(0);
	state.board.tiles[30][12].element = ZOO_E_SOLID;
	state.board.tiles[30][12].color = 0x17;
	state.board.stats[0].x = (int16_t) x;
	state.board.stats[0].y = (int16_t) y;
	state.board.tiles[x][y].element = ZOO_E_PLAYER;
	state.board.tiles[x][y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, (int16_t) x, (int16_t) y, 1);
	draw_surroundings_cell_capture_enabled = 0;
	if (draw_surroundings_cell_event_overflow
		|| draw_surroundings_cell_event_count > DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY) return 2;
	*out++ = (int16_t) x;
	*out++ = (int16_t) y;
	*out++ = (int16_t) draw_surroundings_cell_event_count;
	*out++ = (int16_t) draw_surroundings_cell_event_overflow;
	*out++ = (int16_t) (state.random_seed & 0xFFFFu);
	*out++ = (int16_t) (state.random_seed >> 16);
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*out++ = draw_surroundings_cell_events[event_offset + field];
	}
	*out++ = state.world.info.health;
	*out++ = state.world.info.board_time_sec;
	*out++ = state.board.stat_count;
	message_length = strlen(state.board.info.message);
	*out++ = (int16_t) message_length;
	for (state_index = 0; state_index < 5; state_index++)
		*out++ = state_index < (int) message_length
			? (uint8_t) state.board.info.message[state_index] : -1;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.tiles[x][y].element;
	*out++ = state.board.tiles[x][y].color;
	*out++ = state.board.tiles[0][0].element;
	*out++ = state.board.tiles[0][0].color;
	if (state.board.stat_count >= 1) {
		zoo_stat *message_stat = &state.board.stats[state.board.stat_count];
		*out++ = message_stat->x;
		*out++ = message_stat->y;
		*out++ = message_stat->cycle;
		*out++ = message_stat->p1;
		*out++ = message_stat->p2;
		*out++ = message_stat->p3;
		*out++ = message_stat->step_x;
		*out++ = message_stat->step_y;
		*out++ = message_stat->follower;
		*out++ = message_stat->leader;
		*out++ = message_stat->under.element;
		*out++ = message_stat->under.color;
	} else {
		for (state_index = 0; state_index < 12; state_index++) *out++ = -1;
	}
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (state_index = 0; state_index < 8; state_index++)
		*out++ = state_index < state.sound.buffer_len ? state.sound.buffer[state_index] : -1;
	return 0;
}

uint32_t draw_surroundings_bomb_position_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_surroundings_bomb_position_outputs;
}

int32_t run_draw_star_damage_check(void) {
	int32_t *out = draw_star_damage_outputs;
	int16_t *cell_out = draw_star_damage_cell_outputs;
	int event_index;
	int byte_index;

	reset_draw_surroundings_rng_state(7);
	state.world.info.health = 0;
	state.sound.current_priority = -1;
	state.board.tiles[31][12].element = ZOO_E_EMPTY;
	state.board.tiles[31][12].color = 0x70;
	zoo_stat_add(&state, 31, 12, ZOO_E_STAR, zoo_element_defs[ZOO_E_STAR].color, 4,
		&zoo_stat_template_default);
	state.board.tiles[32][12].element = ZOO_E_EMPTY;
	state.board.tiles[32][12].color = 0x70;
	zoo_stat_add(&state, 32, 12, ZOO_E_OBJECT, zoo_element_defs[ZOO_E_OBJECT].color, 4,
		&zoo_stat_template_default);
	state.current_stat_tick = 2;

	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, 30, 12, 1);
	draw_surroundings_cell_capture_enabled = 0;

	draw_star_damage_rng_outputs[0] = draw_surroundings_random_count;
	draw_star_damage_rng_outputs[1] = draw_surroundings_random_count > 0
		? draw_surroundings_random_max[0] : -1;
	draw_star_damage_rng_outputs[2] = draw_surroundings_random_count > 0
		? draw_surroundings_random_value[0] : -1;
	*out++ = 7;
	*out++ = draw_surroundings_random_count > 0 ? draw_surroundings_random_value[0] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.health;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].cycle;
	*out++ = state.board.stats[1].step_x;
	*out++ = state.board.stats[1].step_y;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	*out++ = state.board.tiles[32][12].element;
	*out++ = state.board.tiles[32][12].color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_pos;
	*out++ = state.sound.buffer_len;
	for (byte_index = 0; byte_index < 8; byte_index++)
		*out++ = state.sound.buffer[byte_index];

	*cell_out++ = (int16_t) draw_surroundings_cell_event_count;
	*cell_out++ = (int16_t) draw_surroundings_cell_event_overflow;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count
		&& event_index < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*cell_out++ = draw_surroundings_cell_events[event_offset + field];
	}
	return 0;
}

uint32_t draw_star_damage_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_star_damage_rng_outputs;
}

uint32_t draw_star_damage_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_star_damage_outputs;
}

uint32_t draw_star_damage_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_star_damage_cell_outputs;
}

int32_t run_draw_breakable_check(void) {
	int32_t *out = draw_breakable_outputs;
	int16_t *cell_out = draw_breakable_cell_outputs;
	int event_index;
	int byte_index;

	reset_draw_surroundings_rng_state(7);
	state.world.info.health = 0;
	state.sound.current_priority = -1;
	state.current_stat_tick = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].step_x = -2;
	state.board.stats[0].step_y = 3;
	state.board.tiles[31][12].element = ZOO_E_BREAKABLE;
	state.board.tiles[31][12].color = 0x44;

	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, 30, 12, 1);
	draw_surroundings_cell_capture_enabled = 0;

	draw_breakable_rng_outputs[0] = draw_surroundings_random_count;
	draw_breakable_rng_outputs[1] = draw_surroundings_random_count > 0
		? draw_surroundings_random_max[0] : -1;
	draw_breakable_rng_outputs[2] = draw_surroundings_random_count > 0
		? draw_surroundings_random_value[0] : -1;
	*out++ = 7;
	*out++ = draw_surroundings_random_count > 0 ? draw_surroundings_random_value[0] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.health;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.stats[0].cycle;
	*out++ = state.board.stats[0].step_x;
	*out++ = state.board.stats[0].step_y;
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	*out++ = state.board.tiles[32][12].element;
	*out++ = state.board.tiles[32][12].color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_pos;
	*out++ = state.sound.buffer_len;
	for (byte_index = 0; byte_index < 8; byte_index++)
		*out++ = state.sound.buffer[byte_index];

	*cell_out++ = (int16_t) draw_surroundings_cell_event_count;
	*cell_out++ = (int16_t) draw_surroundings_cell_event_overflow;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count
		&& event_index < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*cell_out++ = draw_surroundings_cell_events[event_offset + field];
	}
	return 0;
}

uint32_t draw_breakable_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_breakable_rng_outputs;
}

uint32_t draw_breakable_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_breakable_outputs;
}

uint32_t draw_breakable_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_breakable_cell_outputs;
}

int32_t run_draw_phase2_breakable_check(void) {
	int32_t *out = draw_phase2_breakable_outputs;
	int16_t *cell_out = draw_phase2_breakable_cell_outputs;
	int event_index;

	reset_draw_surroundings_rng_state(7);
	state.world.info.health = 0;
	state.sound.current_priority = -1;
	state.current_stat_tick = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].step_x = -2;
	state.board.stats[0].step_y = 3;
	state.board.tiles[31][12].element = ZOO_E_BREAKABLE;
	state.board.tiles[31][12].color = 0x44;

	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, 30, 12, 2);
	draw_surroundings_cell_capture_enabled = 0;

	draw_phase2_breakable_rng_outputs[0] = draw_surroundings_random_count;
	draw_phase2_breakable_rng_outputs[1] = draw_surroundings_random_count > 0
		? draw_surroundings_random_max[0] : -1;
	draw_phase2_breakable_rng_outputs[2] = draw_surroundings_random_count > 0
		? draw_surroundings_random_value[0] : -1;
	*out++ = 7;
	*out++ = draw_surroundings_random_count > 0 ? draw_surroundings_random_value[0] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.health;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.stats[0].cycle;
	*out++ = state.board.stats[0].step_x;
	*out++ = state.board.stats[0].step_y;
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	*out++ = state.board.tiles[32][12].element;
	*out++ = state.board.tiles[32][12].color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_pos;
	*out++ = state.sound.buffer_len;
	for (event_index = 0; event_index < 8; event_index++)
		*out++ = state.sound.buffer[event_index];

	*cell_out++ = (int16_t) draw_surroundings_cell_event_count;
	*cell_out++ = (int16_t) draw_surroundings_cell_event_overflow;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count
		&& event_index < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*cell_out++ = draw_surroundings_cell_events[event_offset + field];
	}
	return 0;
}

uint32_t draw_phase2_breakable_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_breakable_rng_outputs;
}

uint32_t draw_phase2_breakable_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_breakable_outputs;
}

uint32_t draw_phase2_breakable_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_breakable_cell_outputs;
}

int32_t run_draw_phase2_nonbreakable_check(void) {
	int32_t *out = draw_phase2_nonbreakable_outputs;
	int16_t *cell_out = draw_phase2_nonbreakable_cell_outputs;
	int event_index;

	reset_draw_surroundings_rng_state(7);
	state.world.info.health = 0;
	state.sound.current_priority = -1;
	state.current_stat_tick = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].step_x = -2;
	state.board.stats[0].step_y = 3;
	state.board.tiles[31][12].element = ZOO_E_SOLID;
	state.board.tiles[31][12].color = 0x44;

	draw_surroundings_cell_capture_enabled = 1;
	zoo_draw_player_surroundings(&state, 30, 12, 2);
	draw_surroundings_cell_capture_enabled = 0;

	draw_phase2_nonbreakable_rng_outputs[0] = draw_surroundings_random_count;
	draw_phase2_nonbreakable_rng_outputs[1] = draw_surroundings_random_count > 0
		? draw_surroundings_random_max[0] : -1;
	draw_phase2_nonbreakable_rng_outputs[2] = draw_surroundings_random_count > 0
		? draw_surroundings_random_value[0] : -1;
	*out++ = 7;
	*out++ = draw_surroundings_random_count > 0 ? draw_surroundings_random_value[0] : -1;
	*out++ = (int32_t) (state.random_seed & 0xFFFFu);
	*out++ = (int32_t) (state.random_seed >> 16);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.health;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.stats[0].cycle;
	*out++ = state.board.stats[0].step_x;
	*out++ = state.board.stats[0].step_y;
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.tiles[31][12].element;
	*out++ = state.board.tiles[31][12].color;
	*out++ = state.board.tiles[32][12].element;
	*out++ = state.board.tiles[32][12].color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_pos;
	*out++ = state.sound.buffer_len;
	for (event_index = 0; event_index < 8; event_index++)
		*out++ = state.sound.buffer[event_index];

	*cell_out++ = (int16_t) draw_surroundings_cell_event_count;
	*cell_out++ = (int16_t) draw_surroundings_cell_event_overflow;
	for (event_index = 0; event_index < draw_surroundings_cell_event_count
		&& event_index < DRAW_SURROUNDINGS_CELL_EVENT_CAPACITY; event_index++) {
		int event_offset = event_index * 4;
		int field;
		for (field = 0; field < 4; field++)
			*cell_out++ = draw_surroundings_cell_events[event_offset + field];
	}
	return 0;
}

uint32_t draw_phase2_nonbreakable_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_nonbreakable_rng_outputs;
}

uint32_t draw_phase2_nonbreakable_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_nonbreakable_outputs;
}

uint32_t draw_phase2_nonbreakable_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) draw_phase2_nonbreakable_cell_outputs;
}

static void capture_star_draws(uint8_t start_color, int16_t phases, int16_t offset) {
	int16_t phase;
	uint8_t ch;
	reset_movement_state("");
	state.board.tiles[10][10].element = ZOO_E_STAR;
	state.board.tiles[10][10].color = start_color;
	for (phase = 0; phase < phases; phase++) {
		state.current_tick = phase;
		ch = 0;
		zoo_element_defs[ZOO_E_STAR].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[offset + (phase * 2)] = ch;
		element_draw_outputs[offset + (phase * 2) + 1] = state.board.tiles[10][10].color;
	}
}

static void test_board_tile_draw_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	(void) driver;
	if (board_tile_draw_write_count == 0) {
		board_tile_draw_write_values[0] = x;
		board_tile_draw_write_values[1] = y;
		board_tile_draw_write_values[2] = color;
		board_tile_draw_write_values[3] = character;
	}
	board_tile_draw_write_count++;
}

static int16_t capture_board_tile_case(int32_t case_id, int16_t x, int16_t y,
	uint8_t element, uint8_t color, bool is_dark, int16_t torch_ticks,
	int16_t player_x, int16_t player_y, bool force_darkness_off, bool monochrome,
	int16_t tick, int16_t p1, int16_t step_x, int16_t step_y) {
	int offset = case_id * BOARD_TILE_DRAW_OUTPUT_STRIDE;
	int field;
	int16_t ix, iy;
	reset_movement_state("");
	memset(state.board.tiles, 0, sizeof(state.board.tiles));
	/* BoardCreate supplies both the outer edge and the normal border before
	   the probe replaces its target tile. */
	for (ix = 0; ix <= ZOO_BOARD_WIDTH + 1; ix++) {
		state.board.tiles[ix][0].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[ix][ZOO_BOARD_HEIGHT + 1].element = ZOO_E_BOARD_EDGE;
	}
	for (iy = 0; iy <= ZOO_BOARD_HEIGHT + 1; iy++) {
		state.board.tiles[0][iy].element = ZOO_E_BOARD_EDGE;
		state.board.tiles[ZOO_BOARD_WIDTH + 1][iy].element = ZOO_E_BOARD_EDGE;
	}
	for (ix = 1; ix <= ZOO_BOARD_WIDTH; ix++) {
		state.board.tiles[ix][1].element = ZOO_E_NORMAL;
		state.board.tiles[ix][1].color = 0x0E;
		state.board.tiles[ix][ZOO_BOARD_HEIGHT].element = ZOO_E_NORMAL;
		state.board.tiles[ix][ZOO_BOARD_HEIGHT].color = 0x0E;
	}
	for (iy = 1; iy <= ZOO_BOARD_HEIGHT; iy++) {
		state.board.tiles[1][iy].element = ZOO_E_NORMAL;
		state.board.tiles[1][iy].color = 0x0E;
		state.board.tiles[ZOO_BOARD_WIDTH][iy].element = ZOO_E_NORMAL;
		state.board.tiles[ZOO_BOARD_WIDTH][iy].color = 0x0E;
	}
	state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element = ZOO_E_PLAYER;
	state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].color
		= zoo_element_defs[ZOO_E_PLAYER].color;
	memset(state.board.stats, 0, sizeof(state.board.stats));
	state.board.stat_count = 1;
	state.board.stats[0].x = player_x;
	state.board.stats[0].y = player_y;
	state.board.stats[0].cycle = 1; /* BoardCreate initializes player stat 0 this way. */
	state.board.stats[1].x = x;
	state.board.stats[1].y = y;
	state.board.stats[1].cycle = 1;
	state.board.stats[1].p1 = p1;
	state.board.stats[1].step_x = step_x;
	state.board.stats[1].step_y = step_y;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[x][y].element = element;
	state.board.tiles[x][y].color = color;
	state.board.info.is_dark = is_dark;
	state.world.info.torch_ticks = torch_ticks;
	state.force_darkness_off = force_darkness_off;
	state.current_tick = tick;
	state.player_character = 2;
	video.monochrome = monochrome;
	video.func_write = test_board_tile_draw_write;
	board_tile_draw_write_count = 0;
	for (field = 0; field < 4; field++) board_tile_draw_write_values[field] = -1;
	zoo_board_draw_tile(&state, x, y);
	board_tile_draw_outputs[offset++] = case_id;
	board_tile_draw_outputs[offset++] = board_tile_draw_write_count;
	board_tile_draw_outputs[offset++] = board_tile_draw_write_count == 0 ? 0 : 1;
	for (field = 0; field < 4; field++)
		board_tile_draw_outputs[offset++] = board_tile_draw_write_values[field];
	board_tile_draw_outputs[offset++] = state.board.tiles[x][y].element;
	board_tile_draw_outputs[offset++] = state.board.tiles[x][y].color;
	return board_tile_draw_write_count == 1 ? 0 : 1;
}

int32_t run_board_tile_draw_capture_checks(void) {
	int32_t case_id = 0;
	int16_t element, color, x, y;
	int16_t status = 0;
	for (element = 0; element <= ZOO_MAX_ELEMENT; element++) {
		for (color = 0; color <= 0xFF; color++) {
			status |= capture_board_tile_case(case_id, 10, 10, (uint8_t) element,
				(uint8_t) color, false, 0, 1, 1, false, false, 7, 5, 1, -1);
			case_id++;
		}
	}
	for (element = 0; element <= ZOO_MAX_ELEMENT; element++) {
		for (y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			for (x = 1; x <= ZOO_BOARD_WIDTH; x++) {
				status |= capture_board_tile_case(case_id, x, y, (uint8_t) element,
					0xA6, false, 0, 1, 1, false, false, 7, 5, 1, -1);
				case_id++;
			}
		}
	}
	for (element = ZOO_E_TEXT_BLUE; element <= ZOO_E_TEXT_WHITE; element++) {
		status |= capture_board_tile_case(case_id++,
			10, 10, (uint8_t) element, 0xA6, false, 0, 1, 1, false, true, 7, 5, 1, -1);
	}
	status |= capture_board_tile_case(case_id++, 12, 12, ZOO_E_NORMAL, 0xA6, true, 0, 1, 1, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 12, 12, ZOO_E_PLAYER, 0xA6, true, 0, 1, 1, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 12, 12, ZOO_E_PASSAGE, 0xA6, true, 0, 1, 1, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 12, 12, ZOO_E_TORCH, 0xA6, true, 0, 1, 1, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 14, 10, ZOO_E_NORMAL, 0xA6, true, 1, 10, 10, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 10, 15, ZOO_E_NORMAL, 0xA6, true, 1, 10, 10, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 14, 10, ZOO_E_NORMAL, 0xA6, true, 0, 10, 10, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 14, 10, ZOO_E_NORMAL, 0xA6, true, 0, 10, 10, true, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, 0, 0, ZOO_E_NORMAL, 0xD4, false, 0, 10, 10, false, false, 7, 5, 1, -1);
	status |= capture_board_tile_case(case_id++, ZOO_BOARD_WIDTH + 1, ZOO_BOARD_HEIGHT + 1,
		ZOO_E_NORMAL, 0xD4, false, 0, 10, 10, false, false, 7, 5, 1, -1);
	return status;
}

uint32_t board_tile_draw_output_ptr(void) {
	return (uint32_t) (uintptr_t) board_tile_draw_outputs;
}

static void test_board_border_draw_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	int event_index = board_border_draw_write_count++;
	int offset;
	int tile_x = x + 1;
	int tile_y = y + 1;
	(void) driver;
	if (event_index >= BOARD_BORDER_DRAW_EVENTS_PER_PASS) return;
	offset = ((board_border_draw_current_pass * BOARD_BORDER_DRAW_EVENTS_PER_PASS) + event_index)
		* BOARD_BORDER_DRAW_OUTPUT_STRIDE;
	board_border_draw_outputs[offset++] = board_border_draw_current_pass;
	board_border_draw_outputs[offset++] = event_index;
	board_border_draw_outputs[offset++] = x;
	board_border_draw_outputs[offset++] = y;
	board_border_draw_outputs[offset++] = 1;
	board_border_draw_outputs[offset++] = color;
	board_border_draw_outputs[offset++] = character;
	board_border_draw_outputs[offset++] = state.board.tiles[tile_x][tile_y].element;
	board_border_draw_outputs[offset++] = state.board.tiles[tile_x][tile_y].color;
}

int32_t run_board_border_capture_checks(void) {
	int16_t pass, x, y;
	for (pass = 0; pass < BOARD_BORDER_DRAW_PASS_COUNT; pass++) {
		reset_movement_state("");
		memset(state.board.tiles, 0, sizeof(state.board.tiles));
		memset(state.board.stats, 0, sizeof(state.board.stats));
		state.board.stat_count = 0;
		state.board.stats[0].x = 10;
		state.board.stats[0].y = pass == 0 ? 6 : 5;
		state.board.info.is_dark = true;
		state.world.info.torch_ticks = pass >= 2 ? 0 : 1;
		state.force_darkness_off = pass >= 2;
		state.current_tick = 7;
		state.player_character = 2;
		video.monochrome = pass == 3;
		video.func_write = test_board_border_draw_write;
		for (x = 1; x <= ZOO_BOARD_WIDTH; x++) {
			state.board.tiles[x][1].element = ZOO_E_NORMAL;
			state.board.tiles[x][1].color = (uint8_t) ((x * 7 + 11) & 0xFF);
			state.board.tiles[x][ZOO_BOARD_HEIGHT].element = ZOO_E_NORMAL;
			state.board.tiles[x][ZOO_BOARD_HEIGHT].color = (uint8_t) ((x * 11 + 0x23) & 0xFF);
		}
		for (y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			state.board.tiles[1][y].element = ZOO_E_NORMAL;
			state.board.tiles[1][y].color = (uint8_t) ((y * 13 + 0x31) & 0xFF);
			state.board.tiles[ZOO_BOARD_WIDTH][y].element = ZOO_E_NORMAL;
			state.board.tiles[ZOO_BOARD_WIDTH][y].color = (uint8_t) ((y * 17 + 0x47) & 0xFF);
		}
		state.board.tiles[5][1].element = ZOO_E_PLAYER;
		state.board.tiles[5][1].color = 0x1F;
		state.board.tiles[6][1].element = ZOO_E_PASSAGE;
		state.board.tiles[6][1].color = 0x2E;
		state.board.tiles[7][1].element = ZOO_E_TORCH;
		state.board.tiles[7][1].color = 0x3D;
		state.board.tiles[8][1].element = ZOO_E_TEXT_BLUE;
		state.board.tiles[8][1].color = 0xE7;
		state.board.tiles[10][1].element = ZOO_E_NORMAL;
		state.board.tiles[10][1].color = 0x51;
		board_border_draw_current_pass = pass;
		board_border_draw_write_count = 0;
		zoo_board_draw_border(&state);
		if (board_border_draw_write_count != BOARD_BORDER_DRAW_EVENTS_PER_PASS) return 1;
	}
	return 0;
}

uint32_t board_border_draw_output_ptr(void) {
	return (uint32_t) (uintptr_t) board_border_draw_outputs;
}

int32_t run_element_draw_capture_checks(void) {
	static const int8_t direction_x[4] = { 0, 0, -1, 1 };
	static const int8_t direction_y[4] = { -1, 1, 0, 0 };
	static const int16_t object_draw_p1_values[7] = { 0, 1, 65, 130, 255, 256, -1 };
	static const int16_t bomb_draw_p1_values[9] = { -1, 0, 1, 2, 8, 207, 208, 255, 256 };
	static const int16_t player_energizer_ticks[PLAYER_GLYPH_CASE_COUNT] = {
		2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0
	};
	static const int16_t player_ticks[PLAYER_GLYPH_CASE_COUNT] = {
		0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 0, 3, 3, 3
	};
	static const int16_t player_initial_characters[PLAYER_GLYPH_CASE_COUNT] = {
		2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 2
	};
	static const uint8_t player_initial_colors[PLAYER_GLYPH_CASE_COUNT] = {
		0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F,
		0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F, 0x1F,
		0x1F, 0x1F, 0x0F, 0x1F
	};
	static const int16_t player_expected_write_counts[PLAYER_GLYPH_CASE_COUNT] = {
		1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0
	};
	int16_t player_case, write;
	int16_t index = 0, direction, phase;
	int16_t line_neighbor_element;
	uint8_t ch;

	capture_star_draws(0x0F, 4, 0);
	capture_star_draws(0x0E, 4, 8);
	capture_star_draws(0xFF, 1, 16);
	index = 18;

	for (direction = 0; direction < 4; direction++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_TRANSPORTER;
		state.board.stats[1].cycle = 2;
		state.board.stats[1].step_x = direction_x[direction];
		state.board.stats[1].step_y = direction_y[direction];
		for (phase = 0; phase < 4; phase++) {
			state.current_tick = phase * 2;
			ch = 0;
			zoo_element_defs[ZOO_E_TRANSPORTER].draw_func(&state, 10, 10, &ch);
			element_draw_outputs[index++] = ch;
		}
	}
	for (direction = 0; direction < 4; direction++) {
		for (phase = 0; phase < 4; phase++) {
			reset_movement_state("");
			state.board.tiles[10][10].element = ZOO_E_TRANSPORTER;
			state.board.tiles[10][10].color = 0x0F;
			state.board.stats[1].cycle = 2;
			state.board.stats[1].step_x = direction_x[direction];
			state.board.stats[1].step_y = direction_y[direction];
			state.current_tick = phase * 2;
			transporter_tick_write_count = 0;
			transporter_tick_write_x = -1;
			transporter_tick_write_y = -1;
			transporter_tick_write_color = -1;
			transporter_tick_write_character = -1;
			video.func_write = test_transporter_tick_write;
			zoo_element_defs[ZOO_E_TRANSPORTER].tick_func(&state, 1);
			element_draw_outputs[index++] = direction;
			element_draw_outputs[index++] = phase;
			element_draw_outputs[index++] = transporter_tick_write_count;
			element_draw_outputs[index++] = transporter_tick_write_x;
			element_draw_outputs[index++] = transporter_tick_write_y;
			element_draw_outputs[index++] = transporter_tick_write_color;
			element_draw_outputs[index++] = transporter_tick_write_character;
		}
	}
	for (player_case = 0; player_case < PLAYER_GLYPH_CASE_COUNT; player_case++) {
		reset_movement_state("");
		state.board.stat_count = 0;
		state.board.stats[0].x = 10;
		state.board.stats[0].y = 10;
		state.board.stats[0].under.element = ZOO_E_EMPTY;
		state.board.stats[0].under.color = 0x70;
		state.board.tiles[10][10].element = ZOO_E_PLAYER;
		state.board.tiles[10][10].color = player_initial_colors[player_case];
		state.world.info.health = 100;
		state.world.info.ammo = 0;
		state.world.info.torches = 0;
		state.world.info.torch_ticks = 0;
		state.world.info.energizer_ticks = player_energizer_ticks[player_case];
		state.board.info.time_limit_sec = 0;
		state.current_tick = player_ticks[player_case];
		state.tick_duration = 4;
		state.player_character = (uint8_t) player_initial_characters[player_case];
		state.board.info.max_shots = 0;
		player_glyph_write_count = 0;
		memset(player_glyph_write_events, 0, sizeof(player_glyph_write_events));
		video.func_write = test_player_glyph_tick_write;
		zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
		element_draw_outputs[index++] = state.player_character;
		element_draw_outputs[index++] = state.board.tiles[10][10].color;
		element_draw_outputs[index++] = state.world.info.energizer_ticks;
		element_draw_outputs[index++] = player_glyph_write_count;
		if (player_glyph_write_count != player_expected_write_counts[player_case]) return 2 + player_case;
		for (write = 0; write < player_glyph_write_count; write++) {
			int event_offset = write * 4;
			element_draw_outputs[index++] = player_glyph_write_events[event_offset];
			element_draw_outputs[index++] = player_glyph_write_events[event_offset + 1];
			element_draw_outputs[index++] = player_glyph_write_events[event_offset + 2];
			element_draw_outputs[index++] = player_glyph_write_events[event_offset + 3];
		}
	}
	for (player_case = 0; player_case < PLAYER_TICK_SOUND_CASE_COUNT; player_case++) {
		int16_t sound_byte;
		reset_movement_state("");
		state.board.stat_count = 0;
		state.board.stats[0].x = 10;
		state.board.stats[0].y = 10;
		state.board.stats[0].under.element = ZOO_E_EMPTY;
		state.board.stats[0].under.color = 0x70;
		state.board.tiles[10][10].element = ZOO_E_PLAYER;
		state.board.tiles[10][10].color = 0x1F;
		state.func_draw_sidebar = test_sidebar_update;
		state.player_character = 2;
		state.world.info.health = 100;
		state.world.info.ammo = 0;
		state.world.info.torches = 0;
		state.world.info.torch_ticks = player_case == 0 ? 1 : 0;
		state.world.info.energizer_ticks = player_case == 0 ? 0 : 11;
		state.board.info.time_limit_sec = 0;
		state.current_tick = 0;
		state.tick_duration = 4;
		state.input.delta_x = 0;
		state.input.delta_y = 0;
		state.input.key_pressed = 0;
		state.player_dir_x = 0;
		state.player_dir_y = 0;
		state.game_paused = false;
		state.game_play_exit_requested = false;
		state.sound.enabled = true;
		state.sound.block_queueing = false;
		state.sound.current_priority = -1;
		state.sound.is_playing = false;
		state.sound.buffer_pos = 1;
		state.sound.duration_multiplier = 1;
		state.sound.duration_counter = 1;
		state.sound.buffer_len = 0;
		memset(state.sound.buffer, 0, sizeof(state.sound.buffer));
		zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
		element_draw_outputs[index++] = state.world.info.torch_ticks;
		element_draw_outputs[index++] = state.world.info.energizer_ticks;
		element_draw_outputs[index++] = state.sound.enabled ? 1 : 0;
		element_draw_outputs[index++] = state.sound.block_queueing ? 1 : 0;
		element_draw_outputs[index++] = state.sound.current_priority;
		element_draw_outputs[index++] = state.sound.is_playing ? 1 : 0;
		// Pascal SoundBufferPos is 1-based; LibZoo's internal buffer_pos is 0-based.
		element_draw_outputs[index++] = state.sound.buffer_pos + 1;
		element_draw_outputs[index++] = state.sound.duration_multiplier;
		element_draw_outputs[index++] = state.sound.duration_counter;
		element_draw_outputs[index++] = state.sound.buffer_len;
		for (sound_byte = 0; sound_byte < 14; sound_byte++)
			element_draw_outputs[index++] = sound_byte < state.sound.buffer_len
				? state.sound.buffer[sound_byte] : 0;
	}
	for (direction = 0; direction < 4; direction++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_PUSHER;
		state.board.stats[1].step_x = direction == 0 ? 1 : direction == 1 ? -1 : 0;
		state.board.stats[1].step_y = direction == 2 ? -1 : direction == 3 ? 1 : 0;
		ch = 0;
		zoo_element_defs[ZOO_E_PUSHER].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = direction;
		element_draw_outputs[index++] = ch;
	}
	for (player_case = 0; player_case <= 5; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_DUPLICATOR;
		state.board.stats[1].p1 = player_case;
		ch = 0;
		zoo_element_defs[ZOO_E_DUPLICATOR].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = player_case;
		element_draw_outputs[index++] = ch;
	}
	for (player_case = 0; player_case < 7; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_OBJECT;
		state.board.stats[1].p1 = object_draw_p1_values[player_case];
		ch = 0;
		zoo_element_defs[ZOO_E_OBJECT].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = object_draw_p1_values[player_case];
		element_draw_outputs[index++] = ch;
	}
	for (player_case = 0; player_case < 16; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_LINE;
		for (direction = 0; direction < 4; direction++) {
			if ((player_case & (1 << direction)) != 0)
				line_neighbor_element = (direction & 1) == 0 ? ZOO_E_LINE : ZOO_E_BOARD_EDGE;
			else
				line_neighbor_element = ZOO_E_EMPTY;
			state.board.tiles[10 + direction_x[direction]][10 + direction_y[direction]].element = (uint8_t) line_neighbor_element;
		}
		ch = 0;
		zoo_element_defs[ZOO_E_LINE].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = player_case;
		element_draw_outputs[index++] = ch;
	}
	for (player_case = 0; player_case < 9; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_BOMB;
		state.board.stats[1].p1 = bomb_draw_p1_values[player_case];
		ch = 0;
		zoo_element_defs[ZOO_E_BOMB].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = bomb_draw_p1_values[player_case];
		element_draw_outputs[index++] = state.board.stats[1].p1;
		element_draw_outputs[index++] = ch;
	}
	for (player_case = 0; player_case < 16; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_SPINNING_GUN;
		state.current_tick = player_case;
		ch = 0;
		zoo_element_defs[ZOO_E_SPINNING_GUN].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = player_case;
		element_draw_outputs[index++] = ch;
	}
	reset_movement_state("");
	state.board.tiles[10][10].element = ZOO_E_BLINK_WALL;
	ch = 0;
	zoo_element_defs[ZOO_E_BLINK_WALL].draw_func(&state, 10, 10, &ch);
	element_draw_outputs[index++] = ch;
	for (player_case = 0; player_case < 24; player_case++) {
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_CONVEYOR_CW;
		state.current_tick = player_case;
		ch = 0;
		zoo_element_defs[ZOO_E_CONVEYOR_CW].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = player_case;
		element_draw_outputs[index++] = ch;
		reset_movement_state("");
		state.board.tiles[10][10].element = ZOO_E_CONVEYOR_CCW;
		state.current_tick = player_case;
		ch = 0;
		zoo_element_defs[ZOO_E_CONVEYOR_CCW].draw_func(&state, 10, 10, &ch);
		element_draw_outputs[index++] = player_case;
		element_draw_outputs[index++] = ch;
	}
	return index == (int16_t) (sizeof(element_draw_outputs) / sizeof(element_draw_outputs[0])) ? 0 : 1;
}

uint32_t element_draw_output_ptr(void) {
	return (uint32_t) (uintptr_t) element_draw_outputs;
}

int32_t run_oop_object_tick_capture_checks(void) {
	static char cycle_source[] = "#CYCLE 7\r#END\r";
	static char walk_source[] = "#WALK EAST\r#IDLE\r";
	static char thud_source[] = "#WALK EAST\r#IDLE\r:THUD\r#CYCLE 9\r#END\r";
	static char ended_source[] = "#END\r";
	static char *const scripts[4] = { cycle_source, walk_source, thud_source, ended_source };
	int16_t case_id, output_index = 0;

	for (case_id = 0; case_id < 4; case_id++) {
		reset_movement_state(scripts[case_id]);
		if (case_id == 2) {
			state.board.tiles[11][10].element = ZOO_E_SOLID;
			state.board.tiles[11][10].color = 0x1F;
		}
		if (case_id == 3) {
			state.board.stats[1].step_x = 1;
			state.board.stats[1].data_pos = -1;
		}
		zoo_element_defs[ZOO_E_OBJECT].tick_func(&state, 1);
		object_tick_outputs[output_index++] = case_id + 1;
		object_tick_outputs[output_index++] = state.board.stats[1].x;
		object_tick_outputs[output_index++] = state.board.stats[1].y;
		object_tick_outputs[output_index++] = state.board.stats[1].cycle;
		object_tick_outputs[output_index++] = state.board.stats[1].step_x;
		object_tick_outputs[output_index++] = state.board.stats[1].step_y;
		object_tick_outputs[output_index++] = state.board.stats[1].data_pos;
		object_tick_outputs[output_index++] = state.board.tiles[10][10].element;
		object_tick_outputs[output_index++] = state.board.tiles[11][10].element;
	}
	return output_index == (int16_t) (sizeof(object_tick_outputs) / sizeof(object_tick_outputs[0])) ? 0 : 1;
}

uint32_t object_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) object_tick_outputs;
}

int32_t run_default_element_callback_capture_checks(void) {
	int16_t dx = 7;
	int16_t dy = -5;
	uint8_t ch = 'Z';
	int16_t output_index = 0;
	memset(&state, 0, sizeof(state));
	zoo_world_create(&state);
	state.current_tick = 123;
	state.world.info.health = 73;
	state.board.tiles[4][5].color = 0xB2;
	zoo_element_defs[ZOO_E_EMPTY].tick_func(&state, 0);
	default_element_callback_outputs[output_index++] = state.current_tick;
	default_element_callback_outputs[output_index++] = state.world.info.health;
	default_element_callback_outputs[output_index++] = state.board.tiles[4][5].color;
	zoo_element_defs[ZOO_E_EMPTY].touch_func(&state, 4, 5, 1, &dx, &dy);
	default_element_callback_outputs[output_index++] = dx;
	default_element_callback_outputs[output_index++] = dy;
	default_element_callback_outputs[output_index++] = state.current_tick;
	default_element_callback_outputs[output_index++] = state.world.info.health;
	default_element_callback_outputs[output_index++] = state.board.tiles[4][5].color;
	zoo_element_defs[ZOO_E_EMPTY].draw_func(&state, 4, 5, &ch);
	default_element_callback_outputs[output_index++] = ch;
	default_element_callback_outputs[output_index++] = state.current_tick;
	default_element_callback_outputs[output_index++] = state.world.info.health;
	default_element_callback_outputs[output_index++] = state.board.tiles[4][5].color;
	default_element_callback_outputs[output_index++] = zoo_element_defs[ZOO_E_EMPTY].has_draw_func;
	return output_index == (int16_t) (sizeof(default_element_callback_outputs) / sizeof(default_element_callback_outputs[0])) ? 0 : 1;
}

uint32_t default_element_callback_output_ptr(void) {
	return (uint32_t) (uintptr_t) default_element_callback_outputs;
}

int32_t run_oop_object_touch_capture_checks(void) {
	static char found_script[] = "#CYCLE 3\r#END\r:TOUCH\r#CYCLE 9\r#END\r";
	static char missing_script[] = "#CYCLE 3\r#END\r";
	static char other_script[] = "#CYCLE 4\r#END\r:TOUCH\r#CYCLE 6\r#END\r";
	int16_t case_id;
	int16_t output_index = 0;

	for (case_id = 0; case_id < 4; case_id++) {
		int16_t target_id = 1;
		int16_t source_id = 0;
		int16_t dx = 6;
		int16_t dy = -4;
		reset_movement_state(case_id == 1 ? missing_script
			: (case_id == 3 ? other_script : found_script));
		state.board.stats[1].cycle = 3;
		state.board.stats[1].data_pos = (case_id == 3) ? 3 : 2;
		if (case_id == 2) {
			state.board.stats[1].p2 = 1;
		}
		if (case_id == 3) {
			static char target_script[] = "#CYCLE 3\r#END\r:TOUCH\r#CYCLE 9\r#END\r";
			state.board.tiles[10][10].element = ZOO_E_EMPTY;
			state.board.tiles[8][8].element = ZOO_E_OBJECT;
			state.board.stats[1].x = 8;
			state.board.stats[1].y = 8;
			state.board.stats[1].cycle = 4;
			state.board.stats[1].data_pos = 3;
			state.board.stat_count = 2;
			zoo_stat_clear(&state.board.stats[2]);
			state.board.stats[2].x = 10;
			state.board.stats[2].y = 10;
			state.board.stats[2].cycle = 3;
			state.board.stats[2].data_pos = 4;
			state.board.stats[2].data = target_script;
			state.board.stats[2].data_len = (int16_t) (sizeof(target_script) - 1);
			target_id = 2;
			source_id = 1;
		}
		zoo_element_defs[ZOO_E_OBJECT].touch_func(&state, 10, 10, source_id, &dx, &dy);
		object_touch_outputs[output_index++] = case_id + 1;
		object_touch_outputs[output_index++] = target_id;
		object_touch_outputs[output_index++] = state.board.stats[1].data_pos;
		object_touch_outputs[output_index++] = state.board.stats[2].data_pos;
		object_touch_outputs[output_index++] = state.board.stats[target_id].cycle;
		object_touch_outputs[output_index++] = state.board.stats[target_id].p2;
		object_touch_outputs[output_index++] = dx;
		object_touch_outputs[output_index++] = dy;
	}
	return output_index == (int16_t) (sizeof(object_touch_outputs) / sizeof(object_touch_outputs[0])) ? 0 : 1;
}

uint32_t object_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) object_touch_outputs;
}

static void reset_message_timer_state(int16_t ticks, const char *message,
	int16_t current_stat_tick, int16_t timer_x, int16_t timer_y, bool add_later_stat) {
	zoo_stat *timer;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(message_row_chars, 0, sizeof(message_row_chars));
	memset(message_row_colors, 0, sizeof(message_row_colors));
	message_row_event_count = 0;
	message_row_event_overflow = 0;
	message_row_event_capture_enabled = false;
	video.func_write = test_message_video_write;
	state.d_video = &video;
	zoo_world_create(&state);
	state.tick_duration = 0;
	message_row_event_capture_enabled = true;
	zoo_display_message(&state, ticks, (char *) message);
	timer = &state.board.stats[1];
	if (timer_x != 0 || timer_y != 0) {
		state.board.tiles[timer->x][timer->y] = timer->under;
		timer->x = timer_x;
		timer->y = timer_y;
		timer->under = state.board.tiles[timer_x][timer_y];
		state.board.tiles[timer_x][timer_y].element = ZOO_E_MESSAGE_TIMER;
		state.board.tiles[timer_x][timer_y].color = 0;
	}
	if (add_later_stat) {
		zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, zoo_element_defs[ZOO_E_OBJECT].color,
			1, &zoo_stat_template_default);
	}
	state.current_stat_tick = current_stat_tick;
}

static void capture_message_timer_state(int16_t case_id, int16_t timer_x, int16_t timer_y) {
	int16_t *out = &message_timer_outputs[(case_id - 1) * 138];
	int16_t *cell_out = &message_timer_cell_outputs[(case_id - 1) * MESSAGE_TIMER_CELL_STRIDE];
	int16_t timer_stat = zoo_stat_get_id(&state, timer_x, timer_y);
	int16_t i;
	int16_t message_len = 0;
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	while (message_len < ZOO_LEN_MESSAGE && state.board.info.message[message_len] != '\0') {
		message_len++;
	}
	*out++ = message_len;
	*out++ = timer_stat > 0 ? state.board.stats[timer_stat].p2 : -1;
	*out++ = state.board.tiles[0][0].element;
	*out++ = state.board.tiles[0][0].color;
	*out++ = state.board.tiles[1][0].element;
	*out++ = state.board.tiles[1][0].color;
	for (i = 0; i < 10; i++) {
		*out++ = i < message_len ? (uint8_t) state.board.info.message[i] : -1;
	}
	for (i = 0; i < 60; i++) {
		*out++ = message_row_chars[i];
		*out++ = message_row_colors[i];
	}
	*cell_out++ = (int16_t) message_row_event_count;
	*cell_out++ = (int16_t) message_row_event_overflow;
	for (i = 0; i < message_row_event_count && i < MESSAGE_TIMER_CELL_EVENT_CAPACITY; i++) {
		int field;
		for (field = 0; field < 4; field++)
			*cell_out++ = message_row_event_fields[(i * 4) + field];
	}
}

int32_t run_message_timer_capture_checks(void) {
	reset_message_timer_state(3, "AB", 1, 0, 0, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(1, 0, 0);

	reset_message_timer_state(1, "LAST", 1, 0, 0, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(2, 0, 0);

	reset_message_timer_state(1, "MID", 2, 0, 0, true);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(3, 0, 0);

	reset_message_timer_state(2, "HOLD", 1, 1, 0, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(4, 1, 0);

	reset_message_timer_state(-1, "WRAP", 1, 0, 0, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(5, 0, 0);

	reset_message_timer_state(2, "SIDE", 1, 0, 1, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(6, 0, 1);

	reset_message_timer_state(0, "ZERO", 1, 0, 0, false);
	zoo_element_defs[ZOO_E_MESSAGE_TIMER].tick_func(&state, 1);
	capture_message_timer_state(7, 0, 0);

	reset_message_timer_state(3, "OLD", 1, 0, 0, false);
	memset(message_row_chars, 0, sizeof(message_row_chars));
	memset(message_row_colors, 0, sizeof(message_row_colors));
	message_row_event_count = 0;
	message_row_event_overflow = 0;
	zoo_display_message(&state, 200, "NEW");
	capture_message_timer_state(8, 0, 0);

	reset_message_timer_state(3, "OLD", 1, 0, 0, false);
	memset(message_row_chars, 0, sizeof(message_row_chars));
	memset(message_row_colors, 0, sizeof(message_row_colors));
	message_row_event_count = 0;
	message_row_event_overflow = 0;
	zoo_display_message(&state, 0, "");
	capture_message_timer_state(9, 0, 0);
	return 0;
}

uint32_t message_timer_output_ptr(void) {
	return (uint32_t) (uintptr_t) message_timer_outputs;
}

uint32_t message_timer_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) message_timer_cell_outputs;
}

static void blink_wall_tick_set_tile(int16_t x, int16_t y, uint8_t element, uint8_t color) {
	state.board.tiles[x][y].element = element;
	state.board.tiles[x][y].color = color;
}

static void blink_wall_tick_set_player(int16_t x, int16_t y) {
	state.board.stats[0].x = x;
	state.board.stats[0].y = y;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x70;
	state.board.tiles[x][y].element = ZOO_E_PLAYER;
	state.board.tiles[x][y].color = zoo_element_defs[ZOO_E_PLAYER].color;
}

static void reset_blink_wall_tick_state(int16_t case_id) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.tick_duration = 8;
	zoo_world_create(&state);
	zoo_board_create(&state);
	/* The Pascal element definitions begin each WorldCreate with player glyph 2. */
	state.player_character = 2;
	state.world.info.health = 100;
	state.world.info.board_time_sec = 0;
	state.board.stat_count = 1;
	blink_wall_tick_set_player(5, 5);
	state.board.stats[1].x = 20;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 0;
	state.board.stats[1].step_y = 1;
	state.board.stats[1].p1 = 0;
	state.board.stats[1].p2 = 1;
	state.board.stats[1].p3 = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[20][10].element = ZOO_E_BLINK_WALL;
	state.board.tiles[20][10].color = 7;
	if (case_id == 1) {
		state.board.stats[1].p3 = 3;
	} else if (case_id == 2) {
		state.board.stats[1].p1 = 2;
	} else if (case_id == 3) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_tile(23, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 4) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_tile(21, 10, ZOO_E_BLINK_RAY_EW, 7);
		blink_wall_tick_set_tile(22, 10, ZOO_E_BLINK_RAY_EW, 7);
		blink_wall_tick_set_tile(23, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 5) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_tile(21, 10, ZOO_E_BLINK_RAY_EW, 8);
		blink_wall_tick_set_tile(22, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 6) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_tile(21, 10, ZOO_E_GEM, 0x0e);
		blink_wall_tick_set_tile(22, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 7) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_tile(21, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 8) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_player(21, 10);
		blink_wall_tick_set_tile(21, 11, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(22, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 9) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_player(21, 10);
		blink_wall_tick_set_tile(21, 9, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(22, 10, ZOO_E_SOLID, 0x70);
	} else if (case_id == 10) {
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		blink_wall_tick_set_player(21, 10);
		blink_wall_tick_set_tile(21, 9, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(21, 11, ZOO_E_SOLID, 0x70);
	} else if (case_id == 11) {
		blink_wall_tick_set_player(20, 11);
		blink_wall_tick_set_tile(19, 11, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(20, 12, ZOO_E_SOLID, 0x70);
	} else if (case_id == 12) {
		blink_wall_tick_set_player(20, 11);
		blink_wall_tick_set_tile(21, 11, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(20, 12, ZOO_E_SOLID, 0x70);
	} else if (case_id == 13) {
		blink_wall_tick_set_player(20, 11);
		blink_wall_tick_set_tile(19, 11, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(21, 11, ZOO_E_SOLID, 0x70);
		blink_wall_tick_set_tile(20, 12, ZOO_E_SOLID, 0x70);
	} else if (case_id == 14) {
		blink_wall_tick_set_tile(20, 11, ZOO_E_BLINK_RAY_NS, 7);
		blink_wall_tick_set_tile(20, 12, ZOO_E_BLINK_RAY_NS, 7);
		blink_wall_tick_set_tile(20, 13, ZOO_E_SOLID, 0x70);
	} else if (case_id == 15) {
		blink_wall_tick_set_tile(20, 11, ZOO_E_GEM, 0x0e);
		blink_wall_tick_set_tile(20, 12, ZOO_E_SOLID, 0x70);
	}
	state.current_stat_tick = 1;
	video_write_count = 0;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
}

static void capture_blink_wall_tick_state(int16_t case_id) {
	int16_t *out = &blink_wall_tick_outputs[(case_id - 1) * BLINK_WALL_TICK_OUTPUT_STRIDE];
	int16_t timer_stat = zoo_stat_get_id(&state, 0, 0);
	int16_t message_len = 0;
	int16_t i;
	int16_t ray_x;
	int16_t ray_y;
	while (message_len < ZOO_LEN_MESSAGE && state.board.info.message[message_len] != '\0') {
		message_len++;
	}
	*out++ = case_id;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = timer_stat > 0 ? state.board.stats[timer_stat].p2 : -1;
	*out++ = message_len;
	for (i = 0; i < 5; i++) {
		*out++ = i < message_len ? (uint8_t) state.board.info.message[i] : -1;
	}
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].p1;
	*out++ = state.board.stats[1].p2;
	*out++ = state.board.stats[1].p3;
	for (i = 0; i < 5; i++) {
		ray_x = state.board.stats[1].x + (i * state.board.stats[1].step_x);
		ray_y = state.board.stats[1].y + (i * state.board.stats[1].step_y);
		*out++ = state.board.tiles[ray_x][ray_y].element;
		*out++ = state.board.tiles[ray_x][ray_y].color;
	}
	ray_x = state.board.stats[1].x + state.board.stats[1].step_x;
	ray_y = state.board.stats[1].y + state.board.stats[1].step_y;
	*out++ = state.board.tiles[ray_x + 1][ray_y].element;
	*out++ = state.board.tiles[ray_x + 1][ray_y].color;
	*out++ = state.board.tiles[ray_x - 1][ray_y].element;
	*out++ = state.board.tiles[ray_x - 1][ray_y].color;
	*out++ = state.board.tiles[ray_x][ray_y - 1].element;
	*out++ = state.board.tiles[ray_x][ray_y - 1].color;
	*out++ = state.board.tiles[ray_x][ray_y + 1].element;
	*out++ = state.board.tiles[ray_x][ray_y + 1].color;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
}

int32_t run_blink_wall_tick_capture_checks(void) {
	int16_t case_id;
	memset(blink_wall_tick_cell_outputs, 0, sizeof(blink_wall_tick_cell_outputs));
	for (case_id = 1; case_id <= BLINK_WALL_TICK_CASE_COUNT; case_id++) {
		reset_blink_wall_tick_state(case_id);
		blink_wall_tick_cell_case_index = case_id - 1;
		blink_wall_tick_cell_event_count = 0;
		blink_wall_tick_cell_event_overflow = 0;
		blink_wall_tick_cell_capture_enabled = true;
		zoo_element_defs[ZOO_E_BLINK_WALL].tick_func(&state, 1);
		blink_wall_tick_cell_capture_enabled = false;
		blink_wall_tick_cell_outputs[(case_id - 1) * BLINK_WALL_TICK_CELL_OUTPUT_STRIDE] =
			blink_wall_tick_cell_event_count;
		blink_wall_tick_cell_outputs[(case_id - 1) * BLINK_WALL_TICK_CELL_OUTPUT_STRIDE + 1] =
			blink_wall_tick_cell_event_overflow;
		capture_blink_wall_tick_state(case_id);
	}
	return 0;
}

uint32_t blink_wall_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) blink_wall_tick_outputs;
}

uint32_t blink_wall_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) blink_wall_tick_cell_outputs;
}

int32_t run_scroll_tick_capture_checks(void) {
	int16_t color;
	int16_t *out = scroll_tick_outputs;

	memset(scroll_tick_cell_outputs, 0, sizeof(scroll_tick_cell_outputs));
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.board.stat_count = 1;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.tiles[10][10].element = ZOO_E_SCROLL;
	state.current_stat_tick = 1;

	for (color = 0; color < 256; color++) {
		int offset = color * SCROLL_TICK_CELL_OUTPUT_STRIDE;
		state.board.tiles[10][10].color = (uint8_t) color;
		scroll_tick_cell_case_index = color;
		scroll_tick_cell_event_count = 0;
		scroll_tick_cell_event_overflow = 0;
		scroll_tick_cell_outputs[offset] = (int16_t) (color + 1);
		scroll_tick_cell_capture_enabled = true;
		zoo_element_defs[ZOO_E_SCROLL].tick_func(&state, 1);
		scroll_tick_cell_capture_enabled = false;
		scroll_tick_cell_outputs[offset + 1] = (int16_t) scroll_tick_cell_event_count;
		scroll_tick_cell_outputs[offset + 2] = (int16_t) scroll_tick_cell_event_overflow;
		*out++ = color;
		*out++ = state.board.tiles[10][10].color;
	}
	return 0;
}

uint32_t scroll_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) scroll_tick_outputs;
}

uint32_t scroll_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) scroll_tick_cell_outputs;
}

int32_t run_scroll_touch_capture_checks(void) {
	static const char *scripts[2] = {
		"First line\rSecond line\r",
		"@Scroll custom title\rFirst line\rSecond line\r"
	};
	static const char *titles[2] = { "Scroll", "Scroll custom title" };
	int16_t dx = 0;
	int16_t dy = 0;
	int case_index;
	/* Pascal ZZT initializes (5,3,50,18); LibZoo stores width cells and
	 * height+1 rows but draws width-1 visible cells for the same geometry. */
	zoo_window_set_position(5, 3, 50, 19);

	for (case_index = 0; case_index < 2; case_index++) {
		int16_t *out = scroll_touch_outputs + (case_index * 416);
		int16_t *cell_out = scroll_window_cell_outputs + (case_index * SCROLL_WINDOW_CELL_STRIDE);
		zoo_tick_retval tick_result;
		int frame;
		int title_length;
		int window_line_count;
		char window_title[51];
		int i;
		reset_movement_state(scripts[case_index]);
		video.func_write = test_video_write;
		video.func_read = test_video_read;
		video.func_store_display = test_video_store_display;
		state.d_video = &video;
		for (i = 0; i < 25; i++) {
			int x;
			for (x = 0; x < 80; x++) {
				int offset = (i * 80 + x) * 2;
				uint8_t character = (uint8_t) (x * 17 + i * 7);
				uint8_t color = (uint8_t) (x * 3 + i * 5);
				scroll_window_screen[offset] = color;
				scroll_window_screen[offset + 1] = character;
				scroll_window_initial_screen[offset] = color;
				scroll_window_initial_screen[offset + 1] = character;
			}
		}
		memset(cell_out, 0, SCROLL_WINDOW_CELL_STRIDE * sizeof(*cell_out));
		scroll_window_cell_count = 0;
		scroll_window_cell_overflow = 0;
		scroll_window_case_index = case_index;
		state.board.tiles[10][10].element = ZOO_E_SCROLL;
		state.sound.enabled = false;
		state.sound.current_priority = -1;
		state.sound.duration_multiplier = 1;
		state.sound.duration_counter = 1;
		memset(scroll_touch_lines, 0, sizeof(scroll_touch_lines));
		scroll_touch_line_count = 0;
		capture_scroll_touch_lines = true;
		zoo_element_defs[ZOO_E_SCROLL].touch_func(&state, 10, 10, 0, &dx, &dy);
		capture_scroll_touch_lines = false;
		if (state.object_window.line_count != 2) return 1 + case_index;
		if (strcmp(state.object_window.title, titles[case_index]) != 0) return 3 + case_index;
		if (scroll_touch_line_count != 2
			|| strcmp(scroll_touch_lines[0], "First line") != 0
			|| strcmp(scroll_touch_lines[1], "Second line") != 0) return 5 + case_index;
		window_line_count = state.object_window.line_count;
		title_length = (int) strlen(state.object_window.title);
		memcpy(window_title, state.object_window.title, (size_t) title_length + 1);
		if (!state.object_window_request) return 7 + case_index;
		state.object_window.state = 0;
		state.object_window.counter = 0;
		state.object_window.disable_transitions = false;
		scroll_window_capture_enabled = true;
		for (frame = 0; frame < 32 && state.object_window.state != 2; frame++) {
			tick_result = zoo_window_classic_tick(&state, &state.object_window);
			if (tick_result != RETURN_NEXT_FRAME) return 9 + case_index;
		}
		if (state.object_window.state != 2) return 11 + case_index;
		zoo_input_action_down(&state.input, ZOO_ACTION_CANCEL);
		tick_result = zoo_window_classic_tick(&state, &state.object_window);
		if (tick_result != RETURN_NEXT_FRAME || state.object_window.state != 3) return 13 + case_index;
		for (frame = 0; frame < 32; frame++) {
			tick_result = zoo_window_classic_tick(&state, &state.object_window);
			if (tick_result == EXIT) break;
			if (tick_result != RETURN_NEXT_FRAME) return 15 + case_index;
		}
		if (frame >= 32) return 31 + case_index;
		if (tick_result != EXIT) return 33 + case_index;
		/* Resume the real Scroll touch callback after the classic modal exits. */
		state.call_stack.state = 1;
		zoo_element_defs[ZOO_E_SCROLL].touch_func(&state, 10, 10, 0, &dx, &dy);
		if (state.call_stack.state != 0) return 19 + case_index;
		scroll_window_capture_enabled = false;
		if (scroll_window_cell_overflow) return 21 + case_index;
		cell_out[0] = (int16_t) scroll_window_cell_count;
		cell_out[1] = (int16_t) scroll_window_cell_overflow;
		for (i = 0; i < 4000; i++) {
			int cell_index = i >> 1;
			if (cell_index != ((9 * 80) + 9)
				&& scroll_window_screen[i] != scroll_window_initial_screen[i]) return 23 + case_index;
			scroll_window_screen_outputs[case_index * 4000 + i] =
				(i % 2 == 0) ? scroll_window_screen[i + 1] : scroll_window_screen[i - 1];
		}
		*out++ = window_line_count;
		*out++ = title_length;
		for (i = 0; i < 50; i++)
			*out++ = (i < title_length) ? (uint8_t) window_title[i] : 0;
		*out++ = scroll_touch_line_count;
		for (i = 0; i < 2; i++) {
			int line_length = (int) strlen(scroll_touch_lines[i]);
			int j;
			*out++ = line_length;
			for (j = 0; j < 50; j++)
				*out++ = (j < line_length) ? (uint8_t) scroll_touch_lines[i][j] : 0;
		}
		*out++ = state.sound.current_priority;
		*out++ = state.sound.is_playing ? 1 : 0;
		*out++ = state.sound.buffer_pos + 1;
		*out++ = state.sound.duration_multiplier;
		*out++ = state.sound.duration_counter;
		*out++ = state.sound.buffer_len;
		for (i = 0; i < 255; i++)
			*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
		if (out != scroll_touch_outputs + ((case_index + 1) * 416)) return 35 + case_index;
	}
	return 0;
}

uint32_t scroll_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) scroll_touch_outputs;
}

uint32_t scroll_window_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) scroll_window_cell_outputs;
}

uint32_t scroll_window_screen_output_ptr(void) {
	return (uint32_t) (uintptr_t) scroll_window_screen_outputs;
}

static void reset_bear_state(int16_t player_x, int16_t player_y, int16_t bear_x,
	int16_t bear_y, int16_t p1) {
	reset_movement_state("");
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0;
	state.board.stats[0].x = (uint8_t) player_x;
	state.board.stats[0].y = (uint8_t) player_y;
	state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
	state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = (uint8_t) bear_x;
	state.board.stats[1].y = (uint8_t) bear_y;
	state.board.stats[1].p1 = p1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[bear_x][bear_y].element = ZOO_E_BEAR;
	state.board.tiles[bear_x][bear_y].color = zoo_element_defs[ZOO_E_BEAR].color;
}

static int check_bear_chase(void) {
	reset_bear_state(15, 13, 10, 10, 0);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].element != ZOO_E_BEAR) return 2;

	reset_bear_state(10, 13, 10, 10, 0);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 11) return 3;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][11].element != ZOO_E_BEAR) return 4;

	reset_bear_state(15, 13, 10, 10, 6);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10) return 5;
	if (state.board.tiles[10][10].element != ZOO_E_BEAR) return 6;
	return 0;
}

static void capture_bear_tick_state(int16_t case_id) {
	int16_t *out = &bear_tick_outputs[(case_id - 1) * 7];
	*out++ = case_id;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
}

int32_t run_bear_tick_capture_checks(void) {
	reset_bear_state(15, 13, 10, 10, 0);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_tick_state(1);

	reset_bear_state(10, 13, 10, 10, 0);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_tick_state(2);

	reset_bear_state(15, 13, 10, 10, 6);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_tick_state(3);

	reset_bear_state(15, 13, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x2F;
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_tick_state(4);
	return 0;
}

uint32_t bear_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) bear_tick_outputs;
}

static void reset_bear_attack_state(bool attack_player) {
	int16_t player_x = attack_player ? 11 : 15;
	reset_bear_state(player_x, 10, 10, 10, 0);
	state.board.stats[1].step_x = 0;
	state.board.stats[1].step_y = 0;
	state.board.stats[1].cycle = 1;
	state.board.stats[1].p2 = 0;
	state.board.stats[1].p3 = 0;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.stats[1].data = NULL;
	state.board.stats[1].data_len = 0;
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[0][0].color = 0;
	state.board.tiles[11][10].element = attack_player ? ZOO_E_PLAYER : ZOO_E_BREAKABLE;
	state.board.tiles[11][10].color = attack_player ? zoo_element_defs[ZOO_E_PLAYER].color : 0x3A;
	state.world.info.health = 15;
	state.board.info.reenter_when_zapped = false;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.current_stat_tick = 1;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
}

static void capture_bear_attack_state(int16_t case_id) {
	int16_t *out = &bear_attack_outputs[(case_id - 5) * BEAR_ATTACK_OUTPUT_STRIDE];
	int16_t message_length = (int16_t) strlen(state.board.info.message);
	int16_t i;
	*out++ = case_id;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[0][0].element;
	*out++ = state.board.tiles[0][0].color;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].p2;
	*out++ = message_length;
	for (i = 0; i < 5; i++) *out++ = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 8; i++) *out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
}

int32_t run_bear_attack_capture_checks(void) {
	reset_bear_attack_state(true);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_attack_state(5);

	reset_bear_attack_state(false);
	zoo_element_defs[ZOO_E_BEAR].tick_func(&state, 1);
	capture_bear_attack_state(6);
	return 0;
}

uint32_t bear_attack_output_ptr(void) {
	return (uint32_t) (uintptr_t) bear_attack_outputs;
}

static void reset_shark_state(int16_t player_x, int16_t player_y, int16_t shark_x,
	int16_t shark_y, uint32_t seed) {
	reset_movement_state("");
	state.func_random = test_shark_random;
	state.func_draw_sidebar = test_sidebar_update;
	shark_random_seed = seed;
	shark_random_count = 0;
	memset(shark_random_max, 0, sizeof(shark_random_max));
	memset(shark_random_value, 0, sizeof(shark_random_value));
	state.board.stats[0].x = (uint8_t) player_x;
	state.board.stats[0].y = (uint8_t) player_y;
	state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
	state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = (uint8_t) shark_x;
	state.board.stats[1].y = (uint8_t) shark_y;
	state.board.stats[1].p1 = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[shark_x][shark_y].element = ZOO_E_SHARK;
	state.board.tiles[shark_x][shark_y].color = zoo_element_defs[ZOO_E_SHARK].color;
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[0][0].color = 0;
	state.board.stats[1].cycle = 1;
	state.current_stat_tick = 1;
	state.world.info.health = 15;
	state.world.info.board_time_sec = 7;
	state.world.info.energizer_ticks = 0;
	state.board.info.reenter_when_zapped = false;
	state.tick_duration = 4;
}

static int check_shark_water_only_movement(void) {
	reset_shark_state(13, 10, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_WATER;
	state.board.tiles[11][10].color = 0x13;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].element != ZOO_E_SHARK) return 2;
	if (state.board.stats[1].under.element != ZOO_E_WATER
		|| state.board.stats[1].under.color != 0x13) return 3;

	reset_shark_state(13, 10, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10) return 4;
	if (state.board.tiles[10][10].element != ZOO_E_SHARK
		|| state.board.tiles[11][10].element != ZOO_E_EMPTY) return 5;
	return 0;
}

static void capture_shark_tick_state(int16_t case_id) {
	int16_t *out = &shark_tick_outputs[(case_id - 1) * SHARK_TICK_OUTPUT_STRIDE];
	int16_t message_length = (int16_t) strlen(state.board.info.message);
	int16_t i;
	uint32_t random_seed = shark_random_seed;
	*out++ = case_id;
	*out++ = shark_random_count > 0 ? shark_random_value[0] : -1;
	*out++ = shark_random_count > 1 ? shark_random_value[1] : -1;
	*out++ = shark_signed_word((uint16_t) random_seed);
	*out++ = shark_signed_word((uint16_t) (random_seed >> 16));
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	*out++ = message_length;
	for (i = 0; i < 5; i++) *out++ = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.board_time_sec;
	*out++ = shark_random_count;
	for (i = 0; i < 3; i++) *out++ = i < shark_random_count ? shark_random_max[i] : -1;
	for (i = 0; i < 3; i++) *out++ = i < shark_random_count ? shark_random_value[i] : -1;
}

int32_t run_shark_tick_capture_checks(void) {
	reset_shark_state(13, 10, 10, 10, 3);
	state.board.tiles[11][10].element = ZOO_E_WATER;
	state.board.tiles[11][10].color = 0x13;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	capture_shark_tick_state(1);

	reset_shark_state(13, 10, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_WATER;
	state.board.tiles[11][10].color = 0x13;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	capture_shark_tick_state(2);

	reset_shark_state(13, 10, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	capture_shark_tick_state(3);

	reset_shark_state(11, 10, 10, 10, 0);
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	zoo_element_defs[ZOO_E_SHARK].tick_func(&state, 1);
	capture_shark_tick_state(4);
	return 0;
}

uint32_t shark_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) shark_tick_outputs;
}

static void reset_lion_state(int16_t player_x, int16_t player_y, int16_t lion_x,
	int16_t lion_y, int16_t p1, uint32_t seed) {
	reset_movement_state("");
	state.func_random = test_lion_random;
	state.func_draw_sidebar = test_sidebar_update;
	lion_random_seed = seed;
	lion_random_count = 0;
	memset(lion_random_max, 0, sizeof(lion_random_max));
	memset(lion_random_value, 0, sizeof(lion_random_value));
	state.board.stats[0].x = (uint8_t) player_x;
	state.board.stats[0].y = (uint8_t) player_y;
	state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
	state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = (uint8_t) lion_x;
	state.board.stats[1].y = (uint8_t) lion_y;
	state.board.stats[1].p1 = p1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[1].cycle = 1;
	state.board.tiles[lion_x][lion_y].element = ZOO_E_LION;
	state.board.tiles[lion_x][lion_y].color = zoo_element_defs[ZOO_E_LION].color;
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[0][0].color = 0;
	state.world.info.health = 15;
	state.world.info.board_time_sec = 7;
	state.world.info.energizer_ticks = 0;
	state.board.info.reenter_when_zapped = false;
	memset(state.board.info.message, 0, sizeof(state.board.info.message));
	state.current_stat_tick = 1;
}

static int check_lion_direction_branches(void) {
	reset_lion_state(13, 11, 10, 10, 0, 3);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	if (lion_random_count != 2 || lion_random_max[0] != 10
		|| lion_random_max[1] != 3) return 1;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 2;

	reset_lion_state(13, 13, 10, 10, 0, 26);
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	if (lion_random_count != 3 || lion_random_max[0] != 10
		|| lion_random_max[1] != 3 || lion_random_max[2] != 2) return 3;
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 11) return 4;

	reset_lion_state(13, 10, 10, 10, 0, 0);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	if (lion_random_count != 2 || lion_random_max[0] != 10
		|| lion_random_max[1] != 2) return 5;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 6;

	reset_lion_state(13, 11, 10, 10, 0, 3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10) return 7;

	reset_lion_state(11, 10, 10, 10, 0, 0);
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	if (state.world.info.health != 5 || state.board.stat_count != 1) return 8;
	return 0;
}

static void capture_lion_tick_state(int16_t case_id, int16_t target_x, int16_t target_y) {
	int16_t *out = &lion_tick_outputs[(case_id - 1) * 31];
	int16_t i;
	int16_t message_length = (int16_t) strlen(state.board.info.message);
	*out++ = case_id;
	*out++ = lion_random_count;
	for (i = 0; i < 3; i++) *out++ = i < lion_random_count ? lion_random_value[i] : -1;
	for (i = 0; i < 3; i++) *out++ = i < lion_random_count ? lion_random_max[i] : -1;
	*out++ = lion_signed_word((uint16_t) lion_random_seed);
	*out++ = lion_signed_word((uint16_t) (lion_random_seed >> 16));
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = target_x;
	*out++ = target_y;
	*out++ = state.board.tiles[target_x][target_y].element;
	*out++ = state.board.tiles[target_x][target_y].color;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	*out++ = message_length;
	for (i = 0; i < 5; i++) *out++ = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.board_time_sec;
}

int32_t run_lion_tick_capture_checks(void) {
	reset_lion_state(13, 11, 10, 10, 0, 3);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	capture_lion_tick_state(1, 11, 10);

	reset_lion_state(13, 13, 10, 10, 0, 26);
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	capture_lion_tick_state(2, 10, 11);

	reset_lion_state(13, 10, 10, 10, 0, 0);
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	capture_lion_tick_state(3, 11, 10);

	reset_lion_state(13, 11, 10, 10, 0, 3);
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x31;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	capture_lion_tick_state(4, 11, 10);

	reset_lion_state(11, 10, 10, 10, 0, 0);
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	zoo_element_defs[ZOO_E_LION].tick_func(&state, 1);
	capture_lion_tick_state(5, 11, 10);
	return 0;
}

uint32_t lion_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) lion_tick_outputs;
}

static void reset_ruffian_state(void) {
	reset_movement_state("");
	state.func_random = test_creature_random;
	state.func_draw_sidebar = test_sidebar_update;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	state.board.stats[0].x = 20;
	state.board.stats[0].y = 10;
	state.board.tiles[20][10].element = ZOO_E_PLAYER;
	state.board.tiles[20][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].p1 = 8;
	state.board.stats[1].p2 = 8;
	state.board.stats[1].step_x = 0;
	state.board.stats[1].step_y = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[1].cycle = 1;
	state.board.tiles[10][10].element = ZOO_E_RUFFIAN;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_RUFFIAN].color;
	state.board.tiles[11][10].color = 0;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0;
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[0][0].color = 0;
	state.world.info.health = 15;
	state.world.info.board_time_sec = 7;
	state.world.info.energizer_ticks = 0;
	state.board.info.reenter_when_zapped = false;
	memset(state.board.info.message, 0, sizeof(state.board.info.message));
	state.current_stat_tick = 1;
	state.tick_duration = 4;
}

static int check_ruffian_wake_and_stop(void) {
	reset_ruffian_state();
	creature_random_value[0] = 16;
	creature_random_value[1] = 8;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 17
		|| creature_random_max[1] != 9 || creature_random_max[2] != 2) return 1;
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10
		|| state.board.stats[1].step_x != 1 || state.board.stats[1].step_y != 0) return 2;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0x70
		|| state.board.tiles[10][10].element != ZOO_E_RUFFIAN
		|| state.board.tiles[10][10].color != zoo_element_defs[ZOO_E_RUFFIAN].color
		|| state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0) return 7;

	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 9
		|| creature_random_max[1] != 2 || creature_random_max[2] != 17) return 3;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10
		|| state.board.stats[1].step_x != 1 || state.board.stats[1].step_y != 0) return 4;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0
		|| state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70
		|| state.board.tiles[11][10].element != ZOO_E_RUFFIAN
		|| state.board.tiles[11][10].color != zoo_element_defs[ZOO_E_RUFFIAN].color
		|| state.board.tiles[12][10].element != ZOO_E_EMPTY
		|| state.board.tiles[12][10].color != 0) return 8;

	state.board.stats[1].p1 = 0;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	creature_random_value[0] = 8;
	creature_random_value[1] = 16;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 2 || creature_random_max[0] != 9
		|| creature_random_max[1] != 17) return 5;
	if (state.board.stats[1].x != 12 || state.board.stats[1].y != 10
		|| state.board.stats[1].step_x != 0 || state.board.stats[1].step_y != 0) return 6;
	if (state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0
		|| state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0
		|| state.board.tiles[12][10].element != ZOO_E_RUFFIAN
		|| state.board.tiles[12][10].color != zoo_element_defs[ZOO_E_RUFFIAN].color) return 9;

	reset_ruffian_state();
	creature_random_value[0] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 1 || creature_random_max[0] != 17
		|| creature_random_value[0] != 0) return 10;
	if (state.board.stats[1].step_x != 0 || state.board.stats[1].step_y != 0) return 11;

	reset_ruffian_state();
	state.board.stats[1].p1 = 0;
	creature_random_value[0] = 16;
	creature_random_value[1] = 1;
	creature_random_value[2] = 2;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 17
		|| creature_random_max[1] != 9 || creature_random_max[2] != 3) return 12;
	if (state.board.stats[1].step_x != 1 || state.board.stats[1].step_y != 0) return 13;

	reset_ruffian_state();
	state.board.stats[1].step_x = 1;
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x1F;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 2 || creature_random_max[0] != 9
		|| creature_random_max[1] != 2) return 14;
	if (state.board.stats[1].x != 10 || state.board.stats[1].y != 10
		|| state.board.stats[1].step_x != 0 || state.board.stats[1].step_y != 0
		|| state.board.tiles[11][10].element != ZOO_E_SOLID) return 15;

	reset_ruffian_state();
	state.board.tiles[20][10].element = ZOO_E_EMPTY;
	state.board.tiles[20][10].color = 0x70;
	state.board.stats[0].x = 11;
	state.board.stats[0].y = 10;
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].step_x = 1;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	if (creature_random_count != 2 || creature_random_max[0] != 9
		|| creature_random_max[1] != 2) return 16;
	if (state.world.info.health != 5 || state.board.stat_count != 1
		|| strcmp(state.board.info.message, "Ouch!") != 0
		|| state.board.tiles[11][10].color != 0x7F
		|| state.current_stat_tick != 0 || state.world.info.board_time_sec != 0) return 17;
	return 0;
}

static void capture_ruffian_tick_state(int16_t case_id) {
	int16_t *out = &ruffian_tick_outputs[(case_id - 1) * 34];
	int16_t i;
	int16_t message_length = (int16_t) strlen(state.board.info.message);
	*out++ = case_id;
	*out++ = creature_random_count;
	for (i = 0; i < 3; i++) {
		*out++ = i < creature_random_count ? creature_random_value[i] : -1;
	}
	for (i = 0; i < 3; i++) {
		*out++ = i < creature_random_count ? creature_random_max[i] : -1;
	}
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].step_x;
	*out++ = state.board.stats[1].step_y;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.world.info.health;
	*out++ = state.board.stat_count;
	*out++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	*out++ = message_length;
	for (i = 0; i < 5; i++) *out++ = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	*out++ = state.current_stat_tick;
	*out++ = state.world.info.board_time_sec;
	*out++ = state.board.stats[1].p2;
}

int32_t run_ruffian_tick_capture_checks(void) {
	reset_ruffian_state();
	creature_random_value[0] = 16;
	creature_random_value[1] = 8;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(1);

	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(2);

	state.board.stats[1].p1 = 0;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	creature_random_value[0] = 8;
	creature_random_value[1] = 16;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(3);

	reset_ruffian_state();
	creature_random_value[0] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(4);

	reset_ruffian_state();
	state.board.stats[1].p1 = 0;
	creature_random_value[0] = 16;
	creature_random_value[1] = 1;
	creature_random_value[2] = 2;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(5);

	reset_ruffian_state();
	state.board.stats[1].step_x = 1;
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x1F;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(6);

	reset_ruffian_state();
	state.board.tiles[20][10].element = ZOO_E_EMPTY;
	state.board.tiles[20][10].color = 0x70;
	state.board.stats[0].x = 11;
	state.board.stats[0].y = 10;
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].step_x = 1;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(7);

	reset_ruffian_state();
	state.board.tiles[20][10].element = ZOO_E_EMPTY;
	state.board.tiles[20][10].color = 0x70;
	state.board.stats[0].x = 20;
	state.board.stats[0].y = 15;
	state.board.tiles[20][15].element = ZOO_E_PLAYER;
	state.board.tiles[20][15].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].step_x = 1;
	creature_random_value[0] = 0;
	zoo_element_defs[ZOO_E_RUFFIAN].tick_func(&state, 1);
	capture_ruffian_tick_state(8);
	return 0;
}

uint32_t ruffian_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) ruffian_tick_outputs;
}

static void reset_tiger_state(int16_t player_x, int16_t player_y, int16_t p2) {
	reset_lion_state(player_x, player_y, 10, 10, 0, 0);
	state.func_random = test_creature_random;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	state.board.stats[1].p2 = p2;
	state.board.tiles[10][10].element = ZOO_E_TIGER;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_TIGER].color;
}

static int check_tiger_shot_priority(void) {
	reset_tiger_state(11, 13, 0);
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	state.board.tiles[10][11].color = zoo_element_defs[ZOO_E_SOLID].color;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 10
		|| creature_random_max[1] != 10 || creature_random_max[2] != 2) return 1;
	if (state.board.stat_count != 1 || state.board.stats[1].x != 11
		|| state.board.stats[1].y != 10) return 2;
	if (state.board.tiles[10][11].element != ZOO_E_SOLID
		|| state.board.tiles[11][10].element != ZOO_E_TIGER) return 3;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70
		|| state.board.tiles[10][11].color != zoo_element_defs[ZOO_E_SOLID].color
		|| state.board.tiles[11][10].color != zoo_element_defs[ZOO_E_TIGER].color) return 7;

	reset_tiger_state(13, 10, 0x80);
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 10
		|| creature_random_max[1] != 10 || creature_random_max[2] != 2) return 4;
	if (state.board.stat_count != 2) return 5;
	if (state.board.tiles[11][10].element != ZOO_E_STAR
		|| state.board.stats[2].p1 != 1 || state.board.stats[2].step_x != 1
		|| state.board.stats[2].step_y != 0 || state.board.stats[2].p2 != 100) return 6;
	if (state.board.tiles[10][10].element != ZOO_E_TIGER
		|| state.board.tiles[10][10].color != zoo_element_defs[ZOO_E_TIGER].color
		|| state.board.tiles[10][11].element != ZOO_E_EMPTY
		|| state.board.tiles[10][11].color != 0
		|| state.board.tiles[11][10].color != 9) return 8;

	reset_tiger_state(12, 10, 0);
	creature_random_value[0] = 1;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 10
		|| creature_random_max[1] != 10 || creature_random_max[2] != 2) return 9;
	if (state.board.stat_count != 1 || state.board.stats[1].x != 11
		|| state.board.stats[1].y != 10) return 10;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].element != ZOO_E_TIGER
		|| state.board.tiles[12][10].element != ZOO_E_PLAYER
		|| state.board.tiles[10][9].element != ZOO_E_EMPTY) return 11;

	reset_tiger_state(11, 7, 0);
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	if (creature_random_count != 3 || creature_random_max[0] != 10
		|| creature_random_max[1] != 10 || creature_random_max[2] != 2) return 12;
	if (state.board.stat_count != 2 || state.board.stats[2].x != 10
		|| state.board.stats[2].y != 9) return 13;
	if (state.board.tiles[10][9].element != ZOO_E_BULLET
		|| state.board.tiles[11][10].element != ZOO_E_TIGER
		|| state.board.tiles[11][9].element == ZOO_E_BULLET) return 14;
	return 0;
}

static void capture_tiger_tick_state(int16_t case_id) {
	static const int16_t tile_x[4] = { 10, 10, 11, 10 };
	static const int16_t tile_y[4] = { 10, 11, 10, 9 };
	int16_t *out = &tiger_tick_outputs[(case_id - 1) * 25];
	int16_t i;
	*out++ = case_id;
	*out++ = creature_random_count;
	for (i = 0; i < 3; i++) *out++ = creature_random_value[i];
	for (i = 0; i < 3; i++) *out++ = creature_random_max[i];
	*out++ = state.board.stat_count;
	if (state.board.stat_count > 0) {
		*out++ = state.board.stats[1].x;
		*out++ = state.board.stats[1].y;
	} else {
		*out++ = -1;
		*out++ = -1;
	}
	for (i = 0; i < 4; i++) {
		*out++ = state.board.tiles[tile_x[i]][tile_y[i]].element;
		*out++ = state.board.tiles[tile_x[i]][tile_y[i]].color;
	}
	if (state.board.stat_count > 1) {
		*out++ = state.board.stats[2].x;
		*out++ = state.board.stats[2].y;
		*out++ = state.board.stats[2].p1;
		*out++ = state.board.stats[2].step_x;
		*out++ = state.board.stats[2].step_y;
		*out++ = state.board.stats[2].p2;
	} else {
		for (i = 0; i < 6; i++) *out++ = -1;
	}
}

int32_t run_tiger_tick_capture_checks(void) {
	reset_tiger_state(11, 13, 0);
	state.board.tiles[10][11].element = ZOO_E_SOLID;
	state.board.tiles[10][11].color = zoo_element_defs[ZOO_E_SOLID].color;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	capture_tiger_tick_state(1);

	reset_tiger_state(13, 10, 0x80);
	state.board.tiles[10][11].element = ZOO_E_EMPTY;
	state.board.tiles[10][11].color = 0;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0;
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	capture_tiger_tick_state(2);

	reset_tiger_state(12, 10, 0);
	creature_random_value[0] = 1;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	capture_tiger_tick_state(3);

	reset_tiger_state(11, 7, 0);
	creature_random_value[0] = 0;
	creature_random_value[1] = 0;
	creature_random_value[2] = 0;
	zoo_element_defs[ZOO_E_TIGER].tick_func(&state, 1);
	capture_tiger_tick_state(4);
	return 0;
}

uint32_t tiger_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) tiger_tick_outputs;
}

static int check_star_tick_period_and_water(void) {
	reset_movement_state("");
	state.func_random = test_creature_random;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	state.board.stats[0].x = 13;
	state.board.stats[0].y = 10;
	state.board.tiles[13][10].element = ZOO_E_PLAYER;
	state.board.tiles[13][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].p2 = 4;
	state.board.tiles[10][10].element = ZOO_E_STAR;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_STAR].color;
	state.board.tiles[11][10].element = ZOO_E_WATER;
	state.board.tiles[11][10].color = 0x13;

	zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
	if (state.board.stats[1].p2 != 3 || state.board.stats[1].x != 10
		|| state.board.stats[1].y != 10 || creature_random_count != 0) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_STAR
		|| state.board.tiles[10][10].color != 9) return 9;

	zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
	if (state.board.stats[1].p2 != 2) return 2;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10) return 3;
	if (creature_random_count != 1) return 4;
	if (creature_random_max[0] != 2) return 5;
	if (state.board.stats[1].under.element != ZOO_E_WATER
		|| state.board.stats[1].under.color != 0x13) return 6;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70
		|| state.board.tiles[11][10].element != ZOO_E_STAR
		|| state.board.tiles[11][10].color != 9) return 10;

	zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
	if (state.board.stats[1].p2 != 1 || state.board.stats[1].x != 11
		|| state.board.stats[1].y != 10 || creature_random_count != 1) return 7;
	if (state.board.tiles[11][10].element != ZOO_E_STAR
		|| state.board.tiles[11][10].color != 10) return 11;

	zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
	if (state.board.stat_count != 0 || state.board.tiles[11][10].element != ZOO_E_WATER
		|| state.board.tiles[11][10].color != 0x13) return 8;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x70) return 12;
	return 0;
}

static void capture_star_tick_state(int16_t case_id) {
	int16_t *out = &star_tick_outputs[(case_id - 1) * 13];
	*out++ = case_id;
	if (state.board.stat_count > 0) {
		*out++ = state.board.stats[1].p2;
		*out++ = state.board.stats[1].x;
		*out++ = state.board.stats[1].y;
		*out++ = state.board.stats[1].step_x;
		*out++ = state.board.stats[1].step_y;
		*out++ = state.board.stats[1].under.element;
		*out++ = state.board.stats[1].under.color;
	} else {
		int16_t i;
		for (i = 0; i < 7; i++) *out++ = -1;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.stat_count;
}

static void begin_star_tick_cell_capture(int case_index) {
	star_tick_cell_case_index = case_index;
	star_tick_cell_event_count = 0;
	star_tick_cell_event_overflow = 0;
	star_tick_cell_capture_enabled = true;
}

static int finish_star_tick_cell_capture(void) {
	int base = star_tick_cell_case_index * STAR_TICK_CELL_OUTPUT_STRIDE;
	star_tick_cell_capture_enabled = false;
	star_tick_cell_outputs[base] = star_tick_cell_event_count;
	star_tick_cell_outputs[base + 1] = star_tick_cell_event_overflow;
	return star_tick_cell_event_count == 1 && !star_tick_cell_event_overflow ? 0 : 1;
}

int32_t run_star_tick_capture_checks(void) {
	int16_t i;
	reset_movement_state("");
	state.func_random = test_creature_random;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	state.board.stats[0].x = 13;
	state.board.stats[0].y = 10;
	state.board.tiles[13][10].element = ZOO_E_PLAYER;
	state.board.tiles[13][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].p2 = 4;
	state.board.tiles[10][10].element = ZOO_E_STAR;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_STAR].color;
	state.board.tiles[11][10].element = ZOO_E_WATER;
	state.board.tiles[11][10].color = 0x13;
	state.world.info.energizer_ticks = 0;

	for (i = 1; i <= 4; i++) {
		if (i == 1 || i == 3) begin_star_tick_cell_capture(i == 1 ? 0 : 1);
		zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
		if ((i == 1 || i == 3) && finish_star_tick_cell_capture() != 0) return 20 + i;
		capture_star_tick_state(i);
	}
	return 0;
}

uint32_t star_tick_output_ptr(void) {
	return (uint32_t) (uintptr_t) star_tick_outputs;
}

uint32_t star_tick_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) star_tick_cell_outputs;
}

static void capture_star_tick_branch_state(int16_t case_id) {
	int32_t *out = &star_tick_branch_outputs[(case_id - 5) * STAR_TICK_BRANCH_OUTPUT_STRIDE];
	int16_t i;
	*out++ = case_id;
	if (state.board.stat_count > 0) {
		*out++ = state.board.stats[1].p2;
		*out++ = state.board.stats[1].x;
		*out++ = state.board.stats[1].y;
		*out++ = state.board.stats[1].step_x;
		*out++ = state.board.stats[1].step_y;
		*out++ = state.board.stats[1].under.element;
		*out++ = state.board.stats[1].under.color;
	} else {
		for (i = 0; i < 7; i++) *out++ = -1;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.stat_count;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_pos + 1;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 8; i++) *out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	*out++ = state.world.info.health;
	*out++ = state.world.info.score;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
}

static void setup_star_tick_branch_case(uint8_t target_element, uint8_t next_element) {
	reset_movement_state("");
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	state.board.tiles[0][0].color = 0;
	state.func_random = test_creature_random;
	creature_random_count = 0;
	memset(creature_random_max, 0, sizeof(creature_random_max));
	memset(creature_random_value, 0, sizeof(creature_random_value));
	state.board.stat_count = 1;
	state.board.stats[0].x = 13;
	state.board.stats[0].y = 10;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[13][10].element = ZOO_E_PLAYER;
	state.board.tiles[13][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = 0;
	state.board.stats[1].step_y = 0;
	state.board.stats[1].cycle = zoo_element_defs[ZOO_E_STAR].cycle;
	state.board.stats[1].p1 = 0;
	state.board.stats[1].p2 = 3;
	state.board.stats[1].p3 = 0;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[1].data = NULL;
	state.board.stats[1].data_len = 0;
	state.board.tiles[10][10].element = ZOO_E_STAR;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_STAR].color;
	state.board.tiles[11][10].element = target_element;
	state.board.tiles[11][10].color = target_element == ZOO_E_EMPTY
		? 0 : zoo_element_defs[target_element].color;
	state.board.tiles[12][10].element = next_element;
	state.board.tiles[12][10].color = zoo_element_defs[next_element].color;
	if (target_element == ZOO_E_PLAYER) {
		state.board.stats[0].x = 11;
		state.board.tiles[13][10].element = ZOO_E_EMPTY;
		state.board.tiles[13][10].color = zoo_element_defs[ZOO_E_EMPTY].color;
	}
	state.world.info.health = 100;
	state.world.info.score = 0;
	state.world.info.energizer_ticks = 0;
	state.current_stat_tick = 0;
	state.sound.enabled = true;
	state.sound.block_queueing = false;
	state.sound.current_priority = -1;
	state.sound.buffer_pos = 0;
	state.sound.buffer_len = 0;
	state.sound.is_playing = false;
	memset(state.sound.buffer, 0, sizeof(state.sound.buffer));
	state.func_draw_sidebar = test_sidebar_update;
}

int32_t run_star_tick_branch_capture_checks(void) {
	static const uint8_t targets[STAR_TICK_BRANCH_CASE_COUNT] = {
		ZOO_E_EMPTY, ZOO_E_BREAKABLE, ZOO_E_SOLID,
		ZOO_E_PLAYER, ZOO_E_BOULDER, ZOO_E_BOULDER
	};
	static const uint8_t next_targets[STAR_TICK_BRANCH_CASE_COUNT] = {
		ZOO_E_EMPTY, ZOO_E_EMPTY, ZOO_E_EMPTY,
		ZOO_E_EMPTY, ZOO_E_EMPTY, ZOO_E_SOLID
	};
	int16_t i;
	for (i = 0; i < STAR_TICK_BRANCH_CASE_COUNT; i++) {
		int16_t case_id = i + 5;
		setup_star_tick_branch_case(targets[i], next_targets[i]);
		zoo_element_defs[ZOO_E_STAR].tick_func(&state, 1);
		if (creature_random_count != 1) return 100 + case_id;
		if (creature_random_max[0] != 2) return 110 + case_id;
		if (creature_random_value[0] != 0) return 120 + case_id;
		if (case_id == 5 && (state.board.stat_count != 1 || state.board.stats[1].x != 11)) return 130;
		if (case_id == 6 && (state.board.stat_count != 0 || state.board.tiles[11][10].element != ZOO_E_EMPTY)) return 131;
		if (case_id == 7 && (state.board.stat_count != 1 || state.board.stats[1].x != 10
			|| state.board.tiles[11][10].element != ZOO_E_SOLID)) return 132;
		if (case_id == 9 && (state.board.stat_count != 1 || state.board.stats[1].x != 11
			|| state.board.tiles[12][10].element != ZOO_E_BOULDER)) return 133;
		if (case_id == 10 && (state.board.stat_count != 1 || state.board.stats[1].x != 10
			|| state.board.tiles[11][10].element != ZOO_E_BOULDER
			|| state.board.tiles[12][10].element != ZOO_E_SOLID)) return 134;
		capture_star_tick_branch_state(case_id);
	}
	return 0;
}

uint32_t star_tick_branch_output_ptr(void) {
	return (uint32_t) (uintptr_t) star_tick_branch_outputs;
}

static void capture_energizer_touch_outputs(int row, int16_t x, int16_t y, int16_t dx, int16_t dy) {
	int16_t *out = &energizer_touch_state_outputs[row * 18];
	int i;
	*out++ = state.board.tiles[x][y].element;
	*out++ = state.board.tiles[x][y].color;
	*out++ = state.world.info.energizer_ticks;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = state.sound.buffer[0];
	*out++ = state.sound.buffer[1];
	*out++ = state.sound.buffer[state.sound.buffer_len - 2];
	*out++ = state.sound.buffer[state.sound.buffer_len - 1];
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.energizer;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].p2;
	*out++ = state.board.stats[1].data_pos;
	*out++ = dx;
	*out++ = dy;
	for (i = 0; i < 30; i++) {
		energizer_touch_message_outputs[row * 30 + i] = (uint8_t) state.board.info.message[i];
	}
	for (i = 0; i < state.sound.buffer_len; i++) {
		energizer_touch_sound_outputs[row * 112 + i] = state.sound.buffer[i];
	}
}

static void begin_energizer_touch_cell_capture(int case_index) {
	energizer_touch_cell_case_index = case_index;
	energizer_touch_cell_event_count = 0;
	energizer_touch_cell_event_overflow = 0;
	energizer_touch_cell_capture_enabled = true;
}

static int finish_energizer_touch_cell_capture(void) {
	int offset = energizer_touch_cell_case_index * 5;
	energizer_touch_cell_capture_enabled = false;
	energizer_touch_cell_outputs[offset] = energizer_touch_cell_event_count;
	return energizer_touch_cell_event_count == 1 && !energizer_touch_cell_event_overflow ? 0 : 1;
}

static int check_energizer_touch(void) {
	static char object_script[] = "@TARGET\r:ENERGIZE\r#CYCLE 5\r";
	static char broadcast_script_one[] = "@ONE\r:ENERGIZE\r#CYCLE 5\r";
	static char broadcast_script_two[] = "@TWO\r:ENERGIZE\r#CYCLE 3\r";
	static char broadcast_script_locked[] = "@LOCKED\r:ENERGIZE\r";
	static char broadcast_script_other[] = "@OTHER\r:TOUCH\r";
	static const char expected_message[] = "Energizer - You are invincible";
	int16_t dx = 3;
	int16_t dy = -2;
	int16_t repeat_dx = -4;
	int16_t repeat_dy = 7;
	int16_t broadcast_dx = 2;
	int16_t broadcast_dy = 1;
	int i;
	int16_t *out;
	reset_movement_state(broadcast_script_one);
	state.board.stat_count = 4;
	state.board.stats[1].data_pos = 41;
	state.board.stats[1].p2 = 0;
	state.board.stats[2].x = 20;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = broadcast_script_two;
	state.board.stats[2].data_len = (int16_t) strlen(broadcast_script_two);
	state.board.stats[2].data_pos = 52;
	state.board.stats[2].p2 = 0;
	state.board.stats[3].x = 30;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = broadcast_script_locked;
	state.board.stats[3].data_len = (int16_t) strlen(broadcast_script_locked);
	state.board.stats[3].data_pos = 63;
	state.board.stats[3].p2 = 1;
	state.board.stats[4].x = 40;
	state.board.stats[4].y = 10;
	state.board.stats[4].data = broadcast_script_other;
	state.board.stats[4].data_len = (int16_t) strlen(broadcast_script_other);
	state.board.stats[4].data_pos = 74;
	state.board.stats[4].p2 = 0;
	state.board.tiles[20][10].element = ZOO_E_OBJECT;
	state.board.tiles[30][10].element = ZOO_E_OBJECT;
	state.board.tiles[40][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].element = ZOO_E_ENERGIZER;
	state.board.tiles[11][10].color = 0x3F;
	state.world.info.energizer_ticks = 1;
	state.tick_duration = 8;
	state.msg_flags.energizer = false;
	state.board.info.io_message_length = 4;
	memcpy(state.board.info.message, "KEEP", 4);
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	begin_energizer_touch_cell_capture(0);
	zoo_element_defs[ZOO_E_ENERGIZER].touch_func(&state, 11, 10, 0, &broadcast_dx, &broadcast_dy);
	if (finish_energizer_touch_cell_capture() != 0) return 90;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x3F) return 21;
	if (state.world.info.energizer_ticks != 75 || state.board.stat_count != 4) return 22;
	if (state.board.info.io_message_length != 4
		|| memcmp(state.board.info.message, "KEEP", 4) != 0
		|| state.board.info.message[4] != '\0' || state.msg_flags.energizer) return 23;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_ALL) return 24;
	if (state.sound.current_priority != 9 || state.sound.buffer_len != 112) return 25;
	if (state.board.stats[1].data_pos == 41 || state.board.stats[2].data_pos == 52) return 26;
	if (state.board.stats[3].data_pos != 63 || state.board.stats[3].p2 != 1) return 27;
	if (state.board.stats[4].data_pos != 74) return 28;
	if (broadcast_dx != 2 || broadcast_dy != 1) return 29;
	out = energizer_touch_broadcast_state_outputs;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.world.info.energizer_ticks;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = state.sound.buffer[0];
	*out++ = state.sound.buffer[1];
	*out++ = state.sound.buffer[110];
	*out++ = state.sound.buffer[111];
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.energizer;
	*out++ = state.board.stat_count;
	for (i = 1; i <= 4; i++) {
		*out++ = state.board.stats[i].p2;
		*out++ = state.board.stats[i].data_pos;
	}
	*out++ = broadcast_dx;
	*out++ = broadcast_dy;
	for (i = 0; i < 30; i++) {
		energizer_touch_broadcast_message_outputs[i] = (uint8_t) state.board.info.message[i];
	}
	for (i = 0; i < 112; i++) {
		energizer_touch_broadcast_sound_outputs[i] = state.sound.buffer[i];
	}

	reset_movement_state(object_script);
	state.board.stats[0].x = 3;
	state.board.stats[0].y = 3;
	state.board.tiles[3][3].element = ZOO_E_PLAYER;
	state.board.stats[1].data_pos = 0;
	state.board.stats[1].p2 = 0;
	state.board.stats[1].data_len = (int16_t) strlen(object_script);
	state.board.tiles[11][10].element = ZOO_E_ENERGIZER;
	state.board.tiles[11][10].color = 0x3F;
	state.world.info.energizer_ticks = 0;
	state.tick_duration = 8;
	state.msg_flags.energizer = true;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;

	begin_energizer_touch_cell_capture(1);
	zoo_element_defs[ZOO_E_ENERGIZER].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (finish_energizer_touch_cell_capture() != 0) return 91;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x3F) return 1;
	if (state.world.info.energizer_ticks != 75) return 2;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_ALL) return 3;
	if (state.sound.current_priority != 9 || state.sound.buffer_len != 112
		|| state.sound.buffer[0] != 0x20 || state.sound.buffer[1] != 0x03
		|| state.sound.buffer[110] != 0x20 || state.sound.buffer[111] != 0x03) return 4;
	if (state.board.stat_count != 2) return 5;
	if (state.board.info.io_message_length != sizeof(expected_message) - 1)
		return 100 + state.board.info.io_message_length;
	for (i = 0; i < (int) sizeof(expected_message) - 1; i++) {
		if (state.board.info.message[i] != expected_message[i]) return 30 + i;
	}
	if (state.board.info.message[sizeof(expected_message) - 1] != '\0') return 60;
	if (state.msg_flags.energizer) return 7;
	if (state.board.stats[2].x != 0 || state.board.stats[2].y != 0
		|| state.board.stats[2].p2 != 22) return 8;
	if (state.board.stats[1].data_pos != 7) return 9;
	if (dx != 3 || dy != -2) return 10;
	capture_energizer_touch_outputs(0, 11, 10, dx, dy);

	state.board.tiles[12][10].element = ZOO_E_ENERGIZER;
	state.board.tiles[12][10].color = 0x2F;
	begin_energizer_touch_cell_capture(2);
	zoo_element_defs[ZOO_E_ENERGIZER].touch_func(&state, 12, 10, 0, &repeat_dx, &repeat_dy);
	if (finish_energizer_touch_cell_capture() != 0) return 92;
	if (state.board.tiles[12][10].element != ZOO_E_EMPTY
		|| state.board.tiles[12][10].color != 0x2F) return 11;
	if (state.world.info.energizer_ticks != 75) return 12;
	if (sidebar_update_count != 2 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_ALL) return 13;
	if (state.sound.current_priority != 9 || state.sound.buffer_len != 112
		|| state.sound.buffer[0] != 0x20 || state.sound.buffer[1] != 0x03
		|| state.sound.buffer[110] != 0x20 || state.sound.buffer[111] != 0x03) return 14;
	if (state.board.info.io_message_length != sizeof(expected_message) - 1) return 15;
	for (i = 0; i < (int) sizeof(expected_message) - 1; i++) {
		if (state.board.info.message[i] != expected_message[i]) return 50 + i;
	}
	if (state.board.info.message[sizeof(expected_message) - 1] != '\0') return 80;
	if (state.msg_flags.energizer) return 16;
	if (state.board.stat_count != 2) return 17;
	if (state.board.stats[2].x != 0 || state.board.stats[2].y != 0
		|| state.board.stats[2].p2 != 22) return 18;
	if (state.board.stats[1].data_pos != 7) return 19;
	if (repeat_dx != -4 || repeat_dy != 7) return 20;
	capture_energizer_touch_outputs(1, 12, 10, repeat_dx, repeat_dy);
	return 0;
}

int32_t run_energizer_touch_capture_checks(void) {
	return check_energizer_touch();
}

uint32_t energizer_touch_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_state_outputs;
}

uint32_t energizer_touch_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_message_outputs;
}

uint32_t energizer_touch_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_sound_outputs;
}

uint32_t energizer_touch_broadcast_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_broadcast_state_outputs;
}

uint32_t energizer_touch_broadcast_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_broadcast_message_outputs;
}

uint32_t energizer_touch_broadcast_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_broadcast_sound_outputs;
}

uint32_t energizer_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) energizer_touch_cell_outputs;
}

static int check_torch_touch(void) {
	static const char expected_message[] = "Torch - used for lighting in the underground.";
	static const uint8_t expected_sound[] = { 0x30, 0x01, 0x39, 0x01, 0x34, 0x02 };
	int16_t dx = 2;
	int16_t dy = -1;
	int i;
	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.board.tiles[10][10].element = ZOO_E_TORCH;
	state.board.tiles[10][10].color = 0x2E;
	state.world.info.torches = INT16_MAX;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.msg_flags.torch = true;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;

	torch_touch_cell_case_index = 0;
	torch_touch_cell_event_count = 0;
	torch_touch_cell_event_overflow = 0;
	torch_touch_cell_capture_enabled = true;
	zoo_element_defs[ZOO_E_TORCH].touch_func(&state, 10, 10, 0, &dx, &dy);
	torch_touch_cell_capture_enabled = false;
	torch_touch_cell_outputs[0] = torch_touch_cell_event_count;
	if (torch_touch_cell_event_count != 1 || torch_touch_cell_event_overflow) return 80;
	if (state.world.info.torches != INT16_MIN) return 1;
	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x2E) return 2;
	if (state.board.info.io_message_length != sizeof(expected_message) - 1)
		return 100 + state.board.info.io_message_length;
	for (i = 0; i < (int) sizeof(expected_message) - 1; i++) {
		if (state.board.info.message[i] != expected_message[i]) return 30 + i;
	}
	if (state.board.info.message[sizeof(expected_message) - 1] != '\0') return 70;
	if (state.msg_flags.torch) return 3;
	if (state.board.stat_count != 1 || state.board.stats[1].x != 0
		|| state.board.stats[1].y != 0 || state.board.stats[1].p2 != 40) return 4;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_TORCHES) return 5;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(expected_sound)) return 6;
	for (i = 0; i < (int) sizeof(expected_sound); i++) {
		if (state.sound.buffer[i] != expected_sound[i]) return 10 + i;
	}
	if (dx != 2 || dy != -1) return 20;
	{
		int16_t *out = torch_touch_message_outputs;
		*out++ = state.world.info.torches;
		*out++ = state.board.tiles[10][10].element;
		*out++ = state.board.tiles[10][10].color;
		*out++ = state.board.info.io_message_length;
		*out++ = state.msg_flags.torch;
		*out++ = state.board.stat_count;
		*out++ = state.board.stats[1].x;
		*out++ = state.board.stats[1].y;
		*out++ = state.board.stats[1].p2;
		*out++ = state.sound.current_priority;
		*out++ = state.sound.buffer_len;
		for (i = 0; i < (int) sizeof(expected_sound); i++) *out++ = state.sound.buffer[i];
		*out++ = dx;
		*out++ = dy;
	}

	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].element = ZOO_E_TORCH;
	state.board.tiles[10][10].color = 0x2E;
	state.world.info.torches = 0;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.msg_flags.torch = false;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	dx = 2;
	dy = -1;

	torch_touch_cell_case_index = 1;
	torch_touch_cell_event_count = 0;
	torch_touch_cell_event_overflow = 0;
	torch_touch_cell_capture_enabled = true;
	zoo_element_defs[ZOO_E_TORCH].touch_func(&state, 10, 10, 0, &dx, &dy);
	torch_touch_cell_capture_enabled = false;
	torch_touch_cell_outputs[5] = torch_touch_cell_event_count;
	if (torch_touch_cell_event_count != 1 || torch_touch_cell_event_overflow) return 81;
	if (state.world.info.torches != 1 || state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x2E) return 30;
	if (state.board.info.io_message_length != 0 || state.board.stat_count != 0
		|| state.msg_flags.torch) return 31;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_TORCHES) return 32;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(expected_sound)) return 33;
	for (i = 0; i < (int) sizeof(expected_sound); i++) {
		if (state.sound.buffer[i] != expected_sound[i]) return 40 + i;
	}
	if (dx != 2 || dy != -1) return 50;
	{
		int16_t *out = torch_touch_repeat_outputs;
		*out++ = state.world.info.torches;
		*out++ = state.board.tiles[10][10].element;
		*out++ = state.board.tiles[10][10].color;
		*out++ = state.board.info.io_message_length;
		*out++ = state.msg_flags.torch;
		*out++ = state.board.stat_count;
		*out++ = state.sound.current_priority;
		*out++ = state.sound.buffer_len;
		for (i = 0; i < (int) sizeof(expected_sound); i++) *out++ = state.sound.buffer[i];
		*out++ = dx;
		*out++ = dy;
	}
	return 0;
}

int32_t run_torch_touch_capture_checks(void) {
	return check_torch_touch();
}

uint32_t torch_touch_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) torch_touch_message_outputs;
}

uint32_t torch_touch_repeat_output_ptr(void) {
	return (uint32_t) (uintptr_t) torch_touch_repeat_outputs;
}

uint32_t torch_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) torch_touch_cell_outputs;
}

static int capture_item_touch_case(int row, uint8_t element, int16_t ammo,
	int16_t gems, int16_t health, int16_t score, uint16_t expected_sidebar_flags) {
	int16_t dx = 0;
	int16_t dy = 0;
	int16_t *out = &item_touch_outputs[row * 19];
	int i;

	reset_movement_state("");
	state.game_state = GS_PLAY;
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.ammo = ammo;
	state.world.info.gems = gems;
	state.world.info.health = health;
	state.world.info.score = score;
	state.board.tiles[10][10].element = element;
	state.board.tiles[10][10].color = 0x2F;
	state.msg_flags.ammo = false;
	state.msg_flags.gem = false;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;

	zoo_element_defs[element].touch_func(&state, 10, 10, 0, &dx, &dy);

	*out++ = state.world.info.ammo;
	*out++ = state.world.info.gems;
	*out++ = state.world.info.health;
	*out++ = state.world.info.score;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = (element == ZOO_E_AMMO) ? state.msg_flags.ammo : state.msg_flags.gem;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 8; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	}
	*out++ = dx;
	*out++ = dy;

	if (state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x2F) return 1;
	if (sidebar_update_count != 1 || sidebar_update_flags != expected_sidebar_flags) return 2;
	if (dx != 0 || dy != 0 || state.sound.current_priority != 2) return 3;
	return 0;
}

int32_t run_item_touch_capture_checks(void) {
	int result;
	result = capture_item_touch_case(0, ZOO_E_AMMO, 7, 0, 100, 50, ZOO_SIDEBAR_UPDATE_AMMO);
	if (result != 0) return 10 + result;
	result = capture_item_touch_case(1, ZOO_E_AMMO, 32765, 0, 100, 50, ZOO_SIDEBAR_UPDATE_AMMO);
	if (result != 0) return 20 + result;
	result = capture_item_touch_case(2, ZOO_E_GEM, 0, 7, 100, 50,
		ZOO_SIDEBAR_UPDATE_GEMS | ZOO_SIDEBAR_UPDATE_HEALTH | ZOO_SIDEBAR_UPDATE_SCORE);
	if (result != 0) return 30 + result;
	result = capture_item_touch_case(3, ZOO_E_GEM, 0, 32767, -2, 32760,
		ZOO_SIDEBAR_UPDATE_GEMS | ZOO_SIDEBAR_UPDATE_HEALTH | ZOO_SIDEBAR_UPDATE_SCORE);
	if (result != 0) return 40 + result;
	return 0;
}

uint32_t item_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) item_touch_outputs;
}

static int capture_item_touch_message_case(int row, uint8_t element, int16_t ammo,
	int16_t gems, int16_t health, int16_t score, uint16_t expected_sidebar_flags,
	int16_t initial_dx, int16_t initial_dy) {
	int16_t dx = initial_dx;
	int16_t dy = initial_dy;
	int16_t *out = &item_touch_message_state_outputs[row * 2 * 25];
	int i;

	reset_movement_state("@TARGET\r:ITEM\r");
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.ammo = ammo;
	state.world.info.gems = gems;
	state.world.info.health = health;
	state.world.info.score = score;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[10][10].color = 0x2A;
	state.board.stats[0].x = 3;
	state.board.stats[0].y = 3;
	state.board.tiles[3][3].element = ZOO_E_PLAYER;
	state.board.stats[1].data_pos = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[11][10].element = element;
	state.board.tiles[11][10].color = 0x2F;
	state.msg_flags.ammo = element == ZOO_E_AMMO;
	state.msg_flags.gem = element == ZOO_E_GEM;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;

	zoo_element_defs[element].touch_func(&state, 11, 10, 0, &dx, &dy);

	*out++ = state.world.info.ammo;
	*out++ = state.world.info.gems;
	*out++ = state.world.info.health;
	*out++ = state.world.info.score;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = (element == ZOO_E_AMMO) ? state.msg_flags.ammo : state.msg_flags.gem;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 8; i++) *out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].p2;
	*out++ = dx;
	*out++ = dy;
	for (i = 0; i < state.board.info.io_message_length; i++) {
		item_touch_message_text_outputs[row * 2 * 60 + i] = (uint8_t) state.board.info.message[i];
	}

	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x2F) return 1;
	if ((element == ZOO_E_AMMO && state.msg_flags.ammo)
		|| (element == ZOO_E_GEM && state.msg_flags.gem)) return 2;
	if (state.board.stat_count != 2 || state.board.stats[2].x != 0
		|| state.board.stats[2].y != 0 || state.board.stats[2].p2 != 40) return 3;
	if (sidebar_update_count != 1 || sidebar_update_flags != expected_sidebar_flags) return 4;
	if (dx != initial_dx || dy != initial_dy || state.sound.current_priority != 2) return 5;
	if (state.board.info.io_message_length <= 0) return 6;

	state.board.tiles[12][10].element = element;
	state.board.tiles[12][10].color = 0x3F;
	dx = initial_dx;
	dy = initial_dy;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[element].touch_func(&state, 12, 10, 0, &dx, &dy);
	out = &item_touch_message_state_outputs[(row * 2 + 1) * 25];
	*out++ = state.world.info.ammo;
	*out++ = state.world.info.gems;
	*out++ = state.world.info.health;
	*out++ = state.world.info.score;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = (element == ZOO_E_AMMO) ? state.msg_flags.ammo : state.msg_flags.gem;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 8; i++) *out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].p2;
	*out++ = dx;
	*out++ = dy;
	for (i = 0; i < state.board.info.io_message_length; i++) {
		item_touch_message_text_outputs[(row * 2 + 1) * 60 + i] = (uint8_t) state.board.info.message[i];
	}
	if (state.board.tiles[12][10].element != ZOO_E_EMPTY
		|| state.board.tiles[12][10].color != 0x3F) return 7;
	if ((element == ZOO_E_AMMO && state.msg_flags.ammo)
		|| (element == ZOO_E_GEM && state.msg_flags.gem)) return 8;
	if (state.board.stat_count != 2 || state.board.stats[2].x != 0
		|| state.board.stats[2].y != 0 || state.board.stats[2].p2 != 40) return 9;
	if (sidebar_update_count != 1 || sidebar_update_flags != expected_sidebar_flags) return 10;
	if (dx != initial_dx || dy != initial_dy || state.sound.current_priority != 2) return 11;
	if (state.board.info.io_message_length <= 0) return 12;
	return 0;
}

int32_t run_item_touch_message_capture_checks(void) {
	int result;
	result = capture_item_touch_message_case(0, ZOO_E_AMMO, 7, 0, 100, 50,
		ZOO_SIDEBAR_UPDATE_AMMO, 3, -2);
	if (result != 0) return 10 + result;
	result = capture_item_touch_message_case(1, ZOO_E_GEM, 0, 7, 100, 50,
		ZOO_SIDEBAR_UPDATE_GEMS | ZOO_SIDEBAR_UPDATE_HEALTH | ZOO_SIDEBAR_UPDATE_SCORE, -4, 7);
	if (result != 0) return 20 + result;
	return 0;
}

uint32_t item_touch_message_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) item_touch_message_state_outputs;
}

uint32_t item_touch_message_text_output_ptr(void) {
	return (uint32_t) (uintptr_t) item_touch_message_text_outputs;
}

static void reset_terrain_touch_scene(int element, uint8_t color) {
	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[11][10].element = (uint8_t) element;
	state.board.tiles[11][10].color = color;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
}

static void begin_terrain_touch_cell_capture(int case_index) {
	terrain_touch_cell_case_index = case_index;
	terrain_touch_cell_event_count = 0;
	terrain_touch_cell_event_overflow = 0;
	terrain_touch_cell_capture_enabled = true;
}

static int finish_terrain_touch_cell_capture(void) {
	int offset = terrain_touch_cell_case_index * 5;
	terrain_touch_cell_capture_enabled = false;
	terrain_touch_cell_outputs[offset] = terrain_touch_cell_event_count;
	return terrain_touch_cell_event_count == 1 && !terrain_touch_cell_event_overflow ? 0 : 1;
}

static int check_terrain_touches(void) {
	static const char invisible_message[] = "You are blocked by an invisible wall.";
	static const char forest_message[] = "A path is cleared through the forest.";
	static const char fake_message[] = "A fake wall - secret passage!";
	static const char water_message[] = "Your way is blocked by water.";
	static const uint8_t invisible_sound[] = { 18, 1, 16, 1 };
	static const uint8_t forest_sound[] = { 57, 1 };
	static const uint8_t water_sound[] = { 64, 1, 80, 1 };
	int16_t dx = 2;
	int16_t dy = -1;
	int16_t *out = terrain_touch_outputs;
	int i;

	reset_terrain_touch_scene(ZOO_E_INVISIBLE, 0x2A);
	begin_terrain_touch_cell_capture(0);
	zoo_element_defs[ZOO_E_INVISIBLE].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (finish_terrain_touch_cell_capture() != 0) return 90;
	if (state.board.tiles[11][10].element != ZOO_E_NORMAL
		|| state.board.tiles[11][10].color != 0x2A) return 1;
	if (strcmp(state.board.info.message, invisible_message) != 0
		|| state.board.info.io_message_length != sizeof(invisible_message) - 1
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 20) return 2;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(invisible_sound)) return 3;
	for (i = 0; i < (int) sizeof(invisible_sound); i++) {
		if (state.sound.buffer[i] != invisible_sound[i]) return 4 + i;
	}
	if (dx != 2 || dy != -1) return 8;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].p2;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < (int) sizeof(invisible_sound); i++) *out++ = state.sound.buffer[i];
	*out++ = dx;
	*out++ = dy;

	dx = 2;
	dy = -1;
	reset_terrain_touch_scene(ZOO_E_FOREST, 0x2B);
	state.msg_flags.forest = true;
	begin_terrain_touch_cell_capture(1);
	zoo_element_defs[ZOO_E_FOREST].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (finish_terrain_touch_cell_capture() != 0) return 91;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x2B || state.msg_flags.forest) return 10;
	if (strcmp(state.board.info.message, forest_message) != 0
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 40) return 11;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(forest_sound)
		|| state.sound.buffer[0] != forest_sound[0] || state.sound.buffer[1] != forest_sound[1]) return 12;
	if (dx != 2 || dy != -1) return 13;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.forest;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].p2;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < (int) sizeof(forest_sound); i++) *out++ = state.sound.buffer[i];
	*out++ = dx;
	*out++ = dy;

	dx = 2;
	dy = -1;
	reset_terrain_touch_scene(ZOO_E_FOREST, 0x2B);
	state.msg_flags.forest = false;
	begin_terrain_touch_cell_capture(2);
	zoo_element_defs[ZOO_E_FOREST].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (finish_terrain_touch_cell_capture() != 0) return 92;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x2B || state.msg_flags.forest) return 14;
	if (state.board.info.io_message_length != 0 || state.board.stat_count != 0) return 15;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(forest_sound)
		|| state.sound.buffer[0] != forest_sound[0] || state.sound.buffer[1] != forest_sound[1]) return 16;
	if (dx != 2 || dy != -1) return 17;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.forest;
	*out++ = state.board.stat_count;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < (int) sizeof(forest_sound); i++) *out++ = state.sound.buffer[i];
	*out++ = dx;
	*out++ = dy;

	dx = 2;
	dy = -1;
	reset_terrain_touch_scene(ZOO_E_FAKE, 0x2C);
	state.msg_flags.fake = true;
	zoo_element_defs[ZOO_E_FAKE].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.board.tiles[11][10].element != ZOO_E_FAKE
		|| state.board.tiles[11][10].color != 0x2C || state.msg_flags.fake) return 18;
	if (strcmp(state.board.info.message, fake_message) != 0
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 30) return 19;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 20;
	if (dx != 2 || dy != -1) return 21;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.fake;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].p2;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = dx;
	*out++ = dy;

	dx = 2;
	dy = -1;
	reset_terrain_touch_scene(ZOO_E_FAKE, 0x2C);
	state.msg_flags.fake = false;
	zoo_element_defs[ZOO_E_FAKE].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.board.tiles[11][10].element != ZOO_E_FAKE
		|| state.board.tiles[11][10].color != 0x2C || state.msg_flags.fake) return 22;
	if (state.board.info.io_message_length != 0 || state.board.stat_count != 0
		|| state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 23;
	if (dx != 2 || dy != -1) return 24;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.msg_flags.fake;
	*out++ = state.board.stat_count;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = dx;
	*out++ = dy;

	dx = 2;
	dy = -1;
	reset_terrain_touch_scene(ZOO_E_WATER, 0x2D);
	zoo_element_defs[ZOO_E_WATER].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.board.tiles[11][10].element != ZOO_E_WATER
		|| state.board.tiles[11][10].color != 0x2D) return 25;
	if (strcmp(state.board.info.message, water_message) != 0
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 20) return 26;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(water_sound)) return 27;
	for (i = 0; i < (int) sizeof(water_sound); i++) {
		if (state.sound.buffer[i] != water_sound[i]) return 28 + i;
	}
	if (dx != 2 || dy != -1) return 32;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].p2;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < (int) sizeof(water_sound); i++) *out++ = state.sound.buffer[i];
	*out++ = dx;
	*out++ = dy;
	return 0;
}

int32_t run_terrain_touch_capture_checks(void) {
	return check_terrain_touches();
}

uint32_t terrain_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) terrain_touch_outputs;
}

uint32_t terrain_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) terrain_touch_cell_outputs;
}

static int check_shared_damage_and_slime_touch(void) {
	static const char expected_message[] = "Ouch!";
	static const uint8_t nonlethal_sound[] = { 16, 1, 32, 1, 19, 1, 35, 1 };
	static const uint8_t lethal_sound[] = {
		32, 3, 35, 3, 39, 3, 48, 3, 39, 3, 42, 3, 50, 3,
		55, 3, 53, 3, 56, 3, 64, 3, 69, 3, 16, 10
	};
	static const uint8_t slime_sound[] = { 64, 1, 16, 1, 80, 1, 48, 1 };
	int16_t dx = 2;
	int16_t dy = -1;
	int i;
	int message_length;

	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.world.info.health = 15;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_board_damage_stat(&state, 0);
	if (state.world.info.health != 5 || state.board.tiles[30][12].element != ZOO_E_PLAYER
		|| state.board.tiles[30][12].color != 0x7F) return 1;
	if (strcmp(state.board.info.message, expected_message) != 0
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 20) return 2;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_HEALTH) return 3;
	if (state.sound.current_priority != 4 || state.sound.buffer_len != sizeof(nonlethal_sound)) return 4;
	for (i = 0; i < (int) sizeof(nonlethal_sound); i++) {
		if (state.sound.buffer[i] != nonlethal_sound[i]) return 5 + i;
	}

	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.world.info.health = 5;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_board_damage_stat(&state, 0);
	if (state.world.info.health != 0 || state.board.tiles[30][12].element != ZOO_E_PLAYER
		|| state.board.tiles[30][12].color != 0x7F) return 20;
	if (strcmp(state.board.info.message, expected_message) != 0
		|| state.board.stat_count != 1 || state.board.stats[1].p2 != 20) return 21;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_HEALTH) return 22;
	if (state.sound.current_priority != 5 || state.sound.buffer_len != sizeof(lethal_sound)) return 23;
	for (i = 0; i < (int) sizeof(lethal_sound); i++) {
		if (state.sound.buffer[i] != lethal_sound[i]) return 24 + i;
	}

	reset_movement_state("");
	state.board.stat_count = 1;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[1].x = 11;
	state.board.stats[1].y = 10;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.board.tiles[11][10].element = ZOO_E_SLIME;
	state.board.tiles[11][10].color = 0x3A;
	state.world.info.health = 100;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	slime_touch_cell_event_count = 0;
	slime_touch_cell_event_overflow = 0;
	slime_touch_cell_capture_enabled = true;
	zoo_element_defs[ZOO_E_SLIME].touch_func(&state, 11, 10, 0, &dx, &dy);
	slime_touch_cell_capture_enabled = false;
	slime_touch_cell_outputs[0] = slime_touch_cell_event_count;
	if (slime_touch_cell_event_count != 2 || slime_touch_cell_event_overflow) return 80;
	if (state.board.stat_count != 0 || state.board.tiles[11][10].element != ZOO_E_BREAKABLE
		|| state.board.tiles[11][10].color != 0x3A) return 60;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(slime_sound)) return 61;
	for (i = 0; i < (int) sizeof(slime_sound); i++) {
		if (state.sound.buffer[i] != slime_sound[i]) return 62 + i;
	}
	if (dx != 2 || dy != -1) return 70;
	message_length = 0;
	while (message_length < ZOO_LEN_MESSAGE && state.board.info.message[message_length] != '\0') {
		message_length++;
	}
	i = 0;
	slime_touch_output[i++] = state.world.info.health;
	slime_touch_output[i++] = state.board.tiles[30][12].element;
	slime_touch_output[i++] = state.board.tiles[30][12].color;
	slime_touch_output[i++] = state.board.tiles[11][10].element;
	slime_touch_output[i++] = state.board.tiles[11][10].color;
	slime_touch_output[i++] = (int16_t) message_length;
	slime_touch_output[i++] = state.board.stat_count;
	slime_touch_output[i++] = state.sound.current_priority;
	slime_touch_output[i++] = (int16_t) state.sound.buffer_len;
	for (int sound_index = 0; sound_index < (int) sizeof(slime_sound); sound_index++) {
		slime_touch_output[i++] = state.sound.buffer[sound_index];
	}
	slime_touch_output[i++] = dx;
	slime_touch_output[i++] = dy;
	if (i != (int) (sizeof(slime_touch_output) / sizeof(slime_touch_output[0]))) return 71;
	return 0;
}

int32_t run_slime_touch_capture_checks(void) {
	return check_shared_damage_and_slime_touch();
}

uint32_t slime_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) slime_touch_output;
}

uint32_t slime_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) slime_touch_cell_outputs;
}

int32_t run_damaging_touch_capture_checks(void) {
	int16_t dx = 2;
	int16_t dy = -1;
	int message_length = 0;
	int i = 0;

	reset_movement_state("");
	state.board.stat_count = 1;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[1].x = 11;
	state.board.stats[1].y = 10;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.board.tiles[11][10].element = ZOO_E_BEAR;
	state.board.tiles[11][10].color = zoo_element_defs[ZOO_E_BEAR].color;
	state.world.info.health = 100;
	state.game_state = GS_PLAY;
	state.tick_duration = 4;
	state.current_stat_tick = 0;
	state.board.info.reenter_when_zapped = false;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	zoo_element_defs[ZOO_E_BEAR].touch_func(&state, 11, 10, 0, &dx, &dy);

	while (message_length < ZOO_LEN_MESSAGE && state.board.info.message[message_length] != '\0') {
		message_length++;
	}
	damaging_touch_output[i++] = state.world.info.health;
	damaging_touch_output[i++] = state.board.tiles[30][12].element;
	damaging_touch_output[i++] = state.board.tiles[30][12].color;
	damaging_touch_output[i++] = state.board.tiles[11][10].element;
	damaging_touch_output[i++] = state.board.tiles[11][10].color;
	damaging_touch_output[i++] = (int16_t) message_length;
	damaging_touch_output[i++] = state.board.stat_count;
	damaging_touch_output[i++] = state.board.stat_count > 0 ? state.board.stats[1].p2 : -1;
	damaging_touch_output[i++] = state.sound.current_priority;
	damaging_touch_output[i++] = (int16_t) state.sound.buffer_len;
	if (state.sound.buffer_len != 8) return 72;
	for (int sound_index = 0; sound_index < 8; sound_index++) {
		damaging_touch_output[i++] = state.sound.buffer[sound_index];
	}
	damaging_touch_output[i++] = dx;
	damaging_touch_output[i++] = dy;
	return i == (int) (sizeof(damaging_touch_output) / sizeof(damaging_touch_output[0])) ? 0 : 73;
}

uint32_t damaging_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) damaging_touch_output;
}

static int capture_player_damage_sound_case(int case_index, int16_t health, bool reenter) {
	int output_index = case_index * PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE;
	int message_length;
	int i;
	int16_t delta_x = 2;
	int16_t delta_y = -1;

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.world.info.health = health;
	state.board.info.reenter_when_zapped = reenter;
	state.board.info.start_player_x = reenter ? 50 : 30;
	state.board.info.start_player_y = reenter ? 25 : 12;
	state.tick_duration = 4;
	state.game_state = GS_PLAY;
	state.sound.enabled = false;
	state.sound.is_playing = false;
	state.sound.block_queueing = false;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
	state.func_draw_sidebar = test_sidebar_update;

	damage_reenter_cell_capture_enabled = reenter;
	damage_reenter_cell_event_count = 0;
	damage_reenter_cell_event_overflow = 0;
	memset(damage_reenter_cell_outputs, 0, sizeof(damage_reenter_cell_outputs));
	zoo_board_damage_stat(&state, 0);
	damage_reenter_cell_capture_enabled = false;
	damage_reenter_cell_outputs[0] = (int16_t) damage_reenter_cell_event_count;
	damage_reenter_cell_outputs[1] = (int16_t) damage_reenter_cell_event_overflow;
	if (reenter && (damage_reenter_cell_event_count != DAMAGE_REENTER_CELL_MAX_EVENTS
		|| damage_reenter_cell_event_overflow)) return 3;
	message_length = state.board.info.io_message_valid
		? state.board.info.io_message_length : 0;
	if (message_length < 0 || message_length > 5
		|| state.sound.buffer_len < 0 || state.sound.buffer_len > PLAYER_DAMAGE_SOUND_BYTES) return 1;
	player_damage_sound_outputs[output_index++] = state.world.info.health;
	player_damage_sound_outputs[output_index++] = state.board.tiles[30][12].element;
	player_damage_sound_outputs[output_index++] = state.board.tiles[30][12].color;
	player_damage_sound_outputs[output_index++] = state.board.tiles[11][10].element;
	player_damage_sound_outputs[output_index++] = state.board.tiles[11][10].color;
	player_damage_sound_outputs[output_index++] = (int16_t) message_length;
	player_damage_sound_outputs[output_index++] = state.board.stat_count;
	player_damage_sound_outputs[output_index++] = state.board.stat_count > 0
		? state.board.stats[1].p2 : -1;
	player_damage_sound_outputs[output_index++] = state.sound.current_priority;
	player_damage_sound_outputs[output_index++] = (int16_t) state.sound.buffer_len;
	for (i = 0; i < PLAYER_DAMAGE_SOUND_BYTES; i++) {
		player_damage_sound_outputs[output_index++] = i < state.sound.buffer_len
			? state.sound.buffer[i] : 0;
	}
	player_damage_sound_outputs[output_index++] = delta_x;
	player_damage_sound_outputs[output_index++] = delta_y;
	for (i = 0; i < 5; i++) {
		player_damage_sound_outputs[output_index++] = i < message_length
			? (uint8_t) state.board.info.io_message_data[i] : 0;
	}
	return output_index == (case_index + 1) * PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE ? 0 : 2;
}

static int capture_nonplayer_damage_sound_case(int case_index, uint8_t element) {
	int output_index = case_index * PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE;
	int i;
	const int message_length = 0;
	const int16_t delta_x = 2;
	const int16_t delta_y = -1;

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.board.stat_count = 1;
	state.board.stats[1] = zoo_stat_template_default;
	state.board.stats[1].x = 11;
	state.board.stats[1].y = 10;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.tiles[11][10].element = element;
	state.board.tiles[11][10].color = zoo_element_defs[element].color;
	state.sound.enabled = false;
	state.sound.is_playing = false;
	state.sound.block_queueing = false;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;

	zoo_board_damage_stat(&state, 1);
	if (state.sound.buffer_len < 0 || state.sound.buffer_len > PLAYER_DAMAGE_SOUND_BYTES) return 1;
	player_damage_sound_outputs[output_index++] = state.world.info.health;
	player_damage_sound_outputs[output_index++] = state.board.tiles[30][12].element;
	player_damage_sound_outputs[output_index++] = state.board.tiles[30][12].color;
	player_damage_sound_outputs[output_index++] = state.board.tiles[11][10].element;
	player_damage_sound_outputs[output_index++] = state.board.tiles[11][10].color;
	player_damage_sound_outputs[output_index++] = message_length;
	player_damage_sound_outputs[output_index++] = state.board.stat_count;
	player_damage_sound_outputs[output_index++] = -1;
	player_damage_sound_outputs[output_index++] = state.sound.current_priority;
	player_damage_sound_outputs[output_index++] = (int16_t) state.sound.buffer_len;
	for (i = 0; i < PLAYER_DAMAGE_SOUND_BYTES; i++) {
		player_damage_sound_outputs[output_index++] = i < state.sound.buffer_len
			? state.sound.buffer[i] : 0;
	}
	player_damage_sound_outputs[output_index++] = delta_x;
	player_damage_sound_outputs[output_index++] = delta_y;
	for (i = 0; i < 5; i++) player_damage_sound_outputs[output_index++] = 0;
	return output_index == (case_index + 1) * PLAYER_DAMAGE_SOUND_OUTPUT_STRIDE ? 0 : 2;
}

int32_t run_player_damage_sound_capture_checks(void) {
	int result = capture_player_damage_sound_case(0, 15, false);
	if (result != 0) return result;
	result = capture_player_damage_sound_case(1, 5, false);
	if (result != 0) return result + 10;
	result = capture_player_damage_sound_case(2, 15, true);
	if (result != 0) return result + 20;
	result = capture_nonplayer_damage_sound_case(3, ZOO_E_BULLET);
	if (result != 0) return result + 30;
	result = capture_nonplayer_damage_sound_case(4, ZOO_E_OBJECT);
	if (result != 0) return result + 40;
	result = capture_nonplayer_damage_sound_case(5, ZOO_E_SLIME);
	if (result != 0) return result + 50;
	return 0;
}

uint32_t player_damage_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_damage_sound_outputs;
}

uint32_t damage_reenter_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) damage_reenter_cell_outputs;
}

static int check_passage_touch(void) {
	static const uint8_t expected_sound[] = {
		48, 1, 52, 1, 55, 1, 49, 1, 53, 1, 56, 1, 50, 1, 54, 1,
		57, 1, 51, 1, 55, 1, 58, 1, 52, 1, 56, 1, 64, 1
	};
	int16_t dx = -1;
	int16_t dy = 1;
	int16_t i;
	int output_index = 0;
	int result;

	reset_movement_state("");
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.board_count = 1;
	state.world.info.current_board = 0;
	state.board.tiles[11][10].element = ZOO_E_PASSAGE;
	state.board.tiles[11][10].color = 0x2A;
	state.board.stat_count = 1;
	state.board.stats[1] = zoo_stat_template_default;
	state.board.stats[1].x = 11;
	state.board.stats[1].y = 10;
	state.board.stats[1].p3 = 1;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0;
	result = zoo_board_close(&state);
	if (result != 0) return 1;

	zoo_board_create(&state);
	state.world.info.current_board = 1;
	state.board.tiles[20][15].element = ZOO_E_PASSAGE;
	state.board.tiles[20][15].color = 0x2A;
	state.board.tiles[22][17].element = ZOO_E_PASSAGE;
	state.board.tiles[22][17].color = 0x2A;
	result = zoo_board_close(&state);
	if (result != 0) return 2;
	result = zoo_board_open(&state, 0);
	if (result != 0) return 3;

	state.world.info.board_time_sec = 87;
	state.game_paused = false;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	zoo_element_defs[ZOO_E_PASSAGE].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.current_board != 1 || state.board.stats[0].x != 22
		|| state.board.stats[0].y != 17) return 4;
	if (state.board.info.start_player_x != 22 || state.board.info.start_player_y != 17
		|| state.world.info.board_time_sec != 0 || !state.game_paused) return 5;
	if (state.board.tiles[30][12].element != ZOO_E_EMPTY || state.board.tiles[30][12].color != 0) return 6;
	if (state.board.tiles[20][15].element != ZOO_E_PASSAGE || state.board.tiles[20][15].color != 0x2A
		|| state.board.tiles[22][17].element != ZOO_E_PASSAGE || state.board.tiles[22][17].color != 0x2A) return 7;
	if (dx != 0 || dy != 0 || state.sound.current_priority != 4
		|| state.sound.buffer_len != sizeof(expected_sound)) return 8;
	for (i = 0; i < (int16_t) sizeof(expected_sound); i++) {
		if (state.sound.buffer[i] != expected_sound[i]) return 9 + i;
	}
	passage_touch_output[output_index++] = state.world.info.current_board;
	passage_touch_output[output_index++] = state.board.stats[0].x;
	passage_touch_output[output_index++] = state.board.stats[0].y;
	passage_touch_output[output_index++] = state.board.info.start_player_x;
	passage_touch_output[output_index++] = state.board.info.start_player_y;
	passage_touch_output[output_index++] = state.board.tiles[30][12].element;
	passage_touch_output[output_index++] = state.board.tiles[30][12].color;
	passage_touch_output[output_index++] = state.board.tiles[20][15].element;
	passage_touch_output[output_index++] = state.board.tiles[20][15].color;
	passage_touch_output[output_index++] = state.board.tiles[22][17].element;
	passage_touch_output[output_index++] = state.board.tiles[22][17].color;
	passage_touch_output[output_index++] = state.game_paused;
	passage_touch_output[output_index++] = state.world.info.board_time_sec;
	passage_touch_output[output_index++] = dx;
	passage_touch_output[output_index++] = dy;
	passage_touch_output[output_index++] = state.sound.current_priority;
	passage_touch_output[output_index++] = (int16_t) state.sound.buffer_len;
	for (i = 0; i < (int16_t) sizeof(expected_sound); i++) {
		passage_touch_output[output_index++] = state.sound.buffer[i];
	}
	if (output_index != (int) (sizeof(passage_touch_output) / sizeof(passage_touch_output[0]))) return 40;
	return 0;
}

int32_t run_passage_touch_capture_checks(void) {
	return check_passage_touch();
}

uint32_t passage_touch_output_ptr(void) {
	return (uint32_t) (uintptr_t) passage_touch_output;
}

static int check_gem_touch_negative_health(void) {
	int16_t dx = 4;
	int16_t dy = -3;
	reset_movement_state("");
	state.game_state = GS_PLAY;
	state.board.stats[0].x = 3;
	state.board.stats[0].y = 3;
	state.board.tiles[3][3].element = ZOO_E_PLAYER;
	state.world.info.gems = 41;
	state.world.info.health = -2;
	state.world.info.score = 99;
	state.board.tiles[11][10].element = ZOO_E_GEM;
	state.board.tiles[11][10].color = 0x2F;
	state.msg_flags.gem = false;
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;

	zoo_element_defs[ZOO_E_GEM].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.gems != 42 || state.world.info.health != 0
		|| state.world.info.score != 109) return 1;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x2F) return 2;
	if (sidebar_update_count != 1 || sidebar_update_flags !=
		(ZOO_SIDEBAR_UPDATE_GEMS | ZOO_SIDEBAR_UPDATE_HEALTH | ZOO_SIDEBAR_UPDATE_SCORE)) return 3;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != 8
		|| state.sound.buffer[0] != 0x40 || state.sound.buffer[1] != 0x01
		|| state.sound.buffer[6] != 0x30 || state.sound.buffer[7] != 0x01) return 4;
	if (state.msg_flags.gem || dx != 4 || dy != -3) return 5;

	reset_movement_state("");
	state.world.info.health = -2;
	state.board.tiles[11][10].element = ZOO_E_GEM;
	state.msg_flags.gem = false;
	state.func_draw_sidebar = test_sidebar_update;
	zoo_element_defs[ZOO_E_GEM].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.health != -1) return 6;
	return 0;
}

static int check_black_key_gems_alias(void) {
	static const uint8_t duplicate_sound[] = { 0x30, 0x02, 0x20, 0x02 };
	static const uint8_t collect_sound[] = {
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x50, 0x02
	};
	static const uint8_t door_sound[] = {
		0x30, 0x01, 0x37, 0x01, 0x3B, 0x01,
		0x30, 0x01, 0x37, 0x01, 0x3B, 0x01,
		0x40, 0x04
	};
	static const uint8_t locked_door_sound[] = { 0x17, 0x01, 0x10, 0x01 };
	static const uint8_t black_key_collected_message[58] = {
		0x59, 0x6F, 0x75, 0x20, 0x6E, 0x6F, 0x77, 0x20, 0x68, 0x61,
		0x76, 0x65, 0x20, 0x74, 0x68, 0x65, 0x20, 0x2E, 0x2D, 0x05,
		0x2E, 0x2E, 0x2E, 0x2E, 0x5C, 0x04, 0x42, 0x6C, 0x75, 0x65,
		0x00, 0x00, 0x00, 0x00, 0x05, 0x47, 0x72, 0x65, 0x65, 0x6E,
		0x00, 0x00, 0x00, 0x04, 0x43, 0x79, 0x61, 0x6E, 0x00, 0x00,
		0x00, 0x00, 0x03, 0x52, 0x65, 0x64, 0x00, 0x00
	};
	static const uint8_t black_key_duplicate_message[58] = {
		0x59, 0x6F, 0x75, 0x20, 0x61, 0x6C, 0x72, 0x65, 0x61, 0x64,
		0x79, 0x20, 0x68, 0x61, 0x76, 0x65, 0x20, 0x61, 0x20, 0x2E,
		0x2D, 0x05, 0x2E, 0x2E, 0x2E, 0x2E, 0x5C, 0x04, 0x42, 0x6C,
		0x75, 0x65, 0x00, 0x00, 0x00, 0x00, 0x05, 0x47, 0x72, 0x65,
		0x65, 0x6E, 0x00, 0x00, 0x00, 0x04, 0x43, 0x79, 0x61, 0x6E,
		0x00, 0x00, 0x00, 0x00, 0x03, 0x52, 0x65, 0x64
	};
	static const uint8_t black_door_message[58] = {
		0x54, 0x68, 0x65, 0x20, 0x2E, 0x2D, 0x05, 0x2E, 0x2E, 0x2E,
		0x2E, 0x5C, 0x04, 0x42, 0x6C, 0x75, 0x65, 0x00, 0x00, 0x00,
		0x00, 0x05, 0x47, 0x72, 0x65, 0x65, 0x6E, 0x00, 0x00, 0x00,
		0x04, 0x43, 0x79, 0x61, 0x6E, 0x00, 0x00, 0x00, 0x00, 0x03,
		0x52, 0x65, 0x64, 0x00, 0x00, 0x00, 0x00, 0x00, 0x06, 0x50,
		0x20, 0x64, 0x6F, 0x6F, 0x72, 0x20, 0x69, 0x73
	};
	int16_t dx = 2;
	int16_t dy = -1;

	// In Pascal, Keys[1..7] immediately follows the 16-bit Gems field in
	// TWorldInfo. With range checking off, Keys[0] aliases Gems' high byte.
	reset_movement_state("");
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.gems = 0x00FA;
	state.board.tiles[11][10].element = ZOO_E_KEY;
	state.board.tiles[11][10].color = 0x20;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[ZOO_E_KEY].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.gems != 0x01FA) return 1;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY) return 2;
	if (state.board.info.io_message_length != sizeof(black_key_collected_message)
		|| memcmp(state.board.info.message, black_key_collected_message, sizeof(black_key_collected_message)) != 0
		|| memcmp(state.board.info.io_message_data, black_key_collected_message, sizeof(black_key_collected_message)) != 0) return 3;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != sizeof(collect_sound)
		|| memcmp(state.sound.buffer, collect_sound, sizeof(collect_sound)) != 0) return 4;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_KEYS) return 5;
	for (int i = 0; i < 7; i++) {
		if (state.world.info.keys[i] || state.world.info.io_key_bytes[i] != 0) return 6;
	}

	// A nonzero (including noncanonical) high byte means the out-of-range
	// Boolean already reads true; the key stays and the duplicate sound plays.
	reset_movement_state("");
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.gems = 0x02FA;
	state.board.tiles[11][10].element = ZOO_E_KEY;
	state.board.tiles[11][10].color = 0x20;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[ZOO_E_KEY].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.gems != 0x02FA
		|| state.board.tiles[11][10].element != ZOO_E_KEY) return 10;
	if (state.board.info.io_message_length != sizeof(black_key_duplicate_message)
		|| memcmp(state.board.info.message, black_key_duplicate_message, sizeof(black_key_duplicate_message)) != 0
		|| memcmp(state.board.info.io_message_data, black_key_duplicate_message, sizeof(black_key_duplicate_message)) != 0) return 11;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != sizeof(duplicate_sound)
		|| memcmp(state.sound.buffer, duplicate_sound, sizeof(duplicate_sound)) != 0) return 12;
	if (sidebar_update_count != 0) return 13;

	reset_movement_state("");
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.gems = 0x00FA;
	state.board.tiles[11][10].element = ZOO_E_DOOR;
	state.board.tiles[11][10].color = 0x05;
	sidebar_update_count = 0;
	zoo_element_defs[ZOO_E_DOOR].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.gems != 0x00FA
		|| state.board.tiles[11][10].element != ZOO_E_DOOR) return 15;
	if (state.board.info.io_message_length != sizeof(black_door_message)
		|| memcmp(state.board.info.message, black_door_message, sizeof(black_door_message)) != 0
		|| memcmp(state.board.info.io_message_data, black_door_message, sizeof(black_door_message)) != 0) return 16;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(locked_door_sound)
		|| memcmp(state.sound.buffer, locked_door_sound, sizeof(locked_door_sound)) != 0) return 17;
	if (sidebar_update_count != 0) return 18;

	// The Black door's Keys[0] := false clears the high byte while retaining
	// the low-byte gem count, even when an imported world's high byte is 2.
	reset_movement_state("");
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.gems = 0x02FA;
	state.board.tiles[11][10].element = ZOO_E_DOOR;
	state.board.tiles[11][10].color = 0x05;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[ZOO_E_DOOR].touch_func(&state, 11, 10, 0, &dx, &dy);
	if (state.world.info.gems != 0x00FA) return 20;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x05) return 21;
	if (state.board.info.io_message_length != sizeof(black_door_message)
		|| memcmp(state.board.info.message, black_door_message, sizeof(black_door_message)) != 0
		|| memcmp(state.board.info.io_message_data, black_door_message, sizeof(black_door_message)) != 0) return 22;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(door_sound)
		|| memcmp(state.sound.buffer, door_sound, sizeof(door_sound)) != 0) return 23;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_KEYS) return 24;
	if (dx != 2 || dy != -1) return 25;
	return 0;
}

static int check_colored_key_indices(void) {
	static const char *collect_messages[8] = {
		"", "You now have the Blue key.", "You now have the Green key.",
		"You now have the Cyan key.", "You now have the Red key.",
		"You now have the Purple key.", "You now have the Yellow key.",
		"You now have the White key."
	};
	static const char *door_messages[8] = {
		"", "The Blue door is now open.", "The Green door is now open.",
		"The Cyan door is now open.", "The Red door is now open.",
		"The Purple door is now open.", "The Yellow door is now open.",
		"The White door is now open."
	};
	static const uint8_t collect_sound[] = {
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x40, 0x01, 0x44, 0x01, 0x47, 0x01,
		0x50, 0x02
	};
	static const uint8_t door_sound[] = {
		0x30, 0x01, 0x37, 0x01, 0x3B, 0x01,
		0x30, 0x01, 0x37, 0x01, 0x3B, 0x01,
		0x40, 0x04
	};
	int16_t dx = 1;
	int16_t dy = -1;

	for (int key = 1; key <= 7; key++) {
		reset_movement_state("");
		state.func_draw_sidebar = test_sidebar_update;
		state.world.info.gems = 42;
		state.board.tiles[11][10].element = ZOO_E_KEY;
		state.board.tiles[11][10].color = (uint8_t) key;
		sidebar_update_count = 0;
		sidebar_update_flags = 0;
		zoo_element_defs[ZOO_E_KEY].touch_func(&state, 11, 10, 0, &dx, &dy);
		if (state.world.info.gems != 42 || state.board.tiles[11][10].element != ZOO_E_EMPTY) return key;
		if (strcmp(state.board.info.message, collect_messages[key]) != 0) return 10 + key;
		if (state.board.info.io_message_length != strlen(collect_messages[key])) return 20 + key;
		if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_KEYS) return 30 + key;
		if (state.sound.current_priority != 2 || state.sound.buffer_len != sizeof(collect_sound)
			|| memcmp(state.sound.buffer, collect_sound, sizeof(collect_sound)) != 0) return 40 + key;
		for (int i = 0; i < 7; i++) {
			bool expected = i == key - 1;
			if (state.world.info.keys[i] != expected
				|| state.world.info.io_key_bytes[i] != (expected ? 1 : 0)) return 50 + key;
		}

		reset_movement_state("");
		state.func_draw_sidebar = test_sidebar_update;
		state.world.info.gems = 42;
		state.world.info.keys[key - 1] = true;
		state.world.info.io_key_bytes[key - 1] = 1;
		state.board.tiles[11][10].element = ZOO_E_DOOR;
		state.board.tiles[11][10].color = (uint8_t) (key << 4);
		sidebar_update_count = 0;
		sidebar_update_flags = 0;
		zoo_element_defs[ZOO_E_DOOR].touch_func(&state, 11, 10, 0, &dx, &dy);
		if (state.world.info.gems != 42 || state.board.tiles[11][10].element != ZOO_E_EMPTY) return 60 + key;
		if (strcmp(state.board.info.message, door_messages[key]) != 0) return 70 + key;
		if (state.board.info.io_message_length != strlen(door_messages[key])) return 80 + key;
		if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_KEYS) return 90 + key;
		if (state.sound.current_priority != 3 || state.sound.buffer_len != sizeof(door_sound)
			|| memcmp(state.sound.buffer, door_sound, sizeof(door_sound)) != 0) return 100 + key;
		for (int i = 0; i < 7; i++) {
			if (state.world.info.keys[i] || state.world.info.io_key_bytes[i] != 0) return 110 + key;
		}
	}
	if (dx != 1 || dy != -1) return 120;
	return 0;
}

static void begin_door_touch_cell_capture(int case_id) {
	int offset = (case_id - 1) * DOOR_TOUCH_CELL_OUTPUT_STRIDE;
	door_touch_cell_case_index = case_id - 1;
	door_touch_cell_event_count = 0;
	door_touch_cell_event_overflow = 0;
	door_touch_cell_outputs[offset] = (int16_t) case_id;
	door_touch_cell_outputs[offset + 1] = 0;
	door_touch_cell_outputs[offset + 2] = 0;
	door_touch_cell_capture_enabled = true;
}

static void end_door_touch_cell_capture(void) {
	door_touch_cell_capture_enabled = false;
}

static void capture_door_touch_sound_case(int16_t *out, int16_t *message_out,
		int case_id, int key_index, int opened, int16_t gems) {
	int16_t dx = 0;
	int16_t dy = 0;
	int wrong_key = (key_index % 7) + 1;
	int key_after;
	int message_length;
	uint8_t message_snapshot[58];
	int i;

	reset_movement_state("");
	state.world.info.gems = gems;
	if (key_index > 0) {
		state.world.info.keys[wrong_key - 1] = true;
		state.world.info.io_key_bytes[wrong_key - 1] = 1;
		if (opened) {
			state.world.info.keys[key_index - 1] = true;
			state.world.info.io_key_bytes[key_index - 1] = 1;
		}
	}
	/* Match DOORPRB.PAS: the controlled door is at (10,10), with no object stat. */
	state.board.stat_count = 0;
	state.board.tiles[10][10].element = ZOO_E_DOOR;
	state.board.tiles[10][10].color = (uint8_t) (key_index << 4);
	state.func_draw_sidebar = test_sidebar_update;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	state.sound.current_priority = -1;
	state.sound.is_playing = false;
	state.sound.buffer_len = 0;
	memset(state.sound.buffer, 0, sizeof(state.sound.buffer));
	begin_door_touch_cell_capture(case_id);
	zoo_element_defs[ZOO_E_DOOR].touch_func(&state, 10, 10, 0, &dx, &dy);
	end_door_touch_cell_capture();
	message_length = state.board.info.io_message_length;
	for (i = 0; i < 58; i++) {
		message_snapshot[i] = i < message_length ? (uint8_t) state.board.info.message[i] : 0;
	}
	if (key_index == 0) {
		key_after = (state.world.info.gems & 0xFF00) != 0;
	} else {
		key_after = state.world.info.keys[key_index - 1];
	}
	*out++ = (int16_t) case_id;
	*out++ = (int16_t) key_index;
	*out++ = (int16_t) opened;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.world.info.gems;
	*out++ = (int16_t) key_after;
	*out++ = state.board.info.io_message_length;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < 14; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
	}
	*message_out++ = (int16_t) case_id;
	*message_out++ = (int16_t) key_index;
	*message_out++ = (int16_t) opened;
	*message_out++ = message_length;
	for (i = 0; i < 58; i++) {
		*message_out++ = message_snapshot[i];
	}
}

int32_t run_door_touch_sound_capture_checks(void) {
	int16_t *out = door_touch_sound_outputs;
	int16_t *message_out = door_touch_message_outputs;
	int case_id = 1;
	int key;

	capture_door_touch_sound_case(out, message_out, case_id++, 0, 0, 1);
	out += 23;
	message_out += 62;
	capture_door_touch_sound_case(out, message_out, case_id++, 0, 1, 257);
	out += 23;
	message_out += 62;
	capture_door_touch_sound_case(out, message_out, case_id++, 0, 1, 513);
	out += 23;
	message_out += 62;
	for (key = 1; key <= 7; key++) {
		capture_door_touch_sound_case(out, message_out, case_id++, key, 0, 1);
		out += 23;
		message_out += 62;
		capture_door_touch_sound_case(out, message_out, case_id++, key, 1, 1);
		out += 23;
		message_out += 62;
	}
	return 0;
}

uint32_t door_touch_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) door_touch_sound_outputs;
}

uint32_t door_touch_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) door_touch_message_outputs;
}

uint32_t door_touch_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) door_touch_cell_outputs;
}

static void capture_black_key_message_case(int16_t *out, int case_id, int duplicate) {
	int16_t dx = 0;
	int16_t dy = 0;
	int16_t gems = duplicate ? 257 : 1;
	int i;

	reset_movement_state("");
	state.world.info.gems = gems;
	state.board.tiles[11][10].element = ZOO_E_KEY;
	state.board.tiles[11][10].color = 0;
	state.func_draw_sidebar = test_sidebar_update;
	zoo_element_defs[ZOO_E_KEY].touch_func(&state, 11, 10, 0, &dx, &dy);
	*out++ = (int16_t) case_id;
	*out++ = (int16_t) duplicate;
	*out++ = state.world.info.gems;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.info.io_message_length;
	for (i = 0; i < 58; i++) {
		*out++ = i < state.board.info.io_message_length
			? (uint8_t) state.board.info.message[i] : 0;
	}
}

int32_t run_black_key_message_capture_checks(void) {
	int16_t *out = black_key_message_outputs;
	capture_black_key_message_case(out, 1, 0);
	out += 63;
	capture_black_key_message_case(out, 2, 1);
	return 0;
}

uint32_t black_key_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) black_key_message_outputs;
}

static void capture_key_touch_message_case(int16_t *out, int case_id, int key_index, int duplicate) {
	int16_t dx = 0;
	int16_t dy = 0;
	int16_t gems = key_index == 0 ? (duplicate ? 257 : 1) : 42;
	int16_t key_owned;
	int i;

	reset_movement_state("");
	state.world.info.gems = gems;
	if (duplicate && key_index > 0) {
		state.world.info.keys[key_index - 1] = true;
		state.world.info.io_key_bytes[key_index - 1] = 1;
	}
	state.board.tiles[10][10].element = ZOO_E_KEY;
	state.board.tiles[10][10].color = (uint8_t) key_index;
	state.sound.current_priority = -1;
	state.func_draw_sidebar = test_sidebar_update;
	zoo_element_defs[ZOO_E_KEY].touch_func(&state, 10, 10, 0, &dx, &dy);
	key_owned = key_index == 0
		? (int16_t) (((state.world.info.gems >> 8) & 0xFF) != 0)
		: (int16_t) state.world.info.keys[key_index - 1];
	*out++ = (int16_t) case_id;
	*out++ = (int16_t) key_index;
	*out++ = (int16_t) duplicate;
	*out++ = state.world.info.gems;
	*out++ = state.board.tiles[10][10].element;
	*out++ = key_owned;
	*out++ = state.board.info.io_message_length;
	for (i = 0; i < 58; i++) {
		*out++ = i < state.board.info.io_message_length
			? (uint8_t) state.board.info.message[i] : 0;
	}
	*out++ = state.sound.current_priority;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.buffer_len;
	for (i = 0; i < KEY_TOUCH_MESSAGE_SOUND_BYTES; i++) {
		*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : -1;
	}
}

int32_t run_key_touch_message_capture_checks(void) {
	int16_t *out = key_touch_message_outputs;
	int key;
	int case_id = 1;

	for (key = 0; key <= 7; key++) {
		capture_key_touch_message_case(out, case_id++, key, 0);
		out += KEY_TOUCH_MESSAGE_OUTPUT_STRIDE;
		capture_key_touch_message_case(out, case_id++, key, 1);
		out += KEY_TOUCH_MESSAGE_OUTPUT_STRIDE;
	}
	return 0;
}

uint32_t key_touch_message_output_ptr(void) {
	return (uint32_t) (uintptr_t) key_touch_message_outputs;
}

static int check_scroll_touch_default_title(void) {
	static const char scroll_script[] = "First line\rSecond line\r";
	static const char scroll_script_with_title[] = "@Scroll custom title\rFirst line\rSecond line\r";
	int16_t dx = 0;
	int16_t dy = 0;

	reset_movement_state(scroll_script);
	state.board.tiles[10][10].element = ZOO_E_SCROLL;
	zoo_element_defs[ZOO_E_SCROLL].touch_func(&state, 10, 10, 0, &dx, &dy);
	if (!state.object_window_request) return 1;
	if (strcmp(state.object_window.title, "Scroll") != 0) return 2;

	reset_movement_state(scroll_script_with_title);
	state.board.tiles[10][10].element = ZOO_E_SCROLL;
	zoo_element_defs[ZOO_E_SCROLL].touch_func(&state, 10, 10, 0, &dx, &dy);
	if (!state.object_window_request) return 3;
	if (strcmp(state.object_window.title, "Scroll custom title") != 0) return 4;
	return 0;
}

static int check_player_torch_tick(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.health = 100;
	state.world.info.torches = 1;
	state.board.info.is_dark = true;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x00;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[30][12].color = 0x1F;
	state.player_character = '\x02';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	if (state.world.info.torches != 0) return 1;
	if (state.world.info.torch_ticks != ZOO_TORCH_DURATION - 1) return 2;
	if (state.board.stats[0].x != 30 || state.board.stats[0].y != 12) return 3;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_TORCHES) return 4;
	if (state.input.actions_down[ZOO_ACTION_TORCH]) return 5;
	return 0;
}

static void reset_player_shoot_state(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.world.info.health = 100;
	state.world.info.ammo = 2;
	state.board.info.max_shots = 2;
	state.board.stats[0].x = 10;
	state.board.stats[0].y = 10;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[10][10].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].color = 0x1F;
	state.player_character = '\x02';
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
}

static int check_player_shoot_tick(void) {
	reset_player_shoot_state();
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_shoot_state(0, 11, 10, true);
	if (state.world.info.ammo != 1 || state.input.delta_x != 0 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 1;
	if (state.board.stat_count != 1 || state.board.tiles[11][10].element != ZOO_E_BULLET
		|| state.board.tiles[11][10].color != 0x0F) return 2;
	if (state.board.stats[1].x != 11 || state.board.stats[1].y != 10
		|| state.board.stats[1].p1 != 0
		|| state.board.stats[1].step_x != 1 || state.board.stats[1].step_y != 0
		|| state.board.stats[1].p2 != 100
		|| state.board.stats[1].under.element != ZOO_E_EMPTY
		|| state.board.stats[1].under.color != 0) return 3;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != 6
		|| state.sound.buffer[0] != 64 || state.sound.buffer[1] != 1
		|| state.sound.buffer[2] != 48 || state.sound.buffer[3] != 1
		|| state.sound.buffer[4] != 32 || state.sound.buffer[5] != 1) return 4;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_AMMO) return 5;

	reset_player_shoot_state();
	state.player_dir_y = 1;
	state.input.shoot_tap = true;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_shoot_state(1, 10, 11, true);
	if (state.world.info.ammo != 1 || state.input.shoot_tap
		|| state.input.delta_x != 0 || state.input.delta_y != 0
		|| state.player_dir_x != 0 || state.player_dir_y != 1) return 6;
	if (state.board.stat_count != 1 || state.board.tiles[10][11].element != ZOO_E_BULLET
		|| state.board.stats[1].step_x != 0 || state.board.stats[1].step_y != 1) return 7;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != 6) return 8;

	reset_player_shoot_state();
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x1F;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_shoot_state(2, 11, 10, false);
	if (state.world.info.ammo != 2 || state.input.delta_x != 1
		|| state.input.delta_y != 0 || state.player_dir_x != 1 || state.player_dir_y != 0) return 9;
	if (state.board.stat_count != 0 || state.board.tiles[11][10].element != ZOO_E_SOLID
		|| state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 10;

	reset_player_shoot_state();
	state.board.info.max_shots = 1;
	zoo_stat_add(&state, 15, 12, ZOO_E_BULLET,
		zoo_element_defs[ZOO_E_BULLET].color, 1, &zoo_stat_template_default);
	state.board.stats[1].p1 = 0;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_shoot_state(3, 11, 10, false);
	if (state.world.info.ammo != 2 || state.input.delta_x != 1
		|| state.board.stat_count != 1 || state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 11;

	reset_player_shoot_state();
	state.input.shoot_tap = true;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_shoot_state(4, 11, 10, false);
	if (state.world.info.ammo != 2 || state.input.shoot_tap
		|| state.board.stat_count != 0 || state.sound.current_priority != -1) return 12;

	return 0;
}

static void capture_player_branch_state(int case_index) {
	int16_t *out = &player_branch_outputs[case_index * 82];
	int16_t timer_stat_id = zoo_stat_get_id(&state, 0, 0);
	int16_t message_length = state.board.info.io_message_valid
		? state.board.info.io_message_length : 0;
	int index;
	*out++ = state.world.info.health;
	*out++ = state.world.info.ammo;
	*out++ = state.world.info.torches;
	*out++ = state.world.info.torch_ticks;
	*out++ = state.world.info.energizer_ticks;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.input.actions_held[ZOO_ACTION_SHOOT] ? 1 : 0;
	*out++ = state.input.key_pressed;
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.msg_flags.no_shooting ? 1 : 0;
	*out++ = state.msg_flags.out_of_ammo ? 1 : 0;
	*out++ = state.msg_flags.room_not_dark ? 1 : 0;
	*out++ = state.msg_flags.out_of_torches ? 1 : 0;
	*out++ = state.board.stat_count;
	*out++ = timer_stat_id;
	*out++ = timer_stat_id < 0 ? -1 : state.board.stats[timer_stat_id].x;
	*out++ = timer_stat_id < 0 ? -1 : state.board.stats[timer_stat_id].y;
	*out++ = timer_stat_id < 0 ? -1 : state.board.stats[timer_stat_id].p2;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = state.board.tiles[0][0].element;
	*out++ = message_length;
	for (index = 0; index < ZOO_LEN_MESSAGE; index++)
		*out++ = index < message_length ? state.board.info.io_message_data[index] : 0;
}

static void setup_player_branch_state(void) {
	reset_player_shoot_state();
	state.world.info.torches = 1;
	state.board.tiles[0][0].element = ZOO_E_BOARD_EDGE;
	memset(&state.msg_flags, 1, sizeof(state.msg_flags));
}

static int check_player_branch_routes(void) {
	setup_player_branch_state();
	state.board.info.max_shots = 0;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(0);

	setup_player_branch_state();
	state.board.info.max_shots = 0;
	state.msg_flags.no_shooting = false;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(1);

	setup_player_branch_state();
	state.world.info.ammo = 0;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(2);

	setup_player_branch_state();
	state.world.info.ammo = 0;
	state.msg_flags.out_of_ammo = false;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(3);

	setup_player_branch_state();
	state.world.info.torches = 1;
	state.input.key_pressed = 't';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	state.board.info.is_dark = false;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(4);

	setup_player_branch_state();
	state.world.info.torches = 1;
	state.msg_flags.room_not_dark = false;
	state.input.key_pressed = 't';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	state.board.info.is_dark = false;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(5);

	setup_player_branch_state();
	state.world.info.torches = 0;
	state.input.key_pressed = 't';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	state.board.info.is_dark = true;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(6);

	setup_player_branch_state();
	state.world.info.torches = 0;
	state.msg_flags.out_of_torches = false;
	state.input.key_pressed = 't';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	state.board.info.is_dark = true;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(7);

	setup_player_branch_state();
	state.world.info.torches = 1;
	state.world.info.torch_ticks = 2;
	state.input.key_pressed = 't';
	state.input.actions_down[ZOO_ACTION_TORCH] = true;
	state.board.info.is_dark = true;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(8);

	setup_player_branch_state();
	state.board.info.max_shots = 1;
	zoo_stat_add(&state, 21, 12, ZOO_E_BULLET,
		zoo_element_defs[ZOO_E_BULLET].color, 1, &zoo_stat_template_default);
	state.board.stats[1].p1 = 1;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(9);

	setup_player_branch_state();
	state.board.info.max_shots = 1;
	zoo_stat_add(&state, 21, 12, ZOO_E_BULLET,
		zoo_element_defs[ZOO_E_BULLET].color, 1, &zoo_stat_template_default);
	state.board.stats[1].p1 = 1;
	zoo_stat_add(&state, 21, 14, ZOO_E_BULLET,
		zoo_element_defs[ZOO_E_BULLET].color, 1, &zoo_stat_template_default);
	state.board.stats[2].p1 = 0;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.delta_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_branch_state(10);
	return 0;
}

int32_t run_player_branch_capture_checks(void) {
	memset(player_branch_outputs, 0, sizeof(player_branch_outputs));
	return check_player_branch_routes();
}

uint32_t player_branch_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_branch_outputs;
}

int32_t run_player_key_upcase_capture_checks(void) {
	int value;
	for (value = 0; value <= 255; value++) {
		player_key_upcase_outputs[value] = (int16_t) zoo_toupper((uint8_t) value);
	}
	return 0;
}

uint32_t player_key_upcase_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_key_upcase_outputs;
}

static int check_player_death_tick(void) {
	reset_player_shoot_state();
	state.world.info.health = 0;
	state.input.delta_x = 1;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.input.shoot_tap = true;
	state.player_dir_x = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_death_state(0);
	if (state.world.info.health != 0 || state.world.info.ammo != 1
		|| state.input.delta_x != 0 || state.input.delta_y != 0
		|| state.input.actions_held[ZOO_ACTION_SHOOT] || state.input.shoot_tap
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 1;
	if (state.board.stat_count != 2 || state.tick_duration != 0
		|| !state.sound.block_queueing || state.sound.current_priority != -1
		|| state.sound.buffer_len != 0) return 2;
	if (state.board.tiles[0][0].element != ZOO_E_MESSAGE_TIMER
		|| state.board.stats[1].p2 != 0
		|| state.board.tiles[11][10].element != ZOO_E_BULLET
		|| state.board.stats[2].x != 11 || state.board.stats[2].y != 10
		|| state.board.stats[2].p1 != 0 || state.board.stats[2].p2 != 100) return 3;

	reset_player_shoot_state();
	zoo_stat_add(&state, 0, 0, ZOO_E_OBJECT, zoo_element_defs[ZOO_E_OBJECT].color,
		1, &zoo_stat_template_default);
	state.world.info.health = 0;
	state.input.delta_x = 1;
	state.input.actions_held[ZOO_ACTION_SHOOT] = true;
	state.player_dir_x = 0;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_death_state(1);
	if (state.world.info.ammo != 2 || state.input.delta_x != 0 || state.input.delta_y != 0
		|| state.input.actions_held[ZOO_ACTION_SHOOT] || state.player_dir_x != 0) return 4;
	if (state.board.stat_count != 1 || state.tick_duration != 0
		|| !state.sound.block_queueing || state.board.tiles[0][0].element != ZOO_E_OBJECT
		|| state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 5;

	reset_player_shoot_state();
	state.world.info.health = 0;
	state.input.key_pressed = 'p';
	state.game_paused = false;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_death_state(2);
	if (state.world.info.health != 0 || state.game_paused
		|| state.input.key_pressed != 'p' || state.tick_duration != 0) return 6;
	return 0;
}

static int tick_player_movement(void) {
	int16_t x = state.board.stats[0].x + state.input.delta_x;
	int16_t y = state.board.stats[0].y + state.input.delta_y;
	state.player_dir_x = state.input.delta_x;
	state.player_dir_y = state.input.delta_y;
	zoo_element_defs[state.board.tiles[x][y].element].touch_func(&state, x, y, 0,
		&state.input.delta_x, &state.input.delta_y);
	// Enter the production player tick's continuation after the touch callback,
	// matching the second phase of Pascal's synchronous PlayerTick routine.
	state.call_stack.state = 1;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	if (state.call_stack.call != NULL || state.call_stack.curr_call != NULL
		|| state.call_stack.state != 0) return 1;
	if (state.error_value != 0) return 2;
	return 0;
}

static void capture_player_movement_state(int case_index) {
	int16_t *out = &player_movement_outputs[case_index * 17];
	int tile_x;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.board.stat_count;
	for (tile_x = 10; tile_x <= 12; tile_x++) {
		*out++ = state.board.tiles[tile_x][10].element;
		*out++ = state.board.tiles[tile_x][10].color;
	}
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.sound.current_priority;
	*out = state.sound.buffer_len;
}

static void capture_player_movement_sound_state(int case_index) {
	int16_t *out = &player_movement_sound_outputs[case_index * PLAYER_MOVEMENT_SOUND_STRIDE];
	int tile_x;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.board.stat_count;
	for (tile_x = 10; tile_x <= 12; tile_x++) {
		*out++ = state.board.tiles[tile_x][10].element;
		*out++ = state.board.tiles[tile_x][10].color;
	}
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = (int16_t) player_movement_sound_event_count;
	*out++ = player_movement_sound_event_kind[0];
	*out++ = player_movement_sound_event_value[0];
	*out++ = player_movement_sound_event_kind[1];
	*out = player_movement_sound_event_value[1];
}

static void capture_player_shoot_state(int case_index, int target_x, int target_y, bool has_bullet) {
	int16_t *out = &player_shoot_outputs[case_index * 24];
	int field_count = 0;
	const zoo_stat *bullet;
	int i;
	out[field_count++] = state.world.info.ammo;
	out[field_count++] = state.input.delta_x;
	out[field_count++] = state.input.delta_y;
	out[field_count++] = state.player_dir_x;
	out[field_count++] = state.player_dir_y;
	out[field_count++] = state.board.stat_count;
	out[field_count++] = state.board.tiles[target_x][target_y].element;
	out[field_count++] = state.board.tiles[target_x][target_y].color;
	out[field_count++] = state.sound.current_priority;
	out[field_count++] = state.sound.buffer_len;
	if (!has_bullet) return;
	bullet = &state.board.stats[state.board.stat_count];
	out[field_count++] = bullet->x;
	out[field_count++] = bullet->y;
	out[field_count++] = bullet->p1;
	out[field_count++] = bullet->step_x;
	out[field_count++] = bullet->step_y;
	out[field_count++] = bullet->p2;
	out[field_count++] = bullet->under.element;
	out[field_count++] = bullet->under.color;
	for (i = 0; i < state.sound.buffer_len && i < 6; i++) {
		out[field_count++] = state.sound.buffer[i];
	}
}

static void capture_player_key_state(int case_index, bool include_sound_bytes) {
	int16_t *out = &player_key_outputs[case_index * 12];
	int field_count = 0;
	if (include_sound_bytes) {
		out[field_count++] = state.game_paused;
		out[field_count++] = state.world.info.health;
		out[field_count++] = state.world.info.torch_ticks;
		out[field_count++] = state.world.info.energizer_ticks;
		out[field_count++] = state.tick_duration;
		out[field_count++] = state.board.tiles[10][10].color;
		out[field_count++] = (uint8_t) state.player_character;
		out[field_count++] = state.input.key_pressed;
		out[field_count++] = state.sound.current_priority;
		out[field_count++] = state.sound.buffer_len;
		out[field_count++] = state.sound.buffer_len > 0 ? state.sound.buffer[0] : 0;
		out[field_count] = state.sound.buffer_len > 1 ? state.sound.buffer[1] : 0;
	} else {
		out[field_count++] = state.game_paused;
		out[field_count++] = state.world.info.health;
		out[field_count++] = state.sound.enabled;
		out[field_count++] = state.sound.is_playing;
		out[field_count++] = state.sound.buffer_len;
		out[field_count++] = state.sound.current_priority;
		out[field_count] = state.input.key_pressed;
	}
}

static void capture_player_death_state(int case_index) {
	int16_t *out = &player_death_outputs[case_index * 19];
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.world.info.health;
	*out++ = state.world.info.ammo;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.input.actions_held[ZOO_ACTION_SHOOT];
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.board.stat_count;
	*out++ = state.tick_duration;
	*out++ = state.sound.block_queueing;
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_len;
	*out++ = state.board.tiles[0][0].element;
	*out++ = state.board.tiles[0][0].color;
	*out++ = state.board.stats[1].p2;
	*out++ = state.board.tiles[11][10].element;
	*out = state.game_paused;
}

static void reset_player_movement_state(void) {
	reset_player_shoot_state();
	state.board.stats[0].under.color = 0x17;
	state.board.tiles[10][10].color = 0x1F;
	state.player_character = '\x02';
	state.world.info.energizer_ticks = 0;
	state.world.info.torch_ticks = 0;
	state.input.delta_x = 0;
	state.input.delta_y = 0;
	state.input.key_pressed = 0;
	state.sound.enabled = false;
	state.sound.is_playing = false;
	state.sound.current_priority = -1;
	state.sound.buffer_len = 0;
}

static int check_player_movement_tick(void) {
	int result;
	reset_player_movement_state();
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x47;
	state.input.delta_x = 1;
	result = tick_player_movement();
	if (result != 0) return result;
	capture_player_movement_state(0);
	if (state.board.stats[0].x != 11 || state.board.stats[0].y != 10
		|| state.input.delta_x != 1 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 3;
	if (state.board.stat_count != 0
		|| state.board.tiles[10][10].element != ZOO_E_EMPTY || state.board.tiles[10][10].color != 0x17
		|| state.board.tiles[11][10].element != ZOO_E_PLAYER || state.board.tiles[11][10].color != 0x1F
		|| state.board.tiles[12][10].element != ZOO_E_EMPTY || state.board.tiles[12][10].color != 0
		|| state.board.stats[0].under.element != ZOO_E_EMPTY || state.board.stats[0].under.color != 0x47) return 4;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 5;

	reset_player_movement_state();
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x5F;
	state.input.delta_x = 1;
	result = tick_player_movement();
	if (result != 0) return result + 10;
	capture_player_movement_state(1);
	if (state.board.stats[0].x != 10 || state.board.stats[0].y != 10
		|| state.input.delta_x != 1 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 13;
	if (state.board.tiles[10][10].element != ZOO_E_PLAYER || state.board.tiles[10][10].color != 0x1F
		|| state.board.tiles[11][10].element != ZOO_E_SOLID || state.board.tiles[11][10].color != 0x5F
		|| state.board.tiles[12][10].element != ZOO_E_EMPTY || state.board.tiles[12][10].color != 0
		|| state.board.stats[0].under.element != ZOO_E_EMPTY || state.board.stats[0].under.color != 0x17) return 14;
	if (state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 15;

	reset_player_movement_state();
	state.board.tiles[11][10].element = ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x0E;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0x56;
	state.input.delta_x = 1;
	result = tick_player_movement();
	if (result != 0) return result + 20;
	capture_player_movement_state(2);
	if (state.board.stats[0].x != 11 || state.board.stats[0].y != 10
		|| state.input.delta_x != 1 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 23;
	if (state.board.stat_count != 0
		|| state.board.tiles[10][10].element != ZOO_E_EMPTY || state.board.tiles[10][10].color != 0x17
		|| state.board.tiles[11][10].element != ZOO_E_PLAYER || state.board.tiles[11][10].color != 0x1F
		|| state.board.tiles[12][10].element != ZOO_E_BOULDER || state.board.tiles[12][10].color != 0x0E
		|| state.board.stats[0].under.element != ZOO_E_EMPTY || state.board.stats[0].under.color != 0x0E) return 24;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != 2
		|| state.sound.buffer[0] != 21 || state.sound.buffer[1] != 1) return 25;

	reset_player_movement_state();
	state.board.tiles[11][10].element = ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x0E;
	state.board.tiles[12][10].element = ZOO_E_SOLID;
	state.board.tiles[12][10].color = 0x5F;
	state.input.delta_x = 1;
	result = tick_player_movement();
	if (result != 0) return result + 30;
	capture_player_movement_state(3);
	if (state.board.stats[0].x != 10 || state.board.stats[0].y != 10
		|| state.input.delta_x != 1 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 33;
	if (state.board.tiles[10][10].element != ZOO_E_PLAYER || state.board.tiles[10][10].color != 0x1F
		|| state.board.tiles[11][10].element != ZOO_E_BOULDER || state.board.tiles[11][10].color != 0x0E
		|| state.board.tiles[12][10].element != ZOO_E_SOLID || state.board.tiles[12][10].color != 0x5F
		|| state.board.stats[0].under.element != ZOO_E_EMPTY || state.board.stats[0].under.color != 0x17) return 34;
	if (state.sound.current_priority != 2 || state.sound.buffer_len != 2
		|| state.sound.buffer[0] != 21 || state.sound.buffer[1] != 1) return 35;
	return 0;
}

static void capture_player_transporter_state(void) {
	int16_t *out = player_transporter_outputs;
	int tile_x;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.board.stat_count;
	for (tile_x = 10; tile_x <= 15; tile_x++) {
		*out++ = state.board.tiles[tile_x][10].element;
		*out++ = state.board.tiles[tile_x][10].color;
	}
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.sound.current_priority;
	*out = state.sound.buffer_len;
}

static int check_player_transporter_tick(void) {
	int result;
	reset_player_shoot_state();
	state.board.stats[0].under.color = 0x17;
	state.board.stat_count = 0;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0;
	state.board.tiles[14][10].element = ZOO_E_EMPTY;
	state.board.tiles[14][10].color = 0;
	state.board.tiles[15][10].element = ZOO_E_EMPTY;
	state.board.tiles[15][10].color = 0;
	zoo_stat_add(&state, 11, 10, ZOO_E_TRANSPORTER, 0x2A, 1, &zoo_stat_template_default);
	state.board.stats[1].step_x = 1;
	state.board.stats[1].step_y = 0;
	zoo_stat_add(&state, 12, 10, ZOO_E_TRANSPORTER, 0x2A, 1, &zoo_stat_template_default);
	state.board.stats[2].step_x = -1;
	state.board.stats[2].step_y = 0;
	state.input.delta_x = 1;
	result = tick_player_movement();
	if (result != 0) return result;
	capture_player_transporter_state();
	if (state.board.stats[0].x != 13 || state.board.stats[0].y != 10
		|| state.input.delta_x != 0 || state.input.delta_y != 0
		|| state.player_dir_x != 1 || state.player_dir_y != 0) return 2;
	if (state.board.stat_count != 2
		|| state.board.tiles[10][10].element != ZOO_E_EMPTY || state.board.tiles[10][10].color != 0x17
		|| state.board.tiles[11][10].element != ZOO_E_TRANSPORTER || state.board.tiles[11][10].color != 0x2A
		|| state.board.tiles[12][10].element != ZOO_E_TRANSPORTER || state.board.tiles[12][10].color != 0x2A
		|| state.board.tiles[13][10].element != ZOO_E_PLAYER || state.board.tiles[13][10].color != 0x1F
		|| state.board.tiles[14][10].element != ZOO_E_EMPTY || state.board.tiles[14][10].color != 0
		|| state.board.tiles[15][10].element != ZOO_E_EMPTY || state.board.tiles[15][10].color != 0
		|| state.board.stats[0].under.element != ZOO_E_EMPTY || state.board.stats[0].under.color != 0) return 3;
	return 0;
}

static void capture_player_torch_mod40_state(int case_index) {
	int16_t *out = &player_torch_mod40_outputs[case_index * 15];
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.player_dir_x;
	*out++ = state.player_dir_y;
	*out++ = state.world.info.torch_ticks;
	*out++ = state.world.info.torches;
	*out++ = state.world.info.health;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.game_paused;
	*out++ = sidebar_update_count > 0;
	*out++ = state.sound.current_priority;
	*out = state.sound.buffer_len;
}

static int check_player_torch_mod40_tick(void) {
	static const int16_t initial_torch_ticks[2] = {41, 42};
	int case_index;
	for (case_index = 0; case_index < 2; case_index++) {
		int result;
		reset_player_shoot_state();
		state.world.info.torches = 2;
		state.world.info.torch_ticks = initial_torch_ticks[case_index];
		state.board.info.time_limit_sec = 0;
		state.current_tick = 0;
		state.player_character = '\x02';
		state.board.tiles[10][10].color = 0x1F;
		state.sound.enabled = false;
		state.sound.is_playing = false;
		state.sound.current_priority = -1;
		state.sound.buffer_len = 0;
		sidebar_update_count = 0;
		sidebar_update_flags = 0;
		zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
		capture_player_torch_mod40_state(case_index);
		if (state.world.info.torch_ticks != initial_torch_ticks[case_index] - 1
			|| state.world.info.torches != 2 || state.world.info.health != 100
			|| state.board.stats[0].x != 10 || state.board.stats[0].y != 10
			|| state.input.delta_x != 0 || state.input.delta_y != 0
			|| state.player_dir_x != 0 || state.player_dir_y != 0) return 1 + 10 * case_index;
		if (sidebar_update_count != (case_index == 0 ? 1 : 0)) return 2 + 10 * case_index;
		if (case_index == 0 && sidebar_update_flags != ZOO_SIDEBAR_UPDATE_TORCHES) return 3;
		if (case_index == 1 && sidebar_update_flags != 0) return 13;
		if (state.board.tiles[10][10].element != ZOO_E_PLAYER
			|| state.board.tiles[10][10].color != 0x1F || state.game_paused
			|| state.sound.current_priority != -1 || state.sound.buffer_len != 0) return 4 + 10 * case_index;
	}
	return 0;
}

static int check_player_movement_sound_tick(void) {
	int case_index;
	for (case_index = 0; case_index < PLAYER_MOVEMENT_SOUND_CASE_COUNT; case_index++) {
		int result;
		int expected_player_x = case_index == 1 ? 10 : 11;
		int expected_event_count = case_index == 2 ? 0 : 2;
		reset_player_movement_state();
		state.sound.enabled = true;
		state.sound.is_playing = case_index == 2;
		state.sound.d_sound = &player_movement_sound_driver;
		player_movement_sound_event_count = 0;
		player_movement_sound_event_kind[0] = 0;
		player_movement_sound_event_kind[1] = 0;
		player_movement_sound_event_value[0] = 0;
		player_movement_sound_event_value[1] = 0;
		player_movement_sound_event_invalid = 0;
		state.board.tiles[11][10].element = case_index == 1 ? ZOO_E_SOLID : ZOO_E_EMPTY;
		state.board.tiles[11][10].color = case_index == 1 ? 0x5F : 0x47;
		state.input.delta_x = 1;
		result = tick_player_movement();
		if (result != 0) return result + 40 * (case_index + 1);
		capture_player_movement_sound_state(case_index);
		if (state.board.stats[0].x != expected_player_x || state.board.stats[0].y != 10
			|| state.input.delta_x != 1 || state.input.delta_y != 0
			|| state.player_dir_x != 1 || state.player_dir_y != 0) return 1 + 40 * (case_index + 1);
		if (player_movement_sound_event_invalid
			|| player_movement_sound_event_count != expected_event_count) return 2 + 40 * (case_index + 1);
		if (expected_event_count == 2
			&& (player_movement_sound_event_kind[0] != 1
				|| player_movement_sound_event_value[0] != 110
				|| player_movement_sound_event_kind[1] != 2
				|| player_movement_sound_event_value[1] != 0)) return 3 + 40 * (case_index + 1);
		if (expected_event_count == 0
			&& (player_movement_sound_event_kind[0] != 0
				|| player_movement_sound_event_value[0] != 0
				|| player_movement_sound_event_kind[1] != 0
				|| player_movement_sound_event_value[1] != 0)) return 4 + 40 * (case_index + 1);
	}
	return 0;
}

static int check_player_pause_key_tick(void) {
	reset_player_shoot_state();
	state.game_state = GS_PLAY;
	state.game_paused = false;
	state.current_tick = 1;
	state.world.info.health = 100;
	state.world.info.torch_ticks = 1;
	state.world.info.energizer_ticks = 1;
	state.input.key_pressed = 'p';
	state.player_character = '\x02';
	state.board.tiles[10][10].color = 0x1F;
	state.sound.enabled = false;
	state.sound.is_playing = false;
	state.sound.current_priority = -1;
	state.sound.block_queueing = false;
	state.sound.buffer_len = 0;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_key_state(0, true);
	if (!state.game_paused || state.world.info.health != 100
		|| state.world.info.torch_ticks != 0 || state.world.info.energizer_ticks != 0
		|| state.tick_duration != 4 || state.board.tiles[10][10].color != 0x1F
		|| state.player_character != '\x01' || state.input.key_pressed != 'p') return 1;
	if (state.sound.current_priority != 3 || state.sound.buffer_len != 6
		|| state.sound.buffer[0] != 48 || state.sound.buffer[1] != 1
		|| state.sound.buffer[2] != 32 || state.sound.buffer[3] != 1
		|| state.sound.buffer[4] != 16 || state.sound.buffer[5] != 1) return 2;
	return 0;
}

static int check_player_sound_toggle_key_tick(void) {
	reset_player_shoot_state();
	state.game_state = GS_PLAY;
	state.game_paused = false;
	state.input.key_pressed = 'b';
	state.sound.enabled = false;
	state.sound.is_playing = true;
	state.sound.current_priority = 2;
	state.sound.buffer_len = 4;
	state.sound.buffer[0] = 1;
	state.sound.buffer[1] = 2;
	state.sound.buffer[2] = 3;
	state.sound.buffer[3] = 4;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_key_state(1, false);
	if (state.game_paused || state.world.info.health != 100
		|| !state.sound.enabled || state.sound.is_playing || state.sound.buffer_len != 0
		|| state.sound.current_priority != 2 || state.input.key_pressed != ' ') return 1;
	if (sidebar_update_count != 1 || sidebar_update_flags != ZOO_SIDEBAR_UPDATE_ALL) return 2;
	return 0;
}

static int check_player_save_action_tick(void) {
	zoo_tick_retval tick_result;
	reset_player_shoot_state();
	state.game_state = GS_PLAY;
	state.game_paused = false;
	state.current_tick = 1;
	state.current_stat_tick = 0;
	state.board.stat_count = 0;
	state.board.stats[0].cycle = 1;
	state.world.info.torch_ticks = 2;
	state.input.key_pressed = 's';
	test_enable_production_callstack = true;

	tick_result = zoo_tick(&state);
	if (tick_result != RETURN_NEXT_FRAME
		|| state.game_action_requested != ZOO_GAME_ACTION_SAVE_WORLD
		|| state.call_stack.call == NULL || state.game_tick_state != 2
		|| state.world.info.torch_ticks != 2 || state.current_stat_tick != 0) {
		test_enable_production_callstack = false;
		return 1;
	}

	// A host frame can run more than one immediate tick. The pending action must
	// keep the saved player continuation suspended until the UI resolves it.
	tick_result = zoo_tick(&state);
	if (tick_result != RETURN_NEXT_FRAME
		|| state.game_action_requested != ZOO_GAME_ACTION_SAVE_WORLD
		|| state.call_stack.call == NULL || state.world.info.torch_ticks != 2
		|| state.current_stat_tick != 0) {
		test_enable_production_callstack = false;
		return 2;
	}

	zoo_game_resolve_action(&state);
	tick_result = zoo_tick(&state);
	if (tick_result != RETURN_IMMEDIATE
		|| state.game_action_requested != ZOO_GAME_ACTION_NONE
		|| state.call_stack.call != NULL || state.current_stat_tick != 0
		|| state.world.info.torch_ticks != 1 || state.input.key_pressed != 's') {
		test_enable_production_callstack = false;
		return 3;
	}
	tick_result = zoo_tick(&state);
	test_enable_production_callstack = false;
	if (tick_result != RETURN_NEXT_CYCLE || state.game_action_requested != ZOO_GAME_ACTION_NONE
		|| state.call_stack.call != NULL || state.current_stat_tick != 1
		|| state.world.info.torch_ticks != 1 || state.input.key_pressed != 's') return 4;
	return 0;
}

static void reset_paused_player_tick(bool blocked) {
	reset_player_shoot_state();
	state.func_random = test_zero_random;
	state.game_state = GS_PLAY;
	state.game_paused = true;
	state.world.info.health = 0;
	state.world.info.is_save = false;
	state.world.info.io_is_save_byte = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.color = 0x17;
	state.board.tiles[11][10].element = blocked ? ZOO_E_SOLID : ZOO_E_EMPTY;
	state.board.tiles[11][10].color = blocked ? 0x5F : 0x46;
	zoo_input_key_press(&state.input, '6');
	zoo_input_action_down(&state.input, ZOO_ACTION_RIGHT);
	zoo_input_action_up(&state.input, ZOO_ACTION_RIGHT);
	force_elapsed_for_tick_check = true;
}

static int check_paused_player_tick(void) {
	zoo_tick_retval result;
	int16_t *cycle_output;

	reset_paused_player_tick(false);
	result = zoo_tick(&state);
	if (result != RETURN_IMMEDIATE || state.board.stats[0].x != 10
		|| state.board.stats[0].y != 10 || state.input.delta_x != 1
		|| state.input.delta_y != 0 || state.game_tick_state != 1
		|| state.input.actions_down[ZOO_ACTION_RIGHT]) return 1;
	result = zoo_tick(&state);
	if (result != RETURN_NEXT_CYCLE || state.board.stats[0].x != 11
		|| state.board.stats[0].y != 10 || state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x17
		|| state.board.tiles[11][10].element != ZOO_E_PLAYER
		|| state.board.tiles[11][10].color != 0x1F
		|| state.board.stats[0].under.element != ZOO_E_EMPTY
		|| state.board.stats[0].under.color != 0x46 || state.game_paused
		|| !state.world.info.is_save || state.world.info.io_is_save_byte != 1
		|| state.current_stat_tick != state.board.stat_count + 1) return 2;
	cycle_output = player_paused_move_output;
	cycle_output[0] = state.board.stats[0].x;
	cycle_output[1] = state.board.stats[0].y;
	cycle_output[2] = state.board.tiles[10][10].element;
	cycle_output[3] = state.board.tiles[10][10].color;
	cycle_output[4] = state.board.tiles[11][10].element;
	cycle_output[5] = state.board.tiles[11][10].color;
	cycle_output[6] = state.board.stats[0].under.element;
	cycle_output[7] = state.board.stats[0].under.color;
	cycle_output[8] = state.input.delta_x;
	cycle_output[9] = state.input.delta_y;
	cycle_output[10] = state.game_paused;
	cycle_output[11] = state.world.info.is_save;
	cycle_output[12] = state.input.key_pressed;
	cycle_output[13] = state.world.info.health;
	result = zoo_tick(&state);
	if (result != RETURN_NEXT_CYCLE || state.board.stats[0].x != 11
		|| state.board.stats[0].y != 10 || state.input.delta_x != 0
		|| state.input.delta_y != 0 || state.current_stat_tick != 0
		|| state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != 0x17
		|| state.board.tiles[11][10].element != ZOO_E_PLAYER
		|| state.board.tiles[11][10].color != 0x1F
		|| state.board.stats[0].under.element != ZOO_E_EMPTY
		|| state.board.stats[0].under.color != 0x46 || state.game_paused
		|| !state.world.info.is_save) return 3;
	cycle_output = player_paused_move_output + 14;
	cycle_output[0] = state.board.stats[0].x;
	cycle_output[1] = state.board.stats[0].y;
	cycle_output[2] = state.board.tiles[10][10].element;
	cycle_output[3] = state.board.tiles[10][10].color;
	cycle_output[4] = state.board.tiles[11][10].element;
	cycle_output[5] = state.board.tiles[11][10].color;
	cycle_output[6] = state.board.stats[0].under.element;
	cycle_output[7] = state.board.stats[0].under.color;
	cycle_output[8] = state.input.delta_x;
	cycle_output[9] = state.input.delta_y;
	cycle_output[10] = state.game_paused;
	cycle_output[11] = state.world.info.is_save;
	cycle_output[12] = state.input.key_pressed;
	cycle_output[13] = state.world.info.health;

	reset_paused_player_tick(true);
	result = zoo_tick(&state);
	if (result != RETURN_IMMEDIATE || state.board.stats[0].x != 10
		|| state.input.delta_x != 1 || state.game_tick_state != 1) return 4;
	result = zoo_tick(&state);
	if (result != RETURN_NEXT_CYCLE || state.board.stats[0].x != 10
		|| !state.game_paused || state.world.info.is_save) return 5;
	cycle_output = player_paused_move_output + 28;
	cycle_output[0] = state.board.stats[0].x;
	cycle_output[1] = state.board.stats[0].y;
	cycle_output[2] = state.board.tiles[10][10].element;
	cycle_output[3] = state.board.tiles[10][10].color;
	cycle_output[4] = state.board.tiles[11][10].element;
	cycle_output[5] = state.board.tiles[11][10].color;
	cycle_output[6] = state.board.stats[0].under.element;
	cycle_output[7] = state.board.stats[0].under.color;
	cycle_output[8] = state.input.delta_x;
	cycle_output[9] = state.input.delta_y;
	cycle_output[10] = state.game_paused;
	cycle_output[11] = state.world.info.is_save;
	cycle_output[12] = state.input.key_pressed;
	cycle_output[13] = state.world.info.health;
	result = zoo_tick(&state);
	if (result != RETURN_NEXT_CYCLE) return 61;
	if (state.board.stats[0].x != 10) return 62;
	if (!state.game_paused) return 63;
	if (state.input.delta_x != 0) return 64;
	if (state.input.delta_y != 0) return 65;
	if (state.world.info.is_save) return 66;

	force_elapsed_for_tick_check = false;
	return 0;
}

static int check_paused_missing_player_cell_writes(void) {
	zoo_tick_retval result;

	reset_paused_player_tick(false);
	state.game_paused_blink = false;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_EMPTY].color;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x46;
	force_elapsed_for_tick_check = false;
	paused_missing_player_cell_event_count_value = 0;
	paused_missing_player_cell_event_overflow_value = 0;
	memset(paused_missing_player_cell_events, 0, sizeof(paused_missing_player_cell_events));
	paused_missing_player_cell_capture_enabled = true;

	result = zoo_tick(&state);
	if (result != RETURN_IMMEDIATE || state.game_tick_state != 1
		|| state.board.stats[0].x != 10 || state.board.stats[0].y != 10) {
		paused_missing_player_cell_capture_enabled = false;
		return 1;
	}
	result = zoo_tick(&state);
	paused_missing_player_cell_capture_enabled = false;
	if (result != RETURN_NEXT_CYCLE || state.board.stats[0].x != 11
		|| state.board.stats[0].y != 10 || state.board.tiles[10][10].element != ZOO_E_EMPTY
		|| state.board.tiles[10][10].color != zoo_element_defs[ZOO_E_EMPTY].color
		|| state.board.tiles[11][10].element != ZOO_E_PLAYER
		|| state.board.tiles[11][10].color != zoo_element_defs[ZOO_E_PLAYER].color
		|| state.game_paused || paused_missing_player_cell_event_overflow_value) return 2;
	force_elapsed_for_tick_check = false;
	return 0;
}

static int32_t check_oop_bind_tail_case(uint32_t request_size, uint32_t case_index) {
	static char small_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char large_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r123456789";
	static char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	char replacement[255];
	char tail_source[64];
	zoo_stat template_stat;
	uint32_t small_offset, large_offset, target_offset;
	uint32_t tail_size = request_size < 63 ? 63 - request_size : 1;
	int16_t position = 0;
	char *first_data;
	char *second_data;
	bool expected_tail_reuse = request_size >= 26 && request_size <= 62;
	bool expected_large_block_reuse = request_size == 27;

	zoo_board_data_heap_reset(&state.board);
	reset_movement_state(small_source);
	state.board.stat_count = 5;
	state.board.stats[1].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(small_source) - 1), &small_offset);
	if (state.board.stats[1].data == NULL) return 1;
	memcpy(state.board.stats[1].data, small_source, sizeof(small_source) - 1);
	state.board.stats[1].data_len = (int16_t) (sizeof(small_source) - 1);
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = small_offset;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(large_source) - 1), &large_offset);
	if (state.board.stats[2].data == NULL) return 2;
	memcpy(state.board.stats[2].data, large_source, sizeof(large_source) - 1);
	state.board.stats[2].data_len = (int16_t) (sizeof(large_source) - 1);
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = large_offset;
	state.board.stats[3].x = 12;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(target_source) - 1), &target_offset);
	if (state.board.stats[3].data == NULL) return 3;
	memcpy(state.board.stats[3].data, target_source, sizeof(target_source) - 1);
	state.board.stats[3].data_len = (int16_t) (sizeof(target_source) - 1);
	state.board.stats[3].data_in_heap = true;
	state.board.stats[3].data_heap_offset = target_offset;
	state.board.stats[4].x = 13;
	state.board.stats[4].y = 10;
	state.board.stats[4].data = state.board.stats[1].data;
	state.board.stats[4].data_len = state.board.stats[1].data_len;
	state.board.stats[4].data_in_heap = true;
	state.board.stats[4].data_heap_offset = small_offset;
	state.board.stats[5].x = 14;
	state.board.stats[5].y = 10;
	state.board.stats[5].data = state.board.stats[2].data;
	state.board.stats[5].data_len = state.board.stats[2].data_len;
	state.board.stats[5].data_in_heap = true;
	state.board.stats[5].data_heap_offset = large_offset;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[12][10].element = ZOO_E_OBJECT;
	state.board.tiles[13][10].element = ZOO_E_OBJECT;
	state.board.tiles[14][10].element = ZOO_E_OBJECT;
	zoo_oop_execute(&state, 1, &position, "Bind tail small block");
	position = 0;
	zoo_oop_execute(&state, 2, &position, "Bind tail large block");

	memset(&template_stat, 0, sizeof(template_stat));
	memset(replacement, 'X', request_size);
	template_stat.data = replacement;
	template_stat.data_len = (int16_t) request_size;
	zoo_stat_add(&state, 15, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	first_data = state.board.stats[6].data;
	if (request_size >= 26 && request_size <= 63) {
		if (first_data != state.board.data_heap + small_offset) return 4;
	} else if (request_size >= 64 && request_size <= 70) {
		if (first_data == state.board.data_heap + small_offset
			|| first_data == state.board.data_heap + large_offset) return 5;
	}

	memset(tail_source, 'Y', sizeof(tail_source));
	template_stat.data = tail_source;
	template_stat.data_len = (int16_t) tail_size;
	zoo_stat_add(&state, 16, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	second_data = state.board.stats[7].data;
	if (request_size >= 26 && request_size <= 70) {
		if ((second_data == first_data + request_size) != expected_tail_reuse) return 6;
		if ((second_data == state.board.data_heap + large_offset)
			!= expected_large_block_reuse) return 7;
	}
	{
		uint32_t output_index = case_index * OOP_BIND_TAIL_FIELDS;
		oop_bind_tail_outputs[output_index] = (int32_t) request_size;
		oop_bind_tail_outputs[output_index + 1] = first_data == state.board.data_heap + small_offset;
		oop_bind_tail_outputs[output_index + 2] =
			((uintptr_t) second_data - (uintptr_t) first_data) == (uintptr_t) request_size;
		oop_bind_tail_outputs[output_index + 3] = second_data == state.board.data_heap + large_offset;
	}
	return 0;
}

int32_t run_oop_bind_opaque_target_checks(void) {
	static char script[] = "#BIND ALL\r#END\r";
	uint32_t offset;
	int16_t position = 0;
	reset_movement_state("");
	memset(&state.board.stats[1], 0, sizeof(zoo_stat) * 2);
	state.board.stat_count = 2;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].data = (char *) &state.world.board_zero_data_group[0][0];
	state.board.stats[1].data_is_opaque = true;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = zoo_board_data_heap_alloc(&state.board, sizeof(script) - 1, &offset);
	if (state.board.stats[2].data == NULL) return 1;
	memcpy(state.board.stats[2].data, script, sizeof(script) - 1);
	state.board.stats[2].data_len = sizeof(script) - 1;
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = offset;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	zoo_oop_execute(&state, 2, &position, "Bind opaque zero-length target");
	if (state.board.stats[2].data != state.board.stats[1].data ||
			state.board.stats[2].data_len != 0 || !state.board.stats[2].data_is_opaque ||
			state.board.stats[2].data_in_heap) return 2;
	return 0;
}

int32_t run_oop_bind_reuse_addstat_checks(void) {
	static char bind_source_one[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char bind_source_two[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	static char replacement_source_one[] = "XXXXXXXXXXXX\r#CYCLE 7\r#END\r";
	static char replacement_source_two[] = "XXXXXXXXXXXX\r#CYCLE 8\r#END\r";
	zoo_stat template_stat;
	int16_t position = 0;
	uint32_t source_one_offset, source_two_offset, target_offset;
	char *source_data_one, *source_data_two, *target_data;
	int16_t *order_out;
	int order_stat_id, order_byte_index;

	reset_movement_state(bind_source_one);
	memset(&state.board.stats[1], 0, sizeof(zoo_stat) * 5);
	state.board.stat_count = 5;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(bind_source_one) - 1), &source_one_offset);
	if (state.board.stats[1].data == NULL) return 20;
	memcpy(state.board.stats[1].data, bind_source_one, sizeof(bind_source_one) - 1);
	source_data_one = state.board.stats[1].data;
	state.board.stats[1].data_len = (int16_t) (sizeof(bind_source_one) - 1);
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = source_one_offset;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(bind_source_two) - 1), &source_two_offset);
	if (state.board.stats[2].data == NULL) return 21;
	memcpy(state.board.stats[2].data, bind_source_two, sizeof(bind_source_two) - 1);
	source_data_two = state.board.stats[2].data;
	state.board.stats[2].data_len = (int16_t) (sizeof(bind_source_two) - 1);
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = source_two_offset;
	state.board.stats[3].x = 12;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(target_source) - 1), &target_offset);
	if (state.board.stats[3].data == NULL) return 22;
	memcpy(state.board.stats[3].data, target_source, sizeof(target_source) - 1);
	target_data = state.board.stats[3].data;
	state.board.stats[3].data_len = (int16_t) (sizeof(target_source) - 1);
	state.board.stats[3].data_in_heap = true;
	state.board.stats[3].data_heap_offset = target_offset;
	state.board.stats[4].x = 13;
	state.board.stats[4].y = 10;
	state.board.stats[4].data = state.board.stats[1].data;
	state.board.stats[4].data_len = (int16_t) (sizeof(bind_source_one) - 1);
	state.board.stats[4].data_in_heap = true;
	state.board.stats[4].data_heap_offset = source_one_offset;
	state.board.stats[5].x = 14;
	state.board.stats[5].y = 10;
	state.board.stats[5].data = state.board.stats[2].data;
	state.board.stats[5].data_len = (int16_t) (sizeof(bind_source_two) - 1);
	state.board.stats[5].data_in_heap = true;
	state.board.stats[5].data_heap_offset = source_two_offset;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[10][10].color = 0;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].color = 0;
	state.board.tiles[12][10].element = ZOO_E_OBJECT;
	state.board.tiles[12][10].color = 0;
	state.board.tiles[13][10].element = ZOO_E_OBJECT;
	state.board.tiles[13][10].color = 0;
	state.board.tiles[14][10].element = ZOO_E_OBJECT;
	state.board.tiles[14][10].color = 0;
	state.board.tiles[15][10].element = ZOO_E_EMPTY;
	state.board.tiles[15][10].color = 0x70;
	state.board.tiles[16][10].element = ZOO_E_EMPTY;
	state.board.tiles[16][10].color = 0x70;

	zoo_oop_execute(&state, 1, &position, "Bind first alias reuse");
	if (state.board.stats[1].data != state.board.stats[3].data || state.board.stats[1].cycle != 9) return 1;
	if (!state.board.stats[4].data_reuse_pending
		|| state.board.stats[4].data != state.board.data_heap + source_one_offset) return 2;
	position = 0;
	zoo_oop_execute(&state, 2, &position, "Bind second alias reuse");
	if (state.board.stats[2].data != state.board.stats[3].data || state.board.stats[2].cycle != 9) return 3;
	if (!state.board.stats[5].data_reuse_pending
		|| state.board.stats[5].data != state.board.data_heap + source_two_offset) return 4;

	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = replacement_source_one;
	template_stat.data_len = (int16_t) (sizeof(replacement_source_one) - 1);
	zoo_stat_add(&state, 15, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[6].data != state.board.data_heap + source_one_offset) return 5;
	if (state.board.stats[4].data_reuse_pending || state.board.stats[4].data_reuse_order != 0) return 6;
	if (!state.board.stats[5].data_reuse_pending || state.board.stats[5].data_reuse_order == 0) return 7;
	template_stat.data = replacement_source_two;
	template_stat.data_len = (int16_t) (sizeof(replacement_source_two) - 1);
	zoo_stat_add(&state, 16, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[7].data != state.board.data_heap + source_two_offset) return 8;
	if (state.board.stats[5].data_reuse_pending || state.board.stats[5].data_reuse_order != 0) return 9;

	position = 13;
	zoo_oop_execute(&state, 4, &position, "Bind first alias follower after reuse");
	if (state.board.stats[4].cycle != 7) return 10;
	position = 13;
	zoo_oop_execute(&state, 5, &position, "Bind second alias follower after reuse");
	if (state.board.stats[5].cycle != 8) return 11;
	if (state.board.stats[4].data != state.board.stats[6].data
		|| state.board.stats[6].data != state.board.data_heap + source_one_offset) return 12;
	if (state.board.stats[5].data != state.board.stats[7].data
		|| state.board.stats[7].data != state.board.data_heap + source_two_offset) return 13;

	memset(oop_bind_order_outputs, 0, sizeof(oop_bind_order_outputs));
	order_out = oop_bind_order_outputs;
	*order_out++ = state.board.stat_count;
	for (order_stat_id = 1; order_stat_id <= OOP_BIND_ORDER_STAT_COUNT; order_stat_id++) {
		zoo_stat *stat = &state.board.stats[order_stat_id];
		*order_out++ = stat->x;
		*order_out++ = stat->y;
		*order_out++ = stat->step_x;
		*order_out++ = stat->step_y;
		*order_out++ = stat->cycle;
		*order_out++ = stat->p1;
		*order_out++ = stat->p2;
		*order_out++ = stat->p3;
		*order_out++ = stat->follower;
		*order_out++ = stat->leader;
		*order_out++ = stat->under.element;
		*order_out++ = stat->under.color;
		*order_out++ = stat->data_pos;
		*order_out++ = stat->data_len;
	}
	*order_out++ = state.board.stats[1].data == target_data;
	*order_out++ = state.board.stats[2].data == target_data;
	*order_out++ = state.board.stats[3].data == target_data;
	*order_out++ = state.board.stats[1].data == state.board.stats[2].data;
	*order_out++ = state.board.stats[4].data == source_data_one;
	*order_out++ = state.board.stats[5].data == source_data_two;
	*order_out++ = state.board.stats[4].data == state.board.stats[6].data;
	*order_out++ = state.board.stats[5].data == state.board.stats[7].data;
	*order_out++ = state.board.stats[6].data != state.board.stats[7].data;
	*order_out++ = state.board.tiles[15][10].element;
	*order_out++ = state.board.tiles[15][10].color;
	*order_out++ = state.board.tiles[16][10].element;
	*order_out++ = state.board.tiles[16][10].color;
	for (order_stat_id = 1; order_stat_id <= OOP_BIND_ORDER_STAT_COUNT; order_stat_id++) {
		zoo_stat *stat = &state.board.stats[order_stat_id];
		if (stat->data_len < 0 || stat->data_len > OOP_BIND_ORDER_DATA_BYTES) return 14;
		for (order_byte_index = 0; order_byte_index < OOP_BIND_ORDER_DATA_BYTES; order_byte_index++) {
			if (order_byte_index < stat->data_len) {
				if (stat->data == NULL) return 15;
				*order_out++ = (uint8_t) stat->data[order_byte_index];
			} else {
				*order_out++ = -1;
			}
		}
	}
	if ((size_t) (order_out - oop_bind_order_outputs) != OOP_BIND_ORDER_STRIDE) return 16;

	static char small_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char large_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r123456789";
	static char coalesce_target[] = "@TARGET\r#CYCLE 9\r#END\r";
	static const char replacement_small[] = "XCYCLE 7\r#END\r";
	static const char replacement_medium[] = "XXXXXXXXXXXX\r#CYCLE 7\r#END\r";
	static const char replacement_large[] = "XXXXXXXXXXXXXXXXXXXXX\r#CYCLE 7\r#END\r";
	static const uint32_t mixed_sizes[] = {14, 27, 36, 41, 45, 50, 55, 60, 63, 64, 70};
	char replacement_extra[70];
	uint32_t mixed_index;
	for (mixed_index = 0; mixed_index < sizeof(mixed_sizes) / sizeof(mixed_sizes[0]); mixed_index++) {
		uint32_t request_size = mixed_sizes[mixed_index];
		uint32_t small_offset, large_offset, coalesce_target_offset;
		uint32_t replacement_len;
		const char *replacement;
		uint8_t expected_small_byte, expected_large_byte;
		int should_reuse = request_size <= 63;

		zoo_board_data_heap_reset(&state.board);
		reset_movement_state(small_source);
		state.board.stat_count = 5;
		state.board.stats[1].data = zoo_board_data_heap_alloc(&state.board,
			(uint32_t) (sizeof(small_source) - 1), &small_offset);
		if (state.board.stats[1].data == NULL) return 23;
		memcpy(state.board.stats[1].data, small_source, sizeof(small_source) - 1);
		state.board.stats[1].data_len = (int16_t) (sizeof(small_source) - 1);
		state.board.stats[1].data_in_heap = true;
		state.board.stats[1].data_heap_offset = small_offset;
		state.board.stats[2].x = 12;
		state.board.stats[2].y = 10;
		state.board.stats[2].data = zoo_board_data_heap_alloc(&state.board,
			(uint32_t) (sizeof(large_source) - 1), &large_offset);
		if (state.board.stats[2].data == NULL) return 24;
		memcpy(state.board.stats[2].data, large_source, sizeof(large_source) - 1);
		state.board.stats[2].data_len = (int16_t) (sizeof(large_source) - 1);
		state.board.stats[2].data_in_heap = true;
		state.board.stats[2].data_heap_offset = large_offset;
		state.board.stats[3].x = 11;
		state.board.stats[3].y = 10;
		state.board.stats[3].data = zoo_board_data_heap_alloc(&state.board,
			(uint32_t) (sizeof(coalesce_target) - 1), &coalesce_target_offset);
		if (state.board.stats[3].data == NULL) return 25;
		memcpy(state.board.stats[3].data, coalesce_target, sizeof(coalesce_target) - 1);
		state.board.stats[3].data_len = (int16_t) (sizeof(coalesce_target) - 1);
		state.board.stats[3].data_in_heap = true;
		state.board.stats[3].data_heap_offset = coalesce_target_offset;
		state.board.stats[4].data = state.board.stats[1].data;
		state.board.stats[4].data_len = state.board.stats[1].data_len;
		state.board.stats[4].data_in_heap = true;
		state.board.stats[4].data_heap_offset = small_offset;
		state.board.stats[5].data = state.board.stats[2].data;
		state.board.stats[5].data_len = state.board.stats[2].data_len;
		state.board.stats[5].data_in_heap = true;
		state.board.stats[5].data_heap_offset = large_offset;
		state.board.stats[2].x = 12;
		state.board.stats[4].x = 13;
		state.board.stats[5].x = 14;
		state.board.tiles[10][10].element = ZOO_E_OBJECT;
		state.board.tiles[11][10].element = ZOO_E_OBJECT;
		state.board.tiles[12][10].element = ZOO_E_OBJECT;
		state.board.tiles[13][10].element = ZOO_E_OBJECT;
		state.board.tiles[14][10].element = ZOO_E_OBJECT;
		state.board.tiles[15][10].element = ZOO_E_EMPTY;
		state.board.tiles[16][10].element = ZOO_E_EMPTY;
		position = 0;
		zoo_oop_execute(&state, 1, &position, "Bind adjacent small block");
		position = 0;
		zoo_oop_execute(&state, 2, &position, "Bind adjacent large block");

		if (request_size == sizeof(replacement_small) - 1) {
			replacement = replacement_small;
			replacement_len = sizeof(replacement_small) - 1;
		} else if (request_size == sizeof(replacement_medium) - 1) {
			replacement = replacement_medium;
			replacement_len = sizeof(replacement_medium) - 1;
		} else if (request_size == sizeof(replacement_large) - 1) {
			replacement = replacement_large;
			replacement_len = sizeof(replacement_large) - 1;
		} else {
			memset(replacement_extra, 'X', request_size);
			replacement = replacement_extra;
			replacement_len = request_size;
		}
		if (replacement_len != request_size) return 28;
		memset(&template_stat, 0, sizeof(template_stat));
		template_stat.data = (char *) replacement;
		template_stat.data_len = (int16_t) request_size;
		zoo_stat_add(&state, 15, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
		if (state.board.stats[6].data_len != request_size
			|| memcmp(state.board.stats[6].data, replacement, request_size) != 0) return 29;
		if (should_reuse) {
			if (state.board.stats[6].data != state.board.data_heap + small_offset) return 30;
		} else if (state.board.stats[6].data == state.board.data_heap + small_offset
			|| state.board.stats[6].data == state.board.data_heap + large_offset) {
			return 31;
		}
		expected_small_byte = should_reuse ? (uint8_t) replacement[0] : (uint8_t) '#';
		expected_large_byte = (should_reuse && request_size > large_offset - small_offset)
			? (uint8_t) replacement[large_offset - small_offset] : (uint8_t) '#';
		if ((uint8_t) state.board.stats[4].data[0] != expected_small_byte) return 32;
		if ((uint8_t) state.board.stats[5].data[0] != expected_large_byte) return 33;
	}
	memset(oop_bind_tail_outputs, 0, sizeof(oop_bind_tail_outputs));
	for (uint32_t case_index = 0; case_index < OOP_BIND_TAIL_REQUEST_COUNT; case_index++) {
		uint32_t request_size = oop_bind_tail_request_sizes[case_index];
		int32_t result = check_oop_bind_tail_case(request_size, case_index);
		if (result != 0) return 1000 + (int32_t) request_size * 10 + result;
	}
	{
		static char zero_source[] = "X";
		static char positive_source[] = "Q";
		zoo_stat template_stat;
		char *zero_data;
		char *positive_data;
		uint32_t output_index = OOP_BIND_TAIL_REQUEST_COUNT * OOP_BIND_TAIL_FIELDS;

		reset_movement_state(zero_source);
		state.board.stat_count = 0;
		memset(&template_stat, 0, sizeof(template_stat));
		template_stat.data = zero_source;
		template_stat.data_len = 0;
		zoo_stat_add(&state, 15, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
		zero_data = state.board.stats[1].data;
		template_stat.data = positive_source;
		template_stat.data_len = 1;
		zoo_stat_add(&state, 16, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
		positive_data = state.board.stats[2].data;
		oop_bind_tail_outputs[output_index] = 0;
		oop_bind_tail_outputs[output_index + 1] = zero_data != NULL;
		oop_bind_tail_outputs[output_index + 2] = zero_data == positive_data;
		oop_bind_tail_outputs[output_index + 3] = (state.board.stats[2].data_len == 1 ? 1 : 0)
			| (positive_data != NULL ? 2 : 0)
			| (state.board.stats[2].data_len == 1 && positive_data != NULL && positive_data[0] == 'Q' ? 4 : 0);
	}
	return 0;
}

int32_t oop_bind_alias_reuse_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_alias_reuse_outputs;
}

int32_t oop_bind_order_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_order_outputs;
}

int32_t oop_bind_tail_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_tail_outputs;
}

int32_t run_oop_bind_alias_reuse_capture_checks(void) {
	static char bind_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	static char replacement_source[] = "XXXXXXXXXXXX\r#CYCLE 7\r#END\r";
	zoo_stat template_stat;
	int16_t position = 0;
	uint32_t source_offset, target_offset;
	char *source_data, *target_data;
	int16_t *out = oop_bind_alias_reuse_outputs;
	int stat_id, byte_index;

	if (sizeof(bind_source) - 1 > OOP_BIND_ALIAS_REUSE_DATA_BYTES
		|| sizeof(target_source) - 1 > OOP_BIND_ALIAS_REUSE_DATA_BYTES
		|| sizeof(replacement_source) - 1 > OOP_BIND_ALIAS_REUSE_DATA_BYTES) return 1;
	reset_movement_state(bind_source);
	state.board.stat_count = 3;
	state.board.tiles[10][10].color = 0;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].color = 0;
	state.board.tiles[12][10].element = ZOO_E_OBJECT;
	state.board.tiles[12][10].color = 0;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(bind_source) - 1), &source_offset);
	if (state.board.stats[1].data == NULL) return 2;
	source_data = state.board.stats[1].data;
	memcpy(source_data, bind_source, sizeof(bind_source) - 1);
	state.board.stats[1].data_len = (int16_t) (sizeof(bind_source) - 1);
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = source_offset;
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = zoo_board_data_heap_alloc(&state.board,
		(uint32_t) (sizeof(target_source) - 1), &target_offset);
	if (state.board.stats[2].data == NULL) return 3;
	target_data = state.board.stats[2].data;
	memcpy(target_data, target_source, sizeof(target_source) - 1);
	state.board.stats[2].data_len = (int16_t) (sizeof(target_source) - 1);
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = target_offset;
	state.board.stats[3].x = 12;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = source_data;
	state.board.stats[3].data_len = state.board.stats[1].data_len;
	state.board.stats[3].data_in_heap = true;
	state.board.stats[3].data_heap_offset = source_offset;

	zoo_oop_execute(&state, 1, &position, "Bind aliased source before AddStat");
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = replacement_source;
	template_stat.data_len = (int16_t) (sizeof(replacement_source) - 1);
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	position = 13;
	zoo_oop_execute(&state, 3, &position, "Bind follower after AddStat reuse");

	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 4; stat_id++) {
		const zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->step_x;
		*out++ = stat->step_y;
		*out++ = stat->cycle;
		*out++ = stat->p1;
		*out++ = stat->p2;
		*out++ = stat->p3;
		*out++ = stat->follower;
		*out++ = stat->leader;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
	}
	*out++ = state.board.stats[1].data == target_data ? 1 : 0;
	*out++ = state.board.stats[1].data == state.board.stats[2].data ? 1 : 0;
	*out++ = state.board.stats[3].data == source_data ? 1 : 0;
	*out++ = state.board.stats[4].data == source_data ? 1 : 0;
	*out++ = state.board.stats[3].data == state.board.stats[4].data ? 1 : 0;
	*out++ = state.board.tiles[13][10].element;
	*out++ = state.board.tiles[13][10].color;
	for (stat_id = 1; stat_id <= 4; stat_id++) {
		const zoo_stat *stat = &state.board.stats[stat_id];
		if (stat->data_len < 0 || stat->data_len > OOP_BIND_ALIAS_REUSE_DATA_BYTES) return 4;
		for (byte_index = 0; byte_index < OOP_BIND_ALIAS_REUSE_DATA_BYTES; byte_index++) {
			*out++ = byte_index < stat->data_len && stat->data != NULL
				? (uint8_t) stat->data[byte_index] : -1;
		}
	}
	if (out != oop_bind_alias_reuse_outputs + OOP_BIND_ALIAS_REUSE_STRIDE) return 5;
	return 0;
}

static int init_stat_remove_script(int16_t stat_id, const char *data, uint32_t length) {
	zoo_stat *stat = &state.board.stats[stat_id];
	uint32_t offset = 0;
	char *copy = zoo_board_data_heap_alloc(&state.board, length, &offset);
	if (copy == NULL) return 0;
	memcpy(copy, data, length);
	stat->data = copy;
	stat->data_len = (int16_t) length;
	stat->data_in_heap = true;
	stat->data_heap_offset = offset;
	return 1;
}

static void capture_stat_remove_record(int16_t **out, const zoo_stat *stat) {
	*(*out)++ = stat->x;
	*(*out)++ = stat->y;
	*(*out)++ = stat->step_x;
	*(*out)++ = stat->step_y;
	*(*out)++ = stat->cycle;
	*(*out)++ = stat->follower;
	*(*out)++ = stat->leader;
	*(*out)++ = stat->data_pos;
	*(*out)++ = stat->data_len;
	*(*out)++ = stat->data != NULL ? 1 : 0;
}

int32_t run_oop_stat_remove_alias_checks(void) {
	static const char data_a[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZA";
	static const char data_b[] = "B-DATA!!";
	static const char data_c[] = "C-DATA!!!";
	static const char replacement[] = "0123456789ABCDEFGHIJKLMNOPQ";
	zoo_stat template_stat;
	char *alias_data;
	int16_t *out = oop_stat_remove_outputs;
	int stat_id, byte_index;

	reset_movement_state("X");
	state.board.stat_count = 4;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat) * 4);
	for (stat_id = 1; stat_id <= 4; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		stat->x = (uint8_t) (9 + stat_id);
		stat->y = 10;
		stat->cycle = (int16_t) (stat_id * 3);
		stat->step_x = (int16_t) (stat_id - 2);
		stat->step_y = (int16_t) (2 - stat_id);
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = (uint8_t) (0x70 + stat_id);
		state.board.tiles[stat->x][10].element = ZOO_E_OBJECT;
		state.board.tiles[stat->x][10].color = (uint8_t) (0x2A + stat_id);
	}
	if (!init_stat_remove_script(1, data_a, sizeof(data_a) - 1)
		|| !init_stat_remove_script(3, data_b, sizeof(data_b) - 1)
		|| !init_stat_remove_script(4, data_c, sizeof(data_c) - 1)) return 1;
	alias_data = state.board.stats[1].data;
	state.board.stats[1].data_pos = 5;
	state.board.stats[2].data = alias_data;
	state.board.stats[2].data_len = state.board.stats[1].data_len;
	state.board.stats[2].data_pos = 2;
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = state.board.stats[1].data_heap_offset;
	state.board.stats[1].follower = 4;
	state.board.stats[1].leader = 2;
	state.board.stats[2].follower = 4;
	state.board.stats[2].leader = 3;
	state.board.stats[3].follower = 2;
	state.board.stats[3].leader = 1;
	state.board.stats[4].follower = 0;
	state.board.stats[4].leader = 4;
	state.current_stat_tick = 4;
	state.board.tiles[14][10].element = ZOO_E_EMPTY;
	state.board.tiles[14][10].color = 0x70;

	zoo_stat_remove(&state, 1);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.stats[1].data == alias_data ? 1 : 0;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[1].data != NULL ? (uint8_t) state.board.stats[1].data[0] : -1;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	for (stat_id = 1; stat_id <= state.board.stat_count; stat_id++) {
		capture_stat_remove_record(&out, &state.board.stats[stat_id]);
	}

	zoo_stat_remove(&state, 1);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	for (stat_id = 1; stat_id <= state.board.stat_count; stat_id++) {
		capture_stat_remove_record(&out, &state.board.stats[stat_id]);
	}

	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = (char *) replacement;
	template_stat.data_len = (int16_t) (sizeof(replacement) - 1);
	zoo_stat_add(&state, 14, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.stats[3].data == alias_data ? 1 : 0;
	*out++ = state.board.stats[3].data_len;
	*out++ = state.board.tiles[14][10].element;
	*out++ = state.board.tiles[14][10].color;
	for (byte_index = 0; byte_index < (int) sizeof(replacement) - 1; byte_index++) {
		*out++ = state.board.stats[3].data != NULL
			? (uint8_t) state.board.stats[3].data[byte_index] : -1;
	}
	if (out != oop_stat_remove_outputs + OOP_STAT_REMOVE_OUTPUT_FIELDS) return 2;
	return 0;
}

int32_t oop_stat_remove_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_stat_remove_outputs;
}

static int initialize_oop_bind_remove_state(char **target_data) {
	static const char source_script[] = "#BIND TARGET\r#END\r";
	static const char recipient_script[] = "@TARGET\r#CYCLE 9\r#END\r";
	zoo_stat *source;
	zoo_stat *recipient;
	char *source_data;
	char *recipient_data;

	reset_movement_state("X");
	state.board.stat_count = 2;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat) * 2);
	source = &state.board.stats[1];
	recipient = &state.board.stats[2];
	source->x = 10;
	source->y = 10;
	source->cycle = 4;
	source->follower = 2;
	source->leader = 0;
	source->under.element = ZOO_E_WATER;
	source->under.color = 0x1E;
	recipient->x = 11;
	recipient->y = 10;
	recipient->cycle = 5;
	recipient->follower = 1;
	recipient->leader = 1;
	recipient->under.element = ZOO_E_EMPTY;
	recipient->under.color = 0x73;
	source_data = (char *) malloc(sizeof(source_script) - 1);
	recipient_data = (char *) malloc(sizeof(recipient_script) - 1);
	if (source_data == NULL || recipient_data == NULL) {
		free(source_data);
		free(recipient_data);
		return 0;
	}
	memcpy(source_data, source_script, sizeof(source_script) - 1);
	memcpy(recipient_data, recipient_script, sizeof(recipient_script) - 1);
	source->data = source_data;
	source->data_len = (int16_t) (sizeof(source_script) - 1);
	recipient->data = recipient_data;
	recipient->data_len = (int16_t) (sizeof(recipient_script) - 1);
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[10][10].color = 0x2A;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].color = 0x2B;
	state.current_stat_tick = 2;
	*target_data = recipient_data;
	return 1;
}

static void capture_bind_remove_survivor(int16_t **out, int16_t removed_x,
		const char *target_data) {
	const zoo_stat *survivor = &state.board.stats[1];
	int byte_index;
	*(*out)++ = state.board.stat_count;
	*(*out)++ = state.current_stat_tick;
	*(*out)++ = state.board.tiles[removed_x][10].element;
	*(*out)++ = state.board.tiles[removed_x][10].color;
	*(*out)++ = survivor->x;
	*(*out)++ = survivor->y;
	*(*out)++ = survivor->step_x;
	*(*out)++ = survivor->step_y;
	*(*out)++ = survivor->cycle;
	*(*out)++ = survivor->follower;
	*(*out)++ = survivor->leader;
	*(*out)++ = survivor->under.element;
	*(*out)++ = survivor->under.color;
	*(*out)++ = survivor->data_pos;
	*(*out)++ = survivor->data_len;
	*(*out)++ = survivor->data != NULL ? 1 : 0;
	*(*out)++ = survivor->data == target_data ? 1 : 0;
	for (byte_index = 0; byte_index < OOP_BIND_REMOVE_SCRIPT_BYTES; byte_index++) {
		*(*out)++ = survivor->data != NULL && byte_index < survivor->data_len
			? (uint8_t) survivor->data[byte_index] : -1;
	}
}

int32_t run_oop_bind_fit_checks(void) {
	char block_small[24];
	char guard_one[12];
	char block_large[48];
	char guard_two[16];
	char replacement_large[40];
	char replacement_small[20];
	zoo_stat template_stat;
	uint32_t small_offset, guard_one_offset, large_offset, guard_two_offset;
	int16_t *out = oop_bind_fit_outputs;
	int stat_id;

	reset_movement_state("");
	zoo_world_create(&state);
	zoo_board_create(&state);
	memset(block_small, 'A', sizeof(block_small));
	memset(guard_one, 'G', sizeof(guard_one));
	memset(block_large, 'B', sizeof(block_large));
	memset(guard_two, 'H', sizeof(guard_two));
	memset(replacement_large, 'L', sizeof(replacement_large));
	memset(replacement_small, 'S', sizeof(replacement_small));
	state.board.tiles[10][10].color = 0x12;
	state.board.tiles[11][10].color = 0x23;
	state.board.tiles[12][10].color = 0x34;
	state.board.tiles[13][10].color = 0x45;
	state.board.tiles[20][10].color = 0x56;
	state.board.tiles[21][10].color = 0x67;
	memset(&template_stat, 0, sizeof(template_stat));

	template_stat.data = block_small;
	template_stat.data_len = (int16_t) sizeof(block_small);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[1].data_in_heap) return 20;
	small_offset = state.board.stats[1].data_heap_offset;
	template_stat.data = guard_one;
	template_stat.data_len = (int16_t) sizeof(guard_one);
	zoo_stat_add(&state, 11, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[2].data_in_heap) return 21;
	guard_one_offset = state.board.stats[2].data_heap_offset;
	template_stat.data = block_large;
	template_stat.data_len = (int16_t) sizeof(block_large);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[3].data_in_heap) return 22;
	large_offset = state.board.stats[3].data_heap_offset;
	template_stat.data = guard_two;
	template_stat.data_len = (int16_t) sizeof(guard_two);
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[4].data_in_heap) return 23;
	guard_two_offset = state.board.stats[4].data_heap_offset;
	if (state.board.stat_count != 4) return 24;

	/* Keep the two live guard allocations between the released blocks. */
	zoo_stat_remove(&state, 1);
	zoo_stat_remove(&state, 2);
	if (state.board.stat_count != 2) return 25;
	template_stat.data = replacement_large;
	template_stat.data_len = (int16_t) sizeof(replacement_large);
	zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	template_stat.data = replacement_small;
	template_stat.data_len = (int16_t) sizeof(replacement_small);
	zoo_stat_add(&state, 21, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 4) return 26;

	memset(oop_bind_fit_outputs, 0, sizeof(oop_bind_fit_outputs));
	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 4; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->cycle;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.board.tiles[20][10].element;
	*out++ = state.board.tiles[20][10].color;
	*out++ = state.board.tiles[21][10].element;
	*out++ = state.board.tiles[21][10].color;
	*out++ = state.board.stats[3].data == state.board.data_heap + large_offset;
	*out++ = state.board.stats[3].data == state.board.data_heap + small_offset;
	*out++ = state.board.stats[4].data == state.board.data_heap + small_offset;
	*out++ = state.board.stats[4].data == state.board.data_heap + large_offset;
	*out++ = state.board.stats[3].data == state.board.stats[4].data;
	*out++ = state.board.stats[3].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[4].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[4].data == state.board.data_heap + guard_two_offset;
	*out++ = state.board.stats[1].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[2].data == state.board.data_heap + guard_two_offset;
	*out++ = (uint8_t) state.board.stats[3].data[0];
	*out++ = (uint8_t) state.board.stats[4].data[0];
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = (uint8_t) state.board.stats[2].data[0];
	if (out != oop_bind_fit_outputs + OOP_BIND_FIT_FIELDS) return 27;
	return 0;
}

int32_t oop_bind_fit_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_fit_outputs;
}

int32_t run_oop_bind_reverse_fit_checks(void) {
	char block_small[24];
	char guard_one[12];
	char block_large[48];
	char guard_two[16];
	char replacement_small[20];
	char replacement_large[40];
	zoo_stat template_stat;
	uint32_t small_offset, guard_one_offset, large_offset, guard_two_offset;
	int16_t *out = oop_bind_reverse_fit_outputs;
	int stat_id;

	reset_movement_state("");
	zoo_world_create(&state);
	zoo_board_create(&state);
	memset(block_small, 'A', sizeof(block_small));
	memset(guard_one, 'G', sizeof(guard_one));
	memset(block_large, 'B', sizeof(block_large));
	memset(guard_two, 'H', sizeof(guard_two));
	memset(replacement_small, 'S', sizeof(replacement_small));
	memset(replacement_large, 'L', sizeof(replacement_large));
	state.board.tiles[10][10].color = 0x12;
	state.board.tiles[11][10].color = 0x23;
	state.board.tiles[12][10].color = 0x34;
	state.board.tiles[13][10].color = 0x45;
	state.board.tiles[20][10].color = 0x56;
	state.board.tiles[21][10].color = 0x67;
	memset(&template_stat, 0, sizeof(template_stat));

	template_stat.data = block_small;
	template_stat.data_len = (int16_t) sizeof(block_small);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[1].data_in_heap) return 20;
	small_offset = state.board.stats[1].data_heap_offset;
	template_stat.data = guard_one;
	template_stat.data_len = (int16_t) sizeof(guard_one);
	zoo_stat_add(&state, 11, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[2].data_in_heap) return 21;
	guard_one_offset = state.board.stats[2].data_heap_offset;
	template_stat.data = block_large;
	template_stat.data_len = (int16_t) sizeof(block_large);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[3].data_in_heap) return 22;
	large_offset = state.board.stats[3].data_heap_offset;
	template_stat.data = guard_two;
	template_stat.data_len = (int16_t) sizeof(guard_two);
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (!state.board.stats[4].data_in_heap) return 23;
	guard_two_offset = state.board.stats[4].data_heap_offset;
	if (state.board.stat_count != 4) return 24;

	/* Reverse release order, then request 20 bytes first. The lower-address
	 * block must win although it was the last block freed. */
	zoo_stat_remove(&state, 3);
	zoo_stat_remove(&state, 1);
	if (state.board.stat_count != 2) return 25;
	template_stat.data = replacement_small;
	template_stat.data_len = (int16_t) sizeof(replacement_small);
	zoo_stat_add(&state, 21, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	template_stat.data = replacement_large;
	template_stat.data_len = (int16_t) sizeof(replacement_large);
	zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 4) return 26;

	memset(oop_bind_reverse_fit_outputs, 0, sizeof(oop_bind_reverse_fit_outputs));
	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 4; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->cycle;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.board.tiles[20][10].element;
	*out++ = state.board.tiles[20][10].color;
	*out++ = state.board.tiles[21][10].element;
	*out++ = state.board.tiles[21][10].color;
	/* Capture the large request's reuse first, then the small request. */
	*out++ = state.board.stats[4].data == state.board.data_heap + large_offset;
	*out++ = state.board.stats[4].data == state.board.data_heap + small_offset;
	*out++ = state.board.stats[3].data == state.board.data_heap + small_offset;
	*out++ = state.board.stats[3].data == state.board.data_heap + large_offset;
	*out++ = state.board.stats[3].data == state.board.stats[4].data;
	*out++ = state.board.stats[4].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[3].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[3].data == state.board.data_heap + guard_two_offset;
	*out++ = state.board.stats[1].data == state.board.data_heap + guard_one_offset;
	*out++ = state.board.stats[2].data == state.board.data_heap + guard_two_offset;
	*out++ = (uint8_t) state.board.stats[4].data[0];
	*out++ = (uint8_t) state.board.stats[3].data[0];
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = (uint8_t) state.board.stats[2].data[0];
	if (out != oop_bind_reverse_fit_outputs + OOP_BIND_FIT_FIELDS) return 27;
	return 0;
}

int32_t oop_bind_reverse_fit_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_reverse_fit_outputs;
}

int32_t run_oop_stat_adjacent_free_checks(void) {
	char block_small[32];
	char block_large[48];
	char keeper_script[16];
	char replacement[64];
	char *data_small;
	char *data_large;
	char *data_keeper;
	zoo_stat template_stat;
	int16_t count_after_remove;
	int16_t *out = oop_stat_adjacent_free_outputs;

	reset_movement_state("");
	zoo_world_create(&state);
	zoo_board_create(&state);
	memset(block_small, 'A', sizeof(block_small));
	memset(block_large, 'B', sizeof(block_large));
	memset(keeper_script, 'K', sizeof(keeper_script));
	memset(replacement, 'R', sizeof(replacement));
	state.board.tiles[10][10].color = 0x12;
	state.board.tiles[11][10].color = 0x23;
	state.board.tiles[12][10].color = 0x34;
	state.board.tiles[20][10].color = 0x67;
	memset(&template_stat, 0, sizeof(template_stat));

	template_stat.data = block_small;
	template_stat.data_len = (int16_t) sizeof(block_small);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[1].data == NULL || !state.board.stats[1].data_in_heap) return 1;
	data_small = state.board.stats[1].data;
	template_stat.data = block_large;
	template_stat.data_len = (int16_t) sizeof(block_large);
	zoo_stat_add(&state, 11, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[2].data == NULL || !state.board.stats[2].data_in_heap) return 2;
	data_large = state.board.stats[2].data;
	template_stat.data = keeper_script;
	template_stat.data_len = (int16_t) sizeof(keeper_script);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[3].data == NULL || !state.board.stats[3].data_in_heap) return 3;
	data_keeper = state.board.stats[3].data;
	if (state.board.stat_count != 3) return 4;

	zoo_stat_remove(&state, 1);
	zoo_stat_remove(&state, 1);
	count_after_remove = state.board.stat_count;
	if (count_after_remove != 1 || state.board.stats[1].data != data_keeper) return 5;

	template_stat.data = replacement;
	template_stat.data_len = (int16_t) sizeof(replacement);
	zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 2 || state.board.stats[2].data == NULL
		|| memcmp(state.board.stats[2].data, replacement, sizeof(replacement)) != 0) return 6;

	*out++ = count_after_remove;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data != NULL ? (uint8_t) state.board.stats[1].data[0] : -1;
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[11][10].element;
	*out++ = state.board.tiles[11][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].cycle;
	*out++ = state.board.stats[2].data_len;
	*out++ = state.board.stats[2].under.element;
	*out++ = state.board.stats[2].under.color;
	*out++ = state.board.stats[2].data == data_small;
	*out++ = state.board.stats[2].data == data_large;
	*out++ = state.board.stats[2].data == data_keeper;
	*out++ = (uint8_t) state.board.stats[2].data[0];
	*out++ = (uint8_t) state.board.stats[2].data[sizeof(replacement) - 1];
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = state.board.tiles[20][10].element;
	*out++ = state.board.tiles[20][10].color;
	*out++ = state.board.stats[2].data_pos;
	*out++ = state.board.stats[1].data == data_keeper;
	if (out != oop_stat_adjacent_free_outputs + OOP_STAT_ADJACENT_FREE_FIELDS) return 7;
	return 0;
}

int32_t oop_stat_adjacent_free_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_stat_adjacent_free_outputs;
}

int32_t run_oop_bind_repeat_checks(void) {
	static const char source_script[] = "#BIND TARGET1\r#END\r";
	static const char guard_script[] = "@GUARD\r#END\r";
	static const char target_one_script[] = "@TARGET1\r#BIND TARGET2\r#CYCLE 9\r#END\r";
	static const char target_two_script[] = "@TARGET2\r#CYCLE 7\r#END\r";
	char replacement[37];
	zoo_stat template_stat;
	char *source_data;
	char *target_one_data;
	char *target_two_data;
	int16_t position = 0;
	int16_t *out = oop_bind_repeat_outputs;
	int stat_id;
	int byte_index;
	static const int16_t tile_x[6] = { 10, 11, 12, 13, 14, 20 };
	static const int16_t tile_y[6] = { 10, 10, 10, 10, 10, 10 };

	if (sizeof(source_script) - 1 != 19 || sizeof(guard_script) - 1 != 12
		|| sizeof(target_one_script) - 1 != 37 || sizeof(target_two_script) - 1 != 23) return 1;
	reset_movement_state("");
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.board.tiles[10][10].color = 0x12;
	state.board.tiles[11][10].color = 0x23;
	state.board.tiles[12][10].color = 0x34;
	state.board.tiles[13][10].color = 0x45;
	state.board.tiles[14][10].color = 0x56;
	state.board.tiles[20][10].color = 0x67;
	memset(&template_stat, 0, sizeof(template_stat));

	template_stat.data = (char *) source_script;
	template_stat.data_len = (int16_t) (sizeof(source_script) - 1);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 1 || state.board.stats[1].data == NULL) return 2;
	source_data = state.board.stats[1].data;
	template_stat.data = (char *) guard_script;
	template_stat.data_len = (int16_t) (sizeof(guard_script) - 1);
	zoo_stat_add(&state, 11, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	template_stat.data = (char *) target_one_script;
	template_stat.data_len = (int16_t) (sizeof(target_one_script) - 1);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 3 || state.board.stats[3].data == NULL) return 3;
	target_one_data = state.board.stats[3].data;
	template_stat.data = (char *) target_two_script;
	template_stat.data_len = (int16_t) (sizeof(target_two_script) - 1);
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 4 || state.board.stats[4].data == NULL) return 4;
	target_two_data = state.board.stats[4].data;

	/* Model the Pascal probe's fifth stat as a second live owner of target one. */
	state.board.stat_count = 5;
	state.board.stats[5] = state.board.stats[3];
	state.board.stats[5].x = 14;
	state.board.stats[5].y = 10;
	state.board.stats[5].under = state.board.tiles[14][10];
	state.board.stats[5].data_pos = 0;
	state.board.tiles[14][10].element = ZOO_E_OBJECT;
	state.board.tiles[14][10].color = 0x0F;

	zoo_oop_execute(&state, 1, &position, "Two repeated target changes");
	*out++ = state.board.stat_count;
	*out++ = position;
	for (stat_id = 1; stat_id <= 4; stat_id++) *out++ = state.board.stats[stat_id].cycle;
	for (stat_id = 1; stat_id <= 5; stat_id++) *out++ = state.board.stats[stat_id].data_len;
	*out++ = state.board.stats[1].data == target_two_data;
	*out++ = state.board.stats[1].data == target_one_data;
	*out++ = state.board.stats[3].data == target_one_data;
	*out++ = state.board.stats[5].data == target_one_data;
	*out++ = state.board.stats[3].data == state.board.stats[5].data;
	*out++ = state.board.stats[4].data == target_two_data;
	for (stat_id = 1; stat_id <= 5; stat_id++) {
		if (state.board.stats[stat_id].data == NULL || state.board.stats[stat_id].data_len <= 0) return 5;
		*out++ = (uint8_t) state.board.stats[stat_id].data[0];
	}
	if (out != oop_bind_repeat_outputs + OOP_BIND_REPEAT_PRE_FIELDS) return 6;
	if (state.board.stats[1].data != target_two_data || state.board.stats[1].cycle != 7
		|| state.board.stats[3].data != target_one_data || state.board.stats[5].data != target_one_data) return 7;

	memset(replacement, 'R', sizeof(replacement));
	template_stat.data = replacement;
	template_stat.data_len = (int16_t) sizeof(replacement);
	zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stat_count != 6 || state.board.stats[6].data == NULL) return 8;

	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= OOP_BIND_REPEAT_STAT_COUNT; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->cycle;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
		*out++ = stat->follower;
		*out++ = stat->leader;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
	}
	for (stat_id = 0; stat_id < 6; stat_id++) {
		*out++ = state.board.tiles[tile_x[stat_id]][tile_y[stat_id]].element;
		*out++ = state.board.tiles[tile_x[stat_id]][tile_y[stat_id]].color;
	}
	*out++ = state.board.stats[1].data == target_two_data;
	*out++ = state.board.stats[1].data == target_one_data;
	*out++ = state.board.stats[3].data == target_one_data;
	*out++ = state.board.stats[5].data == target_one_data;
	*out++ = state.board.stats[6].data == target_one_data;
	*out++ = state.board.stats[3].data == state.board.stats[5].data;
	*out++ = state.board.stats[5].data == state.board.stats[6].data;
	*out++ = state.board.stats[1].data == state.board.stats[4].data;
	*out++ = state.board.stats[6].data == target_two_data;
	*out++ = state.board.stats[6].data == source_data;
	*out++ = state.board.stats[3].data == state.board.stats[6].data;
	for (stat_id = 1; stat_id <= OOP_BIND_REPEAT_STAT_COUNT; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		if (stat->data == NULL || stat->data_len < 0) return 9;
		for (byte_index = 0; byte_index < stat->data_len; byte_index++) {
			*out++ = (uint8_t) stat->data[byte_index];
		}
	}
	if (out != oop_bind_repeat_outputs + OOP_BIND_REPEAT_FIELDS) return 10;
	return 0;
}

int32_t oop_bind_repeat_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_repeat_outputs;
}

int32_t run_oop_bind_remove_checks(void) {
	static const int16_t removed_x[OOP_BIND_REMOVE_SCENARIO_COUNT] = { 10, 11 };
	int16_t *out = oop_bind_remove_outputs;
	int scenario;
	for (scenario = 0; scenario < OOP_BIND_REMOVE_SCENARIO_COUNT; scenario++) {
		char *target_data = NULL;
		int16_t position = 0;
		if (!initialize_oop_bind_remove_state(&target_data)) return 1 + scenario;
		zoo_oop_execute(&state, 1, &position, "Bind/remove recipient lifetime");
		if (state.board.stats[1].data != target_data
			|| state.board.stats[2].data != target_data
			|| state.board.stats[1].cycle != 9) return 3 + scenario;
		if (scenario == 0) {
			zoo_stat_remove(&state, 1);
		} else {
			zoo_stat_remove(&state, 2);
		}
		if (state.board.stat_count != 1 || state.board.stats[1].data != target_data) return 5 + scenario;
		position = 0;
		zoo_oop_execute(&state, 1, &position, "Bound script after stat removal");
		if (state.board.stats[1].data != target_data || state.board.stats[1].cycle != 9) return 7 + scenario;
		capture_bind_remove_survivor(&out, removed_x[scenario], target_data);
		zoo_stat_remove(&state, 1);
		if (state.board.stat_count != 0) return 9 + scenario;
	}
	if (out != oop_bind_remove_outputs + OOP_BIND_REMOVE_SCENARIO_COUNT * OOP_BIND_REMOVE_FIELDS) return 11;
	return 0;
}

int32_t oop_bind_remove_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_remove_outputs;
}

static int setup_bind_zero_remove_state(char **zero_data, char **positive_data) {
	static char zero_source[] = "X";
	static char positive_source[] = "Q";
	zoo_stat template_stat;

	if (state.board.data_heap != NULL) zoo_board_data_heap_reset(&state.board);
	reset_movement_state("");
	state.board.stat_count = 0;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[10][10].color = 0x07;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x07;
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = zero_source;
	template_stat.data_len = 0;
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	*zero_data = state.board.stats[1].data;
	template_stat.data = positive_source;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 11, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	*positive_data = state.board.stats[2].data;
	state.current_stat_tick = 2;
	return state.board.stat_count == 2 && *zero_data != NULL && *positive_data != NULL ? 0 : 1;
}

int32_t run_oop_bind_zero_remove_checks(void) {
	static char replacement_r[] = "R";
	static char replacement_s[] = "S";
	zoo_stat template_stat;
	char *zero_data;
	char *positive_data;
	char *replacement_r_data;
	int16_t *out = oop_bind_zero_remove_outputs;

	memset(oop_bind_zero_remove_outputs, 0, sizeof(oop_bind_zero_remove_outputs));
	if (setup_bind_zero_remove_state(&zero_data, &positive_data) != 0) return 1;
	*out++ = 1;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[2].data_len;
	*out++ = zero_data != NULL;
	*out++ = zero_data == positive_data;
	*out++ = (uint8_t) positive_data[0];
	zoo_stat_remove(&state, 1);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data == zero_data;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = replacement_r;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[2].data == NULL) return 2;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data == zero_data;
	*out++ = state.board.stats[2].data == zero_data;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = (uint8_t) state.board.stats[2].data[0];

	if (setup_bind_zero_remove_state(&zero_data, &positive_data) != 0) return 3;
	*out++ = 2;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[2].data_len;
	*out++ = zero_data != NULL;
	*out++ = zero_data == positive_data;
	*out++ = (uint8_t) positive_data[0];
	zoo_stat_remove(&state, 2);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data == zero_data;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = replacement_r;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[2].data == NULL) return 4;
	replacement_r_data = state.board.stats[2].data;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data == zero_data;
	*out++ = replacement_r_data == zero_data;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = (uint8_t) replacement_r_data[0];
	zoo_stat_remove(&state, 1);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.stats[1].data_len;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = replacement_s;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 4, &template_stat);
	if (state.board.stats[2].data == NULL) return 5;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].data == replacement_r_data;
	*out++ = state.board.stats[2].data == zero_data;
	*out++ = (uint8_t) state.board.stats[1].data[0];
	*out++ = (uint8_t) state.board.stats[2].data[0];
	return out == oop_bind_zero_remove_outputs + OOP_BIND_ZERO_REMOVE_OUTPUT_FIELDS ? 0 : 6;
}

int32_t oop_bind_zero_remove_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_zero_remove_outputs;
}

static void capture_stat_move_snapshot(int16_t **out, int16_t snapshot_id) {
	const zoo_stat *stat = &state.board.stats[1];
	int x;
	*(*out)++ = snapshot_id;
	*(*out)++ = stat->x;
	*(*out)++ = stat->y;
	*(*out)++ = stat->step_x;
	*(*out)++ = stat->step_y;
	*(*out)++ = stat->cycle;
	*(*out)++ = stat->follower;
	*(*out)++ = stat->leader;
	*(*out)++ = stat->under.element;
	*(*out)++ = stat->under.color;
	*(*out)++ = stat->data_pos;
	*(*out)++ = stat->data_len;
	*(*out)++ = stat->data != NULL ? 1 : 0;
	*(*out)++ = stat->data != NULL ? (uint8_t) stat->data[0] : -1;
	for (x = 10; x <= 13; x++) {
		*(*out)++ = state.board.tiles[x][10].element;
		*(*out)++ = state.board.tiles[x][10].color;
	}
	*(*out)++ = (int16_t) video_write_count;
}

static int append_stat_move_player_case(int16_t **out, int16_t case_id,
	int16_t old_x, int16_t old_y, int16_t new_x, int16_t new_y,
	bool is_dark, int16_t torch_ticks) {
	static char script[] = "X";
	int index;
	int16_t *cursor = *out;
	reset_movement_state(script);
	zoo_board_create(&state);
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element = ZOO_E_EMPTY;
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color = 0;
	state.board.stat_count = 0;
	/* Pascal BoardCreate starts the player's draw phase at glyph 2. */
	state.player_character = 2;
	memset(&state.board.stats[0], 0, sizeof(zoo_stat));
	state.board.stats[0].x = old_x;
	state.board.stats[0].y = old_y;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x07;
	state.board.tiles[old_x][old_y].element = ZOO_E_PLAYER;
	state.board.tiles[old_x][old_y].color = 0x1F;
	state.board.tiles[new_x][new_y].element = ZOO_E_EMPTY;
	state.board.tiles[new_x][new_y].color = 0x37;
	state.board.info.is_dark = is_dark;
	state.world.info.torch_ticks = torch_ticks;
	video_write_count = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_stat_move(&state, 0, new_x, new_y);
	stat_move_cell_capture_enabled = 0;
	if (stat_move_cell_event_overflow) return 1;
	if (cursor + 17 + stat_move_cell_event_count * 4
		> oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 2;
	*cursor++ = case_id;
	*cursor++ = old_x;
	*cursor++ = old_y;
	*cursor++ = new_x;
	*cursor++ = new_y;
	*cursor++ = state.board.stats[0].x;
	*cursor++ = state.board.stats[0].y;
	*cursor++ = state.board.stats[0].under.element;
	*cursor++ = state.board.stats[0].under.color;
	*cursor++ = state.board.tiles[old_x][old_y].element;
	*cursor++ = state.board.tiles[old_x][old_y].color;
	*cursor++ = state.board.tiles[new_x][new_y].element;
	*cursor++ = state.board.tiles[new_x][new_y].color;
	*cursor++ = state.board.info.is_dark ? 1 : 0;
	*cursor++ = state.world.info.torch_ticks;
	*cursor++ = (int16_t) video_write_count;
	*cursor++ = (int16_t) stat_move_cell_event_count;
	for (index = 0; index < stat_move_cell_event_count; index++) {
		int offset = index * 4;
		*cursor++ = stat_move_cell_events[offset];
		*cursor++ = stat_move_cell_events[offset + 1];
		*cursor++ = stat_move_cell_events[offset + 2];
		*cursor++ = stat_move_cell_events[offset + 3];
	}
	*out = cursor;
	return 0;
}

static int append_stat_move_inactive_case(int16_t **out, int16_t case_id,
	int16_t stat_id, int16_t old_x, int16_t old_y,
	int16_t new_x, int16_t new_y) {
	static char script[] = "X";
	zoo_stat *stat;
	int16_t *cursor = *out;
	int index;
	reset_movement_state(script);
	zoo_board_create(&state);
	state.board.stat_count = 1;
	stat = &state.board.stats[stat_id];
	memset(stat, 0, sizeof(*stat));
	stat->x = old_x;
	stat->y = old_y;
	stat->step_x = -2;
	stat->step_y = 3;
	stat->cycle = 7;
	stat->follower = -1;
	stat->leader = 1;
	stat->under.element = ZOO_E_EMPTY;
	stat->under.color = 0x70;
	stat->data = script;
	stat->data_pos = 1;
	stat->data_len = 1;
	state.board.tiles[old_x][old_y].element = ZOO_E_OBJECT;
	state.board.tiles[old_x][old_y].color = 0x2B;
	state.board.tiles[new_x][new_y].element = ZOO_E_EMPTY;
	state.board.tiles[new_x][new_y].color = 0x34;
	video_write_count = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_stat_move(&state, stat_id, new_x, new_y);
	stat_move_cell_capture_enabled = 0;
	if (stat_move_cell_event_overflow) return 1;
	if (cursor + 26 + stat_move_cell_event_count * 4
		> oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 2;
	*cursor++ = case_id;
	*cursor++ = stat_id;
	*cursor++ = state.board.stat_count;
	*cursor++ = old_x;
	*cursor++ = old_y;
	*cursor++ = new_x;
	*cursor++ = new_y;
	*cursor++ = stat->x;
	*cursor++ = stat->y;
	*cursor++ = stat->step_x;
	*cursor++ = stat->step_y;
	*cursor++ = stat->cycle;
	*cursor++ = stat->follower;
	*cursor++ = stat->leader;
	*cursor++ = stat->under.element;
	*cursor++ = stat->under.color;
	*cursor++ = stat->data_pos;
	*cursor++ = stat->data_len;
	*cursor++ = stat->data != NULL ? 1 : 0;
	*cursor++ = stat->data != NULL ? (uint8_t) stat->data[0] : -1;
	*cursor++ = state.board.tiles[old_x][old_y].element;
	*cursor++ = state.board.tiles[old_x][old_y].color;
	*cursor++ = state.board.tiles[new_x][new_y].element;
	*cursor++ = state.board.tiles[new_x][new_y].color;
	*cursor++ = (int16_t) video_write_count;
	*cursor++ = (int16_t) stat_move_cell_event_count;
	for (index = 0; index < stat_move_cell_event_count; index++) {
		int offset = index * 4;
		*cursor++ = stat_move_cell_events[offset];
		*cursor++ = stat_move_cell_events[offset + 1];
		*cursor++ = stat_move_cell_events[offset + 2];
		*cursor++ = stat_move_cell_events[offset + 3];
	}
	*out = cursor;
	return 0;
}

static int append_stat_remove_inactive_case(int16_t **out, int16_t case_id,
	int16_t stat_id, int16_t tile_x, int16_t tile_y) {
	int16_t *cursor = *out;
	int index;
	reset_movement_state("");
	zoo_board_create(&state);
	state.board.stat_count = 1;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat));
	state.board.stats[1].follower = 3;
	state.board.stats[1].leader = 2;
	memset(&state.board.stats[stat_id], 0, sizeof(zoo_stat));
	state.board.stats[stat_id].x = tile_x;
	state.board.stats[stat_id].y = tile_y;
	state.board.stats[stat_id].step_x = -2;
	state.board.stats[stat_id].step_y = 3;
	state.board.stats[stat_id].cycle = 7;
	state.board.stats[stat_id].follower = 4;
	state.board.stats[stat_id].leader = 5;
	state.board.stats[stat_id].under.element = ZOO_E_EMPTY;
	state.board.stats[stat_id].under.color = 0x70;
	state.board.stats[stat_id].data_pos = 1;
	state.board.stats[stat_id].data_len = 0;
	state.board.stats[stat_id].data = NULL;
	state.board.tiles[tile_x][tile_y].element = ZOO_E_OBJECT;
	state.board.tiles[tile_x][tile_y].color = 0x2B;
	state.current_stat_tick = 4;
	video_write_count = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_stat_remove(&state, stat_id);
	stat_move_cell_capture_enabled = 0;
	if (stat_move_cell_event_overflow) return 1;
	if (cursor + 22 + stat_move_cell_event_count * 4
		> oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 2;
	*cursor++ = case_id;
	*cursor++ = stat_id;
	*cursor++ = state.board.stat_count;
	*cursor++ = state.current_stat_tick;
	*cursor++ = state.board.stats[1].follower;
	*cursor++ = state.board.stats[1].leader;
	*cursor++ = state.board.stats[stat_id].x;
	*cursor++ = state.board.stats[stat_id].y;
	*cursor++ = state.board.stats[stat_id].step_x;
	*cursor++ = state.board.stats[stat_id].step_y;
	*cursor++ = state.board.stats[stat_id].cycle;
	*cursor++ = state.board.stats[stat_id].follower;
	*cursor++ = state.board.stats[stat_id].leader;
	*cursor++ = state.board.stats[stat_id].under.element;
	*cursor++ = state.board.stats[stat_id].under.color;
	*cursor++ = state.board.stats[stat_id].data_pos;
	*cursor++ = state.board.stats[stat_id].data_len;
	*cursor++ = state.board.stats[stat_id].data != NULL ? 1 : 0;
	*cursor++ = state.board.tiles[tile_x][tile_y].element;
	*cursor++ = state.board.tiles[tile_x][tile_y].color;
	*cursor++ = (int16_t) video_write_count;
	*cursor++ = (int16_t) stat_move_cell_event_count;
	for (index = 0; index < stat_move_cell_event_count; index++) {
		int offset = index * 4;
		*cursor++ = stat_move_cell_events[offset];
		*cursor++ = stat_move_cell_events[offset + 1];
		*cursor++ = stat_move_cell_events[offset + 2];
		*cursor++ = stat_move_cell_events[offset + 3];
	}
	*out = cursor;
	return 0;
}

static int append_stat_remove_inactive_reuse_case(int16_t **out, int16_t case_id,
	int16_t stat_id, int16_t tile_x, int16_t tile_y) {
	static char replacement = 'R';
	int16_t *cursor = *out;
	int16_t removed_stat_count, removed_tick, removed_data_len, removed_data_present;
	uint32_t data_offset = 0;
	zoo_stat template;
	char *data;
	int index;

	reset_movement_state("");
	zoo_board_create(&state);
	state.board.stat_count = 1;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat));
	state.board.stats[1].follower = 3;
	state.board.stats[1].leader = 2;
	memset(&state.board.stats[stat_id], 0, sizeof(zoo_stat));
	state.board.stats[stat_id].x = tile_x;
	state.board.stats[stat_id].y = tile_y;
	state.board.stats[stat_id].under.element = ZOO_E_EMPTY;
	state.board.stats[stat_id].under.color = 0x70;
	state.board.stats[stat_id].data_pos = 1;
	state.board.stats[stat_id].data_len = 1;
	data = zoo_board_data_heap_alloc(&state.board, 1, &data_offset);
	if (data == NULL) return 1;
	*data = 'Q';
	state.board.stats[stat_id].data = data;
	state.board.stats[stat_id].data_in_heap = true;
	state.board.stats[stat_id].data_heap_offset = data_offset;
	zoo_board_data_heap_mark_allocated(&state.board, data_offset, 1);
	state.board.tiles[tile_x][tile_y].element = ZOO_E_OBJECT;
	state.board.tiles[tile_x][tile_y].color = 0x2B;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[10][10].color = 0x07;
	state.current_stat_tick = 4;
	video_write_count = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_stat_remove(&state, stat_id);
	removed_stat_count = state.board.stat_count;
	removed_tick = state.current_stat_tick;
	removed_data_len = state.board.stats[stat_id].data_len;
	removed_data_present = state.board.stats[stat_id].data != NULL ? 1 : 0;
	memset(&template, 0, sizeof(template));
	template.data = &replacement;
	template.data_len = 1;
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x2A, 4, &template);
	stat_move_cell_capture_enabled = 0;
	if (state.board.stats[1].data == NULL || stat_move_cell_event_overflow) return 2;
	if (cursor + 17 + stat_move_cell_event_count * 4
		> oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 3;
	*cursor++ = case_id;
	*cursor++ = stat_id;
	*cursor++ = removed_stat_count;
	*cursor++ = removed_tick;
	*cursor++ = removed_data_len;
	*cursor++ = removed_data_present;
	*cursor++ = state.board.stat_count;
	*cursor++ = state.board.stats[1].data_len;
	*cursor++ = state.board.stats[1].data != NULL ? 1 : 0;
	*cursor++ = (uint8_t) state.board.stats[1].data[0];
	*cursor++ = state.board.stats[stat_id].data == state.board.stats[1].data ? 1 : 0;
	*cursor++ = state.board.tiles[tile_x][tile_y].element;
	*cursor++ = state.board.tiles[tile_x][tile_y].color;
	*cursor++ = state.board.tiles[10][10].element;
	*cursor++ = state.board.tiles[10][10].color;
	*cursor++ = (int16_t) video_write_count;
	*cursor++ = (int16_t) stat_move_cell_event_count;
	for (index = 0; index < stat_move_cell_event_count; index++) {
		int offset = index * 4;
		*cursor++ = stat_move_cell_events[offset];
		*cursor++ = stat_move_cell_events[offset + 1];
		*cursor++ = stat_move_cell_events[offset + 2];
		*cursor++ = stat_move_cell_events[offset + 3];
	}
	*out = cursor;
	return 0;
}

static int append_stat_remove_inactive_alias_case(int16_t **out, int16_t case_id,
	int16_t stat_id, int16_t tile_x, int16_t tile_y) {
	static char replacement = 'R';
	int16_t *cursor = *out;
	int16_t removed_stat_count, removed_tick, removed_data_len, removed_data_present;
	int16_t removed_data_byte;
	uint32_t data_offset = 0;
	zoo_stat template;
	char *data;
	int index;

	reset_movement_state("");
	zoo_board_create(&state);
	state.board.stat_count = 1;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat));
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].follower = 3;
	state.board.stats[1].leader = 2;
	memset(&state.board.stats[stat_id], 0, sizeof(zoo_stat));
	state.board.stats[stat_id].x = tile_x;
	state.board.stats[stat_id].y = tile_y;
	state.board.stats[stat_id].under.element = ZOO_E_EMPTY;
	state.board.stats[stat_id].under.color = 0x70;
	state.board.stats[stat_id].data_pos = 1;
	state.board.stats[stat_id].data_len = 1;
	data = zoo_board_data_heap_alloc(&state.board, 1, &data_offset);
	if (data == NULL) return 1;
	*data = 'Q';
	state.board.stats[stat_id].data = data;
	state.board.stats[stat_id].data_in_heap = true;
	state.board.stats[stat_id].data_heap_offset = data_offset;
	state.board.stats[1].data = data;
	state.board.stats[1].data_len = 1;
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = data_offset;
	zoo_board_data_heap_mark_allocated(&state.board, data_offset, 1);
	state.board.tiles[tile_x][tile_y].element = ZOO_E_OBJECT;
	state.board.tiles[tile_x][tile_y].color = 0x2B;
	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[10][10].color = 0x07;
	state.current_stat_tick = 4;
	video_write_count = 0;
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_stat_remove(&state, stat_id);
	removed_stat_count = state.board.stat_count;
	removed_tick = state.current_stat_tick;
	removed_data_len = state.board.stats[stat_id].data_len;
	removed_data_present = state.board.stats[stat_id].data != NULL ? 1 : 0;
	removed_data_byte = (uint8_t) state.board.stats[stat_id].data[0];
	memset(&template, 0, sizeof(template));
	template.data = &replacement;
	template.data_len = 1;
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x2A, 4, &template);
	stat_move_cell_capture_enabled = 0;
	if (state.board.stats[1].data == NULL || stat_move_cell_event_overflow) return 2;
	if (cursor + 18 + stat_move_cell_event_count * 4
		> oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 3;
	*cursor++ = case_id;
	*cursor++ = stat_id;
	*cursor++ = removed_stat_count;
	*cursor++ = removed_tick;
	*cursor++ = removed_data_len;
	*cursor++ = removed_data_present;
	*cursor++ = removed_data_byte;
	*cursor++ = state.board.stat_count;
	*cursor++ = state.board.stats[1].data_len;
	*cursor++ = state.board.stats[1].data != NULL ? 1 : 0;
	*cursor++ = (uint8_t) state.board.stats[1].data[0];
	*cursor++ = state.board.stats[stat_id].data == state.board.stats[1].data ? 1 : 0;
	*cursor++ = state.board.tiles[tile_x][tile_y].element;
	*cursor++ = state.board.tiles[tile_x][tile_y].color;
	*cursor++ = state.board.tiles[10][10].element;
	*cursor++ = state.board.tiles[10][10].color;
	*cursor++ = (int16_t) video_write_count;
	*cursor++ = (int16_t) stat_move_cell_event_count;
	for (index = 0; index < stat_move_cell_event_count; index++) {
		int offset = index * 4;
		*cursor++ = stat_move_cell_events[offset];
		*cursor++ = stat_move_cell_events[offset + 1];
		*cursor++ = stat_move_cell_events[offset + 2];
		*cursor++ = stat_move_cell_events[offset + 3];
	}
	*out = cursor;
	return 0;
}

int32_t run_oop_stat_move_capture_checks(void) {
	static char script[] = "X";
	int16_t *out = oop_stat_move_outputs;
	reset_movement_state(script);
	state.board.stat_count = 1;
	memset(&state.board.stats[1], 0, sizeof(zoo_stat));
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].step_x = -2;
	state.board.stats[1].step_y = 3;
	state.board.stats[1].cycle = 7;
	state.board.stats[1].follower = 2;
	state.board.stats[1].leader = 3;
	state.board.stats[1].under.element = ZOO_E_EMPTY;
	state.board.stats[1].under.color = 0x70;
	state.board.stats[1].data = script;
	state.board.stats[1].data_pos = 1;
	state.board.stats[1].data_len = 1;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[10][10].color = 0x2B;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x34;
	state.board.tiles[12][10].element = ZOO_E_WATER;
	state.board.tiles[12][10].color = 0x1F;
	state.board.tiles[13][10].element = ZOO_E_WATER;
	state.board.tiles[13][10].color = 0x4E;
	state.current_stat_tick = 5;
	video_write_count = 0;

	zoo_stat_move(&state, 1, 11, 10);
	capture_stat_move_snapshot(&out, 1);
	zoo_stat_move(&state, 1, 12, 10);
	capture_stat_move_snapshot(&out, 2);
	zoo_stat_move(&state, 1, 13, 10);
	capture_stat_move_snapshot(&out, 3);
	if (out != oop_stat_move_outputs + OOP_STAT_MOVE_BASE_FIELDS) return 1;
	*out++ = 4;
	if (append_stat_move_player_case(&out, 1, 30, 13, 31, 13, true, 200) != 0) return 2;
	if (append_stat_move_player_case(&out, 2, 1, 1, 60, 25, true, 200) != 0) return 3;
	if (append_stat_move_player_case(&out, 3, 30, 13, 31, 13, false, 0) != 0) return 4;
	if (append_stat_move_player_case(&out, 4, 30, 13, 31, 13, true, 0) != 0) return 13;
	*out++ = -606;
	*out++ = 3;
	if (append_stat_move_inactive_case(&out, 1, 2, 10, 10, 11, 10) != 0) return 6;
	if (append_stat_move_inactive_case(&out, 2, 2, 10, 10, 0, 10) != 0) return 7;
	if (append_stat_move_inactive_case(&out, 3, ZOO_MAX_STAT + 1, 60, 25, 61, 26) != 0) return 8;
	*out++ = -707;
	*out++ = 2;
	if (append_stat_remove_inactive_case(&out, 1, 2, 10, 10) != 0) return 9;
	if (append_stat_remove_inactive_case(&out, 2, ZOO_MAX_STAT + 1, ZOO_BOARD_WIDTH + 1, ZOO_BOARD_HEIGHT + 1) != 0) return 10;
	*out++ = -808;
	*out++ = 1;
	if (append_stat_remove_inactive_reuse_case(&out, 1, ZOO_MAX_STAT + 1,
		ZOO_BOARD_WIDTH + 1, ZOO_BOARD_HEIGHT + 1) != 0) return 11;
	*out++ = -809;
	*out++ = 1;
	if (append_stat_remove_inactive_alias_case(&out, 1, ZOO_MAX_STAT + 1,
		ZOO_BOARD_WIDTH + 1, ZOO_BOARD_HEIGHT + 1) != 0) return 12;
	if (out > oop_stat_move_outputs + OOP_STAT_MOVE_OUTPUT_CAPACITY) return 5;
	oop_stat_move_output_count_value = (int) (out - oop_stat_move_outputs);
	return 0;
}

int32_t oop_stat_move_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_stat_move_outputs;
}

int32_t oop_stat_move_output_count(void) {
	return oop_stat_move_output_count_value;
}

static void setup_stat_board_change_board(int16_t board_id, int16_t player_x,
		int16_t player_y, char *script) {
	zoo_stat template_stat;
	zoo_stat *first;
	zoo_stat *second;

	state.world.info.current_board = board_id;
	zoo_board_create(&state);
	state.board.stats[0].x = player_x;
	state.board.stats[0].y = player_y;
	state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
	state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;

	state.board.tiles[10][10].element = ZOO_E_EMPTY;
	state.board.tiles[10][10].color = 0x34;
	state.board.tiles[11][10].element = ZOO_E_EMPTY;
	state.board.tiles[11][10].color = 0x51;
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = script;
	template_stat.data_len = 7;
	template_stat.cycle = 9;
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x2A, 9, &template_stat);
	first = &state.board.stats[1];
	first->data_pos = 1;
	first->follower = 2;

	state.board.stat_count = 2;
	second = &state.board.stats[2];
	*second = *first;
	second->x = 11;
	second->y = 10;
	second->data_pos = 4;
	second->follower = -1;
	second->leader = 1;
	second->under = state.board.tiles[11][10];
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].color = 0x5B;
}

static int capture_stat_board_change_snapshot(int16_t **out, int16_t checkpoint) {
	int i, stat_id;
	int save_result;
	uint8_t world_bytes[8192];
	size_t world_len;
	zoo_io_handle handle;
	handle = zoo_io_open_file_mem(world_bytes, sizeof(world_bytes), MODE_WRITE);
	save_result = zoo_world_save(&state, &handle);
	if (save_result != 0) return save_result;
	world_len = handle.func_tell(&handle);
	if (world_len > sizeof(world_bytes)) return ZOO_ERROR_NOMEM;
	*(*out)++ = checkpoint;
	*(*out)++ = state.world.info.current_board;
	*(*out)++ = state.board.stat_count;
	*(*out)++ = state.board.stats[0].x;
	*(*out)++ = state.board.stats[0].y;
	*(*out)++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
	*(*out)++ = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	*(*out)++ = state.board.stats[1].data == state.board.stats[2].data;
	for (stat_id = 1; stat_id <= 2; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*(*out)++ = stat->x;
		*(*out)++ = stat->y;
		*(*out)++ = stat->cycle;
		*(*out)++ = stat->follower;
		*(*out)++ = stat->leader;
		*(*out)++ = stat->under.element;
		*(*out)++ = stat->under.color;
		*(*out)++ = stat->data_pos;
		*(*out)++ = stat->data_len;
		*(*out)++ = stat->data != NULL;
		for (i = 0; i < 7; i++) {
			*(*out)++ = stat->data != NULL && stat->data_len >= 7
				? (uint8_t) stat->data[i] : -1;
		}
	}
	*(*out)++ = (int16_t) world_len;
	for (i = 0; i < (int) world_len; i++) *(*out)++ = world_bytes[i];
	return 0;
}

int32_t run_oop_stat_board_change_capture_checks(void) {
	static char board_zero_script[] = "A012345";
	static char board_one_script[] = "B987654";
	int16_t *out = oop_stat_board_change_outputs;
	int result;

	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);
	state.world.board_count = 1;
	state.world.board_data[1] = NULL;
	state.world.board_len[1] = 0;

	setup_stat_board_change_board(0, 2, 3, board_zero_script);
	result = zoo_board_close(&state);
	if (result != 0) return 1;
	setup_stat_board_change_board(1, 4, 5, board_one_script);
	result = zoo_board_close(&state);
	if (result != 0) return 2;
	result = zoo_board_open(&state, 1);
	if (result != 0) return 3;
	state.error_value = 0;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 4;
	result = capture_stat_board_change_snapshot(&out, 1);
	if (result != 0) return 6;
	state.error_value = 0;
	zoo_board_change(&state, 1);
	if (state.error_value != 0) return 5;
	result = capture_stat_board_change_snapshot(&out, 2);
	if (result != 0) return 7;
	if (out > oop_stat_board_change_outputs + OOP_STAT_BOARD_CHANGE_OUTPUT_CAPACITY) return 8;
	oop_stat_board_change_output_count_value = (int) (out - oop_stat_board_change_outputs);
	return 0;
}

int32_t oop_stat_board_change_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_stat_board_change_outputs;
}

int32_t oop_stat_board_change_output_count(void) {
	return oop_stat_board_change_output_count_value;
}

static void capture_board_prepare_snapshot(int16_t **out, int16_t scenario_id,
	bool modified, int16_t x, int16_t y) {
	int event;
	*(*out)++ = scenario_id;
	*(*out)++ = modified ? 1 : 0;
	*(*out)++ = state.board.stat_count;
	*(*out)++ = state.current_stat_tick;
	*(*out)++ = state.board.tiles[x][y].element;
	*(*out)++ = state.board.tiles[x][y].color;
	*(*out)++ = (int16_t) video_write_count;
	if (state.board.stat_count > 0) {
		*(*out)++ = state.board.stats[1].x;
		*(*out)++ = state.board.stats[1].y;
		*(*out)++ = state.board.stats[1].follower;
		*(*out)++ = state.board.stats[1].leader;
	} else {
		*(*out)++ = -1;
		*(*out)++ = -1;
		*(*out)++ = -1;
		*(*out)++ = -1;
	}
	*(*out)++ = (int16_t) oop_board_prepare_cell_event_count;
	for (event = 0; event < oop_board_prepare_cell_event_count; ++event) {
		int offset = event * 4;
		*(*out)++ = oop_board_prepare_cell_events[offset];
		*(*out)++ = oop_board_prepare_cell_events[offset + 1];
		*(*out)++ = oop_board_prepare_cell_events[offset + 2];
		*(*out)++ = oop_board_prepare_cell_events[offset + 3];
	}
}

static void reset_board_prepare_cell_capture(void) {
	oop_board_prepare_cell_capture_enabled = 0;
	oop_board_prepare_cell_event_count = 0;
	oop_board_prepare_cell_event_overflow = 0;
}

int32_t run_oop_board_prepare_capture_checks(void) {
	static const char zero_source[] = "Z";
	static const char positive_source[] = "Q";
	static const char replacement_source[] = "R";
	int16_t *out = oop_board_prepare_outputs;
	bool modified;
	int16_t x, y;
	char *original_data;
	zoo_stat template_stat;

	/* Player/stat 0 is refused, but Pascal still redraws the original tile. */
	reset_movement_state("");
	/* zoo_state_init and Pascal InitElementDefs both start with player glyph 2. */
	state.player_character = 2;
	state.board.stat_count = 0;
	x = 30;
	y = 12;
	state.board.stats[0].x = x;
	state.board.stats[0].y = y;
	state.board.tiles[x][y].element = ZOO_E_PLAYER;
	state.board.tiles[x][y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	video_write_count = 0;
	reset_board_prepare_cell_capture();
	oop_board_prepare_cell_capture_enabled = 1;
	modified = zoo_board_prepare_tile_for_placement(&state, x, y);
	oop_board_prepare_cell_capture_enabled = 0;
	if (oop_board_prepare_cell_event_overflow) return 3;
	capture_board_prepare_snapshot(&out, 1, modified, x, y);

	/* Removing stat 1 restores its under-water tile and updates both links. */
	reset_movement_state("");
	memset(&state.board.stats[1], 0, sizeof(zoo_stat));
	memset(&state.board.stats[2], 0, sizeof(zoo_stat));
	state.board.stat_count = 2;
	state.board.stats[1].x = 20;
	state.board.stats[1].y = 10;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.stats[1].under.element = ZOO_E_WATER;
	state.board.stats[1].under.color = 0x1F;
	state.board.stats[2].x = 22;
	state.board.stats[2].y = 10;
	state.board.stats[2].follower = 1;
	state.board.stats[2].leader = 1;
	state.board.tiles[20][10].element = ZOO_E_OBJECT;
	state.board.tiles[20][10].color = 0x2B;
	state.board.tiles[22][10].element = ZOO_E_OBJECT;
	state.board.tiles[22][10].color = 0x3C;
	state.current_stat_tick = 2;
	video_write_count = 0;
	reset_board_prepare_cell_capture();
	oop_board_prepare_cell_capture_enabled = 1;
	modified = zoo_board_prepare_tile_for_placement(&state, 20, 10);
	oop_board_prepare_cell_capture_enabled = 0;
	if (oop_board_prepare_cell_event_overflow) return 3;
	capture_board_prepare_snapshot(&out, 2, modified, 20, 10);

	/* A non-stat solid is emptied while the Pascal color byte survives. */
	reset_movement_state("");
	state.board.stat_count = 0;
	x = 25;
	y = 10;
	state.board.tiles[x][y].element = ZOO_E_SOLID;
	state.board.tiles[x][y].color = 0x4E;
	video_write_count = 0;
	reset_board_prepare_cell_capture();
	oop_board_prepare_cell_capture_enabled = 1;
	modified = zoo_board_prepare_tile_for_placement(&state, x, y);
	oop_board_prepare_cell_capture_enabled = 0;
	if (oop_board_prepare_cell_event_overflow) return 3;
	capture_board_prepare_snapshot(&out, 3, modified, x, y);

	/* The source-defined PlaceableOnTop water tile remains intact. */
	reset_movement_state("");
	state.board.stat_count = 0;
	x = 26;
	y = 10;
	state.board.tiles[x][y].element = ZOO_E_WATER;
	state.board.tiles[x][y].color = 0x2F;
	video_write_count = 0;
	reset_board_prepare_cell_capture();
	oop_board_prepare_cell_capture_enabled = 1;
	modified = zoo_board_prepare_tile_for_placement(&state, x, y);
	oop_board_prepare_cell_capture_enabled = 0;
	if (oop_board_prepare_cell_event_overflow) return 3;
	capture_board_prepare_snapshot(&out, 4, modified, x, y);

	/* Removing a zero-length alias through the real caller preserves its script allocation. */
	reset_movement_state("");
	state.board.stat_count = 0;
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = (char *) zero_source;
	template_stat.data_len = 0;
	zoo_stat_add(&state, 20, 10, ZOO_E_OBJECT, 0x2B, 4, &template_stat);
	original_data = state.board.stats[1].data;
	template_stat.data = (char *) positive_source;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 21, 10, ZOO_E_OBJECT, 0x3C, 4, &template_stat);
	if (state.board.stat_count != 2 || state.board.stats[1].data_len != 0
		|| state.board.stats[2].data_len != 1 || original_data == NULL
		|| state.board.stats[1].data != original_data
		|| state.board.stats[2].data != original_data) return 2;
	state.current_stat_tick = 2;
	video_write_count = 0;
	reset_board_prepare_cell_capture();
	oop_board_prepare_cell_capture_enabled = 1;
	x = 20;
	y = 10;
	modified = zoo_board_prepare_tile_for_placement(&state, x, y);
	oop_board_prepare_cell_capture_enabled = 0;
	if (oop_board_prepare_cell_event_overflow) return 3;
	*out++ = 5;
	*out++ = modified ? 1 : 0;
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = state.board.tiles[x][y].element;
	*out++ = state.board.tiles[x][y].color;
	*out++ = (int16_t) video_write_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data == original_data ? 1 : 0;
	*out++ = state.board.stats[1].data != NULL ? (uint8_t) state.board.stats[1].data[0] : -1;
	*out++ = (int16_t) oop_board_prepare_cell_event_count;
	{
		int event;
		for (event = 0; event < oop_board_prepare_cell_event_count; ++event) {
			int offset = event * 4;
			*out++ = oop_board_prepare_cell_events[offset];
			*out++ = oop_board_prepare_cell_events[offset + 1];
			*out++ = oop_board_prepare_cell_events[offset + 2];
			*out++ = oop_board_prepare_cell_events[offset + 3];
		}
	}

	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = (char *) replacement_source;
	template_stat.data_len = 1;
	zoo_stat_add(&state, 22, 10, ZOO_E_OBJECT, 0x4D, 4, &template_stat);
	*out++ = state.board.stat_count;
	*out++ = state.current_stat_tick;
	*out++ = (int16_t) video_write_count;
	*out++ = state.board.stats[1].data == original_data ? 1 : 0;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data != NULL ? (uint8_t) state.board.stats[1].data[0] : -1;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].data == original_data ? 1 : 0;
	*out++ = state.board.stats[2].data_len;
	*out++ = state.board.stats[2].data != NULL ? (uint8_t) state.board.stats[2].data[0] : -1;

	if (out != oop_board_prepare_outputs + OOP_BOARD_PREPARE_OUTPUT_FIELDS) return 1;
	return 0;
}

int32_t oop_board_prepare_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_board_prepare_outputs;
}

static int check_oop_bind_text_window_case(uint32_t source_len, int expected_reuse, int16_t *out) {
	static const char bind_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static const char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	static const char window_text[] = "01234567890123456789012345678901234567890123456789";
	uint32_t source_offset, target_offset;
	char *source_data, *target_data, *alias_data;
	int16_t position = 0;

	if (state.object_window.line_count > 0) zoo_window_close(&state.object_window);
	zoo_board_data_heap_reset(&state.board);
	reset_movement_state(bind_source);
	state.board.stat_count = 3;
	source_data = zoo_board_data_heap_alloc(&state.board, source_len, &source_offset);
	if (source_data == NULL || source_len < sizeof(bind_source) - 1) return 1;
	memcpy(source_data, bind_source, sizeof(bind_source) - 1);
	memset(source_data + sizeof(bind_source) - 1, 'X', source_len - (sizeof(bind_source) - 1));
	state.board.stats[1].data = source_data;
	state.board.stats[1].data_len = (int16_t) source_len;
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = source_offset;
	alias_data = source_data;

	target_data = zoo_board_data_heap_alloc(&state.board, sizeof(target_source) - 1, &target_offset);
	if (target_data == NULL) return 2;
	memcpy(target_data, target_source, sizeof(target_source) - 1);
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = target_data;
	state.board.stats[2].data_len = (int16_t) (sizeof(target_source) - 1);
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = target_offset;
	state.board.stats[3].x = 12;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = alias_data;
	state.board.stats[3].data_len = (int16_t) source_len;
	state.board.stats[3].data_in_heap = true;
	state.board.stats[3].data_heap_offset = source_offset;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[12][10].element = ZOO_E_OBJECT;

	zoo_oop_execute(&state, 1, &position, "Bind text-window allocation");
	if (state.board.stats[1].cycle != 9 || state.board.stats[1].data != target_data) return 3;
	memset(&state.object_window, 0, sizeof(state.object_window));
	zoo_window_append_pascal(&state, &state.object_window, window_text);
	if (((uint8_t) alias_data[0] == 50) != expected_reuse) return 4;
	if (expected_reuse) {
		if (alias_data[1] != '0' || alias_data[13] != '2') return 5;
		if (state.object_window.line_count != 1
			|| state.object_window.pascal_heap_line_records == NULL
			|| state.object_window.pascal_heap_line_records[0] != alias_data
			|| strcmp(state.object_window.lines[0], window_text) != 0) return 6;
	} else if (alias_data[0] != '#') {
		return 7;
	}
	*out++ = (int16_t) source_len;
	*out++ = state.object_window.pascal_heap_line_records != NULL
		&& state.object_window.pascal_heap_line_records[0] == alias_data;
	*out++ = (uint8_t) alias_data[0];
	*out++ = (uint8_t) alias_data[1];
	*out++ = (uint8_t) alias_data[2];
	*out++ = (uint8_t) alias_data[13];
	*out++ = state.board.stats[1].cycle;
	zoo_window_close(&state.object_window);
	return 0;
}

int32_t run_oop_bind_text_window_reuse_checks(void) {
	int result;
	memset(oop_bind_text_window_outputs, 0, sizeof(oop_bind_text_window_outputs));
	result = check_oop_bind_text_window_case(50, 0, oop_bind_text_window_outputs);
	if (result != 0) return result;
	result = check_oop_bind_text_window_case(51, 1,
		oop_bind_text_window_outputs + OOP_BIND_TEXT_WINDOW_CASE_FIELDS);
	if (result != 0) return result + 10;
	zoo_board_data_heap_reset(&state.board);
	return 0;
}

int32_t oop_bind_text_window_reuse_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_text_window_outputs;
}

static int check_oop_bind_window_lifetime_case(uint32_t source_len, int16_t *out) {
	static const char bind_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static const char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	static const char *window_text[3] = {
		"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB",
		"CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC",
	};
	uint32_t source_offset, target_offset;
	char *source_data, *target_data, *alias_data, *line_data[3];
	int16_t position = 0;
	int i;

	if (state.object_window.line_count > 0) zoo_window_close(&state.object_window);
	zoo_board_data_heap_reset(&state.board);
	reset_movement_state(bind_source);
	state.board.stat_count = 3;
	memset(&state.object_window, 0, sizeof(state.object_window));
	source_data = zoo_board_data_heap_alloc(&state.board, source_len, &source_offset);
	if (source_data == NULL || source_len < sizeof(bind_source) - 1) return 1;
	memcpy(source_data, bind_source, sizeof(bind_source) - 1);
	memset(source_data + sizeof(bind_source) - 1, 'X', source_len - (sizeof(bind_source) - 1));
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.stats[1].data = source_data;
	state.board.stats[1].data_len = (int16_t) source_len;
	state.board.stats[1].data_in_heap = true;
	state.board.stats[1].data_heap_offset = source_offset;
	alias_data = source_data;

	target_data = zoo_board_data_heap_alloc(&state.board, sizeof(target_source) - 1, &target_offset);
	if (target_data == NULL) return 2;
	memcpy(target_data, target_source, sizeof(target_source) - 1);
	state.board.stats[2].x = 11;
	state.board.stats[2].y = 10;
	state.board.stats[2].data = target_data;
	state.board.stats[2].data_len = (int16_t) (sizeof(target_source) - 1);
	state.board.stats[2].data_in_heap = true;
	state.board.stats[2].data_heap_offset = target_offset;
	state.board.stats[3].x = 12;
	state.board.stats[3].y = 10;
	state.board.stats[3].data = alias_data;
	state.board.stats[3].data_len = (int16_t) source_len;
	state.board.stats[3].data_in_heap = true;
	state.board.stats[3].data_heap_offset = source_offset;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.board.tiles[11][10].element = ZOO_E_OBJECT;
	state.board.tiles[12][10].element = ZOO_E_OBJECT;

	zoo_oop_execute(&state, 1, &position, "Bind window lifetime");
	if (state.board.stats[1].cycle != 9 || state.board.stats[1].data != target_data) return 3;
	for (i = 0; i < 3; i++) zoo_window_append_pascal(&state, &state.object_window, window_text[i]);
	if (state.object_window.line_count != 3 || state.object_window.pascal_heap_line_records == NULL) return 4;
	for (i = 0; i < 3; i++) line_data[i] = state.object_window.pascal_heap_line_records[i];

	*out++ = (int16_t) source_len;
	*out++ = state.board.stats[1].cycle;
	*out++ = state.object_window.line_count;
	for (i = 0; i < 3; i++) {
		*out++ = line_data[i] == alias_data;
		*out++ = (int16_t) strlen(window_text[i]);
		*out++ = (uint8_t) window_text[i][0];
		*out++ = (uint8_t) window_text[i][49];
	}
	*out++ = (uint8_t) alias_data[0];
	*out++ = (uint8_t) alias_data[1];
	*out++ = (uint8_t) alias_data[2];
	*out++ = (uint8_t) alias_data[13];
	*out++ = (uint8_t) alias_data[48];

	zoo_window_close(&state.object_window);
	*out++ = state.object_window.line_count;
	*out++ = (uint8_t) alias_data[0];
	*out++ = (uint8_t) alias_data[1];
	*out++ = (uint8_t) alias_data[2];
	*out++ = (uint8_t) alias_data[13];
	*out++ = (uint8_t) alias_data[48];

	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x0F, 1, &state.board.stats[3]);
	if (state.board.stat_count < 4) return 5;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[4].x;
	*out++ = state.board.stats[4].y;
	*out++ = state.board.stats[4].cycle;
	*out++ = state.board.stats[4].data_pos;
	*out++ = state.board.stats[4].data_len;
	*out++ = state.board.stats[4].under.element;
	*out++ = state.board.stats[4].under.color;
	*out++ = state.board.stats[4].data != NULL;
	*out++ = state.board.stats[4].data == alias_data;
	for (i = 0; i < 3; i++) *out++ = state.board.stats[4].data == line_data[i];
	*out++ = (uint8_t) alias_data[0];
	*out++ = (uint8_t) alias_data[1];
	*out++ = (uint8_t) alias_data[2];
	*out++ = (uint8_t) alias_data[13];
	*out++ = (uint8_t) alias_data[48];
	if (state.board.stats[4].data != NULL) {
		*out++ = (uint8_t) state.board.stats[4].data[0];
		*out++ = (uint8_t) state.board.stats[4].data[1];
		*out++ = (uint8_t) state.board.stats[4].data[12];
		*out++ = (uint8_t) state.board.stats[4].data[47];
	} else {
		*out++ = 0;
		*out++ = 0;
		*out++ = 0;
		*out++ = 0;
	}
	*out++ = state.board.stats[1].cycle;
	return 0;
}

int32_t run_oop_bind_window_lifetime_checks(void) {
	int result;
	memset(oop_bind_window_lifetime_outputs, 0, sizeof(oop_bind_window_lifetime_outputs));
	result = check_oop_bind_window_lifetime_case(50, oop_bind_window_lifetime_outputs);
	if (result != 0) return result;
	result = check_oop_bind_window_lifetime_case(51,
		oop_bind_window_lifetime_outputs + OOP_BIND_WINDOW_LIFETIME_FIELD_COUNT);
	if (result != 0) return result + 10;
	zoo_board_data_heap_reset(&state.board);
	return 0;
}

int32_t oop_bind_window_lifetime_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_window_lifetime_outputs;
}

int32_t oop_bind_world_unload_fixture_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_fixture;
}

int32_t run_oop_bind_world_unload_checks(uint32_t fixture_length) {
	static const char source_script[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static const char target_script[] = "@TARGET\r#CYCLE 9\r#END\r";
	zoo_stat template_stat;
	zoo_io_handle fixture_handle;
	int16_t *out = oop_bind_world_unload_outputs;
	int16_t result;
	int16_t x, y;
	int16_t position = 0;

	if (fixture_length == 0 || fixture_length > sizeof(oop_bind_world_unload_fixture)) return 1;
	memset(oop_bind_world_unload_outputs, 0, sizeof(oop_bind_world_unload_outputs));
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);

	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.follower = -1;
	template_stat.leader = -1;
	template_stat.data = (char *) source_script;
	template_stat.data_len = (int16_t) (sizeof(source_script) - 1);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 5, &template_stat);
	if (state.board.stat_count != 1 || state.board.stats[1].data == NULL) return 2;
	template_stat.data = (char *) target_script;
	template_stat.data_len = (int16_t) (sizeof(target_script) - 1);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0B, 7, &template_stat);
	if (state.board.stat_count != 2 || state.board.stats[2].data == NULL) return 3;
	zoo_oop_execute(&state, 1, &position, "WorldUnload alias setup");
	if (state.board.stats[1].data != state.board.stats[2].data || state.board.stats[1].cycle != 9) return 4;

	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].cycle;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data == state.board.stats[2].data;
	*out++ = state.board.stats[2].data_pos;
	*out++ = state.board.stats[2].data_len;
	// Pascal Data^[1] is one byte after the raw pointer address; mirror that indexing explicitly.
	*out++ = (uint8_t) state.board.stats[1].data[1];
	*out++ = (uint8_t) state.board.stats[1].data[2];
	*out++ = (uint8_t) state.board.stats[1].data[13];
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;

	fixture_handle = zoo_io_open_file_mem(oop_bind_world_unload_fixture, fixture_length, MODE_READ);
	result = (int16_t) zoo_world_load(&state, &fixture_handle, false);
	if (result != 0) return 10 + result;
	x = state.board.stats[0].x;
	y = state.board.stats[0].y;
	*out++ = state.world.board_count;
	*out++ = state.world.info.current_board;
	*out++ = state.return_board_id;
	*out++ = state.world.info.health;
	*out++ = state.world.info.ammo;
	*out++ = state.world.info.is_save;
	*out++ = state.board.stat_count;
	*out++ = x;
	*out++ = y;
	*out++ = state.board.stats[0].cycle;
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.tiles[x][y].element;
	*out++ = state.board.tiles[x][y].color;
	*out++ = state.board.io_name_length;
	*out++ = (uint8_t) state.board.name[0];
	*out++ = (uint8_t) state.board.name[4];
	*out++ = (uint8_t) state.board.name[11];
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.info.max_shots;
	*out++ = state.board.info.is_dark;
	*out++ = state.board.info.time_limit_sec;
	*out++ = state.board.info.neighbor_boards[0];
	*out++ = state.board.info.neighbor_boards[1];
	*out++ = state.board.info.neighbor_boards[2];
	*out++ = state.board.info.neighbor_boards[3];
	return out == oop_bind_world_unload_outputs + OOP_BIND_WORLD_UNLOAD_OUTPUT_FIELDS ? 0 : 5;
}

int32_t oop_bind_world_unload_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_outputs;
}

int32_t oop_bind_world_unload_multi_fixture_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_multi_fixture;
}

int32_t run_oop_bind_world_unload_multi_checks(uint32_t fixture_length) {
	static const char source_script[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static const char target_script[] = "@TARGET\r#CYCLE 9\r#END\r";
	zoo_stat template_stat;
	zoo_io_handle fixture_handle;
	int16_t *out = oop_bind_world_unload_multi_outputs;
	int16_t result;
	int16_t x, y;
	int16_t position = 0;

	if (fixture_length == 0 || fixture_length > sizeof(oop_bind_world_unload_multi_fixture)) return 1;
	memset(oop_bind_world_unload_multi_outputs, 0, sizeof(oop_bind_world_unload_multi_outputs));
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);
	fixture_handle = zoo_io_open_file_mem(oop_bind_world_unload_multi_fixture, fixture_length, MODE_READ);
	result = (int16_t) zoo_world_load(&state, &fixture_handle, false);
	if (result != 0) return 2 + result;
	if (state.world.board_count != 1 || state.world.info.current_board != 1) return 3;

	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.follower = -1;
	template_stat.leader = -1;
	template_stat.data = (char *) source_script;
	template_stat.data_len = (int16_t) (sizeof(source_script) - 1);
	zoo_stat_add(&state, 10, 10, ZOO_E_OBJECT, 0x0F, 5, &template_stat);
	if (state.board.stat_count != 1 || state.board.stats[1].data == NULL) return 4;
	template_stat.data = (char *) target_script;
	template_stat.data_len = (int16_t) (sizeof(target_script) - 1);
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x0B, 7, &template_stat);
	if (state.board.stat_count != 2 || state.board.stats[2].data == NULL) return 5;
	zoo_oop_execute(&state, 1, &position, "WorldUnload multi-board alias setup");
	if (state.board.stats[1].data != state.board.stats[2].data || state.board.stats[1].cycle != 9) return 6;

	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].cycle;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[1].data == state.board.stats[2].data;
	*out++ = state.board.stats[2].data_pos;
	*out++ = state.board.stats[2].data_len;
	// Pascal Data^[1] is one byte after the raw pointer address; mirror that indexing explicitly.
	*out++ = (uint8_t) state.board.stats[1].data[1];
	*out++ = (uint8_t) state.board.stats[1].data[2];
	*out++ = (uint8_t) state.board.stats[1].data[13];
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.world.board_count;
	*out++ = state.world.info.current_board;
	*out++ = state.world.board_len[0];
	*out++ = state.world.board_len[1];
	*out++ = state.world.board_data[0] != NULL;
	*out++ = state.world.board_data[1] != NULL;

	fixture_handle = zoo_io_open_file_mem(oop_bind_world_unload_multi_fixture, fixture_length, MODE_READ);
	result = (int16_t) zoo_world_load(&state, &fixture_handle, false);
	if (result != 0) return 10 + result;
	x = state.board.stats[0].x;
	y = state.board.stats[0].y;
	*out++ = state.world.board_count;
	*out++ = state.world.info.current_board;
	*out++ = state.return_board_id;
	*out++ = state.world.info.health;
	*out++ = state.world.info.ammo;
	*out++ = state.world.info.is_save;
	*out++ = state.board.stat_count;
	*out++ = x;
	*out++ = y;
	*out++ = state.board.stats[0].cycle;
	*out++ = state.board.stats[0].under.element;
	*out++ = state.board.stats[0].under.color;
	*out++ = state.board.tiles[x][y].element;
	*out++ = state.board.tiles[x][y].color;
	*out++ = state.board.io_name_length;
	*out++ = (uint8_t) state.board.name[0];
	*out++ = (uint8_t) state.board.name[4];
	*out++ = (uint8_t) state.board.name[11];
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.info.max_shots;
	*out++ = state.board.info.is_dark;
	*out++ = state.board.info.time_limit_sec;
	*out++ = state.board.info.neighbor_boards[0];
	*out++ = state.board.info.neighbor_boards[1];
	*out++ = state.board.info.neighbor_boards[2];
	*out++ = state.board.info.neighbor_boards[3];
	*out++ = state.world.board_len[0];
	*out++ = state.world.board_len[1];
	*out++ = state.world.board_data[0] != NULL;
	*out++ = state.world.board_data[1] != NULL;
	*out++ = state.board.tiles[8][8].element;
	*out++ = state.board.tiles[8][8].color;

	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 40 + state.error_value;
	*out++ = state.world.info.current_board;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.io_name_length;
	*out++ = state.board.info.io_message_length;
	*out++ = state.board.tiles[7][8].element;
	*out++ = state.board.tiles[7][8].color;

	zoo_board_change(&state, 1);
	if (state.error_value != 0) return 50 + state.error_value;
	*out++ = state.world.info.current_board;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.io_name_length;
	*out++ = state.board.tiles[8][8].element;
	*out++ = state.board.tiles[8][8].color;
	return out == oop_bind_world_unload_multi_outputs + OOP_BIND_WORLD_UNLOAD_MULTI_OUTPUT_FIELDS ? 0 : 60;
}

int32_t oop_bind_world_unload_multi_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_multi_outputs;
}

int32_t oop_bind_world_unload_inactive_fixture_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_inactive_fixture;
}

int32_t run_oop_bind_world_unload_inactive_checks(uint32_t fixture_length) {
	zoo_io_handle fixture_handle;
	int16_t *out = oop_bind_world_unload_inactive_outputs;
	int16_t result;
	int16_t i;

	if (fixture_length == 0 || fixture_length > sizeof(oop_bind_world_unload_inactive_fixture)) return 1;
	memset(oop_bind_world_unload_inactive_outputs, 0, sizeof(oop_bind_world_unload_inactive_outputs));
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	zoo_world_create(&state);

	// The second load performs the tested cleanup after the first load restores
	// the inactive board record that contains the serialized shared-script alias.
	fixture_handle = zoo_io_open_file_mem(oop_bind_world_unload_inactive_fixture, fixture_length, MODE_READ);
	result = (int16_t) zoo_world_load(&state, &fixture_handle, false);
	if (result != 0) return 2 + result;
	if (state.world.board_count != 1 || state.world.info.current_board != 1) return 3;
	state.return_board_id = 55;
	fixture_handle = zoo_io_open_file_mem(oop_bind_world_unload_inactive_fixture, fixture_length, MODE_READ);
	result = (int16_t) zoo_world_load(&state, &fixture_handle, false);
	if (result != 0) return 4 + result;
	if (state.world.board_count != 1 || state.world.info.current_board != 1) return 5;

	*out++ = state.world.board_count;
	*out++ = state.world.info.current_board;
	*out++ = state.return_board_id;
	*out++ = state.world.board_len[0];
	*out++ = state.world.board_len[1];
	*out++ = state.world.board_data[0] != NULL;
	*out++ = state.world.board_data[1] != NULL;

	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 10 + state.error_value;
	if (state.board.stat_count < 2) return 20;
	*out++ = state.world.info.current_board;
	*out++ = state.return_board_id;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].cycle;
	*out++ = state.board.stats[1].data_pos;
	*out++ = state.board.stats[1].data_len;
	*out++ = state.board.stats[2].x;
	*out++ = state.board.stats[2].y;
	*out++ = state.board.stats[2].cycle;
	*out++ = state.board.stats[2].data_pos;
	*out++ = state.board.stats[2].data_len;
	*out++ = state.board.stats[1].data == state.board.stats[2].data;
	if (state.board.stats[1].data == NULL || state.board.stats[2].data == NULL) return 21;
	for (i = 0; i < 8; i++) {
		static const uint8_t byte_offsets[8] = {1, 2, 8, 10, 17, 18, 22, 23};
		*out++ = (uint8_t) state.board.stats[1].data[byte_offsets[i]];
	}
	*out++ = state.board.tiles[10][10].element;
	*out++ = state.board.tiles[10][10].color;
	*out++ = state.board.tiles[12][10].element;
	*out++ = state.board.tiles[12][10].color;
	*out++ = state.board.io_name_length;

	zoo_board_change(&state, 1);
	if (state.error_value != 0) return 30 + state.error_value;
	*out++ = state.world.info.current_board;
	*out++ = state.return_board_id;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.io_name_length;
	*out++ = state.board.tiles[8][8].element;
	*out++ = state.board.tiles[8][8].color;
	return out == oop_bind_world_unload_inactive_outputs + OOP_BIND_WORLD_UNLOAD_INACTIVE_OUTPUT_FIELDS ? 0 : 40;
}

int32_t oop_bind_world_unload_inactive_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_bind_world_unload_inactive_outputs;
}

static void reset_player_time_limit_state(int16_t time_limit_sec, int16_t health) {
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = test_zero_random;
	/* This is an isolated BoardCreate fixture. Calling zoo_world_create here
	   also serializes/reopens board 0, which needs the platform allocator and
	   leaves sticky NOMEM in this freestanding WASM probe. */
	state.terminal_error = 0;
	state.error_value = 0;
	state.game_state = GS_PLAY;
	zoo_board_create(&state);
	state.game_state = GS_PLAY;
	state.board.tiles[30][12] = state.board.stats[0].under;
	state.board.stats[0].x = 10;
	state.board.stats[0].y = 10;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[10][10].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].color = 0x1F;
	state.board.info.time_limit_sec = time_limit_sec;
	state.board.info.reenter_when_zapped = false;
	state.world.info.health = health;
	state.world.info.board_time_sec = 0;
	state.world.info.board_time_hsec = 0;
	state.world.info.torch_ticks = 0;
	state.world.info.energizer_ticks = 0;
	state.current_tick = 0;
	state.current_stat_tick = 0;
	state.tick_speed = 4;
	state.tick_duration = 4;
	state.tick_counter = 0;
	state.game_paused = false;
	state.game_play_exit_requested = false;
	state.input.delta_x = 0;
	state.input.delta_y = 0;
	state.input.key_pressed = 0;
	state.input.shoot_tap = false;
	state.player_dir_x = 0;
	state.player_dir_y = 0;
	state.player_character = '\x02';
	memset(&state.sound, 0, sizeof(state.sound));
	state.sound.current_priority = -1;
	sidebar_update_count = 0;
	sidebar_update_flags = 0;
}

static void capture_player_time_limit_state(int case_index) {
	int16_t *output = player_time_limit_outputs + case_index * PLAYER_TIME_LIMIT_STRIDE;
	int message_length = 0;
	int index;
	output[0] = state.world.info.board_time_sec;
	output[1] = state.world.info.board_time_hsec;
	output[2] = state.world.info.health;
	output[3] = state.board.stats[0].x;
	output[4] = state.board.stats[0].y;
	output[5] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
	output[6] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	output[7] = state.board.stat_count;
	output[8] = state.board.stat_count > 0 ? state.board.stats[1].p2 : 0;
	while (message_length < ZOO_LEN_MESSAGE
		&& state.board.info.message[message_length] != '\0') message_length++;
	output[9] = (int16_t) message_length;
	for (index = 0; index < ZOO_LEN_MESSAGE; index++) {
		output[10 + index] = index < message_length
			? (uint8_t) state.board.info.message[index] : 0;
	}
	output[68] = state.sound.current_priority;
	output[69] = state.sound.is_playing ? 1 : 0;
	output[70] = state.sound.buffer_len;
	for (index = 0; index < 26; index++) {
		output[71 + index] = index < state.sound.buffer_len
			? state.sound.buffer[index] : 0;
	}
	output[97] = state.tick_duration;
	output[98] = state.sound.block_queueing ? 1 : 0;
}

static void run_player_time_limit_tick(int case_index, int16_t hsecs) {
	integrated_fixed_clock_hsecs = hsecs;
	zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
	capture_player_time_limit_state(case_index);
}

static int check_player_time_limit_ticks(void) {
	int case_index = 0;
	int16_t hsecs;
	memset(player_time_limit_outputs, 0, sizeof(player_time_limit_outputs));
	force_elapsed_for_tick_check = true;
	integrated_fixed_clock_enabled = true;
	reset_player_time_limit_state(11, 100);
	if (state.terminal_error) return 7;
	run_player_time_limit_tick(case_index++, 99);
	run_player_time_limit_tick(case_index++, 100);
	run_player_time_limit_tick(case_index++, 199);
	run_player_time_limit_tick(case_index++, 200);
	for (hsecs = 300; hsecs <= 1100; hsecs = (int16_t) (hsecs + 100)) {
		run_player_time_limit_tick(case_index++, hsecs);
	}
	run_player_time_limit_tick(case_index++, 1200);
	reset_player_time_limit_state(0, 100);
	run_player_time_limit_tick(case_index++, 100);
	reset_player_time_limit_state(11, 0);
	run_player_time_limit_tick(case_index++, 100);
	force_elapsed_for_tick_check = false;
	integrated_fixed_clock_enabled = false;
	if (case_index != PLAYER_TIME_LIMIT_CASE_COUNT) return 1;
	if (player_time_limit_outputs[0] != 0 || player_time_limit_outputs[1] != 0) return 2;
	if (player_time_limit_outputs[PLAYER_TIME_LIMIT_STRIDE] != 1
		|| player_time_limit_outputs[PLAYER_TIME_LIMIT_STRIDE + 1] != 100) return 3;
	if (player_time_limit_outputs[13 * PLAYER_TIME_LIMIT_STRIDE] != 0
		|| player_time_limit_outputs[13 * PLAYER_TIME_LIMIT_STRIDE + 2] != 90) return 4;
	if (player_time_limit_outputs[14 * PLAYER_TIME_LIMIT_STRIDE] != 0
		|| player_time_limit_outputs[14 * PLAYER_TIME_LIMIT_STRIDE + 1] != 0) return 5;
	if (player_time_limit_outputs[15 * PLAYER_TIME_LIMIT_STRIDE + 0] != 0
		|| player_time_limit_outputs[15 * PLAYER_TIME_LIMIT_STRIDE + 1] != 0) return 6;
	return 0;
}

int32_t run_player_time_limit_checks(void) {
	return check_player_time_limit_ticks();
}

uint32_t player_time_limit_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_time_limit_outputs;
}

int32_t run_player_tick_capture_checks(void) {
	int result;
	memset(player_movement_outputs, 0, sizeof(player_movement_outputs));
	memset(player_movement_sound_outputs, 0, sizeof(player_movement_sound_outputs));
	memset(player_shoot_outputs, 0, sizeof(player_shoot_outputs));
	memset(player_key_outputs, 0, sizeof(player_key_outputs));
	memset(player_death_outputs, 0, sizeof(player_death_outputs));
	memset(player_paused_move_output, 0, sizeof(player_paused_move_output));
	result = check_player_movement_tick();
	if (result != 0) return result + 100;
	result = check_player_movement_sound_tick();
	if (result != 0) return result + 125;
	result = check_paused_player_tick();
	if (result != 0) return result + 150;
	result = check_paused_missing_player_cell_writes();
	if (result != 0) return result + 175;
	result = check_player_shoot_tick();
	if (result != 0) return result + 200;
	result = check_player_pause_key_tick();
	if (result != 0) return result + 300;
	result = check_player_sound_toggle_key_tick();
	if (result != 0) return result + 400;
	result = check_player_save_action_tick();
	if (result != 0) return result + 425;
	result = check_player_death_tick();
	if (result != 0) return result + 500;
	result = check_player_time_limit_ticks();
	if (result != 0) return result + 600;
	return 0;
}

int32_t run_player_movement_sound_capture_checks(void) {
	memset(player_movement_sound_outputs, 0, sizeof(player_movement_sound_outputs));
	return check_player_movement_sound_tick();
}

int32_t run_player_transporter_capture_checks(void) {
	memset(player_transporter_outputs, 0, sizeof(player_transporter_outputs));
	return check_player_transporter_tick();
}

int32_t run_player_torch_mod40_capture_checks(void) {
	memset(player_torch_mod40_outputs, 0, sizeof(player_torch_mod40_outputs));
	return check_player_torch_mod40_tick();
}

uint32_t player_movement_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_movement_outputs;
}

uint32_t player_movement_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_movement_sound_outputs;
}

uint32_t player_transporter_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_transporter_outputs;
}

uint32_t player_torch_mod40_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_torch_mod40_outputs;
}

uint32_t player_shoot_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_shoot_outputs;
}

uint32_t player_key_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_key_outputs;
}

uint32_t player_death_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_death_outputs;
}

int run_player_death_capture_checks(void) {
	memset(player_death_outputs, 0, sizeof(player_death_outputs));
	return check_player_death_tick();
}

uint32_t player_paused_move_output_ptr(void) {
	return (uint32_t) (uintptr_t) player_paused_move_output;
}

uint32_t paused_missing_player_cell_events_ptr(void) {
	return (uint32_t) (uintptr_t) paused_missing_player_cell_events;
}

int32_t paused_missing_player_cell_event_count(void) {
	return paused_missing_player_cell_event_count_value;
}

int32_t paused_missing_player_cell_event_overflow(void) {
	return paused_missing_player_cell_event_overflow_value;
}

int32_t run_oop_production_movement_checks(void) {
	static const char try_script[] = "#TRY EAST\r#CYCLE 5\r";
	static const char go_script[] = "#GO EAST\r#CYCLE 5\r";
	static const char try_push_script[] = "#TRY EAST\r#CYCLE 5\r";
	static const char go_push_script[] = "#GO EAST\r#CYCLE 5\r";
	static const char try_chain_script[] = "#TRY EAST\r#CYCLE 5\r";
	static const char go_chain_script[] = "#GO EAST\r#CYCLE 5\r";
	static const char try_blocked_script[] = "#TRY EAST #CYCLE 5\r";
	static const char go_blocked_script[] = "#GO EAST #CYCLE 5\r";
	static const char try_east_script[] = "#TRY EAST #CYCLE 5\r";
	static const char try_south_script[] = "#TRY SOUTH #CYCLE 5\r";
	int result;
	result = check_player_movement_tick();
	if (result != 0) return result + 580;
	result = check_paused_player_tick();
	if (result != 0) return result + 640;
	result = check_player_pause_key_tick();
	if (result != 0) return result + 650;
	result = check_player_sound_toggle_key_tick();
	if (result != 0) return result + 660;
	result = check_player_death_tick();
	if (result != 0) return result + 620;
	result = check_move(try_script);
	if (result != 0) return result;
	result = check_move(go_script);
	if (result != 0) return result + 10;
	result = check_push_move(try_push_script);
	if (result != 0) return result + 20;
	result = check_push_move(go_push_script);
	if (result != 0) return result + 30;
	result = check_boulder_chain(try_chain_script);
	if (result != 0) return result + 40;
	result = check_boulder_chain(go_chain_script);
	if (result != 0) return result + 50;
	result = check_blocked_boulder_chain(try_blocked_script, true);
	if (result != 0) return result + 60;
	result = check_blocked_boulder_chain(go_blocked_script, false);
	if (result != 0) return result + 70;
	result = check_slider_move(try_east_script, ZOO_E_SLIDER_NS, 1, 0, false);
	if (result != 0) return result + 80;
	result = check_slider_move(try_east_script, ZOO_E_SLIDER_EW, 1, 0, true);
	if (result != 0) return result + 90;
	result = check_slider_move(try_south_script, ZOO_E_SLIDER_NS, 0, 1, true);
	if (result != 0) return result + 100;
	result = check_slider_move(try_south_script, ZOO_E_SLIDER_EW, 0, 1, false);
	if (result != 0) return result + 110;
	result = check_duplicator_stat_limit();
	if (result != 0) return result + 120;
	result = check_pusher_chain();
	if (result != 0) return result + 130;
	result = check_bullet_tick();
	if (result != 0) return result + 150;
	result = check_conveyor_rotation();
	if (result != 0) return result + 180;
	result = check_bomb_countdown();
	if (result != 0) return result + 200;
	result = check_bomb_touch();
	if (result != 0) return result + 210;
	result = check_slime_reproduction_interval();
	if (result != 0) return result + 220;
	result = check_centipede_chain_and_reversal();
	if (result != 0) return result + 240;
	result = check_bear_chase();
	if (result != 0) return result + 260;
	result = check_shark_water_only_movement();
	if (result != 0) return result + 280;
	result = check_lion_direction_branches();
	if (result != 0) return result + 300;
	result = check_ruffian_wake_and_stop();
	if (result != 0) return result + 320;
	result = check_tiger_shot_priority();
	if (result != 0) return result + 340;
	result = check_star_tick_period_and_water();
	if (result != 0) return result + 360;
	result = check_energizer_touch();
	if (result != 0) return result + 380;
	result = check_torch_touch();
	if (result != 0) return result + 400;
	result = check_terrain_touches();
	if (result != 0) return result + 410;
	result = check_shared_damage_and_slime_touch();
	if (result != 0) return result + 430;
	result = check_passage_touch();
	if (result != 0) return result + 450;
	result = check_gem_touch_negative_health();
	if (result != 0) return result + 420;
	result = check_black_key_gems_alias();
	if (result != 0) return result + 440;
	result = check_colored_key_indices();
	if (result != 0) return result + 480;
	result = check_scroll_touch_default_title();
	if (result != 0) return result + 520;
	result = check_player_torch_tick();
	if (result != 0) return result + 540;
	result = check_player_shoot_tick();
	if (result != 0) return result + 560;
	return 0;
}

static int capture_integrated_gameplay_snapshot(int checkpoint_index, int16_t checkpoint_kind, int16_t checkpoint_id) {
	int32_t *out;
	int16_t stat_id, alias_id, ix, iy;
	int16_t world_name_length, board_name_length;
	int32_t stat_slots;
	int32_t script_bytes = 0;
	int32_t sound_fields;
	int script_index;
	if (checkpoint_index < 0 || checkpoint_index >= INTEGRATED_GAMEPLAY_CHECKPOINT_CAPACITY
			|| checkpoint_index != integrated_gameplay_snapshot_count_value) return 0;
	out = integrated_gameplay_snapshots[checkpoint_index];
	if (state.board.stat_count < 0 || state.board.stat_count > ZOO_MAX_STAT) return 0;
	stat_slots = (int32_t) state.board.stat_count + 1;
	for (stat_id = 0; stat_id <= state.board.stat_count; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		bool earlier_owner = false;
		if (stat->data != NULL && stat->data_len > 0) {
			for (alias_id = 0; alias_id < stat_id; alias_id++) {
				if (state.board.stats[alias_id].data == stat->data
						&& state.board.stats[alias_id].data_len > 0) earlier_owner = true;
			}
			if (!earlier_owner) script_bytes += stat->data_len;
		}
	}
	if (state.sound.buffer_len < 0 || state.sound.buffer_len > 255) return 0;
	world_name_length = state.world.info.io_name_valid
		? state.world.info.io_name_length : 0;
	if (!state.world.info.io_name_valid) {
		while (world_name_length < 20 && state.world.info.name[world_name_length] != '\0')
			world_name_length++;
	}
	board_name_length = state.board.io_name_valid ? state.board.io_name_length : 0;
	if (!state.board.io_name_valid) {
		while (board_name_length < 50 && state.board.name[board_name_length] != '\0')
			board_name_length++;
	}
	if (world_name_length < 0 || world_name_length > 20
			|| board_name_length < 0 || board_name_length > 50) return 0;
	sound_fields = 8 + state.sound.buffer_len;
	if (13 + (14 * stat_slots) + 11 + (62 * 27 * 2) + 2
			+ (stat_slots * stat_slots) + script_bytes + sound_fields + 2 + 3
			+ world_name_length + board_name_length > INTEGRATED_GAMEPLAY_MAX_FIELDS) {
		return 0;
	}

	integrated_gameplay_checkpoint_headers[checkpoint_index * 2] = checkpoint_kind;
	integrated_gameplay_checkpoint_headers[checkpoint_index * 2 + 1] = checkpoint_id;
	*out++ = state.world.info.ammo;
	*out++ = state.world.info.gems;
	*out++ = state.world.info.health;
	*out++ = state.world.info.current_board;
	*out++ = state.world.info.torches;
	*out++ = state.world.info.torch_ticks;
	*out++ = state.world.info.energizer_ticks;
	*out++ = state.world.info.score;
	*out++ = state.world.info.board_time_sec;
	*out++ = state.world.info.board_time_hsec;
	*out++ = state.world.info.is_save ? 1 : 0;
	*out++ = state.board.stat_count;
	*out++ = state.game_state == GS_PLAY ? 1 : (state.game_state == GS_TITLE ? 2 : 0);
	for (stat_id = 0; stat_id <= state.board.stat_count; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->step_x;
		*out++ = stat->step_y;
		*out++ = stat->cycle;
		*out++ = stat->p1;
		*out++ = stat->p2;
		*out++ = stat->p3;
		*out++ = stat->follower;
		*out++ = stat->leader;
		*out++ = stat->under.element;
		*out++ = stat->under.color;
		*out++ = stat->data_pos;
		*out++ = stat->data_len;
	}
	*out++ = state.current_tick;
	*out++ = state.current_stat_tick;
	*out++ = state.tick_speed;
	*out++ = state.tick_duration;
	*out++ = state.tick_counter;
	*out++ = state.game_paused ? 1 : 0;
	*out++ = state.game_play_exit_requested ? 1 : 0;
	*out++ = state.input.delta_x;
	*out++ = state.input.delta_y;
	*out++ = state.input.key_pressed;
	*out++ = state.input.key_buffer_count;
	for (ix = 0; ix <= ZOO_BOARD_WIDTH + 1; ix++) {
		for (iy = 0; iy <= ZOO_BOARD_HEIGHT + 1; iy++) {
			*out++ = state.board.tiles[ix][iy].element;
			*out++ = state.board.tiles[ix][iy].color;
		}
	}
	*out++ = state.random_seed & 0xFFFFu;
	*out++ = state.random_seed >> 16;
	for (stat_id = 0; stat_id <= state.board.stat_count; stat_id++) {
		for (alias_id = 0; alias_id <= state.board.stat_count; alias_id++) {
			*out++ = state.board.stats[stat_id].data == state.board.stats[alias_id].data ? 1 : 0;
		}
	}
	for (stat_id = 0; stat_id <= state.board.stat_count; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		bool earlier_owner = false;
		if (stat->data != NULL && stat->data_len > 0) {
			for (alias_id = 0; alias_id < stat_id; alias_id++) {
				if (state.board.stats[alias_id].data == stat->data
						&& state.board.stats[alias_id].data_len > 0) earlier_owner = true;
			}
			if (!earlier_owner) {
				for (script_index = 0; script_index < stat->data_len; script_index++) {
					*out++ = (uint8_t) stat->data[script_index];
				}
			}
		}
	}
	*out++ = state.sound.current_priority;
	*out++ = state.sound.buffer_pos + 1;
	*out++ = state.sound.buffer_len;
	*out++ = state.sound.is_playing ? 1 : 0;
	*out++ = state.sound.enabled ? 1 : 0;
	*out++ = state.sound.block_queueing ? 1 : 0;
	*out++ = state.sound.duration_counter;
	*out++ = state.sound.duration_multiplier;
	for (script_index = 0; script_index < state.sound.buffer_len; script_index++) {
		*out++ = state.sound.buffer[script_index];
	}
	*out++ = integrated_gameplay_cell_event_count_value;
	*out++ = integrated_gameplay_cell_event_overflow_value;
	*out++ = integrated_gameplay_sound_event_count_value;
	*out++ = world_name_length;
	for (script_index = 0; script_index < world_name_length; script_index++) {
		*out++ = state.world.info.io_name_valid
			? state.world.info.io_name_data[script_index]
			: (uint8_t) state.world.info.name[script_index];
	}
	*out++ = board_name_length;
	for (script_index = 0; script_index < board_name_length; script_index++) {
		*out++ = state.board.io_name_valid
			? state.board.io_name_data[script_index]
			: (uint8_t) state.board.name[script_index];
	}
	integrated_gameplay_snapshot_lengths[checkpoint_index] = (int32_t) (out - integrated_gameplay_snapshots[checkpoint_index]);
	if (integrated_gameplay_snapshot_lengths[checkpoint_index] > INTEGRATED_GAMEPLAY_MAX_FIELDS) return 0;
	integrated_gameplay_snapshot_count_value++;
	return 1;
}

static void integrated_gameplay_capture_reset(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(integrated_gameplay_snapshots, 0, sizeof(integrated_gameplay_snapshots));
	memset(integrated_gameplay_snapshot_lengths, 0, sizeof(integrated_gameplay_snapshot_lengths));
	memset(integrated_gameplay_checkpoint_headers, 0, sizeof(integrated_gameplay_checkpoint_headers));
	integrated_gameplay_snapshot_count_value = 0;
	memset(integrated_gameplay_sound_events, 0, sizeof(integrated_gameplay_sound_events));
	integrated_gameplay_sound_event_count_value = 0;
	integrated_gameplay_sound_event_overflow_value = 0;
	integrated_gameplay_sound_capture_enabled = false;
	memset(integrated_gameplay_cell_events, 0, sizeof(integrated_gameplay_cell_events));
	memset(integrated_gameplay_cell_context_events, 0, sizeof(integrated_gameplay_cell_context_events));
	integrated_gameplay_cell_event_count_value = 0;
	integrated_gameplay_cell_event_overflow_value = 0;
	integrated_gameplay_cell_capture_enabled = false;
	integrated_gameplay_cell_coalesce_idempotent_writes = false;
	integrated_gameplay_cell_idempotent_write_count_value = 0;
	memset(integrated_gameplay_cell_screen_valid, 0, sizeof(integrated_gameplay_cell_screen_valid));
	memset(integrated_gameplay_cell_screen_color, 0, sizeof(integrated_gameplay_cell_screen_color));
	memset(integrated_gameplay_cell_screen_character, 0, sizeof(integrated_gameplay_cell_screen_character));
	memset(integrated_gameplay_save_bytes, 0, sizeof(integrated_gameplay_save_bytes));
	integrated_gameplay_save_length_value = 0;
	integrated_gameplay_save_result_value = -1;
	integrated_gameplay_save_overflow_value = 0;
	memset(integrated_gameplay_reload_input_bytes, 0, sizeof(integrated_gameplay_reload_input_bytes));
	integrated_gameplay_reload_result_value = -1;
	memset(integrated_gameplay_roundtrip_save_bytes, 0, sizeof(integrated_gameplay_roundtrip_save_bytes));
	integrated_gameplay_roundtrip_save_length_value = 0;
	integrated_gameplay_roundtrip_save_result_value = -1;
	integrated_gameplay_roundtrip_save_overflow_value = 0;
	memset(integrated_gameplay_trace, 0, sizeof(integrated_gameplay_trace));
	force_elapsed_for_tick_check = false;
	integrated_fixed_clock_enabled = false;
	integrated_fixed_clock_hsecs = 0;
	integrated_schedule_enabled = true;
	integrated_elapsed_nanos = 0;
	integrated_configured_tick_speed = 0;
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	integrated_gameplay_initial_paused = true;
	integrated_gameplay_post_loop_key_pressed = 0;
	/* Match the original Pascal player's transient glyph override. */
	state.player_character = 2;
	zoo_sound_state_init(&state.sound);
	state.sound.enabled = false;
	state.sound.current_priority = -1;
	state.sound.duration_counter = 1;
}

static void integrated_gameplay_set_normalized_input(char command) {
	zoo_input_action_set(&state.input, ZOO_ACTION_UP, false);
	zoo_input_action_set(&state.input, ZOO_ACTION_DOWN, false);
	zoo_input_action_set(&state.input, ZOO_ACTION_LEFT, false);
	zoo_input_action_set(&state.input, ZOO_ACTION_RIGHT, false);
	zoo_input_action_set(&state.input, ZOO_ACTION_SHOOT, false);
	zoo_input_action_set(&state.input, ZOO_ACTION_UP, command == 'U');
	zoo_input_action_set(&state.input, ZOO_ACTION_DOWN, command == 'D');
	zoo_input_action_set(&state.input, ZOO_ACTION_LEFT, command == 'L');
	zoo_input_action_set(&state.input, ZOO_ACTION_RIGHT, command == 'R' || command == 'F');
	zoo_input_action_set(&state.input, ZOO_ACTION_SHOOT, command == 'S' || command == 'F');
}

static int integrated_gameplay_run_ticks(const char *input_tape, int16_t input_length,
	const char *normalized_tape, int16_t normalized_length,
	int16_t cycle_limit, bool normalized_input_at_update, bool use_fixed_clock,
	bool pause_transition_input_guard, bool cycle_clock) {
	int16_t cycles = 0;
	int32_t calls = 0;
	int16_t previous_stat;
	int16_t previous_tick;
	int16_t tick_result;
	int16_t last_board;
	int16_t last_game_state;
	bool last_paused;
	int16_t transition_count = 0;
	zoo_io_handle save_handle;

	integrated_normalized_input_tape = normalized_tape;
	integrated_normalized_input_tape_length = normalized_length;
	integrated_normalized_input_tape_position = 0;
	integrated_normalized_input_at_update = normalized_input_at_update;
	integrated_torch_action_pending = false;
	integrated_cycle_clock_enabled = cycle_clock;
	integrated_fixed_clock_enabled = use_fixed_clock || cycle_clock;
	integrated_fixed_clock_hsecs = cycle_clock ? 0 : 30;
	integrated_capture_first_board_change_checkpoint = normalized_input_at_update
		&& use_fixed_clock && pause_transition_input_guard;
	integrated_board_change_checkpoint_captured = false;
	integrated_board_change_checkpoint_failed = false;
	integrated_pause_transition_checkpoint_pending = pause_transition_input_guard;
	state.tick_speed = integrated_configured_tick_speed;
	state.game_paused = integrated_gameplay_initial_paused;
	if (!capture_integrated_gameplay_snapshot(0, 'L', 0)) return 4;
	force_elapsed_for_tick_check = true;
	zoo_game_start(&state, GS_PLAY);
	/* GamePlayLoop can enter this path unpaused; zoo_game_start defaults GS_PLAY to paused. */
	state.game_paused = integrated_gameplay_initial_paused;
	while (input_length-- > 0) zoo_input_key_press(&state.input, (uint8_t) *input_tape++);
	if (!capture_integrated_gameplay_snapshot(1, 'S', 0)) return 4;
	last_board = state.world.info.current_board;
	last_game_state = state.game_state;
	last_paused = state.game_paused;
	integrated_gameplay_sound_capture_enabled = true;
	integrated_gameplay_cell_capture_enabled = true;

	while (cycles < cycle_limit && calls < 200000) {
		if (!integrated_normalized_input_at_update
				&& integrated_normalized_input_tape != NULL
				&& integrated_normalized_input_tape_position < integrated_normalized_input_tape_length
				&& state.game_tick_state == 0
				&& (state.game_paused || state.current_stat_tick >= state.board.stat_count)) {
			integrated_gameplay_set_normalized_input(
				integrated_normalized_input_tape[integrated_normalized_input_tape_position++]);
		}
		previous_stat = state.current_stat_tick;
		previous_tick = state.current_tick;
		tick_result = (int16_t) zoo_tick(&state);
		/* Pascal's InputUpdate leaves T available until the next PlayerTick.
		   LibZoo represents that key mapping as a one-shot action. Set it after
		   the end-of-cycle zoo_input_clear so the real player callback consumes
		   it on the following cycle, matching the staged Pascal hook boundary. */
		if (integrated_torch_action_pending) {
			zoo_input_action_set(&state.input, ZOO_ACTION_TORCH, true);
			integrated_torch_action_pending = false;
		}
		integrated_gameplay_trace[(calls % 24) * 15 + 0] = previous_stat;
		integrated_gameplay_trace[(calls % 24) * 15 + 1] = state.current_stat_tick;
		integrated_gameplay_trace[(calls % 24) * 15 + 2] = state.current_tick;
		integrated_gameplay_trace[(calls % 24) * 15 + 3] = state.board.stat_count;
		integrated_gameplay_trace[(calls % 24) * 15 + 4] = state.game_tick_state;
		integrated_gameplay_trace[(calls % 24) * 15 + 5] = state.call_stack.call != NULL ? 1 : 0;
		integrated_gameplay_trace[(calls % 24) * 15 + 6] = state.game_paused ? 1 : 0;
		integrated_gameplay_trace[(calls % 24) * 15 + 7] = tick_result;
		integrated_gameplay_trace[(calls % 24) * 15 + 8] = state.board.stats[1].data_pos;
		integrated_gameplay_trace[(calls % 24) * 15 + 9] = integrated_normalized_input_tape_position;
		integrated_gameplay_trace[(calls % 24) * 15 + 10] = state.input.delta_x;
		integrated_gameplay_trace[(calls % 24) * 15 + 11] = state.input.delta_y;
		integrated_gameplay_trace[(calls % 24) * 15 + 12] = state.input.actions_down[ZOO_ACTION_RIGHT] ? 1 : 0;
		integrated_gameplay_trace[(calls % 24) * 15 + 13] = state.input.actions_held[ZOO_ACTION_RIGHT] ? 1 : 0;
		integrated_gameplay_trace[(calls % 24) * 15 + 14] = state.input.actions_held[ZOO_ACTION_LEFT] ? 1 : 0;
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 10 - state.error_value;
		}
		calls++;
		if (integrated_board_change_checkpoint_failed) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 4;
		}
		if (integrated_board_change_checkpoint_captured) {
			integrated_board_change_checkpoint_captured = false;
			transition_count++;
			last_board = state.world.info.current_board;
			last_game_state = state.game_state;
			last_paused = state.game_paused;
		} else if (tick_result != RETURN_IMMEDIATE
				&& (state.world.info.current_board != last_board
				|| state.game_state != last_game_state
				|| state.game_paused != last_paused)) {
			last_board = state.world.info.current_board;
			last_game_state = state.game_state;
			last_paused = state.game_paused;
			transition_count++;
			if (!capture_integrated_gameplay_snapshot(
					integrated_gameplay_snapshot_count_value, 'T', transition_count)) {
				force_elapsed_for_tick_check = false;
				integrated_schedule_enabled = false;
				return 4;
			}
			if (integrated_pause_transition_checkpoint_pending
					&& transition_count == 3 && state.game_paused) {
				integrated_pause_transition_checkpoint_pending = false;
			}
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) {
			cycles++;
			if (integrated_cycle_clock_enabled)
				integrated_fixed_clock_hsecs = (int16_t) ((cycles * 12) % 6000);
			if (cycles == cycle_limit) state.game_play_exit_requested = true;
			if (cycles > cycle_limit) {
				force_elapsed_for_tick_check = false;
				integrated_schedule_enabled = false;
				return 11;
			}
			if (!capture_integrated_gameplay_snapshot(
					integrated_gameplay_snapshot_count_value, 'C', cycles)) {
				force_elapsed_for_tick_check = false;
				integrated_schedule_enabled = false;
				return 4;
			}
		}
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	if (cycles != cycle_limit) return 100 + cycles;
	if (state.game_paused) return 200;
	if (integrated_normalized_input_tape != NULL
			&& integrated_normalized_input_tape_position != integrated_normalized_input_tape_length)
		return 24;
	integrated_gameplay_sound_capture_enabled = false;
	integrated_gameplay_cell_capture_enabled = false;
	/* Match GamePlayLoop's non-gameplay cleanup before taking the snapshot. */
	zoo_sound_clear_queue(&state.sound);
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element = ZOO_E_PLAYER;
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.sound.block_queueing = false;
	state.input.key_pressed = integrated_gameplay_post_loop_key_pressed;
	save_handle = zoo_io_open_file_mem(integrated_gameplay_save_bytes,
		INTEGRATED_GAMEPLAY_SAVE_CAPACITY, MODE_WRITE);
	integrated_gameplay_save_result_value = zoo_world_save(&state, &save_handle);
	integrated_gameplay_save_length_value = (int32_t) save_handle.func_tell(&save_handle);
	if (integrated_gameplay_save_length_value >= INTEGRATED_GAMEPLAY_SAVE_CAPACITY) {
		integrated_gameplay_save_overflow_value = 1;
		return 12;
	}
	if (integrated_gameplay_save_result_value != 0) return 13;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'T', 2)) return 4;
	return cycles == cycle_limit ? 0 : 3;
}

int32_t run_integrated_title_lifecycle_checks(void) {
	int32_t calls;
	int16_t previous_tick;
	zoo_tick_retval tick_result;
	int result;

	integrated_gameplay_capture_reset();
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_game_start(&state, GS_TITLE);
	integrated_schedule_enabled = true;
	integrated_configured_tick_speed = 0;
	integrated_elapsed_nanos = 0;
	integrated_fixed_clock_enabled = false;
	force_elapsed_for_tick_check = true;
	zoo_input_key_press(&state.input, 'P');
	zoo_input_key_press(&state.input, 'X');
	for (calls = 0; calls < 1000 && !state.game_play_exit_requested; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 20 - state.error_value;
		}
	}
	if (state.input.key_pressed != 'P') {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 21;
	}
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 22 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(0, 'P', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 23;
	}
	previous_tick = state.current_tick;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 24 - state.error_value;
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
	}
	if (calls == 1000) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 25;
	}
	state.game_play_exit_requested = true;
	if (!capture_integrated_gameplay_snapshot(1, 'C', 1)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 26;
	}
	result = zoo_world_return_title(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 27 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(2, 'T', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 28;
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	return 0;
}

int32_t run_integrated_title_refused_abort_checks(void) {
	int32_t calls;
	int16_t previous_tick;
	zoo_tick_retval tick_result;
	int result;

	integrated_gameplay_capture_reset();
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_game_start(&state, GS_TITLE);
	integrated_schedule_enabled = true;
	integrated_configured_tick_speed = 0;
	integrated_elapsed_nanos = 0;
	/* TITLEIN A holds TimerTicks at zero. Keep the production clock tape at
	   that exact value while zero-duration cycle checks still succeed. */
	integrated_fixed_clock_enabled = true;
	integrated_fixed_clock_hsecs = 0;
	force_elapsed_for_tick_check = true;
	zoo_input_key_press(&state.input, 'P');
	for (calls = 0; calls < 1000 && state.input.key_pressed != 'P'; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 68 - state.error_value;
		}
	}
	if (state.input.key_pressed != 'P') {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 69;
	}
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 70 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(0, 'P', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 71;
	}

	/* Mirror the original prompt result, then let its real paused scheduler
	   reach the next cycle boundary before replaying the queued Escape. */
	zoo_game_resolve_end_play(&state, false, true);
	previous_tick = state.current_tick;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR || state.error_value != 0) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 72;
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
	}
	if (calls == 1000 || state.current_stat_tick != 0 || state.current_tick == previous_tick) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 74;
	}

	/* Match the staging-only follow-up Escape queued after InputUpdate at the
	   completed-cycle boundary; capture before the following loop consumes it. */
	zoo_input_key_press(&state.input, 27);
	if (!capture_integrated_gameplay_snapshot(1, 'C', 1)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 75;
	}
	tick_result = zoo_tick(&state);
	if (tick_result == ERROR || state.error_value != 0 || state.input.key_pressed != 27) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 76;
	}
	zoo_game_resolve_end_play(&state, true, true);
	tick_result = zoo_tick(&state);
	if (tick_result == ERROR || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 77;
	}
	result = zoo_world_return_title(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 78 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(2, 'T', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 79;
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	return 0;
}

int32_t run_integrated_title_saved_world_play_checks(int32_t world_length) {
	int32_t calls;
	int16_t previous_tick;
	zoo_tick_retval tick_result;
	zoo_io_handle title_handle;
	int result;

	if (world_length <= 0 || world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 30;
	integrated_gameplay_capture_reset();
	memset(&integrated_title_world_io, 0, sizeof(integrated_title_world_io));
	integrated_title_world_length = world_length;
	integrated_title_world_io.read_only = true;
	integrated_title_world_io.func_open_file = integrated_title_world_open_file;
	state.d_video = &video;
	state.d_io = &integrated_title_world_io;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	title_handle = zoo_io_open_file_mem(integrated_demo_world_bytes,
		(size_t) world_length, MODE_READ);
	result = zoo_world_load(&state, &title_handle, true);
	if (title_handle.func_close != NULL) title_handle.func_close(&title_handle);
	if (result != 0 || state.error_value != 0) return 31 - (result != 0 ? result : state.error_value);
	zoo_io_pstring_assign_pascal(state.world.info.name, sizeof(state.world.info.name) - 1,
		state.world.info.io_name_data, &state.world.info.io_name_length,
		&state.world.info.io_name_valid, "DEMO", 4);
	state.world.info.is_save = true;
	state.world.info.health = 1;
	state.world.info.ammo = 99;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 32 - state.error_value;
	zoo_game_start(&state, GS_TITLE);
	integrated_schedule_enabled = true;
	integrated_configured_tick_speed = 0;
	integrated_elapsed_nanos = 0;
	integrated_fixed_clock_enabled = false;
	force_elapsed_for_tick_check = true;
	zoo_input_key_press(&state.input, 'P');
	zoo_input_key_press(&state.input, 'X');
	for (calls = 0; calls < 1000 && state.input.key_pressed != 'P'; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 33 - state.error_value;
		}
	}
	if (state.input.key_pressed != 'P') {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 34;
	}
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 35 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(0, 'P', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 36;
	}
	previous_tick = state.current_tick;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 37 - state.error_value;
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
	}
	if (calls == 1000) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 38;
	}
	state.game_play_exit_requested = true;
	if (!capture_integrated_gameplay_snapshot(1, 'C', 1)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 39;
	}
	result = zoo_world_return_title(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 40 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(2, 'T', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 41;
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	return 0;
}

static int32_t run_integrated_title_world_select_play_internal(int32_t world_length, bool empty_initial_world) {
	int32_t calls;
	int16_t previous_tick;
	zoo_tick_retval tick_result;
	zoo_io_handle title_handle;
	int result;

	if (world_length <= 0 || world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 42;
	integrated_gameplay_capture_reset();
	memset(&integrated_title_world_io, 0, sizeof(integrated_title_world_io));
	integrated_title_world_length = world_length;
	integrated_title_world_io.read_only = true;
	integrated_title_world_io.func_open_file = integrated_title_world_open_file;
	state.d_video = &video;
	state.d_io = &integrated_title_world_io;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	if (!empty_initial_world) {
		title_handle = zoo_io_open_file_mem(integrated_demo_world_bytes,
			(size_t) world_length, MODE_READ);
		result = zoo_world_load(&state, &title_handle, true);
		if (title_handle.func_close != NULL) title_handle.func_close(&title_handle);
		if (result != 0 || state.error_value != 0) return 43 - (result != 0 ? result : state.error_value);
	}
	zoo_io_pstring_assign_pascal(state.world.info.name, sizeof(state.world.info.name) - 1,
		state.world.info.io_name_data, &state.world.info.io_name_length,
		&state.world.info.io_name_valid, "DEMO", 4);
	if (empty_initial_world) {
		state.world.info.is_save = true;
		state.world.info.health = 37;
		state.world.info.ammo = 8;
		state.world.info.gems = 4;
		state.world.info.torches = 2;
		state.world.info.torch_ticks = 123;
		state.world.info.energizer_ticks = 43;
		state.world.info.score = 777;
		state.world.info.board_time_sec = 17;
		state.world.info.board_time_hsec = 23;
		state.world.info.keys[0] = true;
	} else {
		state.world.info.health = 1;
		state.world.info.ammo = 99;
	}
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 44 - state.error_value;
	zoo_game_start(&state, GS_TITLE);
	integrated_schedule_enabled = true;
	integrated_configured_tick_speed = 0;
	integrated_elapsed_nanos = 0;
	integrated_fixed_clock_enabled = false;
	force_elapsed_for_tick_check = true;
	zoo_input_key_press(&state.input, 'W');
	for (calls = 0; calls < 1000 && !state.game_play_exit_requested; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 45 - state.error_value;
		}
	}
	if (!state.game_play_exit_requested) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 58;
	}
	if (state.input.key_pressed != 'W') {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 46;
	}
	/* Pascal's GamePlayLoop restores the player tile before GameTitleLoop handles W. */
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element = ZOO_E_PLAYER;
	state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color
		= zoo_element_defs[ZOO_E_PLAYER].color;
	/* GameTitleLoop W loads the selected .ZZT through WorldLoad, then starts
	   its outer loop at board 0 before the queued P command is consumed. */
	title_handle = zoo_io_open_file_mem(integrated_demo_world_bytes,
		(size_t) world_length, MODE_READ);
	result = zoo_world_load(&state, &title_handle, false);
	if (title_handle.func_close != NULL) title_handle.func_close(&title_handle);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 47 - (result != 0 ? result : state.error_value);
	}
	state.return_board_id = state.world.info.current_board;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 48 - state.error_value;
	}
	zoo_game_start(&state, GS_TITLE);
	zoo_input_key_press(&state.input, 'P');
	for (calls = 0; calls < 1000 && !state.game_play_exit_requested; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 49 - state.error_value;
		}
	}
	if (!state.game_play_exit_requested) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 50;
	}
	if (state.input.key_pressed != 'P') {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 59;
	}
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 51 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(0, 'P', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 52;
	}
	previous_tick = state.current_tick;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 53 - state.error_value;
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
	}
	if (calls == 1000) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 54;
	}
	state.game_play_exit_requested = true;
	if (!capture_integrated_gameplay_snapshot(1, 'C', 1)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 55;
	}
	result = zoo_world_return_title(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 56 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(2, 'T', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 57;
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	return 0;
}

int32_t run_integrated_title_world_select_play_checks(int32_t world_length) {
	return run_integrated_title_world_select_play_internal(world_length, false);
}

int32_t run_integrated_title_world_select_play_empty_start_checks(int32_t world_length) {
	return run_integrated_title_world_select_play_internal(world_length, true);
}

int32_t run_integrated_end_play_checks(void) {
	static const uint8_t answer_keys[3] = { 'Y', 'N', 27 };
	int32_t row = 0;
	int paused, answer;
	memset(integrated_end_play_output, 0, sizeof(integrated_end_play_output));
	for (paused = 0; paused <= 1; paused++) {
		for (answer = 0; answer < 3; answer++) {
			memset(&state, 0, sizeof(state));
			memset(&video, 0, sizeof(video));
			state.d_video = &video;
			state.func_draw_sidebar = test_sidebar_update;
			state.func_random = integrated_gameplay_random;
			state.random_seed = 0;
			zoo_world_create(&state);
			zoo_game_start(&state, GS_PLAY);
			state.world.info.health = 37;
			state.game_paused = paused != 0;
			state.input.key_pressed = 'Q';
			zoo_game_resolve_end_play(&state, answer_keys[answer] == 'Y', paused != 0);
			integrated_end_play_output[row][0] = row + 1;
			integrated_end_play_output[row][1] = state.game_play_exit_requested ? 1 : 0;
			integrated_end_play_output[row][2] = state.input.key_pressed;
			integrated_end_play_output[row][3] = state.game_paused ? 1 : 0;
			integrated_end_play_output[row][4] = state.world.info.health;
			row++;
		}
	}
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_world_create(&state);
	zoo_game_start(&state, GS_PLAY);
	state.world.info.health = 0;
	state.input.key_pressed = 27;
	zoo_game_resolve_end_play(&state, true, false);
	integrated_end_play_output[row][0] = row + 1;
	integrated_end_play_output[row][1] = state.game_play_exit_requested ? 1 : 0;
	integrated_end_play_output[row][2] = state.input.key_pressed;
	integrated_end_play_output[row][3] = state.game_paused ? 1 : 0;
	integrated_end_play_output[row][4] = state.world.info.health;
	return 0;
}

int32_t run_integrated_end_play_loop_check(int32_t world_length) {
	zoo_io_handle world_handle;
	zoo_tick_retval tick_result;
	int result;
	if (world_length <= 0 || world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 50;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(&integrated_title_world_io, 0, sizeof(integrated_title_world_io));
	memset(integrated_end_play_loop_output, 0, sizeof(integrated_end_play_loop_output));
	video.func_write = test_video_write;
	integrated_title_world_length = world_length;
	integrated_title_world_io.read_only = true;
	integrated_title_world_io.func_open_file = integrated_title_world_open_file;
	state.d_video = &video;
	state.d_io = &integrated_title_world_io;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	world_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) world_length, MODE_READ);
	result = zoo_world_load(&state, &world_handle, false);
	if (world_handle.func_close != NULL) world_handle.func_close(&world_handle);
	if (result != 0 || state.error_value != 0) return 51 - (result != 0 ? result : state.error_value);
	/* ABORTLP.PAS selects the loaded world's current board before BoardChange. */
	state.return_board_id = state.world.info.current_board;
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) return 52 - (result != 0 ? result : state.error_value);
	/* ABORTLP.PAS resets this sound state after BoardEnter and before the
	   paused player loop. Mirror that setup through the shared initializer. */
	zoo_sound_state_init(&state.sound);
	state.sound.enabled = false;
	state.sound.current_priority = -1;
	/* The original paused GamePlayLoop has already polled Escape and received
	   Yes from GamePromptEndPlay before returning at this shared loop boundary. */
	zoo_game_resolve_end_play(&state, true, true);
	tick_result = zoo_tick(&state);
	if (tick_result == ERROR || tick_result != RETURN_NEXT_CYCLE || state.error_value != 0) return 53;
	integrated_end_play_loop_output[0] = state.game_play_exit_requested ? 1 : 0;
	integrated_end_play_loop_output[1] = state.game_paused ? 1 : 0;
	integrated_end_play_loop_output[2] = state.input.key_pressed;
	integrated_end_play_loop_output[3] = state.input.key_buffer_count;
	integrated_end_play_loop_output[4] = state.current_tick;
	integrated_end_play_loop_output[5] = state.current_stat_tick;
	integrated_end_play_loop_output[6] = state.tick_duration;
	integrated_end_play_loop_output[7] = state.tick_counter;
	integrated_end_play_loop_output[8] = state.world.info.current_board;
	integrated_end_play_loop_output[9] = state.return_board_id;
	integrated_end_play_loop_output[10] = state.world.info.health;
	integrated_end_play_loop_output[11] = state.world.info.ammo;
	integrated_end_play_loop_output[12] = state.world.info.is_save ? 1 : 0;
	integrated_end_play_loop_output[13] = state.board.stat_count;
	integrated_end_play_loop_output[14] = state.board.stats[0].x;
	integrated_end_play_loop_output[15] = state.board.stats[0].y;
	integrated_end_play_loop_output[16] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
	integrated_end_play_loop_output[17] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	integrated_end_play_loop_output[18] = state.sound.block_queueing ? 1 : 0;
	/* C stores a zero-based byte offset; Pascal SoundBufferPos is one-based. */
	integrated_end_play_loop_output[19] = state.sound.buffer_pos + 1;
	integrated_end_play_loop_output[20] = state.sound.buffer_len;
	integrated_end_play_loop_output[21] = state.sound.current_priority;
	return 0;
}

uint32_t integrated_end_play_loop_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_end_play_loop_output;
}

int32_t integrated_end_play_loop_output_count(void) {
	return 22;
}

int32_t run_integrated_unpaused_end_play_check(int32_t world_length) {
	zoo_io_handle world_handle;
	zoo_tick_retval tick_result = RETURN_NEXT_CYCLE;
	int result, calls;
	if (world_length <= 0 || world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 70;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	memset(&integrated_title_world_io, 0, sizeof(integrated_title_world_io));
	memset(integrated_unpaused_end_play_output, 0, sizeof(integrated_unpaused_end_play_output));
	video.func_write = test_video_write;
	integrated_title_world_length = world_length;
	integrated_title_world_io.read_only = true;
	integrated_title_world_io.func_open_file = integrated_title_world_open_file;
	state.d_video = &video;
	state.d_io = &integrated_title_world_io;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.tick_speed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	world_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) world_length, MODE_READ);
	result = zoo_world_load(&state, &world_handle, false);
	if (world_handle.func_close != NULL) world_handle.func_close(&world_handle);
	if (result != 0 || state.error_value != 0) return 71 - (result != 0 ? result : state.error_value);
	state.return_board_id = state.world.info.current_board;
	result = zoo_world_play(&state);
	if (result != 0 || state.error_value != 0) return 72 - (result != 0 ? result : state.error_value);
	zoo_sound_state_init(&state.sound);
	state.sound.enabled = false;
	state.sound.current_priority = -1;
	/* Use the original player callback and game scheduler with a single active
	   player stat. Q is read at the cycle boundary; Yes resumes call_state 2. */
	state.board.stat_count = 0;
	state.board.stats[0].cycle = 1;
	state.game_paused = false;
	state.world.info.torch_ticks = 2;
	state.world.info.energizer_ticks = 0;
	zoo_input_key_press(&state.input, 'Q');
	force_elapsed_for_tick_check = true;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR || state.error_value != 0) {
			force_elapsed_for_tick_check = false;
			return 73;
		}
		if (state.game_action_requested == ZOO_GAME_ACTION_END_PLAY) break;
		if (tick_result == RETURN_NEXT_FRAME) {
			force_elapsed_for_tick_check = false;
			return 74;
		}
	}
	if (calls == 1000 || state.call_stack.call == NULL
			|| state.game_tick_state != 2 || state.input.key_pressed != 'Q'
			|| state.world.info.torch_ticks != 2) {
		force_elapsed_for_tick_check = false;
		return 75;
	}
	zoo_game_resolve_end_play(&state, true, false);
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR || state.error_value != 0) {
			force_elapsed_for_tick_check = false;
			return 76;
		}
		if (tick_result == RETURN_NEXT_CYCLE && state.game_play_exit_requested
				&& state.call_stack.call == NULL) break;
	}
	force_elapsed_for_tick_check = false;
	if (calls == 1000) return 77;
	integrated_unpaused_end_play_output[0] = state.game_play_exit_requested ? 1 : 0;
	integrated_unpaused_end_play_output[1] = state.game_paused ? 1 : 0;
	integrated_unpaused_end_play_output[2] = state.input.key_pressed;
	integrated_unpaused_end_play_output[3] = state.input.key_buffer_count;
	integrated_unpaused_end_play_output[4] = state.current_tick;
	integrated_unpaused_end_play_output[5] = state.current_stat_tick;
	integrated_unpaused_end_play_output[6] = state.tick_duration;
	integrated_unpaused_end_play_output[7] = state.tick_counter;
	integrated_unpaused_end_play_output[8] = state.world.info.current_board;
	integrated_unpaused_end_play_output[9] = state.return_board_id;
	integrated_unpaused_end_play_output[10] = state.world.info.health;
	integrated_unpaused_end_play_output[11] = state.world.info.ammo;
	integrated_unpaused_end_play_output[12] = state.world.info.is_save ? 1 : 0;
	integrated_unpaused_end_play_output[13] = state.board.stat_count;
	integrated_unpaused_end_play_output[14] = state.board.stats[0].x;
	integrated_unpaused_end_play_output[15] = state.board.stats[0].y;
	integrated_unpaused_end_play_output[16] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
	integrated_unpaused_end_play_output[17] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
	integrated_unpaused_end_play_output[18] = state.sound.block_queueing ? 1 : 0;
	integrated_unpaused_end_play_output[19] = state.sound.buffer_pos + 1;
	integrated_unpaused_end_play_output[20] = state.sound.buffer_len;
	integrated_unpaused_end_play_output[21] = state.sound.current_priority;
	integrated_unpaused_end_play_output[22] = state.world.info.torch_ticks;
	integrated_unpaused_end_play_output[23] = state.world.info.energizer_ticks;
	return 0;
}

uint32_t integrated_unpaused_end_play_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_unpaused_end_play_output;
}

int32_t integrated_unpaused_end_play_output_count(void) {
	return 24;
}

int32_t run_integrated_refused_end_play_loop_checks(int32_t world_length) {
	int scenario, tick_steps;
	if (world_length <= 0 || world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 60;
	memset(integrated_refused_end_play_loop_output, 0, sizeof(integrated_refused_end_play_loop_output));
	for (scenario = 0; scenario < 2; scenario++) {
		zoo_io_handle world_handle;
		zoo_tick_retval tick_result;
		int result;
		memset(&state, 0, sizeof(state));
		memset(&video, 0, sizeof(video));
		memset(&integrated_title_world_io, 0, sizeof(integrated_title_world_io));
		video.func_write = test_video_write;
		integrated_title_world_length = world_length;
		integrated_title_world_io.read_only = true;
		integrated_title_world_io.func_open_file = integrated_title_world_open_file;
		state.d_video = &video;
		state.d_io = &integrated_title_world_io;
		state.func_draw_sidebar = test_sidebar_update;
		state.func_random = integrated_gameplay_random;
		state.random_seed = 0;
		state.input.repeat_start = 4;
		state.input.repeat_end = 6;
		state.tick_speed = 0;
		zoo_world_create(&state);
		state.func_random = integrated_gameplay_random;
		state.random_seed = 0;
		world_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) world_length, MODE_READ);
		result = zoo_world_load(&state, &world_handle, false);
		if (world_handle.func_close != NULL) world_handle.func_close(&world_handle);
		if (result != 0 || state.error_value != 0) return 61 - (result != 0 ? result : state.error_value);
		/* ABORTREF.PAS selects the loaded world's current board before BoardChange. */
		state.return_board_id = state.world.info.current_board;
		result = zoo_world_play(&state);
		if (result != 0 || state.error_value != 0) return 62 - (result != 0 ? result : state.error_value);
		/* ABORTREF.PAS resets this sound state after BoardEnter and before the
		   paused player loop, exactly as the accepted-abort loop probe does. */
		zoo_sound_state_init(&state.sound);
		state.sound.enabled = false;
		state.sound.current_priority = -1;
		/* Both N and Escape refuse the first prompt. The original loop then
		   advances one zero-duration boundary before the scripted follow-up. */
		zoo_game_resolve_end_play(&state, false, true);
		/* This harness uses an explicit logical clock; enable its zero-time tape. */
		force_elapsed_for_tick_check = true;
		/* zoo_world_play can leave one board-enter transition callback pending.
		   Drain that actual shared callback, then run through the zero-duration
		   paused cycle until the scheduler resets the stat cursor. */
		for (tick_steps = 0; tick_steps < 8 && state.current_stat_tick != 0; tick_steps++) {
			tick_result = zoo_tick(&state);
			if (state.error_value != 0) {
				force_elapsed_for_tick_check = false;
				return 63;
			}
			if (state.current_stat_tick != 0 && tick_result != RETURN_IMMEDIATE
				&& tick_result != RETURN_NEXT_CYCLE) {
				force_elapsed_for_tick_check = false;
				return 64;
			}
		}
		force_elapsed_for_tick_check = false;
		if (state.current_stat_tick != 0 || tick_result != RETURN_IMMEDIATE) {
			return 65;
		}
		/* This Escape is the environmental input tape inserted immediately
		   after the Pascal scheduler's cycle-boundary InputUpdate. */
		zoo_input_key_press(&state.input, 27);
		tick_result = zoo_tick(&state);
		if (tick_result != RETURN_NEXT_CYCLE || state.error_value != 0 || state.input.key_pressed != 27) return 66;
		zoo_game_resolve_end_play(&state, true, true);
		tick_result = zoo_tick(&state);
		if (tick_result != RETURN_NEXT_CYCLE || state.error_value != 0) return 67;
		integrated_refused_end_play_loop_output[scenario][0] = state.game_play_exit_requested ? 1 : 0;
		integrated_refused_end_play_loop_output[scenario][1] = state.game_paused ? 1 : 0;
		integrated_refused_end_play_loop_output[scenario][2] = state.input.key_pressed;
		integrated_refused_end_play_loop_output[scenario][3] = state.input.key_buffer_count;
		integrated_refused_end_play_loop_output[scenario][4] = state.current_tick;
		integrated_refused_end_play_loop_output[scenario][5] = state.current_stat_tick;
		integrated_refused_end_play_loop_output[scenario][6] = state.tick_duration;
		integrated_refused_end_play_loop_output[scenario][7] = state.tick_counter;
		integrated_refused_end_play_loop_output[scenario][8] = state.world.info.current_board;
		integrated_refused_end_play_loop_output[scenario][9] = state.return_board_id;
		integrated_refused_end_play_loop_output[scenario][10] = state.world.info.health;
		integrated_refused_end_play_loop_output[scenario][11] = state.world.info.ammo;
		integrated_refused_end_play_loop_output[scenario][12] = state.world.info.is_save ? 1 : 0;
		integrated_refused_end_play_loop_output[scenario][13] = state.board.stat_count;
		integrated_refused_end_play_loop_output[scenario][14] = state.board.stats[0].x;
		integrated_refused_end_play_loop_output[scenario][15] = state.board.stats[0].y;
		integrated_refused_end_play_loop_output[scenario][16] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].element;
		integrated_refused_end_play_loop_output[scenario][17] = state.board.tiles[state.board.stats[0].x][state.board.stats[0].y].color;
		integrated_refused_end_play_loop_output[scenario][18] = state.sound.block_queueing ? 1 : 0;
		integrated_refused_end_play_loop_output[scenario][19] = state.sound.buffer_pos + 1;
		integrated_refused_end_play_loop_output[scenario][20] = state.sound.buffer_len;
		integrated_refused_end_play_loop_output[scenario][21] = state.sound.current_priority;
	}
	return 0;
}

uint32_t integrated_refused_end_play_loop_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_refused_end_play_loop_output;
}

int32_t integrated_refused_end_play_loop_output_count(void) {
	return 44;
}

uint32_t integrated_end_play_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_end_play_output;
}

int32_t integrated_end_play_output_rows(void) {
	return 7;
}

int32_t run_integrated_title_quit_checks(void) {
	int32_t row;
	memset(integrated_title_quit_output, 0, sizeof(integrated_title_quit_output));
	for (row = 0; row < 3; row++) {
		memset(&state, 0, sizeof(state));
		memset(&video, 0, sizeof(video));
		state.d_video = &video;
		state.func_draw_sidebar = test_sidebar_update;
		state.func_random = integrated_gameplay_random;
		state.random_seed = 0;
		zoo_world_create(&state);
		zoo_game_start(&state, GS_TITLE);
		zoo_game_resolve_title_quit(&state, row == 0);
		integrated_title_quit_output[row][0] = row + 1;
		integrated_title_quit_output[row][1] = state.game_title_exit_requested ? 1 : 0;
	}
	return 0;
}

uint32_t integrated_title_quit_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_title_quit_output;
}

int32_t integrated_title_quit_output_rows(void) {
	return 3;
}

static int32_t run_integrated_title_restore_replay(int32_t save_length, bool capture_cancel) {
	int32_t calls;
	int16_t previous_tick;
	zoo_tick_retval tick_result;
	zoo_io_handle save_handle;
	int32_t checkpoint_index;
	int result;

	if (save_length <= 0 || save_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 30;
	integrated_gameplay_capture_reset();
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	state.input.repeat_start = 4;
	state.input.repeat_end = 6;
	state.tick_speed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_game_start(&state, GS_TITLE);
	state.input.key_pressed = '\r'; /* TextWindowSelect accepts the chosen .SAV row with Enter. */
	integrated_schedule_enabled = true;
	integrated_configured_tick_speed = 0;
	integrated_elapsed_nanos = 0;
	integrated_fixed_clock_enabled = false;
	force_elapsed_for_tick_check = true;
	checkpoint_index = 0;
	if (capture_cancel) {
		/* The Pascal title monitor is already displaying the loaded first board
		   when the file selector is cancelled. Seed that same live state from
		   the Pascal-generated save, then restore the pre-save menu counters. */
		save_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) save_length, MODE_READ);
		result = zoo_world_load(&state, &save_handle, false);
		if (save_handle.func_close != NULL) save_handle.func_close(&save_handle);
		if (result != 0 || state.error_value != 0) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 38 - (result != 0 ? result : state.error_value);
		}
		state.world.info.health = 1;
		state.world.info.ammo = 99;
		/* TextWindowSelect consumes Escape; the menu itself is a presentation
		   adapter, so no Escape key remains in engine input at checkpoint X. */
		state.input.key_pressed = 0;
		/* GameTitleLoop has completed one monitor cycle before it opens the
		   selector. Advance the shared engine through that same zero-speed cycle. */
		previous_tick = state.current_tick;
		for (calls = 0; calls < 1000; calls++) {
			tick_result = zoo_tick(&state);
			if (tick_result == ERROR) {
				force_elapsed_for_tick_check = false;
				integrated_schedule_enabled = false;
				return 40 - state.error_value;
			}
			if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
		}
		if (calls == 1000) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 41;
		}
		/* The title menu's R handler exits its monitor GamePlayLoop before the
		   selector is displayed; that platform-owned handoff leaves this flag set. */
		state.game_play_exit_requested = true;
		if (!capture_integrated_gameplay_snapshot(checkpoint_index++, 'X', 0)) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 42;
		}
		/* Retrying the title-menu R route starts a second monitor GamePlayLoop,
		   consuming its own Random(100) and logical-clock poll before the restored
		   player loop starts. */
		state.current_tick = integrated_gameplay_random(&state, 100);
		state.current_stat_tick = state.board.stat_count + 1;
		state.game_play_exit_requested = false;
		integrated_elapsed_nanos = 50000000;
		previous_tick = state.current_tick;
		for (calls = 0; calls < 1000; calls++) {
			tick_result = zoo_tick(&state);
			if (tick_result == ERROR) {
				force_elapsed_for_tick_check = false;
				integrated_schedule_enabled = false;
				return 43 - state.error_value;
			}
			if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
		}
		if (calls == 1000) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 44;
		}
		state.game_play_exit_requested = true;
	}
	save_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) save_length, MODE_READ);
	state.input.key_pressed = '\r'; /* The retried TextWindowSelect accepts the chosen .SAV row. */
	result = zoo_world_restore(&state, &save_handle);
	if (save_handle.func_close != NULL) save_handle.func_close(&save_handle);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 31 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(checkpoint_index++, 'P', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 32;
	}
	/* The compiled Pascal title-R replay polls 5 then 10 hsecs before its first
	   paused cycle boundary. Seed the production clock tape so its two polls
	   reach the same logical boundary independent of host polling cadence. */
	/* A cancelled/retried title selection has already consumed one monitor
	   cycle, so continue its clock tape rather than restarting at 5 hsecs. */
	integrated_elapsed_nanos = capture_cancel ? 110000000 : 50000000;
	previous_tick = state.current_tick;
	for (calls = 0; calls < 1000; calls++) {
		tick_result = zoo_tick(&state);
		if (tick_result == ERROR) {
			force_elapsed_for_tick_check = false;
			integrated_schedule_enabled = false;
			return 33 - state.error_value;
		}
		if (state.current_stat_tick == 0 && state.current_tick != previous_tick) break;
	}
	if (calls == 1000) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 34;
	}
	state.game_play_exit_requested = true;
	if (!capture_integrated_gameplay_snapshot(checkpoint_index++, 'C', 1)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 35;
	}
	result = zoo_world_return_title(&state);
	if (result != 0 || state.error_value != 0) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 36 - (result != 0 ? result : state.error_value);
	}
	if (!capture_integrated_gameplay_snapshot(checkpoint_index, 'T', 0)) {
		force_elapsed_for_tick_check = false;
		integrated_schedule_enabled = false;
		return 37;
	}
	force_elapsed_for_tick_check = false;
	integrated_schedule_enabled = false;
	return 0;
}

int32_t run_integrated_title_restore_checks(int32_t save_length) {
	return run_integrated_title_restore_replay(save_length, false);
}

int32_t run_integrated_title_restore_retry_checks(int32_t save_length) {
	return run_integrated_title_restore_replay(save_length, true);
}

static void integrated_title_restore_failure_append(int32_t value) {
	if (integrated_title_restore_failure_field_count_value < INTEGRATED_TITLE_RESTORE_FAILURE_FIELD_CAPACITY) {
		integrated_title_restore_failure_fields[integrated_title_restore_failure_field_count_value++] = value;
	}
}

int32_t run_integrated_title_restore_failure_checks(int32_t save_length) {
	zoo_io_handle save_handle;
	int result;
	int16_t ix, iy;
	zoo_stat *player;

	if (save_length < 0 || save_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 38;
	integrated_gameplay_capture_reset();
	memset(integrated_title_restore_failure_fields, 0,
		sizeof(integrated_title_restore_failure_fields));
	integrated_title_restore_failure_field_count_value = 0;
	integrated_title_restore_failure_error_value = 0;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar_update;
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_world_create(&state);
	state.func_random = integrated_gameplay_random;
	state.random_seed = 0;
	zoo_game_start(&state, GS_TITLE);
	state.input.key_pressed = '\r';
	save_handle = zoo_io_open_file_mem(integrated_demo_world_bytes, (size_t) save_length, MODE_READ);
	result = zoo_world_restore(&state, &save_handle);
	if (save_handle.func_close != NULL) save_handle.func_close(&save_handle);
	integrated_title_restore_failure_error_value = result;

	/* Field 0 corresponds to Pascal GameWorldLoad's Boolean result. */
	integrated_title_restore_failure_append(result == 0 ? 1 : 0);
	integrated_title_restore_failure_append(state.world.board_count);
	integrated_title_restore_failure_append(state.world.board_len[0]);
	integrated_title_restore_failure_append(state.return_board_id);
	integrated_title_restore_failure_append(state.world.info.current_board);
	integrated_title_restore_failure_append(state.world.info.ammo);
	integrated_title_restore_failure_append(state.world.info.gems);
	integrated_title_restore_failure_append(state.world.info.health);
	integrated_title_restore_failure_append(state.world.info.torches);
	integrated_title_restore_failure_append(state.world.info.torch_ticks);
	integrated_title_restore_failure_append(state.world.info.energizer_ticks);
	integrated_title_restore_failure_append(state.world.info.score);
	integrated_title_restore_failure_append(state.world.info.board_time_sec);
	integrated_title_restore_failure_append(state.world.info.board_time_hsec);
	integrated_title_restore_failure_append(state.world.info.is_save ? 1 : 0);
	integrated_title_restore_failure_append(state.board.stat_count);
	integrated_title_restore_failure_append(state.input.key_pressed);
	player = &state.board.stats[0];
	integrated_title_restore_failure_append(player->x);
	integrated_title_restore_failure_append(player->y);
	integrated_title_restore_failure_append(player->step_x);
	integrated_title_restore_failure_append(player->step_y);
	integrated_title_restore_failure_append(player->cycle);
	integrated_title_restore_failure_append(player->p1);
	integrated_title_restore_failure_append(player->p2);
	integrated_title_restore_failure_append(player->p3);
	integrated_title_restore_failure_append(player->follower);
	integrated_title_restore_failure_append(player->leader);
	integrated_title_restore_failure_append(player->under.element);
	integrated_title_restore_failure_append(player->under.color);
	integrated_title_restore_failure_append(player->data_pos);
	integrated_title_restore_failure_append(player->data_len);
	for (ix = 0; ix < 7; ix++)
		integrated_title_restore_failure_append(state.world.info.keys[ix] ? 1 : 0);
	for (ix = 0; ix <= ZOO_BOARD_WIDTH + 1; ix++) {
		for (iy = 0; iy <= ZOO_BOARD_HEIGHT + 1; iy++) {
			integrated_title_restore_failure_append(state.board.tiles[ix][iy].element);
			integrated_title_restore_failure_append(state.board.tiles[ix][iy].color);
		}
	}
	return 0;
}

uint32_t integrated_title_restore_failure_fields_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_title_restore_failure_fields;
}

int32_t integrated_title_restore_failure_field_count(void) {
	return integrated_title_restore_failure_field_count_value;
}

int32_t integrated_title_restore_failure_error(void) {
	return integrated_title_restore_failure_error_value;
}

int32_t run_integrated_gameplay_checks(void) {
	static const char script[] = "#GIVE GEMS 1\r#IDLE\r";
	static const char script2[] = "#GIVE AMMO 1\r#IDLE\r";
	int16_t stat_id;
	int result;

	integrated_gameplay_capture_reset();
	/* Match the Pascal fixture's E_PLAYER marker before its loaded snapshot. */
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.gems = 0;
	state.world.info.ammo = 0;
	state.world.info.score = 0;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[6][5].element = ZOO_E_BOULDER;
	state.board.tiles[6][5].color = 0x0E;
	state.board.tiles[7][5].element = ZOO_E_EMPTY;
	state.board.tiles[7][5].color = 0x70;
	zoo_stat_add(&state, 20, 5, ZOO_E_OBJECT, 0x0A, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 20, 5);
	if (stat_id != 1) return 1;
	state.board.stats[stat_id].data = (char *) script;
	state.board.stats[stat_id].data_len = (int16_t) (sizeof(script) - 1);
	state.board.stats[stat_id].data_pos = 0;
	zoo_stat_add(&state, 25, 5, ZOO_E_OBJECT, 0x0A, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 25, 5);
	if (stat_id != 2) return 2;
	state.board.stats[stat_id].data = (char *) script2;
	state.board.stats[stat_id].data_len = (int16_t) (sizeof(script2) - 1);
	state.board.stats[stat_id].data_pos = 0;
	result = integrated_gameplay_run_ticks("66", 2, NULL, 0, 6, false, false, false, false);
	if (result != 0) return result;
	return state.world.info.ammo == 1 && state.world.info.gems == 1 ? 0 : 20;
}

uint32_t integrated_demo_world_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_demo_world_bytes;
}

int32_t integrated_demo_world_bytes_capacity(void) {
	return INTEGRATED_GAMEPLAY_SAVE_CAPACITY;
}

int32_t run_integrated_demo_gameplay_checks(int32_t demo_world_length) {
	zoo_io_handle demo_handle;
	int result;
	if (demo_world_length <= 0 || demo_world_length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 30;
	integrated_gameplay_capture_reset();
	zoo_world_create(&state);
	demo_handle = zoo_io_open_file_mem(integrated_demo_world_bytes,
		(size_t) demo_world_length, MODE_READ);
	result = zoo_world_load(&state, &demo_handle, false);
	if (result != 0) return 31;
	/* Match DEMOINT.PAS: the caller selects the loaded world's current board. */
	state.return_board_id = state.world.info.current_board;
	zoo_board_change(&state, state.return_board_id);
	if (state.error_value != 0) return 32;
	zoo_board_enter(&state);
	state.game_state = GS_PLAY;
	state.game_paused = true;
	state.game_play_exit_requested = false;
	result = integrated_gameplay_run_ticks("666666", 6, NULL, 0, 6, false, false, false, false);
	return result;
}

int32_t run_integrated_wall_pusher_duplicator_checks(void) {
	static const char duplicated_object_script[] = "#GIVE GEMS 1\r#IDLE\r";
	int16_t stat_id;
	int result;

	integrated_gameplay_capture_reset();
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.gems = 0;
	state.world.info.ammo = 0;
	state.world.info.score = 0;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[6][5].element = ZOO_E_EMPTY;
	state.board.tiles[6][5].color = 0x70;
	state.board.tiles[7][5].element = ZOO_E_BOULDER;
	state.board.tiles[7][5].color = 0x0E;
	state.board.tiles[8][5].element = ZOO_E_EMPTY;
	state.board.tiles[8][5].color = 0x70;
	state.board.tiles[9][5].element = ZOO_E_SOLID;
	state.board.tiles[9][5].color = 0x0F;

	/* Preserve the original stat order: object, two pushers, duplicator. */
	zoo_stat_add(&state, 21, 15, ZOO_E_OBJECT, 0x0A, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 21, 15);
	if (stat_id != 1) return 40;
	state.board.stats[stat_id].data = (char *) duplicated_object_script;
	state.board.stats[stat_id].data_len = (int16_t) (sizeof(duplicated_object_script) - 1);
	state.board.stats[stat_id].data_pos = 0;

	zoo_stat_add(&state, 10, 10, ZOO_E_PUSHER, 0x0F, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 10, 10);
	if (stat_id != 2) return 41;
	state.board.stats[stat_id].step_x = 1;
	zoo_stat_add(&state, 11, 10, ZOO_E_PUSHER, 0x0F, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 11, 10);
	if (stat_id != 3) return 42;
	state.board.stats[stat_id].step_x = 1;
	state.board.tiles[12][10].element = ZOO_E_BOULDER;
	state.board.tiles[12][10].color = 0x0E;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0x70;
	state.board.tiles[14][10].element = ZOO_E_SOLID;
	state.board.tiles[14][10].color = 0x0F;

	zoo_stat_add(&state, 20, 15, ZOO_E_DUPLICATOR, 0x0E, 1, &zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 20, 15);
	if (stat_id != 4) return 43;
	state.board.stats[stat_id].step_x = 1;
	state.board.stats[stat_id].p1 = 5;
	state.board.stats[stat_id].p2 = 2;
	state.board.tiles[19][15].element = ZOO_E_EMPTY;
	state.board.tiles[19][15].color = 0x70;

	result = integrated_gameplay_run_ticks("666666", 6, NULL, 0, 6, false, false, false, false);
	return result;
}

int32_t run_integrated_combat_key_pickup_checks(void) {
	int16_t lion_id;
	int result;

	integrated_gameplay_capture_reset();
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.ammo = 1;
	state.world.info.gems = 0;
	state.world.info.score = 0;
	state.world.info.keys[3] = false;
	state.world.info.io_key_bytes[3] = 0;
	state.board.info.max_shots = 2;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[6][5].element = ZOO_E_KEY;
	state.board.tiles[6][5].color = 4;
	state.board.tiles[8][5].element = ZOO_E_GEM;
	state.board.tiles[8][5].color = zoo_element_defs[ZOO_E_GEM].color;
	zoo_stat_add(&state, 7, 5, ZOO_E_LION, zoo_element_defs[ZOO_E_LION].color, 0,
		&zoo_stat_template_default);
	lion_id = zoo_stat_get_id(&state, 7, 5);
	if (lion_id != 1) return 40;
	state.board.stats[lion_id].cycle = 0;
	state.board.stats[lion_id].under.element = ZOO_E_EMPTY;
	state.board.stats[lion_id].under.color = 0;
	state.board.tiles[9][5].element = ZOO_E_DOOR;
	state.board.tiles[9][5].color = 0x4F;
	state.board.tiles[10][5].element = ZOO_E_AMMO;
	state.board.tiles[10][5].color = zoo_element_defs[ZOO_E_AMMO].color;
	state.board.tiles[11][5].element = ZOO_E_AMMO;
	state.board.tiles[11][5].color = zoo_element_defs[ZOO_E_AMMO].color;

	result = integrated_gameplay_run_ticks(NULL, 0, "RFRRRRRR", 8, 7, false, false, false, false);
	if (result != 0) return result;
	if (state.board.stats[0].x != 11 || state.board.stats[0].y != 5) return 41;
	if (state.world.info.ammo != 10) return 100 + state.world.info.ammo;
	if (state.world.info.gems != 1) return 200 + state.world.info.gems;
	if (state.world.info.health != 101) return 300 + state.world.info.health;
	if (state.world.info.keys[3]) return 400;
	if (state.world.info.score != 10) return 500 + state.world.info.score;
	if (state.board.stat_count != 1) return 600 + state.board.stat_count;
	if (state.board.tiles[6][5].element != ZOO_E_EMPTY
			|| state.board.tiles[7][5].element != ZOO_E_EMPTY
			|| state.board.tiles[8][5].element != ZOO_E_EMPTY
			|| state.board.tiles[9][5].element != ZOO_E_EMPTY
			|| state.board.tiles[10][5].element != ZOO_E_EMPTY
			|| state.board.tiles[11][5].element != ZOO_E_PLAYER) return 43;
	return 0;
}

int32_t run_integrated_script_stat_order_checks(void) {
	static char first_script[] = "#SET FIRST\r#GIVE GEMS 1\r#END\r";
	static char second_script[] = "#IF FIRST #GIVE AMMO 1\r#END\r";
	char *first_data;
	char *second_data;
	uint32_t first_offset;
	uint32_t second_offset;
	int16_t first_id;
	int16_t second_id;
	int result;

	integrated_gameplay_capture_reset();
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.gems = 0;
	state.world.info.ammo = 0;
	state.world.info.score = 0;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;

	/* Insert the farther-right object first; execution must retain stat order. */
	zoo_stat_add(&state, 20, 5, ZOO_E_OBJECT, 0x0A,
		1, &zoo_stat_template_default);
	first_id = zoo_stat_get_id(&state, 20, 5);
	if (first_id != 1) return 40;
	first_data = zoo_board_data_heap_alloc(&state.board, (uint32_t) (sizeof(first_script) - 1), &first_offset);
	if (first_data == NULL) return 42;
	memcpy(first_data, first_script, sizeof(first_script) - 1);
	state.board.stats[first_id].data = first_data;
	state.board.stats[first_id].data_len = (int16_t) (sizeof(first_script) - 1);
	state.board.stats[first_id].data_pos = 0;
	state.board.stats[first_id].data_in_heap = true;
	state.board.stats[first_id].data_heap_offset = first_offset;

	zoo_stat_add(&state, 10, 5, ZOO_E_OBJECT, 0x0A,
		1, &zoo_stat_template_default);
	second_id = zoo_stat_get_id(&state, 10, 5);
	if (second_id != 2) return 41;
	second_data = zoo_board_data_heap_alloc(&state.board, (uint32_t) (sizeof(second_script) - 1), &second_offset);
	if (second_data == NULL) return 43;
	memcpy(second_data, second_script, sizeof(second_script) - 1);
	state.board.stats[second_id].data = second_data;
	state.board.stats[second_id].data_len = (int16_t) (sizeof(second_script) - 1);
	state.board.stats[second_id].data_pos = 0;
	state.board.stats[second_id].data_in_heap = true;
	state.board.stats[second_id].data_heap_offset = second_offset;

	result = integrated_gameplay_run_ticks("66", 2, NULL, 0, 6, false, false, false, false);
	if (result != 0) return result;
	return 0;
}

int32_t run_integrated_board_neighbor_passage_checks(void) {
	int16_t stat_id, i, random_index;
	uint16_t swap;
	int result;

	integrated_gameplay_capture_reset();
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		random_index = integrated_gameplay_random(&state, ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT);
		swap = state.transition_order[random_index];
		state.transition_order[random_index] = state.transition_order[i];
		state.transition_order[i] = swap;
	}
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	state.world.board_count = 2;
	state.world.board_data[1] = NULL;
	state.world.board_data[2] = NULL;
	state.world.board_len[1] = 0;
	state.world.board_len[2] = 0;
	state.world.board_external[1] = false;
	state.world.board_external[2] = false;
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.ammo = 0;
	state.world.info.gems = 0;
	state.world.info.score = 0;
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.tiles[1][5].element = ZOO_E_EMPTY;
	state.board.tiles[1][5].color = 0;
	state.board.stats[0].x = 2;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[2][5].element = ZOO_E_PLAYER;
	state.board.tiles[2][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.info.neighbor_boards[2] = 1;
	if (zoo_board_close(&state) != 0) return 40;

	state.world.info.current_board = 1;
	zoo_board_create(&state);
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.stats[0].x = 60;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[60][5].element = ZOO_E_PLAYER;
	state.board.tiles[60][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	zoo_stat_add(&state, 59, 5, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 59, 5);
	if (stat_id != 1) return 41;
	state.board.stats[stat_id].p3 = 2;
	if (zoo_board_close(&state) != 0) return 42;

	state.world.info.current_board = 2;
	zoo_board_create(&state);
	state.board.tiles[23][17].element = ZOO_E_EMPTY;
	state.board.tiles[23][17].color = 0;
	zoo_stat_add(&state, 20, 15, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	zoo_stat_add(&state, 22, 17, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	if (zoo_board_close(&state) != 0) return 43;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 44;
	state.game_state = GS_PLAY;
	/* The pause cursor can redraw its unchanged glyph on extra logical polls.
	   The replay records actual cell changes and reports these idempotent writes separately. */
	integrated_gameplay_cell_coalesce_idempotent_writes = true;
	result = integrated_gameplay_run_ticks(NULL, 0, "LLLR", 4, 6, true, true, true, false);
	if (result != 0) return result;
	if (state.world.info.current_board != 2
			|| state.board.stats[0].x != 23 || state.board.stats[0].y != 17
			|| state.board.stat_count != 2 || state.game_paused) return 45;
	return 0;
}

#ifdef ZZT_INTEGRATED_GAMEPLAY_ONLY
static void integrated_board_edge_capture(int row) {
	int16_t x = state.board.stats[0].x;
	int16_t y = state.board.stats[0].y;
	int32_t *out = integrated_board_edge_actual_output[row];
	out[0] = state.world.info.current_board;
	out[1] = x;
	out[2] = y;
	out[3] = state.board.tiles[x][y].element;
	out[4] = state.input.delta_x;
	out[5] = state.input.delta_y;
	out[6] = state.board.info.start_player_x;
	out[7] = state.board.info.start_player_y;
	out[8] = state.world.info.board_time_sec;
	out[9] = state.game_paused ? 1 : 0;
}

static int integrated_board_edge_configure_target(int16_t element_at_entry,
		bool player_at_entry) {
	int result;
	zoo_board_change(&state, 1);
	if (state.error_value != 0) return 1;
	zoo_board_create(&state);
	if (player_at_entry) {
		state.board.tiles[30][12].element = ZOO_E_EMPTY;
		state.board.tiles[30][12].color = 0;
		state.board.stats[0].x = 30;
		state.board.stats[0].y = 25;
		state.board.tiles[30][25].element = ZOO_E_PLAYER;
		state.board.tiles[30][25].color = zoo_element_defs[ZOO_E_PLAYER].color;
	} else {
		state.board.tiles[30][25].element = (uint8_t) element_at_entry;
		state.board.tiles[30][25].color = 0x1F;
	}
	result = zoo_board_close(&state);
	if (result != 0) return 2;
	zoo_board_change(&state, 0);
	return state.error_value == 0 ? 0 : 3;
}

static int integrated_board_edge_run_route(int row, int16_t source_x, int16_t source_y,
		int16_t dx, int16_t dy) {
	int16_t old_x, old_y;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 1;
	state.world.info.board_time_sec = 42;
	state.game_paused = false;
	old_x = state.board.stats[0].x;
	old_y = state.board.stats[0].y;
	state.board.tiles[old_x][old_y].element = ZOO_E_EMPTY;
	state.board.tiles[old_x][old_y].color = 0;
	state.board.stats[0].x = source_x;
	state.board.stats[0].y = source_y;
	state.board.tiles[source_x][source_y].element = ZOO_E_PLAYER;
	state.board.tiles[source_x][source_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.input.delta_x = dx;
	state.input.delta_y = dy;
	zoo_e_board_edge_touch(&state, source_x + dx, source_y + dy, 0,
		&state.input.delta_x, &state.input.delta_y);
	if (state.call_stack.call != NULL) {
		if (zoo_call_stack_tick(&state) != RETURN_IMMEDIATE) return 2;
	}
	if (state.call_stack.call != NULL || state.error_value != 0) return 3;
	integrated_board_edge_capture(row);
	return 0;
}

int32_t run_integrated_board_edge_actual_transition_checks(void) {
	int16_t i, board_id;
	int result;

	integrated_gameplay_capture_reset();
	integrated_capture_first_board_change_checkpoint = false;
	integrated_board_change_checkpoint_captured = false;
	integrated_board_change_checkpoint_failed = false;
	memset(integrated_board_edge_actual_output, 0,
		sizeof(integrated_board_edge_actual_output));
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	if (state.error_value != 0) return 10;
	state.world.board_count = 4;
	state.world.info.current_board = 0;
	zoo_board_create(&state);
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 1;
	state.board.tiles[30][1].element = ZOO_E_PLAYER;
	state.board.tiles[30][1].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.info.neighbor_boards[0] = 1;
	state.board.info.neighbor_boards[1] = 2;
	state.board.info.neighbor_boards[2] = 3;
	state.board.info.neighbor_boards[3] = 4;
	state.board.info.start_player_x = 30;
	state.board.info.start_player_y = 1;
	result = zoo_board_close(&state);
	if (result != 0) return 11;

	for (board_id = 1; board_id <= 4; board_id++) {
		state.world.info.current_board = board_id;
		zoo_board_create(&state);
		if (board_id == 1) state.board.tiles[30][25].element = ZOO_E_EMPTY;
		else if (board_id == 2) state.board.tiles[30][1].element = ZOO_E_EMPTY;
		else if (board_id == 3) state.board.tiles[60][12].element = ZOO_E_EMPTY;
		else state.board.tiles[1][12].element = ZOO_E_EMPTY;
		result = zoo_board_close(&state);
		if (result != 0) return 12 + board_id;
	}
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 20;

	result = integrated_board_edge_run_route(0, 30, 1, 0, -1);
	if (result != 0) return 20 + result;
	result = integrated_board_edge_run_route(1, 30, 25, 0, 1);
	if (result != 0) return 24 + result;
	result = integrated_board_edge_run_route(2, 1, 12, -1, 0);
	if (result != 0) return 28 + result;
	result = integrated_board_edge_run_route(3, 60, 12, 1, 0);
	if (result != 0) return 32 + result;
	result = integrated_board_edge_configure_target(ZOO_E_SOLID, false);
	if (result != 0) return 36 + result;
	result = integrated_board_edge_run_route(4, 30, 1, 0, -1);
	if (result != 0) return 40 + result;
	result = integrated_board_edge_configure_target(ZOO_E_EMPTY, true);
	if (result != 0) return 44 + result;
	result = integrated_board_edge_run_route(5, 30, 1, 0, -1);
	if (result != 0) return 48 + result;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 52;
	state.board.info.neighbor_boards[0] = 0;
	result = zoo_board_close(&state);
	if (result != 0) return 53;
	result = integrated_board_edge_run_route(6, 30, 1, 0, -1);
	if (result != 0) return 54 + result;
	return 0;
}

uint32_t integrated_board_edge_actual_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_board_edge_actual_output;
}

int32_t integrated_board_edge_actual_output_rows(void) {
	return 7;
}

int32_t integrated_board_edge_actual_output_columns(void) {
	return 10;
}
#endif

int32_t run_integrated_dark_room_torch_energizer_timers_death_checks(void) {
	int result;

	integrated_gameplay_capture_reset();
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	/* The Pascal startup transition shuffle advances RandSeed 0 before the loop starts. */
	state.random_seed = (int32_t) 0x240F47C4u;
	state.world.info.health = 10;
	state.world.info.torches = 0;
	state.world.info.torch_ticks = 0;
	state.world.info.energizer_ticks = 0;
	state.world.info.current_board = 0;
	state.board.info.is_dark = true;
	state.board.info.io_is_dark_byte = 1;
	state.board.info.time_limit_sec = 10;
	state.board.info.start_player_x = 5;
	state.board.info.start_player_y = 5;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[6][5].element = ZOO_E_TORCH;
	state.board.tiles[6][5].color = zoo_element_defs[ZOO_E_TORCH].color;
	state.board.tiles[7][5].element = ZOO_E_ENERGIZER;
	state.board.tiles[7][5].color = zoo_element_defs[ZOO_E_ENERGIZER].color;
	state.board.tiles[8][5].element = ZOO_E_SOLID;
	state.board.tiles[8][5].color = zoo_element_defs[ZOO_E_SOLID].color;
	state.board.tiles[40][20].element = ZOO_E_EMPTY;
	state.board.tiles[40][20].color = 0x70;

	/* Report only effective cell changes; identical redraws remain counted separately. */
	integrated_gameplay_cell_coalesce_idempotent_writes = true;
	result = integrated_gameplay_run_ticks(NULL, 0, "RTRN", 4, 120, true, false, false, true);
	return result;
}

int32_t run_integrated_pause_scheduler_checks(void) {
	int result;

	integrated_gameplay_capture_reset();
	/* The Pascal fixture performs ZZT's startup transition-table shuffle before
	   WorldCreate; use its measured post-shuffle seed for comparable Random calls. */
	state.random_seed = (int32_t) 0x240F47C4u;
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.current_board = 0;
	state.board.info.start_player_x = 5;
	state.board.info.start_player_y = 5;
	state.board.stats[0].x = 5;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.tiles[5][5].element = ZOO_E_PLAYER;
	state.board.tiles[5][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	/* Pause blinking can issue cadence-dependent repeated writes; compare the
	   ordered effective screen changes and report identical redraws separately. */
	integrated_gameplay_cell_coalesce_idempotent_writes = true;
	integrated_configured_tick_speed = 6;
	result = integrated_gameplay_run_ticks(NULL, 0, "RPNNRNNN", 8, 5, true, false, false, false);
	if (result != 0) return result;
	if (state.tick_speed != 6 || state.tick_duration != 12
			|| state.game_paused || state.board.stats[0].x != 7 || state.board.stats[0].y != 5) return 46;
	return 0;
}

int32_t run_integrated_save_restore_world_reload_checks(void) {
	int16_t stat_id, i, random_index;
	uint16_t swap;
	int result;

	integrated_gameplay_capture_reset();
	/* Match the Pascal startup transition-table shuffle used by F05. */
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		random_index = integrated_gameplay_random(&state, ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT);
		swap = state.transition_order[random_index];
		state.transition_order[random_index] = state.transition_order[i];
		state.transition_order[i] = swap;
	}
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	state.world.board_count = 2;
	state.world.board_data[1] = NULL;
	state.world.board_data[2] = NULL;
	state.world.board_len[1] = 0;
	state.world.board_len[2] = 0;
	state.world.board_external[1] = false;
	state.world.board_external[2] = false;
	zoo_board_create(&state);
	state.world.info.health = 100;
	state.world.info.ammo = 0;
	state.world.info.gems = 0;
	state.world.info.score = 0;
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.tiles[1][5].element = ZOO_E_EMPTY;
	state.board.tiles[1][5].color = 0;
	state.board.stats[0].x = 2;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].cycle = 1;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[2][5].element = ZOO_E_PLAYER;
	state.board.tiles[2][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.info.neighbor_boards[2] = 1;
	if (zoo_board_close(&state) != 0) return 40;

	state.world.info.current_board = 1;
	zoo_board_create(&state);
	state.board.tiles[30][12].element = ZOO_E_EMPTY;
	state.board.tiles[30][12].color = 0;
	state.board.stats[0].x = 60;
	state.board.stats[0].y = 5;
	state.board.stats[0].step_x = 0;
	state.board.stats[0].step_y = 0;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0;
	state.board.tiles[60][5].element = ZOO_E_PLAYER;
	state.board.tiles[60][5].color = zoo_element_defs[ZOO_E_PLAYER].color;
	zoo_stat_add(&state, 59, 5, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	stat_id = zoo_stat_get_id(&state, 59, 5);
	if (stat_id != 1) return 41;
	state.board.stats[stat_id].p3 = 2;
	if (zoo_board_close(&state) != 0) return 42;

	state.world.info.current_board = 2;
	zoo_board_create(&state);
	state.board.tiles[23][17].element = ZOO_E_EMPTY;
	state.board.tiles[23][17].color = 0;
	zoo_stat_add(&state, 20, 15, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	zoo_stat_add(&state, 22, 17, ZOO_E_PASSAGE, 0x2A, 0,
		&zoo_stat_template_default);
	if (zoo_board_close(&state) != 0) return 43;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 44;
	state.game_state = GS_PLAY;
	integrated_gameplay_cell_coalesce_idempotent_writes = true;
	result = integrated_gameplay_run_ticks(NULL, 0, "LLLR", 4, 6, true, true, true, false);
	if (result != 0) return result;
	if (state.world.info.current_board != 2
			|| state.board.stats[0].x != 23 || state.board.stats[0].y != 17
			|| state.board.stat_count != 2 || state.game_paused) return 45;
	return 0;
}

int32_t run_integrated_editor_brd_roundtrip_checks(void) {
	int16_t i, random_index;
	uint16_t swap;
	size_t body_length = 0;
	zoo_editor_brd_transfer_outcome outcome = ZOO_EDITOR_BRD_TRANSFER_IMPORTED;
	int result;

	integrated_gameplay_capture_reset();
	memset(integrated_editor_brd_bytes, 0, sizeof(integrated_editor_brd_bytes));
	integrated_editor_brd_length_value = 0;
	/* Match Pascal startup: GenerateTransitionTable runs before WorldCreate. */
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		random_index = integrated_gameplay_random(&state, ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT);
		swap = state.transition_order[random_index];
		state.transition_order[random_index] = state.transition_order[i];
		state.transition_order[i] = swap;
	}
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	/* Match a world with a created playable board 1 before entering EditorLoop. */
	result = zoo_board_close(&state);
	if (result != 0) return 60;
	state.world.board_count = 1;
	state.world.info.current_board = 1;
	state.world.board_len[1] = 0;
	state.world.board_data[1] = NULL;
	state.world.board_external[1] = false;
	zoo_board_create(&state);
	zoo_io_pstring_assign_pascal(state.board.name, sizeof(state.board.name) - 1,
		state.board.io_name_data, &state.board.io_name_length,
		&state.board.io_name_valid, "ROOM", 4);
	/* This is the exact text tile produced by EditorLoop's F4 text-entry path. */
	state.board.tiles[31][12].element = ZOO_E_TEXT_MIN + 5;
	state.board.tiles[31][12].color = (uint8_t) 'A';
	if (zoo_editor_brd_serialize(&state.board, integrated_editor_brd_bytes + 2,
			sizeof(integrated_editor_brd_bytes) - 2, &body_length) != 0) return 61;
	if (body_length > 0xFFFFu || body_length + 2 > sizeof(integrated_editor_brd_bytes)) return 62;
	integrated_editor_brd_bytes[0] = (uint8_t) body_length;
	integrated_editor_brd_bytes[1] = (uint8_t) (body_length >> 8);
	integrated_editor_brd_length_value = (int32_t) body_length + 2;
	result = zoo_editor_brd_transfer(&state, integrated_editor_brd_bytes,
		(size_t) integrated_editor_brd_length_value, &outcome);
	if (result != 0 || outcome != ZOO_EDITOR_BRD_TRANSFER_IMPORTED) return 63;
	if (state.board.name[0] != 'R' || state.board.name[1] != 'O'
			|| state.board.name[2] != 'O' || state.board.name[3] != 'M'
			|| state.board.tiles[31][12].element != ZOO_E_TEXT_MIN + 5
			|| state.board.tiles[31][12].color != (uint8_t) 'A') return 64;
	zoo_board_enter(&state);
	state.game_state = GS_PLAY;
	state.game_paused = true;
	state.game_play_exit_requested = false;
	return integrated_gameplay_run_ticks("888888", 6, NULL, 0, 6,
		false, false, false, true);
}

uint32_t integrated_editor_brd_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_editor_brd_bytes;
}

int32_t integrated_editor_brd_bytes_length(void) {
	return integrated_editor_brd_length_value;
}

uint32_t integrated_f10_bad_world_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_f10_bad_world_bytes;
}

int32_t integrated_f10_bad_world_bytes_capacity(void) {
	return (int32_t) sizeof(integrated_f10_bad_world_bytes);
}

int32_t run_integrated_f10_checks(int32_t malformed_world_length) {
	zoo_io_handle bad_world_handle;
	uint8_t *entry;
	int16_t i, j, random_index, score_position;
	uint16_t swap;
	int result;
	static const uint8_t name[] = "KERRY";

	if (malformed_world_length != (int32_t) sizeof(integrated_f10_bad_world_bytes)) return 70;
	integrated_gameplay_capture_reset();
	integrated_f10_bad_world_load_result_value = -99;
	memset(&integrated_f10_high_score_table, 0, sizeof(integrated_f10_high_score_table));
	memset(integrated_f10_high_score_save_bytes, 0, sizeof(integrated_f10_high_score_save_bytes));
	/* Match the Pascal startup order before the failed startup-world load. */
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		state.transition_order[i] = (uint16_t) i;
	}
	for (i = 0; i < ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT; i++) {
		random_index = integrated_gameplay_random(&state, ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT);
		swap = state.transition_order[random_index];
		state.transition_order[random_index] = state.transition_order[i];
		state.transition_order[i] = swap;
	}
	state.game_state = GS_PLAY;
	zoo_world_create(&state);
	bad_world_handle = zoo_io_open_file_mem(integrated_f10_bad_world_bytes,
		sizeof(integrated_f10_bad_world_bytes), MODE_READ);
	integrated_f10_bad_world_load_result_value = zoo_world_load(&state, &bad_world_handle, false);
	if (integrated_f10_bad_world_load_result_value != ZOO_ERROR_WRONGVER) return 71;
	memset(integrated_title_restore_failure_fields, 0,
		sizeof(integrated_title_restore_failure_fields));
	integrated_title_restore_failure_field_count_value = 0;
	integrated_title_restore_failure_append(
		integrated_f10_bad_world_load_result_value == 0 ? 1 : 0);
	integrated_title_restore_failure_append(state.world.board_count);
	integrated_title_restore_failure_append(state.world.board_len[0]);
	integrated_title_restore_failure_append(state.return_board_id);
	integrated_title_restore_failure_append(state.world.info.current_board);
	integrated_title_restore_failure_append(state.world.info.ammo);
	integrated_title_restore_failure_append(state.world.info.gems);
	integrated_title_restore_failure_append(state.world.info.health);
	integrated_title_restore_failure_append(state.world.info.torches);
	integrated_title_restore_failure_append(state.world.info.torch_ticks);
	integrated_title_restore_failure_append(state.world.info.energizer_ticks);
	integrated_title_restore_failure_append(state.world.info.score);
	integrated_title_restore_failure_append(state.world.info.board_time_sec);
	integrated_title_restore_failure_append(state.world.info.board_time_hsec);
	integrated_title_restore_failure_append(state.world.info.is_save ? 1 : 0);
	integrated_title_restore_failure_append(state.board.stat_count);
	integrated_title_restore_failure_append(state.input.key_pressed);
	{
		zoo_stat *player = &state.board.stats[0];
		integrated_title_restore_failure_append(player->x);
		integrated_title_restore_failure_append(player->y);
		integrated_title_restore_failure_append(player->step_x);
		integrated_title_restore_failure_append(player->step_y);
		integrated_title_restore_failure_append(player->cycle);
		integrated_title_restore_failure_append(player->p1);
		integrated_title_restore_failure_append(player->p2);
		integrated_title_restore_failure_append(player->p3);
		integrated_title_restore_failure_append(player->follower);
		integrated_title_restore_failure_append(player->leader);
		integrated_title_restore_failure_append(player->under.element);
		integrated_title_restore_failure_append(player->under.color);
		integrated_title_restore_failure_append(player->data_pos);
		integrated_title_restore_failure_append(player->data_len);
	}
	for (i = 0; i < 7; i++)
		integrated_title_restore_failure_append(state.world.info.keys[i] ? 1 : 0);
	for (i = 0; i <= ZOO_BOARD_WIDTH + 1; i++) {
		for (j = 0; j <= ZOO_BOARD_HEIGHT + 1; j++) {
			integrated_title_restore_failure_append(state.board.tiles[i][j].element);
			integrated_title_restore_failure_append(state.board.tiles[i][j].color);
		}
	}
	if (integrated_title_restore_failure_field_count_value
			!= 38 + (62 * 27 * 2)) return 76;

	/* GameTitleLoop's failed startup WorldLoad falls back to WorldCreate. */
	zoo_world_create(&state);
	zoo_io_pstring_assign_pascal(state.world.info.name, sizeof(state.world.info.name) - 1,
		state.world.info.io_name_data, &state.world.info.io_name_length,
		&state.world.info.io_name_valid, "F10ROOM", 7);
	state.world.info.health = 0;
	state.world.info.score = 1234;
	zoo_board_enter(&state);
	state.game_state = GS_PLAY;
	state.game_paused = false;
	state.tick_speed = 0;
	integrated_gameplay_initial_paused = false;
	/* Seed observable Pascal shortstring tails, then exercise missing-.HI reset. */
	zoo_high_score_table_init(&integrated_f10_high_score_table);
	for (i = 0; i < ZOO_HIGH_SCORE_COUNT; i++) {
		entry = integrated_f10_high_score_table.bytes
			+ (size_t) i * ZOO_HIGH_SCORE_ENTRY_BYTES;
		entry[0] = ZOO_HIGH_SCORE_NAME_BYTES;
		for (j = 0; j < ZOO_HIGH_SCORE_NAME_BYTES; j++) {
			entry[1 + j] = (uint8_t) ('A' + (((i * 7) + j) % 26));
		}
	}
	if (zoo_high_score_table_load(&integrated_f10_high_score_table, NULL, 0, false)
			!= ZOO_ERROR_INVAL) return 72;
	integrated_gameplay_post_loop_key_pressed = 13;
	result = integrated_gameplay_run_ticks(NULL, 0, NULL, 0, 2,
		false, false, false, true);
	if (result != 0) return result;
	score_position = zoo_high_score_insertion_position(&integrated_f10_high_score_table,
		state.world.info.score);
	if (score_position != 0) return 73;
	result = zoo_high_score_insert_at(&integrated_f10_high_score_table, score_position,
		state.world.info.score, name, sizeof(name) - 1);
	if (result != 0) return 74;
	result = zoo_high_score_table_save(&integrated_f10_high_score_table,
		integrated_f10_high_score_save_bytes, sizeof(integrated_f10_high_score_save_bytes));
	if (result != 0) return 75;
	return 0;
}

int32_t integrated_f10_bad_world_load_result(void) {
	return integrated_f10_bad_world_load_result_value;
}

uint32_t integrated_f10_high_score_save_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_f10_high_score_save_bytes;
}

int32_t integrated_f10_high_score_save_length(void) {
	return (int32_t) sizeof(integrated_f10_high_score_save_bytes);
}

int32_t integrated_gameplay_mutate_for_f08_restore(void) {
	state.world.info.health = 77;
	state.world.info.ammo = 42;
	zoo_board_change(&state, 0);
	if (state.error_value != 0) return 46;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'T', 3)) return 47;
	return 0;
}

int32_t integrated_gameplay_reload_f08_save_from_pascal(int32_t length) {
	zoo_io_handle load_handle;
	if (length <= 0 || length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 48;
	load_handle = zoo_io_open_file_mem(integrated_gameplay_reload_input_bytes,
		(size_t) length, MODE_READ);
	integrated_gameplay_reload_result_value = zoo_world_load(&state, &load_handle, false);
	if (integrated_gameplay_reload_result_value != 0) return 49;
	/* Match SAVEIN.PAS: the caller selects the loaded SAV board before BoardChange. */
	state.return_board_id = state.world.info.current_board;
	zoo_board_change(&state, state.return_board_id);
	if (state.error_value != 0) return 50;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'T', 4)) return 51;
	return 0;
}

int32_t integrated_gameplay_reload_f08_world_from_pascal(int32_t length) {
	zoo_io_handle load_handle;
	if (length <= 0 || length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 52;
	load_handle = zoo_io_open_file_mem(integrated_demo_world_bytes,
		(size_t) length, MODE_READ);
	integrated_gameplay_reload_result_value = zoo_world_load(&state, &load_handle, false);
	if (integrated_gameplay_reload_result_value != 0) return 53;
	/* Match SAVEIN.PAS: the caller selects the loaded ZZT board before BoardChange. */
	state.return_board_id = state.world.info.current_board;
	zoo_board_change(&state, state.return_board_id);
	if (state.error_value != 0) return 54;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'T', 5)) return 55;
	return 0;
}

uint32_t integrated_gameplay_reload_input_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_reload_input_bytes;
}

int32_t integrated_gameplay_reload_input_capacity(void) {
	return INTEGRATED_GAMEPLAY_SAVE_CAPACITY;
}

int32_t integrated_gameplay_reload_from_pascal_save(int32_t length) {
	zoo_io_handle load_handle;
	if (length <= 0 || length > INTEGRATED_GAMEPLAY_SAVE_CAPACITY) return 14;
	load_handle = zoo_io_open_file_mem(integrated_gameplay_reload_input_bytes,
		(size_t) length, MODE_READ);
	integrated_gameplay_reload_result_value = zoo_world_load(&state, &load_handle, false);
	if (integrated_gameplay_reload_result_value != 0) return 15;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'T', 3)) return 16;
	return 0;
}

int32_t integrated_gameplay_finish_roundtrip(void) {
	zoo_io_handle save_handle;
	save_handle = zoo_io_open_file_mem(integrated_gameplay_roundtrip_save_bytes,
		INTEGRATED_GAMEPLAY_SAVE_CAPACITY, MODE_WRITE);
	integrated_gameplay_roundtrip_save_result_value = zoo_world_save(&state, &save_handle);
	integrated_gameplay_roundtrip_save_length_value = (int32_t) save_handle.func_tell(&save_handle);
	if (integrated_gameplay_roundtrip_save_length_value >= INTEGRATED_GAMEPLAY_SAVE_CAPACITY) {
		integrated_gameplay_roundtrip_save_overflow_value = 1;
		return 17;
	}
	if (integrated_gameplay_roundtrip_save_result_value != 0) return 18;
	if (!capture_integrated_gameplay_snapshot(
			integrated_gameplay_snapshot_count_value, 'F', 0)) return 19;
	return 0;
}

uint32_t integrated_gameplay_roundtrip_save_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_roundtrip_save_bytes;
}

int32_t integrated_gameplay_roundtrip_save_length(void) {
	return integrated_gameplay_roundtrip_save_length_value;
}

int32_t integrated_gameplay_roundtrip_save_result(void) {
	return integrated_gameplay_roundtrip_save_result_value;
}

int32_t integrated_gameplay_roundtrip_save_overflow(void) {
	return integrated_gameplay_roundtrip_save_overflow_value;
}

int32_t integrated_gameplay_reload_result(void) {
	return integrated_gameplay_reload_result_value;
}

uint32_t integrated_gameplay_output_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_snapshots[integrated_gameplay_snapshot_count_value - 1];
}

uint32_t integrated_gameplay_snapshots_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_snapshots[0];
}

uint32_t integrated_gameplay_checkpoint_headers_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_checkpoint_headers;
}

uint32_t integrated_gameplay_snapshot_lengths_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_snapshot_lengths;
}

int32_t integrated_gameplay_snapshot_stride(void) {
	return INTEGRATED_GAMEPLAY_MAX_FIELDS;
}

int32_t integrated_gameplay_output_length(void) {
	return integrated_gameplay_snapshot_lengths[integrated_gameplay_snapshot_count_value - 1];
}

int32_t integrated_gameplay_snapshot_count(void) {
	return integrated_gameplay_snapshot_count_value;
}

uint32_t integrated_gameplay_sound_events_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_sound_events;
}

int32_t integrated_gameplay_sound_event_count(void) {
	return integrated_gameplay_sound_event_count_value;
}

int32_t integrated_gameplay_sound_event_overflow(void) {
	return integrated_gameplay_sound_event_overflow_value;
}

int32_t integrated_gameplay_sound_event_stride(void) {
	return INTEGRATED_GAMEPLAY_SOUND_EVENT_STRIDE;
}

uint32_t integrated_gameplay_cell_events_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_cell_events;
}

uint32_t integrated_gameplay_cell_context_events_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_cell_context_events;
}

int32_t integrated_gameplay_cell_context_stride(void) {
	return 8;
}

int32_t integrated_gameplay_cell_idempotent_write_count(void) {
	return integrated_gameplay_cell_idempotent_write_count_value;
}

int32_t integrated_gameplay_cell_event_count(void) {
	return integrated_gameplay_cell_event_count_value;
}

int32_t integrated_gameplay_cell_event_overflow(void) {
	return integrated_gameplay_cell_event_overflow_value;
}

int32_t integrated_gameplay_cell_event_stride(void) {
	return INTEGRATED_GAMEPLAY_CELL_EVENT_STRIDE;
}

uint32_t integrated_gameplay_save_bytes_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_save_bytes;
}

int32_t integrated_gameplay_save_length(void) {
	return integrated_gameplay_save_length_value;
}

int32_t integrated_gameplay_save_result(void) {
	return integrated_gameplay_save_result_value;
}

int32_t integrated_gameplay_save_overflow(void) {
	return integrated_gameplay_save_overflow_value;
}

uint32_t integrated_gameplay_trace_ptr(void) {
	return (uint32_t) (uintptr_t) integrated_gameplay_trace;
}

uint32_t oop_put_push_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_put_push_outputs;
}

int32_t run_oop_put_push_capture_checks(void) {
	static char scripts[2][32] = {
		"#PUT EAST SOLID\r#END\r",
		"#PUT EAST SOLID\r#END\r"
	};
	int case_index;
	for (case_index = 0; case_index < 2; case_index++) {
		int16_t position = 0;
		int output_index = case_index * 71;
		int x, y, stat_id, i;
		memset(&state, 0, sizeof(state));
		for (y = 0; y <= ZOO_BOARD_HEIGHT; y++) {
			for (x = 0; x <= ZOO_BOARD_WIDTH; x++) {
				state.board.tiles[x][y].element = ZOO_E_EMPTY;
				state.board.tiles[x][y].color = 0;
			}
		}
		state.board.stat_count = 2;
		state.current_stat_tick = 1;
		state.board.stats[0] = zoo_stat_template_default;
		state.board.stats[1] = zoo_stat_template_default;
		state.board.stats[2] = zoo_stat_template_default;
		state.board.stats[1].x = 10;
		state.board.stats[1].y = 10;
		state.board.stats[1].cycle = 3;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0;
		state.board.stats[1].data = scripts[case_index];
		state.board.stats[1].data_len = (int16_t) strlen(scripts[case_index]);
		state.board.stats[2].x = 11;
		state.board.stats[2].y = 10;
		state.board.stats[2].cycle = zoo_element_defs[ZOO_E_BOULDER].cycle;
		state.board.stats[2].under.element = ZOO_E_EMPTY;
		state.board.stats[2].under.color = 0;
		state.board.tiles[10][10].element = ZOO_E_OBJECT;
		state.board.tiles[10][10].color = 0x0F;
		state.board.tiles[11][10].element = ZOO_E_BOULDER;
		state.board.tiles[11][10].color = 0x2A;
		state.board.tiles[12][10].color = 0x17;
		if (case_index == 1) {
			state.board.tiles[12][10].element = ZOO_E_SOLID;
			state.board.tiles[12][10].color = 0x0F;
		}
		state.sound.current_priority = -1;
		zoo_oop_execute(&state, 1, &position, "PUT push probe");
		oop_put_push_outputs[output_index++] = (int16_t) (case_index + 1);
		oop_put_push_outputs[output_index++] = position;
		oop_put_push_outputs[output_index++] = state.board.stats[1].data_pos;
		oop_put_push_outputs[output_index++] = state.board.stat_count;
		oop_put_push_outputs[output_index++] = state.current_stat_tick;
		for (x = 10; x <= 13; x++) {
			oop_put_push_outputs[output_index++] = state.board.tiles[x][10].element;
			oop_put_push_outputs[output_index++] = state.board.tiles[x][10].color;
		}
		for (stat_id = 0; stat_id <= 2; stat_id++) {
			if (stat_id <= state.board.stat_count) {
				zoo_stat *stat = &state.board.stats[stat_id];
				oop_put_push_outputs[output_index++] = stat->x;
				oop_put_push_outputs[output_index++] = stat->y;
				oop_put_push_outputs[output_index++] = stat->step_x;
				oop_put_push_outputs[output_index++] = stat->step_y;
				oop_put_push_outputs[output_index++] = stat->cycle;
				oop_put_push_outputs[output_index++] = stat->p1;
				oop_put_push_outputs[output_index++] = stat->p2;
				oop_put_push_outputs[output_index++] = stat->p3;
				oop_put_push_outputs[output_index++] = stat->follower;
				oop_put_push_outputs[output_index++] = stat->leader;
				oop_put_push_outputs[output_index++] = stat->under.element;
				oop_put_push_outputs[output_index++] = stat->under.color;
				oop_put_push_outputs[output_index++] = stat->data_pos;
				oop_put_push_outputs[output_index++] = stat->data_len;
			} else {
				for (i = 0; i < 14; i++) {
					oop_put_push_outputs[output_index++] = -999;
				}
			}
		}
		oop_put_push_outputs[output_index++] = state.sound.current_priority;
		oop_put_push_outputs[output_index++] = state.sound.is_playing ? 1 : 0;
		oop_put_push_outputs[output_index++] = state.sound.buffer_len;
		oop_put_push_outputs[output_index++] = state.sound.buffer_pos + 1;
		for (i = 0; i < 12; i++) {
			oop_put_push_outputs[output_index++] = i < state.sound.buffer_len
				? state.sound.buffer[i]
				: 0;
		}
		if (output_index != ((case_index + 1) * 71)) return 1;
	}
	return 0;
}

uint32_t oop_entry_push_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_entry_push_outputs;
}

int32_t run_oop_entry_push_capture_checks(void) {
	static char scripts[6][32] = {
		"/EAST\r#END\r",
		"?EAST\r#END\r",
		"/EAST\r#END\r",
		"?EAST\r#END\r",
		"#TRY EAST\r#END\r",
		"#TRY EAST #CYCLE 5\r"
	};
	int case_index;
	for (case_index = 0; case_index < 6; case_index++) {
		int16_t position = 0;
		int output_index = case_index * 25;
		int x;
		memset(&state, 0, sizeof(state));
		for (x = 0; x <= ZOO_BOARD_WIDTH; x++) {
			state.board.tiles[x][10].element = ZOO_E_EMPTY;
			state.board.tiles[x][10].color = 0;
		}
		state.board.stat_count = 2;
		state.current_stat_tick = 1;
		state.board.stats[0] = zoo_stat_template_default;
		state.board.stats[1] = zoo_stat_template_default;
		state.board.stats[2] = zoo_stat_template_default;
		state.board.stats[1].x = 10;
		state.board.stats[1].y = 10;
		state.board.stats[1].cycle = 3;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0x70;
		state.board.stats[1].data = scripts[case_index];
		state.board.stats[1].data_len = (int16_t) strlen(scripts[case_index]);
		state.board.stats[2].x = 11;
		state.board.stats[2].y = 10;
		state.board.stats[2].cycle = zoo_element_defs[ZOO_E_BOULDER].cycle;
		state.board.stats[2].under.element = ZOO_E_EMPTY;
		state.board.stats[2].under.color = 0x17;
		state.board.tiles[10][10].element = ZOO_E_OBJECT;
		state.board.tiles[10][10].color = 0x2A;
		state.board.tiles[11][10].element = ZOO_E_BOULDER;
		state.board.tiles[11][10].color = 0x2A;
		state.board.tiles[12][10].color = 0x17;
		state.board.tiles[13][10].color = 0x19;
		if (case_index == 2 || case_index == 3 || case_index == 5) {
			state.board.tiles[12][10].element = ZOO_E_SOLID;
			state.board.tiles[12][10].color = 0x0F;
		}
		zoo_oop_execute(&state, 1, &position, "Directional and TRY push probe");
		oop_entry_push_outputs[output_index++] = (int16_t) (case_index + 1);
		oop_entry_push_outputs[output_index++] = position;
		oop_entry_push_outputs[output_index++] = state.board.stat_count;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].x;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].y;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].data_pos;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].cycle;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].under.element;
		oop_entry_push_outputs[output_index++] = state.board.stats[1].under.color;
		for (x = 10; x <= 13; x++) {
			oop_entry_push_outputs[output_index++] = state.board.tiles[x][10].element;
			oop_entry_push_outputs[output_index++] = state.board.tiles[x][10].color;
		}
		oop_entry_push_outputs[output_index++] = state.board.stats[2].x;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].y;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].step_x;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].step_y;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].cycle;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].data_pos;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].under.element;
		oop_entry_push_outputs[output_index++] = state.board.stats[2].under.color;
		if (output_index != ((case_index + 1) * 25)) return 1;
	}
	return 0;
}

static void capture_element_move_case(int16_t case_id, bool has_stat) {
	int16_t *out = &element_move_outputs[case_id * ELEMENT_MOVE_OUTPUT_STRIDE];
	int16_t x;
	int16_t write_index;
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.force_darkness_off = true;
	state.board.info.is_dark = false;
	state.board.stat_count = has_stat ? 1 : 0;
	state.board.stats[0].x = 10;
	state.board.stats[0].y = 10;
	state.board.stats[0].under.element = ZOO_E_EMPTY;
	state.board.stats[0].under.color = 0x70;
	state.board.stats[1].x = 255;
	state.board.stats[1].y = 255;
	state.board.stats[1].follower = -1;
	state.board.stats[1].leader = -1;
	state.board.tiles[10][10].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].color = zoo_element_defs[ZOO_E_PLAYER].color;
	state.board.tiles[11][10].element = has_stat ? ZOO_E_OBJECT : ZOO_E_BOULDER;
	state.board.tiles[11][10].color = 0x2E;
	state.board.tiles[12][10].element = ZOO_E_EMPTY;
	state.board.tiles[12][10].color = 0x37;
	state.board.tiles[13][10].element = ZOO_E_EMPTY;
	state.board.tiles[13][10].color = 0x19;
	if (has_stat) {
		state.board.stats[1] = zoo_stat_template_default;
		state.board.stats[1].x = 11;
		state.board.stats[1].y = 10;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0x70;
	}
	stat_move_cell_event_count = 0;
	stat_move_cell_event_overflow = 0;
	stat_move_cell_capture_enabled = 1;
	zoo_element_move(&state, 11, 10, 12, 10);
	stat_move_cell_capture_enabled = 0;
	*out++ = case_id + 1;
	*out++ = has_stat ? 1 : 0;
	*out++ = state.board.stat_count;
	*out++ = state.board.stats[0].x;
	*out++ = state.board.stats[0].y;
	*out++ = state.board.stats[1].x;
	*out++ = state.board.stats[1].y;
	*out++ = state.board.stats[1].under.element;
	*out++ = state.board.stats[1].under.color;
	for (x = 10; x <= 13; x++) {
		*out++ = state.board.tiles[x][10].element;
		*out++ = state.board.tiles[x][10].color;
	}
	*out++ = stat_move_cell_event_count;
	for (write_index = 0; write_index < ELEMENT_MOVE_WRITE_CAPACITY; write_index++) {
		int base = write_index * 4;
		if (write_index < stat_move_cell_event_count) {
			*out++ = stat_move_cell_events[base];
			*out++ = stat_move_cell_events[base + 1];
			*out++ = stat_move_cell_events[base + 2];
			*out++ = stat_move_cell_events[base + 3];
		} else {
			*out++ = -1;
			*out++ = -1;
			*out++ = -1;
			*out++ = -1;
		}
	}
}

int32_t run_element_move_capture_checks(void) {
	capture_element_move_case(0, true);
	if (stat_move_cell_event_overflow) return 1;
	capture_element_move_case(1, false);
	if (stat_move_cell_event_overflow) return 2;
	if (element_move_outputs[0] != 1 || element_move_outputs[ELEMENT_MOVE_OUTPUT_STRIDE] != 2) return 3;
	return 0;
}

uint32_t element_move_output_ptr(void) {
	return (uint32_t) (uintptr_t) element_move_outputs;
}

int32_t element_move_output_count(void) {
	return ELEMENT_MOVE_CASE_COUNT * ELEMENT_MOVE_OUTPUT_STRIDE;
}

int32_t run_spinning_gun_cell_capture_checks(void) {
	static const int16_t cases[SPINNING_GUN_CELL_CASE_COUNT][6] = {
		{10, 20, 12, 10, 8, 1},
		{20, 10, 10, 12, 8, 1},
		{30, 20, 12, 10, 8, 1},
		{10, 20, 12, 10, 0, 1},
		{20, 10, 10, 12, 0, 1},
		{10, 20, 12, 10, 0, 129},
		{10, 20, 12, 10, 0, 0},
	};
	int case_index;
	for (case_index = 0; case_index < SPINNING_GUN_CELL_CASE_COUNT; case_index++) {
		int16_t player_x = cases[case_index][0];
		int16_t player_y = cases[case_index][1];
		int16_t gun_x = cases[case_index][2];
		int16_t gun_y = cases[case_index][3];
		int offset = case_index * 5;
		reset_movement_state("");
		state.func_random = integrated_gameplay_random;
		state.random_seed = 0;
		state.board.stat_count = 1;
		state.board.stats[0].x = player_x;
		state.board.stats[0].y = player_y;
		state.board.stats[0].cycle = 1;
		state.board.stats[0].under.element = ZOO_E_EMPTY;
		state.board.stats[0].under.color = 0x70;
		state.board.tiles[player_x][player_y].element = ZOO_E_PLAYER;
		state.board.tiles[player_x][player_y].color = zoo_element_defs[ZOO_E_PLAYER].color;
		memset(&state.board.stats[1], 0, sizeof(state.board.stats[1]));
		state.board.stats[1].x = gun_x;
		state.board.stats[1].y = gun_y;
		state.board.stats[1].p1 = cases[case_index][4];
		state.board.stats[1].p2 = cases[case_index][5];
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0x70;
		state.board.tiles[gun_x][gun_y].element = ZOO_E_SPINNING_GUN;
		state.board.tiles[gun_x][gun_y].color = zoo_element_defs[ZOO_E_SPINNING_GUN].color;
		spinning_gun_cell_case_index = case_index;
		spinning_gun_cell_target_x = gun_x - 1;
		spinning_gun_cell_target_y = gun_y - 1;
		spinning_gun_cell_event_count = 0;
		spinning_gun_cell_event_overflow = 0;
		spinning_gun_cell_capture_enabled = true;
		zoo_e_spinning_gun_tick(&state, 1);
		spinning_gun_cell_capture_enabled = false;
		spinning_gun_cell_outputs[offset] = (int16_t) spinning_gun_cell_event_count;
		if (spinning_gun_cell_event_count != 1 || spinning_gun_cell_event_overflow) return 100 + case_index;
	}
	return 0;
}

uint32_t spinning_gun_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) spinning_gun_cell_outputs;
}

int32_t run_stat_heap_growth_capture_checks(void) {
	char script_a[120];
	char script_b[120];
	zoo_stat template_stat;
	int i, stat_id, byte_index;
	int16_t *out = stat_heap_growth_outputs;

	reset_movement_state("");
	state.board.stat_count = 0;
	memset(state.board.stats, 0, sizeof(state.board.stats));
	memset(state.board.tiles, 0, sizeof(state.board.tiles));
	for (i = 0; i < 120; i++) {
		script_a[i] = (char) (i == 0 ? 120 : ((i * 37 + 11) & 0xFF));
		script_b[i] = (char) (i == 0 ? 120 : ((i * 53 + 19) & 0xFF));
	}
	memset(&template_stat, 0, sizeof(template_stat));
	template_stat.data = script_a;
	template_stat.data_len = 120;
	zoo_stat_add(&state, 12, 10, ZOO_E_OBJECT, 0x2B, 4, &template_stat);
	if (state.board.stat_count != 1 || state.board.data_heap_used != 120) return 1;

	template_stat.data = script_b;
	zoo_stat_add(&state, 13, 10, ZOO_E_OBJECT, 0x3C, 5, &template_stat);
	if (state.board.stat_count != 2 || state.board.data_heap_used != 240) return 2;

	/* Use the first heap-backed stat as the source. The 360-byte total forces
	 * zoo_stat_add to preserve the source while the 256-byte arena grows. */
	zoo_stat_add(&state, 14, 10, ZOO_E_OBJECT, 0x4D, 6, &state.board.stats[1]);
	if (state.board.stat_count != 3 || state.board.data_heap_used != 360
		|| state.board.data_heap_capacity < state.board.data_heap_used) return 3;
	if (state.board.stats[1].data == state.board.stats[2].data
		|| state.board.stats[1].data == state.board.stats[3].data
		|| state.board.stats[2].data == state.board.stats[3].data) return 4;
	if (memcmp(state.board.stats[1].data, script_a, sizeof(script_a)) != 0
		|| memcmp(state.board.stats[2].data, script_b, sizeof(script_b)) != 0
		|| memcmp(state.board.stats[3].data, script_a, sizeof(script_a)) != 0) return 5;

	*out++ = state.board.stat_count;
	for (stat_id = 1; stat_id <= 3; stat_id++) {
		zoo_stat *stat = &state.board.stats[stat_id];
		*out++ = (int16_t) stat_id;
		*out++ = stat->x;
		*out++ = stat->y;
		*out++ = stat->cycle;
		*out++ = stat->data_len;
		*out++ = stat->data_pos;
		for (byte_index = 0; byte_index < 120; byte_index++) {
			*out++ = (uint8_t) stat->data[byte_index];
		}
	}
	*out++ = state.board.stats[1].data == state.board.stats[2].data;
	*out++ = state.board.stats[1].data == state.board.stats[3].data;
	*out++ = state.board.stats[2].data == state.board.stats[3].data;
	return 0;
}

uint32_t stat_heap_growth_output_ptr(void) {
	return (uint32_t) (uintptr_t) stat_heap_growth_outputs;
}
