// The promo pages: what GMStableDiffusion does, on a desk under a lamp, with no words on the screen.
// Each page is a timeline of pictures, 60 a second. When a picture it needs has not come from the model yet, the page waits:
// its time stands still and, in a film, no picture is saved. So a film leaves out the waiting; docs/TESTING.md says how long it really was.
//     GMSD_FILM=dice+cards+queue   films these pages: PNGs of 1920 x 1080 in the folder gmsd_promo of the save folder
//     GMSD_PICK=6                  only the paintings, 6 seeds each, to choose from (gmsd_promo/pick_*.png)

#macro PROMO_W 1920
#macro PROMO_H 1080

function sd_promo_ease(_x) { _x = clamp(_x, 0, 1); return _x * _x * (3 - 2 * _x); }

/// One picture the model makes. The surface is made again from the sprite if it is lost
function SDPromoPicture(_words, _seed) constructor
{
    words = _words;
    seed = _seed;
    job = -1;
    surface = -1;
    sprite = -1;
    state = "new";              // new, waiting, ready, failed, cancelled
    seconds = 0;
    hd = false;                 // true: SD 1.5 + LCM, which can start from a picture; false: SDXS
    w = 512;
    h = 512;
    init = undefined;           // an SDPromoPicture to start from
    strength = 0.6;
    mask = -1;                  // a surface: white is painted anew
    grain = 0;                  // grain over init before the model gets it
    cfg = undefined;            // undefined: what the model wants
    init_surface = -1;          // when set: given to the model instead of init (made by the page)
    previews = false;           // keep the model's picture of every step
    steps = [];                 // sprites of those pictures
    step_surfaces = [];
    serial = 0;
    tries = 0;
    retry_at = 0;

    static is_ready = function() { return state == "ready"; };
    static settled = function() { return state == "ready" || state == "failed" || state == "cancelled"; };
    static tex = function()
    {
        if (state != "ready") return -1;
        if (!surface_exists(surface) && sprite_exists(sprite))
        {
            surface = surface_create(sprite_get_width(sprite), sprite_get_height(sprite));
            surface_set_target(surface);
            draw_clear(c_white);
            draw_sprite(sprite, 0, 0, 0);
            surface_reset_target();
        }
        return surface;
    };
    static step_tex = function(_k)
    {
        if (_k < 0 || _k >= array_length(steps)) return -1;
        while (array_length(step_surfaces) <= _k) array_push(step_surfaces, -1);
        if (!surface_exists(step_surfaces[_k]))
        {
            var _sp = steps[_k], _s = surface_create(sprite_get_width(_sp), sprite_get_height(_sp));
            surface_set_target(_s);
            draw_clear(c_white);
            draw_sprite(_sp, 0, 0, 0);
            surface_reset_target();
            step_surfaces[_k] = _s;
        }
        return step_surfaces[_k];
    };
    static forget = function()
    {
        for (var _i = 0; _i < array_length(steps); _i++) if (sprite_exists(steps[_i])) sprite_delete(steps[_i]);
        for (var _i = 0; _i < array_length(step_surfaces); _i++) if (surface_exists(step_surfaces[_i])) surface_free(step_surfaces[_i]);
        steps = [];
        step_surfaces = [];
        if (state == "retry") state = "cancelled";      // not asked for again
        if (surface_exists(surface)) surface_free(surface);
        if (sprite_exists(sprite)) sprite_delete(sprite);
        surface = -1;
        sprite = -1;
    };
}

/// A copy of a picture with grain over it, as the sketchbook gives its drawings to the model (flat colours would stay flat)
function sd_promo_grain(_surface, _grain)
{
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _nw = ceil(_w / 4), _nh = ceil(_h / 4);
    var _bytes = _nw * _nh * 4, _buffer = buffer_create(_bytes, buffer_fixed, 1), _old = random_get_seed(), _filter = gpu_get_texfilter();
    random_set_seed(5);
    for (var _i = 0; _i < _bytes; _i += 4) buffer_write(_buffer, buffer_u32, (irandom(255) * 0x010101) | 0xFF000000);
    random_set_seed(_old);
    var _noise = surface_create(_nw, _nh), _r = surface_create(_w, _h);
    buffer_set_surface(_buffer, _noise, 0);
    buffer_delete(_buffer);
    gpu_set_texfilter(true);
    surface_set_target(_r);
    draw_surface(_surface, 0, 0);
    gpu_set_colorwriteenable(true, true, true, false);
    draw_surface_ext(_noise, 0, 0, 16, 16, 0, c_white, _grain * 0.5);
    draw_surface_ext(_noise, 0, 0, 4, 4, 0, c_white, _grain * 0.5);
    gpu_set_colorwriteenable(true, true, true, true);
    surface_reset_target();
    gpu_set_texfilter(_filter);
    surface_free(_noise);
    return _r;
}

/// A white surface: the empty sheet
function sd_promo_blank()
{
    static _s = -1;
    if (!surface_exists(_s)) { _s = surface_create(16, 16); surface_set_target(_s); draw_clear(c_white); surface_reset_target(); }
    return _s;
}

/// A soft shadow, stretched under sheets and cards
function sd_promo_shadow_sprite()
{
    static _sprite = -1;
    if (sprite_exists(_sprite)) return _sprite;
    var _s = surface_create(96, 96);
    surface_set_target(_s);
    draw_clear_alpha(c_white, 0);
    draw_set_colour(c_white);
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);     // alpha adds up
    for (var _i = 0; _i < 24; _i++) { draw_set_alpha(0.07); draw_roundrect_ext(_i, _i, 95 - _i, 95 - _i, 24, 24, false); }
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
    surface_reset_target();
    _sprite = sprite_create_from_surface(_s, 0, 0, 96, 96, false, false, 0, 0);
    surface_free(_s);
    return _sprite;
}

