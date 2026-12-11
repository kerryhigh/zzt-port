#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <zoo.h>

#define FILE_ARENA_SIZE 16384
#define FILE_ALLOCATION_CAPACITY 128
#define FILE_OUTPUT_CAPACITY 4096
#define FILE_CASES 11
#define SAVE_CASES 7
#define SAVE_OUTPUT_CAPACITY 2048
#define SAVE_FILE_CAPACITY 256
#define EDITOR_HELP_OUTPUT_CAPACITY 256
#define RESOURCE_DATA_HEADER_SIZE (2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1) + ZOO_IO_RESOURCE_DATA_MAX_FILES * 4)
#define RESOURCE_DATA_FILE_SIZE (RESOURCE_DATA_HEADER_SIZE + 24)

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

typedef struct {
    uint8_t bytes[SAVE_FILE_CAPACITY];
    int length;
    int overflow;
} save_file_capture;

typedef struct {
    zoo_io_driver base;
    int case_index;
} save_file_driver;

typedef struct {
    zoo_io_driver base;
    int open_count;
    int external_open_count;
    int path_failures;
    size_t data_file_length;
} resource_data_driver;

typedef struct {
    zoo_io_driver base;
    uint8_t input[4];
    save_file_capture output;
    const char *expected_path;
    int missing_input;
    int read_opens;
    int write_opens;
    int path_failures;
    int mode_failures;
} editor_help_file_driver;

static file_arena arena;
static file_allocation allocations[FILE_ALLOCATION_CAPACITY];
static size_t arena_used;
static size_t allocation_count;
static uint8_t file_output[FILE_OUTPUT_CAPACITY];
static int file_output_length;
static int file_path_failures;
static int file_open_results[FILE_CASES];
static int file_open_io_results[FILE_CASES];
static int file_open_io_cleared_results[FILE_CASES];
static uint8_t empty_file_data;
static save_file_capture save_files[SAVE_CASES];
static uint8_t save_output[SAVE_OUTPUT_CAPACITY];
static int save_output_length;
static int save_path_failures;
static int save_mode_failures;
static int save_results[SAVE_CASES];
static uint8_t editor_help_file_output[EDITOR_HELP_OUTPUT_CAPACITY];
static int editor_help_file_output_length;
static int editor_help_file_read_opens;
static int editor_help_file_write_opens;
static int editor_help_file_path_failures;
static int editor_help_file_mode_failures;
static uint8_t editor_help_file_missing_output[EDITOR_HELP_OUTPUT_CAPACITY];
static int editor_help_file_missing_output_length;
static int editor_help_file_missing_read_opens_count;
static int editor_help_file_missing_write_opens_count;
static int editor_help_file_missing_path_failures_count;
static int editor_help_file_missing_mode_failures_count;
static int editor_help_file_missing_open_result_value;
static int editor_help_file_missing_pending_io_result_value;
static int editor_help_file_missing_save_result_value;
static int editor_help_file_missing_io_result_after_save_value;
static uint8_t resource_data_file[RESOURCE_DATA_FILE_SIZE];
static uint8_t resource_data_output[128];
static int resource_data_output_length;
static int resource_data_open_count;
static int resource_data_external_open_count;
static int resource_data_path_failures;
static int resource_data_open_result;
static int resource_data_io_result;
static int resource_data_entry_count;
static uint8_t resource_precedence_output[128];
static int resource_precedence_output_length;
static uint8_t resource_truncated_header_output[128];
static int resource_truncated_header_output_length;
static int resource_truncated_header_open_count;
static int resource_truncated_header_external_open_count;
static int resource_truncated_header_path_failures;
static int resource_truncated_header_open_result;
static int resource_truncated_header_io_result;
static int resource_truncated_header_entry_count;
static uint8_t resource_truncated_record_output[32];
static int resource_truncated_record_output_length;
static int resource_truncated_record_open_count;
static int resource_truncated_record_external_open_count;
static int resource_truncated_record_path_failures;
static int resource_truncated_record_open_result;
static int resource_truncated_record_io_result;
static int resource_truncated_record_entry_count;
static uint8_t resource_truncated_matrix_output[64];
static int resource_truncated_matrix_output_length;
static uint8_t resource_offset_past_eof_output[16];
static int resource_offset_past_eof_output_length;
static uint8_t resource_offset_at_eof_output[16];
static int resource_offset_at_eof_output_length;
static const char *const save_paths[SAVE_CASES] = {
    "TWSAV0.HLP", "TWSAV1.HLP", "TWSAV2.HLP",
    "TWSAV3.HLP", "TWSAV4.HLP", "TWSAV5.HLP", "NOPE\\EMPTY.HLP"
};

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

char *zoo_board_data_heap_alloc(zoo_board *board, uint32_t size, uint32_t *offset) {
    (void) board;
    (void) size;
    if (offset != NULL) *offset = 0;
    return NULL;
}

void zoo_board_data_heap_mark_allocated(zoo_board *board, uint32_t offset, uint32_t size) {
    (void) board;
    (void) offset;
    (void) size;
}

static int append_output_byte(uint8_t value) {
    if (file_output_length >= FILE_OUTPUT_CAPACITY) return 0;
    file_output[file_output_length++] = value;
    return 1;
}

static int append_save_output_byte(uint8_t value) {
    if (save_output_length >= SAVE_OUTPUT_CAPACITY) return 0;
    save_output[save_output_length++] = value;
    return 1;
}

static size_t save_file_write(zoo_io_handle *handle, const uint8_t *data, size_t length) {
    save_file_capture *capture = (save_file_capture *) handle->p;
    size_t available = (size_t) (SAVE_FILE_CAPACITY - capture->length);
    size_t written = length > available ? available : length;
    if (written > 0) memcpy(capture->bytes + capture->length, data, written);
    capture->length += (int) written;
    if (written != length) capture->overflow = 1;
    return written;
}

