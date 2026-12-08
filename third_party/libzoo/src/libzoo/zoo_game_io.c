/**
 * Copyright (c) 2020 Adrian Siekierka
 *
 * Based on a reconstruction of code from ZZT,
 * Copyright 1991 Epic MegaGames, used with permission.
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

#define zoo_io_read_byte(h) (h)->func_getc((h))

static int16_t zoo_io_i16_from_u16(uint16_t bits) {
	/* Map Pascal's little-endian two's-complement word without narrowing out of range. */
	int32_t value = (bits <= 0x7FFFu) ? (int32_t) bits : (int32_t) bits - 0x10000;
	return (int16_t) value;
}

static int8_t zoo_io_i8_from_u8(uint8_t bits) {
	/* Packed stat steps are Pascal ShortInt values encoded as raw bytes. */
	int16_t value = (bits <= 0x7Fu) ? (int16_t) bits : (int16_t) bits - 0x100;
	return (int8_t) value;
}

static uint8_t zoo_io_write_bool(bool value, bool raw_valid, uint8_t raw_value) {
	if (raw_valid && ((raw_value != 0) == value)) return raw_value;
	return value ? 1 : 0;
}

static int zoo_io_pstring_raw_visible_len(const uint8_t *raw_data, int raw_len) {
	int visible_len;
	for (visible_len = 0; visible_len < raw_len && raw_data[visible_len] != 0; visible_len++);
	return visible_len;
}

void zoo_io_pstring_assign_pascal(char *text, size_t max_length, uint8_t *raw_data,
		uint8_t *raw_length, bool *raw_valid, const char *value, size_t value_length) {
	if (value_length > max_length) value_length = max_length;
	memcpy(raw_data, value, value_length);
	memcpy(text, value, value_length);
	text[value_length] = '\0';
	*raw_length = (uint8_t) value_length;
	*raw_valid = true;
}

bool zoo_io_pstring_matches_pascal(const char *text, size_t max_length, const uint8_t *raw_data,
		uint8_t raw_length, bool raw_valid, const char *value, size_t value_length) {
	size_t current_length;
	const uint8_t *current_data;

	if (raw_valid) {
		current_length = raw_length > max_length ? max_length : raw_length;
		current_data = raw_data;
	} else {
		current_length = strnlen(text, max_length);
		current_data = (const uint8_t *) text;
	}

	return current_length == value_length && memcmp(current_data, value, value_length) == 0;
}

void zoo_io_world_info_clear_pascal_strings(zoo_world_info *info) {
	int i;

	// Short-string assignment changes the length and prefix, leaving its tail in place.
	zoo_io_pstring_assign_pascal(info->name, sizeof(info->name) - 1,
		info->io_name_data, &info->io_name_length, &info->io_name_valid, "", 0);
	for (i = 0; i < ZOO_MAX_FLAG; i++) {
		zoo_io_pstring_assign_pascal(info->flags[i], sizeof(info->flags[i]) - 1,
			info->io_flag_data[i], &info->io_flag_lengths[i], &info->io_flag_valid[i], "", 0);
	}
}

static int16_t zoo_io_read_short(zoo_io_handle *h) {
	uint16_t low = h->func_getc(h);
	uint16_t high = h->func_getc(h);
	return zoo_io_i16_from_u16((uint16_t) (low | (high << 8)));
}

static zoo_tile zoo_io_read_tile(zoo_io_handle *h) {
	zoo_tile tile;
	tile.element = h->func_getc(h);
	tile.color = h->func_getc(h);
	return tile;
}

static void zoo_io_read_pstring(zoo_io_handle *h, int p_len, char *str, int str_len, bool external) {
	int len = h->func_getc(h);
	if (len > p_len) len = p_len;
	if (len > str_len) len = str_len;
	int slen = h->func_read(h, (uint8_t*) str, len);
	if (external)
		h->func_skip(h, p_len - len);
	str[slen] = 0;
}

static void zoo_io_read_pstring_fixed(zoo_io_handle *h, int p_len, char *str, int str_len,
		uint8_t *raw_len, uint8_t *raw_data) {
	int len = h->func_getc(h);
	if (raw_len != NULL) *raw_len = (uint8_t) len;
	memset(raw_data, 0, p_len);
	h->func_read(h, raw_data, p_len);
	if (len > p_len) len = p_len;
	if (len > str_len) len = str_len;
	memcpy(str, raw_data, len);
	str[len] = 0;
}

#define zoo_io_write_byte(h, v) (h)->func_putc((h), (v))

static void zoo_io_write_short(zoo_io_handle *h, int16_t v) {
	uint16_t bits = (uint16_t) v;
	h->func_putc(h, (uint8_t) bits);
	h->func_putc(h, (uint8_t) (bits >> 8));
}

static void zoo_io_write_tile(zoo_io_handle *h, zoo_tile tile) {
	h->func_putc(h, tile.element);
	h->func_putc(h, tile.color);
}

static void zoo_io_write_pstring(zoo_io_handle *h, int p_len, const char *str, int str_len, bool external) {
	str_len = strnlen(str, str_len);
	if (str_len > p_len) str_len = p_len;

	h->func_putc(h, str_len);
	h->func_write(h, (uint8_t *) str, str_len);
	if (external)
		h->func_skip(h, p_len - str_len);
}

