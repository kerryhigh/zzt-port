#include <stdint.h>
#include <string.h>
#include "zoo_internal.h"

/* Keep the production private OopPlaceTile body in this translation unit so
 * this focused harness can invoke it without adding a production API. */
#include "../../third_party/libzoo/src/libzoo/zoo_oop.c"

#define OOP_PLACE_TILE_CELL_CASES 261
#define OOP_PLACE_TILE_CELL_MAX_WRITES 4
#define OOP_PLACE_TILE_CELL_EVENT_FIELDS 4
#define OOP_PLACE_TILE_CELL_STRIDE (3 + OOP_PLACE_TILE_CELL_MAX_WRITES * OOP_PLACE_TILE_CELL_EVENT_FIELDS)
#define OOP_CHAR_CELL_CASES 8
#define OOP_CHAR_CELL_MAX_WRITES 2
#define OOP_CHAR_CELL_EVENT_FIELDS 4
#define OOP_CHAR_CELL_STRIDE (3 + OOP_CHAR_CELL_MAX_WRITES * OOP_CHAR_CELL_EVENT_FIELDS)

static zoo_state test_state;
static zoo_video_driver test_video;
static int16_t output[OOP_PLACE_TILE_CELL_CASES * OOP_PLACE_TILE_CELL_STRIDE];
static int capture_enabled;
static int current_case;
static int event_count;
static int event_overflow;
static int16_t oop_char_cell_output[OOP_CHAR_CELL_CASES * OOP_CHAR_CELL_STRIDE];
static int oop_char_cell_capture_enabled;
static int oop_char_cell_current_case;
static int oop_char_cell_event_count;
static int oop_char_cell_event_overflow;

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

size_t strlen(const char *text) {
	size_t length = 0;
	while (text[length] != '\0') length++;
	return length;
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

char *strchr(const char *text, int value) {
	char match = (char) value;
	for (;;) {
		if (*text == match) return (char *) text;
		if (*text == '\0') return NULL;
		text++;
	}
}

static void capture_video_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	int offset;
	int event_offset;
	(void) driver;
	if (!capture_enabled || x != 9 || y != 9) return;
	offset = current_case * OOP_PLACE_TILE_CELL_STRIDE;
	if (event_count < OOP_PLACE_TILE_CELL_MAX_WRITES) {
		event_offset = offset + 3 + event_count * OOP_PLACE_TILE_CELL_EVENT_FIELDS;
		output[event_offset] = x;
		output[event_offset + 1] = y;
		output[event_offset + 2] = color;
		output[event_offset + 3] = character;
	} else {
		event_overflow = 1;
	}
	event_count++;
	output[offset + 1] = (int16_t) event_count;
	output[offset + 2] = (int16_t) event_overflow;
}

static void capture_oop_char_video_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	int offset;
	int event_offset;
	(void) driver;
	if (!oop_char_cell_capture_enabled || x != 9 || y != 9) return;
	offset = oop_char_cell_current_case * OOP_CHAR_CELL_STRIDE;
	if (oop_char_cell_event_count < OOP_CHAR_CELL_MAX_WRITES) {
		event_offset = offset + 3 + oop_char_cell_event_count * OOP_CHAR_CELL_EVENT_FIELDS;
		oop_char_cell_output[event_offset] = x;
		oop_char_cell_output[event_offset + 1] = y;
		oop_char_cell_output[event_offset + 2] = color;
		oop_char_cell_output[event_offset + 3] = character;
	} else {
		oop_char_cell_event_overflow = 1;
	}
	oop_char_cell_event_count++;
	oop_char_cell_output[offset + 1] = (int16_t) oop_char_cell_event_count;
	oop_char_cell_output[offset + 2] = (int16_t) oop_char_cell_event_overflow;
}

uint32_t oop_char_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_char_cell_output;
}

