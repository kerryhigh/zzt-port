#include <stddef.h>
#include <stdint.h>
#include "../../third_party/libzoo/src/ui/zoo_ui.c"
#include "../../third_party/libzoo/src/ui/zoo_ui_input.c"
char *strcpy(char *destination, const char *source);
#include "../../third_party/libzoo/src/ui/zoo_ui_prompt.c"
#include "../../third_party/libzoo/src/libzoo/zoo_callstack.c"

static zoo_ui_state ui_state;
static zoo_state game_state;
static zoo_io_driver io_driver;
static zoo_io_handle io_handle;
static zoo_video_driver video_driver;
static int open_count;
static int save_count;
static int close_count;
static int opened_for_write;
static int opened_save_name;
static int world_name_preserved;
static char opened_name[ZOO_PATH_MAX + 1];
static int32_t output[18];
static union {
    uint64_t align;
    uint8_t bytes[8192];
} allocation_arena;
static size_t allocation_arena_used;

void *malloc(size_t size) {
    size_t aligned = (size + 7u) & ~(size_t) 7u;
    void *result;
    if (aligned > sizeof(allocation_arena.bytes) - allocation_arena_used) return NULL;
    result = &allocation_arena.bytes[allocation_arena_used];
    allocation_arena_used += aligned;
    return result;
}

void free(void *pointer) {
    (void) pointer;
}

size_t strlen(const char *text) {
    size_t count = 0;
    while (text[count] != '\0') count++;
    return count;
}

char *strncpy(char *destination, const char *source, size_t length) {
    size_t i = 0;
    while (i < length && source[i] != '\0') {
        destination[i] = source[i];
        i++;
    }
    while (i < length) destination[i++] = '\0';
    return destination;
}

char *strncat(char *destination, const char *source, size_t length) {
    size_t i = strlen(destination);
    size_t j = 0;
    while (j < length && source[j] != '\0') destination[i++] = source[j++];
    destination[i] = '\0';
    return destination;
}

char *strcpy(char *destination, const char *source) {
    size_t i = 0;
    do {
        destination[i] = source[i];
    } while (source[i++] != '\0');
    return destination;
}

void *memset(void *destination, int value, size_t length) {
    uint8_t *bytes = destination;
    size_t i;
    for (i = 0; i < length; i++) bytes[i] = (uint8_t) value;
    return destination;
}

void *memmove(void *destination, const void *source, size_t length) {
    uint8_t *to = destination;
    const uint8_t *from = source;
    if (to < from) {
        size_t i;
        for (i = 0; i < length; i++) to[i] = from[i];
    } else if (to > from) {
        while (length > 0) {
            length--;
            to[length] = from[length];
        }
    }
    return destination;
}

void zoo_input_key_press(zoo_input_state *state, uint16_t key) {
    (void) state;
    (void) key;
}

void zoo_input_action_set(zoo_input_state *state, zoo_input_action action, bool value) {
    (void) state;
    (void) action;
    (void) value;
}

void zoo_game_resolve_action(zoo_state *state) {
    state->game_action_requested = ZOO_GAME_ACTION_NONE;
}

static void video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t character) {
    (void) driver;
    (void) x;
    (void) y;
    (void) color;
    (void) character;
}

void *zoo_store_display(zoo_state *state, int16_t x, int16_t y, int16_t width, int16_t height) {
    static uint8_t display_snapshot;
    (void) state;
    (void) x;
    (void) y;
    (void) width;
    (void) height;
    return &display_snapshot;
}

void zoo_restore_display(zoo_state *state, void *data, int16_t width, int16_t height,
    int16_t srcx, int16_t srcy, int16_t srcwidth, int16_t srcheight, int16_t dstx, int16_t dsty) {
    (void) state;
    (void) data;
    (void) width;
    (void) height;
    (void) srcx;
    (void) srcy;
    (void) srcwidth;
    (void) srcheight;
    (void) dstx;
    (void) dsty;
}

void zoo_free_display(zoo_state *state, void *data) {
    (void) state;
    (void) data;
}

void zoo_window_draw_pattern(zoo_state *state, int16_t x, int16_t y, int16_t width,
    uint8_t color, zoo_window_pattern_type pattern) {
    (void) state;
    (void) x;
    (void) y;
    (void) width;
    (void) color;
    (void) pattern;
}

static int text_equal(const char *left, const char *right) {
    size_t i = 0;
    while (left[i] != '\0' && left[i] == right[i]) i++;
    return left[i] == right[i];
}

static void set_text(char *destination, const char *source) {
    size_t i = 0;
    while (source[i] != '\0') {
        destination[i] = source[i];
        i++;
    }
    destination[i] = '\0';
}

static void reset_case(void) {
    open_count = 0;
    save_count = 0;
    close_count = 0;
    opened_for_write = 0;
    opened_save_name = 0;
    world_name_preserved = 0;
    opened_name[0] = '\0';
}

static void close_test_file(zoo_io_handle *handle) {
    (void) handle;
    close_count++;
}

