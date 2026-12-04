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
#define ZOO_WINDOW_MAX_LINES 1024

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

static bool zoo_window_edit_reserve(zoo_state *state, zoo_text_window *window, int16_t needed) {
	char **new_lines;
	uint8_t *new_lengths;
	int16_t i;

	if (window == NULL || needed < 0 || needed > ZOO_WINDOW_MAX_LINES) return false;
	if (window->line_lengths == NULL && window->line_count > 0) {
		new_lengths = (uint8_t *) malloc((size_t) window->line_count);
		if (new_lengths == NULL) return false;
		for (i = 0; i < window->line_count; i++) {
			new_lengths[i] = (uint8_t) strlen(window->lines[i]);
		}
		window->line_lengths = new_lengths;
	}
	new_lines = (char **) realloc(window->lines, sizeof(char *) * (size_t) needed);
	if (needed > 0 && new_lines == NULL) return false;
	window->lines = new_lines;
	new_lengths = (uint8_t *) realloc(window->line_lengths, sizeof(uint8_t) * (size_t) needed);
	if (needed > 0 && new_lengths == NULL) return false;
	window->line_lengths = new_lengths;

	if (state != NULL && state->board.data_heap != NULL
			&& window->pascal_heap_line_capacity < needed) {
		int16_t new_capacity = window->pascal_heap_line_capacity > 0
			? window->pascal_heap_line_capacity : 4;
		char **new_records;
		while (new_capacity < needed) new_capacity *= 2;
		new_records = (char **) realloc(window->pascal_heap_line_records,
			sizeof(char *) * (size_t) new_capacity);
		if (new_records == NULL) return false;
		memset(new_records + window->pascal_heap_line_capacity, 0,
			sizeof(char *) * (size_t) (new_capacity - window->pascal_heap_line_capacity));
		window->pascal_heap_line_records = new_records;
		window->pascal_heap_line_capacity = new_capacity;
	}
	return true;
}

static char *zoo_window_edit_new_pascal_record(zoo_state *state,
		const uint8_t *bytes, uint8_t length) {
	uint32_t offset = 0;
	char *record;
	if (state == NULL || state->board.data_heap == NULL) return NULL;
	record = zoo_board_data_heap_alloc(&state->board, ZOO_WINDOW_LINE_MAX + 1, &offset);
	if (record == NULL) return NULL;
	record[0] = (char) length;
	if (length > 0) memcpy(record + 1, bytes, length);
	zoo_board_data_heap_mark_allocated(&state->board, offset, ZOO_WINDOW_LINE_MAX + 1);
	return record;
}

static void zoo_window_edit_sync_pascal_record(zoo_text_window *window, int16_t pos) {
	char *record;
	uint8_t length;
	if (window->pascal_heap_line_records == NULL || pos < 0
			|| pos >= window->pascal_heap_line_capacity
			|| window->pascal_heap_line_records[pos] == NULL) return;
	record = window->pascal_heap_line_records[pos];
	length = zoo_window_line_length_at(window, pos);
	record[0] = (char) length;
	if (length > 0) memcpy(record + 1, window->lines[pos], length);
}

static bool zoo_window_edit_replace_bytes(zoo_text_window *window, int16_t pos,
		const uint8_t *bytes, uint8_t length) {
	char *replacement;
	if (window == NULL || pos < 0 || pos >= window->line_count
			|| window->lines == NULL || window->line_lengths == NULL) return false;
	if (length > ZOO_WINDOW_LINE_MAX) length = ZOO_WINDOW_LINE_MAX;
	replacement = (char *) malloc((size_t) length + 1);
	if (replacement == NULL) return false;
	if (length > 0 && bytes != NULL) memcpy(replacement, bytes, length);
	replacement[length] = '\0';
	free(window->lines[pos]);
	window->lines[pos] = replacement;
	window->line_lengths[pos] = length;
	zoo_window_edit_sync_pascal_record(window, pos);
	return true;
}

static void zoo_window_edit_release_pascal_record(zoo_text_window *window, int16_t pos) {
	char *record;
	if (window->pascal_heap_line_records == NULL || pos < 0
			|| pos >= window->pascal_heap_line_capacity) return;
	record = window->pascal_heap_line_records[pos];
	if (record != NULL && window->pascal_heap_board != NULL) {
		zoo_board_data_heap_release(window->pascal_heap_board, record, 0);
	}
	window->pascal_heap_line_records[pos] = NULL;
}

static bool zoo_window_edit_delete_line(zoo_state *state, zoo_text_window *window,
		int16_t pos, int16_t *new_line_pos) {
	int16_t i;
	(void) state;
	if (window->line_count <= 1) {
		return zoo_window_edit_replace_bytes(window, pos, NULL, 0);
	}
	zoo_window_edit_release_pascal_record(window, pos);
	free(window->lines[pos]);
	for (i = pos; i + 1 < window->line_count; i++) {
		window->lines[i] = window->lines[i + 1];
		window->line_lengths[i] = window->line_lengths[i + 1];
		if (window->pascal_heap_line_records != NULL
				&& i < window->pascal_heap_line_capacity) {
			window->pascal_heap_line_records[i] = window->pascal_heap_line_records[i + 1];
		}
	}
	window->line_count--;
	window->lines[window->line_count] = NULL;
	window->line_lengths[window->line_count] = 0;
	if (window->pascal_heap_line_records != NULL
			&& window->line_count < window->pascal_heap_line_capacity) {
		window->pascal_heap_line_records[window->line_count] = NULL;
	}
	if (pos >= window->line_count) *new_line_pos = window->line_count - 1;
	return true;
}

