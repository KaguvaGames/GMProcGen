/// Wave function collapse from a small example, step by step
#macro PG_WFC_SIZE 64
// each example: name, rows of characters, the forms of a pattern to use (1 to 8), a ground row
samples = [
    { title: "Flowers", symmetry: 2, ground: true, rows: [
        "................",
        "....r...........",
        "...ryr......y...",
        "....r......yry..",
        "....g.......y...",
        "....g.......g...",
        "..r.g.......g...",
        ".ryrgg....ggg...",
        "..r..g....g.....",
        "..g..g....g.....",
        "..gggg....g.....",
        ".....g....g.....",
        "#####g####g#####",
        "################"] },
    { title: "Islands", symmetry: 8, ground: false, rows: [
        "wwwwwwwwwwwwwwww",
        "wwwsssswwwwwwwww",
        "wwssGGsswwwsswww",
        "wssGGGGsswssGssw",
        "wsGGtGGGsssGGGsw",
        "wsGGGGtGGsGGtGsw",
        "wssGGGGGGGGGGGsw",
        "wwssGGtGGGGGsssw",
        "wwwssGGGGGGsswww",
        "wwwwssGGtGGswwww",
        "wwwwwsGGGGsswwww",
        "wwwwwssGGsswwwww",
        "wwwwwwsssswwwwww",
        "wwwwwwwwwwwwwwww"] },
    { title: "Rooms", symmetry: 8, ground: false, rows: [
        "################",
        "#oooo#####oooo##",
        "#oooo#####oooo##",
        "#ooooooooooooo##",
        "#oooo#####oooo##",
        "#oooo#####o#####",
        "###o######o#####",
        "###o######o#####",
        "###o####oooooo##",
        "#oooooo#oooooo##",
        "#oooooooooooooo#",
        "#oooooo#oooooo##",
        "#oooooo#########",
        "################"] },
];
/// the colour of each character
colour_of = function(_c)
{
    switch (_c)
    {
        case ".": return make_colour_rgb(150, 205, 235);
        case "#": return make_colour_rgb(84, 62, 48);
        case "g": return make_colour_rgb(64, 150, 66);
        case "r": return make_colour_rgb(222, 60, 64);
        case "y": return make_colour_rgb(250, 214, 80);
        case "w": return make_colour_rgb(46, 104, 180);
        case "s": return make_colour_rgb(232, 216, 152);
        case "G": return make_colour_rgb(104, 178, 80);
        case "t": return make_colour_rgb(36, 102, 52);
        case "o": return make_colour_rgb(206, 190, 160);
    }
    return c_black;
};
which = 0;
speed_names = ["1 a frame", "10 a frame", "60 a frame", "all at once"];
speeds = [1, 10, 60, 1000000];
pace = 1;
map_seed = 7;
wfc = 0;
example = undefined;
picture = new pg_picture(PG_WFC_SIZE, PG_WFC_SIZE);
info = undefined;
work_text = "";
work_us = 0;

restart = function()
{
    if (wfc > 0) procgen_wfc_destroy(wfc);
    if (example != undefined) example.free();
    var _s = samples[which], _w = string_length(_s.rows[0]), _h = array_length(_s.rows);
    example = new pg_picture(_w, _h);
    for (var _y = 0; _y < _h; _y++)
        for (var _x = 0; _x < _w; _x++)
            buffer_poke(example.pixels, (_y * _w + _x) * 4, buffer_u32, pg_pixel(colour_of(string_char_at(_s.rows[_y], _x + 1))));
    var _options = new ProcGenWfcOptions();
    _options.n = 3;
    _options.symmetry = _s.symmetry;
    _options.ground = _s.ground;
    wfc = procgen_wfc_create_overlapping(example.pixels, 0, _w, _h, PG_WFC_SIZE, PG_WFC_SIZE, map_seed, _options);
    if (wfc < 0) pg_say(pg_last(), true);
    work_us = 0;
    info = procgen_wfc_info(wfc);
};
restart();
