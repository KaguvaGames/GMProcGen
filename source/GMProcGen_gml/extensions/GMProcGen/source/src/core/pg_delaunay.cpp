// The sweep-hull algorithm of Delaunator (https://github.com/mapbox/delaunator, ISC licence, Copyright (c) 2021,
// Mapbox), rewritten with exact predicates: the two geometric tests always give the true sign, so the result is a
// real Delaunay triangulation for any input (grids, points on a line, nearly equal points...), the same everywhere.
#include "pg_delaunay.h"

#include <algorithm>
#include <cmath>
#include <limits>

namespace procgen
{
    namespace
    {
        // Exact sums of doubles (Shewchuk's expansions, smallest part first). Needs strict IEEE rounding.
        struct Expansion
        {
            std::vector<double> e;

            void add(double b)
            {
                double q = b;
                std::size_t n = 0;
                for (std::size_t i = 0; i < e.size(); i++)
                {
                    const double a = e[i], s = q + a, bb = s - q, err = (q - (s - bb)) + (a - bb);
                    q = s;
                    if (err != 0.0) e[n++] = err;
                }
                e.resize(n);
                if (q != 0.0) e.push_back(q);
            }
            int sign() const { return e.empty() ? 0 : (e.back() > 0.0 ? 1 : -1); }
        };

        void two_product(double a, double b, double& p, double& err)
        {
            p = a * b;
            const double ca = 134217729.0 * a, ah = ca - (ca - a), al = a - ah;
            const double cb = 134217729.0 * b, bh = cb - (cb - b), bl = b - bh;
            err = al * bl - (((p - ah * bh) - al * bh) - ah * bl);
        }

        Expansion multiply(const Expansion& x, const Expansion& y, double sign)
        {
            Expansion r;
            for (double a : x.e)
                for (double b : y.e)
                {
                    double p, err;
                    two_product(a, b, p, err);
                    r.add(sign * err);
                    r.add(sign * p);
                }
            return r;
        }

        void add_all(Expansion& to, const Expansion& from) { for (double v : from.e) to.add(v); }

        Expansion difference(double a, double b)
        {
            Expansion r;
            r.add(a);
            r.add(-b);
            return r;
        }

        double dist2(const Vec2& a, const Vec2& b)
        {
            const double dx = a.x - b.x, dy = a.y - b.y;
            return dx * dx + dy * dy;
        }

        // squared circumradius of a, b, c (infinite when they are on a line) and the centre
        double circumcentre(const Vec2& a, const Vec2& b, const Vec2& c, Vec2& centre)
        {
            const double dx = b.x - a.x, dy = b.y - a.y, ex = c.x - a.x, ey = c.y - a.y;
            const double bl = dx * dx + dy * dy, cl = ex * ex + ey * ey, det = dx * ey - dy * ex;
            if (det == 0.0) return std::numeric_limits<double>::infinity();
            const double d = 0.5 / det, x = (ey * bl - dy * cl) * d, y = (dx * cl - ex * bl) * d;
            centre = { a.x + x, a.y + y };
            const double r = x * x + y * y;
            return r == r ? r : std::numeric_limits<double>::infinity();
        }
    }  // namespace

    int orient2d(const Vec2& a, const Vec2& b, const Vec2& c)
    {
        const double l = (b.x - a.x) * (c.y - a.y), r = (b.y - a.y) * (c.x - a.x), det = l - r;
        if (std::fabs(det) > 3.3306690738754716e-16 * 1.01 * (std::fabs(l) + std::fabs(r))) return det > 0.0 ? 1 : -1;
        const Expansion bax = difference(b.x, a.x), cay = difference(c.y, a.y), bay = difference(b.y, a.y), cax = difference(c.x, a.x);
        Expansion s = multiply(bax, cay, 1.0);
        add_all(s, multiply(bay, cax, -1.0));
        return s.sign();
    }