static void save_file_close(zoo_io_handle *handle) {
    (void) handle;
}

static zoo_io_handle open_editor_help_file(zoo_io_driver *base, const char *filename, zoo_io_mode mode) {
    editor_help_file_driver *driver = (editor_help_file_driver *) base;
    zoo_io_handle handle;
    if (driver->expected_path == NULL || strcmp(filename, driver->expected_path) != 0) driver->path_failures++;
    if (mode == MODE_READ) {
        driver->read_opens++;
        if (driver->missing_input) return zoo_io_open_file_empty();
        return zoo_io_open_file_mem(driver->input, sizeof(driver->input), MODE_READ);
    }
    if (mode != MODE_WRITE) driver->mode_failures++;
    driver->write_opens++;
    memset(&driver->output, 0, sizeof(driver->output));
    memset(&handle, 0, sizeof(handle));
    handle.p = &driver->output;
    handle.func_write = save_file_write;
    handle.func_close = save_file_close;
    handle.opened = true;
    return handle;
}

static zoo_io_handle open_save_file(zoo_io_driver *base, const char *filename, zoo_io_mode mode) {
    save_file_driver *driver = (save_file_driver *) base;
    zoo_io_handle handle;
    save_file_capture *capture = &save_files[driver->case_index];
    if (strcmp(filename, save_paths[driver->case_index]) != 0) save_path_failures++;
    if (mode != MODE_WRITE) save_mode_failures++;
    memset(capture, 0, sizeof(*capture));
    if (driver->case_index == 6) return zoo_io_open_file_empty();
    memset(&handle, 0, sizeof(handle));
    handle.p = capture;
    handle.func_write = save_file_write;
    handle.func_close = save_file_close;
    handle.opened = true;
    return handle;
}

static void append_save_line(zoo_text_window *window, const uint8_t *bytes, uint8_t length) {
    zoo_window_append_bytes(window, bytes, length);
}

static int capture_save_case(int case_index) {
    static const uint8_t ascii_a[] = { 'A' };
    static const uint8_t ascii_b[] = { 'B' };
    static const uint8_t binary_line[] = { 0x80, 0x00, 0xFF };
    static const uint8_t embedded_newlines[] = { 'A', '\r', '\n', 'B' };
    uint8_t max_line[50];
    zoo_text_window window;
    save_file_driver driver;
    save_file_capture *capture = &save_files[case_index];
    int i, result;

    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    memset(max_line, 'X', sizeof(max_line));
    arena_used = 0;
    allocation_count = 0;
    driver.case_index = case_index;
    driver.base.func_open_file = open_save_file;

    switch (case_index) {
    case 1:
        append_save_line(&window, ascii_a, sizeof(ascii_a));
        break;
    case 2:
        append_save_line(&window, NULL, 0);
        append_save_line(&window, ascii_b, sizeof(ascii_b));
        break;
    case 3:
        append_save_line(&window, binary_line, sizeof(binary_line));
        break;
    case 4:
        append_save_line(&window, max_line, sizeof(max_line));
        break;
    case 5:
        append_save_line(&window, embedded_newlines, sizeof(embedded_newlines));
        break;
    case 6:
        break;
    default:
        break;
    }

    result = zoo_window_save_file((zoo_io_driver *) &driver, &window, save_paths[case_index]);
    save_results[case_index] = result;
    if (!append_save_output_byte((uint8_t) case_index) ||
        !append_save_output_byte((uint8_t) (result ? 1 : 0)) ||
        !append_save_output_byte((uint8_t) (capture->length & 0xFF)) ||
        !append_save_output_byte((uint8_t) ((capture->length >> 8) & 0xFF))) {
        zoo_window_close(&window);
        return 1;
    }
    for (i = 0; i < capture->length; i++) {
        if (!append_save_output_byte(capture->bytes[i])) {
            zoo_window_close(&window);
            return 2;
        }
    }
    zoo_window_close(&window);
    if (capture->overflow) return 3;
    return 0;
}

static void build_resource_data_file(void) {
    static const uint8_t resource_name[] = "RESOURCE.HLP";
    static const uint8_t first_records[] = {
        5, 'F', 'I', 'R', 'S', 'T', 0,
        4, 'L', 'A', 'S', 'T', 1, '@'
    };
    static const uint8_t second_records[] = { 6, 'S', 'E', 'C', 'O', 'N', 'D', 0, 1, '@' };
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    const int name_length = (int) sizeof(resource_name) - 1;
    int i;
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 2;
    resource_data_file[1] = 0;
    resource_data_file[names_offset] = (uint8_t) name_length;
    memcpy(resource_data_file + names_offset + 1, resource_name, (size_t) name_length);
    resource_data_file[names_offset + ZOO_IO_RESOURCE_DATA_NAME_MAX + 1] = (uint8_t) name_length;
    memcpy(resource_data_file + names_offset + ZOO_IO_RESOURCE_DATA_NAME_MAX + 2,
        resource_name, (size_t) name_length);
    resource_data_file[offsets_offset] = (uint8_t) RESOURCE_DATA_HEADER_SIZE;
    resource_data_file[offsets_offset + 1] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE >> 8);
    resource_data_file[offsets_offset + 2] = 0;
    resource_data_file[offsets_offset + 3] = 0;
    resource_data_file[offsets_offset + 4] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE + sizeof(first_records));
    resource_data_file[offsets_offset + 5] = (uint8_t) ((RESOURCE_DATA_HEADER_SIZE + sizeof(first_records)) >> 8);
    resource_data_file[offsets_offset + 6] = 0;
    resource_data_file[offsets_offset + 7] = 0;
    for (i = 0; i < (int) sizeof(first_records); i++) {
        resource_data_file[RESOURCE_DATA_HEADER_SIZE + i] = first_records[i];
    }
    for (i = 0; i < (int) sizeof(second_records); i++) {
        resource_data_file[RESOURCE_DATA_HEADER_SIZE + sizeof(first_records) + i] = second_records[i];
    }
}

