/// Polygon booleans, offsets and triangles, rebuilt every frame
ops = ["Union", "Intersection", "Difference", "Xor"];
joins = ["Square", "Bevel", "Round", "Miter"];
op = 2;
join = 2;
delta = 0;
outline = false;         // thick outlines instead of filled shapes
refined = true;
show_triangles = true;
angle = 0;
turning = true;
mouse_px = 400;
mouse_py = 380;
result_vb = -1;
result = 0;
time_text = "";
triangle_count = 0;

/// Adds a path made of an array [x0, y0, x1, y1...] to a shape
add_path = function(_shape, _values)
{
    var _b = procgen_points_buffer(_values);
    procgen_shape_add_path(_shape, _b, 0, array_length(_values) div 2);
    buffer_delete(_b);
};
star = function(_x, _y, _outer, _inner, _tips, _turn)
{
    var _v = [];
    for (var _i = 0; _i < _tips * 2; _i++)
    {
        var _r = (_i mod 2 == 0) ? _outer : _inner, _d = _turn + _i * 180 / _tips;
        array_push(_v, _x + lengthdir_x(_r, _d), _y + lengthdir_y(_r, _d));
    }
    return _v;
};
rebuild = function()
{
    if (result_vb != -1) vertex_delete_buffer(result_vb);
    if (result > 0) procgen_shape_destroy(result);
    var _a = procgen_shape_create(), _b = procgen_shape_create();
    // a star with a hole, and a ring of stars around the mouse
    add_path(_a, star(328, 374, 280, 120, 7, angle));
    add_path(_a, star(328, 374, 70, 70, 16, 0));
    add_path(_b, star(mouse_px, mouse_py, 130, 130, 24, 0));
    add_path(_b, star(mouse_px, mouse_py, 70, 34, 5, -angle * 2));
    var _t0 = get_timer();
    result = procgen_shape_boolean(_a, _b, op, ProcGenFill.EvenOdd);
    if (delta != 0 || outline)
    {
        var _grown = procgen_shape_offset(result, outline ? max(2, abs(delta)) : delta, join, outline ? ProcGenEnd.Joined : ProcGenEnd.Polygon, 2, 0);
        procgen_shape_destroy(result);
        result = _grown;
    }
    triangle_count = procgen_shape_triangle_count(result, refined);
    time_text = pg_ms(_t0);
    result_vb = procgen_shape_vertex_buffer(result, make_colour_rgb(90, 150, 210), 1, refined);
    procgen_shape_destroy(_a);
    procgen_shape_destroy(_b);
};
rebuild();
