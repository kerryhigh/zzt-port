#include <stddef.h>
#include <stdint.h>

#include "zoo.h"
#include "zoo_editor.h"

#define JNIEXPORT
#define JNICALL
#define JNI_TRUE 1
#define JNI_FALSE 0
typedef int32_t jint;
typedef uint8_t jboolean;
typedef void JNIEnv;
typedef void *jclass;

#ifndef EDITOR_ALLOCATION_POOL_SIZE
#define EDITOR_ALLOCATION_POOL_SIZE 1024
#endif
#ifndef EDITOR_ALLOCATION_RECORDS
#define EDITOR_ALLOCATION_RECORDS 256
#endif
static union {
	void *pointer_alignment;
	uint8_t bytes[EDITOR_ALLOCATION_POOL_SIZE];
} editor_allocation_pool_storage;
#define editor_allocation_pool (editor_allocation_pool_storage.bytes)
static size_t editor_allocation_pool_used;
static size_t editor_free_count;
typedef struct {
	void *pointer;
	size_t size;
	bool active;
} editor_allocation_record;
static editor_allocation_record editor_allocation_records[EDITOR_ALLOCATION_RECORDS];
static uint8_t editor_board_data_heap[1024];
static size_t editor_board_heap_alloc_count;
static size_t editor_board_heap_release_count;

void *memcpy(void *destination, const void *source, size_t count) {
	unsigned char *to = (unsigned char *) destination;
	const unsigned char *from = (const unsigned char *) source;
	for (size_t i = 0; i < count; i++) to[i] = from[i];
	return destination;
}

void *malloc(size_t size) {
	size_t slot;
	size_t alignment = sizeof(void *);
	size_t offset = (editor_allocation_pool_used + alignment - 1) & ~(alignment - 1);
	if (size == 0) size = 1;
	if (size > sizeof(editor_allocation_pool) - offset) return NULL;
	for (slot = 0; slot < EDITOR_ALLOCATION_RECORDS; slot++) {
		if (!editor_allocation_records[slot].active) break;
	}
	if (slot == EDITOR_ALLOCATION_RECORDS) return NULL;
	void *result = editor_allocation_pool + offset;
	editor_allocation_pool_used = offset + size;
	editor_allocation_records[slot].pointer = result;
	editor_allocation_records[slot].size = size;
	editor_allocation_records[slot].active = true;
	return result;
}

void free(void *pointer) {
	if (pointer != NULL) {
		editor_free_count++;
		for (size_t i = 0; i < EDITOR_ALLOCATION_RECORDS; i++) {
			if (editor_allocation_records[i].active
					&& editor_allocation_records[i].pointer == pointer) {
				editor_allocation_records[i].active = false;
				return;
			}
		}
	}
}

void *realloc(void *pointer, size_t size) {
	size_t old_size = 0;
	if (pointer == NULL) return malloc(size);
	if (size == 0) {
		free(pointer);
		return NULL;
	}
	for (size_t i = 0; i < EDITOR_ALLOCATION_RECORDS; i++) {
		if (editor_allocation_records[i].active
				&& editor_allocation_records[i].pointer == pointer) {
			old_size = editor_allocation_records[i].size;
			break;
		}
	}
	void *replacement = malloc(size);
	if (replacement == NULL) return NULL;
	unsigned char *from = (unsigned char *) pointer;
	unsigned char *to = (unsigned char *) replacement;
	size_t copy_size = old_size < size ? old_size : size;
	for (size_t i = 0; i < copy_size; i++) to[i] = from[i];
	free(pointer);
	return replacement;
}

char *zoo_board_data_heap_alloc(zoo_board *board, uint32_t size, uint32_t *offset) {
	if (board->data_heap == NULL || size > board->data_heap_capacity - board->data_heap_used) return NULL;
	*offset = board->data_heap_used;
	char *result = board->data_heap + board->data_heap_used;
	board->data_heap_used += size;
	editor_board_heap_alloc_count++;
	return result;
}

void zoo_board_data_heap_release(zoo_board *board, char *data, uint32_t reuse_order) {
	(void) board;
	(void) data;
	(void) reuse_order;
	editor_board_heap_release_count++;
}

void *memset(void *destination, int value, size_t count) {
	unsigned char *bytes = (unsigned char *) destination;
	for (size_t i = 0; i < count; i++) bytes[i] = (unsigned char) value;
	return destination;
}

size_t strnlen(const char *text, size_t max_length) {
	size_t length = 0;
	while (length < max_length && text[length] != '\0') length++;
	return length;
}

size_t strlen(const char *text) {
	size_t length = 0;
	while (text[length] != '\0') length++;
	return length;
}

int memcmp(const void *left, const void *right, size_t count) {
	const unsigned char *a = (const unsigned char *) left;
	const unsigned char *b = (const unsigned char *) right;
	for (size_t i = 0; i < count; i++) {
		if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
	}
	return 0;
}

#include "zoo_pascal_string_helpers.inc"

static zoo_state game;
static bool ready;
static bool editor_active;
static zoo_editor_context editor_context;
#define editor_was_modified (editor_context.was_modified)
#define editor_clipboard_valid (editor_context.clipboard_valid)
#define editor_clipboard_has_stat (editor_context.clipboard_has_stat)
#define editor_clipboard_tile (editor_context.clipboard_tile)
#define editor_clipboard_stat (editor_context.clipboard_stat)
static uint8_t editor_placement_outputs[68];
static uint8_t editor_set_copy_outputs[9];
static int16_t editor_stat_copy_outputs[24];
static int16_t editor_update_stat_outputs[11];
static int32_t editor_clear_board_output[40];
static uint8_t editor_board_info_action_outputs[4];
static int32_t editor_board_info_time_outputs[5];
static int32_t editor_board_info_neighbors_outputs[5];
static int32_t editor_board_info_title_outputs[60];
static int32_t editor_board_info_cancel_outputs[4];
static int32_t editor_board_info_limits_outputs[9];
static int32_t editor_board_info_overflow_outputs[18];
static int32_t editor_board_info_malformed_outputs[8];
static int32_t editor_board_info_append_outputs[22];
static int32_t editor_board_info_neighbor_cancel_outputs[11];
static int16_t editor_update_stat_direction_outputs[11];
static int16_t editor_update_stat_board_outputs[11];
static int16_t editor_update_stat_text_outputs[6];
static int16_t editor_copy_stat_text_window_outputs[256];
static int32_t editor_copy_stat_text_window_output_count;
static int16_t text_window_edit_outputs[9];
static int16_t text_window_edit_branch_outputs[9];
static int16_t text_window_edit_alias_outputs[14];
static int16_t text_window_edit_middle_alias_outputs[28];
static int16_t text_window_edit_split_edge_outputs[51];
#define TEXT_WINDOW_EDIT_TRACE_STEPS 23
#define TEXT_WINDOW_EDIT_TRACE_LINES 4
#define TEXT_WINDOW_EDIT_TRACE_LINE_BYTES 50
#define TEXT_WINDOW_EDIT_TRACE_FIELDS (5 + TEXT_WINDOW_EDIT_TRACE_LINES * (1 + TEXT_WINDOW_EDIT_TRACE_LINE_BYTES))
static int16_t text_window_edit_branch_trace_outputs[TEXT_WINDOW_EDIT_TRACE_STEPS * TEXT_WINDOW_EDIT_TRACE_FIELDS];
static int16_t text_window_edit_limit_outputs[14];
static int16_t text_window_edit_char_limit_outputs[3 * 45];
static int16_t text_window_edit_empty_escape_outputs[3];
static int16_t text_window_edit_cp437_outputs[6];
static uint8_t editor_board_name_outputs[26];
static uint8_t editor_board_name_record_zero[51];
static uint8_t editor_board_name_record_two[51];
static int16_t editor_save_changed_outputs[6 * 34];
static char editor_paste_script_data[4] = {'A', '\r', '\0', 'Z'};
static uint8_t editor_fill_snapshot[ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT];
static bool editor_clear_capture_enabled;
static int editor_clear_remove_count;
static int16_t editor_clear_remove_ids[ZOO_MAX_STAT + 1];
static int editor_clear_draw_count;
static bool editor_switch_capture_enabled;
static int editor_switch_close_calls;
static int editor_switch_open_calls;
static int editor_switch_close_error;
static int editor_switch_open_error;
static int16_t editor_switch_requested_board;
static int16_t editor_switch_opened_board;
static uint8_t editor_switch_close_tile_element;
static uint8_t editor_switch_close_tile_color;

typedef zoo_editor_stat_setting editor_stat_setting;
#define editor_stat_settings (editor_context.stat_settings)

const zoo_stat zoo_stat_template_default = {0};
const zoo_element_def zoo_element_defs[ZOO_MAX_ELEMENT + 1] = {
	[ZOO_E_EMPTY] = {.color = 0x70, .placeable_on_top = false, .walkable = true, .cycle = -1},
	[ZOO_E_PLAYER] = {.color = 0x1F, .cycle = 1},
	[ZOO_E_WATER] = {.color = 0x17, .cycle = -1, .walkable = true},
	[ZOO_E_SOLID] = {.color = 0x0F, .cycle = -1},
	[ZOO_E_NORMAL] = {.color = 0x07, .cycle = -1},
	[ZOO_E_BREAKABLE] = {.color = 0x0F, .cycle = -1},
	[ZOO_E_LINE] = {.color = 0x0F, .cycle = -1},
	[ZOO_E_TIGER] = {
		.param1_name = "Intelligence?",
		.param2_name = "Firing rate?",
		.param_bullet_type_name = "Firing type?",
	},
	[ZOO_E_DUPLICATOR] = {
		.param2_name = "Duplication rate?;SF",
		.param_dir_name = "Source direction?",
	},
	[ZOO_E_PASSAGE] = {
		.param_board_name = "Room thru passage?",
	},
	[ZOO_E_SCROLL] = {
		.param_text_name = "Edit text of scroll",
	},
};

void zoo_board_draw_tile(zoo_state *state, int16_t x, int16_t y) {
	(void) state;
	(void) x;
	(void) y;
}

void zoo_board_draw_ordered(zoo_state *state) {
	(void) state;
	editor_clear_draw_count++;
}

int16_t zoo_stat_get_id(zoo_state *state, int16_t x, int16_t y) {
	for (int16_t stat_id = 0; stat_id <= state->board.stat_count; stat_id++) {
		if (state->board.stats[stat_id].x == x && state->board.stats[stat_id].y == y) return stat_id;
	}
	return -1;
}

#define zoo_stat_remove zoo_stat_remove_actual
#include "zoo_stat_mutation_production.inc"
#undef zoo_stat_remove

void zoo_stat_free(zoo_stat *stat) {
	(void) stat;
}

void zoo_stat_remove(zoo_state *state, int16_t stat_id) {
	if (editor_clear_capture_enabled && editor_clear_remove_count < ZOO_MAX_STAT + 1) {
		editor_clear_remove_ids[editor_clear_remove_count++] = stat_id;
	}
	zoo_stat_remove_actual(state, stat_id);
}

void zoo_stat_move(zoo_state *state, int16_t stat_id, int16_t new_x, int16_t new_y) {
	(void) state;
	(void) stat_id;
	(void) new_x;
	(void) new_y;
}

void zoo_stat_add(zoo_state *state, int16_t tx, int16_t ty, uint8_t element,
		int16_t color, int16_t tcycle, const zoo_stat *stat_template);

#include "zoo_stat_add_production.inc"
#include "zoo_board_create_production.inc"
#include "zoo_board_change_production.inc"
#include "zoo_board_prepare_adapter.inc"

static void clear_state(void) {
	unsigned char *bytes = (unsigned char *) &game;
	for (size_t i = 0; i < sizeof(game); i++) bytes[i] = 0;
	ready = true;
	editor_active = true;
	editor_clear_capture_enabled = false;
	editor_clear_remove_count = 0;
	editor_clear_draw_count = 0;
	editor_switch_capture_enabled = false;
	editor_switch_close_calls = 0;
	editor_switch_open_calls = 0;
	editor_switch_close_error = 0;
	editor_switch_open_error = 0;
	editor_switch_requested_board = -1;
	editor_switch_opened_board = -1;
	editor_switch_close_tile_element = 0;
	editor_switch_close_tile_color = 0;
	zoo_editor_context_init(&editor_context);
	for (int16_t x = 0; x <= ZOO_BOARD_WIDTH + 1; x++) {
		for (int16_t y = 0; y <= ZOO_BOARD_HEIGHT + 1; y++) {
			zoo_tile tile = {ZOO_E_BOARD_EDGE, 0};
			if (x >= 1 && x <= ZOO_BOARD_WIDTH && y >= 1 && y <= ZOO_BOARD_HEIGHT) {
				tile.element = ZOO_E_EMPTY;
			}
			if (x == 1 || x == ZOO_BOARD_WIDTH || y == 1 || y == ZOO_BOARD_HEIGHT) {
				tile.element = ZOO_E_NORMAL;
				tile.color = 0x0E;
			}
			game.board.tiles[x][y] = tile;
		}
	}
}

static void set_tile(int16_t x, int16_t y, uint8_t element, uint8_t color) {
	game.board.tiles[x][y].element = element;
	game.board.tiles[x][y].color = color;
}

static void snapshot_board(void) {
	int offset = 0;
	for (int16_t y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
		for (int16_t x = 1; x <= ZOO_BOARD_WIDTH; x++) {
			zoo_tile tile = game.board.tiles[x][y];
			if (tile.element == ZOO_E_EMPTY) {
				editor_fill_snapshot[offset++] = '.';
			} else if (tile.element == ZOO_E_SOLID) {
				editor_fill_snapshot[offset++] = tile.color == 0x0E ? 'F' : 'S';
			} else if (tile.element == ZOO_E_PLAYER) {
				editor_fill_snapshot[offset++] = 'P';
			} else {
				editor_fill_snapshot[offset++] = '?';
			}
		}
	}
}

