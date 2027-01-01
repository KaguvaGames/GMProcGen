if (film != "" || bare) exit;
if (!scene.stage.good) { pg_ui_para(40, 120, "This page needs a graphics card with floating point pictures.", 700); exit; }
draw_set_alpha(0.45);
draw_set_colour(c_black);
draw_rectangle(0, 0, 640, 96, false);
draw_set_alpha(1);
pg_ui_text(24, 12, $"{which + 1} of {pg_scene_count()}: {scene.title}", PG_COL_ACCENT);
pg_ui_text(24, 38, scene.help, c_white);
pg_ui_text(24, 64, scene.fact, PG_COL_TEXT);
var _w = display_get_gui_width(), _y = display_get_gui_height() - 80;
if (pg_ui_button(24, _y, 110, 40, "< Before")) open(which - 1);
if (pg_ui_button(144, _y, 110, 40, "Next >")) open(which + 1);
if (pg_ui_button(264, _y, 150, 40, "Another number")) open(which, irandom(9999));
if (pg_ui_button(424, _y, 90, 40, "Again")) open(which, number);
if (pg_ui_button(524, _y, 130, 40, light ? "Full picture" : "Light picture")) lighter(!light);
pg_ui_text(_w - 24, _y + 12, "Left, right   SPACE: number   R: again   P: pause   L: light   H: hide", c_white, fa_right);
