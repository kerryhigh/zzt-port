#include <stdint.h>
#include <stddef.h>

#include "zoo_internal.h"
#include "zoo_editor.h"

extern void *malloc(size_t size);
extern void *memcpy(void *destination, const void *source, size_t count);
extern void *memset(void *destination, int value, size_t count);

static bool zoo_editor_valid_cell(int16_t x, int16_t y) {
    return x >= 1 && x <= ZOO_BOARD_WIDTH && y >= 1 && y <= ZOO_BOARD_HEIGHT;
}

void zoo_editor_context_clear_clipboard(zoo_editor_context *context) {
    if (context == NULL) return;
    memset(&context->clipboard_stat, 0, sizeof(context->clipboard_stat));
    memset(&context->clipboard_tile, 0, sizeof(context->clipboard_tile));
    context->clipboard_valid = false;
    context->clipboard_has_stat = false;
}

void zoo_editor_context_init(zoo_editor_context *context) {
    if (context == NULL) return;
    memset(context, 0, sizeof(*context));
    zoo_editor_stat_settings_init(context);
}

void zoo_editor_set_active(zoo_state *state, bool active) {
    if (state == NULL) return;
    state->force_darkness_off = active;
    state->editor_mode_active = active;
}

void zoo_editor_stat_settings_init(zoo_editor_context *context) {
    if (context == NULL) return;
    for (int i = 0; i <= ZOO_MAX_ELEMENT; i++) {
        context->stat_settings[i].p1 = 4;
        context->stat_settings[i].p2 = 4;
        context->stat_settings[i].p3 = 0;
        context->stat_settings[i].step_x = 0;
        context->stat_settings[i].step_y = -1;
    }
    context->stat_settings[ZOO_E_OBJECT].p1 = 1;
    context->stat_settings[ZOO_E_BEAR].p1 = 8;
}

void zoo_editor_context_reset_modified(zoo_editor_context *context) {
    if (context != NULL) context->was_modified = false;
}

bool zoo_editor_context_was_modified(const zoo_editor_context *context) {
    return context != NULL && context->was_modified;
}

bool zoo_editor_context_has_clipboard(const zoo_editor_context *context) {
    return context != NULL && context->clipboard_valid;
}

bool zoo_editor_context_clipboard_has_stat(const zoo_editor_context *context) {
    return context != NULL && context->clipboard_has_stat;
}

int zoo_editor_get_board_name(const zoo_state *state, int16_t board_id,
        bool title_screen_is_none, uint8_t out_name[51]) {
    if (state == NULL || out_name == NULL) return ZOO_ERROR_INVAL;

    if (board_id == 0 && title_screen_is_none) {
        memset(out_name, 0, 51);
        out_name[0] = 4;
        memcpy(out_name + 1, "None", 4);
        return 0;
    }
    if (board_id == state->world.info.current_board) {
        const zoo_board *board = &state->board;
        if (board->io_name_valid) {
            out_name[0] = board->io_name_length;
            memcpy(out_name + 1, board->io_name_data, 50);
        } else {
            size_t length = 0;
            while (length < sizeof(board->name) - 1
                    && board->name[length] != '\0') length++;
            memset(out_name, 0, 51);
            out_name[0] = (uint8_t) length;
            memcpy(out_name + 1, board->name, length);
        }
        return 0;
    }

    if (board_id < 0 || board_id > state->world.board_count
            || board_id > ZOO_MAX_BOARD) {
        return ZOO_ERROR_INVAL;
    }

    if (state->world.board_data[board_id] == NULL
            || state->world.board_len[board_id] < 51) {
        return ZOO_ERROR_INVAL;
    }
    memcpy(out_name, state->world.board_data[board_id], 51);
    return 0;
}

bool zoo_editor_should_save_changed(const zoo_editor_context *context,
        bool prompt_accepted, bool escape_after_prompt) {
    return context != NULL && context->was_modified
            && prompt_accepted && !escape_after_prompt;
}

