pg_draw_header("Wave function collapse", "Every cell starts as every pattern of the example at once (the blurred colours) and is decided bit by bit.");
picture.show(24, 70, 608 / PG_WFC_SIZE);

var _x = 660, _y = 70, _w = 290;
var _names = [];
for (var _i = 0; _i < array_length(samples); _i++) array_push(_names, samples[_i].title);
var _which = pg_ui_cycle(_x, _y, _w, "example", _names, which);
pace = pg_ui_cycle(_x + _w + 16, _y, _w, "steps", speed_names, pace);
_y += 40;
var _seed = pg_ui_number(_x, _y, _w, "seed", map_seed, 1, 0, 999999);
if (pg_ui_button(_x + _w + 16, _y, _w, 30, "again") || _which != which || _seed != map_seed)
{
    if (_which == which && _seed == map_seed) _seed++;
    which = _which;
    map_seed = _seed;
    restart();
}
_y += 48;
pg_ui_text(_x, _y, "The example, " + string(example.wide) + " x " + string(example.high) + " cells:", PG_COL_DIM);
example.show(_x, _y + 26, 12);
var _status = ["ready", "running", "done", "dead end: starting again"];
pg_ui_rows(_x + 220, _y + 26, [
    ["status", _status[info.status], info.status == ProcGenWfcStatus.Done ? PG_COL_OK : PG_COL_TEXT],
    ["patterns", string(info.patterns)],
    ["cells left", string(info.open_cells) + " of " + string(info.cells)],
    ["choices", string(info.steps)],
    ["taken back", string(info.backtracks)],
    ["time in total", string_format(work_us / 1000, 1, 2) + " ms"],
], 130, 240);
_y += 220;
pg_ui_para(_x, _y, "Every 3 x 3 piece of the result also appears in the example, so paths, stems and shores join up everywhere. When a cell is left without any pattern, the last choice is taken back and that pattern is ruled out there, instead of giving up. All of it uses whole numbers only, so one seed paints the same picture on every platform.", 596);
