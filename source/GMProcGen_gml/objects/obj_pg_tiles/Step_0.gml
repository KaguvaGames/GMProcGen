// click: put a tile there before the collapse (pipes: a crossing, coast: grass); right click: take it away
var _cx = floor((device_mouse_x_to_gui(0) - 24) / PG_TILE), _cy = floor((device_mouse_y_to_gui(0) - 90) / PG_TILE);
if (_cx >= 0 && _cy >= 0 && _cx < PG_TILES_W && _cy < PG_TILES_H && (mouse_check_button_pressed(mb_left) || mouse_check_button_pressed(mb_right)))
{
    for (var _i = array_length(fixed_cells) - 1; _i >= 0; _i--) if (fixed_cells[_i][0] == _cx && fixed_cells[_i][1] == _cy) array_delete(fixed_cells, _i, 1);
    if (mouse_check_button_pressed(mb_left)) array_push(fixed_cells, [_cx, _cy, which == 0 ? 4 : 1]);
    restart();
}
if (info.status == ProcGenWfcStatus.Contradiction) { map_seed++; procgen_wfc_reset(wfc, map_seed); }
if (info.status != ProcGenWfcStatus.Done) { procgen_wfc_step(wfc, speeds[pace]); refresh(); }