/// A soft round glow (draw it with bm_add)
function sd_promo_glow_sprite()
{
    static _sprite = -1;
    if (sprite_exists(_sprite)) return _sprite;
    var _s = surface_create(128, 128);
    surface_set_target(_s);
    draw_clear_alpha(c_white, 0);
    draw_set_colour(c_white);
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
    draw_set_circle_precision(64);
    for (var _i = 0; _i < 60; _i++) { draw_set_alpha(0.035); draw_circle(64, 64, 63 - _i, false); }
    draw_set_circle_precision(24);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
    surface_reset_target();
    _sprite = sprite_create_from_surface(_s, 0, 0, 128, 128, false, false, 64, 64);
    surface_free(_s);
    return _sprite;
}

/// The shadow of a rectangle that lies _lift above the desk (the lamp is above and a little behind)
function sd_promo_shadow(_x, _y, _w, _h, _lift = 0, _alpha = 0.75)
{
    var _pad = 26 + _lift * 0.6, _dx = 10 + _lift * 0.35, _dy = 16 + _lift * 0.55;
    draw_sprite_stretched_ext(sd_promo_shadow_sprite(), 0, _x - _pad + _dx, _y - _pad + _dy, _w + _pad * 2, _h + _pad * 2, c_black, _alpha / (1 + _lift / 160));
}

/// How much darker a point is than the middle of the lamp
function sd_promo_shade(_x, _y) { return clamp(point_distance(_x, _y, PROMO_W * 0.5, PROMO_H * 0.42) / 1500, 0, 0.5) * 0.7; }

/// Multiplies a placement onto the world matrix; returns the old one for matrix_set
function sd_promo_place(_x, _y, _angle = 0, _sx = 1, _sy = 1)
{
    var _m = matrix_get(matrix_world);
    matrix_set(matrix_world, matrix_multiply(matrix_build(_x, _y, 0, 0, 0, _angle, _sx, _sy, 1), _m));
    return _m;
}

/// The desk, the whole picture
function sd_promo_desk()
{
    shader_set(shd_sd_desk);
    shader_set_uniform_f(shader_get_uniform(shd_sd_desk, "u_desk"), PROMO_W / PROMO_H, 0.5, 0.42, 0.62);
    draw_surface_stretched(sd_promo_blank(), -40, -40, PROMO_W + 80, PROMO_H + 80);
    shader_reset();
}

/// A sheet with a picture of the model on it: _come 0 = empty paper, 1 = the painting is all there
function sd_promo_sheet(_x, _y, _w, _h, _picture, _come, _glow = 1, _shade = undefined)
{
    _shade ??= sd_promo_shade(_x + _w / 2, _y + _h / 2);
    var _t = _picture == undefined ? -1 : _picture.tex();
    if (_t < 0 || _come <= 0) sd_book_draw_sheet(_x, _y, _w, _h, sd_promo_blank(), false, -1, true, 0, 0, _shade);
    else if (_come >= 1) sd_book_draw_sheet(_x, _y, _w, _h, _t, true, -1, true, 0, 0, _shade);
    else sd_book_draw_sheet(_x, _y, _w, _h, sd_promo_blank(), false, _t, true, _come, _glow, _shade);
}

