#include <stddef.h>
#include <stdint.h>
#include "../../third_party/libzoo/src/ui/zoo_ui.c"

static zoo_ui_state ui_state;
static zoo_state game_state;
static zoo_io_driver io_driver;
static zoo_io_handle io_handle;
static int open_count;
static int save_count;
static int close_count;
static int opened_for_write;
static int opened_save_name;
static int world_name_preserved;
static char opened_name[ZOO_PATH_MAX + 1];
static int32_t output[18];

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

int run_ui_save_callback_checks(void) {
    ui_state.zoo = &game_state;
    game_state.d_io = &io_driver;
    io_driver.func_open_file = open_test_file;
    set_text(game_state.world.info.name, "ORIGINAL");

    reset_case();
    zoo_ui_save_world_cb(&ui_state, "SAVED", true);
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(0);
    if (open_count != 1 || save_count != 1 || close_count != 1
        || !opened_save_name || !opened_for_write || !world_name_preserved) return 1;

    reset_case();
    set_text(game_state.world.info.name, "ORIGINAL");
    zoo_ui_save_world_cb(&ui_state, "", true);
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(1);
    if (open_count != 0 || save_count != 0 || close_count != 0 || !world_name_preserved) return 2;

    reset_case();
    set_text(game_state.world.info.name, "ORIGINAL");
    zoo_ui_save_world_cb(&ui_state, "CANCEL", false);
    world_name_preserved = text_equal(game_state.world.info.name, "ORIGINAL");
    capture_row(2);
    if (open_count != 0 || save_count != 0 || close_count != 0 || !world_name_preserved) return 3;

    return 0;
}

int32_t *ui_save_callback_output_ptr(void) {
    return output;
}
