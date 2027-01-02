# GMProcGen

![Four islands, each from one number](docs/worlds.jpg)

Fast procedural generation for GameMaker, in native code. One `procgen_*` API on Windows, macOS, Linux, Android, iOS
and HTML5 (the same C++, compiled to WebAssembly). **The same seed gives the same bytes on every platform**, so a level
can travel as a number: in a share code, a daily challenge or a multiplayer message.

- **Noise** (FastNoiseLite): OpenSimplex2, OpenSimplex2S, Perlin, Value, ValueCubic, Cellular; Fbm, ridged and
  ping-pong fractals; domain warp; a whole buffer filled in one call, as numbers or as pixels, plus colour ramps.
- **Wave function collapse**: from an example picture (overlapping model) or from tiles with named edges (tiled model);
  fixed, forbidden and border cells; dead ends are taken back instead of starting over; step by step to show it working.
- **Points**: Poisson-disk sampling (even, or spread by a noise), evening out, Delaunay triangles, edges, neighbours,
  nearest point, Voronoi cells.
- **Shapes**: union, intersection, difference, xor, growing, shrinking and thick lines (Clipper2), simplifying,
  outlines of a grid, triangles and ready vertex buffers (earcut).
- **Maps**: caves, mazes, dungeons with rooms, corridors, doors and a start and an end; walking distances; autotiling.

## When to use it

**A good choice for:**

- Levels from a seed: the same number gives the same cave, dungeon or island on every platform we tested.
- Large noise maps: 256 x 256 cells took 10 ms on our Windows PC, against 1.3 seconds in plain GML.
- New maps that look like an example picture or follow your rules for which tiles may touch.

**Better with something else:**

- A few random enemies, items or rooms: GameMaker's random, irandom and choose are enough.
- Only cutting and joining shapes: GMClipper2 does more there, and has ready functions for craters and fog of war.
- Small levels that should feel designed: ones made by hand in the room editor need no extension and are easier to control.

## Status (2027-01-01)

| Platform | Built | Autotest (201 checks, 62 of them checksums, and every demo page) |
|---|---|---|
| Windows x64 | `GMProcGen.dll`, 440 KB (VS 2022, runtime 2024.14.4.268) | **PASS** 201/201 (2027-01-01) |
| macOS | `libGMProcGen.dylib`, x86_64 + arm64 | **PASS** 201/201 (2027-01-01; arm64; the x86_64 half was not run) |
| HTML5 | `GMProcGen.js`, 485 KB, 188 KB gzipped | **PASS** 201/201 (2027-01-01; headless Edge) |
| Android | `.so` for arm64-v8a, armeabi-v7a, x86_64, 16 KB pages; demo APK | **PASS** 201/201 (2027-01-01; arm64, Android 15 emulator; armeabi-v7a and x86_64 not run) |
| iOS | `GMProcGen.xcframework`, device and simulator | **PASS** 201/201 on a real iPhone 13, and in the iOS 27 simulator (2027-01-01) with the app marked as built with the iOS 18 SDK: without that, GameMaker 2024.14's runner stops at launch there (no scene life cycle) |
| Real iPhone 13 (iOS 27) | demo app | **PASS** 201/201 |
| Real Pixel 9 (Android 17) | demo APK, arm64 | **PASS** 201/201, all 62 checksums equal, every page at 60 fps |
| Linux x64 | `libGMProcGen.so`, 655 KB (clang, built on Ubuntu 22.04, needs glibc 2.34) | **PASS** 201/201 (2027-01-01; Ubuntu 24.04 in a virtual machine) |

The C++ core also has its own test (`tests/pg_test.cpp`, 46,601 checks, 749 stored checksums), run without GameMaker
on: Windows x64 (MSVC), macOS arm64 (clang), WebAssembly (node), iOS 27 simulator (arm64), Linux x64 (clang). All checksums are equal.

Never tried: the x86_64 half of the macOS library, the Android armeabi-v7a and x86_64 libraries.

## Speed

