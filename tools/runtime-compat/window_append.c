#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <zoo.h>

/* A bounded, deterministic allocator keeps this harness independent of host
 * allocation layout while exercising LibZoo's real append/realloc routines. */
#define APPEND_ARENA_SIZE 16384
#define APPEND_ALLOCATION_CAPACITY 128
#define APPEND_CASES 4
#define APPEND_EVENT_CAPACITY 8192

typedef union {
    uint64_t alignment;
    uint8_t bytes[APPEND_ARENA_SIZE];
} append_arena;

typedef struct {
    void *pointer;
    size_t size;
    int active;
} append_allocation;

static append_arena arena;
static append_allocation allocations[APPEND_ALLOCATION_CAPACITY];
static size_t arena_used;
static size_t allocation_count;

void *malloc(size_t size) {
    size_t aligned;
    void *result;
    if (size == 0) size = 1;
    if (allocation_count >= APPEND_ALLOCATION_CAPACITY) return NULL;
    aligned = (arena_used + 7u) & ~(size_t) 7u;
    if (aligned > APPEND_ARENA_SIZE || size > APPEND_ARENA_SIZE - aligned) return NULL;
    result = &arena.bytes[aligned];
    arena_used = aligned + size;
    allocations[allocation_count].pointer = result;
    allocations[allocation_count].size = size;
    allocations[allocation_count].active = 1;
    allocation_count++;
    return result;
}

void free(void *pointer) {
    size_t i;
    if (pointer == NULL) return;
    for (i = allocation_count; i > 0; i--) {
        append_allocation *item = &allocations[i - 1];
        if (item->pointer == pointer && item->active) {
            item->active = 0;
            return;
        }
    }
}

void *realloc(void *pointer, size_t size) {
    size_t i, old_size = 0;
    void *replacement;
    if (pointer == NULL) return malloc(size);
    if (size == 0) {
        free(pointer);
        return NULL;
    }
    for (i = allocation_count; i > 0; i--) {
        append_allocation *item = &allocations[i - 1];
        if (item->pointer == pointer && item->active) {
            old_size = item->size;
            break;
        }
    }
    if (old_size == 0) return NULL;
    replacement = malloc(size);
    if (replacement == NULL) return NULL;
    memcpy(replacement, pointer, old_size < size ? old_size : size);
    free(pointer);
    return replacement;
}

void *memcpy(void *destination, const void *source, size_t count) {
    uint8_t *out = (uint8_t *) destination;
    const uint8_t *in = (const uint8_t *) source;
    size_t i;
    for (i = 0; i < count; i++) out[i] = in[i];
    return destination;
}

void *memset(void *destination, int value, size_t count) {
    uint8_t *out = (uint8_t *) destination;
    size_t i;
    for (i = 0; i < count; i++) out[i] = (uint8_t) value;
    return destination;
}

size_t strlen(const char *text) {
    size_t length = 0;
    while (text[length] != '\0') length++;
    return length;
}

char *strncpy(char *destination, const char *source, size_t count) {
    size_t i;
    for (i = 0; i < count && source[i] != '\0'; i++) destination[i] = source[i];
    for (; i < count; i++) destination[i] = '\0';
    return destination;
}

char *strchr(const char *text, int value) {
    char match = (char) value;
    for (;;) {
        if (*text == match) return (char *) text;
        if (*text == '\0') return NULL;
        text++;
    }
}

int strcasecmp(const char *left, const char *right) {
    unsigned char a, b;
    while (*left != '\0' && *right != '\0') {
        a = (unsigned char) *left++;
        b = (unsigned char) *right++;
        if (a >= 'A' && a <= 'Z') a = (unsigned char) (a - 'A' + 'a');
        if (b >= 'A' && b <= 'Z') b = (unsigned char) (b - 'A' + 'a');
        if (a != b) return (int) a - (int) b;
    }
    return (unsigned char) *left - (unsigned char) *right;
}

void qsort(void *base, size_t count, size_t size, int (*compare)(const void *, const void *)) {
    uint8_t item[sizeof(void *)];
    uint8_t *bytes = (uint8_t *) base;
    size_t i, j;
    if (size > sizeof(item)) return;
    for (i = 1; i < count; i++) {
        memcpy(item, bytes + i * size, size);
        j = i;
        while (j > 0 && compare(bytes + (j - 1) * size, item) > 0) {
            memcpy(bytes + j * size, bytes + (j - 1) * size, size);
            j--;
        }
        memcpy(bytes + j * size, item, size);
    }
}

#include "../../third_party/libzoo/src/libzoo/zoo_window_classic.c"
#include "../../third_party/libzoo/src/libzoo/zoo_window.c"

/* The probe does not create Pascal heap aliases; close therefore reaches this
 * no-op only behind its null-alias guard. */
void zoo_board_data_heap_release(zoo_board *board, char *data, uint32_t reuse_order) {
    (void) board;
    (void) data;
    (void) reuse_order;
}

static zoo_video_driver append_video;
static uint8_t append_screens[APPEND_CASES][4000];
static int16_t append_events[APPEND_CASES][APPEND_EVENT_CAPACITY * 4];
static int16_t append_results[APPEND_CASES * 5];
static int16_t append_event_counts[APPEND_CASES];
static int16_t append_capture_case = -1;