    int in_circle(const Vec2& a, const Vec2& b, const Vec2& c, const Vec2& d)
    {
        const double ax = a.x - d.x, ay = a.y - d.y, bx = b.x - d.x, by = b.y - d.y, cx = c.x - d.x, cy = c.y - d.y;
        const double al = ax * ax + ay * ay, bl = bx * bx + by * by, cl = cx * cx + cy * cy;
        const double bc1 = bx * cy, bc2 = cx * by, ca1 = cx * ay, ca2 = ax * cy, ab1 = ax * by, ab2 = bx * ay;
        const double det = al * (bc1 - bc2) + bl * (ca1 - ca2) + cl * (ab1 - ab2);
        const double size = al * (std::fabs(bc1) + std::fabs(bc2)) + bl * (std::fabs(ca1) + std::fabs(ca2)) + cl * (std::fabs(ab1) + std::fabs(ab2));
        if (std::fabs(det) > 1.2e-15 * size) return det > 0.0 ? 1 : -1;
        const Vec2* p[3] = { &a, &b, &c };
        Expansion x[3], y[3], l[3], s;
        for (int i = 0; i < 3; i++)
        {
            x[i] = difference(p[i]->x, d.x);
            y[i] = difference(p[i]->y, d.y);
            l[i] = multiply(x[i], x[i], 1.0);
            add_all(l[i], multiply(y[i], y[i], 1.0));
        }
        for (int i = 0; i < 3; i++)
        {
            const int j = (i + 1) % 3, k = (i + 2) % 3;
            Expansion m = multiply(x[j], y[k], 1.0);
            add_all(m, multiply(x[k], y[j], -1.0));
            add_all(s, multiply(l[i], m, 1.0));
        }
        return s.sign();
    }

    Delaunay::Delaunay(std::vector<Vec2> points, bool force_fallback) : points_(std::move(points))
    {
        const std::uint32_t n = static_cast<std::uint32_t>(points_.size());
        original_.resize(n);
        std::vector<std::uint32_t> ids(n);
        for (std::uint32_t i = 0; i < n; i++) ids[i] = i;
        std::sort(ids.begin(), ids.end(), [this](std::uint32_t a, std::uint32_t b) {
            const Vec2 &p = points_[a], &q = points_[b];
            if (p.x != q.x) return p.x < q.x;
            if (p.y != q.y) return p.y < q.y;
            return a < b;
        });
        // ids: the different points, by x then y
        std::size_t m = 0;
        for (std::size_t i = 0; i < ids.size(); i++)
        {
            const std::uint32_t k = ids[i];
            if (m && points_[k].x == points_[ids[m - 1]].x && points_[k].y == points_[ids[m - 1]].y) original_[k] = ids[m - 1];
            else { original_[k] = k; ids[m++] = k; }
        }
        ids.resize(m);
        if (m) first_ = static_cast<std::int32_t>(*std::min_element(ids.begin(), ids.end()));

        std::size_t k = 2;  // the first point off the line through the first two
        while (k < m && orient2d(points_[ids[0]], points_[ids[1]], points_[ids[k]]) == 0) k++;
        if (k >= m) { finish_line(ids); return; }

        triangles_.reserve(m * 6);
        halfedges_.reserve(m * 6);
        hull_prev_.resize(n);
        hull_next_.resize(n);
        hull_tri_.resize(n);
        if (force_fallback || !sweep_from_centre(ids))
        {
            triangles_.clear();
            halfedges_.clear();
            sweep_sorted(ids);
        }
        std::uint32_t e = hull_start_;
        do { hull_.push_back(e); e = hull_next_[e]; } while (e != hull_start_);
        build_neighbours({});
    }

