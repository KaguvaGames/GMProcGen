// GMProcGen demo: the self-test. pg_run_checks() returns an array of { name, pass, detail }:
//  - rules that must hold (points keep their distance, triangles fill a shape, every cave can be walked...),
//  - errors (wrong handles, buffers that are too small, impossible constraints),
//  - checksums of generated data against scr_pg_expected, stored once on Windows: every platform must give the same.

/// The triangles' area (6 floats each)
function pg_triangles_area(_data, _count)
{
    var _sum = 0;
    for (var _i = 0; _i < _count; _i++)
    {
        var _a = _i * 24;
        var _x0 = buffer_peek(_data, _a, buffer_f32), _y0 = buffer_peek(_data, _a + 4, buffer_f32);
        _sum += ((buffer_peek(_data, _a + 8, buffer_f32) - _x0) * (buffer_peek(_data, _a + 20, buffer_f32) - _y0) - (buffer_peek(_data, _a + 12, buffer_f32) - _y0) * (buffer_peek(_data, _a + 16, buffer_f32) - _x0)) / 2;
    }
    return _sum;
}

/// The check helpers: every one adds to .list
function pg_checker() constructor
{
    list = [];
    expected = pg_expected();

    static check = function(_name, _pass, _detail = "")
    {
        array_push(list, { name: _name, pass: bool(_pass), detail: _pass ? "" : string(_detail) });
    };
    static equal = function(_name, _got, _want)
    {
        check(_name, _got == _want, $"got {_got}, want {_want}");
    };
    /// A call that must fail with this error and say why
    static fails = function(_name, _got, _code)
    {
        var _message = procgen_last_error();
        check(_name, _got == _code && procgen_last_error_code() == _code && string_pos("procgen_", _message) == 1 && string_length(_message) > 15, $"got {_got}, code {procgen_last_error_code()}, '{_message}'");
    };
    /// A checksum against the stored one; logged as "SUM <name>|<value>" for tools/make_expected.py
    static bytes = function(_name, _data, _size)
    {
        var _crc = procgen_checksum(_data, 0, _size), _want = -1;
        for (var _i = 0; _i < array_length(expected); _i++) if (expected[_i][0] == _name) { _want = expected[_i][1]; break; }
        if (global.pg_autotest) global.pg_autotest_log("SUM " + _name + "|" + string_format(_crc, 1, 0));
        check("same bytes: " + _name, _crc == _want, $"got {string_format(_crc, 1, 0)}, stored {string_format(_want, 1, 0)}");
    };
}

function pg_run_checks()
{
    var _t = new pg_checker();
    var _handles = procgen_handle_count();
    pg_checks_general(_t);
    pg_checks_noise(_t);
    pg_checks_wfc(_t);
    pg_checks_points(_t);
    pg_checks_shapes(_t);
    pg_checks_grids(_t);
    pg_checks_helpers(_t);
    _t.equal("no handle left open", procgen_handle_count(), _handles);
    return _t.list;
}

// ---------------------------------------------------------------------------------------------------------------------

function pg_checks_general(_t)
{
    _t.check("version", string_pos("GMProcGen 1.", procgen_get_version()) == 1, procgen_get_version());
    var _text = procgen_buffer_create(16);
    buffer_write(_text, buffer_text, "123456789");
    _t.equal("checksum: CRC-32 of 123456789", procgen_checksum(_text, 0, 9), 3421780262);
    _t.fails("checksum: outside the buffer", procgen_checksum(_text, 10, 9), ProcGenError.BufferTooSmall);
    _t.fails("checksum: a negative offset", procgen_checksum(_text, -1, 4), ProcGenError.InvalidArgument);
    buffer_delete(_text);
    _t.equal("seed from a text", procgen_seed_from_string("my world"), procgen_seed_from_string("my world"));
    _t.check("seeds of two texts differ", procgen_seed_from_string("my world") != procgen_seed_from_string("my World"));
    _t.equal("seed from accents (UTF-8)", procgen_seed_from_string("mundo ñ"), 1311936158);
    var _h1 = procgen_hash(5, 10, -20, 3);
    _t.check("hash: 0 to 1, and always the same", _h1 >= 0 && _h1 < 1 && _h1 == procgen_hash(5, 10, -20, 3) && _h1 != procgen_hash(5, 10, -20, 4));
    _t.equal("format size", procgen_format_size(ProcGenFormat.U16), 2);
    _t.fails("format size: unknown format", procgen_format_size(9), ProcGenError.InvalidArgument);

    var _rng = procgen_rng_create(42, 0);
    _t.check("rng: a handle", _rng > 0 && procgen_is_valid(_rng));
    var _numbers = procgen_buffer_create(2400), _in = true;
    for (var _i = 0; _i < 100; _i++)
    {
        var _a = procgen_rng_real(_rng), _b = procgen_rng_range(_rng, -5, 5), _c = procgen_rng_irange(_rng, 1, 6);
        _in = _in && _a >= 0 && _a < 1 && _b >= -5 && _b < 5 && _c >= 1 && _c <= 6 && _c == floor(_c);
        buffer_write(_numbers, buffer_f64, _a);
        buffer_write(_numbers, buffer_f64, _b);
        buffer_write(_numbers, buffer_f64, _c);
    }
    _t.check("rng: numbers stay in their range", _in);
    _t.bytes("rng 42", _numbers, 2400);
    buffer_delete(_numbers);
    var _state = procgen_rng_get_state(_rng), _next = procgen_rng_real(_rng);
    _t.equal("rng: state is 32 characters", string_length(_state), 32);
    _t.equal("rng: set state", procgen_rng_set_state(_rng, _state), ProcGenError.Ok);
    _t.equal("rng: goes on from a saved state", procgen_rng_real(_rng), _next);
    _t.fails("rng: a state that is not one", procgen_rng_set_state(_rng, "hello"), ProcGenError.InvalidArgument);
    _t.fails("a handle of another kind is refused", procgen_noise_get2(_rng, 0, 0), ProcGenError.InvalidHandle);
    var _rng2 = procgen_rng_create(42, 1);
    _t.check("rng: another stream", procgen_rng_real(_rng2) != _next);
    _t.equal("rng: destroy", procgen_rng_destroy(_rng2), ProcGenError.Ok);
    _t.fails("rng: destroyed twice", procgen_rng_destroy(_rng2), ProcGenError.InvalidHandle);
    _t.check("rng: no longer valid", !procgen_is_valid(_rng2));
    var _big = procgen_rng_create(-1, 0), _big2 = procgen_rng_create(4294967295, 0);
    _t.equal("seeds: -1 and 4294967295 are the same 32 bits", procgen_rng_real(_big), procgen_rng_real(_big2));
    procgen_rng_destroy(_big);
    procgen_rng_destroy(_big2);
    procgen_rng_destroy(_rng);
}

