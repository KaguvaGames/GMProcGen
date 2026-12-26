// a new page starts with an empty footer
if (room != last_room) { last_room = room; global.pg_last_message = ""; }

if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_pg_menu) room_goto(rm_pg_menu);
    else if (os_browser == browser_not_a_browser) game_end();
}

if (bench)
{
    if (++bench_timer == 5) { pg_bench_run(); bench = false; autotest = false; if (os_browser == browser_not_a_browser) game_end(); }
    exit;
}
if (!autotest) exit;
autotest_timer++;
switch (autotest_state)
{
    case 0:
        if (autotest_timer < 5) break;
        global.pg_autotest_log(procgen_get_version());
        var _t0 = get_timer();
        var _res = pg_run_checks();
        var _ms = (get_timer() - _t0) / 1000, _bad = 0;
        for (var _i = 0; _i < array_length(_res); _i++)
        {
            var _c = _res[_i];
            if (!_c.pass) _bad++;
            global.pg_autotest_log((_c.pass ? "PASS " : "FAIL ") + _c.name + (_c.pass ? "" : "  (" + _c.detail + ")"));
        }
        autotest_failed += _bad;
        global.pg_autotest_log($"checks: {array_length(_res) - _bad} passed, {_bad} failed, {array_length(_res)} total ({round(_ms)} ms)");
        autotest_state = 1;
        autotest_timer = 0;
        break;

    case 1: // every page: run its demo (user event 0), wait, screenshot
        if (autotest_index >= 0 && autotest_timer == 20) with (all) if (object_index != obj_pg_app) event_user(0);
        if (autotest_index < 0 || autotest_timer >= 150)
        {
            if (autotest_index >= 0)
            {
                var _name = room_get_name(room);
                if (os_browser == browser_not_a_browser) screen_save(game_save_id + "gmprocgen_autotest_" + _name + ".png");
                global.pg_autotest_log($"page {_name}: fps={fps} handles={procgen_handle_count()} footer='{global.pg_last_message}'");
            }
            autotest_index++;
            autotest_timer = 0;
            if (autotest_index < array_length(autotest_rooms)) room_goto(autotest_rooms[autotest_index]);
            else { room_goto(rm_pg_menu); autotest_state = 2; }
        }
        break;

    case 2:
        if (autotest_timer < 10) break;
        var _left = global.pg_ok ? procgen_handle_count() : 0;
        if (_left != 0) autotest_failed++;
        global.pg_autotest_log((_left == 0 ? "PASS" : "FAIL") + $" every page closed its handles ({_left} left)");
        global.pg_autotest_log(autotest_failed == 0 ? "done RESULT=PASS" : $"done RESULT=FAIL ({autotest_failed} failed)");
        autotest = false;
        if (os_browser == browser_not_a_browser) game_end();
        break;
}
