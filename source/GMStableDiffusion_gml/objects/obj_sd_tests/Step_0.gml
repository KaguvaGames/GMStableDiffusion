// the game's own frames, while the library works
var _now = get_timer();
if (frame_last > 0)
{
    var _ms = (_now - frame_last) / 1000;
    frames.count++;
    frames.worst = max(frames.worst, _ms);
    if (_ms > 50) frames.slow++;
}
frame_last = _now;

if (done) exit;
if (index >= array_length(tests) || !sd_is_supported())
{
    done = true;
    if (!sd_is_supported())
    {
        check(sd_model_load("x.gguf", undefined, function(_e) { }) < 0 && sd_generate(1, new SDImageOptions(), function(_r) { }) < 0, "not supported here: every call says so", sd_last_error);
        check(sd_get_job_count() <= 0 && sd_get_image_count() <= 0, "and nothing is open");
    }
    log("RESULT " + string(passed) + " passed, " + string(failed) + " failed, " + string(skipped) + " skipped in " + string((current_time - begun) / 1000) + " s");
    if (GMSD_AUTOTEST) { obj_sd_app.next(); room_goto(rm_sd_draw); }
    exit;
}
var _t = tests[index];
if (st == undefined)
{
    log("---- " + _t.name);
    st = { step: 0, r: undefined, r2: undefined, n: 0, note: "", t0: 0 };
    test_began = current_time;
}
var _over = _t.run(st);
if (!_over && current_time - test_began > _t.seconds * 1000)
{
    check(false, _t.name + ": no answer after " + string(_t.seconds) + " s", "step " + string(st.step) + " " + st.note + " " + sd_last_error());
    sd_shutdown();   // what it left running must not disturb the next tests
    model = -1;
    _over = true;
}
if (_over) { st = undefined; index++; frame_last = 0; }