// ---------------------------------------------------------------------------------------------------------------------

function pg_checks_noise(_t)
{
    var _noise = procgen_noise_create(1337), _w = 96, _h = 64, _bytes = _w * _h * 4;
    var _f = procgen_buffer_create(_bytes * 4);
    var _kinds = ["OpenSimplex2", "OpenSimplex2S", "Cellular", "Perlin", "ValueCubic", "Value"];
    procgen_noise_set_frequency(_noise, 0.03);
    for (var _k = 0; _k < 6; _k++)
    {
        procgen_noise_set_type(_noise, _k);
        for (var _fr = 0; _fr < 4; _fr++)
        {
            procgen_noise_set_fractal(_noise, _fr, 4, 2, 0.5, 0.2, 2);
            procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32, -50, 20, 1, 1, _w, _h);
            _t.bytes($"noise 2D {_kinds[_k]} fractal {_fr}", _f, _bytes);
        }
        procgen_noise_fill3(_noise, _f, 0, ProcGenFormat.F32, 3, 4, 5, 0.9, 1.1, 2, 32, 32, 6);
        _t.bytes($"noise 3D {_kinds[_k]}", _f, _bytes);
    }
    procgen_noise_set_type(_noise, ProcGenNoise.Cellular);
    procgen_noise_set_fractal(_noise, ProcGenFractal.None, 1, 2, 0.5, 0, 2);
    for (var _k = 0; _k < 7; _k++)
    {
        procgen_noise_set_cellular(_noise, _k mod 4, _k, 0.8);
        procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32, 0, 0, 1, 1, _w, _h);
        _t.bytes($"noise cellular returns {_k}", _f, _bytes);
    }
    procgen_noise_set_type(_noise, ProcGenNoise.OpenSimplex2);
    for (var _k = 1; _k < 4; _k++)
    {
        procgen_noise_set_warp(_noise, _k, 25, 0.02);
        procgen_noise_set_warp_fractal(_noise, _k - 1, 3, 2, 0.5);
        procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32, 0, 0, 1, 1, _w, _h);
        _t.bytes($"noise warp {_k}", _f, _bytes);
    }
    var _p2 = procgen_noise_warp2(_noise, 10, 20), _p3 = procgen_noise_warp3(_noise, 10, 20, 30);
    _t.check("noise warp2 moves a point a little", (_p2.x != 10 || _p2.y != 20) && point_distance(_p2.x, _p2.y, 10, 20) < 80, _p2);
    _t.check("noise warp3 moves a point a little", _p3.z != 30 && abs(_p3.z - 30) < 80, _p3);
    procgen_noise_set_warp(_noise, ProcGenWarp.None, 0, 0.01);
    _p2 = procgen_noise_warp2(_noise, 10, 20);
    _t.check("noise warp2 without warp", _p2.x == 10 && _p2.y == 20, _p2);

    // one read equals the same cell of a fill; the other formats follow from it
    procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32, 7, 9, 0.5, 0.5, _w, _h);
    var _v = buffer_peek(_f, (5 * _w + 11) * 4, buffer_f32);
    _t.equal("noise get2 equals fill2", procgen_noise_get2(_noise, 7 + 11 * 0.5, 9 + 5 * 0.5), _v);
    _t.check("noise get3", abs(procgen_noise_get3(_noise, 10, 20, 30)) <= 1 && procgen_last_error_code() == ProcGenError.Ok);
    procgen_noise_fill2(_noise, _f, _bytes + 3, ProcGenFormat.U8, 7, 9, 0.5, 0.5, _w, _h);
    _t.check("noise as bytes, at an odd offset", abs(buffer_peek(_f, _bytes + 3 + 5 * _w + 11, buffer_u8) - (_v * 0.5 + 0.5) * 255) <= 1);
    _t.equal("a fill leaves the bytes before its offset alone", buffer_peek(_f, (5 * _w + 11) * 4, buffer_f32), _v);
    procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.U16, 7, 9, 0.5, 0.5, _w, _h);
    _t.check("noise as 16-bit numbers", abs(buffer_peek(_f, (5 * _w + 11) * 2, buffer_u16) - (_v * 0.5 + 0.5) * 65535) <= 1);
    _t.equal("noise as grey pixels: bytes written", procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.Rgba8, 7, 9, 0.5, 0.5, _w, _h), _bytes);
    _t.equal("noise as grey pixels: opaque", buffer_peek(_f, 3, buffer_u8), 255);
    procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32Unit, 7, 9, 0.5, 0.5, _w, _h);
    _t.check("noise from 0 to 1", abs(buffer_peek(_f, (5 * _w + 11) * 4, buffer_f32) - (_v * 0.5 + 0.5)) < 0.0001);
    _t.fails("noise: the buffer is too small", procgen_noise_fill2(_noise, _f, 8, ProcGenFormat.F32, 0, 0, 1, 1, _w * 2, _h * 2), ProcGenError.BufferTooSmall);
    _t.fails("noise: size 0", procgen_noise_fill2(_noise, _f, 0, ProcGenFormat.F32, 0, 0, 1, 1, 0, 5), ProcGenError.InvalidArgument);
    _t.fails("noise: unknown type", procgen_noise_set_type(_noise, 17), ProcGenError.InvalidArgument);
    _t.fails("noise: too many octaves", procgen_noise_set_fractal(_noise, 1, 99, 2, 0.5, 0, 2), ProcGenError.InvalidArgument);

    var _stops = [[-1, c_red], [0, c_lime], [1, c_blue, 0.5]], _ramp = procgen_ramp_create(_stops);
    var _vals = procgen_buffer_create(16);
    buffer_write(_vals, buffer_f32, -2);
    buffer_write(_vals, buffer_f32, -0.5);
    buffer_write(_vals, buffer_f32, 0);
    buffer_write(_vals, buffer_f32, 5);
    _t.equal("colour ramp: bytes written", procgen_colour_ramp(_vals, 0, 4, _ramp, 0, 3, true, _f, 0), 16);
    _t.equal("colour ramp: below the first stop", buffer_peek(_f, 0, buffer_u32), 4278190335);
    _t.check("colour ramp: half way", abs(buffer_peek(_f, 4, buffer_u8) - 128) <= 1 && abs(buffer_peek(_f, 5, buffer_u8) - 128) <= 1);
    _t.equal("colour ramp: alpha after the last stop", buffer_peek(_f, 15, buffer_u8), 128);
    _t.equal("colour ramp: from a buffer into itself", procgen_colour_ramp(_vals, 0, 4, _ramp, 0, 3, true, _vals, 0), 16);
    _t.equal("colour ramp: ... the same colours", procgen_checksum(_vals, 0, 16), procgen_checksum(_f, 0, 16));
    buffer_delete(_ramp);
    buffer_delete(_vals);
    buffer_delete(_f);
    procgen_noise_destroy(_noise);
}

