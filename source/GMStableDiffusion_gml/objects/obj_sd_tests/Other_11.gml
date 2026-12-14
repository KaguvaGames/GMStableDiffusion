/// The tests that make images
add_last = function()
{
    add("shutdown", 300, function(_s)
    {
        if (_s.step == 0)
        {
            var _im = disc_image();
            sd_shutdown();
            check(sd_get_image_count() == 0 && sd_get_job_count() == 0 && sd_image_get_width(_im) == 0, "sd_shutdown frees everything");
            _s.again = undefined;
            sd_get_devices(method(_s, function(_r) { again = _r; }));
            _s.step = 1;
        }
        if (_s.again == undefined) return false;
        check(_s.again.success, "and it can be used again");
        return true;
    });
};
if (fast == undefined)
{
    add("no test model", 1, function(_s) { skip("everything that makes images: put sdxs-512-q8.gguf in " + folder); return true; });
    add_last();
    exit;
}

add("a device that is not there", 30, function(_s)
{
    if (_s.step == 0)
    {
        var _o = new SDModelOptions();
        _o.device = "Quantum7";
        _s.handle = sd_model_load(fast.path, _o, method(_s, function(_e) { r = _e; }));
        _s.step = 1;
    }
    if (_s.r == undefined) return false;
    check(_s.r.error == SDError.DeviceNotFound, "DeviceNotFound", _s.r.message);
    sd_model_free(_s.handle);
    return true;
});
add("load", 600, function(_s)
{
    if (_s.step == 0)
    {
        frames = { count: 0, worst: 0, slow: 0 };
        sd_set_log_callback(2, function(_level, _text) { log("     log " + string(_level) + ": " + _text); });
        model = sd_model_load(fast.path, undefined, method(_s, function(_e) { r = _e; n++; }));
        check(model > 0 && sd_model_get_info(model) == undefined, "sd_model_load returns at once");
        _s.step = 1;
        return false;
    }
    if (_s.r == undefined) return false;
    if (_s.step == 1)
    {
        sd_set_log_callback(-1, undefined);
        if (!check(_s.r.success, "loaded", _s.r.message)) { model = -1; return true; }
        var _i = _s.r.info;
        device = _i;
        if (_i.device == "CPU") test_size = 256;        // a slow processor makes small pictures here
        log("     " + _i.family + " on " + _i.device + " (" + _i.device_description + "), " + string(_i.threads) + " threads, " + num(_i.file_size, 0) + " MB, " + num(_i.load_seconds) + " s; game memory " + num(sd_get_memory().game, 0) + " MB");
        log("     frames while loading: " + string(frames.count) + ", longest " + num(frames.worst, 1) + " ms, over 50 ms: " + string(frames.slow));
        check(string_pos("SDXS", _i.family) > 0 && _i.file_size > 600 && _i.threads >= 1, "sd_model_get_info", _i.family);
        check(sd_model_get_state(model) == SDModelState.Ready && sd_model_get_info(model).family == _i.family, "Ready");
        check(sd_estimate_memory(fast.path, 1024, 1024) > sd_estimate_memory(fast.path, 512, 512), "sd_estimate_memory", num(sd_estimate_memory(fast.path, 512, 512), 0) + " MB for 512 x 512");
        _s.step = 2; _s.t0 = current_time;
        return false;
    }
    if (current_time - _s.t0 < 300) return false;
    check(_s.n == 1, "one callback");
    return true;
});
add("wrong image options", 10, function(_s)
{
    if (model < 0) return true;
    var _none = function(_r) { }, _try = function(_field, _value)
    {
        var _o = options();
        _o[$ _field] = _value;
        return sd_generate(model, _o, function(_r) { });
    };
    check(_try("width", 500) == SDError.InvalidArgument && _try("height", 32) == SDError.InvalidArgument, "sizes", sd_last_error);
    check(_try("steps", 0) == SDError.InvalidArgument && _try("count", 0) == SDError.InvalidArgument && _try("strength", 1.5) == SDError.InvalidArgument, "steps, count, strength", sd_last_error);
    check(_try("sampler", "nonsense") == SDError.InvalidArgument, "sampler", sd_last_error);
    check(_try("scheduler", "nonsense") == SDError.InvalidArgument, "scheduler", sd_last_error);
    check(_try("init_image", 12345) == SDError.InvalidHandle, "init_image that is not there", sd_last_error);
    check(_try("control_image", 12345) == SDError.InvalidHandle, "control_image that is not there");
    var _l = new SDLora();
    _l.path = "no_such.safetensors"; _l.strength = 1;
    check(_try("loras", [_l]) == SDError.NotFound, "LoRA that is not there", sd_last_error);
    var _im = disc_image(), _o = options();
    _o.mask_image = _im;
    check(sd_generate(model, _o, _none) == SDError.InvalidArgument, "mask without a picture", sd_last_error);
    _o = options(); _o.control_image = _im;
    check(sd_generate(model, _o, _none) == SDError.InvalidArgument, "control image without a ControlNet", sd_last_error);
    _o = options(); _o.preview = SDPreview.TinyDecoder;
    check(sd_generate(model, _o, _none) == SDError.InvalidArgument, "TinyDecoder preview without the decoder", sd_last_error);
    sd_image_free(_im);
    check(sd_get_job_count() == 0, "no job was started");
    return true;
});
add("text to image, fixed seed", 900, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        _s.seen = [];
        frames = { count: 0, worst: 0, slow: 0 };
        _s.job = start(_s, options(), "r", method(_s, function(_p) { array_push(seen, _p); }));
        check(_s.job > 0 && sd_get_job_count() == 1 && sd_job_get_state(_s.job) != SDJobState.None && sd_job_get_progress(_s.job).job == _s.job, "a job");
        _s.step = 1;
        return false;
    }
    if (_s.step == 1)
    {
        if (_s.r == undefined) return false;
        var _r = _s.r;
        if (!check(_r.success && array_length(_r.images) == 1 && _r.job == _s.job, "an image", _r.message)) { model = -1; return true; }
        first = sd_image_get_stats(_r.images[0]);
        log("     " + string(_r.width) + " x " + string(_r.height) + " in " + num(_r.seconds) + " s, the step " + num(_r.sampling_seconds) + " s; frames " + string(frames.count) + ", longest " + num(frames.worst, 1) + " ms, over 50 ms: " + string(frames.slow));
        check(_r.width == test_size && sd_image_get_width(_r.images[0]) == test_size && _r.seed == 42, "size and seed");
        check(first.deviation > 25 && first.detail > 0.5 && first.detail < 12 && first.mean_a == 255, "it is a picture: contrast, and smooth as noise is not", "deviation " + num(first.deviation) + ", detail " + num(first.detail));
        check(first.mean_r > first.mean_g && first.mean_r > first.mean_b, "a red apple is red", num(first.mean_r) + " " + num(first.mean_g) + " " + num(first.mean_b));
        check(frames.count > _r.seconds * 10, "the game kept drawing", string(frames.count) + " frames in " + num(_r.seconds) + " s");
        var _up = true, _sampling = false;
        for (var _i = 1; _i < array_length(_s.seen); _i++) if (_s.seen[_i].progress < _s.seen[_i - 1].progress) _up = false;
        for (var _i = 0; _i < array_length(_s.seen); _i++) if (_s.seen[_i].stage == "sampling" && _s.seen[_i].step == 1) _sampling = true;
        check(array_length(_s.seen) >= 2 && _up && _sampling, "progress only goes up", string(array_length(_s.seen)) + " reports");
        check(sd_get_job_count() == 0 && sd_job_get_state(_s.job) == SDJobState.None && sd_job_cancel(_s.job) == SDError.InvalidHandle, "the job is over");
        sd_image_save(_r.images[0], "gmsd_autotest_apple.png");
        start(_s, options(), "r2");
        _s.step = 2;
        return false;
    }
    if (_s.r2 == undefined) return false;
    if (_s.step == 2)
    {
        check(_s.r2.success && sd_image_get_stats(_s.r2.images[0]).checksum == first.checksum, "the same seed gives exactly the same image", string(first.checksum) + ", " + num(_s.r2.seconds) + " s");
        sd_result_free(_s.r2);
        var _o = options();
        _o.seed = 43;
        start(_s, _o, "r2");
        _s.step = 3;
        return false;
    }
    var _d = compare(_s.r.images[0], _s.r2.images[0]);
    check(_s.r2.success && _d.inside > 5, "another seed gives another one", num(_d.inside));
    sd_result_free(_s.r2); sd_result_free(_s.r);
    return true;
});
add("several images, random seed, waiting jobs", 900, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        var _o = options(), _q = options();
        _o.count = 2;
        _s.last = undefined;
        start(_s, _o, "r", method(_s, function(_p) { last = _p; }));
        _q.seed = undefined;
        _s.job2 = start(_s, _q, "r2");
        check(sd_get_job_count() == 2 && sd_job_get_state(_s.job2) == SDJobState.Queued && sd_job_get_progress(_s.job2).stage == "queued", "the second job waits");
        _s.step = 1;
        return false;
    }
    if (_s.r == undefined || _s.r2 == undefined) return false;
    if (check(_s.r.success && array_length(_s.r.images) == 2 && _s.last.image_count == 2 && _s.last.image_index == 1, "two images", _s.r.message))
        check(sd_image_get_stats(_s.r.images[0]).checksum == first.checksum && sd_image_get_stats(_s.r.images[1]).checksum != first.checksum, "seed, then seed + 1");
    check(_s.r2.success && _s.r2.seed >= 0, "a random seed is reported", string(_s.r2.seed));
    sd_result_free(_s.r); sd_result_free(_s.r2);
    return true;
});
add("cancel", 600, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        var _o = options();
        _o.steps = 20;                       // long enough to stop it
        _s.running = false;
        _s.job = start(_s, _o, "r", method(_s, function(_p) { if (_p.step >= 1) running = true; }));
        _s.job2 = start(_s, options(), "r2");
        check(sd_job_cancel(_s.job2) == 0, "cancel a job that waits");
        check(sd_get_job_count() == 1, "it is gone at once");
        _s.step = 1;
        return false;
    }
    if (_s.step == 1)
    {
        if (_s.r2 == undefined || !_s.running) return false;
        check(_s.r2.error == SDError.Cancelled && !_s.r2.success && array_length(_s.r2.images) == 0, "its callback says Cancelled");
        _s.t0 = current_time;
        check(sd_job_cancel(_s.job) == 0, "cancel the one that runs");
        _s.step = 2;
        return false;
    }
    if (_s.r == undefined) return false;
    if (_s.step == 2)
    {
        check(_s.r.error == SDError.Cancelled && array_length(_s.r.images) == 0, "Cancelled after " + string(current_time - _s.t0) + " ms");
        start(_s, options());
        _s.step = 3;
        return false;
    }
    check(_s.r.success && sd_image_get_stats(_s.r.images[0]).checksum == first.checksum, "the next job works, same image as before");
    sd_result_free(_s.r);
    return true;
});
add("preview", 600, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        var _o = options();
        _o.steps = 3; _o.preview = SDPreview.Fast;
        _s.p = undefined; _s.surf = -1;
        start(_s, _o, "r", method(_s, function(_p) { if (p == undefined || p.preview_serial != _p.preview_serial) surf = sd_preview_to_surface(_p, surf); p = _p; }));
        _s.step = 1;
        return false;
    }
    if (_s.r == undefined) return false;
    check(_s.r.success && _s.p.preview_serial >= 1 && _s.p.preview_width == test_size / 8, "previews", string(_s.p.preview_serial) + " of " + string(_s.p.preview_width) + " x " + string(_s.p.preview_height));
    if (check(surface_exists(_s.surf), "as a surface"))
    {
        var _im = sd_image_from_surface(_s.surf), _st = sd_image_get_stats(_im);
        check(_st.deviation > 10 && _st.mean_a == 255, "with a picture in it", "deviation " + num(_st.deviation));
        sd_image_free(_im); surface_free(_s.surf);
    }
    sd_result_free(_s.r);
    return true;
});
add("image to image and inpainting", 900, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        work = surface_create(test_size, test_size);
        surface_set_target(work);
        // first the square: GameMaker's iOS simulator does not draw a rectangle that comes right after a circle
        draw_clear(c_black);
        draw_set_colour(c_white);
        draw_rectangle(test_size / 4, test_size / 4, test_size * 3 / 4 - 1, test_size * 3 / 4 - 1, false);
        surface_reset_target();
        _s.mask = sd_image_from_surface(work);
        var _m = sd_image_get_stats(_s.mask);
        check(abs(_m.mean_r - 63.75) < 2 && _m.mean_r == _m.mean_b, "the mask: a white square, a quarter of the picture", num(_m.mean_r) + " " + num(_m.mean_g) + " " + num(_m.mean_b));
        surface_set_target(work);
        draw_clear(make_colour_rgb(250, 250, 250));
        draw_set_colour(make_colour_rgb(40, 90, 220));
        draw_circle(test_size / 2, test_size / 2, test_size * 0.3, false);
        surface_reset_target();
        _s.sketch = sd_image_from_surface(work);
        surface_free(work);
        var _o = options("a blue ball on a white background");
        _o.steps = 4; _o.strength = 0.3; _o.init_image = _s.sketch;
        start(_s, _o);
        _o = options("a red rose");
        _o.steps = 2; _o.strength = 1; _o.init_image = _s.sketch; _o.mask_image = _s.mask;
        start(_s, _o, "r2");
        sd_image_free(_s.mask);              // the job has its own copy
        _s.step = 1;
        return false;
    }
    if (_s.r == undefined || _s.r2 == undefined) return false;
    if (check(_s.r.success, "image to image", _s.r.message))
    {
        var _d = compare(_s.sketch, _s.r.images[0]);
        check(_d.inside < 60 && sd_image_get_stats(_s.r.images[0]).checksum != sd_image_get_stats(_s.sketch).checksum, "a low strength stays close to the picture", num(_d.inside));
        sd_image_save(_s.r.images[0], "gmsd_autotest_img2img.png");
    }
    if (check(_s.r2.success, "inpainting", _s.r2.message))
    {
        var _d = compare(_s.sketch, _s.r2.images[0], 0.25, 0.25, 0.75, 0.75);
        check(_d.inside > 15 && _d.outside < 8 && _d.inside > _d.outside * 3, "only the white part of the mask changed", "inside " + num(_d.inside) + ", outside " + num(_d.outside));
        sd_image_save(_s.r2.images[0], "gmsd_autotest_inpaint.png");
    }
    sd_result_free(_s.r); sd_result_free(_s.r2);
    sd_image_free(_s.sketch);
    return true;
});
add("not enough memory", 60, function(_s)
{
    if (model < 0) return true;
    if (sd_get_memory().total > 40000) { skip("this computer may have enough memory for 4096 x 4096"); return true; }
    if (_s.step == 0)
    {
        var _o = options();
        _o.width = 4096; _o.height = 4096;       // about 40 GB
        start(_s, _o);
        _s.step = 1;
        return false;
    }
    if (_s.r == undefined) return false;
    check(_s.r.error == SDError.OutOfMemory, "OutOfMemory before anything breaks", _s.r.message);
    return true;
});
add("weights out and in again", 600, function(_s)
{
    if (model < 0) return true;
    if (_s.step == 0)
    {
        _s.used = sd_get_memory().game;
        check(sd_model_unload_weights(model) == 0, "sd_model_unload_weights");
        _s.t0 = current_time; _s.step = 1;
    }
    if (_s.step == 1)
    {
        if (current_time - _s.t0 < 1500) return false;
        var _now = sd_get_memory().game;
        log("     game memory " + num(_s.used, 0) + " -> " + num(_now, 0) + " MB");
        // short of memory (a small phone) the library had let most of the model go by itself: then the game is below its size already
        if (device.device == "CPU") check(_now < max(_s.used - 300, device.file_size * 0.7), "the memory is free again");
        start(_s, options());
        _s.step = 2;
        return false;
    }
    if (_s.r == undefined) return false;
    check(_s.r.success && sd_image_get_stats(_s.r.images[0]).checksum == first.checksum, "the next image loads them again: the same image", num(_s.r.seconds) + " s");
    sd_result_free(_s.r);
    return true;
});
add("free the model while it works", 120, function(_s)
{
    if (model < 0 && _s.step == 0) return true;
    if (_s.step == 0)
    {
        events = 0;
        var _o = options(), _f = function(_r) { events += _r.error == SDError.Cancelled ? 1 : 100; };
        _o.steps = 20;
        sd_generate(model, _o, _f);
        sd_generate(model, _o, _f);
        _s.t0 = current_time; _s.step = 1;
    }
    if (_s.step == 1)
    {
        if (current_time - _s.t0 < 200) return false;
        check(sd_model_free(model) == 0 && sd_model_get_state(model) == SDModelState.None, "sd_model_free");
        model = -1;
        _s.step = 2; _s.t0 = current_time;
    }
    if (_s.step == 2)
    {
        if (events < 2) return false;
        _s.note = string(current_time - _s.t0) + " ms";
        _s.step = 3; _s.t0 = current_time;
    }
    if (current_time - _s.t0 < 1000) return false;
    check(events == 2 && sd_get_job_count() == 0, "both jobs were cancelled, once each", _s.note);
    return true;
});

