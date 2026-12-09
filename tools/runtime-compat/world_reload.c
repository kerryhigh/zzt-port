#include <stddef.h>
#include <stdint.h>
#include <zoo.h>
#include <zoo_editor.h>
#include <string.h>

#include "../../third_party/libzoo/src/libzoo/zoo.c"
#include "zoo_pascal_string_helpers.inc"

static zoo_state state;
static zoo_io_driver driver;
static char opened_name[33];
static uint8_t fake_file;
static bool open_succeeds;
static int open_count;
static int close_count;
static int load_count;
static int32_t missing_reload_output[19];
#define WORLD_CREATE_EDITOR_SETTINGS_OUTPUT_COUNT (2 + ((ZOO_MAX_ELEMENT + 1) * 5))
static int16_t world_create_editor_settings_output[WORLD_CREATE_EDITOR_SETTINGS_OUTPUT_COUNT];
static int16_t world_create_message_flags_output[11];
#define WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT (11 * 21)
static int16_t world_create_string_tails_output[WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT];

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

size_t strlen(const char *str) {
    size_t length = 0;
    while (str[length] != '\0') length++;
    return length;
}

char *strncpy(char *dest, const char *src, size_t count) {
    size_t i;
    for (i = 0; i < count && src[i] != '\0'; i++) dest[i] = src[i];
    for (; i < count; i++) dest[i] = '\0';
    return dest;
}

int strcmp(const char *left, const char *right) {
    while (*left != '\0' && *left == *right) { left++; right++; }
    return (uint8_t) *left - (uint8_t) *right;
}

char *strncat(char *dest, const char *src, size_t count) {
    size_t offset = strlen(dest);
    size_t i = 0;
    while (i < count && src[i] != '\0') { dest[offset + i] = src[i]; i++; }
    dest[offset + i] = '\0';
    return dest;
}

static void close_fake_file(zoo_io_handle *handle) {
    (void) handle;
    close_count++;
}

static zoo_io_handle open_fake_file(zoo_io_driver *io, const char *filename, zoo_io_mode mode) {
    zoo_io_handle handle;
    (void) io; (void) mode;
    memset(&handle, 0, sizeof(handle));
    strncpy(opened_name, filename, sizeof(opened_name) - 1);
    open_count++;
    handle.p = open_succeeds ? &fake_file : NULL;
    handle.func_close = close_fake_file;
    return handle;
}

int zoo_world_load(zoo_state *s, zoo_io_handle *handle, bool title_only) {
    (void) handle; (void) title_only;
    load_count++;
    s->world.info.current_board = 7;
    return 0;
}

static void reset_case(void) {
    memset(&state, 0, sizeof(state));
    memset(&driver, 0, sizeof(driver));
    memset(opened_name, 0, sizeof(opened_name));
    driver.func_open_file = open_fake_file;
    state.d_io = &driver;
    open_count = 0;
    close_count = 0;
    load_count = 0;
}

int run_world_reload_checks(void) {
    int result;

    reset_case();
    open_succeeds = true;
    result = zoo_world_reload(&state);
    if (result != 0 || strcmp(opened_name, ".ZZT") != 0 || open_count != 1
            || load_count != 1 || close_count != 1 || state.return_board_id != 7) return 1;

    reset_case();
    open_succeeds = true;
    strncpy(state.world.info.name, "WORLD", sizeof(state.world.info.name) - 1);
    result = zoo_world_reload(&state);
    if (result != 0 || strcmp(opened_name, "WORLD.ZZT") != 0 || load_count != 1 || close_count != 1) return 2;

    reset_case();
    open_succeeds = false;
    result = zoo_world_reload(&state);
    if (result != ZOO_ERROR_INVAL || strcmp(opened_name, ".ZZT") != 0
            || load_count != 0 || close_count != 1 || state.return_board_id != 0) return 3;

    reset_case();
    state.d_io = NULL;
    result = zoo_world_reload(&state);
    if (result != ZOO_ERROR_INVAL || open_count != 0 || load_count != 0) return 4;

    reset_case();
    open_succeeds = true;
    state.world.info.name[0] = 'A';
    state.world.info.name[1] = '\0';
    state.world.info.name[2] = 'B';
    state.world.info.name[3] = '\0';
    result = zoo_world_reload(&state);
    if (result != 0 || strcmp(opened_name, "A.ZZT") != 0 || load_count != 1 || close_count != 1) return 5;

    reset_case();
    open_succeeds = true;
    state.world.info.name[0] = (char) 0x82;
    state.world.info.name[1] = 'C';
    state.world.info.name[2] = 'a';
    state.world.info.name[3] = 's';
    state.world.info.name[4] = 'e';
    state.world.info.name[5] = '\0';
    result = zoo_world_reload(&state);
    if (result != 0 || (uint8_t) opened_name[0] != 0x82
            || strcmp(opened_name + 1, "Case.ZZT") != 0 || load_count != 1 || close_count != 1) return 6;

    return 0;
}

