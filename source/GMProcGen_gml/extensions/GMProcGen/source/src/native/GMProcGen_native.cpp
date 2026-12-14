// GMProcGen: the GML API (generated declarations in code_gen/native/GMProcGenInternal_native.h) on the procgen core
// (src/core, which knows nothing of GameMaker).
//
// Every call checks its handles and buffers first (offset and size inside the GameMaker buffer), sets the last error,
// and returns a count, a handle or a negative ProcGenError (the same numbers as procgen::Error).
// Data is copied in and out with memcpy: a GameMaker buffer may start, and an offset may point, at any address.
// Compiled for HTML5 too (tools/web/build_js.sh), where C++ exceptions are off: keep try/catch inside guarded().
#include "GMProcGen_native.h"

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <new>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#include "pg_common.h"
#include "pg_delaunay.h"
#include "pg_grid.h"
#include "pg_noise.h"
#include "pg_points.h"
#include "pg_shape.h"
#include "pg_wfc.h"

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;
using namespace procgen;

#define GMPROCGEN_VERSION "1.0.0"

namespace
{
    // ------------------------------------------------------------------------------------------------------------
    // Handles: one numbering for every kind, so a handle of the wrong kind is noticed
    // ------------------------------------------------------------------------------------------------------------
    struct Object
    {
        virtual ~Object() = default;
        virtual const char* kind() const = 0;
    };

    template <typename T> struct KindName;
    template <> struct KindName<Rng> { static constexpr const char* value = "random generator"; };
    template <> struct KindName<Noise> { static constexpr const char* value = "noise"; };
    template <> struct KindName<Tileset> { static constexpr const char* value = "tileset"; };
    template <> struct KindName<Wfc> { static constexpr const char* value = "wave function collapse"; };
    template <> struct KindName<Delaunay> { static constexpr const char* value = "delaunay"; };
    template <> struct KindName<Shape> { static constexpr const char* value = "shape"; };
    template <> struct KindName<Dungeon> { static constexpr const char* value = "dungeon"; };

    template <typename T>
    struct Holder final : Object
    {
        explicit Holder(std::unique_ptr<T> v) : value(std::move(v)) {}
        const char* kind() const override { return KindName<T>::value; }
        std::unique_ptr<T> value;
    };

    std::unordered_map<std::int32_t, std::unique_ptr<Object>> g_objects;
    std::int32_t g_next = 1;

    template <typename T>
    std::int32_t keep(std::unique_ptr<T> value)
    {
        while (g_next <= 0 || g_objects.count(g_next)) g_next = g_next <= 0 ? 1 : g_next + 1;
        const std::int32_t id = g_next;
        g_objects.emplace(id, std::make_unique<Holder<T>>(std::move(value)));
        g_next = id == 0x7fffffff ? 1 : id + 1;
        return id;
    }

    template <typename T>
    T* get(std::int32_t handle, const char* fn)
    {
        clear_error();
        const auto it = g_objects.find(handle);
        if (it == g_objects.end())
        {
            fail(kInvalidHandle, "%s: %d is not a live handle", fn, handle);
            return nullptr;
        }
        auto* h = it->second->kind() == KindName<T>::value ? static_cast<Holder<T>*>(it->second.get()) : nullptr;
        if (!h)
        {
            fail(kInvalidHandle, "%s: handle %d is a %s, not a %s", fn, handle, it->second->kind(), KindName<T>::value);
            return nullptr;
        }
        return h->value.get();
    }

    template <typename T>
    std::int32_t destroy(std::int32_t handle, const char* fn)
    {
        if (!get<T>(handle, fn)) return last_error_code();
        g_objects.erase(handle);
        return kOk;
    }

    // Runs f; running out of memory becomes an error instead of a crash
    template <typename F>
    std::int32_t guarded(const char* fn, F&& f)
    {
#if defined(__cpp_exceptions) && !defined(__EMSCRIPTEN__)
        try
        {
            return f();
        }
        catch (const std::bad_alloc&)
        {
            return fail(kOutOfMemory, "%s: out of memory", fn);
        }
        catch (const std::exception& e)
        {
            return fail(kInternal, "%s: %s", fn, e.what());
        }
#else
        (void)fn;
        return f();
#endif
    }

    // ------------------------------------------------------------------------------------------------------------
    // Arguments
    // ------------------------------------------------------------------------------------------------------------

    // The lowest 32 bits of a whole number: the same on every CPU, also for numbers that do not fit an int
    std::uint32_t low32(double v)
    {
        if (!(v > -9.0e15 && v < 9.0e15)) return 0;
        return static_cast<std::uint32_t>(static_cast<std::uint64_t>(static_cast<std::int64_t>(v)));
    }

    std::int32_t seed32(double v) { return static_cast<std::int32_t>(low32(v)); }

    std::int64_t whole(double v) { return v > -9.0e15 && v < 9.0e15 ? static_cast<std::int64_t>(std::floor(v)) : 0; }

    // `bytes` at `offset` of a buffer, or nullptr with the last error set
    std::uint8_t* range(const GMBuffer& b, std::int32_t offset, double bytes, const char* fn, const char* what)
    {
        const double size = static_cast<double>(b.length());
        if (!b.data())
        {
            fail(kInvalidArgument, "%s: %s is not a buffer", fn, what);
            return nullptr;
        }
        if (offset < 0 || bytes < 0)
        {
            fail(kInvalidArgument, "%s: the offset and size of %s must be 0 or more", fn, what);
            return nullptr;
        }
        if (static_cast<double>(offset) + bytes > size)
        {
            fail(kBufferTooSmall, "%s: %s needs %.0f bytes at offset %d, but its buffer has %.0f", fn, what, bytes, offset, size);
            return nullptr;
        }
        return static_cast<std::uint8_t*>(b.data()) + offset;
    }

    // width * height cells, at most 2^30
    bool good_area(int width, int height, const char* fn)
    {
        if (width < 1 || height < 1)
        {
            fail(kInvalidArgument, "%s: width and height must be 1 or more (%d x %d)", fn, width, height);
            return false;
        }
        if (static_cast<double>(width) * height > 1073741824.0)
        {
            fail(kTooLarge, "%s: %d x %d cells are too many for one call", fn, width, height);
            return false;
        }
        return true;
    }

