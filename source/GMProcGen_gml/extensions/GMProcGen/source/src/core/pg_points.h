// procgen core: Poisson-disk sampling (points at random, but never closer than a radius).
#pragma once

#include <cstdint>
#include <functional>
#include <vector>

#include "pg_delaunay.h"

namespace procgen
{
    struct PoissonArgs
    {
        double x = 0, y = 0, width = 0, height = 0;
        double radius_min = 0, radius_max = 0;  // the same: one radius everywhere
        int attempts = 30;                      // tries around each point before giving up on it
        std::uint64_t seed = 0;
        bool wrap = false;                      // the area repeats: points keep their distance across opposite sides too
        std::function<double(double, double)> density;  // 0 (radius_min) .. 1 (radius_max) at a place; empty: radius_min
    };

    // Bridson's algorithm. Coordinates are f32 values, so the distances hold for what a 32-bit buffer stores.
    // Two points are never closer than the smaller of their radii. Returns kOk, kInvalidArgument or kTooLarge.
    int poisson(const PoissonArgs& args, std::vector<Vec2>& out);

    // More points than this never fit
    double poisson_capacity(double width, double height, double radius);
}  // namespace procgen
