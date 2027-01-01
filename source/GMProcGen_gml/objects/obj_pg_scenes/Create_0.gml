/// The showcase: scr_pg_scenes has the scenes, scr_pg_stage draws them.
/// A film: GMPROCGEN_FILM="scene;first second;pictures;pictures apart[;wide;high;dots]", pictures go to the folder procgen_show
film = os_browser == browser_not_a_browser ? environment_get_variable("GMPROCGEN_FILM") : "";
which = 0;
paused = false;
bare = false;
number = undefined;
picture = -1;
wide = 1280;
high = 720;
shot = 0;
shots = 0;
apart = 1;
var _small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
fine = 1;
if (film != "")
{
    var _p = string_split(film, ";");
    which = real(_p[0]);
    shots = real(_p[2]);
    apart = real(_p[3]);
    wide = array_length(_p) > 4 ? real(_p[4]) : 1920;
    high = array_length(_p) > 5 ? real(_p[5]) : 1080;
    fine = array_length(_p) > 6 ? real(_p[6]) : 2;
}
else if (_small) { wide = 960; high = 540; }
// the light picture: half as many dots each way, for slow graphics cards. Only the player switches it
light = false;
full_wide = wide;
full_high = high;
lighter = function(_on)
{
    light = _on;
    wide = _on ? full_wide div 2 : full_wide;
    high = _on ? full_high div 2 : full_high;
    if (surface_exists(picture)) surface_free(picture);
    scene.stage.shade_size = _on ? 1024 : 2048;
};
open = function(_k, _seed = undefined)
{
    if (scene != undefined) scene.clean();
    which = (_k + pg_scene_count()) mod pg_scene_count();
    number = _seed;
    scene = pg_scene_make(which, _seed);
    scene.stage.fine = fine;
    if (light) scene.stage.shade_size = 1024;
    left = 0;
};
scene = undefined;
left = 0;
drew = 0;
open(which);
if (film != "")
{
    // the film steps 1/60 of a second for every picture, whatever the computer needs for it
    var _from = round(real(string_split(film, ";")[1]) * 60);
    repeat (min(_from, 6000)) scene.step(1 / 60);
    show_debug_message($"GMPG film: scene {which} {scene.title}: {scene.fact}");
}
