// GMStableDiffusion_Tools: sprites and surfaces on top of the GMStableDiffusion functions.
//
//   sprite = sd_image_to_sprite(_result.images[0], true);        // true: the plain background becomes transparent
//   image  = sd_image_from_surface(my_drawing);                  // for init_image, mask_image and control_image
//   sd_result_free(_result);                                     // when the images are not needed any more

/// @ignore
function __sd_tools()
{
    static _state = { swap_set: undefined, swap_get: undefined };   // red and blue change places in buffer_set_surface / buffer_get_surface
    return _state;
}

/// @desc Surfaces hold red, green, blue, alpha in memory on some platforms and blue first on others: finds out once
/// @ignore
function __sd_tools_calibrate()
{
    var _s = __sd_tools();
    if (_s.swap_set != undefined) return;
    var _surf = surface_create(4, 4), _buf = buffer_create(64, buffer_fixed, 1);
    for (var _i = 0; _i < 16; _i++) buffer_write(_buf, buffer_u32, 0xFF0000FF);   // bytes 255, 0, 0, 255
    buffer_set_surface(_buf, _surf, 0);
    _s.swap_set = colour_get_red(surface_getpixel(_surf, 1, 1)) < 128;
    surface_set_target(_surf);
    draw_clear_alpha(c_red, 1);
    surface_reset_target();
    buffer_get_surface(_buf, _surf, 0);
    _s.swap_get = buffer_peek(_buf, 0, buffer_u8) < 128;
    buffer_delete(_buf);
    surface_free(_surf);
}

/// @desc Returns the surface when it has this size, else frees it and makes one
/// @ignore
function __sd_tools_surface(_surface, _width, _height)
{
    if (surface_exists(_surface))
    {
        if (surface_get_width(_surface) == _width && surface_get_height(_surface) == _height) return _surface;
        surface_free(_surface);
    }
    return surface_create(_width, _height);
}

/// @desc Copies an image into a surface. Surfaces can be lost (a minimised window): keep the image to make it again
/// @param {Real} _image
/// @param {Id.Surface} _surface one to use again, or -1
/// @returns {Id.Surface} -1 = no such image
function sd_image_to_surface(_image, _surface = -1)
{
    var _w = sd_image_get_width(_image), _h = sd_image_get_height(_image);
    if (_w <= 0) return -1;
    __sd_tools_calibrate();
    var _bytes = _w * _h * 4, _buffer = buffer_create(_bytes, buffer_fixed, 1);
    buffer_set_used_size(_buffer, _bytes);
    sd_image_read(_image, _buffer, 0, __sd_tools().swap_set);
    _surface = __sd_tools_surface(_surface, _w, _h);
    buffer_set_surface(_buffer, _surface, 0);
    buffer_delete(_buffer);
    return _surface;
}

/// @desc Makes a sprite of an image. The sprite is yours: free it with sprite_delete. The image stays
/// @param {Real} _image
/// @param {Bool} _remove_background true: the plain background around the object becomes transparent (changes the image)
/// @param {Real} _xorigin
/// @param {Real} _yorigin
/// @param {Real} _tolerance how far from the background's colour still counts as background, 0 .. 255
/// @returns {Asset.GMSprite} -1 = no such image
function sd_image_to_sprite(_image, _remove_background = false, _xorigin = 0, _yorigin = 0, _tolerance = 40)
{
    if (_remove_background) sd_image_remove_background(_image, _tolerance);
    var _surface = sd_image_to_surface(_image);
    if (_surface == -1) return -1;
    var _sprite = sprite_create_from_surface(_surface, 0, 0, surface_get_width(_surface), surface_get_height(_surface), false, false, _xorigin, _yorigin);
    surface_free(_surface);
    return _sprite;
}

/// @desc Makes an image of a surface: a player's drawing for init_image, a black and white one for mask_image
/// @param {Id.Surface} _surface an rgba8 surface
/// @returns {Real} the image, free it with sd_image_free; or a SDError
function sd_image_from_surface(_surface)
{
    if (!surface_exists(_surface)) return SDError.InvalidArgument;
    __sd_tools_calibrate();
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface), _buffer = buffer_create(_w * _h * 4, buffer_fixed, 1);
    buffer_get_surface(_buffer, _surface, 0);
    var _image = sd_image_create(_buffer, 0, _w, _h, __sd_tools().swap_get);
    buffer_delete(_buffer);
    return _image;
}

/// @desc Makes an image of a sprite's frame, scaled to fill _width x _height when given
/// @param {Asset.GMSprite} _sprite
/// @param {Real} _subimg
/// @param {Real} _width
/// @param {Real} _height
/// @returns {Real} the image, free it with sd_image_free; or a SDError
function sd_image_from_sprite(_sprite, _subimg = 0, _width = undefined, _height = undefined)
{
    if (!sprite_exists(_sprite)) return SDError.InvalidArgument;
    _width ??= sprite_get_width(_sprite);
    _height ??= sprite_get_height(_sprite);
    var _surface = surface_create(_width, _height), _blend = gpu_get_blendenable();
    surface_set_target(_surface);
    draw_clear_alpha(c_black, 0);
    gpu_set_blendenable(false);
    var _sx = _width / sprite_get_width(_sprite), _sy = _height / sprite_get_height(_sprite);
    draw_sprite_ext(_sprite, _subimg, sprite_get_xoffset(_sprite) * _sx, sprite_get_yoffset(_sprite) * _sy, _sx, _sy, 0, c_white, 1);
    gpu_set_blendenable(_blend);
    surface_reset_target();
    var _image = sd_image_from_surface(_surface);
    surface_free(_surface);
    return _image;
}

/// @desc The preview of a job as a surface. Call it in on_progress when preview_serial changed
/// @param {Struct.SDProgress} _progress
/// @param {Id.Surface} _surface the surface of the last call, or -1. Free it with surface_free in the end
/// @returns {Id.Surface} the same surface when there is nothing new
function sd_preview_to_surface(_progress, _surface = -1)
{
    if (_progress.preview_serial <= 0) return _surface;
    __sd_tools_calibrate();
    var _w = _progress.preview_width, _h = _progress.preview_height, _bytes = _w * _h * 4, _buffer = buffer_create(_bytes, buffer_fixed, 1);
    buffer_set_used_size(_buffer, _bytes);
    if (sd_job_read_preview(_progress.job, _buffer, 0, __sd_tools().swap_set) == _bytes)
    {
        _surface = __sd_tools_surface(_surface, _w, _h);
        buffer_set_surface(_buffer, _surface, 0);
    }
    buffer_delete(_buffer);
    return _surface;
}

/// @desc Frees all images of a SDResult
/// @param {Struct.SDResult} _result
function sd_result_free(_result)
{
    for (var _i = 0; _i < array_length(_result.images); _i++) sd_image_free(_result.images[_i]);
    _result.images = [];
}

// Relative names are looked for in the save folder, then among the included files
if (os_browser == browser_not_a_browser) sd_set_folders(game_save_id, working_directory);
