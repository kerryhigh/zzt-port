#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include "../../third_party/libzoo/src/libzoo/zoo_sound.c"
#include "../../third_party/libzoo/src/libzoo/zoo_random.h"

static zoo_sound_driver sound_driver;
static zoo_sound_state sound_state;
static int32_t recorded_pause_on_error_sound_state[263];
static int32_t recorded_sound_tick_state[10 * 5];
static uint8_t recorded_sound_tick_count;
static uint16_t recorded_pitch_freqs[72];
static uint16_t recorded_pitch_count;
static int32_t recorded_drum_dispatch[4 * 15];
static int32_t recorded_drum_rng[50 * 2 + 2];
static int recorded_drum_capture_index = -1;
#define SOUND_QUEUE_CASE_COUNT 12
#define SOUND_QUEUE_STATE_STRIDE 263
static int32_t recorded_sound_queue_state[SOUND_QUEUE_CASE_COUNT * SOUND_QUEUE_STATE_STRIDE];
#define SOUND_CLEAR_QUEUE_CASE_COUNT 4
#define SOUND_CLEAR_QUEUE_STATE_STRIDE 263
static int32_t recorded_sound_clear_queue_state[SOUND_CLEAR_QUEUE_CASE_COUNT * SOUND_CLEAR_QUEUE_STATE_STRIDE];

void *memset(void *dest, int value, size_t count) {
	uint8_t *bytes = (uint8_t *) dest;
	size_t i;
	for (i = 0; i < count; i++) bytes[i] = (uint8_t) value;
	return dest;
}

void *memcpy(void *dest, const void *src, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	const uint8_t *s = (const uint8_t *) src;
	size_t i;
	for (i = 0; i < count; i++) d[i] = s[i];
	return dest;
}

void *memmove(void *dest, const void *src, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	const uint8_t *s = (const uint8_t *) src;
	if ((uintptr_t) d < (uintptr_t) s) {
		size_t i;
		for (i = 0; i < count; i++) d[i] = s[i];
	} else if ((uintptr_t) d > (uintptr_t) s) {
		while (count > 0) {
			count--;
			d[count] = s[count];
		}
	}
	return dest;
}

static void test_play_freqs(zoo_sound_driver *driver, const uint16_t *freqs,
		uint16_t len, bool clear) {
	(void) driver;
	if (clear && freqs != NULL && recorded_drum_capture_index >= 0) {
		int32_t *out = &recorded_drum_dispatch[recorded_drum_capture_index * 15];
		uint16_t i;
		if (len > 14) len = 14;
		*out++ = len;
		for (i = 0; i < 14; i++) *out++ = i < len ? freqs[i] : -1;
	}
	if (!clear && freqs != NULL) {
		uint16_t i;
		for (i = 0; i < len && recorded_pitch_count < 72; i++) {
			recorded_pitch_freqs[recorded_pitch_count++] = freqs[i];
		}
	}
}

static void reset_sound(const uint8_t *pattern, int16_t len) {
	recorded_pitch_count = 0;
	zoo_sound_state_init(&sound_state);
	sound_driver.func_play_freqs = test_play_freqs;
	sound_state.d_sound = &sound_driver;
	zoo_sound_queue(&sound_state, 1, pattern, len);
}

static void record_sound_tick_state(void) {
	int32_t *out;
	if (recorded_sound_tick_count >= 10) return;
	out = &recorded_sound_tick_state[recorded_sound_tick_count * 5];
	*out++ = (int32_t) sound_state.buffer_pos;
	*out++ = (int32_t) sound_state.duration_counter;
	*out++ = sound_state.is_playing ? 1 : 0;
	*out++ = (int32_t) sound_state.buffer_len;
	*out = sound_state.buffer_len > 0
		? (int32_t) sound_state.buffer[sound_state.buffer_len - 1]
		: -1;
	recorded_sound_tick_count++;
}

