// procgen core: noise (FastNoiseLite) into whole buffers, and colour ramps.
#pragma once

#include <cstddef>
#include <cstdint>

#include "pg_common.h"

#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4100 4244 4305 4307 4309 4456)
#elif defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
#endif
#include "FastNoiseLite.h"
#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

namespace procgen
{
    enum class Format
    {
        F32 = 0,      // the noise as it is, usually -1..1
        F32Unit = 1,  // 0..1 (clamped)
        U8 = 2,       // 0..255
        U16 = 3,      // 0..65535
        Rgba8 = 4     // a grey opaque pixel: red = green = blue = 0..255
    };

    // Bytes per cell, 0 for an unknown format
    int format_size(int format);

    class Noise
    {
    public:
        explicit Noise(std::int32_t seed);

        void set_seed(std::int32_t seed);
        std::int32_t seed() const { return seed_; }
        bool set_type(int type);
        void set_frequency(double f) { noise_.SetFrequency(static_cast<float>(f)); }
        bool set_rotation(int rotation);
        bool set_fractal(int type, int octaves, double lacunarity, double gain, double weighted_strength, double ping_pong);
        bool set_cellular(int distance, int result, double jitter);
        bool set_warp(int type, double amplitude, double frequency);
        bool set_warp_fractal(int type, int octaves, double lacunarity, double gain);

        float get(double x, double y) const
        {
            if (warp_on_) warp_.DomainWarp(x, y);
            return finite(noise_.GetNoise(x, y));
        }
        float get(double x, double y, double z) const
        {
            if (warp_on_) warp_.DomainWarp(x, y, z);
            return finite(noise_.GetNoise(x, y, z));
        }
        void warp(double& x, double& y) const { if (warp_on_) warp_.DomainWarp(x, y); }
        void warp(double& x, double& y, double& z) const { if (warp_on_) warp_.DomainWarp(x, y, z); }

        // Cell (i, j) holds the noise at (x + i * step_x, y + j * step_y), row by row. `out` has room for
        // width * height * format_size(format) bytes.
        void fill(void* out, Format format, double x, double y, double step_x, double step_y, int width, int height) const;
        void fill(void* out, Format format, double x, double y, double z, double step_x, double step_y, double step_z,
                  int width, int height, int depth) const;

    private:
        // infinite or not-a-number coordinates and settings give 0, the same on every CPU
        static float finite(float v) { return v > -3.0e38f && v < 3.0e38f ? v : 0.0f; }
        FastNoiseLite noise_, warp_;
        std::int32_t seed_;
        bool warp_on_ = false;
    };

    // One stop of a colour ramp: position (f32) and colour (4 bytes: red, green, blue, alpha)
    struct RampStop
    {
        float at;
        std::uint8_t rgba[4];
    };

    // Colours `count` f32 values through a ramp of stops in rising order. smooth: blend between stops; otherwise each
    // value gets the colour of the last stop at or below it.
    void colour_ramp(const void* values, std::size_t count, const void* stops, int stop_count, bool smooth, void* rgba);
}  // namespace procgen
