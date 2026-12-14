/// The tests that need no model
add("basics", 5, function(_s)
{
    log("     " + sd_get_version() + ", GameMaker " + GM_runtime_version + " on " + sd_demo_platform());
    check(string_pos("stable-diffusion.cpp", sd_get_version()) > 0, "the version names the library");
    var _m = sd_get_memory();
    check(_m.total > 1000 && _m.available > 50 && _m.available <= _m.total && _m.game > 10, "memory", num(_m.available, 0) + " of " + num(_m.total, 0) + " MB free, the game uses " + num(_m.game, 0));
    check(sd_get_image_count() == 0 && sd_get_job_count() == 0, "nothing open at the start");
    check(sd_get_devices(function(_r) { devices = _r; }) == 0, "sd_get_devices");
    return true;
});
add("devices", 60, function(_s)
{
    if (devices == undefined) return false;
    check(devices.success && array_length(devices.devices) > 0, "it answers");
    var _cpu = false;
    for (var _i = 0; _i < array_length(devices.devices); _i++)
    {
        var _d = devices.devices[_i], _type = _d.type == SDDeviceType.Cpu ? "processor" : (_d.type == SDDeviceType.Gpu ? "graphics card" : "integrated graphics");
        log("     " + _d.name + ": " + _d.description + ", " + _type + ", " + num(_d.memory_free, 0) + " of " + num(_d.memory_total, 0) + " MB free");
        if (_d.type == SDDeviceType.Cpu) _cpu = true;
    }
    check(_cpu, "the processor is in the list");
    return true;
});
add("wrong arguments", 5, function(_s)
{
    var _none = function(_e) { }, _o = new SDImageOptions();
    check(sd_generate(999, _o, _none) == SDError.InvalidHandle && sd_last_error() != "", "generate without a model", sd_last_error);
    check(sd_model_load("no_such_model.gguf", undefined, _none) == SDError.NotFound, "a file that is not there", sd_last_error);
    check(sd_model_load("", undefined, _none) == SDError.InvalidArgument, "no path");
    check(sd_model_free(5) == SDError.InvalidHandle && sd_model_unload_weights(5) == SDError.InvalidHandle && sd_model_get_state(5) == SDModelState.None && sd_model_get_info(5) == undefined, "no such model");
    check(sd_job_cancel(5) == SDError.InvalidHandle && sd_job_get_state(5) == SDJobState.None && sd_job_get_progress(5) == undefined, "no such job");
    check(sd_image_free(5) == SDError.InvalidHandle && sd_image_get_width(5) == 0 && sd_image_get_stats(5) == undefined && sd_image_to_surface(5) == -1 && sd_image_to_sprite(5) == -1, "no such image");
    check(sd_image_save(5, "x.png") == SDError.InvalidHandle && sd_estimate_memory("no_such_model.gguf", 512, 512) == 0, "no such image to save, no such file to estimate");
    check(sd_set_log_callback(7, undefined) == SDError.InvalidArgument, "log level");
    return true;
});
add("images", 10, function(_s)
{
    var _im = disc_image(), _st = sd_image_get_stats(_im);
    check(_im > 0 && sd_image_get_width(_im) == 96 && sd_image_get_height(_im) == 64 && sd_get_image_count() == 1, "sd_image_create");
    var _share = 0;
    for (var _y = 0; _y < 64; _y++) for (var _x = 0; _x < 96; _x++) _share += point_distance(_x, _y, 48, 32) < 20;
    _share /= 96 * 64;
    check(abs(_st.mean_r - lerp(240, 224, _share)) < 0.01 && abs(_st.mean_g - lerp(240, 64, _share)) < 0.01 && abs(_st.mean_b - lerp(240, 32, _share)) < 0.01 && _st.mean_a == 255,
        "means", num(_st.mean_r) + " " + num(_st.mean_g) + " " + num(_st.mean_b));
    check(_st.deviation > 20 && _st.detail > 0 && _st.detail < 10, "deviation and detail", num(_st.deviation) + ", " + num(_st.detail));

    var _bytes = 96 * 64 * 4, _mid = 8 + (32 * 96 + 48) * 4, _b = buffer_create(_bytes + 8, buffer_fixed, 1);
    buffer_set_used_size(_b, _bytes + 8);
    check(sd_image_read(_im, _b, 8, true) == _bytes && buffer_peek(_b, _mid, buffer_u32) == 0xFFE04020, "sd_image_read with red and blue exchanged");
    check(sd_image_read(_im, _b, 8, false) == _bytes && buffer_peek(_b, 8, buffer_u32) == 0xFFF0F0F0 && buffer_peek(_b, _mid, buffer_u32) == 0xFF2040E0, "and as it is, at an offset");
    // GameMaker's buffer_crc32 leaves out the last inversion
    var _crc = buffer_crc32(_b, 8, _bytes);
    check(_crc == _st.checksum || ((_crc ^ 0xFFFFFFFF) & 0xFFFFFFFF) == _st.checksum, "the checksum is the CRC-32 of the bytes", string(_crc) + ", " + string(_st.checksum));
    check(sd_image_read(_im, _b, 12, false) == SDError.BufferTooSmall && sd_image_create(_b, 0, 97, 64, false) == SDError.BufferTooSmall && sd_image_create(_b, 0, 0, 64, false) == SDError.InvalidArgument,
        "buffers that are too small", sd_last_error);
    buffer_delete(_b);

    var _half = sd_image_resize(_im, 48, 32), _up = sd_image_resize(_half, 96, 64), _sh = sd_image_get_stats(_half), _d = compare(_im, _up);
    check(sd_image_get_width(_half) == 48 && abs(_sh.mean_r - _st.mean_r) < 1 && abs(_sh.mean_b - _st.mean_b) < 1 && _d.inside < 5, "resize keeps the picture", num(_d.inside));
    sd_image_free(_half); sd_image_free(_up);

    var _clear = sd_image_remove_background(_im, 30), _sc = sd_image_get_stats(_im);
    check(abs(_clear - 96 * 64 * (1 - _share)) < 8 && abs(_sc.mean_a - 255 * _share) < 2, "remove the background", string(_clear) + " pixels clear, alpha " + num(_sc.mean_a));

    check(sd_image_save(_im, "gmsd_autotest_disc.png") == 0 && file_exists("gmsd_autotest_disc.png"), "save as PNG");
    var _sprite = sprite_add("gmsd_autotest_disc.png", 1, false, false, 0, 0), _back = sd_image_from_sprite(_sprite), _d2 = compare(_im, _back);
    check(sprite_get_width(_sprite) == 96 && _d2.inside < 1 && abs(sd_image_get_stats(_back).mean_a - _sc.mean_a) < 1, "GameMaker reads the same picture from the PNG", num(_d2.inside));
    sprite_delete(_sprite); sd_image_free(_back); file_delete("gmsd_autotest_disc.png");
    sd_image_free(_im);

    var _im2 = disc_image(), _surf = sd_image_to_surface(_im2), _c = surface_getpixel(_surf, 48, 32), _im3 = sd_image_from_surface(_surf);
    check(abs(colour_get_red(_c) - 224) < 2 && abs(colour_get_green(_c) - 64) < 2 && abs(colour_get_blue(_c) - 32) < 2, "colours in a surface", string(colour_get_red(_c)) + " " + string(colour_get_green(_c)) + " " + string(colour_get_blue(_c)));
    check(sd_image_get_stats(_im2).checksum == sd_image_get_stats(_im3).checksum, "surface and back: the same bytes");
    surface_free(_surf);
    var _sp = sd_image_to_sprite(_im2, true, 48, 32);
    check(sprite_exists(_sp) && sprite_get_width(_sp) == 96 && sprite_get_xoffset(_sp) == 48, "sd_image_to_sprite");
    work = surface_create(96, 64);
    surface_set_target(work); draw_clear_alpha(c_lime, 1); draw_sprite(_sp, 0, 48, 32); surface_reset_target();
    check(surface_getpixel(work, 2, 2) == c_lime && abs(colour_get_red(surface_getpixel(work, 48, 32)) - 224) < 2, "its background is clear, its middle is not");
    surface_free(work); sprite_delete(_sp); sd_image_free(_im2); sd_image_free(_im3);
    check(sd_get_image_count() == 0, "all images freed");
    return true;
});
add("a file that is no model", 300, function(_s)
{
    if (_s.step == 0)
    {
        var _b = buffer_create(5000, buffer_fixed, 1);
        for (var _i = 0; _i < 5000; _i++) buffer_write(_b, buffer_u8, (_i * 7) & 255);
        buffer_save(_b, "gmsd_autotest_bad.gguf");
        buffer_delete(_b);
        _s.handle = sd_model_load("gmsd_autotest_bad.gguf", undefined, method(_s, function(_e) { r = _e; n++; }));
        check(_s.handle > 0 && sd_model_get_state(_s.handle) == SDModelState.Loading, "a relative path is found in the save folder");
        _s.step = 1;
    }
    if (_s.r == undefined) return false;
    check(!_s.r.success && _s.r.error == SDError.LoadFailed && _s.r.info == undefined && _s.r.model == _s.handle, "LoadFailed", _s.r.message);
    check(sd_model_get_state(_s.handle) == SDModelState.Failed && sd_generate(_s.handle, new SDImageOptions(), function(_x) { }) == SDError.NotReady, "no images from it", sd_last_error);
    check(sd_model_free(_s.handle) == 0 && sd_model_get_state(_s.handle) == SDModelState.None, "freed");
    file_delete("gmsd_autotest_bad.gguf");
    return true;
});
