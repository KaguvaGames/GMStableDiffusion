var _gw = display_get_gui_width(), _gh = display_get_gui_height(), _cx = 24, _cy = 72;
draw_clear(SD_COL_BG);
draw_set_colour(SD_COL_PANEL);
draw_rectangle(0, 0, _gw, 52, false);
sd_demo_text(20, 26, "Draw your own item", SD_COL_TEXT, 1.4, fa_left, fa_middle);
sd_demo_text(_gw - 150, 26, string(fps) + " fps", SD_COL_DIM, 1, fa_right, fa_middle);
if (sd_demo_button(_gw - 134, 8, 120, 36, "Sketchbook", false, state != "working")) { room_goto(rm_sd_book); exit; }

if (state == "unsupported" || state == "missing")
{
    var _f = sd_demo_models_folder(), _text = state == "unsupported" ? "GMStableDiffusion does not run here: " + (sd_last_error() ?? "its library was not loaded")
        : "No model found. Put at least one of these sets in this folder and start again:\n\n" + _f
        + "\n\n  sdxs-512-q8.gguf   (651 MB, fastest, only from words)\n\n  sd15-q8.gguf + lcm-lora-sd15.safetensors + taesd.safetensors   (1.8 GB, better, starts from your drawing)\n\nWhere to get them, and what their licences allow: docs/MODELS.md";
    sd_demo_text(40, 120, _text, SD_COL_TEXT, 1.2);
    if (state == "missing" && sd_demo_button(40, 420, 260, 44, "Copy the folder's name")) clipboard_set_text(_f);
    exit;
}

// ----- the drawing
if (!surface_exists(canvas)) { canvas = surface_create(size, size); surface_set_target(canvas); draw_clear(c_white); surface_reset_target(); drawn = false; }
draw_surface(canvas, _cx, _cy);
var _mx = sd_demo_mx() - _cx, _my = sd_demo_my() - _cy;
if (device_mouse_check_button(0, mb_left))
{
    if (last_x < 0 && point_in_rectangle(_mx, _my, 0, 0, size, size) && device_mouse_check_button_pressed(0, mb_left)) { last_x = _mx; last_y = _my; }
    if (last_x >= 0) { stroke(last_x, last_y, _mx, _my, colours[colour], brush); last_x = _mx; last_y = _my; }
}
else last_x = -1;
for (var _i = 0; _i < array_length(colours); _i++)
{
    var _x = _cx + _i * 40;
    draw_set_colour(_i == colour ? SD_COL_TEXT : SD_COL_ROW);
    draw_rectangle(_x, _cy + size + 10, _x + 34, _cy + size + 44, false);
    draw_set_colour(colours[_i]);
    draw_rectangle(_x + 3, _cy + size + 13, _x + 31, _cy + size + 41, false);
    if (sd_demo_in(_x, _cy + size + 10, 34, 34) && device_mouse_check_button_pressed(0, mb_left)) colour = _i;
}
var _sizes = [8, 24, 64];
for (var _i = 0; _i < 3; _i++) if (sd_demo_button(_cx + _i * 64, _cy + size + 54, 58, 34, ["Thin", "Mid", "Wide"][_i], brush == _sizes[_i])) brush = _sizes[_i];
if (sd_demo_button(_cx + size - 106, _cy + size + 54, 106, 34, "Clear")) { surface_free(canvas); canvas = -1; }

// ----- the words
var _wx = _cx + size + 24, _ww = 300, _y = _cy;
for (var _i = 0; _i < array_length(kinds); _i++)
    if (sd_demo_button(_wx + (_i mod 2) * (_ww / 2 + 3), _y + (_i div 2) * 40, _ww / 2 - 3, 34, kinds[_i][0], item == _i)) item = _i;