int32_t run_oop_char_cell_capture_checks(void) {
	static const char *scripts[OOP_CHAR_CELL_CASES] = {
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
	for (case_index = 0; case_index < OOP_CHAR_CELL_CASES; case_index++) {
		int16_t expected_count = (case_index >= 3 && case_index <= 5) ? 1 : 0;
		int offset = case_index * OOP_CHAR_CELL_STRIDE;
		int16_t position = 0;
		memset(&test_state, 0, sizeof(test_state));
		memset(&test_video, 0, sizeof(test_video));
		test_video.func_write = capture_oop_char_video_write;
		test_state.d_video = &test_video;
		test_state.force_darkness_off = true;
		test_state.board.stat_count = 1;
		test_state.board.stats[1].x = 10;
		test_state.board.stats[1].y = 10;
		test_state.board.stats[1].cycle = 3;
		test_state.board.stats[1].p1 = 0xA5;
		test_state.board.stats[1].data = (char *) scripts[case_index];
		test_state.board.stats[1].data_len = (int16_t) strlen(scripts[case_index]);
		test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
		test_state.board.tiles[10][10].color = 0x0F;
		oop_char_cell_current_case = case_index;
		oop_char_cell_event_count = 0;
		oop_char_cell_event_overflow = 0;
		oop_char_cell_output[offset] = (int16_t) (case_index + 1);
		oop_char_cell_output[offset + 1] = 0;
		oop_char_cell_output[offset + 2] = 0;
		oop_char_cell_capture_enabled = 1;
		zoo_oop_execute(&test_state, 1, &position, "Char cell probe");
		if (test_state.board.stats[1].p1 != (expected_count ? (case_index == 3 ? 1 : (case_index == 4 ? 127 : 255)) : 0xA5)) return case_index + 20;
		oop_char_cell_capture_enabled = 0;
		oop_char_cell_output[offset + 1] = (int16_t) oop_char_cell_event_count;
		oop_char_cell_output[offset + 2] = (int16_t) oop_char_cell_event_overflow;
		if (oop_char_cell_event_count != expected_count || oop_char_cell_event_overflow) {
			return case_index + 1;
		}
	}
	return 0;
}


static void capture_case(int case_id, uint8_t target_element, uint8_t target_color,
	uint8_t tile_element, uint8_t tile_color) {
	zoo_tile tile = {tile_element, tile_color};
	int offset = (case_id - 1) * OOP_PLACE_TILE_CELL_STRIDE;
	memset(&test_state, 0, sizeof(test_state));
	memset(&test_video, 0, sizeof(test_video));
	test_video.func_write = capture_video_write;
	test_state.d_video = &test_video;
	test_state.force_darkness_off = true;
	test_state.board.tiles[10][10].element = target_element;
	test_state.board.tiles[10][10].color = target_color;
	current_case = case_id - 1;
	event_count = 0;
	event_overflow = 0;
	output[offset] = (int16_t) case_id;
	output[offset + 1] = 0;
	output[offset + 2] = 0;
	capture_enabled = 1;
	zoo_oop_place_tile(&test_state, 10, 10, tile);
	capture_enabled = 0;
	output[offset + 1] = (int16_t) event_count;
	output[offset + 2] = (int16_t) event_overflow;
}

int32_t run_oop_place_tile_cell_capture_checks(void) {
	int color;
	for (color = 0; color <= 255; color++) {
		capture_case(color + 1, ZOO_E_EMPTY, (uint8_t) color, ZOO_E_DOOR, 0);
		if (output[color * OOP_PLACE_TILE_CELL_STRIDE + 1] != 2) return color + 1;
	}
	capture_case(257, ZOO_E_EMPTY, 0x2A, ZOO_E_DOOR, 7);
	capture_case(258, ZOO_E_EMPTY, 0x2A, ZOO_E_SOLID, 0);
	capture_case(259, ZOO_E_DOOR, 0, ZOO_E_DOOR, 0);
	capture_case(260, ZOO_E_DOOR, 0x2A, ZOO_E_DOOR, 0);
	capture_case(261, ZOO_E_PLAYER, 0x2A, ZOO_E_DOOR, 0);
	if (output[256 * OOP_PLACE_TILE_CELL_STRIDE + 1] != 2) return 257;
	if (output[257 * OOP_PLACE_TILE_CELL_STRIDE + 1] != 2) return 258;
	if (output[258 * OOP_PLACE_TILE_CELL_STRIDE + 1] != 1) return 259;
	if (output[259 * OOP_PLACE_TILE_CELL_STRIDE + 1] != 1) return 260;
	if (output[260 * OOP_PLACE_TILE_CELL_STRIDE + 1] != 0) return 261;
	return 0;
}

uint32_t oop_place_tile_cell_output_ptr(void) {
	return (uint32_t) (uintptr_t) output;
}
