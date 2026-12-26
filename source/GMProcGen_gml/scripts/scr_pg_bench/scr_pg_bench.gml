/// Speed table: GMProcGen next to the same job written in plain GML (where that is practical).
/// Run it with GMPROCGEN_BENCH=1 or the command-line argument -bench: each case is warmed up, then timed PG_BENCH_ROUNDS
/// times; the log gets the median in milliseconds ("BENCH <case>|<GMProcGen ms>|<plain GML ms or ->").
#macro PG_BENCH_ROUNDS 9

/// Median time of _rounds calls of _fn, in milliseconds, after 2 warm-up calls
function pg_bench_time(_fn, _rounds)
{
    _fn(); _fn();
    var _t = array_create(_rounds);
    for (var _i = 0; _i < _rounds; _i++)
    {
        var _t0 = get_timer();
        _fn();
        _t[_i] = (get_timer() - _t0) / 1000;
    }
    array_sort(_t, true);
    return _t[_rounds div 2];
}

/// Plain GML: classic 2D gradient (Perlin) noise, fractal sum of _octaves, written into a buffer of f32 like the extension
function pg_bench_gml_perlin(_buf, _w, _h, _freq, _octaves, _seed)
{
    random_set_seed(_seed);
    var _t = array_create(256);
    for (var _i = 0; _i < 256; _i++) _t[_i] = _i;
    for (var _i = 255; _i > 0; _i--) { var _j = irandom(_i), _s = _t[_i]; _t[_i] = _t[_j]; _t[_j] = _s; }
    var _p = array_create(512);
    for (var _i = 0; _i < 512; _i++) _p[_i] = _t[_i & 255];
    var _gx = [1, -1, 1, -1, 1, -1, 0, 0], _gy = [1, 1, -1, -1, 0, 0, 1, -1];
    buffer_seek(_buf, buffer_seek_start, 0);
    for (var _y = 0; _y < _h; _y++)
    {
        for (var _x = 0; _x < _w; _x++)
        {
            var _sum = 0, _amp = 1, _f = _freq;
            repeat (_octaves)
            {
                var _px = _x * _f, _py = _y * _f;
                var _x0 = floor(_px), _y0 = floor(_py);
                var _fx = _px - _x0, _fy = _py - _y0;
                var _xi = _x0 & 255, _yi = _y0 & 255;
                var _u = _fx * _fx * _fx * (_fx * (_fx * 6 - 15) + 10);
                var _v = _fy * _fy * _fy * (_fy * (_fy * 6 - 15) + 10);
                var _a = _p[_xi], _b = _p[_xi + 1];
                var _aa = _p[_a + _yi] & 7, _ab = _p[_a + _yi + 1] & 7, _ba = _p[_b + _yi] & 7, _bb = _p[_b + _yi + 1] & 7;
                var _n00 = _gx[_aa] * _fx + _gy[_aa] * _fy;
                var _n10 = _gx[_ba] * (_fx - 1) + _gy[_ba] * _fy;
                var _n01 = _gx[_ab] * _fx + _gy[_ab] * (_fy - 1);
                var _n11 = _gx[_bb] * (_fx - 1) + _gy[_bb] * (_fy - 1);
                var _nx0 = _n00 + _u * (_n10 - _n00), _nx1 = _n01 + _u * (_n11 - _n01);
                _sum += _amp * (_nx0 + _v * (_nx1 - _nx0));
                _amp *= 0.5;
                _f *= 2;
            }
            buffer_write(_buf, buffer_f32, _sum);
        }
    }
}

