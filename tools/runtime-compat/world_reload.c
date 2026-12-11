#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <zoo.h>
#include <zoo_editor.h>
#include <string.h>

#include "../../third_party/libzoo/src/libzoo/zoo.c"
#include "zoo_pascal_string_helpers.inc"

static zoo_state state;
static zoo_call player_debug_prompt_call_pool[8];
static uint8_t player_debug_prompt_call_pool_used[8];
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
#define EDITOR_MODE_CAPTURE_COUNT 9
#define EDITOR_MODE_STATE_COUNT 6
#define EDITOR_MODE_STATE_FIELDS 3
#define EDITOR_MODE_PREFIX_COUNT ((EDITOR_MODE_STATE_COUNT * EDITOR_MODE_STATE_FIELDS) + 1)
#define EDITOR_MODE_OUTPUT_COUNT (EDITOR_MODE_PREFIX_COUNT + (EDITOR_MODE_CAPTURE_COUNT * 4))
static int16_t editor_mode_output[EDITOR_MODE_OUTPUT_COUNT];
static int editor_mode_write_count;
static int editor_mode_write_overflow;
static zoo_video_driver editor_mode_video;
static int16_t world_create_message_flags_output[11];
#define WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT (11 * 21)
static int16_t world_create_string_tails_output[WORLD_CREATE_STRING_TAILS_OUTPUT_COUNT];
#define GAME_DEBUG_CASE_COUNT 16
#define GAME_DEBUG_FIELDS_PER_CASE 250
static int16_t game_debug_command_output[GAME_DEBUG_CASE_COUNT * GAME_DEBUG_FIELDS_PER_CASE];
#define GAME_DEBUG_CELL_EVENT_COUNT 16
#define GAME_DEBUG_CELL_OUTPUT_FIELDS (2 + GAME_DEBUG_CELL_EVENT_COUNT * 4)
static int16_t game_debug_cell_output[GAME_DEBUG_CELL_OUTPUT_FIELDS];
static zoo_video_driver game_debug_cell_video;
static int game_debug_cell_capture_enabled;
static int game_debug_cell_event_count;
static int game_debug_cell_event_overflow;
#define PLAYER_DEBUG_PROMPT_FIELDS 24
static int16_t player_debug_prompt_output[PLAYER_DEBUG_PROMPT_FIELDS];

static void editor_mode_write(zoo_video_driver *drv, int16_t x, int16_t y,
    uint8_t color, uint8_t character) {
    int offset;
    (void) drv;
    if (editor_mode_write_count >= EDITOR_MODE_CAPTURE_COUNT) {
        editor_mode_write_overflow = 1;
        editor_mode_write_count++;
        return;
    }
    offset = EDITOR_MODE_PREFIX_COUNT + editor_mode_write_count * 4;
    editor_mode_output[offset + 0] = x;
    editor_mode_output[offset + 1] = y;
    editor_mode_output[offset + 2] = color;
    editor_mode_output[offset + 3] = character;
    editor_mode_write_count++;
}

static void game_debug_cell_write(zoo_video_driver *drv, int16_t x, int16_t y,
    uint8_t color, uint8_t character) {
    int offset;
    (void) drv;
    if (!game_debug_cell_capture_enabled) return;
    if (game_debug_cell_event_count >= GAME_DEBUG_CELL_EVENT_COUNT) {
        game_debug_cell_event_overflow = 1;
        game_debug_cell_event_count++;
        return;
    }
    offset = 2 + game_debug_cell_event_count * 4;
    game_debug_cell_output[offset] = x;
    game_debug_cell_output[offset + 1] = y;
    game_debug_cell_output[offset + 2] = color;
    game_debug_cell_output[offset + 3] = character;
    game_debug_cell_event_count++;
}

