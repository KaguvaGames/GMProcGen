pg_draw_header("Caves and dungeons", "Every place can be reached. Click a cell to colour the map by the steps from there.");
picture.show(24, 70, 8);
if (show_outline && shape > 0)
{
    draw_set_colour(make_colour_rgb(120, 200, 255));
    draw_primitive_begin(pr_linelist);
    var _paths = procgen_shape_path_count(shape), _used = 0;
    var _path = procgen_buffer_create(65536);
    for (var _i = 0; _i < _paths; _i++)
    {
        var _n = procgen_shape_read_path(shape, _i, _path, 0);
        for (var _k = 0; _k < _n; _k++)
        {
            var _j = (_k + 1) mod _n;
            draw_vertex(24 + 8 * buffer_peek(_path, _k * 8, buffer_f32), 70 + 8 * buffer_peek(_path, _k * 8 + 4, buffer_f32));
            draw_vertex(24 + 8 * buffer_peek(_path, _j * 8, buffer_f32), 70 + 8 * buffer_peek(_path, _j * 8 + 4, buffer_f32));
            if (++_used mod 400 == 0) { draw_primitive_end(); draw_primitive_begin(pr_linelist); }
        }
    }
    draw_primitive_end();
    buffer_delete(_path);
}
draw_set_colour(PG_COL_OK);
draw_circle(24 + start_x * 8 + 4, 70 + start_y * 8 + 4, 5, false);
if (info != undefined)
{
    for (var _i = 0; _i < array_length(rooms); _i++)
    {
        var _r = rooms[_i], _rx = 24 + (_r.x + _r.width / 2) * 8, _ry = 70 + (_r.y + _r.height / 2) * 8 - 8;
        if (_i == info.start_room) _ry += 14;
        pg_ui_text(_rx, _ry, (_i == info.end_room) ? "END" : ((_i == info.start_room) ? "START" : string(_r.depth)), c_white, fa_center);
    }
}

var _x = 850, _y = 70, _w = 406;
var _was = [kind, map_seed, room_count, open_share, braid, show_heat];
kind = pg_ui_cycle(_x, _y, _w, "map", kinds, kind);
_y += 40;
map_seed = pg_ui_number(_x, _y, _w, "seed", map_seed, 1, 0, 999999);
_y += 40;
if (kind <= 1) room_count = pg_ui_number(_x, _y, _w, "rooms at most", room_count, 2, 2, 60);
else if (kind == 2) open_share = pg_ui_number(_x, _y, _w, "walls at the start", open_share, 0.01, 0.3, 0.6, 2);
else braid = pg_ui_number(_x, _y, _w, "dead ends opened", braid, 0.1, 0, 1, 1);
_y += 40;
if (pg_ui_button(_x, _y, 195, 30, "distances", show_heat)) show_heat = !show_heat;
if (pg_ui_button(_x + 211, _y, 195, 30, "outlines", show_outline)) show_outline = !show_outline;
var _now = [kind, map_seed, room_count, open_share, braid, show_heat];
if (!array_equals(_was, _now)) { if (_was[5] != show_heat) recolour(); else rebuild(); }
_y += 48;
var _rows = [
    ["size", $"{PG_MAP_W} x {PG_MAP_H}, {floor_cells} cells to walk on"],
    ["furthest", $"{furthest} steps"],
    ["outlines", $"{procgen_shape_path_count(shape)} polygons"],
    ["time", time_text],
];
if (info != undefined) array_push(_rows, ["rooms", $"{info.rooms}, {info.links} corridors"]);
_y = pg_ui_rows(_x, _y, _rows, 90, 320);
_y += 10;
pg_ui_para(24, 572, "The numbers are rooms to cross from the start: use them to place keys, harder enemies and treasure. Rooms with one corridor are dead ends. procgen_shape_from_grid turns the walls into polygons for collisions and lights, and procgen_grid_autotile picks the right wall tile for each cell (4 sides, 8 neighbours or a 47-tile blob set).", 1230);
