/**
 * Copyright (c) 2020 Adrian Siekierka
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

#include <stdlib.h>
#include <string.h>
#include "zoo_internal.h"

#define ZOO_WINDOW_LINE_MAX 50

char *zoo_window_line_at(zoo_text_window *window, int pos) {
	if (pos >= 0 && pos < window->line_count) {
		return window->lines[pos];
	} else {
		return NULL;
	}
}

uint8_t zoo_window_line_length_at(zoo_text_window *window, int pos) {
	if (pos < 0 || pos >= window->line_count) return 0;
	if (window->line_lengths != NULL) return window->line_lengths[pos];
	return (uint8_t) strlen(window->lines[pos]);
}

char *zoo_window_line_selected(zoo_text_window *window) {
	return zoo_window_line_at(window, window->line_pos);
}

void zoo_window_append_bytes(zoo_text_window *window, const uint8_t *text, uint8_t length) {
	char *buffer;
	char **new_lines;
	uint8_t *new_lengths;
	int16_t old_count = window->line_count;
	int16_t i;
	if (old_count < 0) old_count = 0;
	if (length > ZOO_WINDOW_LINE_MAX) length = ZOO_WINDOW_LINE_MAX;
	if (text == NULL) length = 0;
	buffer = malloc((size_t) length + 1);
	if (buffer == NULL) return;
	if (length > 0 && text != NULL) memcpy(buffer, text, length);
	buffer[length] = '\0';

	if (old_count > 0) {
		new_lines = realloc(window->lines, sizeof(char*) * (old_count + 1));
	} else {
		new_lines = malloc(sizeof(char*));
	}
	if (new_lines == NULL) { free(buffer); return; }
	window->lines = new_lines;
	if (window->line_lengths == NULL && old_count > 0) {
		new_lengths = malloc(sizeof(uint8_t) * old_count);
		if (new_lengths == NULL) { free(buffer); return; }
		for (i = 0; i < old_count; i++) {
			new_lengths[i] = (uint8_t) strlen(window->lines[i]);
		}
	} else if (old_count > 0) {
		new_lengths = realloc(window->line_lengths, sizeof(uint8_t) * (old_count + 1));
		if (new_lengths == NULL) { free(buffer); return; }
	} else {
		new_lengths = malloc(sizeof(uint8_t));
		if (new_lengths == NULL) { free(buffer); return; }
	}
	window->line_lengths = new_lengths;
	window->lines[old_count] = buffer;
	window->line_lengths[old_count] = length;
	window->line_count = old_count + 1;
}

void zoo_window_append(zoo_text_window *window, const char *text) {
	size_t length = strlen(text);
	if (length > ZOO_WINDOW_LINE_MAX) length = ZOO_WINDOW_LINE_MAX;
	zoo_window_append_bytes(window, (const uint8_t *) text, (uint8_t) length);
}

void zoo_window_append_pascal(zoo_state *state, zoo_text_window *window, const char *text) {
	char *record = NULL;
	uint32_t offset = 0;
	int16_t buflen = strlen(text);
	int16_t line_index = window->line_count < 0 ? 0 : window->line_count;
	int16_t needed = line_index + 1;

	if (buflen > ZOO_WINDOW_LINE_MAX) buflen = ZOO_WINDOW_LINE_MAX;
	if (state != NULL && state->board.data_heap != NULL) {
		if (window->pascal_heap_line_capacity < needed) {
			int16_t new_capacity = window->pascal_heap_line_capacity > 0
				? window->pascal_heap_line_capacity : 4;
			char **new_records;
			while (new_capacity < needed) new_capacity *= 2;
			new_records = (char **) realloc(window->pascal_heap_line_records,
				sizeof(char *) * (size_t) new_capacity);
			if (new_records != NULL) {
				memset(new_records + window->pascal_heap_line_capacity, 0,
					sizeof(char *) * (size_t) (new_capacity - window->pascal_heap_line_capacity));
				window->pascal_heap_line_records = new_records;
				window->pascal_heap_line_capacity = new_capacity;
			}
		}
		if (window->pascal_heap_line_capacity >= needed) {
			window->pascal_heap_line_records[line_index] = NULL;
			record = zoo_board_data_heap_alloc(&state->board, ZOO_WINDOW_LINE_MAX + 1, &offset);
			if (record != NULL) {
				record[0] = (char) buflen;
				memcpy(record + 1, text, (size_t) buflen);
				zoo_board_data_heap_mark_allocated(&state->board, offset, ZOO_WINDOW_LINE_MAX + 1);
				window->pascal_heap_line_records[line_index] = record;
				window->pascal_heap_board = &state->board;
			}
		}
	}

	zoo_window_append(window, text);
}

void zoo_window_close(zoo_text_window *window) {
	int16_t i;

	for (i = 0; i < window->line_count; i++) {
		free(window->lines[i]);
	}
	free(window->lines);
	free(window->line_lengths);
	if (window->pascal_heap_board != NULL && window->pascal_heap_line_records != NULL) {
		for (i = window->line_count - 1; i >= 0; i--) {
			if (i < window->pascal_heap_line_capacity
				&& window->pascal_heap_line_records[i] != NULL) {
				zoo_board_data_heap_release(window->pascal_heap_board,
					window->pascal_heap_line_records[i], 0);
			}
		}
	}
	free(window->pascal_heap_line_records);

	window->line_pos = 0;
	window->line_count = 0;
	window->lines = NULL;
	window->line_lengths = NULL;
	window->pascal_heap_line_records = NULL;
	window->pascal_heap_line_capacity = 0;
	window->pascal_heap_board = NULL;
}

void zoo_window_append_file(zoo_text_window *window, zoo_io_handle *h) {
	uint8_t str[ZOO_WINDOW_LINE_MAX];
	uint8_t c;
	int16_t i = 0;
	bool line_started = false;
	bool previous_was_cr = false;

	while (h->func_read(h, (uint8_t*) &c, 1) > 0) {
		if (c == '\x1A') {
			break;
		} else if (c == '\x0D') {
			zoo_window_append_bytes(window, str, (uint8_t) i);
			i = 0;
			line_started = false;
			previous_was_cr = true;
		} else if (c == '\x0A' && previous_was_cr) {
			previous_was_cr = false;
		} else {
			previous_was_cr = false;
			if (i < ZOO_WINDOW_LINE_MAX) str[i++] = c;
			line_started = true;
		}
	}

	if (line_started) {
		zoo_window_append_bytes(window, str, (uint8_t) i);
	}
}

bool zoo_window_open_file(zoo_io_driver *io, zoo_text_window *window, const char *filename) {
	char path[ZOO_WINDOW_LINE_MAX + 1];
	zoo_io_handle h;
	size_t path_len = 0;
	bool has_extension = false;
	size_t i;

	while (path_len < ZOO_WINDOW_LINE_MAX && filename[path_len] != '\0') {
		path[path_len] = filename[path_len];
		if (filename[path_len] == '.') has_extension = true;
		path_len++;
	}
	if (!has_extension) {
		static const char extension[] = ".HLP";
		for (i = 0; extension[i] != '\0' && path_len < ZOO_WINDOW_LINE_MAX; i++) {
			path[path_len++] = extension[i];
		}
	}
	if (path_len > 0 && path[0] == '*') {
		for (i = 1; i < path_len; i++) path[i - 1] = path[i];
		path_len--;
	}
	for (i = 0; i < path_len; i++) {
		if (path[i] >= 'a' && path[i] <= 'z') path[i] = (char) (path[i] - 'a' + 'A');
	}
	path[path_len] = '\0';

	h = io->func_open_file(io, path, MODE_READ);
	zoo_window_append_file(window, &h);
	h.func_close(&h);

	return window->line_count > 0;
}

bool zoo_window_save_file(zoo_io_driver *io, zoo_text_window *window, const char *filename) {
	static const uint8_t newline[] = { '\r', '\n' };
	zoo_io_handle h;
	bool success = true;
	int i;

	if (io == NULL || io->read_only || io->func_open_file == NULL || window == NULL || filename == NULL) return false;
	if (window->line_count > 0 && window->lines == NULL) return false;

	h = io->func_open_file(io, filename, MODE_WRITE);
	if (!h.opened || h.func_write == NULL) success = false;
	for (i = 0; success && i < window->line_count; i++) {
		uint8_t length = zoo_window_line_length_at(window, i);
		if (length > ZOO_WINDOW_LINE_MAX || window->lines[i] == NULL) {
			success = false;
			break;
		}
		if (length > 0 && h.func_write(&h, (const uint8_t *) window->lines[i], length) != length) {
			success = false;
			break;
		}
		if (h.func_write(&h, newline, sizeof(newline)) != sizeof(newline)) {
			success = false;
			break;
		}
	}
	if (h.func_close != NULL) h.func_close(&h);
	return success;
}