/// Plain GML: Poisson-disk points (Bridson: background grid, _k tries in the ring r..2r). Returns the number of points.
function pg_bench_gml_poisson(_w, _h, _r, _k, _seed)
{
    random_set_seed(_seed);
    var _cell = _r / sqrt(2), _gw = ceil(_w / _cell), _gh = ceil(_h / _cell), _r2 = _r * _r;
    var _grid = array_create(_gw * _gh, -1);
    var _px = [random(_w)], _py = [random(_h)], _active = [0];
    _grid[floor(_py[0] / _cell) * _gw + floor(_px[0] / _cell)] = 0;
    var _guard = _gw * _gh * 4;
    while (array_length(_active) > 0 && _guard-- > 0)
    {
        var _ai = irandom(array_length(_active) - 1), _i = _active[_ai];
        var _ox = _px[_i], _oy = _py[_i], _found = false;
        repeat (_k)
        {
            var _ang = random(2 * pi), _d = _r * (1 + random(1));
            var _x = _ox + cos(_ang) * _d, _y = _oy + sin(_ang) * _d;
            if (_x < 0 || _y < 0 || _x >= _w || _y >= _h) continue;
            var _cx = floor(_x / _cell), _cy = floor(_y / _cell), _ok = true;
            var _j1 = min(_gh - 1, _cy + 2), _q0 = max(0, _cx - 2), _q1 = min(_gw - 1, _cx + 2);
            for (var _j = max(0, _cy - 2); _j <= _j1 && _ok; _j++)
            {
                for (var _q = _q0; _q <= _q1; _q++)
                {
                    var _o = _grid[_j * _gw + _q];
                    if (_o >= 0)
                    {
                        var _dx = _px[_o] - _x, _dy = _py[_o] - _y;
                        if (_dx * _dx + _dy * _dy < _r2) { _ok = false; break; }
                    }
                }
            }
            if (_ok)
            {
                var _n = array_length(_px);
                array_push(_px, _x); array_push(_py, _y); array_push(_active, _n);
                _grid[_cy * _gw + _cx] = _n;
                _found = true;
                break;
            }
        }
        if (!_found) { _active[_ai] = _active[array_length(_active) - 1]; array_pop(_active); }
    }
    return array_length(_px);
}

/// Plain GML: cave by cellular automaton, the same rules as procgen_cave's smoothing (start walls, then a cell becomes
/// what most of its 8 neighbours are; outside counts as wall; a solid border). Returns the grid (1 wall, 0 floor).
function pg_bench_gml_cave(_w, _h, _fill, _passes, _seed)
{
    random_set_seed(_seed);
    var _n = _w * _h, _a = array_create(_n), _b = array_create(_n);
    for (var _y = 0; _y < _h; _y++)
        for (var _x = 0; _x < _w; _x++)
            _a[_y * _w + _x] = (random(1) < _fill || _x == 0 || _y == 0 || _x == _w - 1 || _y == _h - 1) ? 1 : 0;
    repeat (_passes)
    {
        for (var _y = 0; _y < _h; _y++)
        {
            for (var _x = 0; _x < _w; _x++)
            {
                var _i = _y * _w + _x;
                if (_x == 0 || _y == 0 || _x == _w - 1 || _y == _h - 1) { _b[_i] = 1; continue; }
                // inner cells: all 8 neighbours are inside the grid
                var _walls = _a[_i - _w - 1] + _a[_i - _w] + _a[_i - _w + 1] + _a[_i - 1] + _a[_i + 1]
                           + _a[_i + _w - 1] + _a[_i + _w] + _a[_i + _w + 1];
                _b[_i] = _walls > 4 ? 1 : (_walls < 4 ? 0 : _a[_i]);
            }
        }
        var _s = _a; _a = _b; _b = _s;
    }
    return _a;
}

