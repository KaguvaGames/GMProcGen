// Autotest: every kind of map is one piece: all its cells have a distance
for (kind = 3; kind >= 0; kind--)
{
    rebuild();
    var _lost = 0;
    for (var _i = 0; _i < PG_MAP_W * PG_MAP_H; _i++) if (buffer_peek(grid, _i, buffer_u8) != 0 && buffer_peek(steps, _i * 4, buffer_s32) < 0) _lost++;
    pg_page_check("dungeon page: every cell can be reached, " + kinds[kind], _lost == 0 && floor_cells > 0, _lost);
}
kind = 0;
pg_say(time_text);