Measured on the Windows PC (VM build, runtime 2024.14.4.268), median of 9 runs after 2 warm-up runs; lower is faster.
"Plain GML" is the same job written carefully in GML, with the same rules and sizes (Perlin noise with a permutation
table, Bridson's Poisson-disk method with a grid, the cave's cellular automaton). The cases without a fair GML version
show only GMProcGen's time.

| Case | GMProcGen | Plain GML |
|---|---|---|
| Noise map 256 x 256, Perlin, 5 octaves | 10.2 ms | 1329 ms |
| Noise map 256 x 256, OpenSimplex2, 5 octaves | 12.1 ms | - |
| Scattered points 1024 x 1024, 16 px apart (~2,600) | 12.6 ms | 648 ms |
| Cave 128 x 128, 5 smoothing passes | 2.4 ms | 161 ms |
| Cave 128 x 128, connected | 3.0 ms | - |
| Dungeon 101 x 61, 16 rooms | 3.5 ms | - |
| Wave function collapse 64 x 64 | 64.4 ms | - |

- The connected cave also fills in small caves and digs tunnels between the rest; the GML row does only the smoothing.
- The wave function collapse time is the whole job: reading the example, building its 121 patterns and filling the map.
- Repeat it: run the demo with `GMPROCGEN_BENCH=1` or `-bench` (or `tools/windows/pg_task.ps1 -Bench`); the times go
  to `gmprocgen_autotest_log.txt` as `BENCH` lines. The code is in `scripts/scr_pg_bench`.

## Quick start

```gml
// A noise map as a picture
noise  = procgen_noise_create(1337);
procgen_noise_set_frequency(noise, 0.01);
procgen_noise_set_fractal(noise, ProcGenFractal.Fbm, 5, 2, 0.5, 0, 2);
pixels = procgen_buffer_create(256 * 256 * 4);
procgen_noise_fill2(noise, pixels, 0, ProcGenFormat.Rgba8, 0, 0, 1, 1, 256, 256);   // x, y, step, step, size
surf = -1;
// Draw: remakes the surface when it was lost
surf = procgen_surface_update(surf, pixels, 256, 256);
draw_surface(surf, 0, 0);

// A dungeon
var _options = new ProcGenDungeonOptions();       // options structs come from their constructor; leave out what you like
_options.rooms = 16;
var _dungeon = procgen_dungeon_create(80, 50, procgen_seed_from_string("my level"), _options);
var _info = procgen_dungeon_info(_dungeon);       // rooms, links, start_room, end_room
grid = procgen_buffer_create(80 * 50);
procgen_dungeon_read(_dungeon, grid, 0);          // one byte per cell: ProcGenCell
var _start = procgen_dungeon_room(_dungeon, _info.start_room);
procgen_dungeon_destroy(_dungeon);

// Wave function collapse from a sprite, a few choices per step
var _sample = procgen_sprite_pixels(spr_example, 0);
wfc = procgen_wfc_create_overlapping(_sample, 0, sprite_get_width(spr_example), sprite_get_height(spr_example), 64, 64, seed, undefined);
// Step:
if (procgen_wfc_step(wfc, 50) == ProcGenWfcStatus.Done) procgen_wfc_read(wfc, pixels, 0);

// Destructible ground: cut a circle out at every explosion
var _cut = procgen_shape_boolean(ground, crater, ProcGenBoolean.Difference, ProcGenFill.NonZero);
procgen_shape_destroy(ground);
ground = _cut;
if (ground_vb != -1) vertex_delete_buffer(ground_vb);
ground_vb = procgen_shape_vertex_buffer(ground, c_olive);   // vertex_submit(ground_vb, pr_trianglelist, -1); -1 = nothing left
```

## How the API works

