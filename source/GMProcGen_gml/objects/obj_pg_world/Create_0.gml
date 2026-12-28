/// Worlds from numbers: scr_pg_world has all of it
show = os_browser == browser_not_a_browser ? environment_get_variable("GMPROCGEN_SHOW") : ""; // the film: pictures in the folder show
film_frames = 0;
seeds = [3, 9, 13, 2, 27, 44];
which = 0;
island = new PgIsland(seeds[0]);
wait = 0;
if (show != "") surface_resize(application_surface, 1920, 1080);
next = function()
{
    which++;
    island.show(which < array_length(seeds) ? seeds[which] : irandom(99999));
    wait = 0;
};