static void zoo_window_edit_pop_last_line(zoo_text_window *window) {
	int16_t pos;
	if (window == NULL || window->line_count <= 0) return;
	pos = window->line_count - 1;
	zoo_window_edit_release_pascal_record(window, pos);
	free(window->lines[pos]);
	window->line_count--;
	if (window->lines != NULL) window->lines[window->line_count] = NULL;
	if (window->line_lengths != NULL) window->line_lengths[window->line_count] = 0;
}

bool zoo_window_edit_begin(zoo_state *state, zoo_text_window *window,
		zoo_text_window_edit_state *edit, int16_t width, int16_t height) {
	if (window == NULL || edit == NULL || window->line_count < 0) return false;
	if (window->line_count == 0) zoo_window_append_pascal(state, window, "");
	if (window->line_count <= 0 || window->lines == NULL || window->line_lengths == NULL) return false;
	edit->char_pos = 1;
	edit->width = width;
	edit->height = height;
	edit->insert_mode = true;
	edit->active = true;
	window->line_pos = 0;
	return true;
}

bool zoo_window_edit_key(zoo_state *state, zoo_text_window *window,
		zoo_text_window_edit_state *edit, uint8_t key) {
	int16_t new_line_pos;
	uint8_t length;
	uint8_t changed[ZOO_WINDOW_LINE_MAX * 2 + 2];
	bool escape;
	int16_t pos;
	if (window == NULL || edit == NULL || !edit->active
			|| window->line_count <= 0 || window->lines == NULL || window->line_lengths == NULL) return false;
	pos = window->line_pos;
	if (pos < 0 || pos >= window->line_count) return false;
	new_line_pos = pos;
	length = zoo_window_line_length_at(window, pos);
	/* TextWindowEdit clamps the cursor to the current line before reading each key. */
	if (edit->char_pos >= (int16_t) length + 1) edit->char_pos = (int16_t) length + 1;
	escape = key == ZOO_WINDOW_KEY_ESCAPE;

	switch (key) {
		case ZOO_WINDOW_KEY_UP: new_line_pos = pos - 1; break;
		case ZOO_WINDOW_KEY_DOWN: new_line_pos = pos + 1; break;
		case ZOO_WINDOW_KEY_PAGE_UP: new_line_pos = pos - edit->height + 4; break;
		case ZOO_WINDOW_KEY_PAGE_DOWN: new_line_pos = pos + edit->height - 4; break;
		case ZOO_WINDOW_KEY_RIGHT:
			edit->char_pos++;
			if (edit->char_pos > length + 1) {
				edit->char_pos = 1;
				new_line_pos = pos + 1;
			}
			break;
		case ZOO_WINDOW_KEY_LEFT:
			edit->char_pos--;
			if (edit->char_pos < 1) {
				edit->char_pos = edit->width;
				new_line_pos = pos - 1;
			}
			break;
		case ZOO_WINDOW_KEY_ENTER: {
			uint8_t split = edit->char_pos > 1 ? (uint8_t) (edit->char_pos - 1) : 0;
			uint8_t prefix_length, suffix_length;
			char *new_line, *prefix_line, *record = NULL;
			int16_t i;
			if (window->line_count >= ZOO_WINDOW_MAX_LINES) break;
			if (split > length) split = length;
			prefix_length = split;
			suffix_length = (uint8_t) (length - split);
			if (!zoo_window_edit_reserve(state, window, window->line_count + 1)) break;
			new_line = (char *) malloc((size_t) suffix_length + 1);
			prefix_line = (char *) malloc((size_t) prefix_length + 1);
			if (new_line == NULL || prefix_line == NULL) {
				free(new_line);
				free(prefix_line);
				break;
			}
			if (suffix_length > 0) memcpy(new_line, window->lines[pos] + split, suffix_length);
			new_line[suffix_length] = '\0';
			if (prefix_length > 0) memcpy(prefix_line, window->lines[pos], prefix_length);
			prefix_line[prefix_length] = '\0';
			if (state != NULL && state->board.data_heap != NULL) {
				record = zoo_window_edit_new_pascal_record(state,
					(const uint8_t *) new_line, suffix_length);
				if (record == NULL) {
					free(new_line);
					free(prefix_line);
					break;
				}
			}
			for (i = window->line_count; i > pos + 1; i--) {
				window->lines[i] = window->lines[i - 1];
				window->line_lengths[i] = window->line_lengths[i - 1];
				if (window->pascal_heap_line_records != NULL
						&& i < window->pascal_heap_line_capacity) {
					window->pascal_heap_line_records[i] = window->pascal_heap_line_records[i - 1];
				}
			}
			free(window->lines[pos]);
			window->lines[pos] = prefix_line;
			window->line_lengths[pos] = prefix_length;
			window->lines[pos + 1] = new_line;
			window->line_lengths[pos + 1] = suffix_length;
			if (window->pascal_heap_line_records != NULL
					&& pos + 1 < window->pascal_heap_line_capacity) {
				window->pascal_heap_line_records[pos + 1] = record;
			}
			if (record != NULL) window->pascal_heap_board = &state->board;
			window->line_count++;
			zoo_window_edit_sync_pascal_record(window, pos);
			new_line_pos = pos + 1;
			edit->char_pos = 1;
			break;
		}
		case ZOO_WINDOW_KEY_BACKSPACE:
			if (edit->char_pos > 1) {
				uint8_t remove_index = (uint8_t) (edit->char_pos - 2);
				if (remove_index < length) {
					for (int16_t i = remove_index; i + 1 < length; i++) {
						changed[i] = (uint8_t) window->lines[pos][i + 1];
					}
					if (remove_index > 0) memcpy(changed, window->lines[pos], remove_index);
					length--;
					if (!zoo_window_edit_replace_bytes(window, pos, changed, length)) return false;
				}
				edit->char_pos--;
			} else if (length == 0) {
				if (!zoo_window_edit_delete_line(state, window, pos, &new_line_pos)) return false;
				new_line_pos = pos - 1;
				edit->char_pos = edit->width;
			}
			break;
		case ZOO_WINDOW_KEY_INSERT: edit->insert_mode = !edit->insert_mode; break;
		case ZOO_WINDOW_KEY_DELETE:
			if (edit->char_pos >= 1 && edit->char_pos <= length) {
				uint8_t remove_index = (uint8_t) (edit->char_pos - 1);
				if (remove_index > 0) memcpy(changed, window->lines[pos], remove_index);
				for (int16_t i = remove_index; i + 1 < length; i++) {
					changed[i] = (uint8_t) window->lines[pos][i + 1];
				}
				if (!zoo_window_edit_replace_bytes(window, pos, changed, (uint8_t) (length - 1))) return false;
			}
			break;
		case ZOO_WINDOW_KEY_CTRL_Y:
			if (!zoo_window_edit_delete_line(state, window, pos, &new_line_pos)) return false;
			break;
		default:
			if (key >= 32 && edit->char_pos < edit->width - 7) {
				uint8_t prefix_length = edit->char_pos > 1 ? (uint8_t) (edit->char_pos - 1) : 0;
				uint8_t suffix_start, suffix_length;
				uint16_t total;
				if (prefix_length > length) prefix_length = length;
				if (!edit->insert_mode) {
					suffix_start = (uint8_t) edit->char_pos;
					suffix_length = suffix_start < length ? (uint8_t) (length - suffix_start) : 0;
					total = (uint16_t) prefix_length + 1 + suffix_length;
					if (prefix_length > 0) memcpy(changed, window->lines[pos], prefix_length);
					changed[prefix_length] = key;
					if (suffix_length > 0) memcpy(changed + prefix_length + 1,
						window->lines[pos] + suffix_start, suffix_length);
				} else if (length < edit->width - 8) {
					suffix_start = prefix_length;
					suffix_length = suffix_start < length ? (uint8_t) (length - suffix_start) : 0;
					total = (uint16_t) prefix_length + 1 + suffix_length;
					if (prefix_length > 0) memcpy(changed, window->lines[pos], prefix_length);
					changed[prefix_length] = key;
					if (suffix_length > 0) memcpy(changed + prefix_length + 1,
						window->lines[pos] + suffix_start, suffix_length);
				} else {
					break;
				}
				if (total > ZOO_WINDOW_LINE_MAX) total = ZOO_WINDOW_LINE_MAX;
				if (!zoo_window_edit_replace_bytes(window, pos, changed, (uint8_t) total)) return false;
				edit->char_pos++;
			}
			break;
	}

	if (new_line_pos < 0) new_line_pos = 0;
	else if (new_line_pos >= window->line_count) new_line_pos = window->line_count - 1;
	window->line_pos = new_line_pos;
	if (escape) {
		if (window->line_count > 0
				&& zoo_window_line_length_at(window, window->line_count - 1) == 0) {
			zoo_window_edit_pop_last_line(window);
		}
		edit->active = false;
		return false;
	}
	return true;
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
	if (!h.opened) {
		io->io_result = h.io_result != 0 ? h.io_result : ZOO_IO_ERROR_FILE_NOT_FOUND;
		(void) zoo_io_result(io); /* TextWindowOpenFile's loop consumes failed Reset. */
		io->io_result = ZOO_IO_ERROR_FILE_NOT_OPEN; /* Close on the unopened text file. */
	} else if (h.io_result != 0) {
		io->io_result = h.io_result;
	}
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
	if (h.io_result != 0) io->io_result = h.io_result;
	else if (!h.opened) io->io_result = ZOO_IO_ERROR_FILE_NOT_FOUND;
	if (!h.opened || h.func_write == NULL) success = false;
	if (zoo_io_result(io) != 0) success = false;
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
