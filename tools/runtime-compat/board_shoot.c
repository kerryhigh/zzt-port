#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include "zoo_internal.h"

static zoo_state state;
static zoo_video_driver video;
static int write_count;
static int sound_count;
static int16_t last_sound_priority;
static uint8_t last_sound[8];
static int16_t last_sound_length;

static void test_sidebar(zoo_state *test_state, uint16_t flags) {
	(void) test_state;
	(void) flags;
}

static void test_video_write(zoo_video_driver *driver, int16_t x, int16_t y,
	uint8_t color, uint8_t character) {
	(void) driver;
	(void) x;
	(void) y;
	(void) color;
	(void) character;
	write_count++;
}

static void test_star_draw(zoo_state *test_state, int16_t x, int16_t y, uint8_t *character) {
	static const uint8_t star_chars[4] = {0xB3, '/', 0xC4, '\\'};
	uint8_t *color = &test_state->board.tiles[x][y].color;
	*character = star_chars[test_state->current_tick & 3];
	*color += 1;
	if (*color > 15) *color = 9;
}

const zoo_element_def zoo_element_defs[ZOO_MAX_ELEMENT + 1] = {
	[ZOO_E_EMPTY] = {.color = 0x70, .walkable = true, .cycle = -1},
	[ZOO_E_PLAYER] = {.color = 0x0F, .destructible = true, .character = 2, .cycle = -1},
	[ZOO_E_STAR] = {.color = 0x0F, .has_draw_func = true, .draw_func = test_star_draw, .cycle = -1},
	[ZOO_E_BULLET] = {.color = 0x0F, .cycle = -1},
	[ZOO_E_WATER] = {.color = 0x17, .placeable_on_top = true, .cycle = -1},
	[ZOO_E_DOOR] = {.color = 0x1F, .cycle = -1},
	[ZOO_E_SOLID] = {.color = 0x0F, .cycle = -1},
	[ZOO_E_BREAKABLE] = {.color = 0x0E, .destructible = true, .cycle = -1},
	[ZOO_E_LION] = {.color = 0x0C, .destructible = true, .cycle = -1}
};

#include "../../third_party/libzoo/src/libzoo/zoo_game.c"
#include "../../third_party/libzoo/src/libzoo/zoo_oop.c"
/* Compile the real queue implementation under an internal name so this harness can record calls. */
#define zoo_sound_queue zoo_sound_queue_actual
#include "../../third_party/libzoo/src/libzoo/zoo_sound.c"
#undef zoo_sound_queue

int strncmp(const char *left, const char *right, size_t count) {
	size_t i;
	for (i = 0; i < count; i++) {
		unsigned char a = (unsigned char) left[i];
		unsigned char b = (unsigned char) right[i];
		if (a != b) return (int) a - (int) b;
		if (a == 0) return 0;
	}
	return 0;
}

int strcmp(const char *left, const char *right) {
	while (*left != '\0' && *left == *right) {
		left++;
		right++;
	}
	return (int) (unsigned char) *left - (int) (unsigned char) *right;
}

void zoo_sound_queue(zoo_sound_state *sound, int16_t priority,
	const uint8_t *data, int16_t len) {
	int16_t i;
	sound_count++;
	if (priority >= last_sound_priority) {
		last_sound_priority = priority;
		last_sound_length = len;
		for (i = 0; i < (int16_t) sizeof(last_sound); i++) {
			last_sound[i] = i < len ? data[i] : 0;
		}
	}
	zoo_sound_queue_actual(sound, priority, data, len);
}

void *memcpy(void *dest, const void *src, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	const uint8_t *s = (const uint8_t *) src;
	size_t i;
	for (i = 0; i < count; i++) d[i] = s[i];
	return dest;
}

void *memset(void *dest, int value, size_t count) {
	uint8_t *d = (uint8_t *) dest;
	size_t i;
	for (i = 0; i < count; i++) d[i] = (uint8_t) value;
	return dest;
}

