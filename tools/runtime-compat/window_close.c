/* Reuse the focused window harness's bounded allocator and actual classic
 * text-window source, then link LibZoo's real display-store/restore routines. */
#include "window_append.c"
#include "../../build/runtime-compatibility/window_display_production.inc"

/* The extracted restore routine retains its no-snapshot fallback branch, but
 * this probe always supplies a real display snapshot and never reaches it. */
void zoo_board_draw_tile(zoo_state *state, int16_t x, int16_t y) {
    (void) state;
    (void) x;
    (void) y;
}

#define CLOSE_FRAMES 10
#define CLOSE_EVENT_CAPACITY 4096

static uint8_t close_screen[4000];
static uint8_t close_open_screen[4000];
static uint8_t close_frame_screens[CLOSE_FRAMES][4000];
static int16_t close_events[CLOSE_EVENT_CAPACITY * 4];
static int16_t close_frame_event_counts[CLOSE_FRAMES];
static int16_t close_event_count;
static int16_t close_capture_enabled;

#define OPEN_FRAMES 10
#define OPEN_EVENT_CAPACITY 4096

static uint8_t open_screen[4000];
static uint8_t open_frame_screens[OPEN_FRAMES][4000];
static int16_t open_events[OPEN_EVENT_CAPACITY * 4];
static int16_t open_frame_event_counts[OPEN_FRAMES];
static int16_t open_event_count;
static int16_t open_capture_enabled;

static void close_video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t chr) {
    int offset;
    (void) driver;
    if (x < 0 || x >= 80 || y < 0 || y >= 25) return;
    offset = (y * 80 + x) * 2;
    close_screen[offset] = chr;
    close_screen[offset + 1] = color;
    if (!close_capture_enabled || x < 5 || x >= 55 || y < 3 || y > 21) return;
    if (close_event_count < CLOSE_EVENT_CAPACITY) {
        int base = close_event_count * 4;
        close_events[base] = x;
        close_events[base + 1] = y;
        close_events[base + 2] = color;
        close_events[base + 3] = chr;
        close_event_count++;
    }
}

static void close_video_read(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t *color, uint8_t *chr) {
    int offset;
    (void) driver;
    offset = (y * 80 + x) * 2;
    *chr = close_screen[offset];
    *color = close_screen[offset + 1];
}

static void open_video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t chr) {
    int offset;
    (void) driver;
    if (x < 0 || x >= 80 || y < 0 || y >= 25) return;
    offset = (y * 80 + x) * 2;
    open_screen[offset] = chr;
    open_screen[offset + 1] = color;
    if (!open_capture_enabled || x < 5 || x >= 55 || y < 3 || y > 21) return;
    if (open_event_count < OPEN_EVENT_CAPACITY) {
        int base = open_event_count * 4;
        open_events[base] = x;
        open_events[base + 1] = y;
        open_events[base + 2] = color;
        open_events[base + 3] = chr;
        open_event_count++;
    }
}

static void reset_original_screen(void) {
    int x, y, offset;
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            close_screen[offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            close_screen[offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }
}

int run_window_close_checks(void) {
    zoo_text_window window;
    zoo_state state;
    zoo_video_driver video;
    int frame;
    int16_t event_start;

    arena_used = 0;
    allocation_count = 0;
    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    memset(&video, 0, sizeof(video));
    video.func_write = close_video_write;
    video.func_read = close_video_read;
    state.d_video = &video;
    zoo_window_set_position(5, 3, 50, 19);
    reset_original_screen();

    /* Capture the original background through LibZoo's production display
     * snapshot routine, then supply the compiled-Pascal open-window image. */
    window.screen_copy = zoo_store_display(&state, 5, 3, 50, 19);
    if (window.screen_copy == NULL) return 1;
    memcpy(close_screen, close_open_screen, sizeof(close_screen));

    close_event_count = 0;
    close_capture_enabled = 1;
    for (frame = 0; frame < CLOSE_FRAMES; frame++) {
        window.counter = (int8_t) frame;
        event_start = close_event_count;
        zoo_window_draw_close(&window, &state);
        close_frame_event_counts[frame] = (int16_t) (close_event_count - event_start);
        memcpy(close_frame_screens[frame], close_screen, sizeof(close_screen));
    }
    close_capture_enabled = 0;
    if (close_event_count >= CLOSE_EVENT_CAPACITY) return 2;
    zoo_free_display(&state, window.screen_copy);
    window.screen_copy = NULL;
    return 0;
}

int run_window_open_checks(void) {
    zoo_text_window window;
    zoo_state state;
    zoo_video_driver video;
    int frame, x, y, offset;
    int16_t event_start;

    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    memset(&video, 0, sizeof(video));
    video.func_write = open_video_write;
    state.d_video = &video;
    zoo_window_set_position(5, 3, 50, 19);
    strncpy(window.title, "Restore test", sizeof(window.title) - 1);
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            open_screen[offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            open_screen[offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }

    open_event_count = 0;
    open_capture_enabled = 1;
    for (frame = 0; frame < OPEN_FRAMES; frame++) {
        window.counter = (int8_t) (OPEN_FRAMES - 1 - frame);
        event_start = open_event_count;
        zoo_window_draw_open(&window, &state);
        open_frame_event_counts[frame] = (int16_t) (open_event_count - event_start);
        memcpy(open_frame_screens[frame], open_screen, sizeof(open_screen));
    }
    zoo_window_draw_open_finish(&window, &state);
    open_capture_enabled = 0;
    if (open_event_count >= OPEN_EVENT_CAPACITY) return 1;
    return 0;
}

uint8_t *window_close_open_screen_ptr(void) { return close_open_screen; }
int16_t *window_close_events_ptr(void) { return close_events; }
int16_t *window_close_frame_counts_ptr(void) { return close_frame_event_counts; }
uint8_t *window_close_frame_screens_ptr(void) { return &close_frame_screens[0][0]; }
uint8_t *window_close_final_screen_ptr(void) { return close_screen; }
int16_t *window_close_event_count_ptr(void) { return &close_event_count; }
int16_t *window_open_events_ptr(void) { return open_events; }
int16_t *window_open_frame_counts_ptr(void) { return open_frame_event_counts; }
uint8_t *window_open_frame_screens_ptr(void) { return &open_frame_screens[0][0]; }
uint8_t *window_open_final_screen_ptr(void) { return open_screen; }
int16_t *window_open_event_count_ptr(void) { return &open_event_count; }