static void zoo_io_write_pstring_fixed(zoo_io_handle *h, int p_len, const char *str, int str_len,
		bool raw_valid, uint8_t raw_len, const uint8_t *raw_data) {
	int visible_len = raw_len > p_len ? p_len : raw_len;
	int raw_visible_len = zoo_io_pstring_raw_visible_len(raw_data, visible_len);
	int current_len = strnlen(str, str_len);
	// C's string view stops at an embedded NUL, but Pascal short strings retain
	// their explicit length. Preserve the raw record when its visible prefix is
	// unchanged so bytes after the NUL and the original length survive a save.
	if (raw_valid && current_len == raw_visible_len && memcmp(str, raw_data, raw_visible_len) == 0) {
		h->func_putc(h, raw_len);
		h->func_write(h, raw_data, p_len);
	} else {
		if (current_len > p_len) current_len = p_len;
		h->func_putc(h, current_len);
		h->func_write(h, (const uint8_t *) str, current_len);
		if (current_len < p_len)
			h->func_write(h, raw_data + current_len, p_len - current_len);
	}
}

static void zoo_io_stat_read(zoo_io_handle *h, zoo_stat *stat) {
	stat->x = zoo_io_read_byte(h);
	stat->y = zoo_io_read_byte(h);
	stat->step_x = zoo_io_read_short(h);
	stat->step_y = zoo_io_read_short(h);
	stat->cycle = zoo_io_read_short(h);
	stat->p1 = zoo_io_read_byte(h);
	stat->p2 = zoo_io_read_byte(h);
	stat->p3 = zoo_io_read_byte(h);
	stat->follower = zoo_io_read_short(h);
	stat->leader = zoo_io_read_short(h);
	stat->under = zoo_io_read_tile(h);
	h->func_read(h, stat->io_data_pointer, sizeof(stat->io_data_pointer));
	stat->data_pos = zoo_io_read_short(h);
	stat->data_len = zoo_io_read_short(h);
	h->func_read(h, stat->io_reserved, sizeof(stat->io_reserved));
}

static void zoo_io_stat_write(zoo_io_handle *h, zoo_stat *stat) {
	zoo_io_write_byte(h, stat->x);
	zoo_io_write_byte(h, stat->y);
	zoo_io_write_short(h, stat->step_x);
	zoo_io_write_short(h, stat->step_y);
	zoo_io_write_short(h, stat->cycle);
	zoo_io_write_byte(h, stat->p1);
	zoo_io_write_byte(h, stat->p2);
	zoo_io_write_byte(h, stat->p3);
	zoo_io_write_short(h, stat->follower);
	zoo_io_write_short(h, stat->leader);
	zoo_io_write_tile(h, stat->under);
	h->func_write(h, stat->io_data_pointer, sizeof(stat->io_data_pointer));
	zoo_io_write_short(h, stat->data_pos);
	zoo_io_write_short(h, stat->data_len);
	h->func_write(h, stat->io_reserved, sizeof(stat->io_reserved));
}

static void zoo_io_packed_stat_read(zoo_io_handle *h, zoo_stat *stat) {
	uint8_t flags = zoo_io_read_byte(h);

	stat->x = zoo_io_read_byte(h);
	stat->y = zoo_io_read_byte(h);
	if (flags & 0x01) {
		if (flags & 0x10) {
			stat->step_x = zoo_io_read_short(h);
			stat->step_y = zoo_io_read_short(h);
		} else {
			stat->step_x = zoo_io_i8_from_u8(zoo_io_read_byte(h));
			stat->step_y = zoo_io_i8_from_u8(zoo_io_read_byte(h));
		}
	}
	stat->cycle = (flags & 0x08) ? zoo_io_read_short(h) : (uint8_t)zoo_io_read_byte(h);
	stat->p1 = zoo_io_read_byte(h);
	stat->p2 = zoo_io_read_byte(h);
	stat->p3 = zoo_io_read_byte(h);
	if (flags & 0x02) {
		stat->follower = zoo_io_read_short(h);
		stat->leader = zoo_io_read_short(h);
	}
	stat->under = zoo_io_read_tile(h);
	if (flags & 0x04) {
#ifdef ZOO_USE_ROM_POINTERS
		h->func_read(h, &stat->data, 4);
#endif
		stat->data_pos = zoo_io_read_short(h);
		stat->data_len = zoo_io_read_short(h);
	}
#ifdef ZOO_NO_OBJECT_CODE_WRITES
	if (flags & 0x20) {
		stat->label_cache_chr2 = zoo_io_read_byte(h);
	}
#endif
	h->func_read(h, stat->io_data_pointer, sizeof(stat->io_data_pointer));
	h->func_read(h, stat->io_reserved, sizeof(stat->io_reserved));
}

