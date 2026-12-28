// GMStableDiffusion demo: a small immediate-mode UI (Draw GUI only) and the demo's shared helpers.

#macro SD_COL_BG       make_colour_rgb(18, 20, 28)
#macro SD_COL_PANEL    make_colour_rgb(32, 36, 48)
#macro SD_COL_ROW      make_colour_rgb(42, 47, 62)
#macro SD_COL_BTN      make_colour_rgb(58, 66, 90)
#macro SD_COL_BTN_HOT  make_colour_rgb(84, 96, 130)
#macro SD_COL_ON       make_colour_rgb(64, 132, 214)
#macro SD_COL_RED      make_colour_rgb(214, 62, 62)
#macro SD_COL_GOOD     make_colour_rgb(96, 200, 120)
#macro SD_COL_TEXT     make_colour_rgb(232, 236, 244)
#macro SD_COL_DIM      make_colour_rgb(150, 160, 180)

#macro SD_FONT 0.4      // the letters are 40 units high: scale 1 is 16

// The Autotest configuration (Igor --config=Autotest) runs the checks at start-up
#macro GMSD_AUTOTEST false
#macro Autotest:GMSD_AUTOTEST true

/// Sizes the GUI layer to the window so the short side is at most 720 units. Call once per step.
function sd_demo_fit_gui()
{
    var _w = window_get_width(), _h = window_get_height();
    if (_w <= 0 || _h <= 0) return;
    var _k = max(0.25, min(_w, _h) / 720), _gw = round(_w / _k), _gh = round(_h / _k);
    if (display_get_gui_width() != _gw || display_get_gui_height() != _gh) display_set_gui_size(_gw, _gh);
}

function sd_demo_mx() { return device_mouse_x_to_gui(0); }
function sd_demo_my() { return device_mouse_y_to_gui(0); }
function sd_demo_in(_x, _y, _w, _h) { return point_in_rectangle(sd_demo_mx(), sd_demo_my(), _x, _y, _x + _w, _y + _h); }

function sd_demo_text(_x, _y, _text, _colour = SD_COL_TEXT, _scale = 1, _halign = fa_left, _valign = fa_top, _alpha = 1)
{
    var _filter = gpu_get_texfilter();
    gpu_set_texfilter(true);
    draw_set_font(fnt_sd);
    draw_set_halign(_halign); draw_set_valign(_valign);
    draw_text_transformed_colour(_x, _y, _text, _scale * SD_FONT, _scale * SD_FONT, 0, _colour, _colour, _colour, _colour, _alpha);
    draw_set_halign(fa_left); draw_set_valign(fa_top);
    gpu_set_texfilter(_filter);
}

/// A button; true on the frame it is released over it
function sd_demo_button(_x, _y, _w, _h, _label, _on = false, _enabled = true, _colour = SD_COL_ON)
{
    var _hot = _enabled && sd_demo_in(_x, _y, _w, _h);
    draw_set_alpha(_enabled ? 1 : 0.4);
    draw_set_colour(_on ? _colour : (_hot ? SD_COL_BTN_HOT : SD_COL_BTN));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 12, 12, false);
    draw_set_alpha(1);
    sd_demo_text(_x + _w / 2, _y + _h / 2, _label, _enabled ? SD_COL_TEXT : SD_COL_DIM, 1, fa_center, fa_middle);
    return _hot && device_mouse_check_button_released(0, mb_left);
}

/// The top bar. True when Back is used
function sd_demo_header(_title)
{
    var _gw = display_get_gui_width();
    draw_set_colour(SD_COL_PANEL);
    draw_rectangle(0, 0, _gw, 52, false);
    sd_demo_text(20, 26, _title, SD_COL_TEXT, 1.4, fa_left, fa_middle);
    return sd_demo_button(_gw - 124, 8, 112, 36, "Back") || keyboard_check_released(vk_escape);
}

