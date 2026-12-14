/// Noise: 512 x 512 cells into a buffer, coloured with a ramp, shown as a picture. Drag to move over the endless map.
#macro PG_NOISE_CELLS 512
kinds = ["OpenSimplex2", "OpenSimplex2S", "Cellular", "Perlin", "ValueCubic", "Value"];
fractals = ["None", "Fbm", "Ridged", "PingPong"];
warps = ["None", "OpenSimplex2", "Reduced", "BasicGrid"];
returns = ["CellValue", "Distance", "Distance2", "Add", "Sub", "Mul", "Div"];
ramps = ["Map", "Grey", "Lava", "Bands"];
kind = 0;
fractal = 1;
octaves = 5;
frequency = 0.006;
warp = 0;
returned = 1;
ramp = 0;
map_seed = 1337;
view_x = 0;
view_y = 0;
zoom = 1;
moving = false;          // fills a 3D slice every frame: z is time
time = 0;
drag = false;
drag_x = 0;
drag_y = 0;
fill_text = "";
noise = procgen_noise_create(map_seed);
values = procgen_buffer_create(PG_NOISE_CELLS * PG_NOISE_CELLS * 4);
picture = new pg_picture(PG_NOISE_CELLS, PG_NOISE_CELLS);

// colour ramps: position in the noise (-1..1), colour
stops = [
    [[-1, make_colour_rgb(16, 34, 84)], [-0.25, make_colour_rgb(34, 84, 160)], [-0.03, make_colour_rgb(90, 170, 205)], [0.0, make_colour_rgb(228, 212, 150)], [0.07, make_colour_rgb(106, 170, 76)], [0.32, make_colour_rgb(46, 110, 56)], [0.5, make_colour_rgb(118, 106, 96)], [0.68, make_colour_rgb(245, 248, 252)]],
    [[-1, c_black], [1, c_white]],
    [[-1, make_colour_rgb(255, 240, 160)], [-0.5, make_colour_rgb(250, 150, 30)], [-0.1, make_colour_rgb(170, 30, 20)], [0.2, make_colour_rgb(50, 14, 22)], [1, make_colour_rgb(20, 16, 24)]],
    [[-1, make_colour_rgb(30, 40, 90)], [-0.4, make_colour_rgb(60, 130, 160)], [-0.15, make_colour_rgb(130, 190, 140)], [0.1, make_colour_rgb(235, 215, 130)], [0.35, make_colour_rgb(225, 130, 80)], [0.6, make_colour_rgb(160, 60, 80)]],
];
ramp_buffers = [];
for (var _i = 0; _i < array_length(stops); _i++) array_push(ramp_buffers, procgen_ramp_create(stops[_i]));

refill = function()
{
    procgen_noise_set_seed(noise, map_seed);
    procgen_noise_set_type(noise, kind);
    procgen_noise_set_frequency(noise, frequency);
    procgen_noise_set_fractal(noise, fractal, octaves, 2, 0.5, 0, 2);
    procgen_noise_set_cellular(noise, ProcGenCellDistance.EuclideanSq, returned, 1);
    procgen_noise_set_warp(noise, warp, 60, 0.008);
    procgen_noise_set_rotation(noise, ProcGenRotation.ImproveXYPlanes);
    var _n = PG_NOISE_CELLS, _t0 = get_timer();
    if (moving) procgen_noise_fill3(noise, values, 0, ProcGenFormat.F32, view_x, view_y, time, 1 / zoom, 1 / zoom, 1, _n, _n, 1);
    else procgen_noise_fill2(noise, values, 0, ProcGenFormat.F32, view_x, view_y, 1 / zoom, 1 / zoom, _n, _n);
    fill_text = "noise " + pg_ms(_t0);
    _t0 = get_timer();
    procgen_colour_ramp(values, 0, _n * _n, ramp_buffers[ramp], 0, array_length(stops[ramp]), ramp != 3, picture.pixels, 0);
    fill_text += ", colours " + pg_ms(_t0);
    picture.changed();
};
refill();