/// Runs every case and logs one line per case. Cases where a fair plain-GML version is too big to write show "-".
function pg_bench_run()
{
    var _log = global.pg_autotest_log, _r = PG_BENCH_ROUNDS;
    _log($"bench start os_type={os_type} browser={os_browser} rounds={_r} (median ms)");

    // 1. noise map 256 x 256, Perlin, 5 octaves
    var _buf = buffer_create(256 * 256 * 4, buffer_fixed, 4);
    var _noise = procgen_noise_create(1337);
    procgen_noise_set_type(_noise, ProcGenNoise.Perlin);
    procgen_noise_set_frequency(_noise, 0.01);
    procgen_noise_set_fractal(_noise, ProcGenFractal.Fbm, 5, 2, 0.5, 0, 2);
    var _ext = pg_bench_time(method({ n: _noise, b: _buf }, function() { procgen_noise_fill2(n, b, 0, ProcGenFormat.F32, 0, 0, 1, 1, 256, 256); }), _r);
    var _gml = pg_bench_time(method({ b: _buf }, function() { pg_bench_gml_perlin(b, 256, 256, 0.01, 5, 1337); }), _r);
    _log($"BENCH Noise map 256 x 256 (Perlin, 5 octaves)|{_ext}|{_gml}");
    procgen_noise_set_type(_noise, ProcGenNoise.OpenSimplex2);
    _ext = pg_bench_time(method({ n: _noise, b: _buf }, function() { procgen_noise_fill2(n, b, 0, ProcGenFormat.F32, 0, 0, 1, 1, 256, 256); }), _r);
    _log($"BENCH Noise map 256 x 256 (OpenSimplex2, 5 octaves)|{_ext}|-");
    procgen_noise_destroy(_noise);
    buffer_delete(_buf);

    // 2. Poisson-disk points, 1024 x 1024 area, 16 px apart, 30 tries
    var _pts = procgen_buffer_create(procgen_poisson_capacity(1024, 1024, 16) * 8);
    var _count = procgen_poisson(_pts, 0, 0, 0, 1024, 1024, 16, 5, 30, false);
    var _gcount = pg_bench_gml_poisson(1024, 1024, 16, 30, 5);
    _ext = pg_bench_time(method({ p: _pts }, function() { procgen_poisson(p, 0, 0, 0, 1024, 1024, 16, 5, 30, false); }), _r);
    _gml = pg_bench_time(function() { pg_bench_gml_poisson(1024, 1024, 16, 30, 5); }, _r);
    _log($"BENCH Scattered points 1024 x 1024, 16 px apart ({_count} / {_gcount} points)|{_ext}|{_gml}");
    buffer_delete(_pts);

    // 3. cave 128 x 128: smoothing only (both sides do the same work), then the full generator
    var _grid = procgen_buffer_create(128 * 128);
    var _co = new ProcGenCaveOptions();
    _co.fill = 0.45; _co.iterations = 5; _co.min_floor = 0; _co.min_wall = 0; _co.connect = false; _co.border = 1;
    _ext = pg_bench_time(method({ g: _grid, o: _co }, function() { procgen_cave(g, 0, 128, 128, 3, o); }), _r);
    _gml = pg_bench_time(function() { pg_bench_gml_cave(128, 128, 0.45, 5, 3); }, _r);
    _log($"BENCH Cave 128 x 128, 5 smoothing passes|{_ext}|{_gml}");
    var _full = new ProcGenCaveOptions();
    _ext = pg_bench_time(method({ g: _grid, o: _full }, function() { procgen_cave(g, 0, 128, 128, 3, o); }), _r);
    _log($"BENCH Cave 128 x 128, connected (small caves filled, tunnels)|{_ext}|-");
    buffer_delete(_grid);

    // 4. dungeon 101 x 61, 16 rooms, read into a grid
    var _dg = procgen_buffer_create(101 * 61);
    var _do = new ProcGenDungeonOptions();
    _do.rooms = 16; _do.min_size = 5; _do.max_size = 13;
    _ext = pg_bench_time(method({ g: _dg, o: _do }, function() { var _d = procgen_dungeon_create(101, 61, 12, o); procgen_dungeon_read(_d, g, 0); procgen_dungeon_destroy(_d); }), _r);
    _log($"BENCH Dungeon 101 x 61, 16 rooms|{_ext}|-");
    buffer_delete(_dg);

    // 5. wave function collapse: 64 x 64 from the demo's 16 x 14 Flowers example (3 x 3 patterns)
    var _rows = ["................", "....r...........", "...ryr......y...", "....r......yry..", "....g.......y...", "....g.......g...",
        "..r.g.......g...", ".ryrgg....ggg...", "..r..g....g.....", "..g..g....g.....", "..gggg....g.....", ".....g....g.....",
        "#####g####g#####", "################"];
    var _keys = ".#gry", _cols = [0xffebcd96, 0xff303e54, 0xff429640, 0xff403cde, 0xff50d6fa];
    var _ex = procgen_buffer_create(16 * 14 * 4);
    for (var _y = 0; _y < 14; _y++)
        for (var _x = 0; _x < 16; _x++)
            buffer_poke(_ex, (_y * 16 + _x) * 4, buffer_u32, _cols[string_pos(string_char_at(_rows[_y], _x + 1), _keys) - 1]);
    var _wo = new ProcGenWfcOptions();
    _wo.n = 3; _wo.symmetry = 2; _wo.ground = true;
    var _out = procgen_buffer_create(64 * 64 * 4);
    var _ctx = { e: _ex, o: _wo, b: _out, fails: 0 };
    _ext = pg_bench_time(method(_ctx, function() {
        var _w = procgen_wfc_create_overlapping(e, 0, 16, 14, 64, 64, 7, o);
        procgen_wfc_run(_w, 20);
        if (procgen_wfc_info(_w).status != ProcGenWfcStatus.Done) fails++;
        procgen_wfc_read(_w, b, 0);
        procgen_wfc_destroy(_w);
    }), _r);
    _log($"BENCH Wave function collapse 64 x 64 (Flowers example){_ctx.fails > 0 ? " NOT DONE" : ""}|{_ext}|-");
    buffer_delete(_ex);
    buffer_delete(_out);
    _log("bench done");
}
