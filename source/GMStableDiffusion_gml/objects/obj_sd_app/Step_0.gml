sd_demo_fit_gui();
if (!started)
{
    started = true;
    if (environment_get_variable("GMSD_FILM") != "" || environment_get_variable("GMSD_PICK") != "") room_goto(rm_sd_promo);     // the promo pages, filmed
    else if (GMSD_AUTOTEST && environment_get_variable("GMSD_SHOW") == "") room_goto(rm_sd_tests);
}
