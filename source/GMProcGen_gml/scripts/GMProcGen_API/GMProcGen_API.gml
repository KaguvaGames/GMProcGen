// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum ProcGenError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    BufferTooSmall = -3,
    OutOfRange = -4,
    NotFound = -5,
    Contradiction = -6,
    WrongState = -7,
    TooLarge = -8,
    OutOfMemory = -9,
    Internal = -10
}

enum ProcGenFormat
{
    F32 = 0,
    F32Unit = 1,
    U8 = 2,
    U16 = 3,
    Rgba8 = 4
}

enum ProcGenNoise
{
    OpenSimplex2 = 0,
    OpenSimplex2S = 1,
    Cellular = 2,
    Perlin = 3,
    ValueCubic = 4,
    Value = 5
}

enum ProcGenFractal
{
    None = 0,
    Fbm = 1,
    Ridged = 2,
    PingPong = 3
}

enum ProcGenRotation
{
    None = 0,
    ImproveXYPlanes = 1,
    ImproveXZPlanes = 2
}

enum ProcGenCellDistance
{
    Euclidean = 0,
    EuclideanSq = 1,
    Manhattan = 2,
    Hybrid = 3
}

enum ProcGenCellReturn
{
    CellValue = 0,
    Distance = 1,
    Distance2 = 2,
    Distance2Add = 3,
    Distance2Sub = 4,
    Distance2Mul = 5,
    Distance2Div = 6
}

enum ProcGenWarp
{
    None = 0,
    OpenSimplex2 = 1,
    OpenSimplex2Reduced = 2,
    BasicGrid = 3
}

enum ProcGenWarpFractal
{
    None = 0,
    Progressive = 1,
    Independent = 2
}

enum ProcGenWfcStatus
{
    Ready = 0,
    Running = 1,
    Done = 2,
    Contradiction = 3
}

enum ProcGenWfcPick
{
    Entropy = 0,
    FewestOptions = 1,
    Scanline = 2
}

enum ProcGenSide
{
    Up = 1,
    Right = 2,
    Down = 4,
    Left = 8,
    All = 15
}

enum ProcGenBoolean
{
    Union = 0,
    Intersection = 1,
    Difference = 2,
    Xor = 3
}

enum ProcGenFill
{
    EvenOdd = 0,
    NonZero = 1,
    Positive = 2,
    Negative = 3
}

enum ProcGenJoin
{
    Square = 0,
    Bevel = 1,
    Round = 2,
    Miter = 3
}

enum ProcGenEnd
{
    Polygon = 0,
    Joined = 1,
    Butt = 2,
    Square = 3,
    Round = 4
}

enum ProcGenCell
{
    Wall = 0,
    Floor = 1,
    Corridor = 2,
    Door = 3
}

enum ProcGenDungeon
{
    Scattered = 0,
    Partition = 1
}

enum ProcGenAutotile
{
    Sides = 0,
    Mask = 1,
    Blob47 = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.ProcGenPoint}
 */
function ProcGenPoint() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1902834589;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;

}

/**
 * @returns {Struct.ProcGenWfcOptions}
 */
function ProcGenWfcOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1016323885;

    self.n = undefined;
    self.symmetry = undefined;
    self.wrap_sample = undefined;
    self.wrap = undefined;
    self.ground = undefined;

}

/**
 * @returns {Struct.ProcGenWfcInfo}
 */
function ProcGenWfcInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3399762893;

    self.status = undefined;
    self.width = undefined;
    self.height = undefined;
    self.patterns = undefined;
    self.cells = undefined;
    self.open_cells = undefined;
    self.steps = undefined;
    self.backtracks = undefined;
    self.attempt = undefined;
    self.wfc_seed = undefined;

}

/**
 * @returns {Struct.ProcGenTileVariant}
 */
function ProcGenTileVariant() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2959540190;

    self.tile = undefined;
    self.rotation = undefined;
    self.mirrored = undefined;
    self.weight = undefined;
    self.edge_up = undefined;
    self.edge_right = undefined;
    self.edge_down = undefined;
    self.edge_left = undefined;

}

/**
 * @returns {Struct.ProcGenDelaunayInfo}
 */
function ProcGenDelaunayInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1072175732;

    self.points = undefined;
    self.triangles = undefined;
    self.edges = undefined;
    self.hull = undefined;

}

/**
 * @returns {Struct.ProcGenBounds}
 */
function ProcGenBounds() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 49743588;

    self.empty = undefined;
    self.x1 = undefined;
    self.y1 = undefined;
    self.x2 = undefined;
    self.y2 = undefined;

}

/**
 * @returns {Struct.ProcGenCaveOptions}
 */
function ProcGenCaveOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2328801498;

    self.fill = undefined;
    self.iterations = undefined;
    self.min_floor = undefined;
    self.min_wall = undefined;
    self.connect = undefined;
    self.tunnel = undefined;
    self.border = undefined;

}

/**
 * @returns {Struct.ProcGenDungeonOptions}
 */
function ProcGenDungeonOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3062164321;

    self.layout = undefined;
    self.rooms = undefined;
    self.min_size = undefined;
    self.max_size = undefined;
    self.spacing = undefined;
    self.extra_links = undefined;
    self.corridor = undefined;
    self.doors = undefined;

}

/**
 * @returns {Struct.ProcGenDungeonInfo}
 */
function ProcGenDungeonInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 518616513;

    self.width = undefined;
    self.height = undefined;
    self.rooms = undefined;
    self.links = undefined;
    self.start_room = undefined;
    self.end_room = undefined;

}

/**
 * @returns {Struct.ProcGenRoom}
 */
function ProcGenRoom() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 157525566;

    self.x = undefined;
    self.y = undefined;
    self.width = undefined;
    self.height = undefined;
    self.depth = undefined;
    self.links = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __ProcGenPoint_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenPoint} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenPoint_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

    }
}

/**
 * @func __ProcGenPoint_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenPoint}
 * @ignore
 */
function __ProcGenPoint_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenPoint();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __ProcGenWfcOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenWfcOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenWfcOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: n, type: optional<Int32>
        if (is_undefined(self.n))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.n)) show_error($"{_where} :: self.n expected number", true);
            buffer_write(_buffer, buffer_s32, self.n);
        }

        // field: symmetry, type: optional<Int32>
        if (is_undefined(self.symmetry))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.symmetry)) show_error($"{_where} :: self.symmetry expected number", true);
            buffer_write(_buffer, buffer_s32, self.symmetry);
        }

        // field: wrap_sample, type: optional<Bool>
        if (is_undefined(self.wrap_sample))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.wrap_sample)) show_error($"{_where} :: self.wrap_sample expected bool", true);
            buffer_write(_buffer, buffer_bool, self.wrap_sample);
        }

        // field: wrap, type: optional<Bool>
        if (is_undefined(self.wrap))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.wrap)) show_error($"{_where} :: self.wrap expected bool", true);
            buffer_write(_buffer, buffer_bool, self.wrap);
        }

        // field: ground, type: optional<Bool>
        if (is_undefined(self.ground))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.ground)) show_error($"{_where} :: self.ground expected bool", true);
            buffer_write(_buffer, buffer_bool, self.ground);
        }

    }
}