int run_sound_tick_checks(void) {
	static const uint8_t one_byte[] = {0};
	static const uint8_t odd_pattern[] = {0, 1, 64};
	static const uint8_t even_pattern[] = {0, 1};
	static const uint8_t zero_duration_pattern[] = {0, 0, 64, 1};
	uint8_t parsed_pattern[255];
	char parse_input[128];
	int16_t parsed_len;
	int i;
	recorded_sound_tick_count = 0;

	reset_sound(one_byte, sizeof(one_byte));
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (sound_state.is_playing || sound_state.buffer_pos != 0
			|| sound_state.duration_counter != 0) return 1;

	reset_sound(odd_pattern, sizeof(odd_pattern));
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 1) return 2;
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 0) return 3;

	reset_sound(even_pattern, sizeof(even_pattern));
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 1) return 4;
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 0) return 5;

	reset_sound(zero_duration_pattern, sizeof(zero_duration_pattern));
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 0) return 6;
	for (i = 0; i < 255; i++) zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 2
			|| sound_state.duration_counter != 1) return 7;
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 4
			|| sound_state.duration_counter != 1) return 8;

	for (i = 0; i < 128; i++) parse_input[i] = 'C';
	parsed_len = zoo_sound_parse_n(parse_input, 128, parsed_pattern,
		(int16_t) sizeof(parsed_pattern));
	if (parsed_len != 255 || parsed_pattern[254] != 48) return 9;
	zoo_sound_state_init(&sound_state);
	sound_driver.func_play_freqs = test_play_freqs;
	sound_state.d_sound = &sound_driver;
	zoo_sound_queue(&sound_state, 1, parsed_pattern, parsed_len);
	for (i = 0; i < 127; i++) zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (!sound_state.is_playing || sound_state.buffer_pos != 254
			|| sound_state.duration_counter != 1 || sound_state.buffer_len != 255) return 10;
	zoo_sound_tick(&sound_state);
	record_sound_tick_state();
	if (sound_state.is_playing || sound_state.buffer_pos != 254
			|| sound_state.duration_counter != 0 || sound_state.buffer_len != 255) return 11;
	if (recorded_sound_tick_count != 10) return 12;

	return 0;
}

uint32_t sound_tick_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_sound_tick_state;
}

int run_pause_on_error_sound_capture_checks(void) {
	static const char input[] = "s004x114x9";
	uint8_t parsed_pattern[255];
	int16_t parsed_len;
	int i;
	int32_t *out = recorded_pause_on_error_sound_state;

	parsed_len = zoo_sound_parse_n(input, (int16_t) (sizeof(input) - 1),
		parsed_pattern, (int16_t) sizeof(parsed_pattern));
	if (parsed_len < 0 || parsed_len > 255) return 1;
	zoo_sound_state_init(&sound_state);
	zoo_sound_queue(&sound_state, 1, parsed_pattern, parsed_len);
	*out++ = sound_state.enabled ? 1 : 0;
	*out++ = sound_state.block_queueing ? 1 : 0;
	*out++ = sound_state.current_priority;
	*out++ = sound_state.is_playing ? 1 : 0;
	*out++ = (int32_t) sound_state.buffer_pos + 1;
	*out++ = sound_state.duration_multiplier;
	*out++ = sound_state.duration_counter;
	*out++ = sound_state.buffer_len;
	for (i = 0; i < 255; i++) {
		*out++ = i < sound_state.buffer_len ? sound_state.buffer[i] : 0;
	}
	return 0;
}

uint32_t pause_on_error_sound_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_pause_on_error_sound_state;
}

int run_sound_pitch_table_checks(void) {
	uint8_t pattern[72 * 2];
	uint16_t note_index = 0;
	uint8_t octave, note;

	for (octave = 1; octave <= 6; octave++) {
		for (note = 0; note < 12; note++) {
			pattern[note_index * 2] = (uint8_t) (octave * 16 + note);
			pattern[note_index * 2 + 1] = 1;
			note_index++;
		}
	}
	if (note_index != 72) return 1;

	reset_sound(pattern, (int16_t) sizeof(pattern));
	for (note_index = 0; note_index < 72; note_index++) {
		zoo_sound_tick(&sound_state);
	}
	if (recorded_pitch_count != 72) return 2;
	if (recorded_pitch_freqs[0] != 64 || recorded_pitch_freqs[11] != 120
			|| recorded_pitch_freqs[12] != 128 || recorded_pitch_freqs[71] != 3866) return 3;
	return 0;
}

uint32_t sound_pitch_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_pitch_freqs;
}