static zoo_io_handle open_resource_data(zoo_io_driver *base, const char *filename, zoo_io_mode mode) {
    resource_data_driver *driver = (resource_data_driver *) base;
    static const uint8_t external_duplicate[] = {'E','X','T','E','R','N','A','L'};
    static const uint8_t external_fallback[] = {'F','A','L','L','B','A','C','K'};
    static const uint8_t external_truncated[] = {'E','X','T','E','R','N','A','L'};
    if (mode != MODE_READ) {
        driver->path_failures++;
        return zoo_io_open_file_empty();
    }
    if (strcmp(filename, "ZZT.DAT") == 0) {
        driver->open_count++;
        return zoo_io_open_file_mem(resource_data_file, driver->data_file_length, MODE_READ);
    }
    if (strcmp(filename, "DUP.HLP") == 0) {
        driver->external_open_count++;
        return zoo_io_open_file_mem((uint8_t *) external_duplicate, sizeof(external_duplicate), MODE_READ);
    }
    if (strcmp(filename, "FALLBACK.HLP") == 0) {
        driver->external_open_count++;
        return zoo_io_open_file_mem((uint8_t *) external_fallback, sizeof(external_fallback), MODE_READ);
    }
    if (strcmp(filename, "TRUNC.HLP") == 0) {
        driver->external_open_count++;
        return zoo_io_open_file_mem((uint8_t *) external_truncated, sizeof(external_truncated), MODE_READ);
    }
    driver->path_failures++;
    return zoo_io_open_file_empty();
}

static int append_resource_output_byte(uint8_t value) {
    if (resource_data_output_length >= (int) sizeof(resource_data_output)) return 0;
    resource_data_output[resource_data_output_length++] = value;
    return 1;
}

int run_window_resource_file_checks(void) {
    zoo_text_window window;
    resource_data_driver driver;
    int i, j, result;
    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    build_resource_data_file();
    driver.base.func_open_file = open_resource_data;
    driver.data_file_length = sizeof(resource_data_file);
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_data_output_length = 0;
    result = zoo_window_open_file(&driver.base, &window, "resource.hlp");
    resource_data_open_result = result;
    resource_data_io_result = zoo_io_result(&driver.base);
    resource_data_entry_count = driver.base.resource_data_header.entry_count;
    resource_data_open_count = driver.open_count;
    resource_data_path_failures = driver.path_failures;
    if (!append_resource_output_byte(0) ||
        !append_resource_output_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_resource_output_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
        !append_resource_output_byte((uint8_t) (resource_data_entry_count & 0xFF)) ||
        !append_resource_output_byte((uint8_t) ((resource_data_entry_count >> 8) & 0xFF))) {
        zoo_window_close(&window);
        return 1;
    }
    for (i = 0; i < window.line_count; i++) {
        size_t length = zoo_window_line_length_at(&window, i);
        if (length > 255 || !append_resource_output_byte((uint8_t) length)) {
            zoo_window_close(&window);
            return 2;
        }
        for (j = 0; j < (int) length; j++) {
            if (!append_resource_output_byte((uint8_t) window.lines[i][j])) {
                zoo_window_close(&window);
                return 3;
            }
        }
    }
    zoo_window_close(&window);
    if (!result || resource_data_open_count != 2 || resource_data_path_failures != 0
        || resource_data_io_result != 0 || resource_data_entry_count != 2) return 4;
    return 0;
}

static void build_resource_precedence_file(void) {
    static const uint8_t resource_name[] = "DUP.HLP";
    static const uint8_t first_records[] = {
        5, 'F', 'I', 'R', 'S', 'T', 0,
        4, 'L', 'A', 'S', 'T', 1, '@'
    };
    static const uint8_t second_records[] = { 6, 'S', 'E', 'C', 'O', 'N', 'D', 0, 1, '@' };
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    const int name_length = (int) sizeof(resource_name) - 1;
    int i;
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 2;
    resource_data_file[1] = 0;
    resource_data_file[names_offset] = (uint8_t) name_length;
    memcpy(resource_data_file + names_offset + 1, resource_name, (size_t) name_length);
    resource_data_file[names_offset + ZOO_IO_RESOURCE_DATA_NAME_MAX + 1] = (uint8_t) name_length;
    memcpy(resource_data_file + names_offset + ZOO_IO_RESOURCE_DATA_NAME_MAX + 2,
        resource_name, (size_t) name_length);
    resource_data_file[offsets_offset] = (uint8_t) RESOURCE_DATA_HEADER_SIZE;
    resource_data_file[offsets_offset + 1] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE >> 8);
    resource_data_file[offsets_offset + 2] = 0;
    resource_data_file[offsets_offset + 3] = 0;
    resource_data_file[offsets_offset + 4] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE + sizeof(first_records));
    resource_data_file[offsets_offset + 5] = (uint8_t) ((RESOURCE_DATA_HEADER_SIZE + sizeof(first_records)) >> 8);
    resource_data_file[offsets_offset + 6] = 0;
    resource_data_file[offsets_offset + 7] = 0;
    for (i = 0; i < (int) sizeof(first_records); i++) {
        resource_data_file[RESOURCE_DATA_HEADER_SIZE + i] = first_records[i];
    }
    for (i = 0; i < (int) sizeof(second_records); i++) {
        resource_data_file[RESOURCE_DATA_HEADER_SIZE + sizeof(first_records) + i] = second_records[i];
    }
}

static int append_resource_precedence_byte(uint8_t value) {
    if (resource_precedence_output_length >= (int) sizeof(resource_precedence_output)) return 0;
    resource_precedence_output[resource_precedence_output_length++] = value;
    return 1;
}

