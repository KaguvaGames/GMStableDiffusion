// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SDError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    NotFound = -3,
    LoadFailed = -4,
    OutOfMemory = -5,
    GenerationFailed = -6,
    Cancelled = -7,
    NotReady = -8,
    BufferTooSmall = -9,
    UnsupportedModel = -10,
    UnsupportedCpu = -11,
    Unsupported = -12,
    DeviceNotFound = -13
}

enum SDModelState
{
    None = 0,
    Loading = 1,
    Ready = 2,
    Failed = 3
}

enum SDJobState
{
    None = 0,
    Queued = 1,
    Running = 2
}

enum SDPreview
{
    None = 0,
    Fast = 1,
    TinyDecoder = 2
}

enum SDDeviceType
{
    Cpu = 0,
    Gpu = 1,
    IntegratedGpu = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SDDevice}
 */
function SDDevice() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4023204500;

    self.name = undefined;
    self.description = undefined;
    self.type = undefined;
    self.memory_total = undefined;
    self.memory_free = undefined;

}

/**
 * @returns {Struct.SDMemory}
 */
function SDMemory() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 770078205;

    self.total = undefined;
    self.available = undefined;
    self.game = undefined;

}

/**
 * @returns {Struct.SDModelOptions}
 */
function SDModelOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1456473643;

    self.device = undefined;
    self.threads = undefined;
    self.max_vram = undefined;
    self.max_ram = undefined;
    self.keep_in_ram = undefined;
    self.check_memory = undefined;
    self.warm_up = undefined;
    self.flash_attention = undefined;
    self.diffusion_path = undefined;
    self.vae_path = undefined;
    self.clip_l_path = undefined;
    self.clip_g_path = undefined;
    self.t5xxl_path = undefined;
    self.llm_path = undefined;
    self.tiny_decoder_path = undefined;
    self.tiny_decoder_preview_only = undefined;
    self.controlnet_path = undefined;

}

/**
 * @returns {Struct.SDModelInfo}
 */
function SDModelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1126969659;

    self.path = undefined;
    self.family = undefined;
    self.device = undefined;
    self.device_description = undefined;
    self.threads = undefined;
    self.file_size = undefined;
    self.load_seconds = undefined;
    self.has_tiny_decoder = undefined;
    self.has_controlnet = undefined;

}

/**
 * @returns {Struct.SDLora}
 */
function SDLora() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 541880914;

    self.path = undefined;
    self.strength = undefined;

}

/**
 * @returns {Struct.SDProgress}
 */
function SDProgress() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4022864941;

    self.job = undefined;
    self.stage = undefined;
    self.step = undefined;
    self.steps = undefined;
    self.image_index = undefined;
    self.image_count = undefined;
    self.progress = undefined;
    self.seconds = undefined;
    self.step_seconds = undefined;
    self.preview_serial = undefined;
    self.preview_width = undefined;
    self.preview_height = undefined;

}

/**
 * @returns {Struct.SDResult}
 */
function SDResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2002000235;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.job = undefined;
    self.images = undefined;
    self.seed = undefined;
    self.width = undefined;
    self.height = undefined;
    self.seconds = undefined;
    self.sampling_seconds = undefined;

}

/**
 * @returns {Struct.SDImageStats}
 */
function SDImageStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1100947418;

    self.mean_r = undefined;
    self.mean_g = undefined;
    self.mean_b = undefined;
    self.mean_a = undefined;
    self.deviation = undefined;
    self.detail = undefined;
    self.checksum = undefined;

}

/**
 * @returns {Struct.SDDevicesResult}
 */
function SDDevicesResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1391965156;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.devices = undefined;

}

/**
 * @returns {Struct.SDModelEvent}
 */
function SDModelEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3721269005;

    self.success = undefined;
    self.error = undefined;
    self.message = undefined;
    self.model = undefined;
    self.info = undefined;

}

/**
 * @returns {Struct.SDImageOptions}
 */
function SDImageOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2063928707;

    self.prompt = undefined;
    self.negative_prompt = undefined;
    self.width = undefined;
    self.height = undefined;
    self.steps = undefined;
    self.cfg_scale = undefined;
    self.distilled_guidance = undefined;
    self.sampler = undefined;
    self.scheduler = undefined;
    self.seed = undefined;
    self.count = undefined;
    self.clip_skip = undefined;
    self.init_image = undefined;
    self.strength = undefined;
    self.mask_image = undefined;
    self.control_image = undefined;
    self.control_strength = undefined;
    self.loras = undefined;
    self.tile_x = undefined;
    self.tile_y = undefined;
    self.tiled_decoding = undefined;
    self.preview = undefined;
    self.preview_interval = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SDDevice_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDDevice} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDDevice_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.description));
        buffer_write(_buffer, buffer_string, self.description);

        // field: type, type: enum SDDeviceType

        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_s32, self.type);

        // field: memory_total, type: Float64
        if (!is_numeric(self.memory_total)) show_error($"{_where} :: self.memory_total expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory_total);

        // field: memory_free, type: Float64
        if (!is_numeric(self.memory_free)) show_error($"{_where} :: self.memory_free expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory_free);

    }
}

