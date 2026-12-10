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

static zoo_state test_state;
static zoo_video_driver test_video;
static int16_t output[OOP_PLACE_TILE_CELL_CASES * OOP_PLACE_TILE_CELL_STRIDE];
static int capture_enabled;
static int current_case;
static int event_count;
static int event_overflow;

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