    bool load_points(const GMBuffer& b, std::int32_t offset, std::int32_t count, const char* fn, std::vector<Vec2>& out)
    {
        if (count < 0)
        {
            fail(kInvalidArgument, "%s: count must be 0 or more", fn);
            return false;
        }
        const std::uint8_t* p = range(b, offset, 8.0 * count, fn, "points");
        if (!p) return false;
        out.resize(static_cast<std::size_t>(count));
        for (std::size_t i = 0; i < out.size(); i++)
        {
            float v[2];
            std::memcpy(v, p + i * 8, 8);
            if (!std::isfinite(v[0]) || !std::isfinite(v[1]))
            {
                fail(kOutOfRange, "%s: point %d is not a number", fn, static_cast<int>(i));
                return false;
            }
            out[i] = { static_cast<double>(v[0]), static_cast<double>(v[1]) };
        }
        return true;
    }

    void store_points(const std::vector<Vec2>& points, std::uint8_t* p)
    {
        for (std::size_t i = 0; i < points.size(); i++)
        {
            const float v[2] = { static_cast<float>(points[i].x), static_cast<float>(points[i].y) };
            std::memcpy(p + i * 8, v, 8);
        }
    }

    // Copies `items` groups of `per` 32-bit numbers into a buffer; returns `items`
    template <typename T>
    std::int32_t store(const T* data, std::size_t items, std::size_t per, const GMBuffer& b, std::int32_t offset, const char* fn)
    {
        static_assert(sizeof(T) == 4, "32-bit items");
        std::uint8_t* p = range(b, offset, 4.0 * static_cast<double>(items * per), fn, "out");
        if (!p) return last_error_code();
        if (items) std::memcpy(p, data, items * per * 4);
        return static_cast<std::int32_t>(items);
    }

    template <typename E> int num(E e) { return static_cast<int>(e); }

    std::int32_t setting(bool ok, const char* fn)
    {
        return ok ? static_cast<std::int32_t>(kOk) : fail(kInvalidArgument, "%s: a setting is out of range", fn);
    }
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------

std::string procgen_get_version() { return "GMProcGen " GMPROCGEN_VERSION " (FastNoiseLite 1.1.1, Clipper2 2.0.1, earcut 3.2.4)"; }

std::string procgen_last_error()
{
    // the core names its functions without the prefix
    const std::string text = last_error();
    return text.empty() || text.rfind("procgen_", 0) == 0 ? text : "procgen_" + text;
}

std::int32_t procgen_last_error_code() { return last_error_code(); }

std::int32_t procgen_handle_count() { return static_cast<std::int32_t>(g_objects.size()); }

bool procgen_is_valid(std::int32_t handle) { return g_objects.count(handle) != 0; }

void procgen_destroy_all()
{
    g_objects.clear();
    clear_error();
}

double procgen_checksum(GMBuffer data, std::int32_t offset, std::int32_t size)
{
    clear_error();
    const std::uint8_t* p = range(data, offset, size, "procgen_checksum", "data");
    if (!p) return last_error_code();
    return static_cast<double>(crc32(p, static_cast<std::size_t>(size)));
}

std::int32_t procgen_seed_from_string(std::string_view text)
{
    clear_error();
    return seed_from_string(text.data(), text.size());
}

double procgen_hash(double seed, double x, double y, double z)
{
    clear_error();
    return hash_position(seed32(seed), whole(x), whole(y), whole(z));
}

std::int32_t procgen_format_size(std::int32_t format)
{
    clear_error();
    const int n = format_size(format);
    return n ? n : fail(kInvalidArgument, "procgen_format_size: unknown format %d", format);
}

// ---------------------------------------------------------------------------------------------------------------------
// Random numbers
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t procgen_rng_create(double seed, std::int32_t stream)
{
    clear_error();
    return keep(std::make_unique<Rng>(low32(seed), static_cast<std::uint32_t>(stream)));
}

std::int32_t procgen_rng_destroy(std::int32_t rng) { return destroy<Rng>(rng, "procgen_rng_destroy"); }

double procgen_rng_real(std::int32_t rng)
{
    Rng* r = get<Rng>(rng, "procgen_rng_real");
    return r ? r->real() : last_error_code();
}

double procgen_rng_range(std::int32_t rng, double low, double high)
{
    Rng* r = get<Rng>(rng, "procgen_rng_range");
    return r ? low + (high - low) * r->real() : last_error_code();
}

double procgen_rng_irange(std::int32_t rng, double low, double high)
{
    Rng* r = get<Rng>(rng, "procgen_rng_irange");
    return r ? static_cast<double>(r->range(whole(low), whole(high))) : last_error_code();
}

std::string procgen_rng_get_state(std::int32_t rng)
{
    const Rng* r = get<Rng>(rng, "procgen_rng_get_state");
    if (!r) return std::string();
    static const char* hex = "0123456789abcdef";
    std::string s;
    for (const std::uint64_t v : { r->state(), r->inc() })
        for (int i = 60; i >= 0; i -= 4) s.push_back(hex[(v >> i) & 15u]);
    return s;
}

std::int32_t procgen_rng_set_state(std::int32_t rng, std::string_view state)
{
    static const char* fn = "procgen_rng_set_state";
    Rng* r = get<Rng>(rng, fn);
    if (!r) return last_error_code();
    std::uint64_t v[2] = { 0, 0 };
    bool good = state.size() == 32;
    for (std::size_t i = 0; good && i < 32; i++)
    {
        const char c = state[i];
        const int d = c >= '0' && c <= '9' ? c - '0' : c >= 'a' && c <= 'f' ? c - 'a' + 10 : -1;
        if (d < 0) good = false;
        else v[i / 16] = (v[i / 16] << 4) | static_cast<std::uint64_t>(d);
    }
    if (!good) return fail(kInvalidArgument, "%s: this text does not come from procgen_rng_get_state", fn);
    r->restore(v[0], v[1]);
    return kOk;
}

// ---------------------------------------------------------------------------------------------------------------------
// Noise
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t procgen_noise_create(double seed)
{
    clear_error();
    return keep(std::make_unique<Noise>(seed32(seed)));
}

std::int32_t procgen_noise_destroy(std::int32_t noise) { return destroy<Noise>(noise, "procgen_noise_destroy"); }

std::int32_t procgen_noise_set_seed(std::int32_t noise, double seed)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_seed");
    if (!n) return last_error_code();
    n->set_seed(seed32(seed));
    return kOk;
}

