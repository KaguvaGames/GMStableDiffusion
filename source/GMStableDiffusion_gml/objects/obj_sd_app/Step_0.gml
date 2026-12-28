sd_demo_fit_gui();
if (!started)
{
    started = true;
    if (GMSD_AUTOTEST && environment_get_variable("GMSD_SHOW") == "") room_goto(rm_sd_tests);
}