static void zoo_io_packed_stat_write(zoo_io_handle *h, zoo_stat *stat) {
	uint8_t flags = 0;
	if (stat->step_x != 0 || stat->step_y != 0) flags |= 0x01;
	if (stat->follower != -1 || stat->leader != -1) flags |= 0x02;
	// TStat.DataPos is part of the Pascal record even when DataLen is zero.
	// Keep the optional pair when a board carries a stale nonzero position.
	if (stat->data_len != 0 || stat->data_pos != 0) flags |= 0x04;
	if (stat->cycle < 0 || stat->cycle > 255) flags |= 0x08;
	if (stat->step_x < -128 || stat->step_x > 127 || stat->step_y < -128 || stat->step_y > 127) flags |= 0x10;
#ifdef ZOO_NO_OBJECT_CODE_WRITES
	if (stat->label_cache_chr2 != 0) flags |= 0x20;
#endif

	zoo_io_write_byte(h, flags);

	zoo_io_write_byte(h, stat->x);
	zoo_io_write_byte(h, stat->y);
	if (flags & 0x01) {
		if (flags & 0x10) {
			zoo_io_write_short(h, stat->step_x);
			zoo_io_write_short(h, stat->step_y);
		} else {
			zoo_io_write_byte(h, stat->step_x);
			zoo_io_write_byte(h, stat->step_y);
		}
	}
	if (flags & 0x08) zoo_io_write_short(h, stat->cycle);
	else zoo_io_write_byte(h, stat->cycle);
	zoo_io_write_byte(h, stat->p1);
	zoo_io_write_byte(h, stat->p2);
	zoo_io_write_byte(h, stat->p3);
	if (flags & 0x02) {
		zoo_io_write_short(h, stat->follower);
		zoo_io_write_short(h, stat->leader);
	}
	zoo_io_write_tile(h, stat->under);
	if (flags & 0x04) {
#ifdef ZOO_USE_ROM_POINTERS
		h->func_write(h, &stat->data, 4);
#endif
		zoo_io_write_short(h, stat->data_pos);
		zoo_io_write_short(h, stat->data_len);
	}
#ifdef ZOO_NO_OBJECT_CODE_WRITES
	if (flags & 0x20) {
		zoo_io_write_byte(h, stat->label_cache_chr2);
	}
#endif
	h->func_write(h, stat->io_data_pointer, sizeof(stat->io_data_pointer));
	h->func_write(h, stat->io_reserved, sizeof(stat->io_reserved));
}

size_t zoo_io_board_max_length(zoo_board *board) {
	int ix;
	size_t size = 0;

	// board name
	size += 51;
	// max buffer size (TODO: RLE pass)
	size += ZOO_BOARD_WIDTH * ZOO_BOARD_HEIGHT * 3;
	// board info
	size += 86;
	// preserved Pascal short-string padding and board-info reserved bytes
	size += 112;
	// stat count
	size += 2;
	// stats
	for (ix = 0; ix <= board->stat_count; ix++) {
		size += 33 + sizeof(((zoo_stat *) 0)->io_data_pointer) + sizeof(((zoo_stat *) 0)->io_reserved);
#ifdef ZOO_STORE_LABEL_CACHE
		if (board->stats[ix].data_len > 0)
			size += board->stats[ix].label_cache_size * 3;
#endif
#ifndef ZOO_USE_ROM_POINTERS
		if (board->stats[ix].data_len > 0)
			size += board->stats[ix].data_len;
#endif
	}

	return size;
}

static int zoo_io_board_write_internal(zoo_io_handle *h, zoo_board *board, bool external) {
	int ix, iy;
	zoo_rle_tile rle;
	zoo_stat *stat;

	if (external) {
		zoo_io_write_pstring_fixed(h, 50, board->name, sizeof(board->name) - 1,
			board->io_name_valid, board->io_name_length, board->io_name_data);
	} else {
		zoo_io_write_pstring(h, 50, board->name, sizeof(board->name) - 1, false);
		zoo_io_write_byte(h, board->io_name_valid ? 1 : 0);
		zoo_io_write_byte(h, board->io_name_length);
		h->func_write(h, board->io_name_data, sizeof(board->io_name_data));
	}

	ix = 1;
	iy = 1;
	rle.count = 1;
	rle.tile = board->tiles[ix][iy];
	do {
		ix++;
		if (ix > ZOO_BOARD_WIDTH) {
			ix = 1;
			iy++;
		}

		if (
			(board->tiles[ix][iy].color == rle.tile.color)
			&& (board->tiles[ix][iy].element == rle.tile.element)
			&& (rle.count < 255)
			&& (iy <= ZOO_BOARD_HEIGHT)
		) {
			rle.count++;
		} else {
			zoo_io_write_byte(h, rle.count);
			zoo_io_write_tile(h, rle.tile);
			rle.tile = board->tiles[ix][iy];
			rle.count = 1;
		}
	} while (iy <= ZOO_BOARD_HEIGHT);

	zoo_io_write_byte(h, board->info.max_shots);
	zoo_io_write_byte(h, zoo_io_write_bool(board->info.is_dark,
		board->info.io_boolean_bytes_valid, board->info.io_is_dark_byte));
	for (ix = 0; ix < 4; ix++)
		zoo_io_write_byte(h, board->info.neighbor_boards[ix]);
	zoo_io_write_byte(h, zoo_io_write_bool(board->info.reenter_when_zapped,
		board->info.io_boolean_bytes_valid, board->info.io_reenter_when_zapped_byte));
	if (external) {
		zoo_io_write_pstring_fixed(h, 58, board->info.message, ZOO_LEN_MESSAGE,
			board->info.io_message_valid, board->info.io_message_length, board->info.io_message_data);
	} else {
		zoo_io_write_pstring(h, 58, board->info.message, ZOO_LEN_MESSAGE, false);
		zoo_io_write_byte(h, board->info.io_message_valid ? 1 : 0);
		zoo_io_write_byte(h, board->info.io_message_length);
		h->func_write(h, board->info.io_message_data, sizeof(board->info.io_message_data));
	}
	zoo_io_write_byte(h, board->info.start_player_x);
	zoo_io_write_byte(h, board->info.start_player_y);
	zoo_io_write_short(h, board->info.time_limit_sec);
	h->func_write(h, board->info.io_reserved, sizeof(board->info.io_reserved));

	zoo_io_write_short(h, board->stat_count);
	stat = &board->stats[0];
	for (ix = 0; ix <= board->stat_count; ix++, stat++) {
		if (stat->data_len > 0) {
			for (iy = 1; iy < ix; iy++) {
				if (board->stats[iy].data == stat->data) {
					stat->data_len = -iy;
				}
			}
		}

		if (external) zoo_io_stat_write(h, stat);
		else zoo_io_packed_stat_write(h, stat);

		if (stat->data_len > 0) {
			if (!external) {
#ifndef ZOO_USE_ROM_POINTERS
				h->func_write(h, (uint8_t *) stat->data, stat->data_len);
#endif
#ifdef ZOO_STORE_LABEL_CACHE
				zoo_io_write_short(h, stat->label_cache_size);
				for (iy = 0; iy < stat->label_cache_size; iy++) {
					zoo_io_write_short(h, stat->label_cache[iy].pos);
					zoo_io_write_byte(h, stat->label_cache[iy].zapped);
				}
#endif
			} else {
				h->func_write(h, (uint8_t *) stat->data, stat->data_len);
			}
			zoo_stat_free(stat);
		}
	}

	return 0;
}

