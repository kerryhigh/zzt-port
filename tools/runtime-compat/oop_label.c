#include <stddef.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <zoo.h>
#include "../../third_party/libzoo/src/libzoo/zoo_random.h"
#include "../../third_party/libzoo/src/libzoo/zoo_internal.h"

int strncmp(const char *left, const char *right, size_t count);

#include "zoo_stat_move_production.inc"
#include "zoo_stat_mutation_production.inc"
#include "zoo_stat_add_production.inc"
#include "oop_damage_production.inc"
#include "../../third_party/libzoo/src/libzoo/zoo_game_io.c"
#include "../../third_party/libzoo/src/libzoo/zoo_oop.c"
#include "../../third_party/libzoo/src/libzoo/zoo_sound.c"

const zoo_element_def zoo_element_defs[ZOO_MAX_ELEMENT + 1] = {
	[ZOO_E_EMPTY] = {.color = 0x70, .walkable = true, .cycle = -1, .oop_strip_name = "EMPTY"},
	[3] = {.oop_strip_name = "MONITOR"},
	[4] = {.oop_strip_name = "PLAYER"},
	[5] = {.oop_strip_name = "AMMO"},
	[6] = {.oop_strip_name = "TORCH"},
	[7] = {.oop_strip_name = "GEM"},
	[ZOO_E_KEY] = {.color = ZOO_COLOR_CHOICE_ON_BLACK, .cycle = -1, .oop_strip_name = "KEY"},
	[ZOO_E_SOLID] = {.color = ZOO_COLOR_CHOICE_ON_BLACK, .cycle = -1, .oop_strip_name = "SOLID"},
	[ZOO_E_DOOR] = {.color = ZOO_COLOR_WHITE_ON_CHOICE, .cycle = -1, .oop_strip_name = "DOOR"},
	[10] = {.oop_strip_name = "SCROLL"},
	[11] = {.oop_strip_name = "PASSAGE"},
	[12] = {.oop_strip_name = "DUPLICATOR"},
	[13] = {.oop_strip_name = "BOMB"},
	[14] = {.oop_strip_name = "ENERGIZER"},
	[15] = {.oop_strip_name = "STAR"},
	[16] = {.oop_strip_name = "CLOCKWISE"},
	[17] = {.oop_strip_name = "COUNTER"},
	[18] = {.oop_strip_name = "BULLET"},
	[ZOO_E_WATER] = {.color = 0xF9, .cycle = -1, .oop_strip_name = "WATER"},
	[20] = {.oop_strip_name = "FOREST"},
	[22] = {.oop_strip_name = "NORMAL"},
	[23] = {.oop_strip_name = "BREAKABLE"},
	[24] = {.oop_strip_name = "BOULDER"},
	[25] = {.oop_strip_name = "SLIDERNS"},
	[26] = {.oop_strip_name = "SLIDEREW"},
	[27] = {.oop_strip_name = "FAKE"},
	[28] = {.oop_strip_name = "INVISIBLE"},
	[29] = {.oop_strip_name = "BLINKWALL"},
	[30] = {.oop_strip_name = "TRANSPORTER"},
	[31] = {.oop_strip_name = "LINE"},
	[32] = {.oop_strip_name = "RICOCHET"},
	[34] = {.oop_strip_name = "BEAR"},
	[35] = {.oop_strip_name = "RUFFIAN"},
	[36] = {.oop_strip_name = "OBJECT"},
	[37] = {.oop_strip_name = "SLIME"},
	[38] = {.oop_strip_name = "SHARK"},
	[ZOO_E_SPINNING_GUN] = {.oop_strip_name = "SPINNINGGUN"},
	[40] = {.oop_strip_name = "PUSHER"},
	[41] = {.oop_strip_name = "LION"},
	[42] = {.color = 0x0B, .cycle = 2, .oop_strip_name = "TIGER"},
	[44] = {.oop_strip_name = "HEAD"},
	[45] = {.oop_strip_name = "SEGMENT"}
};

// Mirror zoo_game.c's production default stat record used by StatAdd.
const zoo_stat zoo_stat_template_default = {
	0, 0, 0, 0,
	0, 0, 0, 0,
	-1, -1,
	{ 0, 0 },
	NULL, 0, 0
};

static zoo_state test_state;
#define OOP_IF_STATE_FIELDS 27
static int32_t oop_if_outputs[55 * OOP_IF_STATE_FIELDS];
static int32_t oop_then_outputs[2 * OOP_IF_STATE_FIELDS];
static int16_t oop_become_die_outputs[2 * 7];
static int32_t oop_dynamic_become_outputs[22];
#define OOP_ZAP_RESTORE_SOURCE "#ZAP FOO\r#IDLE\r:FOO\r:FOO\r'FOO\r#RESTORE FOO\r#IDLE\r#END\r"
static int16_t oop_zap_restore_outputs[2 * (1 + 3 + sizeof(OOP_ZAP_RESTORE_SOURCE) - 1)];
static int16_t oop_find_boundary_outputs[4 * 3];
static uint8_t oop_any_outputs[(ZOO_MAX_ELEMENT + 1) * 2];
#define OOP_BIND_SELECTOR_CASES 5
#define OOP_BIND_SELECTOR_SCRIPT_CAPTURE 96
#define OOP_BIND_SELECTOR_OUTPUT_STRIDE (1 + 3 + 1 + 1 + 3 * 2 + 3 + OOP_BIND_SELECTOR_SCRIPT_CAPTURE)
static int16_t oop_bind_selector_outputs[OOP_BIND_SELECTOR_CASES * OOP_BIND_SELECTOR_OUTPUT_STRIDE];
static uint8_t oop_bind_self_outputs[4 + 25 + 4 + 22];
static int16_t oop_counter_outputs[24 * 3];
static int16_t oop_unknown_counter_outputs[2 * 10];
static int16_t oop_missing_value_outputs[2 * 11];
static int16_t oop_value_edge_outputs[4 * 11];
static int16_t oop_nonpositive_counter_outputs[2 * 10];
static int16_t oop_char_outputs[8 * 4];
static int16_t oop_put_outputs[8 * 10];
static int16_t oop_place_tile_outputs[261 * 8];
static int16_t oop_restart_label_outputs[2 * 6];
static int16_t oop_script_entry_outputs[5 * 11];
static uint8_t oop_change_outputs[(ZOO_BOARD_WIDTH + 1) * (ZOO_BOARD_HEIGHT + 1) * 2];
static uint8_t oop_flag_capture_outputs[2 * ZOO_MAX_FLAG * (ZOO_LEN_FLAG + 1) + 15 * sizeof(int16_t)];
static uint8_t oop_send_capture_outputs[340];
static void init_oop_flag_slot(int slot, const char *name, uint8_t marker);
#define OOP_FLOW_STATE_FIELDS 27
#define OOP_FLOW_ROW_FIELDS (OOP_FLOW_STATE_FIELDS + 1)
static int16_t oop_flow_outputs[30 * OOP_FLOW_ROW_FIELDS];
static int16_t oop_random_walk_outputs[6 * 11];
static int oop_counter_output_count;
static int oop_unknown_counter_output_count;
static int oop_nonpositive_counter_output_count;
static char oop_any_name[64];
static uint8_t oop_value_input[64];
static uint8_t oop_line_input[320];
static char oop_line_output[256];
static char oop_title_source[128];
static int16_t oop_window_dispatch_outputs[7 * 108];
static bool oop_window_dispatch_capture;
static int16_t oop_window_dispatch_message_count;
static int16_t oop_window_dispatch_message_duration;
static char oop_window_dispatch_message[51];
static char oop_window_dispatch_lines[4][51];
static char *oop_window_dispatch_line_ptrs[4];
static int16_t oop_value_position_result;
static int16_t oop_line_position_result;
static int32_t oop_play_sound_outputs[6 * 266];
static int32_t oop_shoot_sound_outputs[2 * 266];
static int16_t direction_random_values[4];
static int direction_random_count;
static int16_t direction_rnd_dx;
static int16_t direction_rnd_dy;
static int16_t direction_seek_dx;
static int16_t direction_seek_dy;
static char *oop_tracked_free_data;
static size_t oop_tracked_free_length;
static int oop_tracked_free_count;
static int shoot_call_count;
static uint8_t shoot_element;
static int16_t shoot_x;
static int16_t shoot_y;
static int16_t shoot_dx;
static int16_t shoot_dy;
static int16_t shoot_param1;
static bool shoot_result;

void free(void *pointer) {
	if (pointer == oop_tracked_free_data && pointer != NULL) {
		size_t i;
		oop_tracked_free_count++;
		for (i = 0; i < oop_tracked_free_length; i++) {
			oop_tracked_free_data[i] = '\0';
		}
	}
}

bool zoo_board_shoot(zoo_state *state, uint8_t element, int16_t x, int16_t y,
	int16_t dx, int16_t dy, int16_t param1) {
	(void) state;
	shoot_call_count++;
	shoot_element = element;
	shoot_x = x;
	shoot_y = y;
	shoot_dx = dx;
	shoot_dy = dy;
	shoot_param1 = param1;
	return shoot_result;
}

static int16_t test_direction_random(zoo_state *state, int16_t max) {
	int16_t value;
	(void) state;
	if (direction_random_count >= 4 || max <= 0) return 0;
	value = direction_random_values[direction_random_count++];
	return (int16_t) ((uint16_t) value % (uint16_t) max);
}

void zoo_calc_direction_rnd(zoo_state *state, int16_t *dx, int16_t *dy) {
	(void) state;
	*dx = direction_rnd_dx;
	*dy = direction_rnd_dy;
}

void zoo_calc_direction_seek(zoo_state *state, int16_t x, int16_t y, int16_t *dx, int16_t *dy) {
	(void) state;
	(void) x;
	(void) y;
	*dx = direction_seek_dx;
	*dy = direction_seek_dy;
}

void zoo_window_append(zoo_text_window *window, const char *text) {
	int16_t line_index = window->line_count < 0 ? 0 : window->line_count;
	if (oop_window_dispatch_capture && line_index < 4) {
		int16_t length = (int16_t) strlen(text);
		int16_t i;
		if (length > 50) length = 50;
		for (i = 0; i < length; i++) oop_window_dispatch_lines[line_index][i] = text[i];
		oop_window_dispatch_lines[line_index][length] = '\0';
		oop_window_dispatch_line_ptrs[line_index] = oop_window_dispatch_lines[line_index];
		window->lines = oop_window_dispatch_line_ptrs;
	}
	window->line_count = line_index + 1;
}

void zoo_window_append_pascal(zoo_state *state, zoo_text_window *window, const char *text) {
	(void) state;
	zoo_window_append(window, text);
}

void zoo_display_message(zoo_state *state, int16_t duration, char *message) {
	int16_t i;
	(void) state;
	if (!oop_window_dispatch_capture) return;
	oop_window_dispatch_message_count++;
	oop_window_dispatch_message_duration = duration;
	for (i = 0; i < 50 && message[i] != '\0'; i++) {
		oop_window_dispatch_message[i] = message[i];
	}
	oop_window_dispatch_message[i] = '\0';
}

static void test_draw_sidebar(zoo_state *state, uint16_t flags) {
	(void) state;
	(void) flags;
}

uint32_t oop_value_input_ptr(void) {
    return (uint32_t) (uintptr_t) oop_value_input;
}

int32_t oop_value_result_position(void) {
	return oop_value_position_result;
}

uint32_t oop_word_result_ptr(void) {
	return (uint32_t) (uintptr_t) test_state.oop_word;
}

int32_t run_oop_word_from_input(int32_t length) {
	int16_t position = 0;
	if (length < 0 || length > (int32_t) sizeof(oop_value_input)) return -32769;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stats[1].data = (char *) oop_value_input;
	test_state.board.stats[1].data_len = (int16_t) length;
	zoo_oop_read_word(&test_state, 1, &position);
	return position;
}

int32_t run_oop_value_from_input(int32_t length, int32_t initial_value) {
    int16_t position = 0;
    if (length < 0 || length > (int32_t) sizeof(oop_value_input)) return -32769;
    memset(&test_state, 0, sizeof(test_state));
    test_state.board.stats[1].data = (char *) oop_value_input;
    test_state.board.stats[1].data_len = (int16_t) length;
    test_state.oop_value = (int16_t) initial_value;
    zoo_oop_read_value(&test_state, 1, &position);
	oop_value_position_result = position;
    return test_state.oop_value;
}

uint32_t oop_line_input_ptr(void) {
	return (uint32_t) (uintptr_t) oop_line_input;
}

uint32_t oop_line_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_line_output;
}

int32_t oop_line_result_position(void) {
	return oop_line_position_result;
}

int32_t run_oop_line_from_input(int32_t length) {
	int16_t position = 0;
	int32_t line_length = 0;
	if (length < 0 || length > (int32_t) sizeof(oop_line_input)) return -32769;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stats[1].data = (char *) oop_line_input;
	test_state.board.stats[1].data_len = (int16_t) length;
	memset(oop_line_output, 0xCC, sizeof(oop_line_output));
	zoo_oop_read_line_to_end(&test_state, 1, &position, oop_line_output, 255);
	while (line_length < 255 && oop_line_output[line_length] != '\0') line_length++;
	oop_line_position_result = position;
	return line_length;
}

static int run_oop_window_title_case(const char *source, const char *default_name,
	const char *expected_title) {
	int16_t position = 0;
	size_t length = strlen(source);
	if (length >= sizeof(oop_title_source)) return 1;
	memset(&test_state, 0, sizeof(test_state));
	memset(oop_title_source, 0, sizeof(oop_title_source));
	memcpy(oop_title_source, source, length);
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = oop_title_source;
	test_state.board.stats[1].data_len = (int16_t) length;
	zoo_oop_execute(&test_state, 1, &position, default_name);
	if (!test_state.object_window_request) return 2;
	return strcmp(test_state.object_window.title, expected_title) == 0 ? 0 : 3;
}

int32_t run_oop_window_title_checks(void) {
	// Prime the C stack's reusable name buffer with a custom title before the default-title case.
	if (run_oop_window_title_case("@Custom title\rFirst line\rSecond line\r",
		"Interaction", "Custom title") != 0) return 1;
	if (run_oop_window_title_case("First line\rSecond line\r",
		"Scroll", "Scroll") != 0) return 2;
	if (run_oop_window_title_case("@\rFirst line\rSecond line\r",
		"Scroll", "Interaction") != 0) return 3;
	return 0;
}

uint32_t oop_window_dispatch_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_window_dispatch_outputs;
}

int32_t run_oop_window_dispatch_checks(void) {
	static const char *scripts[7] = {
		"\r",
		"One line\r",
		"First line\rSecond line\r",
		"@Custom title\rFirst line\rSecond line\r",
		"@\rFirst line\rSecond line\r",
		"!MISSING;Click\rSecond line\r",
		"!GO;Click\rSecond line\r:GO\r#CYCLE 13\r#END\r",
	};
	int16_t *out = oop_window_dispatch_outputs;
	int case_index;
	oop_window_dispatch_capture = true;
	for (case_index = 0; case_index < 7; case_index++) {
		int16_t position = 0;
		int16_t i;
		int16_t has_window;
		int16_t title_length = 0;
		int16_t message_length = 0;
		zoo_stat *stat;
		memset(&test_state, 0, sizeof(test_state));
		test_state.func_draw_sidebar = test_draw_sidebar;
		test_state.board.stat_count = 1;
		stat = &test_state.board.stats[1];
		stat->x = 10;
		stat->y = 10;
		stat->cycle = 3;
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = 0x70;
		stat->data = (char *) scripts[case_index];
		stat->data_len = (int16_t) strlen(scripts[case_index]);
		test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
		test_state.board.tiles[10][10].color = 0x2A;
		for (i = 0; i < 4; i++) {
			oop_window_dispatch_lines[i][0] = '\0';
			oop_window_dispatch_line_ptrs[i] = NULL;
		}
		oop_window_dispatch_message_count = 0;
		oop_window_dispatch_message_duration = -1;
		oop_window_dispatch_message[0] = '\0';
		zoo_oop_execute(&test_state, 1, &position, "Scroll");
		has_window = test_state.object_window_request ? 1 : 0;
		if (has_window) {
			if (test_state.object_window.line_count != 2) {
				oop_window_dispatch_capture = false;
				return 10 + case_index;
			}
			title_length = (int16_t) strlen(test_state.object_window.title);
			if (case_index >= 5) {
				/* Model the UI's recorded selection as the deterministic input. */
				test_state.call_stack.state = 1;
				if (case_index == 5) {
					strncpy(test_state.object_window.hyperlink, "MISSING", sizeof(test_state.object_window.hyperlink) - 1);
				} else {
					strncpy(test_state.object_window.hyperlink, "GO", sizeof(test_state.object_window.hyperlink) - 1);
				}
				zoo_oop_execute(&test_state, 1, &position, "Scroll");
			}
		}
		message_length = (int16_t) strlen(oop_window_dispatch_message);
		*out++ = (int16_t) (case_index + 1);
		*out++ = position;
		*out++ = stat->cycle;
		*out++ = has_window;
		*out++ = title_length;
		for (i = 0; i < 50; i++) {
			*out++ = i < title_length ? (uint8_t) test_state.object_window.title[i] : 0;
		}
		*out++ = oop_window_dispatch_message_count;
		*out++ = oop_window_dispatch_message_duration;
		*out++ = message_length;
		for (i = 0; i < 50; i++) {
			*out++ = i < message_length ? (uint8_t) oop_window_dispatch_message[i] : 0;
		}
	}
	oop_window_dispatch_capture = false;
	return (int32_t) (out - oop_window_dispatch_outputs) == (7 * 108) ? 0 : 1;
}

