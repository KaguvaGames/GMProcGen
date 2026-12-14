#include "pg_grid.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <queue>
#include <tuple>

#include "pg_delaunay.h"

namespace procgen
{
    namespace
    {
        constexpr int kDx[4] = { 1, 0, -1, 0 }, kDy[4] = { 0, 1, 0, -1 };

        struct Sets  // union-find
        {
            std::vector<int> up;
            explicit Sets(std::size_t n) : up(n) { for (std::size_t i = 0; i < n; i++) up[i] = static_cast<int>(i); }
            int find(int a)
            {
                while (up[static_cast<std::size_t>(a)] != a) a = up[static_cast<std::size_t>(a)] = up[static_cast<std::size_t>(up[static_cast<std::size_t>(a)])];
                return a;
            }
            bool join(int a, int b)
            {
                a = find(a);
                b = find(b);
                if (a == b) return false;
                up[static_cast<std::size_t>(std::max(a, b))] = std::min(a, b);
                return true;
            }
        };

        // Numbers the areas of equal kind (wall or not). Returns the size of each.
        std::vector<int> label(const std::uint8_t* grid, int w, int h, bool floor, std::vector<int>& area)
        {
            const int n = w * h;
            area.assign(static_cast<std::size_t>(n), -1);
            std::vector<int> size, todo;
            for (int s = 0; s < n; s++)
            {
                if (area[static_cast<std::size_t>(s)] >= 0 || (grid[s] != 0) != floor) continue;
                const int id = static_cast<int>(size.size());
                size.push_back(0);
                area[static_cast<std::size_t>(s)] = id;
                todo.assign(1, s);
                while (!todo.empty())
                {
                    const int c = todo.back(), x = c % w, y = c / w;
                    todo.pop_back();
                    size[static_cast<std::size_t>(id)]++;
                    for (int d = 0; d < 4; d++)
                    {
                        const int nx = x + kDx[d], ny = y + kDy[d], m = ny * w + nx;
                        if (nx < 0 || ny < 0 || nx >= w || ny >= h || area[static_cast<std::size_t>(m)] >= 0 || (grid[m] != 0) != floor) continue;
                        area[static_cast<std::size_t>(m)] = id;
                        todo.push_back(m);
                    }
                }
            }
            return size;
        }

        bool bad_size(const char* who, int w, int h, int least)
        {
            if (w >= least && h >= least && w <= 8192 && h <= 8192) return false;
            fail(kInvalidArgument, "%s: width and height must be %d to 8192", who, least);
            return true;
        }
    }  // namespace

