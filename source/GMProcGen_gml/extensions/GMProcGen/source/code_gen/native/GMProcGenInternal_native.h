// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class ProcGenError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        BufferTooSmall = -3,
        OutOfRange = -4,
        NotFound = -5,
        Contradiction = -6,
        WrongState = -7,
        TooLarge = -8,
        OutOfMemory = -9,
        Internal = -10
    };

    enum class ProcGenFormat : std::int32_t
    {
        F32 = 0,
        F32Unit = 1,
        U8 = 2,
        U16 = 3,
        Rgba8 = 4
    };

    enum class ProcGenNoise : std::int32_t
    {
        OpenSimplex2 = 0,
        OpenSimplex2S = 1,
        Cellular = 2,
        Perlin = 3,
        ValueCubic = 4,
        Value = 5
    };

    enum class ProcGenFractal : std::int32_t
    {
        None = 0,
        Fbm = 1,
        Ridged = 2,
        PingPong = 3
    };

    enum class ProcGenRotation : std::int32_t
    {
        None = 0,
        ImproveXYPlanes = 1,
        ImproveXZPlanes = 2
    };

    enum class ProcGenCellDistance : std::int32_t
    {
        Euclidean = 0,
        EuclideanSq = 1,
        Manhattan = 2,
        Hybrid = 3
    };

    enum class ProcGenCellReturn : std::int32_t
    {
        CellValue = 0,
        Distance = 1,
        Distance2 = 2,
        Distance2Add = 3,
        Distance2Sub = 4,
        Distance2Mul = 5,
        Distance2Div = 6
    };

    enum class ProcGenWarp : std::int32_t
    {
        None = 0,
        OpenSimplex2 = 1,
        OpenSimplex2Reduced = 2,
        BasicGrid = 3
    };

    enum class ProcGenWarpFractal : std::int32_t
    {
        None = 0,
        Progressive = 1,
        Independent = 2
    };

    enum class ProcGenWfcStatus : std::int32_t
    {
        Ready = 0,
        Running = 1,
        Done = 2,
        Contradiction = 3
    };

    enum class ProcGenWfcPick : std::int32_t
    {
        Entropy = 0,
        FewestOptions = 1,
        Scanline = 2
    };

    enum class ProcGenSide : std::int32_t
    {
        Up = 1,
        Right = 2,
        Down = 4,
        Left = 8,
        All = 15
    };

    enum class ProcGenBoolean : std::int32_t
    {
        Union = 0,
        Intersection = 1,
        Difference = 2,
        Xor = 3
    };

    enum class ProcGenFill : std::int32_t
    {
        EvenOdd = 0,
        NonZero = 1,
        Positive = 2,
        Negative = 3
    };

    enum class ProcGenJoin : std::int32_t
    {
        Square = 0,
        Bevel = 1,
        Round = 2,
        Miter = 3
    };

    enum class ProcGenEnd : std::int32_t
    {
        Polygon = 0,
        Joined = 1,
        Butt = 2,
        Square = 3,
        Round = 4
    };

    enum class ProcGenCell : std::int32_t
    {
        Wall = 0,
        Floor = 1,
        Corridor = 2,
        Door = 3
    };

    enum class ProcGenDungeon : std::int32_t
    {
        Scattered = 0,
        Partition = 1
    };

    enum class ProcGenAutotile : std::int32_t
    {
        Sides = 0,
        Mask = 1,
        Blob47 = 2
    };

}


namespace gm_structs
{
    struct ProcGenPoint;
    struct ProcGenWfcOptions;
    struct ProcGenWfcInfo;
    struct ProcGenTileVariant;
    struct ProcGenDelaunayInfo;
    struct ProcGenBounds;
    struct ProcGenCaveOptions;
    struct ProcGenDungeonOptions;
    struct ProcGenDungeonInfo;
    struct ProcGenRoom;

    struct ProcGenPoint
    {
        double x;
        double y;
        double z;
    };

