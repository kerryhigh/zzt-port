#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include "zoo_internal.h"
#include "zoo_random.h"

#include "../../third_party/libzoo/src/libzoo/zoo_game_io.c"
#include "../../third_party/libzoo/src/libzoo/zoo_game.c"
#include "../../third_party/libzoo/src/libzoo/zoo_elements.c"
#include "../../third_party/libzoo/src/libzoo/zoo_oop.c"
#include "../../third_party/libzoo/src/libzoo/zoo_sound.c"

/* The freestanding WASM harness supplies only the C library routines needed
   by these production translation units. */
void *memset(void *destination, int value, size_t count) {
	uint8_t *bytes = (uint8_t *) destination;
	size_t i;
	for (i = 0; i < count; i++) bytes[i] = (uint8_t) value;
	return destination;
}

void *memcpy(void *destination, const void *source, size_t count) {
	uint8_t *dst = (uint8_t *) destination;
	const uint8_t *src = (const uint8_t *) source;
	size_t i;
	for (i = 0; i < count; i++) dst[i] = src[i];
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

char *strstr(const char *text, const char *pattern) {
	size_t pattern_length = strlen(pattern);
	if (pattern_length == 0) return (char *) text;
	while (*text != '\0') {
		if (strncmp(text, pattern, pattern_length) == 0) return (char *) text;
		text++;
	}
	return NULL;
}

#define OOP_ERROR_CASE_COUNT 9
#define OOP_ERROR_ROW_SIZE (16 + ZOO_LEN_MESSAGE)
#define OOP_DIRECTION_CASE_COUNT 28
#define OOP_DIRECTION_ROW_SIZE 15

static zoo_state test_state;
static zoo_video_driver test_video;
static int32_t oop_error_outputs[OOP_ERROR_CASE_COUNT * OOP_ERROR_ROW_SIZE];
static int16_t oop_direction_outputs[OOP_DIRECTION_CASE_COUNT * OOP_DIRECTION_ROW_SIZE];

static int16_t production_direction_random(zoo_state *state, int16_t max) {
	return zoo_random_next(&state->random_seed, max);
}

static void reset_oop_direction_case(const char *source, uint32_t seed,
	int16_t step_x, int16_t step_y, int16_t player_x, int16_t player_y,
	int16_t energizer_ticks) {
	memset(&test_state, 0, sizeof(test_state));
	test_state.func_random = production_direction_random;
	test_state.random_seed = seed;
	test_state.world.info.health = 10;
	test_state.world.info.energizer_ticks = energizer_ticks;
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = player_x;
	test_state.board.stats[0].y = player_y;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 1;
	test_state.board.stats[1].p2 = 0;
	test_state.board.stats[1].step_x = step_x;
	test_state.board.stats[1].step_y = step_y;
	test_state.board.stats[1].under.element = ZOO_E_EMPTY;
	test_state.board.stats[1].under.color = 0x70;
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) strlen(source);
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x0F;
}

static void capture_oop_direction_case(int case_id, int16_t position) {
	int16_t *out = &oop_direction_outputs[case_id * OOP_DIRECTION_ROW_SIZE];
	const zoo_stat *stat = &test_state.board.stats[1];
	out[0] = case_id + 1;
	out[1] = position;
	out[2] = stat->data_pos;
	out[3] = stat->step_x;
	out[4] = stat->step_y;
	out[5] = stat->cycle;
	out[6] = stat->p2;
	out[7] = stat->x;
	out[8] = stat->y;
	out[9] = (int16_t) (test_state.random_seed & 0xFFFFU);
	out[10] = (int16_t) ((test_state.random_seed >> 16) & 0xFFFFU);
	out[11] = test_state.world.info.energizer_ticks;
	out[12] = test_state.board.stats[0].x;
	out[13] = test_state.board.stats[0].y;
	out[14] = stat->data_len;
}

uint32_t oop_direction_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_direction_outputs;
}

