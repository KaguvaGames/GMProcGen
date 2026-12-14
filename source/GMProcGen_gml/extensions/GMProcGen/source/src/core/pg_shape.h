// procgen core: shapes made of polygons (Clipper2 for booleans and offsets, earcut for triangles).
// Coordinates are kept as whole numbers of 1/4096 unit, so results do not depend on rounding.
#pragma once

#include <cstdint>
#include <vector>

#include "clipper2/clipper.core.h"
#include "pg_delaunay.h"

namespace procgen
{
    class Shape
    {
    public:
        static constexpr double kScale = 4096.0;
        static constexpr double kMaxCoordinate = 1.0e9;

        // x, y pairs (f32). A path of a filled shape closes itself; kOutOfRange for coordinates beyond a billion
        int add_path(const void* xy, int count);
        int add_path(const std::vector<Vec2>& points);
        void clear() { paths_.clear(); changed(); }

        const Clipper2Lib::Paths64& paths() const { return paths_; }
        void set_paths(Clipper2Lib::Paths64 p) { paths_ = std::move(p); changed(); }

        // Signed area of a path: > 0 for outlines, < 0 for holes in the results of boolean, offset and from_grid
        double path_area(std::size_t i) const;
        // Outlines minus holes
        double area() const;
        bool bounds(double& x0, double& y0, double& x1, double& y1) const;
        // Inside an odd number of paths, or on an edge
        bool contains(double x, double y) const;

        // Triangles of the filled area (even-odd): 6 coordinates each, all turning the same way (+x towards +y).
        // refine: fewer thin triangles (Delaunay flips)
        const std::vector<double>& triangles(bool refine);

    private:
        void changed() { triangulated_ = 0; triangles_.clear(); }
        Clipper2Lib::Paths64 paths_;
        std::vector<double> triangles_;
        int triangulated_ = 0;  // 1: plain, 2: refined
    };

    enum class BooleanOp { Union = 0, Intersection = 1, Difference = 2, Xor = 3 };

    // rule: 0 even-odd, 1 non-zero, 2 positive, 3 negative. b may be null (a alone: cleans up overlaps)
    int shape_boolean(const Shape& a, const Shape* b, int op, int rule, Shape& out);
    // join: 0 square, 1 bevel, 2 round, 3 miter. end: 0 polygon, 1 joined, 2 butt, 3 square, 4 round (the last four
    // treat the paths as lines). arc_tolerance: 0 = automatic
    int shape_offset(const Shape& in, double delta, int join, int end, double miter_limit, double arc_tolerance, Shape& out);
    // Removes points closer than epsilon to the line between their neighbours
    void shape_simplify(const Shape& in, double epsilon, Shape& out);
    // Outlines of the cells holding `value` (corner contact does not join), each cell `cell` units wide
    int shape_from_grid(const std::uint8_t* grid, int width, int height, int value, double cell, Shape& out);
}  // namespace procgen