    struct ProcGenWfcOptions
    {
        std::optional<std::int32_t> n;
        std::optional<std::int32_t> symmetry;
        std::optional<bool> wrap_sample;
        std::optional<bool> wrap;
        std::optional<bool> ground;
    };

    struct ProcGenWfcInfo
    {
        std::int32_t status;
        std::int32_t width;
        std::int32_t height;
        std::int32_t patterns;
        std::int32_t cells;
        std::int32_t open_cells;
        double steps;
        double backtracks;
        std::int32_t attempt;
        double wfc_seed;
    };

    struct ProcGenTileVariant
    {
        std::int32_t tile;
        std::int32_t rotation;
        bool mirrored;
        double weight;
        std::string edge_up;
        std::string edge_right;
        std::string edge_down;
        std::string edge_left;
    };

    struct ProcGenDelaunayInfo
    {
        std::int32_t points;
        std::int32_t triangles;
        std::int32_t edges;
        std::int32_t hull;
    };

    struct ProcGenBounds
    {
        bool empty;
        double x1;
        double y1;
        double x2;
        double y2;
    };

    struct ProcGenCaveOptions
    {
        std::optional<double> fill;
        std::optional<std::int32_t> iterations;
        std::optional<std::int32_t> min_floor;
        std::optional<std::int32_t> min_wall;
        std::optional<bool> connect;
        std::optional<std::int32_t> tunnel;
        std::optional<std::int32_t> border;
    };

    struct ProcGenDungeonOptions
    {
        std::optional<std::int32_t> layout;
        std::optional<std::int32_t> rooms;
        std::optional<std::int32_t> min_size;
        std::optional<std::int32_t> max_size;
        std::optional<std::int32_t> spacing;
        std::optional<double> extra_links;
        std::optional<std::int32_t> corridor;
        std::optional<bool> doors;
    };

    struct ProcGenDungeonInfo
    {
        std::int32_t width;
        std::int32_t height;
        std::int32_t rooms;
        std::int32_t links;
        std::int32_t start_room;
        std::int32_t end_room;
    };

    struct ProcGenRoom
    {
        std::int32_t x;
        std::int32_t y;
        std::int32_t width;
        std::int32_t height;
        std::int32_t depth;
        std::int32_t links;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::ProcGenPoint>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenPoint& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
    }