std::int32_t procgen_noise_set_type(std::int32_t noise, ProcGenNoise type)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_type");
    return n ? setting(n->set_type(num(type)), "procgen_noise_set_type") : last_error_code();
}

std::int32_t procgen_noise_set_frequency(std::int32_t noise, double frequency)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_frequency");
    if (!n) return last_error_code();
    n->set_frequency(frequency);
    return kOk;
}

std::int32_t procgen_noise_set_rotation(std::int32_t noise, ProcGenRotation rotation)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_rotation");
    return n ? setting(n->set_rotation(num(rotation)), "procgen_noise_set_rotation") : last_error_code();
}

std::int32_t procgen_noise_set_fractal(std::int32_t noise, ProcGenFractal type, std::int32_t octaves, double lacunarity, double gain, double weighted_strength, double ping_pong)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_fractal");
    return n ? setting(n->set_fractal(num(type), octaves, lacunarity, gain, weighted_strength, ping_pong), "procgen_noise_set_fractal") : last_error_code();
}

std::int32_t procgen_noise_set_cellular(std::int32_t noise, ProcGenCellDistance distance, ProcGenCellReturn result, double jitter)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_cellular");
    return n ? setting(n->set_cellular(num(distance), num(result), jitter), "procgen_noise_set_cellular") : last_error_code();
}

std::int32_t procgen_noise_set_warp(std::int32_t noise, ProcGenWarp type, double amplitude, double frequency)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_warp");
    return n ? setting(n->set_warp(num(type), amplitude, frequency), "procgen_noise_set_warp") : last_error_code();
}

std::int32_t procgen_noise_set_warp_fractal(std::int32_t noise, ProcGenWarpFractal type, std::int32_t octaves, double lacunarity, double gain)
{
    Noise* n = get<Noise>(noise, "procgen_noise_set_warp_fractal");
    return n ? setting(n->set_warp_fractal(num(type), octaves, lacunarity, gain), "procgen_noise_set_warp_fractal") : last_error_code();
}

double procgen_noise_get2(std::int32_t noise, double x, double y)
{
    const Noise* n = get<Noise>(noise, "procgen_noise_get2");
    return n ? static_cast<double>(n->get(x, y)) : last_error_code();
}

double procgen_noise_get3(std::int32_t noise, double x, double y, double z)
{
    const Noise* n = get<Noise>(noise, "procgen_noise_get3");
    return n ? static_cast<double>(n->get(x, y, z)) : last_error_code();
}

ProcGenPoint procgen_noise_warp2(std::int32_t noise, double x, double y)
{
    const Noise* n = get<Noise>(noise, "procgen_noise_warp2");
    if (n) n->warp(x, y);
    ProcGenPoint p{};
    p.x = x;
    p.y = y;
    return p;
}

ProcGenPoint procgen_noise_warp3(std::int32_t noise, double x, double y, double z)
{
    const Noise* n = get<Noise>(noise, "procgen_noise_warp3");
    if (n) n->warp(x, y, z);
    ProcGenPoint p{};
    p.x = x;
    p.y = y;
    p.z = z;
    return p;
}

std::int32_t procgen_noise_fill2(std::int32_t noise, GMBuffer out, std::int32_t offset, ProcGenFormat format, double x, double y, double step_x, double step_y, std::int32_t width, std::int32_t height)
{
    static const char* fn = "procgen_noise_fill2";
    const Noise* n = get<Noise>(noise, fn);
    if (!n || !good_area(width, height, fn)) return last_error_code();
    const int size = format_size(num(format));
    if (!size) return fail(kInvalidArgument, "%s: unknown format %d", fn, num(format));
    const double bytes = static_cast<double>(width) * height * size;
    std::uint8_t* p = range(out, offset, bytes, fn, "out");
    if (!p) return last_error_code();
    if (bytes > 2147483647.0) return fail(kTooLarge, "%s: more than 2 GB in one call", fn);
    return guarded(fn, [&] {
        n->fill(p, static_cast<Format>(num(format)), x, y, step_x, step_y, width, height);
        return static_cast<std::int32_t>(bytes);
    });
}

std::int32_t procgen_noise_fill3(std::int32_t noise, GMBuffer out, std::int32_t offset, ProcGenFormat format, double x, double y, double z, double step_x, double step_y, double step_z, std::int32_t width, std::int32_t height, std::int32_t depth)
{
    static const char* fn = "procgen_noise_fill3";
    const Noise* n = get<Noise>(noise, fn);
    if (!n || !good_area(width, height, fn)) return last_error_code();
    if (depth < 1) return fail(kInvalidArgument, "%s: depth must be 1 or more", fn);
    const int size = format_size(num(format));
    if (!size) return fail(kInvalidArgument, "%s: unknown format %d", fn, num(format));
    const double bytes = static_cast<double>(width) * height * depth * size;
    std::uint8_t* p = range(out, offset, bytes, fn, "out");
    if (!p) return last_error_code();
    if (bytes > 2147483647.0) return fail(kTooLarge, "%s: more than 2 GB in one call", fn);
    return guarded(fn, [&] {
        n->fill(p, static_cast<Format>(num(format)), x, y, z, step_x, step_y, step_z, width, height, depth);
        return static_cast<std::int32_t>(bytes);
    });
}

