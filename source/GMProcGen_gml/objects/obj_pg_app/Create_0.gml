/// GMProcGen demo app: shared state, footer, autotest. Persistent: lives across every demo room.

global.pg_last_message = "";
global.pg_last_bad = false;
global.pg_ok = extension_exists("GMProcGen") && is_string(procgen_get_version()) && procgen_get_version() != "";
window_set_caption("GMProcGen demo");
if (!global.pg_ok) pg_say("GMProcGen is not available on this platform", true);

// Unattended run (CI / test machines): GMPROCGEN_AUTOTEST=1, the command-line argument -autotest, or a build with the
// Autotest configuration (the browser has no environment). It runs the self-test, opens every page and runs its demo
// (user event 0), saves a screenshot of each to the save folder, writes gmprocgen_autotest_log.txt there (and "GMPG: "
// lines to the debug output / browser console) and quits.
autotest = PG_AUTOTEST_BUILD || environment_get_variable("GMPROCGEN_AUTOTEST") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-autotest") autotest = true;
autotest_rooms = [rm_pg_scenes, rm_pg_world, rm_pg_noise, rm_pg_wfc, rm_pg_tiles, rm_pg_points, rm_pg_shapes, rm_pg_dungeon, rm_pg_tests];
autotest_state = 0;          // 0 self-test, 1 pages, 2 end
autotest_index = -1;
autotest_timer = 0;
autotest_failed = 0;
last_room = room;

/// One line to <save folder>/gmprocgen_autotest_log.txt and to the debug output ("GMPG: ...")
global.pg_autotest_log = function(_line)
{
    show_debug_message("GMPG: " + _line);
    if (!global.pg_autotest) return;
    var _f = file_text_open_append(game_save_id + PG_LOG_FILE);
    file_text_write_string(_f, _line);
    file_text_writeln(_f);
    file_text_close(_f);
};
// Speed table (scr_pg_bench): GMPROCGEN_BENCH=1 or the argument -bench; it logs like the autotest and quits
bench = environment_get_variable("GMPROCGEN_BENCH") != "";
for (var _i = 0; _i < parameter_count(); _i++) if (parameter_string(_i) == "-bench") bench = true;
bench_timer = 0;
if (bench) autotest = true;
global.pg_autotest = autotest;
if (autotest)
{
    if (file_exists(game_save_id + PG_LOG_FILE)) file_delete(game_save_id + PG_LOG_FILE);
    // an error in the GML goes to the log, not to a window nobody closes
    if (os_browser == browser_not_a_browser) exception_unhandled_handler(function(_e) { global.pg_autotest_log("FAIL error: " + _e.longMessage); return 1; });
    global.pg_autotest_log($"start os_type={os_type} browser={os_browser} ok={global.pg_ok}");
    if (!global.pg_ok) { autotest_failed++; autotest_state = 2; }
}
if (os_browser == browser_not_a_browser && environment_get_variable("GMPROCGEN_SHOW") != "" && global.pg_ok) room_goto(rm_pg_world); // the film of the worlds
if (os_browser == browser_not_a_browser && environment_get_variable("GMPROCGEN_FILM") != "" && global.pg_ok) room_goto(rm_pg_scenes); // pictures of a showcase scene
