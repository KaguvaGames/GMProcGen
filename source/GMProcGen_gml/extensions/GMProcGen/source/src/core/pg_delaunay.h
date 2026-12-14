// procgen core: Delaunay triangulation and Voronoi cells of 2D points.
#pragma once

#include <cstdint>
#include <vector>

namespace procgen
{
    struct Vec2
    {
        double x, y;
    };

    // Exact sign of the orientation of a, b, c: > 0 when they turn from +x towards +y (clockwise on a y-down screen)
    int orient2d(const Vec2& a, const Vec2& b, const Vec2& c);
    // > 0 when d is inside the circle through a, b, c (with orient2d(a, b, c) > 0), < 0 outside, 0 exactly on it
    int in_circle(const Vec2& a, const Vec2& b, const Vec2& c, const Vec2& d);

    class Delaunay
    {
    public:
        // Any points: duplicates are left out (they get no triangle), points on one line give no triangles but still
        // have neighbours and Voronoi cells.
        explicit Delaunay(std::vector<Vec2> points, bool force_fallback = false);

        const std::vector<Vec2>& points() const { return points_; }
        // 3 point indices per triangle, all with orient2d > 0
        const std::vector<std::uint32_t>& triangles() const { return triangles_; }
        // For each triangle edge e (from triangles[e] to the next corner): the same edge in the triangle on the other
        // side, or -1 on the hull
        const std::vector<std::int32_t>& halfedges() const { return halfedges_; }
        // The points around the outside, in the triangles' direction
        const std::vector<std::uint32_t>& hull() const { return hull_; }
        // Every edge once: 2 point indices (the smaller first)
        std::vector<std::uint32_t> edges() const;
        // Points joined to point i by an edge
        const std::uint32_t* neighbours(std::uint32_t i, std::uint32_t& count) const;
        // The point i stands for: itself, or the first point at the same place
        std::uint32_t original(std::uint32_t i) const { return original_[i]; }
        // The closest point to (x, y), -1 without points. hint: where to start looking (the last answer)
        std::int32_t nearest(double x, double y, std::int32_t hint = -1) const;
        // The Voronoi cell of point i inside the rectangle: a convex polygon, empty for a duplicate or when the cell
        // lies outside
        void cell(std::uint32_t i, double x0, double y0, double x1, double y1, std::vector<Vec2>& out) const;

    private:
        bool sweep_from_centre(const std::vector<std::uint32_t>& ids);
        void sweep_sorted(const std::vector<std::uint32_t>& ids);
        bool sweep(const std::vector<std::uint32_t>& ids, std::size_t from, const Vec2* centre);
        std::uint32_t add_triangle(std::uint32_t a, std::uint32_t b, std::uint32_t c, std::int32_t ha, std::int32_t hb, std::int32_t hc);
        void link(std::int32_t a, std::int32_t b);
        std::uint32_t legalize(std::uint32_t a);
        void finish_line(std::vector<std::uint32_t> ids);
        void build_neighbours(const std::vector<std::uint32_t>& line);

        std::vector<Vec2> points_;
        std::vector<std::uint32_t> triangles_, hull_, original_, stack_;
        std::vector<std::int32_t> halfedges_;
        std::vector<std::uint32_t> hull_prev_, hull_next_, hull_tri_;
        std::uint32_t hull_start_ = 0;
        std::vector<std::uint32_t> near_first_, near_;  // neighbours of every point, one after another
        std::int32_t first_ = -1;
    };

    // Moves every point to the middle of its Voronoi cell inside the rectangle, `iterations` times (Lloyd's algorithm)
    void relax(std::vector<Vec2>& points, double x0, double y0, double x1, double y1, int iterations);
}  // namespace procgen