void *memcpy(void *destination, const void *source, size_t count) {
    uint8_t *dst = (uint8_t *) destination;
    const uint8_t *src = (const uint8_t *) source;
    size_t i;
    for (i = 0; i < count; i++) dst[i] = src[i];
    return destination;
}

void *memset(void *destination, int value, size_t count) {
    uint8_t *dst = (uint8_t *) destination;
    size_t i;
    for (i = 0; i < count; i++) dst[i] = (uint8_t) value;
    return destination;
}

void *memmove(void *destination, const void *source, size_t count) {
	uint8_t *dst = (uint8_t *) destination;
	const uint8_t *src = (const uint8_t *) source;
	if ((uintptr_t) dst < (uintptr_t) src) {
		size_t i;
		for (i = 0; i < count; i++) dst[i] = src[i];
	} else if ((uintptr_t) dst > (uintptr_t) src) {
		while (count > 0) {
			count--;
			dst[count] = src[count];
		}
	}
	return destination;
}

size_t strlen(const char *text) {
    size_t length = 0;
    while (text[length] != '\0') length++;
    return length;
}

size_t strnlen(const char *text, size_t limit) {
    size_t length = 0;
    while (length < limit && text[length] != '\0') length++;
    return length;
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

int strcmp(const char *left, const char *right) {
    while (*left != '\0' && *left == *right) { left++; right++; }
    return (uint8_t) *left - (uint8_t) *right;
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

char *strchr(const char *text, int value) {
    char match = (char) value;
    for (;;) {
        if (*text == match) return (char *) text;
        if (*text == '\0') return NULL;
        text++;
    }
}

char *strncpy(char *destination, const char *source, size_t count) {
    size_t i;
    for (i = 0; i < count && source[i] != '\0'; i++) destination[i] = source[i];
    for (; i < count; i++) destination[i] = '\0';
    return destination;
}

char *strncat(char *destination, const char *source, size_t count) {
    size_t length = strlen(destination);
    size_t i;
    for (i = 0; i < count && source[i] != '\0'; i++) destination[length + i] = source[i];
    destination[length + i] = '\0';
    return destination;
}

static void setup_target(const char *target_data, size_t target_length) {
    memset(&test_state, 0, sizeof(test_state));
    test_state.board.stat_count = 2;
    test_state.board.stats[1].data = (char *) "@SENDER\r";
    test_state.board.stats[1].data_len = 8;
    test_state.board.stats[2].data = (char *) target_data;
    test_state.board.stats[2].data_len = (int16_t) target_length;
}

int run_oop_label_checks(void) {
    static const char target_data[] = "@ABCDEFGHIJKLMNOPQRST\r:UVWXYZABCDEFGHIJKLMN\r";
    static const char wrong_boundary_data[] = "@ABCDEFGHIJKLMNOPQRST\r:UVWXYZABCDEFGHIJKLMNX\r";
    int16_t target_stat;
    int16_t data_pos;

    setup_target(target_data, sizeof(target_data) - 1);
    target_stat = 0;
    data_pos = -1;
    if (!zoo_oop_find_label(&test_state, 1,
            "ABCDEFGHIJKLMNOPQRSTX:UVWXYZABCDEFGHIJKLMN", &target_stat, &data_pos, "\r:")) return 1;
    if (target_stat != 2 || data_pos != 21) return 2;

    setup_target(target_data, sizeof(target_data) - 1);
    target_stat = 0;
    data_pos = -1;
    if (!zoo_oop_find_label(&test_state, 1,
            "ABCDEFGHIJKLMNOPQRST:UVWXYZABCDEFGHIJKLMNX", &target_stat, &data_pos, "\r:")) return 3;
    if (target_stat != 2 || data_pos != 21) return 4;

    setup_target(wrong_boundary_data, sizeof(wrong_boundary_data) - 1);
    target_stat = 0;
    data_pos = -1;
    if (zoo_oop_find_label(&test_state, 1,
            "ABCDEFGHIJKLMNOPQRST:UVWXYZABCDEFGHIJKLMN", &target_stat, &data_pos, "\r:")) return 5;

    return 0;
}

uint32_t oop_restart_label_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_restart_label_outputs;
}

int32_t run_oop_restart_label_capture_checks(void) {
	static char sender_data[] = "@SENDER\r#END\r";
	static char target_data[] = "@VILLAIN\r#END\r";
	int output_index = 0;
	int case_id;
	for (case_id = 1; case_id <= 2; case_id++) {
		bool sent;
		setup_target(target_data, sizeof(target_data) - 1);
		test_state.board.stats[1].data = sender_data;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(sender_data) - 1);
		test_state.board.stats[1].data_pos = 0;
		test_state.board.stats[2].data_pos = 17;
		test_state.board.stats[2].p2 = (int16_t) (case_id == 2);
		sent = zoo_oop_send(&test_state, 1, "VILLAIN:RESTART", false);
		oop_restart_label_outputs[output_index++] = (int16_t) case_id;
		oop_restart_label_outputs[output_index++] = sent ? 1 : 0;
		oop_restart_label_outputs[output_index++] = test_state.board.stats[1].data_pos;
		oop_restart_label_outputs[output_index++] = test_state.board.stats[2].data_pos;
		oop_restart_label_outputs[output_index++] = test_state.board.stats[2].p2;
		oop_restart_label_outputs[output_index++] = test_state.board.stats[2].data_len;
	}
	return output_index == (int) (sizeof(oop_restart_label_outputs) / sizeof(oop_restart_label_outputs[0])) ? 0 : 1;
}

uint32_t oop_script_entry_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_script_entry_outputs;
}

int32_t run_oop_script_entry_capture_checks(void) {
	static const char *scripts[5] = {
		"@SENDER\r#CYCLE 9\r#END\r",
		"/EAST\r#END\r",
		"?EAST\r#END\r",
		"?EAST #CYCLE 9\r",
		"#\r#CYCLE 9\r#END\r",
	};
	int output_index = 0;
	int case_index;
	for (case_index = 0; case_index < 5; case_index++) {
		zoo_stat *stat;
		int16_t position = 0;
		memset(&test_state, 0, sizeof(test_state));
		test_state.func_draw_sidebar = test_draw_sidebar;
		test_state.board.stat_count = 1;
		stat = &test_state.board.stats[1];
		stat->x = 10;
		stat->y = 10;
		stat->cycle = 3;
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = 0x70;
		stat->data = (char *) scripts[case_index];
		stat->data_len = (int16_t) strlen(scripts[case_index]);
		test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
		test_state.board.tiles[10][10].color = 0x2A;
		test_state.board.tiles[11][10].element = ZOO_E_EMPTY;
		test_state.board.tiles[11][10].color = 0x70;
		zoo_oop_execute(&test_state, 1, &position, "Entry probe");
		oop_script_entry_outputs[output_index++] = (int16_t) (case_index + 1);
		oop_script_entry_outputs[output_index++] = position;
		oop_script_entry_outputs[output_index++] = stat->cycle;
		oop_script_entry_outputs[output_index++] = stat->x;
		oop_script_entry_outputs[output_index++] = stat->y;
		oop_script_entry_outputs[output_index++] = test_state.board.tiles[10][10].element;
		oop_script_entry_outputs[output_index++] = test_state.board.tiles[10][10].color;
		oop_script_entry_outputs[output_index++] = test_state.board.tiles[11][10].element;
		oop_script_entry_outputs[output_index++] = test_state.board.tiles[11][10].color;
		oop_script_entry_outputs[output_index++] = stat->under.element;
		oop_script_entry_outputs[output_index++] = stat->under.color;
	}
	return output_index == (int) (sizeof(oop_script_entry_outputs) / sizeof(oop_script_entry_outputs[0])) ? 0 : 1;
}

int run_oop_flag_checks(void) {
    memset(&test_state, 0, sizeof(test_state));
    if (zoo_flag_get_id(&test_state, "") != ZOO_MAX_FLAG - 1) return 1;

    memset(&test_state, 0, sizeof(test_state));
    test_state.world.info.flags[0][0] = 'A';
    test_state.world.info.io_flag_valid[0] = true;
    test_state.world.info.io_flag_lengths[0] = 3;
    test_state.world.info.io_flag_data[0][0] = 'A';
    test_state.world.info.io_flag_data[0][1] = 0;
    test_state.world.info.io_flag_data[0][2] = 'B';
    if (zoo_flag_get_id(&test_state, "A") != -1) return 2;

    memset(&test_state, 0, sizeof(test_state));
    test_state.world.info.flags[0][0] = 'D';
    test_state.world.info.flags[0][1] = 'U';
    test_state.world.info.flags[0][2] = 'P';
    test_state.world.info.flags[1][0] = 'D';
    test_state.world.info.flags[1][1] = 'U';
    test_state.world.info.flags[1][2] = 'P';
    if (zoo_flag_get_id(&test_state, "DUP") != 1) return 3;
    zoo_flag_clear(&test_state, "DUP");
    if (test_state.world.info.flags[0][0] != 'D' || test_state.world.info.flags[1][0] != 0) return 4;

    memset(&test_state, 0, sizeof(test_state));
    test_state.world.info.io_flag_valid[0] = true;
    test_state.world.info.io_flag_lengths[0] = 1;
    test_state.world.info.io_flag_data[0][0] = 0;
    test_state.world.info.flags[1][0] = 'B';
    test_state.world.info.flags[1][1] = 'U';
    test_state.world.info.flags[1][2] = 'S';
    test_state.world.info.flags[1][3] = 'Y';
    zoo_flag_set(&test_state, "NEW");
    if (test_state.world.info.flags[0][0] != 0) return 5;
    if (test_state.world.info.flags[2][0] != 'N' || !test_state.world.info.io_flag_valid[2]
            || test_state.world.info.io_flag_lengths[2] != 3
            || memcmp(test_state.world.info.io_flag_data[2], "NEW", 3) != 0) return 6;

    return 0;
}

int run_oop_try_command_checks(void) {
	static const char script[] = "#TRY EAST #CYCLE 5\r";
	int16_t position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = 11;
	test_state.board.stats[0].y = 10;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = (char *) script;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(script) - 1);
	position = 0;
	test_state.board.tiles[11][10].element = ZOO_E_BOARD_EDGE;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].cycle != 5) return 1;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = (char *) script;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(script) - 1);
	position = 0;
	test_state.board.tiles[11][10].element = ZOO_E_EMPTY;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].cycle != 0) return 2;

	return 0;
}

static int run_oop_if_case(const char *script, int16_t energizer_ticks,
	int16_t stat_x, int16_t stat_y, int16_t player_x, int16_t player_y,
	int16_t obstacle_x, int16_t obstacle_y, uint8_t obstacle_element, uint8_t obstacle_color,
	const char *flag, int16_t expected_cycle, size_t output_index) {
	int16_t tile_x, tile_y;
	int32_t *output = &oop_if_outputs[output_index * OOP_IF_STATE_FIELDS];
	memset(&test_state, 0, sizeof(test_state));
	for (tile_x = 0; tile_x < ZOO_BOARD_WIDTH + 2; tile_x++) {
		for (tile_y = 0; tile_y < ZOO_BOARD_HEIGHT + 2; tile_y++) {
			test_state.board.tiles[tile_x][tile_y].element = ZOO_E_BOARD_EDGE;
			test_state.board.tiles[tile_x][tile_y].color = 0;
		}
	}
	for (tile_x = 1; tile_x <= ZOO_BOARD_WIDTH; tile_x++) {
		for (tile_y = 1; tile_y <= ZOO_BOARD_HEIGHT; tile_y++) {
			test_state.board.tiles[tile_x][tile_y].element = ZOO_E_EMPTY;
			test_state.board.tiles[tile_x][tile_y].color = 0;
		}
	}
	for (tile_x = 1; tile_x <= ZOO_BOARD_WIDTH; tile_x++) {
		test_state.board.tiles[tile_x][1].element = ZOO_E_NORMAL;
		test_state.board.tiles[tile_x][1].color = 0x0E;
		test_state.board.tiles[tile_x][ZOO_BOARD_HEIGHT].element = ZOO_E_NORMAL;
		test_state.board.tiles[tile_x][ZOO_BOARD_HEIGHT].color = 0x0E;
	}
	for (tile_y = 1; tile_y <= ZOO_BOARD_HEIGHT; tile_y++) {
		test_state.board.tiles[1][tile_y].element = ZOO_E_NORMAL;
		test_state.board.tiles[1][tile_y].color = 0x0E;
		test_state.board.tiles[ZOO_BOARD_WIDTH][tile_y].element = ZOO_E_NORMAL;
		test_state.board.tiles[ZOO_BOARD_WIDTH][tile_y].color = 0x0E;
	}
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = player_x;
	test_state.board.stats[0].y = player_y;
	test_state.board.stats[1].x = stat_x;
	test_state.board.stats[1].y = stat_y;
	test_state.board.stats[1].data = (char *) script;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data_len = (int16_t) strlen(script);
	test_state.board.tiles[stat_x][stat_y].element = ZOO_E_OBJECT;
	test_state.board.tiles[stat_x][stat_y].color = 0x0F;
	test_state.world.info.energizer_ticks = energizer_ticks;
	test_state.world.info.health = 100;
	if (obstacle_x != 0 || obstacle_y != 0) {
		test_state.board.tiles[obstacle_x][obstacle_y].element = obstacle_element;
		test_state.board.tiles[obstacle_x][obstacle_y].color = obstacle_color;
	}
	if (flag != NULL) {
		strncpy(test_state.world.info.flags[0], flag, sizeof(test_state.world.info.flags[0]) - 1);
	}
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Test");
	output[0] = test_state.board.stats[1].cycle;
	output[1] = test_state.board.stats[1].data_pos;
	output[2] = test_state.board.stats[1].x;
	output[3] = test_state.board.stats[1].y;
	output[4] = test_state.board.stats[1].p1;
	output[5] = test_state.board.stats[1].p2;
	output[6] = test_state.board.stats[1].p3;
	output[7] = test_state.board.stats[1].step_x;
	output[8] = test_state.board.stats[1].step_y;
	output[9] = test_state.board.stats[1].data_len;
	output[10] = test_state.world.info.health;
	output[11] = test_state.world.info.ammo;
	output[12] = test_state.world.info.gems;
	output[13] = test_state.world.info.torches;
	output[14] = test_state.world.info.torch_ticks;
	output[15] = test_state.world.info.energizer_ticks;
	output[16] = test_state.world.info.score;
	output[17] = test_state.world.info.board_time_sec;
	output[18] = test_state.world.info.board_time_hsec;
	output[19] = test_state.world.info.current_board;
	output[20] = test_state.board.stat_count;
	output[21] = test_state.board.tiles[stat_x][stat_y].element;
	output[22] = test_state.board.tiles[stat_x][stat_y].color;
	output[23] = test_state.board.tiles[obstacle_x][obstacle_y].element;
	output[24] = test_state.board.tiles[obstacle_x][obstacle_y].color;
	output[25] = test_state.board.tiles[player_x][player_y].element;
	output[26] = test_state.board.tiles[player_x][player_y].color;
	return test_state.board.stats[1].cycle == expected_cycle ? 0 : 1;
}

uint32_t oop_if_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_if_outputs;
}

