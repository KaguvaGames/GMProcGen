// Tests of the C++ core on its own (no GameMaker): the rules every result must obey, checked by brute force, then
// checksums of many results. `pg_test golden.txt` compares the checksums with the stored ones (made on Windows x64);
// `pg_test golden.txt write` stores them. Every platform must give the same ones.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <map>
#include <set>
#include <string>
#include <vector>

#include "pg_delaunay.h"
#include "pg_grid.h"
#include "pg_noise.h"
#include "pg_points.h"
#include "pg_shape.h"
#include "pg_wfc.h"

using namespace procgen;

static int g_pass = 0, g_fail = 0;
static std::vector<std::pair<std::string, std::uint32_t>> g_sums;

static void check(bool ok, const std::string& what)
{
    if (ok) { g_pass++; return; }
    g_fail++;
    std::printf("FAIL %s   [%s]\n", what.c_str(), last_error().c_str());
}

static void sum(const std::string& name, const void* data, std::size_t size) { g_sums.emplace_back(name, crc32(data, size)); }
template <typename T> static void sum(const std::string& name, const std::vector<T>& v) { sum(name, v.data(), v.size() * sizeof(T)); }

static double now()
{
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

static std::vector<float> flat(const std::vector<Vec2>& v)
{
    std::vector<float> r;
    for (const Vec2& p : v) { r.push_back(static_cast<float>(p.x)); r.push_back(static_cast<float>(p.y)); }
    return r;
}

static void test_math()
{
    double worst = 0;
    std::vector<double> all;
    for (int i = -20000; i <= 20000; i++)
    {
        const double x = i * 0.0137;
        worst = std::max(worst, std::fabs(det_sin(x) - std::sin(x)));
        worst = std::max(worst, std::fabs(det_cos(x) - std::cos(x)));
        worst = std::max(worst, std::fabs(det_atan2(x, 3.7) - std::atan2(x, 3.7)));
        worst = std::max(worst, std::fabs(det_atan2(-2.1, x) - std::atan2(-2.1, x)));
        const double u = i / 20000.0;
        worst = std::max(worst, std::fabs(det_acos(u) - std::acos(u)));
        if (i > 0) worst = std::max(worst, std::fabs(det_log(x) - std::log(x)));
        all.insert(all.end(), { det_sin(x), det_cos(x), det_atan2(x, 3.7), det_acos(u), i > 0 ? det_log(x) : 0.0 });
    }
    std::printf("maths: largest difference from this C library %g\n", worst);
    check(worst < 1e-14, "maths close to libm");
    sum("maths", all);
    Rng r(1234);
    std::vector<std::uint32_t> v;
    for (int i = 0; i < 1000; i++) v.push_back(r.next32());
    for (int i = 0; i < 1000; i++) v.push_back(static_cast<std::uint32_t>(r.range(-50, 50)));
    sum("rng", v);
    double mean = 0;
    for (int i = 0; i < 100000; i++) mean += r.real();
    check(std::fabs(mean / 100000 - 0.5) < 0.005, "rng mean");
    check(crc32("123456789", 9) == 0xcbf43926u, "crc32 known value");
}

static void test_noise()
{
    const int w = 256, h = 256;
    std::vector<float> f(static_cast<std::size_t>(w * h));
    for (int type = 0; type < 6; type++)
        for (int fractal = 0; fractal < 4; fractal++)
        {
            Noise n(7);
            n.set_type(type);
            n.set_frequency(0.02);
            n.set_fractal(fractal, 4, 2.0, 0.5, 0.3, 2.0);
            n.fill(f.data(), Format::F32, -100.5, 33.25, 1.0, 1.0, w, h);
            float lo = 9, hi = -9;
            for (float v : f) { lo = std::min(lo, v); hi = std::max(hi, v); }
            check(lo >= -1.3f && hi <= 1.3f && hi - lo > 0.5f, "noise range " + std::to_string(type) + "/" + std::to_string(fractal) + " " + std::to_string(lo) + ".." + std::to_string(hi));
            sum("noise2 type " + std::to_string(type) + " fractal " + std::to_string(fractal), f);
            n.fill(f.data(), Format::F32, 5, 6, 7, 1.0, 1.0, 1.0, 64, 64, 16);
            sum("noise3 type " + std::to_string(type) + " fractal " + std::to_string(fractal), f);
        }
    for (int dist = 0; dist < 4; dist++)
        for (int ret = 0; ret < 7; ret++)
        {
            Noise n(99);
            n.set_type(2);
            n.set_frequency(0.05);
            n.set_cellular(dist, ret, 0.9);
            n.fill(f.data(), Format::F32, 0, 0, 1.0, 1.0, w, h);
            sum("cellular " + std::to_string(dist) + " " + std::to_string(ret), f);
        }
    for (int warp = 1; warp < 4; warp++)
        for (int fr = 0; fr < 3; fr++)
            for (int rot = 0; rot < 3; rot++)
            {
                Noise n(5);
                n.set_rotation(rot);
                n.set_warp(warp, 30.0, 0.01);
                n.set_warp_fractal(fr, 3, 2.0, 0.5);
                n.fill(f.data(), Format::F32, 0, 0, 1.0, 1.0, w, h);
                sum("warp2 " + std::to_string(warp) + " " + std::to_string(fr) + " " + std::to_string(rot), f);
                n.fill(f.data(), Format::F32, 0, 0, 0, 1.0, 1.0, 1.0, 64, 64, 16);
                sum("warp3 " + std::to_string(warp) + " " + std::to_string(fr) + " " + std::to_string(rot), f);
            }
    // far away: coordinates that do not fit an int
    {
        Noise n(5);
        n.set_frequency(1.0);
        for (int type = 0; type < 6; type++)
        {
            n.set_type(type);
            n.set_fractal(1, 5, 2.0, 0.5, 0.0, 2.0);
            n.fill(f.data(), Format::F32, 3.0e9, -7.0e11, 0.37, 0.21, w, h);
            sum("noise far " + std::to_string(type), f);
            float lo = 9, hi = -9;
            for (int i = 0; i < w * h; i++) { lo = std::min(lo, f[static_cast<std::size_t>(i)]); hi = std::max(hi, f[static_cast<std::size_t>(i)]); }
            check(lo >= -1.01f && hi <= 1.01f && hi - lo > 0.3f, "far noise is still noise, type " + std::to_string(type) + ": " + std::to_string(lo) + " .. " + std::to_string(hi));
            n.fill(f.data(), Format::F32, 3.0e9, -7.0e11, 2.2e10, 0.37, 0.21, 0.4, 64, 64, 16);
            sum("noise3 far " + std::to_string(type), f);
        }
    }
    // formats, and filling by pieces
    {
        Noise n(3);
        n.set_fractal(1, 3, 2.0, 0.5, 0.0, 2.0);
        std::vector<std::uint8_t> b(static_cast<std::size_t>(w * h) * 4);
        for (int k = 0; k < 5; k++)
        {
            n.fill(b.data(), static_cast<Format>(k), 0, 0, 1, 1, w, h);
            sum("noise format " + std::to_string(k), b.data(), static_cast<std::size_t>(w * h * format_size(k)));
        }
        std::vector<float> part(static_cast<std::size_t>(32 * 32));
        n.fill(f.data(), Format::F32, 0, 0, 0.5, 0.5, w, h);
        n.fill(part.data(), Format::F32, 64 * 0.5, 96 * 0.5, 0.5, 0.5, 32, 32);
        bool same = true;
        for (int y = 0; y < 32; y++) for (int x = 0; x < 32; x++) same = same && part[static_cast<std::size_t>(y * 32 + x)] == f[static_cast<std::size_t>((y + 96) * w + x + 64)];
        check(same, "noise chunks line up");
        check(n.get(10.0, 20.0) == [&] { float v; n.fill(&v, Format::F32, 10, 20, 1, 1, 1, 1); return v; }(), "noise get == fill");
        const RampStop ramp[3] = { { -0.5f, { 0, 0, 255, 255 } }, { 0.0f, { 255, 255, 0, 255 } }, { 0.5f, { 0, 255, 0, 128 } } };
        std::vector<std::uint32_t> c(f.size());
        colour_ramp(f.data(), f.size(), ramp, 3, true, c.data());
        sum("ramp smooth", c);
        colour_ramp(f.data(), f.size(), ramp, 3, false, c.data());
        sum("ramp steps", c);
    }
    {
        Noise n(1);
        n.set_fractal(1, 5, 2.0, 0.5, 0.0, 2.0);
        std::vector<float> big(1024 * 1024);
        const double t = now();
        n.fill(big.data(), Format::F32, 0, 0, 1, 1, 1024, 1024);
        std::printf("noise: 1024 x 1024, 5 octaves OpenSimplex2: %.1f ms\n", now() - t);
    }
}

static void verify_delaunay(const std::string& name, const std::vector<Vec2>& pts, bool store)
{
    for (int mode = 0; mode < 2; mode++)
    {
        const std::string who = name + (mode ? " (sorted)" : "");
        const Delaunay d(pts, mode == 1);
        const auto& t = d.triangles();
        std::set<std::pair<double, double>> unique;
        for (const Vec2& p : pts) unique.insert({ p.x, p.y });
        bool turn = true, empty = true, half = true;
        std::set<std::uint32_t> used;
        for (std::size_t i = 0; i < t.size(); i += 3)
        {
            const Vec2 a = pts[t[i]], b = pts[t[i + 1]], c = pts[t[i + 2]];
            turn = turn && orient2d(a, b, c) > 0;
            for (int k = 0; k < 3; k++) used.insert(t[i + static_cast<std::size_t>(k)]);
            for (const auto& q : unique) if (in_circle(a, b, c, { q.first, q.second }) > 0) empty = false;
        }
        for (std::size_t e = 0; e < t.size(); e++)
        {
            const int o = d.halfedges()[e];
            if (o < 0) continue;
            const std::size_t e2 = static_cast<std::size_t>(o);
            auto next = [](std::size_t k) { return k % 3 == 2 ? k - 2 : k + 1; };
            half = half && d.halfedges()[e2] == static_cast<int>(e) && t[e] == t[next(e2)] && t[next(e)] == t[e2];
        }
        check(turn, who + ": triangles turn the right way");
        check(empty, who + ": circles are empty");
        check(half, who + ": halfedges");
        if (!t.empty())
        {
            check(used.size() == unique.size(), who + ": every point used");
            // points on the hull's sides count as hull points
            const std::size_t n = unique.size(), h = d.hull().size();
            check(t.size() / 3 == 2 * n - 2 - h, who + ": Euler, " + std::to_string(t.size() / 3) + " triangles, n " + std::to_string(n) + " hull " + std::to_string(h));
            bool convex = true;
            for (std::size_t i = 0; i < h; i++) convex = convex && orient2d(pts[d.hull()[i]], pts[d.hull()[(i + 1) % h]], pts[d.hull()[(i + 2) % h]]) >= 0;
            check(convex, who + ": hull is convex");
        }
        // Voronoi cells cover the box
        double x0 = -10, y0 = -10, x1 = 110, y1 = 110, area = 0;
        Shape s;
        std::vector<Vec2> c;
        for (std::uint32_t i = 0; i < pts.size(); i++)
        {
            d.cell(i, x0, y0, x1, y1, c);
            s.add_path(c);
            for (std::size_t k = 0; k < c.size(); k++) { const Vec2 p = c[k], q = c[(k + 1) % c.size()]; area += (p.x * q.y - p.y * q.x) / 2; }
        }
        check(std::fabs(area - 120.0 * 120.0) < 1e-5, who + ": cells cover the box, " + std::to_string(area));
        Rng r(4);
        bool near = true;
        std::int32_t hint = -1;
        for (int k = 0; k < 200; k++)
        {
            const double x = r.real() * 140 - 20, y = r.real() * 140 - 20;
            double best = 1e300;
            for (const Vec2& p : pts) best = std::min(best, (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y));
            hint = d.nearest(x, y, hint);
            const Vec2 p = pts[static_cast<std::size_t>(hint)];
            near = near && (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y) == best;
        }
        check(near, who + ": nearest");
        if (store)
        {
            sum("delaunay " + who, t);
            std::vector<std::int64_t> v;
            for (const auto& path : s.paths()) for (const auto& p : path) { v.push_back(p.x); v.push_back(p.y); }
            sum("voronoi " + who, v);
        }
    }
}

static void test_geometry()
{
    Rng r(42);
    std::vector<Vec2> p;
    for (int i = 0; i < 300; i++) { const double x = r.real() * 100, y = r.real() * 100; p.push_back({ static_cast<float>(x), static_cast<float>(y) }); }
    verify_delaunay("random", p, true);
    p.clear();
    for (int y = 0; y < 14; y++) for (int x = 0; x < 14; x++) p.push_back({ x * 7.0, y * 7.0 });
    verify_delaunay("grid", p, true);
    p.clear();
    for (int i = 0; i < 100; i++) { const int x = static_cast<int>(r.below(12)), y = static_cast<int>(r.below(12)); p.push_back({ x * 8.0, y * 8.0 }); }
    verify_delaunay("duplicates", p, true);
    p.clear();
    for (int i = 0; i < 60; i++) p.push_back({ 50 + 40 * det_cos(i * 2 * kPi / 60), 50 + 40 * det_sin(i * 2 * kPi / 60) });
    verify_delaunay("circle", p, true);
    p.clear();
    for (int i = 0; i < 20; i++) p.push_back({ i * 5.0, i * 5.0 });
    verify_delaunay("line", p, true);
    p.push_back({ 50, 50.0000001 });
    verify_delaunay("nearly a line", p, true);
    p.clear();
    for (int i = 0; i < 150; i++) { const double x = r.real() * 100; p.push_back({ static_cast<float>(x), static_cast<float>(50 + x * 1e-6 + r.real() * 1e-5) }); }
    verify_delaunay("thin", p, true);
    p.assign(1, { 5, 5 });
    verify_delaunay("one", p, false);
    p.push_back({ 7, 5 });
    verify_delaunay("two", p, false);
    for (int k = 0; k < 150; k++)
    {
        Rng q(static_cast<std::uint64_t>(k) + 1000);
        p.clear();
        const int n = 3 + static_cast<int>(q.below(40)), step = 1 + static_cast<int>(q.below(30));
        for (int i = 0; i < n; i++) { const double x = static_cast<double>(q.below(static_cast<std::uint64_t>(step))), y = static_cast<double>(q.below(static_cast<std::uint64_t>(step))); p.push_back({ x * 100.0 / step, y * 100.0 / step }); }
        verify_delaunay("fuzz " + std::to_string(k), p, false);
    }
    p.clear();
    for (int i = 0; i < 100000; i++) { const double x = r.real() * 1000, y = r.real() * 1000; p.push_back({ x, y }); }
    double t = now();
    const Delaunay big(p);
    std::printf("delaunay: 100 000 points %.1f ms\n", now() - t);
    sum("delaunay big", big.triangles());
    t = now();
    const Delaunay big2(p, true);
    std::printf("delaunay: the same, sorted order %.1f ms\n", now() - t);
    check(big.triangles().size() == big2.triangles().size(), "delaunay: both orders give as many triangles");

    // Poisson
    for (int k = 0; k < 4; k++)
    {
        PoissonArgs a;
        a.x = -50; a.y = 20; a.width = 300; a.height = 200; a.radius_min = 6; a.radius_max = k >= 2 ? 24 : 6; a.seed = 5; a.wrap = (k & 1) != 0;
        if (k >= 2) a.density = [](double x, double y) { return (x + 50) / 300 * 0.7 + y * 0.0005; };
        std::vector<Vec2> out;
        check(poisson(a, out) == kOk, "poisson runs");
        double least = 1e9;
        for (std::size_t i = 0; i < out.size(); i++)
            for (std::size_t j = 0; j < i; j++)
            {
                double dx = std::fabs(out[i].x - out[j].x), dy = std::fabs(out[i].y - out[j].y);
                if (a.wrap) { dx = std::min(dx, a.width - dx); dy = std::min(dy, a.height - dy); }
                double m = 6;
                if (k >= 2) m = 6 + 18 * std::min(a.density(out[i].x, out[i].y), a.density(out[j].x, out[j].y));
                least = std::min(least, std::sqrt(dx * dx + dy * dy) / m);
            }
        check(least >= 1.0 - 1e-12, "poisson " + std::to_string(k) + ": distance " + std::to_string(least));
        check(static_cast<double>(out.size()) <= poisson_capacity(a.width, a.height, 6), "poisson capacity");
        if (k < 2) check(out.size() > 0.55 * 300 * 200 / 36, "poisson is dense: " + std::to_string(out.size()));
        sum("poisson " + std::to_string(k), flat(out));
        if (k == 0)
        {
            relax(out, -50, 20, 250, 220, 5);
            sum("relax", flat(out));
        }
    }
}

static double tri_area(const std::vector<double>& t)
{
    double a = 0;
    for (std::size_t i = 0; i < t.size(); i += 6) a += ((t[i + 2] - t[i]) * (t[i + 5] - t[i + 1]) - (t[i + 3] - t[i + 1]) * (t[i + 4] - t[i])) / 2;
    return a;
}

static void test_shape()
{
    std::vector<std::int64_t> all;
    auto keep = [&](const Shape& s) { for (const auto& path : s.paths()) { all.push_back(-1); for (const auto& p : path) { all.push_back(p.x); all.push_back(p.y); } } };
    int thin[2] = { 0, 0 };
    for (int k = 0; k < 200; k++)
    {
        Rng r(static_cast<std::uint64_t>(k));
        auto make = [&](Shape& s) {
            std::vector<Vec2> p;
            const int n = 3 + static_cast<int>(r.below(20));
            for (int i = 0; i < n; i++) { const double x = r.real() * 200, y = r.real() * 200; p.push_back({ static_cast<float>(x), static_cast<float>(y) }); }
            s.add_path(p);
        };
        Shape a, b, A, B, u, i, d, x, o;
        make(a);
        make(b);
        check(shape_boolean(a, nullptr, 0, 0, A) == kOk && shape_boolean(b, nullptr, 0, 0, B) == kOk, "clean up");
        shape_boolean(A, &B, 0, 1, u);
        shape_boolean(A, &B, 1, 1, i);
        shape_boolean(A, &B, 2, 1, d);
        shape_boolean(A, &B, 3, 1, x);
        const double tol = 0.5;
        check(std::fabs(u.area() + i.area() - A.area() - B.area()) < tol, "areas add up " + std::to_string(k));
        check(std::fabs(d.area() + i.area() - A.area()) < tol, "difference area " + std::to_string(k));
        check(std::fabs(x.area() + i.area() - u.area()) < tol, "xor area " + std::to_string(k));
        for (int refine = 0; refine < 2; refine++)
        {
            const double ta = tri_area(u.triangles(refine != 0));
            check(std::fabs(ta - u.area()) < tol, "triangles cover " + std::to_string(k) + ": " + std::to_string(ta) + " of " + std::to_string(u.area()));
            const std::vector<double>& t = u.triangles(refine != 0);
            for (std::size_t q = 0; q < t.size(); q += 6)
            {
                const double ab = std::hypot(t[q + 2] - t[q], t[q + 3] - t[q + 1]), bc = std::hypot(t[q + 4] - t[q + 2], t[q + 5] - t[q + 3]), ca = std::hypot(t[q + 4] - t[q], t[q + 5] - t[q + 1]);
                const double area = std::fabs((t[q + 2] - t[q]) * (t[q + 5] - t[q + 1]) - (t[q + 3] - t[q + 1]) * (t[q + 4] - t[q]));
                const double longest = std::max(ab, std::max(bc, ca));
                if (area < longest * longest * 0.05) thin[refine]++;
            }
            sum("triangles " + std::to_string(k) + (refine ? "r" : ""), t);
        }
        for (int j = 0; j < 4; j++)
        {
            check(shape_offset(u, 7.5, j, 0, 2, 0.25, o) == kOk && o.area() > u.area(), "offset out");
            keep(o);
            check(shape_offset(u, -3, j, 0, 2, 0, o) == kOk && o.area() < u.area(), "offset in");
            keep(o);
        }
        for (int e = 1; e < 5; e++) { check(shape_offset(b, 6, 2, e, 2, 0.1, o) == kOk && o.area() > 0, "offset line"); keep(o); }
        shape_simplify(u, 3, o);
        keep(o); keep(u); keep(i); keep(d); keep(x);
        int in = 0;
        for (int q = 0; q < 200; q++) { const double px = r.real() * 200, py = r.real() * 200; const bool c = u.contains(px, py); check(c == (A.contains(px, py) || B.contains(px, py)), "contains"); in += c; }
        all.push_back(in);
    }
    sum("shapes", all);
    std::printf("triangles: thin ones %d plain, %d refined\n", thin[0], thin[1]);
    check(thin[1] < thin[0], "refining removes thin triangles");
    Shape c, o;
    c.add_path(std::vector<Vec2>{ { 0, 0 } , { 10, 0 }, { 10, 10 }, { 0, 10 } });
    shape_offset(c, 5, 2, 0, 2, 0.001, o);
    check(std::fabs(o.area() - (100 + 200 + 25 * kPi)) < 0.05, "round offset area " + std::to_string(o.area()));
}

static void test_wfc()
{
    // overlapping: every pattern of the output comes from the sample
    const char* rows[] = { "................", "..aaaa....aaaa..", "..a..a....a..a..", "..a..aaaaaa..a..", "..a..........a..", "..aaaa....aaaa..",
                           ".....a....a.....", ".....aaaaaa.....", "................", "....b...........", "...bbb.....b....", "....b.....bbb...", "...........b....", "................" };
    const int sw = 16, sh = 14;
    std::vector<std::uint32_t> s;
    for (const char* r : rows) for (int x = 0; x < sw; x++) s.push_back(r[x] == '.' ? 0xff202020u : (r[x] == 'a' ? 0xff40c0ffu : 0xff80ff40u));
    static const int syms[4] = { 1, 2, 4, 8 };
    for (int k = 0; k < 12; k++)
    {
        const int n = 2 + k % 2, sym = syms[k % 4];
        const bool wrap = k % 3 != 0;
        Wfc w;
        Wfc::Overlap o;
        o.sample = s.data(); o.sample_width = sw; o.sample_height = sh; o.n = n; o.symmetry = sym;
        check(w.create_overlapping(o, 40, 30, wrap, static_cast<std::uint32_t>(k)) == kOk, "wfc overlapping created");
        w.set_heuristic(k % 5 == 4 ? 1 : 0);
        std::vector<std::uint32_t> out(40 * 30), out2(40 * 30);
        check(w.set_cell(20, 15, 0xff40c0ffu, true) == kOk, "wfc fixed cell");
        check(w.run(10) == WfcStatus::Done, "wfc overlapping done " + std::to_string(k));
        w.read(out.data());
        check(out[15 * 40 + 20] == 0xff40c0ffu, "wfc fixed cell kept");
        std::set<std::vector<std::uint32_t>> known;
        for (int y = 0; y < sh; y++) for (int x = 0; x < sw; x++)
        {
            std::vector<std::uint32_t> p(static_cast<std::size_t>(n * n));
            for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) p[static_cast<std::size_t>(j * n + i)] = s[static_cast<std::size_t>((y + j) % sh * sw + (x + i) % sw)];
            for (int m = 0; m < 8; m++)
            {
                if (sym == 8 || m == 0 || (sym == 2 && m == 1) || (sym == 4 && m % 2 == 0)) known.insert(p);
                std::vector<std::uint32_t> q(p.size());
                // m even -> mirrored; odd -> mirrored back and turned
                for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) q[static_cast<std::size_t>(j * n + i)] = p[static_cast<std::size_t>(j * n + n - 1 - i)];
                if (m & 1) { const auto e = q; for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) q[static_cast<std::size_t>(j * n + i)] = e[static_cast<std::size_t>((n - 1 - i) * n + j)]; }
                p = q;
            }
        }
        bool ok = true;
        for (int y = 0; y < (wrap ? 30 : 31 - n); y++) for (int x = 0; x < (wrap ? 40 : 41 - n); x++)
        {
            std::vector<std::uint32_t> p;
            for (int j = 0; j < n; j++) for (int i = 0; i < n; i++) p.push_back(out[static_cast<std::size_t>((y + j) % 30 * 40 + (x + i) % 40)]);
            ok = ok && known.count(p);
        }
        check(ok, "wfc overlapping: only patterns of the sample " + std::to_string(k));
        sum("wfc overlapping " + std::to_string(k), out);
        // step by step gives the same
        w.reset(static_cast<std::uint32_t>(k));
        if (w.run(1) == WfcStatus::Contradiction) continue;
        w.read(out.data());
        w.reset(static_cast<std::uint32_t>(k));
        while (w.step(3) == WfcStatus::Running) {}
        w.read(out2.data());
        check(out == out2, "wfc: stepping == running");
    }
    // tiled: pipes with corners only (dead ends are common: exercises backtracking)
    int total_back = 0, fails = 0;
    for (int k = 0; k < 30; k++)
    {
        Tileset t;
        t.add("0", "0", "0", "0", 1, 1, false);
        t.add("1", "0", "1", "0", 2, 2, false);
        t.add("1", "1", "0", "0", 2, 4, false);
        if (k % 3 == 1) t.add("1", "1", "1", "0", 0.5, 4, false);
        t.add("ab", "0", "ba", "0", 0.7, 4, true);
        if (k % 3 == 2) t.forbid_tiles(0, 0);
        Wfc w;
        check(w.create_tiled(t, 24, 18, k % 2 == 1, static_cast<std::uint32_t>(k)) == kOk, "wfc tiled created");
        if (k % 2 == 0) check(w.set_border_edge(15, "0") == kOk, "wfc border");
        check(w.set_cell_tile(5, 5, 2, true) == kOk, "wfc cell tile");
        if (w.run(5) != WfcStatus::Done) { fails++; continue; }
        total_back += static_cast<int>(w.backtracks());
        std::vector<std::uint32_t> out(24 * 18);
        w.read(out.data());
        bool ok = true;
        for (int y = 0; y < 18; y++) for (int x = 0; x < 24; x++)
        {
            const int v = static_cast<int>(out[static_cast<std::size_t>(y * 24 + x)]);
            ok = ok && v >= 0 && v < static_cast<int>(t.variants().size());
            if (!ok) break;
            if (x < 23 || k % 2) ok = ok && t.fits(v, static_cast<int>(out[static_cast<std::size_t>(y * 24 + (x + 1) % 24)]), 0);
            if (y < 17 || k % 2) ok = ok && t.fits(v, static_cast<int>(out[static_cast<std::size_t>((y + 1) % 18 * 24 + x)]), 1);
            if (k % 2 == 0 && x == 0) ok = ok && t.variants()[static_cast<std::size_t>(v)].edge[3] == "0";
        }
        check(ok, "wfc tiled: every edge fits " + std::to_string(k));
        check(t.variants()[out[5 * 24 + 5]].tile == 2, "wfc tiled: fixed tile");
        sum("wfc tiled " + std::to_string(k), out);
    }
    std::printf("wfc: %d dead ends taken back, %d runs of 30 without a result\n", total_back, fails);
    check(fails == 0, "wfc tiled: all solved");
    // constraints that cannot hold are refused and change nothing
    {
        Tileset t;
        t.add("0", "0", "0", "0", 1, 1, false);
        t.add("1", "1", "1", "1", 1, 1, false);
        Wfc w;
        w.create_tiled(t, 8, 8, false, 1);
        check(w.set_cell(0, 0, 0, true) == kOk, "first corner");
        check(w.set_cell(7, 7, 1, true) == kContradiction, "impossible corner refused");
        check(w.run(1) == WfcStatus::Done && w.set_cell(1, 1, 0, true) == kWrongState, "then it runs; constraints are closed");
    }
    {
        // a sudoku-like hard case: 3 colours, neighbours must differ, in a wrapping odd ring -> needs search
        Tileset t;
        for (int c = 0; c < 3; c++) t.add("x", "x", "x", "x", 1, 1, false);
        for (int c = 0; c < 3; c++) t.forbid_tiles(c, c);
        int done = 0;
        long long back = 0;
        for (std::uint32_t k = 0; k < 20; k++)
        {
            Wfc w;
            w.create_tiled(t, 15, 15, true, k);
            w.set_heuristic(static_cast<int>(k % 3));
            done += w.run(20) == WfcStatus::Done;
            back += w.backtracks();
        }
        std::printf("wfc: 3 colours on a 15 x 15 ring: %d of 20 solved, %lld taken back\n", done, back);
        check(done >= 18, "wfc 3 colours");
    }
    {
        Wfc w;
        Wfc::Overlap o;
        o.sample = s.data(); o.sample_width = sw; o.sample_height = sh;
        w.create_overlapping(o, 96, 96, false, 1);
        const double t = now();
        const WfcStatus st = w.run(10);
        std::printf("wfc: 96 x 96 from %d patterns: %.1f ms (status %d, %d attempts)\n", w.patterns(), now() - t, static_cast<int>(st), w.attempt() + 1);
        std::vector<std::uint32_t> out(96 * 96);
        w.read_blend(out.data());
        sum("wfc blend", out);
    }
}