int run_window_resource_precedence_checks(void) {
    static const char *const filenames[] = { "dup.hlp", "*DUP.HLP", "fallback.hlp" };
    zoo_text_window window;
    resource_data_driver driver;
    int i, j, result;
    memset(&driver, 0, sizeof(driver));
    build_resource_precedence_file();
    driver.base.func_open_file = open_resource_data;
    driver.data_file_length = sizeof(resource_data_file);
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_precedence_output_length = 0;
    resource_data_open_count = 0;
    resource_data_external_open_count = 0;
    resource_data_path_failures = 0;
    resource_data_open_result = 0;
    resource_data_io_result = 0;
    resource_data_entry_count = 0;
    for (i = 0; i < (int) (sizeof(filenames) / sizeof(filenames[0])); i++) {
        memset(&window, 0, sizeof(window));
        result = zoo_window_open_file(&driver.base, &window, filenames[i]);
        resource_data_open_result = result;
        if (!append_resource_precedence_byte((uint8_t) i) ||
            !append_resource_precedence_byte((uint8_t) (window.line_count & 0xFF)) ||
            !append_resource_precedence_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
            !append_resource_precedence_byte((uint8_t) (driver.base.resource_data_header.entry_count & 0xFF)) ||
            !append_resource_precedence_byte((uint8_t) ((driver.base.resource_data_header.entry_count >> 8) & 0xFF))) {
            zoo_window_close(&window);
            return 1;
        }
        for (j = 0; j < window.line_count; j++) {
            size_t length = zoo_window_line_length_at(&window, j);
            if (length > 255 || !append_resource_precedence_byte((uint8_t) length)) {
                zoo_window_close(&window);
                return 2;
            }
            for (int k = 0; k < (int) length; k++) {
                if (!append_resource_precedence_byte((uint8_t) window.lines[j][k])) {
                    zoo_window_close(&window);
                    return 3;
                }
            }
        }
        zoo_window_close(&window);
        if (!result) return 4;
    }
    resource_data_io_result = zoo_io_result(&driver.base);
    resource_data_open_count = driver.open_count;
    resource_data_entry_count = driver.base.resource_data_header.entry_count;
    resource_data_external_open_count = driver.external_open_count;
    resource_data_path_failures = driver.path_failures;
    if (resource_data_open_count != 2 || resource_data_external_open_count != 2 ||
        resource_data_path_failures != 0 || resource_data_io_result != 0 ||
        resource_data_entry_count != 2 || resource_data_open_result != 1) return 5;
    return 0;
}

static int append_resource_truncated_header_byte(uint8_t value) {
    if (resource_truncated_header_output_length >= (int) sizeof(resource_truncated_header_output)) return 0;
    resource_truncated_header_output[resource_truncated_header_output_length++] = value;
    return 1;
}

int run_window_resource_truncated_header_checks(void) {
    zoo_text_window window;
    resource_data_driver driver;
    static const uint8_t expected_line[] = {'E','X','T','E','R','N','A','L'};
    int result, i;

    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 1;
    driver.data_file_length = 1;
    driver.base.func_open_file = open_resource_data;
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_truncated_header_output_length = 0;
    result = zoo_window_open_file(&driver.base, &window, "trunc.hlp");
    resource_truncated_header_open_result = result ? 1 : 0;
    resource_truncated_header_io_result = zoo_io_result(&driver.base);
    resource_truncated_header_entry_count = driver.base.resource_data_header.entry_count;
    resource_truncated_header_open_count = driver.open_count;
    resource_truncated_header_external_open_count = driver.external_open_count;
    resource_truncated_header_path_failures = driver.path_failures;

    if (!append_resource_truncated_header_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_resource_truncated_header_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
        !append_resource_truncated_header_byte((uint8_t) (resource_truncated_header_entry_count & 0xFF)) ||
        !append_resource_truncated_header_byte((uint8_t) ((resource_truncated_header_entry_count >> 8) & 0xFF)) ||
        !append_resource_truncated_header_byte((uint8_t) (resource_truncated_header_io_result & 0xFF)) ||
        !append_resource_truncated_header_byte((uint8_t) ((resource_truncated_header_io_result >> 8) & 0xFF))) {
        zoo_window_close(&window);
        return 1;
    }
    for (i = 0; i < window.line_count; i++) {
        size_t length = zoo_window_line_length_at(&window, i);
        size_t j;
        if (length > 255 || !append_resource_truncated_header_byte((uint8_t) length)) {
            zoo_window_close(&window);
            return 2;
        }
        for (j = 0; j < length; j++) {
            if (!append_resource_truncated_header_byte((uint8_t) window.lines[i][j])) {
                zoo_window_close(&window);
                return 3;
            }
        }
    }
    if (!result || window.line_count != 1 || zoo_window_line_length_at(&window, 0) != sizeof(expected_line) ||
        resource_truncated_header_open_count != 1 || resource_truncated_header_external_open_count != 1 ||
        resource_truncated_header_path_failures != 0 || resource_truncated_header_io_result != 0 ||
        resource_truncated_header_entry_count != -1) {
        zoo_window_close(&window);
        return 4;
    }
    for (i = 0; i < (int) sizeof(expected_line); i++) {
        if (window.lines[0][i] != expected_line[i]) {
            zoo_window_close(&window);
            return 5 + i;
        }
    }
    zoo_window_close(&window);
    return 0;
}

static int append_resource_truncated_record_byte(uint8_t value) {
    if (resource_truncated_record_output_length >= (int) sizeof(resource_truncated_record_output)) return 0;
    resource_truncated_record_output[resource_truncated_record_output_length++] = value;
    return 1;
}