int32_t run_game_debug_cell_capture_checks(void) {
    static const int16_t neighbor_x[4] = { 30, 30, 29, 31 };
    static const int16_t neighbor_y[4] = { 11, 13, 12, 12 };
    static const uint8_t neighbor_elements[4] = {
        ZOO_E_SOLID, ZOO_E_BREAKABLE, ZOO_E_WATER, ZOO_E_NORMAL
    };
    static const uint8_t neighbor_colors[4] = { 0x1E, 0x2D, 0x3C, 0x4B };
    int i;

    zoo_state_init(&state);
    memset(&game_debug_cell_video, 0, sizeof(game_debug_cell_video));
    game_debug_cell_video.func_write = game_debug_cell_write;
    state.d_video = &game_debug_cell_video;
    state.board.stats[0].x = 30;
    state.board.stats[0].y = 12;
    state.board.tiles[30][12].element = ZOO_E_PLAYER;
    state.board.tiles[30][12].color = zoo_element_defs[ZOO_E_PLAYER].color;
    state.board.info.is_dark = false;
    state.world.info.health = 100;
    state.world.info.ammo = 11;
    state.world.info.gems = 9;
    state.world.info.torches = 2;
    state.world.info.torch_ticks = 3;
    state.world.info.energizer_ticks = 4;
    state.world.info.board_time_sec = 123;
    state.world.info.board_time_hsec = 45;
    for (i = 0; i < 4; i++) {
        state.board.tiles[neighbor_x[i]][neighbor_y[i]].element = neighbor_elements[i];
        state.board.tiles[neighbor_x[i]][neighbor_y[i]].color = neighbor_colors[i];
    }

    game_debug_cell_event_count = 0;
    game_debug_cell_event_overflow = 0;
    game_debug_cell_capture_enabled = 1;
    zoo_game_debug_command(&state, "ZAP");
    game_debug_cell_capture_enabled = 0;

    game_debug_cell_output[0] = (int16_t) game_debug_cell_event_count;
    game_debug_cell_output[1] = (int16_t) game_debug_cell_event_overflow;
    if (game_debug_cell_event_count != 8
        || game_debug_cell_event_overflow) return 1;
    for (i = 0; i < 4; i++) {
        if (state.board.tiles[neighbor_x[i]][neighbor_y[i]].element != ZOO_E_EMPTY) return 2 + i;
    }
    return 0;
}

uint32_t game_debug_cell_output_ptr(void) {
    return (uint32_t) (uintptr_t) game_debug_cell_output;
}

#define POPUP_PROMPT_RESTORE_WIDTH 51
#define POPUP_PROMPT_RESTORE_HEIGHT 6
#define POPUP_PROMPT_RESTORE_EVENTS (POPUP_PROMPT_RESTORE_WIDTH * POPUP_PROMPT_RESTORE_HEIGHT)
#define POPUP_PROMPT_CELL_OUTPUT_FIELDS (2 + POPUP_PROMPT_RESTORE_EVENTS * 4)
static int16_t popup_prompt_cell_output[POPUP_PROMPT_CELL_OUTPUT_FIELDS];
static zoo_video_driver popup_prompt_cell_video;
static int popup_prompt_cell_capture_enabled;
static int popup_prompt_cell_event_count;
static int popup_prompt_cell_event_overflow;

static void popup_prompt_cell_write(zoo_video_driver *drv, int16_t x, int16_t y,
    uint8_t color, uint8_t character) {
    int offset;
    (void) drv;
    if (!popup_prompt_cell_capture_enabled) return;
    if (popup_prompt_cell_event_count >= POPUP_PROMPT_RESTORE_EVENTS) {
        popup_prompt_cell_event_overflow = 1;
        popup_prompt_cell_event_count++;
        return;
    }
    offset = 2 + popup_prompt_cell_event_count * 4;
    popup_prompt_cell_output[offset] = x;
    popup_prompt_cell_output[offset + 1] = y;
    popup_prompt_cell_output[offset + 2] = color;
    popup_prompt_cell_output[offset + 3] = character;
    popup_prompt_cell_event_count++;
}

int32_t run_popup_prompt_cell_capture_checks(void) {
    int16_t x, y;
    int kind;

    zoo_state_init(&state);
    memset(&popup_prompt_cell_video, 0, sizeof(popup_prompt_cell_video));
    popup_prompt_cell_video.func_write = popup_prompt_cell_write;
    popup_prompt_cell_video.monochrome = false;
    state.d_video = &popup_prompt_cell_video;
    state.board.info.is_dark = false;
    for (y = 19; y <= 24; y++) {
        for (x = 4; x <= 54; x++) {
            kind = (x + y) % 4;
            if (kind == 0) {
                state.board.tiles[x][y].element = ZOO_E_EMPTY;
                state.board.tiles[x][y].color = 0x62;
            } else if (kind == 1) {
                state.board.tiles[x][y].element = ZOO_E_NORMAL;
                state.board.tiles[x][y].color = 0x4E;
            } else if (kind == 2) {
                state.board.tiles[x][y].element = ZOO_E_TEXT_RED;
                state.board.tiles[x][y].color = (uint8_t) ('A' + (x % 26));
            } else {
                state.board.tiles[x][y].element = ZOO_E_TEXT_WHITE;
                state.board.tiles[x][y].color = (uint8_t) ('a' + (y % 26));
            }
        }
    }

    popup_prompt_cell_event_count = 0;
    popup_prompt_cell_event_overflow = 0;
    popup_prompt_cell_capture_enabled = 1;
    for (y = 19; y <= 24; y++)
        for (x = 4; x <= 54; x++)
            zoo_board_draw_tile(&state, x, y);
    popup_prompt_cell_capture_enabled = 0;

    popup_prompt_cell_output[0] = (int16_t) popup_prompt_cell_event_count;
    popup_prompt_cell_output[1] = (int16_t) popup_prompt_cell_event_overflow;
    if (popup_prompt_cell_event_count != POPUP_PROMPT_RESTORE_EVENTS
        || popup_prompt_cell_event_overflow) return 1;
    return 0;
}