/* Retain a DOS zero-length pointer's nullness and equality without turning
   its serialized address into a host pointer or dereferencing it. */
void zoo_io_restore_zero_pointer(zoo_board *board, int stat_id) {
	zoo_stat *stat = &board->stats[stat_id];
	static const uint8_t nil_pointer[4] = {0, 0, 0, 0};
	int i;
	if (memcmp(stat->io_data_pointer, nil_pointer, sizeof(nil_pointer)) == 0) return;
	for (i = 0; i < stat_id; i++) {
		zoo_stat *prior = &board->stats[i];
		if (prior->data_len == 0 && prior->data_is_opaque &&
				memcmp(prior->io_data_pointer, stat->io_data_pointer, sizeof(nil_pointer)) == 0) {
			stat->data = prior->data;
			stat->data_is_opaque = true;
			return;
		}
	}
	stat->data = (char *) stat->io_data_pointer;
	stat->data_is_opaque = true;
}

void zoo_io_resolve_stat_alias(zoo_stat *stat, const zoo_stat *source, bool external) {
	stat->data = source->data;
	stat->data_len = source->data_len;
	stat->data_in_heap = source->data_in_heap;
	stat->data_heap_offset = source->data_heap_offset;
	stat->data_is_opaque = source->data_is_opaque;
	stat->data_cleared_by_heap_reset = source->data_cleared_by_heap_reset;
	if (external && source->data_len == 0) {
		if (source->data == NULL)
			memset(stat->io_data_pointer, 0, sizeof(stat->io_data_pointer));
		else
			memcpy(stat->io_data_pointer, source->io_data_pointer, sizeof(stat->io_data_pointer));
	}
}

int zoo_io_board_write(zoo_io_handle *h, zoo_board *board) {
	return zoo_io_board_write_internal(h, board, true);
}