int32_t run_editor_fill_case(int32_t case_id) {
	int16_t start_x;
	int16_t start_y;
	clear_state();

	if (case_id == 0) {
		for (int16_t y = 1; y <= ZOO_BOARD_HEIGHT; y++)
			for (int16_t x = 1; x <= ZOO_BOARD_WIDTH; x++)
				set_tile(x, y, ZOO_E_SOLID, 0x0F);
		for (int16_t y = 11; y <= 13; y++)
			for (int16_t x = 29; x <= 31; x++)
				set_tile(x, y, ZOO_E_EMPTY, 0x0F);
		game.board.stats[0].x = 1;
		game.board.stats[0].y = 1;
		start_x = 30;
		start_y = 12;
	} else if (case_id == 1) {
		for (int16_t y = 1; y <= ZOO_BOARD_HEIGHT; y++)
			for (int16_t x = 1; x <= ZOO_BOARD_WIDTH; x++)
				set_tile(x, y, ZOO_E_SOLID, 0x0F);
		for (int16_t y = 1; y <= ZOO_BOARD_HEIGHT; y++) {
			if ((y % 2) == 1) {
				for (int16_t x = 1; x <= ZOO_BOARD_WIDTH; x++)
					game.board.tiles[x][y].element = ZOO_E_EMPTY;
			} else if (((y / 2) % 2) == 1) {
				game.board.tiles[ZOO_BOARD_WIDTH][y].element = ZOO_E_EMPTY;
			} else {
				game.board.tiles[1][y].element = ZOO_E_EMPTY;
			}
		}
		game.board.stats[0].x = 30;
		game.board.stats[0].y = 2;
		set_tile(30, 2, ZOO_E_PLAYER, 0x0F);
		start_x = 30;
		start_y = 1;
	} else if (case_id == 2) {
		for (int16_t y = 1; y <= ZOO_BOARD_HEIGHT; y++)
			for (int16_t x = 1; x <= ZOO_BOARD_WIDTH; x++)
				set_tile(x, y, ZOO_E_SOLID, 0x0F);
		game.board.stats[0].x = 1;
		game.board.stats[0].y = 1;
		set_tile(1, 1, ZOO_E_PLAYER, 0x0F);
		for (int16_t y = 4; y <= 20; y++)
			for (int16_t x = 20; x <= 36; x++)
				set_tile(x, y, ZOO_E_EMPTY, 0x0F);
		start_x = 28;
		start_y = 12;
	} else if (case_id == 3) {
		game.board.stats[0].x = 1;
		game.board.stats[0].y = 1;
		set_tile(1, 1, ZOO_E_PLAYER, 0x0F);
		for (int16_t y = 2; y < ZOO_BOARD_HEIGHT; y++)
			for (int16_t x = 2; x < ZOO_BOARD_WIDTH; x++)
				set_tile(x, y, ZOO_E_EMPTY, 0x0F);
		start_x = 30;
		start_y = 12;
	} else {
		return -1;
	}

	int32_t changed = zoo_editor_flood_fill(&game, &editor_context,
		start_x, start_y, ZOO_E_SOLID, 0x0E, false, true);
	snapshot_board();
	return changed;
}

uint32_t editor_fill_snapshot_ptr(void) {
	return (uint32_t) (uintptr_t) editor_fill_snapshot;
}

int32_t editor_fill_tile_element(int32_t x, int32_t y) {
	if (x < 1 || x > ZOO_BOARD_WIDTH || y < 1 || y > ZOO_BOARD_HEIGHT) return -1;
	return game.board.tiles[x][y].element;
}

int32_t editor_fill_tile_color(int32_t x, int32_t y) {
	if (x < 1 || x > ZOO_BOARD_WIDTH || y < 1 || y > ZOO_BOARD_HEIGHT) return -1;
	return game.board.tiles[x][y].color;
}

static void capture_editor_placement(size_t offset, int result, int16_t x, int16_t y) {
	editor_placement_outputs[offset] = (uint8_t) result;
	editor_placement_outputs[offset + 1] = game.board.tiles[x][y].element;
	editor_placement_outputs[offset + 2] = game.board.tiles[x][y].color;
	editor_placement_outputs[offset + 3] = editor_was_modified ? 1 : 0;
	editor_placement_outputs[offset + 4] = (uint8_t) game.board.stat_count;
}

int32_t run_editor_placement_checks(void) {
	int result;
	size_t free_count_before_clear;
	zoo_stat source_template;
	clear_state();
	game.board.stats[0].x = 1;
	game.board.stats[0].y = 1;
	set_tile(30, 12, ZOO_E_SOLID, 0x0F);
	editor_was_modified = false;
	result = zoo_editor_place_tile(&game, &editor_context, 30, 12,
		ZOO_E_NORMAL, 0x0E, true);
	capture_editor_placement(0, result, 30, 12);
	if (result != 0 || game.board.tiles[30][12].element != ZOO_E_NORMAL
		|| game.board.tiles[30][12].color != 0x0E || !editor_was_modified) return 1;

	game.board.stats[0].x = 31;
	game.board.stats[0].y = 12;
	set_tile(31, 12, ZOO_E_PLAYER, 0x0F);
	editor_was_modified = false;
	result = zoo_editor_place_tile(&game, &editor_context, 31, 12,
		ZOO_E_NORMAL, 0x0E, true);
	capture_editor_placement(5, result, 31, 12);
	if (result != 1 || game.board.tiles[31][12].element != ZOO_E_PLAYER
		|| game.board.tiles[31][12].color != 0x0F || !editor_was_modified) return 2;

	game.board.stats[0].x = 1;
	game.board.stats[0].y = 1;
	set_tile(32, 12, ZOO_E_SOLID, 0x0F);
	editor_clipboard_valid = true;
	editor_clipboard_has_stat = false;
	editor_clipboard_tile.element = ZOO_E_WATER;
	editor_clipboard_tile.color = 0x7F;
	editor_was_modified = false;
	result = zoo_editor_paste_tile(&game, &editor_context, 32, 12);
	capture_editor_placement(10, result, 32, 12);
	if (result != 0 || game.board.tiles[32][12].element != ZOO_E_WATER
		|| game.board.tiles[32][12].color != 0x7F || !editor_was_modified) return 3;

	clear_state();
	game.board.stat_count = ZOO_MAX_STAT;
	set_tile(34, 12, ZOO_E_SOLID, 0x0F);
	editor_clipboard_valid = true;
	editor_clipboard_has_stat = true;
	editor_clipboard_tile.element = ZOO_E_WATER;
	editor_clipboard_tile.color = 0x17;
	editor_was_modified = false;
	result = zoo_editor_paste_tile(&game, &editor_context, 34, 12);
	capture_editor_placement(15, result, 34, 12);
	if (result != 1 || game.board.tiles[34][12].element != ZOO_E_SOLID
		|| game.board.tiles[34][12].color != 0x0F || editor_was_modified
		|| game.board.stat_count != ZOO_MAX_STAT) return 4;

	clear_state();
	editor_allocation_pool_used = 0;
	game.board.stats[0].x = 31;
	game.board.stats[0].y = 12;
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	set_tile(35, 12, ZOO_E_SOLID, 0x2F);
	editor_clipboard_valid = true;
	editor_clipboard_has_stat = true;
	editor_clipboard_tile.element = ZOO_E_BOMB;
	editor_clipboard_tile.color = 0x17;
	editor_clipboard_stat.cycle = 9;
	editor_clipboard_stat.step_x = 2;
	editor_clipboard_stat.step_y = 3;
	editor_clipboard_stat.p1 = 77;
	editor_clipboard_stat.p2 = 88;
	editor_clipboard_stat.p3 = 99;
	editor_clipboard_stat.follower = -1;
	editor_clipboard_stat.leader = -1;
	editor_clipboard_stat.data = NULL;
	editor_clipboard_stat.data_len = 0;
	editor_clipboard_stat.data_pos = 3;
	editor_was_modified = false;
	result = zoo_editor_paste_tile(&game, &editor_context, 35, 12);
	capture_editor_placement(20, result, 35, 12);
	zoo_stat *pasted = &game.board.stats[1];
	editor_placement_outputs[25] = pasted->x;
	editor_placement_outputs[26] = pasted->y;
	editor_placement_outputs[27] = (uint8_t) pasted->cycle;
	editor_placement_outputs[28] = (uint8_t) pasted->step_x;
	editor_placement_outputs[29] = (uint8_t) pasted->step_y;
	editor_placement_outputs[30] = pasted->p1;
	editor_placement_outputs[31] = pasted->p2;
	editor_placement_outputs[32] = pasted->p3;
	editor_placement_outputs[33] = (uint8_t) pasted->follower;
	editor_placement_outputs[34] = (uint8_t) pasted->leader;
	editor_placement_outputs[35] = pasted->under.element;
	editor_placement_outputs[36] = pasted->under.color;
	editor_placement_outputs[37] = (uint8_t) pasted->data_len;
	editor_placement_outputs[38] = (uint8_t) pasted->data_pos;
	for (int i = 0; i < 4; i++) editor_placement_outputs[39 + i] = pasted->data != NULL
		? (uint8_t) pasted->data[i] : 0;
	editor_placement_outputs[43] = pasted->data_in_heap ? 1 : 0;
	if (result != 0 || game.board.stat_count != 1 || pasted->x != 35 || pasted->y != 12
		|| pasted->cycle != 9 || pasted->step_x != 2 || pasted->step_y != 3
		|| pasted->p1 != 77 || pasted->p2 != 88 || pasted->p3 != 99
		|| pasted->follower != -1 || pasted->leader != -1
		|| pasted->under.element != ZOO_E_EMPTY || pasted->under.color != 0x2F
		|| pasted->data_len != 0 || pasted->data_pos != 0 || pasted->data != NULL
		|| pasted->data_in_heap) return 5;

	clear_state();
	editor_allocation_pool_used = 0;
	game.board.stats[0].x = 1;
	game.board.stats[0].y = 1;
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	editor_paste_script_data[0] = 'A';
	memset(&source_template, 0, sizeof(source_template));
	source_template.cycle = 9;
	source_template.step_x = 2;
	source_template.step_y = 3;
	source_template.p1 = 77;
	source_template.p2 = 88;
	source_template.p3 = 99;
	source_template.follower = -1;
	source_template.leader = -1;
	source_template.data = editor_paste_script_data;
	source_template.data_len = sizeof(editor_paste_script_data);
	source_template.data_pos = 3;
	set_tile(31, 12, ZOO_E_SOLID, 0x2F);
	set_tile(36, 12, ZOO_E_SOLID, 0x2F);
	zoo_stat_add(&game, 31, 12, ZOO_E_BOMB, 0x17, source_template.cycle, &source_template);
	if (game.board.stat_count != 1 || !game.board.stats[1].data_in_heap
		|| game.board.stats[1].data == (char *) editor_paste_script_data
		|| game.board.stats[1].data_len != sizeof(editor_paste_script_data)) return 6;
	editor_was_modified = false;
	result = zoo_editor_copy_tile(&game, &editor_context, 31, 12);
	if (result != 0 || !editor_clipboard_valid || !editor_clipboard_has_stat
		|| editor_clipboard_stat.data != game.board.stats[1].data
		|| editor_clipboard_stat.data_len != sizeof(editor_paste_script_data)
		|| editor_clipboard_stat.data == NULL
		|| editor_clipboard_stat.data[0] != 'A' || editor_clipboard_stat.data[1] != '\r'
		|| editor_clipboard_stat.data[2] != '\0' || editor_clipboard_stat.data[3] != 'Z') return 7;
	game.board.stats[1].data[0] = 'B';
	if (editor_clipboard_stat.data[0] != 'B') return 8;
	result = zoo_editor_paste_tile(&game, &editor_context, 36, 12);
	capture_editor_placement(44, result, 36, 12);
	pasted = &game.board.stats[2];
	editor_placement_outputs[49] = pasted->x;
	editor_placement_outputs[50] = pasted->y;
	editor_placement_outputs[51] = (uint8_t) pasted->cycle;
	editor_placement_outputs[52] = (uint8_t) pasted->step_x;
	editor_placement_outputs[53] = (uint8_t) pasted->step_y;
	editor_placement_outputs[54] = pasted->p1;
	editor_placement_outputs[55] = pasted->p2;
	editor_placement_outputs[56] = pasted->p3;
	editor_placement_outputs[57] = (uint8_t) pasted->follower;
	editor_placement_outputs[58] = (uint8_t) pasted->leader;
	editor_placement_outputs[59] = pasted->under.element;
	editor_placement_outputs[60] = pasted->under.color;
	editor_placement_outputs[61] = (uint8_t) pasted->data_len;
	editor_placement_outputs[62] = (uint8_t) pasted->data_pos;
	for (int i = 0; i < 4; i++) editor_placement_outputs[63 + i] = pasted->data != NULL
		? (uint8_t) pasted->data[i] : 0;
	editor_placement_outputs[67] = pasted->data_in_heap ? 1 : 0;
	if (result != 0 || game.board.stat_count != 2 || pasted->x != 36 || pasted->y != 12
		|| pasted->cycle != 9 || pasted->step_x != 2 || pasted->step_y != 3
		|| pasted->p1 != 77 || pasted->p2 != 88 || pasted->p3 != 99
		|| pasted->follower != -1 || pasted->leader != -1
		|| pasted->under.element != ZOO_E_EMPTY || pasted->under.color != 0x2F
		|| pasted->data_len != 4 || pasted->data_pos != 0 || !pasted->data_in_heap
		|| pasted->data == NULL || pasted->data_heap_offset != sizeof(editor_paste_script_data)
		|| pasted->data[0] != 'B' || pasted->data[1] != '\r'
		|| pasted->data[2] != '\0' || pasted->data[3] != 'Z') return 9;
	free_count_before_clear = editor_free_count;
	zoo_editor_context_clear_clipboard(&editor_context);
	if (editor_free_count != free_count_before_clear || editor_clipboard_valid
		|| editor_clipboard_has_stat || pasted->data[0] != 'B'
		|| pasted->data[1] != '\r' || pasted->data[2] != '\0'
		|| pasted->data[3] != 'Z') return 10;
	return 0;
}

int32_t run_editor_set_copy_checks(void) {
	clear_state();
	game.board.stats[0].x = 31;
	game.board.stats[0].y = 12;
	set_tile(30, 12, ZOO_E_SOLID, 0x0F);
	set_tile(31, 12, ZOO_E_PLAYER, 0x0F);
	set_tile(32, 12, ZOO_E_SOLID, 0x0F);

	int result = zoo_editor_place_tile(&game, &editor_context, 30, 12,
		ZOO_E_NORMAL, 0xFF, true);
	if (result != 0) return 1;
	result = zoo_editor_copy_tile(&game, &editor_context, 30, 12);
	if (result != 0) return 2;
	result = zoo_editor_paste_tile(&game, &editor_context, 32, 12);
	if (result != 0) return 3;

	editor_set_copy_outputs[0] = game.board.tiles[30][12].element;
	editor_set_copy_outputs[1] = game.board.tiles[30][12].color;
	editor_set_copy_outputs[2] = editor_was_modified ? 1 : 0;
	editor_set_copy_outputs[3] = editor_clipboard_tile.element;
	editor_set_copy_outputs[4] = editor_clipboard_tile.color;
	editor_set_copy_outputs[5] = editor_clipboard_has_stat ? 1 : 0;
	editor_set_copy_outputs[6] = game.board.tiles[32][12].element;
	editor_set_copy_outputs[7] = game.board.tiles[32][12].color;
	editor_set_copy_outputs[8] = (uint8_t) game.board.stat_count;

	if (!editor_clipboard_valid || editor_clipboard_has_stat
		|| editor_clipboard_tile.element != ZOO_E_NORMAL
		|| editor_clipboard_tile.color != 0xFF
		|| game.board.tiles[30][12].element != ZOO_E_NORMAL
		|| game.board.tiles[30][12].color != 0xFF
		|| game.board.tiles[32][12].element != ZOO_E_NORMAL
		|| game.board.tiles[32][12].color != 0xFF
		|| !editor_was_modified || game.board.stat_count != 0) return 4;
	return 0;
}

