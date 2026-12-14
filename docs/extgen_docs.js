/**
 * @function_partial procgen_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial procgen_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial procgen_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_handle_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_is_valid
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial procgen_destroy_all
 * @function_end
 */

/**
 * @function_partial procgen_checksum
 * @param {Buffer} data
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_seed_from_string
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_hash
 * @param {Real} seed
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_format_size
 * @param {Real} format
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_create
 * @param {Real} seed
 * @param {Real} stream
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_destroy
 * @param {Real} rng
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_real
 * @param {Real} rng
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_range
 * @param {Real} rng
 * @param {Real} low
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_irange
 * @param {Real} rng
 * @param {Real} low
 * @param {Real} high
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_rng_get_state
 * @param {Real} rng
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial procgen_rng_set_state
 * @param {Real} rng
 * @param {String} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_create
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_destroy
 * @param {Real} noise
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_seed
 * @param {Real} noise
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_type
 * @param {Real} noise
 * @param {Enum.ProcGenNoise} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_frequency
 * @param {Real} noise
 * @param {Real} frequency
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_rotation
 * @param {Real} noise
 * @param {Enum.ProcGenRotation} rotation
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_fractal
 * @param {Real} noise
 * @param {Enum.ProcGenFractal} type
 * @param {Real} octaves
 * @param {Real} lacunarity
 * @param {Real} gain
 * @param {Real} weighted_strength
 * @param {Real} ping_pong
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_cellular
 * @param {Real} noise
 * @param {Enum.ProcGenCellDistance} distance
 * @param {Enum.ProcGenCellReturn} result
 * @param {Real} jitter
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_warp
 * @param {Real} noise
 * @param {Enum.ProcGenWarp} type
 * @param {Real} amplitude
 * @param {Real} frequency
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_set_warp_fractal
 * @param {Real} noise
 * @param {Enum.ProcGenWarpFractal} type
 * @param {Real} octaves
 * @param {Real} lacunarity
 * @param {Real} gain
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_get2
 * @param {Real} noise
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_get3
 * @param {Real} noise
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_warp2
 * @param {Real} noise
 * @param {Real} x
 * @param {Real} y
 * @returns {Struct.ProcGenPoint}
 * @function_end
 */

/**
 * @function_partial procgen_noise_warp3
 * @param {Real} noise
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Struct.ProcGenPoint}
 * @function_end
 */

/**
 * @function_partial procgen_noise_fill2
 * @param {Real} noise
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Enum.ProcGenFormat} format
 * @param {Real} x
 * @param {Real} y
 * @param {Real} step_x
 * @param {Real} step_y
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_noise_fill3
 * @param {Real} noise
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Enum.ProcGenFormat} format
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} step_x
 * @param {Real} step_y
 * @param {Real} step_z
 * @param {Real} width
 * @param {Real} height
 * @param {Real} depth
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_colour_ramp
 * @param {Buffer} values
 * @param {Real} values_offset
 * @param {Real} count
 * @param {Buffer} stops
 * @param {Real} stops_offset
 * @param {Real} stop_count
 * @param {Bool} smooth
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_create_overlapping
 * @param {Buffer} sample
 * @param {Real} sample_offset
 * @param {Real} sample_width
 * @param {Real} sample_height
 * @param {Real} width
 * @param {Real} height
 * @param {Real} seed
 * @param {Struct.ProcGenWfcOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_destroy
 * @param {Real} tileset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_add
 * @param {Real} tileset
 * @param {String} up
 * @param {String} right
 * @param {String} down
 * @param {String} left
 * @param {Real} weight
 * @param {Real} rotations
 * @param {Bool} mirror
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_allow
 * @param {Real} tileset
 * @param {Real} a
 * @param {Real} b
 * @param {Real} direction
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_forbid
 * @param {Real} tileset
 * @param {Real} a
 * @param {Real} b
 * @param {Real} direction
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_forbid_tiles
 * @param {Real} tileset
 * @param {Real} a
 * @param {Real} b
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_variant_count
 * @param {Real} tileset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_variant
 * @param {Real} tileset
 * @param {Real} variant
 * @returns {Struct.ProcGenTileVariant}
 * @function_end
 */

