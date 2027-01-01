/// The magic sketchbook: draw something crude, and the model paints it. GMSD_SHOW=1 makes a film of it (pictures in the folder show)
show = os_browser == browser_not_a_browser ? environment_get_variable("GMSD_SHOW") : "";
models = sd_is_supported() ? sd_demo_find_models() : [];
model_index = 0;
model = -1;
state = !sd_is_supported() ? "unsupported" : (array_length(models) == 0 ? "missing" : "loading");   // loading, ready, working, failed
note = "";
device = "";
scenes = sd_book_scenes();
scene = 0;
keyboard_string = scenes[0].words;

canvas = -1;                    // the drawing
dabs = [];                      // the example that draws itself...
dab = 0;                        // ...and how far it is
colours = [ #17402c, #5aa845, #3f8fd2, #7cc6ee, #141b4d, #5b2a6e, #d62828, #e07a35, #f7b267, #ffd84a, #6b3f1d, #a9a9b5, #ffffff, #1a1a1a];
colour = 6;
brush = 60;
last_x = -1; last_y = -1;

job = -1;
progress = undefined;
shots = [];                     // the pictures of one job: the steps, then the painting
now = -1;                       // how many of them are fully there: shots[now] is on the sheet, shots[now + 1] comes
come = 0;
seconds = 0;
compare = false;
strength = 0.66;                // how far the painting may leave the drawing: 0 keeps it, 1 forgets it
grain = 0.35;

new_canvas = function()
{
    if (!surface_exists(canvas)) canvas = surface_create(BOOK_W, BOOK_H);
    surface_set_target(canvas);
    draw_clear(c_white);
    surface_reset_target();
};
forget_shots = function()
{
    for (var _i = 0; _i < array_length(shots); _i++) if (surface_exists(shots[_i])) surface_free(shots[_i]);
    shots = [];
    now = -1;
    come = 0;
};
/// Draws one of the examples, dab by dab
start_scene = function(_index)
{
    scene = _index;
    keyboard_string = scenes[_index].words;
    strength = scenes[_index].strength;
    grain = scenes[_index].grain;
    forget_shots();
    new_canvas();
    dabs = sd_book_dabs(scenes[_index].strokes);
    dab = 0;
};
draw_more = function(_count)
{
    var _to = min(array_length(dabs), dab + _count);
    if (_to > dab) sd_book_draw_dabs(canvas, dabs, dab, _to);
    dab = _to;
};

load = function()
{
    var _m = models[model_index], _o = new SDModelOptions();
    state = "loading";
    note = "Loading " + _m.name + "...";
    if (_m.tiny != undefined && _m.lora != "") _o.tiny_decoder_path = _m.tiny;
    model = sd_model_load(_m.path, _o, function(_event)
    {
        if (_event.model != model) return;
        if (model_index < array_length(models) - 1 && (!_event.success || _event.info.device == "CPU"))
        {
            sd_model_free(model);
            model_index++;
            load();
            return;
        }
        state = _event.success ? "ready" : "failed";
        note = _event.success ? models[model_index].name + " on " + _event.info.device_description : _event.message;
        if (_event.success) device = _event.info.device == "CPU" ? "the processor" : _event.info.device_description;
    });
    if (model < 0) { state = "failed"; note = sd_last_error(); }
};

paint = function(_words, _seed = -1)
{
    if (state != "ready") return;
    draw_more(infinity);
    forget_shots();
    var _m = models[model_index], _o = sd_demo_options(_m, _words + sd_book_style(), 512), _sketch = -1;
    _o.width = BOOK_W;
    _o.height = BOOK_H;
    _o.negative_prompt = "text, letters, watermark, signature, logo, frame, blurry, flat colours, childish drawing";
    _o.preview = _m.tiny != undefined ? SDPreview.TinyDecoder : SDPreview.Fast;
    if (_seed >= 0) _o.seed = _seed;
    if (_m.from_drawing)
    {
        var _rough = sd_book_for_model(canvas, grain);
        _sketch = sd_image_from_surface(_rough);
        surface_free(_rough);
        _o.init_image = _sketch;
        _o.steps = 10;
        _o.strength = strength;
    }
    job = sd_generate(model, _o, function(_result)
    {
        job = -1;
        state = "ready";
        if (_result.success)
        {
            array_push(shots, sd_image_to_surface(_result.images[0]));
            seconds = _result.seconds;
            note = $"Painted in {string_format(seconds, 0, 1)} s on {device}";
            sd_result_free(_result);
        }
        else note = _result.error == SDError.Cancelled ? "Stopped" : _result.message;
    }, function(_p)
    {
        if (_p.preview_serial > 0 && (progress == undefined || _p.preview_serial != progress.preview_serial)) array_push(shots, sd_preview_to_surface(_p));
        progress = _p;
    });
    if (_sketch >= 0) sd_image_free(_sketch);
    if (job < 0) { note = sd_last_error(); job = -1; return; }
    state = "working";
    progress = undefined;
    note = "Painting...";
};

film_surface = -1;
film = show == "" ? undefined : new SDBookFilm(self);
start_scene(0);
if (state == "loading") load();