uint32_t editor_set_copy_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_set_copy_outputs;
}

int32_t run_editor_stat_copy_checks(void) {
	static const char source_code[4] = {'A', '\r', '\0', 'Z'};
	clear_state();
	memset(editor_allocation_pool, 0, sizeof(editor_allocation_pool));
	editor_allocation_pool_used = 0;
	editor_free_count = 0;
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	game.board.stats[0].x = 31;
	game.board.stats[0].y = 12;
	set_tile(30, 12, ZOO_E_SOLID, 0x0F);
	set_tile(31, 12, ZOO_E_PLAYER, 0x0F);
	set_tile(34, 12, ZOO_E_SOLID, 0x0F);
	zoo_stat source_template = {0};
	source_template.step_x = -2;
	source_template.step_y = 3;
	source_template.cycle = 5;
	source_template.p1 = 17;
	source_template.p2 = 34;
	source_template.p3 = 51;
	source_template.follower = -4;
	source_template.leader = 8;
	source_template.data = (char *) source_code;
	source_template.data_len = 4;
	zoo_stat_add(&game, 30, 12, ZOO_E_OBJECT, 0x1E, 5, &source_template);
	if (game.board.stat_count != 1 || game.board.stats[1].data == NULL) return 1;
	game.board.stats[1].data_pos = 3;
	int result = zoo_editor_copy_tile(&game, &editor_context, 30, 12);
	if (result != 0 || !editor_context.clipboard_valid
		|| !editor_context.clipboard_has_stat) return 2;
	result = zoo_editor_paste_tile(&game, &editor_context, 34, 12);
	if (result != 0 || game.board.stat_count != 2) return 3;
	zoo_stat *source = &game.board.stats[1];
	zoo_stat *pasted = &game.board.stats[2];
	if (pasted->data == NULL || pasted->data_len != 4 || pasted->data_pos != 0
		|| source->data == pasted->data) return 4;
	pasted->data[0] = (char) 0xCC;
	if ((uint8_t) source->data[0] != 0x41
		|| (uint8_t) pasted->data[0] != 0xCC) return 5;
	int offset = 0;
	editor_stat_copy_outputs[offset++] = game.board.stat_count;
	editor_stat_copy_outputs[offset++] = game.board.tiles[30][12].element;
	editor_stat_copy_outputs[offset++] = game.board.tiles[30][12].color;
	editor_stat_copy_outputs[offset++] = game.board.tiles[34][12].element;
	editor_stat_copy_outputs[offset++] = game.board.tiles[34][12].color;
	editor_stat_copy_outputs[offset++] = pasted->x;
	editor_stat_copy_outputs[offset++] = pasted->y;
	editor_stat_copy_outputs[offset++] = pasted->step_x;
	editor_stat_copy_outputs[offset++] = pasted->step_y;
	editor_stat_copy_outputs[offset++] = pasted->cycle;
	editor_stat_copy_outputs[offset++] = pasted->p1;
	editor_stat_copy_outputs[offset++] = pasted->p2;
	editor_stat_copy_outputs[offset++] = pasted->p3;
	editor_stat_copy_outputs[offset++] = pasted->follower;
	editor_stat_copy_outputs[offset++] = pasted->leader;
	editor_stat_copy_outputs[offset++] = pasted->under.element;
	editor_stat_copy_outputs[offset++] = pasted->under.color;
	editor_stat_copy_outputs[offset++] = pasted->data_pos;
	editor_stat_copy_outputs[offset++] = pasted->data_len;
	editor_stat_copy_outputs[offset++] = (uint8_t) source->data[0];
	for (int i = 0; i < 4; i++) {
		editor_stat_copy_outputs[offset++] = (uint8_t) pasted->data[i];
	}
	if (offset != 24 || game.board.tiles[34][12].element != ZOO_E_OBJECT
		|| pasted->x != 34 || pasted->y != 12 || pasted->step_x != -2
		|| pasted->step_y != 3 || pasted->cycle != 5 || pasted->p1 != 17
		|| pasted->p2 != 34 || pasted->p3 != 51 || pasted->follower != -4
		|| pasted->leader != 8 || pasted->data_len != 4 || pasted->data_pos != 0) return 6;
	return 0;
}

uint32_t editor_stat_copy_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_stat_copy_outputs;
}

int32_t run_editor_update_stat_checks(void) {
	clear_state();
	game.board.stat_count = 1;
	game.board.stats[0].x = 0;
	game.board.stats[0].y = 0;
	game.board.stats[1].x = 30;
	game.board.stats[1].y = 12;
	game.board.stats[1].p1 = 0;
	game.board.stats[1].p2 = 0;
	game.board.stats[1].p3 = 77;
	game.board.stats[1].step_x = 1;
	game.board.stats[1].step_y = 0;
	set_tile(30, 12, ZOO_E_TIGER, 0x0E);
	editor_context.stat_settings[ZOO_E_TIGER] = (editor_stat_setting) {
		.p1 = 6,
		.p2 = 8,
		.p3 = 99,
		.step_x = -1,
		.step_y = 0,
	};

	int result = zoo_editor_update_stat(&game, &editor_context, 30, 12,
		2, 130, 77, 1, 0);
	int offset = 0;
	editor_update_stat_outputs[offset++] = (int16_t) result;
	editor_update_stat_outputs[offset++] = game.board.stats[1].p1;
	editor_update_stat_outputs[offset++] = game.board.stats[1].p2;
	editor_update_stat_outputs[offset++] = game.board.stats[1].p3;
	editor_update_stat_outputs[offset++] = game.board.stats[1].step_x;
	editor_update_stat_outputs[offset++] = game.board.stats[1].step_y;
	editor_update_stat_outputs[offset++] = editor_context.stat_settings[ZOO_E_TIGER].p1;
	editor_update_stat_outputs[offset++] = editor_context.stat_settings[ZOO_E_TIGER].p2;
	editor_update_stat_outputs[offset++] = editor_context.stat_settings[ZOO_E_TIGER].p3;
	editor_update_stat_outputs[offset++] = editor_context.stat_settings[ZOO_E_TIGER].step_x;
	editor_update_stat_outputs[offset++] = editor_context.stat_settings[ZOO_E_TIGER].step_y;
	static const int16_t expected[11] = {0, 2, 130, 77, 1, 0, 2, 130, 99, -1, 0};
	if (offset != 11) return 1;
	for (int i = 0; i < 11; i++) {
		if (editor_update_stat_outputs[i] != expected[i]) return i + 2;
	}
	return 0;
}

uint32_t editor_update_stat_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_update_stat_outputs;
}

int32_t run_editor_update_stat_direction_checks(void) {
	clear_state();
	game.board.stat_count = 1;
	game.board.stats[0].x = 0;
	game.board.stats[0].y = 0;
	game.board.stats[1].x = 30;
	game.board.stats[1].y = 12;
	game.board.stats[1].p1 = 45;
	game.board.stats[1].p2 = 5;
	game.board.stats[1].p3 = 77;
	game.board.stats[1].step_x = 1;
	game.board.stats[1].step_y = 0;
	set_tile(30, 12, ZOO_E_DUPLICATOR, 0x0F);
	editor_context.stat_settings[ZOO_E_DUPLICATOR] = (editor_stat_setting) {
		.p1 = 6,
		.p2 = 3,
		.p3 = 99,
		.step_x = 1,
		.step_y = -1,
	};

	int result = zoo_editor_update_stat(&game, &editor_context, 30, 12,
		45, 6, 77, -1, 0);
	int offset = 0;
	editor_update_stat_direction_outputs[offset++] = (int16_t) result;
	editor_update_stat_direction_outputs[offset++] = game.board.stats[1].p1;
	editor_update_stat_direction_outputs[offset++] = game.board.stats[1].p2;
	editor_update_stat_direction_outputs[offset++] = game.board.stats[1].p3;
	editor_update_stat_direction_outputs[offset++] = game.board.stats[1].step_x;
	editor_update_stat_direction_outputs[offset++] = game.board.stats[1].step_y;
	editor_update_stat_direction_outputs[offset++] = editor_context.stat_settings[ZOO_E_DUPLICATOR].p1;
	editor_update_stat_direction_outputs[offset++] = editor_context.stat_settings[ZOO_E_DUPLICATOR].p2;
	editor_update_stat_direction_outputs[offset++] = editor_context.stat_settings[ZOO_E_DUPLICATOR].p3;
	editor_update_stat_direction_outputs[offset++] = editor_context.stat_settings[ZOO_E_DUPLICATOR].step_x;
	editor_update_stat_direction_outputs[offset++] = editor_context.stat_settings[ZOO_E_DUPLICATOR].step_y;
	static const int16_t expected[11] = {0, 45, 6, 77, -1, 0, 6, 6, 99, -1, 0};
	if (offset != 11) return 1;
	for (int i = 0; i < 11; i++) {
		if (editor_update_stat_direction_outputs[i] != expected[i]) return i + 2;
	}
	return 0;
}

uint32_t editor_update_stat_direction_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_update_stat_direction_outputs;
}

int32_t run_editor_update_stat_board_checks(void) {
	clear_state();
	game.board.stat_count = 1;
	game.board.stats[0].x = 29;
	game.board.stats[0].y = 12;
	game.board.stats[1].x = 30;
	game.board.stats[1].y = 12;
	game.board.stats[1].p1 = 31;
	game.board.stats[1].p2 = 42;
	game.board.stats[1].p3 = 1;
	game.board.stats[1].step_x = 0;
	game.board.stats[1].step_y = 1;
	set_tile(30, 12, ZOO_E_PASSAGE, 0x0F);
	editor_context.stat_settings[ZOO_E_PASSAGE] = (editor_stat_setting) {
		.p1 = 11,
		.p2 = 22,
		.p3 = 1,
		.step_x = -1,
		.step_y = 0,
	};

	int result = zoo_editor_update_stat(&game, &editor_context, 30, 12,
		31, 42, 2, 0, 1);
	int offset = 0;
	editor_update_stat_board_outputs[offset++] = (int16_t) result;
	editor_update_stat_board_outputs[offset++] = game.board.stats[1].p1;
	editor_update_stat_board_outputs[offset++] = game.board.stats[1].p2;
	editor_update_stat_board_outputs[offset++] = game.board.stats[1].p3;
	editor_update_stat_board_outputs[offset++] = game.board.stats[1].step_x;
	editor_update_stat_board_outputs[offset++] = game.board.stats[1].step_y;
	editor_update_stat_board_outputs[offset++] = editor_context.stat_settings[ZOO_E_PASSAGE].p1;
	editor_update_stat_board_outputs[offset++] = editor_context.stat_settings[ZOO_E_PASSAGE].p2;
	editor_update_stat_board_outputs[offset++] = editor_context.stat_settings[ZOO_E_PASSAGE].p3;
	editor_update_stat_board_outputs[offset++] = editor_context.stat_settings[ZOO_E_PASSAGE].step_x;
	editor_update_stat_board_outputs[offset++] = editor_context.stat_settings[ZOO_E_PASSAGE].step_y;
	static const int16_t expected[11] = {0, 31, 42, 2, 0, 1, 11, 22, 2, -1, 0};
	if (offset != 11) return 1;
	for (int i = 0; i < 11; i++) {
		if (editor_update_stat_board_outputs[i] != expected[i]) return i + 2;
	}
	return 0;
}

uint32_t editor_update_stat_board_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_update_stat_board_outputs;
}

int32_t run_editor_update_stat_text_checks(void) {
	static const char source_text[] = {'O', 'L', 'D', '\r'};
	static const uint8_t replacement[] = {'X', '\r', 'Y', '\r'};
	static const int16_t expected[] = {0, 4, 'X', '\r', 'Y', '\r'};
	clear_state();
	set_tile(30, 12, ZOO_E_SCROLL, 0x0F);
	zoo_stat source = {0};
	source.data = (char *) source_text;
	source.data_len = (int16_t) sizeof(source_text);
	zoo_stat_add(&game, 30, 12, ZOO_E_SCROLL, 0x0F, 8, &source);
	if (game.board.stat_count != 1 || game.board.stats[1].data == NULL
			|| game.board.stats[1].data_len != (int16_t) sizeof(source_text)) return 1;

	int result = zoo_editor_update_stat_text(&game, 30, 12,
		replacement, (int32_t) sizeof(replacement));
	int offset = 0;
	editor_update_stat_text_outputs[offset++] = (int16_t) result;
	editor_update_stat_text_outputs[offset++] = game.board.stats[1].data_len;
	if (result != 0 || game.board.stats[1].data == NULL
			|| game.board.stats[1].data_len != (int16_t) sizeof(replacement)) return 2;
	for (int i = 0; i < (int) sizeof(replacement); i++) {
		uint8_t value = (uint8_t) game.board.stats[1].data[i];
		editor_update_stat_text_outputs[offset++] = value;
		if (value != replacement[i]) return i + 3;
	}
	if (offset != 6) return 7;
	for (int i = 0; i < 6; i++) {
		if (editor_update_stat_text_outputs[i] != expected[i]) return i + 8;
	}
	return 0;
}

static int editor_copy_stat_text_window_case(int16_t case_id,
		const uint8_t *data, int16_t data_len, bool has_lookahead, uint8_t lookahead) {
	zoo_text_window window = {0};
	int32_t offset = editor_copy_stat_text_window_output_count;
	int result;
	if (offset + 4 >= (int32_t) (sizeof(editor_copy_stat_text_window_outputs)
			/ sizeof(editor_copy_stat_text_window_outputs[0]))) return 1;
	game.board.stats[1].data = (char *) data;
	game.board.stats[1].data_len = data_len;
	game.board.stats[1].data_in_heap = false;
	game.board.stats[1].data_is_opaque = false;
	result = zoo_editor_copy_stat_data_to_window(&game, 1, &window,
		has_lookahead, lookahead);
	if (result != 0) return 2;
	editor_copy_stat_text_window_outputs[offset++] = case_id;
	editor_copy_stat_text_window_outputs[offset++] = window.line_count;
	for (int16_t line = 0; line < window.line_count; line++) {
		uint8_t length = zoo_window_line_length_at(&window, line);
		if (offset + length + 2 >= (int32_t) (sizeof(editor_copy_stat_text_window_outputs)
				/ sizeof(editor_copy_stat_text_window_outputs[0]))) {
			zoo_window_close(&window);
			return 3;
		}
		editor_copy_stat_text_window_outputs[offset++] = length;
		for (uint8_t i = 0; i < length; i++) {
			editor_copy_stat_text_window_outputs[offset++] =
					(uint8_t) window.lines[line][i];
		}
	}
	editor_copy_stat_text_window_outputs[offset++] = -1;
	editor_copy_stat_text_window_output_count = offset;
	zoo_window_close(&window);
	return 0;
}

