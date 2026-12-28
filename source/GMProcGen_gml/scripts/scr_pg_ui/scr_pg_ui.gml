// GMProcGen demo: small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro PG_COL_PANEL    make_colour_rgb(36, 40, 50)
#macro PG_COL_BTN      make_colour_rgb(52, 58, 72)
#macro PG_COL_BTN_HOT  make_colour_rgb(70, 80, 100)
#macro PG_COL_ACCENT   make_colour_rgb(240, 190, 80)
#macro PG_COL_TEXT     make_colour_rgb(230, 232, 238)
#macro PG_COL_DIM      make_colour_rgb(140, 146, 160)
#macro PG_COL_OK       make_colour_rgb(110, 220, 120)
#macro PG_COL_BAD      make_colour_rgb(255, 100, 90)

// The Autotest build configuration (Igor -- <target> ... config Autotest) runs the self-test without an environment
// variable: the browser has none.
#macro PG_AUTOTEST_BUILD false
#macro Autotest:PG_AUTOTEST_BUILD true

#macro PG_LOG_FILE "gmprocgen_autotest_log.txt"

/// Text for the demo's built-in font, which only has ASCII glyphs: other characters are shown as \uXXXX.
function pg_display(_s)
{
    _s = string(_s);
    var _n = string_length(_s), _out = "";
    for (var _i = 1; _i <= _n; _i++)
    {
        var _c = string_char_at(_s, _i), _o = ord(_c);
        if (_o > 126 || _o < 32)
        {
            var _h = string_lower(string(ptr(_o)));
            _c = "\u" + string_copy(_h, string_length(_h) - 3, 4);
        }
        _out += _c;
    }
    return _out;
}

/// Cuts `_s` to fit `_w` pixels, with "..."
function pg_fit(_s, _w)
{
    if (string_width(_s) <= _w) return _s;
    var _n = string_length(_s);
    while (_n > 1 && string_width(string_copy(_s, 1, _n) + "...") > _w) _n--;
    return string_copy(_s, 1, _n) + "...";
}

function pg_ui_text(_x, _y, _text, _col = PG_COL_TEXT, _halign = fa_left)
{
    draw_set_halign(_halign);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text(_x, _y, _text);
    draw_set_halign(fa_left);
}

/// Wrapped text; returns the y below it
function pg_ui_para(_x, _y, _text, _w, _col = PG_COL_DIM)
{
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(_col);
    draw_text_ext(_x, _y, _text, 20, _w);
    return _y + string_height_ext(_text, 20, _w);
}

function pg_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(PG_COL_PANEL);
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);
}

/// A button; returns true on the frame it is clicked. `_on` draws it highlighted.
function pg_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
    var _hot = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);
    draw_set_colour(_on ? PG_COL_ACCENT : (_hot ? PG_COL_BTN_HOT : PG_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    pg_ui_text(_x + _w / 2, _y + (_h - string_height("A")) / 2, _label, _on ? c_black : PG_COL_TEXT, fa_center);
    return _hot && mouse_check_button_pressed(mb_left);
}

/// Label / value rows; returns the y after the last row. `_rows`: array of [label, value(, colour)].
function pg_ui_rows(_x, _y, _rows, _label_w = 190, _value_w = 900)
{
    for (var _i = 0; _i < array_length(_rows); _i++)
    {
        var _s = string(_rows[_i][1]);
        var _col = (array_length(_rows[_i]) > 2) ? _rows[_i][2] : PG_COL_TEXT;
        pg_ui_text(_x, _y, _rows[_i][0], PG_COL_DIM);
        pg_ui_text(_x + _label_w, _y, (_s == "") ? "-" : pg_fit(pg_display(_s), _value_w), (_s == "") ? PG_COL_DIM : _col);
        _y += 22;
    }
    return _y;
}

/// Title and help line, common to every demo page
function pg_draw_header(_title, _help, _accent = PG_COL_ACCENT, _dim = PG_COL_DIM)
{
    pg_ui_text(24, 14, _title, _accent);
    pg_ui_text(24, 38, _help, _dim);
    if (os_type == os_ios || os_type == os_android)   // no ESC key there: a button
    {
        var _bx = display_get_gui_width() - 190;
        draw_set_alpha(0.25);
        draw_roundrect(_bx, 4, _bx + 182, 50, false);
        draw_set_alpha(1);
        pg_ui_text(_bx + 91, 14, "Back to menu", _dim, fa_center);
        if (mouse_check_button_pressed(mb_left) && point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _bx, 0, _bx + 190, 54)) room_goto(rm_pg_menu);
    }
    else pg_ui_text(display_get_gui_width() - 24, 14, "ESC: back to the menu", _dim, fa_right);
}