std::int32_t procgen_colour_ramp(GMBuffer values, std::int32_t values_offset, std::int32_t count, GMBuffer stops, std::int32_t stops_offset, std::int32_t stop_count, bool smooth, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "procgen_colour_ramp";
    clear_error();
    if (count < 0 || count > 0x1fffffff || stop_count < 1) return fail(kInvalidArgument, "%s: count must be 0 or more and stop_count 1 or more", fn);
    const std::uint8_t* v = range(values, values_offset, 4.0 * count, fn, "values");
    const std::uint8_t* s = v ? range(stops, stops_offset, 8.0 * stop_count, fn, "stops") : nullptr;
    std::uint8_t* o = s ? range(out, out_offset, 4.0 * count, fn, "out") : nullptr;
    if (!o) return last_error_code();
    return guarded(fn, [&] {
        colour_ramp(v, static_cast<std::size_t>(count), s, stop_count, smooth, o);
        return count * 4;
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Wave function collapse
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t procgen_wfc_create_overlapping(GMBuffer sample, std::int32_t sample_offset, std::int32_t sample_width, std::int32_t sample_height, std::int32_t width, std::int32_t height, double seed, const std::optional<ProcGenWfcOptions>& options)
{
    static const char* fn = "procgen_wfc_create_overlapping";
    clear_error();
    if (!good_area(sample_width, sample_height, fn) || !good_area(width, height, fn)) return last_error_code();
    const std::uint8_t* p = range(sample, sample_offset, 4.0 * sample_width * sample_height, fn, "sample");
    if (!p) return last_error_code();
    const ProcGenWfcOptions o = options.value_or(ProcGenWfcOptions{});
    Wfc::Overlap a;
    a.sample = p;
    a.sample_width = sample_width;
    a.sample_height = sample_height;
    a.n = o.n.value_or(a.n);
    a.symmetry = o.symmetry.value_or(a.symmetry);
    a.wrap_sample = o.wrap_sample.value_or(a.wrap_sample);
    a.ground = o.ground.value_or(a.ground);
    return guarded(fn, [&]() -> std::int32_t {
        auto w = std::make_unique<Wfc>();
        const int r = w->create_overlapping(a, width, height, o.wrap.value_or(a.ground), low32(seed));
        return r < 0 ? r : keep(std::move(w));
    });
}

std::int32_t procgen_tileset_create()
{
    clear_error();
    return keep(std::make_unique<Tileset>());
}

std::int32_t procgen_tileset_destroy(std::int32_t tileset) { return destroy<Tileset>(tileset, "procgen_tileset_destroy"); }

std::int32_t procgen_tileset_add(std::int32_t tileset, std::string_view up, std::string_view right, std::string_view down, std::string_view left, double weight, std::int32_t rotations, bool mirror)
{
    Tileset* t = get<Tileset>(tileset, "procgen_tileset_add");
    return t ? t->add(std::string(up), std::string(right), std::string(down), std::string(left), weight, rotations, mirror) : last_error_code();
}

std::int32_t procgen_tileset_allow(std::int32_t tileset, std::int32_t a, std::int32_t b, std::int32_t direction)
{
    Tileset* t = get<Tileset>(tileset, "procgen_tileset_allow");
    return t ? t->rule(a, b, direction, true) : last_error_code();
}

std::int32_t procgen_tileset_forbid(std::int32_t tileset, std::int32_t a, std::int32_t b, std::int32_t direction)
{
    Tileset* t = get<Tileset>(tileset, "procgen_tileset_forbid");
    return t ? t->rule(a, b, direction, false) : last_error_code();
}

std::int32_t procgen_tileset_forbid_tiles(std::int32_t tileset, std::int32_t a, std::int32_t b)
{
    Tileset* t = get<Tileset>(tileset, "procgen_tileset_forbid_tiles");
    return t ? t->forbid_tiles(a, b) : last_error_code();
}

std::int32_t procgen_tileset_variant_count(std::int32_t tileset)
{
    const Tileset* t = get<Tileset>(tileset, "procgen_tileset_variant_count");
    return t ? static_cast<std::int32_t>(t->variants().size()) : last_error_code();
}

ProcGenTileVariant procgen_tileset_variant(std::int32_t tileset, std::int32_t variant)
{
    static const char* fn = "procgen_tileset_variant";
    ProcGenTileVariant v{};
    v.tile = -1;
    const Tileset* t = get<Tileset>(tileset, fn);
    if (!t) return v;
    if (variant < 0 || static_cast<std::size_t>(variant) >= t->variants().size())
    {
        fail(kOutOfRange, "%s: there is no variant %d (the set has %d)", fn, variant, static_cast<int>(t->variants().size()));
        return v;
    }
    const Tileset::Variant& s = t->variants()[static_cast<std::size_t>(variant)];
    v.tile = s.tile;
    v.rotation = s.rotation;
    v.mirrored = s.mirrored;
    v.weight = s.weight;
    v.edge_up = s.edge[0];
    v.edge_right = s.edge[1];
    v.edge_down = s.edge[2];
    v.edge_left = s.edge[3];
    return v;
}

std::int32_t procgen_tileset_first_variant(std::int32_t tileset, std::int32_t tile)
{
    const Tileset* t = get<Tileset>(tileset, "procgen_tileset_first_variant");
    return t ? t->first_variant(tile) : last_error_code();
}

std::int32_t procgen_wfc_create_tiled(std::int32_t tileset, std::int32_t width, std::int32_t height, bool wrap, double seed)
{
    static const char* fn = "procgen_wfc_create_tiled";
    const Tileset* t = get<Tileset>(tileset, fn);
    if (!t || !good_area(width, height, fn)) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        auto w = std::make_unique<Wfc>();
        const int r = w->create_tiled(*t, width, height, wrap, low32(seed));
        return r < 0 ? r : keep(std::move(w));
    });
}

std::int32_t procgen_wfc_destroy(std::int32_t wfc) { return destroy<Wfc>(wfc, "procgen_wfc_destroy"); }

std::int32_t procgen_wfc_set_cell(std::int32_t wfc, std::int32_t x, std::int32_t y, double value)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_set_cell");
    return w ? w->set_cell(x, y, low32(value), true) : last_error_code();
}

std::int32_t procgen_wfc_ban_cell(std::int32_t wfc, std::int32_t x, std::int32_t y, double value)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_ban_cell");
    return w ? w->set_cell(x, y, low32(value), false) : last_error_code();
}

std::int32_t procgen_wfc_set_tile(std::int32_t wfc, std::int32_t x, std::int32_t y, std::int32_t tile)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_set_tile");
    return w ? w->set_cell_tile(x, y, tile, true) : last_error_code();
}