static void test_grid()
{
    std::vector<std::uint8_t> g(200 * 150), a(200 * 150);
    std::vector<std::int32_t> far(200 * 150);
    for (int k = 0; k < 20; k++)
    {
        CaveArgs c;
        c.width = 60 + k * 7; c.height = 40 + k * 5; c.seed = static_cast<std::uint32_t>(k); c.fill = 0.40 + 0.006 * k; c.border = 1 + k % 3; c.tunnel = 1 + k % 3;
        const int floor = cave(c, g.data());
        check(floor > 0, "cave has floor");
        auto reach = [&](int w, int h) {
            int s = 0;
            while (s < w * h && !g[static_cast<std::size_t>(s)]) s++;
            if (s == w * h) return 0;
            distances(g.data(), w, h, s % w, s / w, false, far.data());
            int n = 0;
            for (int i = 0; i < w * h; i++) n += far[static_cast<std::size_t>(i)] >= 0;
            return n;
        };
        check(reach(c.width, c.height) == floor, "cave is one piece " + std::to_string(k));
        sum("cave " + std::to_string(k), g.data(), static_cast<std::size_t>(c.width * c.height));
        for (int mode = 0; mode < 3; mode++) { autotile(g.data(), c.width, c.height, 0, mode, true, a.data()); sum("autotile " + std::to_string(k) + " " + std::to_string(mode), a.data(), static_cast<std::size_t>(c.width * c.height)); }
        Shape s;
        shape_from_grid(g.data(), c.width, c.height, 1, 16, s);
        check(std::fabs(s.area() - floor * 256.0) < 1e-6, "cave outline area " + std::to_string(s.area()) + " of " + std::to_string(floor * 256.0));
        check(std::fabs(tri_area(s.triangles(false)) - floor * 256.0) < 1e-3, "cave outline triangles");
        bool in = true;
        for (int y = 0; y < c.height; y++) for (int x = 0; x < c.width; x += 3) in = in && s.contains(x * 16 + 8, y * 16 + 8) == (g[static_cast<std::size_t>(y * c.width + x)] == 1);
        check(in, "cave outline contains its cells");

        const int mw = 21 + 2 * k + k % 2, mh = 15 + 2 * k;
        const int mf = maze(mw, mh, static_cast<std::uint32_t>(k), k % 3 * 0.5, g.data());
        const int cells = ((mw - 1) / 2) * ((mh - 1) / 2);
        check(reach(mw, mh) == mf, "maze is one piece");
        if (k % 3 == 0) check(mf == cells * 2 - 1, "maze without loops");
        else check(mf > cells * 2 - 1, "maze with loops");
        sum("maze " + std::to_string(k), g.data(), static_cast<std::size_t>(mw * mh));

        DungeonArgs d;
        d.width = 80 + k * 4; d.height = 60 + k * 2; d.seed = static_cast<std::uint32_t>(k); d.layout = k % 2; d.rooms = 4 + k; d.corridor = 1 + (k % 5 == 4); d.extra_links = 0.25;
        Dungeon u;
        check(u.create(d) == kOk, "dungeon created");
        check(static_cast<int>(u.rooms().size()) >= 3 && static_cast<int>(u.rooms().size()) <= d.rooms, "dungeon rooms " + std::to_string(u.rooms().size()));
        std::copy(u.grid().begin(), u.grid().end(), g.begin());
        int df = 0, doors = 0;
        for (std::uint8_t v : u.grid()) { df += v != 0; doors += v == kDoor; }
        check(reach(d.width, d.height) == df, "dungeon is one piece " + std::to_string(k));
        check((doors > 0) == (d.corridor == 1), "dungeon doors " + std::to_string(doors));
        bool edge = true;
        for (int x = 0; x < d.width; x++) edge = edge && !g[static_cast<std::size_t>(x)] && !g[static_cast<std::size_t>((d.height - 1) * d.width + x)];
        check(edge, "dungeon has a solid edge");
        check(u.start() >= 0 && u.end() >= 0 && (u.rooms().size() < 2 || u.start() != u.end()), "dungeon start and end");
        sum("dungeon " + std::to_string(k), u.grid());
        if (k == 6 || k == 7)
            for (int y = 0; y < d.height; y += 2) { std::string l; for (int x = 0; x < d.width; x++) l += " .,+"[g[static_cast<std::size_t>(y * d.width + x)]]; std::printf("%s\n", l.c_str()); }
    }
}

