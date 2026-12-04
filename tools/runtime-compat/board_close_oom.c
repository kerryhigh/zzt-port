#include <stddef.h>
#include <stdint.h>

#include "zoo.h"
#include "zoo_internal.h"

static int32_t result_fields[9];
static int fail_next_malloc;
static size_t last_malloc_size;
static int free_count;
static unsigned char fallback_allocation[65536];

void *malloc(size_t size) {
	last_malloc_size = size;
	if (fail_next_malloc) {
		fail_next_malloc = 0;
		return NULL;
	}
	return fallback_allocation;
}

void *realloc(void *pointer, size_t size) {
	(void) pointer;
	return malloc(size);
}

void free(void *pointer) {
	(void) pointer;
	free_count++;
}

void *memcpy(void *destination, const void *source, size_t count) {
	unsigned char *to = (unsigned char *) destination;
	const unsigned char *from = (const unsigned char *) source;
	for (size_t i = 0; i < count; i++) to[i] = from[i];
	return destination;
}

void *memset(void *destination, int value, size_t count) {
	unsigned char *to = (unsigned char *) destination;
	for (size_t i = 0; i < count; i++) to[i] = (unsigned char) value;
	return destination;
}

int memcmp(const void *left, const void *right, size_t count) {
	const unsigned char *a = (const unsigned char *) left;
	const unsigned char *b = (const unsigned char *) right;
	for (size_t i = 0; i < count; i++) {
		if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
	}
	return 0;
}

size_t strnlen(const char *text, size_t max_length) {
	size_t length = 0;
	while (length < max_length && text[length] != '\0') length++;
	return length;
}

void zoo_board_data_heap_reset(zoo_board *board) {
	(void) board;
}

char *zoo_board_data_heap_alloc(zoo_board *board, uint32_t size, uint32_t *offset) {
	(void) board;
	(void) size;
	(void) offset;
	return NULL;
}

void zoo_stat_clear(zoo_stat *stat) {
	(void) stat;
}

void zoo_stat_free(zoo_stat *stat) {
	(void) stat;
}

uint32_t board_close_oom_results_ptr(void) {
	return (uint32_t) (uintptr_t) result_fields;
}

int32_t run_board_close_oom_checks(void) {
	zoo_state state;
	uint8_t save_bytes[1024];
	memset(&state, 0, sizeof(state));
	for (size_t i = 0; i < sizeof(save_bytes); i++) save_bytes[i] = 0xA5;
	state.world.info.current_board = 1;
	state.world.board_data[1] = (void *) fallback_allocation;
	state.world.board_len[1] = 123;
	state.board.info.max_shots = 255;
	fail_next_malloc = 1;
	free_count = 0;

	zoo_io_handle output = zoo_io_open_file_mem(save_bytes, sizeof(save_bytes), MODE_WRITE);
	int result = zoo_world_save(&state, &output);
	result_fields[0] = result;
	result_fields[1] = state.world.board_data[1] != NULL;
	result_fields[2] = state.world.board_len[1];
	result_fields[3] = (int32_t) last_malloc_size;
	result_fields[4] = free_count;
	result_fields[5] = state.world.info.current_board;
	result_fields[6] = (int32_t) output.func_tell(&output);
	result_fields[7] = save_bytes[0];
	result_fields[8] = save_bytes[sizeof(save_bytes) - 1];

	return result == ZOO_ERROR_NOMEM
			&& state.world.board_data[1] == NULL
			&& state.world.board_len[1] == 123
			&& last_malloc_size > 123
			&& free_count == 1
			&& state.world.info.current_board == 1
			&& output.func_tell(&output) == 0
			&& save_bytes[0] == 0xA5
			&& save_bytes[sizeof(save_bytes) - 1] == 0xA5 ? 0 : 1;
}