// ---------------------------------------------------------------------------------------------------------------------

/// The tile in cell (x, y) of a 16 cells wide result
function pg_tile_at(_set, _f, _x, _y)
{
    return procgen_tileset_variant(_set, buffer_peek(_f, (_y * 16 + _x) * 4, buffer_u32)).tile;
}

function pg_checks_wfc(_t)
{
    var _f = procgen_buffer_create(8192);
    var _rows = [
        "................", "....r...........", "...ryr......y...", "....r......yry..", "....g.......y...",
        "....g.......g...", "..r.g.......g...", ".ryrgg....ggg...", "..r..g....g.....", "..g..g....g.....",
        "..gggg....g.....", ".....g....g.....", "#####g####g#####", "################"];
    var _sample = procgen_buffer_create(16 * 14 * 4), _letters = ".rgy#", _opaque = 4278190080, _size = 24 * 20 * 4;
    for (var _y = 0; _y < 14; _y++)
        for (var _x = 0; _x < 16; _x++) buffer_write(_sample, buffer_u32, _opaque + 40 * string_pos(string_char_at(_rows[_y], _x + 1), _letters));
    var _options = new ProcGenWfcOptions();
    _options.n = 3;
    _options.symmetry = 2;
    _options.ground = true;
    var _wfc = procgen_wfc_create_overlapping(_sample, 0, 16, 14, 24, 20, 3, _options);
    _t.check("wfc overlapping: created", _wfc > 0, procgen_last_error());
    var _info = procgen_wfc_info(_wfc);
    _t.check("wfc: info", _info.status == ProcGenWfcStatus.Ready && _info.width == 24 && _info.height == 20 && _info.patterns > 10 && _info.wfc_seed == 3, _info);
    var _status = procgen_wfc_step(_wfc, 5);
    _info = procgen_wfc_info(_wfc);
    _t.check("wfc: five steps", _status == ProcGenWfcStatus.Running && _info.steps >= 5 && _info.open_cells < _info.cells && _info.open_cells > 0, _info);
    _t.fails("wfc: constraints after the first step", procgen_wfc_set_cell(_wfc, 0, 0, _opaque + 40), ProcGenError.WrongState);
    _t.equal("wfc: to the end", procgen_wfc_run(_wfc, 50), ProcGenWfcStatus.Done);
    procgen_wfc_read(_wfc, _f, 0);
    _t.bytes("wfc overlapping", _f, _size);
    var _whole = procgen_checksum(_f, 0, _size), _attempt = procgen_wfc_info(_wfc).attempt;
    procgen_wfc_read_blend(_wfc, _f, 0);
    _t.equal("wfc: the blend of a finished result is the result", procgen_checksum(_f, 0, _size), _whole);
    procgen_wfc_reset(_wfc, 3);
    var _count = 0;
    while (_count < 5000 && procgen_wfc_step(_wfc, 1) == ProcGenWfcStatus.Running) _count++;
    procgen_wfc_run(_wfc, 50);
    procgen_wfc_read(_wfc, _f, 0);
    _t.equal($"wfc: one step at a time gives the same ({_attempt})", procgen_checksum(_f, 0, _size), _whole);
    procgen_wfc_reset(_wfc, 4);
    _t.check("wfc: another seed after a reset", procgen_wfc_run(_wfc, 50) == ProcGenWfcStatus.Done && procgen_wfc_read(_wfc, _f, 0) == _size && procgen_checksum(_f, 0, _size) != _whole);
    procgen_wfc_reset(_wfc, 4);
    _t.equal("wfc: a flower in the middle", procgen_wfc_set_cell(_wfc, 12, 6, _opaque + 160), ProcGenError.Ok);
    procgen_wfc_run(_wfc, 50);
    procgen_wfc_read(_wfc, _f, 0);
    _t.equal("wfc: ... is there", buffer_peek(_f, (6 * 24 + 12) * 4, buffer_u32), _opaque + 160);
    _t.fails("wfc: a tile rule on an example", procgen_wfc_set_border(_wfc, ProcGenSide.All, "0"), ProcGenError.WrongState);
    procgen_wfc_destroy(_wfc);
    _wfc = procgen_wfc_create_overlapping(_sample, 0, 16, 14, 16, 16, 9, undefined);
    _t.check("wfc: options may be undefined", _wfc > 0 && procgen_wfc_info(_wfc).patterns > 10);
    procgen_wfc_destroy(_wfc);
    _options.wrap = false;
    _t.fails("wfc: a ground needs a map that wraps", procgen_wfc_create_overlapping(_sample, 0, 16, 14, 16, 16, 9, _options), ProcGenError.InvalidArgument);
    _options.wrap = undefined;
    _options.n = 40;
    _t.fails("wfc: a bad pattern size", procgen_wfc_create_overlapping(_sample, 0, 16, 14, 16, 16, 9, _options), ProcGenError.InvalidArgument);
    _t.fails("wfc: the sample is too small", procgen_wfc_create_overlapping(_sample, 0, 120, 100, 16, 16, 9, undefined), ProcGenError.BufferTooSmall);
    buffer_delete(_sample);

    var _set = procgen_tileset_create();
    _t.equal("tiles: numbers start at 0", procgen_tileset_add(_set, "0", "0", "0", "0", 4, 1, false), 0);
    procgen_tileset_add(_set, "1", "0", "1", "0", 2, 2, false);
    procgen_tileset_add(_set, "1", "1", "0", "0", 2, 4, false);
    _t.equal("tiles: ... and go up", procgen_tileset_add(_set, "ab", "0", "0", "0", 1, 1, true), 3);
    _t.equal("tiles: forms", procgen_tileset_variant_count(_set), 9);
    var _v = procgen_tileset_variant(_set, 4);
    _t.check("tiles: a corner turned once", _v.tile == 2 && _v.rotation == 1 && !_v.mirrored && _v.weight == 0.5 && _v.edge_up + _v.edge_right + _v.edge_down + _v.edge_left == "0110", _v);
    _v = procgen_tileset_variant(_set, 8);
    _t.check("tiles: a mirrored edge reads backwards", _v.mirrored && _v.edge_up == "ba", _v);
    _t.equal("tiles: first form", procgen_tileset_first_variant(_set, 2), 3);
    _t.equal("tiles: no such form", procgen_tileset_variant(_set, 99).tile, -1);
    _t.equal("tiles: ... is an error", procgen_last_error_code(), ProcGenError.OutOfRange);
    procgen_tileset_forbid_tiles(_set, 1, 1);
    _wfc = procgen_wfc_create_tiled(_set, 16, 12, false, 8);
    _t.equal("tiles: closed border", procgen_wfc_set_border(_wfc, ProcGenSide.All, "0"), ProcGenError.Ok);
    _t.fails("tiles: a pipe into the wall is refused", procgen_wfc_set_cell(_wfc, 0, 0, 3), ProcGenError.Contradiction);
    _t.equal("tiles: a corner in the middle", procgen_wfc_set_tile(_wfc, 8, 6, 2), ProcGenError.Ok);
    _t.equal("tiles: never a corner there", procgen_wfc_ban_tile(_wfc, 3, 3, 2), ProcGenError.Ok);
    _t.equal("tiles: never empty there", procgen_wfc_ban_cell(_wfc, 5, 5, 0), ProcGenError.Ok);
    _t.equal("tiles: pick rule", procgen_wfc_set_pick(_wfc, ProcGenWfcPick.FewestOptions), ProcGenError.Ok);
    _t.equal("tiles: to the end", procgen_wfc_run(_wfc, 50), ProcGenWfcStatus.Done);
    procgen_wfc_read(_wfc, _f, 0);
    _t.bytes("wfc tiled", _f, 16 * 12 * 4);
    _t.check("tiles: the constraints hold", pg_tile_at(_set, _f, 8, 6) == 2 && pg_tile_at(_set, _f, 3, 3) != 2 && pg_tile_at(_set, _f, 5, 5) != 0);
    procgen_wfc_read_options(_wfc, _f, 0);
    _t.equal("tiles: one option left per cell", buffer_peek(_f, 100, buffer_u32), 1);
    _t.fails("tiles: no blend of tiles", procgen_wfc_read_blend(_wfc, _f, 0), ProcGenError.WrongState);
    procgen_wfc_destroy(_wfc);
    procgen_tileset_destroy(_set);

    // two tiles that do not fit: only where a rule says so, and not once another takes it back
    _set = procgen_tileset_create();
    procgen_tileset_add(_set, "a", "a", "a", "a", 1, 1, false);
    procgen_tileset_add(_set, "b", "b", "b", "b", 1, 1, false);
    var _want = [ProcGenError.Contradiction, ProcGenError.Ok, ProcGenError.Contradiction], _names = ["labels differ", "allowed", "forbidden"];
    for (var _i = 0; _i < 3; _i++)
    {
        if (_i == 1) procgen_tileset_allow(_set, 0, 1, 0);
        if (_i == 2) procgen_tileset_forbid(_set, 0, 1, 0);
        _wfc = procgen_wfc_create_tiled(_set, 2, 1, false, 1);
        procgen_wfc_set_backtracks(_wfc, 10);
        procgen_wfc_set_cell(_wfc, 0, 0, 0);
        _t.equal($"tiles: b to the right of a, {_names[_i]}", procgen_wfc_set_cell(_wfc, 1, 0, 1), _want[_i]);
        procgen_wfc_destroy(_wfc);
    }
    procgen_tileset_destroy(_set);
    buffer_delete(_f);
}

