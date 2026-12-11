#include <stddef.h>
#include <stdint.h>
#include <zoo.h>
#include <string.h>

#include "../../third_party/libzoo/src/libzoo/zoo_window_classic.c"

void zoo_window_close(zoo_text_window *window) { (void) window; }
bool zoo_window_open_file(zoo_io_driver *io, zoo_text_window *window, const char *filename) {
    (void) io; (void) window; (void) filename; return false;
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

char *strchr(const char *str, int value) {
    char match = (char) value;
    for (;;) {
        if (*str == match) return (char *) str;
        if (*str == '\0') return NULL;
        str++;
    }
}

static bool hyperlink(zoo_text_window *window, char *line) {
    zoo_state unused_state;
    return zoo_window_hyperlink(window, &unused_state, line);
}

/* The draw-only harness keeps this small indexing helper local so the
 * production classic-window renderer can be exercised without linking its
 * allocator and file-I/O paths. */
char *zoo_window_line_at(zoo_text_window *window, int pos) {
    if (pos >= 0 && pos < window->line_count) return window->lines[pos];
    return NULL;
}

uint8_t zoo_window_line_length_at(zoo_text_window *window, int pos) {
    if (pos < 0 || pos >= window->line_count) return 0;
    if (window->line_lengths != NULL) return window->line_lengths[pos];
    return (uint8_t) strlen(window->lines[pos]);
}

#define LABEL_CASES 4
#define LABEL_EVENT_CAPACITY 8192
static zoo_video_driver label_video;
static uint8_t label_screen[LABEL_CASES][4000];
static int16_t label_events[LABEL_CASES][LABEL_EVENT_CAPACITY * 4];
static int16_t label_event_counts[LABEL_CASES];
static int16_t label_results[LABEL_CASES * 3];
static char label_links[LABEL_CASES][21];
static int16_t label_capture_case = -1;

static void label_video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t chr) {
    int offset;
    (void) driver;
    if (label_capture_case < 0) return;
    if (x < 0 || x >= 80 || y < 0 || y >= 25) return;
    offset = (y * 80 + x) * 2;
    label_screen[label_capture_case][offset] = chr;
    label_screen[label_capture_case][offset + 1] = color;
    if (label_capture_case >= 0 && x >= 5 && x < 55 && y >= 3 && y <= 21) {
        int16_t count = label_event_counts[label_capture_case];
        if (count < LABEL_EVENT_CAPACITY) {
            int base = count * 4;
            label_events[label_capture_case][base] = x;
            label_events[label_capture_case][base + 1] = y;
            label_events[label_capture_case][base + 2] = color;
            label_events[label_capture_case][base + 3] = chr;
            label_event_counts[label_capture_case] = count + 1;
        }
    }
}

static int run_label_render_case(int case_index, char *target, int16_t expected_line_pos,
    bool expected_close, const char *expected_link) {
    zoo_text_window window;
    zoo_state state;
    char *lines[3];
    char mixed[] = ":MiXeD;Target";
    char prefix[] = ":PrefixRoom;Prefix target";
    int x, y, offset;
    bool should_close;

    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    if (case_index == 0 || case_index == 3) lines[0] = (char *) "!mIxEd;Open section";
    else if (case_index == 1) lines[0] = (char *) "!prefix;Open section";
    else lines[0] = (char *) "!absent;Open section";
    lines[1] = mixed;
    lines[2] = prefix;
    window.lines = lines;
    window.line_count = 3;
    window.line_pos = 0;
    window.hyperlink_as_select = case_index == 3;
    strncpy(window.title, "Label test", sizeof(window.title));
    memset(&label_video, 0, sizeof(label_video));
    label_video.func_write = label_video_write;
    state.d_video = &label_video;
    zoo_window_set_position(5, 3, 50, 19);
    label_event_counts[case_index] = 0;
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            label_screen[case_index][offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            label_screen[case_index][offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }

    label_capture_case = (int16_t) case_index;
    zoo_window_draw_text(&window, &state, false);
    should_close = hyperlink(&window, target);
    if (!should_close) zoo_window_draw_text(&window, &state, false);
    label_capture_case = -1;
    label_results[case_index * 3] = window.line_pos;
    label_results[case_index * 3 + 1] = should_close ? 1 : 0;
    label_results[case_index * 3 + 2] = label_event_counts[case_index];
    strncpy(label_links[case_index], window.hyperlink, sizeof(label_links[case_index]));
    if (window.line_pos != expected_line_pos) return 2;
    if (should_close != expected_close) return 4;
    if (strcmp(label_links[case_index], expected_link) != 0) return 5;
    if (label_event_counts[case_index] >= LABEL_EVENT_CAPACITY) return 3;
    return 0;
}

int run_window_label_render_checks(void) {
    char mixed_target[] = "!mIxEd;Open section";
    char prefix_target[] = "!prefix;Open section";
    char missing_target[] = "!absent;Open section";
    char select_target[] = "!mIxEd;Open section";
    int result = run_label_render_case(0, mixed_target, 1, false, "");
    if (result != 0) return result;
    result = run_label_render_case(1, prefix_target, 2, false, "");
    if (result != 0) return result;
    result = run_label_render_case(2, missing_target, 0, true, "");
    if (result != 0) return result;
    return run_label_render_case(3, select_target, 0, true, "mIxEd");
}

int16_t *window_label_render_results_ptr(void) { return label_results; }
int16_t *window_label_render_events_ptr(void) { return &label_events[0][0]; }
uint8_t *window_label_render_screens_ptr(void) { return &label_screen[0][0]; }
char *window_label_render_links_ptr(void) { return &label_links[0][0]; }

int run_window_label_checks(void) {
    zoo_text_window window;
    char *lines[3];
    char target[] = "!mIxEd;Open section";
    char prefix_target[] = "!prefix;Open section";
    char missing_target[] = "!absent;Open section";
    char *document[] = {":Start;Top", ":MiXeD;Target", ":PrefixRoom;Prefix target"};

    memset(&window, 0, sizeof(window));
    lines[0] = document[0]; lines[1] = document[1]; lines[2] = document[2];
    window.lines = lines;
    window.line_count = 3;

    if (hyperlink(&window, target) || window.line_pos != 1) return 1;
    if (hyperlink(&window, prefix_target) || window.line_pos != 2) return 2;
    if (!hyperlink(&window, missing_target) || window.line_pos != 2) return 3;

    window.hyperlink_as_select = true;
    if (!hyperlink(&window, target) || strcmp(window.hyperlink, "mIxEd") != 0) return 4;
    return 0;
}