static int zoo_io_board_read_internal(zoo_io_handle *h, zoo_board *board, bool external) {
	int ix, iy;
	int16_t forward_alias[ZOO_MAX_STAT + 2] = {0};
	zoo_rle_tile rle;
	zoo_stat *stat;
#ifdef ZOO_USE_ROM_POINTERS
	bool is_rom = h->func_getptr != NULL && platform_is_rom_ptr(h->func_getptr(h));
#endif
	zoo_board_data_heap_reset(board);

	if (external) {
		zoo_io_read_pstring_fixed(h, 50, board->name, sizeof(board->name) - 1,
			&board->io_name_length, board->io_name_data);
		board->io_name_valid = true;
	} else {
		zoo_io_read_pstring(h, 50, board->name, sizeof(board->name) - 1, false);
		board->io_name_valid = zoo_io_read_byte(h) != 0;
		board->io_name_length = zoo_io_read_byte(h);
		h->func_read(h, board->io_name_data, sizeof(board->io_name_data));
	}

	ix = 1;
	iy = 1;
	rle.count = 0;
	do {
		if (rle.count <= 0) {
			rle.count = zoo_io_read_byte(h);
			rle.tile = zoo_io_read_tile(h);
		}
		board->tiles[ix][iy] = rle.tile;
		ix++;
		if (ix > ZOO_BOARD_WIDTH) {
			ix = 1;
			iy++;
		}
		rle.count--;
	} while (iy <= ZOO_BOARD_HEIGHT);

	board->info.max_shots = zoo_io_read_byte(h);
	board->info.io_is_dark_byte = zoo_io_read_byte(h);
	board->info.is_dark = board->info.io_is_dark_byte != 0;
	for (ix = 0; ix < 4; ix++)
		board->info.neighbor_boards[ix] = zoo_io_read_byte(h);
	board->info.io_reenter_when_zapped_byte = zoo_io_read_byte(h);
	board->info.reenter_when_zapped = board->info.io_reenter_when_zapped_byte != 0;
	board->info.io_boolean_bytes_valid = true;
	if (external) {
		zoo_io_read_pstring_fixed(h, 58, board->info.message, ZOO_LEN_MESSAGE,
			&board->info.io_message_length, board->info.io_message_data);
		board->info.io_message_valid = true;
	} else {
		zoo_io_read_pstring(h, 58, board->info.message, ZOO_LEN_MESSAGE, false);
		board->info.io_message_valid = zoo_io_read_byte(h) != 0;
		board->info.io_message_length = zoo_io_read_byte(h);
		h->func_read(h, board->info.io_message_data, sizeof(board->info.io_message_data));
	}
	board->info.start_player_x = zoo_io_read_byte(h);
	board->info.start_player_y = zoo_io_read_byte(h);
	board->info.time_limit_sec = zoo_io_read_short(h);
	h->func_read(h, board->info.io_reserved, sizeof(board->info.io_reserved));

	board->stat_count = zoo_io_read_short(h);
	stat = &board->stats[0];

	if (board->stat_count > (ZOO_MAX_STAT + 1)) {
		// more stats than we can load
		return ZOO_ERROR_INVAL;
	}

	for (ix = 0; ix <= board->stat_count; ix++, stat++) {
		zoo_stat_clear(stat);

		if (external) zoo_io_stat_read(h, stat);
		else zoo_io_packed_stat_read(h, stat);

		if (stat->data_len > 0) {
#ifdef ZOO_USE_ROM_POINTERS
			if (is_rom) {
				stat->data = (char*) h->func_getptr(h);
				h->func_skip(h, stat->data_len);
			} else if (!external) {
				// If not from external ROM, stat->data should be correct,
				// and there should be no text following.
			} else {
				stat->data = zoo_board_data_heap_alloc(board,
					(uint32_t) stat->data_len, &stat->data_heap_offset);
				if (stat->data == NULL)
					return ZOO_ERROR_NOMEM;
				stat->data_in_heap = true;
				h->func_read(h, (uint8_t *) stat->data, stat->data_len);
			}
#else
			stat->data = zoo_board_data_heap_alloc(board,
				(uint32_t) stat->data_len, &stat->data_heap_offset);
			if (stat->data == NULL)
				return ZOO_ERROR_NOMEM;
			stat->data_in_heap = true;
			h->func_read(h, (uint8_t *) stat->data, stat->data_len);
#endif
#ifdef ZOO_STORE_LABEL_CACHE
			if (!external) {
				stat->label_cache_size = zoo_io_read_short(h);
				if (stat->label_cache_size > 0) {
					stat->label_cache = malloc(sizeof(zoo_stat_label) * stat->label_cache_size);
					if (stat->label_cache == NULL)
						return ZOO_ERROR_NOMEM;
				}
				for (iy = 0; iy < stat->label_cache_size; iy++) {
					stat->label_cache[iy].pos = zoo_io_read_short(h);
					stat->label_cache[iy].zapped = zoo_io_read_byte(h);
				}
			}
#endif
		} else if (stat->data_len < 0) {
			// Pascal stores shared object code as a negative stat reference.
			// Keep controlled nil self/forward references without interpreting
			// a serialized DOS pointer as a host address. A forward alias can be
			// upgraded to a non-nil zero-length identity after its target is read.
			int source_stat_id = -(int) stat->data_len;
			zoo_stat *source_stat;
			static const uint8_t nil_pointer[4] = {0, 0, 0, 0};

			if (source_stat_id <= 0 || source_stat_id > board->stat_count)
				return ZOO_ERROR_INVAL;

			source_stat = &board->stats[source_stat_id];
			if (source_stat_id == ix) {
				// BoardOpen first copies this TStat, then assigns Data and DataLen
				// from Board.Stats[ix] itself. A nil pointer stays nil. A non-nil
				// DOS pointer is retained only as an opaque identity token: its
				// numeric value is not a valid host address and must never be read.
				if (source_stat->data != NULL || source_stat->data_cleared_by_heap_reset)
					return ZOO_ERROR_INVAL;
				if (memcmp(source_stat->io_data_pointer, nil_pointer, sizeof(nil_pointer)) != 0) {
					source_stat->data = (char *) source_stat->io_data_pointer;
					source_stat->data_is_opaque = true;
				}
				continue;
			}
			if (source_stat_id > ix &&
					(source_stat->data_len != 0 || source_stat->data != NULL ||
					 source_stat->data_cleared_by_heap_reset))
				return ZOO_ERROR_INVAL;
			// BoardOpen also resolves a backward reference to an empty script:
			// its length and pointer are copied just like a nonempty script.
			if (source_stat->data_len < 0 ||
					(source_stat->data_len > 0 && source_stat->data == NULL))
				return ZOO_ERROR_INVAL;

			zoo_io_resolve_stat_alias(stat, source_stat, external);
			if (source_stat_id > ix)
				forward_alias[ix] = (int16_t) source_stat_id;
		} else if (external) {
			zoo_io_restore_zero_pointer(board, ix);
		}
	}

	/* A forward alias initially observes the target's old, nil stat contents.
	   If the later record carries a controlled non-nil zero-length DOS pointer,
	   BoardOpen's resulting alias has that same opaque identity. Resolve in
	   reverse order so chains inherit the already-resolved target identity. */
	for (ix = board->stat_count; ix > 0; ix--) {
		int source_stat_id = forward_alias[ix];
		if (source_stat_id > ix) {
			zoo_stat *source_stat = &board->stats[source_stat_id];
			if (source_stat->data_len == 0 && source_stat->data != NULL &&
					source_stat->data_is_opaque)
				zoo_io_resolve_stat_alias(&board->stats[ix], source_stat, external);
		}
	}

	return 0;
}