int zoo_editor_set_world_name(zoo_state *state, const uint8_t *file_name,
        int32_t file_name_length) {
    if (state == NULL || file_name_length < 0 || file_name_length > 50
            || (file_name_length > 0 && file_name == NULL)) {
        return ZOO_ERROR_INVAL;
    }

    const char *value = file_name_length == 0 ? "" : (const char *) file_name;
    zoo_io_pstring_assign_pascal(state->world.info.name,
            sizeof(state->world.info.name) - 1,
            state->world.info.io_name_data, &state->world.info.io_name_length,
            &state->world.info.io_name_valid, value, (size_t) file_name_length);
    return 0;
}

/* Turbo Pascal Val stores numeric prompt results into the declared field
   width. Preserve its low-byte/low-word wrap without relying on an
   implementation-defined signed narrowing conversion. */
static uint8_t pascal_integer_to_byte(int value) {
    return (uint8_t) ((uint32_t) value & UINT32_C(0xff));
}

static int16_t pascal_integer_to_int16(int value) {
    uint16_t bits = (uint16_t) (uint32_t) value;
    int32_t signed_value = bits <= INT16_MAX
            ? (int32_t) bits : (int32_t) bits - INT32_C(65536);
    return (int16_t) signed_value;
}

int zoo_editor_parse_pascal_val(const uint8_t *text, int32_t length,
        int32_t *out_value) {
    if (out_value == NULL || length < 0 || (length > 0 && text == NULL)) {
        return ZOO_ERROR_INVAL;
    }

    *out_value = 0;
    if (length == 0) return 1;

    int32_t position = 0;
    bool negative = false;
    if (text[position] == '+' || text[position] == '-') {
        negative = text[position] == '-';
        position++;
    }
    if (position == length) return length + 1;

    uint64_t magnitude = 0;
    const uint64_t limit = negative
            ? (uint64_t) INT32_MAX + UINT64_C(1)
            : (uint64_t) INT32_MAX;
    for (; position < length; position++) {
        uint8_t byte = text[position];
        if (byte < '0' || byte > '9') return position + 1;
        uint32_t digit = (uint32_t) (byte - '0');
        if (magnitude > (limit - digit) / UINT64_C(10)) {
            return position + 1;
        }
        magnitude = magnitude * UINT64_C(10) + digit;
    }

    if (negative) {
        if (magnitude == (uint64_t) INT32_MAX + UINT64_C(1)) {
            *out_value = INT32_MIN;
        } else {
            *out_value = -(int32_t) magnitude;
        }
    } else {
        *out_value = (int32_t) magnitude;
    }
    return 0;
}

int zoo_editor_update_board_info(zoo_state *state, zoo_editor_context *context,
        const uint8_t *name, int32_t name_length, int max_shots, int is_dark,
        int reenter_when_zapped, int north, int south, int west, int east,
        int time_limit_sec, bool mark_modified) {
    if (state == NULL || context == NULL || name == NULL
            || name_length < 0 || name_length > 50
            || (is_dark != 0 && is_dark != 1)
            || (reenter_when_zapped != 0 && reenter_when_zapped != 1)
            || north < 0 || north > 255 || south < 0 || south > 255
            || west < 0 || west > 255 || east < 0 || east > 255) {
        return ZOO_ERROR_INVAL;
    }
    zoo_board *board = &state->board;
    bool same_name = zoo_io_pstring_matches_pascal(board->name,
            sizeof(board->name) - 1, board->io_name_data, board->io_name_length,
            board->io_name_valid, (const char *) name, (size_t) name_length);
    if (!same_name) {
        for (int32_t i = 0; i < name_length; i++) {
            if (name[i] == '\0') return ZOO_ERROR_INVAL;
        }
        zoo_io_pstring_assign_pascal(board->name, sizeof(board->name) - 1,
                board->io_name_data, &board->io_name_length, &board->io_name_valid,
                (const char *) name, (size_t) name_length);
    }
    board->info.max_shots = pascal_integer_to_byte(max_shots);
    board->info.is_dark = is_dark != 0;
    board->info.reenter_when_zapped = reenter_when_zapped != 0;
    board->info.neighbor_boards[0] = (uint8_t) north;
    board->info.neighbor_boards[1] = (uint8_t) south;
    board->info.neighbor_boards[2] = (uint8_t) west;
    board->info.neighbor_boards[3] = (uint8_t) east;
    board->info.time_limit_sec = pascal_integer_to_int16(time_limit_sec);
    if (mark_modified) context->was_modified = true;
    return 0;
}