// ---------------------------------------------------------------------------------------------------------------------

function pg_checks_points(_t)
{
    var _room = procgen_poisson_capacity(400, 300, 12), _pts = procgen_buffer_create(_room * 8), _f = procgen_buffer_create(8192);
    var _n = procgen_poisson(_pts, 0, 0, 0, 400, 300, 12, 77, 30, false);
    _t.check("poisson: number of points", _n > 400 && _n <= _room, _n);
    _t.bytes("poisson", _pts, _n * 8);
    var _least = 1000000;
    for (var _i = 0; _i < _n; _i++)
        for (var _j = _i + 1; _j < min(_n, _i + 60); _j++)
            _least = min(_least, point_distance(buffer_peek(_pts, _i * 8, buffer_f32), buffer_peek(_pts, _i * 8 + 4, buffer_f32), buffer_peek(_pts, _j * 8, buffer_f32), buffer_peek(_pts, _j * 8 + 4, buffer_f32)));
    _t.check("poisson: never too close", _least >= 11.9999, _least);
    var _tiny = procgen_buffer_create(80);
    _t.fails("poisson: the buffer is too small", procgen_poisson(_tiny, 0, 0, 0, 400, 300, 12, 77, 30, false), ProcGenError.BufferTooSmall);
    buffer_delete(_tiny);
    _t.fails("poisson: radius 0", procgen_poisson(_pts, 0, 0, 0, 400, 300, 0, 77, 30, false), ProcGenError.InvalidArgument);
    var _noise = procgen_noise_create(1337), _varied = procgen_buffer_create(_room * 8);
    var _m = procgen_poisson_noise(_varied, 0, 0, 0, 400, 300, 12, 40, _noise, 77, 30);
    _t.check("poisson: fewer points where a noise spreads them", _m > 50 && _m < _n, _m);
    _t.bytes("poisson by noise", _varied, _m * 8);
    buffer_delete(_varied);
    procgen_noise_destroy(_noise);

    var _del = procgen_delaunay_create(_pts, 0, _n), _info = procgen_delaunay_info(_del);
    _t.check("delaunay: Euler's rule", _info.points == _n && _n - _info.edges + _info.triangles == 1 && _info.hull >= 3, _info);
    var _tri = procgen_buffer_create(_info.triangles * 12);
    _t.equal("delaunay: triangles read", procgen_delaunay_read_triangles(_del, _tri, 0), _info.triangles);
    _t.bytes("delaunay triangles", _tri, _info.triangles * 12);
    buffer_delete(_tri);
    var _edges = procgen_buffer_create(_info.edges * 8);
    _t.equal("delaunay: edges read", procgen_delaunay_read_edges(_del, _edges, 0), _info.edges);
    _t.bytes("delaunay edges", _edges, _info.edges * 8);
    buffer_delete(_edges);
    _t.equal("delaunay: hull read", procgen_delaunay_read_hull(_del, _f, 0), _info.hull);
    _t.check("delaunay: neighbours", procgen_delaunay_read_neighbours(_del, 10, _f, 0) >= 2);
    var _near_ok = true, _rng = procgen_rng_create(6, 0);
    for (var _i = 0; _i < 50; _i++)
    {
        var _qx = procgen_rng_range(_rng, 0, 400), _qy = procgen_rng_range(_rng, 0, 300), _best = -1, _dist = 1000000;
        for (var _j = 0; _j < _n; _j++)
        {
            var _d = point_distance(_qx, _qy, buffer_peek(_pts, _j * 8, buffer_f32), buffer_peek(_pts, _j * 8 + 4, buffer_f32));
            if (_d < _dist) { _dist = _d; _best = _j; }
        }
        _near_ok = _near_ok && procgen_delaunay_nearest(_del, _qx, _qy) == _best;
    }
    procgen_rng_destroy(_rng);
    _t.check("delaunay: nearest point, against trying them all", _near_ok);

    var _vor = procgen_delaunay_voronoi(_del, 0, 0, 400, 300), _area = 0;
    _t.equal("voronoi: a cell per point", procgen_shape_path_count(_vor), _n);
    for (var _i = 0; _i < _n; _i++) _area += abs(procgen_shape_path_area(_vor, _i));
    _t.check("voronoi: the cells fill the rectangle", abs(_area - 120000) < 1, _area);
    var _size = procgen_shape_read_path(_vor, 20, _f, 0);
    _t.check("voronoi: a cell has corners", _size >= 3 && _size == procgen_shape_path_size(_vor, 20));
    _t.bytes("voronoi cell", _f, _size * 8);
    procgen_shape_destroy(_vor);
    procgen_delaunay_destroy(_del);
    _t.equal("relax: points moved", procgen_points_relax(_pts, 0, _n, 0, 0, 400, 300, 3), _n);
    _t.bytes("relaxed points", _pts, _n * 8);
    _del = procgen_delaunay_create(_pts, 0, 0);
    _t.fails("delaunay: nearest without points", procgen_delaunay_nearest(_del, 0, 0), ProcGenError.NotFound);
    procgen_delaunay_destroy(_del);
    buffer_delete(_pts);
    buffer_delete(_f);
}

