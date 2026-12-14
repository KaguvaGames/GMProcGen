#include "pg_shape.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>

#if defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4100 4127 4189 4244 4267 4389 4456 4457 4458 4701 4702)
#elif defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wshadow"
#endif
#include "clipper2/clipper.h"
#include "earcut.hpp"
#if defined(_MSC_VER)
#pragma warning(pop)
#elif defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

#include "pg_common.h"

namespace procgen
{
    using namespace Clipper2Lib;

    namespace
    {
        bool to_point(double x, double y, Point64& p)
        {
            if (!(std::fabs(x) <= Shape::kMaxCoordinate) || !(std::fabs(y) <= Shape::kMaxCoordinate)) return false;
            p.x = round_i64(x * Shape::kScale);
            p.y = round_i64(y * Shape::kScale);
            return true;
        }

        void triangulate_tree(const Paths64& paths, bool refine, int depth, std::vector<double>& out);

        // An outline with its holes -> triangles. earcut now and then loses a piece where holes touch each other, so
        // the area is checked; when it does not match, the piece is cut in two and each half tried on its own.
        void triangulate_rings(const Paths64& paths, bool refine, int depth, std::vector<double>& out)
        {
            std::vector<std::vector<std::array<double, 2>>> rings;
            std::vector<std::array<double, 2>> all;
            double want = 0, length = 0;
            for (const Path64& path : paths)
            {
                rings.emplace_back();
                want += Area(path);
                const Point64* last = path.empty() ? nullptr : &path.back();
                for (const Point64& p : path)
                {
                    rings.back().push_back({ static_cast<double>(p.x) / Shape::kScale, static_cast<double>(p.y) / Shape::kScale });
                    all.push_back(rings.back().back());
                    length += std::fabs(static_cast<double>(p.x - last->x)) + std::fabs(static_cast<double>(p.y - last->y));
                    last = &p;
                }
            }
            std::vector<std::uint32_t> index = mapbox::earcut<std::uint32_t>(rings);
            double got = 0;
            for (std::size_t i = 0; i + 2 < index.size(); i += 3)
            {
                const std::array<double, 2> &a = all[index[i]], &b = all[index[i + 1]], &c = all[index[i + 2]];
                got += std::fabs((b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]));
            }
            // Clipper's rounding may move each side by up to one step
            const double off = std::fabs(got * 0.5 * Shape::kScale * Shape::kScale - std::fabs(want));
            if (off > length + std::fabs(want) * 1.0e-9 && depth < 24)
            {
                const Rect64 box = GetBounds(paths);
                const bool tall = box.bottom - box.top > box.right - box.left;
                std::vector<std::int64_t> at;
                for (const Path64& path : paths)
                    for (const Point64& p : path) at.push_back(tall ? p.y : p.x);
                std::stable_sort(at.begin(), at.end());
                std::int64_t cut = at[at.size() / 2];
                const std::int64_t lo = tall ? box.top : box.left, hi = tall ? box.bottom : box.right;
                if (cut <= lo || cut >= hi) cut = lo + (hi - lo) / 2;
                if (cut > lo && cut < hi)
                {
                    for (int half = 0; half < 2; half++)
                    {
                        Rect64 r = box;
                        (tall ? (half ? r.top : r.bottom) : (half ? r.left : r.right)) = cut;
                        Clipper64 c;
                        c.PreserveCollinear(false);
                        c.AddSubject(paths);
                        c.AddClip(Paths64{ r.AsPath() });
                        Paths64 part;
                        c.Execute(ClipType::Intersection, FillRule::EvenOdd, part);
                        triangulate_tree(part, refine, depth + 1, out);
                    }
                    return;
                }
            }
            if (refine) mapbox::refine(index, all);
            for (std::size_t i = 0; i + 2 < index.size(); i += 3)
            {
                const std::array<double, 2> &a = all[index[i]], &b = all[index[i + 1]], &c = all[index[i + 2]];
                const double turn = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
                if (turn == 0.0) continue;
                const std::array<double, 2>&m = turn > 0.0 ? b : c, &n = turn > 0.0 ? c : b;
                out.insert(out.end(), { a[0], a[1], m[0], m[1], n[0], n[1] });
            }
        }

        void triangulate_node(const PolyPath64& outer, bool refine, int depth, std::vector<double>& out)
        {
            Paths64 rings;
            rings.push_back(outer.Polygon());
            for (std::size_t i = 0; i < outer.Count(); i++) rings.push_back(outer[i]->Polygon());
            triangulate_rings(rings, refine, depth, out);
            // whatever lies inside the holes
            for (std::size_t i = 0; i < outer.Count(); i++)
                for (std::size_t k = 0; k < outer[i]->Count(); k++) triangulate_node(*(*outer[i])[k], refine, depth, out);
        }

