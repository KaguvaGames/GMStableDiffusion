// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SDError : std::int32_t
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
    };

    enum class SDModelState : std::int32_t
    {
        None = 0,
        Loading = 1,
        Ready = 2,
        Failed = 3
    };

    enum class SDJobState : std::int32_t
    {
        None = 0,
        Queued = 1,
        Running = 2
    };

    enum class SDPreview : std::int32_t
    {
        None = 0,
        Fast = 1,
        TinyDecoder = 2
    };

    enum class SDDeviceType : std::int32_t
    {
        Cpu = 0,
        Gpu = 1,
        IntegratedGpu = 2
    };

}


namespace gm_structs
{
    struct SDDevice;
    struct SDMemory;
    struct SDModelOptions;
    struct SDModelInfo;
    struct SDLora;
    struct SDProgress;
    struct SDResult;
    struct SDImageStats;
    struct SDDevicesResult;
    struct SDModelEvent;
    struct SDImageOptions;

    struct SDDevice
    {
        std::string name;
        std::string description;
        gm_enums::SDDeviceType type;
        double memory_total;
        double memory_free;
    };

    struct SDMemory
    {
        double total;
        double available;
        double game;
    };

    struct SDModelOptions
    {
        std::optional<std::string> device;
        std::optional<std::int32_t> threads;
        std::optional<double> max_vram;
        std::optional<double> max_ram;
        std::optional<bool> keep_in_ram;
        std::optional<bool> check_memory;
        std::optional<bool> warm_up;
        std::optional<bool> flash_attention;
        std::optional<std::string> diffusion_path;
        std::optional<std::string> vae_path;
        std::optional<std::string> clip_l_path;
        std::optional<std::string> clip_g_path;
        std::optional<std::string> t5xxl_path;
        std::optional<std::string> llm_path;
        std::optional<std::string> tiny_decoder_path;
        std::optional<bool> tiny_decoder_preview_only;
        std::optional<std::string> controlnet_path;
    };

    struct SDModelInfo
    {
        std::string path;
        std::string family;
        std::string device;
        std::string device_description;
        std::int32_t threads;
        double file_size;
        double load_seconds;
        bool has_tiny_decoder;
        bool has_controlnet;
    };

    struct SDLora
    {
        std::string path;
        double strength;
    };

    struct SDProgress
    {
        std::int32_t job;
        std::string stage;
        std::int32_t step;
        std::int32_t steps;
        std::int32_t image_index;
        std::int32_t image_count;
        double progress;
        double seconds;
        double step_seconds;
        std::int32_t preview_serial;
        std::int32_t preview_width;
        std::int32_t preview_height;
    };