int run_sound_drum_table_checks(void) {
	static const uint8_t drum_indices[4] = {4, 5, 8, 9};
	uint8_t pattern[2];
	uint32_t seed = 0;
	int32_t *out = recorded_drum_rng;
	int32_t case_index;
	int32_t i;
	int16_t range;

	for (i = 0; i < 14; i++) {
		range = 5000;
		*out++ = range;
		*out++ = zoo_random_next(&seed, range);
	}
	for (i = 0; i < 8; i++) {
		range = 1600;
		*out++ = range;
		*out++ = zoo_random_next(&seed, range);
	}
	for (i = 1; i <= 14; i++) {
		range = (int16_t) (i * 40);
		*out++ = range;
		*out++ = zoo_random_next(&seed, range);
	}
	for (i = 0; i < 14; i++) {
		range = 440;
		*out++ = range;
		*out++ = zoo_random_next(&seed, range);
	}
	*out++ = (int32_t) (seed & 0xFFFFu);
	*out++ = (int32_t) (seed >> 16);
	if (out != recorded_drum_rng + (50 * 2 + 2)) return 1;

	for (case_index = 0; case_index < 4; case_index++) {
		pattern[0] = (uint8_t) (240 + drum_indices[case_index]);
		pattern[1] = 1;
		reset_sound(pattern, sizeof(pattern));
		recorded_drum_capture_index = case_index;
		zoo_sound_tick(&sound_state);
		recorded_drum_capture_index = -1;
		if (recorded_drum_dispatch[case_index * 15] != 14) return 2 + case_index;
	}
	return 0;
}

uint32_t sound_drum_dispatch_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_drum_dispatch;
}

uint32_t sound_drum_rng_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_drum_rng;
}

static void record_sound_queue_state(int case_index) {
	int32_t *out = &recorded_sound_queue_state[case_index * SOUND_QUEUE_STATE_STRIDE];
	int i;
	*out++ = sound_state.enabled ? 1 : 0;
	*out++ = sound_state.block_queueing ? 1 : 0;
	*out++ = sound_state.current_priority;
	*out++ = sound_state.is_playing ? 1 : 0;
	*out++ = sound_state.buffer_pos + 1;
	*out++ = sound_state.duration_multiplier;
	*out++ = sound_state.duration_counter;
	*out++ = sound_state.buffer_len;
	for (i = 0; i < 255; i++) {
		*out++ = i < sound_state.buffer_len ? sound_state.buffer[i] : 0;
	}
}

static void run_sound_queue_case(int case_index, int enabled, int blocked, int playing,
		int16_t current_priority, int16_t buffer_pos_pascal, uint8_t duration_multiplier,
		uint8_t duration_counter,
		const uint8_t *existing, int16_t existing_len, int16_t queue_priority,
		const uint8_t *pattern, int16_t pattern_len) {
	zoo_sound_state_init(&sound_state);
	sound_state.enabled = enabled != 0;
	sound_state.block_queueing = blocked != 0;
	sound_state.is_playing = playing != 0;
	sound_state.current_priority = current_priority;
	sound_state.buffer_pos = (int16_t) (buffer_pos_pascal - 1);
	sound_state.duration_multiplier = duration_multiplier;
	sound_state.duration_counter = duration_counter;
	sound_state.buffer_len = existing_len;
	if (existing_len > 0) memcpy(sound_state.buffer, existing, (size_t) existing_len);
	zoo_sound_queue(&sound_state, queue_priority, pattern, pattern_len);
	record_sound_queue_state(case_index);
}