int32_t run_world_create_editor_defaults_check(void) {
	int16_t i;
	zoo_editor_context editor_context;

	/* WorldCreate is also used after an existing game/editor session, so seed
	   remembered aim instead of relying on zoo_state_init's initial zeroing. */
	zoo_state_init(&state);
	state.player_dir_x = 7;
	state.player_dir_y = -3;
	zoo_world_create(&state);
	zoo_editor_context_init(&editor_context);

	world_create_editor_settings_output[0] = state.player_dir_x;
	world_create_editor_settings_output[1] = state.player_dir_y;
	if (state.player_dir_x != 0 || state.player_dir_y != 0) return 1;

	for (i = 0; i <= ZOO_MAX_ELEMENT; i++) {
		int32_t offset = 2 + i * 5;
		const zoo_editor_stat_setting *setting = &editor_context.stat_settings[i];
		world_create_editor_settings_output[offset + 0] = setting->p1;
		world_create_editor_settings_output[offset + 1] = setting->p2;
		world_create_editor_settings_output[offset + 2] = setting->p3;
		world_create_editor_settings_output[offset + 3] = setting->step_x;
		world_create_editor_settings_output[offset + 4] = setting->step_y;
		if (setting->p1 != (i == ZOO_E_OBJECT ? 1 : i == ZOO_E_BEAR ? 8 : 4)
				|| setting->p2 != 4 || setting->p3 != 0
				|| setting->step_x != 0 || setting->step_y != -1) return 2;
	}
	return 0;
}

int32_t run_world_create_force_darkness_check(void) {
	zoo_state_init(&state);
	state.force_darkness_off = true;
	zoo_world_create(&state);
	return state.force_darkness_off ? 1 : 0;
}

int32_t run_world_create_message_flags_check(void) {
	int16_t i;
	bool *flags[11];

	zoo_state_init(&state);
	flags[0] = &state.msg_flags.ammo;
	flags[1] = &state.msg_flags.out_of_ammo;
	flags[2] = &state.msg_flags.no_shooting;
	flags[3] = &state.msg_flags.torch;
	flags[4] = &state.msg_flags.out_of_torches;
	flags[5] = &state.msg_flags.room_not_dark;
	flags[6] = &state.msg_flags.hint_torch;
	flags[7] = &state.msg_flags.forest;
	flags[8] = &state.msg_flags.fake;
	flags[9] = &state.msg_flags.gem;
	flags[10] = &state.msg_flags.energizer;
	for (i = 0; i < 11; i++) *flags[i] = false;
	zoo_world_create(&state);
	for (i = 0; i < 11; i++) {
		world_create_message_flags_output[i] = *flags[i] ? 1 : 0;
		if (!*flags[i]) return i + 1;
	}
	return 0;
}