int32_t run_oop_direction_alias_checks(void) {
	static const char *sources[OOP_DIRECTION_CASE_COUNT] = {
		"#WALK N\r", "#WALK NORTH\r", "#WALK S\r", "#WALK SOUTH\r",
		"#WALK E\r", "#WALK EAST\r", "#WALK W\r", "#WALK WEST\r",
		"#WALK I\r", "#WALK IDLE\r", "#WALK FLOW\r",
		"#WALK SEEK\r", "#WALK SEEK\r", "#WALK SEEK\r",
		"#WALK RND\r", "#WALK RND\r",
		"#WALK RNDNS\r", "#WALK RNDNS\r",
		"#WALK RNDNE\r", "#WALK RNDNE\r",
		"#WALK CW EAST\r", "#WALK CCW EAST\r",
		"#WALK RNDP EAST\r", "#WALK RNDP EAST\r",
		"#WALK OPP EAST\r", "#WALK CW OPP SOUTH\r",
		"#WALK RNDP CW EAST\r", "#WALK CCW NORTH\r"
	};
	static const uint32_t seeds[OOP_DIRECTION_CASE_COUNT] = {
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0,
		0, 2, 0, 2, 0, 2, 0, 0, 0, 2, 0, 0, 0, 0
	};
	static const int16_t step_x[OOP_DIRECTION_CASE_COUNT] = {
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	};
	static const int16_t step_y[OOP_DIRECTION_CASE_COUNT] = {
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0,
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	};
	static const int16_t energizer[OOP_DIRECTION_CASE_COUNT] = {
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
		0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	};
	int case_id;
	for (case_id = 0; case_id < OOP_DIRECTION_CASE_COUNT; case_id++) {
		int16_t position = 0;
		reset_oop_direction_case(sources[case_id], seeds[case_id], step_x[case_id],
			step_y[case_id], 5, 7, energizer[case_id]);
		zoo_oop_execute(&test_state, 1, &position, "Direction alias probe");
		capture_oop_direction_case(case_id, position);
	}
	return 0;
}

static int32_t run_oop_error_case(int case_id, const char *source) {
	int16_t position = 0;
	int32_t *out = &oop_error_outputs[case_id * OOP_ERROR_ROW_SIZE];
	int i;
	size_t source_len = strlen(source);
	if (source_len > INT16_MAX) return 1;
	memset(&test_state, 0, sizeof(test_state));
	test_state.d_video = &test_video;
	test_state.tick_duration = 0;
	test_state.board.stat_count = 1;
	test_state.board.stats[0].x = 5;
	test_state.board.stats[0].y = 5;
	test_state.board.stats[1].x = 10;
	test_state.board.stats[1].y = 10;
	test_state.board.stats[1].cycle = 0;
	test_state.board.stats[1].data = (char *) source;
	test_state.board.stats[1].data_len = (int16_t) source_len;
	test_state.board.tiles[10][10].element = ZOO_E_OBJECT;
	test_state.board.tiles[10][10].color = 0x0F;
	zoo_sound_state_init(&test_state.sound);
	test_state.sound.enabled = true;
	zoo_oop_execute(&test_state, 1, &position, "OOP error probe");
	*out++ = case_id + 1;
	*out++ = position;
	*out++ = test_state.board.stats[1].data_pos;
	*out++ = test_state.board.stats[1].cycle;
	*out++ = test_state.board.stat_count;
	*out++ = test_state.board.stats[test_state.board.stat_count].x;
	*out++ = test_state.board.stats[test_state.board.stat_count].y;
	*out++ = test_state.board.stats[test_state.board.stat_count].cycle;
	*out++ = test_state.board.stats[test_state.board.stat_count].p1;
	*out++ = test_state.board.stats[test_state.board.stat_count].p2;
	*out++ = test_state.board.stats[test_state.board.stat_count].p3;
	*out++ = test_state.sound.current_priority;
	*out++ = test_state.sound.buffer_len;
	*out++ = test_state.sound.buffer_len > 0 ? test_state.sound.buffer[0] : 0;
	*out++ = test_state.sound.buffer_len > 1 ? test_state.sound.buffer[1] : 0;
	*out++ = test_state.board.info.io_message_length;
	for (i = 0; i < ZOO_LEN_MESSAGE; i++) {
		*out++ = i < test_state.board.info.io_message_length
			? (uint8_t) test_state.board.info.io_message_data[i] : -1;
	}
	return 0;
}

int32_t run_oop_error_checks(void) {
	static const char *sources[OOP_ERROR_CASE_COUNT] = {
		"#GO BOGUS\r",
		"#IF ANY BOGUS\r",
		"/BOGUS\r",
		"#BECOME BOGUS\r",
		"#PUT IDLE\r",
		"#PUT EAST BOGUS\r",
		"#CHANGE BOGUS BRICK\r",
		"#CHANGE BRICK BOGUS\r",
		"#NONEXISTENT\r"
	};
	int i;
	int32_t result;
	for (i = 0; i < OOP_ERROR_CASE_COUNT; i++) {
		result = run_oop_error_case(i, sources[i]);
		if (result != 0) return (i + 1) * 10 + result;
	}
	return 0;
}

uint32_t oop_error_output_ptr(void) {
	return (uint32_t) (uintptr_t) oop_error_outputs;
}
