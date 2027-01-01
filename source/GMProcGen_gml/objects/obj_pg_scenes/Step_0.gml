if (film != "") exit;
if (keyboard_check_pressed(vk_right)) open(which + 1);
if (keyboard_check_pressed(vk_left)) open(which - 1);
if (keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter)) open(which, irandom(9999));
if (keyboard_check_pressed(ord("R"))) open(which, number);
if (keyboard_check_pressed(ord("P"))) paused = !paused;
if (keyboard_check_pressed(ord("H"))) bare = !bare;
if (keyboard_check_pressed(ord("L"))) lighter(!light);
if (paused) exit;
// always steps of 1/60 of a second
left = min(left + delta_time / 1000000, 0.1);
while (left >= 1 / 60)
{
    left -= 1 / 60;
    scene.step(1 / 60);
}
if (scene.time > scene.seconds + 2.5) open(which + 1);
