/// The tour (autotest only): stage 1 starts when the tests are done
if (stage == 0 || !instance_exists(obj_sd_draw)) exit;
var _t = (current_time - began) / 1000;
switch (stage)
{
    case 1:
        if (obj_sd_draw.state == "missing" || obj_sd_draw.state == "unsupported") { if (_t > 1) stage = 5; }       // only a message to show
        else if (_t > 1) { with (obj_sd_draw) paint_example(); next(); }
        break;
    case 2:
        if (obj_sd_draw.state == "ready" && _t > 1) { screen_save("gmsd_autotest_drawing.png"); with (obj_sd_draw) make(true); next(); }
        else if (obj_sd_draw.state == "failed" || _t > 400) { screen_save("gmsd_autotest_drawing.png"); stage = 5; }
        break;
    case 3:
        if (obj_sd_draw.state == "ready" || _t > 600) { screen_save("gmsd_autotest_item.png"); with (obj_sd_draw) { item = 2; make(false); } next(); }
        break;
    case 4:
        if (obj_sd_draw.state == "ready" || _t > 600) next();
        break;
    case 5:
        if (_t > 0.5)
        {
            screen_save("gmsd_autotest_items.png");
            var _f = file_text_open_append("gmsd_autotest_log.txt");
            file_text_write_string(_f, "TOUR done: " + string(array_length(obj_sd_draw.items)) + " items, " + obj_sd_draw.note);
            file_text_writeln(_f);
            file_text_close(_f);
            stage = 6;
            game_end();
        }
        break;
}
