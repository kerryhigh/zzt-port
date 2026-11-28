#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "../../third_party/libzoo/src/libzoo/zoo.c"

static zoo_state clock_state;
static int16_t clock_output[14];
static int16_t handoff_output[12];

static void capture_clock_case(int row, zoo_time_ms now_ms,
	int16_t initial_counter, int16_t duration) {
	int16_t counter = initial_counter;
	clock_state.time_elapsed = now_ms;
	clock_output[row * 2] = (int16_t) zoo_has_hsecs_elapsed(&clock_state, &counter, duration);
	clock_output[row * 2 + 1] = counter;
}

int run_game_clock_checks(void) {
	capture_clock_case(0, 59990, 5990, 10);
	capture_clock_case(1, 59990, 5990, 9);
	capture_clock_case(2, 10, 5999, 2);
	capture_clock_case(3, 50, 1, 5);
	capture_clock_case(4, 60, 1, 5);
	capture_clock_case(5, 10, 1, 0);
	capture_clock_case(6, 900, 100, 25);
	return 0;
}

static void capture_handoff_case(int row, zoo_time_ms now_ms,
	int16_t initial_counter, int16_t duration) {
	int16_t counter = initial_counter;
	clock_state.time_elapsed = now_ms;
	handoff_output[row * 2] = (int16_t) zoo_has_hsecs_elapsed(&clock_state, &counter, duration);
	handoff_output[row * 2 + 1] = counter;
}

int run_sound_handoff_checks(void) {
	/* Pascal's BIOS/PIT probe chooses the clock source. The shared engine uses
	   one logical centisecond clock, so compare each selected source's elapsed
	   result at the same normalized logical time. */
	capture_handoff_case(0, 6000, 594, 6);
	capture_handoff_case(1, 6060, 600, 6);
	capture_handoff_case(2, 18000, 1794, 6);
	capture_handoff_case(3, 12600, 1253, 7);
	capture_handoff_case(4, 12600, 1259, 2);
	capture_handoff_case(5, 20000, 1995, 5);
	return 0;
}

uint32_t game_clock_output_ptr(void) {
	return (uint32_t) (uintptr_t) clock_output;
}

uint32_t sound_handoff_output_ptr(void) {
	return (uint32_t) (uintptr_t) handoff_output;
}
