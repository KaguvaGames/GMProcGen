pg_draw_header("Shapes", "A star and a ring that follows the mouse, combined, grown and cut into triangles again every frame.");
draw_set_colour(make_colour_rgb(22, 25, 34));
draw_rectangle(24, 70, 632, 678, false);
if (result_vb != -1) vertex_submit(result_vb, pr_trianglelist, -1);

if (show_triangles && triangle_count > 0)
{
    var _data = procgen_buffer_create(triangle_count * 24);
    procgen_shape_read_triangles(result, refined, _data, 0);
    draw_set_colour(c_white);
    draw_set_alpha(0.3);
    draw_primitive_begin(pr_linelist);
    for (var _i = 0; _i < triangle_count; _i++)
    {
        for (var _k = 0; _k < 3; _k++)
        {
            var _p = _i * 24 + _k * 8, _q = _i * 24 + ((_k + 1) mod 3) * 8;
            draw_vertex(buffer_peek(_data, _p, buffer_f32), buffer_peek(_data, _p + 4, buffer_f32));
            draw_vertex(buffer_peek(_data, _q, buffer_f32), buffer_peek(_data, _q + 4, buffer_f32));
        }
        if (_i mod 100 == 99) { draw_primitive_end(); draw_primitive_begin(pr_linelist); }
    }
    draw_primitive_end();
    draw_set_alpha(1);
    buffer_delete(_data);
}
// the outlines: holes in another colour
var _paths = procgen_shape_path_count(result), _corners = 0;
for (var _i = 0; _i < _paths; _i++)
{
    var _n = procgen_shape_path_size(result, _i);
    if (_n < 2) continue;
    _corners += _n;
    var _path = procgen_buffer_create(_n * 8);
    procgen_shape_read_path(result, _i, _path, 0);
    draw_set_colour(procgen_shape_path_area(result, _i) < 0 ? PG_COL_BAD : PG_COL_ACCENT);
    for (var _k = 0; _k < _n; _k++)
    {
        var _j = (_k + 1) mod _n;
        draw_line_width(buffer_peek(_path, _k * 8, buffer_f32), buffer_peek(_path, _k * 8 + 4, buffer_f32), buffer_peek(_path, _j * 8, buffer_f32), buffer_peek(_path, _j * 8 + 4, buffer_f32), 2);
    }
    buffer_delete(_path);
}

var _x = 660, _y = 70, _w = 290;
op = pg_ui_cycle(_x, _y, _w, "star and ring", ops, op);
if (pg_ui_button(_x + _w + 16, _y, _w, 30, "turning", turning)) turning = !turning;
_y += 40;
delta = pg_ui_number(_x, _y, _w, "grow", delta, 4, -60, 60);
join = pg_ui_cycle(_x + _w + 16, _y, _w, "corners", joins, join);
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "thick outline (grow = width)", outline)) outline = !outline;
if (pg_ui_button(_x + _w + 16, _y, _w, 30, "show triangles", show_triangles)) show_triangles = !show_triangles;
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "refined triangles", refined)) refined = !refined;
_y += 52;
_y = pg_ui_rows(_x, _y, [
    ["paths", string(_paths) + ", " + string(_corners) + " corners"],
    ["triangles", string(triangle_count)],
    ["area", string_format(procgen_shape_area(result), 1, 1)],
    ["mouse inside", procgen_shape_contains(result, mouse_px, mouse_py) ? "yes" : "no"],
    ["combine, grow, cut", time_text],
], 170, 430);
_y += 14;
pg_ui_para(_x, _y, "Yellow lines are outlines, red ones are holes. Use shapes for destructible ground (subtract a circle at every explosion), light and collision outlines, territory, or drawing filled polygons with holes: procgen_shape_vertex_buffer gives a vertex buffer ready to draw.", 596);
