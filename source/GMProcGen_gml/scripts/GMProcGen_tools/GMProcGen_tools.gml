// GMProcGen helpers written in GML. Part of the extension: copy this script with GMProcGen_API and ExtensionCore_api.
//
// Buffers: GMProcGen writes straight into a buffer's memory, which does not move GameMaker's "used size" of the buffer.
// buffer_copy, buffer_save and buffer_md5 only see the used size, so make output buffers with procgen_buffer_create
// (filled with zeros: the used size is the whole size from the start).

/// @func procgen_buffer_create(size)
/// @desc A fixed buffer of `size` bytes, filled with zeros, ready to receive GMProcGen output.
/// @param {Real} size bytes
/// @returns {Id.Buffer}
function procgen_buffer_create(_size)
{
    _size = max(1, _size);
    var _b = buffer_create(_size, buffer_fixed, 1);
    buffer_fill(_b, 0, buffer_u8, 0, _size);
    return _b;
}

/// @func procgen_points_buffer(values)
/// @desc A new buffer of points from an array [x0, y0, x1, y1...]. The number of points is array_length(values) div 2.
/// @param {Array<Real>} values
/// @returns {Id.Buffer}
function procgen_points_buffer(_values)
{
    var _n = array_length(_values);
    var _b = procgen_buffer_create(_n * 4);
    for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_f32, _values[_i]);
    buffer_seek(_b, buffer_seek_start, 0);
    return _b;
}

/// @func procgen_ramp_create(stops)
/// @desc A new buffer of colour stops for procgen_colour_ramp. stops: an array of [position, colour] or
///       [position, colour, alpha], in rising order. The number of stops is array_length(stops).
/// @param {Array<Array<Real>>} stops
/// @returns {Id.Buffer}
function procgen_ramp_create(_stops)
{
    var _n = array_length(_stops);
    var _b = procgen_buffer_create(_n * 8);
    for (var _i = 0; _i < _n; _i++)
    {
        var _s = _stops[_i], _c = _s[1];
        var _a = (array_length(_s) > 2) ? _s[2] : 1;
        buffer_write(_b, buffer_f32, _s[0]);
        buffer_write(_b, buffer_u8, colour_get_red(_c));
        buffer_write(_b, buffer_u8, colour_get_green(_c));
        buffer_write(_b, buffer_u8, colour_get_blue(_c));
        buffer_write(_b, buffer_u8, round(_a * 255));
    }
    buffer_seek(_b, buffer_seek_start, 0);
    return _b;
}

/// @func procgen_surface_update(surface, pixels, width, height)
/// @desc Puts width * height RGBA pixels (from procgen_noise_fill2 with ProcGenFormat.Rgba8, procgen_colour_ramp,
///       procgen_wfc_read of colours...) on a surface. Makes the surface when it does not exist (pass -1 the first
///       time) or has another size. Returns the surface: keep it for the next call, and free it when done.
/// @param {Id.Surface} surface
/// @param {Id.Buffer} pixels
/// @param {Real} width
/// @param {Real} height
/// @returns {Id.Surface}
function procgen_surface_update(_surface, _pixels, _width, _height)
{
    if (surface_exists(_surface) && (surface_get_width(_surface) != _width || surface_get_height(_surface) != _height)) surface_free(_surface);
    if (!surface_exists(_surface)) _surface = surface_create(_width, _height);
    buffer_set_surface(_pixels, _surface, 0);
    return _surface;
}

/// @func procgen_sprite_pixels(sprite, subimage)
/// @desc A new buffer with the pixels of a sprite (buffer_u32 each, row by row): the example for
///       procgen_wfc_create_overlapping. Its size is sprite_get_width * sprite_get_height pixels.
/// @param {Asset.GMSprite} sprite
/// @param {Real} subimage
/// @returns {Id.Buffer}
function procgen_sprite_pixels(_sprite, _subimage)
{
    var _w = sprite_get_width(_sprite), _h = sprite_get_height(_sprite);
    var _surface = surface_create(_w, _h);
    surface_set_target(_surface);
    draw_clear_alpha(c_black, 0);
    gpu_push_state();
    gpu_set_blendenable(false);
    draw_sprite_ext(_sprite, _subimage, sprite_get_xoffset(_sprite), sprite_get_yoffset(_sprite), 1, 1, 0, c_white, 1);
    gpu_pop_state();
    surface_reset_target();
    var _b = procgen_buffer_create(_w * _h * 4);
    buffer_get_surface(_b, _surface, 0);
    surface_free(_surface);
    return _b;
}

/// @func procgen_shape_vertex_buffer(shape, colour, alpha, refine)
/// @desc A frozen vertex buffer with the triangles of a shape, for vertex_submit(vb, pr_trianglelist, -1) with
///       GameMaker's default shader. Texture coordinates are the point's own x and y, so a shader can tile a texture.
///       Returns -1 for a shape without area. Delete it with vertex_delete_buffer.
/// @param {Real} shape
/// @param {Constant.Colour} colour
/// @param {Real} [alpha]
/// @param {Bool} [refine]
/// @returns {Id.VertexBuffer}
function procgen_shape_vertex_buffer(_shape, _colour, _alpha = 1, _refine = false)
{
    var _n = procgen_shape_triangle_count(_shape, _refine);
    if (_n <= 0) return -1;
    var _data = procgen_buffer_create(_n * 24);
    procgen_shape_read_triangles(_shape, _refine, _data, 0);
    var _vb = vertex_create_buffer();
    vertex_begin(_vb, procgen_vertex_format());
    for (var _i = 0; _i < _n * 24; _i += 8)
    {
        var _x = buffer_peek(_data, _i, buffer_f32), _y = buffer_peek(_data, _i + 4, buffer_f32);
        vertex_position_3d(_vb, _x, _y, 0);
        vertex_colour(_vb, _colour, _alpha);
        vertex_texcoord(_vb, _x, _y);
    }
    vertex_end(_vb);
    vertex_freeze(_vb);
    buffer_delete(_data);
    return _vb;
}

/// @func procgen_vertex_format()
/// @desc The vertex format of procgen_shape_vertex_buffer: position (3D), colour, texture coordinates.
/// @returns {Id.VertexFormat}
function procgen_vertex_format()
{
    static _format = -1;
    if (_format == -1)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    return _format;
}

// ---------------------------------------------------------------------------------------------------------------------
// HTML5: buffer_read(buffer_string) stops at the buffer's used size, and bytes written by JavaScript do not move it.
// Filling ExtensionCore's shared return buffer once makes its used size its full size, so strings in returned structs
// (procgen_tileset_variant) can be read. Runs once at game start.
// ---------------------------------------------------------------------------------------------------------------------
if (os_browser != browser_not_a_browser && extension_exists("GMProcGen"))
{
    var _pg_ret = __ext_core_get_ret_buffer();
    buffer_fill(_pg_ret, 0, buffer_u8, 0, buffer_get_size(_pg_ret));
}