/**
 * @func __ProcGenWfcOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenWfcOptions}
 * @ignore
 */
function __ProcGenWfcOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenWfcOptions();
    with (_inst)
    {
        // field: n, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.n = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.n = undefined;
        }

        // field: symmetry, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.symmetry = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.symmetry = undefined;
        }

        // field: wrap_sample, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.wrap_sample = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.wrap_sample = undefined;
        }

        // field: wrap, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.wrap = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.wrap = undefined;
        }

        // field: ground, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.ground = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.ground = undefined;
        }

    }

    return _inst;
}

/**
 * @func __ProcGenWfcInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenWfcInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenWfcInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: patterns, type: Int32
        if (!is_numeric(self.patterns)) show_error($"{_where} :: self.patterns expected number", true);
        buffer_write(_buffer, buffer_s32, self.patterns);

        // field: cells, type: Int32
        if (!is_numeric(self.cells)) show_error($"{_where} :: self.cells expected number", true);
        buffer_write(_buffer, buffer_s32, self.cells);

        // field: open_cells, type: Int32
        if (!is_numeric(self.open_cells)) show_error($"{_where} :: self.open_cells expected number", true);
        buffer_write(_buffer, buffer_s32, self.open_cells);

        // field: steps, type: Float64
        if (!is_numeric(self.steps)) show_error($"{_where} :: self.steps expected number", true);
        buffer_write(_buffer, buffer_f64, self.steps);

        // field: backtracks, type: Float64
        if (!is_numeric(self.backtracks)) show_error($"{_where} :: self.backtracks expected number", true);
        buffer_write(_buffer, buffer_f64, self.backtracks);

        // field: attempt, type: Int32
        if (!is_numeric(self.attempt)) show_error($"{_where} :: self.attempt expected number", true);
        buffer_write(_buffer, buffer_s32, self.attempt);

        // field: wfc_seed, type: Float64
        if (!is_numeric(self.wfc_seed)) show_error($"{_where} :: self.wfc_seed expected number", true);
        buffer_write(_buffer, buffer_f64, self.wfc_seed);

    }
}

/**
 * @func __ProcGenWfcInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenWfcInfo}
 * @ignore
 */
function __ProcGenWfcInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenWfcInfo();
    with (_inst)
    {
        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: patterns, type: Int32
        self.patterns = buffer_read(_buffer, buffer_s32);

        // field: cells, type: Int32
        self.cells = buffer_read(_buffer, buffer_s32);

        // field: open_cells, type: Int32
        self.open_cells = buffer_read(_buffer, buffer_s32);

        // field: steps, type: Float64
        self.steps = buffer_read(_buffer, buffer_f64);

        // field: backtracks, type: Float64
        self.backtracks = buffer_read(_buffer, buffer_f64);

        // field: attempt, type: Int32
        self.attempt = buffer_read(_buffer, buffer_s32);

        // field: wfc_seed, type: Float64
        self.wfc_seed = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __ProcGenTileVariant_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenTileVariant} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenTileVariant_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: tile, type: Int32
        if (!is_numeric(self.tile)) show_error($"{_where} :: self.tile expected number", true);
        buffer_write(_buffer, buffer_s32, self.tile);

        // field: rotation, type: Int32
        if (!is_numeric(self.rotation)) show_error($"{_where} :: self.rotation expected number", true);
        buffer_write(_buffer, buffer_s32, self.rotation);

        // field: mirrored, type: Bool
        if (!is_bool(self.mirrored)) show_error($"{_where} :: self.mirrored expected bool", true);
        buffer_write(_buffer, buffer_bool, self.mirrored);

        // field: weight, type: Float64
        if (!is_numeric(self.weight)) show_error($"{_where} :: self.weight expected number", true);
        buffer_write(_buffer, buffer_f64, self.weight);

        // field: edge_up, type: String
        if (!is_string(self.edge_up)) show_error($"{_where} :: self.edge_up expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.edge_up));
        buffer_write(_buffer, buffer_string, self.edge_up);

        // field: edge_right, type: String
        if (!is_string(self.edge_right)) show_error($"{_where} :: self.edge_right expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.edge_right));
        buffer_write(_buffer, buffer_string, self.edge_right);

        // field: edge_down, type: String
        if (!is_string(self.edge_down)) show_error($"{_where} :: self.edge_down expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.edge_down));
        buffer_write(_buffer, buffer_string, self.edge_down);

        // field: edge_left, type: String
        if (!is_string(self.edge_left)) show_error($"{_where} :: self.edge_left expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.edge_left));
        buffer_write(_buffer, buffer_string, self.edge_left);

    }
}

/**
 * @func __ProcGenTileVariant_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenTileVariant}
 * @ignore
 */
function __ProcGenTileVariant_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenTileVariant();
    with (_inst)
    {
        // field: tile, type: Int32
        self.tile = buffer_read(_buffer, buffer_s32);

        // field: rotation, type: Int32
        self.rotation = buffer_read(_buffer, buffer_s32);

        // field: mirrored, type: Bool
        self.mirrored = bool(buffer_read(_buffer, buffer_bool));

        // field: weight, type: Float64
        self.weight = buffer_read(_buffer, buffer_f64);

        // field: edge_up, type: String
        buffer_read(_buffer, buffer_u32);
        self.edge_up = buffer_read(_buffer, buffer_string);

        // field: edge_right, type: String
        buffer_read(_buffer, buffer_u32);
        self.edge_right = buffer_read(_buffer, buffer_string);

        // field: edge_down, type: String
        buffer_read(_buffer, buffer_u32);
        self.edge_down = buffer_read(_buffer, buffer_string);

        // field: edge_left, type: String
        buffer_read(_buffer, buffer_u32);
        self.edge_left = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __ProcGenDelaunayInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenDelaunayInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenDelaunayInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: points, type: Int32
        if (!is_numeric(self.points)) show_error($"{_where} :: self.points expected number", true);
        buffer_write(_buffer, buffer_s32, self.points);

        // field: triangles, type: Int32
        if (!is_numeric(self.triangles)) show_error($"{_where} :: self.triangles expected number", true);
        buffer_write(_buffer, buffer_s32, self.triangles);

        // field: edges, type: Int32
        if (!is_numeric(self.edges)) show_error($"{_where} :: self.edges expected number", true);
        buffer_write(_buffer, buffer_s32, self.edges);

        // field: hull, type: Int32
        if (!is_numeric(self.hull)) show_error($"{_where} :: self.hull expected number", true);
        buffer_write(_buffer, buffer_s32, self.hull);

    }
}

/**
 * @func __ProcGenDelaunayInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenDelaunayInfo}
 * @ignore
 */
function __ProcGenDelaunayInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenDelaunayInfo();
    with (_inst)
    {
        // field: points, type: Int32
        self.points = buffer_read(_buffer, buffer_s32);

        // field: triangles, type: Int32
        self.triangles = buffer_read(_buffer, buffer_s32);

        // field: edges, type: Int32
        self.edges = buffer_read(_buffer, buffer_s32);

        // field: hull, type: Int32
        self.hull = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __ProcGenBounds_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenBounds} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenBounds_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: empty, type: Bool
        if (!is_bool(self.empty)) show_error($"{_where} :: self.empty expected bool", true);
        buffer_write(_buffer, buffer_bool, self.empty);

        // field: x1, type: Float64
        if (!is_numeric(self.x1)) show_error($"{_where} :: self.x1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x1);

        // field: y1, type: Float64
        if (!is_numeric(self.y1)) show_error($"{_where} :: self.y1 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y1);

        // field: x2, type: Float64
        if (!is_numeric(self.x2)) show_error($"{_where} :: self.x2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.x2);

        // field: y2, type: Float64
        if (!is_numeric(self.y2)) show_error($"{_where} :: self.y2 expected number", true);
        buffer_write(_buffer, buffer_f64, self.y2);

    }
}

/**
 * @func __ProcGenBounds_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenBounds}
 * @ignore
 */
function __ProcGenBounds_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenBounds();
    with (_inst)
    {
        // field: empty, type: Bool
        self.empty = bool(buffer_read(_buffer, buffer_bool));

        // field: x1, type: Float64
        self.x1 = buffer_read(_buffer, buffer_f64);

        // field: y1, type: Float64
        self.y1 = buffer_read(_buffer, buffer_f64);

        // field: x2, type: Float64
        self.x2 = buffer_read(_buffer, buffer_f64);

        // field: y2, type: Float64
        self.y2 = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __ProcGenCaveOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenCaveOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenCaveOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: fill, type: optional<Float64>
        if (is_undefined(self.fill))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.fill)) show_error($"{_where} :: self.fill expected number", true);
            buffer_write(_buffer, buffer_f64, self.fill);
        }

        // field: iterations, type: optional<Int32>
        if (is_undefined(self.iterations))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.iterations)) show_error($"{_where} :: self.iterations expected number", true);
            buffer_write(_buffer, buffer_s32, self.iterations);
        }

        // field: min_floor, type: optional<Int32>
        if (is_undefined(self.min_floor))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_floor)) show_error($"{_where} :: self.min_floor expected number", true);
            buffer_write(_buffer, buffer_s32, self.min_floor);
        }

        // field: min_wall, type: optional<Int32>
        if (is_undefined(self.min_wall))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_wall)) show_error($"{_where} :: self.min_wall expected number", true);
            buffer_write(_buffer, buffer_s32, self.min_wall);
        }

        // field: connect, type: optional<Bool>
        if (is_undefined(self.connect))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.connect)) show_error($"{_where} :: self.connect expected bool", true);
            buffer_write(_buffer, buffer_bool, self.connect);
        }

        // field: tunnel, type: optional<Int32>
        if (is_undefined(self.tunnel))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.tunnel)) show_error($"{_where} :: self.tunnel expected number", true);
            buffer_write(_buffer, buffer_s32, self.tunnel);
        }

        // field: border, type: optional<Int32>
        if (is_undefined(self.border))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.border)) show_error($"{_where} :: self.border expected number", true);
            buffer_write(_buffer, buffer_s32, self.border);
        }

    }
}