static zoo_io_handle open_test_file(zoo_io_driver *driver, const char *filename, zoo_io_mode mode) {
    size_t i = 0;
    (void) driver;
    open_count++;
    opened_for_write = mode == MODE_WRITE;
    while (i < ZOO_PATH_MAX && filename[i] != '\0') {
        opened_name[i] = filename[i];
        i++;
    }
    opened_name[i] = '\0';
    opened_save_name = text_equal(opened_name, "SAVED.SAV");
    io_handle.func_close = close_test_file;
    return io_handle;
}

int zoo_world_save(zoo_state *state, zoo_io_handle *handle) {
    (void) state;
    (void) handle;
    save_count++;
    return 0;
}

static void capture_row(int row) {
    int base = row * 6;
    output[base] = open_count;
    output[base + 1] = save_count;
    output[base + 2] = close_count;
    output[base + 3] = opened_save_name;
    output[base + 4] = opened_for_write;
    output[base + 5] = world_name_preserved;
}

static zoo_tick_retval advance_prompt(void) {
    zoo_call *call = game_state.call_stack.call;
    zoo_tick_retval result;
    if (call == NULL || call->type != CALLBACK) return ERROR;
    result = call->args.cb.func(&game_state, call->args.cb.arg);
    if (result == EXIT) zoo_call_pop(&game_state.call_stack);
    return result;
}

static zoo_tick_retval enter_prompt_key(uint16_t key) {
    zoo_ui_input_key(&game_state, &ui_state.input, key, true);
    zoo_ui_input_key(&game_state, &ui_state.input, key, false);
    return advance_prompt();
}

static void initialize_prompt(void) {
    memset(&game_state, 0, sizeof(game_state));
    memset(&io_driver, 0, sizeof(io_driver));
    memset(&io_handle, 0, sizeof(io_handle));
    memset(&video_driver, 0, sizeof(video_driver));
    video_driver.func_write = video_write;
    game_state.d_video = &video_driver;
    game_state.d_io = &io_driver;
    io_driver.func_open_file = open_test_file;
    zoo_ui_init(&ui_state, &game_state);
    allocation_arena_used = 0;
    game_state.game_state = GS_PLAY;
    set_text(game_state.saved_game_filename, "SAVED");
    set_text(game_state.world.info.name, "ORIGINAL");
}

static int request_game_save(void) {
    game_state.game_action_requested = ZOO_GAME_ACTION_SAVE_WORLD;
    zoo_ui_tick(&ui_state);
    return game_state.game_action_requested == ZOO_GAME_ACTION_NONE
        && game_state.call_stack.call != NULL;
}

int run_ui_save_callback_checks(void) {
    static const char save_name[] = "SAVED";
    static const char changed_save_name[] = "PLYSAVE";
    size_t i;

    initialize_prompt();
    reset_case();
    if (!request_game_save()) return 10;
    for (i = 0; save_name[i] != '\0'; i++) {
        if (enter_prompt_key((uint16_t) save_name[i]) != RETURN_NEXT_FRAME) return 11;
    }
    if (enter_prompt_key(ZOO_KEY_ENTER) != EXIT) return 12;
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(0);
    if (open_count != 1 || save_count != 1 || close_count != 1
        || !opened_save_name || !opened_for_write || !world_name_preserved
        || !text_equal(game_state.saved_game_filename, "SAVED")) return 1;

    initialize_prompt();
    reset_case();
    if (!request_game_save()) return 20;
    for (i = 0; i < 8; i++) {
        if (enter_prompt_key(ZOO_KEY_BACKSPACE) != RETURN_NEXT_FRAME) return 21;
    }
    if (enter_prompt_key(ZOO_KEY_ENTER) != EXIT) return 22;
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(1);
    if (open_count != 0 || save_count != 0 || close_count != 0 || !world_name_preserved
        || !text_equal(game_state.saved_game_filename, "SAVED")) return 2;

    initialize_prompt();
    reset_case();
    if (!request_game_save()) return 30;
    if (enter_prompt_key(ZOO_KEY_ESCAPE) != EXIT) return 31;
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(2);
    if (open_count != 0 || save_count != 0 || close_count != 0 || !world_name_preserved
        || !text_equal(game_state.saved_game_filename, "SAVED")) return 3;

    // The accepted name is the Pascal var parameter and becomes the next
    // prompt's default, independently of the pinned SAVED fixture above.
    initialize_prompt();
    reset_case();
    set_text(game_state.saved_game_filename, "OLDNAME");
    if (!request_game_save()) return 40;
    for (i = 0; changed_save_name[i] != '\0'; i++) {
        if (enter_prompt_key((uint16_t) changed_save_name[i]) != RETURN_NEXT_FRAME) return 41;
    }
    if (enter_prompt_key(ZOO_KEY_ENTER) != EXIT
        || !text_equal(game_state.saved_game_filename, "PLYSAVE")
        || !text_equal(opened_name, "PLYSAVE.SAV")
        || open_count != 1 || save_count != 1 || close_count != 1) return 42;

    return 0;
}

int32_t *ui_save_callback_output_ptr(void) {
    return output;
}