    template<>
    inline gm_structs::ProcGenPoint readValue<gm_structs::ProcGenPoint>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenPoint obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenWfcOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenWfcOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.n);
        gm::wire::codec::writeValue(_buf, obj.symmetry);
        gm::wire::codec::writeValue(_buf, obj.wrap_sample);
        gm::wire::codec::writeValue(_buf, obj.wrap);
        gm::wire::codec::writeValue(_buf, obj.ground);
    }

    template<>
    inline gm_structs::ProcGenWfcOptions readValue<gm_structs::ProcGenWfcOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenWfcOptions obj;
        obj.n = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.symmetry = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.wrap_sample = gm::wire::codec::readOptional<bool>(_buf);
        obj.wrap = gm::wire::codec::readOptional<bool>(_buf);
        obj.ground = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenWfcInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenWfcInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.patterns);
        gm::wire::codec::writeValue(_buf, obj.cells);
        gm::wire::codec::writeValue(_buf, obj.open_cells);
        gm::wire::codec::writeValue(_buf, obj.steps);
        gm::wire::codec::writeValue(_buf, obj.backtracks);
        gm::wire::codec::writeValue(_buf, obj.attempt);
        gm::wire::codec::writeValue(_buf, obj.wfc_seed);
    }

    template<>
    inline gm_structs::ProcGenWfcInfo readValue<gm_structs::ProcGenWfcInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenWfcInfo obj;
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.patterns = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.cells = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.open_cells = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.steps = gm::wire::codec::readValue<double>(_buf);
        obj.backtracks = gm::wire::codec::readValue<double>(_buf);
        obj.attempt = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.wfc_seed = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenTileVariant>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenTileVariant& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.tile);
        gm::wire::codec::writeValue(_buf, obj.rotation);
        gm::wire::codec::writeValue(_buf, obj.mirrored);
        gm::wire::codec::writeValue(_buf, obj.weight);
        gm::wire::codec::writeValue(_buf, obj.edge_up);
        gm::wire::codec::writeValue(_buf, obj.edge_right);
        gm::wire::codec::writeValue(_buf, obj.edge_down);
        gm::wire::codec::writeValue(_buf, obj.edge_left);
    }

    template<>
    inline gm_structs::ProcGenTileVariant readValue<gm_structs::ProcGenTileVariant>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenTileVariant obj;
        obj.tile = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rotation = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.mirrored = gm::wire::codec::readValue<bool>(_buf);
        obj.weight = gm::wire::codec::readValue<double>(_buf);
        obj.edge_up = gm::wire::codec::readValue<std::string>(_buf);
        obj.edge_right = gm::wire::codec::readValue<std::string>(_buf);
        obj.edge_down = gm::wire::codec::readValue<std::string>(_buf);
        obj.edge_left = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenDelaunayInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenDelaunayInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.points);
        gm::wire::codec::writeValue(_buf, obj.triangles);
        gm::wire::codec::writeValue(_buf, obj.edges);
        gm::wire::codec::writeValue(_buf, obj.hull);
    }

    template<>
    inline gm_structs::ProcGenDelaunayInfo readValue<gm_structs::ProcGenDelaunayInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenDelaunayInfo obj;
        obj.points = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.triangles = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.edges = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.hull = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenBounds>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenBounds& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.empty);
        gm::wire::codec::writeValue(_buf, obj.x1);
        gm::wire::codec::writeValue(_buf, obj.y1);
        gm::wire::codec::writeValue(_buf, obj.x2);
        gm::wire::codec::writeValue(_buf, obj.y2);
    }

    template<>
    inline gm_structs::ProcGenBounds readValue<gm_structs::ProcGenBounds>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenBounds obj;
        obj.empty = gm::wire::codec::readValue<bool>(_buf);
        obj.x1 = gm::wire::codec::readValue<double>(_buf);
        obj.y1 = gm::wire::codec::readValue<double>(_buf);
        obj.x2 = gm::wire::codec::readValue<double>(_buf);
        obj.y2 = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenCaveOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenCaveOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.fill);
        gm::wire::codec::writeValue(_buf, obj.iterations);
        gm::wire::codec::writeValue(_buf, obj.min_floor);
        gm::wire::codec::writeValue(_buf, obj.min_wall);
        gm::wire::codec::writeValue(_buf, obj.connect);
        gm::wire::codec::writeValue(_buf, obj.tunnel);
        gm::wire::codec::writeValue(_buf, obj.border);
    }

    template<>
    inline gm_structs::ProcGenCaveOptions readValue<gm_structs::ProcGenCaveOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenCaveOptions obj;
        obj.fill = gm::wire::codec::readOptional<double>(_buf);
        obj.iterations = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_floor = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_wall = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.connect = gm::wire::codec::readOptional<bool>(_buf);
        obj.tunnel = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.border = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenDungeonOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenDungeonOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.layout);
        gm::wire::codec::writeValue(_buf, obj.rooms);
        gm::wire::codec::writeValue(_buf, obj.min_size);
        gm::wire::codec::writeValue(_buf, obj.max_size);
        gm::wire::codec::writeValue(_buf, obj.spacing);
        gm::wire::codec::writeValue(_buf, obj.extra_links);
        gm::wire::codec::writeValue(_buf, obj.corridor);
        gm::wire::codec::writeValue(_buf, obj.doors);
    }

    template<>
    inline gm_structs::ProcGenDungeonOptions readValue<gm_structs::ProcGenDungeonOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenDungeonOptions obj;
        obj.layout = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.rooms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.spacing = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.extra_links = gm::wire::codec::readOptional<double>(_buf);
        obj.corridor = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.doors = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenDungeonInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenDungeonInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.rooms);
        gm::wire::codec::writeValue(_buf, obj.links);
        gm::wire::codec::writeValue(_buf, obj.start_room);
        gm::wire::codec::writeValue(_buf, obj.end_room);
    }

    template<>
    inline gm_structs::ProcGenDungeonInfo readValue<gm_structs::ProcGenDungeonInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenDungeonInfo obj;
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.rooms = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.links = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.start_room = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.end_room = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::ProcGenRoom>(gm::byteio::IByteWriter& _buf, const gm_structs::ProcGenRoom& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.depth);
        gm::wire::codec::writeValue(_buf, obj.links);
    }

    template<>
    inline gm_structs::ProcGenRoom readValue<gm_structs::ProcGenRoom>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ProcGenRoom obj;
        obj.x = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.y = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.depth = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.links = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::ProcGenPoint>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenWfcOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenWfcInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenTileVariant>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenDelaunayInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenBounds>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenCaveOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenDungeonOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenDungeonInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::ProcGenRoom>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

}

