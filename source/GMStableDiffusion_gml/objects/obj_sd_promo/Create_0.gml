/// The promo pages (scr_sd_promo): 1 2 3 or the arrow keys change the page, SPACE or a tap in the middle plays it again with other seeds,
/// a tap at the left or right edge goes to the page before or after, ESCAPE goes back to the sketchbook
film_list = os_browser == browser_not_a_browser && environment_get_variable("GMSD_FILM") != "" ? string_split(environment_get_variable("GMSD_FILM"), "+") : [];
filming = array_length(film_list) > 0;
pick = os_browser == browser_not_a_browser ? real("0" + string_digits(environment_get_variable("GMSD_PICK"))) : 0;
names = ["dice", "cards", "queue", "forming", "photo", "paint"];
models = sd_is_supported() ? sd_demo_find_models() : [];
model = -1;
model_info = undefined;
state = !sd_is_supported() ? "unsupported" : (array_length(models) == 0 ? "missing" : "loading");
note = "";
page = undefined;
page_index = 0;
film_index = 0;
round_no = 0;
frame = -1;
pending = [];       // pictures of the film not saved yet
retry = [];         // pictures asked for again when there is memory
save_pending = function()
{
    for (var _i = 0; _i < array_length(pending); _i++)
    {
        if (surface_exists(pending[_i])) surface_save(pending[_i], $"gmsd_promo/{page.name}_{string_replace_all(string_format(number, 4, 0), " ", "0")}.png");
        else show_debug_message("promo: a picture of the film was lost");
        number++;
        if (surface_exists(pending[_i])) surface_free(pending[_i]);
    }
    pending = [];
};
every = max(1, real("0" + string_digits(environment_get_variable("GMSD_EVERY"))));    // a quick look: only every Nth picture of a film
shown = 0;
number = 0;
pick_list = [];
pick_at = 0;

/// The pictures of these pages come from words alone: the quickest model that does that (SDXS) is used when it is there
var _use = 0;
for (var _i = 0; _i < array_length(models); _i++) if (models[_i].file == "sdxs-512-q8.gguf") _use = _i;
use = array_length(models) > 0 ? models[_use] : undefined;
/// Pages that start from a picture, or show the steps, use SD 1.5 + LCM, with TAESD for the pictures of the steps
use15 = undefined;
for (var _i = 0; _i < array_length(models); _i++) if (models[_i].file == "sd15-q8.gguf") use15 = models[_i];
model15 = -1;
loading = 0;
// a film of only these pages loads only SD 1.5 (two models at once leave too little memory on an 8 GB Mac)
var _small = !filming;
for (var _i = 0; _i < array_length(film_list); _i++) if (array_get_index(["dice", "cards", "queue"], film_list[_i]) >= 0) _small = true;
if (!_small && use15 != undefined) use = use15;