// ---------------------------------------------------------------------------------------------------------------------

function pg_checks_shapes(_t)
{
    var _f = procgen_buffer_create(65536);
    var _square = procgen_points_buffer([0, 0, 100, 0, 100, 100, 0, 100]), _hole = procgen_points_buffer([25, 25, 25, 75, 75, 75, 75, 25]), _other = procgen_points_buffer([50, 50, 150, 50, 150, 150, 50, 150]);
    var _a = procgen_shape_create(), _b = procgen_shape_create();
    _t.equal("shape: first path", procgen_shape_add_path(_a, _square, 0, 4), 0);
    _t.equal("shape: second path", procgen_shape_add_path(_a, _hole, 0, 4), 1);
    procgen_shape_add_path(_b, _other, 0, 4);
    _t.check("shape: contains, with a hole", procgen_shape_contains(_a, 10, 10) && !procgen_shape_contains(_a, 50, 50) && procgen_shape_contains(_a, 0, 50) && !procgen_shape_contains(_a, 101, 50));
    _t.equal("shape: area without the hole", procgen_shape_area(_a), 7500);
    var _bounds = procgen_shape_bounds(_b);
    _t.check("shape: bounds", !_bounds.empty && _bounds.x1 == 50 && _bounds.y1 == 50 && _bounds.x2 == 150 && _bounds.y2 == 150, _bounds);
    // the square with a hole (7500) and the other square (10000) share 1875
    var _areas = [15625, 1875, 5625, 13750];
    for (var _i = 0; _i < 4; _i++)
    {
        var _c = procgen_shape_boolean(_a, _b, _i, ProcGenFill.EvenOdd);
        _t.equal($"shape: boolean {_i} area", procgen_shape_area(_c), _areas[_i]);
        var _count = procgen_shape_triangle_count(_c, true);
        procgen_shape_read_triangles(_c, true, _f, 0);
        _t.check($"shape: boolean {_i} triangles", abs(pg_triangles_area(_f, _count) - _areas[_i]) < 0.01, pg_triangles_area(_f, _count));
        procgen_shape_destroy(_c);
    }
    var _grown = procgen_shape_offset(_b, 10, ProcGenJoin.Miter, ProcGenEnd.Polygon, 2, 0);
    _t.equal("shape: grown by 10", procgen_shape_area(_grown), 14400);
    procgen_shape_destroy(_grown);
    _grown = procgen_shape_offset(_b, 10, ProcGenJoin.Round, ProcGenEnd.Polygon, 2, 0);
    _t.check("shape: grown with round corners", abs(procgen_shape_area(_grown) - (14000 + pi * 100)) < 2, procgen_shape_area(_grown));
    var _size = procgen_shape_read_path(_grown, 0, _f, 0);
    _t.bytes("round offset", _f, _size * 8);
    var _simple = procgen_shape_simplify(_grown, 2);
    _t.check("shape: simplified", procgen_shape_path_size(_simple, 0) < _size && procgen_shape_path_size(_simple, 0) >= 8);
    procgen_shape_destroy(_simple);
    procgen_shape_destroy(_grown);
    var _line = procgen_shape_create();
    procgen_shape_add_path(_line, _square, 0, 2);
    _grown = procgen_shape_offset(_line, 6, ProcGenJoin.Miter, ProcGenEnd.Butt, 2, 0);
    _t.equal("shape: a line 100 long and 6 wide", procgen_shape_area(_grown), 600);
    procgen_shape_destroy(_grown);
    procgen_shape_destroy(_line);
    _t.fails("shape: no such path", procgen_shape_path_size(_a, 5), ProcGenError.OutOfRange);
    _t.fails("shape: no such shape", procgen_shape_boolean(_a, 99999, 0, 0), ProcGenError.InvalidHandle);
    var _vb = procgen_shape_vertex_buffer(_a, c_white);
    _t.check("shape: vertex buffer", _vb != -1 && vertex_get_number(_vb) == 3 * procgen_shape_triangle_count(_a, false));
    if (_vb != -1) vertex_delete_buffer(_vb);
    procgen_shape_clear(_a);
    _t.check("shape: empty after clear", procgen_shape_bounds(_a).empty && procgen_shape_path_count(_a) == 0);
    _t.equal("shape: an empty one has no vertex buffer", procgen_shape_vertex_buffer(_a, c_white), -1);

    // a tangle of random lines, cleaned up and cut into triangles
    var _tangle = procgen_buffer_create(40 * 8), _rng = procgen_rng_create(9, 0);
    for (var _i = 0; _i < 80; _i++) buffer_write(_tangle, buffer_f32, procgen_rng_range(_rng, 0, 500));
    procgen_rng_destroy(_rng);
    procgen_shape_add_path(_a, _tangle, 0, 40);
    var _clean = procgen_shape_boolean(_a, 0, ProcGenBoolean.Union, ProcGenFill.NonZero), _tc = procgen_shape_triangle_count(_clean, false);
    var _td = procgen_buffer_create(_tc * 24);
    procgen_shape_read_triangles(_clean, false, _td, 0);
    _t.check("shape: a tangle of 40 lines in triangles", abs(pg_triangles_area(_td, _tc) - procgen_shape_area(_clean)) < 1, $"{pg_triangles_area(_td, _tc)} of {procgen_shape_area(_clean)}");
    _t.bytes("tangle triangles", _td, _tc * 24);
    buffer_delete(_td);
    buffer_delete(_tangle);
    procgen_shape_destroy(_clean);
    procgen_shape_destroy(_a);
    procgen_shape_destroy(_b);
    buffer_delete(_square);
    buffer_delete(_hole);
    buffer_delete(_other);
    buffer_delete(_f);
}