int zoo_editor_append_board(zoo_state *state, const uint8_t *name,
        int32_t name_length, int16_t *out_board_id) {
    if (state == NULL || name == NULL || out_board_id == NULL
            || name_length < 1 || name_length > 50
            || state->world.board_count >= ZOO_MAX_BOARD) {
        return ZOO_ERROR_INVAL;
    }
    for (int32_t i = 0; i < name_length; i++) {
        if (name[i] == '\0') return ZOO_ERROR_INVAL;
    }

    int result = zoo_board_close(state);
    if (result != 0) return result;

    /* Pascal EditorAppendBoard leaves the freshly-created board active. It
       does not serialize and reopen it here; BoardClose/WorldSave do that
       when the board is later left or the world is saved. */
    int16_t new_board = (int16_t) (state->world.board_count + 1);
    state->world.board_count = new_board;
    state->world.info.current_board = new_board;
    state->world.board_data[new_board] = NULL;
    state->world.board_len[new_board] = 0;
    state->world.board_external[new_board] = false;
    zoo_board_create(state);
    zoo_io_pstring_assign_pascal(state->board.name, sizeof(state->board.name) - 1,
            state->board.io_name_data, &state->board.io_name_length,
            &state->board.io_name_valid, (const char *) name, (size_t) name_length);

    state->error_value = 0;
    *out_board_id = new_board;
    return 0;
}

int zoo_editor_clear_board(zoo_state *state) {
    if (state == NULL) return ZOO_ERROR_INVAL;

    /* EditorLoop's 'Z' command removes stats in descending Pascal array order,
       then creates a fresh board. Keep this order because RemoveStat mutates
       the live stat array and cursor state. */
    for (int16_t i = state->board.stat_count; i >= 1; i--) {
        zoo_stat_remove(state, i);
    }
    zoo_board_create(state);
    state->error_value = 0;
    return 0;
}

static uint8_t zoo_editor_element_color(uint8_t element, uint8_t cursor_color) {
    uint8_t base = zoo_element_defs[element].color;
    if (base == ZOO_COLOR_CHOICE_ON_BLACK) return cursor_color;
    if (base == ZOO_COLOR_WHITE_ON_CHOICE) return (uint8_t) ((cursor_color * 0x10) - 0x71);
    if (base == ZOO_COLOR_CHOICE_ON_CHOICE) return (uint8_t) (((cursor_color - 8) * 0x11) + 8);
    return base;
}

int zoo_editor_prepare_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)) {
        return ZOO_ERROR_INVAL;
    }
    /* Pascal sets wasModified before BoardPrepareTileForPlacement, including
       attempts to overwrite the player tile that placement then rejects. */
    context->was_modified = true;
    return zoo_board_prepare_tile_for_placement(state, x, y) ? 0 : 1;
}

static int zoo_editor_place_normal(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color) {
    if (element != ZOO_E_PLAYER && zoo_element_defs[element].cycle != -1
            && state->board.stat_count >= ZOO_MAX_STAT) return 1;
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;

    if (element == ZOO_E_PLAYER) {
        zoo_stat_move(state, 0, x, y);
    } else if (zoo_element_defs[element].cycle == -1) {
        state->board.tiles[x][y].element = element;
        state->board.tiles[x][y].color = zoo_editor_element_color(element, cursor_color);
    } else {
        zoo_stat defaults = zoo_stat_template_default;
        const zoo_element_def *definition = &zoo_element_defs[element];
        if (definition->param1_name[0] != '\0') defaults.p1 = context->stat_settings[element].p1;
        if (definition->param2_name[0] != '\0' || definition->param_bullet_type_name[0] != '\0') {
            defaults.p2 = context->stat_settings[element].p2;
        }
        if (definition->param_board_name[0] != '\0') defaults.p3 = context->stat_settings[element].p3;
        if (definition->param_dir_name[0] != '\0') {
            defaults.step_x = context->stat_settings[element].step_x;
            defaults.step_y = context->stat_settings[element].step_y;
        }
        zoo_stat_add(state, x, y, element, zoo_editor_element_color(element, cursor_color),
                zoo_element_defs[element].cycle, &defaults);
    }
    return 0;
}

