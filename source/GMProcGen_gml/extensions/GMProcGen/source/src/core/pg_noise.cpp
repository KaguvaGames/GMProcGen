#include "pg_noise.h"

#include <cstring>
#include <vector>

namespace procgen
{
    int format_size(int format)
    {
        static const int size[] = { 4, 4, 1, 2, 4 };
        return format < 0 || format > 4 ? 0 : size[format];
    }

    Noise::Noise(std::int32_t seed) : noise_(seed), warp_(seed), seed_(seed) {}

    void Noise::set_seed(std::int32_t seed)
    {
        seed_ = seed;
        noise_.SetSeed(seed);
        warp_.SetSeed(seed);
    }

    bool Noise::set_type(int type)
    {
        if (type < 0 || type > 5) return false;
        noise_.SetNoiseType(static_cast<FastNoiseLite::NoiseType>(type));
        return true;
    }

    bool Noise::set_rotation(int rotation)
    {
        if (rotation < 0 || rotation > 2) return false;
        noise_.SetRotationType3D(static_cast<FastNoiseLite::RotationType3D>(rotation));
        warp_.SetRotationType3D(static_cast<FastNoiseLite::RotationType3D>(rotation));
        return true;
    }

    bool Noise::set_fractal(int type, int octaves, double lacunarity, double gain, double weighted_strength, double ping_pong)
    {
        if (type < 0 || type > 3 || octaves < 1 || octaves > 32) return false;
        noise_.SetFractalType(static_cast<FastNoiseLite::FractalType>(type));
        noise_.SetFractalOctaves(octaves);
        noise_.SetFractalLacunarity(static_cast<float>(lacunarity));
        noise_.SetFractalGain(static_cast<float>(gain));
        noise_.SetFractalWeightedStrength(static_cast<float>(weighted_strength));
        noise_.SetFractalPingPongStrength(static_cast<float>(ping_pong));
        return true;
    }

    bool Noise::set_cellular(int distance, int result, double jitter)
    {
        if (distance < 0 || distance > 3 || result < 0 || result > 6) return false;
        noise_.SetCellularDistanceFunction(static_cast<FastNoiseLite::CellularDistanceFunction>(distance));
        noise_.SetCellularReturnType(static_cast<FastNoiseLite::CellularReturnType>(result));
        noise_.SetCellularJitter(static_cast<float>(jitter));
        return true;
    }

    bool Noise::set_warp(int type, double amplitude, double frequency)
    {
        if (type < 0 || type > 3) return false;
        warp_on_ = type != 0;
        if (warp_on_) warp_.SetDomainWarpType(static_cast<FastNoiseLite::DomainWarpType>(type - 1));
        warp_.SetDomainWarpAmp(static_cast<float>(amplitude));
        warp_.SetFrequency(static_cast<float>(frequency));
        return true;
    }

    bool Noise::set_warp_fractal(int type, int octaves, double lacunarity, double gain)
    {
        static const FastNoiseLite::FractalType kType[] = { FastNoiseLite::FractalType_None, FastNoiseLite::FractalType_DomainWarpProgressive,
                                                            FastNoiseLite::FractalType_DomainWarpIndependent };
        if (type < 0 || type > 2 || octaves < 1 || octaves > 32) return false;
        warp_.SetFractalType(kType[type]);
        warp_.SetFractalOctaves(octaves);
        warp_.SetFractalLacunarity(static_cast<float>(lacunarity));
        warp_.SetFractalGain(static_cast<float>(gain));
        return true;
    }

    namespace
    {
        // NaN (a frequency of infinity...) becomes 0
        float unit(float v)
        {
            const float u = v * 0.5f + 0.5f;
            return u > 0.0f ? (u < 1.0f ? u : 1.0f) : 0.0f;
        }

        void write_row(const float* row, int n, Format format, unsigned char*& out)
        {
            switch (format)
            {
                case Format::F32:
                    std::memcpy(out, row, static_cast<std::size_t>(n) * 4u);
                    out += static_cast<std::size_t>(n) * 4u;
                    break;
                case Format::F32Unit:
                    for (int i = 0; i < n; i++, out += 4)
                    {
                        const float u = unit(row[i]);
                        std::memcpy(out, &u, 4);
                    }
                    break;
                case Format::U8:
                    for (int i = 0; i < n; i++) *out++ = static_cast<unsigned char>(static_cast<int>(unit(row[i]) * 255.0f + 0.5f));
                    break;
                case Format::U16:
                    for (int i = 0; i < n; i++, out += 2)
                    {
                        const std::uint16_t v = static_cast<std::uint16_t>(static_cast<int>(unit(row[i]) * 65535.0f + 0.5f));
                        std::memcpy(out, &v, 2);
                    }
                    break;
                case Format::Rgba8:
                    for (int i = 0; i < n; i++, out += 4)
                    {
                        out[0] = out[1] = out[2] = static_cast<unsigned char>(static_cast<int>(unit(row[i]) * 255.0f + 0.5f));
                        out[3] = 255;
                    }
                    break;
            }
        }
    }  // namespace

    void Noise::fill(void* out, Format format, double x, double y, double step_x, double step_y, int width, int height) const
    {
        std::vector<float> row(static_cast<std::size_t>(width));
        unsigned char* p = static_cast<unsigned char*>(out);
        for (int j = 0; j < height; j++)
        {
            const double yy = y + j * step_y;
            for (int i = 0; i < width; i++) row[static_cast<std::size_t>(i)] = get(x + i * step_x, yy);
            write_row(row.data(), width, format, p);
        }
    }

    void Noise::fill(void* out, Format format, double x, double y, double z, double step_x, double step_y, double step_z,
                     int width, int height, int depth) const
    {
        std::vector<float> row(static_cast<std::size_t>(width));
        unsigned char* p = static_cast<unsigned char*>(out);
        for (int k = 0; k < depth; k++)
        {
            const double zz = z + k * step_z;
            for (int j = 0; j < height; j++)
            {
                const double yy = y + j * step_y;
                for (int i = 0; i < width; i++) row[static_cast<std::size_t>(i)] = get(x + i * step_x, yy, zz);
                write_row(row.data(), width, format, p);
            }
        }
    }

    void colour_ramp(const void* values, std::size_t count, const void* stops, int stop_count, bool smooth, void* rgba)
    {
        // copies: the buffers may be unaligned, or the same one (colouring in place)
        std::vector<RampStop> s(static_cast<std::size_t>(stop_count));
        std::memcpy(s.data(), stops, s.size() * sizeof(RampStop));
        const unsigned char* in = static_cast<const unsigned char*>(values);
        unsigned char* out = static_cast<unsigned char*>(rgba);
        for (std::size_t i = 0; i < count; i++, in += 4, out += 4)
        {
            float v;
            std::memcpy(&v, in, 4);
            std::size_t b = 0;  // the first stop above v
            while (b < s.size() && v >= s[b].at) b++;
            const RampStop& lo = s[b ? b - 1 : 0];
            if (!smooth || b == 0 || b == s.size()) { std::memcpy(out, lo.rgba, 4); continue; }
            const RampStop& hi = s[b];
            const float t = (v - lo.at) / (hi.at - lo.at);
            for (int c = 0; c < 4; c++)
            {
                const float a = lo.rgba[c], d = static_cast<float>(hi.rgba[c]) - a;
                out[c] = static_cast<unsigned char>(static_cast<int>(a + d * t + 0.5f));
            }
        }
    }
}  // namespace procgen