static void reset_test_state(void) {
	memset(&state, 0, sizeof(state));
	memset(&video, 0, sizeof(video));
	video.func_write = test_video_write;
	state.d_video = &video;
	state.func_draw_sidebar = test_sidebar;
	state.tick_duration = 4;
	state.sound.current_priority = -1;
	state.sound.enabled = true;
	state.board.stat_count = 1;
	state.board.stats[0].x = 30;
	state.board.stats[0].y = 12;
	state.board.stats[1].x = 10;
	state.board.stats[1].y = 10;
	state.board.tiles[30][12].element = ZOO_E_PLAYER;
	state.board.tiles[10][10].element = ZOO_E_OBJECT;
	state.world.info.health = 0;
	write_count = 0;
	sound_count = 0;
	last_sound_priority = -1;
	last_sound_length = 0;
	memset(last_sound, 0, sizeof(last_sound));
}

int32_t run_board_shoot_checks(void) {
	bool result;

	reset_test_state();
	state.board.tiles[11][10].color = 0x2A;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (!result || state.board.stat_count != 2) return 1;
	if (state.board.tiles[11][10].element != ZOO_E_BULLET
		|| state.board.tiles[11][10].color != 0x0F) return 2;
	if (state.board.stats[2].x != 11 || state.board.stats[2].y != 10
		|| state.board.stats[2].p1 != 0 || state.board.stats[2].step_x != 1
		|| state.board.stats[2].step_y != 0 || state.board.stats[2].p2 != 100) return 3;
	if (state.board.stats[2].under.element != ZOO_E_EMPTY
		|| state.board.stats[2].under.color != 0x2A || write_count != 1 || sound_count != 0) return 4;

	reset_test_state();
	state.board.tiles[10][9].element = ZOO_E_WATER;
	state.board.tiles[10][9].color = 0x17;
	result = zoo_board_shoot(&state, ZOO_E_STAR, 10, 10, 0, -1, 1);
	if (!result || state.board.stat_count != 2) return 5;
	if (state.board.tiles[10][9].element != ZOO_E_STAR
		|| state.board.tiles[10][9].color != 9
		|| state.board.stats[2].under.element != ZOO_E_WATER
		|| state.board.stats[2].step_x != 0 || state.board.stats[2].step_y != -1
		|| state.board.stats[2].p1 != 1 || state.board.stats[2].p2 != 100) return 6;

	reset_test_state();
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (result || state.board.stat_count != 1 || sound_count != 0) return 7;
	if (state.board.tiles[11][10].element != ZOO_E_SOLID) return 8;

	reset_test_state();
	state.board.tiles[11][10].element = ZOO_E_BREAKABLE;
	state.board.tiles[11][10].color = 0x2E;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 1);
	if (!result || state.board.stat_count != 1) return 9;
	if (state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x2E || sound_count != 1) return 10;
	if (last_sound_priority != 2 || last_sound_length != 2
		|| last_sound[0] != 0x10 || last_sound[1] != 1) return 11;

	reset_test_state();
	state.board.stats[0].x = 11;
	state.board.stats[0].y = 10;
	state.board.tiles[11][10].element = ZOO_E_PLAYER;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (result || sound_count != 0 || state.board.tiles[11][10].element != ZOO_E_PLAYER) return 12;
	state.world.info.health = 100;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 1);
	if (!result || sound_count != 2 || state.board.tiles[11][10].element != ZOO_E_PLAYER
		|| state.board.tiles[11][10].color != 0x7F || state.world.info.health != 90) return 13;
	if (state.board.stat_count != 2 || state.board.stats[2].x != 0
		|| state.board.stats[2].y != 0 || state.board.stats[2].p2 != 20) return 17;
	if (last_sound_priority != 4 || last_sound_length != 8
		|| last_sound[0] != 0x10 || last_sound[1] != 1
		|| last_sound[2] != 0x20 || last_sound[3] != 1
		|| last_sound[4] != 0x13 || last_sound[5] != 1
		|| last_sound[6] != 0x23 || last_sound[7] != 1) return 18;

	reset_test_state();
	state.board.tiles[11][10].element = ZOO_E_LION;
	state.board.tiles[11][10].color = 0x0C;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (!result || state.board.tiles[11][10].element != ZOO_E_EMPTY
		|| state.board.tiles[11][10].color != 0x0C || sound_count != 1) return 14;
	if (last_sound_priority != 2 || last_sound_length != 2
		|| last_sound[0] != 0x10 || last_sound[1] != 1) return 19;
	reset_test_state();
	state.board.tiles[11][10].element = ZOO_E_DOOR;
	state.board.tiles[11][10].color = 0x2F;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (result || state.board.tiles[11][10].element != ZOO_E_DOOR
		|| state.board.tiles[11][10].color != 0x2F || sound_count != 0) return 15;
	reset_test_state();
	state.world.info.energizer_ticks = 1;
	state.board.tiles[11][10].element = ZOO_E_LION;
	state.board.tiles[11][10].color = 0x0C;
	result = zoo_board_shoot(&state, ZOO_E_BULLET, 10, 10, 1, 0, 0);
	if (result || state.board.tiles[11][10].element != ZOO_E_LION
		|| state.board.tiles[11][10].color != 0x0C || sound_count != 0) return 16;

	return 0;
}