/**
 * @func __SDDevice_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDDevice}
 * @ignore
 */
function __SDDevice_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDDevice();
    with (_inst)
    {
        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: type, type: enum SDDeviceType
        self.type = buffer_read(_buffer, buffer_s32);

        // field: memory_total, type: Float64
        self.memory_total = buffer_read(_buffer, buffer_f64);

        // field: memory_free, type: Float64
        self.memory_free = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __SDMemory_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDMemory} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDMemory_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: total, type: Float64
        if (!is_numeric(self.total)) show_error($"{_where} :: self.total expected number", true);
        buffer_write(_buffer, buffer_f64, self.total);

        // field: available, type: Float64
        if (!is_numeric(self.available)) show_error($"{_where} :: self.available expected number", true);
        buffer_write(_buffer, buffer_f64, self.available);

        // field: game, type: Float64
        if (!is_numeric(self.game)) show_error($"{_where} :: self.game expected number", true);
        buffer_write(_buffer, buffer_f64, self.game);

    }
}

/**
 * @func __SDMemory_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDMemory}
 * @ignore
 */
function __SDMemory_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDMemory();
    with (_inst)
    {
        // field: total, type: Float64
        self.total = buffer_read(_buffer, buffer_f64);

        // field: available, type: Float64
        self.available = buffer_read(_buffer, buffer_f64);

        // field: game, type: Float64
        self.game = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __SDModelOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDModelOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDModelOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: device, type: optional<String>
        if (is_undefined(self.device))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.device)) show_error($"{_where} :: self.device expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.device));
            buffer_write(_buffer, buffer_string, self.device);
        }

        // field: threads, type: optional<Int32>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_s32, self.threads);
        }

        // field: max_vram, type: optional<Float64>
        if (is_undefined(self.max_vram))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_vram)) show_error($"{_where} :: self.max_vram expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_vram);
        }

        // field: max_ram, type: optional<Float64>
        if (is_undefined(self.max_ram))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_ram)) show_error($"{_where} :: self.max_ram expected number", true);
            buffer_write(_buffer, buffer_f64, self.max_ram);
        }

        // field: keep_in_ram, type: optional<Bool>
        if (is_undefined(self.keep_in_ram))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.keep_in_ram)) show_error($"{_where} :: self.keep_in_ram expected bool", true);
            buffer_write(_buffer, buffer_bool, self.keep_in_ram);
        }

        // field: check_memory, type: optional<Bool>
        if (is_undefined(self.check_memory))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.check_memory)) show_error($"{_where} :: self.check_memory expected bool", true);
            buffer_write(_buffer, buffer_bool, self.check_memory);
        }

        // field: warm_up, type: optional<Bool>
        if (is_undefined(self.warm_up))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.warm_up)) show_error($"{_where} :: self.warm_up expected bool", true);
            buffer_write(_buffer, buffer_bool, self.warm_up);
        }

        // field: flash_attention, type: optional<Bool>
        if (is_undefined(self.flash_attention))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.flash_attention)) show_error($"{_where} :: self.flash_attention expected bool", true);
            buffer_write(_buffer, buffer_bool, self.flash_attention);
        }

        // field: diffusion_path, type: optional<String>
        if (is_undefined(self.diffusion_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.diffusion_path)) show_error($"{_where} :: self.diffusion_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.diffusion_path));
            buffer_write(_buffer, buffer_string, self.diffusion_path);
        }

        // field: vae_path, type: optional<String>
        if (is_undefined(self.vae_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.vae_path)) show_error($"{_where} :: self.vae_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.vae_path));
            buffer_write(_buffer, buffer_string, self.vae_path);
        }

        // field: clip_l_path, type: optional<String>
        if (is_undefined(self.clip_l_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.clip_l_path)) show_error($"{_where} :: self.clip_l_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.clip_l_path));
            buffer_write(_buffer, buffer_string, self.clip_l_path);
        }

        // field: clip_g_path, type: optional<String>
        if (is_undefined(self.clip_g_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.clip_g_path)) show_error($"{_where} :: self.clip_g_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.clip_g_path));
            buffer_write(_buffer, buffer_string, self.clip_g_path);
        }

        // field: t5xxl_path, type: optional<String>
        if (is_undefined(self.t5xxl_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.t5xxl_path)) show_error($"{_where} :: self.t5xxl_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.t5xxl_path));
            buffer_write(_buffer, buffer_string, self.t5xxl_path);
        }

        // field: llm_path, type: optional<String>
        if (is_undefined(self.llm_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.llm_path)) show_error($"{_where} :: self.llm_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.llm_path));
            buffer_write(_buffer, buffer_string, self.llm_path);
        }

        // field: tiny_decoder_path, type: optional<String>
        if (is_undefined(self.tiny_decoder_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.tiny_decoder_path)) show_error($"{_where} :: self.tiny_decoder_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.tiny_decoder_path));
            buffer_write(_buffer, buffer_string, self.tiny_decoder_path);
        }

        // field: tiny_decoder_preview_only, type: optional<Bool>
        if (is_undefined(self.tiny_decoder_preview_only))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.tiny_decoder_preview_only)) show_error($"{_where} :: self.tiny_decoder_preview_only expected bool", true);
            buffer_write(_buffer, buffer_bool, self.tiny_decoder_preview_only);
        }

        // field: controlnet_path, type: optional<String>
        if (is_undefined(self.controlnet_path))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.controlnet_path)) show_error($"{_where} :: self.controlnet_path expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.controlnet_path));
            buffer_write(_buffer, buffer_string, self.controlnet_path);
        }

    }
}

