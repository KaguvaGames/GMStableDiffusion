if (model >= 0) sd_model_free(model);       // a running job is cancelled
forget_shots();
if (surface_exists(film_surface)) surface_free(film_surface);
if (surface_exists(canvas)) surface_free(canvas);