int zoo_editor_place_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool pattern_color) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)
            || element > ZOO_MAX_ELEMENT) return ZOO_ERROR_INVAL;
    if (!pattern_color || zoo_element_defs[element].cycle != -1) {
        return zoo_editor_place_normal(state, context, x, y, element, cursor_color);
    }
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    state->board.tiles[x][y].element = element;
    state->board.tiles[x][y].color = cursor_color;
    return 0;
}

int zoo_editor_plot_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool pattern_color) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)
            || element > ZOO_MAX_ELEMENT) return ZOO_ERROR_INVAL;
    if (state->board.tiles[x][y].element == ZOO_E_EMPTY) {
        return zoo_editor_place_tile(state, context, x, y, element, cursor_color,
                pattern_color);
    }
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    state->board.tiles[x][y].element = ZOO_E_EMPTY;
    return 0;
}

int zoo_editor_copy_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)) {
        return ZOO_ERROR_INVAL;
    }
    zoo_tile copied_tile = state->board.tiles[x][y];
    zoo_stat copied_stat;
    memset(&copied_stat, 0, sizeof(copied_stat));
    bool copied_has_stat = false;
    int16_t stat_id = zoo_stat_get_id(state, x, y);
    if (stat_id >= 0) {
        const zoo_stat *source = &state->board.stats[stat_id];
        if (source->data_len < 0 || (source->data_len > 0 && source->data == NULL)) {
            return ZOO_ERROR_INVAL;
        }
        copied_stat = *source;
#ifdef ZOO_USE_LABEL_CACHE
        copied_stat.label_cache = NULL;
        copied_stat.label_cache_size = 0;
#ifdef ZOO_NO_OBJECT_CODE_WRITES
        copied_stat.label_cache_chr2 = 0;
#endif
#endif
        copied_has_stat = true;
    }
    zoo_editor_context_clear_clipboard(context);
    context->clipboard_tile = copied_tile;
    context->clipboard_stat = copied_stat;
    context->clipboard_valid = true;
    context->clipboard_has_stat = copied_has_stat;
    return 0;
}

int zoo_editor_paste_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)) {
        return ZOO_ERROR_INVAL;
    }
    if (!context->clipboard_valid) return 2;
    if (context->clipboard_has_stat && state->board.stat_count >= ZOO_MAX_STAT) return 1;
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    if (context->clipboard_has_stat) {
        zoo_stat_add(state, x, y, context->clipboard_tile.element,
                context->clipboard_tile.color, context->clipboard_stat.cycle,
                &context->clipboard_stat);
    } else {
        state->board.tiles[x][y] = context->clipboard_tile;
    }
    return 0;
}

int zoo_editor_place_clipboard_pattern(zoo_state *state,
        zoo_editor_context *context, int16_t x, int16_t y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)) {
        return ZOO_ERROR_INVAL;
    }
    if (context->clipboard_valid) return zoo_editor_paste_tile(state, context, x, y);
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    state->board.tiles[x][y].element = ZOO_E_EMPTY;
    state->board.tiles[x][y].color = 0x0f;
    return 0;
}

int zoo_editor_plot_clipboard_pattern(zoo_state *state,
        zoo_editor_context *context, int16_t x, int16_t y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)) {
        return ZOO_ERROR_INVAL;
    }
    uint8_t element = state->board.tiles[x][y].element;
    if (element == ZOO_E_EMPTY
            || (zoo_element_defs[element].placeable_on_top && context->clipboard_has_stat)) {
        return zoo_editor_place_clipboard_pattern(state, context, x, y);
    }
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    state->board.tiles[x][y].element = ZOO_E_EMPTY;
    return 0;
}