std::int32_t procgen_wfc_ban_tile(std::int32_t wfc, std::int32_t x, std::int32_t y, std::int32_t tile)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_ban_tile");
    return w ? w->set_cell_tile(x, y, tile, false) : last_error_code();
}

std::int32_t procgen_wfc_set_border(std::int32_t wfc, std::int32_t sides, std::string_view label)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_set_border");
    return w ? w->set_border_edge(sides, std::string(label)) : last_error_code();
}

std::int32_t procgen_wfc_set_pick(std::int32_t wfc, ProcGenWfcPick pick)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_set_pick");
    return w ? w->set_heuristic(num(pick)) : last_error_code();
}

std::int32_t procgen_wfc_set_backtracks(std::int32_t wfc, std::int32_t count)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_set_backtracks");
    if (!w) return last_error_code();
    if (count < 0) return fail(kInvalidArgument, "procgen_wfc_set_backtracks: count must be 0 or more");
    w->set_backtracks(count);
    return kOk;
}

std::int32_t procgen_wfc_step(std::int32_t wfc, std::int32_t count)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_step");
    if (!w) return last_error_code();
    return guarded("procgen_wfc_step", [&] { return num(w->step(count)); });
}

std::int32_t procgen_wfc_run(std::int32_t wfc, std::int32_t attempts)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_run");
    if (!w) return last_error_code();
    return guarded("procgen_wfc_run", [&] { return num(w->run(attempts)); });
}

std::int32_t procgen_wfc_reset(std::int32_t wfc, double seed)
{
    Wfc* w = get<Wfc>(wfc, "procgen_wfc_reset");
    if (!w) return last_error_code();
    w->reset(low32(seed));
    return kOk;
}

ProcGenWfcInfo procgen_wfc_info(std::int32_t wfc)
{
    ProcGenWfcInfo i{};
    const Wfc* w = get<Wfc>(wfc, "procgen_wfc_info");
    if (!w)
    {
        i.status = num(WfcStatus::Contradiction);
        return i;
    }
    i.status = num(w->status());
    i.width = w->width();
    i.height = w->height();
    i.patterns = w->patterns();
    i.cells = static_cast<std::int32_t>(w->cells());
    i.open_cells = static_cast<std::int32_t>(w->open_cells());
    i.steps = static_cast<double>(w->steps());
    i.backtracks = static_cast<double>(w->backtracks());
    i.attempt = w->attempt();
    i.wfc_seed = static_cast<double>(w->seed());
    return i;
}

namespace
{
    std::int32_t wfc_read(std::int32_t wfc, const GMBuffer& out, std::int32_t offset, const char* fn, void (Wfc::*read)(void*) const)
    {
        const Wfc* w = get<Wfc>(wfc, fn);
        if (!w) return last_error_code();
        const double bytes = 4.0 * w->width() * w->height();
        std::uint8_t* p = range(out, offset, bytes, fn, "out");
        if (!p) return last_error_code();
        (w->*read)(p);
        return static_cast<std::int32_t>(bytes);
    }
}  // namespace

std::int32_t procgen_wfc_read(std::int32_t wfc, GMBuffer out, std::int32_t offset) { return wfc_read(wfc, out, offset, "procgen_wfc_read", &Wfc::read); }

std::int32_t procgen_wfc_read_options(std::int32_t wfc, GMBuffer out, std::int32_t offset) { return wfc_read(wfc, out, offset, "procgen_wfc_read_options", &Wfc::read_options); }

std::int32_t procgen_wfc_read_blend(std::int32_t wfc, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_wfc_read_blend";
    const Wfc* w = get<Wfc>(wfc, fn);
    if (!w) return last_error_code();
    if (w->tiled()) return fail(kWrongState, "%s: only for samples of colours; use procgen_wfc_read_options for tiles", fn);
    return wfc_read(wfc, out, offset, fn, &Wfc::read_blend);
}

// ---------------------------------------------------------------------------------------------------------------------
// Points, Delaunay, Voronoi
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
    std::int32_t poisson_into(const PoissonArgs& a, const GMBuffer& out, std::int32_t offset, const char* fn)
    {
        return guarded(fn, [&]() -> std::int32_t {
            std::vector<Vec2> points;
            const int r = poisson(a, points);
            if (r < 0) return r;
            std::uint8_t* p = range(out, offset, 8.0 * static_cast<double>(points.size()), fn, "out");
            if (!p) return last_error_code();
            store_points(points, p);
            return static_cast<std::int32_t>(points.size());
        });
    }
}  // namespace

std::int32_t procgen_poisson(GMBuffer out, std::int32_t offset, double x, double y, double width, double height, double radius, double seed, std::int32_t attempts, bool wrap)
{
    clear_error();
    PoissonArgs a;
    a.x = x;
    a.y = y;
    a.width = width;
    a.height = height;
    a.radius_min = a.radius_max = radius;
    a.seed = low32(seed);
    a.attempts = attempts;
    a.wrap = wrap;
    return poisson_into(a, out, offset, "procgen_poisson");
}

std::int32_t procgen_poisson_noise(GMBuffer out, std::int32_t offset, double x, double y, double width, double height, double radius_min, double radius_max, std::int32_t noise, double seed, std::int32_t attempts)
{
    const Noise* n = get<Noise>(noise, "procgen_poisson_noise");
    if (!n) return last_error_code();
    PoissonArgs a;
    a.x = x;
    a.y = y;
    a.width = width;
    a.height = height;
    a.radius_min = radius_min;
    a.radius_max = radius_max;
    a.seed = low32(seed);
    a.attempts = attempts;
    a.density = [n](double px, double py) { return static_cast<double>(n->get(px, py)) * 0.5 + 0.5; };
    return poisson_into(a, out, offset, "procgen_poisson_noise");
}

std::int32_t procgen_poisson_capacity(double width, double height, double radius)
{
    clear_error();
    if (!(width > 0) || !(height > 0) || !(radius > 0)) return fail(kInvalidArgument, "procgen_poisson_capacity: width, height and radius must be above 0");
    const double c = poisson_capacity(width, height, radius);
    return c < 268435456.0 ? static_cast<std::int32_t>(c) : fail(kTooLarge, "procgen_poisson_capacity: the radius %g is too small for an area of %g x %g", radius, width, height);
}

