#include "pg_common.h"

#include <cstdarg>
#include <cstdio>

namespace procgen
{
    namespace
    {
        thread_local int g_code = kOk;
        thread_local std::string g_text;
    }

    int fail(int code, const char* format, ...)
    {
        char buf[512];
        va_list args;
        va_start(args, format);
        std::vsnprintf(buf, sizeof(buf), format, args);
        va_end(args);
        g_code = code;
        g_text = buf;
        return code;
    }

    void clear_error()
    {
        g_code = kOk;
        g_text.clear();
    }

    int last_error_code() { return g_code; }
    const std::string& last_error() { return g_text; }

    std::uint32_t crc32(const void* data, std::size_t size)
    {
        struct Table
        {
            std::uint32_t t[256];
            Table()
            {
                for (std::uint32_t i = 0; i < 256; i++)
                {
                    std::uint32_t c = i;
                    for (int k = 0; k < 8; k++) c = (c & 1u) ? 0xedb88320u ^ (c >> 1) : c >> 1;
                    t[i] = c;
                }
            }
        };
        static const Table table;
        const unsigned char* p = static_cast<const unsigned char*>(data);
        std::uint32_t c = 0xffffffffu;
        for (std::size_t i = 0; i < size; i++) c = table.t[(c ^ p[i]) & 255u] ^ (c >> 8);
        return c ^ 0xffffffffu;
    }

    std::int32_t seed_from_string(const char* text, std::size_t size)
    {
        std::uint64_t h = 0xcbf29ce484222325ull;
        for (std::size_t i = 0; i < size; i++) h = (h ^ static_cast<unsigned char>(text[i])) * 0x100000001b3ull;
        return static_cast<std::int32_t>((h ^ (h >> 32)) & 0x7fffffffu);
    }

    double hash_position(std::int32_t seed, std::int64_t x, std::int64_t y, std::int64_t z)
    {
        std::uint64_t h = static_cast<std::uint32_t>(seed) * 0x9e3779b97f4a7c15ull;
        const std::int64_t v[3] = { x, y, z };
        for (int i = 0; i < 3; i++)
        {
            h ^= static_cast<std::uint64_t>(v[i]) + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
            h = (h ^ (h >> 30)) * 0xbf58476d1ce4e5b9ull;
            h = (h ^ (h >> 27)) * 0x94d049bb133111ebull;
            h ^= h >> 31;
        }
        return static_cast<double>(h >> 11) * (1.0 / 9007199254740992.0);
    }
}  // namespace procgen
