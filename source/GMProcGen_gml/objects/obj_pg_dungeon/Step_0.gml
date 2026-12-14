// click a cell: measure the distances from there
var _cx = floor((device_mouse_x_to_gui(0) - 24) / 8), _cy = floor((device_mouse_y_to_gui(0) - 70) / 8);
if (mouse_check_button_pressed(mb_left) && _cx >= 0 && _cy >= 0 && _cx < PG_MAP_W && _cy < PG_MAP_H && buffer_peek(grid, _cy * PG_MAP_W + _cx, buffer_u8) != 0)
{
    start_x = _cx;
    start_y = _cy;
    recolour();
}
