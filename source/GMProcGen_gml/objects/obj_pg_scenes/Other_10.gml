// Autotest: every scene can be made, plays and leaves nothing behind
for (var _k = 0; _k < pg_scene_count(); _k++)
{
    scene.clean();
    var _before = procgen_handle_count();
    scene = pg_scene_make(_k);
    repeat (240) scene.step(1 / 60);
    if (scene.stage.good && surface_exists(picture)) scene.draw(picture, wide, high);
    var _t = scene.title, _f = scene.fact, _good = !variable_struct_exists(scene, "done") || scene.done;
    scene.clean();
    pg_page_check($"showcase page: {_t}", _good && _f != "" && procgen_handle_count() == _before, $"{_f}, handles {_before} -> {procgen_handle_count()}");
    scene = pg_scene_make(0);
}
open(which);
// How long one picture takes; reading one dot back waits for the graphics card
if (scene.stage.good)
{
    for (var _l = 0; _l < 2; _l++)
    {
        lighter(_l == 1);
        repeat (60) scene.step(1 / 60);
        picture = surface_create(wide, high);
        var _t0 = 0;
        for (var _i = 0; _i < 9; _i++)
        {
            if (_i == 1) _t0 = get_timer();
            scene.draw(picture, wide, high);
            surface_getpixel(picture, 0, 0);
        }
        global.pg_autotest_log($"showcase, {_l == 1 ? "light" : "full"} picture {wide} x {high}: {(get_timer() - _t0) / 8000} ms each");
    }
    lighter(false);
    open(which);
}