int run_sound_queue_checks(void) {
	static const uint8_t short_existing[] = {'A', 'B', 'C', 'D', 'E'};
	static const uint8_t short_pattern[] = {16, 1};
	static const uint8_t xy_pattern[] = {'X', 'Y'};
	static const uint8_t z_pattern[] = {'Z'};
	static const uint8_t empty_pattern[] = {0};
	static const uint8_t blocked_existing[] = {'o', 'l', 'd'};
	static const uint8_t alpha_existing[] = {'a', 'b', 'c'};
	static const uint8_t upper_pattern[] = {'N', 'E', 'W'};
	uint8_t long_existing[255];
	int i;
	for (i = 0; i < 255; i++) long_existing[i] = (uint8_t) ((i % 251) + 1);

	run_sound_queue_case(0, 1, 1, 0, 8, 2, 4, 7, blocked_existing, sizeof(blocked_existing), 10,
		short_pattern, sizeof(short_pattern));
	run_sound_queue_case(1, 1, 0, 0, 5, 2, 3, 37, blocked_existing, sizeof(blocked_existing), -1,
		short_pattern, sizeof(short_pattern));
	run_sound_queue_case(2, 1, 0, 1, 3, 2, 2, 9, alpha_existing, sizeof(alpha_existing), 3,
		upper_pattern, sizeof(upper_pattern));
	run_sound_queue_case(3, 1, 0, 1, 3, 2, 2, 9, alpha_existing, sizeof(alpha_existing), 4,
		upper_pattern, sizeof(upper_pattern));
	run_sound_queue_case(4, 1, 0, 1, 3, 2, 2, 9, alpha_existing, sizeof(alpha_existing), 2,
		upper_pattern, sizeof(upper_pattern));
	run_sound_queue_case(5, 1, 0, 1, -1, 3, 5, 37, short_existing, sizeof(short_existing), -1,
		xy_pattern, sizeof(xy_pattern));
	run_sound_queue_case(6, 1, 0, 1, -1, 3, 6, 38, long_existing, sizeof(long_existing), -1,
		z_pattern, sizeof(z_pattern));
	run_sound_queue_case(7, 1, 0, 1, -1, 2, 7, 39, long_existing, sizeof(long_existing), -1,
		z_pattern, sizeof(z_pattern));
	run_sound_queue_case(8, 1, 0, 1, -5, 2, 8, 22, alpha_existing, sizeof(alpha_existing), -2,
		z_pattern, sizeof(z_pattern));
	run_sound_queue_case(9, 1, 0, 1, 10, 1, 9, 2, alpha_existing, sizeof(alpha_existing), -1,
		z_pattern, sizeof(z_pattern));
	run_sound_queue_case(10, 1, 0, 0, 5, 1, 10, 41, blocked_existing, sizeof(blocked_existing), -2,
		short_pattern, sizeof(short_pattern));
	run_sound_queue_case(11, 0, 0, 1, -1, 2, 11, 17, alpha_existing, sizeof(alpha_existing), -1,
		empty_pattern, 0);
	return 0;
}

uint32_t sound_queue_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_sound_queue_state;
}

static void record_sound_clear_queue_state(int case_index) {
	int32_t *out = &recorded_sound_clear_queue_state[case_index * SOUND_CLEAR_QUEUE_STATE_STRIDE];
	int i;
	*out++ = sound_state.enabled ? 1 : 0;
	*out++ = sound_state.block_queueing ? 1 : 0;
	*out++ = sound_state.current_priority;
	*out++ = sound_state.is_playing ? 1 : 0;
	*out++ = sound_state.buffer_pos + 1;
	*out++ = sound_state.duration_multiplier;
	*out++ = sound_state.duration_counter;
	*out++ = sound_state.buffer_len;
	for (i = 0; i < 255; i++) {
		*out++ = i < sound_state.buffer_len ? sound_state.buffer[i] : 0;
	}
}

static void run_sound_clear_queue_case(int case_index, int enabled, int blocked, int playing,
		int16_t current_priority, int16_t buffer_pos_pascal, uint8_t duration_multiplier,
		uint8_t duration_counter, const uint8_t *existing, int16_t existing_len) {
	zoo_sound_state_init(&sound_state);
	sound_driver.func_play_freqs = test_play_freqs;
	sound_state.d_sound = &sound_driver;
	sound_state.enabled = enabled != 0;
	sound_state.block_queueing = blocked != 0;
	sound_state.is_playing = playing != 0;
	sound_state.current_priority = current_priority;
	sound_state.buffer_pos = (int16_t) (buffer_pos_pascal - 1);
	sound_state.duration_multiplier = duration_multiplier;
	sound_state.duration_counter = duration_counter;
	sound_state.buffer_len = existing_len;
	if (existing_len > 0) memcpy(sound_state.buffer, existing, (size_t) existing_len);
	zoo_sound_clear_queue(&sound_state);
	record_sound_clear_queue_state(case_index);
}

int run_sound_clear_queue_checks(void) {
	static const uint8_t active[] = {'A', 'B', 'C', 'D', 'E'};
	static const uint8_t short_buffer[] = {'X', 'Y', 'Z'};
	static const uint8_t stale_cursor[] = {'A', 'B', 'C'};

	run_sound_clear_queue_case(0, 1, 0, 1, 6, 3, 7, 19, active, sizeof(active));
	run_sound_clear_queue_case(1, 0, 1, 1, -1, 5, 255, 0, short_buffer, sizeof(short_buffer));
	run_sound_clear_queue_case(2, 1, 0, 0, -7, 254, 255, 200, NULL, 0);
	run_sound_clear_queue_case(3, 1, 1, 0, 10, 32767, 33, 128, stale_cursor, sizeof(stale_cursor));
	return 0;
}

uint32_t sound_clear_queue_state_output_ptr(void) {
	return (uint32_t) (uintptr_t) recorded_sound_clear_queue_state;
}