/**
 * @func __SDModelOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDModelOptions}
 * @ignore
 */
function __SDModelOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDModelOptions();
    with (_inst)
    {
        // field: device, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.device = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.device = undefined;
        }

        // field: threads, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.threads = undefined;
        }

        // field: max_vram, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_vram = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_vram = undefined;
        }

        // field: max_ram, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_ram = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.max_ram = undefined;
        }

        // field: keep_in_ram, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.keep_in_ram = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.keep_in_ram = undefined;
        }

        // field: check_memory, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.check_memory = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.check_memory = undefined;
        }

        // field: warm_up, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.warm_up = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.warm_up = undefined;
        }

        // field: flash_attention, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.flash_attention = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.flash_attention = undefined;
        }

        // field: diffusion_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.diffusion_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.diffusion_path = undefined;
        }

        // field: vae_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.vae_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.vae_path = undefined;
        }

        // field: clip_l_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.clip_l_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.clip_l_path = undefined;
        }

        // field: clip_g_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.clip_g_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.clip_g_path = undefined;
        }

        // field: t5xxl_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.t5xxl_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.t5xxl_path = undefined;
        }

        // field: llm_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.llm_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.llm_path = undefined;
        }

        // field: tiny_decoder_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.tiny_decoder_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.tiny_decoder_path = undefined;
        }

        // field: tiny_decoder_preview_only, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tiny_decoder_preview_only = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.tiny_decoder_preview_only = undefined;
        }

        // field: controlnet_path, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.controlnet_path = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.controlnet_path = undefined;
        }

    }

    return _inst;
}

/**
 * @func __SDModelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDModelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDModelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: family, type: String
        if (!is_string(self.family)) show_error($"{_where} :: self.family expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.family));
        buffer_write(_buffer, buffer_string, self.family);

        // field: device, type: String
        if (!is_string(self.device)) show_error($"{_where} :: self.device expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.device));
        buffer_write(_buffer, buffer_string, self.device);

        // field: device_description, type: String
        if (!is_string(self.device_description)) show_error($"{_where} :: self.device_description expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.device_description));
        buffer_write(_buffer, buffer_string, self.device_description);

        // field: threads, type: Int32
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_s32, self.threads);

        // field: file_size, type: Float64
        if (!is_numeric(self.file_size)) show_error($"{_where} :: self.file_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.file_size);

        // field: load_seconds, type: Float64
        if (!is_numeric(self.load_seconds)) show_error($"{_where} :: self.load_seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.load_seconds);

        // field: has_tiny_decoder, type: Bool
        if (!is_bool(self.has_tiny_decoder)) show_error($"{_where} :: self.has_tiny_decoder expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_tiny_decoder);

        // field: has_controlnet, type: Bool
        if (!is_bool(self.has_controlnet)) show_error($"{_where} :: self.has_controlnet expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_controlnet);

    }
}

/**
 * @func __SDModelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDModelInfo}
 * @ignore
 */