int32_t run_oop_if_condition_checks(void) {
	if (run_oop_if_case("#IF ENERGIZED #CYCLE 7\r", 1, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 0)) return 1;
	if (run_oop_if_case("#IF ENERGIZED #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 1)) return 2;
	if (run_oop_if_case("#IF NOT ENERGIZED #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 2)) return 3;
	if (run_oop_if_case("#IF NOT ENERGIZED #CYCLE 7\r", 1, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 3)) return 4;
	if (run_oop_if_case("#IF ALLIGNED #CYCLE 7\r", 0, 10, 10, 10, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 4)) return 5;
	if (run_oop_if_case("#IF ALLIGNED #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 5)) return 6;
	if (run_oop_if_case("#IF CONTACT #CYCLE 7\r", 0, 10, 10, 11, 10, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 6)) return 7;
	if (run_oop_if_case("#IF CONTACT #CYCLE 7\r", 0, 10, 10, 12, 10, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 7)) return 8;
	if (run_oop_if_case("#IF BLOCKED NORTH #CYCLE 7\r", 0, 10, 10, 5, 5, 10, 9, ZOO_E_SOLID, 0, NULL, 7, 8)) return 9;
	if (run_oop_if_case("#IF BLOCKED NORTH #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 9)) return 10;
	if (run_oop_if_case("#IF ANY SOLID #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_SOLID, 0, NULL, 7, 10)) return 11;
	if (run_oop_if_case("#IF ANY SOLID #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 11)) return 12;
	if (run_oop_if_case("#IF ANY BLUE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 7, 12)) return 13;
	if (run_oop_if_case("#IF ANY BLUE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x2F, NULL, 0, 13)) return 14;
	if (run_oop_if_case("#IF ANY GREEN DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x2F, NULL, 7, 14)) return 15;
	if (run_oop_if_case("#IF ANY GREEN DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 15)) return 16;
	if (run_oop_if_case("#IF ANY CYAN DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x3F, NULL, 7, 16)) return 17;
	if (run_oop_if_case("#IF ANY CYAN DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 17)) return 18;
	if (run_oop_if_case("#IF ANY RED DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x4F, NULL, 7, 18)) return 19;
	if (run_oop_if_case("#IF ANY RED DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 19)) return 20;
	if (run_oop_if_case("#IF ANY PURPLE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x5F, NULL, 7, 20)) return 21;
	if (run_oop_if_case("#IF ANY PURPLE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 21)) return 22;
	if (run_oop_if_case("#IF ANY YELLOW DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x6F, NULL, 7, 22)) return 23;
	if (run_oop_if_case("#IF ANY YELLOW DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 23)) return 24;
	if (run_oop_if_case("#IF ANY WHITE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x7F, NULL, 7, 24)) return 25;
	if (run_oop_if_case("#IF ANY WHITE DOOR #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_DOOR, 0x1F, NULL, 0, 25)) return 26;
	if (run_oop_if_case("#IF HELLO #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, "HELLO", 7, 26)) return 27;
	if (run_oop_if_case("#IF HELLO #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 27)) return 28;
	if (run_oop_if_case("#IF ALLIGNED #CYCLE 7\r", 0, 10, 10, 5, 10, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 28)) return 29;
	if (run_oop_if_case("#IF CONTACT #CYCLE 7\r", 0, 10, 10, 10, 9, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 29)) return 30;
	if (run_oop_if_case("#IF CONTACT #CYCLE 7\r", 0, 10, 10, 11, 11, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 30)) return 31;
	if (run_oop_if_case("#IF BLOCKED SOUTH #CYCLE 7\r", 0, 10, 10, 5, 5, 10, 11, ZOO_E_SOLID, 0, NULL, 7, 31)) return 32;
	if (run_oop_if_case("#IF BLOCKED WEST #CYCLE 7\r", 0, 10, 10, 5, 5, 9, 10, ZOO_E_EMPTY, 0, NULL, 0, 32)) return 33;
	if (run_oop_if_case("#IF ANY WATER #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_WATER, 0, NULL, 7, 33)) return 34;
	if (run_oop_if_case("#IF ANY WATER #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 34)) return 35;
	if (run_oop_if_case("#IF ANY BLUE KEY #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_KEY, 0x19, NULL, 7, 35)) return 36;
	if (run_oop_if_case("#IF ANY BLUE KEY #CYCLE 7\r", 0, 10, 10, 5, 5, 3, 3, ZOO_E_KEY, 0x1C, NULL, 0, 36)) return 37;
	if (run_oop_if_case("#IF BLOCKED EAST #CYCLE 7\r", 0, 10, 10, 5, 5, 11, 10, ZOO_E_SOLID, 0, NULL, 7, 37)) return 38;
	if (run_oop_if_case("#IF BLOCKED EAST #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 38)) return 39;
	if (run_oop_if_case("#IF BLOCKED WEST #CYCLE 7\r", 0, 10, 10, 5, 5, 9, 10, ZOO_E_SOLID, 0, NULL, 7, 39)) return 40;
	if (run_oop_if_case("#IF BLOCKED SOUTH #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 40)) return 41;
	if (run_oop_if_case("#IF BLOCKED WEST #CYCLE 7\r", 0, 1, 10, 5, 5, 0, 10, ZOO_E_BOARD_EDGE, 0, NULL, 7, 41)) return 42;
	if (run_oop_if_case("#IF BLOCKED EAST #CYCLE 7\r", 0, 60, 10, 5, 5, 61, 10, ZOO_E_BOARD_EDGE, 0, NULL, 7, 42)) return 43;
	if (run_oop_if_case("#IF BLOCKED NORTH #CYCLE 7\r", 0, 10, 1, 5, 5, 10, 0, ZOO_E_BOARD_EDGE, 0, NULL, 7, 43)) return 44;
	if (run_oop_if_case("#IF BLOCKED SOUTH #CYCLE 7\r", 0, 10, 25, 5, 5, 10, 26, ZOO_E_BOARD_EDGE, 0, NULL, 7, 44)) return 45;
	if (run_oop_if_case("#IF ANY SOLID #CYCLE 7\r", 0, 10, 10, 5, 5, 60, 25, ZOO_E_SOLID, 0, NULL, 7, 45)) return 46;
	if (run_oop_if_case("#IF ANY SOLID #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 10, ZOO_E_SOLID, 0, NULL, 0, 46)) return 47;
	if (run_oop_if_case("#IF NOT NOT ENERGIZED #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 47)) return 48;
	if (run_oop_if_case("#IF NOT NOT ENERGIZED #CYCLE 7\r", 1, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 48)) return 49;
	if (run_oop_if_case("#IF NOT NOT NOT ENERGIZED #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 7, 49)) return 50;
	if (run_oop_if_case("#IF NOT NOT NOT ENERGIZED #CYCLE 7\r", 1, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 50)) return 51;
	if (run_oop_if_case("#IF NOT NOT BLOCKED NORTH #CYCLE 7\r", 0, 10, 10, 5, 5, 10, 9, ZOO_E_SOLID, 0, NULL, 7, 51)) return 52;
	if (run_oop_if_case("#IF NOT NOT BLOCKED NORTH #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 52)) return 53;
	if (run_oop_if_case("#IF NOT NOT HELLO #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, "HELLO", 7, 53)) return 54;
	if (run_oop_if_case("#IF NOT NOT HELLO #CYCLE 7\r", 0, 10, 10, 5, 5, 0, 0, ZOO_E_EMPTY, 0, NULL, 0, 54)) return 55;
	return 0;
}

uint32_t oop_then_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_then_outputs;
}

static void run_oop_become_die_case(int case_id, char *source) {
	int16_t position = 0;
	int16_t *out = &oop_become_die_outputs[case_id * 7];
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = ZOO_BOARD_WIDTH / 2;
	test_state.board.stats[0].y = ZOO_BOARD_HEIGHT / 2;
	test_state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element = ZOO_E_PLAYER;
	test_state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].color = 0x1F;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 3;
	test_state.board.stats[1].p1 = 77;
	test_state.board.stats[1].p2 = 2;
	test_state.board.stats[1].data = source;
	test_state.board.stats[1].data_len = (int16_t) strlen(source);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x2A;
	zoo_sound_state_init(&test_state.sound);
	zoo_oop_execute(&test_state, 1, &position, "BECOME/DIE probe");
	*out++ = case_id + 1;
	*out++ = test_state.board.tiles[10][10].element;
	*out++ = test_state.board.tiles[10][10].color;
	*out++ = test_state.board.stat_count;
	*out++ = position;
	*out++ = test_state.board.stats[0].x;
	*out++ = test_state.board.stats[0].y;
}

int32_t run_oop_become_die_checks(void) {
	static char become_source[] = "#BECOME SOLID\r";
	static char die_source[] = "#DIE\r";
	run_oop_become_die_case(0, become_source);
	run_oop_become_die_case(1, die_source);
	if (oop_become_die_outputs[0] != 1 || oop_become_die_outputs[1] != ZOO_E_SOLID
		|| oop_become_die_outputs[2] != 0x0F || oop_become_die_outputs[3] != 0
		|| oop_become_die_outputs[4] != 14 || oop_become_die_outputs[5] != ZOO_BOARD_WIDTH / 2
		|| oop_become_die_outputs[6] != ZOO_BOARD_HEIGHT / 2) return 1;
	if (oop_become_die_outputs[7] != 2 || oop_become_die_outputs[8] != ZOO_E_EMPTY
		|| oop_become_die_outputs[9] != 0x70 || oop_become_die_outputs[10] != 0
		|| oop_become_die_outputs[11] != 5 || oop_become_die_outputs[12] != ZOO_BOARD_WIDTH / 2
		|| oop_become_die_outputs[13] != ZOO_BOARD_HEIGHT / 2) return 2;
	return 0;
}

uint32_t oop_become_die_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_become_die_outputs;
}

int32_t run_oop_dynamic_become_checks(void) {
	static char source[] = "#BECOME TIGER\r";
	static const int32_t expected[22] = {
		3, ZOO_E_TIGER, 11, 1, 14, 10, 10, 2, 0, 0, 0, 0, 0,
		-1, -1, 0, 0, 1, ZOO_E_EMPTY, 0, ZOO_BOARD_WIDTH / 2, ZOO_BOARD_HEIGHT / 2
	};
	int16_t position = 0;
	zoo_stat *stat;
	int32_t *out = oop_dynamic_become_outputs;
	int i;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = ZOO_BOARD_WIDTH / 2;
	test_state.board.stats[0].y = ZOO_BOARD_HEIGHT / 2;
	test_state.board.stats[0].cycle = 1;
	test_state.board.stats[0].under.element = ZOO_E_EMPTY;
	test_state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element = ZOO_E_PLAYER;
	test_state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].color = 0x1F;

	stat = &test_state.board.stats[1];
	stat->x = 10;
	stat->y = 10;
	stat->cycle = 3;
	stat->p1 = 77;
	stat->p2 = 2;
	stat->follower = -1;
	stat->leader = -1;
	stat->under = test_state.board.tiles[10][10];
	stat->data = source;
	stat->data_pos = 0;
	stat->data_len = (int16_t) (sizeof(source) - 1);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x2A;
	zoo_sound_state_init(&test_state.sound);
	zoo_oop_execute(&test_state, 1, &position, "dynamic BECOME probe");

	stat = &test_state.board.stats[1];
	*out++ = 3;
	*out++ = test_state.board.tiles[10][10].element;
	*out++ = test_state.board.tiles[10][10].color;
	*out++ = test_state.board.stat_count;
	*out++ = position;
	*out++ = stat->x;
	*out++ = stat->y;
	*out++ = stat->cycle;
	*out++ = stat->step_x;
	*out++ = stat->step_y;
	*out++ = stat->p1;
	*out++ = stat->p2;
	*out++ = stat->p3;
	*out++ = stat->follower;
	*out++ = stat->leader;
	*out++ = stat->data_len;
	*out++ = stat->data_pos;
	*out++ = stat->data == NULL ? 1 : 0;
	*out++ = stat->under.element;
	*out++ = stat->under.color;
	*out++ = test_state.board.stats[0].x;
	*out++ = test_state.board.stats[0].y;

	for (i = 0; i < 22; i++) {
		if (oop_dynamic_become_outputs[i] != expected[i]) return i + 1;
	}
	return 0;
}

uint32_t oop_dynamic_become_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_dynamic_become_outputs;
}

int32_t run_oop_then_separator_checks(void) {
	static char source[] = "#IF ENERGIZED THEN #CYCLE 7\r";
	static const int16_t energized_values[2] = {1, 0};
	int case_index;
	for (case_index = 0; case_index < 2; case_index++) {
		int32_t *out = &oop_then_outputs[case_index * OOP_IF_STATE_FIELDS];
		int16_t tile_x, tile_y;
		memset(&test_state, 0, sizeof(test_state));
		for (tile_x = 0; tile_x < ZOO_BOARD_WIDTH + 2; tile_x++) {
			for (tile_y = 0; tile_y < ZOO_BOARD_HEIGHT + 2; tile_y++) {
				test_state.board.tiles[tile_x][tile_y].element = ZOO_E_BOARD_EDGE;
				test_state.board.tiles[tile_x][tile_y].color = 0;
			}
		}
		for (tile_x = 1; tile_x <= ZOO_BOARD_WIDTH; tile_x++) {
			for (tile_y = 1; tile_y <= ZOO_BOARD_HEIGHT; tile_y++) {
				test_state.board.tiles[tile_x][tile_y].element = ZOO_E_EMPTY;
				test_state.board.tiles[tile_x][tile_y].color = 0;
			}
		}
		for (tile_x = 1; tile_x <= ZOO_BOARD_WIDTH; tile_x++) {
			test_state.board.tiles[tile_x][1].element = ZOO_E_NORMAL;
			test_state.board.tiles[tile_x][1].color = 0x0E;
			test_state.board.tiles[tile_x][ZOO_BOARD_HEIGHT].element = ZOO_E_NORMAL;
			test_state.board.tiles[tile_x][ZOO_BOARD_HEIGHT].color = 0x0E;
		}
		for (tile_y = 1; tile_y <= ZOO_BOARD_HEIGHT; tile_y++) {
			test_state.board.tiles[1][tile_y].element = ZOO_E_NORMAL;
			test_state.board.tiles[1][tile_y].color = 0x0E;
			test_state.board.tiles[ZOO_BOARD_WIDTH][tile_y].element = ZOO_E_NORMAL;
			test_state.board.tiles[ZOO_BOARD_WIDTH][tile_y].color = 0x0E;
		}
		test_state.board.stat_count = 1;
		test_state.board.stats[0].x = 5;
		test_state.board.stats[0].y = 5;
		test_state.board.stats[1].x = 10;
		test_state.board.stats[1].y = 10;
		test_state.board.stats[1].cycle = 3;
		test_state.board.stats[1].p1 = 77;
		test_state.board.stats[1].p2 = 2;
		test_state.board.stats[1].p3 = 0;
		test_state.board.stats[1].step_x = 0;
		test_state.board.stats[1].step_y = 0;
		test_state.board.stats[1].data = source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(source) - 1);
		test_state.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element = ZOO_E_EMPTY;
		test_state.world.info.energizer_ticks = energized_values[case_index];
		test_state.world.info.health = 100;
		test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
		test_state.board.tiles[10][10].color = 0x0F;
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "THEN separator probe");
		if (test_state.board.stats[1].cycle != (energized_values[case_index] ? 7 : 3))
			return case_index + 1;
		out[0] = test_state.board.stats[1].cycle;
		out[1] = test_state.board.stats[1].data_pos;
		out[2] = test_state.board.stats[1].x;
		out[3] = test_state.board.stats[1].y;
		out[4] = test_state.board.stats[1].p1;
		out[5] = test_state.board.stats[1].p2;
		out[6] = test_state.board.stats[1].p3;
		out[7] = test_state.board.stats[1].step_x;
		out[8] = test_state.board.stats[1].step_y;
		out[9] = test_state.board.stats[1].data_len;
		out[10] = test_state.world.info.health;
		out[11] = test_state.world.info.ammo;
		out[12] = test_state.world.info.gems;
		out[13] = test_state.world.info.torches;
		out[14] = test_state.world.info.torch_ticks;
		out[15] = test_state.world.info.energizer_ticks;
		out[16] = test_state.world.info.score;
		out[17] = test_state.world.info.board_time_sec;
		out[18] = test_state.world.info.board_time_hsec;
		out[19] = test_state.world.info.current_board;
		out[20] = test_state.board.stat_count;
		out[21] = test_state.board.tiles[10][10].element;
		out[22] = test_state.board.tiles[10][10].color;
		out[23] = test_state.board.tiles[11][10].element;
		out[24] = test_state.board.tiles[11][10].color;
		out[25] = test_state.board.tiles[5][5].element;
		out[26] = test_state.board.tiles[5][5].color;
	}
	return 0;
}

uint32_t oop_any_name_ptr(void) {
	return (uint32_t) (uintptr_t) oop_any_name;
}

uint32_t oop_any_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_any_outputs;
}

static uint8_t run_oop_any_presence(const char *script, int16_t element_id,
	int16_t filler_element, bool place_match) {
	int16_t position = 0;
	int16_t x, y;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = 5;
	test_state.board.stats[0].y = 5;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = (char *) script;
	test_state.board.stats[1].data_len = (int16_t) strlen(script);
	for (x = 1; x <= ZOO_BOARD_WIDTH; x++) {
		for (y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			test_state.board.tiles[x][y].element = (uint8_t) filler_element;
		}
	}
	if (place_match) {
		test_state.board.tiles[3][3].element = (uint8_t) element_id;
	}
	zoo_oop_execute(&test_state, 1, &position, "ANY element name");
	return test_state.board.stats[1].cycle == 7 ? 1 : 0;
}

int32_t run_oop_any_element_check(int32_t element_id) {
	static const char prefix[] = "#IF ANY ";
	static const char suffix[] = " #CYCLE 7\r";
	char script[128];
	size_t name_length = strlen(oop_any_name);
	size_t script_length;
	int16_t filler_element;
	if (element_id < 0 || element_id > ZOO_MAX_ELEMENT || name_length == 0
		|| name_length >= sizeof(oop_any_name)) return 1;
	script_length = (sizeof(prefix) - 1) + name_length + (sizeof(suffix) - 1);
	memcpy(script, prefix, sizeof(prefix) - 1);
	memcpy(script + sizeof(prefix) - 1, oop_any_name, name_length);
	memcpy(script + sizeof(prefix) - 1 + name_length, suffix, sizeof(suffix) - 1);
	script[script_length] = '\0';
	filler_element = element_id == ZOO_E_EMPTY ? ZOO_E_SOLID : ZOO_E_EMPTY;
	oop_any_outputs[element_id * 2] = run_oop_any_presence(script, (int16_t) element_id,
		filler_element, true);
	oop_any_outputs[element_id * 2 + 1] = run_oop_any_presence(script, (int16_t) element_id,
		filler_element, false);
	return 0;
}

static int16_t *test_counter_pointer(int counter_id) {
	switch (counter_id) {
	case 0: return &test_state.world.info.health;
	case 1: return &test_state.world.info.ammo;
	case 2: return &test_state.world.info.gems;
	case 3: return &test_state.world.info.torches;
	case 4: return &test_state.world.info.score;
	default: return &test_state.world.info.board_time_sec;
	}
}

static int run_oop_counter_case(const char *script, int counter_id,
	int16_t initial_value, int16_t expected_value, int16_t expected_cycle) {
	int16_t position = 0;
	int16_t *counter;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = (char *) script;
	test_state.board.stats[1].data_len = (int16_t) strlen(script);
	counter = test_counter_pointer(counter_id);
	*counter = initial_value;
	test_state.func_draw_sidebar = test_draw_sidebar;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (oop_counter_output_count < 24) {
		int output_index = oop_counter_output_count * 3;
		oop_counter_outputs[output_index] = (int16_t) (oop_counter_output_count + 1);
		oop_counter_outputs[output_index + 1] = *counter;
		oop_counter_outputs[output_index + 2] = test_state.board.stats[1].cycle;
		oop_counter_output_count++;
	}
	return (*counter == expected_value
		&& test_state.board.stats[1].cycle == expected_cycle) ? 0 : 1;
}

uint32_t oop_counter_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_counter_outputs;
}

int32_t run_oop_counter_overflow_checks(void) {
	static const char *give_scripts[] = {
		"#GIVE HEALTH 1 #CYCLE 5\r",
		"#GIVE AMMO 1 #CYCLE 5\r",
		"#GIVE GEMS 1 #CYCLE 5\r",
		"#GIVE TORCHES 1 #CYCLE 5\r",
		"#GIVE SCORE 1 #CYCLE 5\r",
		"#GIVE TIME 1 #CYCLE 5\r"
	};
	static const char *take_scripts[] = {
		"#TAKE HEALTH 1 #CYCLE 5\r",
		"#TAKE AMMO 1 #CYCLE 5\r",
		"#TAKE GEMS 1 #CYCLE 5\r",
		"#TAKE TORCHES 1 #CYCLE 5\r",
		"#TAKE SCORE 1 #CYCLE 5\r",
		"#TAKE TIME 1 #CYCLE 5\r"
	};
	int counter_id;
	oop_counter_output_count = 0;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		if (run_oop_counter_case(give_scripts[counter_id], counter_id, 32767, 32767, 5))
			return 1 + counter_id * 4;
		if (run_oop_counter_case(give_scripts[counter_id], counter_id, 32766, 32767, 0))
			return 2 + counter_id * 4;
		if (run_oop_counter_case(take_scripts[counter_id], counter_id, 0, 0, 5))
			return 3 + counter_id * 4;
		if (run_oop_counter_case(take_scripts[counter_id], counter_id, 1, 0, 0))
			return 4 + counter_id * 4;
	}
	return 0;
}

static int run_oop_unknown_counter_case(int case_id, const char *script) {
	static const int16_t initial_counters[6] = { 91, 92, 93, 94, 95, 96 };
	zoo_stat *stat;
	int16_t *out;
	int counter_id;
	int script_length = (int) strlen(script);
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	stat = &test_state.board.stats[1];
	stat->x = 10;
	stat->y = 10;
	stat->cycle = 0;
	stat->data = (char *) script;
	stat->data_len = (int16_t) script_length;
	stat->data_pos = 0;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		*test_counter_pointer(counter_id) = initial_counters[counter_id];
	}
	test_state.func_draw_sidebar = test_draw_sidebar;
	zoo_oop_execute(&test_state, 1, &stat->data_pos, "Unknown counter");
	if (oop_unknown_counter_output_count >= 2) return 90;
	out = &oop_unknown_counter_outputs[oop_unknown_counter_output_count * 10];
	out[0] = (int16_t) case_id;
	out[1] = test_state.world.info.health;
	out[2] = test_state.world.info.ammo;
	out[3] = test_state.world.info.gems;
	out[4] = test_state.world.info.torches;
	out[5] = test_state.world.info.score;
	out[6] = test_state.world.info.board_time_sec;
	out[7] = stat->cycle;
	out[8] = stat->data_pos;
	out[9] = stat->data_len;
	oop_unknown_counter_output_count++;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		if (*test_counter_pointer(counter_id) != initial_counters[counter_id]) return 20 + counter_id;
	}
	if (stat->cycle != 5) return 30;
	return 0;
}

uint32_t oop_unknown_counter_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_unknown_counter_outputs;
}

int32_t run_oop_unknown_counter_capture_checks(void) {
	static const char *scripts[2] = {
		"#GIVE MYSTERY 9 #CYCLE 77\r#CYCLE 5\r",
		"#TAKE MYSTERY 9 #CYCLE 77\r#CYCLE 5\r"
	};
	int case_id;
	oop_unknown_counter_output_count = 0;
	for (case_id = 0; case_id < 2; case_id++) {
		int result = run_oop_unknown_counter_case(case_id + 1, scripts[case_id]);
		if (result != 0) return result + (case_id * 40);
	}
	return 0;
}

static int run_oop_missing_value_case(int case_id, const char *script) {
	static const int16_t initial_counters[6] = { 91, 92, 93, 94, 95, 96 };
	zoo_stat *stat;
	int16_t *out;
	int counter_id;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	stat = &test_state.board.stats[1];
	stat->x = 10;
	stat->y = 10;
	stat->cycle = 0;
	stat->data = (char *) script;
	stat->data_len = (int16_t) strlen(script);
	stat->data_pos = 0;
	test_state.oop_value = 321;
	for (counter_id = 0; counter_id < 6; counter_id++)
		*test_counter_pointer(counter_id) = initial_counters[counter_id];
	test_state.func_draw_sidebar = test_draw_sidebar;
	zoo_oop_execute(&test_state, 1, &stat->data_pos, "Empty value");
	if (case_id < 1 || case_id > 2) return 90;
	out = &oop_missing_value_outputs[(case_id - 1) * 11];
	out[0] = (int16_t) case_id;
	out[1] = test_state.world.info.health;
	out[2] = test_state.world.info.ammo;
	out[3] = test_state.world.info.gems;
	out[4] = test_state.world.info.torches;
	out[5] = test_state.world.info.score;
	out[6] = test_state.world.info.board_time_sec;
	out[7] = stat->cycle;
	out[8] = stat->data_pos;
	out[9] = stat->data_len;
	out[10] = test_state.oop_value;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		if (*test_counter_pointer(counter_id) != initial_counters[counter_id]) return 20 + counter_id;
	}
	if (stat->cycle != 5 || test_state.oop_value != 5) return 30;
	return 0;
}

uint32_t oop_missing_value_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_missing_value_outputs;
}

int32_t run_oop_missing_value_capture_checks(void) {
	static const char *scripts[2] = {
		"#GIVE HEALTH\r#CYCLE 5\r",
		"#TAKE HEALTH\r#CYCLE 5\r"
	};
	int case_id;
	for (case_id = 0; case_id < 2; case_id++) {
		int result = run_oop_missing_value_case(case_id + 1, scripts[case_id]);
		if (result != 0) return result + case_id * 40;
	}
	return 0;
}

static int run_oop_value_edge_case(int case_id, const char *script) {
	static const int16_t initial_counters[6] = { 91, 92, 93, 94, 95, 96 };
	zoo_stat *stat;
	int16_t *out;
	int counter_id;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	stat = &test_state.board.stats[1];
	stat->x = 10;
	stat->y = 10;
	stat->cycle = 0;
	stat->data = (char *) script;
	stat->data_len = (int16_t) strlen(script);
	stat->data_pos = 0;
	test_state.oop_value = 321;
	for (counter_id = 0; counter_id < 6; counter_id++)
		*test_counter_pointer(counter_id) = initial_counters[counter_id];
	test_state.func_draw_sidebar = test_draw_sidebar;
	zoo_oop_execute(&test_state, 1, &stat->data_pos, "Value edge");
	if (case_id < 1 || case_id > 4) return 90;
	out = &oop_value_edge_outputs[(case_id - 1) * 11];
	out[0] = (int16_t) case_id;
	out[1] = test_state.world.info.health;
	out[2] = test_state.world.info.ammo;
	out[3] = test_state.world.info.gems;
	out[4] = test_state.world.info.torches;
	out[5] = test_state.world.info.score;
	out[6] = test_state.world.info.board_time_sec;
	out[7] = stat->cycle;
	out[8] = stat->data_pos;
	out[9] = stat->data_len;
	out[10] = test_state.oop_value;
	return 0;
}

uint32_t oop_value_edge_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_value_edge_outputs;
}

int32_t run_oop_value_edge_capture_checks(void) {
	static const char *scripts[4] = {
		"#GIVE HEALTH -5\r#CYCLE 5\r",
		"#TAKE HEALTH -5\r#CYCLE 5\r",
		"#GIVE HEALTH 32768\r#CYCLE 5\r",
		"#TAKE HEALTH 32768\r#CYCLE 5\r"
	};
	int case_id;
	for (case_id = 0; case_id < 4; case_id++) {
		int result = run_oop_value_edge_case(case_id + 1, scripts[case_id]);
		if (result != 0) return result + case_id * 40;
	}
	return 0;
}

static int run_oop_nonpositive_counter_case(int case_id, const char *script) {
	static const int16_t initial_counters[6] = { 91, 92, 93, 94, 95, 96 };
	zoo_stat *stat;
	int16_t *out;
	int counter_id;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	stat = &test_state.board.stats[1];
	stat->x = 10;
	stat->y = 10;
	stat->cycle = 0;
	stat->data = (char *) script;
	stat->data_len = (int16_t) strlen(script);
	stat->data_pos = 0;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		*test_counter_pointer(counter_id) = initial_counters[counter_id];
	}
	test_state.func_draw_sidebar = test_draw_sidebar;
	zoo_oop_execute(&test_state, 1, &stat->data_pos, "Nonpositive counter value");
	if (oop_nonpositive_counter_output_count >= 2) return 90;
	out = &oop_nonpositive_counter_outputs[oop_nonpositive_counter_output_count * 10];
	out[0] = (int16_t) case_id;
	out[1] = test_state.world.info.health;
	out[2] = test_state.world.info.ammo;
	out[3] = test_state.world.info.gems;
	out[4] = test_state.world.info.torches;
	out[5] = test_state.world.info.score;
	out[6] = test_state.world.info.board_time_sec;
	out[7] = stat->cycle;
	out[8] = stat->data_pos;
	out[9] = stat->data_len;
	oop_nonpositive_counter_output_count++;
	for (counter_id = 0; counter_id < 6; counter_id++) {
		if (*test_counter_pointer(counter_id) != initial_counters[counter_id]) return 20 + counter_id;
	}
	if (stat->cycle != 0) return 30;
	return 0;
}

uint32_t oop_nonpositive_counter_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_nonpositive_counter_outputs;
}

int32_t run_oop_counter_nonpositive_capture_checks(void) {
	static const char *scripts[2] = {
		"#GIVE HEALTH 0 #CYCLE 5\r",
		"#TAKE HEALTH 0 #CYCLE 5\r"
	};
	int case_id;
	oop_nonpositive_counter_output_count = 0;
	for (case_id = 0; case_id < 2; case_id++) {
		int result = run_oop_nonpositive_counter_case(case_id + 25, scripts[case_id]);
		if (result != 0) return result + (case_id * 40);
	}
	return 0;
}

int32_t run_oop_zap_restore_checks(void) {
	static char source[] = OOP_ZAP_RESTORE_SOURCE;
	int16_t position = 0;
	size_t i;
	int colon_count;
	int apostrophe_count;
	int16_t *out = oop_zap_restore_outputs;
	size_t source_length = sizeof(source) - 1;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = source;
	test_state.board.stats[1].data_len = (int16_t) source_length;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	colon_count = 0;
	apostrophe_count = 0;
	for (i = 0; i < source_length; i++) {
		if (source[i] == ':') colon_count++;
		if (source[i] == '\'') apostrophe_count++;
	}
	if (colon_count != 1 || apostrophe_count != 2) return 1;
	*out++ = 1;
	*out++ = position;
	*out++ = test_state.board.stats[1].data_pos;
	*out++ = test_state.board.stats[1].data_len;
	for (i = 0; i < source_length; i++) *out++ = (uint8_t) source[i];

	zoo_oop_execute(&test_state, 1, &position, "Test");
	colon_count = 0;
	apostrophe_count = 0;
	for (i = 0; i < source_length; i++) {
		if (source[i] == ':') colon_count++;
		if (source[i] == '\'') apostrophe_count++;
	}
	if (colon_count != 3 || apostrophe_count != 0) return 2;
	*out++ = 2;
	*out++ = position;
	*out++ = test_state.board.stats[1].data_pos;
	*out++ = test_state.board.stats[1].data_len;
	for (i = 0; i < source_length; i++) *out++ = (uint8_t) source[i];
	return 0;
}

uint32_t oop_zap_restore_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_zap_restore_outputs;
}

int32_t run_oop_find_boundary_checks(void) {
	static char uppercase_continuation[] = "#IDLE\r:FOOBAR\r";
	static char lowercase_continuation[] = "#IDLE\r:FOObar\r";
	static char underscore_continuation[] = "#IDLE\r:FOO_BAR\r";
	static char exact_label[] = "#IDLE\r:FOO\r";
	static char *sources[] = {
		uppercase_continuation,
		lowercase_continuation,
		underscore_continuation,
		exact_label
	};
	static const int16_t expected_sent[] = {0, 0, 0, 1};
	static const int16_t expected_pos[] = {0, 0, 0, 5};
	int16_t *out = oop_find_boundary_outputs;
	int16_t case_index;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	for (case_index = 0; case_index < 4; case_index++) {
		bool sent;
		test_state.board.stats[1].data = sources[case_index];
		test_state.board.stats[1].data_len = (int16_t) strlen(sources[case_index]);
		test_state.board.stats[1].data_pos = 0;
		sent = zoo_oop_send(&test_state, 1, "FOO", false);
		if ((sent ? 1 : 0) != expected_sent[case_index]) return case_index + 1;
		if (test_state.board.stats[1].data_pos != expected_pos[case_index]) return case_index + 1;
		*out++ = case_index + 1;
		*out++ = sent ? 1 : 0;
		*out++ = test_state.board.stats[1].data_pos;
	}
	return 0;
}

uint32_t oop_find_boundary_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_find_boundary_outputs;
}

int32_t run_oop_bind_self_checks(void) {
	static char source[] = "#BIND SELF\r#CYCLE 7\r#END\r";
	static char other_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	static char alias_source[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	static char alias_target_source[] = "@TARGET\r#CYCLE 9\r#END\r";
	int16_t position, i;
	uint8_t *output = oop_bind_self_outputs;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(source) - 1);
	position = 0;
	oop_tracked_free_data = source;
	oop_tracked_free_length = sizeof(source) - 1;
	oop_tracked_free_count = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	oop_tracked_free_data = NULL;
	output[0] = (uint8_t) test_state.board.stats[1].cycle;
	output[1] = (uint8_t) test_state.board.stats[1].data_len;
	output[2] = (uint8_t) test_state.board.stats[1].data_pos;
	output[3] = (uint8_t) (test_state.board.stats[1].data == source);
	for (i = 0; i < test_state.board.stats[1].data_len; i++) output[4 + i] = (uint8_t) test_state.board.stats[1].data[i];
	if (test_state.board.stats[1].data != source) return 1;
	if (test_state.board.stats[1].data_len != (int16_t) (sizeof(source) - 1)) return 2;
	if (test_state.board.stats[1].cycle != 7) return 3;
	if (oop_tracked_free_count != 0) return 4;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 2;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = other_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(other_source) - 1);
	test_state.board.stats[2].x = 11;
	test_state.board.stats[2].y = 10;
	test_state.board.stats[2].data = target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(target_source) - 1);
	position = 0;
	oop_tracked_free_data = other_source;
	oop_tracked_free_length = sizeof(other_source) - 1;
	oop_tracked_free_count = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	oop_tracked_free_data = NULL;
	output = &oop_bind_self_outputs[4 + 25];
	output[0] = (uint8_t) test_state.board.stats[1].cycle;
	output[1] = (uint8_t) test_state.board.stats[1].data_len;
	output[2] = (uint8_t) test_state.board.stats[1].data_pos;
	output[3] = (uint8_t) (test_state.board.stats[1].data == target_source);
	for (i = 0; i < test_state.board.stats[1].data_len; i++) output[4 + i] = (uint8_t) test_state.board.stats[1].data[i];
	if (test_state.board.stats[1].data != target_source) return 5;
	if (test_state.board.stats[1].data_len != (int16_t) (sizeof(target_source) - 1)) return 6;
	if (test_state.board.stats[1].cycle != 9) return 7;
	if (oop_tracked_free_count != 1 || other_source[0] != '\0') return 8;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 3;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = alias_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(alias_source) - 1);
	test_state.board.stats[2].x = 11;
	test_state.board.stats[2].y = 10;
	test_state.board.stats[2].data = alias_target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(alias_target_source) - 1);
	test_state.board.stats[3].x = 12;
	test_state.board.stats[3].y = 10;
	test_state.board.stats[3].data = alias_source;
	test_state.board.stats[3].data_len = (int16_t) (sizeof(alias_source) - 1);
	position = 0;
	oop_tracked_free_data = alias_source;
	oop_tracked_free_length = sizeof(alias_source) - 1;
	oop_tracked_free_count = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	oop_tracked_free_data = NULL;
	if (test_state.board.stats[1].data != alias_target_source) return 9;
	if (test_state.board.stats[1].cycle != 9) return 10;
	if (test_state.board.stats[1].data_len != (int16_t) (sizeof(alias_target_source) - 1)) return 11;
	if (test_state.board.stats[1].data_pos != 0) return 12;
	if (test_state.board.stats[3].data != alias_source) return 13;
	if (test_state.board.stats[3].data_len != (int16_t) (sizeof(alias_source) - 1)) return 14;
	if (oop_tracked_free_count != 0 || alias_source[0] != '#') return 15;
	position = 13;
	zoo_oop_execute(&test_state, 3, &position, "Bind alias follower");
	if (test_state.board.stats[3].cycle != 5) return 16;
	if (test_state.board.stats[3].data != alias_source) return 17;
	if (test_state.board.stats[3].data_len != (int16_t) (sizeof(alias_source) - 1)) return 18;
	position = 13;
	zoo_oop_execute(&test_state, 3, &position, "Bind alias follower");
	if (test_state.board.stats[3].cycle != 5) return 19;
	return 0;
}

uint32_t oop_bind_self_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_bind_self_outputs;
}

static int32_t run_oop_bind_selector_case(int32_t case_id) {
	char bind_others[] = "#BIND OTHERS\r#CYCLE 5\r#END\r";
	char others_target[] = "@OTHER\r#CYCLE 9\r#END\r";
	char others_from_second[] = "#BIND OTHERS\r#CYCLE 5\r#END\r";
	char others_second_target[] = "@FIRST\r#CYCLE 13\r#END\r";
	char bind_all[] = "#BIND ALL\r#CYCLE 5\r#END\r";
	char all_target[] = "@FIRST\r#CYCLE 7\r#END\r";
	char bind_named[] = "#BIND TARGET\r#CYCLE 5\r#END\r";
	char named_target_first[] = "@target\r#CYCLE 9\r#END\r";
	char named_target_second[] = "@TARGET\r#CYCLE 11\r#END\r";
	char bind_missing[] = "#BIND MISSING\r#CYCLE 5\r#END\r";
	char *source;
	char *expected_target;
	char *second_target = NULL;
	char *third_target = NULL;
	int16_t source_stat;
	int16_t stat_count;
	int16_t target_stat;
	int16_t position = 0;
	int16_t expected_cycles[3] = {0, 0, 0};
	int16_t expected_length;
	int expected_free_count;
	int i, j, output_index;
	size_t source_length;
	int16_t *output = &oop_bind_selector_outputs[(case_id - 1) * OOP_BIND_SELECTOR_OUTPUT_STRIDE];

	memset(&test_state, 0, sizeof(test_state));
	target_stat = 0;
	if (case_id == 1) {
		source = bind_others;
		expected_target = others_target;
		source_stat = 1;
		stat_count = 2;
		target_stat = 2;
		expected_cycles[0] = 9;
		expected_length = (int16_t) (sizeof(others_target) - 1);
		expected_free_count = 1;
		second_target = others_target;
	} else if (case_id == 2) {
		source = bind_all;
		expected_target = all_target;
		source_stat = 2;
		stat_count = 2;
		target_stat = 1;
		expected_cycles[1] = 7;
		expected_length = (int16_t) (sizeof(all_target) - 1);
		expected_free_count = 1;
		second_target = all_target;
	} else if (case_id == 3) {
		source = bind_named;
		expected_target = named_target_first;
		source_stat = 1;
		stat_count = 3;
		target_stat = 2;
		expected_cycles[0] = 9;
		expected_length = (int16_t) (sizeof(named_target_first) - 1);
		expected_free_count = 1;
		second_target = named_target_first;
		third_target = named_target_second;
	} else if (case_id == 4) {
		source = bind_missing;
		expected_target = bind_missing;
		source_stat = 1;
		stat_count = 1;
		expected_cycles[0] = 5;
		expected_length = (int16_t) (sizeof(bind_missing) - 1);
		expected_free_count = 0;
	} else if (case_id == 5) {
		source = others_from_second;
		expected_target = others_second_target;
		source_stat = 2;
		stat_count = 2;
		target_stat = 1;
		expected_cycles[1] = 13;
		expected_length = (int16_t) (sizeof(others_second_target) - 1);
		expected_free_count = 1;
		second_target = others_second_target;
	} else {
		return 1;
	}

	test_state.board.stat_count = stat_count;
	for (i = 1; i <= stat_count; i++) {
		test_state.board.stats[i].x = (int16_t) (10 + i);
		test_state.board.stats[i].y = 10;
	}
	source_length = strlen(source);
	test_state.board.stats[source_stat].data = source;
	test_state.board.stats[source_stat].data_len = (int16_t) source_length;
	if (second_target != NULL) {
		int16_t target_stat = (case_id == 2 || case_id == 5) ? 1 : 2;
		test_state.board.stats[target_stat].data = second_target;
		test_state.board.stats[target_stat].data_len = (int16_t) strlen(second_target);
	}
	if (third_target != NULL) {
		test_state.board.stats[3].data = third_target;
		test_state.board.stats[3].data_len = (int16_t) strlen(third_target);
	}
	oop_tracked_free_data = source;
	oop_tracked_free_length = source_length;
	oop_tracked_free_count = 0;
	zoo_oop_execute(&test_state, source_stat, &position, "Bind selector");
	oop_tracked_free_data = NULL;

	output[0] = (uint8_t) case_id;
	output[1] = (uint8_t) test_state.board.stats[1].cycle;
	output[2] = (uint8_t) test_state.board.stats[2].cycle;
	output[3] = (uint8_t) test_state.board.stats[3].cycle;
	output[4] = (uint8_t) test_state.board.stats[source_stat].data_len;
	output[5] = target_stat;
	output_index = 6;
	for (i = 1; i <= 3; i++) {
		output[output_index++] = test_state.board.stats[i].data_len;
		output[output_index++] = test_state.board.stats[i].data_pos;
	}
	for (i = 1; i <= 2; i++) {
		for (j = i + 1; j <= 3; j++) {
			output[output_index++] = test_state.board.stats[i].data != NULL &&
				test_state.board.stats[i].data == test_state.board.stats[j].data;
		}
	}
	if (test_state.board.stats[source_stat].data_len < 0 ||
		test_state.board.stats[source_stat].data_len > OOP_BIND_SELECTOR_SCRIPT_CAPTURE) return 20;
	for (i = 0; i < OOP_BIND_SELECTOR_SCRIPT_CAPTURE; i++) {
		output[output_index++] = i < test_state.board.stats[source_stat].data_len &&
			test_state.board.stats[source_stat].data != NULL ?
			(uint8_t) test_state.board.stats[source_stat].data[i] : 0;
	}
	if (output_index != OOP_BIND_SELECTOR_OUTPUT_STRIDE) return 21;
	if (test_state.board.stats[source_stat].data != expected_target) return 2;
	if (test_state.board.stats[source_stat].data_len != expected_length) return 3;
	if (test_state.board.stats[source_stat].cycle != expected_cycles[source_stat - 1]) return 4;
	if (oop_tracked_free_count != expected_free_count) return 5;
	for (i = 1; i <= 3; i++) {
		if (test_state.board.stats[i].cycle != expected_cycles[i - 1]) return 6 + i;
	}
	return 0;
}

int32_t run_oop_bind_selector_checks(void) {
	int32_t case_id;
	int32_t result;
	for (case_id = 1; case_id <= OOP_BIND_SELECTOR_CASES; case_id++) {
		result = run_oop_bind_selector_case(case_id);
		if (result != 0) return case_id * 100 + result;
	}
	return 0;
}

uint32_t oop_bind_selector_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_bind_selector_outputs;
}

static void reset_oop_flow_case(char *source, int16_t source_length, uint8_t east_element) {
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 3;
	test_state.board.stats[1].p1 = 0;
	test_state.board.stats[1].p2 = 0;
	test_state.board.stats[1].p3 = 0;
	test_state.board.stats[1].step_x = 0;
	test_state.board.stats[1].step_y = 0;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].under.element = ZOO_E_EMPTY;
	test_state.board.stats[1].under.color = 0x70;
	test_state.board.stats[1].data = source;
	test_state.board.stats[1].data_len = source_length;
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x0F;
	test_state.board.tiles[11][10].element = east_element;
	test_state.board.tiles[11][10].color = 0x2A;
	test_state.world.info.health = 10;
	test_state.func_draw_sidebar = test_draw_sidebar;
}

static int16_t capture_oop_flow_output(int16_t case_id, int16_t output_index) {
	const zoo_stat *stat = &test_state.board.stats[1];
	int16_t *out = &oop_flow_outputs[output_index * OOP_FLOW_ROW_FIELDS];
	out[0] = case_id;
	out[1] = stat->cycle;
	out[2] = stat->data_pos;
	out[3] = stat->x;
	out[4] = stat->y;
	out[5] = stat->p1;
	out[6] = stat->p2;
	out[7] = stat->p3;
	out[8] = stat->step_x;
	out[9] = stat->step_y;
	out[10] = stat->data_len;
	out[11] = stat->under.element;
	out[12] = stat->under.color;
	out[13] = test_state.world.info.health;
	out[14] = test_state.world.info.ammo;
	out[15] = test_state.world.info.gems;
	out[16] = test_state.world.info.torches;
	out[17] = test_state.world.info.torch_ticks;
	out[18] = test_state.world.info.energizer_ticks;
	out[19] = test_state.world.info.score;
	out[20] = test_state.world.info.board_time_sec;
	out[21] = test_state.world.info.board_time_hsec;
	out[22] = test_state.world.info.current_board;
	out[23] = test_state.board.stat_count;
	out[24] = test_state.board.tiles[10][10].element;
	out[25] = test_state.board.tiles[10][10].color;
	out[26] = test_state.board.tiles[11][10].element;
	out[27] = test_state.board.tiles[11][10].color;
	return (int16_t) (output_index + 1);
}

uint32_t oop_flow_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_flow_outputs;
}

int32_t run_oop_flow_capture_checks(void) {
	static char idle_source[] = "#IDLE\r#CYCLE 7\r";
	static char end_source[] = "#END\r#CYCLE 9\r";
	static char endgame_source[] = "#ENDGAME\r#CYCLE 7\r";
	static char lock_source[] = "#LOCK\r#IDLE\r#UNLOCK\r#END\r";
	static char restart_source[] = "#RESTART\r#CYCLE 9\r";
	static char go_source[] = "#GO EAST #CYCLE 5\r";
	static char try_source[] = "#TRY EAST #CYCLE 5\r";
	static char bounded_label_source[] = "\r:LOOP\r#GIVE SCORE 1\r#SEND LOOP\r";
	static char locked_label_source[] = "#LOCK\r:LOOP\r#GIVE SCORE 1\r#SEND LOOP\r";
	static char *const sources[7] = {
		idle_source, end_source, endgame_source, lock_source,
		restart_source, go_source, try_source
	};
	static const int16_t source_lengths[7] = {
		(int16_t) (sizeof(idle_source) - 1),
		(int16_t) (sizeof(end_source) - 1),
		(int16_t) (sizeof(endgame_source) - 1),
		(int16_t) (sizeof(lock_source) - 1),
		(int16_t) (sizeof(restart_source) - 1),
		(int16_t) (sizeof(go_source) - 1),
		(int16_t) (sizeof(try_source) - 1)
	};
	static char cycle_zero_source[] = "#CYCLE 0\r";
	static char cycle_negative_source[] = "#CYCLE -5\r";
	static char cycle_zero_same_line_source[] = "#CYCLE 0 #GIVE SCORE 7\r";
	static char cycle_negative_same_line_source[] = "#CYCLE -5 #GIVE SCORE 8\r";
	static char cycle_five_same_line_source[] = "#CYCLE 5 #GIVE SCORE 9\r";
	static char cycle_one_same_line_source[] = "#CYCLE 1 #GIVE SCORE 10\r";
	static char end_same_line_source[] = "#END #GIVE SCORE 11\r";
	static char endgame_same_line_source[] = "#ENDGAME #GIVE SCORE 12\r";
	static char idle_same_line_source[] = "#IDLE #GIVE SCORE 13\r";
	static char restart_same_line_source[] = "#RESTART #GIVE SCORE 14\r";
	static char cycle_max_source[] = "#CYCLE 32767\r";
	static char cycle_int_wrap_source[] = "#CYCLE 32768\r";
	static char cycle_low_word_source[] = "#CYCLE 65537\r";
	static char cycle_longint_overflow_source[] = "#CYCLE 2147483648\r";
	static char locked_if_loop_source[] = "#SET READY\r#LOCK\r:LOOP\r#GIVE SCORE 1\r#IF READY #SEND TURN\r#END\r:TURN\r#CLEAR READY\r#SEND LOOP\r";
	int16_t output_index = 0;

	memset(&test_state, 0, sizeof(test_state));
	reset_oop_flow_case(sources[0], source_lengths[0], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(1, output_index);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(2, output_index);

	reset_oop_flow_case(sources[1], source_lengths[1], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(3, output_index);

	reset_oop_flow_case(sources[2], source_lengths[2], ZOO_E_EMPTY);
	test_state.world.info.health = 10;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(4, output_index);

	reset_oop_flow_case(sources[3], source_lengths[3], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(5, output_index);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(6, output_index);

	reset_oop_flow_case(sources[4], source_lengths[4], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(7, output_index);

	reset_oop_flow_case(sources[5], source_lengths[5], ZOO_E_BOARD_EDGE);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(8, output_index);

	reset_oop_flow_case(sources[5], source_lengths[5], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(9, output_index);

	reset_oop_flow_case(sources[6], source_lengths[6], ZOO_E_BOARD_EDGE);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(10, output_index);

	reset_oop_flow_case(sources[6], source_lengths[6], ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(11, output_index);

	reset_oop_flow_case(bounded_label_source, (int16_t) (sizeof(bounded_label_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(12, output_index);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(13, output_index);

	reset_oop_flow_case(locked_label_source, (int16_t) (sizeof(locked_label_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(14, output_index);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(15, output_index);

	reset_oop_flow_case(cycle_zero_source, (int16_t) (sizeof(cycle_zero_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(16, output_index);

	reset_oop_flow_case(cycle_negative_source, (int16_t) (sizeof(cycle_negative_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(17, output_index);

	reset_oop_flow_case(cycle_zero_same_line_source, (int16_t) (sizeof(cycle_zero_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(18, output_index);

	reset_oop_flow_case(cycle_negative_same_line_source, (int16_t) (sizeof(cycle_negative_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(19, output_index);

	reset_oop_flow_case(cycle_five_same_line_source, (int16_t) (sizeof(cycle_five_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(20, output_index);

	reset_oop_flow_case(cycle_one_same_line_source, (int16_t) (sizeof(cycle_one_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(21, output_index);

	reset_oop_flow_case(end_same_line_source, (int16_t) (sizeof(end_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(22, output_index);

	reset_oop_flow_case(endgame_same_line_source, (int16_t) (sizeof(endgame_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(23, output_index);

	reset_oop_flow_case(idle_same_line_source, (int16_t) (sizeof(idle_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(24, output_index);

	reset_oop_flow_case(restart_same_line_source, (int16_t) (sizeof(restart_same_line_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(25, output_index);

	reset_oop_flow_case(cycle_max_source, (int16_t) (sizeof(cycle_max_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(26, output_index);

	reset_oop_flow_case(cycle_int_wrap_source, (int16_t) (sizeof(cycle_int_wrap_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(27, output_index);

	reset_oop_flow_case(cycle_low_word_source, (int16_t) (sizeof(cycle_low_word_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(28, output_index);

	reset_oop_flow_case(cycle_longint_overflow_source, (int16_t) (sizeof(cycle_longint_overflow_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(29, output_index);

	reset_oop_flow_case(locked_if_loop_source, (int16_t) (sizeof(locked_if_loop_source) - 1), ZOO_E_EMPTY);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flow probe");
	output_index = capture_oop_flow_output(30, output_index);

	return output_index == 30 ? 0 : 1;
}

int32_t run_oop_flow_control_checks(void) {
	static char idle_source[] = "#IDLE\r#CYCLE 7\r";
	static char end_source[] = "#END\r#CYCLE 9\r";
	static char endgame_source[] = "#ENDGAME\r#CYCLE 7\r";
	static char lock_source[] = "#LOCK\r#IDLE\r#UNLOCK\r#END\r";
	static char restart_source[] = "#RESTART\r#CYCLE 9\r";
	static char go_source[] = "#GO EAST #CYCLE 5\r";
	int16_t position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = idle_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(idle_source) - 1);
	test_state.board.stats[1].cycle = 3;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].cycle != 3 || position != 6) return 1;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].cycle != 7) return 2;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = end_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(end_source) - 1);
	test_state.board.stats[1].cycle = 3;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].cycle != 3 || position != -1) return 3;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = endgame_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(endgame_source) - 1);
	test_state.board.stats[1].cycle = 3;
	test_state.world.info.health = 10;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.world.info.health != 0 || test_state.board.stats[1].cycle != 7) return 4;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = lock_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(lock_source) - 1);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].p2 != 1) return 5;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].p2 != 0 || position != -1) return 6;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = restart_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(restart_source) - 1);
	test_state.board.stats[1].cycle = 3;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (position != 0 || test_state.board.stats[1].cycle != 3) return 7;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = go_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(go_source) - 1);
	test_state.board.tiles[11][10].element = ZOO_E_BOARD_EDGE;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (position != 0 || test_state.board.stats[1].cycle != 0) return 8;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = go_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(go_source) - 1);
	test_state.board.tiles[11][10].element = ZOO_E_EMPTY;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (position != (int16_t) (sizeof(go_source) - 1) || test_state.board.stats[1].cycle != 0) return 9;

	return 0;
}

static int16_t production_oop_random(zoo_state *state, int16_t max) {
	return zoo_random_next(&state->random_seed, max);
}

static void reset_oop_random_walk_case(char *source, uint32_t seed) {
	memset(&test_state, 0, sizeof(test_state));
	test_state.func_random = production_oop_random;
	test_state.random_seed = seed;
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 1;
	test_state.board.stats[1].under.element = ZOO_E_EMPTY;
	test_state.board.stats[1].under.color = 0x70;
	test_state.board.stats[1].data = source;
	test_state.board.stats[1].data_len = (int16_t) strlen(source);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x0F;
	test_state.board.tiles[9][10].element = ZOO_E_EMPTY;
	test_state.board.tiles[11][10].element = ZOO_E_EMPTY;
	test_state.board.tiles[10][9].element = ZOO_E_EMPTY;
	test_state.board.tiles[10][11].element = ZOO_E_EMPTY;
	test_state.world.info.health = 10;
}

static int16_t capture_oop_random_walk_output(int16_t case_id, int16_t position,
	int16_t output_index) {
	int16_t *out = &oop_random_walk_outputs[output_index * 11];
	const zoo_stat *stat = &test_state.board.stats[1];
	out[0] = case_id;
	out[1] = position;
	out[2] = stat->x;
	out[3] = stat->y;
	out[4] = stat->step_x;
	out[5] = stat->step_y;
	out[6] = stat->data_pos;
	out[7] = test_state.board.tiles[10][10].element;
	out[8] = test_state.board.tiles[stat->x][stat->y].element;
	out[9] = test_state.random_seed & 0xFFFFU;
	out[10] = test_state.random_seed >> 16;
	return (int16_t) (output_index + 1);
}

uint32_t oop_random_walk_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_random_walk_outputs;
}

int32_t run_oop_random_walk_capture_checks(void) {
	static char rndns_source[] = "/RNDNS\r";
	static char rndne_source[] = "/RNDNE\r";
	static char rndp_source[] = "/RNDP NORTH\r";
	static char *const sources[6] = {
		rndns_source, rndns_source, rndne_source, rndne_source, rndp_source, rndp_source
	};
	static const uint32_t seeds[6] = {0, 2, 0, 2, 0, 2};
	int16_t output_index = 0;
	int16_t case_id;
	int16_t position;
	for (case_id = 0; case_id < 6; case_id++) {
		reset_oop_random_walk_case(sources[case_id], seeds[case_id]);
		position = 0;
		zoo_oop_execute(&test_state, 1, &position, "Random direction probe");
		output_index = capture_oop_random_walk_output(case_id + 1, position, output_index);
	}
	return output_index == 6 ? 0 : 1;
}

int32_t run_oop_object_command_checks(void) {
	static char become_source[] = "#BECOME SOLID\r";
	static char die_source[] = "#DIE\r";
	static char put_source[] = "#PUT N SOLID\r#END\r";
	static char put_edge_source[] = "#PUT N SOLID\r#END\r";
	static char change_source[] = "#CHANGE EMPTY SOLID\r";
	static char char_source[] = "#CHAR 65\r#END\r";
	static char walk_source[] = "#WALK WEST\r#END\r";
	int16_t position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = become_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(become_source) - 1);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x2A;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.tiles[10][10].element != ZOO_E_SOLID) return 1;
	if (test_state.board.tiles[10][10].color != 0x0F) return 2;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = die_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(die_source) - 1);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.tiles[10][10].element != ZOO_E_EMPTY) return 3;
	if (test_state.board.tiles[10][10].color != 0x70) return 4;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = put_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(put_source) - 1);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][9].element = ZOO_E_EMPTY;
	test_state.board.tiles[10][9].color = 0x2A;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.tiles[10][9].element != ZOO_E_SOLID) return 5;
	if (test_state.board.tiles[10][9].color != 0x2A) return 6;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 1;
	test_state.board.stats[1].data = put_edge_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(put_edge_source) - 1);
	test_state.board.tiles[10][1].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][0].element = ZOO_E_EMPTY;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.tiles[10][0].element != ZOO_E_EMPTY) return 7;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = change_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(change_source) - 1);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.tiles[1][1].element != ZOO_E_SOLID) return 8;
	if (test_state.board.tiles[60][25].element != ZOO_E_SOLID) return 9;
	if (test_state.board.tiles[10][10].element != ZOO_E_OBJECT) return 10;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = char_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(char_source) - 1);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].p1 != 65) return 11;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = walk_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(walk_source) - 1);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.board.stats[1].step_x != -1 || test_state.board.stats[1].step_y != 0) return 12;

	return 0;
}

uint32_t oop_char_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_char_outputs;
}

int32_t run_oop_char_capture_checks(void) {
	static const char *scripts[8] = {
		"#CHAR -32768 #CYCLE 5\r",
		"#CHAR -1 #CYCLE 5\r",
		"#CHAR 0 #CYCLE 5\r",
		"#CHAR 1 #CYCLE 5\r",
		"#CHAR 127 #CYCLE 5\r",
		"#CHAR 255 #CYCLE 5\r",
		"#CHAR 256 #CYCLE 5\r",
		"#CHAR 32767 #CYCLE 5\r"
	};
	int case_index;
	for (case_index = 0; case_index < 8; case_index++) {
		int16_t position = 0;
		int output_index = case_index * 4;
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 1;
		test_state.board.stats[1].x = 10;
		test_state.board.stats[1].y = 10;
		test_state.board.stats[1].cycle = 3;
		test_state.board.stats[1].p1 = 0xA5;
		test_state.board.stats[1].data = (char *) scripts[case_index];
		test_state.board.stats[1].data_len = (int16_t) strlen(scripts[case_index]);
		test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
		test_state.board.tiles[10][10].color = 0x0F;
		zoo_oop_execute(&test_state, 1, &position, "Char probe");
		oop_char_outputs[output_index] = (int16_t) (case_index + 1);
		oop_char_outputs[output_index + 1] = test_state.board.stats[1].p1;
		oop_char_outputs[output_index + 2] = test_state.board.stats[1].cycle;
		oop_char_outputs[output_index + 3] = position;
	}
	return 0;
}

uint32_t oop_put_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_put_outputs;
}

int32_t run_oop_put_capture_checks(void) {
	static const char *scripts[8] = {
		"#PUT NORTH SOLID\r#END\r",
		"#PUT NORTH SOLID\r#END\r",
		"#PUT SOUTH SOLID\r#END\r",
		"#PUT SOUTH SOLID\r#END\r",
		"#PUT EAST SOLID\r#END\r",
		"#PUT EAST SOLID\r#END\r",
		"#PUT WEST SOLID\r#END\r",
		"#PUT WEST SOLID\r#END\r"
	};
	static const int16_t source_x[8] = {10, 10, 10, 10, 59, 60, 1, 2};
	static const int16_t source_y[8] = {10, 1, 23, 24, 10, 10, 10, 10};
	static const int16_t delta_x[8] = {0, 0, 0, 0, 1, 1, -1, -1};
	static const int16_t delta_y[8] = {-1, -1, 1, 1, 0, 0, 0, 0};
	int case_index;
	for (case_index = 0; case_index < 8; case_index++) {
		int16_t position = 0;
		int16_t target_x = source_x[case_index] + delta_x[case_index];
		int16_t target_y = source_y[case_index] + delta_y[case_index];
		int16_t observed_x = source_x[case_index];
		int16_t observed_y = source_y[case_index];
		int output_index = case_index * 10;
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 1;
		test_state.board.stats[1].x = source_x[case_index];
		test_state.board.stats[1].y = source_y[case_index];
		test_state.board.stats[1].cycle = 3;
		test_state.board.stats[1].data_pos = 0;
		test_state.board.stats[1].data = (char *) scripts[case_index];
		test_state.board.stats[1].data_len = (int16_t) strlen(scripts[case_index]);
		test_state.board.tiles[source_x[case_index]][source_y[case_index]].element = ZOO_E_OBJECT;
		test_state.board.tiles[source_x[case_index]][source_y[case_index]].color = 0x0F;
		if (target_x >= 0 && target_x <= ZOO_BOARD_WIDTH
			&& target_y >= 0 && target_y < ZOO_BOARD_HEIGHT) {
			observed_x = target_x;
			observed_y = target_y;
			test_state.board.tiles[target_x][target_y].element = ZOO_E_EMPTY;
			test_state.board.tiles[target_x][target_y].color = 0x2A;
		}
		zoo_oop_execute(&test_state, 1, &position, "PUT edge probe");
		oop_put_outputs[output_index] = (int16_t) (case_index + 1);
		oop_put_outputs[output_index + 1] = target_x;
		oop_put_outputs[output_index + 2] = target_y;
		oop_put_outputs[output_index + 3] = observed_x;
		oop_put_outputs[output_index + 4] = observed_y;
		oop_put_outputs[output_index + 5] = test_state.board.tiles[observed_x][observed_y].element;
		oop_put_outputs[output_index + 6] = test_state.board.tiles[observed_x][observed_y].color;
		oop_put_outputs[output_index + 7] = test_state.board.stats[1].cycle;
		oop_put_outputs[output_index + 8] = test_state.board.stats[1].data_pos;
		oop_put_outputs[output_index + 9] = position;
	}
	return 0;
}

uint32_t oop_change_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_change_outputs;
}

int32_t run_oop_change_capture_checks(void) {
	static char script[] = "#CHANGE EMPTY SOLID\r#END\r";
	int16_t position = 0;
	int16_t x;
	int16_t y;
	int output_index = 0;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 3;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data = script;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(script) - 1);
	for (y = 0; y <= ZOO_BOARD_HEIGHT; y++) {
		for (x = 0; x <= ZOO_BOARD_WIDTH; x++) {
			test_state.board.tiles[x][y].element = ZOO_E_EMPTY;
			test_state.board.tiles[x][y].color = (uint8_t) ((x * 31 + y * 17) & 0xFF);
		}
	}
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x1F;
	test_state.board.tiles[11][10].element = ZOO_E_PLAYER;
	test_state.board.tiles[11][10].color = 0x0F;
	test_state.board.tiles[20][20].element = ZOO_E_SOLID;
	test_state.board.tiles[20][20].color = 0x3C;
	zoo_oop_execute(&test_state, 1, &position, "CHANGE map probe");
	for (y = 0; y <= ZOO_BOARD_HEIGHT; y++) {
		for (x = 0; x <= ZOO_BOARD_WIDTH; x++) {
			oop_change_outputs[output_index++] = test_state.board.tiles[x][y].element;
			oop_change_outputs[output_index++] = test_state.board.tiles[x][y].color;
		}
	}
	return 0;
}

int32_t run_oop_flag_and_send_command_checks(void) {
	static char set_source[] = "#SET ALPHA\r#END\r";
	static char clear_source[] = "#CLEAR ALPHA\r#END\r";
	static char send_source[] = "#SEND TARGET\r#CYCLE 7\r#END\r:TARGET\r#CYCLE 9\r#END\r";
	static char cross_send_source[] = "#SEND VILLAIN:HELLO\r#CYCLE 5\r#END\r";
	static char cross_target_source[] = "@VILLAIN\r:HELLO\r#CYCLE 9\r#END\r";
	int16_t position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = set_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(set_source) - 1);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (zoo_flag_get_id(&test_state, "ALPHA") < 0) return 1;

	memset(&test_state, 0, sizeof(test_state));
	zoo_flag_set(&test_state, "ALPHA");
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = clear_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(clear_source) - 1);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (zoo_flag_get_id(&test_state, "ALPHA") >= 0) return 2;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = send_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(send_source) - 1);
	test_state.board.stats[1].data_pos = 0;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Test");
	if (test_state.board.stats[1].cycle != 9) return 3;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 2;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = cross_send_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(cross_send_source) - 1);
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[2].x = 20;
	test_state.board.stats[2].y = 10;
	test_state.board.stats[2].data = cross_target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(cross_target_source) - 1);
	test_state.board.stats[2].data_pos = 3;
	test_state.board.stats[2].p2 = 1;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Test");
	if (test_state.board.stats[1].cycle != 5 || test_state.board.stats[2].data_pos != 3) return 4;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 2;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = cross_send_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(cross_send_source) - 1);
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[2].x = 20;
	test_state.board.stats[2].y = 10;
	test_state.board.stats[2].data = cross_target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(cross_target_source) - 1);
	test_state.board.stats[2].data_pos = 3;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Test");
	if (test_state.board.stats[1].cycle != 5 || test_state.board.stats[2].data_pos != 8) return 5;
	zoo_oop_execute(&test_state, 2, &test_state.board.stats[2].data_pos, "Villain");
	if (test_state.board.stats[2].cycle != 9) return 6;

	return 0;
}

static void capture_oop_send_result(size_t *output_index, bool sent, int16_t data_pos) {
	uint16_t encoded = (uint16_t) data_pos;
	oop_send_capture_outputs[(*output_index)++] = sent ? 1 : 0;
	oop_send_capture_outputs[(*output_index)++] = (uint8_t) encoded;
	oop_send_capture_outputs[(*output_index)++] = (uint8_t) (encoded >> 8);
}

static void capture_oop_send_i16(size_t *output_index, int16_t value) {
	uint16_t encoded = (uint16_t) value;
	oop_send_capture_outputs[(*output_index)++] = (uint8_t) encoded;
	oop_send_capture_outputs[(*output_index)++] = (uint8_t) (encoded >> 8);
}

uint32_t oop_send_capture_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_send_capture_outputs;
}

int32_t run_oop_send_capture_checks(void) {
	static char self_source[] = "@SENDER\r:GO\r#END\r";
	static char sender_source[] = "@SENDER\r";
	static char locked_target_source[] = "@VILLAIN\r:HELLO\r";
	static char open_target_source[] = "@villain\r:hello\r";
	static char self_dispatch_source[] = "#SEND GO\r#CYCLE 13\r#END\r:GO\r#CYCLE 17\r#END\r";
	static char cross_dispatch_source[] = "#SEND VILLAIN:HELLO\r#CYCLE 5\r#END\r";
	static char locked_dispatch_target_source[] = "@VILLAIN\r:HELLO\r#CYCLE 3\r#END\r";
	static char open_dispatch_target_source[] = "@villain\r:hello\r#CYCLE 9\r#END\r";
	bool sent;
	size_t output_index = 0;
	int16_t target_start_position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].data = self_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(self_source) - 1);
	test_state.board.stats[1].p2 = 1;
	sent = zoo_oop_send(&test_state, 1, "GO", false);
	if (!sent || test_state.board.stats[1].data_pos != 7) return 1;
	capture_oop_send_i16(&output_index, sent ? 1 : 0);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].data = self_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(self_source) - 1);
	test_state.board.stats[1].p2 = 1;
	sent = zoo_oop_send(&test_state, -1, "GO", false);
	if (sent || test_state.board.stats[1].data_pos != 0) return 2;
	capture_oop_send_i16(&output_index, sent ? 1 : 0);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 3;
	test_state.board.stats[1].data = sender_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(sender_source) - 1);
	test_state.board.stats[2].data = locked_target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(locked_target_source) - 1);
	test_state.board.stats[2].p2 = 1;
	test_state.board.stats[3].data = open_target_source;
	test_state.board.stats[3].data_len = (int16_t) (sizeof(open_target_source) - 1);
	sent = zoo_oop_send(&test_state, 1, "VILLAIN:HELLO", false);
	if (sent || test_state.board.stats[2].data_pos != 0 || test_state.board.stats[3].data_pos != 8) return 3;
	capture_oop_send_i16(&output_index, sent ? 1 : 0);
	capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].data = self_dispatch_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(self_dispatch_source) - 1);
	test_state.board.stats[1].p2 = 1;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Self send dispatch");
	if (test_state.board.stats[1].cycle != 17) return 4;
	capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 3;
	test_state.board.stats[1].data = cross_dispatch_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(cross_dispatch_source) - 1);
	test_state.board.stats[2].data = locked_dispatch_target_source;
	test_state.board.stats[2].data_len = (int16_t) (sizeof(locked_dispatch_target_source) - 1);
	test_state.board.stats[2].p2 = 1;
	test_state.board.stats[3].data = open_dispatch_target_source;
	test_state.board.stats[3].data_len = (int16_t) (sizeof(open_dispatch_target_source) - 1);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Cross-object send dispatch");
	if (test_state.board.stats[1].cycle != 5
		|| test_state.board.stats[2].data_pos != 0
		|| test_state.board.stats[3].data_pos != 8) return 5;
	target_start_position = test_state.board.stats[3].data_pos;
	zoo_oop_execute(&test_state, 3, &test_state.board.stats[3].data_pos, "Villain target");
	if (test_state.board.stats[3].cycle != 9) return 6;
	capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
	capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
	capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
	capture_oop_send_i16(&output_index, target_start_position);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
	capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);

	{
		static char implicit_label_source[] = "#HELLO\r:HELLO\r#CYCLE 17\r#END\r";
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 1;
		test_state.board.stats[1].data = implicit_label_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(implicit_label_source) - 1);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Implicit label dispatch");
		if (test_state.board.stats[1].cycle != 17 || test_state.board.stats[1].data_pos != -1) return 7;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
	}

	{
		static char implicit_cross_sender_source[] = "#VILLAIN:HELLO\r#CYCLE 5\r#END\r";
		static char implicit_cross_locked_source[] = "@VILLAIN\r:HELLO\r#CYCLE 3\r#END\r";
		static char implicit_cross_open_source[] = "@villain\r:hello\r#CYCLE 9\r#END\r";
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 3;
		test_state.board.stats[1].data = implicit_cross_sender_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(implicit_cross_sender_source) - 1);
		test_state.board.stats[2].data = implicit_cross_locked_source;
		test_state.board.stats[2].data_len = (int16_t) (sizeof(implicit_cross_locked_source) - 1);
		test_state.board.stats[2].p2 = 1;
		test_state.board.stats[3].data = implicit_cross_open_source;
		test_state.board.stats[3].data_len = (int16_t) (sizeof(implicit_cross_open_source) - 1);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Implicit cross-object dispatch");
		target_start_position = test_state.board.stats[3].data_pos;
		zoo_oop_execute(&test_state, 3, &test_state.board.stats[3].data_pos, "Implicit cross-object target");
		if (test_state.board.stats[1].cycle != 5
			|| test_state.board.stats[2].data_pos != 0
			|| target_start_position != 8
			|| test_state.board.stats[3].cycle != 9) return 8;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, target_start_position);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
	}

	{
		static char implicit_missing_sender_source[] = "#VILLAIN:HELLO\r#CYCLE 7\r#END\r";
		static char implicit_missing_first_source[] = "@VILLAIN\r:OTHER\r#CYCLE 3\r#END\r";
		static char implicit_missing_second_source[] = "@villain\r:world\r#CYCLE 9\r#END\r";
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 3;
		test_state.board.stats[1].data = implicit_missing_sender_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(implicit_missing_sender_source) - 1);
		test_state.board.stats[2].data = implicit_missing_first_source;
		test_state.board.stats[2].data_len = (int16_t) (sizeof(implicit_missing_first_source) - 1);
		test_state.board.stats[3].data = implicit_missing_second_source;
		test_state.board.stats[3].data_len = (int16_t) (sizeof(implicit_missing_second_source) - 1);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Implicit missing cross-object label");
		if (test_state.board.stats[1].cycle != 7
			|| test_state.board.stats[1].data_pos != -1
			|| test_state.board.stats[2].data_pos != 0
			|| test_state.board.stats[3].data_pos != 0) return 9;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
	}

	{
		static char conditional_sender_source[] = "#IF READY #SEND VILLAIN:GO\r#CYCLE 5\r#END\r";
		static char conditional_target_source[] = "@VILLAIN\r:GO\r#CYCLE 9\r#END\r";
		int scenario;
		for (scenario = 0; scenario < 2; scenario++) {
			bool flag_present = scenario == 0;
			int16_t target_start_position;
			int16_t has_ready;
			memset(&test_state, 0, sizeof(test_state));
			test_state.board.stat_count = 2;
			test_state.world.info.health = 91;
			test_state.world.info.ammo = 7;
			test_state.world.info.gems = 8;
			test_state.board.stats[1].x = 10;
			test_state.board.stats[1].y = 10;
			test_state.board.stats[1].cycle = 3;
			test_state.board.stats[1].data = conditional_sender_source;
			test_state.board.stats[1].data_len = (int16_t) (sizeof(conditional_sender_source) - 1);
			test_state.board.stats[2].x = 12;
			test_state.board.stats[2].y = 10;
			test_state.board.stats[2].cycle = 4;
			test_state.board.stats[2].data = conditional_target_source;
			test_state.board.stats[2].data_len = (int16_t) (sizeof(conditional_target_source) - 1);
			test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
			test_state.board.tiles[10][10].color = 0x2A;
			test_state.board.tiles[12][10].element = ZOO_E_OBJECT;
			test_state.board.tiles[12][10].color = 0x2B;
			if (flag_present) init_oop_flag_slot(0, "READY", 0);
			has_ready = zoo_flag_get_id(&test_state, "READY") >= 0;
			if (has_ready != (flag_present ? 1 : 0)) return 11 + scenario;
			capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
			capture_oop_send_i16(&output_index, has_ready);
			zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos,
				"Conditional cross-object send");
			target_start_position = test_state.board.stats[2].data_pos;
			if (target_start_position != 0) {
				zoo_oop_execute(&test_state, 2, &test_state.board.stats[2].data_pos,
					"Conditional send target");
			}
			if (test_state.board.stats[1].cycle != 5
				|| test_state.board.stats[1].data_pos != -1
				|| target_start_position != (flag_present ? 8 : 0)
				|| test_state.board.stats[2].data_pos != (flag_present ? -1 : 0)
				|| test_state.board.stats[2].cycle != (flag_present ? 9 : 4)
				|| test_state.board.stat_count != 2
				|| test_state.world.info.health != 91) return 13 + scenario;
			capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
			capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
			capture_oop_send_i16(&output_index, target_start_position);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
			capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
			capture_oop_send_i16(&output_index, test_state.board.stat_count);
			capture_oop_send_i16(&output_index, test_state.world.info.health);
		}
	}

	{
		static char duplicate_self_label_source[] = "#SEND GO\r#CYCLE 13\r#END\r:GO\r#CYCLE 17\r#END\r:GO\r#CYCLE 23\r#END\r";
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 1;
		test_state.board.stats[1].data = duplicate_self_label_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(duplicate_self_label_source) - 1);
		sent = zoo_oop_send(&test_state, 1, "GO", false);
		if (!sent || test_state.board.stats[1].data_pos != 23) return 15;
		capture_oop_send_i16(&output_index, sent ? 1 : 0);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		test_state.board.stats[1].data_pos = 0;
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Duplicate self labels");
		if (test_state.board.stats[1].cycle != 17 || test_state.board.stats[1].data_pos != -1) return 16;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stat_count);
	}

	{
		static char duplicate_cross_sender_source[] = "#SEND VILLAIN:HELLO\r#CYCLE 5\r#END\r";
		static char duplicate_cross_locked_source[] = "@VILLAIN\r:HELLO\r#CYCLE 3\r#END\r";
		static char duplicate_cross_first_source[] = "@villain\r:hello\r#CYCLE 7\r#END\r";
		static char duplicate_cross_second_source[] = "@VILLAIN\r:HELLO\r#CYCLE 9\r#END\r";
		int16_t first_target_start_position;
		int16_t second_target_start_position;
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 4;
		test_state.board.stats[1].data = duplicate_cross_sender_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(duplicate_cross_sender_source) - 1);
		test_state.board.stats[1].cycle = 2;
		test_state.board.stats[2].data = duplicate_cross_locked_source;
		test_state.board.stats[2].data_len = (int16_t) (sizeof(duplicate_cross_locked_source) - 1);
		test_state.board.stats[2].cycle = 3;
		test_state.board.stats[2].p2 = 1;
		test_state.board.stats[3].data = duplicate_cross_first_source;
		test_state.board.stats[3].data_len = (int16_t) (sizeof(duplicate_cross_first_source) - 1);
		test_state.board.stats[3].cycle = 4;
		test_state.board.stats[4].data = duplicate_cross_second_source;
		test_state.board.stats[4].data_len = (int16_t) (sizeof(duplicate_cross_second_source) - 1);
		test_state.board.stats[4].cycle = 6;
		test_state.world.info.health = 91;
		test_state.random_seed = 1234;
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos,
			"Duplicate cross-object sends");
		first_target_start_position = test_state.board.stats[3].data_pos;
		second_target_start_position = test_state.board.stats[4].data_pos;
		if (first_target_start_position != 0) {
			zoo_oop_execute(&test_state, 3, &test_state.board.stats[3].data_pos,
				"First unlocked duplicate");
		}
		if (second_target_start_position != 0) {
			zoo_oop_execute(&test_state, 4, &test_state.board.stats[4].data_pos,
				"Second unlocked duplicate");
		}
		if (test_state.board.stats[1].cycle != 5
			|| test_state.board.stats[1].data_pos != -1
			|| test_state.board.stats[2].data_pos != 0
			|| first_target_start_position != 8
			|| test_state.board.stats[3].cycle != 7
			|| test_state.board.stats[3].data_pos != -1
			|| second_target_start_position != 8
			|| test_state.board.stats[4].cycle != 9
			|| test_state.board.stats[4].data_pos != -1
			|| test_state.board.stat_count != 4
			|| test_state.world.info.health != 91
			|| test_state.random_seed != 1234) return 17;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, first_target_start_position);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
		capture_oop_send_i16(&output_index, second_target_start_position);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].p2);
		capture_oop_send_i16(&output_index, test_state.board.stat_count);
		capture_oop_send_i16(&output_index, test_state.world.info.health);
		capture_oop_send_i16(&output_index, (int16_t) (test_state.random_seed & 0xFFFF));
		capture_oop_send_i16(&output_index, (int16_t) (test_state.random_seed >> 16));
	}

	{
		static char interleaved_sender_source[] = "#SEND VILLAIN:GO\r#CYCLE 5\r#END\r";
		static char interleaved_missing_label_source[] = "@villain\r:OTHER\r#CYCLE 3\r#END\r";
		static char interleaved_locked_match_source[] = "@VILLAIN\r:GO\r#CYCLE 7\r#END\r";
		static char interleaved_eligible_match_source[] = "@VILLAIN\r:go\r#CYCLE 9\r#END\r";
		int16_t eligible_target_start_position;
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.stat_count = 4;
		test_state.board.stats[1].data = interleaved_sender_source;
		test_state.board.stats[1].data_len = (int16_t) (sizeof(interleaved_sender_source) - 1);
		test_state.board.stats[1].cycle = 2;
		test_state.board.stats[2].data = interleaved_missing_label_source;
		test_state.board.stats[2].data_len = (int16_t) (sizeof(interleaved_missing_label_source) - 1);
		test_state.board.stats[2].cycle = 3;
		test_state.board.stats[3].data = interleaved_locked_match_source;
		test_state.board.stats[3].data_len = (int16_t) (sizeof(interleaved_locked_match_source) - 1);
		test_state.board.stats[3].cycle = 4;
		test_state.board.stats[3].p2 = 1;
		test_state.board.stats[4].data = interleaved_eligible_match_source;
		test_state.board.stats[4].data_len = (int16_t) (sizeof(interleaved_eligible_match_source) - 1);
		test_state.board.stats[4].cycle = 6;
		test_state.world.info.health = 91;
		test_state.random_seed = 1234;
		zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos,
			"Interleaved duplicate sends");
		eligible_target_start_position = test_state.board.stats[4].data_pos;
		if (eligible_target_start_position != 0) {
			zoo_oop_execute(&test_state, 4, &test_state.board.stats[4].data_pos,
				"Eligible duplicate target");
		}
		if (test_state.board.stats[1].cycle != 5
			|| test_state.board.stats[1].data_pos != -1
			|| test_state.board.stats[1].data_len != 31
			|| test_state.board.stats[2].data_pos != 0
			|| test_state.board.stats[2].cycle != 3
			|| test_state.board.stats[2].data_len != 30
			|| test_state.board.stats[3].data_pos != 0
			|| test_state.board.stats[3].cycle != 4
			|| test_state.board.stats[3].data_len != 27
			|| test_state.board.stats[4].data_pos != -1
			|| eligible_target_start_position != 8
			|| test_state.board.stats[4].cycle != 9
			|| test_state.board.stats[4].data_len != 27
			|| test_state.board.stat_count != 4
			|| test_state.world.info.health != 91
			|| test_state.random_seed != 1234) return 18;
		capture_oop_send_i16(&output_index, test_state.board.stats[1].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[1].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[2].p2);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[3].p2);
		capture_oop_send_i16(&output_index, eligible_target_start_position);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].data_pos);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].cycle);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].data_len);
		capture_oop_send_i16(&output_index, test_state.board.stats[4].p2);
		capture_oop_send_i16(&output_index, test_state.board.stat_count);
		capture_oop_send_i16(&output_index, test_state.world.info.health);
		capture_oop_send_i16(&output_index, (int16_t) (test_state.random_seed & 0xFFFF));
		capture_oop_send_i16(&output_index, (int16_t) (test_state.random_seed >> 16));
	}

	if (output_index != sizeof(oop_send_capture_outputs)) return 10;
	return 0;
}

static void init_oop_flag_slot(int slot, const char *name, uint8_t marker) {
	size_t length = strlen(name);
	if (length > ZOO_LEN_FLAG) length = ZOO_LEN_FLAG;
	memset(test_state.world.info.io_flag_data[slot], marker, ZOO_LEN_FLAG);
	memcpy(test_state.world.info.io_flag_data[slot], name, length);
	test_state.world.info.io_flag_lengths[slot] = (uint8_t) length;
	test_state.world.info.io_flag_valid[slot] = true;
	memset(test_state.world.info.flags[slot], 0, sizeof(test_state.world.info.flags[slot]));
	memcpy(test_state.world.info.flags[slot], name, length);
}

static void capture_oop_flag_map(size_t *output_index) {
	int slot;
	int byte_index;
	for (slot = 0; slot < ZOO_MAX_FLAG; slot++) {
		oop_flag_capture_outputs[(*output_index)++] = test_state.world.info.io_flag_lengths[slot];
		for (byte_index = 0; byte_index < ZOO_LEN_FLAG; byte_index++) {
			oop_flag_capture_outputs[(*output_index)++] = test_state.world.info.io_flag_data[slot][byte_index];
		}
	}
}

static void capture_oop_flag_id(const char *name, size_t *output_index) {
	uint16_t value = (uint16_t) zoo_flag_get_id(&test_state, name);
	oop_flag_capture_outputs[(*output_index)++] = (uint8_t) value;
	oop_flag_capture_outputs[(*output_index)++] = (uint8_t) (value >> 8);
}

static void capture_oop_flag_state(size_t *output_index) {
	const zoo_stat *stat = &test_state.board.stats[1];
	const int16_t values[4] = {stat->data_pos, stat->cycle, stat->p2, stat->data_len};
	int field;
	for (field = 0; field < 4; field++) {
		uint16_t value = (uint16_t) values[field];
		oop_flag_capture_outputs[(*output_index)++] = (uint8_t) value;
		oop_flag_capture_outputs[(*output_index)++] = (uint8_t) (value >> 8);
	}
}

uint32_t oop_flag_capture_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_flag_capture_outputs;
}

int32_t run_oop_flag_state_capture_checks(void) {
	static char duplicate_script[] = "#CLEAR DUP\r#CLEAR DUP\r#SET BETA\r#SET alpha\r#END\r";
	static char full_script[] = "#SET OVERFLOW\r#END\r";
	static const char *initial_names[4] = {"ALPHA", "DUP", "DUP", "TAIL"};
	static const char *full_names[ZOO_MAX_FLAG] = {
		"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10"
	};
	int slot;
	size_t output_index = 0;
	memset(&test_state, 0, sizeof(test_state));
	for (slot = 0; slot < ZOO_MAX_FLAG; slot++)
		init_oop_flag_slot(slot, "", (uint8_t) (0xA1 + slot));
	for (slot = 0; slot < 4; slot++)
		init_oop_flag_slot(slot, initial_names[slot], (uint8_t) (0xA1 + slot));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 3;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data = duplicate_script;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(duplicate_script) - 1);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Flag map probe");
	if (test_state.board.info.message[0] != '\0') return 1;
	capture_oop_flag_map(&output_index);
	capture_oop_flag_id("ALPHA", &output_index);
	capture_oop_flag_id("DUP", &output_index);
	capture_oop_flag_id("BETA", &output_index);
	capture_oop_flag_id("MISSING", &output_index);
	capture_oop_flag_state(&output_index);

	memset(&test_state, 0, sizeof(test_state));
	for (slot = 0; slot < ZOO_MAX_FLAG; slot++)
		init_oop_flag_slot(slot, full_names[slot], (uint8_t) (0xB1 + slot));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 3;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data = full_script;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(full_script) - 1);
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "Full flag table probe");
	if (test_state.board.info.message[0] != '\0') return 2;
	capture_oop_flag_map(&output_index);
	capture_oop_flag_id("F1", &output_index);
	capture_oop_flag_id("F10", &output_index);
	capture_oop_flag_id("OVERFLOW", &output_index);
	capture_oop_flag_state(&output_index);
	if (output_index != sizeof(oop_flag_capture_outputs)) return 3;
	return 0;
}

int32_t run_oop_combat_and_play_checks(void) {
	static char shoot_source[] = "#SHOOT NORTH\r#CYCLE 5\r";
	static char shoot_blocked_source[] = "#SHOOT NORTH\r";
	static char throwstar_source[] = "#THROWSTAR FLOW\r#CYCLE 9\r";
	static char play_source[] = "#PLAY CDE\r#CYCLE 7\r#END\r";
	int16_t position;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = shoot_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(shoot_source) - 1);
	zoo_sound_state_init(&test_state.sound);
	shoot_call_count = 0;
	shoot_result = true;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (shoot_call_count != 1 || shoot_element != ZOO_E_BULLET) return 1;
	if (shoot_x != 10 || shoot_y != 10 || shoot_dx != 0 || shoot_dy != -1 || shoot_param1 != 1) return 2;
	if (test_state.sound.current_priority != 2 || test_state.sound.buffer_len != 4) return 3;
	if (test_state.sound.buffer[0] != 0x30 || test_state.sound.buffer[1] != 1
		|| test_state.sound.buffer[2] != 0x26 || test_state.sound.buffer[3] != 1) return 4;
	if (test_state.board.stats[1].cycle != 0) return 5;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = shoot_blocked_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(shoot_blocked_source) - 1);
	zoo_sound_state_init(&test_state.sound);
	shoot_call_count = 0;
	shoot_result = false;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (shoot_call_count != 1 || shoot_element != ZOO_E_BULLET) return 6;
	if (test_state.sound.buffer_len != 0 || test_state.board.stats[1].cycle != 0) return 7;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].step_x = -1;
	test_state.board.stats[1].step_y = 1;
	test_state.board.stats[1].data = throwstar_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(throwstar_source) - 1);
	zoo_sound_state_init(&test_state.sound);
	shoot_call_count = 0;
	shoot_result = true;
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (shoot_call_count != 1 || shoot_element != ZOO_E_STAR) return 8;
	if (shoot_x != 10 || shoot_y != 10 || shoot_dx != -1 || shoot_dy != 1 || shoot_param1 != 1) return 9;
	if (test_state.sound.buffer_len != 0 || test_state.board.stats[1].cycle != 0) return 10;

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data = play_source;
	test_state.board.stats[1].data_len = (int16_t) (sizeof(play_source) - 1);
	zoo_sound_state_init(&test_state.sound);
	position = 0;
	zoo_oop_execute(&test_state, 1, &position, "Test");
	if (test_state.sound.current_priority != -1 || test_state.sound.buffer_len != 6) return 11;
	if (test_state.sound.buffer[0] != 0x30 || test_state.sound.buffer[1] != 1
		|| test_state.sound.buffer[2] != 0x32 || test_state.sound.buffer[3] != 1
		|| test_state.sound.buffer[4] != 0x34 || test_state.sound.buffer[5] != 1) return 12;
	if (test_state.board.stats[1].cycle != 7) return 13;

	return 0;
}

static int32_t run_oop_play_sound_case(int case_id, const char *source,
	int16_t initial_priority, bool initial_playing, int16_t initial_buffer_pos,
	int16_t initial_duration, const uint8_t *initial_buffer, int16_t initial_buffer_len,
	bool block_queueing) {
	int32_t *out = &oop_play_sound_outputs[case_id * 266];
	int i;
	size_t source_len = strlen(source);
	if (source_len > INT16_MAX || initial_buffer_len < 0 || initial_buffer_len > 255) return 1;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) source_len;
	zoo_sound_state_init(&test_state.sound);
	test_state.sound.enabled = true;
	test_state.sound.block_queueing = block_queueing;
	test_state.sound.current_priority = initial_priority;
	test_state.sound.is_playing = initial_playing;
	test_state.sound.buffer_pos = initial_buffer_pos;
	test_state.sound.duration_counter = initial_duration;
	test_state.sound.buffer_len = initial_buffer_len;
	for (i = 0; i < initial_buffer_len; i++) test_state.sound.buffer[i] = initial_buffer[i];
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "PLAY probe");
	*out++ = case_id + 1;
	*out++ = test_state.board.stats[1].data_pos;
	*out++ = test_state.board.stats[1].data_len;
	*out++ = test_state.board.stats[1].cycle;
	*out++ = test_state.sound.current_priority;
	*out++ = test_state.sound.is_playing ? 1 : 0;
	/* Normalize LibZoo's zero-based cursor to Pascal's one-based SoundBufferPos. */
	*out++ = test_state.sound.buffer_pos + 1;
	*out++ = test_state.sound.duration_counter;
	*out++ = test_state.sound.buffer_len;
	*out++ = test_state.sound.block_queueing ? 1 : 0;
	*out++ = test_state.sound.enabled ? 1 : 0;
	for (i = 0; i < 255; i++) *out++ = i < test_state.sound.buffer_len ? test_state.sound.buffer[i] : -1;
	return 0;
}

int32_t run_oop_play_sound_checks(void) {
	static const uint8_t active_buffer[] = {0x30, 1, 0x32, 1, 0x34, 1, 0x36, 1};
	static const char play_prefix[] = "#PLAY ";
	static const char play_suffix[] = "\r#CYCLE 7\r#END\r";
	static char overflow_source[160];
	static const char *sources[] = {
		"#PLAY CDE\r#CYCLE 7\r#END\r",
		"#PLAY \r#CYCLE 7\r#END\r",
		"#PLAY CDE\r#PLAY GHI\r#CYCLE 9\r#END\r",
		"#PLAY GHI\r#CYCLE 5\r",
		"#PLAY CDE\r#CYCLE 3\r"
	};
	int32_t result;
	int i;
	result = run_oop_play_sound_case(0, sources[0], -1, false, 0, 0, NULL, 0, false);
	if (result) return 10 + result;
	result = run_oop_play_sound_case(1, sources[1], -1, false, 0, 0, NULL, 0, false);
	if (result) return 20 + result;
	result = run_oop_play_sound_case(2, sources[2], -1, false, 0, 0, NULL, 0, false);
	if (result) return 30 + result;
	result = run_oop_play_sound_case(3, sources[3], 4, true, 2, 6,
		active_buffer, sizeof(active_buffer), false);
	if (result) return 40 + result;
	result = run_oop_play_sound_case(4, sources[4], -1, false, 0, 0, NULL, 0, true);
	if (result) return 50 + result;
	memcpy(overflow_source, play_prefix, sizeof(play_prefix) - 1);
	memset(overflow_source + sizeof(play_prefix) - 1, 'C', 128);
	memcpy(overflow_source + sizeof(play_prefix) - 1 + 128, play_suffix, sizeof(play_suffix));
	result = run_oop_play_sound_case(5, overflow_source, -1, false, 0, 0, NULL, 0, false);
	if (result) return 60 + result;
	if (oop_play_sound_outputs[5 * 266 + 3] != 7
		|| oop_play_sound_outputs[5 * 266 + 8] != 255
		|| oop_play_sound_outputs[5 * 266 + 11 + 254] != 48) return 66;
	for (i = 0; i < 127; i++) {
		if (oop_play_sound_outputs[5 * 266 + 11 + i * 2] != 48
			|| oop_play_sound_outputs[5 * 266 + 11 + i * 2 + 1] != 1) return 67;
	}
	return 0;
}

uint32_t oop_play_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_play_sound_outputs;
}

static int32_t run_oop_shoot_sound_case(int case_id, const char *source, bool succeeds) {
	int32_t *out = &oop_shoot_sound_outputs[case_id * 266];
	int i;
	size_t source_len = strlen(source);
	if (source_len > INT16_MAX) return 1;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stat_count = 1;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].data_pos = 0;
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) source_len;
	zoo_sound_state_init(&test_state.sound);
	test_state.sound.enabled = true;
	test_state.sound.current_priority = -1;
	shoot_call_count = 0;
	shoot_result = succeeds;
	zoo_oop_execute(&test_state, 1, &test_state.board.stats[1].data_pos, "SHOOT sound probe");
	if (shoot_call_count != 1 || shoot_element != ZOO_E_BULLET) return 2;
	if (shoot_x != 10 || shoot_y != 10 || shoot_dx != 1 || shoot_dy != 0 || shoot_param1 != 1) return 3;
	*out++ = case_id + 1;
	*out++ = test_state.board.stats[1].data_pos;
	*out++ = test_state.board.stats[1].data_len;
	*out++ = test_state.board.stats[1].cycle;
	*out++ = test_state.sound.current_priority;
	*out++ = test_state.sound.is_playing ? 1 : 0;
	/* Normalize LibZoo's zero-based cursor to Pascal's one-based SoundBufferPos. */
	*out++ = test_state.sound.buffer_pos + 1;
	*out++ = test_state.sound.duration_counter;
	*out++ = test_state.sound.buffer_len;
	*out++ = test_state.sound.block_queueing ? 1 : 0;
	*out++ = test_state.sound.enabled ? 1 : 0;
	for (i = 0; i < 255; i++) *out++ = i < test_state.sound.buffer_len ? test_state.sound.buffer[i] : -1;
	return 0;
}

