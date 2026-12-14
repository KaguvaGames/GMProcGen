// Autotest: a warped map; two halves filled on their own must equal the whole
warp = 1;
refill();
var _n = PG_NOISE_CELLS, _whole = procgen_checksum(values, 0, _n * _n * 4);
var _half = procgen_buffer_create(_n * _n * 4);
procgen_noise_fill2(noise, _half, 0, ProcGenFormat.F32, view_x, view_y, 1, 1, _n, _n div 2);
procgen_noise_fill2(noise, _half, _n * (_n div 2) * 4, ProcGenFormat.F32, view_x, view_y + _n div 2, 1, 1, _n, _n div 2);
pg_page_check("noise page: two strips make the same map", procgen_checksum(_half, 0, _n * _n * 4) == _whole);
buffer_delete(_half);
pg_say(fill_text);
