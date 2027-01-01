var _gw = display_get_gui_width(), _gh = display_get_gui_height();
draw_clear(#120c10);
if (state == "ready" && !started) { started = true; page.start(); }
for (var _i = array_length(retry) - 1; _i >= 0; _i--) if (current_time >= retry[_i].retry_at) { var _p = retry[_i]; array_delete(retry, _i, 1); if (_p.state == "retry") request(_p); }

// ----- choosing seeds: only the paintings, saved one after the other
if (pick > 0 && state == "ready")
{
    if (array_length(pick_list) == 0)
    {
        var _pages = [new SDPromoDice(self, 0), new SDPromoCards(self, 0), new SDPromoQueue(self, 0)];
        for (var _k = 0; _k < 3; _k++)
        {
            var _all = _pages[_k].pictures;
            if (_k == 1) array_push(_all, _pages[_k].enemy);
            for (var _i = 0; _i < array_length(_all); _i++) for (var _s = 0; _s < pick; _s++)
            {
                if (_k == 0 && _i != 0 && _i != 2 && _i != 1) continue;
                var _p = new SDPromoPicture(_all[_i].words, _k == 0 ? _all[_i].seed + _s * 10 : _all[_i].seed + _s * 100);
                _p.file = $"gmsd_promo/pick_{_pages[_k].name}_{_i}_{_p.seed}.png";
                array_push(pick_list, _p);
            }
        }
        for (var _i = 0; _i < array_length(pick_list); _i++) request(pick_list[_i]);
    }
    while (pick_at < array_length(pick_list) && pick_list[pick_at].settled())
    {
        var _p = pick_list[pick_at];
        if (_p.is_ready()) surface_save(_p.tex(), _p.file);
        _p.forget();
        pick_at++;
    }
    if (pick_at >= array_length(pick_list)) { show_debug_message("promo: pick done"); game_end(); }
    exit;
}
if (state == "failed" || state == "missing" || state == "unsupported")
{
    sd_demo_text(_gw / 2, _gh / 2, state == "missing" ? "No model found: docs/MODELS.md" : "Not available: " + string(note), SD_COL_TEXT, 1, fa_center, fa_middle);
    if (filming) game_end();
    exit;
}

// ----- the page, drawn at 1920 x 1080
if (!surface_exists(frame)) frame = surface_create(PROMO_W, PROMO_H);
var _go = state == "ready" && started && !page.waiting();
surface_set_target(frame);
draw_clear(#120c10);
page.draw();
surface_reset_target();
var _k = min(_gw / PROMO_W, _gh / PROMO_H), _fx = (_gw - PROMO_W * _k) / 2, _fy = (_gh - PROMO_H * _k) / 2;
draw_surface_ext(frame, _fx, _fy, _k, _k, 0, c_white, 1);
// Saving a PNG takes up to a second; real time must not run ahead where the page depends on it (the queue's stop), so those pictures
// are kept in memory and saved afterwards
if (filming && _go && (shown++ mod every) == 0)
{
    var _copy = surface_create(PROMO_W, PROMO_H);
    surface_copy(_copy, 0, 0, frame);
    array_push(pending, _copy);
    if (!page.hold_saves()) save_pending();
}
if (_go) page.t++;

if (page.done)
{
    if (filming)
    {
        save_pending();
        show_debug_message($"promo: film {page.name} {number} pictures");
        if (++film_index >= array_length(film_list)) { game_end(); exit; }
        open_page(film_list[film_index]);
    }
    else { round_no++; open_page(page.name); }
    exit;
}
if (filming) exit;

// ----- playing it by hand
var _tap = device_mouse_check_button_pressed(0, mb_left), _mx = sd_demo_mx();
var _to = page_index;
if (keyboard_check_pressed(ord("1"))) _to = 0;
if (keyboard_check_pressed(ord("2"))) _to = 1;
if (keyboard_check_pressed(ord("3"))) _to = 2;
for (var _i = 3; _i < array_length(names); _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) _to = _i;
if (keyboard_check_pressed(vk_right) || (_tap && _mx > _gw * 0.85)) _to = (page_index + 1) mod array_length(names);
if (keyboard_check_pressed(vk_left) || (_tap && _mx < _gw * 0.15)) _to = (page_index + array_length(names) - 1) mod array_length(names);
if (_to != page_index) { page_index = _to; round_no = 0; open_page(names[_to]); }
else if (keyboard_check_pressed(vk_space) || (_tap && _mx >= _gw * 0.15 && _mx <= _gw * 0.85)) { round_no++; open_page(names[page_index]); }
if (keyboard_check_pressed(vk_escape)) room_goto(rm_sd_book);