    struct SDResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::int32_t job;
        std::vector<std::int32_t> images;
        std::int64_t seed;
        std::int32_t width;
        std::int32_t height;
        double seconds;
        double sampling_seconds;
    };

    struct SDImageStats
    {
        double mean_r;
        double mean_g;
        double mean_b;
        double mean_a;
        double deviation;
        double detail;
        std::int64_t checksum;
    };

    struct SDDevicesResult
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::vector<gm_structs::SDDevice> devices;
    };

    struct SDModelEvent
    {
        bool success;
        std::int32_t error;
        std::string message;
        std::int32_t model;
        std::optional<gm_structs::SDModelInfo> info;
    };

    struct SDImageOptions
    {
        std::optional<std::string> prompt;
        std::optional<std::string> negative_prompt;
        std::optional<std::int32_t> width;
        std::optional<std::int32_t> height;
        std::optional<std::int32_t> steps;
        std::optional<double> cfg_scale;
        std::optional<double> distilled_guidance;
        std::optional<std::string> sampler;
        std::optional<std::string> scheduler;
        std::optional<std::int64_t> seed;
        std::optional<std::int32_t> count;
        std::optional<std::int32_t> clip_skip;
        std::optional<std::int32_t> init_image;
        std::optional<double> strength;
        std::optional<std::int32_t> mask_image;
        std::optional<std::int32_t> control_image;
        std::optional<double> control_strength;
        std::optional<std::vector<gm_structs::SDLora>> loras;
        std::optional<bool> tile_x;
        std::optional<bool> tile_y;
        std::optional<bool> tiled_decoding;
        std::optional<gm_enums::SDPreview> preview;
        std::optional<std::int32_t> preview_interval;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SDDevice>(gm::byteio::IByteWriter& _buf, const gm_structs::SDDevice& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.description);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.memory_total);
        gm::wire::codec::writeValue(_buf, obj.memory_free);
    }

    template<>
    inline gm_structs::SDDevice readValue<gm_structs::SDDevice>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDDevice obj;
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.description = gm::wire::codec::readValue<std::string>(_buf);
        obj.type = gm::wire::codec::readValue<gm_enums::SDDeviceType>(_buf);
        obj.memory_total = gm::wire::codec::readValue<double>(_buf);
        obj.memory_free = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDMemory>(gm::byteio::IByteWriter& _buf, const gm_structs::SDMemory& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.total);
        gm::wire::codec::writeValue(_buf, obj.available);
        gm::wire::codec::writeValue(_buf, obj.game);
    }

    template<>
    inline gm_structs::SDMemory readValue<gm_structs::SDMemory>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDMemory obj;
        obj.total = gm::wire::codec::readValue<double>(_buf);
        obj.available = gm::wire::codec::readValue<double>(_buf);
        obj.game = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDModelOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::SDModelOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.max_vram);
        gm::wire::codec::writeValue(_buf, obj.max_ram);
        gm::wire::codec::writeValue(_buf, obj.keep_in_ram);
        gm::wire::codec::writeValue(_buf, obj.check_memory);
        gm::wire::codec::writeValue(_buf, obj.warm_up);
        gm::wire::codec::writeValue(_buf, obj.flash_attention);
        gm::wire::codec::writeValue(_buf, obj.diffusion_path);
        gm::wire::codec::writeValue(_buf, obj.vae_path);
        gm::wire::codec::writeValue(_buf, obj.clip_l_path);
        gm::wire::codec::writeValue(_buf, obj.clip_g_path);
        gm::wire::codec::writeValue(_buf, obj.t5xxl_path);
        gm::wire::codec::writeValue(_buf, obj.llm_path);
        gm::wire::codec::writeValue(_buf, obj.tiny_decoder_path);
        gm::wire::codec::writeValue(_buf, obj.tiny_decoder_preview_only);
        gm::wire::codec::writeValue(_buf, obj.controlnet_path);
    }

    template<>
    inline gm_structs::SDModelOptions readValue<gm_structs::SDModelOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDModelOptions obj;
        obj.device = gm::wire::codec::readOptional<std::string>(_buf);
        obj.threads = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.max_vram = gm::wire::codec::readOptional<double>(_buf);
        obj.max_ram = gm::wire::codec::readOptional<double>(_buf);
        obj.keep_in_ram = gm::wire::codec::readOptional<bool>(_buf);
        obj.check_memory = gm::wire::codec::readOptional<bool>(_buf);
        obj.warm_up = gm::wire::codec::readOptional<bool>(_buf);
        obj.flash_attention = gm::wire::codec::readOptional<bool>(_buf);
        obj.diffusion_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.vae_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.clip_l_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.clip_g_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.t5xxl_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.llm_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.tiny_decoder_path = gm::wire::codec::readOptional<std::string>(_buf);
        obj.tiny_decoder_preview_only = gm::wire::codec::readOptional<bool>(_buf);
        obj.controlnet_path = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDModelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::SDModelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.family);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.device_description);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.file_size);
        gm::wire::codec::writeValue(_buf, obj.load_seconds);
        gm::wire::codec::writeValue(_buf, obj.has_tiny_decoder);
        gm::wire::codec::writeValue(_buf, obj.has_controlnet);
    }

    template<>
    inline gm_structs::SDModelInfo readValue<gm_structs::SDModelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDModelInfo obj;
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.family = gm::wire::codec::readValue<std::string>(_buf);
        obj.device = gm::wire::codec::readValue<std::string>(_buf);
        obj.device_description = gm::wire::codec::readValue<std::string>(_buf);
        obj.threads = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.file_size = gm::wire::codec::readValue<double>(_buf);
        obj.load_seconds = gm::wire::codec::readValue<double>(_buf);
        obj.has_tiny_decoder = gm::wire::codec::readValue<bool>(_buf);
        obj.has_controlnet = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDLora>(gm::byteio::IByteWriter& _buf, const gm_structs::SDLora& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.path);
        gm::wire::codec::writeValue(_buf, obj.strength);
    }

    template<>
    inline gm_structs::SDLora readValue<gm_structs::SDLora>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDLora obj;
        obj.path = gm::wire::codec::readValue<std::string>(_buf);
        obj.strength = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDProgress>(gm::byteio::IByteWriter& _buf, const gm_structs::SDProgress& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.stage);
        gm::wire::codec::writeValue(_buf, obj.step);
        gm::wire::codec::writeValue(_buf, obj.steps);
        gm::wire::codec::writeValue(_buf, obj.image_index);
        gm::wire::codec::writeValue(_buf, obj.image_count);
        gm::wire::codec::writeValue(_buf, obj.progress);
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.step_seconds);
        gm::wire::codec::writeValue(_buf, obj.preview_serial);
        gm::wire::codec::writeValue(_buf, obj.preview_width);
        gm::wire::codec::writeValue(_buf, obj.preview_height);
    }

    template<>
    inline gm_structs::SDProgress readValue<gm_structs::SDProgress>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDProgress obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.stage = gm::wire::codec::readValue<std::string>(_buf);
        obj.step = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.steps = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.image_index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.image_count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.progress = gm::wire::codec::readValue<double>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.step_seconds = gm::wire::codec::readValue<double>(_buf);
        obj.preview_serial = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.preview_width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.preview_height = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDResult>(gm::byteio::IByteWriter& _buf, const gm_structs::SDResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.images);
        gm::wire::codec::writeValue(_buf, obj.seed);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.seconds);
        gm::wire::codec::writeValue(_buf, obj.sampling_seconds);
    }

    template<>
    inline gm_structs::SDResult readValue<gm_structs::SDResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.images = gm::wire::codec::readVector<std::int32_t>(_buf);
        obj.seed = gm::wire::codec::readValue<std::int64_t>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.seconds = gm::wire::codec::readValue<double>(_buf);
        obj.sampling_seconds = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDImageStats>(gm::byteio::IByteWriter& _buf, const gm_structs::SDImageStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.mean_r);
        gm::wire::codec::writeValue(_buf, obj.mean_g);
        gm::wire::codec::writeValue(_buf, obj.mean_b);
        gm::wire::codec::writeValue(_buf, obj.mean_a);
        gm::wire::codec::writeValue(_buf, obj.deviation);
        gm::wire::codec::writeValue(_buf, obj.detail);
        gm::wire::codec::writeValue(_buf, obj.checksum);
    }

    template<>
    inline gm_structs::SDImageStats readValue<gm_structs::SDImageStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDImageStats obj;
        obj.mean_r = gm::wire::codec::readValue<double>(_buf);
        obj.mean_g = gm::wire::codec::readValue<double>(_buf);
        obj.mean_b = gm::wire::codec::readValue<double>(_buf);
        obj.mean_a = gm::wire::codec::readValue<double>(_buf);
        obj.deviation = gm::wire::codec::readValue<double>(_buf);
        obj.detail = gm::wire::codec::readValue<double>(_buf);
        obj.checksum = gm::wire::codec::readValue<std::int64_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDDevicesResult>(gm::byteio::IByteWriter& _buf, const gm_structs::SDDevicesResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.devices);
    }

    template<>
    inline gm_structs::SDDevicesResult readValue<gm_structs::SDDevicesResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDDevicesResult obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.devices = gm::wire::codec::readVector<gm_structs::SDDevice>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDModelEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::SDModelEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.success);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
        gm::wire::codec::writeValue(_buf, obj.model);
        gm::wire::codec::writeValue(_buf, obj.info);
    }

    template<>
    inline gm_structs::SDModelEvent readValue<gm_structs::SDModelEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDModelEvent obj;
        obj.success = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        obj.model = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.info = gm::wire::codec::readOptional<gm_structs::SDModelInfo>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SDImageOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::SDImageOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.prompt);
        gm::wire::codec::writeValue(_buf, obj.negative_prompt);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.steps);
        gm::wire::codec::writeValue(_buf, obj.cfg_scale);
        gm::wire::codec::writeValue(_buf, obj.distilled_guidance);
        gm::wire::codec::writeValue(_buf, obj.sampler);
        gm::wire::codec::writeValue(_buf, obj.scheduler);
        gm::wire::codec::writeValue(_buf, obj.seed);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.clip_skip);
        gm::wire::codec::writeValue(_buf, obj.init_image);
        gm::wire::codec::writeValue(_buf, obj.strength);
        gm::wire::codec::writeValue(_buf, obj.mask_image);
        gm::wire::codec::writeValue(_buf, obj.control_image);
        gm::wire::codec::writeValue(_buf, obj.control_strength);
        gm::wire::codec::writeValue(_buf, obj.loras);
        gm::wire::codec::writeValue(_buf, obj.tile_x);
        gm::wire::codec::writeValue(_buf, obj.tile_y);
        gm::wire::codec::writeValue(_buf, obj.tiled_decoding);
        gm::wire::codec::writeValue(_buf, obj.preview);
        gm::wire::codec::writeValue(_buf, obj.preview_interval);
    }

    template<>
    inline gm_structs::SDImageOptions readValue<gm_structs::SDImageOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SDImageOptions obj;
        obj.prompt = gm::wire::codec::readOptional<std::string>(_buf);
        obj.negative_prompt = gm::wire::codec::readOptional<std::string>(_buf);
        obj.width = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.steps = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.cfg_scale = gm::wire::codec::readOptional<double>(_buf);
        obj.distilled_guidance = gm::wire::codec::readOptional<double>(_buf);
        obj.sampler = gm::wire::codec::readOptional<std::string>(_buf);
        obj.scheduler = gm::wire::codec::readOptional<std::string>(_buf);
        obj.seed = gm::wire::codec::readOptional<std::int64_t>(_buf);
        obj.count = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.clip_skip = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.init_image = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.strength = gm::wire::codec::readOptional<double>(_buf);
        obj.mask_image = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.control_image = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.control_strength = gm::wire::codec::readOptional<double>(_buf);
        obj.loras = gm::wire::codec::readOptional<std::vector<gm_structs::SDLora>>(_buf);
        obj.tile_x = gm::wire::codec::readOptional<bool>(_buf);
        obj.tile_y = gm::wire::codec::readOptional<bool>(_buf);
        obj.tiled_decoding = gm::wire::codec::readOptional<bool>(_buf);
        obj.preview = gm::wire::codec::readOptional<gm_enums::SDPreview>(_buf);
        obj.preview_interval = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SDDevice>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDMemory>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDModelOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDModelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDLora>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDProgress>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDImageStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDDevicesResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDModelEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::SDImageOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

