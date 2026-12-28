var _dt = show != "" ? 1 / 60 : min(delta_time / 1000000, 0.05);
island.time += _dt;
wait += _dt;
if (island.grown < 1) island.grown = min(1, island.grown + _dt / 1.5);
if (keyboard_check_pressed(vk_space) || wait > (show != "" ? 2.7 : 4)) next();
if (show != "" && ++film_frames > 60 * 16) game_end();
