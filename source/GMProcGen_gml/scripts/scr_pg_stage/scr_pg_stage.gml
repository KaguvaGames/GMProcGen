// What the showcase scenes are drawn with: a mesh to put boxes, stones, trees and houses in, and a small stage with a sun, soft shadows,
// lamps and a lens. All of it is the demo's own: the extension only makes the numbers.

#macro PG_MATT 0
#macro PG_LAMP 1
#macro PG_WATER 2
#macro PG_TABLE 3
#macro PG_EARTH 4
#macro PG_SMOOTH 5
#macro PG_STONE 6

/// Corners of a mesh. Set born, gone, kind and the foot first: they hold for all that is added after
function PgMesh() constructor
{
    static __format = function()
    {
        static _f = -1;
        if (_f != -1) return _f;
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_normal();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        vertex_format_add_texcoord();
        vertex_format_add_texcoord();
        _f = vertex_format_end();
        return _f;
    };
    vb = vertex_create_buffer();
    corners = 0;
    born = -1;      // when it grows out of its foot; below 0: always there
    gone = 0;       // when it goes; 0: never
    kind = PG_MATT;
    foot_x = 0;
    foot_y = 0;
    foot_z = 0;
    glow = 0;       // lamps: 0 to 1
    vertex_begin(vb, __format());

    static from = function(_x, _y, _z, _born = -1)
    {
        foot_x = _x;
        foot_y = _y;
        foot_z = _z;
        born = _born;
        return self;
    };
    static put = function(_x, _y, _z, _nx, _ny, _nz, _c)
    {
        vertex_position_3d(vb, _x, _y, _z);
        vertex_normal(vb, _nx, _ny, _nz);
        vertex_colour(vb, _c, 1 - glow);
        vertex_texcoord(vb, born, kind);
        vertex_texcoord(vb, foot_x, foot_y);
        vertex_texcoord(vb, foot_z, gone);
        corners++;
    };
    /// Three corners; the flat side looks away from the inside point, or up without one
    static tri = function(_ax, _ay, _az, _bx, _by, _bz, _cx, _cy, _cz, _c, _ix = undefined, _iy = 0, _iz = 0)
    {
        var _ux = _bx - _ax, _uy = _by - _ay, _uz = _bz - _az, _vx = _cx - _ax, _vy = _cy - _ay, _vz = _cz - _az;
        var _nx = _uy * _vz - _uz * _vy, _ny = _uz * _vx - _ux * _vz, _nz = _ux * _vy - _uy * _vx, _l = max(0.000001, sqrt(_nx * _nx + _ny * _ny + _nz * _nz));
        var _out = _nz;
        if (_ix != undefined) _out = _nx * (_ax - _ix) + _ny * (_ay - _iy) + _nz * (_az - _iz);
        if (_out < 0) _l = -_l;
        _nx /= _l;
        _ny /= _l;
        _nz /= _l;
        put(_ax, _ay, _az, _nx, _ny, _nz, _c);
        put(_bx, _by, _bz, _nx, _ny, _nz, _c);
        put(_cx, _cy, _cz, _nx, _ny, _nz, _c);
    };
    static quad = function(_ax, _ay, _az, _bx, _by, _bz, _cx, _cy, _cz, _dx, _dy, _dz, _nx, _ny, _nz, _c)
    {
        put(_ax, _ay, _az, _nx, _ny, _nz, _c);
        put(_bx, _by, _bz, _nx, _ny, _nz, _c);
        put(_cx, _cy, _cz, _nx, _ny, _nz, _c);
        put(_ax, _ay, _az, _nx, _ny, _nz, _c);
        put(_cx, _cy, _cz, _nx, _ny, _nz, _c);
        put(_dx, _dy, _dz, _nx, _ny, _nz, _c);
    };
    /// A box from corner to corner with slanted upper edges, so that it catches light
    static box = function(_x1, _y1, _z1, _x2, _y2, _z2, _c, _edge = 0.06, _side = undefined)
    {
        if (_side == undefined) _side = _c;
        var _e = min(_edge, (_x2 - _x1) * 0.4, (_y2 - _y1) * 0.4, (_z2 - _z1) * 0.6), _h = _z2 - _e, _k = 0.7071;
        quad(_x1 + _e, _y1 + _e, _z2, _x2 - _e, _y1 + _e, _z2, _x2 - _e, _y2 - _e, _z2, _x1 + _e, _y2 - _e, _z2, 0, 0, 1, _c);
        quad(_x1, _y1, _z1, _x2, _y1, _z1, _x2, _y1, _h, _x1, _y1, _h, 0, -1, 0, _side);
        quad(_x1, _y2, _z1, _x2, _y2, _z1, _x2, _y2, _h, _x1, _y2, _h, 0, 1, 0, _side);
        quad(_x1, _y1, _z1, _x1, _y2, _z1, _x1, _y2, _h, _x1, _y1, _h, -1, 0, 0, _side);
        quad(_x2, _y1, _z1, _x2, _y2, _z1, _x2, _y2, _h, _x2, _y1, _h, 1, 0, 0, _side);
        if (_e <= 0) return;
        quad(_x1, _y1, _h, _x2, _y1, _h, _x2 - _e, _y1 + _e, _z2, _x1 + _e, _y1 + _e, _z2, 0, -_k, _k, _c);
        quad(_x1, _y2, _h, _x2, _y2, _h, _x2 - _e, _y2 - _e, _z2, _x1 + _e, _y2 - _e, _z2, 0, _k, _k, _c);
        quad(_x1, _y1, _h, _x1, _y2, _h, _x1 + _e, _y2 - _e, _z2, _x1 + _e, _y1 + _e, _z2, -_k, 0, _k, _c);
        quad(_x2, _y1, _h, _x2, _y2, _h, _x2 - _e, _y2 - _e, _z2, _x2 - _e, _y1 + _e, _z2, _k, 0, _k, _c);
    };
    /// A round thing from one height to another: a trunk, a cone, a pot
    static tube = function(_x, _y, _z1, _z2, _r1, _r2, _c, _sides = 8, _turn = 0, _cap = true)
    {
        var _s = (_r1 - _r2) / max(0.001, abs(_z2 - _z1)), _l = 1 / sqrt(1 + _s * _s);
        for (var _i = 0; _i < _sides; _i++)
        {
            var _a = 360 * _i / _sides + _turn, _b = _a + 360 / _sides, _m = _a + 180 / _sides, _ca = dcos(_a), _sa = dsin(_a), _cb = dcos(_b), _sb = dsin(_b);
            quad(_x + _ca * _r1, _y + _sa * _r1, _z1, _x + _cb * _r1, _y + _sb * _r1, _z1, _x + _cb * _r2, _y + _sb * _r2, _z2, _x + _ca * _r2, _y + _sa * _r2, _z2, dcos(_m) * _l, dsin(_m) * _l, _s * _l, _c);
            if (_cap && _r2 > 0)
            {
                put(_x, _y, _z2, 0, 0, 1, _c);
                put(_x + _ca * _r2, _y + _sa * _r2, _z2, 0, 0, 1, _c);
                put(_x + _cb * _r2, _y + _sb * _r2, _z2, 0, 0, 1, _c);
            }
        }
    };
    /// A ball. Flat sides, or smooth ones
    static ball = function(_x, _y, _z, _r, _c, _sides = 8, _rings = 5, _smooth = false, _tall = 1)
    {
        for (var _j = 0; _j < _rings; _j++) for (var _i = 0; _i < _sides; _i++)
        {
            var _p = [];
            for (var _q = 0; _q < 4; _q++)
            {
                var _a = 360 * (_i + (_q == 1 || _q == 2)) / _sides, _e = -90 + 180 * (_j + (_q >= 2)) / _rings;
                array_push(_p, [dcos(_a) * dcos(_e), dsin(_a) * dcos(_e), dsin(_e)]);
            }
            static _order = [0, 1, 2, 0, 2, 3];
            var _nx = 0, _ny = 0, _nz = 0;
            if (!_smooth)
            {
                for (var _q = 0; _q < 4; _q++) { _nx += _p[_q][0]; _ny += _p[_q][1]; _nz += _p[_q][2]; }
                var _l = sqrt(_nx * _nx + _ny * _ny + _nz * _nz);
                _nx /= _l;
                _ny /= _l;
                _nz /= _l;
            }
            for (var _k = 0; _k < 6; _k++)
            {
                var _v = _p[_order[_k]];
                if (_smooth) put(_x + _v[0] * _r, _y + _v[1] * _r, _z + _v[2] * _r * _tall, _v[0], _v[1], _v[2], _c);
                else put(_x + _v[0] * _r, _y + _v[1] * _r, _z + _v[2] * _r * _tall, _nx, _ny, _nz, _c);
            }
        }
    };
    /// A tree: pines are cones, the others are clouds of leaves
    static tree = function(_x, _y, _z, _s, _c, _pine, _turn = 0)
    {
        tube(_x, _y, _z, _z + 0.7 * _s, 0.10 * _s, 0.07 * _s, #6b4a32, 5, _turn, false);
        if (_pine)
        {
            tube(_x, _y, _z + 0.35 * _s, _z + 1.15 * _s, 0.50 * _s, 0, _c, 7, _turn);
            tube(_x, _y, _z + 0.80 * _s, _z + 1.75 * _s, 0.37 * _s, 0, merge_colour(_c, c_white, 0.08), 7, _turn + 25);
        }
        else
        {
            ball(_x, _y, _z + 1.05 * _s, 0.46 * _s, _c, 7, 5);
            ball(_x + dcos(_turn) * 0.28 * _s, _y + dsin(_turn) * 0.28 * _s, _z + 0.85 * _s, 0.32 * _s, merge_colour(_c, c_black, 0.08), 6, 4);
        }
    };
    /// A house with a gable roof, turned by quarters. _l and _d: half its length and depth
    static house = function(_x, _y, _z, _l, _d, _h, _wall, _roof, _quarter, _windows = true)
    {
        var _c = [1, 0, -1, 0][_quarter & 3], _s = [0, 1, 0, -1][_quarter & 3], _t = _z + _h, _r = _t + _d * 0.95, _o = 0.10;
        var _me = self; // inside the brackets, self is the new struct
        var _q = method({ m: _me, x0: _x, y0: _y, c: _c, s: _s }, function(_p, _n, _k)
        {
            m.quad(x0 + _p[0] * c - _p[1] * s, y0 + _p[0] * s + _p[1] * c, _p[2], x0 + _p[3] * c - _p[4] * s, y0 + _p[3] * s + _p[4] * c, _p[5], x0 + _p[6] * c - _p[7] * s, y0 + _p[6] * s + _p[7] * c, _p[8], x0 + _p[9] * c - _p[10] * s, y0 + _p[9] * s + _p[10] * c, _p[11],
                _n[0] * c - _n[1] * s, _n[0] * s + _n[1] * c, _n[2], _k);
        });
        _q([-_l, -_d, _z, _l, -_d, _z, _l, -_d, _t, -_l, -_d, _t], [0, -1, 0], _wall);
        _q([-_l, _d, _z, _l, _d, _z, _l, _d, _t, -_l, _d, _t], [0, 1, 0], _wall);
        _q([-_l, -_d, _z, -_l, _d, _z, -_l, _d, _t, -_l, -_d, _t], [-1, 0, 0], _wall);
        _q([_l, -_d, _z, _l, _d, _z, _l, _d, _t, _l, -_d, _t], [1, 0, 0], _wall);
        _q([-_l, -_d, _t, -_l, _d, _t, -_l, 0, _r, -_l, 0, _r], [-1, 0, 0], _wall);
        _q([_l, -_d, _t, _l, _d, _t, _l, 0, _r, _l, 0, _r], [1, 0, 0], _wall);
        for (var _k = 0; _k < 2; _k++)
        {
            var _w = _k ? 1 : -1, _low = _t - _o * 0.95, _e = _w * (_d + _o), _shade = merge_colour(_roof, c_black, 0.35);
            _q([-_l - _o, _e, _low, _l + _o, _e, _low, _l + _o, 0, _r + 0.03, -_l - _o, 0, _r + 0.03], [0, _w * 0.69, 0.72], _roof);
            _q([-_l - _o, _e, _low - 0.07, _l + _o, _e, _low - 0.07, _l + _o, _e, _low, -_l - _o, _e, _low], [0, _w, 0], _shade);
            for (var _g = -1; _g <= 1; _g += 2) _q([_g * (_l + _o), _e, _low - 0.07, _g * (_l + _o), 0, _r - 0.05, _g * (_l + _o), 0, _r + 0.03, _g * (_l + _o), _e, _low], [_g, 0, 0], _shade);
        }
        if (!_windows) return;
        var _kind = kind;
        kind = PG_LAMP;
        glow = 0.04;
        for (var _k = -1; _k <= 1; _k += 2) for (var _i = -1; _i <= 1; _i += 2)
        {
            var _u = _i * _l * 0.52, _v = _k * (_d + 0.008);
            _q([_u - 0.09, _v, _z + _h * 0.45, _u + 0.09, _v, _z + _h * 0.45, _u + 0.09, _v, _z + _h * 0.80, _u - 0.09, _v, _z + _h * 0.80], [0, _k, 0], #ffd88a);
        }
        kind = PG_MATT;
        glow = 0;
        _q([-0.08, -_d - 0.008, _z, 0.08, -_d - 0.008, _z, 0.08, -_d - 0.008, _z + _h * 0.7, -0.08, -_d - 0.008, _z + _h * 0.7], [0, -1, 0], #6a4630);
        _q([-0.08, _d + 0.008, _z, 0.08, _d + 0.008, _z, 0.08, _d + 0.008, _z + _h * 0.7, -0.08, _d + 0.008, _z + _h * 0.7], [0, 1, 0], #6a4630);
        var _cx = _x + _l * 0.5 * _c - _d * 0.45 * _s, _cy = _y + _l * 0.5 * _s + _d * 0.45 * _c;
        box(_cx - 0.07, _cy - 0.07, _t, _cx + 0.07, _cy + 0.07, _r + 0.12, #a5614a, 0.02);
        kind = _kind;
    };
    /// A strip along points [x, y...]: a road, a river
    static strip = function(_p, _wide, _z, _c, _raise = 0)
    {
        var _n = array_length(_p) div 2, _lx = 0, _ly = 0;
        for (var _i = 0; _i < _n; _i++)
        {
            var _a = max(0, _i - 1), _b = min(_n - 1, _i + 1), _dx = _p[_b * 2] - _p[_a * 2], _dy = _p[_b * 2 + 1] - _p[_a * 2 + 1], _l = max(0.0001, sqrt(_dx * _dx + _dy * _dy));
            var _nx = -_dy / _l * _wide / 2, _ny = _dx / _l * _wide / 2, _x = _p[_i * 2], _y = _p[_i * 2 + 1];
            if (_i > 0)
            {
                quad(_lx[0], _lx[1], _z, _lx[2], _lx[3], _z, _x - _nx, _y - _ny, _z, _x + _nx, _y + _ny, _z, 0, 0, 1, _c);
                if (_raise > 0) for (var _s = 0; _s < 2; _s++)
                {
                    var _q = _s * 2, _w = _s ? -1 : 1, _ex = _x + _nx * _w, _ey = _y + _ny * _w, _f = 2 / _wide * _w;
                    quad(_lx[_q], _lx[_q + 1], _z - _raise, _ex, _ey, _z - _raise, _ex, _ey, _z, _lx[_q], _lx[_q + 1], _z, _nx * _f, _ny * _f, 0, _c);
                }
            }
            _lx = [_x + _nx, _y + _ny, _x - _nx, _y - _ny];
        }
    };
    /// A stone with the outline [x, y...] around (_x, _y), its upper edge slanted
    static stone = function(_p, _x, _y, _z1, _z2, _c, _inset = 0.06, _edge = 0.12)
    {
        var _n = array_length(_p) div 2, _q = [], _r = [];
        for (var _i = 0; _i < _n; _i++)
        {
            var _dx = _p[_i * 2] - _x, _dy = _p[_i * 2 + 1] - _y, _l = max(0.001, sqrt(_dx * _dx + _dy * _dy)), _a = max(0, 1 - _inset / _l), _b = max(0, 1 - (_inset + _edge) / _l);
            array_push(_q, _x + _dx * _a, _y + _dy * _a);
            array_push(_r, _x + _dx * _b, _y + _dy * _b);
        }
        for (var _i = 0; _i < _n; _i++)
        {
            var _j = (_i + 1) mod _n, _ax = _q[_i * 2], _ay = _q[_i * 2 + 1], _bx = _q[_j * 2], _by = _q[_j * 2 + 1], _cx = _r[_i * 2], _cy = _r[_i * 2 + 1], _ex = _r[_j * 2], _ey = _r[_j * 2 + 1], _h = _z2 - _edge;
            var _nx = _by - _ay, _ny = _ax - _bx, _l = sqrt(_nx * _nx + _ny * _ny);
            if (_l < 0.0001) continue;
            if (_nx * (_ax - _x) + _ny * (_ay - _y) < 0) _l = -_l;
            _nx /= _l;
            _ny /= _l;
            quad(_ax, _ay, _z1, _bx, _by, _z1, _bx, _by, _h, _ax, _ay, _h, _nx, _ny, 0, _c);
            quad(_ax, _ay, _h, _bx, _by, _h, _ex, _ey, _z2, _cx, _cy, _z2, _nx * 0.7071, _ny * 0.7071, 0.7071, _c);
            put(_x, _y, _z2, 0, 0, 1, _c);
            put(_cx, _cy, _z2, 0, 0, 1, _c);
            put(_ex, _ey, _z2, 0, 0, 1, _c);
        }
    };
    static finish = function(_keep = true)
    {
        vertex_end(vb);
        if (_keep && corners > 0) vertex_freeze(vb);
        return self;
    };
    static draw = function() { if (corners > 0) vertex_submit(vb, pr_trianglelist, -1); };
    static clean = function() { vertex_delete_buffer(vb); };
}

/// The stage: sun, sky, lamps and lens. A scene changes its fields and gives it functions to draw
function PgStage() constructor
{
    sun = [0.42, 0.45, 0.79];
    sun_colour = [3.1, 2.65, 2.1];
    sky_colour = [0.62, 0.78, 1.05];
    ground_colour = [0.42, 0.34, 0.30];
    low = [1.02, 0.86, 0.70];           // the backdrop at the bottom and at the top of the picture
    high = [0.42, 0.66, 0.92];
    halo = 0;
    middle = [0, 0, 0];                 // the lit square
    half = 30;
    soft = 0.5;                         // widest edge of a shadow
    table_far = 80;
    dark_reach = 1.1;
    dark = 1.5;
    haze = [80, 400];
    lamps = 0;                          // strength of the map of lamps
    field = [0, 0, 30, 30];
    grow_time = 0.55;
    wave = [0, 0];
    focus = -1;                         // below 0: where the camera looks
    lens = 0.9;                         // how fast it gets soft
    lens_most = 0.012;
    bright = 0.60;
    glow = 0.6;
    corner = 0.45;
    colourful = 1.12;
    fov = 30;
    fine = 1;                           // dots of the picture for a dot of the screen, each way
    shade_size = 2048;

    __shade = -1;
    __lamp = -1;
    __first = -1;
    __second = -1;
    __small = -1;
    good = surface_format_is_supported(surface_rgba16float) && surface_format_is_supported(surface_rgba32float) && (os_browser != browser_not_a_browser || surface_format_is_supported(surface_r32float)); // browsers: see the extension GMProcGenDemoWeb

    static __make = function(_s, _w, _h, _format, _depth = false)
    {
        if (surface_exists(_s) && (surface_get_width(_s) != _w || surface_get_height(_s) != _h)) surface_free(_s);
        if (surface_exists(_s)) return _s;
        var _back = surface_get_depth_disable();
        surface_depth_disable(!_depth);
        _s = surface_create(_w, _h, _format);
        surface_depth_disable(_back);
        return _s;
    };
    static __unit = function(_v)
    {
        var _l = sqrt(_v[0] * _v[0] + _v[1] * _v[1] + _v[2] * _v[2]);
        return [_v[0] / _l, _v[1] / _l, _v[2] / _l];
    };
    static __set = function(_shader, _name, _v)
    {
        var _u = shader_get_uniform(_shader, _name);
        if (_u == -1) return;
        if (is_array(_v)) shader_set_uniform_f_array(_u, _v);
        else shader_set_uniform_f(_u, _v);
    };

    /// _eye, _to: [x, y, z]. _solid() draws the meshes; _lamps() draws glows on the map of lamps, in metres. The picture goes to a surface of _w x _h
    static draw = function(_target, _w, _h, _time, _eye, _to, _solid, _lamps = undefined)
    {
        var _state = gpu_get_state(), _view = matrix_get(matrix_view), _projection = matrix_get(matrix_projection), _world = matrix_get(matrix_world);
        var _native = os_type == os_windows && os_browser == browser_not_a_browser;
        var _s = __unit(sun), _side = __unit([_s[1], -_s[0], 0.00001]), _top = [_s[1] * _side[2] - _s[2] * _side[1], _s[2] * _side[0] - _s[0] * _side[2], _s[0] * _side[1] - _s[1] * _side[0]];
        var _clock = [_time, grow_time, wave[0], wave[1]], _lit = [middle[0], middle[1], middle[2], half];
        gpu_set_cullmode(cull_noculling);
        gpu_set_blendenable(false);
        gpu_set_alphatestenable(false);
        gpu_set_ztestenable(true);
        gpu_set_zwriteenable(true);
        gpu_set_zfunc(cmpfunc_lessequal);
        gpu_set_texfilter(false);

        // the sun's view
        __shade = __make(__shade, shade_size, shade_size, os_browser != browser_not_a_browser ? surface_rgba32float : surface_r32float, true);
        surface_set_target(__shade);
        draw_clear_alpha(c_white, 1);
        shader_set(shd_pg_shade);
        __set(shd_pg_shade, "u_clock", _clock);
        __set(shd_pg_shade, "u_sun_v", _s);
        __set(shd_pg_shade, "u_side_v", _side);
        __set(shd_pg_shade, "u_top_v", _top);
        __set(shd_pg_shade, "u_middle_v", _lit);
        __set(shd_pg_shade, "u_flip", _native ? -1 : 1);
        _solid();
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        surface_reset_target();

        // the lamps from above
        __lamp = __make(__lamp, 512, 512, surface_rgba16float);
        surface_set_target(__lamp);
        draw_clear_alpha(c_black, 1);
        if (_lamps != undefined && lamps > 0)
        {
            gpu_set_ztestenable(false);
            gpu_set_zwriteenable(false);
            gpu_set_blendenable(true);
            gpu_set_blendmode(bm_add);
            matrix_set(matrix_world, matrix_build((field[2] - field[0]) * 256 / field[2], (field[3] - field[1]) * 256 / field[3], 0, 0, 0, 0, 256 / field[2], 256 / field[3], 1));
            _lamps();
            matrix_set(matrix_world, matrix_build_identity());
            gpu_set_blendmode(bm_normal);
            gpu_set_blendenable(false);
            gpu_set_ztestenable(true);
            gpu_set_zwriteenable(true);
        }
        surface_reset_target();

        // the scene
        var _fw = round(_w * fine), _fh = round(_h * fine), _up = _native ? 1 : -1, _tall = dtan(fov / 2);
        __first = __make(__first, _fw, _fh, surface_rgba32float, true); // its alpha is the distance: 16 bits are too coarse
        surface_set_target(__first);
        draw_clear_alpha(c_black, 0);
        matrix_set(matrix_view, matrix_build_lookat(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2], 0, 0, 1));
        matrix_set(matrix_projection, matrix_build_projection_perspective_fov(_up * fov, _up * _w / _h, 0.5, 900));
        shader_set(shd_pg_stage);
        var _stage_shade = shader_get_sampler_index(shd_pg_stage, "u_shade"), _stage_lamps = shader_get_sampler_index(shd_pg_stage, "u_lamps");
        texture_set_stage(_stage_shade, surface_get_texture(__shade));
        gpu_set_texfilter_ext(_stage_shade, false);
        gpu_set_texrepeat_ext(_stage_shade, false);
        texture_set_stage(_stage_lamps, surface_get_texture(__lamp));
        gpu_set_texfilter_ext(_stage_lamps, true);
        gpu_set_texrepeat_ext(_stage_lamps, false);
        __set(shd_pg_stage, "u_clock", _clock);
        __set(shd_pg_stage, "u_sun", _s);
        __set(shd_pg_stage, "u_side", _side);
        __set(shd_pg_stage, "u_top", _top);
        __set(shd_pg_stage, "u_middle", _lit);
        __set(shd_pg_stage, "u_eye", _eye);
        __set(shd_pg_stage, "u_sun_colour", sun_colour);
        __set(shd_pg_stage, "u_sky_colour", sky_colour);
        __set(shd_pg_stage, "u_ground_colour", ground_colour);
        __set(shd_pg_stage, "u_far_colour", low);
        __set(shd_pg_stage, "u_field", field);
        __set(shd_pg_stage, "u_more", [_time, lamps, soft, table_far]);
        _solid();
        matrix_set(matrix_world, matrix_build_identity());
        shader_reset();
        surface_reset_target();
        gpu_set_ztestenable(false);
        gpu_set_zwriteenable(false);

        // the dark where things meet, sky and haze
        __second = __make(__second, _fw, _fh, surface_rgba16float);
        surface_set_target(__second);
        shader_set(shd_pg_finish);
        __set(shd_pg_finish, "u_dot", [1 / _fw, 1 / _fh]);
        __set(shd_pg_finish, "u_lens", [_tall * _w / _h, _tall]);
        __set(shd_pg_finish, "u_low", low);
        __set(shd_pg_finish, "u_high", high);
        __set(shd_pg_finish, "u_dark", [dark_reach, dark, haze[0], haze[1]]);
        __set(shd_pg_finish, "u_glow", halo);
        draw_surface(__first, 0, 0);
        shader_reset();
        surface_reset_target();
        gpu_set_texfilter(true);
        var _sw = _w div 4, _sh = _h div 4;
        __small = __make(__small, _sw, _sh, surface_rgba16float);
        surface_set_target(__small);
        draw_surface_stretched(__second, 0, 0, _sw, _sh);
        surface_reset_target();

        // the lens
        var _away = focus;
        if (_away < 0) _away = point_distance_3d(_eye[0], _eye[1], _eye[2], _to[0], _to[1], _to[2]);
        surface_set_target(_target);
        shader_set(shd_pg_lens);
        var _soft = shader_get_sampler_index(shd_pg_lens, "u_soft");
        texture_set_stage(_soft, surface_get_texture(__small));
        gpu_set_texfilter_ext(_soft, true);
        gpu_set_texrepeat(false);
        __set(shd_pg_lens, "u_dot", [1 / _fw, 1 / _fh]);
        __set(shd_pg_lens, "u_focus", [_away, lens, lens_most, _w / _h]);
        __set(shd_pg_lens, "u_grade", [bright, glow, corner, colourful]);
        draw_surface_stretched(__second, 0, 0, _w, _h);
        shader_reset();
        surface_reset_target();

        matrix_set(matrix_world, _world);
        matrix_set(matrix_view, _view);
        matrix_set(matrix_projection, _projection);
        gpu_set_state(_state);
        ds_map_destroy(_state);
    };

    static clean = function()
    {
        var _all = [__shade, __lamp, __first, __second, __small];
        for (var _i = 0; _i < array_length(_all); _i++) if (surface_exists(_all[_i])) surface_free(_all[_i]);
    };
}

/// A soft round glow for the map of lamps, in metres. The colours are linear light: 1 is bright
function pg_glow(_x, _y, _r, _c, _strength = 1)
{
    var _d = merge_colour(c_black, _c, clamp(_strength, 0, 1)), _m = merge_colour(c_black, _d, 0.30);
    draw_circle_colour(_x, _y, _r, _m, c_black, false);
    draw_circle_colour(_x, _y, _r * 0.55, _m, c_black, false);
    draw_circle_colour(_x, _y, _r * 0.28, _d, c_black, false);
}

/// 0 to 1, slow at both ends
function pg_ease(_t)
{
    _t = clamp(_t, 0, 1);
    return _t * _t * (3 - 2 * _t);
}

/// Goes through keys [time, a, b, c...] with smooth turns
function pg_path(_keys, _t)
{
    var _n = array_length(_keys), _i = 0;
    while (_i < _n - 2 && _t > _keys[_i + 1][0]) _i++;
    var _a = _keys[max(0, _i - 1)], _b = _keys[_i], _c = _keys[min(_n - 1, _i + 1)], _d = _keys[min(_n - 1, _i + 2)], _f = clamp((_t - _b[0]) / max(0.001, _c[0] - _b[0]), 0, 1), _out = [];
    var _f2 = _f * _f, _f3 = _f2 * _f, _span = _c[0] - _b[0];
    for (var _k = 1; _k < array_length(_b); _k++)
    {
        var _m1 = _i == 0 ? 0 : (_c[_k] - _a[_k]) / max(0.001, _c[0] - _a[0]) * _span, _m2 = _i >= _n - 2 ? 0 : (_d[_k] - _b[_k]) / max(0.001, _d[0] - _b[0]) * _span;
        array_push(_out, (2 * _f3 - 3 * _f2 + 1) * _b[_k] + (_f3 - 2 * _f2 + _f) * _m1 + (3 * _f2 - 2 * _f3) * _c[_k] + (_f3 - _f2) * _m2);
    }
    return _out;
}