    // -----------------------------------------------------------------------------------------------------------------
    // Caves
    // -----------------------------------------------------------------------------------------------------------------
    int cave(const CaveArgs& a, std::uint8_t* grid)
    {
        if (bad_size("cave", a.width, a.height, 3)) return kInvalidArgument;
        if (!(a.fill >= 0.0 && a.fill <= 1.0)) return fail(kInvalidArgument, "cave: fill must be 0 to 1");
        if (a.iterations < 0 || a.iterations > 100) return fail(kInvalidArgument, "cave: iterations must be 0 to 100");
        if (a.border < 0 || a.tunnel < 1 || a.tunnel > 64) return fail(kInvalidArgument, "cave: border must be 0 or more, tunnel 1 to 64");
        const int w = a.width, h = a.height, n = w * h;
        Rng rng(a.seed, 0x63617665);
        auto is_border = [&](int x, int y) { return x < a.border || y < a.border || x >= w - a.border || y >= h - a.border; };
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                const bool wall = rng.real() < a.fill;
                grid[y * w + x] = wall || is_border(x, y) ? kWall : kFloor;
            }
        // a cell becomes what most of its 8 neighbours are (outside counts as wall)
        std::vector<std::uint8_t> next(static_cast<std::size_t>(n));
        for (int k = 0; k < a.iterations; k++)
        {
            for (int y = 0; y < h; y++)
                for (int x = 0; x < w; x++)
                {
                    int walls = 0;
                    for (int j = -1; j <= 1; j++)
                        for (int i = -1; i <= 1; i++)
                        {
                            if (!i && !j) continue;
                            const int nx = x + i, ny = y + j;
                            if (nx < 0 || ny < 0 || nx >= w || ny >= h || grid[ny * w + nx] == kWall) walls++;
                        }
                    std::uint8_t v = grid[y * w + x];
                    if (walls > 4) v = kWall;
                    else if (walls < 4) v = kFloor;
                    next[static_cast<std::size_t>(y * w + x)] = is_border(x, y) ? static_cast<std::uint8_t>(kWall) : v;
                }
            std::memcpy(grid, next.data(), next.size());
        }
        std::vector<int> area;
        if (a.min_wall > 1)
        {
            const std::vector<int> size = label(grid, w, h, false, area);
            for (int c = 0; c < n; c++)
            {
                const int id = area[static_cast<std::size_t>(c)];
                if (id >= 0 && size[static_cast<std::size_t>(id)] < a.min_wall && !is_border(c % w, c / w)) grid[c] = kFloor;
            }
        }
        std::vector<int> size = label(grid, w, h, true, area);
        if (a.min_floor > 1)
        {
            bool any = false;  // keep at least the biggest cave
            for (int s : size) any = any || s >= a.min_floor;
            const int least = any || size.empty() ? a.min_floor : *std::max_element(size.begin(), size.end());
            for (int c = 0; c < n; c++)
            {
                const int id = area[static_cast<std::size_t>(c)];
                if (id >= 0 && size[static_cast<std::size_t>(id)] < least) grid[c] = kWall;
            }
            size = label(grid, w, h, true, area);
        }
        if (a.connect && size.size() > 1)
        {
            // All caves grow into the rock at once; where two meet, the way back to both is a shortest tunnel.
            std::vector<int> from(static_cast<std::size_t>(n), -1), steps(static_cast<std::size_t>(n), 0), todo;
            for (int c = 0; c < n; c++) if (area[static_cast<std::size_t>(c)] >= 0) todo.push_back(c);
            struct Meet { int length, a, b; };
            std::vector<Meet> meets;
            for (std::size_t i = 0; i < todo.size(); i++)
            {
                const int c = todo[i], x = c % w, y = c / w;
                for (int d = 0; d < 4; d++)
                {
                    const int nx = x + kDx[d], ny = y + kDy[d], m = ny * w + nx;
                    if (nx < 0 || ny < 0 || nx >= w || ny >= h || is_border(nx, ny)) continue;
                    if (area[static_cast<std::size_t>(m)] < 0)
                    {
                        area[static_cast<std::size_t>(m)] = area[static_cast<std::size_t>(c)];
                        from[static_cast<std::size_t>(m)] = c;
                        steps[static_cast<std::size_t>(m)] = steps[static_cast<std::size_t>(c)] + 1;
                        todo.push_back(m);
                    }
                    else if (area[static_cast<std::size_t>(m)] != area[static_cast<std::size_t>(c)] && c < m)
                        meets.push_back({ steps[static_cast<std::size_t>(c)] + steps[static_cast<std::size_t>(m)], c, m });
                }
            }
            std::sort(meets.begin(), meets.end(), [](const Meet& p, const Meet& q) { return std::tie(p.length, p.a, p.b) < std::tie(q.length, q.a, q.b); });
            Sets sets(size.size());
            const int lo = -(a.tunnel - 1) / 2, hi = a.tunnel / 2;
            for (const Meet& m : meets)
            {
                if (!sets.join(area[static_cast<std::size_t>(m.a)], area[static_cast<std::size_t>(m.b)])) continue;
                for (int end : { m.a, m.b })
                    for (int c = end; c >= 0; c = from[static_cast<std::size_t>(c)])
                        for (int j = lo; j <= hi; j++)
                            for (int i = lo; i <= hi; i++)
                            {
                                const int x = c % w + i, y = c / w + j;
                                if (x >= 0 && y >= 0 && x < w && y < h && !is_border(x, y)) grid[y * w + x] = kFloor;
                            }
            }
        }
        int floor = 0;
        for (int c = 0; c < n; c++) floor += grid[c] != kWall;
        return floor;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Mazes
    // -----------------------------------------------------------------------------------------------------------------
    int maze(int w, int h, std::uint32_t seed, double braid, std::uint8_t* grid)
    {
        if (bad_size("maze", w, h, 3)) return kInvalidArgument;
        std::memset(grid, kWall, static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
        const int cw = (w - 1) / 2, ch = (h - 1) / 2;
        Rng rng(seed, 0x6d617a65);
        auto at = [&](int cx, int cy) -> std::uint8_t& { return grid[(cy * 2 + 1) * w + cx * 2 + 1]; };
        // a random walk that steps back when stuck
        std::vector<int> path(1, 0);
        at(0, 0) = kFloor;
        while (!path.empty())
        {
            const int cx = path.back() % cw, cy = path.back() / cw;
            int open[4], n = 0;
            for (int d = 0; d < 4; d++)
            {
                const int nx = cx + kDx[d], ny = cy + kDy[d];
                if (nx >= 0 && ny >= 0 && nx < cw && ny < ch && at(nx, ny) == kWall) open[n++] = d;
            }
            if (!n) { path.pop_back(); continue; }
            const int d = open[rng.below(static_cast<std::uint64_t>(n))], nx = cx + kDx[d], ny = cy + kDy[d];
            grid[(cy * 2 + 1 + kDy[d]) * w + cx * 2 + 1 + kDx[d]] = kFloor;
            at(nx, ny) = kFloor;
            path.push_back(ny * cw + nx);
        }
        if (braid > 0)
            for (int cy = 0; cy < ch; cy++)
                for (int cx = 0; cx < cw; cx++)
                {
                    int shut[4], n = 0, ways = 0;
                    for (int d = 0; d < 4; d++)
                    {
                        const int nx = cx + kDx[d], ny = cy + kDy[d];
                        if (grid[(cy * 2 + 1 + kDy[d]) * w + cx * 2 + 1 + kDx[d]] != kWall) ways++;
                        else if (nx >= 0 && ny >= 0 && nx < cw && ny < ch) shut[n++] = d;
                    }
                    if (ways != 1 || !n || !rng.chance(braid)) continue;
                    const int d = shut[rng.below(static_cast<std::uint64_t>(n))];
                    grid[(cy * 2 + 1 + kDy[d]) * w + cx * 2 + 1 + kDx[d]] = kFloor;
                }
        int floor = 0;
        for (int c = 0; c < w * h; c++) floor += grid[c] != kWall;
        return floor;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Dungeons
    // -----------------------------------------------------------------------------------------------------------------
    int Dungeon::create(const DungeonArgs& a)
    {
        if (bad_size("dungeon_create", a.width, a.height, 5)) return kInvalidArgument;
        if (a.width > 2048 || a.height > 2048) return fail(kTooLarge, "dungeon_create: at most 2048 x 2048 cells");
        if (a.layout < 0 || a.layout > 1) return fail(kInvalidArgument, "dungeon_create: unknown layout %d", a.layout);
        if (a.rooms < 1 || a.rooms > 4096) return fail(kInvalidArgument, "dungeon_create: rooms must be 1 to 4096");
        if (a.min_size < 2 || a.max_size < a.min_size) return fail(kInvalidArgument, "dungeon_create: room sizes must be 2 or more, the smallest first");
        if (a.min_size > a.width - 2 || a.min_size > a.height - 2) return fail(kInvalidArgument, "dungeon_create: the smallest room does not fit in %d x %d cells", a.width, a.height);
        if (a.spacing < 1 || a.corridor < 1 || a.corridor > 8) return fail(kInvalidArgument, "dungeon_create: spacing must be 1 or more, corridors 1 to 8 cells wide");
        width_ = a.width;
        height_ = a.height;
        rooms_.clear();
        links_.clear();
        grid_.assign(static_cast<std::size_t>(width_) * static_cast<std::size_t>(height_), kWall);
        ring_.assign(grid_.size(), 0);
        Rng rng(a.seed, 0x64756e67);
        if (a.layout == 0) place_scattered(a, rng);
        else place_partition(a, rng);
        for (const Room& r : rooms_)
            for (int y = r.y - 1; y <= r.y + r.height; y++)
                for (int x = r.x - 1; x <= r.x + r.width; x++)
                {
                    const bool in = x >= r.x && y >= r.y && x < r.x + r.width && y < r.y + r.height;
                    const std::size_t c = static_cast<std::size_t>(y) * static_cast<std::size_t>(width_) + static_cast<std::size_t>(x);
                    if (in) { grid_[c] = kFloor; ring_[c] = 1; }
                    else if (!ring_[c]) ring_[c] = 2;
                }
        connect(a, rng);
        for (const Link& l : links_)
        {
            rooms_[static_cast<std::size_t>(l.a)].links++;
            rooms_[static_cast<std::size_t>(l.b)].links++;
            dig(l.a, l.b, a.corridor);
        }
        if (a.doors && a.corridor == 1) place_doors();
        std::vector<int> depth;
        start_ = furthest(furthest(0, depth), depth);
        end_ = furthest(start_, depth);
        for (std::size_t i = 0; i < rooms_.size(); i++) rooms_[i].depth = depth[i];
        return kOk;
    }

    void Dungeon::place_scattered(const DungeonArgs& a, Rng& rng)
    {
        const int mw = std::min(a.max_size, width_ - 2), mh = std::min(a.max_size, height_ - 2);
        for (int k = 0; k < a.rooms * 40 && static_cast<int>(rooms_.size()) < a.rooms; k++)
        {
            Room r{};
            r.width = static_cast<int>(rng.range(a.min_size, mw));
            r.height = static_cast<int>(rng.range(a.min_size, mh));
            r.x = static_cast<int>(rng.range(1, width_ - 1 - r.width));
            r.y = static_cast<int>(rng.range(1, height_ - 1 - r.height));
            bool ok = true;
            for (const Room& o : rooms_)
                if (r.x < o.x + o.width + a.spacing && o.x < r.x + r.width + a.spacing && r.y < o.y + o.height + a.spacing && o.y < r.y + r.height + a.spacing) { ok = false; break; }
            if (ok) rooms_.push_back(r);
        }
    }

    void Dungeon::place_partition(const DungeonArgs& a, Rng& rng)
    {
        // cut the biggest piece in two, again and again; a piece holds one room and the spacing after it
        struct Piece { int x, y, width, height; };
        const int least = a.min_size + a.spacing;
        std::vector<Piece> done, open(1, { 1, 1, width_ - 2 + a.spacing, height_ - 2 + a.spacing });
        while (!open.empty() && static_cast<int>(done.size() + open.size()) < a.rooms)
        {
            std::size_t big = 0;
            for (std::size_t i = 1; i < open.size(); i++)
                if (open[i].width * open[i].height > open[big].width * open[big].height) big = i;
            Piece p = open[big];
            const bool can_x = p.width >= least * 2, can_y = p.height >= least * 2;
            if (!can_x && !can_y) { done.push_back(p); open.erase(open.begin() + static_cast<std::ptrdiff_t>(big)); continue; }
            bool cut_x = can_x;
            if (can_x && can_y) cut_x = p.width * 4 > p.height * 5 ? true : (p.height * 4 > p.width * 5 ? false : rng.chance(0.5));
            const int size = cut_x ? p.width : p.height;
            // not too close to the sides: 35% to 65%
            const int lo = std::max(least, size * 35 / 100), hi = std::min(size - least, size * 65 / 100);
            const int cut = static_cast<int>(rng.range(lo, std::max(lo, hi)));
            Piece q = p;
            if (cut_x) { q.x += cut; q.width -= cut; p.width = cut; }
            else { q.y += cut; q.height -= cut; p.height = cut; }
            open[big] = p;
            open.push_back(q);
        }
        done.insert(done.end(), open.begin(), open.end());
        std::sort(done.begin(), done.end(), [](const Piece& p, const Piece& q) { return std::tie(p.y, p.x) < std::tie(q.y, q.x); });
        for (const Piece& p : done)
        {
            Room r{};
            const int fw = p.width - a.spacing, fh = p.height - a.spacing;
            r.width = static_cast<int>(rng.range(std::max(a.min_size, std::min(a.max_size, fw) * 3 / 5), std::min(a.max_size, fw)));
            r.height = static_cast<int>(rng.range(std::max(a.min_size, std::min(a.max_size, fh) * 3 / 5), std::min(a.max_size, fh)));
            r.x = p.x + static_cast<int>(rng.range(0, fw - r.width));
            r.y = p.y + static_cast<int>(rng.range(0, fh - r.height));
            rooms_.push_back(r);
        }
    }

    // Corridors between neighbouring rooms (Delaunay): the shortest set that reaches every room, plus some extra ones
    void Dungeon::connect(const DungeonArgs& a, Rng& rng)
    {
        std::vector<Vec2> middle;
        for (const Room& r : rooms_) middle.push_back({ r.x * 2.0 + r.width, r.y * 2.0 + r.height });
        const std::vector<std::uint32_t> edges = Delaunay(middle).edges();
        struct Way { double length; int a, b; };
        std::vector<Way> ways;
        for (std::size_t i = 0; i + 1 < edges.size(); i += 2)
        {
            const Vec2 p = middle[edges[i]], q = middle[edges[i + 1]];
            ways.push_back({ (p.x - q.x) * (p.x - q.x) + (p.y - q.y) * (p.y - q.y), static_cast<int>(edges[i]), static_cast<int>(edges[i + 1]) });
        }
        std::sort(ways.begin(), ways.end(), [](const Way& p, const Way& q) { return std::tie(p.length, p.a, p.b) < std::tie(q.length, q.a, q.b); });
        Sets sets(rooms_.size());
        std::vector<Way> rest;
        double longest = 0;
        for (const Way& w : ways)
        {
            if (sets.join(w.a, w.b)) { links_.push_back({ w.a, w.b }); longest = std::max(longest, w.length); }
            else rest.push_back(w);
        }
        for (const Way& w : rest)
            if (rng.chance(a.extra_links) && w.length <= longest * 4) links_.push_back({ w.a, w.b });
    }

    // The cheapest way between two rooms: it likes existing corridors and straight lines, and keeps off room walls
    void Dungeon::dig(int from, int to, int corridor)
    {
        const Room &a = rooms_[static_cast<std::size_t>(from)], &b = rooms_[static_cast<std::size_t>(to)];
        const int w = width_, start = (a.y + a.height / 2) * w + a.x + a.width / 2, goal = (b.y + b.height / 2) * w + b.x + b.width / 2;
        const std::size_t states = grid_.size() * 4;
        std::vector<int> cost(states, -1), back(states, -1);
        struct Node { int total, cost, state; };
        auto later = [](const Node& p, const Node& q) { return std::tie(p.total, p.state) > std::tie(q.total, q.state); };
        std::priority_queue<Node, std::vector<Node>, decltype(later)> todo(later);
        auto guess = [&](int c) { return 4 * (std::abs(c % w - goal % w) + std::abs(c / w - goal / w)); };
        for (int d = 0; d < 4; d++) { cost[static_cast<std::size_t>(start * 4 + d)] = 0; todo.push({ guess(start), 0, start * 4 + d }); }
        int found = -1;
        while (!todo.empty())
        {
            const Node n = todo.top();
            todo.pop();
            if (cost[static_cast<std::size_t>(n.state)] != n.cost) continue;
            const int c = n.state / 4, dir = n.state % 4;
            if (c == goal) { found = n.state; break; }
            for (int d = 0; d < 4; d++)
            {
                if (d == ((dir + 2) & 3)) continue;
                const int x = c % w + kDx[d], y = c / w + kDy[d];
                if (x < 1 || y < 1 || x >= w - 1 || y >= height_ - 1) continue;
                const std::size_t m = static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x);
                int step = grid_[m] == kCorridor ? 4 : (ring_[m] == 1 ? 8 : (ring_[m] == 2 ? 40 : 10));
                if (d != dir) step += 14;
                const std::size_t s = m * 4 + static_cast<std::size_t>(d);
                const int total = n.cost + step;
                if (cost[s] >= 0 && cost[s] <= total) continue;
                cost[s] = total;
                back[s] = n.state;
                todo.push({ total + guess(static_cast<int>(m)), total, static_cast<int>(s) });
            }
        }
        for (int s = found; s >= 0; s = back[static_cast<std::size_t>(s)])
        {
            const int cx = (s / 4) % w, cy = (s / 4) / w;
            for (int j = 0; j < corridor; j++)
                for (int i = 0; i < corridor; i++)
                {
                    const int x = cx + i - (corridor - 1) / 2, y = cy + j - (corridor - 1) / 2;
                    if (x < 1 || y < 1 || x >= w - 1 || y >= height_ - 1) continue;
                    std::uint8_t& c = grid_[static_cast<std::size_t>(y) * static_cast<std::size_t>(w) + static_cast<std::size_t>(x)];
                    if (c == kWall) c = kCorridor;
                }
        }
    }

    void Dungeon::place_doors()
    {
        auto wall = [&](int c) { return grid_[static_cast<std::size_t>(c)] == kWall; };
        for (int y = 1; y < height_ - 1; y++)
            for (int x = 1; x < width_ - 1; x++)
            {
                const int c = y * width_ + x;
                if (grid_[static_cast<std::size_t>(c)] != kCorridor || ring_[static_cast<std::size_t>(c)] != 2) continue;
                const bool across = wall(c - width_) && wall(c + width_), down = wall(c - 1) && wall(c + 1);
                const bool room_x = ring_[static_cast<std::size_t>(c - 1)] == 1 || ring_[static_cast<std::size_t>(c + 1)] == 1;
                const bool room_y = ring_[static_cast<std::size_t>(c - width_)] == 1 || ring_[static_cast<std::size_t>(c + width_)] == 1;
                if ((across && room_x) || (down && room_y)) grid_[static_cast<std::size_t>(c)] = kDoor;
            }
    }

    int Dungeon::furthest(int from, std::vector<int>& depth) const
    {
        depth.assign(rooms_.size(), -1);
        std::vector<int> todo(1, from);
        depth[static_cast<std::size_t>(from)] = 0;
        int best = from;
        for (std::size_t i = 0; i < todo.size(); i++)
        {
            const int r = todo[i];
            if (depth[static_cast<std::size_t>(r)] > depth[static_cast<std::size_t>(best)]) best = r;
            for (const Link& l : links_)
            {
                const int o = l.a == r ? l.b : (l.b == r ? l.a : -1);
                if (o < 0 || depth[static_cast<std::size_t>(o)] >= 0) continue;
                depth[static_cast<std::size_t>(o)] = depth[static_cast<std::size_t>(r)] + 1;
                todo.push_back(o);
            }
        }
        return best;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Tools
    // -----------------------------------------------------------------------------------------------------------------
    int distances(const std::uint8_t* grid, int w, int h, int x, int y, bool diagonal, void* out)
    {
        if (x < 0 || y < 0 || x >= w || y >= h) return fail(kOutOfRange, "grid_distances: cell %d, %d is outside the %d x %d grid", x, y, w, h);
        std::vector<std::int32_t> far(static_cast<std::size_t>(w) * static_cast<std::size_t>(h), -1);
        int most = 0;
        if (grid[y * w + x])
        {
            std::vector<int> todo(1, y * w + x);
            far[static_cast<std::size_t>(todo[0])] = 0;
            static const int kAllX[8] = { 1, 0, -1, 0, 1, -1, -1, 1 }, kAllY[8] = { 0, 1, 0, -1, 1, 1, -1, -1 };
            for (std::size_t i = 0; i < todo.size(); i++)
            {
                const int c = todo[i], cx = c % w, cy = c / w;
                most = far[static_cast<std::size_t>(c)];
                for (int d = 0; d < (diagonal ? 8 : 4); d++)
                {
                    const int nx = cx + kAllX[d], ny = cy + kAllY[d];
                    if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
                    const int m = ny * w + nx;
                    if (!grid[m] || far[static_cast<std::size_t>(m)] >= 0) continue;
                    if (d >= 4 && (!grid[cy * w + nx] || !grid[ny * w + cx])) continue;  // not through a corner
                    far[static_cast<std::size_t>(m)] = most + 1;
                    todo.push_back(m);
                }
            }
        }
        std::memcpy(out, far.data(), far.size() * 4);
        return most;
    }

    int autotile(const std::uint8_t* grid, int w, int h, int value, int mode, bool outside, std::uint8_t* out)
    {
        if (mode < 0 || mode > 2) return fail(kInvalidArgument, "grid_autotile: unknown mode %d", mode);
        std::uint8_t number[256];
        std::memset(number, 255, sizeof(number));
        int count = 0;
        for (int m = 0; m < 256; m++)  // the masks whose corners have both sides
        {
            bool ok = true;
            for (int k = 1; k < 8; k += 2)
                if ((m >> k) & 1) ok = ok && ((m >> (k - 1)) & 1) && ((m >> ((k + 1) & 7)) & 1);
            if (ok) number[m] = static_cast<std::uint8_t>(count++);
        }
        static const int kAllX[8] = { 0, 1, 1, 1, 0, -1, -1, -1 }, kAllY[8] = { -1, -1, 0, 1, 1, 1, 0, -1 };
        int cells = 0;
        std::vector<std::uint8_t> result(static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++)
            {
                const std::size_t c = static_cast<std::size_t>(y * w + x);
                if (grid[c] != value) { result[c] = mode == 1 ? 0 : 255; continue; }
                cells++;
                bool on[8];
                for (int k = 0; k < 8; k++)
                {
                    const int nx = x + kAllX[k], ny = y + kAllY[k];
                    on[k] = nx < 0 || ny < 0 || nx >= w || ny >= h ? outside : grid[ny * w + nx] == value;
                }
                int m = 0;
                if (mode == 0) m = (on[0] ? 1 : 0) | (on[2] ? 2 : 0) | (on[4] ? 4 : 0) | (on[6] ? 8 : 0);
                else
                    for (int k = 0; k < 8; k++)
                        if (on[k] && (!(k & 1) || (on[k - 1] && on[(k + 1) & 7]))) m |= 1 << k;
                result[c] = mode == 2 ? number[m] : static_cast<std::uint8_t>(m);
            }
        std::memcpy(out, result.data(), result.size());
        return cells;
    }
}  // namespace procgen
