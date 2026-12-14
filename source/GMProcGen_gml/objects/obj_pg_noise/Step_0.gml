// drag the map, zoom with the wheel around the middle
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
var _over = point_in_rectangle(_mx, _my, 24, 70, 24 + 608, 70 + 608);
var _scale = 608 / PG_NOISE_CELLS, _redo = false;
if (_over && mouse_check_button_pressed(mb_left)) { drag = true; drag_x = _mx; drag_y = _my; }
if (!mouse_check_button(mb_left)) drag = false;
if (drag && (_mx != drag_x || _my != drag_y))
{
    view_x -= (_mx - drag_x) / _scale / zoom;
    view_y -= (_my - drag_y) / _scale / zoom;
    drag_x = _mx;
    drag_y = _my;
    _redo = true;
}
var _wheel = mouse_wheel_up() - mouse_wheel_down();
if (_over && _wheel != 0)
{
    var _half = PG_NOISE_CELLS / 2, _cx = view_x + _half / zoom, _cy = view_y + _half / zoom;
    zoom = clamp(zoom * power(1.25, _wheel), 0.05, 40);
    view_x = _cx - _half / zoom;
    view_y = _cy - _half / zoom;
    _redo = true;
}
if (moving) { time += 0.6; _redo = true; }
if (_redo) refill();
