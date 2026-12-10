#include "CrestC.h"
#include <assert.h>
#include <math.h>
#include <stddef.h>

static void check(const float *samples, uint32_t count, float peak, uint32_t invalid) {
    crest_reading_v1 reading = crest_measure_v1(samples, count);
    assert(reading.peak == peak);
    assert(reading.frames == count);
    assert(reading.invalid == invalid);
}

int main(void) {
    check(NULL, 0, 0, 0);
    check(NULL, 2, 0, 1);
    check((float[]){-0.0f, 0.0f}, 2, 0, 0);
    check((float[]){0.25f, -0.75f}, 2, 0.75f, 0);
    check((float[]){-1.0f}, 1, 1, 0);
    check((float[]){-1.25f, 0.5f}, 2, 1.25f, 0);
    check((float[]){1.25f, NAN}, 2, 0, 1);
    check((float[]){INFINITY}, 1, 0, 1);
    check((float[]){-INFINITY}, 1, 0, 1);
    return 0;
}
