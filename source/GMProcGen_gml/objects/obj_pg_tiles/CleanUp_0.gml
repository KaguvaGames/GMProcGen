if (wfc > 0) procgen_wfc_destroy(wfc);
if (tileset > 0) procgen_tileset_destroy(tileset);
buffer_delete(cells);
buffer_delete(choices_left);