/// Sets the footer message (red when `_bad`)
function pg_say(_text, _bad = false)
{
    global.pg_last_message = _text;
    global.pg_last_bad = _bad;
}

/// "Ok" or the last error, for the footer after a call
function pg_last()
{
    return pg_error_name(procgen_last_error_code()) + ((procgen_last_error() != "") ? ": " + procgen_last_error() : "");
}

/// A button that steps through `_names` (the right mouse button goes back). Returns the new number.
function pg_ui_cycle(_x, _y, _w, _label, _names, _value)
{
    var _n = array_length(_names);
    var _hot = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + 30);
    if (pg_ui_button(_x, _y, _w, 30, _label + ": " + _names[_value])) return (_value + 1) mod _n;
    if (_hot && mouse_check_button_pressed(mb_right)) return (_value + _n - 1) mod _n;
    return _value;
}

/// "- value +" buttons. Returns the new value.
function pg_ui_number(_x, _y, _w, _label, _value, _step, _low, _high, _decimals = 0)
{
    if (pg_ui_button(_x, _y, 34, 30, "-")) _value -= _step;
    if (pg_ui_button(_x + _w - 34, _y, 34, 30, "+")) _value += _step;
    _value = clamp(_value, _low, _high);
    pg_ui_text(_x + _w / 2, _y + 7, _label + ": " + string_format(_value, 1, _decimals), PG_COL_TEXT, fa_center);
    return _value;
}

/// A picture made of a buffer of RGBA pixels. Change .pixels, then call changed().
function pg_picture(_width, _height) constructor
{
    wide = _width;
    high = _height;
    pixels = procgen_buffer_create(_width * _height * 4);
    surface = -1;
    stale = true;
    static changed = function() { stale = true; };
    static show = function(_x, _y, _scale)
    {
        if (stale || !surface_exists(surface)) { surface = procgen_surface_update(surface, pixels, wide, high); stale = false; }
        gpu_set_tex_filter(false);
        draw_surface_ext(surface, _x, _y, _scale, _scale, 0, c_white, 1);
    };
    static free = function()
    {
        if (surface_exists(surface)) surface_free(surface);
        buffer_delete(pixels);
    };
}

/// A colour as the 32-bit pixel of an opaque RGBA picture
function pg_pixel(_colour) { return _colour + 255 * 16777216; }

/// ProcGenError value -> its name
function pg_error_name(_code)
{
    var _names = ["Ok", "InvalidHandle", "InvalidArgument", "BufferTooSmall", "OutOfRange", "NotFound", "Contradiction", "WrongState", "TooLarge", "OutOfMemory", "Internal"];
    return (_code <= 0 && _code >= -10) ? _names[-_code] : string(_code);
}

/// Milliseconds with two decimals since `_t0` (get_timer)
function pg_ms(_t0) { return string_format((get_timer() - _t0) / 1000, 1, 2) + " ms"; }

/// Autotest: one named result of a page
function pg_page_check(_name, _pass, _detail = "")
{
    global.pg_autotest_log((_pass ? "PASS " : "FAIL ") + _name + (_pass ? "" : "  (" + string(_detail) + ")"));
    if (!_pass) with (obj_pg_app) autotest_failed++;
}
