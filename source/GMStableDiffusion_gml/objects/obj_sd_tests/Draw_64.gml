var _gh = display_get_gui_height(), _gw = display_get_gui_width();
draw_clear(SD_COL_BG);
draw_set_colour(SD_COL_PANEL);
draw_rectangle(0, 0, _gw, 52, false);
sd_demo_text(20, 26, "Tests: " + string(passed) + " passed, " + string(failed) + " failed, " + string(skipped) + " skipped", failed > 0 ? SD_COL_RED : SD_COL_GOOD, 1.3, fa_left, fa_middle);
draw_sprite_ext(__sd_demo_spinner(), 0, _gw - 30, 26, 1, 1, -current_time / 3, c_white, 1);
var _n = array_length(lines), _rows = floor((_gh - 70) / 20), _first = max(0, _n - _rows);
for (var _i = _first; _i < _n; _i++)
{
    var _s = lines[_i];
    sd_demo_text(20, 60 + (_i - _first) * 20, _s, string_pos("FAIL", _s) == 1 ? SD_COL_RED : (string_pos("PASS", _s) == 1 ? SD_COL_DIM : SD_COL_TEXT), 0.85);
}