int run_window_resource_truncated_record_checks(void) {
    static const uint8_t resource_name[] = "TRUNC.HLP";
    zoo_text_window window;
    resource_data_driver driver;
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    size_t line_length;
    uint8_t first_byte = 0, second_byte = 0;
    int result;

    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 1;
    resource_data_file[1] = 0;
    resource_data_file[names_offset] = (uint8_t) (sizeof(resource_name) - 1);
    memcpy(resource_data_file + names_offset + 1, resource_name, sizeof(resource_name) - 1);
    resource_data_file[offsets_offset] = (uint8_t) RESOURCE_DATA_HEADER_SIZE;
    resource_data_file[offsets_offset + 1] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE >> 8);
    resource_data_file[offsets_offset + 2] = 0;
    resource_data_file[offsets_offset + 3] = 0;
    resource_data_file[RESOURCE_DATA_HEADER_SIZE] = 5;
    resource_data_file[RESOURCE_DATA_HEADER_SIZE + 1] = 'A';
    resource_data_file[RESOURCE_DATA_HEADER_SIZE + 2] = 'B';

    driver.data_file_length = RESOURCE_DATA_HEADER_SIZE + 3;
    driver.base.func_open_file = open_resource_data;
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_truncated_record_output_length = 0;
    result = zoo_window_open_file(&driver.base, &window, "trunc.hlp");
    resource_truncated_record_open_result = result ? 1 : 0;
    resource_truncated_record_io_result = zoo_io_result(&driver.base);
    resource_truncated_record_entry_count = driver.base.resource_data_header.entry_count;
    resource_truncated_record_open_count = driver.open_count;
    resource_truncated_record_external_open_count = driver.external_open_count;
    resource_truncated_record_path_failures = driver.path_failures;

    line_length = window.line_count > 0 ? zoo_window_line_length_at(&window, 0) : 0;
    if (line_length > 0) first_byte = (uint8_t) window.lines[0][0];
    if (line_length > 1) second_byte = (uint8_t) window.lines[0][1];
    if (!append_resource_truncated_record_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) (resource_truncated_record_entry_count & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) ((resource_truncated_record_entry_count >> 8) & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) (resource_truncated_record_io_result & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) ((resource_truncated_record_io_result >> 8) & 0xFF)) ||
        !append_resource_truncated_record_byte((uint8_t) line_length) ||
        !append_resource_truncated_record_byte(first_byte) ||
        !append_resource_truncated_record_byte(second_byte)) {
        zoo_window_close(&window);
        return 1;
    }
    if (!result || window.line_count != 1 || resource_truncated_record_open_count != 2 ||
        resource_truncated_record_external_open_count != 0 || resource_truncated_record_path_failures != 0 ||
        resource_truncated_record_entry_count != 1) {
        zoo_window_close(&window);
        return 2;
    }
    zoo_window_close(&window);
    return 0;
}

static int append_resource_truncated_matrix_byte(uint8_t value) {
    if (resource_truncated_matrix_output_length >= (int) sizeof(resource_truncated_matrix_output)) return 0;
    resource_truncated_matrix_output[resource_truncated_matrix_output_length++] = value;
    return 1;
}

int run_window_resource_truncated_record_matrix_checks(void) {
    static const uint8_t resource_name[] = "TRUNC.HLP";
    static const uint8_t payload[] = {'A', 'B', 'C', 'D', 'E'};
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    int available;

    resource_truncated_matrix_output_length = 0;
    for (available = 0; available < (int) sizeof(payload); available++) {
        zoo_text_window window;
        resource_data_driver driver;
        size_t line_length;
        int result, io_error, i;

        memset(&window, 0, sizeof(window));
        memset(&driver, 0, sizeof(driver));
        memset(resource_data_file, 0, sizeof(resource_data_file));
        resource_data_file[0] = 1;
        resource_data_file[1] = 0;
        resource_data_file[names_offset] = (uint8_t) (sizeof(resource_name) - 1);
        memcpy(resource_data_file + names_offset + 1, resource_name, sizeof(resource_name) - 1);
        resource_data_file[offsets_offset] = (uint8_t) RESOURCE_DATA_HEADER_SIZE;
        resource_data_file[offsets_offset + 1] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE >> 8);
        resource_data_file[offsets_offset + 2] = 0;
        resource_data_file[offsets_offset + 3] = 0;
        resource_data_file[RESOURCE_DATA_HEADER_SIZE] = 5;
        for (i = 0; i < available; i++) {
            resource_data_file[RESOURCE_DATA_HEADER_SIZE + 1 + i] = payload[i];
        }

        driver.data_file_length = RESOURCE_DATA_HEADER_SIZE + 1 + (size_t) available;
        driver.base.func_open_file = open_resource_data;
        zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
        arena_used = 0;
        allocation_count = 0;
        result = zoo_window_open_file(&driver.base, &window, "trunc.hlp");
        io_error = zoo_io_result(&driver.base);
        line_length = window.line_count > 0 ? zoo_window_line_length_at(&window, 0) : 0;

        if (!result || window.line_count != 1 || driver.base.resource_data_header.entry_count != 1 ||
            line_length != 5 || driver.open_count != 2 || driver.external_open_count != 0 ||
            driver.path_failures != 0) {
            zoo_window_close(&window);
            return 1 + available;
        }
        for (i = 0; i < available; i++) {
            if (window.lines[0][i] != payload[i]) {
                zoo_window_close(&window);
                return 10 + available;
            }
        }

        if (!append_resource_truncated_matrix_byte((uint8_t) available) ||
            !append_resource_truncated_matrix_byte((uint8_t) (window.line_count & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) (driver.base.resource_data_header.entry_count & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) ((driver.base.resource_data_header.entry_count >> 8) & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) (io_error & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) ((io_error >> 8) & 0xFF)) ||
            !append_resource_truncated_matrix_byte((uint8_t) line_length)) {
            zoo_window_close(&window);
            return 20;
        }
        for (i = 0; i < available; i++) {
            if (!append_resource_truncated_matrix_byte((uint8_t) window.lines[0][i])) {
                zoo_window_close(&window);
                return 21;
            }
        }
        zoo_window_close(&window);
    }
    return 0;
}