int32_t run_oop_shoot_sound_checks(void) {
	static const char source[] = "#SHOOT EAST\r#CYCLE 7\r#END\r";
	int32_t result;
	result = run_oop_shoot_sound_case(0, source, true);
	if (result) return 10 + result;
	result = run_oop_shoot_sound_case(1, source, false);
	if (result) return 20 + result;
	return 0;
}

uint32_t oop_shoot_sound_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_shoot_sound_outputs;
}

static int run_oop_direction_case(const char *source, int16_t random_value,
	int expected_random_count, bool expected_valid, int16_t expected_dx, int16_t expected_dy) {
	int16_t position = 0;
	int16_t dx = 99;
	int16_t dy = 99;
	bool valid;

	memset(&test_state, 0, sizeof(test_state));
	memset(direction_random_values, 0, sizeof(direction_random_values));
	direction_random_count = 0;
	direction_random_values[0] = random_value;
	test_state.func_random = test_direction_random;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].step_x = -1;
	test_state.board.stats[1].step_y = 1;
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) strlen(source);
	zoo_oop_read_word(&test_state, 1, &position);
	valid = zoo_oop_parse_direction(&test_state, 1, &position, &dx, &dy);
	if (valid != expected_valid) return 1;
	if (dx != expected_dx || dy != expected_dy) return 2;
	if (direction_random_count != expected_random_count) return 3;
	return 0;
}