int zoo_editor_place_text(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t character, uint8_t cursor_color) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)
            || character < 32 || character >= 128 || cursor_color < 9 || cursor_color > 15) {
        return ZOO_ERROR_INVAL;
    }
    int result = zoo_editor_prepare_tile(state, context, x, y);
    if (result != 0) return result;
    state->board.tiles[x][y].element = (uint8_t) (ZOO_E_TEXT_MIN + cursor_color - 9);
    state->board.tiles[x][y].color = character;
    return 0;
}

int zoo_editor_update_stat(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, int p1, int p2, int p3, int step_x, int step_y) {
    if (state == NULL || context == NULL || !zoo_editor_valid_cell(x, y)
            || p1 < 0 || p1 > 255 || p2 < 0 || p2 > 255 || p3 < 0 || p3 > 255
            || step_x < -1 || step_x > 1 || step_y < -1 || step_y > 1
            || (step_x != 0 && step_y != 0)) return ZOO_ERROR_INVAL;
    int16_t stat_id = zoo_stat_get_id(state, x, y);
    if (stat_id <= 0) return ZOO_ERROR_INVAL;
    uint8_t element_id = state->board.tiles[x][y].element;
    const zoo_element_def *element = &zoo_element_defs[element_id];
    zoo_stat *stat = &state->board.stats[stat_id];
    stat->p1 = (uint8_t) p1;
    stat->p2 = (uint8_t) p2;
    stat->p3 = (uint8_t) p3;
    stat->step_x = (int16_t) step_x;
    stat->step_y = (int16_t) step_y;
    if (element->param1_name[0] != '\0') context->stat_settings[element_id].p1 = stat->p1;
    if (element->param2_name[0] != '\0' || element->param_bullet_type_name[0] != '\0') {
        context->stat_settings[element_id].p2 = stat->p2;
    }
    if (element->param_board_name[0] != '\0') context->stat_settings[element_id].p3 = stat->p3;
    if (element->param_dir_name[0] != '\0') {
        context->stat_settings[element_id].step_x = stat->step_x;
        context->stat_settings[element_id].step_y = stat->step_y;
    }
    return 0;
}

int zoo_editor_update_stat_text(zoo_state *state, int16_t x, int16_t y,
        const uint8_t *replacement, int32_t length) {
    if (state == NULL || !zoo_editor_valid_cell(x, y) || length < 0 || length > 32767
            || (length > 0 && replacement == NULL)) return ZOO_ERROR_INVAL;
    int16_t stat_id = zoo_stat_get_id(state, x, y);
    if (stat_id <= 0) return ZOO_ERROR_INVAL;
    uint8_t element_id = state->board.tiles[x][y].element;
    if (zoo_element_defs[element_id].param_text_name[0] == '\0') return ZOO_ERROR_INVAL;

    char *replacement_copy = NULL;
    if (length > 0) {
        replacement_copy = (char *) malloc((size_t) length);
        if (replacement_copy == NULL) return ZOO_ERROR_NOMEM;
        memcpy(replacement_copy, replacement, (size_t) length);
    }

    zoo_stat *stat = &state->board.stats[stat_id];
    char *old_data = stat->data;
    bool shared = false;
    if (old_data != NULL) {
        for (int i = 1; i <= state->board.stat_count; i++) {
            if (i != stat_id && state->board.stats[i].data == old_data) {
                shared = true;
                break;
            }
        }
    }
    if (!shared && stat->data_in_heap) {
        zoo_board_data_heap_release(&state->board, old_data, 0);
    }
    if (shared) stat->data = NULL;
    zoo_stat_free(stat);
    stat->data = replacement_copy;
    stat->data_len = (int16_t) length;
    stat->data_in_heap = false;
    stat->data_heap_offset = 0;
    stat->data_is_opaque = false;
    stat->data_cleared_by_heap_reset = false;
    stat->data_reuse_pending = false;
    stat->data_reuse_order = 0;
    return 0;
}

