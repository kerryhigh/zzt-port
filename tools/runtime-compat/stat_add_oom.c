#include <stddef.h>
#include <stdint.h>

#include "zoo.h"
#include "zoo_internal.h"

static zoo_state test_state;
static int32_t results[21];
static int malloc_calls;
static int board_heap_alloc_calls;
static size_t malloc_sizes[2];
static char source_data[255];

void *malloc(size_t size) {
	if (malloc_calls < 2) malloc_sizes[malloc_calls] = size;
	malloc_calls++;
	return NULL;
}

void free(void *pointer) {
	(void) pointer;
}

void *memcpy(void *destination, const void *source, size_t count) {
	unsigned char *to = (unsigned char *) destination;
	const unsigned char *from = (const unsigned char *) source;
	for (size_t i = 0; i < count; i++) to[i] = from[i];
	return destination;
}

void *memset(void *destination, int value, size_t count) {
	unsigned char *bytes = (unsigned char *) destination;
	for (size_t i = 0; i < count; i++) bytes[i] = (unsigned char) value;
	return destination;
}

char *zoo_board_data_heap_alloc(zoo_board *board, uint32_t size, uint32_t *offset) {
	(void) board;
	(void) size;
	(void) offset;
	board_heap_alloc_calls++;
	return NULL;
}

void zoo_board_data_heap_release(zoo_board *board, char *data, uint32_t reuse_order) {
	(void) board;
	(void) data;
	(void) reuse_order;
}

void zoo_stat_free(zoo_stat *stat) {
	(void) stat;
}

void zoo_board_draw_tile(zoo_state *state, int16_t x, int16_t y) {
	(void) state;
	(void) x;
	(void) y;
}

const zoo_element_def zoo_element_defs[ZOO_MAX_ELEMENT + 1] = {
	[ZOO_E_EMPTY] = {.placeable_on_top = false},
};

#include "zoo_stat_add_production.inc"

uint32_t stat_add_oom_results_ptr(void) {
	return (uint32_t) (uintptr_t) results;
}

int32_t run_stat_add_oom_checks(void) {
	zoo_stat template_stat;
	memset(&test_state, 0, sizeof(test_state));
	memset(&template_stat, 0, sizeof(template_stat));
	for (size_t i = 0; i < sizeof(source_data); i++) source_data[i] = 'S';
	template_stat.data = source_data;
	template_stat.data_len = (int16_t) sizeof(source_data);
	template_stat.data_pos = 19;
	test_state.board.tiles[20][10].element = ZOO_E_EMPTY;
	test_state.board.tiles[20][10].color = 0x35;
	malloc_calls = 0;
	board_heap_alloc_calls = 0;
	malloc_sizes[0] = 0;
	malloc_sizes[1] = 0;

	zoo_stat_add(&test_state, 20, 10, ZOO_E_OBJECT, 0x2C, 1, &template_stat);
	test_state.board.tiles[21][10].element = ZOO_E_EMPTY;
	test_state.board.tiles[21][10].color = 0x35;
	zoo_stat_add(&test_state, 21, 10, ZOO_E_OBJECT, 0x2C, 1, &template_stat);

	results[0] = test_state.board.stat_count;
	results[1] = test_state.board.stats[1].data == NULL;
	results[2] = test_state.board.stats[1].data_len;
	results[3] = test_state.terminal_error;
	results[4] = test_state.board.tiles[20][10].element;
	results[5] = test_state.board.tiles[20][10].color;
	results[6] = test_state.board.stats[1].x;
	results[7] = test_state.board.stats[1].y;
	results[8] = test_state.board.stats[1].cycle;
	results[9] = test_state.board.stats[1].under.element;
	results[10] = test_state.board.stats[1].under.color;
	results[11] = test_state.board.stats[1].data_pos;
	results[12] = malloc_calls;
	results[13] = (int32_t) malloc_sizes[0];
	results[14] = board_heap_alloc_calls;
	results[15] = (int32_t) malloc_sizes[1];
	results[16] = test_state.board.stat_count;
	results[17] = test_state.board.tiles[21][10].element;
	results[18] = test_state.board.tiles[21][10].color;
	results[19] = malloc_calls;
	results[20] = board_heap_alloc_calls;
	return 0;
}