    // Delaunator's order: outwards from the centre of a small triangle in the middle. Fast (few flips), but rounding in
    // the distances can put a point inside the hull built so far; then it returns false.
    bool Delaunay::sweep_from_centre(const std::vector<std::uint32_t>& ids)
    {
        double minx = points_[ids[0]].x, maxx = minx, miny = points_[ids[0]].y, maxy = miny;
        for (std::uint32_t i : ids)
        {
            minx = std::min(minx, points_[i].x); maxx = std::max(maxx, points_[i].x);
            miny = std::min(miny, points_[i].y); maxy = std::max(maxy, points_[i].y);
        }
        const Vec2 mid = { (minx + maxx) / 2, (miny + maxy) / 2 };
        const double inf = std::numeric_limits<double>::infinity();
        std::uint32_t i0 = ids[0], i1 = ids[0], i2 = ids[0];
        double best = inf;
        for (std::uint32_t i : ids) { const double d = dist2(mid, points_[i]); if (d < best) { best = d; i0 = i; } }
        best = inf;
        for (std::uint32_t i : ids) { if (i == i0) continue; const double d = dist2(points_[i0], points_[i]); if (d < best) { best = d; i1 = i; } }
        best = inf;
        Vec2 centre = mid;
        for (std::uint32_t i : ids)
        {
            if (i == i0 || i == i1) continue;
            Vec2 c;
            const double r = circumcentre(points_[i0], points_[i1], points_[i], c);
            if (r < best && orient2d(points_[i0], points_[i1], points_[i]) != 0) { best = r; i2 = i; centre = c; }
        }
        if (best == inf) return false;
        if (orient2d(points_[i0], points_[i1], points_[i2]) < 0) std::swap(i1, i2);

        struct Item { double d; std::uint32_t i; };
        std::vector<Item> order;
        order.reserve(ids.size());
        for (std::uint32_t i : ids) if (i != i0 && i != i1 && i != i2) order.push_back({ dist2(points_[i], centre), i });
        std::sort(order.begin(), order.end(), [](const Item& a, const Item& b) { return a.d != b.d ? a.d < b.d : a.i < b.i; });

        add_triangle(i0, i1, i2, -1, -1, -1);
        hull_start_ = i0;
        hull_next_[i0] = hull_prev_[i2] = i1;
        hull_next_[i1] = hull_prev_[i0] = i2;
        hull_next_[i2] = hull_prev_[i1] = i0;
        hull_tri_[i0] = 0; hull_tri_[i1] = 1; hull_tri_[i2] = 2;
        std::vector<std::uint32_t> rest;
        rest.reserve(order.size());
        for (const Item& o : order) rest.push_back(o.i);
        return sweep(rest, 0, &centre);
    }

    // The safe order: left to right. Every new point is outside the hull by construction.
    void Delaunay::sweep_sorted(const std::vector<std::uint32_t>& ids)
    {
        std::size_t k = 2;
        while (orient2d(points_[ids[0]], points_[ids[1]], points_[ids[k]]) == 0) k++;
        // ids[0 .. k-1] are on one line: join each piece of it to ids[k]
        const std::uint32_t top = ids[k];
        std::vector<std::uint32_t> line(ids.begin(), ids.begin() + static_cast<std::ptrdiff_t>(k));
        if (orient2d(points_[line[0]], points_[line[1]], points_[top]) < 0) std::reverse(line.begin(), line.end());
        std::int32_t last = -1;  // the edge line[j] -> top of the previous triangle
        for (std::size_t j = 0; j + 1 < line.size(); j++)
        {
            const std::uint32_t t = add_triangle(line[j], line[j + 1], top, -1, -1, last);
            hull_tri_[line[j]] = t;
            if (j == 0) hull_tri_[top] = t + 2;
            last = static_cast<std::int32_t>(t + 1);
        }
        hull_tri_[line.back()] = static_cast<std::uint32_t>(last);
        std::vector<std::uint32_t> ring = line;
        ring.push_back(top);
        for (std::size_t j = 0; j < ring.size(); j++)
        {
            const std::uint32_t a = ring[j], b = ring[(j + 1) % ring.size()];
            hull_next_[a] = b;
            hull_prev_[b] = a;
        }
        hull_start_ = ring[0];
        // the fan may break the Delaunay rule across its inner edges
        for (std::size_t j = 0; j + 1 < line.size(); j++) legalize(static_cast<std::uint32_t>(j * 3 + 1));
        for (std::size_t e = 0; e < triangles_.size(); e++)
            if (halfedges_[e] < 0) hull_tri_[triangles_[e]] = static_cast<std::uint32_t>(e);
        sweep(ids, k + 1, nullptr);
    }

