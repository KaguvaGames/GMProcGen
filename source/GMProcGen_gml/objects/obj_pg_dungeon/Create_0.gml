/// Caves, mazes and dungeons as grids of bytes: 0 wall, the rest can be walked on
#macro PG_MAP_W 101
#macro PG_MAP_H 61
kinds = ["Dungeon, scattered rooms", "Dungeon, divided map", "Cave", "Maze"];
kind = 0;
map_seed = 12;
room_count = 16;
open_share = 0.45;       // cave: walls at the start
braid = 0.2;             // maze: dead ends opened
show_heat = true;
show_outline = true;
grid = procgen_buffer_create(PG_MAP_W * PG_MAP_H);
steps = procgen_buffer_create(PG_MAP_W * PG_MAP_H * 4);
picture = new pg_picture(PG_MAP_W, PG_MAP_H);
shape = 0;
start_x = 0;
start_y = 0;
furthest = 0;
floor_cells = 0;
rooms = [];
info = undefined;
time_text = "";

rebuild = function()
{
    var _t0 = get_timer();
    rooms = [];
    info = undefined;
    if (kind <= 1)
    {
        var _options = new ProcGenDungeonOptions();
        _options.layout = kind;
        _options.rooms = room_count;
        _options.min_size = 5;
        _options.max_size = 13;
        var _d = procgen_dungeon_create(PG_MAP_W, PG_MAP_H, map_seed, _options);
        if (_d < 0) { pg_say(pg_last(), true); return; }
        procgen_dungeon_read(_d, grid, 0);
        info = procgen_dungeon_info(_d);
        for (var _i = 0; _i < info.rooms; _i++) array_push(rooms, procgen_dungeon_room(_d, _i));
        procgen_dungeon_destroy(_d);
        var _r = rooms[info.start_room];
        start_x = _r.x + _r.width div 2;
        start_y = _r.y + _r.height div 2;
    }
    else
    {
        if (kind == 2)
        {
            var _cave = new ProcGenCaveOptions();
            _cave.fill = open_share;
            procgen_cave(grid, 0, PG_MAP_W, PG_MAP_H, map_seed, _cave);
        }
        else procgen_maze(grid, 0, PG_MAP_W, PG_MAP_H, map_seed, braid);
        // start at the first free cell
        for (var _i = 0; _i < PG_MAP_W * PG_MAP_H; _i++)
            if (buffer_peek(grid, _i, buffer_u8) != 0) { start_x = _i mod PG_MAP_W; start_y = _i div PG_MAP_W; break; }
    }
    time_text = "map " + pg_ms(_t0);
    _t0 = get_timer();
    if (shape > 0) procgen_shape_destroy(shape);
    shape = procgen_shape_from_grid(grid, 0, PG_MAP_W, PG_MAP_H, ProcGenCell.Wall, 1);
    time_text += ", outlines " + pg_ms(_t0);
    recolour();
};

recolour = function()
{
    furthest = procgen_grid_distances(grid, 0, PG_MAP_W, PG_MAP_H, start_x, start_y, false, steps, 0);
    var _colours = [make_colour_rgb(30, 33, 44), make_colour_rgb(176, 164, 140), make_colour_rgb(134, 126, 112), make_colour_rgb(214, 140, 60)];
    floor_cells = 0;
    for (var _i = 0; _i < PG_MAP_W * PG_MAP_H; _i++)
    {
        var _cell = buffer_peek(grid, _i, buffer_u8), _c = _colours[_cell];
        if (_cell != 0)
        {
            floor_cells++;
            var _t = buffer_peek(steps, _i * 4, buffer_s32) / max(1, furthest);
            if (show_heat && _t >= 0 && _cell != 3) _c = merge_colour(_c, make_colour_hsv(150 - 150 * _t, 190, 220), 0.55);
        }
        buffer_poke(picture.pixels, _i * 4, buffer_u32, pg_pixel(_c));
    }
    picture.changed();
};
rebuild();