- **Seeds** are whole numbers; the low 32 bits count. `procgen_seed_from_string` makes one from any text.
- **Buffers with an offset.** Results go into buffers of yours and functions return how much they wrote, or a negative
  `ProcGenError`. An output that does not fit is refused and nothing is written. Make them with
  `procgen_buffer_create(size)`: bytes an extension writes do not change the "used size" of a GameMaker grow buffer, so
  `buffer_save`, `buffer_copy` and friends would see it empty.

  | Data | In the buffer |
  |---|---|
  | points, paths | `buffer_f32` x, y |
  | triangles of a shape | 6 x `buffer_f32` |
  | Delaunay triangles, edges; dungeon links | 3 or 2 x `buffer_u32` (numbers of points or rooms) |
  | pixels, wfc values | `buffer_u32` |
  | caves, mazes, dungeons | `buffer_u8`, 0 = wall |
  | distances | `buffer_s32`, -1 = out of reach |
- **Handles.** `*_create` and the functions that make a new shape return a number above 0 to free with `*_destroy`.
  `procgen_handle_count()` finds leaks.
- **Errors:** the result is negative (or 0, false, an empty struct) and `procgen_last_error()` says why, in words;
  `procgen_last_error_code()` gives the `ProcGenError`.
- **No callbacks, no threads:** every call finishes before it returns. For big jobs use `procgen_wfc_step`, or fill a
  map in strips: a cell only depends on its place and the seed, so strips fit together exactly.
- **Passing the same seed around:** inputs must be equal too. Whole numbers and numbers from `procgen_rng_*` are;
  GameMaker's own `sin`, `random` and `lengthdir_x` can differ in the last digit between platforms.

## Functions

| Area | Functions |
|---|---|
| Library | `procgen_get_version` `procgen_last_error` `procgen_last_error_code` `procgen_handle_count` `procgen_is_valid` `procgen_destroy_all` (runs by itself at game end) `procgen_checksum` `procgen_format_size` |
| Random | `procgen_seed_from_string` `procgen_hash` (a fixed number for a place) `procgen_rng_create` `procgen_rng_real` `procgen_rng_range` `procgen_rng_irange` `procgen_rng_get_state` `procgen_rng_set_state` `procgen_rng_destroy` |
| Noise | `procgen_noise_create` `_destroy` `_set_seed` `_set_type` `_set_frequency` `_set_rotation` `_set_fractal` `_set_cellular` `_set_warp` `_set_warp_fractal` `_get2` `_get3` `_warp2` `_warp3` `_fill2` `_fill3`, `procgen_colour_ramp` |
| Wave function collapse | `procgen_wfc_create_overlapping` `procgen_wfc_create_tiled` `_destroy` `_set_cell` `_ban_cell` `_set_tile` `_ban_tile` `_set_border` `_set_pick` `_set_backtracks` `_step` `_run` `_reset` `_info` `_read` `_read_options` `_read_blend`; `procgen_tileset_create` `_destroy` `_add` `_allow` `_forbid` `_forbid_tiles` `_variant` `_variant_count` `_first_variant` |
| Points | `procgen_poisson` `procgen_poisson_noise` `procgen_poisson_capacity` `procgen_points_relax`; `procgen_delaunay_create` `_destroy` `_info` `_read_triangles` `_read_edges` `_read_hull` `_read_neighbours` `_nearest` `_voronoi` |
| Shapes | `procgen_shape_create` `_destroy` `_clear` `_add_path` `_boolean` `_offset` `_simplify` `_from_grid` `_path_count` `_path_size` `_read_path` `_path_area` `_area` `_bounds` `_contains` `_triangle_count` `_read_triangles` |
| Maps | `procgen_cave` `procgen_maze` `procgen_dungeon_create` `_destroy` `_info` `_room` `_read_links` `_read`; `procgen_grid_distances` `procgen_grid_autotile` |
| GML helpers (`GMProcGen_tools`) | `procgen_buffer_create` `procgen_points_buffer` `procgen_ramp_create` `procgen_surface_update` `procgen_sprite_pixels` `procgen_shape_vertex_buffer` `procgen_vertex_format` |

Every function, argument and option is described in
[spec.gmidl](source/GMProcGen_gml/extensions/GMProcGen/source/spec.gmidl) and in the IDE's autocomplete.

