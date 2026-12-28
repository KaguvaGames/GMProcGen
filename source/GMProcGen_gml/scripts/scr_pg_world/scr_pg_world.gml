// The page "Worlds": one number makes an island with mountains, beaches, forests and villages, the same one on every device. The next number
// makes the next island, and one grows into the other. Points come from procgen_poisson, the land's triangles from procgen_delaunay, its heights
// from three noises; the shader only shows them.

#macro WORLD_HALF 100 // the piece of sea reaches from -100 to 100
#macro WORLD_MAP 256  // places in a row of the height map, for shadows and the coast
#macro WORLD_LOW 15   // the ground of the sea

/// One island: heights, colours, trees and houses. _points and _count: where the corners of its triangles are
function PgWorld(_seed, _points, _count, _triangles, _triangle_count) constructor
{
    world_seed = _seed;
    var _start = get_timer(), _rng = procgen_rng_create(_seed, 0), _n = WORLD_MAP, _size = _n * _n * 4;
    // four climates: green, autumn, north, south
    climate = procgen_rng_irange(_rng, 0, 3);
    static _grass = [[ #86b052, #5a9040], [ #d9b24c, #b7833a], [ #9db98a, #6f9a78], [ #a9c257, #67a646]];
    static _leaves = [[ #3f8a3c, #5aa544], [ #d9702a, #e0a030], [ #2f6a4f, #3f7f5c], [ #3fa050, #7fc04a]];
    static _snow = [23, 21, 11, 60];
    var _wet = procgen_noise_create(_seed + 77), _land = procgen_noise_create(_seed), _peaks = procgen_noise_create(_seed + 31);
    procgen_noise_set_frequency(_land, 0.0105);
    procgen_noise_set_fractal(_land, ProcGenFractal.Fbm, 5, 2, 0.5, 0, 0);
    procgen_noise_set_frequency(_peaks, 0.0125);
    procgen_noise_set_fractal(_peaks, ProcGenFractal.Ridged, 4, 2, 0.45, 0, 0);
    procgen_noise_set_frequency(_wet, 0.022);
    procgen_noise_set_fractal(_wet, ProcGenFractal.Fbm, 2, 2, 0.5, 0, 0);

    // three noises for the whole map in three calls, then one height for every place
    var _step = 2 * WORLD_HALF / (_n - 1), _a = buffer_create(_size, buffer_fixed, 4), _b = buffer_create(_size, buffer_fixed, 4), _w = buffer_create(_size, buffer_fixed, 4);
    procgen_noise_fill2(_land, _a, 0, ProcGenFormat.F32, -WORLD_HALF, -WORLD_HALF, _step, _step, _n, _n);
    procgen_noise_fill2(_peaks, _b, 0, ProcGenFormat.F32, -WORLD_HALF, -WORLD_HALF, _step, _step, _n, _n);
    procgen_noise_fill2(_wet, _w, 0, ProcGenFormat.F32, -WORLD_HALF, -WORLD_HALF, _step, _step, _n, _n);
    noise_ms = (get_timer() - _start) / 1000;
    map = array_create(_n * _n);
    var _turn = procgen_rng_real(_rng) * 360, _long = 0.75 + 0.5 * procgen_rng_real(_rng), _c = dcos(_turn), _s = dsin(_turn);
    for (var _i = 0; _i < _n * _n; _i++)
    {
        var _x = (_i mod _n) / (_n - 1) * 2 - 1, _y = (_i div _n) / (_n - 1) * 2 - 1, _u = (_x * _c + _y * _s) * _long, _v = (_y * _c - _x * _s) / _long;
        var _far = _u * _u + _v * _v, _edge = max(abs(_x), abs(_y)), _low = buffer_peek(_a, _i * 4, buffer_f32), _high = buffer_peek(_b, _i * 4, buffer_f32);
        var _h = (_low * 0.95 + 0.56 - _far * 1.0 - max(0, _edge - 0.82) * 5) * 14, _inland = clamp((_h - 4) / 7, 0, 1);
        _h += _inland * _inland * (3 - 2 * _inland) * power(max(0, _high + 0.35), 1.35) * 25;
        map[_i] = clamp(_h, -WORLD_LOW + 3, 48);
    }

    static at = function(_x, _y)
    {
        var _u = clamp((_x / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1), 0, WORLD_MAP - 1.001), _v = clamp((_y / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1), 0, WORLD_MAP - 1.001);
        var _i = floor(_v) * WORLD_MAP + floor(_u), _f = frac(_u);
        return lerp(lerp(map[_i], map[_i + 1], _f), lerp(map[_i + WORLD_MAP], map[_i + WORLD_MAP + 1], _f), frac(_v));
    };
    static forest = function(_w, _x, _y) { return buffer_peek(_w, (floor((_y / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1)) * WORLD_MAP + floor((_x / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1))) * 4, buffer_f32); };

    // the corners' heights, and a colour for every triangle
    heights = array_create(_count);
    for (var _i = 0; _i < _count; _i++) heights[_i] = at(buffer_peek(_points, _i * 8, buffer_f32), buffer_peek(_points, _i * 8 + 4, buffer_f32));
    colours = array_create(_triangle_count);
    for (var _i = 0; _i < _triangle_count; _i++)
    {
        var _p = buffer_peek(_triangles, _i * 12, buffer_u32), _q = buffer_peek(_triangles, _i * 12 + 4, buffer_u32), _r = buffer_peek(_triangles, _i * 12 + 8, buffer_u32);
        var _h = (heights[_p] + heights[_q] + heights[_r]) / 3, _steep = max(heights[_p], heights[_q], heights[_r]) - min(heights[_p], heights[_q], heights[_r]);
        var _x = buffer_peek(_points, _p * 8, buffer_f32), _y = buffer_peek(_points, _p * 8 + 4, buffer_f32), _odd = procgen_hash(_seed, _i, 0, 0), _k = frac(abs(_odd) * 0.000123);
        var _colour;
        if (_h < 1.5) _colour = _h < -0.5 ? merge_colour(#d9c78c, #4f8a8f, clamp(-_h / 9, 0, 1)) : #efdca2;
        else if (_h > _snow[climate] + _k * 3 && _steep < 6.5) _colour = #f6f8fb;
        else if (_steep > 3.1 || _h > 20) _colour = merge_colour(#8f8678, #a59a88, _k);
        else _colour = merge_colour(_grass[climate][0], _grass[climate][1], clamp(0.5 + forest(_w, _x, _y) * 1.2 + _k * 0.25, 0, 1));
        colours[_i] = merge_colour(_colour, c_black, _k * 0.07);
    }

    // trees keep their distance: Poisson-disk points where the noise says forest. Villages take a few of the points on low, flat land
    var _room = procgen_poisson_capacity(190, 190, 2.5), _spots = buffer_create(_room * 8, buffer_fixed, 4);
    var _found = procgen_poisson(_spots, 0, -95, -95, 190, 190, 2.5, _seed, 20, false), _towns = [];
    trees = [];
    houses = [];
    for (var _i = 0; _i < _found; _i++)
    {
        var _x = buffer_peek(_spots, _i * 8, buffer_f32), _y = buffer_peek(_spots, _i * 8 + 4, buffer_f32), _h = at(_x, _y);
        if (_h < 1.9 || _h > 21) continue;
        var _slope = abs(at(_x + 1.2, _y) - at(_x - 1.2, _y)) + abs(at(_x, _y + 1.2) - at(_x, _y - 1.2)), _k = frac(abs(procgen_hash(_seed, _i, 1, 0)) * 0.000123);
        if (_slope > 2.6) continue;
        if (_h < 6 && _slope < 0.75)
        {
            var _near = 1000;
            for (var _t = 0; _t < array_length(_towns); _t++) _near = min(_near, point_distance(_x, _y, _towns[_t][0], _towns[_t][1]));
            if (array_length(_towns) < 4 && _near > 45) { array_push(_towns, [_x, _y]); _near = 0; }
            if (_near < 11 && _k < 0.8) { array_push(houses, [_x, _y, _h, _k * 450]); continue; }
        }
        if (forest(_w, _x, _y) > -0.08 + _k * 0.25) array_push(trees, [_x, _y, _h, merge_colour(_leaves[climate][0], _leaves[climate][1], _k), 0.75 + _k * 0.6]);
    }
    buffer_delete(_spots); buffer_delete(_a); buffer_delete(_b); buffer_delete(_w);
    procgen_noise_destroy(_land); procgen_noise_destroy(_peaks); procgen_noise_destroy(_wet); procgen_rng_destroy(_rng);
    make_ms = (get_timer() - _start) / 1000;
}

/// Shows one world growing into the next
function PgIsland(_seed) constructor
{
    small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
    time = 0;
    grown = 1;       // 0: the old world, 1: the new one
    sun = [0.52, -0.40, 0.755];
    maps = -1;
    land = -1;
    things = [-1, -1];
    vertex_format_begin();
    vertex_format_add_position_3d();
    vertex_format_add_normal();
    vertex_format_add_colour();
    vertex_format_add_texcoord();
    vertex_format_add_texcoord();
    vertex_format_add_texcoord();
    format = vertex_format_end();

    // corners for the triangles, once for all worlds: random ones that keep their distance, and a row along the four edges
    var _gap = small ? 3.0 : 2.1, _along = floor(2 * WORLD_HALF / _gap);
    points = buffer_create((procgen_poisson_capacity(200, 200, _gap) + _along * 4) * 8, buffer_fixed, 4);
    count = procgen_poisson(points, 0, -WORLD_HALF + 1, -WORLD_HALF + 1, 198, 198, _gap, 7, 30, false);
    for (var _i = 0; _i < _along; _i++)
    {
        var _q = -WORLD_HALF + 2 * WORLD_HALF * _i / _along, _e = [[_q, -WORLD_HALF], [WORLD_HALF, _q], [-_q, WORLD_HALF], [-WORLD_HALF, -_q]];
        for (var _k = 0; _k < 4; _k++) { buffer_poke(points, count * 8, buffer_f32, _e[_k][0]); buffer_poke(points, count * 8 + 4, buffer_f32, _e[_k][1]); count++; }
    }
    var _mesh = procgen_delaunay_create(points, 0, count);
    triangle_count = procgen_delaunay_info(_mesh).triangles;
    triangles = buffer_create(triangle_count * 12, buffer_fixed, 4);
    procgen_delaunay_read_triangles(_mesh, triangles, 0);
    procgen_delaunay_destroy(_mesh);

    /// A corner that knows both worlds: height, normal and colour of the old one, then of the new one
    static corner = function(_b, _x, _y, _h1, _h2, _n1, _n2, _c1, _c2)
    {
        vertex_position_3d(_b, _x, _y, _h1);
        vertex_normal(_b, _n1[0], _n1[1], _n1[2]);
        vertex_colour(_b, _c1, 1);
        vertex_texcoord(_b, _h2, colour_get_red(_c2) / 255);
        vertex_texcoord(_b, colour_get_green(_c2) / 255, colour_get_blue(_c2) / 255);
        vertex_texcoord(_b, _n2[0], _n2[1]);
    };
    static normal = function(_ax, _ay, _az, _bx, _by, _bz, _cx, _cy, _cz)
    {
        var _ux = _bx - _ax, _uy = _by - _ay, _uz = _bz - _az, _vx = _cx - _ax, _vy = _cy - _ay, _vz = _cz - _az;
        var _x = _uy * _vz - _uz * _vy, _y = _uz * _vx - _ux * _vz, _z = _ux * _vy - _uy * _vx, _l = sqrt(_x * _x + _y * _y + _z * _z) * (_z < 0 ? -1 : 1);
        return [_x / _l, _y / _l, _z / _l];
    };

    static mesh = function(_old, _new)
    {
        var _b = vertex_create_buffer();
        vertex_begin(_b, format);
        for (var _i = 0; _i < triangle_count; _i++)
        {
            var _p = buffer_peek(triangles, _i * 12, buffer_u32), _q = buffer_peek(triangles, _i * 12 + 4, buffer_u32), _r = buffer_peek(triangles, _i * 12 + 8, buffer_u32);
            var _ax = buffer_peek(points, _p * 8, buffer_f32), _ay = buffer_peek(points, _p * 8 + 4, buffer_f32), _bx = buffer_peek(points, _q * 8, buffer_f32), _by = buffer_peek(points, _q * 8 + 4, buffer_f32), _cx = buffer_peek(points, _r * 8, buffer_f32), _cy = buffer_peek(points, _r * 8 + 4, buffer_f32);
            var _h = _old.heights, _g = _new.heights, _n1 = normal(_ax, _ay, _h[_p], _bx, _by, _h[_q], _cx, _cy, _h[_r]), _n2 = normal(_ax, _ay, _g[_p], _bx, _by, _g[_q], _cx, _cy, _g[_r]), _c1 = _old.colours[_i], _c2 = _new.colours[_i];
            corner(_b, _ax, _ay, _h[_p], _g[_p], _n1, _n2, _c1, _c2);
            corner(_b, _bx, _by, _h[_q], _g[_q], _n1, _n2, _c1, _c2);
            corner(_b, _cx, _cy, _h[_r], _g[_r], _n1, _n2, _c1, _c2);
        }
        // the cut sides of the piece
        var _sides = [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]];
        for (var _s = 0; _s < 4; _s++) for (var _i = 0; _i < 80; _i++)
        {
            var _e = _sides[_s], _f1 = _i / 80, _f2 = (_i + 1) / 80, _ax = lerp(_e[0], _e[2], _f1) * WORLD_HALF, _ay = lerp(_e[1], _e[3], _f1) * WORLD_HALF, _bx = lerp(_e[0], _e[2], _f2) * WORLD_HALF, _by = lerp(_e[1], _e[3], _f2) * WORLD_HALF;
            var _n = [_e[3] - _e[1], _e[0] - _e[2], 0], _l = 0.5; _n[0] *= _l; _n[1] *= _l;
            var _a1 = _old.at(_ax, _ay), _a2 = _new.at(_ax, _ay), _b1 = _old.at(_bx, _by), _b2 = _new.at(_bx, _by), _c = #a8794e, _z = -WORLD_LOW - 5;
            corner(_b, _ax, _ay, _z, _z, _n, _n, _c, _c); corner(_b, _bx, _by, _z, _z, _n, _n, _c, _c); corner(_b, _bx, _by, _b1, _b2, _n, _n, _c, _c);
            corner(_b, _ax, _ay, _z, _z, _n, _n, _c, _c); corner(_b, _bx, _by, _b1, _b2, _n, _n, _c, _c); corner(_b, _ax, _ay, _a1, _a2, _n, _n, _c, _c);
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };

    /// Trees and houses of a world. The second and third pair of numbers: the place where it stands, to grow from there
    static plant = function(_world)
    {
        static _put = function(_b, _x, _y, _z, _nx, _ny, _nz, _c, _t)
        {
            vertex_position_3d(_b, _x, _y, _z); vertex_normal(_b, _nx, _ny, _nz); vertex_colour(_b, _c, 1);
            vertex_texcoord(_b, _t[0], _t[1]); vertex_texcoord(_b, _t[2], 0); vertex_texcoord(_b, 0, 0);
        };
        var _b = vertex_create_buffer();
        vertex_begin(_b, format);
        for (var _i = 0; _i < array_length(_world.trees); _i++)
        {
            var _t = _world.trees[_i], _x = _t[0], _y = _t[1], _s = _t[4], _round = _world.climate == 1 || _world.climate == 3, _z = _t[2] + 0.7 * _s;
            for (var _k = 0; _k < 4; _k++) // trunk
            {
                var _a1 = _k * 90, _a2 = _a1 + 90, _nx = dcos(_a1 + 45), _ny = dsin(_a1 + 45), _r = 0.22 * _s;
                var _px = _x + dcos(_a1) * _r, _py = _y + dsin(_a1) * _r, _qx = _x + dcos(_a2) * _r, _qy = _y + dsin(_a2) * _r;
                _put(_b, _px, _py, _t[2] - 0.6, _nx, _ny, 0, #6b4a32, _t); _put(_b, _qx, _qy, _t[2] - 0.6, _nx, _ny, 0, #6b4a32, _t); _put(_b, _x, _y, _z + 1, _nx, _ny, 0, #6b4a32, _t);
            }
            // a pine is two cones; a round tree is a cone up and a cone down
            var _low = _round ? [[0, 0.15, 1.15, 1.3], [0, 2.9, 1.15, 1.3]] : [[0, 2.4, 1.25, 0], [0, 3.6, 0.9, 1.3]];
            for (var _q = 0; _q < 2; _q++)
            {
                var _tip = _z + _low[_q][1] * _s, _r = _low[_q][2] * _s, _base = _z + _low[_q][3] * _s, _slant = (_tip > _base ? 1 : -1) * 0.5;
                for (var _k = 0; _k < 6; _k++)
                {
                    var _a1 = _k * 60 + _i * 17, _a2 = _a1 + 60, _nx = dcos(_a1 + 30) * 0.86, _ny = dsin(_a1 + 30) * 0.86;
                    _put(_b, _x + dcos(_a1) * _r, _y + dsin(_a1) * _r, _base, _nx, _ny, _slant, _t[3], _t); _put(_b, _x + dcos(_a2) * _r, _y + dsin(_a2) * _r, _base, _nx, _ny, _slant, _t[3], _t); _put(_b, _x, _y, _tip, _nx, _ny, _slant, _t[3], _t);
                }
            }
        }
        static _walls = [ #f3ead8, #f7dfc0, #e9e2d6, #f2d3b8];
        static _roofs = [ #c8503c, #b8452f, #d06a45, #4f6f8f];
        for (var _i = 0; _i < array_length(_world.houses); _i++)
        {
            var _t = _world.houses[_i], _c = dcos(_t[3]), _s = dsin(_t[3]), _w = _walls[_i & 3], _r = _roofs[(_i * 7 div 3) & 3], _z = _t[2], _l = 1.15, _d = 0.8, _e = _z + 1.25, _f = _z + 2.15;
            var _q = function(_b, _t, _c, _s, _p, _n, _colour, _put)
            {
                var _o = [0, 1, 2, 0, 2, 3];
                for (var _k = 0; _k < 6; _k++) { var _v = _p[_o[_k]]; _put(_b, _t[0] + _v[0] * _c - _v[1] * _s, _t[1] + _v[0] * _s + _v[1] * _c, _v[2], _n[0] * _c - _n[1] * _s, _n[0] * _s + _n[1] * _c, _n[2], _colour, _t); }
            };
            _q(_b, _t, _c, _s, [[-_l, -_d, _z - 1], [_l, -_d, _z - 1], [_l, -_d, _e], [-_l, -_d, _e]], [0, -1, 0], _w, _put);
            _q(_b, _t, _c, _s, [[_l, _d, _z - 1], [-_l, _d, _z - 1], [-_l, _d, _e], [_l, _d, _e]], [0, 1, 0], _w, _put);
            _q(_b, _t, _c, _s, [[-_l, _d, _z - 1], [-_l, -_d, _z - 1], [-_l, -_d, _e], [-_l, _d, _e]], [-1, 0, 0], _w, _put);
            _q(_b, _t, _c, _s, [[_l, -_d, _z - 1], [_l, _d, _z - 1], [_l, _d, _e], [_l, -_d, _e]], [1, 0, 0], _w, _put);
            _q(_b, _t, _c, _s, [[-_l, -_d, _e], [-_l, _d, _e], [-_l, 0, _f], [-_l, 0, _f]], [-1, 0, 0], _w, _put);
            _q(_b, _t, _c, _s, [[_l, _d, _e], [_l, -_d, _e], [_l, 0, _f], [_l, 0, _f]], [1, 0, 0], _w, _put);
            _q(_b, _t, _c, _s, [[-_l - 0.15, -_d - 0.2, _e - 0.2], [_l + 0.15, -_d - 0.2, _e - 0.2], [_l + 0.15, 0, _f + 0.03], [-_l - 0.15, 0, _f + 0.03]], [0, -0.75, 0.66], _r, _put);
            _q(_b, _t, _c, _s, [[_l + 0.15, _d + 0.2, _e - 0.2], [-_l - 0.15, _d + 0.2, _e - 0.2], [-_l - 0.15, 0, _f + 0.03], [_l + 0.15, 0, _f + 0.03]], [0, 0.75, 0.66], _r, _put);
        }
        vertex_end(_b);
        vertex_freeze(_b);
        return _b;
    };

    /// The heights of both worlds as one texture, with the trees and houses on them: they throw shadows too
    static atlas = function()
    {
        static _fill = function(_b, _world, _offset)
        {
            var _m = _world.map, _n = WORLD_MAP * WORLD_MAP;
            for (var _i = 0; _i < _n; _i++) buffer_poke(_b, _i * 4 + _offset, buffer_u8, (_m[_i] + WORLD_LOW) * 4);
            var _lists = [_world.trees, _world.houses];
            for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < array_length(_lists[_k]); _i++)
            {
                var _t = _lists[_k][_i], _x = round((_t[0] / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1)), _y = round((_t[1] / WORLD_HALF + 1) * 0.5 * (WORLD_MAP - 1)), _h = (_t[2] + WORLD_LOW + (_k ? 1.7 : 2.6 * _t[4])) * 4;
                buffer_poke(_b, (_y * WORLD_MAP + _x) * 4 + _offset, buffer_u8, min(255, _h));
                buffer_poke(_b, (_y * WORLD_MAP + min(WORLD_MAP - 1, _x + 1)) * 4 + _offset, buffer_u8, min(255, _h - 3));
            }
        };
        var _b = buffer_create(WORLD_MAP * WORLD_MAP * 4, buffer_fixed, 1);
        buffer_fill(_b, 0, buffer_u8, 255, WORLD_MAP * WORLD_MAP * 4);
        _fill(_b, old, 0);
        _fill(_b, now, 1);
        return _b;
    };

    static show = function(_seed)
    {
        old = now;
        now = new PgWorld(_seed, points, count, triangles, triangle_count);
        if (land != -1) vertex_delete_buffer(land);
        land = mesh(old, now);
        if (things[0] != -1) vertex_delete_buffer(things[0]);
        things[0] = things[1];
        things[1] = plant(now);
        if (map_bytes != -1) buffer_delete(map_bytes);
        map_bytes = atlas();
        if (surface_exists(maps)) surface_free(maps);
        grown = 0;
    };

    static draw = function(_angle, _w, _h)
    {
        if (!surface_exists(maps)) { maps = surface_create(WORLD_MAP, WORLD_MAP); buffer_set_surface(map_bytes, maps, 0); }
        var _back = gpu_get_state(), _view = matrix_get(matrix_view), _projection = matrix_get(matrix_projection);
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);
        draw_rectangle_colour(0, 0, room_width, room_height, #8fc3e0, #8fc3e0, #f7e6d0, #f7e6d0, false);
        var _far = 238, _eye = [dcos(_angle) * _far, dsin(_angle) * _far, 152];
        var _up = os_type == os_windows && os_browser == browser_not_a_browser ? 1 : -1; // Direct3D and OpenGL draw surfaces the other way round
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], 0, 0, -3, 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_up * 38, _up * _w / _h, 5, 900));
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_cullmode(cull_noculling);
        var _jobs = [[land, 0], [things[0], 1], [things[1], 2], [land, 3]];
        shader_set(shd_pg_world);
        var _s = shader_get_sampler_index(shd_pg_world, "u_maps");
        texture_set_stage(_s, surface_get_texture(maps));
        gpu_set_texfilter_ext(_s, true);
        gpu_set_texrepeat_ext(_s, false);
        shader_set_uniform_f(shader_get_uniform(shd_pg_world, "u_sun"), sun[0], sun[1], sun[2]);
        shader_set_uniform_f(shader_get_uniform(shd_pg_world, "u_eye"), _eye[0], _eye[1], _eye[2]);
        var _u = shader_get_uniform(shd_pg_world, "u_now"), _u2 = shader_get_uniform(shd_pg_world, "u_state");
        for (var _i = 0; _i < 3; _i++)
        {
            if (_jobs[_i][0] == -1 || (_i == 1 && grown >= 1)) continue;
            shader_set_uniform_f(_u, grown, _jobs[_i][1], time);
            shader_set_uniform_f(_u2, grown, _jobs[_i][1], time);
            vertex_submit(_jobs[_i][0], pr_trianglelist, -1);
        }
        shader_set_uniform_f(_u, grown, 3, time);
        shader_set_uniform_f(_u2, grown, 3, time);
        vertex_submit(sea, pr_trianglelist, -1);
        shader_reset();
        matrix_set(matrix_view, _view);
        matrix_set(matrix_projection, _projection);
        gpu_set_state(_back);
        ds_map_destroy(_back);
    };

    static clean = function()
    {
        vertex_delete_buffer(land); vertex_delete_buffer(sea);
        for (var _i = 0; _i < 2; _i++) if (things[_i] != -1) vertex_delete_buffer(things[_i]);
        vertex_format_delete(format);
        buffer_delete(points); buffer_delete(triangles); buffer_delete(map_bytes);
        if (surface_exists(maps)) surface_free(maps);
    };

    // the water: its top and its four sides
    sea = vertex_create_buffer();
    vertex_begin(sea, format);
    var _k = WORLD_HALF - 0.05, _z = -WORLD_LOW - 5, _o = [0, 1, 2, 0, 2, 3];
    var _faces = [[[-_k, -_k, 0], [_k, -_k, 0], [_k, _k, 0], [-_k, _k, 0], [0, 0, 1]], [[-_k, -_k, _z], [_k, -_k, _z], [_k, -_k, 0], [-_k, -_k, 0], [0, -1, 0]], [[_k, -_k, _z], [_k, _k, _z], [_k, _k, 0], [_k, -_k, 0], [1, 0, 0]],
        [[_k, _k, _z], [-_k, _k, _z], [-_k, _k, 0], [_k, _k, 0], [0, 1, 0]], [[-_k, _k, _z], [-_k, -_k, _z], [-_k, -_k, 0], [-_k, _k, 0], [-1, 0, 0]]];
    for (var _f = 0; _f < 5; _f++) for (var _i = 0; _i < 6; _i++) { var _v = _faces[_f][_o[_i]]; corner(sea, _v[0], _v[1], _v[2], _v[2], _faces[_f][4], _faces[_f][4], c_white, c_white); }
    vertex_end(sea);
    vertex_freeze(sea);
    map_bytes = -1;
    now = new PgWorld(_seed, points, count, triangles, triangle_count);
    old = now;
    show(_seed);
    grown = 1;
}
