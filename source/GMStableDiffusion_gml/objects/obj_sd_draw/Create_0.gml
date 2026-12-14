/// Draw your own item: a sketch and a few words become a game item.
models = sd_is_supported() ? sd_demo_find_models() : [];
model_index = 0;
choose_for_me = true;           // until the player picks a model
model = -1;
state = !sd_is_supported() ? "unsupported" : (array_length(models) == 0 ? "missing" : "loading");   // loading, ready, working, failed
note = "";
info = undefined;

// the drawing
size = 512;
canvas = -1;
colours = [c_black, c_white, make_colour_rgb(128, 128, 128), make_colour_rgb(214, 40, 40), make_colour_rgb(240, 130, 30), make_colour_rgb(245, 210, 60),
           make_colour_rgb(60, 170, 70), make_colour_rgb(50, 110, 220), make_colour_rgb(130, 60, 180), make_colour_rgb(130, 80, 40)];
colour = 3;
brush = 24;
last_x = -1; last_y = -1;
drawn = false;

// the words
kinds = [["Potion", "a potion bottle with glowing liquid"], ["Sword", "a fantasy sword"], ["Shield", "a round wooden shield"], ["Gem", "a sparkling cut gemstone"],
         ["Hat", "a wizard hat"], ["Mushroom", "a magic mushroom"], ["Key", "an ornate golden key"], ["Own words", ""]];
styles = [["Painted", "digital painting, fantasy game icon, detailed"], ["Cartoon", "cartoon style, thick outlines, flat colours, game icon"], ["3D", "3d render, glossy, game icon"]];
item = 0;
style = 0;
words = "";
keyboard_string = "";
keep = 0.5;                     // how much of the drawing stays

// the result
job = -1;
progress = undefined;
preview = -1;
items = [];                     // { sprite, words, seed, seconds }
shown = -1;

load = function()
{
    if (model >= 0) sd_model_free(model);
    state = "loading";
    var _m = models[model_index], _o = new SDModelOptions();
    note = "Loading " + _m.name + "...";
    if (_m.tiny != undefined && _m.lora != "") _o.tiny_decoder_path = _m.tiny;      // SDXS has a small decoder of its own
    model = sd_model_load(_m.path, _o, function(_event)
    {
        if (_event.model != model) return;
        state = _event.success ? "ready" : "failed";
        // too large for this computer, or no graphics card for its six steps: start with the next one
        if (choose_for_me && model_index < array_length(models) - 1 && (!_event.success || _event.info.device == "CPU"))
        {
            model_index++;
            load();
            return;
        }
        info = _event.info;
        note = _event.success ? models[model_index].name + " on " + _event.info.device_description + ", loaded in " + string_format(_event.info.load_seconds, 0, 1) + " s" : _event.message;
    });
    if (model < 0) { state = "failed"; note = sd_last_error(); }
};

prompt = function()
{
    var _what = kinds[item][1] == "" ? words : kinds[item][1] + (words == "" ? "" : ", " + words);
    return _what + ", " + styles[style][1] + ", single object, centered, plain white background";
};

/// _from_drawing: image to image, else only the words
make = function(_from_drawing)
{
    if (state != "ready") return;
    var _m = models[model_index], _o = sd_demo_options(_m, prompt(), size), _sketch = -1;
    _o.negative_prompt = "text, frame, people, hands, blurry";
    _o.preview = SDPreview.Fast;
    if (_from_drawing && _m.from_drawing && surface_exists(canvas))
    {
        _sketch = sd_image_from_surface(canvas);
        _o.init_image = _sketch;
        _o.strength = lerp(0.95, 0.45, keep);
    }
    job = sd_generate(model, _o, function(_result)
    {
        state = "ready";
        job = -1;
        if (_result.success)
        {
            array_push(items, { sprite: sd_image_to_sprite(_result.images[0], true), seed: _result.seed, seconds: _result.seconds });
            shown = array_length(items) - 1;
            note = "Made in " + string_format(_result.seconds, 0, 1) + " s, seed " + string(_result.seed);
            sd_result_free(_result);
        }
        else note = _result.error == SDError.Cancelled ? "Stopped" : _result.message;
    }, function(_progress)
    {
        if (progress == undefined || _progress.preview_serial != progress.preview_serial) preview = sd_preview_to_surface(_progress, preview);
        progress = _progress;
    });
    if (_sketch >= 0) sd_image_free(_sketch);       // the job has its own copy
    if (job < 0) { note = sd_last_error(); job = -1; return; }
    state = "working";
    progress = undefined;
    note = "Working...";
};

/// A line of the brush on the canvas
stroke = function(_x1, _y1, _x2, _y2, _colour, _width)
{
    surface_set_target(canvas);
    draw_set_colour(_colour);
    draw_set_circle_precision(64);
    draw_circle(_x1, _y1, _width / 2, false);
    draw_circle(_x2, _y2, _width / 2, false);
    draw_line_width(_x1, _y1, _x2, _y2, _width);
    draw_set_circle_precision(24);
    surface_reset_target();
    drawn = true;
};

/// The tour's drawing: a round red bottle
paint_example = function()
{
    stroke(256, 330, 256, 330, c_black, 270);
    stroke(256, 330, 256, 330, colours[3], 246);
    stroke(256, 130, 256, 220, c_black, 96);
    stroke(256, 130, 256, 225, colours[2], 74);
    stroke(256, 84, 256, 96, colours[9], 80);
    stroke(200, 290, 190, 330, c_white, 22);
};

if (state == "loading") load();
