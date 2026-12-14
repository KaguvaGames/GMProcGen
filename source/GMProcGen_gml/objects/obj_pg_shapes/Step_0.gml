var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
if (point_in_rectangle(_mx, _my, 24, 70, 632, 678)) { mouse_px = _mx; mouse_py = _my; }
if (turning) angle += 0.4;
rebuild();
