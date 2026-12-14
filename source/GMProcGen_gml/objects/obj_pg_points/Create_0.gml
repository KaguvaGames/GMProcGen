/// Poisson-disk points, Delaunay triangles, Voronoi cells
area_x = 24;
area_y = 70;
area_w = 608;
area_h = 608;
map_seed = 5;
radius = 34;
by_noise = false;        // the distance follows a noise
show_cells = true;
show_edges = true;
relaxed = 0;
count = 0;
points = -1;
edges = -1;
edge_count = 0;
delaunay = 0;
voronoi = 0;
cells_vb = -1;
info = undefined;
time_text = "";
noise = procgen_noise_create(1);
procgen_noise_set_frequency(noise, 0.004);

free_all = function()
{
    if (delaunay > 0) procgen_delaunay_destroy(delaunay);
    if (voronoi > 0) procgen_shape_destroy(voronoi);
    if (cells_vb != -1) vertex_delete_buffer(cells_vb);
    if (points != -1) buffer_delete(points);
    if (edges != -1) buffer_delete(edges);
    delaunay = 0;
    voronoi = 0;
    cells_vb = -1;
    points = -1;
    edges = -1;
};

rebuild = function()
{
    free_all();
    var _t0 = get_timer();
    var _room = procgen_poisson_capacity(area_w, area_h, radius);
    points = procgen_buffer_create(_room * 8);
    if (by_noise) count = procgen_poisson_noise(points, 0, area_x, area_y, area_w, area_h, radius, radius * 3, noise, map_seed, 30);
    else count = procgen_poisson(points, 0, area_x, area_y, area_w, area_h, radius, map_seed, 30, false);
    if (count < 0) { pg_say(pg_last(), true); count = 0; }
    time_text = "points " + pg_ms(_t0);
    if (relaxed > 0) procgen_points_relax(points, 0, count, area_x, area_y, area_w, area_h, relaxed);
    _t0 = get_timer();
    delaunay = procgen_delaunay_create(points, 0, count);
    info = procgen_delaunay_info(delaunay);
    time_text += ", mesh " + pg_ms(_t0);
    edges = procgen_buffer_create(info.edges * 8);
    edge_count = procgen_delaunay_read_edges(delaunay, edges, 0);
    _t0 = get_timer();
    voronoi = procgen_delaunay_voronoi(delaunay, area_x, area_y, area_w, area_h);
    time_text += ", cells " + pg_ms(_t0);

    // one vertex buffer with every cell in its own colour: cells are convex, so a fan of triangles fills them
    cells_vb = vertex_create_buffer();
    vertex_begin(cells_vb, procgen_vertex_format());
    var _path = procgen_buffer_create(4096);
    for (var _i = 0; _i < count; _i++)
    {
        var _n = procgen_shape_read_path(voronoi, _i, _path, 0);
        var _c = make_colour_hsv(130 + 70 * procgen_hash(map_seed, _i, 0, 0), 110, 80 + 110 * procgen_hash(map_seed, _i, 1, 0));
        for (var _k = 1; _k < _n - 1; _k++)
        {
            var _corner = [0, _k, _k + 1];
            for (var _j = 0; _j < 3; _j++)
            {
                vertex_position_3d(cells_vb, buffer_peek(_path, _corner[_j] * 8, buffer_f32), buffer_peek(_path, _corner[_j] * 8 + 4, buffer_f32), 0);
                vertex_colour(cells_vb, _c, 1);
                vertex_texcoord(cells_vb, 0, 0);
            }
        }
    }
    vertex_end(cells_vb);
    vertex_freeze(cells_vb);
    buffer_delete(_path);
};
rebuild();