        // Clipper sorts out which path is a hole of which, and cuts self-intersections
        void triangulate_tree(const Paths64& paths, bool refine, int depth, std::vector<double>& out)
        {
            Clipper64 c;
            c.PreserveCollinear(false);
            c.AddSubject(paths);
            PolyTree64 tree;
            Paths64 open;
            c.Execute(ClipType::Union, FillRule::EvenOdd, tree, open);
            for (std::size_t i = 0; i < tree.Count(); i++) triangulate_node(*tree[i], refine, depth, out);
        }
    }  // namespace

    int Shape::add_path(const void* xy, int count)
    {
        Path64 path;
        path.reserve(static_cast<std::size_t>(count));
        for (int i = 0; i < count; i++)
        {
            float v[2];
            std::memcpy(v, static_cast<const unsigned char*>(xy) + static_cast<std::size_t>(i) * 8, 8);
            Point64 p;
            if (!to_point(v[0], v[1], p)) return fail(kOutOfRange, "shape_add_path: point %d (%g, %g) is beyond the limit of +-%g", i, static_cast<double>(v[0]), static_cast<double>(v[1]), kMaxCoordinate);
            path.push_back(p);
        }
        paths_.push_back(std::move(path));
        changed();
        return static_cast<int>(paths_.size()) - 1;
    }

    int Shape::add_path(const std::vector<Vec2>& points)
    {
        Path64 path;
        path.reserve(points.size());
        for (const Vec2& v : points)
        {
            Point64 p;
            if (!to_point(v.x, v.y, p)) return fail(kOutOfRange, "shape: the point %g, %g is beyond the limit of +-%g", v.x, v.y, kMaxCoordinate);
            if (path.empty() || path.back() != p) path.push_back(p);
        }
        while (path.size() > 1 && path.back() == path.front()) path.pop_back();
        if (path.size() < 3) path.clear();
        paths_.push_back(std::move(path));
        changed();
        return static_cast<int>(paths_.size()) - 1;
    }

    double Shape::path_area(std::size_t i) const { return Area(paths_[i]) / (kScale * kScale); }

    double Shape::area() const
    {
        double a = 0;
        for (const Path64& p : paths_) a += Area(p);
        return std::fabs(a) / (kScale * kScale);
    }

    bool Shape::bounds(double& x0, double& y0, double& x1, double& y1) const
    {
        bool any = false;
        std::int64_t l = 0, t = 0, r = 0, b = 0;
        for (const Path64& path : paths_)
            for (const Point64& p : path)
            {
                if (!any) { l = r = p.x; t = b = p.y; any = true; }
                l = std::min(l, p.x); r = std::max(r, p.x);
                t = std::min(t, p.y); b = std::max(b, p.y);
            }
        x0 = static_cast<double>(l) / kScale; y0 = static_cast<double>(t) / kScale;
        x1 = static_cast<double>(r) / kScale; y1 = static_cast<double>(b) / kScale;
        return any;
    }

    bool Shape::contains(double x, double y) const
    {
        Point64 p;
        if (!to_point(x, y, p)) return false;
        bool in = false;
        for (const Path64& path : paths_)
        {
            if (path.size() < 3) continue;
            const PointInPolygonResult r = PointInPolygon(p, path);
            if (r == PointInPolygonResult::IsOn) return true;
            if (r == PointInPolygonResult::IsInside) in = !in;
        }
        return in;
    }

    const std::vector<double>& Shape::triangles(bool refine)
    {
        const int want = refine ? 2 : 1;
        if (triangulated_ == want) return triangles_;
        triangles_.clear();
        triangulate_tree(paths_, refine, 0, triangles_);
        triangulated_ = want;
        return triangles_;
    }

    int shape_boolean(const Shape& a, const Shape* b, int op, int rule, Shape& out)
    {
        static const ClipType kOp[] = { ClipType::Union, ClipType::Intersection, ClipType::Difference, ClipType::Xor };
        static const FillRule kRule[] = { FillRule::EvenOdd, FillRule::NonZero, FillRule::Positive, FillRule::Negative };
        if (op < 0 || op > 3) return fail(kInvalidArgument, "shape_boolean: unknown operation %d", op);
        if (rule < 0 || rule > 3) return fail(kInvalidArgument, "shape_boolean: unknown fill rule %d", rule);
        Clipper64 c;
        c.AddSubject(a.paths());
        if (b) c.AddClip(b->paths());
        Paths64 r;
        if (!c.Execute(kOp[op], kRule[rule], r)) return fail(kInternal, "shape_boolean: Clipper2 could not do it");
        out.set_paths(std::move(r));
        return kOk;
    }

    int shape_offset(const Shape& in, double delta, int join, int end, double miter_limit, double arc_tolerance, Shape& out)
    {
        if (join < 0 || join > 3) return fail(kInvalidArgument, "shape_offset: unknown join %d", join);
        if (end < 0 || end > 4) return fail(kInvalidArgument, "shape_offset: unknown end %d", end);
        if (!(std::fabs(delta) <= Shape::kMaxCoordinate) || !(miter_limit <= 1.0e6) || !(arc_tolerance <= 1.0e6)) return fail(kOutOfRange, "shape_offset: a value is too big");
        static const JoinType kJoin[] = { JoinType::Square, JoinType::Bevel, JoinType::Round, JoinType::Miter };
        static const EndType kEnd[] = { EndType::Polygon, EndType::Joined, EndType::Butt, EndType::Square, EndType::Round };
        ClipperOffset o(miter_limit < 1.0 ? 2.0 : miter_limit, arc_tolerance > 0 ? arc_tolerance * Shape::kScale : 0.0);
        o.AddPaths(in.paths(), kJoin[join], kEnd[end]);
        Paths64 r;
        // open lines: delta is the whole width, as for a pen
        o.Execute((end == 0 ? delta : delta * 0.5) * Shape::kScale, r);
        if (o.ErrorCode()) return fail(kInternal, "shape_offset: Clipper2 error %d", o.ErrorCode());
        out.set_paths(std::move(r));
        return kOk;
    }

    void shape_simplify(const Shape& in, double epsilon, Shape& out)
    {
        out.set_paths(SimplifyPaths(in.paths(), std::fabs(epsilon) * Shape::kScale, true));
    }

    int shape_from_grid(const std::uint8_t* grid, int width, int height, int value, double cell, Shape& out)
    {
        if (!(cell > 0) || cell * width > Shape::kMaxCoordinate || cell * height > Shape::kMaxCoordinate) return fail(kOutOfRange, "shape_from_grid: bad cell size %g", cell);
        auto on = [&](int x, int y) { return x >= 0 && y >= 0 && x < width && y < height && grid[static_cast<std::size_t>(y) * static_cast<std::size_t>(width) + static_cast<std::size_t>(x)] == value; };
        // Every border between a cell inside and one outside is an arrow with the inside on its right (y down):
        // directions 0 right, 1 down, 2 left, 3 up. starts: which arrows leave each grid corner.
        const std::size_t cw = static_cast<std::size_t>(width) + 1;
        std::vector<std::uint8_t> starts(cw * (static_cast<std::size_t>(height) + 1), 0);
        for (int y = 0; y < height; y++)
            for (int x = 0; x < width; x++)
            {
                if (!on(x, y)) continue;
                const std::size_t c = static_cast<std::size_t>(y) * cw + static_cast<std::size_t>(x);
                if (!on(x, y - 1)) starts[c] |= 1;
                if (!on(x + 1, y)) starts[c + 1] |= 2;
                if (!on(x, y + 1)) starts[c + cw + 1] |= 4;
                if (!on(x - 1, y)) starts[c + cw] |= 8;
            }
        static const int kStepX[4] = { 1, 0, -1, 0 }, kStepY[4] = { 0, 1, 0, -1 };
        Paths64 paths;
        for (std::size_t c = 0; c < starts.size(); c++)
            while (starts[c])
            {
                int dir = 0;
                while (!(starts[c] & (1 << dir))) dir++;
                std::int64_t x = static_cast<std::int64_t>(c % cw), y = static_cast<std::int64_t>(c / cw);
                Path64 path;
                std::size_t at = c;
                int last = -1;
                while (starts[at] & (1 << dir))
                {
                    starts[at] = static_cast<std::uint8_t>(starts[at] & ~(1 << dir));
                    if (dir != last) path.emplace_back(round_i64(static_cast<double>(x) * cell * Shape::kScale), round_i64(static_cast<double>(y) * cell * Shape::kScale));
                    last = dir;
                    x += kStepX[dir];
                    y += kStepY[dir];
                    at = static_cast<std::size_t>(y) * cw + static_cast<std::size_t>(x);
                    if (at == c && !starts[at]) break;
                    // where two corners touch, turn right: stay around the same cell
                    if (starts[at] & (1 << ((dir + 1) & 3))) dir = (dir + 1) & 3;
                    else if (!(starts[at] & (1 << dir))) dir = (dir + 3) & 3;
                }
                // the first point may lie in the middle of a side
                if (path.size() > 2)
                {
                    const Point64 &a = path.back(), &b = path[0], &d = path[1];
                    if ((a.x == b.x && b.x == d.x) || (a.y == b.y && b.y == d.y)) path.erase(path.begin());
                }
                paths.push_back(std::move(path));
            }
        out.set_paths(std::move(paths));
        return kOk;
    }
}  // namespace procgen