// ---------------------------------------------------------------------------------------------------------------- the larger model
if (good != undefined) add("SD 1.5 with a LoRA and the tiny decoder", 1500, function(_s)
{
    if (_s.step == 0)
    {
        if (device == undefined || device.device == "CPU") { skip("SD 1.5: too slow on this processor for a test"); return true; }
        current = good;
        var _o = new SDModelOptions();
        _o.tiny_decoder_path = good.tiny;
        model = sd_model_load(good.path, _o, method(_s, function(_e) { r = _e; }));
        check(model > 0, "load", sd_last_error);
        _s.step = 1;
    }
    if (_s.step == 1)
    {
        if (_s.r == undefined) return false;
        if (!_s.r.success)
        {
            if (_s.r.error == SDError.OutOfMemory) skip("SD 1.5: " + _s.r.message);
            else check(false, "loaded", _s.r.message);
            sd_model_free(model); model = -1; current = fast;
            return true;
        }
        log("     " + _s.r.info.family + " on " + _s.r.info.device_description + ", " + num(_s.r.info.load_seconds) + " s");
        check(_s.r.info.has_tiny_decoder && !_s.r.info.has_controlnet, "loaded with the tiny decoder");
        var _o = options("a photo of a red apple on a wooden table");
        _o.preview = SDPreview.TinyDecoder;
        frames = { count: 0, worst: 0, slow: 0 };
        _s.p = undefined;
        start(_s, _o, "r2", method(_s, function(_p) { p = _p; }));
        _s.step = 2;
        return false;
    }
    if (_s.step == 2)
    {
        if (_s.r2 == undefined) return false;
        if (check(_s.r2.success, "an image with the LCM LoRA", _s.r2.message))
        {
            var _st = sd_image_get_stats(_s.r2.images[0]);
            log("     " + string(good.steps) + " steps in " + num(_s.r2.seconds) + " s, a step " + num(_s.r2.sampling_seconds / good.steps) + " s; frames " + string(frames.count) + ", longest " + num(frames.worst, 1) + " ms, over 50 ms: " + string(frames.slow));
            check(_st.deviation > 25 && _st.detail < 15, "a picture", num(_st.deviation) + ", " + num(_st.detail));
            check(_s.p != undefined && _s.p.steps == good.steps && _s.p.preview_width == test_size, "previews at full size", _s.p == undefined ? "" : string(_s.p.preview_serial));
            sd_image_save(_s.r2.images[0], "gmsd_autotest_sd15.png");
        }
        var _o = options("a photo of a red apple on a wooden table");
        _o.loras = undefined;
        start(_s, _o);
        _s.step = 3;
        return false;
    }
    if (_s.r == undefined) return false;
    if (_s.step == 3)
    {
        if (check(_s.r.success, "the same without the LoRA", _s.r.message) && _s.r2.success)
        {
            var _d = compare(_s.r2.images[0], _s.r.images[0]);
            check(_d.inside > 8, "the LoRA changes the image", num(_d.inside));
        }
        sd_result_free(_s.r); sd_result_free(_s.r2);
        // the demo's case: a drawing becomes a painted thing of the same shape and colour
        work = surface_create(test_size, test_size);
        surface_set_target(work);
        draw_clear(c_white);
        draw_set_colour(make_colour_rgb(214, 40, 40));
        draw_circle(test_size / 2, test_size / 2, test_size * 0.3, false);
        surface_reset_target();
        _s.sketch = sd_image_from_surface(work);
        surface_free(work);
        var _o = options("a shiny red apple, digital painting, single object, plain white background");
        _o.init_image = _s.sketch; _o.strength = 0.7; _o.cfg_scale = 1.5;
        start(_s, _o);
        _s.step = 4;
        return false;
    }
    if (check(_s.r.success, "image to image", _s.r.message))
    {
        var _d = compare(_s.sketch, _s.r.images[0]), _im = _s.r.images[0];
        check(_d.inside > 2 && _d.inside < 45, "the drawing's shape and colour stay", num(_d.inside));
        sd_image_save(_im, "gmsd_autotest_sd15_drawing.png");
    }
    sd_result_free(_s.r); sd_image_free(_s.sketch);
    sd_model_free(model);
    model = -1; current = fast;
    return true;
});
add_last();
