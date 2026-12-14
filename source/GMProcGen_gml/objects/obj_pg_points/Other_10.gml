// Autotest: the cells of all the points fill the rectangle exactly once
by_noise = true;
radius = 22;
rebuild();
var _sum = 0;
for (var _i = 0; _i < count; _i++) _sum += abs(procgen_shape_path_area(voronoi, _i));
pg_page_check("points page: the cells fill the area", abs(_sum - area_w * area_h) < 1, _sum);
pg_page_check("points page: points - edges + triangles = 1", count - info.edges + info.triangles == 1);
pg_say(time_text);