int run_oop_direction_parser_checks(void) {
	direction_rnd_dx = 1;
	direction_rnd_dy = -1;
	direction_seek_dx = -1;
	direction_seek_dy = 1;
	if (run_oop_direction_case("N", 0, 0, true, 0, -1) != 0) return 1;
	if (run_oop_direction_case("SOUTH", 0, 0, true, 0, 1) != 0) return 2;
	if (run_oop_direction_case("E", 0, 0, true, 1, 0) != 0) return 3;
	if (run_oop_direction_case("WEST", 0, 0, true, -1, 0) != 0) return 4;
	if (run_oop_direction_case("I", 0, 0, true, 0, 0) != 0) return 5;
	if (run_oop_direction_case("FLOW", 0, 0, true, -1, 1) != 0) return 6;
	if (run_oop_direction_case("SEEK", 0, 0, true, -1, 1) != 0) return 7;
	if (run_oop_direction_case("RND", 0, 0, true, 1, -1) != 0) return 8;
	if (run_oop_direction_case("CW NORTH", 0, 0, true, 1, 0) != 0) return 9;
	if (run_oop_direction_case("CCW NORTH", 0, 0, true, -1, 0) != 0) return 10;
	if (run_oop_direction_case("OPP WEST", 0, 0, true, 1, 0) != 0) return 11;
	if (run_oop_direction_case("RNDP NORTH", 0, 1, true, 1, 0) != 0) return 12;
	if (run_oop_direction_case("RNDP NORTH", 1, 1, true, -1, 0) != 0) return 13;
	if (run_oop_direction_case("RNDNS", 0, 1, true, 0, -1) != 0) return 14;
	if (run_oop_direction_case("RNDNS", 1, 1, true, 0, 1) != 0) return 15;
	if (run_oop_direction_case("RNDNE", 0, 1, true, 0, -1) != 0) return 16;
	if (run_oop_direction_case("RNDNE", 1, 1, true, 1, 0) != 0) return 17;
	if (run_oop_direction_case("INVALID", 0, 0, false, 0, 0) != 0) return 18;
	return 0;
}

