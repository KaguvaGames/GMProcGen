// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMProcGenInternal_native.h"
#include "GMProcGenInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMProcGen_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__procgen_get_version()
{
    static std::string __result;
    __result = procgen_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__procgen_last_error()
{
    static std::string __result;
    __result = procgen_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__procgen_last_error_code()
{
    auto&& __result = procgen_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_handle_count()
{
    auto&& __result = procgen_handle_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_is_valid(double handle)
{
    auto&& __result = procgen_is_valid(static_cast<std::int32_t>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_destroy_all()
{
    procgen_destroy_all();
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_checksum(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Buffer
    gm::wire::GMBuffer data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_checksum(data, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_seed_from_string(char* text)
{
    auto&& __result = procgen_seed_from_string(text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_hash(double seed, double x, double y, double z)
{
    auto&& __result = procgen_hash(static_cast<double>(seed), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_format_size(double format)
{
    auto&& __result = procgen_format_size(static_cast<std::int32_t>(format));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_rng_create(double seed, double stream)
{
    auto&& __result = procgen_rng_create(static_cast<double>(seed), static_cast<std::int32_t>(stream));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_rng_destroy(double rng)
{
    auto&& __result = procgen_rng_destroy(static_cast<std::int32_t>(rng));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_rng_real(double rng)
{
    auto&& __result = procgen_rng_real(static_cast<std::int32_t>(rng));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_rng_range(double rng, double low, double high)
{
    auto&& __result = procgen_rng_range(static_cast<std::int32_t>(rng), static_cast<double>(low), static_cast<double>(high));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_rng_irange(double rng, double low, double high)
{
    auto&& __result = procgen_rng_irange(static_cast<std::int32_t>(rng), static_cast<double>(low), static_cast<double>(high));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__procgen_rng_get_state(double rng)
{
    static std::string __result;
    __result = procgen_rng_get_state(static_cast<std::int32_t>(rng));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__procgen_rng_set_state(double rng, char* state)
{
    auto&& __result = procgen_rng_set_state(static_cast<std::int32_t>(rng), state);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_create(double seed)
{
    auto&& __result = procgen_noise_create(static_cast<double>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_destroy(double noise)
{
    auto&& __result = procgen_noise_destroy(static_cast<std::int32_t>(noise));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_seed(double noise, double seed)
{
    auto&& __result = procgen_noise_set_seed(static_cast<std::int32_t>(noise), static_cast<double>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_type(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: enum ProcGenNoise
    gm_enums::ProcGenNoise type = gm::wire::codec::readValue<gm_enums::ProcGenNoise>(__br);

    auto&& __result = procgen_noise_set_type(noise, type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_frequency(double noise, double frequency)
{
    auto&& __result = procgen_noise_set_frequency(static_cast<std::int32_t>(noise), static_cast<double>(frequency));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_rotation(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: rotation, type: enum ProcGenRotation
    gm_enums::ProcGenRotation rotation = gm::wire::codec::readValue<gm_enums::ProcGenRotation>(__br);

    auto&& __result = procgen_noise_set_rotation(noise, rotation);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_fractal(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: enum ProcGenFractal
    gm_enums::ProcGenFractal type = gm::wire::codec::readValue<gm_enums::ProcGenFractal>(__br);

    // field: octaves, type: Int32
    std::int32_t octaves = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: lacunarity, type: Float64
    double lacunarity = gm::wire::codec::readValue<double>(__br);

    // field: gain, type: Float64
    double gain = gm::wire::codec::readValue<double>(__br);

    // field: weighted_strength, type: Float64
    double weighted_strength = gm::wire::codec::readValue<double>(__br);

    // field: ping_pong, type: Float64
    double ping_pong = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_set_fractal(noise, type, octaves, lacunarity, gain, weighted_strength, ping_pong);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_cellular(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: distance, type: enum ProcGenCellDistance
    gm_enums::ProcGenCellDistance distance = gm::wire::codec::readValue<gm_enums::ProcGenCellDistance>(__br);

    // field: result, type: enum ProcGenCellReturn
    gm_enums::ProcGenCellReturn result = gm::wire::codec::readValue<gm_enums::ProcGenCellReturn>(__br);

    // field: jitter, type: Float64
    double jitter = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_set_cellular(noise, distance, result, jitter);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_warp(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: enum ProcGenWarp
    gm_enums::ProcGenWarp type = gm::wire::codec::readValue<gm_enums::ProcGenWarp>(__br);

    // field: amplitude, type: Float64
    double amplitude = gm::wire::codec::readValue<double>(__br);

    // field: frequency, type: Float64
    double frequency = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_set_warp(noise, type, amplitude, frequency);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_set_warp_fractal(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: enum ProcGenWarpFractal
    gm_enums::ProcGenWarpFractal type = gm::wire::codec::readValue<gm_enums::ProcGenWarpFractal>(__br);

    // field: octaves, type: Int32
    std::int32_t octaves = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: lacunarity, type: Float64
    double lacunarity = gm::wire::codec::readValue<double>(__br);

    // field: gain, type: Float64
    double gain = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_set_warp_fractal(noise, type, octaves, lacunarity, gain);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_get2(double noise, double x, double y)
{
    auto&& __result = procgen_noise_get2(static_cast<std::int32_t>(noise), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_get3(double noise, double x, double y, double z)
{
    auto&& __result = procgen_noise_get3(static_cast<std::int32_t>(noise), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_warp2(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_warp2(noise, x, y);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_noise_warp3(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_noise_warp3(noise, x, y, z);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenPoint
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_noise_fill2(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: enum ProcGenFormat
    gm_enums::ProcGenFormat format = gm::wire::codec::readValue<gm_enums::ProcGenFormat>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: step_x, type: Float64
    double step_x = gm::wire::codec::readValue<double>(__br);

    // field: step_y, type: Float64
    double step_y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_noise_fill2(noise, out, offset, format, x, y, step_x, step_y, width, height);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_noise_fill3(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: format, type: enum ProcGenFormat
    gm_enums::ProcGenFormat format = gm::wire::codec::readValue<gm_enums::ProcGenFormat>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: step_x, type: Float64
    double step_x = gm::wire::codec::readValue<double>(__br);

    // field: step_y, type: Float64
    double step_y = gm::wire::codec::readValue<double>(__br);

    // field: step_z, type: Float64
    double step_z = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: depth, type: Int32
    std::int32_t depth = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_noise_fill3(noise, out, offset, format, x, y, z, step_x, step_y, step_z, width, height, depth);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_colour_ramp(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: values, type: Buffer
    gm::wire::GMBuffer values = __buffer_queue.front();
    __buffer_queue.pop();

    // field: values_offset, type: Int32
    std::int32_t values_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stops, type: Buffer
    gm::wire::GMBuffer stops = __buffer_queue.front();
    __buffer_queue.pop();

    // field: stops_offset, type: Int32
    std::int32_t stops_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: stop_count, type: Int32
    std::int32_t stop_count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: smooth, type: Bool
    bool smooth = gm::wire::codec::readValue<bool>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_colour_ramp(values, values_offset, count, stops, stops_offset, stop_count, smooth, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_create_overlapping(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: sample, type: Buffer
    gm::wire::GMBuffer sample = __buffer_queue.front();
    __buffer_queue.pop();

    // field: sample_offset, type: Int32
    std::int32_t sample_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_width, type: Int32
    std::int32_t sample_width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: sample_height, type: Int32
    std::int32_t sample_height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: options, type: optional<struct ProcGenWfcOptions>
    std::optional<gm_structs::ProcGenWfcOptions> options = gm::wire::codec::readOptional<gm_structs::ProcGenWfcOptions>(__br);

    auto&& __result = procgen_wfc_create_overlapping(sample, sample_offset, sample_width, sample_height, width, height, seed, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_create()
{
    auto&& __result = procgen_tileset_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_destroy(double tileset)
{
    auto&& __result = procgen_tileset_destroy(static_cast<std::int32_t>(tileset));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: tileset, type: Int32
    std::int32_t tileset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: up, type: String
    std::string_view up = gm::wire::codec::readValue<std::string_view>(__br);

    // field: right, type: String
    std::string_view right = gm::wire::codec::readValue<std::string_view>(__br);

    // field: down, type: String
    std::string_view down = gm::wire::codec::readValue<std::string_view>(__br);

    // field: left, type: String
    std::string_view left = gm::wire::codec::readValue<std::string_view>(__br);

    // field: weight, type: Float64
    double weight = gm::wire::codec::readValue<double>(__br);

    // field: rotations, type: Int32
    std::int32_t rotations = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mirror, type: Bool
    bool mirror = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = procgen_tileset_add(tileset, up, right, down, left, weight, rotations, mirror);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_allow(double tileset, double a, double b, double direction)
{
    auto&& __result = procgen_tileset_allow(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(a), static_cast<std::int32_t>(b), static_cast<std::int32_t>(direction));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_forbid(double tileset, double a, double b, double direction)
{
    auto&& __result = procgen_tileset_forbid(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(a), static_cast<std::int32_t>(b), static_cast<std::int32_t>(direction));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_forbid_tiles(double tileset, double a, double b)
{
    auto&& __result = procgen_tileset_forbid_tiles(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(a), static_cast<std::int32_t>(b));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_variant_count(double tileset)
{
    auto&& __result = procgen_tileset_variant_count(static_cast<std::int32_t>(tileset));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_variant(double tileset, double variant, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_tileset_variant(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(variant));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenTileVariant
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_tileset_first_variant(double tileset, double tile)
{
    auto&& __result = procgen_tileset_first_variant(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(tile));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_create_tiled(double tileset, double width, double height, double wrap, double seed)
{
    auto&& __result = procgen_wfc_create_tiled(static_cast<std::int32_t>(tileset), static_cast<std::int32_t>(width), static_cast<std::int32_t>(height), static_cast<bool>(wrap), static_cast<double>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_destroy(double wfc)
{
    auto&& __result = procgen_wfc_destroy(static_cast<std::int32_t>(wfc));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_set_cell(double wfc, double x, double y, double value)
{
    auto&& __result = procgen_wfc_set_cell(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(x), static_cast<std::int32_t>(y), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_ban_cell(double wfc, double x, double y, double value)
{
    auto&& __result = procgen_wfc_ban_cell(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(x), static_cast<std::int32_t>(y), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_set_tile(double wfc, double x, double y, double tile)
{
    auto&& __result = procgen_wfc_set_tile(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(x), static_cast<std::int32_t>(y), static_cast<std::int32_t>(tile));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_ban_tile(double wfc, double x, double y, double tile)
{
    auto&& __result = procgen_wfc_ban_tile(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(x), static_cast<std::int32_t>(y), static_cast<std::int32_t>(tile));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_set_border(double wfc, double sides, char* label)
{
    auto&& __result = procgen_wfc_set_border(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(sides), label);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_set_pick(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: wfc, type: Int32
    std::int32_t wfc = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: pick, type: enum ProcGenWfcPick
    gm_enums::ProcGenWfcPick pick = gm::wire::codec::readValue<gm_enums::ProcGenWfcPick>(__br);

    auto&& __result = procgen_wfc_set_pick(wfc, pick);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_set_backtracks(double wfc, double count)
{
    auto&& __result = procgen_wfc_set_backtracks(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_step(double wfc, double count)
{
    auto&& __result = procgen_wfc_step(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(count));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_run(double wfc, double attempts)
{
    auto&& __result = procgen_wfc_run(static_cast<std::int32_t>(wfc), static_cast<std::int32_t>(attempts));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_reset(double wfc, double seed)
{
    auto&& __result = procgen_wfc_reset(static_cast<std::int32_t>(wfc), static_cast<double>(seed));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_info(double wfc, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_wfc_info(static_cast<std::int32_t>(wfc));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenWfcInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: wfc, type: Int32
    std::int32_t wfc = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_wfc_read(wfc, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_read_options(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: wfc, type: Int32
    std::int32_t wfc = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_wfc_read_options(wfc, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_wfc_read_blend(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: wfc, type: Int32
    std::int32_t wfc = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_wfc_read_blend(wfc, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_poisson(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: radius, type: Float64
    double radius = gm::wire::codec::readValue<double>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: attempts, type: Int32
    std::int32_t attempts = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: wrap, type: Bool
    bool wrap = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = procgen_poisson(out, offset, x, y, width, height, radius, seed, attempts, wrap);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_poisson_noise(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: radius_min, type: Float64
    double radius_min = gm::wire::codec::readValue<double>(__br);

    // field: radius_max, type: Float64
    double radius_max = gm::wire::codec::readValue<double>(__br);

    // field: noise, type: Int32
    std::int32_t noise = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: attempts, type: Int32
    std::int32_t attempts = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_poisson_noise(out, offset, x, y, width, height, radius_min, radius_max, noise, seed, attempts);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_poisson_capacity(double width, double height, double radius)
{
    auto&& __result = procgen_poisson_capacity(static_cast<double>(width), static_cast<double>(height), static_cast<double>(radius));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_points_relax(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: points, type: Buffer
    gm::wire::GMBuffer points = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: iterations, type: Int32
    std::int32_t iterations = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_points_relax(points, offset, count, x, y, width, height, iterations);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: points, type: Buffer
    gm::wire::GMBuffer points = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_delaunay_create(points, offset, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_destroy(double delaunay)
{
    auto&& __result = procgen_delaunay_destroy(static_cast<std::int32_t>(delaunay));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_info(double delaunay, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_delaunay_info(static_cast<std::int32_t>(delaunay));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenDelaunayInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_read_triangles(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: delaunay, type: Int32
    std::int32_t delaunay = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_delaunay_read_triangles(delaunay, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_read_edges(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: delaunay, type: Int32
    std::int32_t delaunay = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_delaunay_read_edges(delaunay, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_read_hull(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: delaunay, type: Int32
    std::int32_t delaunay = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_delaunay_read_hull(delaunay, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_read_neighbours(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: delaunay, type: Int32
    std::int32_t delaunay = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: point, type: Int32
    std::int32_t point = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_delaunay_read_neighbours(delaunay, point, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_nearest(double delaunay, double x, double y)
{
    auto&& __result = procgen_delaunay_nearest(static_cast<std::int32_t>(delaunay), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_delaunay_voronoi(double delaunay, double x, double y, double width, double height)
{
    auto&& __result = procgen_delaunay_voronoi(static_cast<std::int32_t>(delaunay), static_cast<double>(x), static_cast<double>(y), static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_create()
{
    auto&& __result = procgen_shape_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_destroy(double shape)
{
    auto&& __result = procgen_shape_destroy(static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_add_path(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Buffer
    gm::wire::GMBuffer points = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: count, type: Int32
    std::int32_t count = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_shape_add_path(shape, points, offset, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_clear(double shape)
{
    auto&& __result = procgen_shape_clear(static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_boolean(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: a, type: Int32
    std::int32_t a = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: b, type: Int32
    std::int32_t b = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: operation, type: enum ProcGenBoolean
    gm_enums::ProcGenBoolean operation = gm::wire::codec::readValue<gm_enums::ProcGenBoolean>(__br);

    // field: fill, type: enum ProcGenFill
    gm_enums::ProcGenFill fill = gm::wire::codec::readValue<gm_enums::ProcGenFill>(__br);

    auto&& __result = procgen_shape_boolean(a, b, operation, fill);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_offset(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: delta, type: Float64
    double delta = gm::wire::codec::readValue<double>(__br);

    // field: join, type: enum ProcGenJoin
    gm_enums::ProcGenJoin join = gm::wire::codec::readValue<gm_enums::ProcGenJoin>(__br);

    // field: end, type: enum ProcGenEnd
    gm_enums::ProcGenEnd end = gm::wire::codec::readValue<gm_enums::ProcGenEnd>(__br);

    // field: miter_limit, type: Float64
    double miter_limit = gm::wire::codec::readValue<double>(__br);

    // field: arc_tolerance, type: Float64
    double arc_tolerance = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_shape_offset(shape, delta, join, end, miter_limit, arc_tolerance);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_simplify(double shape, double epsilon)
{
    auto&& __result = procgen_shape_simplify(static_cast<std::int32_t>(shape), static_cast<double>(epsilon));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_from_grid(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: grid, type: Buffer
    gm::wire::GMBuffer grid = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: value, type: Int32
    std::int32_t value = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cell_size, type: Float64
    double cell_size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_shape_from_grid(grid, offset, width, height, value, cell_size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_path_count(double shape)
{
    auto&& __result = procgen_shape_path_count(static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_path_size(double shape, double path)
{
    auto&& __result = procgen_shape_path_size(static_cast<std::int32_t>(shape), static_cast<std::int32_t>(path));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_read_path(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: path, type: Int32
    std::int32_t path = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_shape_read_path(shape, path, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_path_area(double shape, double path)
{
    auto&& __result = procgen_shape_path_area(static_cast<std::int32_t>(shape), static_cast<std::int32_t>(path));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_area(double shape)
{
    auto&& __result = procgen_shape_area(static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_bounds(double shape, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_shape_bounds(static_cast<std::int32_t>(shape));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenBounds
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_shape_contains(double shape, double x, double y)
{
    auto&& __result = procgen_shape_contains(static_cast<std::int32_t>(shape), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_triangle_count(double shape, double refine)
{
    auto&& __result = procgen_shape_triangle_count(static_cast<std::int32_t>(shape), static_cast<bool>(refine));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_shape_read_triangles(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: refine, type: Bool
    bool refine = gm::wire::codec::readValue<bool>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_shape_read_triangles(shape, refine, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_cave(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: options, type: optional<struct ProcGenCaveOptions>
    std::optional<gm_structs::ProcGenCaveOptions> options = gm::wire::codec::readOptional<gm_structs::ProcGenCaveOptions>(__br);

    auto&& __result = procgen_cave(out, offset, width, height, seed, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_maze(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: braid, type: Float64
    double braid = gm::wire::codec::readValue<double>(__br);

    auto&& __result = procgen_maze(out, offset, width, height, seed, braid);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: seed, type: Float64
    double seed = gm::wire::codec::readValue<double>(__br);

    // field: options, type: optional<struct ProcGenDungeonOptions>
    std::optional<gm_structs::ProcGenDungeonOptions> options = gm::wire::codec::readOptional<gm_structs::ProcGenDungeonOptions>(__br);

    auto&& __result = procgen_dungeon_create(width, height, seed, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_destroy(double dungeon)
{
    auto&& __result = procgen_dungeon_destroy(static_cast<std::int32_t>(dungeon));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_info(double dungeon, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_dungeon_info(static_cast<std::int32_t>(dungeon));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenDungeonInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_room(double dungeon, double room, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = procgen_dungeon_room(static_cast<std::int32_t>(dungeon), static_cast<std::int32_t>(room));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct ProcGenRoom
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_read_links(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: dungeon, type: Int32
    std::int32_t dungeon = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_dungeon_read_links(dungeon, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_dungeon_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: dungeon, type: Int32
    std::int32_t dungeon = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_dungeon_read(dungeon, out, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_grid_distances(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: grid, type: Buffer
    gm::wire::GMBuffer grid = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: x, type: Int32
    std::int32_t x = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: y, type: Int32
    std::int32_t y = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: diagonal, type: Bool
    bool diagonal = gm::wire::codec::readValue<bool>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_grid_distances(grid, offset, width, height, x, y, diagonal, out, out_offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__procgen_grid_autotile(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: grid, type: Buffer
    gm::wire::GMBuffer grid = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: value, type: Int32
    std::int32_t value = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: mode, type: enum ProcGenAutotile
    gm_enums::ProcGenAutotile mode = gm::wire::codec::readValue<gm_enums::ProcGenAutotile>(__br);

    // field: outside, type: Bool
    bool outside = gm::wire::codec::readValue<bool>(__br);

    // field: out, type: Buffer
    gm::wire::GMBuffer out = __buffer_queue.front();
    __buffer_queue.pop();

    // field: out_offset, type: Int32
    std::int32_t out_offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = procgen_grid_autotile(grid, offset, width, height, value, mode, outside, out, out_offset);
    return static_cast<double>(__result);
}