// ---------------------------------------------------------------------------------------------------------------------

/// true when every floor cell of a grid can be reached from the first one (writes the steps into `_steps`)
function pg_all_connected(_grid, _steps, _wide, _high)
{
    var _cells = _wide * _high, _first = 0;
    while (_first < _cells && buffer_peek(_grid, _first, buffer_u8) == 0) _first++;
    if (_first >= _cells) return false;
    procgen_grid_distances(_grid, 0, _wide, _high, _first mod _wide, _first div _wide, false, _steps, 0);
    for (var _j = 0; _j < _cells; _j++)
        if ((buffer_peek(_grid, _j, buffer_u8) != 0) != (buffer_peek(_steps, _j * 4, buffer_s32) >= 0)) return false;
    return true;
}

function pg_checks_grids(_t)
{
    var _gw = 80, _gh = 50, _cells = _gw * _gh;
    var _g = procgen_buffer_create(_cells), _steps = procgen_buffer_create(_cells * 4), _f = procgen_buffer_create(_cells);
    var _n = procgen_cave(_g, 0, _gw, _gh, 5, undefined);
    _t.check("cave: floor, all connected", _n > 800 && pg_all_connected(_g, _steps, _gw, _gh), _n);
    _t.bytes("cave", _g, _cells);
    _t.bytes("cave distances", _steps, _cells * 4);
    var _outline = procgen_shape_from_grid(_g, 0, _gw, _gh, ProcGenCell.Floor, 16);
    _t.equal("cave: area of its outline", procgen_shape_area(_outline), _n * 256);
    procgen_shape_destroy(_outline);
    for (var _i = 0; _i < 3; _i++)
    {
        procgen_grid_autotile(_g, 0, _gw, _gh, ProcGenCell.Wall, _i, true, _f, 0);
        _t.bytes($"cave autotile {_i}", _f, _cells);
    }
    var _cave = new ProcGenCaveOptions();
    _cave.fill = 0.5;
    _cave.iterations = 3;
    _cave.connect = false;
    _cave.border = 2;
    procgen_cave(_g, 0, _gw, _gh, 5, _cave);
    _t.bytes("cave with options", _g, _cells);
    _t.equal("maze: cells of a perfect maze", procgen_maze(_g, 0, 79, 49, 6, 0), 39 * 24 * 2 - 1);
    _t.bytes("maze", _g, 79 * 49);
    _t.check("maze: more ways when braided", procgen_maze(_g, 0, 79, 49, 6, 1) > 39 * 24 * 2 - 1);
    for (var _k = 0; _k < 2; _k++)
    {
        var _options = new ProcGenDungeonOptions();
        _options.layout = _k;
        _options.rooms = 14;
        _options.extra_links = 0.3;
        var _dun = procgen_dungeon_create(_gw, _gh, 21, _options);
        var _info = procgen_dungeon_info(_dun);
        _t.check($"dungeon {_k}: rooms and corridors", _info.width == _gw && _info.rooms >= 4 && _info.rooms <= 14 && _info.links >= _info.rooms - 1 && _info.start_room != _info.end_room, _info);
        procgen_dungeon_read(_dun, _g, 0);
        _t.check($"dungeon {_k}: all connected", pg_all_connected(_g, _steps, _gw, _gh));
        _t.bytes($"dungeon {_k}", _g, _cells);
        var _r = procgen_dungeon_room(_dun, _info.start_room);
        _t.check($"dungeon {_k}: a room's place", _r.depth == 0 && _r.links >= 1 && buffer_peek(_g, _r.y * _gw + _r.x, buffer_u8) == ProcGenCell.Floor && _r.width >= 5 && _r.height <= 11, _r);
        _t.equal($"dungeon {_k}: links read", procgen_dungeon_read_links(_dun, _f, 0), _info.links);
        _t.bytes($"dungeon {_k} links", _f, _info.links * 8);
        procgen_dungeon_destroy(_dun);
    }
    _t.fails("dungeon: the map is too small", procgen_dungeon_create(4, 4, 1, undefined), ProcGenError.InvalidArgument);
    _t.fails("distances: from outside the map", procgen_grid_distances(_g, 0, _gw, _gh, -1, 3, false, _steps, 0), ProcGenError.OutOfRange);
    buffer_delete(_g);
    buffer_delete(_steps);
    buffer_delete(_f);
}

