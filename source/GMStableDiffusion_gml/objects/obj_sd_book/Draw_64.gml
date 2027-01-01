var _gw = display_get_gui_width(), _gh = display_get_gui_height();
draw_clear(#1a1420);
if (film != undefined)
{
    if (!film.clean) { film.frame(); exit; }
    // the clean film (no words): 1920 x 1080, in its own surface
    if (!surface_exists(film_surface)) film_surface = surface_create(PROMO_W, PROMO_H);
    surface_set_target(film_surface);
    draw_clear(#1a1420);
    film.frame();
    surface_reset_target();
    var _fk = min(_gw / PROMO_W, _gh / PROMO_H);
    draw_surface_ext(film_surface, (_gw - PROMO_W * _fk) / 2, (_gh - PROMO_H * _fk) / 2, _fk, _fk, 0, c_white, 1);
    exit;
}

var _k = min(_gw / 1280, _gh / 720), _w = 1280 * _k, _h = 720 * _k, _x = (_gw - _w) / 2, _y = (_gh - _h) / 2, _mx = sd_demo_mx(), _my = sd_demo_my();
if (!surface_exists(canvas)) { new_canvas(); dab = 0; }
draw_more(max(1, array_length(dabs) div 100));
// the steps of the painting replace each other as they arrive
var _arrived = array_length(shots);
if (now + 1 < _arrived)
{
    come += delta_time / 1000000 / (now == -1 ? 1.2 : 0.5);
    if (come >= 1) { come = 0; now++; }
}
var _bar = _gh - 74, _busy = state == "working";
compare = now >= 0 && !_busy && device_mouse_check_button(0, mb_right);
if (compare) sd_book_draw_sheet(_x, _y, _w, _h, canvas, false);
else sd_book_draw_sheet(_x, _y, _w, _h, now < 0 ? canvas : shots[now], now >= 0, now + 1 < _arrived ? shots[now + 1] : -1, true, come, now < 0 ? 0.8 : 0.15);
if (now >= 0 && !compare) sd_book_draw_photo(canvas, _x + 140 * _k, _bar - 74 * _k, 200 * _k, 4);
if (dab > 0 && dab < array_length(dabs)) sd_book_draw_crayon(_x + dabs[dab - 1].x * _w / BOOK_W, _y + dabs[dab - 1].y * _h / BOOK_H, dabs[dab - 1].colour, _k);

// ----- the player's hand
var _on_sheet = _my > 60 && _my < _bar - 8 && !_busy && dab >= array_length(dabs) && state != "missing" && state != "unsupported";
if (device_mouse_check_button(0, mb_left) && (last_x >= 0 || (_on_sheet && device_mouse_check_button_pressed(0, mb_left))))
{
    if (last_x < 0 && now >= 0) forget_shots();         // back to the drawing
    var _cx = (_mx - _x) * BOOK_W / _w, _cy = (_my - _y) * BOOK_H / _h;
    if (last_x < 0) { last_x = _cx; last_y = _cy; }
    sd_book_draw_dabs(canvas, [{ x: last_x, y: last_y }, { colour: colours[colour], width: brush, x: _cx, y: _cy, first: false }], 1, 2);
    last_x = _cx;
    last_y = _cy;
}
else last_x = -1;

// ----- top: the examples
draw_set_alpha(0.72);
draw_set_colour(#1a1420);
draw_rectangle(0, 0, _gw, 52, false);
draw_set_alpha(1);
var _bx = 14;
for (var _i = 0; _i < array_length(scenes); _i++)
{
    var _bw = 40 + string_length(scenes[_i].name) * 9;
    if (sd_demo_button(_bx, 9, _bw, 34, scenes[_i].name, scene == _i, !_busy)) start_scene(_i);
    _bx += _bw + 8;
}
if (sd_demo_button(_gw - 124, 9, 110, 34, "Items", false, !_busy)) room_goto(rm_sd_draw);
if (sd_demo_button(_gw - 356, 9, 108, 34, "Pages", false, !_busy)) room_goto(rm_sd_promo);
if (sd_demo_button(_gw - 240, 9, 108, 34, "Clear", false, !_busy)) { forget_shots(); new_canvas(); dabs = []; dab = 0; strength = 0.66; grain = 0.35; }

// ----- bottom: crayons, words, the button
draw_set_alpha(0.80);
draw_set_colour(#1a1420);
draw_rectangle(0, _bar, _gw, _gh, false);
draw_set_alpha(1);
if (state == "missing" || state == "unsupported")
{
    sd_demo_text(16, _bar + 12, state == "missing" ? "No model found. docs/MODELS.md says which files to put in this folder:" : "GMStableDiffusion does not run here: " + (sd_last_error() ?? "its library was not loaded"));
    if (state == "missing") sd_demo_text(16, _bar + 40, sd_demo_models_folder(), SD_COL_DIM);
    exit;
}
for (var _i = 0; _i < array_length(colours); _i++)
{
    var _px = 26 + (_i mod 7) * 32, _py = _bar + 20 + (_i div 7) * 32;
    draw_set_colour(_i == colour ? c_white : #4a4152);
    draw_circle(_px, _py, 14, false);
    draw_set_colour(colours[_i]);
    draw_circle(_px, _py, 11, false);
    if (point_distance(_mx, _my, _px, _py) < 15 && device_mouse_check_button_pressed(0, mb_left)) colour = _i;
}
var _sizes = [16, 34, 60, 100];
for (var _i = 0; _i < 4; _i++)
{
    var _px = 262 + _i * 38;
    draw_set_colour(brush == _sizes[_i] ? SD_COL_ON : SD_COL_BTN);
    draw_circle(_px, _bar + 37, 17, false);
    draw_set_colour(c_white);
    draw_circle(_px, _bar + 37, 3 + _i * 3.4, false);
    if (point_distance(_mx, _my, _px, _bar + 37) < 18 && device_mouse_check_button_pressed(0, mb_left)) brush = _sizes[_i];
}
keyboard_string = string_copy(keyboard_string, 1, 140);
var _tw = _gw - 420 - 190;
draw_set_colour(SD_COL_ROW);
draw_roundrect_ext(414, _bar + 8, 414 + _tw, _bar + 50, 10, 10, false);
draw_set_font(fnt_sd);
var _s = min(1, (_tw - 24) / max(1, string_width(keyboard_string + "|") * SD_FONT));
sd_demo_text(424, _bar + 29, keyboard_string + ((current_time div 500) mod 2 == 0 ? "|" : ""), SD_COL_TEXT, _s, fa_left, fa_middle);
var _under = _busy && progress != undefined ? $"{progress.stage} {progress.step} of {progress.steps}" : (now >= 0 ? note + ". Right button: the drawing. Draw on: change it" : note + ". Draw, or type what it is");
sd_demo_text(418, _bar + 62, _under, state == "failed" ? SD_COL_RED : SD_COL_DIM, 0.8, fa_left, fa_middle);
if (_busy) { if (sd_demo_button(_gw - 180, _bar + 10, 166, 54, "Stop", true, true, SD_COL_RED)) sd_job_cancel(job); }
else if (sd_demo_button(_gw - 180, _bar + 10, 166, 54, "Paint it", true, state == "ready", #c8641e)) paint(keyboard_string);