/**
 * @function_partial procgen_tileset_first_variant
 * @param {Real} tileset
 * @param {Real} tile
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_create_tiled
 * @param {Real} tileset
 * @param {Real} width
 * @param {Real} height
 * @param {Bool} wrap
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_destroy
 * @param {Real} wfc
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_set_cell
 * @param {Real} wfc
 * @param {Real} x
 * @param {Real} y
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_ban_cell
 * @param {Real} wfc
 * @param {Real} x
 * @param {Real} y
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_set_tile
 * @param {Real} wfc
 * @param {Real} x
 * @param {Real} y
 * @param {Real} tile
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_ban_tile
 * @param {Real} wfc
 * @param {Real} x
 * @param {Real} y
 * @param {Real} tile
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_set_border
 * @param {Real} wfc
 * @param {Real} sides
 * @param {String} label
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_set_pick
 * @param {Real} wfc
 * @param {Enum.ProcGenWfcPick} pick
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_set_backtracks
 * @param {Real} wfc
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_step
 * @param {Real} wfc
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_run
 * @param {Real} wfc
 * @param {Real} attempts
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_reset
 * @param {Real} wfc
 * @param {Real} seed
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_info
 * @param {Real} wfc
 * @returns {Struct.ProcGenWfcInfo}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_read
 * @param {Real} wfc
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_read_options
 * @param {Real} wfc
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_wfc_read_blend
 * @param {Real} wfc
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_poisson
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @param {Real} radius
 * @param {Real} seed
 * @param {Real} attempts
 * @param {Bool} wrap
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_poisson_noise
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @param {Real} radius_min
 * @param {Real} radius_max
 * @param {Real} noise
 * @param {Real} seed
 * @param {Real} attempts
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_poisson_capacity
 * @param {Real} width
 * @param {Real} height
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_points_relax
 * @param {Buffer} points
 * @param {Real} offset
 * @param {Real} count
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @param {Real} iterations
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_create
 * @param {Buffer} points
 * @param {Real} offset
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_destroy
 * @param {Real} delaunay
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_info
 * @param {Real} delaunay
 * @returns {Struct.ProcGenDelaunayInfo}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_read_triangles
 * @param {Real} delaunay
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_read_edges
 * @param {Real} delaunay
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_read_hull
 * @param {Real} delaunay
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_read_neighbours
 * @param {Real} delaunay
 * @param {Real} point
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_nearest
 * @param {Real} delaunay
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_delaunay_voronoi
 * @param {Real} delaunay
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_destroy
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_add_path
 * @param {Real} shape
 * @param {Buffer} points
 * @param {Real} offset
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_clear
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_boolean
 * @param {Real} a
 * @param {Real} b
 * @param {Enum.ProcGenBoolean} operation
 * @param {Enum.ProcGenFill} fill
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_offset
 * @param {Real} shape
 * @param {Real} delta
 * @param {Enum.ProcGenJoin} join
 * @param {Enum.ProcGenEnd} end
 * @param {Real} miter_limit
 * @param {Real} arc_tolerance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_simplify
 * @param {Real} shape
 * @param {Real} epsilon
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_from_grid
 * @param {Buffer} grid
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} value
 * @param {Real} cell_size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_path_count
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_path_size
 * @param {Real} shape
 * @param {Real} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_read_path
 * @param {Real} shape
 * @param {Real} path
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_path_area
 * @param {Real} shape
 * @param {Real} path
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_area
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_bounds
 * @param {Real} shape
 * @returns {Struct.ProcGenBounds}
 * @function_end
 */

/**
 * @function_partial procgen_shape_contains
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial procgen_shape_triangle_count
 * @param {Real} shape
 * @param {Bool} refine
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_shape_read_triangles
 * @param {Real} shape
 * @param {Bool} refine
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_cave
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} seed
 * @param {Struct.ProcGenCaveOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_maze
 * @param {Buffer} out
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} seed
 * @param {Real} braid
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_create
 * @param {Real} width
 * @param {Real} height
 * @param {Real} seed
 * @param {Struct.ProcGenDungeonOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_destroy
 * @param {Real} dungeon
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_info
 * @param {Real} dungeon
 * @returns {Struct.ProcGenDungeonInfo}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_room
 * @param {Real} dungeon
 * @param {Real} room
 * @returns {Struct.ProcGenRoom}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_read_links
 * @param {Real} dungeon
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_dungeon_read
 * @param {Real} dungeon
 * @param {Buffer} out
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_grid_distances
 * @param {Buffer} grid
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} x
 * @param {Real} y
 * @param {Bool} diagonal
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial procgen_grid_autotile
 * @param {Buffer} grid
 * @param {Real} offset
 * @param {Real} width
 * @param {Real} height
 * @param {Real} value
 * @param {Enum.ProcGenAutotile} mode
 * @param {Bool} outside
 * @param {Buffer} out
 * @param {Real} out_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial ProcGenPoint
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @struct_end
 */

/**
 * @struct_partial ProcGenWfcOptions
 * @member {Real} [n]
 * @member {Real} [symmetry]
 * @member {Bool} [wrap_sample]
 * @member {Bool} [wrap]
 * @member {Bool} [ground]
 * @struct_end
 */

/**
 * @struct_partial ProcGenWfcInfo
 * @member {Real} status
 * @member {Real} width
 * @member {Real} height
 * @member {Real} patterns
 * @member {Real} cells
 * @member {Real} open_cells
 * @member {Real} steps
 * @member {Real} backtracks
 * @member {Real} attempt
 * @member {Real} wfc_seed
 * @struct_end
 */

/**
 * @struct_partial ProcGenTileVariant
 * @member {Real} tile
 * @member {Real} rotation
 * @member {Bool} mirrored
 * @member {Real} weight
 * @member {String} edge_up
 * @member {String} edge_right
 * @member {String} edge_down
 * @member {String} edge_left
 * @struct_end
 */