// ---------------------------------------------------------------------------------------------------------------------

function pg_checks_helpers(_t)
{
    // noise pixels -> surface -> sprite -> pixels
    var _noise = procgen_noise_create(3), _pixels = procgen_buffer_create(32 * 16 * 4);
    procgen_noise_set_frequency(_noise, 0.1);
    procgen_noise_fill2(_noise, _pixels, 0, ProcGenFormat.Rgba8, 0, 0, 1, 1, 32, 16);
    var _crc = procgen_checksum(_pixels, 0, 2048), _surface = procgen_surface_update(-1, _pixels, 32, 16);
    _t.check("surface update: makes the surface", surface_exists(_surface) && surface_get_width(_surface) == 32 && surface_get_height(_surface) == 16);
    _t.equal("surface update: keeps it", procgen_surface_update(_surface, _pixels, 32, 16), _surface);
    var _sprite = sprite_create_from_surface(_surface, 0, 0, 32, 16, false, false, 5, 3), _back = procgen_sprite_pixels(_sprite, 0);
    _t.equal("sprite pixels: the same as what was drawn", procgen_checksum(_back, 0, 2048), _crc);
    buffer_delete(_back);
    sprite_delete(_sprite);
    surface_free(_surface);

    procgen_noise_set_seed(_noise, 4);
    procgen_noise_fill2(_noise, _pixels, 0, ProcGenFormat.Rgba8, 0, 0, 1, 1, 32, 16);
    _t.check("noise: another seed", procgen_checksum(_pixels, 0, 2048) != _crc);
    var _before = procgen_noise_get3(_noise, 1.5, 2.5, 3.5);
    procgen_noise_set_rotation(_noise, ProcGenRotation.ImproveXYPlanes);
    _t.check("noise: rotation", procgen_last_error_code() == ProcGenError.Ok && procgen_noise_get3(_noise, 1.5, 2.5, 3.5) != _before);
    buffer_delete(_pixels);
    procgen_destroy_all();
    _t.check("destroy all", procgen_handle_count() == 0 && !procgen_is_valid(_noise));
}
