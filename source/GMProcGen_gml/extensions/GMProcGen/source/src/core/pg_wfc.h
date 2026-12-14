// procgen core: wave function collapse (Maxim Gumin's algorithm, written from scratch) with backtracking.
// Every cell starts able to hold any pattern. Each step fixes the most certain open cell at random (by weight) and
// removes everything that no longer fits around it. A dead end undoes the last choice and tries another.
// All counts and weights are integers, so a removal can be undone exactly and every platform takes the same steps.
#pragma once

#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "pg_common.h"

namespace procgen
{
    enum class WfcStatus { Ready = 0, Running = 1, Done = 2, Contradiction = 3 };
    enum class WfcHeuristic { Entropy = 0, FewestOptions = 1, Scanline = 2 };

    // Tiles with labelled edges. Two tiles fit side by side when the labels of the touching edges are the same read
    // from both sides. Labels go clockwise around the tile (up: left to right, right: top to bottom, down: right to
    // left, left: bottom to top), so "ab" touches "ba"; a one-letter label always fits itself.
    class Tileset
    {
    public:
        struct Variant
        {
            int tile, rotation;  // clockwise quarter turns, after mirroring
            bool mirrored;
            double weight;
            std::string edge[4];  // up, right, down, left
        };

        // rotations: 1, 2 or 4 (how many quarter turns give a different tile). Returns the tile's index.
        int add(const std::string& up, const std::string& right, const std::string& down, const std::string& left, double weight, int rotations, bool mirror);
        // The variant b may (or may not) be next to a in direction `dir` (0 right, 1 down, 2 left, 3 up), whatever their edges say
        int rule(int a, int b, int dir, bool allow);
        // No variant of tile b touches a variant of tile a
        int forbid_tiles(int a, int b);

        const std::vector<Variant>& variants() const { return variants_; }
        int tiles() const { return tiles_; }
        int first_variant(int tile) const;
        // Whether b fits next to a in direction dir
        bool fits(int a, int b, int dir) const;

    private:
        struct Rule { int a, b, dir; bool allow, tiles; };
        std::vector<Variant> variants_;
        std::vector<Rule> rules_;
        int tiles_ = 0;
    };

    class Wfc
    {
    public:
        // Learns every n x n pattern of the sample (32-bit values: colours, tile numbers...) and how they overlap.
        // symmetry: 1 (as drawn), 2 (+ mirrored), 4 (+ turned 90 degrees), 8 (all).
        struct Overlap
        {
            const void* sample = nullptr;
            int sample_width = 0, sample_height = 0, n = 3, symmetry = 8;
            bool wrap_sample = true, ground = false;
        };
        int create_overlapping(const Overlap& o, int width, int height, bool wrap, std::uint32_t seed);
        int create_tiled(const Tileset& set, int width, int height, bool wrap, std::uint32_t seed);

        // Constraints, before the first step. A constraint that leaves no solution is refused (kContradiction).
        int set_cell(int x, int y, std::uint32_t value, bool equal);  // holds `value` / never holds it
        int set_cell_tile(int x, int y, int tile, bool equal);        // tiled: any variant of the tile
        int set_border_edge(int sides, const std::string& label);     // tiled: outward edges on these sides (1 up, 2 right, 4 down, 8 left)

        int set_heuristic(int h);
        void set_backtracks(int n) { max_backtracks_ = n; }

        WfcStatus step(int count);       // up to `count` choices
        WfcStatus run(int attempts);     // until done; after a contradiction starts again with the next random stream
        void reset(std::uint32_t seed);  // back to the constraints

        WfcStatus status() const { return status_; }
        int width() const { return width_; }
        int height() const { return height_; }
        int patterns() const { return count_; }
        std::int64_t cells() const { return static_cast<std::int64_t>(open_.size()); }
        std::int64_t open_cells() const { return open_cells_; }
        std::int64_t steps() const { return steps_; }
        std::int64_t backtracks() const { return backtracks_; }
        int attempt() const { return attempt_; }
        std::uint32_t seed() const { return seed_; }
        bool tiled() const { return tiled_; }

        // width * height 32-bit values each, row by row
        void read(void* out) const;          // the value of every decided cell (tiled: the variant), 0xffffffff while open
        void read_options(void* out) const;  // how many patterns each cell can still hold
        void read_blend(void* out) const;    // the average colour of what each cell can still hold (values are colours)

    private:
        struct Entry { double key; std::uint32_t cell, version; };
        struct Choice { std::size_t mark; std::uint32_t cell, pattern; };

        int finish_create(const char* who, int width, int height, bool wrap, std::uint32_t seed);
        bool neighbour(std::uint32_t cell, int dir, std::uint32_t& out) const;
        void ban(std::uint32_t cell, std::uint32_t pattern);
        bool propagate();
        void undo(std::size_t mark);
        int apply_constraint(std::size_t mark);
        int check_constraint(const char* who, int x, int y) const;
        bool choose(std::uint32_t& cell);
        void touch(std::uint32_t cell);
        void flush_touched();
        double key_of(std::uint32_t cell) const;
        void start_attempt(int attempt);
        std::size_t slot(std::uint32_t cell, std::uint32_t p) const { return static_cast<std::size_t>(cell) * static_cast<std::size_t>(count_) + p; }
        bool has(std::uint32_t cell, std::uint32_t p) const { return wave_[slot(cell, p)] != 0; }

        // the model
        bool tiled_ = false, wrap_ = false;
        int n_ = 1, width_ = 0, height_ = 0, gw_ = 0, gh_ = 0, count_ = 0;  // gw x gh: the grid of patterns
        std::vector<std::uint32_t> values_;  // overlapping: n * n values per pattern
        std::vector<std::int64_t> weight_, weight_log_;
        std::vector<std::uint32_t> fit_first_[4], fit_[4];     // patterns that fit next to each pattern, per direction
        std::vector<std::pair<int, std::string>> tile_edges_;  // tiled: tile and the 4 edge labels of every variant
        std::int64_t sum_weight_ = 0, sum_weight_log_ = 0;

        // the wave
        std::vector<std::uint8_t> wave_;
        std::vector<std::uint16_t> support_;  // [cell][pattern][direction]
        std::vector<std::int32_t> open_;      // patterns left in each cell
        std::vector<std::int64_t> cell_weight_, cell_weight_log_;
        std::vector<std::pair<std::uint32_t, std::uint32_t>> trail_;  // every removal, in order
        std::size_t done_ = 0, base_ = 0;                             // trail entries already spread; those of the constraints
        std::vector<Choice> choices_;
        std::int64_t open_cells_ = 0, steps_ = 0, backtracks_ = 0, attempt_backtracks_ = 0;
        bool dead_ = false;

        // picking the next cell
        std::vector<double> noise_;
        std::vector<std::uint32_t> version_, touched_;
        std::vector<std::uint8_t> is_touched_;
        std::vector<Entry> heap_;
        std::uint32_t scan_ = 0;

        WfcHeuristic heuristic_ = WfcHeuristic::Entropy;
        WfcStatus status_ = WfcStatus::Ready;
        int max_backtracks_ = 1000, attempt_ = 0;
        std::uint32_t seed_ = 0;
        Rng rng_;
    };
}  // namespace procgen
