// The magic sketchbook: crude drawings that the model paints. The drawings are lists of strokes: [colour, width, x, y, x, y...]

#macro BOOK_W 896
#macro BOOK_H 512

/// What the player can start from. words: what the model is told, together with sd_book_style. strength: how far the painting may leave the drawing. grain: see sd_book_for_model.
// strength: how far the painting may leave the drawing, grain: see sd_book_for_model
function sd_book_scenes()
{
    // a broad brush to and fro: [colour, width, left, right, top, bottom]
    var _fill = function(_colour, _width, _x1, _x2, _y1, _y2)
    {
        var _s = [_colour, _width], _left = true;
        for (var _y = _y1; _y <= _y2; _y += _width * 0.62) { array_push(_s, _left ? _x1 : _x2, _y, _left ? _x2 : _x1, _y + _width * 0.2); _left = !_left; }
        return _s;
    };
    return [
        { name: "Castle", words: "a fairy tale castle with blue roofs on a green hill beside a lake, sunset", seed: 12, strength: 0.72, grain: 0.4, strokes: [
            _fill(#f7b267, 90, -10, 906, 16, 330), [ #fff3b0, 80, 690, 150, 700, 150], _fill(#3f8fd2, 60, 0, 896, 430, 512),
            [ #5aa845, 90, -20, 420, 180, 360, 420, 300, 640, 350, 920, 420], [ #5aa845, 90, 60, 440, 420, 390, 840, 440],
            [ #a9a9b5, 74, 330, 290, 330, 190], [ #a9a9b5, 90, 430, 300, 430, 150], [ #a9a9b5, 66, 530, 290, 530, 200], [ #a9a9b5, 60, 300, 300, 560, 300],
            [ #2f55b0, 20, 288, 160, 330, 90, 372, 160, 288, 160], [ #2f55b0, 34, 320, 140, 340, 140], [ #2f55b0, 24, 378, 112, 430, 26, 482, 112, 378, 112], [ #2f55b0, 40, 418, 90, 442, 90],
            [ #2f55b0, 20, 492, 172, 530, 106, 568, 172, 492, 172], [ #2f55b0, 32, 522, 150, 540, 150], [ #3a2a22, 40, 430, 320, 430, 300], [ #ffe066, 14, 330, 210, 330, 224], [ #ffe066, 14, 430, 180, 430, 200], [ #ffe066, 14, 530, 220, 530, 234] ] },
        { name: "Ship", words: "a big pirate galleon with many white sails, close view, on a stormy sea with big waves, golden light under dark clouds", seed: 21, strength: 0.68, grain: 0.4, strokes: [
            _fill(#6f8298, 90, -10, 906, 16, 200), _fill(#ffb347, 60, 0, 896, 220, 320), _fill(#1f6f8b, 80, 0, 896, 330, 512),
            [ #7a4a24, 60, 300, 340, 360, 372, 520, 372, 590, 330], [ #5a3418, 14, 380, 340, 380, 70], [ #5a3418, 14, 490, 340, 490, 90], [ #5a3418, 12, 590, 325, 660, 290],
            [ #f3ead6, 60, 340, 120, 420, 120], [ #f3ead6, 70, 335, 190, 425, 190], [ #f3ead6, 70, 330, 262, 430, 262], [ #f3ead6, 56, 460, 140, 530, 140], [ #f3ead6, 70, 455, 210, 540, 210], [ #f3ead6, 60, 455, 275, 540, 275],
            [ #d62828, 16, 380, 64, 420, 56], [ #bfe3ee, 16, 0, 400, 120, 370, 240, 420, 380, 420, 520, 430, 680, 380, 896, 420], [ #bfe3ee, 12, 40, 470, 220, 450, 420, 490, 640, 450, 880, 480] ] },
        { name: "Mushroom house", words: "a cosy mushroom house with a red cap and glowing windows in a dark enchanted forest, fireflies", seed: 32, strength: 0.72, grain: 0.4, strokes: [
            _fill(#17402c, 90, -10, 906, 16, 430), _fill(#3f7d3a, 70, 0, 896, 420, 512), [ #3a2618, 60, 80, 420, 70, 0], [ #3a2618, 74, 800, 430, 820, 0], [ #3a2618, 40, 210, 400, 200, 0], [ #3a2618, 36, 690, 390, 700, 0],
            [ #efe0c2, 150, 450, 400, 450, 290], [ #d62828, 100, 290, 220, 370, 160, 450, 140, 530, 160, 610, 220], [ #d62828, 90, 290, 230, 610, 230], [ #d62828, 90, 370, 200, 530, 200],
            [ #fff6e6, 34, 380, 160, 382, 160], [ #fff6e6, 44, 470, 130, 472, 130], [ #fff6e6, 30, 560, 185, 562, 185], [ #fff6e6, 26, 320, 220, 322, 220], [ #fff6e6, 28, 450, 215, 452, 215],
            [ #6b3f1d, 56, 450, 440, 450, 390], [ #ffd84a, 32, 396, 340, 397, 340], [ #ffd84a, 32, 506, 340, 507, 340], [ #d9b27c, 40, 450, 470, 420, 520] ] },
        { name: "Flying island", words: "a floating rock island high in the blue sky, a big tree on top, a waterfall falling down into the clouds below", seed: 43, strength: 0.64, grain: 0.3, strokes: [
            _fill(#7cc6ee, 90, -10, 906, 16, 512), [ #ffffff, 70, 40, 440, 180, 410, 300, 450], [ #ffffff, 80, 600, 470, 740, 430, 880, 460], [ #ffffff, 46, 90, 120, 200, 110], [ #ffffff, 40, 700, 90, 800, 96],
            [ #80573a, 90, 320, 290, 580, 290], [ #80573a, 80, 370, 340, 520, 340], [ #80573a, 60, 420, 390, 480, 390], [ #80573a, 36, 445, 420, 452, 456],
            [ #59b04a, 60, 270, 244, 450, 226, 630, 244], [ #6b3f1d, 34, 430, 220, 430, 130], [ #2f8f3c, 100, 380, 100, 480, 100], [ #2f8f3c, 90, 430, 60, 432, 60], [ #d9f3ff, 30, 590, 250, 606, 300, 606, 500] ] },
        { name: "Northern lights", words: "a snowy mountain village at night under green northern lights, warm light in the windows of wooden cabins, stars", seed: 52, strength: 0.66, grain: 0.3, strokes: [
            _fill(#141b4d, 90, -10, 906, 16, 370), [ #35e08f, 46, 0, 150, 180, 70, 360, 130, 560, 50, 896, 120], [ #2fb8a0, 30, 60, 210, 260, 130, 460, 180, 700, 100, 896, 170],
            [ #8b9cc9, 70, 40, 340, 180, 230, 320, 340], [ #8b9cc9, 90, 330, 350, 500, 210, 680, 350], [ #8b9cc9, 70, 620, 350, 760, 250, 900, 350], [ #f4f8ff, 30, 150, 250, 182, 215, 214, 250], [ #f4f8ff, 36, 456, 236, 500, 190, 544, 236], [ #f4f8ff, 28, 730, 265, 760, 235, 790, 265],
            _fill(#e8effa, 70, 0, 896, 390, 512), [ #5b3a22, 60, 230, 400, 300, 400], [ #5b3a22, 60, 430, 420, 510, 420], [ #5b3a22, 56, 640, 396, 700, 396], [ #f4f8ff, 22, 190, 372, 265, 326, 340, 372], [ #f4f8ff, 22, 390, 390, 470, 340, 550, 390], [ #f4f8ff, 22, 604, 368, 670, 326, 736, 368],
            [ #ffc940, 20, 250, 402, 251, 402], [ #ffc940, 20, 286, 402, 287, 402], [ #ffc940, 20, 452, 422, 453, 422], [ #ffc940, 20, 492, 422, 493, 422], [ #ffc940, 20, 670, 400, 671, 400] ] },
        { name: "Alien desert", words: "an alien desert at dusk, a huge planet with rings like saturn in the purple sky, orange dunes, a small astronaut walking", seed: 62, strength: 0.64, grain: 0.3, strokes: [
            _fill(#5b2a6e, 90, -10, 906, 16, 220), _fill(#d8627a, 70, 0, 896, 210, 360), [ #f2c48d, 210, 600, 150, 602, 150], [ #fbe7c6, 18, 508, 132, 440, 170, 430, 200, 480, 206, 590, 184, 700, 140, 768, 96, 760, 78, 694, 94],
            [ #e07a35, 90, 0, 380, 220, 320, 460, 390, 700, 340, 896, 370], _fill(#e8944a, 80, 0, 896, 430, 512), [ #a8481f, 24, 0, 440, 260, 400, 480, 450, 740, 400, 896, 430], [ #f5f5f5, 26, 250, 392, 250, 420], [ #f5f5f5, 22, 250, 372, 251, 372], [ #33202a, 14, 250, 440, 330, 456] ] }
    ];
}

/// The words that every scene shares
function sd_book_style() { return ", epic fantasy landscape, detailed oil painting, intricate textures, volumetric light, atmospheric depth, cinematic"; }

/// The strokes as single dabs: [{ colour, width, x, y, first }...], with the wobble of a hand
function sd_book_dabs(_strokes)
{
    var _r = [], _old = random_get_seed();
    random_set_seed(7);
    for (var _i = 0; _i < array_length(_strokes); _i++)
    {
        var _s = _strokes[_i], _n = (array_length(_s) - 2) div 2, _w = _s[1];
        if (_w <= 0) continue;
        var _px = _s[2], _py = _s[3], _phase = random(360);
        array_push(_r, { colour: _s[0], width: _w, x: _px, y: _py, first: true });
        for (var _k = 1; _k < _n; _k++)
        {
            var _x1 = _s[_k * 2], _y1 = _s[_k * 2 + 1], _x2 = _s[_k * 2 + 2], _y2 = _s[_k * 2 + 3], _steps = clamp(ceil(point_distance(_x1, _y1, _x2, _y2) / 12), 1, 100);
            for (var _t = 1; _t <= _steps; _t++)
            {
                var _f = _t / _steps, _shake = min(3.5, _w * 0.12);
                _phase += 37;
                array_push(_r, { colour: _s[0], width: _w * (1 + 0.05 * dsin(_phase * 1.7)), x: lerp(_x1, _x2, _f) + _shake * dsin(_phase), y: lerp(_y1, _y2, _f) + _shake * dcos(_phase * 0.83), first: false });
            }
        }
    }
    random_set_seed(_old);
    return _r;
}

/// Draws dabs _from .. _to - 1 on the drawing
function sd_book_draw_dabs(_surface, _dabs, _from, _to)
{
    surface_set_target(_surface);
    draw_set_circle_precision(48);
    for (var _i = _from; _i < _to; _i++)
    {
        var _d = _dabs[_i];
        draw_set_colour(_d.colour);
        draw_circle(_d.x, _d.y, _d.width / 2, false);
        if (!_d.first) draw_line_width(_dabs[_i - 1].x, _dabs[_i - 1].y, _d.x, _d.y, _d.width);
    }
    draw_set_circle_precision(24);
    draw_set_colour(c_white);
    surface_reset_target();
}

/// The sheet: _now, and _next as far as it has come (0 .. 1). painted: is it a painting, or a drawing
/// _shade: how much darker the sheet is (0 .. 1), for lamp light on a desk
function sd_book_draw_sheet(_x, _y, _w, _h, _now, _now_painted, _next = -1, _next_painted = true, _come = 0, _glow = 1, _shade = 0)
{
    if (!surface_exists(_now)) return;
    if (!surface_exists(_next)) { _next = _now; _next_painted = _now_painted; _come = 0; }
    var _filter = gpu_get_texfilter(), _stage = shader_get_sampler_index(shd_sd_book, "u_next");
    gpu_set_texfilter(true);
    shader_set(shd_sd_book);
    texture_set_stage(_stage, surface_get_texture(_next));
    gpu_set_texfilter_ext(_stage, true);
    shader_set_uniform_f(shader_get_uniform(shd_sd_book, "u_shape"), 9 * _w / max(1, _h), 9, _shade);
    shader_set_uniform_f(shader_get_uniform(shd_sd_book, "u_book"), _come, _now_painted ? 1 : 0, _next_painted ? 1 : 0, (_come > 0 && _come < 1) ? _glow * min(1, _come * 12, (1 - _come) * 6) : 0);
    draw_surface_stretched(_now, _x, _y, _w, _h);
    shader_reset();
    gpu_set_texfilter(_filter);
}

/// A crayon whose tip is at _x, _y
function sd_book_draw_crayon(_x, _y, _colour, _scale = 1)
{
    var _part = function(_x, _y, _s, _from, _to, _r1, _r2, _c1, _c2)
    {
        // the crayon leans to the right: along (0.55, -0.835), across (0.835, 0.55)
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i < 2; _i++)
        {
            var _a = (_i == 0 ? _from : _to) * _s, _r = (_i == 0 ? _r1 : _r2) * _s, _bx = _x + _a * 0.55, _by = _y - _a * 0.835;
            draw_vertex_colour(_bx - _r * 0.835, _by - _r * 0.55, _c1, 1);
            draw_vertex_colour(_bx + _r * 0.835, _by + _r * 0.55, _c2, 1);
        }
        draw_primitive_end();
    };
    var _light = merge_colour(_colour, c_white, 0.25), _dark = merge_colour(_colour, c_black, 0.35);
    _part(_x, _y, _scale, 0, 34, 4, 15, _light, _dark);
    _part(_x, _y, _scale, 34, 48, 15, 15, _light, _dark);
    _part(_x, _y, _scale, 48, 150, 18, 18, #fdf6e6, #c9b999);
    _part(_x, _y, _scale, 60, 66, 18, 18, _light, _dark);
    _part(_x, _y, _scale, 132, 138, 18, 18, _light, _dark);
    _part(_x, _y, _scale, 150, 164, 15, 15, _light, _dark);
}

/// A photo of the drawing, taped to the sheet
function sd_book_draw_photo(_surface, _x, _y, _w, _angle, _alpha = 1)
{
    if (!surface_exists(_surface) || _alpha <= 0) return;
    var _k = _w / BOOK_W, _h = BOOK_H * _k, _m = matrix_get(matrix_world), _filter = gpu_get_texfilter();
    gpu_set_texfilter(true);
    matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, _angle, 1, 1, 1), matrix_multiply(matrix_build(_x, _y, 0, 0, 0, 0, 1, 1, 1), _m)));
    draw_set_colour(c_black);
    for (var _i = 1; _i <= 4; _i++) { draw_set_alpha(_alpha * 0.10); draw_roundrect(-_w / 2 - 8 - _i + 3, -_h / 2 - 8 - _i + 5, _w / 2 + 8 + _i + 3, _h / 2 + 8 + _i + 5, false); }
    draw_set_alpha(_alpha);
    draw_set_colour(#fffdf7);
    draw_rectangle(-_w / 2 - 8, -_h / 2 - 8, _w / 2 + 8, _h / 2 + 8, false);
    draw_surface_ext(_surface, -_w / 2, -_h / 2, _k, _k, 0, c_white, _alpha);
    draw_set_colour(#f3dfa2);
    draw_set_alpha(_alpha * 0.8);
    draw_rectangle(-34, -_h / 2 - 20, 34, -_h / 2 + 2, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    matrix_set(matrix_world, _m);
    gpu_set_texfilter(_filter);
}

/// Text on a dark label, centred
function sd_book_label(_x, _y, _text, _scale = 1.2, _alpha = 1, _colour = #fff4dc)
{
    if (_text == "" || _alpha <= 0) return;
    draw_set_font(fnt_sd);
    var _w = string_width(_text) * _scale * SD_FONT / 2 + 20, _h = 17 * _scale + 4;
    draw_set_alpha(0.72 * _alpha);
    draw_set_colour(#1a1420);
    draw_roundrect_ext(_x - _w, _y - _h, _x + _w, _y + _h, 18, 18, false);
    draw_set_alpha(_alpha);
    sd_demo_text(_x, _y, _text, _colour, _scale, fa_center, fa_middle, _alpha);
    draw_set_alpha(1);
}

/// The drawing as the model gets it: with grain over it. Flat colours would stay flat, and the painting would look like clip art
function sd_book_for_model(_canvas, _grain = 0.4)
{
    var _w = BOOK_W / 4, _h = BOOK_H / 4, _bytes = _w * _h * 4, _buffer = buffer_create(_bytes, buffer_fixed, 1), _old = random_get_seed(), _filter = gpu_get_texfilter();
    random_set_seed(5);
    for (var _i = 0; _i < _bytes; _i += 4) buffer_write(_buffer, buffer_u32, (irandom(255) * 0x010101) | 0xFF000000);
    random_set_seed(_old);
    var _noise = surface_create(_w, _h), _r = surface_create(BOOK_W, BOOK_H);
    buffer_set_surface(_buffer, _noise, 0);
    buffer_delete(_buffer);
    gpu_set_texfilter(true);
    surface_set_target(_r);
    draw_surface(_canvas, 0, 0);
    gpu_set_colorwriteenable(true, true, true, false);
    draw_surface_ext(_noise, 0, 0, 16, 16, 0, c_white, _grain * 0.5);
    draw_surface_ext(_noise, 0, 0, 4, 4, 0, c_white, _grain * 0.5);
    gpu_set_colorwriteenable(true, true, true, true);
    surface_reset_target();
    gpu_set_texfilter(_filter);
    surface_free(_noise);
    return _r;
}

/// The film of the sketchbook, 30 pictures a second in the folder show. The model really paints each drawing; the film only leaves out
/// the waiting, and says so. GMSD_SHOW=1: the film. GMSD_SHOW=pick: only the paintings, with GMSD_SEEDS seeds each, to choose from.
/// GMSD_SHOW=clean: for a promo video, with no words: 1920 x 1080, 60 pictures a second, in the folder gmsd_promo
function SDBookFilm(_book) constructor
{
    book = _book;
    pick = _book.show == "pick";
    clean = _book.show == "clean";
    rate = clean ? 2 : 1;           // pictures for each of the 30-a-second film
    seeds = max(1, real("0" + string_digits(environment_get_variable("GMSD_SEEDS"))));
    phase = "load";
    scene = 0;
    try_index = 0;
    t = 0;                      // pictures since the phase began
    number = 0;
    save = false;               // is this picture part of the film
    done = [];                  // { painting, drawing }: sprites for the end

    static go = function(_phase) { phase = _phase; t = 0; };
    static ease = function(_x) { _x = clamp(_x, 0, 1); return _x * _x * (3 - 2 * _x); };
    static sprite_of = function(_surface) { return sprite_create_from_surface(_surface, 0, 0, BOOK_W, BOOK_H, false, true, 0, 0); };

    /// Draws one picture of the film
    static frame = function()
    {
        var _gw = clean ? PROMO_W : display_get_gui_width(), _gh = clean ? PROMO_H : display_get_gui_height(), _k = _gw / 1280, _b = book, _n = array_length(_b.scenes);
        save = false;
        if (_b.state == "failed" || _b.state == "missing" || _b.state == "unsupported") { show_debug_message("film: " + string(_b.note)); game_end(); return; }
        switch (phase)
        {
            case "load":
                if (_b.state != "ready") return;
                _b.start_scene(0);
                go(pick ? "paint" : "draw");
                return;

            case "draw":        // the crayon draws, then the words are written
                var _total = array_length(_b.dabs), _len = 60 * rate;
                _b.draw_more(ceil(_total * min(1, (t + 1) / _len)) - _b.dab);
                // the page comes from the right
                var _slide = scene == 0 ? 0 : (1 - ease(t / (14 * rate))) * _gw;
                if (_slide > 0) draw_sprite_stretched(done[scene - 1].page, 0, _slide - _gw, 0, _gw, _gh);
                sd_book_draw_sheet(_slide, 0, _gw, _gh, _b.canvas, false);
                if (_b.dab < _total) { var _d = _b.dabs[_b.dab - 1]; sd_book_draw_crayon(_slide + _d.x * _gw / BOOK_W, _d.y * _gh / BOOK_H, _d.colour, 1.5 * _k); }
                var _words = _b.scenes[scene].words, _typed = (t - 20 * rate) / (42 * rate);
                if (_typed > 0 && !clean) sd_book_label(_gw / 2, _gh - 44 * _k, string_copy(_words, 1, ceil(string_length(_words) * min(1, _typed))), 1.35 * _k);
                if (scene == 0 && !clean) sd_book_label(_gw / 2, 44 * _k, "The player draws, and says what it is...", 1.7 * _k, ease(t / 10));
                save = true;
                t++;
                if (t >= 80 * rate) go("paint");
                return;

            case "paint":       // the model works; no pictures are saved meanwhile
                if (t == 0) { _b.paint(_b.scenes[scene].words, _b.scenes[scene].seed + try_index); t = 1; return; }
                if (_b.state != "ready") return;
                show_debug_message($"film: scene {scene} seed {_b.scenes[scene].seed + try_index} {_b.note}, {array_length(_b.shots)} pictures");
                if (!pick) { _b.now = -1; go("show"); return; }
                surface_save(_b.shots[array_length(_b.shots) - 1], $"show/pick_{scene}_{_b.scenes[scene].seed + try_index}.png");
                if (try_index == 0) surface_save(_b.canvas, $"show/pick_{scene}_drawing.png");
                if (++try_index >= seeds) { try_index = 0; if (++scene >= _n) { game_end(); go("over"); return; } _b.start_scene(scene); }
                go("paint");
                return;

            case "show":        // the pictures the model really sent on the way, one after the other
                var _last = array_length(_b.shots) - 1, _wait = 7;
                if (_b.now == -1) _wait = 28; else if (_b.now + 1 == _last) _wait = 20;
                _wait *= rate;
                if (_b.now < _last) { _b.come = ++t / _wait; if (_b.come >= 1) { _b.come = 0; _b.now++; t = 0; } }
                else t++;
                var _finished = _b.now >= _last;
                sd_book_draw_sheet(0, 0, _gw, _gh, _b.now < 0 ? _b.canvas : _b.shots[_b.now], _b.now >= 0, _finished ? -1 : _b.shots[_b.now + 1], true, _b.come, _b.now < 0 ? 0.8 : 0.15);
                if (_finished) sd_book_draw_photo(_b.canvas, 178 * _k - (1 - ease(t / (12 * rate))) * 380 * _k, _gh - 128 * _k, 270 * _k, 4);
                if (clean) { }
                else if (!_finished) sd_book_label(_gw / 2, _gh - 44 * _k, "The model paints it, on this computer", 1.35 * _k);
                else sd_book_label(_gw - 290 * _k, _gh - 44 * _k, $"Really took {string_format(_b.seconds, 0, 0)} s on {_b.device}", 1.35 * _k, ease(t / 12));
                save = true;
                if (_finished && t >= 52 * rate)
                {
                    var _page = surface_create(_gw, _gh);
                    surface_set_target(_page);
                    sd_book_draw_sheet(0, 0, _gw, _gh, _b.shots[_last], true);
                    surface_reset_target();
                    array_push(done, { painting: sprite_of(_b.shots[_last]), drawing: sprite_of(_b.canvas), page: sprite_create_from_surface(_page, 0, 0, _gw, _gh, false, false, 0, 0) });
                    surface_free(_page);
                    if (++scene < _n) { _b.start_scene(scene); go("draw"); }
                    else go("wall");
                }
                return;

            case "wall":        // all of them: the drawings, then over them the paintings
                draw_clear(#1a1420);
                gpu_set_texfilter(true);
                var _w = 388 * _k, _h = _w * BOOK_H / BOOK_W, _gap = 20 * _k, _x0 = (_gw - _w * 3 - _gap * 2) / 2, _y0 = (clean ? 140 : 184) * _k;
                for (var _i = 0; _i < _n; _i++)
                {
                    var _x = _x0 + (_i mod 3) * (_w + _gap), _y = _y0 + (_i div 3) * (_h + _gap), _in = ease((t / rate - 6 - _i * 3) / 12), _come = ease((t / rate - 46 - _i * 9) / 20);
                    draw_set_alpha(_in);
                    draw_set_colour(#fffdf7);
                    draw_rectangle(_x - 5 * _k, _y - 5 * _k, _x + _w + 5 * _k, _y + _h + 5 * _k, false);
                    draw_set_alpha(1);
                    draw_sprite_stretched_ext(done[_i].drawing, 0, _x, _y, _w, _h, c_white, _in);
                    if (_come > 0) draw_sprite_part_ext(done[_i].painting, 0, 0, 0, BOOK_W * _come, BOOK_H, _x, _y, _w / BOOK_W, _w / BOOK_W, c_white, 1);
                    if (_come > 0 && _come < 1) { draw_set_colour(#ffd27a); draw_rectangle(_x + _w * _come - 2 * _k, _y, _x + _w * _come + 2 * _k, _y + _h, false); }
                }
                gpu_set_texfilter(false);
                if (!clean) sd_demo_text(_gw / 2, 72 * _k, "GMStableDiffusion", #fff4dc, 3.2 * _k, fa_center, fa_middle);
                if (!clean) sd_demo_text(_gw / 2, 128 * _k, "Pictures made inside a GameMaker game, without a server", #d9b98a, 1.6 * _k, fa_center, fa_middle);
                save = true;
                t++;
                if (t >= 180 * rate) { game_end(); go("over"); }
                return;
        }
    };
    /// After the picture is drawn
    static keep = function()
    {
        if (!save) return;
        var _name = string_replace_all(string_format(number, 4, 0), " ", "0") + ".png";
        if (clean) surface_save(book.film_surface, "gmsd_promo/book_" + _name);
        else screen_save("show/" + _name);
        number++;
        save = false;
    };
}