## Tips

- **Wave function collapse:** keep the example small (12 to 24 cells a side) with a few clear ideas in it. An example
  where every piece appears once gives copies of itself. `ground` keeps the bottom row at the bottom, and needs the map
  to wrap. With tiles, add the constraints before the first step; one that leaves no solution is refused at once.
- **Tiles:** an edge name is read clockwise around the tile, so `"ab"` touches `"ba"`. Draw a variant with
  `image_angle = -90 * rotation` and `image_xscale = mirrored ? -1 : 1`.
- **Drawing shapes:** `procgen_shape_vertex_buffer` uses the points' own place as texture coordinates, for a repeating
  ground texture in a shader. Remake it only when the shape changes.
- **The web** runs the same code slower than native. Make big maps once and keep them.

## The demo

Open `source/GMProcGen_gml/GMProcGen.yyp` and run it: noise, wave function collapse, tiles, points, shapes, caves and
dungeons, and the self-test.

The **showcase** page has nine small worlds, each made by one part of the extension while you watch: a town of tiles, a garden learned from
one picture, endless land, stones that fit, ground that breaks, a dungeon, a cave, a crowd in a maze, and islands from one number. Left and right (or the buttons)
change the scene, SPACE takes another number, L switches to a lighter picture for slow graphics cards. `GMPROCGEN_FILM="0;0;600;1"` saves scene 0 from second 0 as 600 pictures, 1/60 of a second apart, in the folder `procgen_show` of the save folder.
It needs a graphics card that can draw into floating point pictures. It shows on Windows, macOS, Linux and in Edge (slow on weak graphics
cards: 5 to 18 pictures a second on an Intel HD Graphics 630), but not on the Android emulator; on real phones it was not checked. The small
extension `GMProcGenDemoWeb` in this project is only for this page in browsers: games don't need it, so leave it out when you copy GMProcGen.

The **worlds** page (the picture at the top) makes a whole island from one number: scattered points become its triangles, noise its
land and mountains, and trees and houses find their places. The next number is the next island. Its lighting is the demo's own shader. Start the demo with
`GMPROCGEN_SHOW=1` to save the page as pictures.

## Building

The glue is generated with extgen from `spec.gmidl`; do not edit `code_gen/` or `GMProcGen_API`.

| To | Run |
|---|---|
| regenerate after changing the spec | `bash tools/extgen.sh` |
| build and test on Windows / macOS | `bash tools/win_all.sh` / `bash tools/sync_mac.sh 'bash tools/mac/pg_run_mac.sh'` |
| make `GMProcGen.js` (after any C++ change) | `bash tools/web/build_js.sh`; with the browser autotest: `bash tools/web/run_web.sh` |
| Android, iOS | `tools/windows/pg_android.ps1 -Ndk <folder>`, then the demo APK with `tools/windows/pg_apk.ps1` (`-Autotest` for the one that tests itself, run by `tools/mac/pg_run_emu.sh <apk>`); `tools/mac/pg_ios_sim.sh` |
| Linux | in `extensions/GMProcGen/source`: `cmake --preset linux-clang-x64-release && cmake --build --preset linux-clang-x64-release` (see `CMakePresets.json`) |
| test the core alone | `bash tools/mac_test.sh native`, or `wasm`; in the iOS simulator `bash tools/mac/pg_ios_core.sh` |
| store new checksums, only when results are meant to change | `python tools/make_expected.py <autotest log>` |

The C++ core knows nothing about GameMaker and can be used by other projects: see [docs/CORE.md](docs/CORE.md).

## Support

GMProcGen is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMProcGen: free to use, also in games you sell. Your game's credits must say "Uses GMProcGen by Kaguva". See [LICENSE](LICENSE).
It contains FastNoiseLite (MIT), Clipper2 (Boost 1.0), earcut.hpp (ISC) and maths polynomials from
fdlibm; their texts are in [docs/licenses](docs/licenses). FastNoiseLite's, earcut's and fdlibm's notices must go with
your game's credits or licence file.