std::int32_t procgen_points_relax(GMBuffer points, std::int32_t offset, std::int32_t count, double x, double y, double width, double height, std::int32_t iterations)
{
    static const char* fn = "procgen_points_relax";
    clear_error();
    if (!(width > 0) || !(height > 0) || iterations < 0 || iterations > 1000) return fail(kInvalidArgument, "%s: width and height must be above 0, iterations 0 to 1000", fn);
    return guarded(fn, [&]() -> std::int32_t {
        std::vector<Vec2> v;
        if (!load_points(points, offset, count, fn, v)) return last_error_code();
        relax(v, x, y, x + width, y + height, iterations);
        store_points(v, static_cast<std::uint8_t*>(points.data()) + offset);
        return count;
    });
}

std::int32_t procgen_delaunay_create(GMBuffer points, std::int32_t offset, std::int32_t count)
{
    static const char* fn = "procgen_delaunay_create";
    clear_error();
    if (count > 50000000) return fail(kTooLarge, "%s: at most 50 million points", fn);
    return guarded(fn, [&]() -> std::int32_t {
        std::vector<Vec2> v;
        if (!load_points(points, offset, count, fn, v)) return last_error_code();
        return keep(std::make_unique<Delaunay>(std::move(v)));
    });
}

std::int32_t procgen_delaunay_destroy(std::int32_t delaunay) { return destroy<Delaunay>(delaunay, "procgen_delaunay_destroy"); }

ProcGenDelaunayInfo procgen_delaunay_info(std::int32_t delaunay)
{
    ProcGenDelaunayInfo i{};
    const Delaunay* d = get<Delaunay>(delaunay, "procgen_delaunay_info");
    if (!d) return i;
    i.points = static_cast<std::int32_t>(d->points().size());
    i.triangles = static_cast<std::int32_t>(d->triangles().size() / 3);
    i.edges = static_cast<std::int32_t>(d->edges().size() / 2);
    i.hull = static_cast<std::int32_t>(d->hull().size());
    return i;
}

std::int32_t procgen_delaunay_read_triangles(std::int32_t delaunay, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_delaunay_read_triangles";
    const Delaunay* d = get<Delaunay>(delaunay, fn);
    return d ? store(d->triangles().data(), d->triangles().size() / 3, 3, out, offset, fn) : last_error_code();
}

std::int32_t procgen_delaunay_read_edges(std::int32_t delaunay, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_delaunay_read_edges";
    const Delaunay* d = get<Delaunay>(delaunay, fn);
    if (!d) return last_error_code();
    return guarded(fn, [&] {
        const std::vector<std::uint32_t> e = d->edges();
        return store(e.data(), e.size() / 2, 2, out, offset, fn);
    });
}

std::int32_t procgen_delaunay_read_hull(std::int32_t delaunay, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_delaunay_read_hull";
    const Delaunay* d = get<Delaunay>(delaunay, fn);
    return d ? store(d->hull().data(), d->hull().size(), 1, out, offset, fn) : last_error_code();
}

std::int32_t procgen_delaunay_read_neighbours(std::int32_t delaunay, std::int32_t point, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_delaunay_read_neighbours";
    const Delaunay* d = get<Delaunay>(delaunay, fn);
    if (!d) return last_error_code();
    if (point < 0 || static_cast<std::size_t>(point) >= d->points().size()) return fail(kOutOfRange, "%s: there is no point %d", fn, point);
    std::uint32_t n = 0;
    const std::uint32_t* list = d->neighbours(d->original(static_cast<std::uint32_t>(point)), n);
    return store(list, n, 1, out, offset, fn);
}

std::int32_t procgen_delaunay_nearest(std::int32_t delaunay, double x, double y)
{
    const Delaunay* d = get<Delaunay>(delaunay, "procgen_delaunay_nearest");
    if (!d) return last_error_code();
    if (!std::isfinite(x) || !std::isfinite(y)) return fail(kOutOfRange, "procgen_delaunay_nearest: x or y is not a number");
    const std::int32_t i = d->nearest(x, y);
    return i >= 0 ? i : fail(kNotFound, "procgen_delaunay_nearest: there are no points");
}

std::int32_t procgen_delaunay_voronoi(std::int32_t delaunay, double x, double y, double width, double height)
{
    static const char* fn = "procgen_delaunay_voronoi";
    const Delaunay* d = get<Delaunay>(delaunay, fn);
    if (!d) return last_error_code();
    if (!(width > 0) || !(height > 0)) return fail(kInvalidArgument, "%s: width and height must be above 0", fn);
    return guarded(fn, [&]() -> std::int32_t {
        auto s = std::make_unique<Shape>();
        std::vector<Vec2> cell;
        for (std::size_t i = 0; i < d->points().size(); i++)
        {
            cell.clear();
            d->cell(static_cast<std::uint32_t>(i), x, y, x + width, y + height, cell);
            const int r = s->add_path(cell);
            if (r < 0) return r;
        }
        return keep(std::move(s));
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Shapes
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
    // A path of a shape, or nullptr with the last error set
    const Clipper2Lib::Path64* path_of(const Shape* s, std::int32_t path, const char* fn)
    {
        if (!s) return nullptr;
        if (path < 0 || static_cast<std::size_t>(path) >= s->paths().size())
        {
            fail(kOutOfRange, "%s: there is no path %d (the shape has %d)", fn, path, static_cast<int>(s->paths().size()));
            return nullptr;
        }
        return &s->paths()[static_cast<std::size_t>(path)];
    }
}  // namespace

std::int32_t procgen_shape_create()
{
    clear_error();
    return keep(std::make_unique<Shape>());
}

std::int32_t procgen_shape_destroy(std::int32_t shape) { return destroy<Shape>(shape, "procgen_shape_destroy"); }

std::int32_t procgen_shape_add_path(std::int32_t shape, GMBuffer points, std::int32_t offset, std::int32_t count)
{
    static const char* fn = "procgen_shape_add_path";
    Shape* s = get<Shape>(shape, fn);
    if (!s) return last_error_code();
    if (count < 0) return fail(kInvalidArgument, "%s: count must be 0 or more", fn);
    const std::uint8_t* p = range(points, offset, 8.0 * count, fn, "points");
    return p ? guarded(fn, [&] { return s->add_path(p, count); }) : last_error_code();
}

std::int32_t procgen_shape_clear(std::int32_t shape)
{
    Shape* s = get<Shape>(shape, "procgen_shape_clear");
    if (!s) return last_error_code();
    s->clear();
    return kOk;
}

std::int32_t procgen_shape_boolean(std::int32_t a, std::int32_t b, ProcGenBoolean operation, ProcGenFill fill)
{
    static const char* fn = "procgen_shape_boolean";
    const Shape* sa = get<Shape>(a, fn);
    const Shape* sb = sa && b != 0 ? get<Shape>(b, fn) : nullptr;
    if (!sa || (b != 0 && !sb)) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        auto s = std::make_unique<Shape>();
        const int r = shape_boolean(*sa, sb, num(operation), num(fill), *s);
        return r < 0 ? r : keep(std::move(s));
    });
}