int main(int argc, char** argv)
{
    test_math();
    test_noise();
    test_geometry();
    test_shape();
    test_wfc();
    test_grid();
    std::printf("%d checks passed, %d failed\n", g_pass, g_fail);
    if (argc > 2 && std::string(argv[2]) == "write")
    {
        std::ofstream f(argv[1], std::ios::binary);
        for (const auto& s : g_sums) { char b[16]; std::snprintf(b, sizeof(b), "%08x", s.second); f << b << ' ' << s.first << '\n'; }
        std::printf("%d checksums stored\n", static_cast<int>(g_sums.size()));
    }
    else if (argc > 1)
    {
        std::ifstream f(argv[1]);
        std::string hex, name, line;
        std::size_t i = 0, bad = 0;
        while (std::getline(f, line))
        {
            if (!line.empty() && line.back() == '\r') line.pop_back();
            hex = line.substr(0, 8);
            name = line.substr(9);
            char b[16] = "";
            if (i < g_sums.size()) std::snprintf(b, sizeof(b), "%08x", g_sums[i].second);
            if (i >= g_sums.size() || g_sums[i].first != name || hex != b) { if (++bad <= 40) std::printf("DIFFERENT %s: stored %s, here %s\n", name.c_str(), hex.c_str(), b); }
            i++;
        }
        std::printf("checksums: %d compared, %d different\n", static_cast<int>(i), static_cast<int>(bad));
        if (bad || i != g_sums.size()) g_fail++;
    }
    std::printf("%s\n", g_fail ? "RESULT=FAIL" : "RESULT=PASS");
    return g_fail ? 1 : 0;
}