static int run_oop_tile_case(const char *source, bool expected_valid, uint8_t expected_element,
	uint8_t expected_color, bool preserve_element) {
	int16_t position = 0;
	bool valid;
	zoo_tile tile = {.element = ZOO_E_BOARD_EDGE, .color = 0xFF};

	memset(&test_state, 0, sizeof(test_state));
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) strlen(source);
	valid = zoo_oop_parse_tile(&test_state, 1, &position, &tile);
	if (valid != expected_valid) return 1;
	if (tile.color != expected_color) return 2;
	if (preserve_element) {
		if (tile.element != ZOO_E_BOARD_EDGE) return 3;
	} else if (tile.element != expected_element) {
		return 4;
	}
	return 0;
}

int run_oop_tile_parser_checks(void) {
	if (run_oop_tile_case("EMPTY", true, ZOO_E_EMPTY, 0, false) != 0) return 1;
	if (run_oop_tile_case("SOLID", true, ZOO_E_SOLID, 0, false) != 0) return 2;
	if (run_oop_tile_case("SPINNINGGUN", true, ZOO_E_SPINNING_GUN, 0, false) != 0) return 3;
	if (run_oop_tile_case("TIGER", true, ZOO_E_TIGER, 0, false) != 0) return 13;
	if (run_oop_tile_case("blue empty", true, ZOO_E_EMPTY, 9, false) != 0) return 4;
	if (run_oop_tile_case("GREEN EMPTY", true, ZOO_E_EMPTY, 10, false) != 0) return 5;
	if (run_oop_tile_case("CYAN EMPTY", true, ZOO_E_EMPTY, 11, false) != 0) return 6;
	if (run_oop_tile_case("RED EMPTY", true, ZOO_E_EMPTY, 12, false) != 0) return 7;
	if (run_oop_tile_case("PURPLE SOLID", true, ZOO_E_SOLID, 13, false) != 0) return 8;
	if (run_oop_tile_case("YELLOW EMPTY", true, ZOO_E_EMPTY, 14, false) != 0) return 9;
	if (run_oop_tile_case("WHITE EMPTY", true, ZOO_E_EMPTY, 15, false) != 0) return 10;
	if (run_oop_tile_case("UNKNOWN", false, ZOO_E_BOARD_EDGE, 0, true) != 0) return 11;
	if (run_oop_tile_case("YELLOW UNKNOWN", false, ZOO_E_BOARD_EDGE, 14, true) != 0) return 12;
	return 0;
}

