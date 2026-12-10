#ifndef CREST_C_H
#define CREST_C_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    float peak;
    uint32_t frames;
    uint32_t invalid;
} crest_reading_v1;

/* Borrows count mono Float32 samples for this call. NULL is valid for count zero.
   A nonfinite sample or missing nonempty input returns {0, count, 1}. */
crest_reading_v1 crest_measure_v1(const float *samples, uint32_t count);

#ifdef __cplusplus
}
#endif
#endif