static int16_t oop_throwstar_outputs[3 * 21];
static int16_t oop_throwstar_debug[3 * 3];

int32_t oop_throwstar_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_throwstar_outputs;
}

int32_t oop_throwstar_debug_ptr(void) {
	return (int32_t) (uintptr_t) oop_throwstar_debug;
}

int32_t run_oop_throwstar_checks(void) {
	static char throwstar_source[] = "#THROWSTAR FLOW\r#CYCLE 9\r";
	static const uint8_t target_elements[3] = {
		ZOO_E_EMPTY, ZOO_E_WATER, ZOO_E_SOLID
	};
	int16_t case_id;

	for (case_id = 0; case_id < 3; case_id++) {
		int16_t position = 0;
		int16_t *out;
		zoo_stat *star = NULL;
		int16_t i;

		reset_test_state();
		state.board.stats[1].step_x = -1;
		state.board.stats[1].step_y = 1;
		state.board.stats[1].cycle = 3;
		state.board.stats[1].data = throwstar_source;
		state.board.stats[1].data_len = (int16_t) (sizeof(throwstar_source) - 1);
		state.board.tiles[10][10].color = 0x0F;
		state.board.tiles[9][11].element = target_elements[case_id];
		state.board.tiles[9][11].color = target_elements[case_id] == ZOO_E_WATER
			? 0x17 : target_elements[case_id] == ZOO_E_SOLID ? 0x0F : 0x2A;
		zoo_oop_execute(&state, 1, &position, "THROWSTAR differential");
		if ((case_id < 2 && (state.board.stat_count != 2
			|| state.board.tiles[9][11].element != ZOO_E_STAR))
			|| (case_id == 2 && state.board.stat_count != 1)) return 2 + case_id;
		oop_throwstar_debug[case_id * 3] = position;
		oop_throwstar_debug[case_id * 3 + 1] = state.oop_char;
		oop_throwstar_debug[case_id * 3 + 2] = state.board.stats[1].data_pos;

		if (state.board.stat_count > 1) star = &state.board.stats[2];
		if (sound_count != 0 || last_sound_length != 0) return 1;
		out = &oop_throwstar_outputs[case_id * 21];
		*out++ = case_id + 1;
		*out++ = position;
		*out++ = state.board.stats[1].cycle;
		*out++ = state.board.stat_count;
		*out++ = state.board.tiles[10][10].element;
		*out++ = state.board.tiles[10][10].color;
		*out++ = state.board.tiles[9][11].element;
		*out++ = state.board.tiles[9][11].color;
		*out++ = last_sound_length;
		for (i = 0; i < 12; i++) {
			*out++ = star == NULL ? -1 : 0;
		}
		if (star != NULL) {
			int16_t *star_out = &oop_throwstar_outputs[case_id * 21 + 9];
			star_out[0] = star->x;
			star_out[1] = star->y;
			star_out[2] = star->cycle;
			star_out[3] = star->p1;
			star_out[4] = star->p2;
			star_out[5] = star->p3;
			star_out[6] = star->step_x;
			star_out[7] = star->step_y;
			star_out[8] = star->under.element;
			star_out[9] = star->under.color;
			star_out[10] = star->data_pos;
			star_out[11] = star->data_len;
		}
	}

	return 0;
}

#define OOP_SHOOT_CASE_COUNT 4
#define OOP_SHOOT_FIELD_COUNT 62
static int16_t oop_shoot_outputs[OOP_SHOOT_CASE_COUNT * OOP_SHOOT_FIELD_COUNT];

int32_t oop_shoot_board_output_ptr(void) {
	return (int32_t) (uintptr_t) oop_shoot_outputs;
}

