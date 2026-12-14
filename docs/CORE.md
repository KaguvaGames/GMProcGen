# The C++ core

`extensions/GMProcGen/source/src/core` is plain C++17 without any GameMaker header: noise, wave function collapse,
points, Delaunay, shapes, grids, random numbers. Another extension (terrain, voxels, jobs) can compile it in:

```cmake
include(<GMProcGen>/source/GMProcGen_gml/extensions/GMProcGen/source/src/core/procgen_core.cmake)
procgen_core_sources(my_target)     # adds the sources, the include folders and the strict maths flags
```

| Header | What |
|---|---|
| `pg_common.h` | error codes, `last_error()`, `Rng` (PCG32), hashes, CRC-32 |
| `pg_math.h` | sin, cos, atan2, acos, log with the same result everywhere |
| `pg_noise.h` | `Noise`: FastNoiseLite with domain warp; `fill()` a buffer in any `Format` |
| `pg_wfc.h` | `Wfc`, `Tileset` |
| `pg_points.h`, `pg_delaunay.h` | Poisson-disk sampling, relaxing; `Delaunay` with exact predicates |
| `pg_shape.h` | `Shape`: booleans, offsets, simplifying, outlines of a grid, triangles |
| `pg_grid.h` | caves, mazes, dungeons, distances, autotiling |

- Functions return a result, or a negative `Error` with the reason in `last_error()`. Nothing is thrown except
  `std::bad_alloc` (the library also builds without exceptions, for the web).
- **Threads:** objects share nothing and `last_error()` is kept per thread. A `const Noise` may be read from many
  threads; any other object belongs to one thread at a time.
- **Keeping results equal everywhere:** no fused multiply-add, no fast-math, no C library `sin`/`pow`/`log` in anything
  that decides a result, `std::stable_sort` with a full order, no float to int casts that can overflow, no iteration
  over hash maps. `tests/pg_test.cpp` compares 749 checksums; run it on two platforms after every change.
- `third_party/README.txt` lists the patches made to the vendored libraries.
