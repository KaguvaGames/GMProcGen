if (!scene.stage.good) exit;
if (!surface_exists(picture)) picture = surface_create(wide, high);
var _t0 = get_timer();
scene.draw(picture, wide, high);
drew = lerp(drew, (get_timer() - _t0) / 1000, 0.1);
gpu_set_texfilter(true);
gpu_set_blendenable(false);
draw_surface_stretched(picture, 0, 0, room_width, room_height);
gpu_set_blendenable(true);
gpu_set_texfilter(false);
if (film != "")
{
    surface_save(picture, "procgen_show/" + string_replace_all(string_format(shot, 4, 0), " ", "0") + ".png");
    if (++shot >= shots) { show_debug_message("GMPG film: done " + scene.fact); game_end(); exit; }
    repeat (apart) scene.step(1 / 60);
}
