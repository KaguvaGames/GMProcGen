// Footer: version, open handles, the last message
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
if (global.pg_ok) pg_ui_text(12, _h - 25, $"{procgen_get_version()}  |  handles: {procgen_handle_count()}  |  {fps} fps", PG_COL_DIM);
if (global.pg_last_message != "") pg_ui_text(_w - 12, _h - 25, pg_fit(global.pg_last_message, _w - 880), global.pg_last_bad ? PG_COL_BAD : PG_COL_OK, fa_right);