/**
 * @struct_partial ProcGenDelaunayInfo
 * @member {Real} points
 * @member {Real} triangles
 * @member {Real} edges
 * @member {Real} hull
 * @struct_end
 */

/**
 * @struct_partial ProcGenBounds
 * @member {Bool} empty
 * @member {Real} x1
 * @member {Real} y1
 * @member {Real} x2
 * @member {Real} y2
 * @struct_end
 */

/**
 * @struct_partial ProcGenCaveOptions
 * @member {Real} [fill]
 * @member {Real} [iterations]
 * @member {Real} [min_floor]
 * @member {Real} [min_wall]
 * @member {Bool} [connect]
 * @member {Real} [tunnel]
 * @member {Real} [border]
 * @struct_end
 */

/**
 * @struct_partial ProcGenDungeonOptions
 * @member {Real} [layout]
 * @member {Real} [rooms]
 * @member {Real} [min_size]
 * @member {Real} [max_size]
 * @member {Real} [spacing]
 * @member {Real} [extra_links]
 * @member {Real} [corridor]
 * @member {Bool} [doors]
 * @struct_end
 */

/**
 * @struct_partial ProcGenDungeonInfo
 * @member {Real} width
 * @member {Real} height
 * @member {Real} rooms
 * @member {Real} links
 * @member {Real} start_room
 * @member {Real} end_room
 * @struct_end
 */

/**
 * @struct_partial ProcGenRoom
 * @member {Real} x
 * @member {Real} y
 * @member {Real} width
 * @member {Real} height
 * @member {Real} depth
 * @member {Real} links
 * @struct_end
 */

/**
 * @enum_partial ProcGenError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member BufferTooSmall
 * @member OutOfRange
 * @member NotFound
 * @member Contradiction
 * @member WrongState
 * @member TooLarge
 * @member OutOfMemory
 * @member Internal
 * @enum_end
 */

/**
 * @enum_partial ProcGenFormat
 * @member F32
 * @member F32Unit
 * @member U8
 * @member U16
 * @member Rgba8
 * @enum_end
 */

/**
 * @enum_partial ProcGenNoise
 * @member OpenSimplex2
 * @member OpenSimplex2S
 * @member Cellular
 * @member Perlin
 * @member ValueCubic
 * @member Value
 * @enum_end
 */

/**
 * @enum_partial ProcGenFractal
 * @member None
 * @member Fbm
 * @member Ridged
 * @member PingPong
 * @enum_end
 */

/**
 * @enum_partial ProcGenRotation
 * @member None
 * @member ImproveXYPlanes
 * @member ImproveXZPlanes
 * @enum_end
 */

/**
 * @enum_partial ProcGenCellDistance
 * @member Euclidean
 * @member EuclideanSq
 * @member Manhattan
 * @member Hybrid
 * @enum_end
 */

/**
 * @enum_partial ProcGenCellReturn
 * @member CellValue
 * @member Distance
 * @member Distance2
 * @member Distance2Add
 * @member Distance2Sub
 * @member Distance2Mul
 * @member Distance2Div
 * @enum_end
 */

/**
 * @enum_partial ProcGenWarp
 * @member None
 * @member OpenSimplex2
 * @member OpenSimplex2Reduced
 * @member BasicGrid
 * @enum_end
 */

/**
 * @enum_partial ProcGenWarpFractal
 * @member None
 * @member Progressive
 * @member Independent
 * @enum_end
 */

/**
 * @enum_partial ProcGenWfcStatus
 * @member Ready
 * @member Running
 * @member Done
 * @member Contradiction
 * @enum_end
 */

/**
 * @enum_partial ProcGenWfcPick
 * @member Entropy
 * @member FewestOptions
 * @member Scanline
 * @enum_end
 */

/**
 * @enum_partial ProcGenSide
 * @member Up
 * @member Right
 * @member Down
 * @member Left
 * @member All
 * @enum_end
 */

/**
 * @enum_partial ProcGenBoolean
 * @member Union
 * @member Intersection
 * @member Difference
 * @member Xor
 * @enum_end
 */

/**
 * @enum_partial ProcGenFill
 * @member EvenOdd
 * @member NonZero
 * @member Positive
 * @member Negative
 * @enum_end
 */

/**
 * @enum_partial ProcGenJoin
 * @member Square
 * @member Bevel
 * @member Round
 * @member Miter
 * @enum_end
 */

/**
 * @enum_partial ProcGenEnd
 * @member Polygon
 * @member Joined
 * @member Butt
 * @member Square
 * @member Round
 * @enum_end
 */

/**
 * @enum_partial ProcGenCell
 * @member Wall
 * @member Floor
 * @member Corridor
 * @member Door
 * @enum_end
 */

/**
 * @enum_partial ProcGenDungeon
 * @member Scattered
 * @member Partition
 * @enum_end
 */

/**
 * @enum_partial ProcGenAutotile
 * @member Sides
 * @member Mask
 * @member Blob47
 * @enum_end
 */

