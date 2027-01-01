// The showcase: nine little worlds, each made by one part of GMProcGen while you watch. The numbers come from the extension, the
// boxes, trees and light from scr_pg_stage.

/// A number from 0 to 1 that belongs to a place: always the same one
function pg_chance(_seed, _x, _y, _k = 0) { return procgen_hash(_seed, _x, _y, _k); }

/// What all scenes have
function PgScene(_name, _help, _seconds) constructor
{
    title = _name;
    help = _help;
    seconds = _seconds;
    time = 0;
    stage = new PgStage();
    meshes = [];
    fact = "";
    update = function(_dt) {};
    view = function(_t) { return [0, 40, 30, 0, 0, 0]; };
    solid = function() { for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw(); };
    lamps = undefined;
    close = function() {};
    static step = function(_dt)
    {
        time += _dt;
        update(_dt);
    };
    static draw = function(_target, _w, _h)
    {
        var _v = view(time);
        stage.draw(_target, _w, _h, time, [_v[0], _v[1], _v[2]], [_v[3], _v[4], _v[5]], solid, lamps);
    };
    static clean = function()
    {
        close();
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].clean();
        meshes = [];
        stage.clean();
    };
    /// The table everything stands on; it runs into the backdrop
    static table = function(_c, _z = -0.9, _far = 90)
    {
        var _m = new PgMesh();
        _m.kind = PG_TABLE;
        for (var _i = 0; _i < 48; _i++)
        {
            var _a = _i * 7.5, _b = _a + 7.5;
            _m.put(0, 0, _z, 0, 0, 1, _c);
            _m.put(dcos(_a) * _far, dsin(_a) * _far, _z, 0, 0, 1, _c);
            _m.put(dcos(_b) * _far, dsin(_b) * _far, _z, 0, 0, 1, _c);
        }
        array_push(meshes, _m.finish());
        stage.table_far = _far;
    };
}

