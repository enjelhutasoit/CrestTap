#pragma once
#include <cstdint>

namespace crest {
struct Reading {
    float peak;
    std::uint32_t frames;
    bool valid;
};

// Borrows count readable mono samples for this call only.
Reading measure(const float* samples, std::uint32_t count) noexcept;
}
