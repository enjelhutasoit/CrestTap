#include "Meter.hpp"
#include <algorithm>
#include <cmath>

namespace crest {
Reading measure(const float* samples, std::uint32_t count) noexcept {
    if (count != 0 && samples == nullptr) {
        return {0, count, false};
    }

    float peak = 0;
    for (std::uint32_t i = 0; i < count; ++i) {
        const float sample = samples[i];
        if (!std::isfinite(sample)) {
            return {0, count, false};
        }
        peak = std::max(peak, std::abs(sample));
    }
    return {peak, count, true};
}
}