bool sd_is_supported();
std::string sd_get_version();
std::string sd_last_error();
std::int32_t sd_get_devices(const gm::wire::GMFunction& callback);
gm_structs::SDMemory sd_get_memory();
std::int32_t sd_set_log_callback(std::int32_t level, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t sd_set_folders(std::string_view save_folder, std::string_view included_folder);
std::int32_t sd_shutdown();
std::int32_t sd_model_load(std::string_view path, const std::optional<gm_structs::SDModelOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t sd_model_free(std::int32_t model);
std::int32_t sd_model_get_state(std::int32_t model);
std::optional<gm_structs::SDModelInfo> sd_model_get_info(std::int32_t model);
std::int32_t sd_model_unload_weights(std::int32_t model);
double sd_estimate_memory(std::string_view path, std::int32_t width, std::int32_t height);
std::int32_t sd_generate(std::int32_t model, const gm_structs::SDImageOptions& options, const gm::wire::GMFunction& on_done, const std::optional<gm::wire::GMFunction>& on_progress);
std::int32_t sd_job_cancel(std::int32_t job);
std::int32_t sd_job_get_state(std::int32_t job);
std::optional<gm_structs::SDProgress> sd_job_get_progress(std::int32_t job);
std::int32_t sd_job_read_preview(std::int32_t job, gm::wire::GMBuffer buffer, std::int32_t offset, bool swap_red_blue);
std::int32_t sd_get_job_count();
std::int32_t sd_image_create(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height, bool swap_red_blue);
std::int32_t sd_image_free(std::int32_t image);
std::int32_t sd_image_get_width(std::int32_t image);
std::int32_t sd_image_get_height(std::int32_t image);
std::int32_t sd_image_read(std::int32_t image, gm::wire::GMBuffer buffer, std::int32_t offset, bool swap_red_blue);
std::int32_t sd_image_resize(std::int32_t image, std::int32_t width, std::int32_t height);
std::int32_t sd_image_remove_background(std::int32_t image, double tolerance);
std::int32_t sd_image_save(std::int32_t image, std::string_view path);
std::optional<gm_structs::SDImageStats> sd_image_get_stats(std::int32_t image);
std::int32_t sd_get_image_count();