    // Adds ids[from ...] one by one, each outside the hull. centre: hash the hull by angle around it (nullptr: the
    // points come sorted by x, start at the last point added).
    bool Delaunay::sweep(const std::vector<std::uint32_t>& ids, std::size_t from, const Vec2* centre)
    {
        std::vector<std::int32_t> hash;
        const std::size_t hash_size = static_cast<std::size_t>(std::ceil(std::sqrt(static_cast<double>(points_.size())))) + 1;
        auto key = [&](const Vec2& p) -> std::size_t {
            const double dx = p.x - centre->x, dy = p.y - centre->y, s = std::fabs(dx) + std::fabs(dy);
            const double q = s > 0.0 ? dx / s : 0.0, a = (dy > 0.0 ? 3.0 - q : 1.0 + q) / 4.0;  // 0..1 around the centre
            const std::size_t k = static_cast<std::size_t>(a * static_cast<double>(hash_size));
            return k % hash_size;
        };
        if (centre)
        {
            hash.assign(hash_size, -1);
            std::uint32_t e = hull_start_;
            do { hash[key(points_[e])] = static_cast<std::int32_t>(e); e = hull_next_[e]; } while (e != hull_start_);
        }
        std::uint32_t last = from ? ids[from - 1] : hull_start_;

        for (std::size_t k = from; k < ids.size(); k++)
        {
            const std::uint32_t i = ids[k];
            const Vec2 p = points_[i];
            std::uint32_t start = last;
            if (centre)
            {
                const std::size_t h = key(p);
                start = hull_start_;
                for (std::size_t j = 0; j < hash_size; j++)
                {
                    const std::int32_t s = hash[(h + j) % hash_size];
                    if (s != -1 && hull_next_[static_cast<std::size_t>(s)] != static_cast<std::uint32_t>(s)) { start = static_cast<std::uint32_t>(s); break; }
                }
            }
            start = hull_prev_[start];
            // the first hull edge e -> next that p sees (p on its outer side)
            std::uint32_t e = start, q = hull_next_[e];
            bool seen = true;
            while (orient2d(p, points_[e], points_[q]) >= 0)
            {
                e = q;
                q = hull_next_[e];
                if (e == start) { seen = false; break; }
            }
            if (!seen) return false;

            // the new triangle must turn the right way: i, q, e
            std::uint32_t t = add_triangle(e, i, q, -1, -1, static_cast<std::int32_t>(hull_tri_[e]));
            hull_tri_[i] = legalize(t + 2);
            hull_tri_[e] = t;
            // forward
            std::uint32_t n = q;
            q = hull_next_[n];
            while (orient2d(p, points_[n], points_[q]) < 0)
            {
                t = add_triangle(n, i, q, static_cast<std::int32_t>(hull_tri_[i]), -1, static_cast<std::int32_t>(hull_tri_[n]));
                hull_tri_[i] = legalize(t + 2);
                hull_next_[n] = n;  // no longer on the hull
                n = q;
                q = hull_next_[n];
            }
            // backward
            if (e == start)
            {
                q = hull_prev_[e];
                while (orient2d(p, points_[q], points_[e]) < 0)
                {
                    t = add_triangle(q, i, e, -1, static_cast<std::int32_t>(hull_tri_[e]), static_cast<std::int32_t>(hull_tri_[q]));
                    legalize(t + 2);
                    hull_tri_[q] = t;
                    hull_next_[e] = e;
                    e = q;
                    q = hull_prev_[e];
                }
            }
            hull_start_ = hull_prev_[i] = e;
            hull_next_[e] = hull_prev_[n] = i;
            hull_next_[i] = n;
            if (centre)
            {
                hash[key(p)] = static_cast<std::int32_t>(i);
                hash[key(points_[e])] = static_cast<std::int32_t>(e);
            }
            last = i;
        }
        return true;
    }