int zoo_io_board_read(zoo_io_handle *h, zoo_board *board) {
	return zoo_io_board_read_internal(h, board, true);
}

static int zoo_board_close_internal(zoo_state *state, bool external) {
	zoo_io_handle handle;
	int16_t board_id;
	size_t buf_len;
	int ret;
	uint8_t *new_ptr;
	uint8_t zero_data_groups[ZOO_MAX_STAT + 2];
	int ix, iy;
	if (state->terminal_error) return state->terminal_error;

	board_id = state->world.info.current_board;
	memset(zero_data_groups, 0, sizeof(zero_data_groups));
	for (ix = 0; ix <= state->board.stat_count; ix++) {
		if (state->board.stats[ix].data != NULL) {
			for (iy = 0; iy <= ix; iy++) {
				if (state->board.stats[iy].data == state->board.stats[ix].data
						&& state->board.stats[iy].data_len == 0) {
					zero_data_groups[ix] = zero_data_groups[iy] != 0
						? zero_data_groups[iy] : (uint8_t) (iy + 1);
					break;
				}
			}
		}
	}
	if (state->world.board_data[board_id] != NULL) {
		if (!platform_is_rom_ptr(state->world.board_data[board_id]))
			free(state->world.board_data[board_id]);
		state->world.board_data[board_id] = NULL;
	}

	buf_len = 1 + zoo_io_board_max_length(&state->board);
	state->world.board_data[board_id] = malloc(buf_len);
	if (state->world.board_data[board_id] == NULL) {
		/* Turbo Pascal halts on this GetMem; keep this engine state terminal. */
		state->terminal_error = ZOO_ERROR_NOMEM;
		return state->terminal_error;
	}

	handle = zoo_io_open_file_mem(state->world.board_data[board_id], buf_len, true);

	ret = zoo_io_board_write_internal(&handle, &state->board, external);
	if (ret) return ret;
	memcpy(state->world.board_zero_data_group[board_id],
		zero_data_groups, sizeof(zero_data_groups));
	zoo_board_data_heap_reset(&state->board);
	for (ix = 0; ix <= state->board.stat_count; ix++) {
		if (state->board.stats[ix].data_len == 0
				&& zero_data_groups[ix] != 0) {
			state->board.stats[ix].data =
				(char *) &state->world.board_zero_data_group[board_id][zero_data_groups[ix] - 1];
			state->board.stats[ix].data_in_heap = false;
			state->board.stats[ix].data_heap_offset = 0;
			state->board.stats[ix].data_is_opaque = true;
			state->board.stats[ix].data_cleared_by_heap_reset = false;
		}
	}

	state->world.board_external[board_id] = external;

	if (handle.func_tell(&handle) != buf_len) {
		state->world.board_len[board_id] = handle.func_tell(&handle);
		new_ptr = realloc(state->world.board_data[board_id], state->world.board_len[board_id]);
		if (new_ptr != NULL)
			state->world.board_data[board_id] = new_ptr;
	}

	return 0;
}

int zoo_board_close(zoo_state *state) {
	return zoo_board_close_internal(state, false);
}

int zoo_board_open(zoo_state *state, int16_t board_id) {
	zoo_io_handle handle;
	int ret;
	if (state->terminal_error) return state->terminal_error;

	if (board_id > state->world.board_count) {
		board_id = state->world.info.current_board;
	}

	handle = zoo_io_open_file_mem(
		state->world.board_data[board_id],
		(uint16_t) state->world.board_len[board_id],
		false
	);

	ret = zoo_io_board_read_internal(&handle, &state->board, state->world.board_external[board_id]);
	if (ret) return ret;
	if (state->world.board_external[board_id]) {
		uint8_t groups[ZOO_MAX_STAT + 2] = {0};
		for (int i = 0; i <= state->board.stat_count; i++) {
			if (state->board.stats[i].data_len == 0 && state->board.stats[i].data != NULL) {
				int j;
				for (j = 0; j < i; j++) {
					if (state->board.stats[j].data_len == 0 &&
							state->board.stats[j].data == state->board.stats[i].data) break;
				}
				groups[i] = j < i ? groups[j] : (uint8_t) (i + 1);
			}
		}
		memcpy(state->world.board_zero_data_group[board_id], groups, sizeof(groups));
	}
	for (int i = 0; i <= state->board.stat_count; i++) {
		if (state->board.stats[i].data_len == 0) {
			uint8_t group = state->world.board_zero_data_group[board_id][i];
			state->board.stats[i].data = group != 0
				? (char *) &state->world.board_zero_data_group[board_id][group - 1]
				: NULL;
			state->board.stats[i].data_in_heap = false;
			state->board.stats[i].data_heap_offset = 0;
			state->board.stats[i].data_is_opaque = group != 0;
		}
	}

	state->world.info.current_board = board_id;
	return 0;
}

