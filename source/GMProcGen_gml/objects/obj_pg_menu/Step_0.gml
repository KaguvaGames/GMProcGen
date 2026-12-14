// number keys open a page
for (var _i = 0; _i < array_length(pages); _i++) if (keyboard_check_pressed(ord(string(_i + 1))) && global.pg_ok) room_goto(pages[_i][1]);
