#ifndef ZOO_EDITOR_H
#define ZOO_EDITOR_H

#include <stddef.h>
#include <stdint.h>
#include "zoo.h"

typedef struct {
    uint8_t p1, p2, p3;
    int16_t step_x, step_y;
} zoo_editor_stat_setting;

/* Per-editor-session state shared by every frontend. */
typedef struct {
    bool was_modified;
    bool clipboard_valid;
    bool clipboard_has_stat;
    zoo_tile clipboard_tile;
    zoo_stat clipboard_stat;
    zoo_editor_stat_setting stat_settings[ZOO_MAX_ELEMENT + 1];
} zoo_editor_context;

void zoo_editor_context_init(zoo_editor_context *context);
void zoo_editor_stat_settings_init(zoo_editor_context *context);
/* Match InitElementsEditor/InitElementsGame's darkness and Invisible-glyph mode. */
void zoo_editor_set_active(zoo_state *state, bool active);
void zoo_editor_context_clear_clipboard(zoo_editor_context *context);
void zoo_editor_context_reset_modified(zoo_editor_context *context);
bool zoo_editor_context_was_modified(const zoo_editor_context *context);
bool zoo_editor_context_has_clipboard(const zoo_editor_context *context);
bool zoo_editor_context_clipboard_has_stat(const zoo_editor_context *context);

/* Reproduce Turbo Pascal Val for an editor numeric prompt. Returns zero when
   the whole decimal string is valid, a positive 1-based error position for
   malformed/overflow input, or ZOO_ERROR_INVAL for an invalid API call. The
   Pascal destination is zeroed when Val reports an error. */
int zoo_editor_parse_pascal_val(const uint8_t *text, int32_t length,
        int32_t *out_value);
int zoo_editor_update_board_info(zoo_state *state, zoo_editor_context *context,
        const uint8_t *name, int32_t name_length, int max_shots, int is_dark,
        int reenter_when_zapped, int north, int south, int west, int east,
        int time_limit_sec, bool mark_modified);
int zoo_editor_append_board(zoo_state *state, const uint8_t *name,
        int32_t name_length, int16_t *out_board_id);
/* Return EditorGetBoardName as a Pascal short-string record: length byte plus
   50 payload bytes. Inactive board records are copied byte-for-byte. */
int zoo_editor_get_board_name(const zoo_state *state, int16_t board_id,
        bool title_screen_is_none, uint8_t out_name[51]);
/* EditorAskSaveChanged's nested save gate. The prompt itself is frontend I/O. */
bool zoo_editor_should_save_changed(const zoo_editor_context *context,
        bool prompt_accepted, bool escape_after_prompt);
/* Assign LoadedGameFileName (Pascal string[50]) to World.Info.Name (string[20]). */
int zoo_editor_set_world_name(zoo_state *state, const uint8_t *file_name,
        int32_t file_name_length);
int zoo_editor_clear_board(zoo_state *state);
int zoo_editor_prepare_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y);
int zoo_editor_place_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool pattern_color);
int zoo_editor_plot_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool pattern_color);
int zoo_editor_copy_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y);
int zoo_editor_paste_tile(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y);
int zoo_editor_place_clipboard_pattern(zoo_state *state,
        zoo_editor_context *context, int16_t x, int16_t y);
int zoo_editor_plot_clipboard_pattern(zoo_state *state,
        zoo_editor_context *context, int16_t x, int16_t y);
int zoo_editor_place_text(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t character, uint8_t cursor_color);
int zoo_editor_update_stat(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, int p1, int p2, int p3,
        int step_x, int step_y);
int zoo_editor_update_stat_text(zoo_state *state, int16_t x, int16_t y,
        const uint8_t *replacement, int32_t length);
/* Reconstruct GAME.PAS CopyStatDataToTextWindow's inclusive Data[0..DataLen]
   scan. `has_lookahead`/`lookahead` model the byte Pascal reads just beyond
   the declared script length; pass false when allocator state cannot define
   that byte, in which case the unknown value is normalized to zero. The
   destination must be a fresh or closed window, as with TextWindowInitState. */
int zoo_editor_copy_stat_data_to_window(zoo_state *state, int16_t stat_id,
        zoo_text_window *window, bool has_lookahead, uint8_t lookahead);

/*
 * Fill the connected component containing (x, y), preserving the original
 * ZZT editor's 256-entry byte-indexed queue and traversal order. The tile
 * mutation is selected by the original editor mode: clipboard paste, normal
 * placement, or pattern-color placement.
 * The return value is the number of applied tile changes, or ZOO_ERROR_*.
 */
int zoo_editor_flood_fill(zoo_state *state, zoo_editor_context *context,
        int16_t x, int16_t y, uint8_t element, uint8_t cursor_color,
        bool use_clipboard, bool pattern_color);

#endif