int32_t run_oop_place_tile_checks(void) {
	int color;
	for (color = 0; color <= 255; color++) {
		zoo_tile door = {ZOO_E_DOOR, 0};
		memset(&test_state, 0, sizeof(test_state));
		test_state.board.tiles[1][1].element = ZOO_E_EMPTY;
		test_state.board.tiles[1][1].color = (uint8_t) color;
		zoo_oop_place_tile(&test_state, 1, 1, door);
		if (test_state.board.tiles[1][1].element != ZOO_E_DOOR) return color + 1;
		if (test_state.board.tiles[1][1].color
			!= (uint8_t) ((((color == 0 ? 0x0F : color) - 8) * 0x10) + 0x0F)) {
			return color + 17;
		}
	}
	return 0;
}

uint32_t oop_place_tile_capture_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_place_tile_outputs;
}

static void capture_oop_place_tile_case(
	int case_id, uint8_t target_element, uint8_t target_color,
	uint8_t tile_element, uint8_t tile_color
) {
	zoo_tile tile = {tile_element, tile_color};
	int output_index = (case_id - 1) * 8;
	memset(&test_state, 0, sizeof(test_state));
	test_state.board.tiles[1][1].element = target_element;
	test_state.board.tiles[1][1].color = target_color;
	zoo_oop_place_tile(&test_state, 1, 1, tile);
	oop_place_tile_outputs[output_index] = (int16_t) case_id;
	oop_place_tile_outputs[output_index + 1] = target_element;
	oop_place_tile_outputs[output_index + 2] = target_color;
	oop_place_tile_outputs[output_index + 3] = tile_element;
	oop_place_tile_outputs[output_index + 4] = tile_color;
	oop_place_tile_outputs[output_index + 5] = test_state.board.tiles[1][1].element;
	oop_place_tile_outputs[output_index + 6] = test_state.board.tiles[1][1].color;
	oop_place_tile_outputs[output_index + 7] = test_state.board.stat_count;
}