std::int32_t procgen_shape_offset(std::int32_t shape, double delta, ProcGenJoin join, ProcGenEnd end, double miter_limit, double arc_tolerance)
{
    static const char* fn = "procgen_shape_offset";
    const Shape* in = get<Shape>(shape, fn);
    if (!in) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        auto s = std::make_unique<Shape>();
        const int r = shape_offset(*in, delta, num(join), num(end), miter_limit, arc_tolerance, *s);
        return r < 0 ? r : keep(std::move(s));
    });
}

std::int32_t procgen_shape_simplify(std::int32_t shape, double epsilon)
{
    static const char* fn = "procgen_shape_simplify";
    const Shape* in = get<Shape>(shape, fn);
    if (!in) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        auto s = std::make_unique<Shape>();
        shape_simplify(*in, epsilon, *s);
        return keep(std::move(s));
    });
}

std::int32_t procgen_shape_from_grid(GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t value, double cell_size)
{
    static const char* fn = "procgen_shape_from_grid";
    clear_error();
    if (!good_area(width, height, fn)) return last_error_code();
    const std::uint8_t* p = range(grid, offset, static_cast<double>(width) * height, fn, "grid");
    if (!p) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        auto s = std::make_unique<Shape>();
        const int r = shape_from_grid(p, width, height, value, cell_size, *s);
        return r < 0 ? r : keep(std::move(s));
    });
}

std::int32_t procgen_shape_path_count(std::int32_t shape)
{
    const Shape* s = get<Shape>(shape, "procgen_shape_path_count");
    return s ? static_cast<std::int32_t>(s->paths().size()) : last_error_code();
}

std::int32_t procgen_shape_path_size(std::int32_t shape, std::int32_t path)
{
    static const char* fn = "procgen_shape_path_size";
    const auto* p = path_of(get<Shape>(shape, fn), path, fn);
    return p ? static_cast<std::int32_t>(p->size()) : last_error_code();
}

std::int32_t procgen_shape_read_path(std::int32_t shape, std::int32_t path, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_shape_read_path";
    const auto* p = path_of(get<Shape>(shape, fn), path, fn);
    std::uint8_t* o = p ? range(out, offset, 8.0 * static_cast<double>(p->size()), fn, "out") : nullptr;
    if (!o) return last_error_code();
    for (const Clipper2Lib::Point64& q : *p)
    {
        const float v[2] = { static_cast<float>(static_cast<double>(q.x) / Shape::kScale), static_cast<float>(static_cast<double>(q.y) / Shape::kScale) };
        std::memcpy(o, v, 8);
        o += 8;
    }
    return static_cast<std::int32_t>(p->size());
}

double procgen_shape_path_area(std::int32_t shape, std::int32_t path)
{
    static const char* fn = "procgen_shape_path_area";
    const Shape* s = get<Shape>(shape, fn);
    return path_of(s, path, fn) ? s->path_area(static_cast<std::size_t>(path)) : 0.0;
}

double procgen_shape_area(std::int32_t shape)
{
    const Shape* s = get<Shape>(shape, "procgen_shape_area");
    return s ? s->area() : last_error_code();
}

ProcGenBounds procgen_shape_bounds(std::int32_t shape)
{
    ProcGenBounds b{};
    b.empty = true;
    const Shape* s = get<Shape>(shape, "procgen_shape_bounds");
    if (s) b.empty = !s->bounds(b.x1, b.y1, b.x2, b.y2);
    return b;
}

bool procgen_shape_contains(std::int32_t shape, double x, double y)
{
    const Shape* s = get<Shape>(shape, "procgen_shape_contains");
    return s && s->contains(x, y);
}

std::int32_t procgen_shape_triangle_count(std::int32_t shape, bool refine)
{
    static const char* fn = "procgen_shape_triangle_count";
    Shape* s = get<Shape>(shape, fn);
    if (!s) return last_error_code();
    return guarded(fn, [&] { return static_cast<std::int32_t>(s->triangles(refine).size() / 6); });
}

std::int32_t procgen_shape_read_triangles(std::int32_t shape, bool refine, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_shape_read_triangles";
    Shape* s = get<Shape>(shape, fn);
    if (!s) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        const std::vector<double>& t = s->triangles(refine);
        std::uint8_t* p = range(out, offset, 4.0 * static_cast<double>(t.size()), fn, "out");
        if (!p) return last_error_code();
        for (const double v : t)
        {
            const float f = static_cast<float>(v);
            std::memcpy(p, &f, 4);
            p += 4;
        }
        return static_cast<std::int32_t>(t.size() / 6);
    });
}

