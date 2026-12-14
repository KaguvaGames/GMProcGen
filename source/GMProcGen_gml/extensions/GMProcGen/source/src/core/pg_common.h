// procgen core: errors, limits, the random generator, checksums. Plain C++17, no GameMaker headers: the files of
// src/core can be used by any other project (procgen_core.cmake lists them and the flags they need).
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>

#include "pg_math.h"

namespace procgen
{
    // Functions that can fail return one of these (always < 0) instead of their result and set last_error().
    enum Error : int
    {
        kOk = 0,
        kInvalidHandle = -1,
        kInvalidArgument = -2,
        kBufferTooSmall = -3,
        kOutOfRange = -4,
        kNotFound = -5,
        kContradiction = -6,
        kWrongState = -7,
        kTooLarge = -8,
        kOutOfMemory = -9,
        kInternal = -10
    };

    int fail(int code, const char* format, ...);
    void clear_error();
    int last_error_code();
    const std::string& last_error();

    // Random numbers: PCG32 (64-bit state), seeded through splitmix64 so that seeds 1, 2, 3... give unrelated streams.
    class Rng
    {
    public:
        explicit Rng(std::uint64_t seed = 0, std::uint64_t stream = 0)
        {
            std::uint64_t s = seed ^ (stream * 0x9e3779b97f4a7c15ull);
            state_ = split(s);
            inc_ = split(s) | 1u;
            next32();
        }

        std::uint32_t next32()
        {
            const std::uint64_t old = state_;
            state_ = old * 6364136223846793005ull + inc_;
            const std::uint32_t x = static_cast<std::uint32_t>(((old >> 18) ^ old) >> 27);
            const std::uint32_t r = static_cast<std::uint32_t>(old >> 59);
            return (x >> r) | (x << ((32u - r) & 31u));
        }

        std::uint64_t next64()
        {
            const std::uint64_t hi = next32();
            const std::uint64_t lo = next32();
            return (hi << 32) | lo;
        }

        // 0 <= r < 1, 53 random bits
        double real() { return static_cast<double>(next64() >> 11) * (1.0 / 9007199254740992.0); }

        // 0 <= r < n, without bias (n >= 1)
        std::uint64_t below(std::uint64_t n)
        {
            if (n <= 1) return 0;
            if (n <= 0xffffffffull)
            {
                const std::uint32_t m = static_cast<std::uint32_t>(n), lim = (0u - m) % m;
                for (;;)
                {
                    const std::uint32_t r = next32();
                    if (r >= lim) return r % m;
                }
            }
            const std::uint64_t lim = (0ull - n) % n;
            for (;;)
            {
                const std::uint64_t r = next64();
                if (r >= lim) return r % n;
            }
        }

        // lo <= r <= hi
        std::int64_t range(std::int64_t lo, std::int64_t hi)
        {
            return hi <= lo ? lo : lo + static_cast<std::int64_t>(below(static_cast<std::uint64_t>(hi) - static_cast<std::uint64_t>(lo) + 1u));
        }

        bool chance(double p) { return real() < p; }

        std::uint64_t state() const { return state_; }
        std::uint64_t inc() const { return inc_; }
        void restore(std::uint64_t state, std::uint64_t inc) { state_ = state; inc_ = inc | 1u; }

    private:
        static std::uint64_t split(std::uint64_t& s)
        {
            s += 0x9e3779b97f4a7c15ull;
            std::uint64_t z = s;
            z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ull;
            z = (z ^ (z >> 27)) * 0x94d049bb133111ebull;
            return z ^ (z >> 31);
        }

        std::uint64_t state_ = 0, inc_ = 1;
    };

    // CRC-32 (the zip / PNG one)
    std::uint32_t crc32(const void* data, std::size_t size);

    // A 31-bit seed from a text (FNV-1a 64 of its UTF-8 bytes, folded)
    std::int32_t seed_from_string(const char* text, std::size_t size);

    // 0 <= h < 1 from a seed and integer coordinates: the same cell always gives the same number
    double hash_position(std::int32_t seed, std::int64_t x, std::int64_t y, std::int64_t z);
}  // namespace procgen