    void Delaunay::link(std::int32_t a, std::int32_t b)
    {
        halfedges_[static_cast<std::size_t>(a)] = b;
        if (b != -1) halfedges_[static_cast<std::size_t>(b)] = a;
    }

    std::uint32_t Delaunay::add_triangle(std::uint32_t a, std::uint32_t b, std::uint32_t c, std::int32_t ha, std::int32_t hb, std::int32_t hc)
    {
        const std::int32_t t = static_cast<std::int32_t>(triangles_.size());
        triangles_.insert(triangles_.end(), { a, b, c });
        halfedges_.insert(halfedges_.end(), { -1, -1, -1 });
        link(t, ha);
        link(t + 1, hb);
        link(t + 2, hc);
        return static_cast<std::uint32_t>(t);
    }

    // Flips edge a and the edges around it until every triangle's circle is empty. Returns the edge that took the place
    // of the one before a in its triangle (the hull edge of the point just added).
    std::uint32_t Delaunay::legalize(std::uint32_t a)
    {
        stack_.clear();
        std::uint32_t ar = 0;
        for (;;)
        {
            const std::int32_t opposite = halfedges_[a];
            const std::uint32_t a0 = a - a % 3;
            ar = a0 + (a + 2) % 3;
            if (opposite == -1)
            {
                if (stack_.empty()) break;
                a = stack_.back();
                stack_.pop_back();
                continue;
            }
            const std::uint32_t b = static_cast<std::uint32_t>(opposite), b0 = b - b % 3;
            const std::uint32_t al = a0 + (a + 1) % 3, bl = b0 + (b + 2) % 3;
            const std::uint32_t p0 = triangles_[ar], pr = triangles_[a], pl = triangles_[al], p1 = triangles_[bl];
            if (in_circle(points_[p0], points_[pr], points_[pl], points_[p1]) > 0)
            {
                triangles_[a] = p1;
                triangles_[b] = p0;
                const std::int32_t hbl = halfedges_[bl];
                // the edge swapped onto the hull: fix its owner (rare)
                if (hbl == -1)
                {
                    std::uint32_t e = hull_start_;
                    do
                    {
                        if (hull_tri_[e] == bl) { hull_tri_[e] = a; break; }
                        e = hull_prev_[e];
                    } while (e != hull_start_);
                }
                link(static_cast<std::int32_t>(a), hbl);
                link(static_cast<std::int32_t>(b), halfedges_[ar]);
                link(static_cast<std::int32_t>(ar), static_cast<std::int32_t>(bl));
                stack_.push_back(b0 + (b + 1) % 3);
            }
            else
            {
                if (stack_.empty()) break;
                a = stack_.back();
                stack_.pop_back();
            }
        }
        return ar;
    }

    void Delaunay::finish_line(std::vector<std::uint32_t> ids)
    {
        hull_ = ids;
        build_neighbours(ids);
    }

    void Delaunay::build_neighbours(const std::vector<std::uint32_t>& line)
    {
        const std::size_t n = points_.size();
        near_first_.assign(n + 1, 0);
        // every directed edge once: triangle edges, plus the way back along the hull
        std::vector<std::uint32_t> from, to;
        for (std::size_t e = 0; e < triangles_.size(); e++)
        {
            const std::uint32_t a = triangles_[e], b = triangles_[e % 3 == 2 ? e - 2 : e + 1];
            from.push_back(a); to.push_back(b);
            if (halfedges_[e] < 0) { from.push_back(b); to.push_back(a); }
        }
        for (std::size_t i = 0; i + 1 < line.size(); i++)
        {
            from.push_back(line[i]); to.push_back(line[i + 1]);
            from.push_back(line[i + 1]); to.push_back(line[i]);
        }
        for (std::uint32_t a : from) near_first_[a + 1]++;
        for (std::size_t i = 0; i < n; i++) near_first_[i + 1] += near_first_[i];
        near_.resize(from.size());
        std::vector<std::uint32_t> at(near_first_.begin(), near_first_.end());
        for (std::size_t i = 0; i < from.size(); i++) near_[at[from[i]]++] = to[i];
        for (std::size_t i = 0; i < n; i++) std::sort(near_.begin() + near_first_[i], near_.begin() + near_first_[i + 1]);
    }

