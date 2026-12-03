#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <zoo.h>

#define FILE_ARENA_SIZE 16384
#define FILE_ALLOCATION_CAPACITY 128
#define FILE_OUTPUT_CAPACITY 4096
#define FILE_CASES 11

typedef union {
    uint64_t alignment;
    uint8_t bytes[FILE_ARENA_SIZE];
} file_arena;

typedef struct {
    void *pointer;
    size_t size;
    int active;
} file_allocation;

typedef struct {
    zoo_io_driver base;
    int case_index;
    char opened_path[51];
    int path_match;
} file_driver;

static file_arena arena;
static file_allocation allocations[FILE_ALLOCATION_CAPACITY];
static size_t arena_used;
static size_t allocation_count;
static uint8_t file_output[FILE_OUTPUT_CAPACITY];
static int file_output_length;
static int file_path_failures;
static int file_open_results[FILE_CASES];
static uint8_t empty_file_data;

static const char *const input_names[FILE_CASES] = {
    "*TW0.HLP", "*TW1.HLP", "*TW2.HLP", "*TW3.HLP",
    "*TW4.HLP", "*TW5.HLP", "TW0", "*TW8.HLP", "*TW9.HLP", "tw1",
    "*TWMISS.HLP"
};
static const char *const expected_paths[FILE_CASES] = {
    "TW0.HLP", "TW1.HLP", "TW2.HLP", "TW3.HLP",
    "TW4.HLP", "TW5.HLP", "TW0.HLP", "TW8.HLP", "TW9.HLP", "TW1.HLP",
    "TWMISS.HLP"
};
static uint8_t input_1[] = {'A', '\r', '\n', '\r', '\n', 'B', '\r', '\n'};
static uint8_t input_2[] = {'A', '\r', '\n', 'B'};
static uint8_t input_3[] = {'A', '\n', 'B', '\n'};
static uint8_t input_4[] = {
    'X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X',
    'X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X',
    'X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X','X',
    '\r','\n','Y','\r','\n'
};
static uint8_t input_5[] = {0x80, 0xFF, 0, 'Z', '\r', '\n'};
static uint8_t input_8[] = {'A', '\r', 'B', '\r'};
static uint8_t input_9[] = {'X', 0x1A, 'Y', '\r', '\n'};

void *malloc(size_t size) {
    size_t aligned;
    void *result;
    if (size == 0) size = 1;
    if (allocation_count >= FILE_ALLOCATION_CAPACITY) return NULL;
    aligned = (arena_used + 7u) & ~(size_t) 7u;
    if (aligned > FILE_ARENA_SIZE || size > FILE_ARENA_SIZE - aligned) return NULL;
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
        file_allocation *item = &allocations[i - 1];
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
        file_allocation *item = &allocations[i - 1];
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

char *strncat(char *destination, const char *source, size_t count) {
    size_t offset = strlen(destination), i = 0;
    while (i < count && source[i] != '\0') {
        destination[offset + i] = source[i];
        i++;
    }
    destination[offset + i] = '\0';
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

int strcmp(const char *left, const char *right) {
    while (*left != '\0' && *left == *right) { left++; right++; }
    return (uint8_t) *left - (uint8_t) *right;
}

void zoo_board_data_heap_release(zoo_board *board, char *data, uint32_t reuse_order) {
    (void) board;
    (void) data;
    (void) reuse_order;
}

static int append_output_byte(uint8_t value) {
    if (file_output_length >= FILE_OUTPUT_CAPACITY) return 0;
    file_output[file_output_length++] = value;
    return 1;
}

static zoo_io_handle open_file(zoo_io_driver *base, const char *filename, zoo_io_mode mode) {
    file_driver *driver = (file_driver *) base;
    uint8_t *bytes = NULL;
    size_t length = 0;
    strncpy(driver->opened_path, filename, sizeof(driver->opened_path) - 1);
    driver->opened_path[sizeof(driver->opened_path) - 1] = '\0';
    driver->path_match = strcmp(driver->opened_path, expected_paths[driver->case_index]) == 0;
    if (!driver->path_match) file_path_failures++;
    if (mode == MODE_READ) {
        switch (driver->case_index) {
        case 0: bytes = &empty_file_data; length = 0; break;
        case 1: bytes = input_1; length = sizeof(input_1); break;
        case 2: bytes = input_2; length = sizeof(input_2); break;
        case 3: bytes = input_3; length = sizeof(input_3); break;
        case 4: bytes = input_4; length = sizeof(input_4); break;
        case 5: bytes = input_5; length = sizeof(input_5); break;
        case 6: bytes = &empty_file_data; length = 0; break;
        case 7: bytes = input_8; length = sizeof(input_8); break;
        case 8: bytes = input_9; length = sizeof(input_9); break;
        case 9: bytes = input_1; length = sizeof(input_1); break;
        default: break;
        }
    }
    return zoo_io_open_file_mem(bytes, length, MODE_READ);
}

static int capture_case(int case_index) {
    zoo_text_window window;
    file_driver driver;
    int i, j, opened;
    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    arena_used = 0;
    allocation_count = 0;
    driver.case_index = case_index;
    driver.base.func_open_file = open_file;
    if (!append_output_byte((uint8_t) case_index)) return 1;
    opened = zoo_window_open_file((zoo_io_driver *) &driver, &window, input_names[case_index]);
    file_open_results[case_index] = opened;
    if (!append_output_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_output_byte((uint8_t) ((window.line_count >> 8) & 0xFF))) return 3;
    for (i = 0; i < window.line_count; i++) {
        size_t length = zoo_window_line_length_at(&window, i);
        if (length > 255 || !append_output_byte((uint8_t) length)) return 4;
        for (j = 0; j < (int) length; j++) {
            if (!append_output_byte((uint8_t) window.lines[i][j])) return 5;
        }
    }
    zoo_window_close(&window);
    return 0;
}

int run_window_file_checks(void) {
    int i;
    file_output_length = 0;
    file_path_failures = 0;
    memset(file_open_results, 0, sizeof(file_open_results));
    for (i = 0; i < FILE_CASES; i++) {
        int result = capture_case(i);
        if (result != 0) return result;
    }
    return 0;
}

uint8_t *window_file_output_ptr(void) { return file_output; }
int window_file_output_len(void) { return file_output_length; }
int window_file_path_failures(void) { return file_path_failures; }
int *window_file_open_results_ptr(void) { return file_open_results; }
