#include "pg_wfc.h"

#include <algorithm>
#include <cstring>
#include <map>

namespace procgen
{
    namespace
    {
        constexpr int kDx[4] = { 1, 0, -1, 0 }, kDy[4] = { 0, 1, 0, -1 };  // right, down, left, up
        constexpr int kEdgeOf[4] = { 1, 2, 3, 0 };                         // the edge (up right down left) facing that way
        constexpr int kMaxPatterns = 16384;
        constexpr double kMaxStates = 1.0e8;  // cells * patterns: about 1 GB at the limit

        std::string reversed(const std::string& s) { return std::string(s.rbegin(), s.rend()); }
        std::uint32_t load32(const void* p, std::size_t i)
        {
            std::uint32_t v;
            std::memcpy(&v, static_cast<const unsigned char*>(p) + i * 4, 4);
            return v;
        }
        void store32(void* p, std::size_t i, std::uint32_t v) { std::memcpy(static_cast<unsigned char*>(p) + i * 4, &v, 4); }
    }  // namespace

    // -----------------------------------------------------------------------------------------------------------------
    // Tileset
    // -----------------------------------------------------------------------------------------------------------------
    int Tileset::add(const std::string& up, const std::string& right, const std::string& down, const std::string& left, double weight, int rotations, bool mirror)
    {
        if (!(weight > 0) || weight > 1.0e6) return fail(kInvalidArgument, "tileset_add: the weight must be above 0 and at most 1000000");
        if (rotations != 1 && rotations != 2 && rotations != 4) return fail(kInvalidArgument, "tileset_add: rotations must be 1, 2 or 4");
        for (const std::string* s : { &up, &right, &down, &left })
            if (s->find('\n') != std::string::npos) return fail(kInvalidArgument, "tileset_add: an edge label cannot hold a line break");
        const int total = rotations * (mirror ? 2 : 1);
        if (static_cast<int>(variants_.size()) + total > kMaxPatterns) return fail(kTooLarge, "tileset_add: more than %d variants", kMaxPatterns);
        for (int m = 0; m < (mirror ? 2 : 1); m++)
        {
            Variant v;
            v.tile = tiles_;
            v.rotation = 0;
            v.mirrored = m != 0;
            v.weight = weight / total;
            if (m) { v.edge[0] = reversed(up); v.edge[1] = reversed(left); v.edge[2] = reversed(down); v.edge[3] = reversed(right); }
            else { v.edge[0] = up; v.edge[1] = right; v.edge[2] = down; v.edge[3] = left; }
            for (int r = 0; r < rotations; r++)
            {
                variants_.push_back(v);
                std::rotate(v.edge, v.edge + 3, v.edge + 4);  // a clockwise turn: left becomes up, up becomes right...
                v.rotation++;
            }
        }
        return tiles_++;
    }

    int Tileset::rule(int a, int b, int dir, bool allow)
    {
        const int n = static_cast<int>(variants_.size());
        if (a < 0 || b < 0 || a >= n || b >= n) return fail(kOutOfRange, "tileset rule: variants go from 0 to %d", n - 1);
        if (dir < 0 || dir > 3) return fail(kInvalidArgument, "tileset rule: unknown direction %d", dir);
        rules_.push_back({ a, b, dir, allow, false });
        return kOk;
    }

    int Tileset::forbid_tiles(int a, int b)
    {
        if (a < 0 || b < 0 || a >= tiles_ || b >= tiles_) return fail(kOutOfRange, "tileset_forbid_tiles: tiles go from 0 to %d", tiles_ - 1);
        rules_.push_back({ a, b, 0, false, true });
        return kOk;
    }

    int Tileset::first_variant(int tile) const
    {
        for (std::size_t i = 0; i < variants_.size(); i++) if (variants_[i].tile == tile) return static_cast<int>(i);
        return -1;
    }