int32_t run_editor_copy_stat_text_window_checks(void) {
	static const uint8_t with_unterminated_tail[] = {'A', 13, 'B'};
	static const uint8_t consecutive_breaks[] = {13, 13};
	static const uint8_t cp437_and_nul[] = {0x80, 0x00, 0xFF};
	static const uint8_t no_break[] = {'X', 'Y', 'Z'};
	static const uint8_t empty_data[] = {0};
	static uint8_t long_data[260];
	static uint8_t long_line[60];
	zoo_stat source = {0};
	int result;

	clear_state();
	memset(editor_allocation_records, 0, sizeof(editor_allocation_records));
	editor_allocation_pool_used = 0;
	editor_free_count = 0;
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	game.board.stats[1] = source;
	game.board.stat_count = 1;
	memset(editor_copy_stat_text_window_outputs, 0,
		sizeof(editor_copy_stat_text_window_outputs));
	editor_copy_stat_text_window_output_count = 0;
	for (size_t i = 0; i < sizeof(long_line); i++) long_line[i] = 'A';
	for (size_t i = 0; i < sizeof(long_data); i++) long_data[i] = 'A';

	result = editor_copy_stat_text_window_case(1, with_unterminated_tail, 3, true, '!');
	if (result != 0) return 1 + result;
	result = editor_copy_stat_text_window_case(2, with_unterminated_tail, 3, true, 13);
	if (result != 0) return 4 + result;
	result = editor_copy_stat_text_window_case(3, consecutive_breaks, 2, true, '!');
	if (result != 0) return 7 + result;
	result = editor_copy_stat_text_window_case(4, cp437_and_nul, 3, true, 13);
	if (result != 0) return 10 + result;
	result = editor_copy_stat_text_window_case(5, long_line, 60, true, 13);
	if (result != 0) return 13 + result;
	result = editor_copy_stat_text_window_case(6, no_break, 3, true, '!');
	if (result != 0) return 16 + result;
	result = editor_copy_stat_text_window_case(7, empty_data, 0, true, 13);
	if (result != 0) return 19 + result;
	result = editor_copy_stat_text_window_case(8, long_data, 260, true, 13);
	if (result != 0) return 22 + result;
	result = editor_copy_stat_text_window_case(9, with_unterminated_tail, 3, false, 13);
	if (result != 0) return 25 + result;
	game.board.stats[1].data = NULL;
	game.board.stats[1].data_len = 0;
	return 0;
}

uint32_t editor_copy_stat_text_window_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_copy_stat_text_window_outputs;
}

int32_t editor_copy_stat_text_window_output_length(void) {
	return editor_copy_stat_text_window_output_count;
}

uint32_t editor_update_stat_text_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_update_stat_text_outputs;
}

int32_t run_text_window_edit_checks(void) {
	static const char source_text[] = {'O', 'L', 'D', '\r'};
	static const uint8_t keys[] = {
		ZOO_WINDOW_KEY_CTRL_Y, 'X', ZOO_WINDOW_KEY_ENTER, 'Y', ZOO_WINDOW_KEY_ESCAPE
	};
	static const uint8_t expected_text[] = {'X', '\r', 'Y', '\r'};
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	uint8_t replacement[ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT];
	int32_t replacement_length = 0;
	int result;
	size_t heap_alloc_before, heap_release_before;

	clear_state();
	for (size_t i = 0; i < sizeof(editor_allocation_records) / sizeof(editor_allocation_records[0]); i++) {
		editor_allocation_records[i].pointer = NULL;
		editor_allocation_records[i].size = 0;
		editor_allocation_records[i].active = false;
	}
	editor_allocation_pool_used = 0;
	editor_free_count = 0;
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	memset(text_window_edit_outputs, 0, sizeof(text_window_edit_outputs));
	editor_board_heap_alloc_count = 0;
	editor_board_heap_release_count = 0;
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	set_tile(30, 12, ZOO_E_SCROLL, 0x0F);
	zoo_stat source = {0};
	source.data = (char *) source_text;
	source.data_len = (int16_t) sizeof(source_text);
	zoo_stat_add(&game, 30, 12, ZOO_E_SCROLL, 0x0F, 8, &source);
	if (game.board.stat_count != 1 || game.board.stats[1].data == NULL) return 1;

	heap_alloc_before = editor_board_heap_alloc_count;
	heap_release_before = editor_board_heap_release_count;
	zoo_window_append_pascal(&game, &window, "OLD");
	if (window.line_count != 1 || !zoo_window_edit_begin(&game, &window, &edit, 50, 18)) return 2;
	for (size_t i = 0; i < sizeof(keys); i++) {
		bool active = zoo_window_edit_key(&game, &window, &edit, keys[i]);
		if (active != (i + 1 < sizeof(keys))) return (int32_t) i + 3;
	}
	if (window.line_count != 2 || zoo_window_line_length_at(&window, 0) != 1
			|| zoo_window_line_length_at(&window, 1) != 1
			|| window.lines[0][0] != 'X' || window.lines[1][0] != 'Y') return 8;
	for (int16_t line = 0; line < window.line_count; line++) {
		uint8_t length = zoo_window_line_length_at(&window, line);
		if ((size_t) replacement_length + length + 1 > sizeof(replacement)) return 9;
		if (length > 0) {
			memcpy(replacement + replacement_length, window.lines[line], length);
			replacement_length += length;
		}
		replacement[replacement_length++] = '\r';
	}
	if (replacement_length != (int32_t) sizeof(expected_text)
			|| memcmp(replacement, expected_text, sizeof(expected_text)) != 0) return 10;
	zoo_window_close(&window);
	if (window.line_count != 0) return 11;
	int alloc_delta = (int) (editor_board_heap_alloc_count - heap_alloc_before);
	int release_delta = (int) (editor_board_heap_release_count - heap_release_before);
	result = zoo_editor_update_stat_text(&game, 30, 12, replacement, replacement_length);
	text_window_edit_outputs[0] = (int16_t) result;
	text_window_edit_outputs[1] = game.board.stats[1].data_len;
	for (int i = 0; i < (int) sizeof(expected_text); i++) {
		text_window_edit_outputs[i + 2] = (uint8_t) game.board.stats[1].data[i];
	}
	text_window_edit_outputs[6] = window.line_count;
	text_window_edit_outputs[7] = (int16_t) alloc_delta;
	text_window_edit_outputs[8] = (int16_t) release_delta;
	if (result != 0 || game.board.stats[1].data_len != (int16_t) sizeof(expected_text)) return 12;
	return 0;
}

int32_t run_text_window_edit_branch_checks(void) {
	static const char source_text[] = {'O', 'L', 'D', '\r'};
	static const uint8_t keys[] = {
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_INSERT, 'X', ZOO_WINDOW_KEY_INSERT,
		ZOO_WINDOW_KEY_BACKSPACE, ZOO_WINDOW_KEY_DELETE, ZOO_WINDOW_KEY_LEFT,
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_DOWN, ZOO_WINDOW_KEY_PAGE_DOWN,
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_UP, 'A',
		ZOO_WINDOW_KEY_DOWN, ZOO_WINDOW_KEY_PAGE_UP, ZOO_WINDOW_KEY_PAGE_DOWN,
		ZOO_WINDOW_KEY_LEFT, ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_UP, ZOO_WINDOW_KEY_BACKSPACE,
		ZOO_WINDOW_KEY_CTRL_Y, ZOO_WINDOW_KEY_ESCAPE
	};
	static const uint8_t expected_text[] = {'O', '\r'};
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	uint8_t replacement[ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT];
	int32_t replacement_length = 0;
	int result;
	size_t heap_alloc_before, heap_release_before;

	clear_state();
	for (size_t i = 0; i < sizeof(editor_allocation_records) / sizeof(editor_allocation_records[0]); i++) {
		editor_allocation_records[i].pointer = NULL;
		editor_allocation_records[i].size = 0;
		editor_allocation_records[i].active = false;
	}
	editor_allocation_pool_used = 0;
	editor_free_count = 0;
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	memset(text_window_edit_branch_outputs, 0, sizeof(text_window_edit_branch_outputs));
	memset(text_window_edit_branch_trace_outputs, 0, sizeof(text_window_edit_branch_trace_outputs));
	editor_board_heap_alloc_count = 0;
	editor_board_heap_release_count = 0;
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	set_tile(30, 12, ZOO_E_SCROLL, 0x0F);
	zoo_stat source = {0};
	source.data = (char *) source_text;
	source.data_len = (int16_t) sizeof(source_text);
	zoo_stat_add(&game, 30, 12, ZOO_E_SCROLL, 0x0F, 8, &source);
	if (game.board.stat_count != 1 || game.board.stats[1].data == NULL) return 1;

	heap_alloc_before = editor_board_heap_alloc_count;
	heap_release_before = editor_board_heap_release_count;
	zoo_window_append_pascal(&game, &window, "OLD");
	if (window.line_count != 1 || !zoo_window_edit_begin(&game, &window, &edit, 50, 18)) return 2;
	for (size_t i = 0; i < sizeof(keys); i++) {
		bool active = zoo_window_edit_key(&game, &window, &edit, keys[i]);
		if (active != (i + 1 < sizeof(keys))) return (int32_t) i + 3;
		int16_t *trace = text_window_edit_branch_trace_outputs
			+ i * TEXT_WINDOW_EDIT_TRACE_FIELDS;
		int16_t offset = 0;
		trace[offset++] = keys[i];
		trace[offset++] = (int16_t) (window.line_pos + 1);
		trace[offset++] = edit.char_pos;
		trace[offset++] = edit.insert_mode ? 1 : 0;
		trace[offset++] = window.line_count;
		for (int16_t line = 0; line < TEXT_WINDOW_EDIT_TRACE_LINES; line++) {
			uint8_t length = line < window.line_count
				? zoo_window_line_length_at(&window, line) : 0;
			trace[offset++] = length;
			for (int16_t column = 0; column < TEXT_WINDOW_EDIT_TRACE_LINE_BYTES; column++) {
				trace[offset++] = line < window.line_count && column < length
					? (uint8_t) window.lines[line][column] : 0;
			}
		}
		if (offset != TEXT_WINDOW_EDIT_TRACE_FIELDS) return 40;
	}
	if (window.line_count != 1 || zoo_window_line_length_at(&window, 0) != 1
			|| window.lines[0][0] != 'O') return 8;
	for (int16_t line = 0; line < window.line_count; line++) {
		uint8_t length = zoo_window_line_length_at(&window, line);
		if ((size_t) replacement_length + length + 1 > sizeof(replacement)) return 9;
		if (length > 0) {
			memcpy(replacement + replacement_length, window.lines[line], length);
			replacement_length += length;
		}
		replacement[replacement_length++] = '\r';
	}
	if (replacement_length != (int32_t) sizeof(expected_text)
			|| memcmp(replacement, expected_text, sizeof(expected_text)) != 0) return 10;
	zoo_window_close(&window);
	if (window.line_count != 0) return 11;
	int alloc_delta = (int) (editor_board_heap_alloc_count - heap_alloc_before);
	int release_delta = (int) (editor_board_heap_release_count - heap_release_before);
	result = zoo_editor_update_stat_text(&game, 30, 12, replacement, replacement_length);
	text_window_edit_branch_outputs[0] = (int16_t) result;
	text_window_edit_branch_outputs[1] = game.board.stats[1].data_len;
	for (int i = 0; i < (int) sizeof(expected_text); i++) {
		text_window_edit_branch_outputs[i + 2] = (uint8_t) game.board.stats[1].data[i];
	}
	text_window_edit_branch_outputs[6] = window.line_count;
	text_window_edit_branch_outputs[7] = (int16_t) alloc_delta;
	text_window_edit_branch_outputs[8] = (int16_t) release_delta;
	if (result != 0 || game.board.stats[1].data_len != (int16_t) sizeof(expected_text)
			|| alloc_delta != 3 || release_delta != 3) return 12;
	return 0;
}

int32_t run_text_window_edit_alias_checks(void) {
	static const int16_t expected[14] = {
		2, 1, 0, 1, 2, 'A', 'B', 2, 'A', 'B', 3, 'C', 'D', 'E'
	};
	static const uint8_t keys[] = {
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ESCAPE
	};
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	char *retained_record;
	int16_t *output = text_window_edit_alias_outputs;
	int result;

	clear_state();
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	memset(output, 0, sizeof(text_window_edit_alias_outputs));
	zoo_window_append_pascal(&game, &window, "ABCDE");
	if (window.line_count != 1 || window.pascal_heap_line_records == NULL
			|| window.pascal_heap_line_records[0] == NULL) return 1;
	retained_record = window.pascal_heap_line_records[0];
	if (!zoo_window_edit_begin(&game, &window, &edit, 50, 18)) return 2;
	for (size_t i = 0; i < sizeof(keys); i++) {
		bool active = zoo_window_edit_key(&game, &window, &edit, keys[i]);
		if (active != (i + 1 < sizeof(keys))) return (int32_t) i + 3;
	}
	if (window.line_count != 2 || window.pascal_heap_line_records[0] != retained_record
			|| window.pascal_heap_line_records[1] == retained_record
			|| window.pascal_heap_line_records[0] == window.pascal_heap_line_records[1]
			|| (uint8_t) retained_record[0] != 2
			|| retained_record[1] != 'A' || retained_record[2] != 'B'
			|| zoo_window_line_length_at(&window, 0) != 2
			|| window.lines[0][0] != 'A' || window.lines[0][1] != 'B'
			|| zoo_window_line_length_at(&window, 1) != 3
			|| window.lines[1][0] != 'C' || window.lines[1][1] != 'D'
			|| window.lines[1][2] != 'E') return 7;
	output[0] = window.line_count;
	output[1] = window.pascal_heap_line_records[0] == retained_record;
	output[2] = window.pascal_heap_line_records[1] == retained_record;
	output[3] = window.pascal_heap_line_records[0] != window.pascal_heap_line_records[1];
	output[4] = (uint8_t) retained_record[0];
	output[5] = (uint8_t) retained_record[1];
	output[6] = (uint8_t) retained_record[2];
	output[7] = zoo_window_line_length_at(&window, 0);
	output[8] = (uint8_t) window.lines[0][0];
	output[9] = (uint8_t) window.lines[0][1];
	output[10] = zoo_window_line_length_at(&window, 1);
	output[11] = (uint8_t) window.lines[1][0];
	output[12] = (uint8_t) window.lines[1][1];
	output[13] = (uint8_t) window.lines[1][2];
	for (int i = 0; i < 14; i++) {
		if (output[i] != expected[i]) return 20 + i;
	}
	zoo_window_close(&window);
	return 0;
}