int zoo_world_close(zoo_state *state) {
	int i;

	i = zoo_board_close(state);
	if (i) return i;

	for (i = 0; i <= state->world.board_count; i++) {
		if (!platform_is_rom_ptr(state->world.board_data[i]))
			free(state->world.board_data[i]);
		state->world.board_data[i] = NULL;
	}
	memset(state->world.board_zero_data_group, 0,
		sizeof(state->world.board_zero_data_group));

	return 0;
}

int zoo_io_world_read(zoo_io_handle *h, zoo_world *world, bool title_only) {
	int i;
	bool has_version_marker;
	zoo_io_handle *source_handle = h;
	zoo_io_handle header_handle;
	uint8_t header[512];
	size_t header_start;
	size_t header_read;
#ifdef ZOO_USE_ROM_POINTERS
	bool is_rom = h->func_getptr != NULL && platform_is_rom_ptr(h->func_getptr(h));
#endif
	/* Pascal reads its complete 512-byte header into IoTmpBuf before applying
	   any of it to World. A short read therefore leaves the existing metadata
	   intact even though WorldUnload has already closed the board. */
	header_read = h->func_read(h, header, sizeof(header));
	if (header_read != sizeof(header))
		return ZOO_ERROR_INVAL;
	memset(world->board_zero_data_group, 0,
		sizeof(world->board_zero_data_group));
	header_handle = zoo_io_open_file_mem(header, sizeof(header), MODE_READ);
	h = &header_handle;
	header_start = h->func_tell(h);

	world->board_count = zoo_io_read_short(h);
	has_version_marker = (world->board_count == -1);
	if (world->board_count < 0) {
		if (world->board_count != -1) {
			return ZOO_ERROR_WRONGVER;
		} else {
			world->board_count = zoo_io_read_short(h);
			if (world->board_count > ZOO_MAX_BOARD)
				return ZOO_ERROR_INVAL;
		}
	}

	world->info.ammo = zoo_io_read_short(h);
	world->info.gems = zoo_io_read_short(h);
	for (i = 0; i < 7; i++) {
		world->info.io_key_bytes[i] = zoo_io_read_byte(h);
		world->info.keys[i] = world->info.io_key_bytes[i] != 0;
	}
	world->info.health = zoo_io_read_short(h);
	world->info.current_board = zoo_io_read_short(h);
	world->info.torches = zoo_io_read_short(h);
	world->info.torch_ticks = zoo_io_read_short(h);
	world->info.energizer_ticks = zoo_io_read_short(h);
	h->func_read(h, world->info.io_energizer_reserved, sizeof(world->info.io_energizer_reserved));
	world->info.score = zoo_io_read_short(h);
	zoo_io_read_pstring_fixed(h, 20, world->info.name, sizeof(world->info.name) - 1,
		&world->info.io_name_length, world->info.io_name_data);
	world->info.io_name_valid = true;
	for (i = 0; i < ZOO_MAX_FLAG; i++) {
		zoo_io_read_pstring_fixed(h, ZOO_LEN_FLAG, world->info.flags[i], sizeof(world->info.flags[i]) - 1,
			&world->info.io_flag_lengths[i], world->info.io_flag_data[i]);
		world->info.io_flag_valid[i] = true;
	}
	world->info.board_time_sec = zoo_io_read_short(h);
	world->info.board_time_hsec = zoo_io_read_short(h);
	world->info.io_is_save_byte = zoo_io_read_byte(h);
	world->info.is_save = world->info.io_is_save_byte != 0;
	world->info.io_boolean_bytes_valid = true;
	memset(world->info.io_header_tail, 0, sizeof(world->info.io_header_tail));
	int header_tail_len = has_version_marker ? 247 : 249;
	h->func_read(h, world->info.io_header_tail, header_tail_len);
	// Pascal reads a fixed 512-byte header and only proceeds when BlockRead
	// succeeds. Do not interpret an EOF-filled partial header as a valid world.
	if (h->func_tell(h) - header_start != 512)
		return ZOO_ERROR_INVAL;

	if (title_only) {
		world->board_count = 0;
		world->info.current_board = 0;
		world->info.is_save = true;
		world->info.io_is_save_byte = 1;
	}
	h = source_handle;

	for (i = 0; i <= world->board_count; i++) {
		size_t board_length_pos = h->func_tell(h);
		size_t board_length_read;
		uint16_t previous_board_len = (uint16_t) world->board_len[i];
		world->board_external[i] = true;
		world->board_len[i] = zoo_io_read_short(h);
		board_length_read = h->func_tell(h) - board_length_pos;
		/* Pascal keeps any unread bytes of the destination word unchanged. */
		if (board_length_read == 0) {
			world->board_len[i] = zoo_io_i16_from_u16(previous_board_len);
		} else if (board_length_read == 1) {
			uint16_t merged_board_len = (uint16_t) ((previous_board_len & 0xFF00u)
				| ((uint16_t) world->board_len[i] & 0x00FFu));
			world->board_len[i] = zoo_io_i16_from_u16(merged_board_len);
		}
		/* Pascal passes the signed Integer to Word-sized GetMem/BlockRead arguments. */
		uint16_t board_data_len = (uint16_t) world->board_len[i];
		if (board_data_len == 0) {
			world->board_data[i] = NULL;
			continue;
		}
#ifdef ZOO_USE_ROM_POINTERS
		if (is_rom) {
			world->board_data[i] = h->func_getptr(h);
			h->func_skip(h, board_data_len);
			continue;
		}
#endif
		world->board_data[i] = malloc(board_data_len);
		if (world->board_data[i] == NULL)
			return ZOO_ERROR_NOMEM;
		/* BlockRead leaves any unread tail in the newly allocated buffer untouched. */
		h->func_read(h, world->board_data[i], board_data_len);
	}

	return 0;
}