int32_t run_world_create_string_tails_check(void) {
	int16_t i;
	int16_t j;
	int16_t offset = 0;

	zoo_state_init(&state);
	state.world.info.io_name_valid = true;
	state.world.info.io_name_length = 20;
	for (j = 0; j < 20; j++) {
		uint8_t value = (uint8_t) (65 + j);
		state.world.info.name[j] = (char) value;
		state.world.info.io_name_data[j] = value;
	}
	state.world.info.name[20] = '\0';
	for (i = 0; i < ZOO_MAX_FLAG; i++) {
		state.world.info.io_flag_valid[i] = true;
		state.world.info.io_flag_lengths[i] = 20;
		for (j = 0; j < 20; j++) {
			uint8_t value = (uint8_t) (65 + i);
			state.world.info.flags[i][j] = (char) value;
			state.world.info.io_flag_data[i][j] = value;
		}
		state.world.info.flags[i][20] = '\0';
	}
	zoo_world_create(&state);

	world_create_string_tails_output[offset++] = state.world.info.io_name_length;
	if (state.world.info.io_name_length != 0 || state.world.info.name[0] != '\0') return 1;
	for (j = 0; j < 20; j++) {
		uint8_t expected = (uint8_t) (65 + j);
		world_create_string_tails_output[offset++] = state.world.info.io_name_data[j];
		if (state.world.info.io_name_data[j] != expected) return 2;
	}
	for (i = 0; i < ZOO_MAX_FLAG; i++) {
		world_create_string_tails_output[offset++] = state.world.info.io_flag_lengths[i];
		if (state.world.info.io_flag_lengths[i] != 0 || state.world.info.flags[i][0] != '\0') return 3 + i;
		for (j = 0; j < 20; j++) {
			uint8_t expected = (uint8_t) (65 + i);
			world_create_string_tails_output[offset++] = state.world.info.io_flag_data[i][j];
			if (state.world.info.io_flag_data[i][j] != expected) return 20 + i;
		}
	}
	return offset == WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT ? 0 : 99;
}

int32_t world_create_editor_settings_output_ptr(void) {
	return (int32_t) (uintptr_t) world_create_editor_settings_output;
}

int32_t world_create_editor_settings_output_count(void) {
	return WORLD_CREATE_EDITOR_SETTINGS_OUTPUT_COUNT;
}

int32_t world_create_message_flags_output_ptr(void) {
	return (int32_t) (uintptr_t) world_create_message_flags_output;
}

int32_t world_create_message_flags_output_count(void) {
	return 11;
}

int32_t world_create_string_tails_output_ptr(void) {
	return (int32_t) (uintptr_t) world_create_string_tails_output;
}

int32_t world_create_string_tails_output_count(void) {
	return WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT;
}

int32_t run_world_play_missing_reload_capture(void) {
    int result;

    reset_case();
    open_succeeds = false;
    state.world.info.current_board = 0;
    state.world.info.is_save = true;
    state.game_state = GS_TITLE;
    state.world.info.ammo = 17;
    state.world.info.gems = 23;
    state.world.info.health = 37;
    state.world.info.torches = 2;
    state.world.info.torch_ticks = 123;
    state.world.info.energizer_ticks = 43;
    state.world.info.score = 777;
    strncpy(state.world.info.name, "MISSFILE", sizeof(state.world.info.name) - 1);
    state.return_board_id = 77;
    state.board.stat_count = 0;
    state.board.stats[0].x = 31;
    state.board.stats[0].y = 11;
    state.board.stats[0].cycle = 7;
    state.board.tiles[10][12].element = ZOO_E_SOLID;
    state.board.tiles[10][12].color = 0x2E;

    /* The title P route enters zoo_world_play; a failed backing-world reload
       must return before the shared engine starts a player session. */
    result = zoo_world_play(&state);
    missing_reload_output[0] = result;
    missing_reload_output[1] = state.return_board_id;
    missing_reload_output[2] = state.world.board_count;
    missing_reload_output[3] = state.world.info.current_board;
    missing_reload_output[4] = state.world.info.is_save ? 1 : 0;
    missing_reload_output[5] = state.world.info.ammo;
    missing_reload_output[6] = state.world.info.gems;
    missing_reload_output[7] = state.world.info.health;
    missing_reload_output[8] = state.world.info.torches;
    missing_reload_output[9] = state.world.info.torch_ticks;
    missing_reload_output[10] = state.world.info.energizer_ticks;
    missing_reload_output[11] = state.world.info.score;
    missing_reload_output[12] = state.board.stat_count;
    missing_reload_output[13] = state.board.stats[0].x;
    missing_reload_output[14] = state.board.stats[0].y;
    missing_reload_output[15] = state.board.stats[0].cycle;
    missing_reload_output[16] = state.board.tiles[10][12].element;
    missing_reload_output[17] = state.board.tiles[10][12].color;
    missing_reload_output[18] = strcmp(opened_name, "MISSFILE.ZZT") == 0 ? 1 : 0;

    if (result != ZOO_ERROR_INVAL || state.return_board_id != 0
            || open_count != 1 || close_count != 1 || load_count != 0) return 1;
    return 0;
}

uint32_t world_reload_missing_output_ptr(void) {
    return (uint32_t) (uintptr_t) missing_reload_output;
}

int32_t world_reload_missing_output_count(void) {
    return 19;
}
