if (model >= 0) sd_model_free(model);       // a running job is cancelled
if (surface_exists(canvas)) surface_free(canvas);
if (surface_exists(preview)) surface_free(preview);
for (var _i = 0; _i < array_length(items); _i++) if (sprite_exists(items[_i].sprite)) sprite_delete(items[_i].sprite);
