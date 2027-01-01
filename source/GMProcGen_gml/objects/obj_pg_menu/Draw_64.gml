var _w = display_get_gui_width();
pg_ui_text(_w / 2, 50, "GMProcGen", PG_COL_ACCENT, fa_center);
pg_ui_text(_w / 2, 78, global.pg_ok ? procgen_get_version() : "GMProcGen is not running: see the message below", PG_COL_DIM, fa_center);
pg_ui_text(_w / 2, 102, "Fast procedural generation for GameMaker. One seed, the same world on every platform.", PG_COL_TEXT, fa_center);
var _y = 132;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (pg_ui_button(_w / 2 - 440, _y, 300, 46, string(_i + 1) + ".  " + _p[0]) && global.pg_ok) room_goto(_p[1]);
    draw_set_colour(PG_COL_DIM);
    draw_text_ext(_w / 2 - 120, _y + 4, _p[2], 20, 600);
    _y += 56;
}
pg_ui_text(_w / 2, _y + 14, "FastNoiseLite (c) Jordan Peck, MIT.  Clipper2 (c) Angus Johnson, BSL-1.0.  earcut (c) Mapbox, ISC.", PG_COL_DIM, fa_center);
