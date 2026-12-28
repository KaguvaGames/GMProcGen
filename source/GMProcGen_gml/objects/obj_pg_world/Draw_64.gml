if (show != "") exit;
pg_draw_header("Worlds", "One number, one world: the same on every device. SPACE: the next one", #8a3d00, #20303c); // dark: behind them is the sky
var _w = island.now;
pg_ui_text(24, 70, $"World {_w.world_seed}", #8a3d00);
pg_ui_text(24, 94, $"{island.triangle_count} triangles, {array_length(_w.trees)} trees, {array_length(_w.houses)} houses", #20303c);
pg_ui_text(24, 118, $"196,608 noise values in {string_format(_w.noise_ms, 1, 1)} ms, the whole world in {string_format(_w.make_ms, 1, 0)} ms (most of it in GML)", #20303c);
if (pg_ui_button(24, 146, 180, 36, "Next world")) next();
