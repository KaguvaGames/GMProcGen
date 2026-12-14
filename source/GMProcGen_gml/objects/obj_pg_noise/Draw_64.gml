pg_draw_header("Noise", "Drag the map to move over it, mouse wheel to zoom. It never ends and never repeats a visible pattern.");
picture.show(24, 70, 608 / PG_NOISE_CELLS);

var _x = 660, _y = 70, _w = 290;
var _was = [kind, fractal, octaves, frequency, warp, returned, ramp, map_seed, moving];
kind = pg_ui_cycle(_x, _y, _w, "type", kinds, kind);
ramp = pg_ui_cycle(_x + _w + 16, _y, _w, "colours", ramps, ramp);
_y += 40;
fractal = pg_ui_cycle(_x, _y, _w, "fractal", fractals, fractal);
octaves = pg_ui_number(_x + _w + 16, _y, _w, "octaves", octaves, 1, 1, 10);
_y += 40;
warp = pg_ui_cycle(_x, _y, _w, "domain warp", warps, warp);
returned = pg_ui_cycle(_x + _w + 16, _y, _w, "cellular returns", returns, returned);
_y += 40;
frequency = pg_ui_number(_x, _y, _w, "frequency", frequency, 0.002, 0.002, 0.1, 3);
map_seed = pg_ui_number(_x + _w + 16, _y, _w, "seed", map_seed, 1, 0, 999999);
_y += 40;
if (pg_ui_button(_x, _y, _w, 30, "moving (3D noise, z = time)", moving)) moving = !moving;
if (!array_equals(_was, [kind, fractal, octaves, frequency, warp, returned, ramp, map_seed, moving])) refill();
_y += 52;
_y = pg_ui_rows(_x, _y, [
    ["cells", string(PG_NOISE_CELLS) + " x " + string(PG_NOISE_CELLS) + ", one call"],
    ["time", fill_text],
    ["corner of the map", string_format(view_x, 1, 1) + ", " + string_format(view_y, 1, 1)],
    ["noise there", string_format(procgen_noise_get2(noise, view_x, view_y), 1, 4)],
], 170, 430);
_y += 14;
pg_ui_para(_x, _y, "procgen_noise_fill2 writes a whole buffer of cells at once, as 32-bit numbers, bytes, 16-bit numbers or grey pixels. Chunks of any size fit together exactly, because a cell only depends on its place and the seed. procgen_colour_ramp turns the numbers into RGBA pixels, and buffer_set_surface shows them.", 596);
