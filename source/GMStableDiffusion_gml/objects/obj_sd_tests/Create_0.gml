/// Autotest. Without a model file only the parts that need none run. Models: the folder in the environment variable
/// GMSD_MODELS, or "models" in the save folder (docs/TESTING.md).
/// Results: the screen, the debug output and gmsd_autotest_log.txt in the save folder.
#macro SD_LOG_FILE "gmsd_autotest_log.txt"
passed = 0; failed = 0; skipped = 0;
lines = [];
done = false;
index = 0;
st = undefined;
test_began = 0;
begun = current_time;
work = -1;
frames = { count: 0, worst: 0, slow: 0 };
frame_last = 0;
if (file_exists(SD_LOG_FILE)) file_delete(SD_LOG_FILE);

log = function(_s)
{
    array_push(lines, _s);
    show_debug_message("GMStableDiffusion: " + _s);
    var _f = file_text_open_append(SD_LOG_FILE);
    file_text_write_string(_f, _s);
    file_text_writeln(_f);
    file_text_close(_f);
};
/// _detail: a text, or sd_last_error itself (arguments run right to left: a call there would come before the test)
check = function(_ok, _what, _detail = "")
{
    if (is_callable(_detail)) _detail = _detail();
    if (_ok) passed++;
    else failed++;
    log((_ok ? "PASS " : "FAIL ") + _what + (is_string(_detail) && _detail == "" ? "" : "  [" + string(_detail) + "]"));
    return _ok;
};
skip = function(_what) { skipped++; log("SKIP " + _what); };
num = function(_v, _digits = 2) { return string_format(_v, 0, _digits); };

/// A check that takes time: _run(state) is called every step until it returns true
tests = [];
add = function(_name, _seconds, _run) { array_push(tests, { name: _name, seconds: _seconds, run: _run }); };

folder = sd_demo_models_folder();
found = sd_is_supported() ? sd_demo_find_models() : [];
fast = undefined; good = undefined;             // SDXS, SD 1.5 + LCM
for (var _i = 0; _i < array_length(found); _i++)
{
    if (found[_i].steps == 1) fast = found[_i];
    else good = found[_i];
}
model = -1;
devices = undefined;
device = undefined;                             // what "auto" chose
test_size = 512;
first = undefined;                              // the statistics of the reference image
events = 0;
current = fast;

/// Starts a job whose result lands in _s[$ _field]
start = function(_s, _options, _field = "r", _progress = undefined)
{
    _s[$ _field] = undefined;
    return sd_generate(model, _options, method({ s: _s, f: _field }, function(_result) { s[$ f] = _result; }), _progress);
};
options = function(_prompt = "a red apple on a white table") { var _o = sd_demo_options(current, _prompt, test_size); _o.seed = 42; return _o; };

/// The mean difference of two images inside and outside a box (0 .. 1), in 0 .. 255
compare = function(_a, _b, _x1 = 0, _y1 = 0, _x2 = 1, _y2 = 1)
{
    var _w = 64, _h = 64, _bufs = [], _ids = [_a, _b];
    for (var _i = 0; _i < 2; _i++)
    {
        var _small = sd_image_resize(_ids[_i], _w, _h), _buffer = buffer_create(_w * _h * 4, buffer_fixed, 1);
        sd_image_read(_small, _buffer, 0, false);
        sd_image_free(_small);
        _bufs[_i] = _buffer;
    }
    var _r = { inside: 0, outside: 0 }, _ni = 0, _no = 0;
    for (var _y = 0; _y < _h; _y++) for (var _x = 0; _x < _w; _x++)
    {
        var _d = 0, _at = (_y * _w + _x) * 4;
        for (var _c = 0; _c < 3; _c++) _d += abs(buffer_peek(_bufs[0], _at + _c, buffer_u8) - buffer_peek(_bufs[1], _at + _c, buffer_u8)) / 3;
        if (_x >= _x1 * _w && _x < _x2 * _w && _y >= _y1 * _h && _y < _y2 * _h) { _r.inside += _d; _ni++; }
        else { _r.outside += _d; _no++; }
    }
    _r.inside /= max(1, _ni); _r.outside /= max(1, _no);
    buffer_delete(_bufs[0]); buffer_delete(_bufs[1]);
    return _r;
};

/// A picture made by the game: a coloured disc on a plain background, 96 x 64
disc_image = function()
{
    var _b = buffer_create(96 * 64 * 4, buffer_fixed, 1);
    for (var _y = 0; _y < 64; _y++) for (var _x = 0; _x < 96; _x++)
        buffer_write(_b, buffer_u32, point_distance(_x, _y, 48, 32) < 20 ? 0xFF2040E0 : 0xFFF0F0F0);      // 224, 64, 32 on 240, 240, 240
    var _im = sd_image_create(_b, 0, 96, 64, false);
    buffer_delete(_b);
    return _im;
};

event_user(0);      // without a model
event_user(1);      // with the models that are there