/**
 * @func __ProcGenCaveOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenCaveOptions}
 * @ignore
 */
function __ProcGenCaveOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenCaveOptions();
    with (_inst)
    {
        // field: fill, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.fill = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.fill = undefined;
        }

        // field: iterations, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.iterations = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.iterations = undefined;
        }

        // field: min_floor, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_floor = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.min_floor = undefined;
        }

        // field: min_wall, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_wall = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.min_wall = undefined;
        }

        // field: connect, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.connect = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.connect = undefined;
        }

        // field: tunnel, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tunnel = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.tunnel = undefined;
        }

        // field: border, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.border = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.border = undefined;
        }

    }

    return _inst;
}

/**
 * @func __ProcGenDungeonOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenDungeonOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenDungeonOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: layout, type: optional<Int32>
        if (is_undefined(self.layout))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.layout)) show_error($"{_where} :: self.layout expected number", true);
            buffer_write(_buffer, buffer_s32, self.layout);
        }

        // field: rooms, type: optional<Int32>
        if (is_undefined(self.rooms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.rooms)) show_error($"{_where} :: self.rooms expected number", true);
            buffer_write(_buffer, buffer_s32, self.rooms);
        }

        // field: min_size, type: optional<Int32>
        if (is_undefined(self.min_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_size)) show_error($"{_where} :: self.min_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.min_size);
        }

        // field: max_size, type: optional<Int32>
        if (is_undefined(self.max_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_size)) show_error($"{_where} :: self.max_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_size);
        }

        // field: spacing, type: optional<Int32>
        if (is_undefined(self.spacing))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.spacing)) show_error($"{_where} :: self.spacing expected number", true);
            buffer_write(_buffer, buffer_s32, self.spacing);
        }

        // field: extra_links, type: optional<Float64>
        if (is_undefined(self.extra_links))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.extra_links)) show_error($"{_where} :: self.extra_links expected number", true);
            buffer_write(_buffer, buffer_f64, self.extra_links);
        }

        // field: corridor, type: optional<Int32>
        if (is_undefined(self.corridor))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.corridor)) show_error($"{_where} :: self.corridor expected number", true);
            buffer_write(_buffer, buffer_s32, self.corridor);
        }

        // field: doors, type: optional<Bool>
        if (is_undefined(self.doors))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.doors)) show_error($"{_where} :: self.doors expected bool", true);
            buffer_write(_buffer, buffer_bool, self.doors);
        }

    }
}

/**
 * @func __ProcGenDungeonOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenDungeonOptions}
 * @ignore
 */
function __ProcGenDungeonOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenDungeonOptions();
    with (_inst)
    {
        // field: layout, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.layout = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.layout = undefined;
        }

        // field: rooms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.rooms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.rooms = undefined;
        }

        // field: min_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.min_size = undefined;
        }

        // field: max_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_size = undefined;
        }

        // field: spacing, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.spacing = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.spacing = undefined;
        }

        // field: extra_links, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.extra_links = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.extra_links = undefined;
        }

        // field: corridor, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.corridor = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.corridor = undefined;
        }

        // field: doors, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.doors = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.doors = undefined;
        }

    }

    return _inst;
}