function __SDModelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDModelInfo();
    with (_inst)
    {
        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: family, type: String
        buffer_read(_buffer, buffer_u32);
        self.family = buffer_read(_buffer, buffer_string);

        // field: device, type: String
        buffer_read(_buffer, buffer_u32);
        self.device = buffer_read(_buffer, buffer_string);

        // field: device_description, type: String
        buffer_read(_buffer, buffer_u32);
        self.device_description = buffer_read(_buffer, buffer_string);

        // field: threads, type: Int32
        self.threads = buffer_read(_buffer, buffer_s32);

        // field: file_size, type: Float64
        self.file_size = buffer_read(_buffer, buffer_f64);

        // field: load_seconds, type: Float64
        self.load_seconds = buffer_read(_buffer, buffer_f64);

        // field: has_tiny_decoder, type: Bool
        self.has_tiny_decoder = bool(buffer_read(_buffer, buffer_bool));

        // field: has_controlnet, type: Bool
        self.has_controlnet = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __SDLora_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDLora} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDLora_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: path, type: String
        if (!is_string(self.path)) show_error($"{_where} :: self.path expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.path));
        buffer_write(_buffer, buffer_string, self.path);

        // field: strength, type: Float64
        if (!is_numeric(self.strength)) show_error($"{_where} :: self.strength expected number", true);
        buffer_write(_buffer, buffer_f64, self.strength);

    }
}

/**
 * @func __SDLora_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDLora}
 * @ignore
 */
function __SDLora_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDLora();
    with (_inst)
    {
        // field: path, type: String
        buffer_read(_buffer, buffer_u32);
        self.path = buffer_read(_buffer, buffer_string);

        // field: strength, type: Float64
        self.strength = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __SDProgress_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDProgress} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDProgress_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: stage, type: String
        if (!is_string(self.stage)) show_error($"{_where} :: self.stage expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.stage));
        buffer_write(_buffer, buffer_string, self.stage);

        // field: step, type: Int32
        if (!is_numeric(self.step)) show_error($"{_where} :: self.step expected number", true);
        buffer_write(_buffer, buffer_s32, self.step);

        // field: steps, type: Int32
        if (!is_numeric(self.steps)) show_error($"{_where} :: self.steps expected number", true);
        buffer_write(_buffer, buffer_s32, self.steps);

        // field: image_index, type: Int32
        if (!is_numeric(self.image_index)) show_error($"{_where} :: self.image_index expected number", true);
        buffer_write(_buffer, buffer_s32, self.image_index);

        // field: image_count, type: Int32
        if (!is_numeric(self.image_count)) show_error($"{_where} :: self.image_count expected number", true);
        buffer_write(_buffer, buffer_s32, self.image_count);

        // field: progress, type: Float64
        if (!is_numeric(self.progress)) show_error($"{_where} :: self.progress expected number", true);
        buffer_write(_buffer, buffer_f64, self.progress);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: step_seconds, type: Float64
        if (!is_numeric(self.step_seconds)) show_error($"{_where} :: self.step_seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.step_seconds);

        // field: preview_serial, type: Int32
        if (!is_numeric(self.preview_serial)) show_error($"{_where} :: self.preview_serial expected number", true);
        buffer_write(_buffer, buffer_s32, self.preview_serial);

        // field: preview_width, type: Int32
        if (!is_numeric(self.preview_width)) show_error($"{_where} :: self.preview_width expected number", true);
        buffer_write(_buffer, buffer_s32, self.preview_width);

        // field: preview_height, type: Int32
        if (!is_numeric(self.preview_height)) show_error($"{_where} :: self.preview_height expected number", true);
        buffer_write(_buffer, buffer_s32, self.preview_height);

    }
}

/**
 * @func __SDProgress_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDProgress}
 * @ignore
 */
function __SDProgress_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDProgress();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: stage, type: String
        buffer_read(_buffer, buffer_u32);
        self.stage = buffer_read(_buffer, buffer_string);

        // field: step, type: Int32
        self.step = buffer_read(_buffer, buffer_s32);

        // field: steps, type: Int32
        self.steps = buffer_read(_buffer, buffer_s32);

        // field: image_index, type: Int32
        self.image_index = buffer_read(_buffer, buffer_s32);

        // field: image_count, type: Int32
        self.image_count = buffer_read(_buffer, buffer_s32);

        // field: progress, type: Float64
        self.progress = buffer_read(_buffer, buffer_f64);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: step_seconds, type: Float64
        self.step_seconds = buffer_read(_buffer, buffer_f64);

        // field: preview_serial, type: Int32
        self.preview_serial = buffer_read(_buffer, buffer_s32);

        // field: preview_width, type: Int32
        self.preview_width = buffer_read(_buffer, buffer_s32);

        // field: preview_height, type: Int32
        self.preview_height = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __SDResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: images, type: Int32[]
        if (!is_array(self.images)) show_error($"{_where} :: self.images expected array", true);
        var __length__ = array_length(self.images);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.images[_i])) show_error($"{_where} :: self.images[_i] expected number", true);
            buffer_write(_buffer, buffer_s32, self.images[_i]);
        }

        // field: seed, type: Int64
        if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
        buffer_write(_buffer, buffer_u64, self.seed);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: seconds, type: Float64
        if (!is_numeric(self.seconds)) show_error($"{_where} :: self.seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.seconds);

        // field: sampling_seconds, type: Float64
        if (!is_numeric(self.sampling_seconds)) show_error($"{_where} :: self.sampling_seconds expected number", true);
        buffer_write(_buffer, buffer_f64, self.sampling_seconds);

    }
}