// ---------------------------------------------------------------------------------------------------------------------
// Caves, mazes, dungeons
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t procgen_cave(GMBuffer out, std::int32_t offset, std::int32_t width, std::int32_t height, double seed, const std::optional<ProcGenCaveOptions>& options)
{
    static const char* fn = "procgen_cave";
    clear_error();
    if (!good_area(width, height, fn)) return last_error_code();
    std::uint8_t* p = range(out, offset, static_cast<double>(width) * height, fn, "out");
    if (!p) return last_error_code();
    const ProcGenCaveOptions o = options.value_or(ProcGenCaveOptions{});
    CaveArgs a;
    a.width = width;
    a.height = height;
    a.seed = low32(seed);
    a.fill = o.fill.value_or(a.fill);
    a.iterations = o.iterations.value_or(a.iterations);
    a.min_floor = o.min_floor.value_or(a.min_floor);
    a.min_wall = o.min_wall.value_or(a.min_wall);
    a.connect = o.connect.value_or(a.connect);
    a.tunnel = o.tunnel.value_or(a.tunnel);
    a.border = o.border.value_or(a.border);
    return guarded(fn, [&] { return cave(a, p); });
}

std::int32_t procgen_maze(GMBuffer out, std::int32_t offset, std::int32_t width, std::int32_t height, double seed, double braid)
{
    static const char* fn = "procgen_maze";
    clear_error();
    if (!good_area(width, height, fn)) return last_error_code();
    std::uint8_t* p = range(out, offset, static_cast<double>(width) * height, fn, "out");
    return p ? guarded(fn, [&] { return maze(width, height, low32(seed), braid, p); }) : last_error_code();
}

std::int32_t procgen_dungeon_create(std::int32_t width, std::int32_t height, double seed, const std::optional<ProcGenDungeonOptions>& options)
{
    clear_error();
    const ProcGenDungeonOptions o = options.value_or(ProcGenDungeonOptions{});
    DungeonArgs a;
    a.width = width;
    a.height = height;
    a.seed = low32(seed);
    a.layout = o.layout.value_or(a.layout);
    a.rooms = o.rooms.value_or(a.rooms);
    a.min_size = o.min_size.value_or(a.min_size);
    a.max_size = o.max_size.value_or(a.max_size);
    a.spacing = o.spacing.value_or(a.spacing);
    a.extra_links = o.extra_links.value_or(a.extra_links);
    a.corridor = o.corridor.value_or(a.corridor);
    a.doors = o.doors.value_or(a.doors);
    return guarded("procgen_dungeon_create", [&]() -> std::int32_t {
        auto d = std::make_unique<Dungeon>();
        const int r = d->create(a);
        return r < 0 ? r : keep(std::move(d));
    });
}

std::int32_t procgen_dungeon_destroy(std::int32_t dungeon) { return destroy<Dungeon>(dungeon, "procgen_dungeon_destroy"); }

ProcGenDungeonInfo procgen_dungeon_info(std::int32_t dungeon)
{
    ProcGenDungeonInfo i{};
    i.start_room = i.end_room = -1;
    const Dungeon* d = get<Dungeon>(dungeon, "procgen_dungeon_info");
    if (!d) return i;
    i.width = d->width();
    i.height = d->height();
    i.rooms = static_cast<std::int32_t>(d->rooms().size());
    i.links = static_cast<std::int32_t>(d->links().size());
    i.start_room = d->start();
    i.end_room = d->end();
    return i;
}

ProcGenRoom procgen_dungeon_room(std::int32_t dungeon, std::int32_t room)
{
    static const char* fn = "procgen_dungeon_room";
    ProcGenRoom r{};
    const Dungeon* d = get<Dungeon>(dungeon, fn);
    if (!d) return r;
    if (room < 0 || static_cast<std::size_t>(room) >= d->rooms().size())
    {
        fail(kOutOfRange, "%s: there is no room %d (the dungeon has %d)", fn, room, static_cast<int>(d->rooms().size()));
        return r;
    }
    const Dungeon::Room& s = d->rooms()[static_cast<std::size_t>(room)];
    r.x = s.x;
    r.y = s.y;
    r.width = s.width;
    r.height = s.height;
    r.depth = s.depth;
    r.links = s.links;
    return r;
}

std::int32_t procgen_dungeon_read_links(std::int32_t dungeon, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_dungeon_read_links";
    const Dungeon* d = get<Dungeon>(dungeon, fn);
    if (!d) return last_error_code();
    std::vector<std::int32_t> flat;
    for (const Dungeon::Link& l : d->links())
    {
        flat.push_back(l.a);
        flat.push_back(l.b);
    }
    return store(flat.data(), d->links().size(), 2, out, offset, fn);
}

std::int32_t procgen_dungeon_read(std::int32_t dungeon, GMBuffer out, std::int32_t offset)
{
    static const char* fn = "procgen_dungeon_read";
    const Dungeon* d = get<Dungeon>(dungeon, fn);
    std::uint8_t* p = d ? range(out, offset, static_cast<double>(d->grid().size()), fn, "out") : nullptr;
    if (!p) return last_error_code();
    std::memcpy(p, d->grid().data(), d->grid().size());
    return static_cast<std::int32_t>(d->grid().size());
}

std::int32_t procgen_grid_distances(GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t x, std::int32_t y, bool diagonal, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "procgen_grid_distances";
    clear_error();
    if (!good_area(width, height, fn)) return last_error_code();
    const double cells = static_cast<double>(width) * height;
    const std::uint8_t* g = range(grid, offset, cells, fn, "grid");
    std::uint8_t* o = g ? range(out, out_offset, cells * 4, fn, "out") : nullptr;
    return o ? guarded(fn, [&] { return distances(g, width, height, x, y, diagonal, o); }) : last_error_code();
}

std::int32_t procgen_grid_autotile(GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t value, ProcGenAutotile mode, bool outside, GMBuffer out, std::int32_t out_offset)
{
    static const char* fn = "procgen_grid_autotile";
    clear_error();
    if (!good_area(width, height, fn)) return last_error_code();
    const double cells = static_cast<double>(width) * height;
    const std::uint8_t* g = range(grid, offset, cells, fn, "grid");
    std::uint8_t* o = g ? range(out, out_offset, cells, fn, "out") : nullptr;
    if (!o) return last_error_code();
    return guarded(fn, [&]() -> std::int32_t {
        const int r = autotile(g, width, height, value, num(mode), outside, o);
        return r < 0 ? r : static_cast<std::int32_t>(cells);
    });
}