/**
 * @func __ProcGenDungeonInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenDungeonInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenDungeonInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: rooms, type: Int32
        if (!is_numeric(self.rooms)) show_error($"{_where} :: self.rooms expected number", true);
        buffer_write(_buffer, buffer_s32, self.rooms);

        // field: links, type: Int32
        if (!is_numeric(self.links)) show_error($"{_where} :: self.links expected number", true);
        buffer_write(_buffer, buffer_s32, self.links);

        // field: start_room, type: Int32
        if (!is_numeric(self.start_room)) show_error($"{_where} :: self.start_room expected number", true);
        buffer_write(_buffer, buffer_s32, self.start_room);

        // field: end_room, type: Int32
        if (!is_numeric(self.end_room)) show_error($"{_where} :: self.end_room expected number", true);
        buffer_write(_buffer, buffer_s32, self.end_room);

    }
}

/**
 * @func __ProcGenDungeonInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenDungeonInfo}
 * @ignore
 */
function __ProcGenDungeonInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenDungeonInfo();
    with (_inst)
    {
        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: rooms, type: Int32
        self.rooms = buffer_read(_buffer, buffer_s32);

        // field: links, type: Int32
        self.links = buffer_read(_buffer, buffer_s32);

        // field: start_room, type: Int32
        self.start_room = buffer_read(_buffer, buffer_s32);

        // field: end_room, type: Int32
        self.end_room = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __ProcGenRoom_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ProcGenRoom} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ProcGenRoom_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Int32
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_s32, self.x);

        // field: y, type: Int32
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_s32, self.y);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: depth, type: Int32
        if (!is_numeric(self.depth)) show_error($"{_where} :: self.depth expected number", true);
        buffer_write(_buffer, buffer_s32, self.depth);

        // field: links, type: Int32
        if (!is_numeric(self.links)) show_error($"{_where} :: self.links expected number", true);
        buffer_write(_buffer, buffer_s32, self.links);

    }
}

/**
 * @func __ProcGenRoom_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ProcGenRoom}
 * @ignore
 */