    bool Tileset::fits(int a, int b, int dir) const
    {
        const Variant &va = variants_[static_cast<std::size_t>(a)], &vb = variants_[static_cast<std::size_t>(b)];
        const std::string &ea = va.edge[kEdgeOf[dir]], &eb = vb.edge[kEdgeOf[(dir + 2) & 3]];
        bool ok = ea.size() == eb.size() && std::equal(ea.begin(), ea.end(), eb.rbegin());
        for (const Rule& r : rules_)  // later rules win
        {
            if (r.tiles) { if ((va.tile == r.a && vb.tile == r.b) || (va.tile == r.b && vb.tile == r.a)) ok = r.allow; }
            else if ((r.a == a && r.b == b && r.dir == dir) || (r.a == b && r.b == a && r.dir == ((dir + 2) & 3))) ok = r.allow;
        }
        return ok;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Building the model
    // -----------------------------------------------------------------------------------------------------------------
    int Wfc::create_overlapping(const Overlap& o, int width, int height, bool wrap, std::uint32_t seed)
    {
        static const char* kWho = "wfc_create_overlapping";
        const int n = o.n, sw = o.sample_width, sh = o.sample_height;
        if (n < 1 || n > 8) return fail(kInvalidArgument, "%s: the pattern size must be 1 to 8", kWho);
        if (sw < 1 || sh < 1 || sw > 4096 || sh > 4096) return fail(kInvalidArgument, "%s: the sample must be 1 to 4096 cells wide and high", kWho);
        if (!o.wrap_sample && (sw < n || sh < n)) return fail(kInvalidArgument, "%s: the sample is smaller than one pattern", kWho);
        if (o.symmetry != 1 && o.symmetry != 2 && o.symmetry != 4 && o.symmetry != 8) return fail(kInvalidArgument, "%s: symmetry must be 1, 2, 4 or 8", kWho);
        if (o.ground && !(o.wrap_sample && wrap)) return fail(kInvalidArgument, "%s: ground needs wrap_sample and wrap", kWho);
        if (width < n || height < n || width > 65536 || height > 65536) return fail(kInvalidArgument, "%s: the output must be at least as big as one pattern (and at most 65536 wide and high)", kWho);

        tiled_ = false;
        n_ = n;
        const std::size_t nn = static_cast<std::size_t>(n * n);
        // which symmetries: 0 as is, 1 mirrored, then the same for each quarter turn
        static const int kSym[4][8] = { { 0 }, { 0, 1 }, { 0, 2, 4, 6 }, { 0, 1, 2, 3, 4, 5, 6, 7 } };
        const int sym_row = o.symmetry == 1 ? 0 : (o.symmetry == 2 ? 1 : (o.symmetry == 4 ? 2 : 3));

        std::map<std::vector<std::uint32_t>, std::uint32_t> index;
        std::vector<std::int64_t> counts;
        values_.clear();
        std::uint32_t ground = 0;
        std::vector<std::uint32_t> all[8];
        for (std::vector<std::uint32_t>& v : all) v.resize(nn);
        const int xs = o.wrap_sample ? sw : sw - n + 1, ys = o.wrap_sample ? sh : sh - n + 1;
        for (int y = 0; y < ys; y++)
            for (int x = 0; x < xs; x++)
            {
                for (int j = 0; j < n; j++)
                    for (int i = 0; i < n; i++)
                        all[0][static_cast<std::size_t>(j * n + i)] = load32(o.sample, static_cast<std::size_t>((y + j) % sh) * static_cast<std::size_t>(sw) + static_cast<std::size_t>((x + i) % sw));
                // odd: the mirror image of the one before; even: the quarter turn of the previous even one
                for (int s = 1; s < 8 && o.symmetry > 1; s++)
                {
                    const std::vector<std::uint32_t>& from = all[s & 1 ? s - 1 : s - 2];
                    for (int j = 0; j < n; j++)
                        for (int i = 0; i < n; i++)
                            all[s][static_cast<std::size_t>(j * n + i)] = from[static_cast<std::size_t>(s & 1 ? j * n + n - 1 - i : (n - 1 - i) * n + j)];
                }
                for (int k = 0; k < o.symmetry; k++)
                {
                    const std::vector<std::uint32_t>& v = all[kSym[sym_row][k]];
                    const auto it = index.find(v);
                    std::uint32_t id;
                    if (it != index.end()) { id = it->second; counts[id]++; }
                    else
                    {
                        id = static_cast<std::uint32_t>(counts.size());
                        if (id >= static_cast<std::uint32_t>(kMaxPatterns)) return fail(kTooLarge, "%s: the sample has more than %d patterns (use a smaller pattern size, less symmetry or fewer colours)", kWho, kMaxPatterns);
                        index.emplace(v, id);
                        counts.push_back(1);
                        values_.insert(values_.end(), v.begin(), v.end());
                    }
                    if (k == 0 && y == sh - 1) ground = id;
                }
            }
        count_ = static_cast<int>(counts.size());
        weight_.resize(counts.size());
        for (std::size_t i = 0; i < counts.size(); i++) weight_[i] = std::min<std::int64_t>(counts[i], 1 << 14) << 16;

        // pattern b fits at +dir of a when their common part is the same: group patterns by that part
        for (int d = 0; d < 4; d++)
        {
            auto part = [&](std::size_t pattern, int ox, int oy) {
                std::vector<std::uint32_t> r;
                for (int j = 0; j < n; j++)
                    for (int i = 0; i < n; i++)
                        if (i + ox >= 0 && i + ox < n && j + oy >= 0 && j + oy < n) r.push_back(values_[pattern * nn + static_cast<std::size_t>(j * n + i)]);
                return r;
            };
            std::map<std::vector<std::uint32_t>, std::vector<std::uint32_t>> by_part;
            for (std::size_t b = 0; b < counts.size(); b++) by_part[part(b, kDx[d], kDy[d])].push_back(static_cast<std::uint32_t>(b));
            fit_first_[d].assign(1, 0);
            fit_[d].clear();
            for (std::size_t a = 0; a < counts.size(); a++)
            {
                const auto it = by_part.find(part(a, -kDx[d], -kDy[d]));
                if (it != by_part.end()) fit_[d].insert(fit_[d].end(), it->second.begin(), it->second.end());
                fit_first_[d].push_back(static_cast<std::uint32_t>(fit_[d].size()));
                if (fit_[d].size() > 50000000u) return fail(kTooLarge, "%s: too many ways to join the sample's patterns (use a bigger pattern size)", kWho);
            }
        }
        const int r = finish_create(kWho, width, height, wrap, seed);
        if (r < 0 || !o.ground) return r;
        // the pattern of the sample's last row: in the last row of the output, and nowhere else
        for (std::uint32_t c = 0; c < open_.size(); c++)
        {
            const bool last = static_cast<int>(c) / gw_ == gh_ - 1;
            for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
                if ((t == ground) != last && has(c, t)) ban(c, t);
        }
        if (!propagate()) return fail(kContradiction, "%s: the ground of this sample cannot be laid (its last row must be the same all along)", kWho);
        base_ = trail_.size();
        return r;
    }

    int Wfc::create_tiled(const Tileset& set, int width, int height, bool wrap, std::uint32_t seed)
    {
        static const char* kWho = "wfc_create_tiled";
        if (set.variants().empty()) return fail(kInvalidArgument, "%s: the tileset has no tiles", kWho);
        if (width < 1 || height < 1 || width > 65536 || height > 65536) return fail(kInvalidArgument, "%s: the output must be 1 to 65536 cells wide and high", kWho);
        tiled_ = true;
        n_ = 1;
        const std::vector<Tileset::Variant>& v = set.variants();
        count_ = static_cast<int>(v.size());
        values_.resize(v.size());
        weight_.resize(v.size());
        tile_edges_.clear();
        for (std::size_t i = 0; i < v.size(); i++)
        {
            values_[i] = static_cast<std::uint32_t>(i);
            weight_[i] = std::max<std::int64_t>(1, round_i64(v[i].weight * 1024.0));
            std::string all;
            for (int e = 0; e < 4; e++) { all += v[i].edge[e]; all += '\n'; }
            tile_edges_.emplace_back(v[i].tile, all);
        }
        for (int d = 0; d < 4; d++)
        {
            fit_first_[d].assign(1, 0);
            fit_[d].clear();
            for (int a = 0; a < count_; a++)
            {
                for (int b = 0; b < count_; b++) if (set.fits(a, b, d)) fit_[d].push_back(static_cast<std::uint32_t>(b));
                fit_first_[d].push_back(static_cast<std::uint32_t>(fit_[d].size()));
            }
        }
        return finish_create(kWho, width, height, wrap, seed);
    }

    int Wfc::finish_create(const char* who, int width, int height, bool wrap, std::uint32_t seed)
    {
        width_ = width;
        height_ = height;
        wrap_ = wrap;
        // without wrapping, patterns stay inside the output: the last n - 1 rows and columns come from their insides
        gw_ = wrap ? width : width - n_ + 1;
        gh_ = wrap ? height : height - n_ + 1;
        if (static_cast<double>(gw_) * gh_ * count_ > kMaxStates)
            return fail(kTooLarge, "%s: %d x %d cells with %d patterns each need too much memory (cells x patterns must stay under 100 million)", who, gw_, gh_, count_);
        const std::size_t cells = static_cast<std::size_t>(gw_) * static_cast<std::size_t>(gh_), t = static_cast<std::size_t>(count_);

        weight_log_.resize(t);
        sum_weight_ = sum_weight_log_ = 0;
        for (std::size_t i = 0; i < t; i++)
        {
            weight_log_[i] = round_i64(static_cast<double>(weight_[i]) * det_log(static_cast<double>(weight_[i])) * 256.0);
            sum_weight_ += weight_[i];
            sum_weight_log_ += weight_log_[i];
        }
        wave_.assign(cells * t, 1);
        support_.assign(cells * t * 4, 0);
        open_.assign(cells, count_);
        cell_weight_.assign(cells, sum_weight_);
        cell_weight_log_.assign(cells, sum_weight_log_);
        version_.assign(cells, 0);
        is_touched_.assign(cells, 0);
        noise_.assign(cells, 0.0);
        touched_.clear();
        trail_.clear();
        choices_.clear();
        done_ = base_ = 0;
        dead_ = false;
        open_cells_ = count_ > 1 ? static_cast<std::int64_t>(cells) : 0;
        // support[cell][p][d]: how many patterns of the neighbour at d fit next to p
        for (std::size_t p = 0; p < t; p++)
            for (int d = 0; d < 4; d++) support_[p * 4 + static_cast<std::size_t>(d)] = static_cast<std::uint16_t>(fit_first_[d][p + 1] - fit_first_[d][p]);
        for (std::size_t c = 1; c < cells; c++) std::memcpy(&support_[c * t * 4], &support_[0], t * 4 * sizeof(std::uint16_t));
        // patterns nothing fits next to cannot have a neighbour there
        for (std::uint32_t p = 0; p < t; p++)
            for (int d = 0; d < 4; d++)
            {
                if (fit_first_[d][p + 1] != fit_first_[d][p]) continue;
                for (std::uint32_t c = 0; c < cells; c++)
                {
                    std::uint32_t nb;
                    if (neighbour(c, d, nb) && has(c, p)) ban(c, p);
                }
            }
        if (!propagate()) return fail(kContradiction, "%s: these patterns cannot fill the area at all (some fit next to nothing)", who);
        base_ = trail_.size();
        status_ = WfcStatus::Ready;
        seed_ = seed;
        return kOk;
    }

    bool Wfc::neighbour(std::uint32_t cell, int dir, std::uint32_t& out) const
    {
        int x = static_cast<int>(cell % static_cast<std::uint32_t>(gw_)) + kDx[dir], y = static_cast<int>(cell / static_cast<std::uint32_t>(gw_)) + kDy[dir];
        if (x < 0 || y < 0 || x >= gw_ || y >= gh_)
        {
            if (!wrap_) return false;
            x = (x + gw_) % gw_;
            y = (y + gh_) % gh_;
        }
        out = static_cast<std::uint32_t>(y * gw_ + x);
        return true;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Removing patterns, and taking it back
    // -----------------------------------------------------------------------------------------------------------------
    void Wfc::touch(std::uint32_t cell)
    {
        if (is_touched_[cell]) return;
        is_touched_[cell] = 1;
        touched_.push_back(cell);
    }

    void Wfc::ban(std::uint32_t cell, std::uint32_t p)
    {
        wave_[slot(cell, p)] = 0;
        cell_weight_[cell] -= weight_[p];
        cell_weight_log_[cell] -= weight_log_[p];
        const int left = --open_[cell];
        if (left == 1) open_cells_--;
        if (left == 0) dead_ = true;
        trail_.emplace_back(cell, p);
        touch(cell);
    }

    bool Wfc::propagate()
    {
        const std::size_t t = static_cast<std::size_t>(count_);
        // the removal at hand is always spread completely, also after a dead end: undo() relies on it
        while (done_ < trail_.size() && !dead_)
        {
            const std::uint32_t cell = trail_[done_].first, p = trail_[done_].second;
            done_++;
            for (int d = 0; d < 4; d++)
            {
                std::uint32_t nb;
                if (!neighbour(cell, d, nb)) continue;
                const std::size_t back = static_cast<std::size_t>((d + 2) & 3);
                std::uint16_t* s = &support_[static_cast<std::size_t>(nb) * t * 4];
                const std::uint8_t* w = &wave_[static_cast<std::size_t>(nb) * t];
                for (std::uint32_t k = fit_first_[d][p]; k < fit_first_[d][p + 1]; k++)
                {
                    const std::uint32_t q = fit_[d][k];
                    if (--s[q * 4 + back] == 0 && w[q]) ban(nb, q);
                }
            }
        }
        return !dead_;
    }

    void Wfc::undo(std::size_t mark)
    {
        const std::size_t t = static_cast<std::size_t>(count_);
        while (trail_.size() > mark)
        {
            const std::size_t i = trail_.size() - 1;
            const std::uint32_t cell = trail_[i].first, p = trail_[i].second;
            if (i < done_)
                for (int d = 0; d < 4; d++)
                {
                    std::uint32_t nb;
                    if (!neighbour(cell, d, nb)) continue;
                    const std::size_t back = static_cast<std::size_t>((d + 2) & 3);
                    std::uint16_t* s = &support_[static_cast<std::size_t>(nb) * t * 4];
                    for (std::uint32_t k = fit_first_[d][p]; k < fit_first_[d][p + 1]; k++) s[fit_[d][k] * 4 + back]++;
                }
            wave_[slot(cell, p)] = 1;
            cell_weight_[cell] += weight_[p];
            cell_weight_log_[cell] += weight_log_[p];
            if (++open_[cell] == 2) open_cells_++;
            touch(cell);
            trail_.pop_back();
        }
        done_ = std::min(done_, mark);
        dead_ = false;
        scan_ = 0;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Constraints
    // -----------------------------------------------------------------------------------------------------------------
    int Wfc::check_constraint(const char* who, int x, int y) const
    {
        if (status_ != WfcStatus::Ready) return fail(kWrongState, "%s: constraints go before the first step (wfc_reset goes back there)", who);
        if (x < 0 || y < 0 || x >= width_ || y >= height_) return fail(kOutOfRange, "%s: cell %d, %d is outside the %d x %d output", who, x, y, width_, height_);
        return kOk;
    }

    int Wfc::apply_constraint(std::size_t mark)
    {
        if (!propagate())
        {
            undo(mark);
            return fail(kContradiction, "wfc: this constraint leaves no solution, so it was not added");
        }
        base_ = trail_.size();
        return kOk;
    }

    int Wfc::set_cell(int x, int y, std::uint32_t value, bool equal)
    {
        const int r = check_constraint(equal ? "wfc_set_cell" : "wfc_ban_cell", x, y);
        if (r < 0) return r;
        const std::size_t nn = static_cast<std::size_t>(n_ * n_);
        if (std::find(values_.begin(), values_.end(), value) == values_.end())
        {
            if (!equal) return kOk;
            return fail(kNotFound, "wfc_set_cell: the value %u is not in the %s", value, tiled_ ? "tileset" : "sample");
        }
        const std::size_t mark = trail_.size();
        // every pattern place that covers the cell
        for (int j = 0; j < n_; j++)
            for (int i = 0; i < n_; i++)
            {
                int cx = x - i, cy = y - j;
                if (wrap_) { cx = (cx + gw_) % gw_; cy = (cy + gh_) % gh_; }
                else if (cx < 0 || cy < 0 || cx >= gw_ || cy >= gh_) continue;
                const std::uint32_t c = static_cast<std::uint32_t>(cy * gw_ + cx);
                for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
                    if (has(c, t) && (values_[t * nn + static_cast<std::size_t>(j * n_ + i)] == value) != equal) ban(c, t);
            }
        return apply_constraint(mark);
    }

    int Wfc::set_cell_tile(int x, int y, int tile, bool equal)
    {
        const char* who = equal ? "wfc_set_tile" : "wfc_ban_tile";
        if (!tiled_) return fail(kWrongState, "%s: only for a tiled model", who);
        const int r = check_constraint(who, x, y);
        if (r < 0) return r;
        if (tile < 0 || tile > tile_edges_.back().first) return fail(kOutOfRange, "%s: tiles go from 0 to %d", who, tile_edges_.back().first);
        const std::size_t mark = trail_.size();
        const std::uint32_t c = static_cast<std::uint32_t>(y * gw_ + x);
        for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
            if (has(c, t) && (tile_edges_[t].first == tile) != equal) ban(c, t);
        return apply_constraint(mark);
    }

    int Wfc::set_border_edge(int sides, const std::string& label)
    {
        if (!tiled_) return fail(kWrongState, "wfc_set_border: only for a tiled model");
        const int r = check_constraint("wfc_set_border", 0, 0);
        if (r < 0) return r;
        const std::size_t mark = trail_.size();
        for (std::uint32_t c = 0; c < open_.size(); c++)
        {
            const int x = static_cast<int>(c) % gw_, y = static_cast<int>(c) / gw_;
            const bool on[4] = { y == 0, x == gw_ - 1, y == gh_ - 1, x == 0 };  // up, right, down, left
            for (int e = 0; e < 4; e++)
            {
                if (!on[e] || !(sides & (1 << e))) continue;
                for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
                {
                    if (!has(c, t)) continue;
                    const std::string& all = tile_edges_[t].second;
                    std::size_t from = 0;
                    for (int k = 0; k < e; k++) from = all.find('\n', from) + 1;
                    if (all.compare(from, all.find('\n', from) - from, label) != 0) ban(c, t);
                }
            }
        }
        return apply_constraint(mark);
    }

    int Wfc::set_heuristic(int h)
    {
        if (h < 0 || h > 2) return fail(kInvalidArgument, "wfc_set_pick: unknown heuristic %d", h);
        if (status_ != WfcStatus::Ready) return fail(kWrongState, "wfc_set_pick: goes before the first step");
        heuristic_ = static_cast<WfcHeuristic>(h);
        return kOk;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Running
    // -----------------------------------------------------------------------------------------------------------------
    double Wfc::key_of(std::uint32_t cell) const
    {
        if (heuristic_ == WfcHeuristic::FewestOptions) return open_[cell] + noise_[cell] * 0.5;
        const double s = static_cast<double>(cell_weight_[cell]);
        return det_log(s) - static_cast<double>(cell_weight_log_[cell]) / (s * 256.0) + noise_[cell] * 1.0e-6;
    }

    void Wfc::flush_touched()
    {
        auto later = [](const Entry& a, const Entry& b) { return a.key != b.key ? a.key > b.key : a.cell > b.cell; };
        const bool heap = heuristic_ != WfcHeuristic::Scanline;
        for (std::uint32_t c : touched_)
        {
            is_touched_[c] = 0;
            version_[c]++;
            if (!heap || open_[c] < 2) continue;
            heap_.push_back({ key_of(c), c, version_[c] });
            std::push_heap(heap_.begin(), heap_.end(), later);
        }
        touched_.clear();
        if (heap_.size() > open_.size() * 4 + 1024)  // mostly old entries: throw them out
        {
            heap_.erase(std::remove_if(heap_.begin(), heap_.end(), [this](const Entry& e) { return e.version != version_[e.cell]; }), heap_.end());
            std::make_heap(heap_.begin(), heap_.end(), later);
        }
    }

    bool Wfc::choose(std::uint32_t& cell)
    {
        if (heuristic_ == WfcHeuristic::Scanline)
        {
            while (scan_ < open_.size() && open_[scan_] < 2) scan_++;
            cell = scan_;
            return scan_ < open_.size();
        }
        auto later = [](const Entry& a, const Entry& b) { return a.key != b.key ? a.key > b.key : a.cell > b.cell; };
        while (!heap_.empty())
        {
            const Entry e = heap_.front();
            std::pop_heap(heap_.begin(), heap_.end(), later);
            heap_.pop_back();
            if (e.version == version_[e.cell] && open_[e.cell] > 1) { cell = e.cell; return true; }
        }
        return false;
    }

    void Wfc::start_attempt(int attempt)
    {
        undo(base_);
        choices_.clear();
        attempt_ = attempt;
        attempt_backtracks_ = 0;
        rng_ = Rng(seed_, 0x77666300ull + static_cast<std::uint64_t>(attempt));
        for (double& v : noise_) v = rng_.real();
        heap_.clear();
        touched_.clear();
        for (std::uint32_t c = 0; c < open_.size(); c++) { is_touched_[c] = 1; touched_.push_back(c); }
        flush_touched();
        status_ = WfcStatus::Running;
    }

    void Wfc::reset(std::uint32_t seed)
    {
        undo(base_);
        choices_.clear();
        seed_ = seed;
        steps_ = backtracks_ = attempt_backtracks_ = 0;
        attempt_ = 0;
        status_ = WfcStatus::Ready;
    }

    WfcStatus Wfc::step(int count)
    {
        if (status_ == WfcStatus::Ready) start_attempt(0);
        for (int k = 0; k < count && status_ == WfcStatus::Running; k++)
        {
            std::uint32_t cell;
            if (!choose(cell)) { status_ = WfcStatus::Done; break; }
            steps_++;
            // a pattern at random, by weight
            std::int64_t r = static_cast<std::int64_t>(rng_.below(static_cast<std::uint64_t>(cell_weight_[cell])));
            std::uint32_t pick = 0;
            for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
            {
                if (!has(cell, t)) continue;
                pick = t;
                r -= weight_[t];
                if (r < 0) break;
            }
            choices_.push_back({ trail_.size(), cell, pick });
            for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++) if (t != pick && has(cell, t)) ban(cell, t);
            // a dead end: the last choice was wrong, so take it back and rule it out; that may be a dead end as well
            while (!propagate())
            {
                if (choices_.empty() || attempt_backtracks_ >= max_backtracks_) { status_ = WfcStatus::Contradiction; break; }
                const Choice c = choices_.back();
                choices_.pop_back();
                undo(c.mark);
                backtracks_++;
                attempt_backtracks_++;
                ban(c.cell, c.pattern);
            }
            flush_touched();
            if (status_ == WfcStatus::Running && open_cells_ == 0) status_ = WfcStatus::Done;
        }
        return status_;
    }

    WfcStatus Wfc::run(int attempts)
    {
        for (int k = 0; k < attempts; k++)
        {
            if (status_ == WfcStatus::Contradiction) start_attempt(attempt_ + 1);
            while (step(1 << 30) == WfcStatus::Running) {}
            if (status_ == WfcStatus::Done) break;
        }
        return status_;
    }

    // -----------------------------------------------------------------------------------------------------------------
    // Results
    // -----------------------------------------------------------------------------------------------------------------
    void Wfc::read(void* out) const
    {
        const std::size_t nn = static_cast<std::size_t>(n_ * n_);
        std::size_t o = 0;
        for (int y = 0; y < height_; y++)
            for (int x = 0; x < width_; x++)
            {
                const int cx = std::min(x, gw_ - 1), cy = std::min(y, gh_ - 1);
                const std::uint32_t c = static_cast<std::uint32_t>(cy * gw_ + cx);
                const std::size_t at = static_cast<std::size_t>((y - cy) * n_ + x - cx);
                std::uint32_t v = 0xffffffffu;
                if (open_[c] == 1)
                    for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++) if (has(c, t)) { v = values_[t * nn + at]; break; }
                store32(out, o++, v);
            }
    }

    void Wfc::read_options(void* out) const
    {
        std::size_t o = 0;
        for (int y = 0; y < height_; y++)
            for (int x = 0; x < width_; x++)
                store32(out, o++, static_cast<std::uint32_t>(open_[static_cast<std::size_t>(std::min(y, gh_ - 1) * gw_ + std::min(x, gw_ - 1))]));
    }

    void Wfc::read_blend(void* out) const
    {
        const std::size_t nn = static_cast<std::size_t>(n_ * n_);
        std::size_t o = 0;
        for (int y = 0; y < height_; y++)
            for (int x = 0; x < width_; x++)
            {
                const int cx = std::min(x, gw_ - 1), cy = std::min(y, gh_ - 1);
                const std::uint32_t c = static_cast<std::uint32_t>(cy * gw_ + cx), n = static_cast<std::uint32_t>(open_[c]);
                const std::size_t at = static_cast<std::size_t>((y - cy) * n_ + x - cx);
                std::uint32_t sum[4] = { 0, 0, 0, 0 }, v = 0;
                for (std::uint32_t t = 0; t < static_cast<std::uint32_t>(count_); t++)
                {
                    if (!has(c, t)) continue;
                    const std::uint32_t colour = values_[t * nn + at];
                    for (int k = 0; k < 4; k++) sum[k] += (colour >> (8 * k)) & 255u;
                }
                for (int k = 0; k < 4 && n; k++) v |= ((sum[k] + n / 2) / n) << (8 * k);
                store32(out, o++, v);
            }
    }
}  // namespace procgen
