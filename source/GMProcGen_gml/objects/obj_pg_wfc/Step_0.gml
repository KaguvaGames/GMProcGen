if (wfc <= 0) exit;
if (info.status == ProcGenWfcStatus.Contradiction) { map_seed++; procgen_wfc_reset(wfc, map_seed); }
if (info.status != ProcGenWfcStatus.Done)
{
    var _t0 = get_timer();
    procgen_wfc_step(wfc, speeds[pace]);
    work_us += get_timer() - _t0;
    info = procgen_wfc_info(wfc);
    procgen_wfc_read_blend(wfc, picture.pixels, 0);
    picture.changed();
}