/**
 * @func __SDResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDResult}
 * @ignore
 */
function __SDResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: images, type: Int32[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.images = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.images[_i] = buffer_read(_buffer, buffer_s32);
        }

        // field: seed, type: Int64
        self.seed = buffer_read(_buffer, buffer_u64);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: seconds, type: Float64
        self.seconds = buffer_read(_buffer, buffer_f64);

        // field: sampling_seconds, type: Float64
        self.sampling_seconds = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __SDImageStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDImageStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDImageStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: mean_r, type: Float64
        if (!is_numeric(self.mean_r)) show_error($"{_where} :: self.mean_r expected number", true);
        buffer_write(_buffer, buffer_f64, self.mean_r);

        // field: mean_g, type: Float64
        if (!is_numeric(self.mean_g)) show_error($"{_where} :: self.mean_g expected number", true);
        buffer_write(_buffer, buffer_f64, self.mean_g);

        // field: mean_b, type: Float64
        if (!is_numeric(self.mean_b)) show_error($"{_where} :: self.mean_b expected number", true);
        buffer_write(_buffer, buffer_f64, self.mean_b);

        // field: mean_a, type: Float64
        if (!is_numeric(self.mean_a)) show_error($"{_where} :: self.mean_a expected number", true);
        buffer_write(_buffer, buffer_f64, self.mean_a);

        // field: deviation, type: Float64
        if (!is_numeric(self.deviation)) show_error($"{_where} :: self.deviation expected number", true);
        buffer_write(_buffer, buffer_f64, self.deviation);

        // field: detail, type: Float64
        if (!is_numeric(self.detail)) show_error($"{_where} :: self.detail expected number", true);
        buffer_write(_buffer, buffer_f64, self.detail);

        // field: checksum, type: Int64
        if (!is_numeric(self.checksum)) show_error($"{_where} :: self.checksum expected number", true);
        buffer_write(_buffer, buffer_u64, self.checksum);

    }
}

/**
 * @func __SDImageStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDImageStats}
 * @ignore
 */
function __SDImageStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDImageStats();
    with (_inst)
    {
        // field: mean_r, type: Float64
        self.mean_r = buffer_read(_buffer, buffer_f64);

        // field: mean_g, type: Float64
        self.mean_g = buffer_read(_buffer, buffer_f64);

        // field: mean_b, type: Float64
        self.mean_b = buffer_read(_buffer, buffer_f64);

        // field: mean_a, type: Float64
        self.mean_a = buffer_read(_buffer, buffer_f64);

        // field: deviation, type: Float64
        self.deviation = buffer_read(_buffer, buffer_f64);

        // field: detail, type: Float64
        self.detail = buffer_read(_buffer, buffer_f64);

        // field: checksum, type: Int64
        self.checksum = buffer_read(_buffer, buffer_u64);

    }

    return _inst;
}

/**
 * @func __SDDevicesResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDDevicesResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDDevicesResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: devices, type: struct SDDevice[]
        if (!is_array(self.devices)) show_error($"{_where} :: self.devices expected array", true);
        var __length__ = array_length(self.devices);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.devices[_i].__uid != 4023204500) show_error($"{_where} :: self.devices[_i] expected SDDevice", true);
            __SDDevice_encode(self.devices[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __SDDevicesResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDDevicesResult}
 * @ignore
 */
function __SDDevicesResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDDevicesResult();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: devices, type: struct SDDevice[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.devices = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.devices[_i] = __SDDevice_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __SDModelEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDModelEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDModelEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: success, type: Bool
        if (!is_bool(self.success)) show_error($"{_where} :: self.success expected bool", true);
        buffer_write(_buffer, buffer_bool, self.success);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

        // field: model, type: Int32
        if (!is_numeric(self.model)) show_error($"{_where} :: self.model expected number", true);
        buffer_write(_buffer, buffer_s32, self.model);

        // field: info, type: optional<struct SDModelInfo>
        if (is_undefined(self.info))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (self.info.__uid != 1126969659) show_error($"{_where} :: self.info expected SDModelInfo", true);
            __SDModelInfo_encode(self.info, _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __SDModelEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDModelEvent}
 * @ignore
 */
function __SDModelEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDModelEvent();
    with (_inst)
    {
        // field: success, type: Bool
        self.success = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

        // field: model, type: Int32
        self.model = buffer_read(_buffer, buffer_s32);

        // field: info, type: optional<struct SDModelInfo>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.info = __SDModelInfo_decode(_buffer, buffer_tell(_buffer));
        }
        else
        {
            self.info = undefined;
        }

    }

    return _inst;
}