static void append_video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t chr) {
    int offset;
    int16_t count;
    (void) driver;
    if (append_capture_case < 0 || x < 0 || x >= 80 || y < 0 || y >= 25) return;
    offset = (y * 80 + x) * 2;
    append_screens[append_capture_case][offset] = chr;
    append_screens[append_capture_case][offset + 1] = color;
    if (x < 5 || x >= 55 || y < 3 || y > 21) return;
    count = append_event_counts[append_capture_case];
    if (count >= APPEND_EVENT_CAPACITY) return;
    append_events[append_capture_case][count * 4] = x;
    append_events[append_capture_case][count * 4 + 1] = y;
    append_events[append_capture_case][count * 4 + 2] = color;
    append_events[append_capture_case][count * 4 + 3] = chr;
    append_event_counts[append_capture_case] = count + 1;
}

static int run_append_case(int case_index, const char *case_name) {
    zoo_text_window window;
    zoo_state state;
    char full_line[52];
    char over_limit_line[52];
    int x, y, offset, i;
    int base = case_index * 5;

    arena_used = 0;
    allocation_count = 0;
    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    memset(&append_video, 0, sizeof(append_video));
    append_video.func_write = append_video_write;
    state.d_video = &append_video;
    strncpy(window.title, "Append test", sizeof(window.title));
    zoo_window_set_position(5, 3, 50, 19);

    for (i = 0; i < 48; i++) full_line[i] = (char) ('A' + ((i + 1) % 26));
    full_line[48] = (char) 128;
    full_line[49] = (char) 255;
    full_line[50] = '\0';
    memcpy(over_limit_line, full_line, 50);
    over_limit_line[50] = '!';
    over_limit_line[51] = '\0';

    if (case_index == 0) {
        zoo_window_append(&window, "");
    } else if (case_index == 1) {
        zoo_window_append(&window, full_line);
    } else if (case_index == 2) {
        zoo_window_append(&window, over_limit_line);
    } else {
        zoo_window_append(&window, "First line");
        zoo_window_append(&window, "$Centered");
        zoo_window_append(&window, "Last line");
        window.line_pos = 1;
    }

    append_event_counts[case_index] = 0;
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            append_screens[case_index][offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            append_screens[case_index][offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }
    append_capture_case = (int16_t) case_index;
    zoo_window_draw_text(&window, &state, false);
    append_capture_case = -1;

    if (window.line_count <= 0 || append_event_counts[case_index] >= APPEND_EVENT_CAPACITY) return 1;
    append_results[base] = window.line_count;
    append_results[base + 1] = window.line_pos;
    append_results[base + 2] = (int16_t) strlen(window.lines[window.line_count - 1]);
    append_results[base + 3] = append_results[base + 2] == 0 ? 0 : (uint8_t) window.lines[window.line_count - 1][append_results[base + 2] - 1];
    append_results[base + 4] = append_event_counts[case_index];
    (void) case_name;
    zoo_window_close(&window);
    return 0;
}

static int run_append_sort_metadata_check(void) {
    zoo_text_window window;
    static const char *expected_lines[3] = {"A", "Middle", "Zulu"};
    static const uint8_t expected_lengths[3] = {1, 6, 4};
    int i, j;
    memset(&window, 0, sizeof(window));
    zoo_window_append(&window, "Zulu");
    zoo_window_append(&window, "A");
    zoo_window_append(&window, "Middle");
    zoo_window_sort(NULL, &window);
    for (i = 0; i < 3; i++) {
        bool differs = zoo_window_line_length_at(&window, i) != expected_lengths[i];
        for (j = 0; j < expected_lengths[i] && !differs; j++) {
            if (window.lines[i][j] != expected_lines[i][j]) differs = true;
        }
        if (window.lines[i][expected_lengths[i]] != '\0' || differs) {
            zoo_window_close(&window);
            return i + 1;
        }
    }
    zoo_window_close(&window);
    return 0;
}

int run_window_append_checks(void) {
    static const char *case_names[APPEND_CASES] = {"empty", "full50", "over50", "multiple"};
    int i;
    for (i = 0; i < APPEND_CASES; i++) {
        int status = run_append_case(i, case_names[i]);
        if (status != 0) return status;
    }
    return run_append_sort_metadata_check();
}

static int run_window_line_case(int case_index) {
    zoo_text_window window;
    zoo_state state;
    int x, y, offset, base = case_index * 5;

    arena_used = 0;
    allocation_count = 0;
    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    memset(&append_video, 0, sizeof(append_video));
    append_video.func_write = append_video_write;
    state.d_video = &append_video;
    strncpy(window.title, "Line test", sizeof(window.title) - 1);
    zoo_window_set_position(5, 3, 50, 19);
    zoo_window_append(&window, "!Open;Leave");
    zoo_window_append(&window, ":Topic;Explanation");
    window.line_pos = 0;
    window.viewing_file = case_index == 2;

    append_event_counts[case_index] = 0;
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            append_screens[case_index][offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            append_screens[case_index][offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }

    append_capture_case = (int16_t) case_index;
    zoo_window_draw_text(&window, &state, case_index == 0);
    append_capture_case = -1;
    if (append_event_counts[case_index] >= APPEND_EVENT_CAPACITY) {
        zoo_window_close(&window);
        return 1;
    }

    append_results[base] = window.line_count;
    append_results[base + 1] = window.line_pos;
    append_results[base + 2] = case_index == 0 ? 1 : 0;
    append_results[base + 3] = case_index == 2 ? 1 : 0;
    append_results[base + 4] = append_event_counts[case_index];
    zoo_window_close(&window);
    return 0;
}

int run_window_line_checks(void) {
    int i;
    for (i = 0; i < 3; i++) {
        int status = run_window_line_case(i);
        if (status != 0) return status;
    }
    return 0;
}

int16_t *window_append_results_ptr(void) { return append_results; }
int16_t *window_append_events_ptr(void) { return &append_events[0][0]; }
uint8_t *window_append_screens_ptr(void) { return &append_screens[0][0]; }
