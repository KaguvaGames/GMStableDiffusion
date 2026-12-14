/// The demo's persistent controller (first instance of the first room)
global.sd_crash = "";
exception_unhandled_handler(function(_e)
{
    show_debug_message("GMStableDiffusion demo: " + _e.longMessage);
    if (!GMSD_AUTOTEST) return 0;
    var _f = file_text_open_append("gmsd_autotest_log.txt");
    file_text_write_string(_f, "CRASH " + _e.longMessage);
    file_text_close(_f);
    return 1;
});
randomise();
game_set_speed(60, gamespeed_fps);
started = false;
depth = -10000;
stage = 0;                      // the tour after the autotest: draws an item, makes it, saves screenshots
began = current_time;
next = function() { stage++; began = current_time; };
sd_demo_fit_gui();