int32_t run_text_window_edit_middle_alias_checks(void) {
	static const int16_t expected[28] = {
		4, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1,
		3, 'O', 'N', 'E', 2, 'A', 'B', 3, 'C', 'D', 'E',
		5, 'T', 'H', 'R', 'E', 'E'
	};
	static const uint8_t keys[] = {
		ZOO_WINDOW_KEY_DOWN, ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ESCAPE
	};
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	char *original_first, *original_middle, *original_third;
	int16_t *output = text_window_edit_middle_alias_outputs;
	int result;

	clear_state();
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	memset(output, 0, sizeof(text_window_edit_middle_alias_outputs));
	zoo_window_append_pascal(&game, &window, "ONE");
	zoo_window_append_pascal(&game, &window, "ABCDE");
	zoo_window_append_pascal(&game, &window, "THREE");
	if (window.line_count != 3 || window.pascal_heap_line_records == NULL) return 1;
	original_first = window.pascal_heap_line_records[0];
	original_middle = window.pascal_heap_line_records[1];
	original_third = window.pascal_heap_line_records[2];
	if (original_first == NULL || original_middle == NULL || original_third == NULL) return 2;
	if (!zoo_window_edit_begin(&game, &window, &edit, 50, 18)) return 3;
	for (size_t i = 0; i < sizeof(keys); i++) {
		bool active = zoo_window_edit_key(&game, &window, &edit, keys[i]);
		if (active != (i + 1 < sizeof(keys))) return (int32_t) i + 4;
	}
	if (window.line_count != 4
			|| window.pascal_heap_line_records[0] != original_first
			|| window.pascal_heap_line_records[1] != original_middle
			|| window.pascal_heap_line_records[2] == original_middle
			|| window.pascal_heap_line_records[3] != original_third
			|| window.pascal_heap_line_records[0] == window.pascal_heap_line_records[1]
			|| window.pascal_heap_line_records[0] == window.pascal_heap_line_records[2]
			|| window.pascal_heap_line_records[0] == window.pascal_heap_line_records[3]
			|| window.pascal_heap_line_records[1] == window.pascal_heap_line_records[2]
			|| window.pascal_heap_line_records[1] == window.pascal_heap_line_records[3]
			|| window.pascal_heap_line_records[2] == window.pascal_heap_line_records[3]
			|| zoo_window_line_length_at(&window, 0) != 3
			|| memcmp(window.lines[0], "ONE", 3) != 0
			|| zoo_window_line_length_at(&window, 1) != 2
			|| memcmp(window.lines[1], "AB", 2) != 0
			|| zoo_window_line_length_at(&window, 2) != 3
			|| memcmp(window.lines[2], "CDE", 3) != 0
			|| zoo_window_line_length_at(&window, 3) != 5
			|| memcmp(window.lines[3], "THREE", 5) != 0) return 10;
	output[0] = window.line_count;
	output[1] = window.pascal_heap_line_records[0] == original_first;
	output[2] = window.pascal_heap_line_records[1] == original_middle;
	output[3] = window.pascal_heap_line_records[2] == original_middle;
	output[4] = window.pascal_heap_line_records[3] == original_third;
	output[5] = window.pascal_heap_line_records[0] != window.pascal_heap_line_records[1];
	output[6] = window.pascal_heap_line_records[0] != window.pascal_heap_line_records[2];
	output[7] = window.pascal_heap_line_records[0] != window.pascal_heap_line_records[3];
	output[8] = window.pascal_heap_line_records[1] != window.pascal_heap_line_records[2];
	output[9] = window.pascal_heap_line_records[1] != window.pascal_heap_line_records[3];
	output[10] = window.pascal_heap_line_records[2] != window.pascal_heap_line_records[3];
	output[11] = zoo_window_line_length_at(&window, 0);
	output[12] = (uint8_t) window.lines[0][0];
	output[13] = (uint8_t) window.lines[0][1];
	output[14] = (uint8_t) window.lines[0][2];
	output[15] = zoo_window_line_length_at(&window, 1);
	output[16] = (uint8_t) window.lines[1][0];
	output[17] = (uint8_t) window.lines[1][1];
	output[18] = zoo_window_line_length_at(&window, 2);
	output[19] = (uint8_t) window.lines[2][0];
	output[20] = (uint8_t) window.lines[2][1];
	output[21] = (uint8_t) window.lines[2][2];
	output[22] = zoo_window_line_length_at(&window, 3);
	output[23] = (uint8_t) window.lines[3][0];
	output[24] = (uint8_t) window.lines[3][1];
	output[25] = (uint8_t) window.lines[3][2];
	output[26] = (uint8_t) window.lines[3][3];
	output[27] = (uint8_t) window.lines[3][4];
	for (int i = 0; i < 28; i++) {
		if (output[i] != expected[i]) return 20 + i;
	}
	zoo_window_close(&window);
	return 0;
}

static int32_t run_text_window_edit_split_edge_case(int16_t scenario, int16_t *output) {
	static const uint8_t start_keys[] = {
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ESCAPE
	};
	static const uint8_t end_keys[] = {
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ESCAPE
	};
	static const uint8_t repeated_end_keys[] = {
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_RIGHT, ZOO_WINDOW_KEY_RIGHT,
		ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ENTER, ZOO_WINDOW_KEY_ESCAPE
	};
	const uint8_t *keys = scenario == 1 ? start_keys
		: (scenario == 2 ? end_keys : repeated_end_keys);
	size_t key_count = scenario == 1 ? sizeof(start_keys)
		: (scenario == 2 ? sizeof(end_keys) : sizeof(repeated_end_keys));
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	char *retained_record;
	char *first_record, *second_record;
	int16_t offset = 0;

	if (scenario < 1 || scenario > 3) return 1;
	clear_state();
	memset(editor_board_data_heap, 0, sizeof(editor_board_data_heap));
	game.board.data_heap = (char *) editor_board_data_heap;
	game.board.data_heap_capacity = sizeof(editor_board_data_heap);
	game.board.data_heap_used = 0;
	zoo_window_append_pascal(&game, &window, "ABCDE");
	if (window.line_count != 1 || window.pascal_heap_line_records == NULL
			|| window.pascal_heap_line_records[0] == NULL) return 2;
	retained_record = window.pascal_heap_line_records[0];
	if (!zoo_window_edit_begin(&game, &window, &edit, 50, 18)) return 3;
	for (size_t i = 0; i < key_count; i++) {
		bool active = zoo_window_edit_key(&game, &window, &edit, keys[i]);
		if (active != (i + 1 < key_count)) return (int32_t) i + 4;
	}
	first_record = window.line_count >= 1 ? window.pascal_heap_line_records[0] : NULL;
	second_record = window.line_count >= 2 ? window.pascal_heap_line_records[1] : NULL;
	output[offset++] = scenario;
	output[offset++] = window.line_count;
	output[offset++] = first_record == retained_record;
	output[offset++] = second_record == retained_record;
	output[offset++] = first_record != second_record;
	for (int16_t line = 0; line < 2; line++) {
		uint8_t length = line < window.line_count ? zoo_window_line_length_at(&window, line) : 0;
		output[offset++] = length;
		for (int16_t column = 0; column < 5; column++) {
			output[offset++] = column < length ? (uint8_t) window.lines[line][column] : 0;
		}
	}
	if (offset != 17) return 13;
	zoo_window_close(&window);
	return 0;
}

int32_t run_text_window_edit_split_edge_checks(void) {
	int32_t result;
	memset(text_window_edit_split_edge_outputs, 0, sizeof(text_window_edit_split_edge_outputs));
	result = run_text_window_edit_split_edge_case(1, text_window_edit_split_edge_outputs);
	if (result != 0) return result;
	result = run_text_window_edit_split_edge_case(2, text_window_edit_split_edge_outputs + 17);
	if (result != 0) return result + 40;
	result = run_text_window_edit_split_edge_case(3, text_window_edit_split_edge_outputs + 34);
	if (result != 0) return result + 80;
	return 0;
}

uint32_t text_window_edit_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_outputs;
}

uint32_t text_window_edit_branch_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_branch_outputs;
}

uint32_t text_window_edit_alias_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_alias_outputs;
}

uint32_t text_window_edit_middle_alias_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_middle_alias_outputs;
}

uint32_t text_window_edit_split_edge_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_split_edge_outputs;
}

uint32_t text_window_edit_branch_trace_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_branch_trace_outputs;
}

static void reset_text_window_limit_allocator(void) {
	for (size_t i = 0; i < EDITOR_ALLOCATION_RECORDS; i++) {
		editor_allocation_records[i].pointer = NULL;
		editor_allocation_records[i].size = 0;
		editor_allocation_records[i].active = false;
	}
	editor_allocation_pool_used = 0;
	editor_free_count = 0;
}

static int16_t text_window_limit_byte(zoo_text_window *window, int16_t line) {
	return zoo_window_line_length_at(window, line) > 0
		? (uint8_t) window->lines[line][0] : 0;
}

static int32_t run_text_window_edit_limit_case(int16_t initial_lines, int16_t *output) {
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	for (int16_t i = 0; i < initial_lines; i++) zoo_window_append(&window, "A");
	if (window.line_count != initial_lines
			|| !zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 1;
	if (!zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ENTER)) return 2;
	if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 3;
	output[0] = window.line_count;
	output[1] = zoo_window_line_length_at(&window, 0);
	output[2] = text_window_limit_byte(&window, 0);
	output[3] = zoo_window_line_length_at(&window, 1);
	output[4] = text_window_limit_byte(&window, 1);
	output[5] = zoo_window_line_length_at(&window, (int16_t) (window.line_count - 1));
	output[6] = text_window_limit_byte(&window, (int16_t) (window.line_count - 1));
	zoo_window_close(&window);
	return 0;
}

int32_t run_text_window_edit_limit_checks(void) {
	static const int16_t expected[14] = {
		1024, 0, 0, 1, 'A', 1, 'A',
		1024, 1, 'A', 1, 'A', 1, 'A'
	};
	int32_t result;
	memset(text_window_edit_limit_outputs, 0, sizeof(text_window_edit_limit_outputs));
	reset_text_window_limit_allocator();
	result = run_text_window_edit_limit_case(1023, text_window_edit_limit_outputs);
	if (result != 0) return result;
	reset_text_window_limit_allocator();
	result = run_text_window_edit_limit_case(1024, text_window_edit_limit_outputs + 7);
	if (result != 0) return result + 3;
	for (int i = 0; i < 14; i++) {
		if (text_window_edit_limit_outputs[i] != expected[i]) return i + 10;
	}
	return 0;
}

uint32_t text_window_edit_limit_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_limit_outputs;
}

static int32_t run_text_window_edit_char_limit_case(int16_t case_id,
		int16_t initial_length, bool overwrite_mode, int16_t *output) {
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	char initial[43];
	int16_t length;
	for (int16_t i = 0; i < initial_length; i++) initial[i] = 'A';
	initial[initial_length] = '\0';
	zoo_window_append(&window, initial);
	if (window.line_count != 1 || !zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 1;
	if (overwrite_mode && !zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_INSERT)) return 2;
	for (int16_t i = 0; i < 41; i++) {
		if (!zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_RIGHT)) return 3;
	}
	if (!zoo_window_edit_key(NULL, &window, &edit, 'B')) return 4;
	if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 5;
	if (window.line_count != 1) return 6;
	length = zoo_window_line_length_at(&window, 0);
	output[0] = case_id;
	output[1] = window.line_count;
	output[2] = length;
	for (int16_t i = 0; i < 42; i++) {
		output[i + 3] = i < length ? (uint8_t) window.lines[0][i] : 0;
	}
	zoo_window_close(&window);
	return 0;
}

int32_t run_text_window_edit_char_limit_checks(void) {
	int32_t result;
	memset(text_window_edit_char_limit_outputs, 0, sizeof(text_window_edit_char_limit_outputs));
	result = run_text_window_edit_char_limit_case(1, 41, false, text_window_edit_char_limit_outputs);
	if (result != 0) return result;
	result = run_text_window_edit_char_limit_case(2, 42, false, text_window_edit_char_limit_outputs + 45);
	if (result != 0) return result + 10;
	result = run_text_window_edit_char_limit_case(3, 42, true, text_window_edit_char_limit_outputs + 90);
	if (result != 0) return result + 20;
	return 0;
}

uint32_t text_window_edit_char_limit_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_char_limit_outputs;
}

int32_t run_text_window_edit_empty_escape_checks(void) {
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	memset(text_window_edit_empty_escape_outputs, 0, sizeof(text_window_edit_empty_escape_outputs));
	if (!zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 1;
	text_window_edit_empty_escape_outputs[0] = window.line_count;
	if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 2;
	text_window_edit_empty_escape_outputs[1] = window.line_count;
	text_window_edit_empty_escape_outputs[2] = edit.active ? 1 : 0;
	zoo_window_close(&window);
	if (text_window_edit_empty_escape_outputs[0] != 1
			|| text_window_edit_empty_escape_outputs[1] != 0
			|| text_window_edit_empty_escape_outputs[2] != 0) return 3;
	return 0;
}

uint32_t text_window_edit_empty_escape_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_empty_escape_outputs;
}

int32_t run_text_window_edit_cp437_checks(void) {
	static const char initial[] = {(char) 0x80, (char) 0x82, (char) 0xFF, '\0'};
	static const int16_t expected[6] = {1, 4, 0x80, 0xFF, 0x82, 0xFF};
	zoo_text_window window = {0};
	zoo_text_window_edit_state edit = {0};
	int16_t length;
	memset(text_window_edit_cp437_outputs, 0, sizeof(text_window_edit_cp437_outputs));
	zoo_window_append(&window, initial);
	if (window.line_count != 1 || !zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 1;
	if (!zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_RIGHT)) return 2;
	if (!zoo_window_edit_key(NULL, &window, &edit, 0xFF)) return 3;
	if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 4;
	length = zoo_window_line_length_at(&window, 0);
	text_window_edit_cp437_outputs[0] = window.line_count;
	text_window_edit_cp437_outputs[1] = length;
	for (int16_t i = 0; i < 4; i++) {
		text_window_edit_cp437_outputs[i + 2] = (uint8_t) window.lines[0][i];
	}
	zoo_window_close(&window);
	for (int16_t i = 0; i < 6; i++) {
		if (text_window_edit_cp437_outputs[i] != expected[i]) return i + 5;
	}
	return 0;
}

uint32_t text_window_edit_cp437_output_ptr(void) {
	return (uint32_t) (uintptr_t) text_window_edit_cp437_outputs;
}

