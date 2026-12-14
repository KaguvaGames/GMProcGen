/// Wave function collapse with tiles. Pipes: edges are "0" (nothing) or "1" (pipe). Coast: each edge names the two
/// corners it joins (w water, g grass), read clockwise: "wg" fits "gw".
#macro PG_TILES_W 30
#macro PG_TILES_H 20
#macro PG_TILE 20
sets = ["Pipes", "Coast"];
which = 0;
map_seed = 3;
closed = true;
pace = 1;
speed_names = ["1 a frame", "5 a frame", "all at once"];
speeds = [1, 5, 1000000];
tileset = 0;
wfc = 0;
variants = [];           // ProcGenTileVariant of every tile form
cells = procgen_buffer_create(PG_TILES_W * PG_TILES_H * 4);
choices_left = procgen_buffer_create(PG_TILES_W * PG_TILES_H * 4);
info = undefined;
fixed_cells = [];        // [x, y, tile]: put by the player

restart = function()
{
    if (wfc > 0) procgen_wfc_destroy(wfc);
    if (tileset > 0) procgen_tileset_destroy(tileset);
    tileset = procgen_tileset_create();
    if (which == 0)
    {
        procgen_tileset_add(tileset, "0", "0", "0", "0", 6, 1, false);      // 0 empty
        procgen_tileset_add(tileset, "1", "0", "1", "0", 3, 2, false);      // 1 straight
        procgen_tileset_add(tileset, "1", "1", "0", "0", 2, 4, false);      // 2 corner
        procgen_tileset_add(tileset, "1", "1", "0", "1", 1, 4, false);      // 3 junction
        procgen_tileset_add(tileset, "1", "1", "1", "1", 0.5, 1, false);    // 4 crossing
        procgen_tileset_add(tileset, "1", "0", "0", "0", 0.2, 4, false);    // 5 end
        procgen_tileset_forbid_tiles(tileset, 5, 5);                        // no pipe that is only two ends
    }
    else
    {
        procgen_tileset_add(tileset, "ww", "ww", "ww", "ww", 8, 1, false);  // 0 water
        procgen_tileset_add(tileset, "gg", "gg", "gg", "gg", 8, 1, false);  // 1 grass
        procgen_tileset_add(tileset, "wg", "gw", "ww", "ww", 1, 4, false);  // 2 one corner of grass
        procgen_tileset_add(tileset, "gg", "gw", "ww", "wg", 1.5, 4, false); // 3 straight shore
        procgen_tileset_add(tileset, "gw", "wg", "gg", "gg", 1, 4, false);  // 4 one corner of water
    }
    variants = [];
    var _n = procgen_tileset_variant_count(tileset);
    for (var _i = 0; _i < _n; _i++) array_push(variants, procgen_tileset_variant(tileset, _i));
    wfc = procgen_wfc_create_tiled(tileset, PG_TILES_W, PG_TILES_H, false, map_seed);
    if (closed) procgen_wfc_set_border(wfc, ProcGenSide.All, which == 0 ? "0" : "ww");
    for (var _i = 0; _i < array_length(fixed_cells); _i++)
    {
        var _f = fixed_cells[_i];
        if (procgen_wfc_set_tile(wfc, _f[0], _f[1], _f[2]) < 0)
        {
            pg_say(pg_last(), true);
            array_delete(fixed_cells, _i, 1);
            _i--;
        }
    }
    refresh();
};
refresh = function()
{
    info = procgen_wfc_info(wfc);
    procgen_wfc_read(wfc, cells, 0);
    procgen_wfc_read_options(wfc, choices_left, 0);
};

show_variant = function(_v, _x, _y)
{
    var _edges = [_v.edge_up, _v.edge_right, _v.edge_down, _v.edge_left], _m = PG_TILE / 2;
    if (which == 0)
    {
        draw_set_colour(make_colour_rgb(110, 200, 220));
        for (var _d = 0; _d < 4; _d++)
        {
            if (_edges[_d] != "1") continue;
            var _ex = (_d == 1) - (_d == 3), _ey = (_d == 2) - (_d == 0);
            draw_rectangle(_x + _m - 3 + min(0, _ex * _m), _y + _m - 3 + min(0, _ey * _m), _x + _m + 2 + max(0, _ex * _m - 3 * _ex), _y + _m + 2 + max(0, _ey * _m - 3 * _ey), false);
        }
        if (_v.tile == 5) draw_circle(_x + _m, _y + _m, 6, false);
    }
    else
    {
        // the corners clockwise from the top left
        for (var _c = 0; _c < 4; _c++)
        {
            draw_set_colour(string_char_at(_edges[_c], 1) == "g" ? make_colour_rgb(104, 178, 80) : make_colour_rgb(46, 104, 180));
            var _cx = _x + ((_c == 1 || _c == 2) ? _m : 0), _cy = _y + ((_c >= 2) ? _m : 0);
            draw_rectangle(_cx, _cy, _cx + _m - 1, _cy + _m - 1, false);
        }
    }
};
restart();
