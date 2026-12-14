// procgen core: generators that fill a grid of bytes (caves, mazes, dungeons) and tools for such grids.
// 0 is always wall, anything else can be walked on. Cells are stored row by row.
#pragma once

#include <cstdint>
#include <vector>

#include "pg_common.h"

namespace procgen
{
    enum Cell : std::uint8_t { kWall = 0, kFloor = 1, kCorridor = 2, kDoor = 3 };

    struct CaveArgs
    {
        int width = 0, height = 0;
        std::uint32_t seed = 0;
        double fill = 0.45;       // share of walls at the start
        int iterations = 5;       // smoothing passes
        int min_floor = 16;       // smaller caves are filled in
        int min_wall = 8;         // smaller pillars are removed
        bool connect = true;      // dig tunnels until every cave can be reached
        int tunnel = 2;           // width of those tunnels
        int border = 1;           // solid cells along the sides
    };
    // Returns how many cells are floor (or an error)
    int cave(const CaveArgs& args, std::uint8_t* grid);

    // A maze of one-cell corridors and walls; odd sizes fit exactly (an even size gets one more wall row or column).
    // braid: the share of dead ends opened into loops, 0..1. Returns how many cells are floor.
    int maze(int width, int height, std::uint32_t seed, double braid, std::uint8_t* grid);

    struct DungeonArgs
    {
        int width = 0, height = 0;
        std::uint32_t seed = 0;
        int layout = 0;           // 0 rooms scattered at random, 1 binary space partition (rooms fill the map evenly)
        int rooms = 12;           // scattered: how many to try for. Partition: at most this many
        int min_size = 5, max_size = 11;
        int spacing = 2;          // walls between rooms, at least 1
        double extra_links = 0.2; // chance of each corridor that is not needed to reach every room (loops)
        int corridor = 1;         // width
        bool doors = true;        // only with one-cell corridors
    };

    class Dungeon
    {
    public:
        struct Room { int x, y, width, height, depth, links; };
        struct Link { int a, b; };

        int create(const DungeonArgs& args);
        int width() const { return width_; }
        int height() const { return height_; }
        const std::vector<std::uint8_t>& grid() const { return grid_; }
        const std::vector<Room>& rooms() const { return rooms_; }
        const std::vector<Link>& links() const { return links_; }
        int start() const { return start_; }  // the two rooms furthest apart (in rooms to cross)
        int end() const { return end_; }

    private:
        void place_scattered(const DungeonArgs& a, Rng& rng);
        void place_partition(const DungeonArgs& a, Rng& rng);
        void connect(const DungeonArgs& a, Rng& rng);
        void dig(int from, int to, int corridor);
        void place_doors();
        int furthest(int from, std::vector<int>& depth) const;

        int width_ = 0, height_ = 0, start_ = -1, end_ = -1;
        std::vector<std::uint8_t> grid_, ring_;  // ring: 1 inside a room, 2 right next to one
        std::vector<Room> rooms_;
        std::vector<Link> links_;
    };

    // Steps from (x, y) to every cell that can be walked on (s32 each), -1 where there is no way. Returns the largest.
    int distances(const std::uint8_t* grid, int width, int height, int x, int y, bool diagonal, void* out);

    // Which neighbours of each cell holding `value` also hold it. mode 0: 4 bits (up 1, right 2, down 4, left 8).
    // mode 1: 8 bits, clockwise from up (1) to up-left (128), a corner only when both sides next to it are set.
    // mode 2: the 47 different values of mode 1 numbered 0..46. Other cells get 255 (mode 1: 0 stays a valid mask,
    // so use mode 1 only together with the grid). outside: what lies beyond the grid counts as `value`.
    int autotile(const std::uint8_t* grid, int width, int height, int value, int mode, bool outside, std::uint8_t* out);
}  // namespace procgen
