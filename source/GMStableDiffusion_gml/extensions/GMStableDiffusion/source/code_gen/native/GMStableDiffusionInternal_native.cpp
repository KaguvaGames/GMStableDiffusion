// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMStableDiffusionInternal_native.h"
#include "GMStableDiffusionInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMStableDiffusion_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMStableDiffusion_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT double __EXT_NATIVE__sd_is_supported()
{
    auto&& __result = sd_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__sd_get_version()
{
    static std::string __result;
    __result = sd_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__sd_last_error()
{
    static std::string __result;
    __result = sd_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__sd_get_devices(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sd_get_devices(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_get_memory(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sd_get_memory();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct SDMemory
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sd_set_log_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: level, type: Int32
    std::int32_t level = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = sd_set_log_callback(level, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_set_folders(char* save_folder, char* included_folder)
{
    auto&& __result = sd_set_folders(save_folder, included_folder);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_shutdown()
{
    auto&& __result = sd_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_model_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct SDModelOptions>
    std::optional<gm_structs::SDModelOptions> options = gm::wire::codec::readOptional<gm_structs::SDModelOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = sd_model_load(path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_model_free(double model)
{
    auto&& __result = sd_model_free(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_model_get_state(double model)
{
    auto&& __result = sd_model_get_state(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sd_model_get_info(static_cast<std::int32_t>(model));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SDModelInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sd_model_unload_weights(double model)
{
    auto&& __result = sd_model_unload_weights(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_estimate_memory(char* path, double width, double height)
{
    auto&& __result = sd_estimate_memory(path, static_cast<std::int32_t>(width), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_generate(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: struct SDImageOptions
    gm_structs::SDImageOptions options = gm::wire::codec::readValue<gm_structs::SDImageOptions>(__br);

    // field: on_done, type: Function
    gm::wire::GMFunction on_done = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_progress, type: optional<Function>
    std::optional<gm::wire::GMFunction> on_progress = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        on_progress = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = sd_generate(model, options, on_done, on_progress);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_job_cancel(double job)
{
    auto&& __result = sd_job_cancel(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_job_get_state(double job)
{
    auto&& __result = sd_job_get_state(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_job_get_progress(double job, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sd_job_get_progress(static_cast<std::int32_t>(job));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SDProgress>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sd_job_read_preview(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: job, type: Int32
    std::int32_t job = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: swap_red_blue, type: Bool
    bool swap_red_blue = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = sd_job_read_preview(job, buffer, offset, swap_red_blue);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_get_job_count()
{
    auto&& __result = sd_get_job_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: swap_red_blue, type: Bool
    bool swap_red_blue = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = sd_image_create(buffer, offset, width, height, swap_red_blue);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_free(double image)
{
    auto&& __result = sd_image_free(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_get_width(double image)
{
    auto&& __result = sd_image_get_width(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_get_height(double image)
{
    auto&& __result = sd_image_get_height(static_cast<std::int32_t>(image));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: image, type: Int32
    std::int32_t image = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: swap_red_blue, type: Bool
    bool swap_red_blue = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = sd_image_read(image, buffer, offset, swap_red_blue);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_resize(double image, double width, double height)
{
    auto&& __result = sd_image_resize(static_cast<std::int32_t>(image), static_cast<std::int32_t>(width), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_remove_background(double image, double tolerance)
{
    auto&& __result = sd_image_remove_background(static_cast<std::int32_t>(image), static_cast<double>(tolerance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_save(double image, char* path)
{
    auto&& __result = sd_image_save(static_cast<std::int32_t>(image), path);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__sd_image_get_stats(double image, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = sd_image_get_stats(static_cast<std::int32_t>(image));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct SDImageStats>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__sd_get_image_count()
{
    auto&& __result = sd_get_image_count();
    return static_cast<double>(__result);
}