static int append_resource_offset_past_eof_byte(uint8_t value) {
    if (resource_offset_past_eof_output_length >= (int) sizeof(resource_offset_past_eof_output)) return 0;
    resource_offset_past_eof_output[resource_offset_past_eof_output_length++] = value;
    return 1;
}

int run_window_resource_offset_past_eof_checks(void) {
    static const uint8_t resource_name[] = "TRUNC.HLP";
    zoo_text_window window;
    resource_data_driver driver;
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    int result, io_error;

    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 1;
    resource_data_file[1] = 0;
    resource_data_file[names_offset] = (uint8_t) (sizeof(resource_name) - 1);
    memcpy(resource_data_file + names_offset + 1, resource_name, sizeof(resource_name) - 1);
    resource_data_file[offsets_offset] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE + 16);
    resource_data_file[offsets_offset + 1] = (uint8_t) ((RESOURCE_DATA_HEADER_SIZE + 16) >> 8);
    resource_data_file[offsets_offset + 2] = 0;
    resource_data_file[offsets_offset + 3] = 0;

    driver.data_file_length = RESOURCE_DATA_HEADER_SIZE;
    driver.base.func_open_file = open_resource_data;
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_offset_past_eof_output_length = 0;
    result = zoo_window_open_file(&driver.base, &window, "trunc.hlp");
    io_error = zoo_io_result(&driver.base);

    if (!append_resource_offset_past_eof_byte((uint8_t) (result ? 1 : 0)) ||
        !append_resource_offset_past_eof_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_resource_offset_past_eof_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
        !append_resource_offset_past_eof_byte((uint8_t) (driver.base.resource_data_header.entry_count & 0xFF)) ||
        !append_resource_offset_past_eof_byte((uint8_t) ((driver.base.resource_data_header.entry_count >> 8) & 0xFF)) ||
        !append_resource_offset_past_eof_byte((uint8_t) (io_error & 0xFF)) ||
        !append_resource_offset_past_eof_byte((uint8_t) ((io_error >> 8) & 0xFF))) {
        zoo_window_close(&window);
        return 1;
    }
    zoo_window_close(&window);
    return 0;
}

static int append_resource_offset_at_eof_byte(uint8_t value) {
    if (resource_offset_at_eof_output_length >= (int) sizeof(resource_offset_at_eof_output)) return 0;
    resource_offset_at_eof_output[resource_offset_at_eof_output_length++] = value;
    return 1;
}

int run_window_resource_offset_at_eof_checks(void) {
    static const uint8_t resource_name[] = "TRUNC.HLP";
    zoo_text_window window;
    resource_data_driver driver;
    const int names_offset = 2;
    const int offsets_offset = 2 + ZOO_IO_RESOURCE_DATA_MAX_FILES * (ZOO_IO_RESOURCE_DATA_NAME_MAX + 1);
    int result, io_error;

    memset(&window, 0, sizeof(window));
    memset(&driver, 0, sizeof(driver));
    memset(resource_data_file, 0, sizeof(resource_data_file));
    resource_data_file[0] = 1;
    resource_data_file[1] = 0;
    resource_data_file[names_offset] = (uint8_t) (sizeof(resource_name) - 1);
    memcpy(resource_data_file + names_offset + 1, resource_name, sizeof(resource_name) - 1);
    resource_data_file[offsets_offset] = (uint8_t) RESOURCE_DATA_HEADER_SIZE;
    resource_data_file[offsets_offset + 1] = (uint8_t) (RESOURCE_DATA_HEADER_SIZE >> 8);
    resource_data_file[offsets_offset + 2] = 0;
    resource_data_file[offsets_offset + 3] = 0;

    driver.data_file_length = RESOURCE_DATA_HEADER_SIZE;
    driver.base.func_open_file = open_resource_data;
    zoo_io_set_resource_data_filename(&driver.base, "ZZT.DAT");
    arena_used = 0;
    allocation_count = 0;
    resource_offset_at_eof_output_length = 0;
    result = zoo_window_open_file(&driver.base, &window, "trunc.hlp");
    io_error = zoo_io_result(&driver.base);

    if (!append_resource_offset_at_eof_byte((uint8_t) (result ? 1 : 0)) ||
        !append_resource_offset_at_eof_byte((uint8_t) (window.line_count & 0xFF)) ||
        !append_resource_offset_at_eof_byte((uint8_t) ((window.line_count >> 8) & 0xFF)) ||
        !append_resource_offset_at_eof_byte((uint8_t) (driver.base.resource_data_header.entry_count & 0xFF)) ||
        !append_resource_offset_at_eof_byte((uint8_t) ((driver.base.resource_data_header.entry_count >> 8) & 0xFF)) ||
        !append_resource_offset_at_eof_byte((uint8_t) (io_error & 0xFF)) ||
        !append_resource_offset_at_eof_byte((uint8_t) ((io_error >> 8) & 0xFF))) {
        zoo_window_close(&window);
        return 1;
    }
    zoo_window_close(&window);
    return 0;
}

