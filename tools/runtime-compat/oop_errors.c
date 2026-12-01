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

static zoo_state test_state;
static zoo_video_driver test_video;
static int32_t oop_error_outputs[OOP_ERROR_CASE_COUNT * OOP_ERROR_ROW_SIZE];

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