_y += 172;
for (var _i = 0; _i < 3; _i++) if (sd_demo_button(_wx + _i * (_ww / 3 + 1), _y, _ww / 3 - 4, 34, styles[_i][0], style == _i)) style = _i;
_y += 52;
words = string_copy(keyboard_string, 1, 60);
sd_demo_text(_wx, _y, "More words (just type)", SD_COL_DIM, 0.9);
draw_set_colour(SD_COL_ROW);
draw_rectangle(_wx, _y + 20, _wx + _ww, _y + 72, false);
draw_set_colour(SD_COL_TEXT);
draw_set_font(fnt_sd);
draw_text_ext_transformed(_wx + 8, _y + 22, words + ((current_time div 500) mod 2 == 0 ? "|" : ""), 50, (_ww - 16) / SD_FONT, SD_FONT, SD_FONT, 0);
_y += 88;
sd_demo_text(_wx, _y, "Stay close to the drawing: " + string(round(keep * 100)) + "%", SD_COL_DIM, 0.9);
draw_set_colour(SD_COL_ROW);
draw_rectangle(_wx, _y + 24, _wx + _ww, _y + 36, false);
draw_set_colour(SD_COL_ON);
draw_rectangle(_wx, _y + 24, _wx + _ww * keep, _y + 36, false);
draw_circle(_wx + _ww * keep, _y + 30, 10, false);
if (device_mouse_check_button(0, mb_left) && sd_demo_in(_wx - 10, _y + 14, _ww + 20, 34)) keep = clamp((sd_demo_mx() - _wx) / _ww, 0, 1);
_y += 56;
if (state == "working") { if (sd_demo_button(_wx, _y, _ww, 48, "Stop", true, true, SD_COL_RED)) sd_job_cancel(job); }
else
{
    if (sd_demo_button(_wx, _y, _ww, 48, "Make my drawing real", true, state == "ready" && models[model_index].from_drawing)) make(true);
    if (!models[model_index].from_drawing) sd_demo_text(_wx + _ww / 2, _y + 40, "this model works only from words", SD_COL_DIM, 0.8, fa_center, fa_middle);
    if (sd_demo_button(_wx, _y + 56, _ww, 36, "Only from the words", false, state == "ready")) make(false);
}
_y += 104;
if (array_length(models) > 1 && sd_demo_button(_wx, _y, _ww, 34, "Model: " + models[model_index].name, false, state != "working" && state != "loading"))
{
    choose_for_me = false;
    model_index = (model_index + 1) mod array_length(models);
    load();
}

// ----- the result
var _rx = _wx + _ww + 24, _rs = min(400, _gw - _rx - 24);
draw_set_colour(SD_COL_ROW);
draw_roundrect_ext(_rx, _cy, _rx + _rs, _cy + _rs, 16, 16, false);
if (state == "working")
{
    if (progress != undefined && progress.preview_serial > 0 && surface_exists(preview)) draw_surface_stretched(preview, _rx + 8, _cy + 8, _rs - 16, _rs - 16);
    var _p = progress == undefined ? 0 : progress.progress;
    draw_set_colour(SD_COL_PANEL);
    draw_rectangle(_rx + 20, _cy + _rs - 36, _rx + _rs - 20, _cy + _rs - 20, false);
    draw_set_colour(SD_COL_ON);
    draw_rectangle(_rx + 20, _cy + _rs - 36, _rx + 20 + (_rs - 40) * _p, _cy + _rs - 20, false);
    sd_demo_text(_rx + _rs / 2, _cy + _rs - 56, progress == undefined ? "waiting" : progress.stage + (progress.steps > 1 ? " " + string(progress.step) + "/" + string(progress.steps) : ""), SD_COL_TEXT, 1, fa_center, fa_middle);
    draw_sprite_ext(__sd_demo_spinner(), 0, _rx + _rs - 30, _cy + 30, 1, 1, -current_time / 3, c_white, 1);
}
else if (shown >= 0) draw_sprite_stretched(items[shown].sprite, 0, _rx + 8, _cy + 8, _rs - 16, _rs - 16);
else sd_demo_text(_rx + _rs / 2, _cy + _rs / 2, state == "loading" ? "Loading the model..." : "Your item", SD_COL_DIM, 1.1, fa_center, fa_middle);

// ----- the bag
var _slot = 72, _cols = max(1, _rs div (_slot + 8)), _by = _cy + _rs + 20;
sd_demo_text(_rx, _by, "Your bag", SD_COL_DIM, 0.9);
for (var _i = 0; _i < _cols * 2; _i++)
{
    var _x = _rx + (_i mod _cols) * (_slot + 8), _yy = _by + 22 + (_i div _cols) * (_slot + 8), _n = array_length(items) - 1 - _i;
    draw_set_colour(_n >= 0 && _n == shown ? SD_COL_ON : SD_COL_PANEL);
    draw_roundrect_ext(_x, _yy, _x + _slot, _yy + _slot, 10, 10, false);
    if (_n < 0) continue;
    draw_sprite_stretched(items[_n].sprite, 0, _x + 4, _yy + 4, _slot - 8, _slot - 8);
    if (sd_demo_in(_x, _yy, _slot, _slot) && device_mouse_check_button_released(0, mb_left)) shown = _n;
}
draw_set_colour(c_white);
sd_demo_text(20, _gh - 24, note, state == "failed" ? SD_COL_RED : SD_COL_DIM, 1, fa_left, fa_middle);
