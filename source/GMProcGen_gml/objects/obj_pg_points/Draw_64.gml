pg_draw_header("Points", "Random points that keep their distance, the triangles between them, and the area closest to each one. Move the mouse over them.");
draw_set_colour(make_colour_rgb(22, 25, 34));
draw_rectangle(area_x, area_y, area_x + area_w, area_y + area_h, false);
if (show_cells) vertex_submit(cells_vb, pr_trianglelist, -1);

// the cell under the mouse, found with procgen_delaunay_nearest
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0), _near = -1;
if (count > 0 && point_in_rectangle(_mx, _my, area_x, area_y, area_x + area_w, area_y + area_h)) _near = procgen_delaunay_nearest(delaunay, _mx, _my);

if (show_edges)
{
    draw_set_colour(c_white);
    draw_set_alpha(0.35);
    draw_primitive_begin(pr_linelist);
    for (var _i = 0; _i < edge_count; _i++)
    {
        var _a = buffer_peek(edges, _i * 8, buffer_u32) * 8, _b = buffer_peek(edges, _i * 8 + 4, buffer_u32) * 8;
        draw_vertex(buffer_peek(points, _a, buffer_f32), buffer_peek(points, _a + 4, buffer_f32));
        draw_vertex(buffer_peek(points, _b, buffer_f32), buffer_peek(points, _b + 4, buffer_f32));
        if (_i mod 400 == 399) { draw_primitive_end(); draw_primitive_begin(pr_linelist); }
    }
    draw_primitive_end();
    draw_set_alpha(1);
}
draw_set_colour(PG_COL_TEXT);
for (var _i = 0; _i < count; _i++)
{
    var _px = buffer_peek(points, _i * 8, buffer_f32), _py = buffer_peek(points, _i * 8 + 4, buffer_f32);
    draw_rectangle(_px - 1, _py - 1, _px + 1, _py + 1, false);
}
if (_near >= 0)
{
    var _path = procgen_buffer_create(4096), _n = procgen_shape_read_path(voronoi, _near, _path, 0);
    draw_set_colour(PG_COL_ACCENT);
    for (var _i = 0; _i < _n; _i++)
    {
        var _k = (_i + 1) mod _n;
        draw_line_width(buffer_peek(_path, _i * 8, buffer_f32), buffer_peek(_path, _i * 8 + 4, buffer_f32), buffer_peek(_path, _k * 8, buffer_f32), buffer_peek(_path, _k * 8 + 4, buffer_f32), 3);
    }
    buffer_delete(_path);
}

var _x = 660, _y = 70, _w = 290;
var _was = [radius, map_seed, by_noise, relaxed];
radius = pg_ui_number(_x, _y, _w, "distance", radius, 4, 10, 120);
map_seed = pg_ui_number(_x + _w + 16, _y, _w, "seed", map_seed, 1, 0, 999999);
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "distance follows a noise", by_noise)) by_noise = !by_noise;
relaxed = pg_ui_number(_x + _w + 16, _y, _w, "evening out", relaxed, 1, 0, 50);
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "Voronoi cells", show_cells)) show_cells = !show_cells;
if (pg_ui_button(_x + _w + 16, _y, _w, 30, "Delaunay edges", show_edges)) show_edges = !show_edges;
if (!array_equals(_was, [radius, map_seed, by_noise, relaxed])) rebuild();
_y += 52;
_y = pg_ui_rows(_x, _y, [
    ["points", string(count)],
    ["triangles", string(info.triangles) + ", " + string(info.edges) + " edges, " + string(info.hull) + " points outside"],
    ["time", time_text],
    ["under the mouse", _near < 0 ? "-" : "point " + string(_near)],
], 150, 450);
_y += 14;
pg_ui_para(_x, _y, "Poisson-disk points look natural: no clumps and no grid. Use them for trees, rocks, enemies or stars. The Delaunay triangulation joins each point to its neighbours: roads between towns, links between rooms, terrain. The Voronoi cells divide the land into regions, ready as polygons for drawing, collisions or clicking.", 596);
