// Autotest: the triangles have the same area as the shape, for every operation
turning = false;
mouse_px = 420;
mouse_py = 300;
for (op = 0; op < 4; op++)
{
    rebuild();
    var _data = procgen_buffer_create(max(1, triangle_count) * 24), _sum = 0;
    procgen_shape_read_triangles(result, refined, _data, 0);
    for (var _i = 0; _i < triangle_count; _i++)
    {
        var _v = [];
        for (var _k = 0; _k < 6; _k++) _v[_k] = buffer_peek(_data, _i * 24 + _k * 4, buffer_f32);
        _sum += ((_v[2] - _v[0]) * (_v[5] - _v[1]) - (_v[3] - _v[1]) * (_v[4] - _v[0])) / 2;
    }
    buffer_delete(_data);
    pg_page_check("shapes page: triangles fill the " + ops[op], abs(_sum - procgen_shape_area(result)) < 0.5, $"{_sum} of {procgen_shape_area(result)}");
}
op = 2;
delta = -8;
rebuild();
pg_say(time_text);
