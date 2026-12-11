#include <stdint.h>
#include <stddef.h>
#include "zoo.h"

static int32_t math_helper_values[13];

int run_math_helper_capture_checks(void) {
	int16_t a;
	int16_t b;
	math_helper_values[0] = zoo_signum(0);
	math_helper_values[1] = zoo_signum(1);
	math_helper_values[2] = zoo_signum(-1);
	math_helper_values[3] = zoo_signum(32767);
	math_helper_values[4] = zoo_signum(-32768);
	a = 32767;
	b = -1;
	math_helper_values[5] = zoo_signum(a - b);
	a = -32768;
	b = 1;
	math_helper_values[6] = zoo_signum(a - b);
	math_helper_values[7] = zoo_difference(20, 17);
	math_helper_values[8] = zoo_difference(32767, -32768);
	math_helper_values[9] = zoo_difference(-32768, 32767);
	math_helper_values[10] = zoo_difference(32767, -32767);
	math_helper_values[11] = zoo_difference(-32768, 32766);
	math_helper_values[12] = zoo_difference(-1234, -1234);
	return 0;
}

int32_t *math_helper_capture_output_ptr(void) {
	return math_helper_values;
}