int32_t run_editor_get_board_name_checks(void) {
	memset(&game, 0, sizeof(game));
	memset(editor_board_name_outputs, 0, sizeof(editor_board_name_outputs));
	game.world.board_count = 2;
	game.world.info.current_board = 1;

	game.board.io_name_valid = true;
	game.board.io_name_length = 6;
	memset(game.board.io_name_data, 0xC0, sizeof(game.board.io_name_data));
	memcpy(game.board.io_name_data, "ACTIVE", 6);
	memcpy(game.board.name, "ACTIVE", 6);
	game.board.name[6] = '\0';

	memset(editor_board_name_record_zero, 0xA0, sizeof(editor_board_name_record_zero));
	editor_board_name_record_zero[0] = 5;
	memcpy(editor_board_name_record_zero + 1, "BOARD", 5);
	memset(editor_board_name_record_two, 0xD0, sizeof(editor_board_name_record_two));
	editor_board_name_record_two[0] = 7;
	memcpy(editor_board_name_record_two + 1, "SEVEN!!", 7);
	game.world.board_data[0] = editor_board_name_record_zero;
	game.world.board_len[0] = sizeof(editor_board_name_record_zero);
	game.world.board_data[2] = editor_board_name_record_two;
	game.world.board_len[2] = sizeof(editor_board_name_record_two);

	uint8_t result_name[51];
	size_t offset = 0;
	int result = zoo_editor_get_board_name(&game, 0, true, result_name);
	if (result != 0 || result_name[0] != 4
			|| memcmp(result_name + 1, "None", 4) != 0) return 1;
	memcpy(editor_board_name_outputs + offset, result_name, 5);
	offset += 5;

	result = zoo_editor_get_board_name(&game, 1, false, result_name);
	if (result != 0 || result_name[0] != 6
			|| memcmp(result_name + 1, "ACTIVE", 6) != 0) return 2;
	memcpy(editor_board_name_outputs + offset, result_name, 7);
	offset += 7;

	result = zoo_editor_get_board_name(&game, 0, false, result_name);
	if (result != 0 || memcmp(result_name, editor_board_name_record_zero, 51) != 0) return 3;
	memcpy(editor_board_name_outputs + offset, result_name, result_name[0] + 1);
	offset += result_name[0] + 1;

	result = zoo_editor_get_board_name(&game, 2, false, result_name);
	if (result != 0 || memcmp(result_name, editor_board_name_record_two, 51) != 0) return 4;
	memcpy(editor_board_name_outputs + offset, result_name, result_name[0] + 1);
	offset += result_name[0] + 1;
	if (offset != sizeof(editor_board_name_outputs)) return 5;

	if (zoo_editor_get_board_name(NULL, 0, false, result_name) != ZOO_ERROR_INVAL) return 6;
	if (zoo_editor_get_board_name(&game, 0, false, NULL) != ZOO_ERROR_INVAL) return 7;
	if (zoo_editor_get_board_name(&game, -1, false, result_name) != ZOO_ERROR_INVAL) return 8;
	if (zoo_editor_get_board_name(&game, 3, false, result_name) != ZOO_ERROR_INVAL) return 9;
	game.world.board_len[2] = 50;
	if (zoo_editor_get_board_name(&game, 2, false, result_name) != ZOO_ERROR_INVAL) return 10;
	game.world.board_len[2] = sizeof(editor_board_name_record_two);
	game.world.board_data[2] = NULL;
	if (zoo_editor_get_board_name(&game, 2, false, result_name) != ZOO_ERROR_INVAL) return 11;
	game.world.info.current_board = -1;
	if (zoo_editor_get_board_name(&game, -1, false, result_name) != 0
			|| result_name[0] != 6 || memcmp(result_name + 1, "ACTIVE", 6) != 0) return 12;
	return 0;
}

uint32_t editor_board_name_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_name_outputs;
}

int32_t run_editor_save_changed_checks(void) {
    static const uint8_t initial_name[20] = {
        'A','B','C','D','E','F','G','H','I','J',
        'K','L','M','N','O','P','Q','R','S','T'
    };
    static const uint8_t original_file_name[8] = {
        'O','R','I','G','I','N','A','L'
    };
    static const uint8_t saved_file_name[5] = {'S','A','V','E','D'};
    size_t offset = 0;

    for (int mode = 0; mode < 6; mode++) {
        clear_state();
        if (zoo_editor_set_world_name(&game, initial_name,
                (int32_t) sizeof(initial_name)) != 0) return 1;

        editor_context.was_modified = mode != 0;
        bool prompt_accepted = mode == 2 || mode == 3 || mode == 4 || mode == 5;
        bool escape_after_prompt = mode == 3;
        bool save_called = zoo_editor_should_save_changed(&editor_context,
                prompt_accepted, escape_after_prompt);
        const uint8_t *final_file_name = original_file_name;
        int32_t final_file_name_length = (int32_t) sizeof(original_file_name);
        if (save_called && mode == 2) {
            final_file_name = saved_file_name;
            final_file_name_length = (int32_t) sizeof(saved_file_name);
        }

        if (zoo_editor_set_world_name(&game, final_file_name,
                final_file_name_length) != 0) return 2;

        editor_save_changed_outputs[offset++] = (int16_t) mode;
        editor_save_changed_outputs[offset++] = mode == 0 ? 0 : 1; /* prompt calls */
        editor_save_changed_outputs[offset++] = save_called ? 1 : 0;
        editor_save_changed_outputs[offset++] = mode == 2 ? 1 : 0; /* WorldSave entries */
        editor_save_changed_outputs[offset++] = game.world.info.io_name_length;
        for (int i = 0; i < 20; i++) {
            editor_save_changed_outputs[offset++] = game.world.info.io_name_data[i];
        }
        editor_save_changed_outputs[offset++] = (int16_t) final_file_name_length;
        for (int i = 0; i < 8; i++) {
            editor_save_changed_outputs[offset++] = i < final_file_name_length
                    ? final_file_name[i] : 0;
        }
    }
    if (offset != sizeof(editor_save_changed_outputs) / sizeof(editor_save_changed_outputs[0])) return 3;

    for (int modified = 0; modified <= 1; modified++) {
        for (int accepted = 0; accepted <= 1; accepted++) {
            for (int escape = 0; escape <= 1; escape++) {
                bool expected = modified && accepted && !escape;
                editor_context.was_modified = modified != 0;
                if (zoo_editor_should_save_changed(NULL, accepted, escape)) return 4;
                if (zoo_editor_should_save_changed(&editor_context, accepted, escape)
                        != expected) return 5;
            }
        }
    }

    clear_state();
    uint8_t seed[20];
    uint8_t value[50];
    for (int i = 0; i < 20; i++) seed[i] = (uint8_t) ('a' + i);
    for (int i = 0; i < 50; i++) value[i] = (uint8_t) (0x80 + i);
    if (zoo_editor_set_world_name(&game, seed, 20) != 0) return 6;
    if (zoo_editor_set_world_name(&game, value, 50) != 0
            || game.world.info.io_name_length != 20
            || memcmp(game.world.info.io_name_data, value, 20) != 0) return 7;
    value[0] = 'X'; value[1] = 0; value[2] = 'Y';
    if (zoo_editor_set_world_name(&game, value, 3) != 0
            || game.world.info.io_name_length != 3
            || memcmp(game.world.info.io_name_data, value, 3) != 0) return 8;
    uint8_t old_name[21];
    memcpy(old_name, game.world.info.name, sizeof(old_name));
    uint8_t old_raw_name[20];
    memcpy(old_raw_name, game.world.info.io_name_data, sizeof(old_raw_name));
    uint8_t old_length = game.world.info.io_name_length;
    if (zoo_editor_set_world_name(NULL, value, 3) != ZOO_ERROR_INVAL
            || zoo_editor_set_world_name(&game, NULL, 1) != ZOO_ERROR_INVAL
            || zoo_editor_set_world_name(&game, value, -1) != ZOO_ERROR_INVAL
            || zoo_editor_set_world_name(&game, value, 51) != ZOO_ERROR_INVAL) return 9;
    if (memcmp(old_name, game.world.info.name, sizeof(old_name)) != 0
            || memcmp(old_raw_name, game.world.info.io_name_data, sizeof(old_raw_name)) != 0
            || old_length != game.world.info.io_name_length) return 10;
    if (zoo_editor_set_world_name(&game, NULL, 0) != 0
            || game.world.info.io_name_length != 0
            || memcmp(game.world.info.io_name_data, value, 3) != 0) return 11;
    return 0;
}

uint32_t editor_save_changed_output_ptr(void) {
    return (uint32_t) (uintptr_t) editor_save_changed_outputs;
}

uint32_t editor_placement_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_placement_outputs;
}

int32_t run_editor_board_info_checks(void) {
	static const uint8_t cp437_name[5] = {'B', 'R', 'D', 0x82, 0xFF};
	static const uint8_t embedded_nul_name[3] = {'X', 0, 'Y'};
	static const uint8_t replacement_name[1] = {'N'};
	clear_state();

    int result = zoo_editor_update_board_info(&game, &editor_context, cp437_name,
            5, 255, 1, 0, 1, 2, 254, 255, -32768, false);
	if (result != 0) return 1;
	for (int i = 0; i < 5; i++) {
		if ((uint8_t) game.board.name[i] != cp437_name[i]
				|| game.board.io_name_data[i] != cp437_name[i]) return 2;
	}
	if (game.board.name[5] != '\0' || game.board.io_name_length != 5
			|| !game.board.io_name_valid) return 3;
	if (game.board.info.max_shots != 255 || !game.board.info.is_dark
			|| game.board.info.reenter_when_zapped
			|| game.board.info.neighbor_boards[0] != 1
			|| game.board.info.neighbor_boards[1] != 2
			|| game.board.info.neighbor_boards[2] != 254
			|| game.board.info.neighbor_boards[3] != 255
			|| game.board.info.time_limit_sec != -32768) return 4;

    result = zoo_editor_update_board_info(&game, &editor_context, cp437_name,
            5, 0, 0, 1, 0, 255, 17, 18, 32767, false);
	if (result != 0 || game.board.info.max_shots != 0 || game.board.info.is_dark
			|| !game.board.info.reenter_when_zapped
			|| game.board.info.neighbor_boards[0] != 0
			|| game.board.info.neighbor_boards[1] != 255
			|| game.board.info.neighbor_boards[2] != 17
			|| game.board.info.neighbor_boards[3] != 18
			|| game.board.info.time_limit_sec != 32767) return 5;

    result = zoo_editor_update_board_info(&game, &editor_context, embedded_nul_name,
            3, 7, 1, 0, 3, 4, 5, 6, 7, false);
	if (result != ZOO_ERROR_INVAL || game.board.name[0] != 'B'
			|| game.board.info.max_shots != 0
			|| !game.board.info.reenter_when_zapped
			|| game.board.info.time_limit_sec != 32767) return 6;

    result = zoo_editor_update_board_info(&game, &editor_context, replacement_name,
            1, 256, 1, 0, 3, 4, 5, 6, 7, false);
	if (result != 0 || game.board.name[0] != 'N'
			|| game.board.io_name_length != 1 || game.board.info.max_shots != 0
			|| game.board.info.time_limit_sec != 7) return 7;
	return 0;
}

int32_t run_editor_board_info_action_probe(void) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	game.board.info.is_dark = false;
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			31, 1, 1, 0, 0, 0, 0, 0, true);
	if (result != 0) return 1;
	editor_board_info_action_outputs[0] = game.board.info.max_shots;
	editor_board_info_action_outputs[1] = game.board.info.is_dark ? 1 : 0;
	editor_board_info_action_outputs[2] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	editor_board_info_action_outputs[3] = game.board.info.reenter_when_zapped ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_action_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_action_outputs;
}

int32_t run_editor_board_info_time_probe(int time_limit_sec) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	game.board.info.max_shots = 12;
	game.board.info.is_dark = false;
	game.board.info.reenter_when_zapped = false;
	game.board.info.time_limit_sec = 0;
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			12, 0, 0, 0, 0, 0, 0, time_limit_sec, false);
	if (result != 0) return 1;
	editor_board_info_time_outputs[0] = game.board.info.time_limit_sec;
	editor_board_info_time_outputs[1] = game.board.info.max_shots;
	editor_board_info_time_outputs[2] = game.board.info.is_dark ? 1 : 0;
	editor_board_info_time_outputs[3] = game.board.info.reenter_when_zapped ? 1 : 0;
	editor_board_info_time_outputs[4] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_time_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_time_outputs;
}

int32_t run_editor_board_info_neighbors_probe(int north, int south,
		int west, int east) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	game.world.board_count = 3;
	game.board.info.neighbor_boards[0] = 3;
	game.board.info.neighbor_boards[1] = 3;
	game.board.info.neighbor_boards[2] = 3;
	game.board.info.neighbor_boards[3] = 3;
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			12, 0, 0, north, south, west, east, 0, true);
	if (result != 0) return 1;
	editor_board_info_neighbors_outputs[0] = game.board.info.neighbor_boards[0];
	editor_board_info_neighbors_outputs[1] = game.board.info.neighbor_boards[1];
	editor_board_info_neighbors_outputs[2] = game.board.info.neighbor_boards[2];
	editor_board_info_neighbors_outputs[3] = game.board.info.neighbor_boards[3];
	editor_board_info_neighbors_outputs[4] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_neighbors_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_neighbors_outputs;
}

int32_t run_editor_board_info_title_probe(void) {
	static const char initial_name[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwx";
	static const uint8_t edited_name[1] = {'N'};
	uint8_t pascal_name[51];
	clear_state();
	int result = zoo_editor_update_board_info(&game, &editor_context,
			(const uint8_t *) initial_name, (int32_t) (sizeof(initial_name) - 1),
			37, 1, 1, 1, 2, 3, 0, 321, false);
	if (result != 0) return 1;
	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, edited_name, 1,
			37, 1, 1, 1, 2, 3, 0, 321, true);
	if (result != 0) return 2;
	result = zoo_editor_get_board_name(&game, game.world.info.current_board,
			false, pascal_name);
	if (result != 0) return 3;
	for (int i = 0; i < 51; i++) editor_board_info_title_outputs[i] = pascal_name[i];
	editor_board_info_title_outputs[51] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	editor_board_info_title_outputs[52] = game.board.info.max_shots;
	editor_board_info_title_outputs[53] = game.board.info.is_dark ? 1 : 0;
	for (int i = 0; i < 4; i++) editor_board_info_title_outputs[54 + i] = game.board.info.neighbor_boards[i];
	editor_board_info_title_outputs[58] = game.board.info.reenter_when_zapped ? 1 : 0;
	editor_board_info_title_outputs[59] = game.board.info.time_limit_sec;
	return 0;
}

uint32_t editor_board_info_title_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_title_outputs;
}

int32_t run_editor_board_info_cancel_probe(void) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 0, false);
	if (result != 0) return 1;
	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 0, true);
	if (result != 0) return 2;
	editor_board_info_cancel_outputs[0] = game.board.info.max_shots;
	editor_board_info_cancel_outputs[1] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 321, false);
	if (result != 0) return 3;
	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 321, false);
	if (result != 0) return 4;
	editor_board_info_cancel_outputs[2] = game.board.info.time_limit_sec;
	editor_board_info_cancel_outputs[3] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_cancel_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_cancel_outputs;
}