static zoo_io_handle open_file(zoo_io_driver *base, const char *filename, zoo_io_mode mode) {
    file_driver *driver = (file_driver *) base;
    uint8_t *bytes = NULL;
    size_t length = 0;
    strncpy(driver->opened_path, filename, sizeof(driver->opened_path) - 1);
    driver->opened_path[sizeof(driver->opened_path) - 1] = '\0';
    driver->path_match = strcmp(driver->opened_path, expected_paths[driver->case_index]) == 0;
    if (!driver->path_match) file_path_failures++;
    if (driver->case_index == 10) return zoo_io_open_file_empty();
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
    driver.base.resource_data_header.entry_count = -1; /* TWFILE.PAS forces the external-file route. */
    if (!append_output_byte((uint8_t) case_index)) return 1;
    opened = zoo_window_open_file((zoo_io_driver *) &driver, &window, input_names[case_index]);
    file_open_results[case_index] = opened;
    file_open_io_results[case_index] = zoo_io_result(&driver.base);
    file_open_io_cleared_results[case_index] = zoo_io_result(&driver.base);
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
    memset(file_open_io_results, 0, sizeof(file_open_io_results));
    memset(file_open_io_cleared_results, 0, sizeof(file_open_io_cleared_results));
    for (i = 0; i < FILE_CASES; i++) {
        int result = capture_case(i);
        if (result != 0) return result;
    }
    return 0;
}

int run_window_save_file_checks(void) {
    int i;
    save_output_length = 0;
    save_path_failures = 0;
    save_mode_failures = 0;
    memset(save_results, 0, sizeof(save_results));
    memset(save_files, 0, sizeof(save_files));
    for (i = 0; i < SAVE_CASES; i++) {
        int result = capture_save_case(i);
        if (result != 0) return result;
    }
    return 0;
}

