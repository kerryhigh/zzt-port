/* Reuse the focused window harness's bounded allocator and actual classic
 * text-window source, then link LibZoo's real display-store/restore routines. */
#include "window_append.c"
#include "../../build/runtime-compatibility/window_display_production.inc"
#include "../../third_party/libzoo/src/libzoo/zoo_input.c"

/* The extracted restore routine retains its no-snapshot fallback branch, but
 * this probe always supplies a real display snapshot and never reaches it. */
void zoo_board_draw_tile(zoo_state *state, int16_t x, int16_t y) {
    (void) state;
    (void) x;
    (void) y;
}

/* File-link rows are outside this modal selector tape. The classic callback
 * retains the production file-open helper, whose error check needs this
 * unrelated I/O adapter symbol at link time; the probe supplies no I/O driver. */
int16_t zoo_io_result(zoo_io_driver *driver) {
    (void) driver;
    return 0;
}

#define MODAL_CASES 4
#define MODAL_EVENT_CAPACITY 16000

static uint8_t modal_screen[MODAL_CASES][4000];
static int16_t modal_events[MODAL_CASES][MODAL_EVENT_CAPACITY * 4];
static int16_t modal_results[MODAL_CASES * 5];
static char modal_links[MODAL_CASES][21];
static int16_t modal_capture_case = -1;
static int16_t modal_tape_index;

static const uint8_t modal_tapes[MODAL_CASES][2] = {
    {ZOO_ACTION_OK, ZOO_ACTION_CANCEL},
    {ZOO_ACTION_OK, ZOO_ACTION_CANCEL},
    {ZOO_ACTION_OK, 0},
    {ZOO_ACTION_OK, 0}
};
static const uint8_t modal_tape_lengths[MODAL_CASES] = {2, 2, 1, 1};

static void modal_video_write(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t color, uint8_t chr) {
    int offset;
    int16_t count;
    (void) driver;
    if (modal_capture_case < 0 || x < 0 || x >= 80 || y < 0 || y >= 25) return;
    offset = (y * 80 + x) * 2;
    modal_screen[modal_capture_case][offset] = chr;
    modal_screen[modal_capture_case][offset + 1] = color;
    if (x < 5 || x >= 55 || y < 3 || y > 21) return;
    count = modal_results[modal_capture_case * 5 + 2];
    if (count >= MODAL_EVENT_CAPACITY) return;
    modal_events[modal_capture_case][count * 4] = x;
    modal_events[modal_capture_case][count * 4 + 1] = y;
    modal_events[modal_capture_case][count * 4 + 2] = color;
    modal_events[modal_capture_case][count * 4 + 3] = chr;
    modal_results[modal_capture_case * 5 + 2] = count + 1;
}

static void modal_video_read(zoo_video_driver *driver, int16_t x, int16_t y, uint8_t *color, uint8_t *chr) {
    int offset;
    (void) driver;
    offset = (y * 80 + x) * 2;
    *chr = modal_screen[modal_capture_case][offset];
    *color = modal_screen[modal_capture_case][offset + 1];
}

static void modal_reset_screen(int case_index) {
    int x, y, offset;
    for (y = 0; y < 25; y++) {
        for (x = 0; x < 80; x++) {
            offset = (y * 80 + x) * 2;
            modal_screen[case_index][offset] = (uint8_t) ((x * 17 + y * 7) & 255);
            modal_screen[case_index][offset + 1] = (uint8_t) ((x * 3 + y * 5) & 255);
        }
    }
}

static int run_window_modal_case(int case_index) {
    zoo_text_window window;
    zoo_state state;
    zoo_video_driver video;
    char *lines[3];
    char mixed[] = ":MiXeD;Target";
    char prefix[] = ":PrefixRoom;Prefix target";
    char *primary;
    int callbacks;
    zoo_tick_retval result = RETURN_NEXT_FRAME;

    if (case_index == 0 || case_index == 3) primary = "!mIxEd;Open section";
    else if (case_index == 1) primary = "!prefix;Open section";
    else primary = "!absent;Open section";
    lines[0] = primary;
    lines[1] = mixed;
    lines[2] = prefix;

    arena_used = 0;
    allocation_count = 0;
    memset(&window, 0, sizeof(window));
    memset(&state, 0, sizeof(state));
    memset(&video, 0, sizeof(video));
    memset(&modal_results[case_index * 5], 0, sizeof(int16_t) * 5);
    memset(modal_links[case_index], 0, sizeof(modal_links[case_index]));
    video.func_write = modal_video_write;
    video.func_read = modal_video_read;
    state.d_video = &video;
    window.lines = lines;
    window.line_count = 3;
    window.line_pos = 0;
    window.hyperlink_as_select = case_index == 3;
    window.manual_close = true;
    strncpy(window.title, "Label test", sizeof(window.title) - 1);
    modal_reset_screen(case_index);
    zoo_window_set_position(5, 3, 50, 19);
    modal_tape_index = 0;
    modal_capture_case = (int16_t) case_index;

    for (callbacks = 0; callbacks < 100; callbacks++) {
        if (window.state == WINDOW_STATE_TICK && modal_tape_index < modal_tape_lengths[case_index]) {
            state.input.actions_down[modal_tapes[case_index][modal_tape_index++]] = true;
        }
        result = zoo_window_classic_tick(&state, &window);
        if (result == EXIT) break;
        if (result == ERROR) return 10;
    }
    modal_capture_case = -1;
    if (result != EXIT || callbacks >= 100 || modal_tape_index != modal_tape_lengths[case_index]) return 11;
    modal_results[case_index * 5] = window.line_pos;
    modal_results[case_index * 5 + 1] = window.accepted ? 1 : 0;
    modal_results[case_index * 5 + 3] = (int16_t) (callbacks + 1);
    modal_results[case_index * 5 + 4] = result;
    strncpy(modal_links[case_index], window.hyperlink, sizeof(modal_links[case_index]) - 1);
    if (modal_results[case_index * 5 + 2] >= MODAL_EVENT_CAPACITY) return 12;
    return 0;
}

int run_window_modal_checks(void) {
    int i, status;
    for (i = 0; i < MODAL_CASES; i++) {
        status = run_window_modal_case(i);
        if (status != 0) return status;
    }
    return 0;
}

int16_t *window_modal_results_ptr(void) { return modal_results; }
int16_t *window_modal_events_ptr(void) { return &modal_events[0][0]; }
uint8_t *window_modal_screens_ptr(void) { return &modal_screen[0][0]; }
char *window_modal_links_ptr(void) { return &modal_links[0][0]; }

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