int32_t run_editor_board_info_limits_probe(void) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 0, false);
	if (result != 0) return 1;
	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			255, 0, 0, 0, 0, 0, 0, 0, true);
	if (result != 0) return 2;
	editor_board_info_limits_outputs[0] = game.board.info.max_shots;
	editor_board_info_limits_outputs[1] = game.board.info.time_limit_sec;
	editor_board_info_limits_outputs[2] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			255, 0, 0, 0, 0, 0, 0, -32768, false);
	if (result != 0) return 3;
	editor_board_info_limits_outputs[3] = game.board.info.max_shots;
	editor_board_info_limits_outputs[4] = game.board.info.time_limit_sec;
	editor_board_info_limits_outputs[5] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			255, 0, 0, 0, 0, 0, 0, 32767, false);
	if (result != 0) return 4;
	editor_board_info_limits_outputs[6] = game.board.info.max_shots;
	editor_board_info_limits_outputs[7] = game.board.info.time_limit_sec;
	editor_board_info_limits_outputs[8] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_limits_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_limits_outputs;
}

int32_t run_editor_board_info_overflow_probe(void) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	clear_state();
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			256, 0, 0, 0, 0, 0, 0, 0, true);
	if (result != 0) return 1;
	editor_board_info_overflow_outputs[0] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[1] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[2] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			-1, 0, 0, 0, 0, 0, 0, 0, true);
	if (result != 0) return 2;
	editor_board_info_overflow_outputs[3] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[4] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[5] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			255, 0, 0, 0, 0, 0, 0, 32768, false);
	if (result != 0) return 3;
	editor_board_info_overflow_outputs[6] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[7] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[8] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			255, 0, 0, 0, 0, 0, 0, -32769, false);
	if (result != 0) return 4;
	editor_board_info_overflow_outputs[9] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[10] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[11] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			99999999, 0, 0, 0, 0, 0, 0, 0, true);
	if (result != 0) return 5;
	editor_board_info_overflow_outputs[12] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[13] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[14] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, 99999999, false);
	if (result != 0) return 6;
	editor_board_info_overflow_outputs[15] = game.board.info.max_shots;
	editor_board_info_overflow_outputs[16] = game.board.info.time_limit_sec;
	editor_board_info_overflow_outputs[17] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

int32_t run_editor_board_info_malformed_probe(void) {
	static const uint8_t name[4] = {'P', 'R', 'O', 'B'};
	static const uint8_t malformed[3] = {'1', '2', 'x'};
	clear_state();
	int32_t parsed_value = 37;
	int error_position = zoo_editor_parse_pascal_val(malformed,
			(int32_t) sizeof(malformed), &parsed_value);
	if (error_position != 3 || parsed_value != 0) return 1;
	game.board.info.max_shots = 37;
	game.board.info.time_limit_sec = 123;
	int result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			parsed_value, 0, 0, 0, 0, 0, 0, 123, true);
	if (result != 0) return 2;
	editor_board_info_malformed_outputs[0] = error_position;
	editor_board_info_malformed_outputs[1] = game.board.info.max_shots;
	editor_board_info_malformed_outputs[2] = game.board.info.time_limit_sec;
	editor_board_info_malformed_outputs[3] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;

	zoo_editor_context_reset_modified(&editor_context);
	parsed_value = -123;
	error_position = zoo_editor_parse_pascal_val(malformed,
			(int32_t) sizeof(malformed), &parsed_value);
	if (error_position != 3 || parsed_value != 0) return 3;
	game.board.info.max_shots = 37;
	game.board.info.time_limit_sec = -123;
	result = zoo_editor_update_board_info(&game, &editor_context, name, 4,
			37, 0, 0, 0, 0, 0, 0, parsed_value, false);
	if (result != 0) return 4;
	editor_board_info_malformed_outputs[4] = error_position;
	editor_board_info_malformed_outputs[5] = game.board.info.max_shots;
	editor_board_info_malformed_outputs[6] = game.board.info.time_limit_sec;
	editor_board_info_malformed_outputs[7] = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	return 0;
}

uint32_t editor_board_info_malformed_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_malformed_outputs;
}

uint32_t editor_board_info_overflow_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_overflow_outputs;
}

static int editor_append_close_calls;
static int editor_append_open_calls;
static int editor_append_fail_close_call;
static void reset_editor_append_calls(void);

int32_t run_editor_board_info_append_probe(void) {
	static const uint8_t source_name[8] = {'S', 'O', 'U', 'R', 'C', 'E', '0', '0'};
	static const uint8_t appended_name[8] = {'A', 'P', 'P', 'E', 'N', 'D', 'E', 'D'};
	clear_state();
	reset_editor_append_calls();
	game.world.board_count = 3;
	game.world.info.current_board = 0;
	int result = zoo_editor_update_board_info(&game, &editor_context,
			source_name, 8, 12, 0, 0, 4, 0, 0, 0, 0, true);
	if (result != 0 || game.board.info.neighbor_boards[0] != 4
			|| !zoo_editor_context_was_modified(&editor_context)) return 1;
	int north_before_append = game.board.info.neighbor_boards[0];
	int16_t new_board = -1;
	result = zoo_editor_append_board(&game, appended_name, 8, &new_board);
	if (result != 0 || new_board != 4 || editor_append_close_calls != 1
			|| editor_append_open_calls != 0 || game.world.board_count != 4
			|| game.world.info.current_board != 4 || game.world.board_len[4] != 0
			|| game.world.board_data[4] != NULL || game.world.board_external[4]
			|| game.board.info.max_shots != 255 || game.board.info.is_dark
			|| game.board.info.reenter_when_zapped || game.board.info.time_limit_sec != 0
			|| game.board.stat_count != 0) return 2;
	if (game.board.io_name_length != 8 || !game.board.io_name_valid) return 3;
	for (int i = 0; i < 8; i++) {
		if ((uint8_t) game.board.name[i] != appended_name[i]
				|| game.board.io_name_data[i] != appended_name[i]) return 4;
	}
	if (game.board.tiles[30][12].element != ZOO_E_PLAYER
			|| game.board.tiles[30][12].color != zoo_element_defs[ZOO_E_PLAYER].color) return 5;
	int32_t *out = editor_board_info_append_outputs;
	*out++ = north_before_append;
	*out++ = game.world.board_count;
	*out++ = game.world.info.current_board;
	*out++ = new_board;
	*out++ = game.world.board_len[4];
	*out++ = game.board.stat_count;
	*out++ = game.board.io_name_length;
	for (int i = 0; i < 8; i++) *out++ = (uint8_t) game.board.name[i];
	*out++ = game.board.info.max_shots;
	*out++ = game.board.info.is_dark ? 1 : 0;
	*out++ = game.board.info.reenter_when_zapped ? 1 : 0;
	*out++ = game.board.info.time_limit_sec;
	*out++ = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	*out++ = game.board.tiles[30][12].element;
	*out++ = game.board.tiles[30][12].color;
	return out == editor_board_info_append_outputs + 22 ? 0 : 6;
}

uint32_t editor_board_info_append_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_append_outputs;
}

int32_t run_editor_board_info_neighbor_cancel_probe(void) {
	static const uint8_t source_name[8] = {'S', 'O', 'U', 'R', 'C', 'E', '0', '0'};
	clear_state();
	game.world.board_count = 3;
	game.world.info.current_board = 0;
	game.board.info.max_shots = 12;
	game.board.info.neighbor_boards[0] = 2;
	game.board.info.neighbor_boards[1] = 1;
	game.board.info.neighbor_boards[2] = 3;
	game.board.info.neighbor_boards[3] = 0;
	game.board.info.time_limit_sec = 90;
	int result = zoo_editor_update_board_info(&game, &editor_context,
		source_name, sizeof(source_name), 12, 0, 0, 2, 1, 3, 0, 90, true);
	if (result != 0 || game.board.info.neighbor_boards[0] != 2
			|| game.board.info.neighbor_boards[1] != 1
			|| game.board.info.neighbor_boards[2] != 3
			|| game.board.info.neighbor_boards[3] != 0
			|| game.world.board_count != 3 || game.world.info.current_board != 0
			|| !zoo_editor_context_was_modified(&editor_context)) return 1;
	int32_t *out = editor_board_info_neighbor_cancel_outputs;
	*out++ = game.board.info.neighbor_boards[0];
	*out++ = game.board.info.neighbor_boards[1];
	*out++ = game.board.info.neighbor_boards[2];
	*out++ = game.board.info.neighbor_boards[3];
	*out++ = game.world.board_count;
	*out++ = game.world.info.current_board;
	*out++ = zoo_editor_context_was_modified(&editor_context) ? 1 : 0;
	*out++ = 1; /* EditorEditBoardInfo row 4 was entered before selector Escape. */
	*out++ = 1; /* The North board selector was opened once. */
	*out++ = 0; /* Board Information title matched the expected route. */
	*out++ = 0; /* North selector title matched the expected route. */
	return out == editor_board_info_neighbor_cancel_outputs + 11 ? 0 : 2;
}

uint32_t editor_board_info_neighbor_cancel_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_board_info_neighbor_cancel_outputs;
}

static int32_t editor_append_success_output[28];
static int32_t editor_append_max_output[58];

int zoo_board_close(zoo_state *state) {
	if (editor_switch_capture_enabled) {
		editor_switch_close_calls++;
		zoo_stat *player = &state->board.stats[0];
		zoo_tile tile = state->board.tiles[player->x][player->y];
		editor_switch_close_tile_element = tile.element;
		editor_switch_close_tile_color = tile.color;
		return editor_switch_close_error;
	}
	(void) state;
	editor_append_close_calls++;
	return editor_append_close_calls == editor_append_fail_close_call
		? ZOO_ERROR_INVAL : 0;
}

int zoo_board_open(zoo_state *state, int16_t board_id) {
	if (editor_switch_capture_enabled) {
		editor_switch_open_calls++;
		editor_switch_requested_board = board_id;
		if (editor_switch_open_error != 0) return editor_switch_open_error;
		if (board_id > state->world.board_count) board_id = state->world.info.current_board;
		editor_switch_opened_board = board_id;
		state->world.info.current_board = board_id;
		return 0;
	}
	editor_append_open_calls++;
	state->world.info.current_board = board_id;
	return 0;
}

static void reset_editor_append_calls(void) {
	editor_append_close_calls = 0;
	editor_append_open_calls = 0;
	editor_append_fail_close_call = 0;
}

int32_t *editor_append_success_output_ptr(void) {
	return editor_append_success_output;
}

int32_t *editor_append_max_output_ptr(void) {
	return editor_append_max_output;
}

static void capture_editor_append_max_output(int32_t row) {
	int32_t offset = row * 29;
	int32_t name_length = 0;
	while (name_length < 50 && game.board.name[name_length] != '\0') name_length++;
	editor_append_max_output[offset++] = row;
	editor_append_max_output[offset++] = game.world.board_count;
	editor_append_max_output[offset++] = game.world.info.current_board;
	editor_append_max_output[offset++] = game.world.board_len[1];
	editor_append_max_output[offset++] = game.world.board_data[1] != NULL;
	editor_append_max_output[offset++] = game.world.board_len[ZOO_MAX_BOARD];
	editor_append_max_output[offset++] = game.world.board_data[ZOO_MAX_BOARD] != NULL;
	editor_append_max_output[offset++] = name_length;
	for (int i = 0; i < 3; i++) editor_append_max_output[offset++] = (uint8_t) game.board.name[i];
	editor_append_max_output[offset++] = game.board.stat_count;
	editor_append_max_output[offset++] = game.board.stats[0].x;
	editor_append_max_output[offset++] = game.board.stats[0].y;
	editor_append_max_output[offset++] = game.board.stats[0].cycle;
	editor_append_max_output[offset++] = game.board.tiles[30][12].element;
	editor_append_max_output[offset++] = game.board.tiles[30][12].color;
	editor_append_max_output[offset++] = game.board.tiles[1][1].element;
	editor_append_max_output[offset++] = game.board.tiles[1][1].color;
	editor_append_max_output[offset++] = game.board.info.max_shots;
	editor_append_max_output[offset++] = game.board.info.is_dark;
	editor_append_max_output[offset++] = game.board.info.reenter_when_zapped;
	editor_append_max_output[offset++] = game.board.info.time_limit_sec;
	for (int i = 0; i < 4; i++) editor_append_max_output[offset++] = game.board.info.neighbor_boards[i];
	int32_t message_length = 0;
	while (message_length < ZOO_LEN_MESSAGE && game.board.info.message[message_length] != '\0') message_length++;
	editor_append_max_output[offset++] = message_length;
	editor_append_max_output[offset++] = game.board.tiles[0][0].element;
}