request = function(_picture)
{
    var _m = _picture.hd ? model15 : model, _info = _picture.hd ? use15 : use;
    if (_m < 0 || _info == undefined) { _picture.state = "failed"; return; }
    var _o = sd_demo_options(_info, _picture.words, 512);
    _o.width = _picture.w;
    _o.height = _picture.h;
    _o.seed = _picture.seed;
    if (_picture.cfg != undefined) _o.cfg_scale = _picture.cfg;
    var _init = -1, _mask = -1;
    if (_picture.init != undefined && _picture.init.tex() >= 0)
    {
        var _from = surface_exists(_picture.init_surface) ? _picture.init_surface : (_picture.grain > 0 ? sd_promo_grain(_picture.init.tex(), _picture.grain) : _picture.init.tex());
        _init = sd_image_from_surface(_from);
        if (_from != _picture.init.tex() && _from != _picture.init_surface) surface_free(_from);
        _o.init_image = _init;
        _o.strength = _picture.strength;
        _o.steps = 10;          // as the sketchbook: in 6 steps a picture started from another one hardly changes
        if (surface_exists(_picture.mask)) { _mask = sd_image_from_surface(_picture.mask); _o.mask_image = _mask; }
    }
    if (_picture.previews) { _o.preview = SDPreview.TinyDecoder; _o.preview_interval = 1; }
    _o.negative_prompt = "text, letters, words, watermark, signature, logo, frame, border, blurry" + (_picture.hd ? ", flat colours, childish drawing, clip art" : "");
    var _me = self, _p = _picture;
    _picture.state = "waiting";
    var _on_step = method({ p: _p }, function(_progress)
    {
        if (_progress.preview_serial <= p.serial) return;
        p.serial = _progress.preview_serial;
        var _s = sd_preview_to_surface(_progress, -1);
        if (!surface_exists(_s)) return;
        array_push(p.steps, sprite_create_from_surface(_s, 0, 0, surface_get_width(_s), surface_get_height(_s), false, false, 0, 0));
        surface_free(_s);
    });
    _picture.job = sd_generate(_m, _o, method({ me: _me, p: _p }, function(_result)
    {
        p.job = -1;
        if (_result.success)
        {
            var _s = sd_image_to_surface(_result.images[0]);
            p.sprite = sprite_create_from_surface(_s, 0, 0, surface_get_width(_s), surface_get_height(_s), false, false, 0, 0);
            p.surface = _s;
            p.seconds = _result.seconds;
            p.state = "ready";
            sd_result_free(_result);
            show_debug_message($"promo: seed {p.seed} in {string_format(p.seconds, 0, 2)} s, {array_length(p.steps)} step pictures: {p.words}");
        }
        else
        {
            p.state = _result.error == SDError.Cancelled ? "cancelled" : "failed";
            // right after a big picture the memory comes back a moment later: try once more in 3 seconds
            if (p.state == "failed" && string_pos("Not enough memory", _result.message) > 0 && p.tries < 3)
            {
                p.tries++;
                p.state = "retry";
                p.retry_at = current_time + 3000;
                array_push(me.retry, p);
            }
            show_debug_message($"promo: seed {p.seed} {p.state}: {_result.message}");
        }
    }), _picture.previews ? _on_step : undefined);
    if (_init > 0) sd_image_free(_init);       // the job has its own copies
    if (_mask > 0) sd_image_free(_mask);
    if (_picture.job < 0) { _picture.state = "failed"; show_debug_message("promo: " + string(sd_last_error())); }
};
forget = function(_picture)
{
    if (_picture.job >= 0) sd_job_cancel(_picture.job);
    _picture.forget();
};

open_page = function(_name)
{
    if (page != undefined) page.forget();
    switch (_name)
    {
        case "cards": page = new SDPromoCards(self, round_no); break;
        case "queue": page = new SDPromoQueue(self, round_no); break;
        case "forming": page = new SDPromoForming(self, round_no); break;
        case "photo": page = new SDPromoPhoto(self, round_no); break;
        case "paint": page = new SDPromoPaint(self, round_no); break;
        default: page = new SDPromoDice(self, round_no); break;
    }
    number = 0;
    shown = 0;
    started = state == "ready";
    if (started) page.start();
};
started = false;

if (state == "loading")
{
    var _loaded = function(_event)
    {
        if (_event.model != model && _event.model != model15) return;
        var _info = _event.model == model ? use : use15;
        if (!_event.success)
        {
            state = "failed";
            note = _event.message;
            show_debug_message("promo: " + note);
            if (filming) game_end();
            return;
        }
        show_debug_message("promo: " + _info.name + " on " + _event.info.device_description);
        note = _info.name;
        if (--loading <= 0 && state == "loading") state = "ready";
    };
    var _mo = new SDModelOptions();
    if (use15 != undefined && use15.tiny != undefined) { _mo.tiny_decoder_path = use15.tiny; _mo.tiny_decoder_preview_only = true; }
    model = sd_model_load(use.path, use == use15 ? _mo : new SDModelOptions(), _loaded);
    if (model < 0) { state = "failed"; note = sd_last_error(); }
    else loading++;
    if (use15 != undefined && use15 != use)
    {
        model15 = sd_model_load(use15.path, _mo, _loaded);
        if (model15 < 0) { state = "failed"; note = sd_last_error(); }
        else loading++;
    }
    else if (use15 == use) model15 = model;
}
if (filming) open_page(film_list[0]);
else open_page(names[0]);