int32_t run_oop_shoot_board_checks(void) {
	static char shoot_east[] = "#SHOOT EAST\r#CYCLE 7\r#END\r";
	static char shoot_flow[] = "#SHOOT FLOW\r#CYCLE 7\r#END\r";
	static const uint8_t targets[OOP_SHOOT_CASE_COUNT] = {
		ZOO_E_EMPTY, ZOO_E_WATER, ZOO_E_SOLID, ZOO_E_BREAKABLE
	};
	static const uint8_t target_colors[OOP_SHOOT_CASE_COUNT] = {
		0x2A, 0x17, 0x0F, 0x2E
	};
	int16_t case_id;

	for (case_id = 0; case_id < OOP_SHOOT_CASE_COUNT; case_id++) {
		int16_t position = 0;
		int16_t *out = &oop_shoot_outputs[case_id * OOP_SHOOT_FIELD_COUNT];
		int16_t stat_id, i;
		reset_test_state();
		state.board.stats[0] = zoo_stat_template_default;
		state.board.stats[1] = zoo_stat_template_default;
		state.board.stats[2] = zoo_stat_template_default;
		state.board.stats[0].x = 30;
		state.board.stats[0].y = 12;
		state.board.stats[1].x = 10;
		state.board.stats[1].y = 10;
		state.board.stats[1].step_x = 1;
		state.board.stats[1].step_y = 0;
		state.board.stats[1].cycle = 3;
		state.board.stats[1].under.element = ZOO_E_EMPTY;
		state.board.stats[1].under.color = 0;
		state.board.tiles[10][10].element = ZOO_E_OBJECT;
		state.board.tiles[10][10].color = 0x0F;
		state.board.tiles[11][10].element = targets[case_id];
		state.board.tiles[11][10].color = target_colors[case_id];
		state.current_stat_tick = 1;
		state.sound.block_queueing = false;
		state.sound.enabled = true;
		state.sound.current_priority = -1;
		state.sound.is_playing = false;
		state.sound.buffer_pos = 0;
		state.sound.buffer_len = 0;
		state.sound.duration_counter = 0;
		state.board.stats[1].data = case_id == 1 ? shoot_flow : shoot_east;
		state.board.stats[1].data_len = case_id == 1
			? (int16_t) (sizeof(shoot_flow) - 1)
			: (int16_t) (sizeof(shoot_east) - 1);
		state.board.stats[1].data_pos = 0;
		zoo_oop_execute(&state, 1, &position, "SHOOT projectile probe");

		*out++ = case_id + 1;
		*out++ = position;
		*out++ = state.board.stats[1].data_pos;
		*out++ = state.board.stats[1].cycle;
		*out++ = state.board.stat_count;
		*out++ = state.current_stat_tick;
		*out++ = state.board.tiles[10][10].element;
		*out++ = state.board.tiles[10][10].color;
		*out++ = state.board.tiles[11][10].element;
		*out++ = state.board.tiles[11][10].color;
		for (stat_id = 1; stat_id <= 2; stat_id++) {
			if (stat_id <= state.board.stat_count) {
				zoo_stat *stat = &state.board.stats[stat_id];
				*out++ = stat->x;
				*out++ = stat->y;
				*out++ = stat->step_x;
				*out++ = stat->step_y;
				*out++ = stat->cycle;
				*out++ = stat->p1;
				*out++ = stat->p2;
				*out++ = stat->p3;
				*out++ = stat->follower;
				*out++ = stat->leader;
				*out++ = stat->under.element;
				*out++ = stat->under.color;
				*out++ = stat->data_pos;
				*out++ = stat->data_len;
			} else {
				for (i = 0; i < 14; i++) *out++ = -999;
			}
		}
		*out++ = state.sound.current_priority;
		*out++ = state.sound.is_playing ? 1 : 0;
		*out++ = state.sound.buffer_pos + 1;
		*out++ = state.sound.duration_counter;
		*out++ = state.sound.buffer_len;
		*out++ = state.sound.block_queueing ? 1 : 0;
		*out++ = state.sound.enabled ? 1 : 0;
		for (i = 0; i < 16; i++) {
			*out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
		}
		*out++ = write_count;
		if (out != &oop_shoot_outputs[(case_id + 1) * OOP_SHOOT_FIELD_COUNT]) return 1;
	}

	return 0;
}