int zoo_editor_copy_stat_data_to_window(zoo_state *state, int16_t stat_id,
        zoo_text_window *window, bool has_lookahead, uint8_t lookahead) {
    zoo_stat *stat;
    uint8_t line[255];
    uint16_t line_length = 0;
    int32_t i;

    if (state == NULL || window == NULL || stat_id < 0
            || stat_id > state->board.stat_count) return ZOO_ERROR_INVAL;

    stat = &state->board.stats[stat_id];
    if (stat->data_len > 0 && (stat->data == NULL || stat->data_is_opaque)) {
        return ZOO_ERROR_INVAL;
    }

    /* TextWindowInitState sets Pascal's LinePos to one. This API stores the
       same first-line position in LibZoo's zero-based window convention. */
    window->line_count = 0;
    window->line_pos = 0;
    if (stat->data_len < 0) return 0;

    /* GAME.PAS intentionally loops through DataLen inclusive. The final
       byte is a controlled stand-in for the original allocator-dependent
       one-past read; unknown memory is never read from the host pointer. */
    for (i = 0; i <= (int32_t) stat->data_len; i++) {
        uint8_t value = (i < stat->data_len)
                ? (uint8_t) stat->data[i]
                : (has_lookahead ? lookahead : 0);
        if (value == 13) {
            zoo_window_append_pascal_bytes(state, window, line,
                    (uint8_t) line_length);
            line_length = 0;
        } else if (line_length < sizeof(line)) {
            line[line_length++] = value;
        }
    }
    return 0;
}

int zoo_editor_flood_fill(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool use_clipboard, bool pattern_color) {
    if (state == NULL || context == NULL
            || x < 1 || x > ZOO_BOARD_WIDTH
            || y < 1 || y > ZOO_BOARD_HEIGHT
            || element > ZOO_MAX_ELEMENT
            || (!use_clipboard && element == ZOO_E_PLAYER)
            || (use_clipboard && !zoo_editor_context_has_clipboard(context))) {
        return ZOO_ERROR_INVAL;
    }

    static const int16_t dx[4] = {0, 0, -1, 1};
    static const int16_t dy[4] = {-1, 1, 0, 0};
    /* Pascal uses 256 integer positions and byte queue counters. */
    uint8_t queue_x[256] = {0};
    uint8_t queue_y[256] = {0};
    uint8_t to_fill = 1;
    uint8_t filled = 0;
    int changed = 0;
    zoo_tile source = state->board.tiles[x][y];

    while (to_fill != filled) {
        int16_t cell_x = x;
        int16_t cell_y = y;
        zoo_tile before = state->board.tiles[cell_x][cell_y];
        int result = use_clipboard
                ? zoo_editor_paste_tile(state, context, cell_x, cell_y)
                : zoo_editor_place_tile(state, context, cell_x, cell_y,
                        element, cursor_color, pattern_color);
        if (result < 0) return result;

        zoo_tile after = state->board.tiles[cell_x][cell_y];
        if (result == 0 && (before.element != after.element
                || before.color != after.color)) {
            changed++;
            for (int i = 0; i < 4; i++) {
                int16_t next_x = cell_x + dx[i];
                int16_t next_y = cell_y + dy[i];
                if (next_x < 0 || next_x > ZOO_BOARD_WIDTH + 1
                        || next_y < 0 || next_y > ZOO_BOARD_HEIGHT + 1) {
                    continue;
                }
                zoo_tile candidate = state->board.tiles[next_x][next_y];
                if (candidate.element == source.element
                        && (source.element == ZOO_E_EMPTY
                                || candidate.color == source.color)) {
                    queue_x[to_fill] = (uint8_t) next_x;
                    queue_y[to_fill] = (uint8_t) next_y;
                    to_fill = (uint8_t) (to_fill + 1u);
                }
            }
        }

        filled = (uint8_t) (filled + 1u);
        x = queue_x[filled];
        y = queue_y[filled];
    }

    return changed;
}