/**
 * @func __SDImageOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SDImageOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SDImageOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: prompt, type: optional<String>
        if (is_undefined(self.prompt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.prompt)) show_error($"{_where} :: self.prompt expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.prompt));
            buffer_write(_buffer, buffer_string, self.prompt);
        }

        // field: negative_prompt, type: optional<String>
        if (is_undefined(self.negative_prompt))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.negative_prompt)) show_error($"{_where} :: self.negative_prompt expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.negative_prompt));
            buffer_write(_buffer, buffer_string, self.negative_prompt);
        }

        // field: width, type: optional<Int32>
        if (is_undefined(self.width))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
            buffer_write(_buffer, buffer_s32, self.width);
        }

        // field: height, type: optional<Int32>
        if (is_undefined(self.height))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
            buffer_write(_buffer, buffer_s32, self.height);
        }

        // field: steps, type: optional<Int32>
        if (is_undefined(self.steps))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.steps)) show_error($"{_where} :: self.steps expected number", true);
            buffer_write(_buffer, buffer_s32, self.steps);
        }

        // field: cfg_scale, type: optional<Float64>
        if (is_undefined(self.cfg_scale))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.cfg_scale)) show_error($"{_where} :: self.cfg_scale expected number", true);
            buffer_write(_buffer, buffer_f64, self.cfg_scale);
        }

        // field: distilled_guidance, type: optional<Float64>
        if (is_undefined(self.distilled_guidance))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.distilled_guidance)) show_error($"{_where} :: self.distilled_guidance expected number", true);
            buffer_write(_buffer, buffer_f64, self.distilled_guidance);
        }

        // field: sampler, type: optional<String>
        if (is_undefined(self.sampler))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.sampler)) show_error($"{_where} :: self.sampler expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.sampler));
            buffer_write(_buffer, buffer_string, self.sampler);
        }

        // field: scheduler, type: optional<String>
        if (is_undefined(self.scheduler))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.scheduler)) show_error($"{_where} :: self.scheduler expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.scheduler));
            buffer_write(_buffer, buffer_string, self.scheduler);
        }

        // field: seed, type: optional<Int64>
        if (is_undefined(self.seed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
            buffer_write(_buffer, buffer_u64, self.seed);
        }

        // field: count, type: optional<Int32>
        if (is_undefined(self.count))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
            buffer_write(_buffer, buffer_s32, self.count);
        }

        // field: clip_skip, type: optional<Int32>
        if (is_undefined(self.clip_skip))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.clip_skip)) show_error($"{_where} :: self.clip_skip expected number", true);
            buffer_write(_buffer, buffer_s32, self.clip_skip);
        }

        // field: init_image, type: optional<Int32>
        if (is_undefined(self.init_image))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.init_image)) show_error($"{_where} :: self.init_image expected number", true);
            buffer_write(_buffer, buffer_s32, self.init_image);
        }

        // field: strength, type: optional<Float64>
        if (is_undefined(self.strength))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.strength)) show_error($"{_where} :: self.strength expected number", true);
            buffer_write(_buffer, buffer_f64, self.strength);
        }

        // field: mask_image, type: optional<Int32>
        if (is_undefined(self.mask_image))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.mask_image)) show_error($"{_where} :: self.mask_image expected number", true);
            buffer_write(_buffer, buffer_s32, self.mask_image);
        }

        // field: control_image, type: optional<Int32>
        if (is_undefined(self.control_image))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.control_image)) show_error($"{_where} :: self.control_image expected number", true);
            buffer_write(_buffer, buffer_s32, self.control_image);
        }

        // field: control_strength, type: optional<Float64>
        if (is_undefined(self.control_strength))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.control_strength)) show_error($"{_where} :: self.control_strength expected number", true);
            buffer_write(_buffer, buffer_f64, self.control_strength);
        }

        // field: loras, type: optional<struct SDLora[]>
        if (is_undefined(self.loras))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.loras)) show_error($"{_where} :: self.loras expected array", true);
            var __length__ = array_length(self.loras);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (self.loras[_i].__uid != 541880914) show_error($"{_where} :: self.loras[_i] expected SDLora", true);
                __SDLora_encode(self.loras[_i], _buffer, buffer_tell(_buffer), _where);
            }
        }

        // field: tile_x, type: optional<Bool>
        if (is_undefined(self.tile_x))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.tile_x)) show_error($"{_where} :: self.tile_x expected bool", true);
            buffer_write(_buffer, buffer_bool, self.tile_x);
        }

        // field: tile_y, type: optional<Bool>
        if (is_undefined(self.tile_y))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.tile_y)) show_error($"{_where} :: self.tile_y expected bool", true);
            buffer_write(_buffer, buffer_bool, self.tile_y);
        }

        // field: tiled_decoding, type: optional<Bool>
        if (is_undefined(self.tiled_decoding))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.tiled_decoding)) show_error($"{_where} :: self.tiled_decoding expected bool", true);
            buffer_write(_buffer, buffer_bool, self.tiled_decoding);
        }

        // field: preview, type: optional<enum SDPreview>
        if (is_undefined(self.preview))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);

            if (!is_numeric(self.preview)) show_error($"{_where} :: self.preview expected number", true);
            buffer_write(_buffer, buffer_s32, self.preview);
        }

        // field: preview_interval, type: optional<Int32>
        if (is_undefined(self.preview_interval))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.preview_interval)) show_error($"{_where} :: self.preview_interval expected number", true);
            buffer_write(_buffer, buffer_s32, self.preview_interval);
        }

    }
}

/**
 * @func __SDImageOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SDImageOptions}
 * @ignore
 */