int32_t run_editor_append_board_checks(void) {
	static const uint8_t name[5] = {'N', 'E', 'W', 0x82, 0xFF};
	static const uint8_t embedded_nul_name[3] = {'A', 0, 'B'};
	static uint8_t stale_board_data[1];

	clear_state();
	reset_editor_append_calls();
	game.world.board_count = 1;
	game.world.info.current_board = 1;
	game.world.board_len[2] = 77;
	game.world.board_data[2] = (char *) stale_board_data;
	game.world.board_external[2] = true;
	game.board.tiles[12][12].element = ZOO_E_SOLID;
	game.board.tiles[12][12].color = 0x4E;
	game.error_value = ZOO_ERROR_INVAL;
	int16_t new_board = -1;
	int result = zoo_editor_append_board(&game, name, 5, &new_board);
	if (result != 0 || new_board != 2 || editor_append_close_calls != 1 || editor_append_open_calls != 0
		|| game.world.board_count != 2
		|| game.world.info.current_board != 2 || game.world.board_len[2] != 0
		|| game.world.board_data[2] != NULL || game.world.board_external[2]
		|| game.error_value != 0 || game.board.stat_count != 0
		|| game.board.info.max_shots != 255 || game.board.info.time_limit_sec != 0
		|| game.board.info.is_dark || game.board.info.reenter_when_zapped) return 1;
	for (int i = 0; i < 5; i++) {
		if ((uint8_t) game.board.name[i] != name[i]
				|| game.board.io_name_data[i] != name[i]) return 2;
	}
	if (game.board.io_name_length != 5 || !game.board.io_name_valid
		|| game.board.tiles[12][12].element != ZOO_E_EMPTY
		|| game.board.tiles[12][12].color != 0
		|| game.board.tiles[30][12].element != ZOO_E_PLAYER
		|| game.board.tiles[30][12].color != zoo_element_defs[ZOO_E_PLAYER].color
		|| game.board.tiles[1][1].element != ZOO_E_NORMAL
		|| game.board.tiles[1][1].color != 0x0E
		|| game.board.tiles[0][0].element != ZOO_E_BOARD_EDGE) return 3;

	clear_state();
	reset_editor_append_calls();
	zoo_board_create(&game);
	memcpy(game.board.name, "NEW", 3);
	game.world.board_count = ZOO_MAX_BOARD;
	game.world.info.current_board = 0;
	game.world.board_len[1] = 0;
	game.world.board_data[1] = NULL;
	game.world.board_external[1] = false;
	game.world.board_len[ZOO_MAX_BOARD] = 0;
	game.world.board_data[ZOO_MAX_BOARD] = NULL;
	game.world.board_external[ZOO_MAX_BOARD] = false;
	capture_editor_append_max_output(0);
	if (zoo_editor_append_board(&game, name, 5, &new_board) != ZOO_ERROR_INVAL
		|| editor_append_close_calls != 0) return 4;
	capture_editor_append_max_output(1);
	if (game.world.board_count != ZOO_MAX_BOARD || game.world.info.current_board != 0
			|| game.world.board_len[1] != 0 || game.world.board_data[1] != NULL
			|| game.world.board_len[ZOO_MAX_BOARD] != 0 || game.world.board_data[ZOO_MAX_BOARD] != NULL) return 10;
	game.world.board_count = 0;
	if (zoo_editor_append_board(&game, embedded_nul_name, 3, &new_board) != ZOO_ERROR_INVAL
		|| editor_append_close_calls != 0) return 5;
	if (zoo_editor_append_board(&game, name, 0, &new_board) != ZOO_ERROR_INVAL
		|| editor_append_close_calls != 0) return 6;

	clear_state();
	reset_editor_append_calls();
	game.world.board_count = 1;
	game.world.info.current_board = 1;
	editor_append_fail_close_call = 1;
	if (zoo_editor_append_board(&game, name, 5, &new_board) != ZOO_ERROR_INVAL
		|| editor_append_close_calls != 1 || editor_append_open_calls != 0
		|| game.world.board_count != 1 || game.world.info.current_board != 1) return 7;

	clear_state();
	reset_editor_append_calls();
	game.world.board_count = 1;
	game.world.info.current_board = 1;
	editor_append_fail_close_call = 2;
	if (zoo_editor_append_board(&game, name, 5, &new_board) != 0
		|| editor_append_close_calls != 1 || editor_append_open_calls != 0
		|| game.world.board_count != 2 || game.world.info.current_board != 2) return 8;

	clear_state();
	reset_editor_append_calls();
	game.world.board_count = 0;
	game.world.info.current_board = 0;
	static const uint8_t short_name[3] = {'N', 'E', 'W'};
	new_board = -1;
	if (zoo_editor_append_board(&game, short_name, 3, &new_board) != 0
		|| new_board != 1 || editor_append_close_calls != 1 || editor_append_open_calls != 0) return 9;
	editor_append_success_output[0] = new_board;
	editor_append_success_output[1] = game.world.board_count;
	editor_append_success_output[2] = game.world.info.current_board;
	editor_append_success_output[3] = game.world.board_len[1];
	editor_append_success_output[4] = game.world.board_data[1] != NULL;
	editor_append_success_output[5] = game.world.board_external[1];
	editor_append_success_output[6] = game.board.io_name_length;
	for (int i = 0; i < 3; i++) editor_append_success_output[7 + i] = (uint8_t) game.board.name[i];
	editor_append_success_output[10] = game.board.stat_count;
	editor_append_success_output[11] = game.board.stats[0].x;
	editor_append_success_output[12] = game.board.stats[0].y;
	editor_append_success_output[13] = game.board.stats[0].cycle;
	editor_append_success_output[14] = game.board.tiles[30][12].element;
	editor_append_success_output[15] = game.board.tiles[30][12].color;
	editor_append_success_output[16] = game.board.tiles[1][1].element;
	editor_append_success_output[17] = game.board.tiles[1][1].color;
	editor_append_success_output[18] = game.board.info.max_shots;
	editor_append_success_output[19] = game.board.info.is_dark;
	editor_append_success_output[20] = game.board.info.reenter_when_zapped;
	editor_append_success_output[21] = game.board.info.time_limit_sec;
	for (int i = 0; i < 4; i++) editor_append_success_output[22 + i] = game.board.info.neighbor_boards[i];
	editor_append_success_output[26] = game.board.info.io_message_length;
	editor_append_success_output[27] = game.board.tiles[0][0].element;
	return 0;
}

int32_t run_editor_clear_board_checks(void) {
	if (zoo_editor_clear_board(NULL) != ZOO_ERROR_INVAL) return 1;

	clear_state();
	game.board.stat_count = 3;
	game.current_stat_tick = 4;
	game.error_value = ZOO_ERROR_INVAL;
	game.world.info.score = 4321;
	for (int16_t stat_id = 1; stat_id <= 3; stat_id++) {
		zoo_stat *stat = &game.board.stats[stat_id];
		stat->x = (int16_t) (10 + stat_id);
		stat->y = 10;
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = (uint8_t) stat_id;
		stat->data_len = 0;
		set_tile(stat->x, stat->y, ZOO_E_OBJECT, (uint8_t) (0x20 + stat_id));
	}

	editor_clear_capture_enabled = true;
	int result = zoo_editor_clear_board(&game);
	editor_clear_capture_enabled = false;
	if (result != 0 || editor_clear_remove_count != 3
			|| editor_clear_remove_ids[0] != 3
			|| editor_clear_remove_ids[1] != 2
			|| editor_clear_remove_ids[2] != 1
			|| editor_clear_draw_count != 0) return 2;
	if (game.board.stat_count != 0 || game.current_stat_tick != 1
			|| game.error_value != 0 || game.world.info.score != 4321
			|| game.board.stats[0].x != ZOO_BOARD_WIDTH / 2
			|| game.board.stats[0].y != ZOO_BOARD_HEIGHT / 2
			|| game.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element != ZOO_E_PLAYER
			|| game.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].color
				!= zoo_element_defs[ZOO_E_PLAYER].color
			|| game.board.tiles[1][1].element != ZOO_E_NORMAL
			|| game.board.tiles[1][1].color != 0x0E
			|| game.board.info.max_shots != 255
			|| game.board.info.is_dark || game.board.info.reenter_when_zapped) return 3;

	return 0;
}

int32_t run_editor_clear_board_differential(void) {
	clear_state();
	game.world.board_count = 1;
	game.world.info.current_board = 0;
	game.world.info.score = 4321;
	game.board.name[0] = 'O';
	game.board.name[1] = 'L';
	game.board.name[2] = 'D';
	game.board.name[3] = '\0';
	game.board.io_name_length = 3;
	game.board.io_name_data[0] = 'O';
	game.board.io_name_data[1] = 'L';
	game.board.io_name_data[2] = 'D';
	game.board.io_name_valid = true;
	game.board.info.max_shots = 12;
	game.board.info.is_dark = true;
	game.board.info.reenter_when_zapped = true;
	game.board.info.time_limit_sec = 77;
	game.board.info.neighbor_boards[0] = 1;
	game.board.info.neighbor_boards[1] = 2;
	game.board.info.neighbor_boards[2] = 3;
	game.board.info.neighbor_boards[3] = 4;
	game.board.info.message[0] = 'O';
	game.board.info.message[1] = 'L';
	game.board.info.message[2] = 'D';
	game.board.info.message[3] = '\0';
	game.board.info.io_message_length = 3;
	game.board.info.io_message_data[0] = 'O';
	game.board.info.io_message_data[1] = 'L';
	game.board.info.io_message_data[2] = 'D';
	game.board.info.io_message_valid = true;
	game.board.stats[0].x = ZOO_BOARD_WIDTH / 2;
	game.board.stats[0].y = ZOO_BOARD_HEIGHT / 2;
	game.board.stats[0].cycle = 1;
	game.board.stat_count = 3;
	game.current_stat_tick = 0;
	set_tile(ZOO_BOARD_WIDTH / 2, ZOO_BOARD_HEIGHT / 2, ZOO_E_PLAYER,
			zoo_element_defs[ZOO_E_PLAYER].color);
	for (int16_t stat_id = 1; stat_id <= 3; stat_id++) {
		zoo_stat *stat = &game.board.stats[stat_id];
		stat->x = (int16_t) (10 + stat_id);
		stat->y = 10;
		stat->cycle = (int16_t) (10 + stat_id);
		stat->p1 = (int16_t) (100 + stat_id);
		stat->p2 = (int16_t) (200 + stat_id);
		stat->p3 = (int16_t) (300 + stat_id);
		stat->under.element = ZOO_E_EMPTY;
		stat->under.color = (uint8_t) stat_id;
		stat->data_len = 0;
		set_tile(stat->x, stat->y, ZOO_E_OBJECT, (uint8_t) (0x20 + stat_id));
	}

	int result = zoo_editor_clear_board(&game);
	if (result != 0) return result;
	editor_clear_board_output[0] = game.world.info.current_board;
	editor_clear_board_output[1] = game.world.board_count;
	editor_clear_board_output[2] = game.world.info.score;
	editor_clear_board_output[3] = game.board.stat_count;
	editor_clear_board_output[4] = game.current_stat_tick;
	editor_clear_board_output[5] = game.board.stats[0].x;
	editor_clear_board_output[6] = game.board.stats[0].y;
	editor_clear_board_output[7] = game.board.stats[0].cycle;
	editor_clear_board_output[8] = game.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].element;
	editor_clear_board_output[9] = game.board.tiles[ZOO_BOARD_WIDTH / 2][ZOO_BOARD_HEIGHT / 2].color;
	for (int16_t stat_id = 1; stat_id <= 3; stat_id++) {
		int offset = 10 + (stat_id - 1) * 2;
		editor_clear_board_output[offset] = game.board.tiles[10 + stat_id][10].element;
		editor_clear_board_output[offset + 1] = game.board.tiles[10 + stat_id][10].color;
	}
	editor_clear_board_output[16] = game.board.tiles[1][1].element;
	editor_clear_board_output[17] = game.board.tiles[1][1].color;
	editor_clear_board_output[18] = game.board.info.max_shots;
	editor_clear_board_output[19] = game.board.info.is_dark;
	editor_clear_board_output[20] = game.board.info.reenter_when_zapped;
	editor_clear_board_output[21] = game.board.info.time_limit_sec;
	for (int i = 0; i < 4; i++) editor_clear_board_output[22 + i] = game.board.info.neighbor_boards[i];
	editor_clear_board_output[26] = (int32_t) strnlen(game.board.name, sizeof(game.board.name));
	editor_clear_board_output[27] = game.board.info.io_message_length;
	for (int16_t stat_id = 1; stat_id <= 3; stat_id++) {
		int offset = 28 + (stat_id - 1) * 4;
		editor_clear_board_output[offset] = game.board.stats[stat_id].cycle;
		editor_clear_board_output[offset + 1] = game.board.stats[stat_id].p1;
		editor_clear_board_output[offset + 2] = game.board.stats[stat_id].p2;
		editor_clear_board_output[offset + 3] = game.board.stats[stat_id].p3;
	}
	return 0;
}

int32_t editor_clear_board_output_ptr(void) {
	return (int32_t) (uintptr_t) editor_clear_board_output;
}

static int editor_switch_board_shared(int16_t board_id) {
	zoo_board_change(&game, board_id);
	return game.error_value;
}

int32_t run_editor_switch_board_checks(void) {
	clear_state();
	game.world.board_count = 2;
	game.world.info.current_board = 1;
	game.board.stats[0].x = 15;
	game.board.stats[0].y = 9;
	set_tile(15, 9, ZOO_E_WATER, 0x17);
	editor_switch_capture_enabled = true;
	int result = editor_switch_board_shared(2);
	editor_switch_capture_enabled = false;
	if (result != 0 || editor_switch_close_calls != 1 || editor_switch_open_calls != 1
			|| editor_switch_close_tile_element != ZOO_E_PLAYER
			|| editor_switch_close_tile_color != zoo_element_defs[ZOO_E_PLAYER].color
			|| editor_switch_requested_board != 2 || editor_switch_opened_board != 2
			|| game.world.info.current_board != 2 || editor_clear_draw_count != 0) return 1;

	clear_state();
	game.world.board_count = 1;
	game.world.info.current_board = 1;
	game.board.stats[0].x = 10;
	game.board.stats[0].y = 10;
	set_tile(10, 10, ZOO_E_EMPTY, 0x07);
	editor_switch_capture_enabled = true;
	result = editor_switch_board_shared(1);
	editor_switch_capture_enabled = false;
	if (result != 0 || editor_switch_close_calls != 1 || editor_switch_open_calls != 1
			|| editor_switch_close_tile_element != ZOO_E_PLAYER
			|| editor_switch_requested_board != 1 || editor_switch_opened_board != 1
			|| editor_clear_draw_count != 0) return 2;

	clear_state();
	game.world.board_count = 1;
	game.world.info.current_board = 0;
	game.board.stats[0].x = 10;
	game.board.stats[0].y = 10;
	set_tile(10, 10, ZOO_E_EMPTY, 0x07);
	editor_switch_capture_enabled = true;
	result = editor_switch_board_shared(2);
	editor_switch_capture_enabled = false;
	if (result != 0 || editor_switch_close_calls != 1 || editor_switch_open_calls != 1
			|| editor_switch_requested_board != 2 || editor_switch_opened_board != 0
			|| game.world.info.current_board != 0 || editor_clear_draw_count != 0) return 3;

	clear_state();
	game.world.board_count = 1;
	game.world.info.current_board = 0;
	editor_switch_close_error = ZOO_ERROR_INVAL;
	editor_switch_capture_enabled = true;
	result = editor_switch_board_shared(1);
	editor_switch_capture_enabled = false;
	if (result != ZOO_ERROR_INVAL || editor_switch_close_calls != 1 || editor_switch_open_calls != 0
			|| game.error_value != ZOO_ERROR_INVAL || editor_clear_draw_count != 0) return 4;

	clear_state();
	game.world.board_count = 1;
	game.world.info.current_board = 0;
	editor_switch_open_error = ZOO_ERROR_INVAL;
	editor_switch_capture_enabled = true;
	result = editor_switch_board_shared(1);
	editor_switch_capture_enabled = false;
	if (result != ZOO_ERROR_INVAL || editor_switch_close_calls != 1 || editor_switch_open_calls != 1
			|| editor_switch_requested_board != 1 || game.error_value != ZOO_ERROR_INVAL
			|| editor_clear_draw_count != 0) return 5;

	clear_state();
	game.world.board_count = 1;
	return 0;
}

int32_t run_editor_fill_self_checks(void) {
	if (run_editor_fill_case(0) != 9) return 1;
	if (editor_fill_tile_element(30, 12) != ZOO_E_SOLID
		|| editor_fill_tile_color(30, 12) != 0x0E
		|| editor_fill_tile_element(28, 12) != ZOO_E_SOLID
		|| editor_fill_tile_color(28, 12) != 0x0F) return 2;
	if (run_editor_fill_case(1) != 792) return 3;
	if (run_editor_fill_case(2) != 289) return 4;
	if (run_editor_fill_case(3) != 1334) return 5;
	return 0;
}