function sd_demo_platform()
{
    if (os_browser != browser_not_a_browser) return "HTML5";
    switch (os_type)
    {
        case os_android: return "Android";
        case os_ios: return "iOS";
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
    }
    return "other";
}


/// The folder of the model files: the environment variable GMSD_MODELS, else "models" in the save folder
function sd_demo_models_folder()
{
    var _f = environment_get_variable("GMSD_MODELS");
    // the test on an Android emulator: adb can write there, see docs/TESTING.md
    if (GMSD_AUTOTEST && os_type == os_android)
    {
        _f = "/sdcard/Android/data/com.kaguva.gmstablediffusion/files/models";
        // a test app with the model inside (tools/windows/sd_apk.ps1 -Model): the library needs a real file, so it is copied out once
        if (!file_exists(_f + "/sdxs-512-q8.gguf") && file_exists("sdxs-512-q8.gguf"))
        {
            _f = game_save_id + "models/";
            if (!file_exists(_f + "sdxs-512-q8.gguf"))
            {
                var _b = buffer_load("sdxs-512-q8.gguf");
                if (buffer_exists(_b)) { buffer_save(_b, _f + "sdxs-512-q8.gguf"); buffer_delete(_b); }
            }
        }
    }
    if (_f == "") return game_save_id + "models/";
    var _last = string_char_at(_f, string_length(_f));
    return (_last == "/" || _last == "\\") ? _f : _f + "/";
}

/// The models this demo knows, best first; only those whose files are there. See docs/MODELS.md
function sd_demo_find_models()
{
    var _f = sd_demo_models_folder(), _has = function(_path) { return sd_estimate_memory(_path, 64, 64) > 0; };
    var _all = [
        // only models that work in several steps can start from a drawing
        { name: "SD 1.5 + LCM", file: "sd15-q8.gguf", lora: "lcm-lora-sd15.safetensors", steps: 6, cfg: 1.5, sampler: "lcm", from_drawing: true },
        { name: "SDXS 512", file: "sdxs-512-q8.gguf", lora: "", steps: 1, cfg: 1, sampler: "euler", from_drawing: false },
    ];
    var _r = [];
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _m = _all[_i];
        if (!_has(_f + _m.file) || (_m.lora != "" && !_has(_f + _m.lora))) continue;
        _m.path = _f + _m.file;
        _m.lora_path = _m.lora == "" ? "" : _f + _m.lora;
        _m.tiny = _has(_f + "taesd.safetensors") ? _f + "taesd.safetensors" : undefined;
        array_push(_r, _m);
    }
    return _r;
}

/// What every image of one of these models needs
function sd_demo_options(_model, _prompt, _size)
{
    var _o = new SDImageOptions();
    _o.prompt = _prompt;
    _o.width = _size; _o.height = _size;
    _o.steps = _model.steps;
    _o.cfg_scale = _model.cfg;
    _o.sampler = _model.sampler;
    if (_model.lora_path != "")
    {
        var _l = new SDLora();
        _l.path = _model.lora_path;
        _l.strength = 1;
        _o.loras = [_l];
    }
    return _o;
}

/// A turning ring: it stutters when the game does
/// @ignore
function __sd_demo_spinner()
{
    static _sprite = -1;
    if (sprite_exists(_sprite)) return _sprite;
    var _s = surface_create(40, 40);
    surface_set_target(_s);
    draw_clear_alpha(c_white, 0);
    draw_set_colour(c_white);
    for (var _i = 0; _i < 8; _i++) { draw_set_alpha((_i + 1) / 8); draw_circle(20 + lengthdir_x(14, _i * 45), 20 + lengthdir_y(14, _i * 45), 4, false); }
    draw_set_alpha(1);
    surface_reset_target();
    _sprite = sprite_create_from_surface(_s, 0, 0, 40, 40, false, false, 20, 20);
    surface_free(_s);
    return _sprite;
}