function __SDImageOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SDImageOptions();
    with (_inst)
    {
        // field: prompt, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.prompt = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.prompt = undefined;
        }

        // field: negative_prompt, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.negative_prompt = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.negative_prompt = undefined;
        }

        // field: width, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.width = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.width = undefined;
        }

        // field: height, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.height = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.height = undefined;
        }

        // field: steps, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.steps = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.steps = undefined;
        }

        // field: cfg_scale, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.cfg_scale = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.cfg_scale = undefined;
        }

        // field: distilled_guidance, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.distilled_guidance = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.distilled_guidance = undefined;
        }

        // field: sampler, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.sampler = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.sampler = undefined;
        }

        // field: scheduler, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.scheduler = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.scheduler = undefined;
        }

        // field: seed, type: optional<Int64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.seed = buffer_read(_buffer, buffer_u64);
        }
        else
        {
            self.seed = undefined;
        }

        // field: count, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.count = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.count = undefined;
        }

        // field: clip_skip, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.clip_skip = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.clip_skip = undefined;
        }

        // field: init_image, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.init_image = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.init_image = undefined;
        }

        // field: strength, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.strength = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.strength = undefined;
        }

        // field: mask_image, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.mask_image = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.mask_image = undefined;
        }

        // field: control_image, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.control_image = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.control_image = undefined;
        }

        // field: control_strength, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.control_strength = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.control_strength = undefined;
        }

        // field: loras, type: optional<struct SDLora[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.loras = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                self.loras[_i] = __SDLora_decode(_buffer, buffer_tell(_buffer));
            }
        }
        else
        {
            self.loras = undefined;
        }

        // field: tile_x, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tile_x = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.tile_x = undefined;
        }

        // field: tile_y, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tile_y = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.tile_y = undefined;
        }

        // field: tiled_decoding, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.tiled_decoding = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.tiled_decoding = undefined;
        }

        // field: preview, type: optional<enum SDPreview>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.preview = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.preview = undefined;
        }

        // field: preview_interval, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.preview_interval = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.preview_interval = undefined;
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function sd_is_supported (no wrapper is required)


// Skipping function sd_get_version (no wrapper is required)


// Skipping function sd_last_error (no wrapper is required)


/**
 * @param {Function} _callback
 * @returns {Real}
 */