std::string procgen_get_version();
std::string procgen_last_error();
std::int32_t procgen_last_error_code();
std::int32_t procgen_handle_count();
bool procgen_is_valid(std::int32_t handle);
void procgen_destroy_all();
double procgen_checksum(gm::wire::GMBuffer data, std::int32_t offset, std::int32_t size);
std::int32_t procgen_seed_from_string(std::string_view text);
double procgen_hash(double seed, double x, double y, double z);
std::int32_t procgen_format_size(std::int32_t format);
std::int32_t procgen_rng_create(double seed, std::int32_t stream);
std::int32_t procgen_rng_destroy(std::int32_t rng);
double procgen_rng_real(std::int32_t rng);
double procgen_rng_range(std::int32_t rng, double low, double high);
double procgen_rng_irange(std::int32_t rng, double low, double high);
std::string procgen_rng_get_state(std::int32_t rng);
std::int32_t procgen_rng_set_state(std::int32_t rng, std::string_view state);
std::int32_t procgen_noise_create(double seed);
std::int32_t procgen_noise_destroy(std::int32_t noise);
std::int32_t procgen_noise_set_seed(std::int32_t noise, double seed);
std::int32_t procgen_noise_set_type(std::int32_t noise, gm_enums::ProcGenNoise type);
std::int32_t procgen_noise_set_frequency(std::int32_t noise, double frequency);
std::int32_t procgen_noise_set_rotation(std::int32_t noise, gm_enums::ProcGenRotation rotation);
std::int32_t procgen_noise_set_fractal(std::int32_t noise, gm_enums::ProcGenFractal type, std::int32_t octaves, double lacunarity, double gain, double weighted_strength, double ping_pong);
std::int32_t procgen_noise_set_cellular(std::int32_t noise, gm_enums::ProcGenCellDistance distance, gm_enums::ProcGenCellReturn result, double jitter);
std::int32_t procgen_noise_set_warp(std::int32_t noise, gm_enums::ProcGenWarp type, double amplitude, double frequency);
std::int32_t procgen_noise_set_warp_fractal(std::int32_t noise, gm_enums::ProcGenWarpFractal type, std::int32_t octaves, double lacunarity, double gain);
double procgen_noise_get2(std::int32_t noise, double x, double y);
double procgen_noise_get3(std::int32_t noise, double x, double y, double z);
gm_structs::ProcGenPoint procgen_noise_warp2(std::int32_t noise, double x, double y);
gm_structs::ProcGenPoint procgen_noise_warp3(std::int32_t noise, double x, double y, double z);
std::int32_t procgen_noise_fill2(std::int32_t noise, gm::wire::GMBuffer out, std::int32_t offset, gm_enums::ProcGenFormat format, double x, double y, double step_x, double step_y, std::int32_t width, std::int32_t height);
std::int32_t procgen_noise_fill3(std::int32_t noise, gm::wire::GMBuffer out, std::int32_t offset, gm_enums::ProcGenFormat format, double x, double y, double z, double step_x, double step_y, double step_z, std::int32_t width, std::int32_t height, std::int32_t depth);
std::int32_t procgen_colour_ramp(gm::wire::GMBuffer values, std::int32_t values_offset, std::int32_t count, gm::wire::GMBuffer stops, std::int32_t stops_offset, std::int32_t stop_count, bool smooth, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t procgen_wfc_create_overlapping(gm::wire::GMBuffer sample, std::int32_t sample_offset, std::int32_t sample_width, std::int32_t sample_height, std::int32_t width, std::int32_t height, double seed, const std::optional<gm_structs::ProcGenWfcOptions>& options);
std::int32_t procgen_tileset_create();
std::int32_t procgen_tileset_destroy(std::int32_t tileset);
std::int32_t procgen_tileset_add(std::int32_t tileset, std::string_view up, std::string_view right, std::string_view down, std::string_view left, double weight, std::int32_t rotations, bool mirror);
std::int32_t procgen_tileset_allow(std::int32_t tileset, std::int32_t a, std::int32_t b, std::int32_t direction);
std::int32_t procgen_tileset_forbid(std::int32_t tileset, std::int32_t a, std::int32_t b, std::int32_t direction);
std::int32_t procgen_tileset_forbid_tiles(std::int32_t tileset, std::int32_t a, std::int32_t b);
std::int32_t procgen_tileset_variant_count(std::int32_t tileset);
gm_structs::ProcGenTileVariant procgen_tileset_variant(std::int32_t tileset, std::int32_t variant);
std::int32_t procgen_tileset_first_variant(std::int32_t tileset, std::int32_t tile);
std::int32_t procgen_wfc_create_tiled(std::int32_t tileset, std::int32_t width, std::int32_t height, bool wrap, double seed);
std::int32_t procgen_wfc_destroy(std::int32_t wfc);
std::int32_t procgen_wfc_set_cell(std::int32_t wfc, std::int32_t x, std::int32_t y, double value);
std::int32_t procgen_wfc_ban_cell(std::int32_t wfc, std::int32_t x, std::int32_t y, double value);
std::int32_t procgen_wfc_set_tile(std::int32_t wfc, std::int32_t x, std::int32_t y, std::int32_t tile);
std::int32_t procgen_wfc_ban_tile(std::int32_t wfc, std::int32_t x, std::int32_t y, std::int32_t tile);
std::int32_t procgen_wfc_set_border(std::int32_t wfc, std::int32_t sides, std::string_view label);
std::int32_t procgen_wfc_set_pick(std::int32_t wfc, gm_enums::ProcGenWfcPick pick);
std::int32_t procgen_wfc_set_backtracks(std::int32_t wfc, std::int32_t count);
std::int32_t procgen_wfc_step(std::int32_t wfc, std::int32_t count);
std::int32_t procgen_wfc_run(std::int32_t wfc, std::int32_t attempts);
std::int32_t procgen_wfc_reset(std::int32_t wfc, double seed);
gm_structs::ProcGenWfcInfo procgen_wfc_info(std::int32_t wfc);
std::int32_t procgen_wfc_read(std::int32_t wfc, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_wfc_read_options(std::int32_t wfc, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_wfc_read_blend(std::int32_t wfc, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_poisson(gm::wire::GMBuffer out, std::int32_t offset, double x, double y, double width, double height, double radius, double seed, std::int32_t attempts, bool wrap);
std::int32_t procgen_poisson_noise(gm::wire::GMBuffer out, std::int32_t offset, double x, double y, double width, double height, double radius_min, double radius_max, std::int32_t noise, double seed, std::int32_t attempts);
std::int32_t procgen_poisson_capacity(double width, double height, double radius);
std::int32_t procgen_points_relax(gm::wire::GMBuffer points, std::int32_t offset, std::int32_t count, double x, double y, double width, double height, std::int32_t iterations);
std::int32_t procgen_delaunay_create(gm::wire::GMBuffer points, std::int32_t offset, std::int32_t count);
std::int32_t procgen_delaunay_destroy(std::int32_t delaunay);
gm_structs::ProcGenDelaunayInfo procgen_delaunay_info(std::int32_t delaunay);
std::int32_t procgen_delaunay_read_triangles(std::int32_t delaunay, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_delaunay_read_edges(std::int32_t delaunay, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_delaunay_read_hull(std::int32_t delaunay, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_delaunay_read_neighbours(std::int32_t delaunay, std::int32_t point, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_delaunay_nearest(std::int32_t delaunay, double x, double y);
std::int32_t procgen_delaunay_voronoi(std::int32_t delaunay, double x, double y, double width, double height);
std::int32_t procgen_shape_create();
std::int32_t procgen_shape_destroy(std::int32_t shape);
std::int32_t procgen_shape_add_path(std::int32_t shape, gm::wire::GMBuffer points, std::int32_t offset, std::int32_t count);
std::int32_t procgen_shape_clear(std::int32_t shape);
std::int32_t procgen_shape_boolean(std::int32_t a, std::int32_t b, gm_enums::ProcGenBoolean operation, gm_enums::ProcGenFill fill);
std::int32_t procgen_shape_offset(std::int32_t shape, double delta, gm_enums::ProcGenJoin join, gm_enums::ProcGenEnd end, double miter_limit, double arc_tolerance);
std::int32_t procgen_shape_simplify(std::int32_t shape, double epsilon);
std::int32_t procgen_shape_from_grid(gm::wire::GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t value, double cell_size);
std::int32_t procgen_shape_path_count(std::int32_t shape);
std::int32_t procgen_shape_path_size(std::int32_t shape, std::int32_t path);
std::int32_t procgen_shape_read_path(std::int32_t shape, std::int32_t path, gm::wire::GMBuffer out, std::int32_t offset);
double procgen_shape_path_area(std::int32_t shape, std::int32_t path);
double procgen_shape_area(std::int32_t shape);
gm_structs::ProcGenBounds procgen_shape_bounds(std::int32_t shape);
bool procgen_shape_contains(std::int32_t shape, double x, double y);
std::int32_t procgen_shape_triangle_count(std::int32_t shape, bool refine);
std::int32_t procgen_shape_read_triangles(std::int32_t shape, bool refine, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_cave(gm::wire::GMBuffer out, std::int32_t offset, std::int32_t width, std::int32_t height, double seed, const std::optional<gm_structs::ProcGenCaveOptions>& options);
std::int32_t procgen_maze(gm::wire::GMBuffer out, std::int32_t offset, std::int32_t width, std::int32_t height, double seed, double braid);
std::int32_t procgen_dungeon_create(std::int32_t width, std::int32_t height, double seed, const std::optional<gm_structs::ProcGenDungeonOptions>& options);
std::int32_t procgen_dungeon_destroy(std::int32_t dungeon);
gm_structs::ProcGenDungeonInfo procgen_dungeon_info(std::int32_t dungeon);
gm_structs::ProcGenRoom procgen_dungeon_room(std::int32_t dungeon, std::int32_t room);
std::int32_t procgen_dungeon_read_links(std::int32_t dungeon, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_dungeon_read(std::int32_t dungeon, gm::wire::GMBuffer out, std::int32_t offset);
std::int32_t procgen_grid_distances(gm::wire::GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t x, std::int32_t y, bool diagonal, gm::wire::GMBuffer out, std::int32_t out_offset);
std::int32_t procgen_grid_autotile(gm::wire::GMBuffer grid, std::int32_t offset, std::int32_t width, std::int32_t height, std::int32_t value, gm_enums::ProcGenAutotile mode, bool outside, gm::wire::GMBuffer out, std::int32_t out_offset);
