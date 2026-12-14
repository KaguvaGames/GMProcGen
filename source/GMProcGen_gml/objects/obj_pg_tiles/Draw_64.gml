pg_draw_header("Tiles", "Click a cell to put a tile there first (pipes: a crossing, coast: grass), right click to take it away.");
var _n = array_length(variants);
for (var _cy = 0; _cy < PG_TILES_H; _cy++)
    for (var _cx = 0; _cx < PG_TILES_W; _cx++)
    {
        var _at = (_cy * PG_TILES_W + _cx) * 4, _v = buffer_peek(cells, _at, buffer_u32);
        var _px = 24 + _cx * PG_TILE, _py = 90 + _cy * PG_TILE;
        if (_v < _n)
        {
            draw_set_colour(make_colour_rgb(30, 34, 44));
            draw_rectangle(_px, _py, _px + PG_TILE - 1, _py + PG_TILE - 1, false);
            show_variant(variants[_v], _px, _py);
        }
        else
        {
            // open: the darker, the fewer tiles still fit
            var _left = buffer_peek(choices_left, _at, buffer_u32) / _n;
            draw_set_colour(merge_colour(make_colour_rgb(70, 52, 92), make_colour_rgb(128, 120, 150), _left));
            draw_rectangle(_px, _py, _px + PG_TILE - 2, _py + PG_TILE - 2, false);
        }
    }
draw_set_colour(PG_COL_ACCENT);
for (var _i = 0; _i < array_length(fixed_cells); _i++)
{
    var _fx = 24 + fixed_cells[_i][0] * PG_TILE, _fy = 90 + fixed_cells[_i][1] * PG_TILE;
    draw_rectangle(_fx, _fy, _fx + PG_TILE - 1, _fy + PG_TILE - 1, true);
}

var _x = 660, _y = 90, _w = 290;
var _which = pg_ui_cycle(_x, _y, _w, "tiles", sets, which);
pace = pg_ui_cycle(_x + _w + 16, _y, _w, "steps", speed_names, pace);
_y += 40;
var _seed = pg_ui_number(_x, _y, _w, "seed", map_seed, 1, 0, 999999);
var _closed = closed;
if (pg_ui_button(_x + _w + 16, _y, _w, 30, "closed border", closed)) _closed = !closed;
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "again") || _which != which || _seed != map_seed || _closed != closed)
{
    if (_which == which && _seed == map_seed && _closed == closed) _seed++;
    if (_which != which) fixed_cells = [];
    which = _which;
    map_seed = _seed;
    closed = _closed;
    restart();
}
_y += 52;
var _status = ["ready", "running", "done", "dead end: starting again"];
_y = pg_ui_rows(_x, _y, [
    ["status", _status[info.status], info.status == ProcGenWfcStatus.Done ? PG_COL_OK : PG_COL_TEXT],
    ["tiles", string(_n) + " forms (turned) of " + (which == 0 ? "6" : "5") + " tiles"],
    ["cells left", string(info.open_cells) + " of " + string(info.cells)],
    ["choices", string(info.steps) + ", " + string(info.backtracks) + " taken back"],
], 130, 460);
_y += 14;
pg_ui_para(_x, _y, "Each tile names its four edges, clockwise. Two tiles fit when the names of their touching edges match, read from both sides. GMProcGen makes the turned and mirrored forms itself. Constraints come before the first step: here a closed border (every edge that leaves the map has a given name) and the cells you click. One that leaves no solution is refused.", 596);