// ---------------------------------------------------------------------------------------------------------------------
// 1. Wave function collapse with tiles: roads meet roads, water meets water
// ---------------------------------------------------------------------------------------------------------------------
function PgTown(_seed) : PgScene("A town of tiles", "procgen_wfc_create_tiled: every tile fits its neighbours", 11) constructor
{
    wide = 26;
    deep = 15;
    built = 6.2;        // when the last tile lands
    cars = [];
    var _t0 = get_timer(), _set = procgen_tileset_create();
    // edges: g grass, r road, w river
    procgen_tileset_add(_set, "g", "g", "g", "g", 1.6, 1, false);     // 0 meadow
    procgen_tileset_add(_set, "g", "g", "g", "g", 3.4, 1, false);     // 1 wood
    procgen_tileset_add(_set, "g", "g", "r", "g", 1.7, 4, false);     // 2 house
    procgen_tileset_add(_set, "r", "g", "r", "g", 1.6, 2, false);     // 3 road
    procgen_tileset_add(_set, "r", "r", "g", "g", 0.8, 4, false);     // 4 bend
    procgen_tileset_add(_set, "r", "r", "g", "r", 0.8, 4, false);     // 5 junction
    procgen_tileset_add(_set, "r", "r", "r", "r", 0.3, 1, false);     // 6 crossing
    procgen_tileset_add(_set, "w", "g", "w", "g", 1.5, 2, false);     // 7 river
    procgen_tileset_add(_set, "w", "w", "g", "g", 0.45, 4, false);     // 8 river bend
    procgen_tileset_add(_set, "w", "r", "w", "r", 1.0, 2, false);     // 9 bridge
    procgen_tileset_add(_set, "g", "g", "g", "g", 0.7, 2, false);     // 10 field
    procgen_tileset_add(_set, "g", "g", "r", "g", 0.12, 4, false);    // 11 church
    procgen_tileset_add(_set, "g", "g", "g", "g", 0.10, 1, false);    // 12 windmill
    variants = [];
    for (var _i = 0; _i < procgen_tileset_variant_count(_set); _i++) array_push(variants, procgen_tileset_variant(_set, _i));
    var _wfc = procgen_wfc_create_tiled(_set, wide, deep, false, _seed), _n = wide * deep, _cells = procgen_buffer_create(_n * 4), _order = array_create(_n, -1), _last = 0;
    procgen_wfc_set_border(_wfc, ProcGenSide.All, "g");
    // one choice at a time: when was each cell decided?
    for (var _step = 0; _step < 4000; _step++)
    {
        var _status = procgen_wfc_step(_wfc, 1);
        procgen_wfc_read(_wfc, _cells, 0);
        for (var _i = 0; _i < _n; _i++)
        {
            var _is = buffer_peek(_cells, _i * 4, buffer_u32) != 0xffffffff;
            if (_is && _order[_i] < 0) _order[_i] = _step;
            else if (!_is) _order[_i] = -1;   // taken back
        }
        _last = _step;
        if (_status >= ProcGenWfcStatus.Done) break;
    }
    var _info = procgen_wfc_info(_wfc);
    done = _info.status == ProcGenWfcStatus.Done;
    fact = $"{_n} tiles, {_info.steps} choices, {_info.backtracks} taken back";
    tiles = array_create(_n, 0);
    for (var _i = 0; _i < _n; _i++) tiles[_i] = done ? buffer_peek(_cells, _i * 4, buffer_u32) : 0;
    buffer_delete(_cells);
    procgen_wfc_destroy(_wfc);
    procgen_tileset_destroy(_set);

    static choose_colour = function(_k, _c)
    {
        if (_k mod 3 == 0) return #fff3d6;
        if (_k mod 3 == 1) return #ffd34d;
        return _c > 0.5 ? #f08aa8 : #e8604c;
    };
    // the turn of a tile, to put things on it
    m = new PgMesh();
    ox = 0;
    oy = 0;
    quarter = 0;
    static px = function(_x, _y)
    {
        if (quarter == 0) return ox + _x;
        if (quarter == 1) return ox - _y;
        if (quarter == 2) return ox - _x;
        return ox + _y;
    };
    static py = function(_x, _y)
    {
        if (quarter == 0) return oy + _y;
        if (quarter == 1) return oy + _x;
        if (quarter == 2) return oy - _y;
        return oy - _x;
    };
    static way = function(_p, _wide, _z, _c, _raise = 0)
    {
        var _q = [];
        for (var _i = 0; _i < array_length(_p); _i += 2) array_push(_q, px(_p[_i], _p[_i + 1]), py(_p[_i], _p[_i + 1]));
        m.strip(_q, _wide, _z, _c, _raise);
    };
    static line = [0, -1, 0, 1];
    static bend = undefined;
    if (bend == undefined)
    {
        bend = [];
        for (var _a = 180; _a >= 90; _a -= 10) array_push(bend, 1 + dcos(_a), -1 + dsin(_a));
    }
    static road = function(_p) { way(_p, 0.92, 0.33, #d9cfbd, 0.05); way(_p, 0.70, 0.35, #5f6470); };
    static river = function(_p)
    {
        way(_p, 1.36, 0.325, #dcc791, 0.05);
        m.kind = PG_WATER;
        way(_p, 1.05, 0.345, #2f9fd6);
        m.kind = PG_MATT;
    };
    static _walls = [ #f6ecd9, #f8dcc0, #e6e9ea, #f3cfae, #fbf4e4];
    static _roofs = [ #d2513a, #c0432f, #e07a45, #4d7597, #b8573f];
    static _leaves = [ #3f8a3c, #57a344, #7ab648, #2f7a4a];
    for (var _i = 0; _i < _n; _i++)
    {
        var _x = _i mod wide, _y = _i div wide, _v = variants[tiles[_i]], _tile = _v.tile, _c1 = pg_chance(_seed, _x, _y, 1), _c2 = pg_chance(_seed, _x, _y, 2);
        ox = (_x - (wide - 1) / 2) * 2;
        oy = (_y - (deep - 1) / 2) * 2;
        quarter = _v.rotation;
        m.from(ox, oy, 0, 0.5 + (built - 0.6) * _order[_i] / max(1, _last) + _c1 * 0.10);
        var _green = merge_colour(#7cb64a, #9acb57, (_x + _y) & 1 ? 0.25 + _c1 * 0.25 : 0.65 + _c1 * 0.25);
        m.box(ox - 0.985, oy - 0.985, 0, ox + 0.985, oy + 0.985, 0.32, _green, 0.05, #8a6242);
        switch (_tile)
        {
            case 1:
                for (var _k = 0; _k < 5; _k++)
                {
                    var _a = _k * 72 + _c1 * 360, _r = _k == 0 ? 0.05 : 0.62, _s = 0.72 + 0.42 * pg_chance(_seed, _x, _y, 10 + _k);
                    m.tree(ox + dcos(_a) * _r, oy + dsin(_a) * _r, 0.31, _s, _leaves[floor(pg_chance(_seed, _x, _y, 20 + _k) * 3.99)], _c2 > 0.45, _a);
                }
                break;
            case 0:
                if (_c1 > 0.5) m.tree(ox + 0.4, oy - 0.3, 0.31, 0.9, _leaves[1], false, _c2 * 360);
                for (var _k = 0; _k < 9; _k++)
                {
                    var _fx = ox + (pg_chance(_seed, _x, _y, 30 + _k) - 0.5) * 1.6, _fy = oy + (pg_chance(_seed, _x, _y, 50 + _k) - 0.5) * 1.6;
                    m.box(_fx - 0.04, _fy - 0.04, 0.3, _fx + 0.04, _fy + 0.04, 0.42, choose_colour(_k, _c2), 0.02);
                }
                break;
            case 2:
                road([0, 1, 0, 0.35]);
                m.house(px(0, -0.18), py(0, -0.18), 0.31, 0.62, 0.42, 0.62 + (_c2 > 0.6 ? 0.42 : 0), _walls[floor(_c1 * 4.99)], _roofs[floor(_c2 * 4.99)], quarter);
                m.tree(px(-0.74, 0.62), py(-0.74, 0.62), 0.31, 0.62, _leaves[floor(_c1 * 3.99)], false, _c1 * 300);
                break;
            case 3: road(line); break;
            case 4: road(bend); break;
            case 5: road([-1, 0, 1, 0]); road([0, -1, 0, 0]); break;
            case 6: road([-1, 0, 1, 0]); road(line); break;
            case 7: river(line); break;
            case 8: river(bend); break;
            case 9:
                river(line);
                var _ax = px(-1, -0.52), _ay = py(-1, -0.52), _bx = px(1, 0.52), _by = py(1, 0.52);
                m.box(min(_ax, _bx), min(_ay, _by), 0.36, max(_ax, _bx), max(_ay, _by), 0.46, #cbb89c, 0.02, #a58f74);
                way([-1, 0, 1, 0], 0.70, 0.475, #5f6470);
                for (var _k = -1; _k <= 1; _k += 2)
                {
                    _ax = px(-0.98, _k * 0.53 - 0.06); _ay = py(-0.98, _k * 0.53 - 0.06); _bx = px(0.98, _k * 0.53 + 0.06); _by = py(0.98, _k * 0.53 + 0.06);
                    m.box(min(_ax, _bx), min(_ay, _by), 0.36, max(_ax, _bx), max(_ay, _by), 0.66, #e9dcc4, 0.03);
                }
                break;
            case 10:
                for (var _k = -3; _k <= 3; _k++) way([-0.85, _k * 0.25, 0.85, _k * 0.25], 0.16, 0.42, _k & 1 ? #e8c04c : #d8a53a, 0.12);
                break;
            case 11:
                road([0, 1, 0, 0.35]);
                m.house(px(0.15, -0.2), py(0.15, -0.2), 0.31, 0.72, 0.42, 0.8, #f7f1e6, #56718c, quarter);
                var _tx = px(-0.62, -0.2), _ty = py(-0.62, -0.2);
                m.box(_tx - 0.27, _ty - 0.27, 0.31, _tx + 0.27, _ty + 0.27, 2.0, #f7f1e6, 0.03);
                m.tube(_tx, _ty, 2.0, 3.0, 0.42, 0, #56718c, 4, 45);
                break;
            case 12:
                m.tube(ox, oy, 0.31, 1.75, 0.44, 0.28, #f6efe2, 10);
                m.tube(ox, oy, 1.75, 2.2, 0.36, 0, #b8493a, 10);
                break;
        }
    }
    // the board under it
    var _hx = wide + 0.7, _hy = deep + 0.7;
    m.from(0, 0, -0.7);
    m.box(-_hx, -_hy, -0.7, _hx, _hy, -0.02, #e4cfae, 0.12, #b98c5f);
    array_push(meshes, m.finish());
    table(#d9c4a8, -0.72, 110);
    make_ms = (get_timer() - _t0) / 1000;

    // sails and cars
    sail = new PgMesh();
    for (var _k = 0; _k < 4; _k++)
    {
        var _a = _k * 90, _c = dcos(_a), _s = dsin(_a);
        sail.quad(_c * 0.1 - _s * 0.02, 0, _s * 0.1 + _c * 0.02, _c * 1.05 - _s * 0.02, 0, _s * 1.05 + _c * 0.02, _c * 1.05 - _s * 0.26, 0, _s * 1.05 + _c * 0.26, _c * 0.2 - _s * 0.26, 0, _s * 0.2 + _c * 0.26, 0, 1, 0, #fdf7ea);
    }
    sail.finish();
    car_mesh = [];
    static _paint = [ #e2483a, #f2b632, #3f86c9, #f4f1ea];
    for (var _k = 0; _k < 4; _k++)
    {
        var _car = new PgMesh();
        _car.kind = PG_SMOOTH;
        _car.box(-0.24, -0.115, 0.05, 0.24, 0.115, 0.17, _paint[_k], 0.03);
        _car.box(-0.13, -0.10, 0.16, 0.10, 0.10, 0.27, #3b4654, 0.04);
        _car.kind = PG_MATT;
        for (var _w = 0; _w < 4; _w++) _car.box((_w & 1 ? 0.10 : -0.18), (_w & 2 ? 0.08 : -0.125), 0, (_w & 1 ? 0.18 : -0.10), (_w & 2 ? 0.125 : -0.08), 0.08, #2a2c33, 0.01);
        array_push(car_mesh, _car.finish());
    }
    static edge = function(_cell, _side)
    {
        var _v = variants[tiles[_cell]];
        return [_v.edge_up, _v.edge_right, _v.edge_down, _v.edge_left][_side];
    };
    var _roads = [];
    for (var _i = 0; _i < _n; _i++) if (variants[tiles[_i]].tile == 3) array_push(_roads, _i);
    for (var _i = 0; _i < min(26, array_length(_roads)); _i++)
    {
        var _cell = _roads[floor(pg_chance(_seed, _i, 0, 90) * array_length(_roads))], _in = edge(_cell, 0) == "r" ? 0 : 1;
        array_push(cars, { cell: _cell, a: _in, b: _in + 2, at: pg_chance(_seed, _i, 0, 91), look: _i & 3, pace: 1.0 + 0.5 * pg_chance(_seed, _i, 0, 92), turns: _i });
    }
    seed = _seed;

    update = function(_dt)
    {
        if (time < built) return;
        for (var _i = 0; _i < array_length(cars); _i++)
        {
            var _c = cars[_i];
            _c.at += _c.pace * _dt;
            if (_c.at < 1) continue;
            _c.at -= 1;
            // into the next tile, and out of it on any other side that has a road
            var _x = _c.cell mod wide + [0, 1, 0, -1][_c.b], _y = _c.cell div wide + [-1, 0, 1, 0][_c.b];
            _c.cell = _y * wide + _x;
            _c.a = (_c.b + 2) & 3;
            var _ways = [];
            for (var _s = 0; _s < 4; _s++) if (_s != _c.a && edge(_c.cell, _s) == "r") array_push(_ways, _s);
            _c.turns++;
            _c.b = array_length(_ways) == 0 ? _c.a : _ways[floor(pg_chance(seed, _c.turns, _i, 93) * array_length(_ways))];
        }
    };
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        var _age = pg_ease((time - built) / 0.5);
        for (var _i = 0; _i < array_length(tiles); _i++) if (variants[tiles[_i]].tile == 12)
        {
            var _k = pg_ease((time - built + 0.6) / 0.5);
            if (_k <= 0) continue;
            matrix_set(matrix_world, matrix_build(((_i mod wide) - (wide - 1) / 2) * 2, ((_i div wide) - (deep - 1) / 2) * 2 + 0.42, 1.72, 0, time * 70, 0, _k, _k, _k));
            sail.draw();
        }
        if (_age > 0) for (var _i = 0; _i < array_length(cars); _i++)
        {
            var _c = cars[_i], _t = _c.at, _ax = [0, 1, 0, -1][_c.a], _ay = [-1, 0, 1, 0][_c.a], _bx = [0, 1, 0, -1][_c.b], _by = [-1, 0, 1, 0][_c.b];
            var _x = _ax * (1 - _t) * (1 - _t) + _bx * _t * _t, _y = _ay * (1 - _t) * (1 - _t) + _by * _t * _t, _dx = _bx * _t - _ax * (1 - _t), _dy = _by * _t - _ay * (1 - _t), _l = max(0.001, sqrt(_dx * _dx + _dy * _dy));
            var _z = variants[tiles[_c.cell]].tile == 9 ? 0.485 : 0.36;
            matrix_set(matrix_world, matrix_build(((_c.cell mod wide) - (wide - 1) / 2) * 2 + _x - _dy / _l * 0.17, ((_c.cell div wide) - (deep - 1) / 2) * 2 + _y + _dx / _l * 0.17, _z, 0, 0, radtodeg(arctan2(_dy, _dx)) * PG_TURN, _age, _age, _age));
            car_mesh[_c.look].draw();
        }
        matrix_set(matrix_world, matrix_build_identity());
    };
    close = function()
    {
        sail.clean();
        for (var _i = 0; _i < 4; _i++) car_mesh[_i].clean();
    };
    view = function(_t)
    {
        return pg_path([[0, -6, 30, 19, -2, 1, 0], [5.5, 6, 40, 31, 0, 1, 0], [8, 10, 30, 20, 2, 0.5, 0], [11, 13, 18, 10.5, 3, -0.5, 0]], _t);
    };
    stage.half = 34;
    stage.fov = 34;
    stage.sun = [-0.55, 0.32, 0.72];
    stage.lens_most = 0.013;
}
/// matrix_build turns the other way round than the angles of dcos and dsin seen from above
#macro PG_TURN -1

// ---------------------------------------------------------------------------------------------------------------------
// 2. Wave function collapse from a picture: a garden that looks like a small drawing
// ---------------------------------------------------------------------------------------------------------------------
function PgGarden(_seed) : PgScene("A garden from a drawing", "procgen_wfc_create_overlapping: it learns from the small picture", 10) constructor
{
    static _rows = [
        "................",
        "....r...........",
        "...ryr......y...",
        "....r......yry..",
        "....g.......y...",
        "....g.......g...",
        "..r.g.......g...",
        ".ryrgg....ggg...",
        "..r..g....g.....",
        "..g..g....g.....",
        "..gggg....g.....",
        ".....g....g.....",
        "#####g####g#####",
        "################"];
    static _colours = [ #000000, #7a5238, #4fa045, #e8483c, #ffd23e];
    static _signs = ".#gry";
    var _t0 = get_timer(), _sw = 16, _sh = 14, _sample = procgen_buffer_create(_sw * _sh * 4);
    for (var _y = 0; _y < _sh; _y++) for (var _x = 0; _x < _sw; _x++) buffer_poke(_sample, (_y * _sw + _x) * 4, buffer_u32, string_pos(string_char_at(_rows[_y], _x + 1), _signs) - 1);
    var _m = new PgMesh(), _ms = 0;
    done = true;

    // the drawing on its little easel
    static brick = function(_m, _x, _y, _z, _s, _v, _odd)
    {
        var _c = _colours[_v], _d = [0, 0.5, 0.30, 0.44, 0.52][_v];
        _c = merge_colour(_c, _v == 1 ? #a9764c : c_white, _odd * (_v == 1 ? 0.6 : 0.12));
        _m.box(_x, _y - _d * _s, _z, _x + _s, _y + _d * _s, _z + _s, _c, 0.09 * _s);
    };
    var _s = 0.34, _px = -8 * _s, _py = 13.5, _pz = 1.0;
    _m.box(_px - 0.25, _py - 0.5, _pz - 0.25, _px + _sw * _s + 0.25, _py - 0.28, _pz + _sh * _s + 0.25, #f4ead6, 0.05);
    for (var _k = 0; _k < 4; _k++)
    {
        var _a = _k < 2 ? _px - 0.45 : _px - 0.45, _b = _px + _sw * _s + 0.45, _u = _pz - 0.45, _w = _pz + _sh * _s + 0.45;
        if (_k == 0) _m.box(_a, _py - 0.55, _u, _b, _py + 0.12, _u + 0.24, #b77b47, 0.05);
        if (_k == 1) _m.box(_a, _py - 0.55, _w - 0.24, _b, _py + 0.12, _w, #b77b47, 0.05);
        if (_k == 2) _m.box(_a, _py - 0.55, _u + 0.2, _a + 0.24, _py + 0.12, _w - 0.2, #b77b47, 0.05);
        if (_k == 3) _m.box(_b - 0.24, _py - 0.55, _u + 0.2, _b, _py + 0.12, _w - 0.2, #b77b47, 0.05);
    }
    _m.box(_px + 0.2, _py - 0.5, 0, _px + 0.45, _py - 0.2, _pz - 0.2, #b77b47, 0.03);
    _m.box(-_px - 0.45, _py - 0.5, 0, -_px - 0.2, _py - 0.2, _pz - 0.2, #b77b47, 0.03);
    for (var _y = 0; _y < _sh; _y++) for (var _x = 0; _x < _sw; _x++)
    {
        var _v = buffer_peek(_sample, (_y * _sw + _x) * 4, buffer_u32);
        if (_v > 0) brick(_m, _px + _x * _s, _py, _pz + (_sh - 1 - _y) * _s, _s, _v, pg_chance(_seed, _x, _y));
    }
    // three rows of garden, each with its own number
    var _w = 64, _h = 26, _n = _w * _h, _out = procgen_buffer_create(_n * 4), _total = 0;
    for (var _row = 0; _row < 3; _row++)
    {
        var _options = new ProcGenWfcOptions();
        _options.symmetry = 2;
        _options.ground = true;
        var _wfc = procgen_wfc_create_overlapping(_sample, 0, _sw, _sh, _w, _h, _seed + _row, _options), _order = array_create(_n, -1), _last = 0, _status = 0;
        for (var _step = 0; _step < 3000; _step++)
        {
            _status = procgen_wfc_step(_wfc, 1);
            procgen_wfc_read(_wfc, _out, 0);
            for (var _i = 0; _i < _n; _i++)
            {
                var _is = buffer_peek(_out, _i * 4, buffer_u32) != 0xffffffff;
                if (_is && _order[_i] < 0) _order[_i] = _step;
                else if (!_is) _order[_i] = -1;
            }
            _last = _step;
            if (_status >= ProcGenWfcStatus.Done) break;
        }
        done = done && _status == ProcGenWfcStatus.Done;
        procgen_wfc_destroy(_wfc);
        if (_status != ProcGenWfcStatus.Done) continue;
        for (var _i = 0; _i < _n; _i++)
        {
            var _v = buffer_peek(_out, _i * 4, buffer_u32), _x = _i mod _w, _y = _i div _w, _odd = pg_chance(_seed + _row, _x, _y);
            if (_v == 0) continue;
            var _bx = _x - _w / 2, _by = 2 - _row * 5.5, _bz = _h - 1 - _y;
            _m.from(_bx + 0.5, _by, _bz + 0.5, 1.8 + _row * 0.5 + 4.2 * _order[_i] / max(1, _last) + _odd * 0.15);
            brick(_m, _bx, _by, _bz, 1, _v, _odd);
            _total++;
        }
    }
    buffer_delete(_out);
    buffer_delete(_sample);
    array_push(meshes, _m.finish());
    table(#cfe0b4, 0, 130);
    fact = $"{_sw} x {_sh} cells learned, {_total} bricks";
    make_ms = (get_timer() - _t0) / 1000;
    view = function(_t) { return pg_path([[0, -1.6, 24, 4.6, 0, 13, 3.2], [1.4, -1.2, 25, 4.8, 0, 13, 3.3], [3.9, 3, 49, 12, 0, 0, 11], [6, 6, 50, 12, 0, 0, 11], [10, 13, 45, 9, 1, 0, 11]], _t); };
    stage.fov = 36;
    stage.half = 40;
    stage.middle = [0, 2, 8];
    stage.sun = [0.45, 0.72, 0.62];
    stage.low = [1.0, 0.92, 0.78];
    stage.high = [0.36, 0.66, 0.98];
    stage.lens_most = 0.010;
}

// ---------------------------------------------------------------------------------------------------------------------
// 3. Noise: land without an end, made ahead of a paper plane
// ---------------------------------------------------------------------------------------------------------------------
#macro PG_LAND_WIDE 56  // cells in a row
#macro PG_LAND_CELL 1.6
#macro PG_LAND_ROWS 4   // rows of a strip
function PgFlight(_seed) : PgScene("Land without an end", "procgen_noise_fill2: made ahead of the plane, strip by strip", 10) constructor
{
    seed = _seed;
    land = procgen_noise_create(_seed);
    procgen_noise_set_frequency(land, 0.028);
    procgen_noise_set_fractal(land, ProcGenFractal.Fbm, 4, 2, 0.5, 0, 0);
    peaks = procgen_noise_create(_seed + 31);
    procgen_noise_set_frequency(peaks, 0.021);
    procgen_noise_set_fractal(peaks, ProcGenFractal.Ridged, 4, 2, 0.45, 0, 0);
    var _n = (PG_LAND_WIDE + 1) * (PG_LAND_ROWS + 1) * 4;
    a = procgen_buffer_create(_n);
    b = procgen_buffer_create(_n);
    strips = [];
    next = -2;
    cost = 0;
    made = 0;
    static bed = function(_y) { return 9 * dsin(_y * 2.6) + 5 * dsin(_y * 1.1 + 40); };
    static strip = function(_k, _born)
    {
        var _t0 = get_timer(), _m = new PgMesh(), _w = PG_LAND_WIDE + 1, _x0 = -PG_LAND_WIDE / 2 * PG_LAND_CELL, _y0 = _k * PG_LAND_ROWS * PG_LAND_CELL;
        procgen_noise_fill2(land, a, 0, ProcGenFormat.F32, _x0, _y0, PG_LAND_CELL, PG_LAND_CELL, _w, PG_LAND_ROWS + 1);
        procgen_noise_fill2(peaks, b, 0, ProcGenFormat.F32, _x0, _y0, PG_LAND_CELL, PG_LAND_CELL, _w, PG_LAND_ROWS + 1);
        var _px = [], _py = [], _pz = [];
        for (var _j = 0; _j <= PG_LAND_ROWS; _j++) for (var _i = 0; _i < _w; _i++)
        {
            var _y = _y0 + _j * PG_LAND_CELL, _x = _x0 + _i * PG_LAND_CELL, _row = _k * PG_LAND_ROWS + _j;
            var _q = (_j * _w + _i) * 4, _d = abs(_x - bed(_y)), _f = pg_ease((_d - 9) / 24), _g = pg_ease((_d - 2.5) / 5);
            array_push(_pz, -1.5 + _g * 2.7 + _g * buffer_peek(a, _q, buffer_f32) * 1.7 + _f * (4.0 + buffer_peek(a, _q, buffer_f32) * 5 + max(0, buffer_peek(b, _q, buffer_f32) + 0.2) * 14));
            array_push(_px, _x + (pg_chance(seed, _i, _row, 1) - 0.5) * 0.9);
            array_push(_py, _y + (pg_chance(seed, _i, _row, 2) - 0.5) * 0.9);
        }
        for (var _j = 0; _j < PG_LAND_ROWS; _j++) for (var _i = 0; _i < PG_LAND_WIDE; _i++)
        {
            var _o = _j * _w + _i, _row = _k * PG_LAND_ROWS + _j, _turn = pg_chance(seed, _i, _row, 3) > 0.5;
            for (var _t = 0; _t < 2; _t++)
            {
                var _p, _q, _r;
                if (_turn) { _p = _o + (_t ? 1 : 0); _q = _o + (_t ? _w + 1 : 1); _r = _o + _w; }
                else { _p = _o; _q = _o + (_t ? _w + 1 : 1); _r = _o + (_t ? _w : _w + 1); }
                var _mx = (_px[_p] + _px[_q] + _px[_r]) / 3, _my = (_py[_p] + _py[_q] + _py[_r]) / 3, _h = (_pz[_p] + _pz[_q] + _pz[_r]) / 3, _steep = max(_pz[_p], _pz[_q], _pz[_r]) - min(_pz[_p], _pz[_q], _pz[_r]), _odd = pg_chance(seed, _i, _row, 4 + _t), _c;
                if (_h < 0.75) _c = #f0dca0;
                else if (_h > 14 + _odd * 4 && _steep < 3.4) _c = #f7f9fc;
                else if (_steep > 2.3 || _h > 13) _c = merge_colour(#8d8478, #aa9d8a, _odd);
                else _c = merge_colour(merge_colour(#93c653, #5c9c42, clamp(_h / 9, 0, 1)), #c9d25e, _odd * 0.3);
                _m.from(_mx, _my, _h - 7 - _odd * 5, _born < 0 ? -1 : _born + _odd * 0.35 + abs(_mx) * 0.006);
                _m.tri(_px[_p], _py[_p], _pz[_p], _px[_q], _py[_q], _pz[_q], _px[_r], _py[_r], _pz[_r], _c);
                if (_h > 1.4 && _h < 9 && _steep < 1.5 && _odd > 0.45)
                {
                    _m.from(_mx, _my, _h - 0.1, _born < 0 ? -1 : _born + 0.55 + _odd * 0.5);
                    _m.tree(_mx, _my, _h - 0.1, 0.9 + _odd * 0.9, merge_colour(#2f7d45, #5fa83f, frac(_odd * 7)), _h > 4.5, _odd * 360);
                }
            }
        }
        _m.finish();
        made++;
        cost += (get_timer() - _t0) / 1000;
        fact = $"{PG_LAND_WIDE * PG_LAND_ROWS * 2} triangles in a strip, {string_format(cost / made, 1, 1)} ms each with trees, in GML";
        array_push(strips, { place: _y0, mesh: _m });
    };
    go = 8.5;     // metres in a second
    static at = function(_t) { return _t * go; };
    plane = new PgMesh();
    plane.kind = PG_MATT;
    var _white = #fffaf0, _fold = #e2e6ee;
    plane.tri(0, 1.3, 0, -0.95, -0.9, 0.18, -0.13, -0.8, 0.05, _white);
    plane.tri(0, 1.3, 0, 0.95, -0.9, 0.18, 0.13, -0.8, 0.05, _white);
    plane.tri(0, 1.3, 0, -0.13, -0.8, 0.05, 0, -0.85, -0.42, _fold, 5, 0, 0);
    plane.tri(0, 1.3, 0, 0.13, -0.8, 0.05, 0, -0.85, -0.42, _fold, -5, 0, 0);
    plane.finish();
    sea = new PgMesh();
    sea.kind = PG_WATER;
    sea.quad(-60, -30, 0, 60, -30, 0, 60, 140, 0, -60, 140, 0, 0, 0, 1, #2b93c4);
    sea.finish();
    static far = 48; // metres ahead where land is made
    for (; next * PG_LAND_ROWS * PG_LAND_CELL < 34; next++) strip(next, -1);
    update = function(_dt)
    {
        var _y = at(time), _many = 0;
        var _to = min(far, 34 + time * 40);
        while (next * PG_LAND_ROWS * PG_LAND_CELL < _y + _to && _many < 2) { strip(next, time); next++; _many++; }
        while (array_length(strips) > 0 && strips[0].place < _y - 26) { strips[0].mesh.clean(); array_shift(strips); }
    };
    static side = function(_y) { return bed(_y) * 0.8 + 1.5 * dsin(_y * 5); };
    solid = function()
    {
        var _y = at(time);
        for (var _i = 0; _i < array_length(strips); _i++) strips[_i].mesh.draw();
        matrix_set(matrix_world, matrix_build(0, _y, 0, 0, 0, 0, 1, 1, 1));
        sea.draw();
        var _py = _y + 11, _lean = (side(_py + 2) - side(_py)) * 14;
        matrix_set(matrix_world, matrix_build(side(_py), _py, 6.6 + 0.5 * dsin(time * 80), dsin(time * 80) * 5, -_lean, (side(_py + 1) - side(_py)) * 40, 1.25, 1.25, 1.25));
        plane.draw();
        matrix_set(matrix_world, matrix_build_identity());
    };
    view = function(_t)
    {
        var _y = at(_t);
        stage.middle = [0, _y + 34, 4];
        stage.focus = 14;
        return [side(_y + 6) * 0.6 + 1.5, _y - 3, 12.5 + dsin(_t * 25) * 0.6, side(_y + 16) * 0.75, _y + 17, 4.4];
    };
    close = function()
    {
        for (var _i = 0; _i < array_length(strips); _i++) strips[_i].mesh.clean();
        plane.clean();
        sea.clean();
        buffer_delete(a);
        buffer_delete(b);
        procgen_noise_destroy(land);
        procgen_noise_destroy(peaks);
    };
    stage.half = 48;
    stage.fov = 50;
    stage.sun = [-0.62, 0.35, 0.60];
    stage.haze = [36, 110];
    stage.low = [1.05, 0.93, 0.80];
    stage.high = [0.30, 0.58, 0.95];
    stage.lens = 0.5;
    stage.lens_most = 0.007;
    stage.grow_time = 0.8;
    stage.dark_reach = 1.6;
}

// ---------------------------------------------------------------------------------------------------------------------
// 4. Points: scattered, joined, and every one with its own stone
// ---------------------------------------------------------------------------------------------------------------------
function PgStones(_seed) : PgScene("Points, threads, stones", "procgen_poisson, procgen_delaunay_create, procgen_delaunay_voronoi", 10.5) constructor
{
    var _t0 = get_timer(), _w = 42, _h = 26, _room = procgen_poisson_capacity(_w, _h, 1.75), _p = procgen_buffer_create(_room * 8);
    count = procgen_poisson(_p, 0, -_w / 2, -_h / 2, _w, _h, 1.75, _seed, 30, false);
    points = [];
    for (var _i = 0; _i < count; _i++)
    {
        var _x = buffer_peek(_p, _i * 8, buffer_f32), _y = buffer_peek(_p, _i * 8 + 4, buffer_f32);
        array_push(points, [_x, _y, 0.2 + 1.5 * pg_chance(_seed, _i, 0) + point_distance(0, 0, _x, _y) * 0.02]);
    }
    var _net = procgen_delaunay_create(_p, 0, count), _info = procgen_delaunay_info(_net), _edges = procgen_buffer_create(_info.edges * 8);
    procgen_delaunay_read_edges(_net, _edges, 0);
    var _m = new PgMesh();
    // threads, from the middle outwards
    _m.kind = PG_LAMP;
    _m.glow = 0.10;
    for (var _i = 0; _i < _info.edges; _i++)
    {
        var _a = points[buffer_peek(_edges, _i * 8, buffer_u32)], _b = points[buffer_peek(_edges, _i * 8 + 4, buffer_u32)], _l = point_distance(_a[0], _a[1], _b[0], _b[1]);
        if (_l > 6) continue;
        var _near = point_distance(0, 0, _a[0], _a[1]) < point_distance(0, 0, _b[0], _b[1]) ? _a : _b, _far = _near == _a ? _b : _a, _d = point_distance(0, 0, _near[0], _near[1]);
        _m.from(_near[0], _near[1], 0.30, 2.5 + _d * 0.045);
        _m.gone = 5.3 + _d * 0.055;
        var _nx = -(_far[1] - _near[1]) / _l * 0.045, _ny = (_far[0] - _near[0]) / _l * 0.045;
        _m.quad(_near[0] + _nx, _near[1] + _ny, 0.32, _near[0] - _nx, _near[1] - _ny, 0.32, _far[0] - _nx, _far[1] - _ny, 0.32, _far[0] + _nx, _far[1] + _ny, 0.32, 0, 0, 1, #ffb648);
    }
    _m.gone = 0;
    _m.glow = 0;
    // stones: the cells around the points
    var _cells = procgen_delaunay_voronoi(_net, -_w / 2 - 1, -_h / 2 - 1, _w + 2, _h + 2), _path = procgen_buffer_create(8 * 64), _noise = procgen_noise_create(_seed + 5);
    procgen_noise_set_frequency(_noise, 0.055);
    static _ramp = [ #1f5f7d, #2c93a0, #57bfa6, #a6d98f, #f2dd8b, #f5a65f, #e8674e];
    for (var _i = 0; _i < count; _i++)
    {
        var _n = procgen_shape_path_size(_cells, _i);
        if (_n < 3 || _n > 64) continue;
        procgen_shape_read_path(_cells, _i, _path, 0);
        var _q = [];
        for (var _k = 0; _k < _n * 2; _k++) array_push(_q, buffer_peek(_path, _k * 4, buffer_f32));
        var _x = points[_i][0], _y = points[_i][1], _v = clamp(procgen_noise_get2(_noise, _x, _y) * 0.62 + 0.5, 0, 1), _d = point_distance(0, 0, _x, _y), _c = _v * 5.99;
        _m.kind = PG_STONE;
        _m.from(_x, _y, 0, 4.6 + _d * 0.055 + pg_chance(_seed, _i, 3) * 0.15);
        _m.stone(_q, _x, _y, 0, 0.8 + _v * _v * 5.2, merge_colour(_ramp[floor(_c)], _ramp[floor(_c) + 1], frac(_c)), 0.05, 0.14);
    }
    array_push(meshes, _m.finish());
    fact = $"{count} points, {_info.edges} threads, {_info.triangles} triangles";
    procgen_noise_destroy(_noise);
    procgen_shape_destroy(_cells);
    procgen_delaunay_destroy(_net);
    buffer_delete(_p);
    buffer_delete(_edges);
    buffer_delete(_path);
    make_ms = (get_timer() - _t0) / 1000;
    table(#d8c2a6, 0, 190);
    ball = new PgMesh();
    ball.kind = PG_SMOOTH;
    ball.ball(0, 0, 0.3, 0.3, #f4583e, 14, 8, true);
    ball.finish();
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        if (time < 7.5) for (var _i = 0; _i < count; _i++)
        {
            // each ball falls and bounces twice
            var _p = points[_i], _t = time - _p[2], _z = 0;
            if (_t < 0) continue;
            if (_t < 0.6) _z = 9 * (1 - _t * _t / 0.36);
            else if (_t < 0.95) { var _u = (_t - 0.6) / 0.35; _z = 4 * 0.9 * _u * (1 - _u); }
            else if (_t < 1.15) { var _u = (_t - 0.95) / 0.20; _z = 4 * 0.25 * _u * (1 - _u); }
            matrix_set(matrix_world, matrix_build(_p[0], _p[1], _z, 0, 0, 0, 1, 1, 1));
            ball.draw();
        }
        matrix_set(matrix_world, matrix_build_identity());
        stage.wave = [0.30 * pg_ease((time - 6.6) / 1.2), 3.2];
    };
    close = function() { ball.clean(); };
    view = function(_t) { return pg_path([[0, -9, 26, 24, -1, 0, 0], [4.4, 0, 31, 26, 0, 0, 0], [7, 9, 31, 21, 0, 0.5, 1], [10.5, 16, 24, 13, 0.5, 0.5, 1.2]], _t); };
    stage.sun = [-0.58, 0.20, 0.66];
    stage.fov = 36;
    stage.half = 32;
    stage.low = [1.04, 0.90, 0.76];
    stage.high = [0.55, 0.70, 0.86];
    stage.grow_time = 0.7;
}

// ---------------------------------------------------------------------------------------------------------------------
// 5. Shapes: ground that breaks where the bombs fall
// ---------------------------------------------------------------------------------------------------------------------
function PgGround(_seed) : PgScene("Ground that breaks", "procgen_shape_boolean: a hole for every bomb, and new triangles in the same frame", 10) constructor
{
    seed = _seed;
    half_deep = 3.2;
    static top = function(_x) { var _q = 57.29578; return 8.6 + 1.5 * dsin((_x * 0.23 + 0.6) * _q) + 0.7 * dsin((_x * 0.51 + 2.0) * _q) + 0.25 * dsin(_x * 1.3 * _q); }; // the shader has the same line
    var _p = procgen_buffer_create(8 * 140), _n = 0;
    static _push = function(_b, _i, _x, _z) { buffer_poke(_b, _i * 8, buffer_f32, _x); buffer_poke(_b, _i * 8 + 4, buffer_f32, _z); };
    _push(_p, _n++, 20, 0);
    _push(_p, _n++, -20, 0);
    for (var _i = 0; _i <= 100; _i++) _push(_p, _n++, -20 + _i * 0.4, top(-20 + _i * 0.4));
    ground = procgen_shape_create();
    procgen_shape_add_path(ground, _p, 0, _n);
    buffer_delete(_p);
    body = undefined;
    cost = 0;
    worst = 0;
    triangles = 0;
    static rebuild = function()
    {
        if (body != undefined) body.clean();
        var _m = new PgMesh(), _d = half_deep;
        _m.kind = PG_EARTH;
        triangles = max(0, procgen_shape_triangle_count(ground, false));
        var _b = procgen_buffer_create(max(1, triangles) * 24);
        procgen_shape_read_triangles(ground, false, _b, 0);
        for (var _i = 0; _i < triangles * 3; _i++) _m.put(buffer_peek(_b, _i * 8, buffer_f32), _d, buffer_peek(_b, _i * 8 + 4, buffer_f32), 0, 1, 0, c_white);
        buffer_delete(_b);
        for (var _k = 0; _k < procgen_shape_path_count(ground); _k++)
        {
            var _n = procgen_shape_path_size(ground, _k), _q = procgen_buffer_create(_n * 8);
            procgen_shape_read_path(ground, _k, _q, 0);
            var _s = procgen_shape_path_area(ground, _k);
            for (var _i = 0; _i < _n; _i++)
            {
                var _j = (_i + 1) mod _n, _ax = buffer_peek(_q, _i * 8, buffer_f32), _az = buffer_peek(_q, _i * 8 + 4, buffer_f32), _bx = buffer_peek(_q, _j * 8, buffer_f32), _bz = buffer_peek(_q, _j * 8 + 4, buffer_f32);
                var _nx = _bz - _az, _nz = _ax - _bx, _l = max(0.0001, sqrt(_nx * _nx + _nz * _nz));
                _nx /= _l;
                _nz /= _l;
                if (procgen_shape_contains(ground, (_ax + _bx) / 2 + _nx * 0.02, (_az + _bz) / 2 + _nz * 0.02)) { _nx = -_nx; _nz = -_nz; }
                _m.quad(_ax, _d, _az, _bx, _d, _bz, _bx, -_d, _bz, _ax, -_d, _az, _nx, 0, _nz, c_white);
            }
            buffer_delete(_q);
        }
        body = _m.finish(false);
    };
    rebuild();
    // when and where they fall, and how big the holes are
    plan = [[0.35, -9, 2.3], [1.15, 6.5, 2.4], [1.9, -2, 2.6], [2.6, 12.5, 2.2], [3.2, -13.5, 2.5], [3.8, 3.5, 2.7], [4.4, -6.5, 2.9], [4.9, 9.5, 2.8], [5.4, 0.5, 3.0], [5.9, -11, 2.8], [6.4, 6, 3.2], [7.1, -3.5, 4.6]];
    planned = 0;
    bombs = [];
    bits = [];
    flashes = [];
    bomb = new PgMesh();
    bomb.kind = PG_SMOOTH;
    bomb.ball(0, 0, 0, 0.62, #2c2f3c, 18, 10, true);
    bomb.kind = PG_MATT;
    bomb.tube(0, 0, 0.5, 0.78, 0.2, 0.2, #7d828f, 10);
    bomb.kind = PG_LAMP;
    bomb.glow = 0.9;
    bomb.ball(0, 0, 0.95, 0.13, #ffb040, 6, 4);
    bomb.finish();
    bit = [];
    static _browns = [ #8a5b3a, #6d4630, #57823a, #a08c7a];
    for (var _i = 0; _i < 4; _i++) { var _m = new PgMesh(); _m.box(-0.5, -0.5, -0.5, 0.5, 0.5, 0.5, _browns[_i], 0.12); array_push(bit, _m.finish()); }
    fire = new PgMesh();
    fire.kind = PG_LAMP;
    fire.glow = 0.75;
    fire.ball(0, 0, 0, 1, #ffbe55, 12, 7, true);
    fire.finish();
    puff = new PgMesh();
    puff.ball(0, 0, 0, 1, #f3e4d2, 9, 6);
    puff.finish();
    static hole = function(_x, _z, _r)
    {
        var _t0 = get_timer(), _b = procgen_buffer_create(8 * 26), _c = procgen_shape_create();
        for (var _i = 0; _i < 26; _i++)
        {
            var _a = _i * 360 / 26, _q = _r * (0.90 + 0.2 * pg_chance(seed, _i, floor(_x * 7), 3));
            _push(_b, _i, _x + dcos(_a) * _q, _z + dsin(_a) * _q);
        }
        procgen_shape_add_path(_c, _b, 0, 26);
        buffer_delete(_b);
        var _new = procgen_shape_boolean(ground, _c, ProcGenBoolean.Difference, ProcGenFill.NonZero);
        procgen_shape_destroy(ground);
        procgen_shape_destroy(_c);
        ground = _new;
        // what no longer stands on anything falls to pieces
        for (var _k = procgen_shape_path_count(ground) - 1; _k >= 0; _k--)
        {
            if (procgen_shape_path_area(ground, _k) <= 0) continue;
            var _n = procgen_shape_path_size(ground, _k), _q = procgen_buffer_create(_n * 8), _low = 100, _mx = 0, _mz = 0;
            procgen_shape_read_path(ground, _k, _q, 0);
            for (var _i = 0; _i < _n; _i++) { var _pz = buffer_peek(_q, _i * 8 + 4, buffer_f32); _low = min(_low, _pz); _mz += _pz / _n; _mx += buffer_peek(_q, _i * 8, buffer_f32) / _n; }
            if (_low > 0.05)
            {
                var _piece = procgen_shape_create(), _area = procgen_shape_path_area(ground, _k);
                procgen_shape_add_path(_piece, _q, 0, _n);
                _new = procgen_shape_boolean(ground, _piece, ProcGenBoolean.Difference, ProcGenFill.NonZero);
                procgen_shape_destroy(ground);
                procgen_shape_destroy(_piece);
                ground = _new;
                burst(_mx, _mz, sqrt(_area) * 0.5, min(24, ceil(_area * 3)), 2);
            }
            buffer_delete(_q);
        }
        rebuild();
        cost = (get_timer() - _t0) / 1000;
        worst = max(worst, cost);
        fact = $"{triangles} triangles in front; hole, cut and new mesh in {string_format(cost, 1, 1)} ms (most of it in GML)";
    };
    static burst = function(_x, _z, _r, _n, _force)
    {
        for (var _i = 0; _i < _n; _i++)
        {
            var _k = array_length(bits) + _i * 3, _a = 25 + 130 * pg_chance(seed, _k, 1, 4), _v = _force * (0.5 + pg_chance(seed, _k, 2, 4)), _u = pg_chance(seed, _k, 3, 4) * 2 - 1;
            array_push(bits, { x: _x + dcos(_a) * _r * 0.6, y: _u * half_deep * 0.9, z: _z + dsin(_a) * _r * 0.4, u: dcos(_a) * _v, v: _u * 3 + 1.5, w: dsin(_a) * _v * 1.25, size: 0.20 + 0.50 * pg_chance(seed, _k, 5, 4), look: floor(pg_chance(seed, _k, 6, 4) * 3.99), turn: _k * 40, age: 0, still: false });
        }
    };
    update = function(_dt)
    {
        while (planned < array_length(plan) && time >= plan[planned][0]) { array_push(bombs, { x: plan[planned][1], z: 19, w: -4, size: plan[planned][2], at: planned }); planned++; }
        for (var _i = array_length(bombs) - 1; _i >= 0; _i--)
        {
            var _b = bombs[_i];
            _b.w -= 26 * _dt;
            _b.z += _b.w * _dt;
            if (_b.z < 0.6 || procgen_shape_contains(ground, _b.x, _b.z - 0.6))
            {
                hole(_b.x, _b.z - 0.9, _b.size);
                burst(_b.x, _b.z, _b.size, 26 + round(_b.size * 6), 8 + _b.size * 1.3);
                array_push(flashes, { x: _b.x, z: _b.z - 0.5, size: _b.size, age: 0 });
                array_delete(bombs, _i, 1);
            }
        }
        for (var _i = array_length(flashes) - 1; _i >= 0; _i--) { flashes[_i].age += _dt; if (flashes[_i].age > 1.1) array_delete(flashes, _i, 1); }
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _b = bits[_i];
            _b.age += _dt;
            if (_b.age > 3.4) { array_delete(bits, _i, 1); continue; }
            if (_b.still) continue;
            _b.w -= 24 * _dt;
            _b.x += _b.u * _dt;
            _b.y += _b.v * _dt;
            _b.z += _b.w * _dt;
            _b.turn += 420 * _dt;
            if (_b.w < 0 && (_b.z < _b.size * 0.5 || (abs(_b.y) < half_deep && procgen_shape_contains(ground, _b.x, _b.z - _b.size * 0.5))))
            {
                if (_b.w < -5) { _b.w *= -0.3; _b.u *= 0.5; _b.v *= 0.5; _b.z += 0.05; }
                else _b.still = true;
            }
        }
    };
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        body.draw();
        for (var _i = 0; _i < array_length(bombs); _i++) { var _b = bombs[_i]; matrix_set(matrix_world, matrix_build(_b.x, 0.4, _b.z, 0, dsin(time * 200 + _i * 90) * 14, 0, 1.15, 1.15, 1.15)); bomb.draw(); }
        for (var _i = 0; _i < array_length(bits); _i++) { var _b = bits[_i], _s = _b.size * (1 - pg_ease((_b.age - 2.8) / 0.6)); matrix_set(matrix_world, matrix_build(_b.x, _b.y, _b.z, _b.turn, _b.turn * 0.7, 0, _s, _s, _s)); bit[_b.look].draw(); }
        for (var _i = 0; _i < array_length(flashes); _i++)
        {
            var _f = flashes[_i], _s = _f.size * (0.5 + 0.9 * (1 - power(1 - clamp(_f.age / 0.16, 0, 1), 2))) * (1 - pg_ease((_f.age - 0.12) / 0.16));
            if (_s > 0.01) { matrix_set(matrix_world, matrix_build(_f.x, 0.5, _f.z, 0, 0, 0, _s, _s, _s)); fire.draw(); }
            for (var _k = 0; _k < 7; _k++)
            {
                var _a = _k * 51 + _f.x * 40, _q = 1 - power(1 - clamp(_f.age / 1.1, 0, 1), 3), _r = _f.size * (0.4 + 0.75 * _q), _t = _f.size * 0.36 * pg_ease(_f.age / 0.12) * (1 - pg_ease((_f.age - 0.25) / 0.85));
                if (_t < 0.01) continue;
                matrix_set(matrix_world, matrix_build(_f.x + dcos(_a) * _r, 1.2 + dsin(_a * 3) * 1.5, _f.z + abs(dsin(_a)) * _r + _q * 1.4, _a, _a * 2, 0, _t, _t, _t));
                puff.draw();
            }
        }
        matrix_set(matrix_world, matrix_build_identity());
    };
    lamps = function() { for (var _i = 0; _i < array_length(flashes); _i++) { var _f = flashes[_i]; pg_glow(_f.x, 0, _f.size * 4, #ffa050, max(0, 1 - _f.age * 4)); } };
    close = function()
    {
        procgen_shape_destroy(ground);
        body.clean();
        bomb.clean();
        fire.clean();
        puff.clean();
        for (var _i = 0; _i < 4; _i++) bit[_i].clean();
    };
    table(#e6cfb0, 0, 120);
    view = function(_t) { return pg_path([[0, -9, 35, 15, -1.5, 0, 5.4], [5, 3, 36, 14, 0, 0, 5.0], [10, 11, 31, 12, -0.5, 0, 4.0]], _t); };
    stage.fov = 36;
    stage.half = 32;
    stage.middle = [0, 0, 6];
    stage.sun = [-0.42, 0.62, 0.66];
    stage.lamps = 6;
    stage.field = [0, 0, 40, 40];
    stage.low = [1.06, 0.84, 0.66];
    stage.high = [0.40, 0.68, 0.94];
    stage.lens_most = 0.006;
}

// ---------------------------------------------------------------------------------------------------------------------
// 6. Dungeons: rooms, corridors and doors, and the way through them
// ---------------------------------------------------------------------------------------------------------------------
function PgDungeon(_seed) : PgScene("A dungeon and the way through it", "procgen_dungeon_create, procgen_grid_distances", 11) constructor
{
    var _t0 = get_timer(), _options = new ProcGenDungeonOptions();
    wide = 59;
    deep = 35;
    _options.rooms = 15;
    _options.min_size = 5;
    _options.max_size = 11;
    var _d = procgen_dungeon_create(wide, deep, _seed, _options), _info = procgen_dungeon_info(_d), _n = wide * deep;
    grid = procgen_buffer_create(_n);
    procgen_dungeon_read(_d, grid, 0);
    var _start = procgen_dungeon_room(_d, _info.start_room), _end = procgen_dungeon_room(_d, _info.end_room), _sx = _start.x + _start.width div 2, _sy = _start.y + _start.height div 2, _ex = _end.x + _end.width div 2, _ey = _end.y + _end.height div 2;
    var _far = procgen_buffer_create(_n * 4), _most = procgen_grid_distances(grid, 0, wide, deep, _sx, _sy, false, _far, 0);
    var _ms = (get_timer() - _t0) / 1000;
    fact = $"{_info.rooms} rooms, {_info.links} corridors, the way in {string_format(_ms, 1, 1)} ms";
    static far_at = function(_b, _x, _y) { return _x < 0 || _y < 0 || _x >= wide || _y >= deep ? -1 : buffer_peek(_b, (_y * wide + _x) * 4, buffer_s32); };
    static cell = function(_x, _y) { return _x < 0 || _y < 0 || _x >= wide || _y >= deep ? 0 : buffer_peek(grid, _y * wide + _x, buffer_u8); };
    var _m = new PgMesh(), _ox = -wide / 2, _oy = -deep / 2, _pace = 3.6 / max(1, _most);
    for (var _y = -1; _y <= deep; _y++) for (var _x = -1; _x <= wide; _x++)
    {
        var _c = cell(_x, _y), _odd = pg_chance(_seed, _x, _y), _k = far_at(_far, _x, _y);
        if (_c == ProcGenCell.Wall)
        {
            // a wall only where there is something behind it
            var _best = 100000;
            for (var _v = -1; _v <= 1; _v++) for (var _u = -1; _u <= 1; _u++) { var _q = far_at(_far, _x + _u, _y + _v); if (_q >= 0) _best = min(_best, _q); }
            if (_best == 100000) continue;
            _m.from(_ox + _x + 0.5, _oy + _y + 0.5, 0, 0.4 + _best * _pace + 0.12);
            _m.box(_ox + _x, _oy + _y, 0, _ox + _x + 1, _oy + _y + 1, 1.35 + _odd * 0.16, merge_colour(#8791ae, #a3adc6, _odd), 0.07, merge_colour(#5a6384, #6c7596, _odd));
        }
        else
        {
            var _col = _c == ProcGenCell.Floor ? merge_colour(#d6bf98, #c4aa82, _odd) : merge_colour(#a99a88, #978877, _odd);
            _m.from(_ox + _x + 0.5, _oy + _y + 0.5, -0.2, 0.4 + max(0, _k) * _pace);
            _m.box(_ox + _x + 0.015, _oy + _y + 0.015, -0.2, _ox + _x + 0.985, _oy + _y + 0.985, 0.02 + _odd * 0.03, _col, 0.04);
            if (_c == ProcGenCell.Door)
            {
                var _across = cell(_x - 1, _y) == 0 && cell(_x + 1, _y) == 0; // walls left and right
                var _cx = _ox + _x + 0.5, _cy = _oy + _y + 0.5;
                for (var _w = -1; _w <= 1; _w += 2)
                {
                    var _px = _cx + (_across ? _w * 0.42 : 0), _py = _cy + (_across ? 0 : _w * 0.42);
                    _m.box(_px - 0.1, _py - 0.1, 0, _px + 0.1, _py + 0.1, 1.55, #9a6238, 0.03);
                }
                if (_across) _m.box(_cx - 0.55, _cy - 0.12, 1.5, _cx + 0.55, _cy + 0.12, 1.75, #b87a48, 0.04);
                else _m.box(_cx - 0.12, _cy - 0.55, 1.5, _cx + 0.12, _cy + 0.55, 1.75, #b87a48, 0.04);
            }
        }
    }
    // fires in the corners of the rooms
    fires = [];
    for (var _i = 0; _i < _info.rooms; _i++)
    {
        var _r = procgen_dungeon_room(_d, _i);
        for (var _k = 0; _k < 4; _k++)
        {
            if (min(_r.width, _r.height) < 6 && (_k == 1 || _k == 3)) continue;
            var _cx = _r.x + ((_k == 1 || _k == 2) ? _r.width - 1 : 0), _cy = _r.y + (_k >= 2 ? _r.height - 1 : 0), _x = _ox + _cx + 0.5, _y = _oy + _cy + 0.5, _born = 0.7 + max(0, far_at(_far, _cx, _cy)) * _pace;
            if (cell(_cx, _cy) != ProcGenCell.Floor) continue;
            _m.kind = PG_MATT;
            _m.glow = 0;
            _m.from(_x, _y, 0, _born);
            _m.tube(_x, _y, 0, 0.7, 0.10, 0.07, #4a4650, 6);
            _m.tube(_x, _y, 0.62, 0.86, 0.12, 0.26, #5b5563, 8);
            _m.kind = PG_LAMP;
            _m.glow = 0.7;
            _m.tube(_x, _y, 0.84, 1.40, 0.19, 0, #ff9a3a, 6, _i * 20);
            _m.glow = 1;
            _m.tube(_x, _y, 0.84, 1.18, 0.12, 0, #ffd980, 6, _i * 20);
            array_push(fires, [_x, _y, _born, _i * 40 + _k * 70]);
        }
        // things to find in the rooms
        _m.kind = PG_MATT;
        _m.glow = 0;
        if (_i != _info.end_room && _i != _info.start_room)
        {
            var _what = floor(pg_chance(_seed, _i, 77) * 3), _cx = _ox + _r.x + _r.width / 2, _cy = _oy + _r.y + _r.height / 2;
            _m.from(_cx, _cy, 0, 0.75 + max(0, far_at(_far, _r.x + _r.width div 2, _r.y + _r.height div 2)) * _pace);
            if (_what == 0) { _m.kind = PG_MATT; _m.tube(_cx, _cy, 0, 0.35, 1.15, 1.05, #8f98b2, 12); _m.kind = PG_LAMP; _m.glow = 0.12; _m.tube(_cx, _cy, 0.3, 0.38, 0.9, 0.9, #35d0e8, 12); array_push(fires, [_cx, _cy, 1.1 + max(0, far_at(_far, _r.x + _r.width div 2, _r.y + _r.height div 2)) * _pace, -1]); }
            if (_what == 1) for (var _k = 0; _k < 4; _k++) { var _qx = _cx + dcos(_k * 90 + 45) * 1.5, _qy = _cy + dsin(_k * 90 + 45) * 1.2; _m.box(_qx - 0.3, _qy - 0.3, 0, _qx + 0.3, _qy + 0.3, 0.22, #a7b0c8, 0.05); _m.tube(_qx, _qy, 0.2, 1.8, 0.2, 0.17, #b7c0d6, 8); }
            if (_what == 2) { _m.box(_cx - 1.4, _cy - 0.5, 0.45, _cx + 1.4, _cy + 0.5, 0.6, #a56c3e, 0.04); for (var _k = 0; _k < 4; _k++) _m.box(_cx + (_k & 1 ? 1.1 : -1.3), _cy + (_k & 2 ? 0.25 : -0.45), 0, _cx + (_k & 1 ? 1.3 : -1.1), _cy + (_k & 2 ? 0.45 : -0.25), 0.46, #7c4d2b, 0.02); }
            _m.kind = PG_MATT;
            _m.glow = 0;
        }
    }
    // treasure at the end
    chest_x = _ox + _ex + 0.5;
    chest_y = _oy + _ey + 0.5;
    _m.from(chest_x, chest_y, 0, 0.8 + max(0, far_at(_far, _ex, _ey)) * _pace);
    _m.tube(chest_x, chest_y, 0, 0.22, 1.5, 1.35, #c4a4dc, 14);
    _m.box(chest_x - 0.6, chest_y - 0.4, 0.2, chest_x + 0.6, chest_y + 0.4, 0.75, #b06a34, 0.05);
    _m.box(chest_x - 0.64, chest_y - 0.10, 0.2, chest_x - 0.40, chest_y + 0.42, 0.78, #f2c04a, 0.03);
    _m.box(chest_x + 0.40, chest_y - 0.10, 0.2, chest_x + 0.64, chest_y + 0.42, 0.78, #f2c04a, 0.03);
    for (var _k = 0; _k < 14; _k++) { var _u = (pg_chance(_seed, _k, 5) - 0.5) * 0.95, _v = (pg_chance(_seed, _k, 6) - 0.5) * 0.6; _m.ball(chest_x + _u, chest_y + _v, 0.78 + (0.5 - abs(_u)) * 0.25, 0.13, #ffce3e, 7, 4); }
    array_push(meshes, _m.finish());
    // from the treasure back to the start, always one step nearer
    way = [[_ex, _ey]];
    var _x = _ex, _y = _ey;
    for (var _i = far_at(_far, _ex, _ey); _i > 0; _i--)
    {
        var _dx = 0, _dy = 0;
        for (var _k = 0; _k < 4; _k++) { var _u = [1, 0, -1, 0][_k], _v = [0, 1, 0, -1][_k]; if (far_at(_far, _x + _u, _y + _v) == _i - 1) { _dx = _u; _dy = _v; break; } }
        _x += _dx;
        _y += _dy;
        array_insert(way, 0, [_x, _y]);
    }
    for (var _i = 0; _i < array_length(way); _i++) way[_i] = [_ox + way[_i][0] + 0.5, _oy + way[_i][1] + 0.5];
    if (array_length(way) > 3) array_resize(way, array_length(way) - 1); // stops before the chest
    procgen_dungeon_destroy(_d);
    buffer_delete(_far);
    make_ms = (get_timer() - _t0) / 1000;
    set_off = 4.3;
    arrive = 9.8;
    table(#39405e, -0.2, 90);
    hero = new PgMesh();
    hero.kind = PG_SMOOTH;
    hero.ball(0, 0, 0.42, 0.33, #3f8ff0, 14, 9, true, 1.25);
    hero.ball(0, 0, 0.92, 0.25, #ffd9b8, 14, 8, true);
    hero.tube(0, 0, 0.98, 1.42, 0.29, 0, #f0523c, 12);
    hero.kind = PG_LAMP;
    hero.glow = 0.7;
    hero.ball(0.42, 0.1, 0.62, 0.12, #ffe08a, 8, 5, true);
    hero.finish();
    trail = [];
    mark = new PgMesh();
    mark.kind = PG_LAMP;
    mark.glow = 0.25;
    mark.ball(0, 0, 0.16, 0.13, #ffe27a, 8, 5, true);
    mark.finish();
    static place = function(_f)
    {
        _f = clamp(_f, 0, array_length(way) - 1.001);
        var _i = floor(_f), _a = way[_i], _b = way[min(_i + 1, array_length(way) - 1)], _q = frac(_f);
        return [lerp(_a[0], _b[0], _q), lerp(_a[1], _b[1], _q)];
    };
    static gone_by = function(_t) { var _q = clamp((_t - set_off) / (arrive - set_off), 0, 1); return lerp(_q, pg_ease(_q), 0.5) * (array_length(way) - 1); };
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        var _f = gone_by(time), _p = place(_f), _q = place(_f + 0.6), _n = array_length(way), _in = pg_ease((time - 0.6) / 0.4);
        // the way, dotted ahead of the hero
        for (var _i = ceil(_f + 0.8); _i < _n; _i++)
        {
            var _s = pg_ease((time - 3.6 - _i / _n * 0.7) / 0.25);
            if (_s <= 0) continue;
            matrix_set(matrix_world, matrix_build(way[_i][0], way[_i][1], 0.10 * dsin(time * 260 - _i * 40), 0, 0, 0, _s, _s, _s));
            mark.draw();
        }
        var _hop = 0;
        if (time >= arrive) _hop = abs(dsin((time - arrive) * 400)) * 0.5;
        else if (time > set_off) _hop = abs(dsin(_f * 90)) * 0.28;
        matrix_set(matrix_world, matrix_build(_p[0], _p[1], _hop, 0, 0, radtodeg(arctan2(_q[1] - _p[1], _q[0] - _p[0])) * PG_TURN, _in * 1.2, _in * 1.2, _in * 1.2));
        hero.draw();
        matrix_set(matrix_world, matrix_build_identity());
    };
    lamps = function()
    {
        for (var _i = 0; _i < array_length(fires); _i++)
        {
            var _f = fires[_i], _a = pg_ease((time - _f[2] - 0.2) / 0.4);
            if (_a <= 0) continue;
            if (_f[3] < 0) pg_glow(_f[0], _f[1], 4, #20a8d0, 0.55 * _a);
            else pg_glow(_f[0], _f[1], 6.2, #ff8a30, _a * (0.78 + 0.08 * dsin(time * 700 + _f[3]) + 0.06 * dsin(time * 1130 + _f[3] * 3)));
        }
        var _p = place(gone_by(time));
        pg_glow(_p[0], _p[1], 5, #ffc070, 0.5 * pg_ease((time - 0.6) / 0.4));
        pg_glow(chest_x, chest_y, 5, #ffc850, 0.30 * pg_ease((time - 4.2) / 0.6) + 0.35 * pg_ease((time - arrive) / 0.3));
    };
    close = function() { buffer_delete(grid); hero.clean(); mark.clean(); };
    view = function(_t)
    {
        var _p = place(gone_by(_t)), _k = pg_ease((_t - 4.0) / 1.8), _s = way[0], _a = pg_ease(_t / 4);
        var _wide_x = lerp(_s[0] * 0.75, 0, _a), _wide_y = lerp(_s[1] * 0.75, 1, _a), _up = lerp(20, 39, _a);
        // smooth: the middle of where the hero was and will be
        var _qx = 0, _qy = 0;
        for (var _i = -6; _i <= 6; _i++) { var _q = place(gone_by(_t + _i * 0.12)); _qx += _q[0] / 13; _qy += _q[1] / 13; }
        return [lerp(_wide_x + 2, _qx + 2.5, _k), lerp(_wide_y + _up * 0.62, _qy + 11.5, _k), lerp(_up, 15.5, _k), lerp(_wide_x, _qx, _k), lerp(_wide_y, _qy, _k), 0];
    };
    stage.fov = 40;
    stage.half = 36;
    stage.sun = [-0.5, 0.35, 0.72];
    stage.sun_colour = [0.50, 0.62, 1.05];
    stage.sky_colour = [0.16, 0.20, 0.42];
    stage.ground_colour = [0.10, 0.09, 0.16];
    stage.low = [0.055, 0.070, 0.16];
    stage.high = [0.03, 0.04, 0.10];
    stage.lamps = 3.0;
    stage.field = [0, 0, 32, 32];
    stage.bright = 0.85;
    stage.glow = 1.0;
    stage.grow_time = 0.5;
}

// ---------------------------------------------------------------------------------------------------------------------
// 7. Caves: noise that becomes rock, one pass of smoothing after another
// ---------------------------------------------------------------------------------------------------------------------
function PgCave(_seed) : PgScene("From noise to a cave", "procgen_cave: the same number with more and more smoothing", 10.5) constructor
{
    var _t0 = get_timer(), _w = 66, _h = 40, _n = _w * _h, _stages = 6, _grids = [], _when = [0, 1.7, 2.6, 3.5, 4.4, 5.3];
    for (var _s = 0; _s < _stages; _s++)
    {
        var _g = procgen_buffer_create(_n), _o = new ProcGenCaveOptions();
        _o.fill = 0.46;
        _o.iterations = [0, 1, 2, 3, 5, 5][_s];
        _o.border = 1;
        if (_s < _stages - 1) { _o.min_floor = 0; _o.min_wall = 0; _o.connect = false; } // the last one: small holes filled, tunnels dug
        var _floor = procgen_cave(_g, 0, _w, _h, _seed, _o);
        if (_floor < 0) show_debug_message("cave: " + procgen_last_error());
        array_push(_grids, _g);
    }
    var _m = new PgMesh(), _ox = -_w / 2, _oy = -_h / 2, _melt = 6.6;
    for (var _y = 0; _y < _h; _y++) for (var _x = 0; _x < _w; _x++)
    {
        var _i = _y * _w + _x, _odd = pg_chance(_seed, _x, _y), _from = -1, _late = _x * 0.007 + _odd * 0.22;
        for (var _s = 0; _s <= _stages; _s++)
        {
            var _wall = _s < _stages && buffer_peek(_grids[_s], _i, buffer_u8) == 0;
            if (_wall && _from < 0) _from = _s;
            else if (!_wall && _from >= 0)
            {
                _m.from(_ox + _x + 0.5, _oy + _y + 0.5, 0, _from == 0 ? 0.15 + _odd * 0.8 : _when[_from] + _late);
                _m.gone = _s < _stages ? _when[_s] + _late : _melt + 0.35 + _late;
                _m.box(_ox + _x + 0.02, _oy + _y + 0.02, 0, _ox + _x + 0.98, _oy + _y + 0.98, 1.5 + _odd * 0.35, merge_colour(#a694b8, #c3b0cc, _odd), 0.09, merge_colour(#6d5c86, #7d6b95, _odd));
                _from = -1;
            }
        }
    }
    _m.gone = 0;
    // the last grid's outline, rounded: real rock
    var _last = _grids[_stages - 1], _shape = procgen_shape_from_grid(_last, 0, _w, _h, 0, 1), _soft = procgen_shape_create();
    for (var _k = 0; _k < procgen_shape_path_count(_shape); _k++)
    {
        // a point every half cell, then each moves between its neighbours, again and again
        var _n = procgen_shape_path_size(_shape, _k), _q = procgen_buffer_create(_n * 8), _p = [];
        procgen_shape_read_path(_shape, _k, _q, 0);
        for (var _i = 0; _i < _n; _i++)
        {
            var _j = (_i + 1) mod _n, _ax = buffer_peek(_q, _i * 8, buffer_f32), _ay = buffer_peek(_q, _i * 8 + 4, buffer_f32), _bx = buffer_peek(_q, _j * 8, buffer_f32), _by = buffer_peek(_q, _j * 8 + 4, buffer_f32), _parts = max(1, round(point_distance(_ax, _ay, _bx, _by) * 2));
            for (var _c = 0; _c < _parts; _c++) array_push(_p, [lerp(_ax, _bx, _c / _parts), lerp(_ay, _by, _c / _parts)]);
        }
        buffer_delete(_q);
        _n = array_length(_p);
        repeat (14)
        {
            var _new = [];
            for (var _i = 0; _i < _n; _i++) { var _a = _p[(_i + _n - 1) mod _n], _b = _p[_i], _c = _p[(_i + 1) mod _n]; array_push(_new, [_a[0] * 0.25 + _b[0] * 0.5 + _c[0] * 0.25, _a[1] * 0.25 + _b[1] * 0.5 + _c[1] * 0.25]); }
            _p = _new;
        }
        _q = procgen_buffer_create(_n * 8);
        for (var _i = 0; _i < _n; _i++) { buffer_poke(_q, _i * 8, buffer_f32, _p[_i][0]); buffer_poke(_q, _i * 8 + 4, buffer_f32, _p[_i][1]); }
        procgen_shape_add_path(_soft, _q, 0, _n);
        buffer_delete(_q);
    }
    var _rock = procgen_shape_boolean(_soft, 0, ProcGenBoolean.Union, ProcGenFill.NonZero), _top = procgen_shape_offset(_rock, -0.42, ProcGenJoin.Round, ProcGenEnd.Polygon, 2, 0.03);
    procgen_shape_destroy(_soft);
    static _level = 2.2;
    static wall = function(_m, _shape, _z1, _z2, _grow, _ox, _oy, _c, _c2)
    {
        for (var _k = 0; _k < procgen_shape_path_count(_shape); _k++)
        {
            var _n = procgen_shape_path_size(_shape, _k), _q = procgen_buffer_create(_n * 8), _inside = procgen_shape_path_area(_shape, _k) > 0 ? 1 : -1;
            procgen_shape_read_path(_shape, _k, _q, 0);
            var _nx = array_create(_n), _ny = array_create(_n), _turned = 0;
            for (var _i = 0; _i < _n; _i++) { var _j = (_i + 1) mod _n; _turned += buffer_peek(_q, _i * 8, buffer_f32) * buffer_peek(_q, _j * 8 + 4, buffer_f32) - buffer_peek(_q, _j * 8, buffer_f32) * buffer_peek(_q, _i * 8 + 4, buffer_f32); }
            for (var _i = 0; _i < _n; _i++)
            {
                var _p = (_i + _n - 1) mod _n, _j = (_i + 1) mod _n, _dx = buffer_peek(_q, _j * 8, buffer_f32) - buffer_peek(_q, _p * 8, buffer_f32), _dy = buffer_peek(_q, _j * 8 + 4, buffer_f32) - buffer_peek(_q, _p * 8 + 4, buffer_f32), _l = max(0.0001, sqrt(_dx * _dx + _dy * _dy)) * sign(_turned) * _inside;
                _nx[_i] = _dy / _l;
                _ny[_i] = -_dx / _l;
            }
            for (var _i = 0; _i < _n; _i++)
            {
                var _j = (_i + 1) mod _n, _ax = _ox + buffer_peek(_q, _i * 8, buffer_f32), _ay = _oy + buffer_peek(_q, _i * 8 + 4, buffer_f32), _bx = _ox + buffer_peek(_q, _j * 8, buffer_f32), _by = _oy + buffer_peek(_q, _j * 8 + 4, buffer_f32), _g = _grow;
                static _order = [0, 1, 2, 0, 2, 3];
                for (var _v = 0; _v < 6; _v++)
                {
                    var _o = _order[_v], _second = _o == 1 || _o == 2, _high = _o >= 2, _ux = _second ? _nx[_j] : _nx[_i], _uy = _second ? _ny[_j] : _ny[_i], _x = _second ? _bx : _ax, _y = _second ? _by : _ay;
                    _m.put(_x - (_high ? _ux * _g : 0), _y - (_high ? _uy * _g : 0), _high ? _z2 : _z1, _ux * (_g > 0 ? 0.7 : 1), _uy * (_g > 0 ? 0.7 : 1), _g > 0 ? 0.7 : 0, _high ? _c2 : _c);
                }
            }
            buffer_delete(_q);
        }
    };
    rock_ready = _melt;
    fact = $"{_w} x {_h} cells";
    rock = new PgMesh();
    var _r = rock;
    var _tn = procgen_shape_triangle_count(_top, true), _b = procgen_buffer_create(max(1, _tn) * 24);
    procgen_shape_read_triangles(_top, true, _b, 0);
    for (var _i = 0; _i < _tn * 3; _i++) _r.put(_ox + buffer_peek(_b, _i * 8, buffer_f32), _oy + buffer_peek(_b, _i * 8 + 4, buffer_f32), _level, 0, 0, 1, #cbb6d0);
    buffer_delete(_b);
    wall(_r, _rock, -0.1, _level - 0.42, 0, _ox, _oy, #6a5884, #8d78a2);
    wall(_r, _rock, _level - 0.42, _level, 0.42, _ox, _oy, #a592b6, #cbb6d0);
    _r.finish();
    // crystals, mushrooms and pools on the floor of the finished cave
    crystals = [];
    var _spots = procgen_buffer_create(procgen_poisson_capacity(_w, _h, 1.7) * 8), _found = procgen_poisson(_spots, 0, 0, 0, _w, _h, 1.7, _seed, 20, false);
    for (var _i = 0; _i < _found; _i++)
    {
        var _x = buffer_peek(_spots, _i * 8, buffer_f32), _y = buffer_peek(_spots, _i * 8 + 4, buffer_f32);
        if (procgen_shape_contains(_rock, _x, _y)) continue;
        var _odd = pg_chance(_seed, _i, 9), _edge = procgen_shape_contains(_rock, _x + 1, _y) || procgen_shape_contains(_rock, _x - 1, _y) || procgen_shape_contains(_rock, _x, _y + 1) || procgen_shape_contains(_rock, _x, _y - 1);
        var _wx = _ox + _x, _wy = _oy + _y, _born = _melt + 1.1 + _odd * 0.9;
        _m.from(_wx, _wy, 0, _born);
        if (_edge && _odd < 0.42)
        {
            var _col = #35e0f0;
            if (_odd > 0.34) _col = #ffb347;
            else if (_odd > 0.22) _col = #ff5fb8;
            _m.kind = PG_LAMP;
            _m.glow = 0.14;
            for (var _k = 0; _k < 4; _k++) { var _a = _k * 90 + _odd * 300, _s = 0.55 + 0.6 * pg_chance(_seed, _i, 20 + _k), _u = _wx + dcos(_a) * 0.22, _v = _wy + dsin(_a) * 0.22; _m.tube(_u, _v, 0, _s * 0.75, 0.13, 0.13, _col, 5, _a); _m.tube(_u, _v, _s * 0.75, _s * 1.1, 0.13, 0, merge_colour(_col, c_white, 0.4), 5, _a); }
            _m.kind = PG_MATT;
            _m.glow = 0;
            array_push(crystals, [_wx, _wy, _born, _col]);
        }
        else if (_odd > 0.84)
        {
            _m.tube(_wx, _wy, 0, 0.5, 0.09, 0.07, #f0e4d0, 7);
            _m.tube(_wx, _wy, 0.42, 0.72, 0.34, 0.06, #f07850, 9);
        }
    }
    buffer_delete(_spots);
    array_push(meshes, _m.finish());
    procgen_shape_destroy(_shape); procgen_shape_destroy(_rock); procgen_shape_destroy(_top);
    for (var _s = 0; _s < _stages; _s++) buffer_delete(_grids[_s]);
    table(#7d86a8, 0, 100);
    make_ms = (get_timer() - _t0) / 1000;
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        var _k = pg_ease((time - rock_ready) / 0.9);
        if (_k <= 0) return;
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1, 1, _k));
        rock.draw();
        matrix_set(matrix_world, matrix_build_identity());
    };
    lamps = function()
    {
        for (var _i = 0; _i < array_length(crystals); _i++) { var _c = crystals[_i]; pg_glow(_c[0], _c[1], 5, _c[3], 0.8 * pg_ease((time - _c[2]) / 0.5) * (0.85 + 0.15 * dsin(time * 120 + _i * 50))); }
        // the evening comes when the rock is there
        var _k = pg_ease((time - rock_ready - 0.2) / 1.6);
        stage.sun_colour = [lerp(2.9, 0.75, _k), lerp(2.5, 0.72, _k), lerp(2.2, 1.15, _k)];
        stage.sky_colour = [lerp(0.62, 0.20, _k), lerp(0.70, 0.22, _k), lerp(1.0, 0.48, _k)];
        stage.ground_colour = [lerp(0.42, 0.12, _k), lerp(0.34, 0.10, _k), lerp(0.40, 0.20, _k)];
        stage.low = [lerp(0.90, 0.14, _k), lerp(0.80, 0.12, _k), lerp(0.88, 0.30, _k)];
        stage.high = [lerp(0.46, 0.05, _k), lerp(0.56, 0.05, _k), lerp(0.86, 0.15, _k)];
    };
    close = function() { rock.clean(); };
    view = function(_t) { return pg_path([[0, -8, 38, 34, 0, 1, 0], [5.8, 4, 40, 33, 0, 1, 0], [8, 7, 25, 16, 2, 0, 0], [10.5, 9, 16.5, 8.2, 3.5, -0.5, 0.3]], _t); };
    stage.fov = 38;
    stage.half = 40;
    stage.lamps = 5;
    stage.field = [0, 0, 36, 36];
    stage.sun = [-0.5, 0.35, 0.72];
}

// ---------------------------------------------------------------------------------------------------------------------
// 8. Mazes and distances: everybody knows the way
// ---------------------------------------------------------------------------------------------------------------------
function PgCrowd(_seed) : PgScene("Everybody knows the way", "procgen_maze, procgen_grid_distances: one map of distances leads the whole crowd", 11) constructor
{
    seed = _seed;
    full = [];
    wide = 41;
    deep = 25;
    var _t0 = get_timer(), _n = wide * deep;
    grid = procgen_buffer_create(_n);
    far = procgen_buffer_create(_n * 4);
    procgen_maze(grid, 0, wide, deep, _seed, 0.65);
    goals = [[1, 1], [wide - 2, deep - 2], [wide div 2 | 1, deep div 2 | 1]];
    // a small square around the middle
    for (var _y = -1; _y <= 1; _y++) for (var _x = -2; _x <= 2; _x++) buffer_poke(grid, (goals[2][1] + _y) * wide + goals[2][0] + _x, buffer_u8, 1);
    turns = [0, 4.3, 7.6];
    now = -1;
    cost = 0;
    var _m = new PgMesh(), _ox = -wide / 2, _oy = -deep / 2;
    static cell = function(_x, _y) { return _x < 0 || _y < 0 || _x >= wide || _y >= deep ? 0 : buffer_peek(grid, _y * wide + _x, buffer_u8); };
    for (var _y = 0; _y < deep; _y++) for (var _x = 0; _x < wide; _x++)
    {
        var _odd = pg_chance(_seed, _x, _y), _cx = _ox + _x + 0.5, _cy = _oy + _y + 0.5;
        if (cell(_x, _y) == 0)
        {
            var _g = merge_colour(#4c9a48, #72b551, _odd), _h = 0.85 + _odd * 0.12, _s = 0.36;
            // hedges: a round block for each cell, joined to its neighbours
            _m.box(_cx - _s, _cy - _s, 0, _cx + _s, _cy + _s, _h, _g, 0.13, merge_colour(_g, #2d6a3c, 0.45));
            if (_x + 1 < wide && cell(_x + 1, _y) == 0) _m.box(_cx + _s - 0.13, _cy - _s + 0.03, 0, _cx + 1 - _s + 0.13, _cy + _s - 0.03, _h - 0.05, _g, 0.13, merge_colour(_g, #2d6a3c, 0.45));
            if (_y + 1 < deep && cell(_x, _y + 1) == 0) _m.box(_cx - _s + 0.03, _cy + _s - 0.13, 0, _cx + _s - 0.03, _cy + 1 - _s + 0.13, _h - 0.05, _g, 0.13, merge_colour(_g, #2d6a3c, 0.45));
            for (var _k = 0; _k < 2; _k++) if (pg_chance(_seed, _x, _y, 5 + _k) > 0.62)
            {
                var _u = _cx + (pg_chance(_seed, _x, _y, 7 + _k) - 0.5) * 0.5, _v = _cy + (pg_chance(_seed, _x, _y, 9 + _k) - 0.5) * 0.5;
                _m.ball(_u, _v, _h, 0.075, [ #fff6e0, #ff9ab8, #ffd65a][floor(_odd * 2.99)], 6, 4);
            }
        }
    }
    _m.box(_ox - 0.3, _oy - 0.3, -0.5, -_ox + 0.3, -_oy + 0.3, 0, #e0c390, 0.05, #b98c5f);
    array_push(meshes, _m.finish());
    table(#9cc883, -0.5, 100);
    static lead = function(_k)
    {
        var _t = get_timer();
        most = procgen_grid_distances(grid, 0, wide, deep, goals[_k][0], goals[_k][1], false, far, 0);
        cost = (get_timer() - _t) / 1000;
        now = _k;
        // who waits where: a cell holds four, the cake's own cell nobody
        full = array_create(wide * deep, 0);
        full[goals[_k][1] * wide + goals[_k][0]] = 4;
        for (var _i = 0; _i < array_length(crowd); _i++) { var _r = crowd[_i]; if (_r.at >= 1) _r.at = 0.999; _r.spot = -1; }
        fact = $"{array_length(crowd)} runners, one map of {wide * deep} distances in {string_format(cost, 1, 2)} ms";
    };
    static dist = function(_x, _y) { return _x < 0 || _y < 0 || _x >= wide || _y >= deep ? -1 : buffer_peek(far, (_y * wide + _x) * 4, buffer_s32); };
    crowd = [];
    var _free = [];
    for (var _i = 0; _i < _n; _i++) if (buffer_peek(grid, _i, buffer_u8) != 0 && (_i mod wide) > 6) array_push(_free, _i);
    for (var _i = 0; _i < 620; _i++)
    {
        var _c = _free[floor(pg_chance(_seed, _i, 0, 31) * array_length(_free))], _a = pg_chance(_seed, _i, 0, 32) * 360, _r = 0.05 + 0.20 * pg_chance(_seed, _i, 0, 33);
        array_push(crowd, { x: _c mod wide, y: _c div wide, tx: _c mod wide, ty: _c div wide, at: 1, u: dcos(_a) * _r, v: dsin(_a) * _r, pace: 6.5 + 3.5 * pg_chance(_seed, _i, 0, 34), look: _i mod 6, face: _a, hop: _i * 57, wait: 0.3 + 0.5 * pg_chance(_seed, _i, 0, 35), spot: -1, su: 0, sv: 0 });
    }
    bean = [];
    static _paint = [ #f2563f, #ffc53d, #3f9bf0, #ff8fb5, #8a63e0, #ffffff];
    for (var _i = 0; _i < 6; _i++)
    {
        var _b = new PgMesh();
        _b.kind = PG_SMOOTH;
        _b.ball(0, 0, 0.25, 0.17, _paint[_i], 8, 6, true, 1.45);
        _b.kind = PG_MATT;
        for (var _s = -1; _s <= 1; _s += 2) _b.box(0.125, _s * 0.07 - 0.025, 0.30, 0.175, _s * 0.07 + 0.025, 0.38, #1e2230, 0);
        array_push(bean, _b.finish());
    }
    cake = new PgMesh();
    cake.tube(0, 0, 0, 0.42, 0.62, 0.62, #f7e3c0, 18);
    cake.tube(0, 0, 0.42, 0.58, 0.65, 0.60, #ff86ad, 18);
    cake.tube(0, 0, 0.58, 0.92, 0.42, 0.42, #f7e3c0, 18);
    cake.tube(0, 0, 0.92, 1.06, 0.45, 0.40, #ff86ad, 18);
    cake.ball(0, 0, 1.16, 0.15, #e8303c, 10, 7, true);
    for (var _i = 0; _i < 8; _i++) cake.ball(dcos(_i * 45) * 0.52, dsin(_i * 45) * 0.52, 0.62, 0.08, #fffaf0, 7, 5, true);
    cake.finish();
    lead(0);
    update = function(_dt)
    {
        for (var _k = 0; _k < 3; _k++) if (time >= turns[_k] && now < _k) lead(_k);
        if (time < 0.4) return;
        for (var _i = 0; _i < array_length(crowd); _i++)
        {
            var _r = crowd[_i];
            if (_r.wait > 0) { _r.wait -= _dt; continue; }
            _r.at += _r.pace * _dt;
            if (_r.at >= 1)
            {
                // the neighbour that is nearer to the cake
                _r.x = _r.tx;
                _r.y = _r.ty;
                var _d = dist(_r.x, _r.y);
                if (_r.spot >= 0) { _r.at = 1; continue; }
                _r.at = frac(_r.at);
                var _best = _d, _first = floor(pg_chance(seed, _i, _d, 40) * 4);
                for (var _k = 0; _k < 4; _k++)
                {
                    var _q = (_first + _k) & 3, _nx = _r.x + [1, 0, -1, 0][_q], _ny = _r.y + [0, 1, 0, -1][_q], _e = dist(_nx, _ny);
                    if (_e >= 0 && _e < _best && full[_ny * wide + _nx] < 4) { _best = _e; _r.tx = _nx; _r.ty = _ny; }
                }
                if (_best == _d)
                {
                    // everything nearer is full: this is the place
                    var _c = _r.y * wide + _r.x;
                    if (full[_c] < 4)
                    {
                        _r.spot = full[_c];
                        full[_c]++;
                        _r.at = 1;
                        _r.face = radtodeg(arctan2(goals[now][1] - _r.y, goals[now][0] - _r.x));
                        continue;
                    }
                    _r.at = 0;
                    continue;
                }
                _r.face = radtodeg(arctan2(_r.ty - _r.y, _r.tx - _r.x));
            }
        }
    };
    solid = function()
    {
        for (var _i = 0; _i < array_length(meshes); _i++) meshes[_i].draw();
        var _ox = -wide / 2 + 0.5, _oy = -deep / 2 + 0.5;
        for (var _i = 0; _i < array_length(crowd); _i++)
        {
            var _r = crowd[_i], _moves = _r.at < 1 && _r.wait <= 0, _z = 0;
            if (_moves) _z = abs(dsin(time * 900 + _r.hop)) * 0.16;
            else if (_r.spot >= 0) _z = abs(dsin(time * 520 + _r.hop)) * 0.30;
            // the four places of a cell
            var _to_u = _r.u, _to_v = _r.v;
            if (_r.spot >= 0) { _to_u = _r.spot & 1 ? 0.25 : -0.25; _to_v = _r.spot & 2 ? 0.25 : -0.25; }
            _r.su += (_to_u - _r.su) * 0.15;
            _r.sv += (_to_v - _r.sv) * 0.15;
            var _s = pg_ease((time - 0.1 - (_i mod 60) * 0.004) / 0.25);
            if (time > 0.6) _s = 1;
            matrix_set(matrix_world, matrix_build(_ox + lerp(_r.x, _r.tx, _r.at) + _r.su, _oy + lerp(_r.y, _r.ty, _r.at) + _r.sv, _z, 0, 0, _r.face * PG_TURN, _s * 1.22, _s * 1.22, _s * 1.22));
            bean[_r.look].draw();
        }
        for (var _k = 0; _k < 3; _k++)
        {
            var _in = pg_ease((time - turns[_k] + 0.25) / 0.3), _out = _k < 2 ? pg_ease((time - turns[_k + 1] + 0.15) / 0.25) : 0, _s = _in * (1 - _out);
            if (_s <= 0) continue;
            matrix_set(matrix_world, matrix_build(_ox + goals[_k][0], _oy + goals[_k][1], (1 - _in) * 4 + 0.05 + abs(dsin(time * 240)) * 0.12, 0, 0, time * 60, _s, _s, _s));
            cake.draw();
        }
        matrix_set(matrix_world, matrix_build_identity());
    };
    close = function()
    {
        buffer_delete(grid);
        buffer_delete(far);
        cake.clean();
        for (var _i = 0; _i < 6; _i++) bean[_i].clean();
    };
    view = function(_t)
    {
        return pg_path([[0, 5, 23, 24, 0, 1, 0], [3.4, -8, 17, 15, -8, -4, 0], [5.0, 0, 23, 20, 0, 1.5, 0], [7.2, 9, 20, 13.5, 8.5, 5, 0], [8.8, 5, 18, 15, 3, 1.5, 0], [11, 1.5, 11.5, 9.5, 0, 0.3, 0]], _t);
    };
    make_ms = (get_timer() - _t0) / 1000;
    stage.fov = 40;
    stage.half = 26;
    stage.sun = [-0.5, 0.42, 0.70];
    stage.low = [1.0, 0.94, 0.76];
    stage.high = [0.42, 0.72, 0.95];
}

/// A number made of blocks, upright, seen from +y. The blocks come up one column after another
function pg_number(_m, _number, _x, _y, _z, _size, _deep, _c, _born)
{
    static _rows = [[7, 5, 5, 5, 7], [2, 6, 2, 2, 7], [7, 1, 7, 4, 7], [7, 1, 7, 1, 7], [5, 5, 7, 1, 1], [7, 4, 7, 1, 7], [7, 4, 7, 5, 7], [7, 1, 1, 1, 1], [7, 5, 7, 5, 7], [7, 5, 7, 1, 7]];
    var _dark = merge_colour(_c, #401018, 0.6), _text = string(_number), _n = string_length(_text), _wide = (_n * 4 - 1) * _size;
    for (var _i = 0; _i < _n; _i++)
    {
        var _bits = _rows[real(string_char_at(_text, _i + 1))];
        for (var _r = 0; _r < 5; _r++) for (var _k = 0; _k < 3; _k++)
        {
            if ((_bits[_r] & (4 >> _k)) == 0) continue;
            var _left = _x - _wide / 2 + (_i * 4 + _k) * _size, _low = _z + (4 - _r) * _size;
            _m.from(_left + _size / 2, _y, _z, _born + 0.05 * (_i * 3 + _k));
            _m.box(_left, _y - _deep / 2, _low, _left + _size, _y + _deep / 2, _low + _size, _dark, 0);
            var _f = _y + _deep / 2 + 0.05;
            _m.quad(_left, _f, _low, _left + _size, _f, _low, _left + _size, _f, _low + _size, _left, _f, _low + _size, 0, 0.7, 0.7, _c);
        }
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// 9. Whole islands: the worlds of scr_pg_world, three numbers in a row
// ---------------------------------------------------------------------------------------------------------------------
function PgIslands(_seed) : PgScene("One number, one island", "points, triangles and noise together: the same number is the same island on every device", 12) constructor
{
    var _t0 = get_timer(), _gap = 2.6, _along = floor(2 * WORLD_HALF / _gap), _seeds = [_seed, _seed + 6, _seed + 10, _seed], _houses = 0, _trees = 0;
    var _points = procgen_buffer_create((procgen_poisson_capacity(200, 200, _gap) + _along * 4) * 8), _count = procgen_poisson(_points, 0, -WORLD_HALF + 1, -WORLD_HALF + 1, 198, 198, _gap, 7, 30, false);
    for (var _i = 0; _i < _along; _i++)
    {
        var _q = -WORLD_HALF + 2 * WORLD_HALF * _i / _along, _e = [[_q, -WORLD_HALF], [WORLD_HALF, _q], [-_q, WORLD_HALF], [-WORLD_HALF, -_q]];
        for (var _k = 0; _k < 4; _k++) { buffer_poke(_points, _count * 8, buffer_f32, _e[_k][0]); buffer_poke(_points, _count * 8 + 4, buffer_f32, _e[_k][1]); _count++; }
    }
    var _net = procgen_delaunay_create(_points, 0, _count), _n = procgen_delaunay_info(_net).triangles, _triangles = procgen_buffer_create(_n * 12);
    procgen_delaunay_read_triangles(_net, _triangles, 0);
    procgen_delaunay_destroy(_net);
    static _when = [0.45, 3.4, 6.3, 9.2, 0]; // the last island is worked out again from the first number
    static _walls = [ #f6ecd9, #f8dcc0, #e6e9ea, #f3cfae];
    static _roofs = [ #d2513a, #c0432f, #e07a45, #4d7597];
    for (var _w = 0; _w < 4; _w++)
    {
        var _world = new PgWorld(_seeds[_w], _points, _count, _triangles, _n), _m = new PgMesh(), _h = _world.heights;
        for (var _i = 0; _i < _n; _i++)
        {
            var _p = buffer_peek(_triangles, _i * 12, buffer_u32), _q = buffer_peek(_triangles, _i * 12 + 4, buffer_u32), _r = buffer_peek(_triangles, _i * 12 + 8, buffer_u32), _low = min(_h[_p], _h[_q], _h[_r]), _high = max(_h[_p], _h[_q], _h[_r]);
            if (_high < -7) continue; // deep under water: not seen
            var _ax = buffer_peek(_points, _p * 8, buffer_f32), _ay = buffer_peek(_points, _p * 8 + 4, buffer_f32), _bx = buffer_peek(_points, _q * 8, buffer_f32), _by = buffer_peek(_points, _q * 8 + 4, buffer_f32), _cx = buffer_peek(_points, _r * 8, buffer_f32), _cy = buffer_peek(_points, _r * 8 + 4, buffer_f32);
            var _x = (_ax + _bx + _cx) / 3, _y = (_ay + _by + _cy) / 3, _late = point_distance(0, 0, _x, _y) * 0.011;
            _m.gone = _w < 3 ? _when[_w + 1] + _late : 0;
            if (_high > 0)
            {
                _m.kind = PG_MATT;
                _m.from(_x, _y, -3, _when[_w] + 0.1 + _late);
                _m.tri(_ax, _ay, _h[_p], _bx, _by, _h[_q], _cx, _cy, _h[_r], _world.colours[_i]);
            }
            if (_low < 0)
            {
                // shallow water is lighter
                _m.kind = PG_WATER;
                _m.from(_x, _y, 0.06, _when[_w] + _late);
                var _z = 0.06, _c = [];
                var _hs = [_h[_p], _h[_q], _h[_r]];
                for (var _k = 0; _k < 3; _k++) array_push(_c, merge_colour(#a6efe0, #2f8fc6, clamp(-_hs[_k] / 7, 0, 1)));
                _m.put(_ax, _ay, _z, 0, 0, 1, _c[0]);
                _m.put(_bx, _by, _z, 0, 0, 1, _c[1]);
                _m.put(_cx, _cy, _z, 0, 0, 1, _c[2]);
            }
        }
        _m.kind = PG_MATT;
        for (var _i = 0; _i < array_length(_world.trees); _i++)
        {
            var _t = _world.trees[_i], _late = point_distance(0, 0, _t[0], _t[1]) * 0.011;
            _m.from(_t[0], _t[1], _t[2] - 0.2, _when[_w] + 0.65 + _late + 0.25 * pg_chance(_seed, _i, _w));
            _m.gone = _w < 3 ? _when[_w + 1] + _late - 0.15 : 0;
            _m.tree(_t[0], _t[1], _t[2] - 0.2, _t[4] * 2.6, _t[3], _world.climate == 0 || _world.climate == 2, _i * 40);
        }
        for (var _i = 0; _i < array_length(_world.houses); _i++)
        {
            var _t = _world.houses[_i], _late = point_distance(0, 0, _t[0], _t[1]) * 0.011;
            _m.from(_t[0], _t[1], _t[2] - 0.3, _when[_w] + 0.9 + _late);
            _m.gone = _w < 3 ? _when[_w + 1] + _late - 0.15 : 0;
            _m.house(_t[0], _t[1], _t[2] - 0.4, 1.25, 0.9, 1.6, _walls[_i & 3], _roofs[(_i * 7 div 3) & 3], floor(_t[3] / 90) & 3, false);
        }
        // its number: it stands there a moment before the island comes
        _m.kind = PG_MATT;
        _m.gone = _w < 3 ? _when[_w + 1] - 0.45 : 0;
        pg_number(_m, _seeds[_w], 0, WORLD_HALF + 4, -12, 5.6, 4, #ff5a3c, _when[_w] - 0.35);
        if (_w == 3) { array_push(meshes, _m.finish()); break; }
        _trees += array_length(_world.trees);
        _houses += array_length(_world.houses);
        array_push(meshes, _m.finish());
    }
    // the piece of sea
    var _m = new PgMesh(), _k = WORLD_HALF, _z = -12;
    _m.kind = PG_WATER;
    _m.quad(-_k, -_k, 0, _k, -_k, 0, _k, _k, 0, -_k, _k, 0, 0, 0, 1, #2f8fc6);
    _m.kind = PG_SMOOTH;
    _m.box(-_k, -_k, _z + 4, _k, _k, -0.05, #2f8fc6, 0, #3a9fce);
    _m.kind = PG_MATT;
    _m.box(-_k, -_k, _z, _k, _k, _z + 4, #a8794e, 0);
    array_push(meshes, _m.finish());
    buffer_delete(_points);
    buffer_delete(_triangles);
    table(#e6d2b6, _z, 850);
    fact = $"3 islands, the first one twice, {_n} triangles, {_trees} trees, {_houses} houses";
    make_ms = (get_timer() - _t0) / 1000;
    // the camera comes back too: the last island is seen from where the first one was
    view = function(_t) { var _a = 84 + 9 * dsin(_t * 40), _d = 208 - 6 * dcos(_t * 40); return [dcos(_a) * _d, dsin(_a) * _d, 113, 0, 34, -6]; };
    stage.fov = 38;
    stage.half = 150;
    stage.soft = 2.5;
    stage.dark_reach = 5;
    stage.haze = [500, 1200];
    stage.lens_most = 0.010;
    stage.grow_time = 0.7;
    stage.sun = [-0.55, 0.15, 0.62];
}

/// All scenes, to make one: pg_scene_make(3)
function pg_scene_count() { return 9; }
function pg_scene_make(_k, _seed = undefined)
{
    static _seeds = [11, 5, 21, 8, 3, 12, 6, 4, 3];
    if (_seed == undefined) _seed = _seeds[_k];
    switch (_k)
    {
        case 0: return new PgTown(_seed);
        case 1: return new PgGarden(_seed);
        case 2: return new PgFlight(_seed);
        case 3: return new PgStones(_seed);
        case 4: return new PgGround(_seed);
        case 5: return new PgDungeon(_seed);
        case 6: return new PgCave(_seed);
        case 7: return new PgCrowd(_seed);
    }
    return new PgIslands(_seed);
}