uint32_t popup_prompt_cell_output_ptr(void) {
    return (uint32_t) (uintptr_t) popup_prompt_cell_output;
}

static void player_debug_prompt_sidebar(zoo_state *s, uint16_t flags) {
    (void) s;
    (void) flags;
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

/* Controlled allocation for the real LibZoo continuation nodes in this module. */
void *malloc(size_t size) {
    size_t i;
    if (size > sizeof(zoo_call)) return NULL;
    for (i = 0; i < sizeof(player_debug_prompt_call_pool_used); i++) {
        if (!player_debug_prompt_call_pool_used[i]) {
            player_debug_prompt_call_pool_used[i] = 1;
            memset(&player_debug_prompt_call_pool[i], 0, sizeof(zoo_call));
            return &player_debug_prompt_call_pool[i];
        }
    }
    return NULL;
}

void free(void *ptr) {
    size_t i;
    for (i = 0; i < sizeof(player_debug_prompt_call_pool_used); i++) {
        if (ptr == &player_debug_prompt_call_pool[i]) {
            player_debug_prompt_call_pool_used[i] = 0;
            return;
        }
    }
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

int memcmp(const void *left, const void *right, size_t count) {
    const uint8_t *a = (const uint8_t *) left;
    const uint8_t *b = (const uint8_t *) right;
    size_t i;
    for (i = 0; i < count; i++) {
        if (a[i] != b[i]) return (int) a[i] - (int) b[i];
    }
    return 0;
}

size_t strnlen(const char *str, size_t limit) {
    size_t length = 0;
    while (length < limit && str[length] != '\0') length++;
    return length;
}

char *strncat(char *dest, const char *src, size_t count) {
    size_t offset = strlen(dest);
    size_t i = 0;
    while (i < count && src[i] != '\0') { dest[offset + i] = src[i]; i++; }
    dest[offset + i] = '\0';
    return dest;
}

void *memmove(void *dest, const void *src, size_t count) {
    uint8_t *d = (uint8_t *) dest;
    const uint8_t *s = (const uint8_t *) src;
    uintptr_t dest_address = (uintptr_t) dest;
    uintptr_t src_address = (uintptr_t) src;
    size_t i;
    if (dest_address < src_address) {
        for (i = 0; i < count; i++) d[i] = s[i];
    } else if (dest_address > src_address) {
        for (i = count; i > 0; i--) d[i - 1] = s[i - 1];
    }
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

int32_t run_editor_elements_mode_check(void) {
	int16_t expected_draws[EDITOR_MODE_CAPTURE_COUNT * 4] = {
		9, 9, 0x07, 0xB0,
		10, 9, 0x07, 0xB0,
		9, 9, 0x4D, 0xB0,
		10, 9, 0x4D, 219,
		9, 9, 0x07, 0xB0,
		10, 9, 0x07, 0xB0,
		9, 9, 0x4D, ' ',
		9, 9, 0x4D, 0xB0,
		9, 9, 0x4D, ' '
	};
	int16_t expected_modes[EDITOR_MODE_STATE_COUNT * EDITOR_MODE_STATE_FIELDS] = {
		0, ' ', ZOO_COLOR_CHOICE_ON_BLACK,
		1, 0xB0, ZOO_COLOR_CHOICE_ON_BLACK,
		0, ' ', ZOO_COLOR_CHOICE_ON_BLACK,
		0, ' ', ZOO_COLOR_CHOICE_ON_BLACK,
		1, 0xB0, ZOO_COLOR_CHOICE_ON_BLACK,
		0, ' ', ZOO_COLOR_CHOICE_ON_BLACK
	};
	int i;

	memset(editor_mode_output, 0, sizeof(editor_mode_output));
	memset(&editor_mode_video, 0, sizeof(editor_mode_video));
	editor_mode_video.func_write = editor_mode_write;
	editor_mode_write_count = 0;
	editor_mode_write_overflow = 0;
	zoo_state_init(&state);
	zoo_world_create(&state);
	state.d_video = &editor_mode_video;
	state.board.info.is_dark = true;
	state.world.info.torch_ticks = 0;
	state.board.stats[0].x = 1;
	state.board.stats[0].y = 1;
	state.board.tiles[10][10].element = ZOO_E_INVISIBLE;
	state.board.tiles[10][10].color = 0x4D;
	state.board.tiles[11][10].element = ZOO_E_SOLID;
	state.board.tiles[11][10].color = 0x4D;
	editor_mode_output[0] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[1] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[2] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	zoo_board_draw_tile(&state, 11, 10);
	zoo_editor_set_active(&state, true);
	editor_mode_output[3] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[4] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[5] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	zoo_board_draw_tile(&state, 11, 10);
	zoo_editor_set_active(&state, false);
	editor_mode_output[6] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[7] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[8] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	zoo_board_draw_tile(&state, 11, 10);
	state.board.info.is_dark = false;
	editor_mode_output[9] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[10] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[11] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	zoo_editor_set_active(&state, true);
	editor_mode_output[12] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[13] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[14] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	zoo_editor_set_active(&state, false);
	editor_mode_output[15] = state.force_darkness_off ? 1 : 0;
	editor_mode_output[16] = state.editor_mode_active ? 0xB0 : zoo_element_defs[ZOO_E_INVISIBLE].character;
	editor_mode_output[17] = zoo_element_defs[ZOO_E_INVISIBLE].color;
	zoo_board_draw_tile(&state, 10, 10);
	editor_mode_output[EDITOR_MODE_PREFIX_COUNT - 1] = editor_mode_write_count;
	if (editor_mode_write_overflow || editor_mode_write_count != EDITOR_MODE_CAPTURE_COUNT) return 1;
	for (i = 0; i < EDITOR_MODE_STATE_COUNT * EDITOR_MODE_STATE_FIELDS; i++) {
		if (editor_mode_output[i] != expected_modes[i]) return 2 + i;
	}
	if (state.force_darkness_off || state.editor_mode_active) return 20;
	expected_draws[15] = zoo_element_defs[ZOO_E_SOLID].character;
	for (i = 0; i < EDITOR_MODE_CAPTURE_COUNT * 4; i++) {
		if (editor_mode_output[EDITOR_MODE_PREFIX_COUNT + i] != expected_draws[i]) return 21 + i;
	}
	return 0;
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

int32_t run_game_debug_command_checks(void) {
    static const char *commands[GAME_DEBUG_CASE_COUNT] = {
        "HEALTH", "AMMO", "KEYS", "TORCHES", "TIME", "GEMS", "DARK", "-DARK",
        "ZAP", "-DEBUG", "+DEBUG", "health", "+HEALTH", "-FLAG", "+FLAG", "NO-SUCH-COMMAND"
    };
    static const int16_t neighbor_x[4] = { 30, 30, 29, 31 };
    static const int16_t neighbor_y[4] = { 11, 13, 12, 12 };
    static const uint8_t neighbor_elements[4] = {
        ZOO_E_SOLID, ZOO_E_BREAKABLE, ZOO_E_WATER, ZOO_E_NORMAL
    };
    static const uint8_t neighbor_colors[4] = { 0x1E, 0x2D, 0x3C, 0x4B };
    int case_index, i, j, offset, flag_length;
    int16_t *out;

    for (case_index = 0; case_index < GAME_DEBUG_CASE_COUNT; case_index++) {
        zoo_state_init(&state);
        state.board.stat_count = 0;
        state.board.stats[0].x = 30;
        state.board.stats[0].y = 12;
        state.board.stats[0].under.element = ZOO_E_EMPTY;
        state.board.stats[0].under.color = 0;
        state.board.tiles[30][12].element = ZOO_E_PLAYER;
        state.board.tiles[30][12].color = zoo_element_defs[ZOO_E_PLAYER].color;
        state.world.info.health = 100;
        state.world.info.ammo = 11;
        state.world.info.gems = 9;
        state.world.info.torches = 2;
        state.world.info.torch_ticks = 3;
        state.world.info.energizer_ticks = 4;
        state.world.info.board_time_sec = 123;
        state.world.info.board_time_hsec = 45;
        state.world.info.keys[0] = true;
        for (i = 1; i < 7; i++) state.world.info.keys[i] = false;
        state.board.info.is_dark = false;
        state.debug_enabled = false;
        for (i = 0; i < 4; i++) {
            state.board.tiles[neighbor_x[i]][neighbor_y[i]].element = neighbor_elements[i];
            state.board.tiles[neighbor_x[i]][neighbor_y[i]].color = neighbor_colors[i];
        }
        state.sound.enabled = false;
        state.sound.block_queueing = false;
        state.sound.current_priority = -1;
        state.sound.is_playing = false;
        state.sound.buffer_len = 0;
        state.sound.buffer_pos = 0;

        if (case_index == 9) {
            zoo_flag_set(&state, "DEBUG");
            state.debug_enabled = true;
        }
        if (case_index == 13 || case_index == 14) {
            zoo_flag_set(&state, "ALPHA");
            zoo_flag_set(&state, "FLAG");
            zoo_flag_set(&state, "OMEGA");
        }

        zoo_game_debug_command(&state, commands[case_index]);

        offset = case_index * GAME_DEBUG_FIELDS_PER_CASE;
        out = game_debug_command_output + offset;
#define DEBUG_OUT(value) do { out[offset++] = (int16_t) (value); } while (0)
        offset = 0;
        DEBUG_OUT(state.world.info.health);
        DEBUG_OUT(state.world.info.ammo);
        DEBUG_OUT(state.world.info.gems);
        DEBUG_OUT(state.world.info.torches);
        DEBUG_OUT(state.world.info.torch_ticks);
        DEBUG_OUT(state.world.info.energizer_ticks);
        DEBUG_OUT(state.world.info.board_time_sec);
        DEBUG_OUT(state.world.info.board_time_hsec);
        DEBUG_OUT(state.board.info.is_dark ? 1 : 0);
        DEBUG_OUT(state.debug_enabled ? 1 : 0);
        DEBUG_OUT(state.world.info.current_board);
        DEBUG_OUT(state.world.info.is_save ? 1 : 0);
        DEBUG_OUT(state.board.stat_count);
        DEBUG_OUT(state.board.stats[0].x);
        DEBUG_OUT(state.board.stats[0].y);
        for (i = 0; i < 7; i++) DEBUG_OUT(state.world.info.keys[i] ? 1 : 0);
        for (i = 0; i < ZOO_MAX_FLAG; i++) {
            flag_length = state.world.info.io_flag_valid[i]
                ? state.world.info.io_flag_lengths[i]
                : (int) strnlen(state.world.info.flags[i], ZOO_LEN_FLAG);
            DEBUG_OUT(flag_length);
            for (j = 0; j < ZOO_LEN_FLAG; j++) {
                uint8_t ch = state.world.info.io_flag_valid[i]
                    ? state.world.info.io_flag_data[i][j]
                    : (uint8_t) state.world.info.flags[i][j];
                DEBUG_OUT(j < flag_length ? ch : 0);
            }
        }
        for (i = 0; i < 4; i++) {
            DEBUG_OUT(state.board.tiles[neighbor_x[i]][neighbor_y[i]].element);
            DEBUG_OUT(state.board.tiles[neighbor_x[i]][neighbor_y[i]].color);
        }
        DEBUG_OUT(state.sound.current_priority);
        DEBUG_OUT(state.sound.enabled ? 1 : 0);
        DEBUG_OUT(state.sound.block_queueing ? 1 : 0);
        DEBUG_OUT(state.sound.is_playing ? 1 : 0);
        DEBUG_OUT(state.sound.buffer_len);
        DEBUG_OUT(state.sound.buffer_pos + 1);
        for (i = 0; i < 4; i++) DEBUG_OUT(i < state.sound.buffer_len ? state.sound.buffer[i] : 0);
#undef DEBUG_OUT
        if (offset != GAME_DEBUG_FIELDS_PER_CASE) return case_index + 1;
    }
    return 0;
}

uint32_t game_debug_command_output_ptr(void) {
    return (uint32_t) (uintptr_t) game_debug_command_output;
}

int32_t game_debug_command_case_count(void) {
    return GAME_DEBUG_CASE_COUNT;
}

int32_t game_debug_command_fields_per_case(void) {
    return GAME_DEBUG_FIELDS_PER_CASE;
}

int32_t run_player_debug_prompt_check(void) {
    int i;
    int16_t *out = player_debug_prompt_output;

    zoo_state_init(&state);
    state.board.stat_count = 0;
    state.board.stats[0].x = 30;
    state.board.stats[0].y = 12;
    state.board.stats[0].under.element = ZOO_E_EMPTY;
    state.board.stats[0].under.color = 0;
    state.board.tiles[30][12].element = ZOO_E_PLAYER;
    state.board.tiles[30][12].color = zoo_element_defs[ZOO_E_PLAYER].color;
    state.board.info.max_shots = 2;
    state.board.info.time_limit_sec = 0;
    state.board.info.is_dark = false;
    state.world.info.health = 100;
    state.world.info.ammo = 11;
    state.world.info.gems = 9;
    state.world.info.torches = 2;
    state.world.info.torch_ticks = 2;
    state.world.info.energizer_ticks = 4;
    state.world.info.board_time_sec = 123;
    state.world.info.board_time_hsec = 45;
    state.current_tick = 0;
    state.tick_speed = 4;
    state.tick_duration = 4;
    state.game_state = GS_NONE;
    state.game_paused = false;
    state.debug_enabled = false;
    state.player_character = '\x02';
    state.input.delta_x = 0;
    state.input.delta_y = 0;
    state.input.key_pressed = '?';
    state.func_draw_sidebar = player_debug_prompt_sidebar;
    state.sound.enabled = false;
    state.sound.current_priority = -1;
    state.sound.block_queueing = false;
    state.sound.is_playing = false;
    state.sound.buffer_len = 0;
    state.sound.buffer_pos = 0;

    zoo_element_defs[ZOO_E_PLAYER].tick_func(&state, 0);
    if (state.game_action_requested != ZOO_GAME_ACTION_DEBUG_PROMPT) {
        player_debug_prompt_output[0] = state.game_action_requested;
        player_debug_prompt_output[1] = state.input.key_pressed;
        return 1;
    }
    if (state.call_stack.call == NULL) return 2;

    zoo_game_resolve_debug_prompt(&state, "HEALTH");
    if (state.game_action_requested != ZOO_GAME_ACTION_NONE
            || state.input.key_pressed != 0
            || state.call_stack.call == NULL) return 3;

    (void) zoo_tick(&state);
    if (state.call_stack.call != NULL) return 4;

    *out++ = state.world.info.health;
    *out++ = state.world.info.ammo;
    *out++ = state.world.info.gems;
    *out++ = state.world.info.torches;
    *out++ = state.world.info.torch_ticks;
    *out++ = state.world.info.energizer_ticks;
    *out++ = state.world.info.board_time_sec;
    *out++ = state.world.info.board_time_hsec;
    *out++ = state.debug_enabled ? 1 : 0;
    *out++ = state.board.info.is_dark ? 1 : 0;
    *out++ = state.world.info.current_board;
    *out++ = state.world.info.is_save ? 1 : 0;
    *out++ = state.board.stat_count;
    *out++ = state.board.stats[0].x;
    *out++ = state.board.stats[0].y;
    *out++ = state.input.key_pressed;
    *out++ = state.sound.current_priority;
    *out++ = state.sound.enabled ? 1 : 0;
    *out++ = state.sound.block_queueing ? 1 : 0;
    *out++ = state.sound.is_playing ? 1 : 0;
    *out++ = state.sound.buffer_len;
    *out++ = state.sound.buffer_pos + 1;
    for (i = 0; i < 2; i++) {
        *out++ = i < state.sound.buffer_len ? state.sound.buffer[i] : 0;
    }
    return (out - player_debug_prompt_output == PLAYER_DEBUG_PROMPT_FIELDS) ? 0 : 5;
}

uint32_t player_debug_prompt_output_ptr(void) {
    return (uint32_t) (uintptr_t) player_debug_prompt_output;
}

int32_t player_debug_prompt_output_count(void) {
    return PLAYER_DEBUG_PROMPT_FIELDS;
}

uint32_t editor_mode_output_ptr(void) {
	return (uint32_t) (uintptr_t) editor_mode_output;
}

int32_t editor_mode_output_count(void) {
	return EDITOR_MODE_OUTPUT_COUNT;
}
