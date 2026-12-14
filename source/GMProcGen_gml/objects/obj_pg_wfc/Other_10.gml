// Autotest: finish the picture at once and check it has no open cell
pace = 3;
procgen_wfc_run(wfc, 20);
info = procgen_wfc_info(wfc);
procgen_wfc_read_blend(wfc, picture.pixels, 0);
picture.changed();
pg_page_check("wfc page: finished", info.status == ProcGenWfcStatus.Done && info.open_cells == 0, info);
pg_say($"{info.patterns} patterns, {info.steps} choices, {info.backtracks} taken back");