// TODO: FIXME! This is GROSS.
static void zoo_resave_board(int i, zoo_world *world, bool external) {
	zoo_state state;
	int16_t current_board = world->info.current_board;
	memset(&state, 0, sizeof(state));
	memcpy(&state.world, world, sizeof(zoo_world));
	zoo_board_open(&state, i);
	zoo_board_close_internal(&state, external);
	memcpy(world, &state.world, sizeof(zoo_world));
	/* BoardOpen selects i in its temporary world copy; resaving board records
	 * must not change the player's current board in the live world. */
	world->info.current_board = current_board;
}

int zoo_io_world_write(zoo_io_handle *h, zoo_world *world) {
	int i;

	zoo_io_write_short(h, -1);
	zoo_io_write_short(h, world->board_count);

	zoo_io_write_short(h, world->info.ammo);
	zoo_io_write_short(h, world->info.gems);
	for (i = 0; i < 7; i++)
		zoo_io_write_byte(h, zoo_io_write_bool(world->info.keys[i],
			world->info.io_boolean_bytes_valid, world->info.io_key_bytes[i]));
	zoo_io_write_short(h, world->info.health);
	zoo_io_write_short(h, world->info.current_board);
	zoo_io_write_short(h, world->info.torches);
	zoo_io_write_short(h, world->info.torch_ticks);
	zoo_io_write_short(h, world->info.energizer_ticks);
	h->func_write(h, world->info.io_energizer_reserved, sizeof(world->info.io_energizer_reserved));
	zoo_io_write_short(h, world->info.score);
	zoo_io_write_pstring_fixed(h, 20, world->info.name, sizeof(world->info.name) - 1,
		world->info.io_name_valid, world->info.io_name_length, world->info.io_name_data);
	for (i = 0; i < ZOO_MAX_FLAG; i++)
		zoo_io_write_pstring_fixed(h, ZOO_LEN_FLAG, world->info.flags[i], sizeof(world->info.flags[i]) - 1,
			world->info.io_flag_valid[i], world->info.io_flag_lengths[i], world->info.io_flag_data[i]);
	zoo_io_write_short(h, world->info.board_time_sec);
	zoo_io_write_short(h, world->info.board_time_hsec);
	zoo_io_write_byte(h, zoo_io_write_bool(world->info.is_save,
		world->info.io_boolean_bytes_valid, world->info.io_is_save_byte));
	// The first 14 bytes are TWorldInfo.unkPad and are part of the Pascal
	// record. Pascal WorldSave zero-fills the remainder of the 512-byte header.
	h->func_write(h, world->info.io_header_tail, 14);
	static const uint8_t world_header_padding[233] = {0};
	h->func_write(h, world_header_padding, sizeof(world_header_padding));

	for (i = 0; i <= world->board_count; i++) {
		if (!world->board_external[i]) {
			zoo_resave_board(i, world, true);

			zoo_io_write_short(h, world->board_len[i]);
			h->func_write(h, world->board_data[i], (uint16_t) world->board_len[i]);

			zoo_resave_board(i, world, false);
		} else {
			zoo_io_write_short(h, world->board_len[i]);
			h->func_write(h, world->board_data[i], (uint16_t) world->board_len[i]);
		}
	}

	return 0;
}

int zoo_world_load(zoo_state *state, zoo_io_handle *h, bool title_only) {
	int ret;
	if (state->terminal_error) return state->terminal_error;

	ret = zoo_world_close(state);
	if (ret) return ret;

	ret = zoo_io_world_read(h, &state->world, title_only);
	if (ret) return ret;

	/* Pascal WorldLoad opens the selected board but leaves ReturnBoardId to its caller. */
	ret = zoo_board_open(state, state->world.info.current_board);
	if (ret) return ret;

	return 0;
}

int zoo_world_save(zoo_state *state, zoo_io_handle *h) {
	int ret;
	if (state->terminal_error) return state->terminal_error;

	ret = zoo_board_close(state);
	if (ret) return ret;

	ret = zoo_io_world_write(h, &state->world);
	if (ret) return ret;

	ret = zoo_board_open(state, state->world.info.current_board);
	if (ret) return ret;

	return 0;
}