function __ProcGenRoom_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ProcGenRoom();
    with (_inst)
    {
        // field: x, type: Int32
        self.x = buffer_read(_buffer, buffer_s32);

        // field: y, type: Int32
        self.y = buffer_read(_buffer, buffer_s32);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: depth, type: Int32
        self.depth = buffer_read(_buffer, buffer_s32);

        // field: links, type: Int32
        self.links = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function procgen_get_version (no wrapper is required)


// Skipping function procgen_last_error (no wrapper is required)


// Skipping function procgen_last_error_code (no wrapper is required)


// Skipping function procgen_handle_count (no wrapper is required)


// Skipping function procgen_is_valid (no wrapper is required)


// Skipping function procgen_destroy_all (no wrapper is required)


/**
 * @param {Id.Buffer} _data
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function procgen_checksum(_data, _offset, _size)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Buffer
    if (!buffer_exists(_data)) show_error($"{_GMFUNCTION_} :: _data expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_data), buffer_get_size(_data));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    var __return_value__ = __procgen_checksum(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_seed_from_string (no wrapper is required)


// Skipping function procgen_hash (no wrapper is required)


// Skipping function procgen_format_size (no wrapper is required)


// Skipping function procgen_rng_create (no wrapper is required)


// Skipping function procgen_rng_destroy (no wrapper is required)


// Skipping function procgen_rng_real (no wrapper is required)


// Skipping function procgen_rng_range (no wrapper is required)


// Skipping function procgen_rng_irange (no wrapper is required)


// Skipping function procgen_rng_get_state (no wrapper is required)


// Skipping function procgen_rng_set_state (no wrapper is required)


// Skipping function procgen_noise_create (no wrapper is required)


// Skipping function procgen_noise_destroy (no wrapper is required)


// Skipping function procgen_noise_set_seed (no wrapper is required)


/**
 * @param {Real} _noise
 * @param {Enum.ProcGenNoise} _type
 * @returns {Real}
 */
function procgen_noise_set_type(_noise, _type)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _type, type: enum ProcGenNoise

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    var __return_value__ = __procgen_noise_set_type(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_noise_set_frequency (no wrapper is required)


/**
 * @param {Real} _noise
 * @param {Enum.ProcGenRotation} _rotation
 * @returns {Real}
 */
function procgen_noise_set_rotation(_noise, _rotation)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _rotation, type: enum ProcGenRotation

    if (!is_numeric(_rotation)) show_error($"{_GMFUNCTION_} :: _rotation expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rotation);

    var __return_value__ = __procgen_noise_set_rotation(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _noise
 * @param {Enum.ProcGenFractal} _type
 * @param {Real} _octaves
 * @param {Real} _lacunarity
 * @param {Real} _gain
 * @param {Real} _weighted_strength
 * @param {Real} _ping_pong
 * @returns {Real}
 */
function procgen_noise_set_fractal(_noise, _type, _octaves, _lacunarity, _gain, _weighted_strength, _ping_pong)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _type, type: enum ProcGenFractal

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _octaves, type: Int32
    if (!is_numeric(_octaves)) show_error($"{_GMFUNCTION_} :: _octaves expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _octaves);

    // param: _lacunarity, type: Float64
    if (!is_numeric(_lacunarity)) show_error($"{_GMFUNCTION_} :: _lacunarity expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _lacunarity);

    // param: _gain, type: Float64
    if (!is_numeric(_gain)) show_error($"{_GMFUNCTION_} :: _gain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _gain);

    // param: _weighted_strength, type: Float64
    if (!is_numeric(_weighted_strength)) show_error($"{_GMFUNCTION_} :: _weighted_strength expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _weighted_strength);

    // param: _ping_pong, type: Float64
    if (!is_numeric(_ping_pong)) show_error($"{_GMFUNCTION_} :: _ping_pong expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _ping_pong);

    var __return_value__ = __procgen_noise_set_fractal(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _noise
 * @param {Enum.ProcGenCellDistance} _distance
 * @param {Enum.ProcGenCellReturn} _result
 * @param {Real} _jitter
 * @returns {Real}
 */
function procgen_noise_set_cellular(_noise, _distance, _result, _jitter)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _distance, type: enum ProcGenCellDistance

    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _distance);

    // param: _result, type: enum ProcGenCellReturn

    if (!is_numeric(_result)) show_error($"{_GMFUNCTION_} :: _result expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _result);

    // param: _jitter, type: Float64
    if (!is_numeric(_jitter)) show_error($"{_GMFUNCTION_} :: _jitter expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _jitter);

    var __return_value__ = __procgen_noise_set_cellular(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _noise
 * @param {Enum.ProcGenWarp} _type
 * @param {Real} _amplitude
 * @param {Real} _frequency
 * @returns {Real}
 */
function procgen_noise_set_warp(_noise, _type, _amplitude, _frequency)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _type, type: enum ProcGenWarp

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _amplitude, type: Float64
    if (!is_numeric(_amplitude)) show_error($"{_GMFUNCTION_} :: _amplitude expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _amplitude);

    // param: _frequency, type: Float64
    if (!is_numeric(_frequency)) show_error($"{_GMFUNCTION_} :: _frequency expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frequency);

    var __return_value__ = __procgen_noise_set_warp(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _noise
 * @param {Enum.ProcGenWarpFractal} _type
 * @param {Real} _octaves
 * @param {Real} _lacunarity
 * @param {Real} _gain
 * @returns {Real}
 */
function procgen_noise_set_warp_fractal(_noise, _type, _octaves, _lacunarity, _gain)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _type, type: enum ProcGenWarpFractal

    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _type);

    // param: _octaves, type: Int32
    if (!is_numeric(_octaves)) show_error($"{_GMFUNCTION_} :: _octaves expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _octaves);

    // param: _lacunarity, type: Float64
    if (!is_numeric(_lacunarity)) show_error($"{_GMFUNCTION_} :: _lacunarity expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _lacunarity);

    // param: _gain, type: Float64
    if (!is_numeric(_gain)) show_error($"{_GMFUNCTION_} :: _gain expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _gain);

    var __return_value__ = __procgen_noise_set_warp_fractal(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_noise_get2 (no wrapper is required)


// Skipping function procgen_noise_get3 (no wrapper is required)


/**
 * @param {Real} _noise
 * @param {Real} _x
 * @param {Real} _y
 * @returns {Struct.ProcGenPoint}
 */
function procgen_noise_warp2(_noise, _x, _y)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_noise_warp2(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _noise
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @returns {Struct.ProcGenPoint}
 */
function procgen_noise_warp3(_noise, _x, _y, _z)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_noise_warp3(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenPoint_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _noise
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Enum.ProcGenFormat} _format
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _step_x
 * @param {Real} _step_y
 * @param {Real} _width
 * @param {Real} _height
 * @returns {Real}
 */
function procgen_noise_fill2(_noise, _out, _offset, _format, _x, _y, _step_x, _step_y, _width, _height)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _format, type: enum ProcGenFormat

    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _step_x, type: Float64
    if (!is_numeric(_step_x)) show_error($"{_GMFUNCTION_} :: _step_x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_x);

    // param: _step_y, type: Float64
    if (!is_numeric(_step_y)) show_error($"{_GMFUNCTION_} :: _step_y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    var __return_value__ = __procgen_noise_fill2(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _noise
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Enum.ProcGenFormat} _format
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _step_x
 * @param {Real} _step_y
 * @param {Real} _step_z
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _depth
 * @returns {Real}
 */
function procgen_noise_fill3(_noise, _out, _offset, _format, _x, _y, _z, _step_x, _step_y, _step_z, _width, _height, _depth)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _format, type: enum ProcGenFormat

    if (!is_numeric(_format)) show_error($"{_GMFUNCTION_} :: _format expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _format);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _step_x, type: Float64
    if (!is_numeric(_step_x)) show_error($"{_GMFUNCTION_} :: _step_x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_x);

    // param: _step_y, type: Float64
    if (!is_numeric(_step_y)) show_error($"{_GMFUNCTION_} :: _step_y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_y);

    // param: _step_z, type: Float64
    if (!is_numeric(_step_z)) show_error($"{_GMFUNCTION_} :: _step_z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_z);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _depth, type: Int32
    if (!is_numeric(_depth)) show_error($"{_GMFUNCTION_} :: _depth expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _depth);

    var __return_value__ = __procgen_noise_fill3(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _values
 * @param {Real} _values_offset
 * @param {Real} _count
 * @param {Id.Buffer} _stops
 * @param {Real} _stops_offset
 * @param {Real} _stop_count
 * @param {Bool} _smooth
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function procgen_colour_ramp(_values, _values_offset, _count, _stops, _stops_offset, _stop_count, _smooth, _out, _out_offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _values, type: Buffer
    if (!buffer_exists(_values)) show_error($"{_GMFUNCTION_} :: _values expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_values), buffer_get_size(_values));

    // param: _values_offset, type: Int32
    if (!is_numeric(_values_offset)) show_error($"{_GMFUNCTION_} :: _values_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _values_offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _stops, type: Buffer
    if (!buffer_exists(_stops)) show_error($"{_GMFUNCTION_} :: _stops expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_stops), buffer_get_size(_stops));

    // param: _stops_offset, type: Int32
    if (!is_numeric(_stops_offset)) show_error($"{_GMFUNCTION_} :: _stops_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stops_offset);

    // param: _stop_count, type: Int32
    if (!is_numeric(_stop_count)) show_error($"{_GMFUNCTION_} :: _stop_count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _stop_count);

    // param: _smooth, type: Bool
    if (!is_bool(_smooth)) show_error($"{_GMFUNCTION_} :: _smooth expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _smooth);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __procgen_colour_ramp(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _sample
 * @param {Real} _sample_offset
 * @param {Real} _sample_width
 * @param {Real} _sample_height
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _seed
 * @param {Struct.ProcGenWfcOptions} _options
 * @returns {Real}
 */
function procgen_wfc_create_overlapping(_sample, _sample_offset, _sample_width, _sample_height, _width, _height, _seed, _options)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _sample, type: Buffer
    if (!buffer_exists(_sample)) show_error($"{_GMFUNCTION_} :: _sample expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_sample), buffer_get_size(_sample));

    // param: _sample_offset, type: Int32
    if (!is_numeric(_sample_offset)) show_error($"{_GMFUNCTION_} :: _sample_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_offset);

    // param: _sample_width, type: Int32
    if (!is_numeric(_sample_width)) show_error($"{_GMFUNCTION_} :: _sample_width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_width);

    // param: _sample_height, type: Int32
    if (!is_numeric(_sample_height)) show_error($"{_GMFUNCTION_} :: _sample_height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sample_height);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _options, type: optional<struct ProcGenWfcOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1016323885) show_error($"{_GMFUNCTION_} :: _options expected ProcGenWfcOptions", true);
        __ProcGenWfcOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __procgen_wfc_create_overlapping(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_tileset_create (no wrapper is required)


// Skipping function procgen_tileset_destroy (no wrapper is required)


/**
 * @param {Real} _tileset
 * @param {String} _up
 * @param {String} _right
 * @param {String} _down
 * @param {String} _left
 * @param {Real} _weight
 * @param {Real} _rotations
 * @param {Bool} _mirror
 * @returns {Real}
 */
function procgen_tileset_add(_tileset, _up, _right, _down, _left, _weight, _rotations, _mirror)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _tileset, type: Int32
    if (!is_numeric(_tileset)) show_error($"{_GMFUNCTION_} :: _tileset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tileset);

    // param: _up, type: String
    if (!is_string(_up)) show_error($"{_GMFUNCTION_} :: _up expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_up));
    buffer_write(__args_buffer__, buffer_string, _up);

    // param: _right, type: String
    if (!is_string(_right)) show_error($"{_GMFUNCTION_} :: _right expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_right));
    buffer_write(__args_buffer__, buffer_string, _right);

    // param: _down, type: String
    if (!is_string(_down)) show_error($"{_GMFUNCTION_} :: _down expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_down));
    buffer_write(__args_buffer__, buffer_string, _down);

    // param: _left, type: String
    if (!is_string(_left)) show_error($"{_GMFUNCTION_} :: _left expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_left));
    buffer_write(__args_buffer__, buffer_string, _left);

    // param: _weight, type: Float64
    if (!is_numeric(_weight)) show_error($"{_GMFUNCTION_} :: _weight expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _weight);

    // param: _rotations, type: Int32
    if (!is_numeric(_rotations)) show_error($"{_GMFUNCTION_} :: _rotations expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _rotations);

    // param: _mirror, type: Bool
    if (!is_bool(_mirror)) show_error($"{_GMFUNCTION_} :: _mirror expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _mirror);

    var __return_value__ = __procgen_tileset_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_tileset_allow (no wrapper is required)


// Skipping function procgen_tileset_forbid (no wrapper is required)


// Skipping function procgen_tileset_forbid_tiles (no wrapper is required)


// Skipping function procgen_tileset_variant_count (no wrapper is required)


/**
 * @param {Real} _tileset
 * @param {Real} _variant
 * @returns {Struct.ProcGenTileVariant}
 */
function procgen_tileset_variant(_tileset, _variant)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_tileset_variant(_tileset, _variant, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenTileVariant_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function procgen_tileset_first_variant (no wrapper is required)


// Skipping function procgen_wfc_create_tiled (no wrapper is required)


// Skipping function procgen_wfc_destroy (no wrapper is required)


// Skipping function procgen_wfc_set_cell (no wrapper is required)


// Skipping function procgen_wfc_ban_cell (no wrapper is required)


// Skipping function procgen_wfc_set_tile (no wrapper is required)


// Skipping function procgen_wfc_ban_tile (no wrapper is required)


// Skipping function procgen_wfc_set_border (no wrapper is required)


/**
 * @param {Real} _wfc
 * @param {Enum.ProcGenWfcPick} _pick
 * @returns {Real}
 */
function procgen_wfc_set_pick(_wfc, _pick)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _wfc, type: Int32
    if (!is_numeric(_wfc)) show_error($"{_GMFUNCTION_} :: _wfc expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _wfc);

    // param: _pick, type: enum ProcGenWfcPick

    if (!is_numeric(_pick)) show_error($"{_GMFUNCTION_} :: _pick expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _pick);

    var __return_value__ = __procgen_wfc_set_pick(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_wfc_set_backtracks (no wrapper is required)


// Skipping function procgen_wfc_step (no wrapper is required)


// Skipping function procgen_wfc_run (no wrapper is required)


// Skipping function procgen_wfc_reset (no wrapper is required)


/**
 * @param {Real} _wfc
 * @returns {Struct.ProcGenWfcInfo}
 */
function procgen_wfc_info(_wfc)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_wfc_info(_wfc, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenWfcInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _wfc
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_wfc_read(_wfc, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _wfc, type: Int32
    if (!is_numeric(_wfc)) show_error($"{_GMFUNCTION_} :: _wfc expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _wfc);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_wfc_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _wfc
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_wfc_read_options(_wfc, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _wfc, type: Int32
    if (!is_numeric(_wfc)) show_error($"{_GMFUNCTION_} :: _wfc expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _wfc);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_wfc_read_options(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _wfc
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_wfc_read_blend(_wfc, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _wfc, type: Int32
    if (!is_numeric(_wfc)) show_error($"{_GMFUNCTION_} :: _wfc expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _wfc);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_wfc_read_blend(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _radius
 * @param {Real} _seed
 * @param {Real} _attempts
 * @param {Bool} _wrap
 * @returns {Real}
 */
function procgen_poisson(_out, _offset, _x, _y, _width, _height, _radius, _seed, _attempts, _wrap)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _radius, type: Float64
    if (!is_numeric(_radius)) show_error($"{_GMFUNCTION_} :: _radius expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _attempts, type: Int32
    if (!is_numeric(_attempts)) show_error($"{_GMFUNCTION_} :: _attempts expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _attempts);

    // param: _wrap, type: Bool
    if (!is_bool(_wrap)) show_error($"{_GMFUNCTION_} :: _wrap expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _wrap);

    var __return_value__ = __procgen_poisson(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _radius_min
 * @param {Real} _radius_max
 * @param {Real} _noise
 * @param {Real} _seed
 * @param {Real} _attempts
 * @returns {Real}
 */
function procgen_poisson_noise(_out, _offset, _x, _y, _width, _height, _radius_min, _radius_max, _noise, _seed, _attempts)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _radius_min, type: Float64
    if (!is_numeric(_radius_min)) show_error($"{_GMFUNCTION_} :: _radius_min expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius_min);

    // param: _radius_max, type: Float64
    if (!is_numeric(_radius_max)) show_error($"{_GMFUNCTION_} :: _radius_max expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _radius_max);

    // param: _noise, type: Int32
    if (!is_numeric(_noise)) show_error($"{_GMFUNCTION_} :: _noise expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _noise);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _attempts, type: Int32
    if (!is_numeric(_attempts)) show_error($"{_GMFUNCTION_} :: _attempts expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _attempts);

    var __return_value__ = __procgen_poisson_noise(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_poisson_capacity (no wrapper is required)


/**
 * @param {Id.Buffer} _points
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _iterations
 * @returns {Real}
 */
function procgen_points_relax(_points, _offset, _count, _x, _y, _width, _height, _iterations)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _points, type: Buffer
    if (!buffer_exists(_points)) show_error($"{_GMFUNCTION_} :: _points expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_points), buffer_get_size(_points));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _iterations, type: Int32
    if (!is_numeric(_iterations)) show_error($"{_GMFUNCTION_} :: _iterations expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _iterations);

    var __return_value__ = __procgen_points_relax(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _points
 * @param {Real} _offset
 * @param {Real} _count
 * @returns {Real}
 */
function procgen_delaunay_create(_points, _offset, _count)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _points, type: Buffer
    if (!buffer_exists(_points)) show_error($"{_GMFUNCTION_} :: _points expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_points), buffer_get_size(_points));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __procgen_delaunay_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_delaunay_destroy (no wrapper is required)


/**
 * @param {Real} _delaunay
 * @returns {Struct.ProcGenDelaunayInfo}
 */
function procgen_delaunay_info(_delaunay)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_delaunay_info(_delaunay, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenDelaunayInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _delaunay
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_delaunay_read_triangles(_delaunay, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _delaunay, type: Int32
    if (!is_numeric(_delaunay)) show_error($"{_GMFUNCTION_} :: _delaunay expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _delaunay);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_delaunay_read_triangles(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _delaunay
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_delaunay_read_edges(_delaunay, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _delaunay, type: Int32
    if (!is_numeric(_delaunay)) show_error($"{_GMFUNCTION_} :: _delaunay expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _delaunay);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_delaunay_read_edges(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _delaunay
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_delaunay_read_hull(_delaunay, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _delaunay, type: Int32
    if (!is_numeric(_delaunay)) show_error($"{_GMFUNCTION_} :: _delaunay expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _delaunay);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_delaunay_read_hull(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _delaunay
 * @param {Real} _point
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_delaunay_read_neighbours(_delaunay, _point, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _delaunay, type: Int32
    if (!is_numeric(_delaunay)) show_error($"{_GMFUNCTION_} :: _delaunay expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _delaunay);

    // param: _point, type: Int32
    if (!is_numeric(_point)) show_error($"{_GMFUNCTION_} :: _point expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _point);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_delaunay_read_neighbours(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_delaunay_nearest (no wrapper is required)


// Skipping function procgen_delaunay_voronoi (no wrapper is required)


// Skipping function procgen_shape_create (no wrapper is required)


// Skipping function procgen_shape_destroy (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Id.Buffer} _points
 * @param {Real} _offset
 * @param {Real} _count
 * @returns {Real}
 */
function procgen_shape_add_path(_shape, _points, _offset, _count)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _points, type: Buffer
    if (!buffer_exists(_points)) show_error($"{_GMFUNCTION_} :: _points expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_points), buffer_get_size(_points));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _count, type: Int32
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _count);

    var __return_value__ = __procgen_shape_add_path(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_shape_clear (no wrapper is required)


/**
 * @param {Real} _a
 * @param {Real} _b
 * @param {Enum.ProcGenBoolean} _operation
 * @param {Enum.ProcGenFill} _fill
 * @returns {Real}
 */
function procgen_shape_boolean(_a, _b, _operation, _fill)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _a, type: Int32
    if (!is_numeric(_a)) show_error($"{_GMFUNCTION_} :: _a expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _a);

    // param: _b, type: Int32
    if (!is_numeric(_b)) show_error($"{_GMFUNCTION_} :: _b expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _b);

    // param: _operation, type: enum ProcGenBoolean

    if (!is_numeric(_operation)) show_error($"{_GMFUNCTION_} :: _operation expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _operation);

    // param: _fill, type: enum ProcGenFill

    if (!is_numeric(_fill)) show_error($"{_GMFUNCTION_} :: _fill expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _fill);

    var __return_value__ = __procgen_shape_boolean(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _shape
 * @param {Real} _delta
 * @param {Enum.ProcGenJoin} _join
 * @param {Enum.ProcGenEnd} _end
 * @param {Real} _miter_limit
 * @param {Real} _arc_tolerance
 * @returns {Real}
 */
function procgen_shape_offset(_shape, _delta, _join, _end, _miter_limit, _arc_tolerance)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _delta, type: Float64
    if (!is_numeric(_delta)) show_error($"{_GMFUNCTION_} :: _delta expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _delta);

    // param: _join, type: enum ProcGenJoin

    if (!is_numeric(_join)) show_error($"{_GMFUNCTION_} :: _join expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _join);

    // param: _end, type: enum ProcGenEnd

    if (!is_numeric(_end)) show_error($"{_GMFUNCTION_} :: _end expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _end);

    // param: _miter_limit, type: Float64
    if (!is_numeric(_miter_limit)) show_error($"{_GMFUNCTION_} :: _miter_limit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _miter_limit);

    // param: _arc_tolerance, type: Float64
    if (!is_numeric(_arc_tolerance)) show_error($"{_GMFUNCTION_} :: _arc_tolerance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _arc_tolerance);

    var __return_value__ = __procgen_shape_offset(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_shape_simplify (no wrapper is required)


/**
 * @param {Id.Buffer} _grid
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _value
 * @param {Real} _cell_size
 * @returns {Real}
 */
function procgen_shape_from_grid(_grid, _offset, _width, _height, _value, _cell_size)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _grid, type: Buffer
    if (!buffer_exists(_grid)) show_error($"{_GMFUNCTION_} :: _grid expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_grid), buffer_get_size(_grid));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _value, type: Int32
    if (!is_numeric(_value)) show_error($"{_GMFUNCTION_} :: _value expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _value);

    // param: _cell_size, type: Float64
    if (!is_numeric(_cell_size)) show_error($"{_GMFUNCTION_} :: _cell_size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _cell_size);

    var __return_value__ = __procgen_shape_from_grid(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_shape_path_count (no wrapper is required)


// Skipping function procgen_shape_path_size (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Real} _path
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_shape_read_path(_shape, _path, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _path, type: Int32
    if (!is_numeric(_path)) show_error($"{_GMFUNCTION_} :: _path expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _path);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_shape_read_path(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_shape_path_area (no wrapper is required)


// Skipping function procgen_shape_area (no wrapper is required)


/**
 * @param {Real} _shape
 * @returns {Struct.ProcGenBounds}
 */
function procgen_shape_bounds(_shape)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_shape_bounds(_shape, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenBounds_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function procgen_shape_contains (no wrapper is required)


// Skipping function procgen_shape_triangle_count (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Bool} _refine
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_shape_read_triangles(_shape, _refine, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _refine, type: Bool
    if (!is_bool(_refine)) show_error($"{_GMFUNCTION_} :: _refine expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _refine);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_shape_read_triangles(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _seed
 * @param {Struct.ProcGenCaveOptions} _options
 * @returns {Real}
 */
function procgen_cave(_out, _offset, _width, _height, _seed, _options)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _options, type: optional<struct ProcGenCaveOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2328801498) show_error($"{_GMFUNCTION_} :: _options expected ProcGenCaveOptions", true);
        __ProcGenCaveOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __procgen_cave(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _seed
 * @param {Real} _braid
 * @returns {Real}
 */
function procgen_maze(_out, _offset, _width, _height, _seed, _braid)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _braid, type: Float64
    if (!is_numeric(_braid)) show_error($"{_GMFUNCTION_} :: _braid expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _braid);

    var __return_value__ = __procgen_maze(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _seed
 * @param {Struct.ProcGenDungeonOptions} _options
 * @returns {Real}
 */
function procgen_dungeon_create(_width, _height, _seed, _options)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _seed, type: Float64
    if (!is_numeric(_seed)) show_error($"{_GMFUNCTION_} :: _seed expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _seed);

    // param: _options, type: optional<struct ProcGenDungeonOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 3062164321) show_error($"{_GMFUNCTION_} :: _options expected ProcGenDungeonOptions", true);
        __ProcGenDungeonOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __procgen_dungeon_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function procgen_dungeon_destroy (no wrapper is required)


/**
 * @param {Real} _dungeon
 * @returns {Struct.ProcGenDungeonInfo}
 */
function procgen_dungeon_info(_dungeon)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_dungeon_info(_dungeon, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenDungeonInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _dungeon
 * @param {Real} _room
 * @returns {Struct.ProcGenRoom}
 */
function procgen_dungeon_room(_dungeon, _room)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __procgen_dungeon_room(_dungeon, _room, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __ProcGenRoom_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _dungeon
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_dungeon_read_links(_dungeon, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _dungeon, type: Int32
    if (!is_numeric(_dungeon)) show_error($"{_GMFUNCTION_} :: _dungeon expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _dungeon);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_dungeon_read_links(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _dungeon
 * @param {Id.Buffer} _out
 * @param {Real} _offset
 * @returns {Real}
 */
function procgen_dungeon_read(_dungeon, _out, _offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _dungeon, type: Int32
    if (!is_numeric(_dungeon)) show_error($"{_GMFUNCTION_} :: _dungeon expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _dungeon);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __procgen_dungeon_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _grid
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _x
 * @param {Real} _y
 * @param {Bool} _diagonal
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function procgen_grid_distances(_grid, _offset, _width, _height, _x, _y, _diagonal, _out, _out_offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _grid, type: Buffer
    if (!buffer_exists(_grid)) show_error($"{_GMFUNCTION_} :: _grid expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_grid), buffer_get_size(_grid));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _x, type: Int32
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _x);

    // param: _y, type: Int32
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _y);

    // param: _diagonal, type: Bool
    if (!is_bool(_diagonal)) show_error($"{_GMFUNCTION_} :: _diagonal expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _diagonal);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __procgen_grid_distances(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _grid
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _value
 * @param {Enum.ProcGenAutotile} _mode
 * @param {Bool} _outside
 * @param {Id.Buffer} _out
 * @param {Real} _out_offset
 * @returns {Real}
 */
function procgen_grid_autotile(_grid, _offset, _width, _height, _value, _mode, _outside, _out, _out_offset)
{
    var __available__ = __GMProcGen_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _grid, type: Buffer
    if (!buffer_exists(_grid)) show_error($"{_GMFUNCTION_} :: _grid expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_grid), buffer_get_size(_grid));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _value, type: Int32
    if (!is_numeric(_value)) show_error($"{_GMFUNCTION_} :: _value expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _value);

    // param: _mode, type: enum ProcGenAutotile

    if (!is_numeric(_mode)) show_error($"{_GMFUNCTION_} :: _mode expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _mode);

    // param: _outside, type: Bool
    if (!is_bool(_outside)) show_error($"{_GMFUNCTION_} :: _outside expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _outside);

    // param: _out, type: Buffer
    if (!buffer_exists(_out)) show_error($"{_GMFUNCTION_} :: _out expected Id.Buffer", true);
    __GMProcGen_queue_buffer(buffer_get_address(_out), buffer_get_size(_out));

    // param: _out_offset, type: Int32
    if (!is_numeric(_out_offset)) show_error($"{_GMFUNCTION_} :: _out_offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _out_offset);

    var __return_value__ = __procgen_grid_autotile(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMProcGen_get_decoders()
{
    static __decoders__ = [
        __ProcGenPoint_decode,
        __ProcGenWfcOptions_decode,
        __ProcGenWfcInfo_decode,
        __ProcGenTileVariant_decode,
        __ProcGenDelaunayInfo_decode,
        __ProcGenBounds_decode,
        __ProcGenCaveOptions_decode,
        __ProcGenDungeonOptions_decode,
        __ProcGenDungeonInfo_decode,
        __ProcGenRoom_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMProcGen_is_available()
{
    static __available__ = extension_exists("GMProcGen");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export ProcGenError, ProcGenFormat, ProcGenNoise, ProcGenFractal, ProcGenRotation, ProcGenCellDistance, ProcGenCellReturn, ProcGenWarp, ProcGenWarpFractal, ProcGenWfcStatus, ProcGenWfcPick, ProcGenSide, ProcGenBoolean, ProcGenFill, ProcGenJoin, ProcGenEnd, ProcGenCell, ProcGenDungeon, ProcGenAutotile, ProcGenPoint, ProcGenWfcOptions, ProcGenWfcInfo, ProcGenTileVariant, ProcGenDelaunayInfo, ProcGenBounds, ProcGenCaveOptions, ProcGenDungeonOptions, ProcGenDungeonInfo, ProcGenRoom, procgen_checksum, procgen_noise_set_type, procgen_noise_set_rotation, procgen_noise_set_fractal, procgen_noise_set_cellular, procgen_noise_set_warp, procgen_noise_set_warp_fractal, procgen_noise_warp2, procgen_noise_warp3, procgen_noise_fill2, procgen_noise_fill3, procgen_colour_ramp, procgen_wfc_create_overlapping, procgen_tileset_add, procgen_tileset_variant, procgen_wfc_set_pick, procgen_wfc_info, procgen_wfc_read, procgen_wfc_read_options, procgen_wfc_read_blend, procgen_poisson, procgen_poisson_noise, procgen_points_relax, procgen_delaunay_create, procgen_delaunay_info, procgen_delaunay_read_triangles, procgen_delaunay_read_edges, procgen_delaunay_read_hull, procgen_delaunay_read_neighbours, procgen_shape_add_path, procgen_shape_boolean, procgen_shape_offset, procgen_shape_from_grid, procgen_shape_read_path, procgen_shape_bounds, procgen_shape_read_triangles, procgen_cave, procgen_maze, procgen_dungeon_create, procgen_dungeon_info, procgen_dungeon_room, procgen_dungeon_read_links, procgen_dungeon_read, procgen_grid_distances, procgen_grid_autotile
