if (page != undefined) page.forget();
if (model15 >= 0 && model15 != model) sd_model_free(model15);
if (model >= 0) sd_model_free(model);       // a running job is cancelled
if (surface_exists(frame)) surface_free(frame);
