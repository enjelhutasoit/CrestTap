#include "CrestC.h"
#include "Meter.hpp"

extern "C" crest_reading_v1 crest_measure_v1(const float* samples, uint32_t count) {
    const auto reading = crest::measure(samples, count);
    return {reading.peak, reading.frames, reading.valid ? 0u : 1u};
}