/// A warm glow behind a rectangle (draw it before the rectangle)
function sd_promo_rim(_x, _y, _w, _h, _alpha)
{
    if (_alpha <= 0) return;
    gpu_set_blendmode(bm_add);
    var _pad = 46;
    draw_sprite_stretched_ext(sd_promo_shadow_sprite(), 0, _x - _pad, _y - _pad, _w + _pad * 2, _h + _pad * 2, #ffa030, _alpha);
    draw_sprite_stretched_ext(sd_promo_shadow_sprite(), 0, _x - _pad / 2, _y - _pad / 2, _w + _pad, _h + _pad, #ffd080, _alpha * 0.6);
    gpu_set_blendmode(bm_normal);
}

/// Three ink dots that pulse: this sheet waits for its picture
function sd_promo_dots(_x, _y, _t, _alpha = 1)
{
    for (var _i = 0; _i < 3; _i++)
    {
        var _p = 0.5 + 0.5 * dsin(_t * 9 - _i * 50);
        draw_set_colour(merge_colour(#6a5545, #c08a4a, _p));
        draw_set_alpha(_alpha * (0.45 + 0.55 * _p));
        draw_circle(_x + (_i - 1) * 30, _y, 7 + 3 * _p, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// An ivory die at 0, 0 (use sd_promo_place) showing _pips
function sd_promo_die(_size, _pips, _glow = 0)
{
    var _h = _size / 2, _d = _size * 0.09;
    // the sides that face the camera, then the top
    draw_roundrect_colour_ext(-_h + _d * 0.4, -_h + _d, _h + _d * 0.4, _h + _d, _size * 0.24, _size * 0.24, #b8a27a, #8a7450, false);
    draw_roundrect_colour_ext(-_h, -_h, _h, _h, _size * 0.24, _size * 0.24, #fff9ea, #d8c7a2, false);
    draw_set_colour(#fffdf6);
    draw_set_alpha(0.55);
    draw_roundrect_ext(-_h * 0.86, -_h * 0.86, _h * 0.6, _h * 0.1, _size * 0.18, _size * 0.18, false);
    draw_set_alpha(1);
    var _spots = [[], [[0, 0]], [[-1, -1], [1, 1]], [[-1, -1], [0, 0], [1, 1]], [[-1, -1], [1, -1], [-1, 1], [1, 1]],
                  [[-1, -1], [1, -1], [0, 0], [-1, 1], [1, 1]], [[-1, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [1, 1]]];
    var _list = _spots[clamp(_pips, 1, 6)], _r = _size * 0.085, _o = _size * 0.25;
    for (var _i = 0; _i < array_length(_list); _i++)
    {
        var _px = _list[_i][0] * _o, _py = _list[_i][1] * _o;
        draw_set_colour(#f0e2c0);
        draw_circle(_px, _py + _r * 0.35, _r, false);
        draw_set_colour(merge_colour(#2a1a14, #b0281e, _glow));
        draw_circle(_px, _py, _r, false);
    }
    draw_set_colour(c_white);
}

/// A playing card at 0, 0 (use sd_promo_place), _w wide. _face: -1 the back .. 1 the front, as it turns
function sd_promo_card(_w, _face, _picture, _come, _gems, _shade)
{
    var _h = _w * 1.4, _hw = _w / 2, _hh = _h / 2, _m = sd_promo_place(0, 0, 0, max(0.02, abs(_face)), 1);
    if (_face < 0)
    {
        draw_roundrect_colour_ext(-_hw, -_hh, _hw, _hh, 22, 22, #8a1f26, #4a0d14, false);
        draw_set_colour(#d9b35c);
        draw_roundrect_ext(-_hw + 12, -_hh + 12, _hw - 12, _hh - 12, 14, 14, true);
        draw_roundrect_ext(-_hw + 15, -_hh + 15, _hw - 15, _hh - 15, 12, 12, true);
        // a lattice of small diamonds inside the border
        draw_set_alpha(0.4);
        var _cell = 26;
        for (var _gx = -_hw + 34; _gx <= _hw - 34; _gx += _cell) for (var _gy = -_hh + 34; _gy <= _hh - 34; _gy += _cell)
        {
            draw_line_width(_gx, _gy - 11, _gx + 11, _gy, 1.5);
            draw_line_width(_gx + 11, _gy, _gx, _gy + 11, 1.5);
            draw_line_width(_gx, _gy + 11, _gx - 11, _gy, 1.5);
            draw_line_width(_gx - 11, _gy, _gx, _gy - 11, 1.5);
        }
        draw_set_alpha(1);
        draw_set_colour(#4a0d14);
        draw_circle(0, 0, _w * 0.17, false);
        draw_set_colour(#e8c56c);
        draw_circle(0, 0, _w * 0.13, true);
        draw_circle(0, 0, _w * 0.07, false);
    }
    else
    {
        draw_roundrect_colour_ext(-_hw, -_hh, _hw, _hh, 22, 22, #e6c46a, #8a6424, false);
        draw_roundrect_colour_ext(-_hw + 9, -_hh + 9, _hw - 9, _hh - 9, 16, 16, #f7ecd2, #d9c49a, false);
        var _a = _w - 36;
        draw_set_colour(#6b4a1e);
        draw_rectangle(-_a / 2 - 4, -_hh + 18 - 4, _a / 2 + 4, -_hh + 18 + _a + 4, false);
        sd_promo_sheet(-_a / 2, -_hh + 18, _a, _a, _picture, _come, 1, 0);
        var _gy = -_hh + 18 + _a + (_h - _a - 36) / 2 + 6, _cols = [ #d63a2f, #3a7bd5, #3fae5a, #d6a83a];
        for (var _i = 0; _i < _gems; _i++)
        {
            var _gx = (_i - (_gems - 1) / 2) * 34, _c = _cols[_i mod 4];
            draw_set_colour(#6b4a1e);
            draw_circle(_gx, _gy, 13, false);
            draw_set_colour(_c);
            draw_circle(_gx, _gy, 10, false);
            draw_set_colour(merge_colour(_c, c_white, 0.7));
            draw_circle(_gx - 3, _gy - 3, 3.5, false);
        }
    }
    if (_shade > 0)
    {
        draw_set_colour(c_black);
        draw_set_alpha(_shade);
        draw_roundrect_ext(-_hw, -_hh, _hw, _hh, 22, 22, false);
        draw_set_alpha(1);
    }
    draw_set_colour(c_white);
    matrix_set(matrix_world, _m);
}

/// The slow push of the camera over a whole page
function sd_promo_camera(_t, _length, _zoom = 0.04, _cx = PROMO_W / 2, _cy = PROMO_H * 0.47)
{
    var _k = 1 + _zoom * sd_promo_ease(_t / _length);
    matrix_set(matrix_world, matrix_multiply(matrix_build(-_cx, -_cy, 0, 0, 0, 0, 1, 1, 1), matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _k, _k, 1), matrix_build(_cx, _cy, 0, 0, 0, 0, 1, 1, 1))));
}

// ------------------------------------------------------------------ the pages

/// Same seed, same picture: four dice are thrown, and the sheet above each gets the painting of that seed. Two show a five
function SDPromoDice(_owner, _round) constructor
{
    owner = _owner;
    name = "dice";
    t = 0;
    pips = [3, 5, 2, 5];
    base = 100 + 10 * _round;
    words = "a lighthouse on a rocky island in a stormy sea at golden sunset, crashing waves";
    pictures = [];
    for (var _i = 0; _i < 4; _i++) array_push(pictures, new SDPromoPicture(words, base + pips[_i]));
    length = 314 + 56 + 40 + 130;           // land(3) is 314
    done = false;

    static land = function(_i) { return 30 + _i * 80 + 44; };
    static hold_saves = function() { return false; };
    static start = function() { for (var _i = 0; _i < 4; _i++) owner.request(pictures[_i]); };
    static waiting = function()
    {
        for (var _i = 0; _i < 4; _i++) if (t == land(_i) + 8 && !pictures[_i].settled()) return true;
        return false;
    };
    static draw = function()
    {
        sd_promo_camera(t, length, 0.045);
        sd_promo_desk();
        var _s = 372, _gap = 56, _x0 = (PROMO_W - _s * 4 - _gap * 3) / 2, _y0 = 150, _link = sd_promo_ease((t - land(3) - 56) / 40);
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = _x0 + _i * (_s + _gap), _in = sd_promo_ease((t - _i * 5) / 30), _yy = _y0 - (1 - _in) * 60;
            sd_promo_shadow(_x, _yy, _s, _s, 0, 0.75 * _in);
            if (_i == 1 || _i == 3) sd_promo_rim(_x, _yy, _s, _s, _link * (0.85 + 0.15 * dsin(t * 6)));
            sd_promo_sheet(_x, _yy, _s, _s, pictures[_i], (t - land(_i) - 8) / 40, 1);
        }
        // the thread between the two fives
        if (_link > 0)
        {
            var _ax = _x0 + 1 * (_s + _gap) + _s / 2, _bx = _x0 + 3 * (_s + _gap) + _s / 2, _ay = 760 + 78, _n = 48;
            gpu_set_blendmode(bm_add);
            var _widths = [26, 12, 4];
            for (var _w = 0; _w < 3; _w++)
            {
                draw_set_colour(_w == 2 ? #fff0c0 : #ffa63a);
                draw_set_alpha(_w == 2 ? 0.95 : 0.16 + 0.1 * _w);
                var _px = _ax, _py = _ay;
                for (var _k = 1; _k <= _n * _link; _k++)
                {
                    var _f = _k / _n, _qx = lerp(_ax, _bx, _f), _qy = _ay + dsin(_f * 180) * 95;
                    draw_line_width(_px, _py, _qx, _qy, _widths[_w]);
                    _px = _qx; _py = _qy;
                }
            }
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        // the dice: each rolls in from the right and lands under its sheet
        for (var _i = 0; _i < 4; _i++)
        {
            var _from = land(_i) - 44, _f = (t - _from) / 44;
            if (_f < 0) continue;
            var _tx = _x0 + _i * (_s + _gap) + _s / 2, _ty = 760, _g = min(1, _f), _e = 1 - power(1 - _g, 3);
            var _x = lerp(_tx + 520, _tx, _e), _bounce = abs(dsin(_g * 540)) * 120 * power(1 - _g, 1.6), _y = _ty - _bounce;
            var _spin = (1 - _e) * 720 + dsin(t * 3 + _i * 40) * 2, _face = _f >= 1 ? pips[_i] : 1 + ((floor(t / 5) + _i * 2) mod 6);
            var _land = _f >= 1 ? max(0, 1 - (t - land(_i)) / 10) : 0, _squash = 1 + 0.12 * _land * dsin((t - land(_i)) * 36);
            sd_promo_shadow(_x - 62, _ty - 62, 124, 124, _bounce, 0.7);
            var _m = sd_promo_place(_x, _y, _spin, 1.0 / _squash, _squash);
            sd_promo_die(124, _face, (_i == 1 || _i == 3) ? _link : 0);
            matrix_set(matrix_world, _m);
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (t >= length) done = true;
    };
    static forget = function() { for (var _i = 0; _i < 4; _i++) owner.forget(pictures[_i]); };
}

/// A picture in a game: cards are dealt, their art comes from the model; one card is played and knocks out another
function SDPromoCards(_owner, _round) constructor
{
    owner = _owner;
    name = "cards";
    t = 0;
    var _style = ", fantasy creature illustration, full body, centered, detailed oil painting, dark moody background, rim light";
    var _list = ["a little fire salamander made of glowing embers", "a wise owl wizard holding a lantern", "a crystal golem with shining blue crystals",
                 "a brave little knight made of mushrooms", "a giant sea turtle carrying a tiny island with a tree"];
    seeds = [307, 311, 505, 409, 504];          // chosen from GMSD_PICK
    pictures = [];
    for (var _i = 0; _i < 5; _i++) array_push(pictures, new SDPromoPicture(_list[_i] + _style, seeds[_i] + 1000 * _round));
    enemy = new SDPromoPicture("a grumpy stone troll with mossy shoulders" + _style, 306 + 1000 * _round);
    gems = [3, 2, 4, 1, 3];
    tilt = [-3, 2, -1, 3, -2];
    played = 2;
    length = 540;
    done = false;

    static deal = function(_i) { return 20 + _i * 22; };
    static hold_saves = function() { return false; };
    static start = function() { for (var _i = 0; _i < 5; _i++) owner.request(pictures[_i]); owner.request(enemy); };
    static waiting = function()
    {
        for (var _i = 0; _i < 5; _i++) if (t == deal(_i) + 34 && !pictures[_i].settled()) return true;
        return t == 280 && !enemy.settled();
    };
    static draw = function()
    {
        sd_promo_camera(t, length, 0.035, PROMO_W * 0.5, PROMO_H * 0.5);
        sd_promo_desk();
        var _w = 250, _deck_x = 150, _deck_y = 540;
        // the deck
        for (var _k = 5; _k >= 0; _k--)
        {
            var _m = sd_promo_place(_deck_x + _k * 2, _deck_y - _k * 3, -8, 1, 1);
            if (_k == 5) sd_promo_shadow(-_w / 2, -_w * 0.7, _w, _w * 1.4, 0, 0.8);
            sd_promo_card(_w, -1, undefined, 0, 0, sd_promo_shade(_deck_x, _deck_y));
            matrix_set(matrix_world, _m);
        }
        // the enemy's card comes from above
        var _ef = sd_promo_ease((t - 240) / 40);
        if (_ef > 0)
        {
            var _ex = lerp(2150, 1340, _ef), _ey = lerp(-260, 420, _ef), _ea = lerp(-40, 4, _ef), _flip = clamp((t - 284) / 16, 0, 1), _face = -dcos(_flip * 180);
            var _hit = t >= 386 ? t - 386 : -1, _shake = (_hit >= 0 && _hit < 20) ? dsin(_hit * 80) * 18 * (1 - _hit / 20) : 0, _out = sd_promo_ease((t - 406) / 46);
            _ex += _shake + _out * 760; _ey += _out * 300; _ea += _out * -38;
            var _sc = 1.25 * (1 - _out * 0.25), _m = sd_promo_place(_ex, _ey, _ea, _sc, _sc);
            sd_promo_shadow(-_w / 2, -_w * 0.7, _w, _w * 1.4, (1 - _ef) * 160 + 10, 1);
            sd_promo_card(_w, _face, enemy, (t - 300) / 26, 2, sd_promo_shade(_ex, _ey));
            matrix_set(matrix_world, _m);
            if (_hit >= 0 && _hit < 14)
            {
                gpu_set_blendmode(bm_add);
                draw_set_colour(#ffd890);
                var _gs = (120 + _hit * 34) / 64;
                draw_sprite_ext(sd_promo_glow_sprite(), 0, 1340 - 150, 420, _gs, _gs, 0, #ffd890, 0.9 * (1 - _hit / 14));
                draw_set_alpha(1);
                gpu_set_blendmode(bm_normal);
            }
        }
        // sparks at the hit
        if (t >= 386 && t < 436)
        {
            gpu_set_blendmode(bm_add);
            var _old = random_get_seed();
            random_set_seed(99);
            for (var _k = 0; _k < 28; _k++)
            {
                var _a = random(360), _v = 6 + random(16), _age = t - 386, _px = 1190 + lengthdir_x(_v * _age, _a), _py = 420 + lengthdir_y(_v * _age, _a) + 0.25 * _age * _age;
                draw_set_colour(choose(#ffd27a, #ff9a3a, #fff4d0));
                draw_set_alpha(max(0, 1 - _age / 50));
                draw_circle(_px, _py, 4 + random(4), false);
            }
            random_set_seed(_old);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        // the five cards: dealt in a row, turned, gathered into a hand; one is played
        for (var _i = 0; _i < 5; _i++)
        {
            var _f = (t - deal(_i)) / 30;
            if (_f < 0) continue;
            var _e = sd_promo_ease(_f), _rx = 430 + _i * 290, _ry = 560;
            var _x = lerp(_deck_x, _rx, _e), _y = lerp(_deck_y, _ry, _e) - dsin(min(1, _f) * 180) * 140, _a = lerp(-8, tilt[_i], _e), _lift = dsin(min(1, _f) * 180) * 120, _sc = 1;
            var _flip = clamp((t - deal(_i) - 34) / 16, 0, 1), _face = -dcos(_flip * 180), _art = (t - deal(_i) - 50) / 30;
            // into the hand
            var _h = sd_promo_ease((t - 200) / 44), _hx = PROMO_W / 2 + (_i - 2) * 175, _hy = 930 + abs(_i - 2) * 26, _ha = -(_i - 2) * 6;
            _x = lerp(_x, _hx, _h); _y = lerp(_y, _hy, _h); _a = lerp(_a, _ha, _h); _sc = lerp(1, 0.92, _h);
            var _shade = sd_promo_shade(_x, _y);
            if (_i == played)
            {
                var _p = sd_promo_ease((t - 320) / 40), _go = sd_promo_ease((t - 372) / 14), _back = sd_promo_ease((t - 388) / 22);
                _x = lerp(_x, 600, _p) + (_go - _back) * 450; _y = lerp(_y, 420, _p); _a = lerp(_a, 0, _p) - (_go - _back) * 8; _sc = lerp(_sc, 1.25, _p);
                _lift = max(_lift, _p * 60);
                _shade = sd_promo_shade(_x, _y);
            }
            else if (t > 320) _shade = max(_shade, 0.28 * sd_promo_ease((t - 320) / 30));
            var _m = sd_promo_place(_x, _y, _a, _sc, _sc);
            sd_promo_shadow(-_w / 2, -_w * 0.7, _w, _w * 1.4, _lift + 6, 1);
            sd_promo_card(_w, _face, pictures[_i], _art, gems[_i], _shade);
            matrix_set(matrix_world, _m);
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (t >= length) done = true;
    };
    static forget = function() { for (var _i = 0; _i < 5; _i++) owner.forget(pictures[_i]); owner.forget(enemy); };
}

/// Several at once: six sheets ask for a picture together; the jobs wait their turn. One is called off while it waits
function SDPromoQueue(_owner, _round) constructor
{
    owner = _owner;
    name = "queue";
    t = 0;
    var _style = ", detailed oil painting, storybook illustration, warm soft light";
    var _list = ["a cosy cottage in deep snow at dusk, warm light in the windows", "a hot air balloon over green hills and a winding river",
                 "a red fox in an autumn forest, falling golden leaves", "a tall sailing ship at dawn on a calm sea",
                 "a stone castle on a high cliff", "a sleepy cat on a windowsill between flower pots"];
    seeds = [103, 508, 402, 205, 101, 406];     // chosen from GMSD_PICK
    pictures = [];
    for (var _i = 0; _i < 6; _i++) array_push(pictures, new SDPromoPicture(_list[_i] + _style, seeds[_i] + 1000 * _round));
    stopped = 4;
    arrive = array_create(6, -1);
    last = -1;
    end_at = -1;
    asked = false;
    done = false;
    length = 600;

    static start = function() { };
    static hold_saves = function() { return t >= 60 && t < 74; };     // from asking to calling off, the film keeps real time
    static next_one = function() { for (var _i = 0; _i < 6; _i++) if (_i != stopped && arrive[_i] < 0) return _i; return -1; };
    static waiting = function()
    {
        var _n = next_one();
        if (!asked || _n < 0 || t < 84) return false;
        if (last >= 0 && t < arrive[last] + 22) return false;
        return !pictures[_n].settled();
    };
    static draw = function()
    {
        // ask for all six at once, then call one off while it is still waiting (the first is being painted by then)
        if (t == 64 && !asked) { asked = true; for (var _i = 0; _i < 6; _i++) owner.request(pictures[_i]); }
        if (t == 70 && pictures[stopped].job >= 0) { sd_job_cancel(pictures[stopped].job); show_debug_message("promo: queue, job of sheet " + string(stopped) + " called off"); }
        var _n = next_one();
        if (asked && _n >= 0 && t >= 84 && (last < 0 || t >= arrive[last] + 22) && pictures[_n].settled()) { arrive[_n] = t; last = _n; }
        if (_n < 0 && end_at < 0) end_at = t + 40 + 150;

        sd_promo_camera(t, max(length, end_at), 0.035);
        sd_promo_desk();
        var _s = 360, _gx = 70, _gy = 56, _x0 = (PROMO_W - _s * 3 - _gx * 2) / 2, _y0 = (PROMO_H - _s * 2 - _gy) / 2 - 10;
        for (var _i = 0; _i < 6; _i++)
        {
            var _x = _x0 + (_i mod 3) * (_s + _gx), _y = _y0 + (_i div 3) * (_s + _gy), _in = sd_promo_ease((t - _i * 7) / 30);
            _y += (1 - _in) * 760;
            if (_i == stopped && t >= 72)
            {
                // thrown away: it lifts, turns and leaves the desk
                var _f = (t - 72) / 46;
                if (_f >= 1) continue;
                var _e = _f * _f, _cx = _x + _s / 2 - _e * 420, _cy = _y + _s / 2 + _e * 760 - dsin(_f * 180) * 80, _sc = 1 - 0.55 * _e;
                var _m = sd_promo_place(_cx, _cy, _e * 140, _sc, _sc * (1 - 0.35 * dsin(_f * 180)));
                sd_promo_shadow(-_s / 2, -_s / 2, _s, _s, 30 + _f * 200, 0.7);
                sd_promo_sheet(-_s / 2, -_s / 2, _s, _s, undefined, 0, 1, sd_promo_shade(_cx, _cy));
                matrix_set(matrix_world, _m);
                continue;
            }
            sd_promo_shadow(_x, _y, _s, _s, 0, 0.75);
            sd_promo_sheet(_x, _y, _s, _s, pictures[_i], arrive[_i] < 0 ? 0 : (t - arrive[_i]) / 40, 1);
            if (asked && arrive[_i] < 0) sd_promo_dots(_x + _s / 2, _y + _s / 2, t, min(1, (t - 64) / 10));
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (end_at >= 0 && t >= end_at) done = true;
    };
    static forget = function() { for (var _i = 0; _i < 6; _i++) owner.forget(pictures[_i]); };
}

/// The painting forms: the picture the model shows after each of its steps (SDPreview.TinyDecoder), then the finished one
function SDPromoForming(_owner, _round) constructor
{
    owner = _owner;
    name = "forming";
    t = 0;
    picture = new SDPromoPicture("a cosy treehouse village in a giant old oak tree at sunset, glowing lanterns, rope bridges, detailed oil painting, storybook illustration, warm soft light", 21 + 1000 * _round);
    picture.hd = true; picture.w = 768; picture.h = 512; picture.previews = true;
    per = [56, 46, 36, 26, 20, 18, 18, 18, 18, 18, 18];      // pictures of the film for each step: the first changes are the big ones
    length = 600;
    done = false;

    static hold_saves = function() { return false; };
    static start = function() { owner.request(picture); };
    static waiting = function() { return t == 36 && !picture.settled(); };
    static seq = function(_i)
    {
        var _n = array_length(picture.steps);
        if (_i <= 0) return sd_promo_blank();
        return _i <= _n ? picture.step_tex(_i - 1) : picture.tex();
    };
    static draw = function()
    {
        var _n = array_length(picture.steps), _stages = _n + 1, _at = [36];
        for (var _i = 0; _i < _stages; _i++) array_push(_at, _at[_i] + per[min(_i, array_length(per) - 1)]);
        length = _at[_stages] + 190;
        sd_promo_camera(t, length, 0.05);
        sd_promo_desk();
        var _w = 1320, _h = 880, _x = (PROMO_W - _w) / 2, _y = (PROMO_H - _h) / 2 - 10, _in = sd_promo_ease(t / 34);
        _y += (1 - _in) * 900;
        var _shade = sd_promo_shade(_x + _w / 2, _y + _h / 2);
        sd_promo_shadow(_x, _y, _w, _h, 0, 0.75);
        if (t < 36 || !picture.is_ready()) sd_promo_sheet(_x, _y, _w, _h, undefined, 0, 1, _shade);
        else
        {
            var _k = 0;
            while (_k < _stages && t >= _at[_k + 1]) _k++;
            var _come = _k >= _stages ? 1 : clamp((t - _at[_k]) / ((_at[_k + 1] - _at[_k]) * 0.75), 0, 1);
            if (_k >= _stages) sd_book_draw_sheet(_x, _y, _w, _h, seq(_stages), true, -1, true, 0, 0, _shade);
            else sd_book_draw_sheet(_x, _y, _w, _h, seq(_k), _k > 0, seq(_k + 1), true, _come, _k == 0 ? 1 : 0.5, _shade);
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (t >= length) done = true;
    };
    static forget = function() { owner.forget(picture); };
}

/// A game level drawn with flat shapes, as a game would have it before its art is done (768 x 512)
function sd_promo_level()
{
    var _s = surface_create(768, 512);
    surface_set_target(_s);
    draw_clear(#a8d8f4);
    draw_rectangle_colour(0, 0, 768, 300, #6fb4ec, #6fb4ec, #c4e6f8, #c4e6f8, false);
    draw_set_circle_precision(48);
    draw_set_colour(#8cc08a);
    draw_circle(120, 470, 190, false); draw_circle(420, 500, 230, false); draw_circle(700, 470, 180, false);
    draw_set_colour(#fff8e0);
    draw_circle(640, 90, 38, false);
    // the ground and three platforms: earth with grass on top
    var _plats = [[0, 430, 768, 82], [70, 290, 210, 44], [310, 200, 180, 44], [530, 310, 200, 44]];
    for (var _i = 0; _i < 4; _i++)
    {
        var _p = _plats[_i];
        draw_set_colour(#8a5a32); draw_rectangle(_p[0], _p[1], _p[0] + _p[2], _p[1] + _p[3], false);
        draw_set_colour(#58a83c); draw_rectangle(_p[0], _p[1], _p[0] + _p[2], _p[1] + 14, false);
    }
    // a tree, coins and the hero
    draw_set_colour(#6a4424); draw_rectangle(668, 350, 684, 430, false);
    draw_set_colour(#3f8a3a); draw_circle(676, 340, 42, false);
    draw_set_colour(#f2c230);
    for (var _i = 0; _i < 3; _i++) { draw_circle(355 + _i * 45, 168, 14, false); draw_circle(580 + _i * 50, 278, 14, false); }
    draw_set_colour(#d83a2e); draw_roundrect_ext(140, 222, 182, 290, 14, 14, false);
    draw_set_colour(c_white); draw_circle(170, 244, 8, false);
    draw_set_colour(c_black); draw_circle(172, 244, 3, false);
    draw_set_circle_precision(24);
    draw_set_colour(c_white);
    surface_reset_target();
    return _s;
}

/// Picture to picture: a level drawn with flat shapes becomes finished art, twice, in two worlds; its layout stays (init_image + strength)
function SDPromoPhoto(_owner, _round) constructor
{
    owner = _owner;
    name = "photo";
    t = 0;
    var _style = ", 2D side view game level, platforms, detailed painted game art, rich colours", _seed = 31 + 1000 * _round;
    base = new SDPromoPicture("", 0);         // the level: no model, it is ready at once
    base.surface = sd_promo_level();
    base.sprite = sprite_create_from_surface(base.surface, 0, 0, 768, 512, false, false, 0, 0);
    base.state = "ready";
    var _list = ["a sunny jungle with old mossy stone ruins, floating mossy stone platforms, a little red hero, gold coins, palm trees" + _style,
                 "a magical candy land, platforms made of chocolate and pink icing, a little red hero, gold coins, a lollipop tree" + _style];
    variants = [];
    for (var _i = 0; _i < 2; _i++)
    {
        var _v = new SDPromoPicture(_list[_i], _seed + _i);
        _v.hd = true; _v.w = 768; _v.h = 512; _v.init = base; _v.strength = 0.55; _v.grain = 0.35;
        array_push(variants, _v);
    }
    change = [120, 270];
    length = 270 + 64 + 160;
    done = false;

    static hold_saves = function() { return false; };
    // one after the other: two at once leave too little memory on an 8 GB Mac
    static start = function() { owner.request(variants[0]); };
    static waiting = function()
    {
        for (var _i = 0; _i < 2; _i++) if (t == change[_i] && !variants[_i].settled()) return true;
        return false;
    };
    static draw = function()
    {
        if (variants[0].settled() && variants[1].state == "new") owner.request(variants[1]);
        sd_promo_camera(t, length, 0.05);
        sd_promo_desk();
        var _w = 1320, _h = 880, _x = (PROMO_W - _w) / 2, _y = (PROMO_H - _h) / 2 - 10, _in = sd_promo_ease(t / 34);
        _y += (1 - _in) * 900;
        var _shade = sd_promo_shade(_x + _w / 2, _y + _h / 2);
        sd_promo_shadow(_x, _y, _w, _h, 0, 0.75);
        if (t < change[0]) sd_book_draw_sheet(_x, _y, _w, _h, base.tex(), false, -1, true, 0, 0, _shade);
        else
        {
            var _k = t < change[1] ? 0 : 1, _from = _k == 0 ? base : variants[0], _to = variants[_k];
            var _b = _to.tex(), _come = clamp((t - change[_k]) / 64, 0, 1);
            sd_book_draw_sheet(_x, _y, _w, _h, _from.tex(), _k > 0, _b, true, _come, 1, _shade);
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (t >= length) done = true;
    };
    static forget = function() { base.forget(); for (var _i = 0; _i < 2; _i++) owner.forget(variants[_i]); };
}

/// Painting over a part: a golden crayon marks part of the sky, and only that part is painted anew (mask_image)
function SDPromoPaint(_owner, _round) constructor
{
    owner = _owner;
    name = "paint";
    t = 0;
    var _style = ", detailed oil painting, storybook illustration", _seed = 41 + 1000 * _round;
    var _words = "a wide green valley with a calm blue lake, mountains far away, a few small clouds, summer afternoon";
    base = new SDPromoPicture(_words + _style, _seed);
    base.hd = true; base.w = 768; base.h = 512;
    result = new SDPromoPicture("(one giant red and yellow striped hot air balloon, close:1.7) floating in the blue sky, " + _words + _style, _seed + 1);
    result.hd = true; result.w = 768; result.h = 512; result.init = base; result.strength = 1; result.cfg = 2.5;
    // the crayon's path in the picture (768 x 512): rows to and fro over an oval of sky
    path = [];
    var _cx = 520, _cy = 150, _rx = 150, _ry = 105, _rows = 6;
    for (var _r = 0; _r < _rows; _r++)
    {
        var _yy = _cy - _ry + _r * (2 * _ry / (_rows - 1)), _half = _rx * sqrt(max(0.08, 1 - sqr((_yy - _cy) / (_ry * 1.08))));
        for (var _j = 0; _j <= 12; _j++)
        {
            var _f = _j / 12;
            if (_r mod 2 == 1) _f = 1 - _f;
            array_push(path, [_cx - _half + _f * 2 * _half, _yy + dsin(_f * 360) * 6]);
        }
    }
    radius = 40;
    paint_from = 70;
    paint_to = 170;
    ask_at = 176;
    reveal = 186;
    length = reveal + 70 + 170;
    overlay = -1;
    asked = false;
    done = false;

    static hold_saves = function() { return false; };
    static start = function() { owner.request(base); };
    static waiting = function() { return (t == 20 && !base.settled()) || (t == reveal && !result.settled()); };
    static strokes = function(_count, _bg)
    {
        draw_clear_alpha(_bg, _bg == c_black ? 1 : 0);
        draw_set_colour(c_white);
        gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
        for (var _i = 0; _i < _count; _i++)
        {
            var _p = path[_i];
            draw_circle(_p[0], _p[1], radius, false);
            draw_sprite_ext(sd_promo_glow_sprite(), 0, _p[0], _p[1], radius * 1.5 / 64, radius * 1.5 / 64, 0, c_white, 0.6);
            if (_i > 0) { draw_set_alpha(1); draw_line_width(path[_i - 1][0], path[_i - 1][1], _p[0], _p[1], radius * 2); }
        }
        gpu_set_blendmode(bm_normal);
    };
    static draw = function()
    {
        var _n = array_length(path), _count = clamp(round((t - paint_from) / (paint_to - paint_from) * _n), 0, _n);
        if (t >= ask_at && !asked && base.is_ready())
        {
            asked = true;
            result.mask = surface_create(768, 512);
            surface_set_target(result.mask);
            strokes(_n, c_black);
            surface_reset_target();
            // grain only under the crayon: the model keeps the picture outside the mask as it gets it
            var _g = sd_promo_grain(base.tex(), 0.35), _tex = surface_get_texture(_g);
            result.init_surface = surface_create(768, 512);
            surface_set_target(result.init_surface);
            draw_surface(base.tex(), 0, 0);
            for (var _i = 0; _i < _n; _i++)
            {
                var _px = path[_i][0], _py = path[_i][1], _r = radius - 4;
                draw_primitive_begin_texture(pr_trianglefan, _tex);
                draw_vertex_texture(_px, _py, _px / 768, _py / 512);
                for (var _a = 0; _a <= 24; _a++) { var _vx = _px + lengthdir_x(_r, _a * 15), _vy = _py + lengthdir_y(_r, _a * 15); draw_vertex_texture(_vx, _vy, _vx / 768, _vy / 512); }
                draw_primitive_end();
            }
            surface_reset_target();
            surface_free(_g);
            owner.request(result);
            surface_free(result.init_surface);      // the job has its own copy
            result.init_surface = -1;
        }
        sd_promo_camera(t, length, 0.05);
        sd_promo_desk();
        var _w = 1320, _h = 880, _x = (PROMO_W - _w) / 2, _y = (PROMO_H - _h) / 2 - 10, _in = sd_promo_ease(t / 34);
        _y += (1 - _in) * 900;
        var _shade = sd_promo_shade(_x + _w / 2, _y + _h / 2), _sx = _w / 768, _sy = _h / 512;
        sd_promo_shadow(_x, _y, _w, _h, 0, 0.75);
        if (t < reveal || !result.is_ready()) sd_promo_sheet(_x, _y, _w, _h, base, (t - 20) / 40, 1, _shade);
        else sd_book_draw_sheet(_x, _y, _w, _h, base.tex(), true, result.tex(), true, clamp((t - reveal) / 70, 0, 1), 1, _shade);
        // the golden paint, fading as the new part comes
        var _fade = 1 - clamp((t - reveal) / 50, 0, 1);
        if (_count > 0 && _fade > 0)
        {
            if (!surface_exists(overlay)) overlay = surface_create(768, 512);
            surface_set_target(overlay);
            strokes(_count, c_white);
            surface_reset_target();
            draw_surface_stretched_ext(overlay, _x, _y, _w, _h, #ffc860, 0.42 * _fade);
            gpu_set_blendmode(bm_add);
            draw_surface_stretched_ext(overlay, _x, _y, _w, _h, #6a4410, 0.5 * _fade);
            gpu_set_blendmode(bm_normal);
        }
        // the crayon comes in, paints, and goes
        var _cin = sd_promo_ease((t - paint_from + 30) / 30), _cout = sd_promo_ease((t - paint_to) / 36);
        if (_cin > 0 && _cout < 1)
        {
            var _p = path[clamp(_count - 1, 0, _n - 1)], _tx = _x + _p[0] * _sx, _ty = _y + _p[1] * _sy;
            _tx += (1 - _cin) * 700 + _cout * 700; _ty += (1 - _cin) * 300 + _cout * 300;
            sd_book_draw_crayon(_tx, _ty, #e0a030, 1.6);
        }
        matrix_set(matrix_world, matrix_build_identity());
        if (t >= length) done = true;
    };
    static forget = function()
    {
        owner.forget(base);
        owner.forget(result);
        if (surface_exists(result.mask)) surface_free(result.mask);
        if (surface_exists(overlay)) surface_free(overlay);
    };
}
