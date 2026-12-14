// Autotest: two fixed crossings, run to the end, then check every pair of neighbours
fixed_cells = [[10, 8, 4], [20, 12, 4]];
restart();
procgen_wfc_run(wfc, 20);
refresh();
var _bad = 0, _opposite = [2, 3, 0, 1];
var _edge = function(_v, _d) { return _d == 0 ? _v.edge_up : (_d == 1 ? _v.edge_right : (_d == 2 ? _v.edge_down : _v.edge_left)); };
for (var _cy = 0; _cy < PG_TILES_H; _cy++)
    for (var _cx = 0; _cx < PG_TILES_W; _cx++)
    {
        var _v = variants[buffer_peek(cells, (_cy * PG_TILES_W + _cx) * 4, buffer_u32)];
        for (var _d = 0; _d < 4; _d++)
        {
            var _nx = _cx + (_d == 1) - (_d == 3), _ny = _cy + (_d == 2) - (_d == 0);
            var _other = "0";
            if (_nx >= 0 && _ny >= 0 && _nx < PG_TILES_W && _ny < PG_TILES_H) _other = _edge(variants[buffer_peek(cells, (_ny * PG_TILES_W + _nx) * 4, buffer_u32)], _opposite[_d]);
            if (_edge(_v, _d) != _other) _bad++;
        }
    }
pg_page_check("tiles page: every pipe joins up and the border is closed", _bad == 0 && info.status == ProcGenWfcStatus.Done, _bad);
pg_page_check("tiles page: the fixed crossings are there", variants[buffer_peek(cells, (8 * PG_TILES_W + 10) * 4, buffer_u32)].tile == 4);
pg_say($"{info.steps} choices, {info.backtracks} taken back");