int32_t run_oop_place_tile_capture_checks(void) {
	int color;
	for (color = 0; color <= 255; color++) {
		int expected_color = (((color == 0 ? 0x0F : color) - 8) * 0x10 + 0x0F) & 0xFF;
		capture_oop_place_tile_case(color + 1, ZOO_E_EMPTY, (uint8_t) color,
			ZOO_E_DOOR, 0);
		if (oop_place_tile_outputs[(color * 8) + 5] != ZOO_E_DOOR
			|| oop_place_tile_outputs[(color * 8) + 6] != expected_color
			|| oop_place_tile_outputs[(color * 8) + 7] != 0) return color + 1;
	}

	/* Nonzero tile color preserves Pascal's signed Integer -> byte wrap. */
	capture_oop_place_tile_case(257, ZOO_E_EMPTY, 0x2A, ZOO_E_DOOR, 7);
	if (oop_place_tile_outputs[257 * 8 - 3] != ZOO_E_DOOR
		|| oop_place_tile_outputs[257 * 8 - 2] != 0xFF) return 257;

	/* Choice-on-black takes the special-color route but not white-on-choice. */
	capture_oop_place_tile_case(258, ZOO_E_EMPTY, 0x2A, ZOO_E_SOLID, 0);
	if (oop_place_tile_outputs[258 * 8 - 3] != ZOO_E_SOLID
		|| oop_place_tile_outputs[258 * 8 - 2] != 0x2A) return 258;

	/* Same-element placement changes color in place; player placement is ignored. */
	capture_oop_place_tile_case(259, ZOO_E_DOOR, 0, ZOO_E_DOOR, 0);
	if (oop_place_tile_outputs[259 * 8 - 3] != ZOO_E_DOOR
		|| oop_place_tile_outputs[259 * 8 - 2] != 0x7F) return 259;
	capture_oop_place_tile_case(260, ZOO_E_DOOR, 0x2A, ZOO_E_DOOR, 0);
	if (oop_place_tile_outputs[260 * 8 - 3] != ZOO_E_DOOR
		|| oop_place_tile_outputs[260 * 8 - 2] != 0x2F) return 260;
	capture_oop_place_tile_case(261, ZOO_E_PLAYER, 0x2A, ZOO_E_DOOR, 0);
	if (oop_place_tile_outputs[261 * 8 - 3] != ZOO_E_PLAYER
		|| oop_place_tile_outputs[261 * 8 - 2] != 0x2A) return 261;
	return 0;
}

int32_t run_oop_line_reader_checks(void) {
	char output[256];
	int line_length;
	for (line_length = 0; line_length <= 255; line_length++) {
		int16_t position = 0;
		memset(&test_state, 0, sizeof(test_state));
		memset(oop_line_input, 'A', (size_t) line_length);
		oop_line_input[line_length] = '\r';
		test_state.board.stats[1].data = (char *) oop_line_input;
		test_state.board.stats[1].data_len = (int16_t) (line_length + 1);
		memset(output, 0xCC, sizeof(output));
		zoo_oop_read_line_to_end(&test_state, 1, &position, output, 255);
		if ((int) strlen(output) != line_length) return line_length + 1;
		if (position != line_length + 1) return line_length + 257;
		if (output[line_length] != '\0') return line_length + 513;
	}

	// Turbo Pascal 5 truncates string concatenation at 255 bytes; the OOP reader
	// keeps consuming input through CR after its string has reached that limit.
	{
		int16_t position = 0;
		memset(&test_state, 0, sizeof(test_state));
		memset(oop_line_input, 'B', 300);
		oop_line_input[300] = '\r';
		test_state.board.stats[1].data = (char *) oop_line_input;
		test_state.board.stats[1].data_len = 301;
		memset(output, 0xCC, sizeof(output));
		zoo_oop_read_line_to_end(&test_state, 1, &position, output, 255);
		if (strlen(output) != 255) return 769;
		if (position != 301) return 770;
	}
	return 0;
}