    const std::uint32_t* Delaunay::neighbours(std::uint32_t i, std::uint32_t& count) const
    {
        count = near_first_[i + 1] - near_first_[i];
        return near_.data() + near_first_[i];
    }

    std::vector<std::uint32_t> Delaunay::edges() const
    {
        std::vector<std::uint32_t> r;
        r.reserve(near_.size());
        for (std::uint32_t i = 0; i < points_.size(); i++)
            for (std::uint32_t k = near_first_[i]; k < near_first_[i + 1]; k++)
                if (near_[k] > i) { r.push_back(i); r.push_back(near_[k]); }
        return r;
    }

    std::int32_t Delaunay::nearest(double x, double y, std::int32_t hint) const
    {
        if (first_ < 0) return -1;
        const Vec2 p = { x, y };
        std::uint32_t at = hint >= 0 && static_cast<std::size_t>(hint) < points_.size() ? original_[static_cast<std::size_t>(hint)] : static_cast<std::uint32_t>(first_);
        double best = dist2(p, points_[at]);
        // every step gets closer, and a point without a closer neighbour is the closest of all
        for (;;)
        {
            std::uint32_t next = at;
            for (std::uint32_t k = near_first_[at]; k < near_first_[at + 1]; k++)
            {
                const double d = dist2(p, points_[near_[k]]);
                if (d < best) { best = d; next = near_[k]; }
            }
            if (next == at) return static_cast<std::int32_t>(at);
            at = next;
        }
    }

    void Delaunay::cell(std::uint32_t i, double x0, double y0, double x1, double y1, std::vector<Vec2>& out) const
    {
        out.clear();
        if (original_[i] != i) return;
        out = { { x0, y0 }, { x1, y0 }, { x1, y1 }, { x0, y1 } };
        const Vec2 p = points_[i];
        std::vector<Vec2> next;
        for (std::uint32_t k = near_first_[i]; k < near_first_[i + 1] && !out.empty(); k++)
        {
            // keep the side of the middle line closer to p than to q
            const Vec2 q = points_[near_[k]];
            const double nx = q.x - p.x, ny = q.y - p.y, mx = p.x + nx * 0.5, my = p.y + ny * 0.5;
            next.clear();
            for (std::size_t j = 0; j < out.size(); j++)
            {
                const Vec2 a = out[j], b = out[j + 1 == out.size() ? 0 : j + 1];
                const double da = (a.x - mx) * nx + (a.y - my) * ny, db = (b.x - mx) * nx + (b.y - my) * ny;
                if (da <= 0.0) next.push_back(a);
                if ((da < 0.0 && db > 0.0) || (da > 0.0 && db < 0.0))
                {
                    const double t = da / (da - db);
                    next.push_back({ a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t });
                }
            }
            out.swap(next);
            if (out.size() < 3) out.clear();
        }
    }

    void relax(std::vector<Vec2>& points, double x0, double y0, double x1, double y1, int iterations)
    {
        std::vector<Vec2> c;
        for (int k = 0; k < iterations; k++)
        {
            const Delaunay d(points);
            for (std::uint32_t i = 0; i < points.size(); i++)
            {
                d.cell(i, x0, y0, x1, y1, c);
                if (c.size() < 3) continue;
                double area = 0, cx = 0, cy = 0;
                const Vec2 o = c[0];  // relative to a corner: no precision lost far from 0, 0
                for (std::size_t j = 1; j + 1 < c.size(); j++)
                {
                    const double ax = c[j].x - o.x, ay = c[j].y - o.y, bx = c[j + 1].x - o.x, by = c[j + 1].y - o.y;
                    const double w = ax * by - ay * bx;
                    area += w;
                    cx += w * (ax + bx);
                    cy += w * (ay + by);
                }
                if (area > 0.0) points[i] = { o.x + cx / (3.0 * area), o.y + cy / (3.0 * area) };
            }
        }
    }
}  // namespace procgen
