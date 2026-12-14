#include "pg_points.h"

#include <algorithm>
#include <cmath>

#include "pg_common.h"

namespace procgen
{
    double poisson_capacity(double width, double height, double radius)
    {
        // Groemer's bound for discs of diameter r with their centres in a convex area
        return std::floor(1.1547005383792517 * width * height / (radius * radius) + (width + height) / radius + 1.0);
    }

    int poisson(const PoissonArgs& a, std::vector<Vec2>& out)
    {
        out.clear();
        if (!(a.width > 0) || !(a.height > 0) || !(a.radius_min > 0) || !(a.radius_max >= a.radius_min) || a.attempts < 1 || a.attempts > 10000)
            return fail(kInvalidArgument, "poisson: width, height, radius and attempts must be above 0 (and the radii in order)");
        const double cell = a.radius_min / 1.4142135623730951;
        const double gwf = std::ceil(a.width / cell), ghf = std::ceil(a.height / cell);
        if (!(gwf * ghf <= 67108864.0)) return fail(kTooLarge, "poisson: the radius %g is too small for an area of %g x %g", a.radius_min, a.width, a.height);
        const std::int64_t gw = static_cast<std::int64_t>(gwf), gh = static_cast<std::int64_t>(ghf);
        const double cw = a.width / gwf, ch = a.height / ghf;  // at most `cell`: one point per grid cell
        std::vector<std::int32_t> grid(static_cast<std::size_t>(gw * gh), -1);
        std::vector<double> radius;
        std::vector<std::uint32_t> active;
        Rng rng(a.seed, 0x706f6973);

        auto radius_at = [&](double x, double y) {
            if (!a.density) return a.radius_min;
            const double t = a.density(x, y);
            return a.radius_min + (a.radius_max - a.radius_min) * (t > 0.0 ? (t < 1.0 ? t : 1.0) : 0.0);
        };
        auto grid_x = [&](double x) { return std::min(gw - 1, std::max<std::int64_t>(0, static_cast<std::int64_t>((x - a.x) / cw))); };
        auto grid_y = [&](double y) { return std::min(gh - 1, std::max<std::int64_t>(0, static_cast<std::int64_t>((y - a.y) / ch))); };
        auto place = [&](double x, double y, double r) {
            grid[static_cast<std::size_t>(grid_y(y) * gw + grid_x(x))] = static_cast<std::int32_t>(out.size());
            active.push_back(static_cast<std::uint32_t>(out.size()));
            out.push_back({ x, y });
            radius.push_back(r);
        };
        // the value as a 32-bit buffer will hold it; false when that is outside the area
        auto inside = [](double& v, double from, double size) {
            v = static_cast<double>(static_cast<float>(v));
            return v >= from && v < from + size;
        };
        auto free_at = [&](double x, double y, double r) {
            const std::int64_t cx = grid_x(x), cy = grid_y(y);
            const std::int64_t rx = std::min<std::int64_t>(static_cast<std::int64_t>(r / cw) + 1, gw), ry = std::min<std::int64_t>(static_cast<std::int64_t>(r / ch) + 1, gh);
            for (std::int64_t j = cy - ry; j <= cy + ry; j++)
                for (std::int64_t i = cx - rx; i <= cx + rx; i++)
                {
                    std::int64_t gx = i, gy = j;
                    if (a.wrap) { gx = ((i % gw) + gw) % gw; gy = ((j % gh) + gh) % gh; }
                    else if (i < 0 || j < 0 || i >= gw || j >= gh) continue;
                    const std::int32_t k = grid[static_cast<std::size_t>(gy * gw + gx)];
                    if (k < 0) continue;
                    double dx = std::fabs(out[static_cast<std::size_t>(k)].x - x), dy = std::fabs(out[static_cast<std::size_t>(k)].y - y);
                    if (a.wrap) { dx = std::min(dx, a.width - dx); dy = std::min(dy, a.height - dy); }
                    const double m = std::min(r, radius[static_cast<std::size_t>(k)]);
                    if (dx * dx + dy * dy < m * m) return false;
                }
            // rounding to 32 bits can put two far apart points in one grid cell: never lose the first
            return grid[static_cast<std::size_t>(cy * gw + cx)] < 0;
        };

        for (int k = 0; k < 64 && out.empty(); k++)
        {
            double x = a.x + rng.real() * a.width;
            double y = a.y + rng.real() * a.height;
            const bool ix = inside(x, a.x, a.width), iy = inside(y, a.y, a.height);
            if (ix && iy) place(x, y, radius_at(x, y));
        }
        while (!active.empty())
        {
            const std::size_t slot = static_cast<std::size_t>(rng.below(active.size()));
            const Vec2 from = out[active[slot]];
            const double r = radius[active[slot]];
            bool found = false;
            for (int k = 0; k < a.attempts && !found; k++)
            {
                // a random place in the ring r..2r: no sine or cosine, only tries in the square around it
                double ux = 0, uy = 0, d = 0;
                for (int t = 0; t < 64; t++)
                {
                    ux = rng.real() * 4.0 - 2.0;
                    uy = rng.real() * 4.0 - 2.0;
                    d = ux * ux + uy * uy;
                    if (d >= 1.0 && d <= 4.0) break;
                }
                if (d < 1.0 || d > 4.0) continue;
                double x = from.x + ux * r, y = from.y + uy * r;
                if (a.wrap)
                {
                    x -= std::floor((x - a.x) / a.width) * a.width;
                    y -= std::floor((y - a.y) / a.height) * a.height;
                }
                const bool ix = inside(x, a.x, a.width), iy = inside(y, a.y, a.height);
                if (!ix || !iy) continue;
                const double rc = radius_at(x, y);
                if (!free_at(x, y, rc)) continue;
                place(x, y, rc);
                found = true;
            }
            if (!found) { active[slot] = active.back(); active.pop_back(); }
        }
        return kOk;
    }
}  // namespace procgen