function sd_get_devices(_callback)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __dispatcher__ = __GMStableDiffusion_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sd_get_devices(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @returns {Struct.SDMemory}
 */
function sd_get_memory()
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sd_get_memory(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __SDMemory_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _level
 * @param {Function} _callback
 * @returns {Real}
 */
function sd_set_log_callback(_level, _callback)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __dispatcher__ = __GMStableDiffusion_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _level, type: Int32
    if (!is_numeric(_level)) show_error($"{_GMFUNCTION_} :: _level expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _level);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __sd_set_log_callback(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_set_folders (no wrapper is required)


// Skipping function sd_shutdown (no wrapper is required)


/**
 * @param {String} _path
 * @param {Struct.SDModelOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function sd_model_load(_path, _options, _callback)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __dispatcher__ = __GMStableDiffusion_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_path));
    buffer_write(__args_buffer__, buffer_string, _path);

    // param: _options, type: optional<struct SDModelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1456473643) show_error($"{_GMFUNCTION_} :: _options expected SDModelOptions", true);
        __SDModelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __sd_model_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_model_free (no wrapper is required)


// Skipping function sd_model_get_state (no wrapper is required)


/**
 * @param {Real} _model
 * @returns {Struct.SDModelInfo}
 */
function sd_model_get_info(_model)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sd_model_get_info(_model, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SDModelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function sd_model_unload_weights (no wrapper is required)


// Skipping function sd_estimate_memory (no wrapper is required)


/**
 * @param {Real} _model
 * @param {Struct.SDImageOptions} _options
 * @param {Function} _on_done
 * @param {Function} _on_progress
 * @returns {Real}
 */
function sd_generate(_model, _options, _on_done, _on_progress)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __dispatcher__ = __GMStableDiffusion_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _options, type: struct SDImageOptions
    if (_options.__uid != 2063928707) show_error($"{_GMFUNCTION_} :: _options expected SDImageOptions", true);
    __SDImageOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);

    // param: _on_done, type: Function
    if (!is_callable(_on_done)) show_error($"{_GMFUNCTION_} :: _on_done expected callable type", true);
    var _on_done_handle = __ext_core_function_register(_on_done, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_done_handle);

    // param: _on_progress, type: optional<Function>
    if (is_undefined(_on_progress))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_on_progress)) show_error($"{_GMFUNCTION_} :: _on_progress expected callable type", true);
        var _on_progress_handle = __ext_core_function_register(_on_progress, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _on_progress_handle);
    }

    var __return_value__ = __sd_generate(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_job_cancel (no wrapper is required)


// Skipping function sd_job_get_state (no wrapper is required)


/**
 * @param {Real} _job
 * @returns {Struct.SDProgress}
 */
function sd_job_get_progress(_job)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sd_job_get_progress(_job, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SDProgress_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _job
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Bool} _swap_red_blue
 * @returns {Real}
 */
function sd_job_read_preview(_job, _buffer, _offset, _swap_red_blue)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _job, type: Int32
    if (!is_numeric(_job)) show_error($"{_GMFUNCTION_} :: _job expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _job);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMStableDiffusion_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _swap_red_blue, type: Bool
    if (!is_bool(_swap_red_blue)) show_error($"{_GMFUNCTION_} :: _swap_red_blue expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _swap_red_blue);

    var __return_value__ = __sd_job_read_preview(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_get_job_count (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _width
 * @param {Real} _height
 * @param {Bool} _swap_red_blue
 * @returns {Real}
 */
function sd_image_create(_buffer, _offset, _width, _height, _swap_red_blue)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMStableDiffusion_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _swap_red_blue, type: Bool
    if (!is_bool(_swap_red_blue)) show_error($"{_GMFUNCTION_} :: _swap_red_blue expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _swap_red_blue);

    var __return_value__ = __sd_image_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_image_free (no wrapper is required)


// Skipping function sd_image_get_width (no wrapper is required)


// Skipping function sd_image_get_height (no wrapper is required)


/**
 * @param {Real} _image
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Bool} _swap_red_blue
 * @returns {Real}
 */
function sd_image_read(_image, _buffer, _offset, _swap_red_blue)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return SDError.Unsupported;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _image, type: Int32
    if (!is_numeric(_image)) show_error($"{_GMFUNCTION_} :: _image expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _image);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMStableDiffusion_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _swap_red_blue, type: Bool
    if (!is_bool(_swap_red_blue)) show_error($"{_GMFUNCTION_} :: _swap_red_blue expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _swap_red_blue);

    var __return_value__ = __sd_image_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function sd_image_resize (no wrapper is required)


// Skipping function sd_image_remove_background (no wrapper is required)


// Skipping function sd_image_save (no wrapper is required)


/**
 * @param {Real} _image
 * @returns {Struct.SDImageStats}
 */
function sd_image_get_stats(_image)
{
    var __available__ = __GMStableDiffusion_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __sd_image_get_stats(_image, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __SDImageStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function sd_get_image_count (no wrapper is required)


/// @ignore
function __GMStableDiffusion_get_decoders()
{
    static __decoders__ = [
        __SDDevice_decode,
        __SDMemory_decode,
        __SDModelOptions_decode,
        __SDModelInfo_decode,
        __SDLora_decode,
        __SDProgress_decode,
        __SDResult_decode,
        __SDImageStats_decode,
        __SDDevicesResult_decode,
        __SDModelEvent_decode,
        __SDImageOptions_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMStableDiffusion_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMStableDiffusion_invocation_handler, __GMStableDiffusion_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMStableDiffusion_is_available()
{
    static __available__ = (os_browser == browser_not_a_browser && extension_exists("GMStableDiffusion"));
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SDError, SDModelState, SDJobState, SDPreview, SDDeviceType, SDDevice, SDMemory, SDModelOptions, SDModelInfo, SDLora, SDProgress, SDResult, SDImageStats, SDDevicesResult, SDModelEvent, SDImageOptions, sd_get_devices, sd_get_memory, sd_set_log_callback, sd_model_load, sd_model_get_info, sd_generate, sd_job_get_progress, sd_job_read_preview, sd_image_create, sd_image_read, sd_image_get_stats