int run_editor_help_file_workflow_checks(void) {
    static const uint8_t expected[] = {'X', 'A', 'Z', '\r', '\n'};
    zoo_text_window window;
    zoo_text_window_edit_state edit;
    editor_help_file_driver driver;
    int i;

    memset(&window, 0, sizeof(window));
    memset(&edit, 0, sizeof(edit));
    memset(&driver, 0, sizeof(driver));
    driver.input[0] = 'A';
    driver.input[1] = 'Z';
    driver.input[2] = '\r';
    driver.input[3] = '\n';
    driver.expected_path = "TEST.HLP";
    driver.base.func_open_file = open_editor_help_file;
    driver.base.resource_data_header.entry_count = -1; /* EDTBRCH.PAS selects '*TEST.HLP'. */
    arena_used = 0;
    allocation_count = 0;
    editor_help_file_output_length = 0;
    editor_help_file_read_opens = 0;
    editor_help_file_write_opens = 0;
    editor_help_file_path_failures = 0;
    editor_help_file_mode_failures = 0;

    if (!zoo_window_open_file(&driver.base, &window, "*TEST.HLP")) return 1;
    if (window.line_count != 1 || zoo_window_line_length_at(&window, 0) != 2
            || window.lines[0][0] != 'A' || window.lines[0][1] != 'Z') return 2;
    if (!zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 3;
    if (!zoo_window_edit_key(NULL, &window, &edit, 'X')) return 4;
    if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 5;
    if (!zoo_window_save_file(&driver.base, &window, "TEST.HLP")) return 6;
    if (driver.read_opens != 1 || driver.write_opens != 1
            || driver.path_failures != 0 || driver.mode_failures != 0) return 7;
    if (driver.output.length != (int) sizeof(expected)) return 8;
    for (i = 0; i < (int) sizeof(expected); i++) {
        if (driver.output.bytes[i] != expected[i]) return 9 + i;
        editor_help_file_output[i] = driver.output.bytes[i];
    }
    editor_help_file_output_length = driver.output.length;
    editor_help_file_read_opens = driver.read_opens;
    editor_help_file_write_opens = driver.write_opens;
    editor_help_file_path_failures = driver.path_failures;
    editor_help_file_mode_failures = driver.mode_failures;
    zoo_window_close(&window);
    return 0;
}

int run_editor_help_file_missing_checks(void) {
    zoo_text_window window;
    zoo_text_window_edit_state edit;
    editor_help_file_driver driver;
    bool opened;

    memset(&window, 0, sizeof(window));
    memset(&edit, 0, sizeof(edit));
    memset(&driver, 0, sizeof(driver));
    driver.expected_path = "MISSING.HLP";
    driver.missing_input = 1;
    driver.base.func_open_file = open_editor_help_file;
    driver.base.resource_data_header.entry_count = -1; /* EDTBRCH.PAS selects '*MISSING.HLP'. */
    arena_used = 0;
    allocation_count = 0;
    editor_help_file_missing_output_length = 0;
    editor_help_file_missing_read_opens_count = 0;
    editor_help_file_missing_write_opens_count = 0;
    editor_help_file_missing_path_failures_count = 0;
    editor_help_file_missing_mode_failures_count = 0;
    editor_help_file_missing_open_result_value = 1;
    editor_help_file_missing_pending_io_result_value = 0;
    editor_help_file_missing_save_result_value = 1;
    editor_help_file_missing_io_result_after_save_value = -1;

    opened = zoo_window_open_file(&driver.base, &window, "*MISSING.HLP");
    editor_help_file_missing_open_result_value = opened ? 1 : 0;
    editor_help_file_missing_pending_io_result_value = driver.base.io_result;
    if (opened || window.line_count != 0) return 1;
    if (!zoo_window_edit_begin(NULL, &window, &edit, 50, 18)) return 2;
    if (!zoo_window_edit_key(NULL, &window, &edit, 'X')) return 3;
    if (zoo_window_edit_key(NULL, &window, &edit, ZOO_WINDOW_KEY_ESCAPE)) return 4;
    editor_help_file_missing_save_result_value = zoo_window_save_file(&driver.base, &window, "MISSING.HLP") ? 1 : 0;
    editor_help_file_missing_io_result_after_save_value = zoo_io_result(&driver.base);
    if (editor_help_file_missing_save_result_value || editor_help_file_missing_io_result_after_save_value != 0) return 5;
    if (driver.read_opens != 1 || driver.write_opens != 1
            || driver.path_failures != 0 || driver.mode_failures != 0) return 6;
    if (editor_help_file_missing_pending_io_result_value != ZOO_IO_ERROR_FILE_NOT_OPEN) return 7;
    if (driver.output.length != 0) return 8;
    editor_help_file_missing_output_length = driver.output.length;
    editor_help_file_missing_read_opens_count = driver.read_opens;
    editor_help_file_missing_write_opens_count = driver.write_opens;
    editor_help_file_missing_path_failures_count = driver.path_failures;
    editor_help_file_missing_mode_failures_count = driver.mode_failures;
    zoo_window_close(&window);
    return 0;
}

uint8_t *window_file_output_ptr(void) { return file_output; }
int window_file_output_len(void) { return file_output_length; }
int window_file_path_failures(void) { return file_path_failures; }
int *window_file_open_results_ptr(void) { return file_open_results; }
int *window_file_open_io_results_ptr(void) { return file_open_io_results; }
int *window_file_open_io_cleared_results_ptr(void) { return file_open_io_cleared_results; }
uint8_t *window_save_file_output_ptr(void) { return save_output; }
int window_save_file_output_len(void) { return save_output_length; }
int window_save_file_path_failures(void) { return save_path_failures; }
int window_save_file_mode_failures(void) { return save_mode_failures; }
int *window_save_file_results_ptr(void) { return save_results; }
uint8_t *editor_help_file_workflow_output_ptr(void) { return editor_help_file_output; }
int editor_help_file_workflow_output_len(void) { return editor_help_file_output_length; }
int editor_help_file_workflow_read_opens(void) { return editor_help_file_read_opens; }
int editor_help_file_workflow_write_opens(void) { return editor_help_file_write_opens; }
int editor_help_file_workflow_path_failures(void) { return editor_help_file_path_failures; }
int editor_help_file_workflow_mode_failures(void) { return editor_help_file_mode_failures; }
uint8_t *editor_help_file_missing_output_ptr(void) { return editor_help_file_missing_output; }
int editor_help_file_missing_output_len(void) { return editor_help_file_missing_output_length; }
int editor_help_file_missing_read_opens(void) { return editor_help_file_missing_read_opens_count; }
int editor_help_file_missing_write_opens(void) { return editor_help_file_missing_write_opens_count; }
int editor_help_file_missing_path_failures(void) { return editor_help_file_missing_path_failures_count; }
int editor_help_file_missing_mode_failures(void) { return editor_help_file_missing_mode_failures_count; }
int editor_help_file_missing_open_result(void) { return editor_help_file_missing_open_result_value; }
int editor_help_file_missing_pending_io_result(void) { return editor_help_file_missing_pending_io_result_value; }
int editor_help_file_missing_save_result(void) { return editor_help_file_missing_save_result_value; }
int editor_help_file_missing_io_result_after_save(void) { return editor_help_file_missing_io_result_after_save_value; }
uint8_t *window_resource_file_output_ptr(void) { return resource_data_output; }
int window_resource_file_output_len(void) { return resource_data_output_length; }
int window_resource_file_open_count(void) { return resource_data_open_count; }
int window_resource_file_path_failures(void) { return resource_data_path_failures; }
int window_resource_file_open_result(void) { return resource_data_open_result; }
int window_resource_file_io_result(void) { return resource_data_io_result; }
int window_resource_file_entry_count(void) { return resource_data_entry_count; }
uint8_t *window_resource_precedence_output_ptr(void) { return resource_precedence_output; }
int window_resource_precedence_output_len(void) { return resource_precedence_output_length; }
int window_resource_precedence_resource_open_count(void) { return resource_data_open_count; }
int window_resource_precedence_external_open_count(void) { return resource_data_external_open_count; }
int window_resource_precedence_path_failures(void) { return resource_data_path_failures; }
int window_resource_precedence_open_result(void) { return resource_data_open_result; }
int window_resource_precedence_io_result(void) { return resource_data_io_result; }
int window_resource_precedence_entry_count(void) { return resource_data_entry_count; }
uint8_t *window_resource_truncated_header_output_ptr(void) { return resource_truncated_header_output; }
int window_resource_truncated_header_output_len(void) { return resource_truncated_header_output_length; }
int window_resource_truncated_header_resource_open_count(void) { return resource_truncated_header_open_count; }
int window_resource_truncated_header_external_open_count(void) { return resource_truncated_header_external_open_count; }
int window_resource_truncated_header_path_failures(void) { return resource_truncated_header_path_failures; }
int window_resource_truncated_header_open_result(void) { return resource_truncated_header_open_result; }
int window_resource_truncated_header_io_result(void) { return resource_truncated_header_io_result; }
int window_resource_truncated_header_entry_count(void) { return resource_truncated_header_entry_count; }
uint8_t *window_resource_truncated_record_output_ptr(void) { return resource_truncated_record_output; }
int window_resource_truncated_record_output_len(void) { return resource_truncated_record_output_length; }
int window_resource_truncated_record_resource_open_count(void) { return resource_truncated_record_open_count; }
int window_resource_truncated_record_external_open_count(void) { return resource_truncated_record_external_open_count; }
int window_resource_truncated_record_path_failures(void) { return resource_truncated_record_path_failures; }
int window_resource_truncated_record_open_result(void) { return resource_truncated_record_open_result; }
int window_resource_truncated_record_io_result(void) { return resource_truncated_record_io_result; }
int window_resource_truncated_record_entry_count(void) { return resource_truncated_record_entry_count; }
uint8_t *window_resource_truncated_matrix_output_ptr(void) { return resource_truncated_matrix_output; }
int window_resource_truncated_matrix_output_len(void) { return resource_truncated_matrix_output_length; }
uint8_t *window_resource_offset_past_eof_output_ptr(void) { return resource_offset_past_eof_output; }
int window_resource_offset_past_eof_output_len(void) { return resource_offset_past_eof_output_length; }
uint8_t *window_resource_offset_at_eof_output_ptr(void) { return resource_offset_at_eof_output; }
int window_resource_offset_at_eof_output_len(void) { return resource_offset_at_eof_output_length; }
