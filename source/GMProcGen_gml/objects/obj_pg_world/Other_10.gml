// Autotest: the same number makes the same world again
var _again = new PgWorld(1234, island.points, island.count, island.triangles, island.triangle_count), _once = new PgWorld(1234, island.points, island.count, island.triangles, island.triangle_count);
pg_page_check("worlds page: the same number, the same world", array_equals(_again.heights, _once.heights) && array_length(_again.trees) == array_length(_once.trees) && array_length(_again.trees) > 50, $"{array_length(_again.trees)} trees, {array_length(_again.houses)} houses, {_again.make_ms} ms");
