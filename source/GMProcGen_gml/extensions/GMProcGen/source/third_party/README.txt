Libraries vendored in GMProcGen. All are compiled into the extension; nothing extra ships with a game.

FastNoiseLite 1.1.1   https://github.com/Auburn/FastNoiseLite          MIT licence
Clipper2 2.0.1        https://github.com/AngusJohnson/Clipper2         Boost Software License 1.0
earcut.hpp 3.2.4      https://github.com/mapbox/earcut.hpp             ISC licence

Changes made here, so that every compiler and CPU gives the same result (search for "GMProcGen patch"; redo them after
an update, then run tests/pg_test on two platforms):

FastNoiseLite.h
  - FastFloor, FastRound, PingPong and the (int) casts of the simplex functions go through ToInt: turning a float that
    does not fit an int into an int is undefined, and x86, ARM and WebAssembly differ.
  - WrapFar: coordinates beyond the int range go on from its other side, so noise stays valid there.
Clipper2
  - clipper.core.h includes src/core/pg_math.h, and sin, cos, acos, atan2 became procgen::det_* (C libraries differ in
    the last digit).
  - std::sort became std::stable_sort (the order of equal items differs between C++ libraries).
  - Only clipper.engine.cpp and clipper.offset.cpp are kept: rectangle clipping, Clipper2's own triangulation (marked
    beta, hung on random shapes) and the C export header are not used.
earcut.hpp
  - std::sort became std::stable_sort.

Written from descriptions of the algorithm, no code copied: wave function collapse (after Maxim Gumin's algorithm).
The Delaunay triangulation follows the sweep-hull idea of Delaunator (https://github.com/mapbox/delaunator, ISC licence)
with exact predicates of our own. src/core/pg_math uses the sin, cos, atan and log polynomials of FreeBSD's msun
(fdlibm, Copyright 1993 Sun Microsystems: free to use, copy, modify and distribute with its notice).
