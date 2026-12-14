// The functions GameMaker calls (declared by extgen from spec.gmidl): argument checks, image handles and callbacks.
#include "native/GMStableDiffusionInternal_native.h"

#include "sdg_engine.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <map>
#include <mutex>
#include <random>

using namespace gmsd;

namespace {
struct Store
{
    std::mutex m;                       // results arrive from the worker thread
    int next = 1;
    std::map<int, ImagePtr> images;
};
Store& store() { static auto* s = new Store; return *s; }

int keep(ImagePtr im)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const int id = s.next++;
    s.images[id] = std::move(im);
    return id;
}

ImagePtr imageOf(int id)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.images.find(id);
    return it == s.images.end() ? nullptr : it->second;
}

int noImage(int id) { return fail(Err::InvalidHandle, "No image " + std::to_string(id)); }

std::int32_t code(Err e) { return static_cast<std::int32_t>(e); }

// The bytes of a GameMaker buffer from offset on; nullptr when the range is outside
std::uint8_t* range(gm::wire::GMBuffer& b, int offset, std::size_t size)
{
    if (!b.data() || offset < 0 || static_cast<std::uint64_t>(offset) + size > b.length()) return nullptr;
    return static_cast<std::uint8_t*>(b.data()) + offset;
}

void swapRedBlue(std::uint8_t* p, std::size_t size)
{
    for (std::size_t i = 0; i < size; i += 4) std::swap(p[i], p[i + 2]);
}

int copyOut(const Image& im, gm::wire::GMBuffer& b, int offset, bool swap)
{
    std::uint8_t* out = range(b, offset, im.rgba.size());
    if (!out) return fail(Err::BufferTooSmall, "The buffer needs " + std::to_string(im.rgba.size()) + " bytes from the offset on");
    std::memcpy(out, im.rgba.data(), im.rgba.size());
    if (swap) swapRedBlue(out, im.rgba.size());
    return static_cast<int>(im.rgba.size());
}

bool goodSize(int width, int height) { return width >= 1 && height >= 1 && width <= 16384 && height <= 16384; }

// false: the processor cannot run the library. Nothing of it may be called then
bool usable() { return cpuSupported() || (fail(Err::UnsupportedCpu, "This processor has no AVX2, FMA, F16C and BMI2 instructions"), false); }

gm_structs::SDModelInfo toGm(const ModelInfo& i)
{
    gm_structs::SDModelInfo r;
    r.path = i.path; r.family = i.family; r.device = i.device; r.device_description = i.deviceDescription; r.threads = i.threads;
    r.file_size = i.fileSize; r.load_seconds = i.loadSeconds; r.has_tiny_decoder = i.tinyDecoder; r.has_controlnet = i.controlNet;
    return r;
}

gm_structs::SDProgress toGm(const Progress& p)
{
    gm_structs::SDProgress r;
    r.job = p.job; r.stage = p.stage; r.step = p.step; r.steps = p.steps; r.image_index = p.imageIndex; r.image_count = p.imageCount;
    r.progress = p.progress; r.seconds = p.seconds; r.step_seconds = p.stepSeconds;
    r.preview_serial = p.previewSerial; r.preview_width = p.previewWidth; r.preview_height = p.previewHeight;
    return r;
}

bool isFinite(double v) { return std::isfinite(v); }
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// General
// ---------------------------------------------------------------------------------------------------------------------
bool sd_is_supported() { return cpuSupported(); }

std::string sd_get_version()
{
#if defined(_WIN32)
    const char* os = "windows";
#elif defined(__ANDROID__)
    const char* os = "android";
#elif defined(GMSD_IOS)
    const char* os = "ios";
#elif defined(__APPLE__)
    const char* os = "macos";
#else
    const char* os = "linux";
#endif
    return "GMStableDiffusion " GMSD_VERSION " (" + libraryVersion() + ", " + os + ")";
}

std::string sd_last_error() { return lastError(); }

std::int32_t sd_get_devices(const gm::wire::GMFunction& callback)
{
    if (!usable()) return code(Err::UnsupportedCpu);
    listDevices([callback](const std::vector<Device>& list) {
        gm_structs::SDDevicesResult r;
        r.success = !list.empty();
        r.error = r.success ? 0 : code(Err::DeviceNotFound);
        if (!r.success) r.message = "No device found";
        for (const Device& d : list) r.devices.push_back({ d.name, d.description, static_cast<gm_enums::SDDeviceType>(d.type), d.total, d.free });
        callback.call(r);
    });
    return 0;
}

gm_structs::SDMemory sd_get_memory()
{
    const Memory m = memory();
    gm_structs::SDMemory r;
    r.total = m.total; r.available = m.available; r.game = m.game;
    return r;
}

std::int32_t sd_set_log_callback(std::int32_t level, const std::optional<gm::wire::GMFunction>& callback)
{
    if (level > 3) return fail(Err::InvalidArgument, "level has to be 0 to 3, or negative for off");
    if (level < 0 || !callback) setLog(-1, nullptr);
    else setLog(level, [callback = *callback](int l, const std::string& text) { callback.call(static_cast<std::int32_t>(l), text); });
    return 0;
}

std::int32_t sd_set_folders(std::string_view save, std::string_view included)
{
    setFolders(save, included);
    return 0;
}

std::int32_t sd_shutdown()
{
    if (!cpuSupported()) return 0;
    shutdown();
    setLog(-1, nullptr);
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    s.images.clear();
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t sd_model_load(std::string_view path, const std::optional<gm_structs::SDModelOptions>& options, const gm::wire::GMFunction& callback)
{
    if (!usable()) return code(Err::UnsupportedCpu);
    ModelConfig c;
    std::string missing;
    const auto file = [&](std::string_view p) {
        if (p.empty()) return std::string();
        std::string r = resolveInput(p);
        if (r.empty() && missing.empty()) missing = std::string(p);
        return r;
    };
    c.path = file(path);
    if (options)
    {
        const auto& o = *options;
        const auto part = [&](const std::optional<std::string>& p) { return p ? file(*p) : std::string(); };
        c.diffusion = part(o.diffusion_path);
        c.vae = part(o.vae_path);
        c.clipL = part(o.clip_l_path);
        c.clipG = part(o.clip_g_path);
        c.t5xxl = part(o.t5xxl_path);
        c.llm = part(o.llm_path);
        c.tinyDecoder = part(o.tiny_decoder_path);
        c.controlNet = part(o.controlnet_path);
        c.device = o.device.value_or(c.device);
        c.threads = o.threads.value_or(0);
        c.maxVram = o.max_vram.value_or(0.0);
        c.maxRam = o.max_ram.value_or(0.0);
        c.keepInRam = o.keep_in_ram.value_or(false);
        c.checkMemory = o.check_memory.value_or(true);
        c.warmUp = o.warm_up.value_or(true);
        c.tinyPreviewOnly = o.tiny_decoder_preview_only.value_or(false);
        if (o.flash_attention) c.flashAttention = *o.flash_attention ? 1 : 0;
        if (c.threads < 0 || c.threads > 256) return fail(Err::InvalidArgument, "threads has to be 1 to 256");
        if (!isFinite(c.maxVram) || !isFinite(c.maxRam) || c.maxVram < 0 || c.maxRam < 0) return fail(Err::InvalidArgument, "max_vram and max_ram are megabytes, 0 or more");
    }
    if (!missing.empty()) return fail(Err::NotFound, "No such file: " + missing);
    if (c.path.empty() && c.diffusion.empty()) return fail(Err::InvalidArgument, "Give the path of a model");
    return modelLoad(c, [callback](const ModelEvent& e) {
        gm_structs::SDModelEvent r;
        r.success = e.error == Err::Ok;
        r.error = code(e.error);
        r.message = e.message;
        r.model = e.model;
        if (r.success) r.info = toGm(e.info);
        callback.call(r);
    });
}

std::int32_t sd_model_free(std::int32_t model) { return modelFree(model); }
std::int32_t sd_model_get_state(std::int32_t model) { return static_cast<std::int32_t>(modelState(model)); }

std::optional<gm_structs::SDModelInfo> sd_model_get_info(std::int32_t model)
{
    ModelInfo i;
    if (!modelInfo(model, i)) return std::nullopt;
    return toGm(i);
}

std::int32_t sd_model_unload_weights(std::int32_t model) { return modelUnload(model); }

double sd_estimate_memory(std::string_view path, std::int32_t width, std::int32_t height)
{
    const double size = fileMegabytes(resolveInput(path));
    if (size <= 0) { fail(Err::NotFound, "No such file: " + std::string(path)); return 0; }
    return estimateMemory(size, std::clamp(width, 64, 4096), std::clamp(height, 64, 4096));
}

// ---------------------------------------------------------------------------------------------------------------------
// Making images
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t sd_generate(std::int32_t model, const gm_structs::SDImageOptions& o, const gm::wire::GMFunction& on_done, const std::optional<gm::wire::GMFunction>& on_progress)
{
    if (!usable()) return code(Err::UnsupportedCpu);
    Request r;
    r.prompt = o.prompt.value_or(std::string());
    r.negative = o.negative_prompt.value_or(std::string());
    const auto picture = [&](const std::optional<std::int32_t>& id, ImagePtr& out, const char* name) {
        if (!id) return true;
        out = imageOf(*id);
        if (!out) { fail(Err::InvalidHandle, std::string(name) + ": no image " + std::to_string(*id)); return false; }
        out = std::make_shared<Image>(*out);        // the game may change or free it now
        return true;
    };
    if (!picture(o.init_image, r.init, "init_image") || !picture(o.mask_image, r.mask, "mask_image") || !picture(o.control_image, r.control, "control_image"))
        return code(Err::InvalidHandle);
    if (r.mask && !r.init) return fail(Err::InvalidArgument, "mask_image needs an init_image");
    const auto round64 = [](int v) { return std::clamp((v + 32) / 64 * 64, 64, 4096); };
    r.width = o.width.value_or(r.init ? round64(r.init->width) : 512);
    r.height = o.height.value_or(r.init ? round64(r.init->height) : 512);
    if (r.width < 64 || r.height < 64 || r.width > 4096 || r.height > 4096 || r.width % 64 || r.height % 64)
        return fail(Err::InvalidArgument, "width and height have to be multiples of 64, from 64 to 4096");
    if (o.steps && (*o.steps < 1 || *o.steps > 200)) return fail(Err::InvalidArgument, "steps has to be 1 to 200");
    r.steps = o.steps.value_or(0);
    r.count = o.count.value_or(1);
    if (r.count < 1 || r.count > 64) return fail(Err::InvalidArgument, "count has to be 1 to 64");
    for (const auto& v : { o.cfg_scale, o.distilled_guidance, o.strength, o.control_strength })
        if (v && (!isFinite(*v) || *v < 0 || *v > 100)) return fail(Err::InvalidArgument, "cfg_scale, distilled_guidance, strength and control_strength have to be 0 or more");
    r.cfg = o.cfg_scale.value_or(-1.0);
    r.distilled = o.distilled_guidance.value_or(-1.0);
    r.strength = o.strength.value_or(0.75);
    if (r.strength > 1) return fail(Err::InvalidArgument, "strength has to be 0 to 1");
    r.controlStrength = o.control_strength.value_or(0.9);
    const auto name = [](const std::optional<std::string>& s) { return s && *s != "auto" ? *s : std::string(); };
    r.sampler = name(o.sampler);
    r.scheduler = name(o.scheduler);
    r.clipSkip = std::max(0, o.clip_skip.value_or(0));
    if (o.seed && *o.seed >= 0) r.seed = *o.seed;
    else
    {
        static std::mt19937 random{ std::random_device{}() };
        r.seed = static_cast<std::int64_t>(random() & 0x7FFFFFFF);
    }
    if (o.loras)
        for (const auto& l : *o.loras)
        {
            const std::string p = resolveInput(l.path);
            if (p.empty()) return fail(Err::NotFound, "No such LoRA file: " + l.path);
            if (!isFinite(l.strength)) return fail(Err::InvalidArgument, "The strength of a LoRA is not a number");
            r.loras.emplace_back(p, static_cast<float>(l.strength));
        }
    r.tileX = o.tile_x.value_or(false);
    r.tileY = o.tile_y.value_or(false);
    r.tiledDecoding = o.tiled_decoding.value_or(false);
    r.preview = static_cast<int>(o.preview.value_or(gm_enums::SDPreview::None));
    if (r.preview < 0 || r.preview > 2) return fail(Err::InvalidArgument, "Unknown preview");
    r.previewInterval = std::clamp(o.preview_interval.value_or(1), 1, 200);

    std::function<void(const Progress&)> progress;
    if (on_progress) progress = [f = *on_progress](const Progress& p) { f.call(toGm(p)); };
    return generate(model, r, [on_done](const Result& x) {
        gm_structs::SDResult g;
        g.success = x.error == Err::Ok;
        g.error = code(x.error);
        g.message = x.message;
        g.job = x.job;
        for (const auto& im : x.images) g.images.push_back(keep(im));
        g.seed = x.seed;
        g.width = x.width;
        g.height = x.height;
        g.seconds = x.seconds;
        g.sampling_seconds = x.samplingSeconds;
        on_done.call(g);
    }, std::move(progress));
}

std::int32_t sd_job_cancel(std::int32_t job) { return jobCancel(job); }
std::int32_t sd_job_get_state(std::int32_t job) { return static_cast<std::int32_t>(jobState(job)); }

std::optional<gm_structs::SDProgress> sd_job_get_progress(std::int32_t job)
{
    Progress p;
    if (!jobProgress(job, p)) return std::nullopt;
    return toGm(p);
}

std::int32_t sd_job_read_preview(std::int32_t job, gm::wire::GMBuffer buffer, std::int32_t offset, bool swap_red_blue)
{
    Image im;
    if (!jobPreview(job, im)) return fail(Err::InvalidHandle, "No preview of job " + std::to_string(job));
    return copyOut(im, buffer, offset, swap_red_blue);
}

std::int32_t sd_get_job_count() { return jobCount(); }

// ---------------------------------------------------------------------------------------------------------------------
// Images
// ---------------------------------------------------------------------------------------------------------------------
std::int32_t sd_image_create(gm::wire::GMBuffer buffer, std::int32_t offset, std::int32_t width, std::int32_t height, bool swap_red_blue)
{
    if (!goodSize(width, height)) return fail(Err::InvalidArgument, "width and height have to be 1 to 16384");
    const std::size_t size = static_cast<std::size_t>(width) * static_cast<std::size_t>(height) * 4;
    const std::uint8_t* in = range(buffer, offset, size);
    if (!in) return fail(Err::BufferTooSmall, "The buffer needs " + std::to_string(size) + " bytes from the offset on");
    auto im = std::make_shared<Image>();
    im->width = width;
    im->height = height;
    im->rgba.assign(in, in + size);
    if (swap_red_blue) swapRedBlue(im->rgba.data(), size);
    return keep(std::move(im));
}

std::int32_t sd_image_free(std::int32_t image)
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    return s.images.erase(image) > 0 ? 0 : noImage(image);
}

std::int32_t sd_image_get_width(std::int32_t image)
{
    const auto im = imageOf(image);
    return im ? im->width : 0;
}

std::int32_t sd_image_get_height(std::int32_t image)
{
    const auto im = imageOf(image);
    return im ? im->height : 0;
}

std::int32_t sd_image_read(std::int32_t image, gm::wire::GMBuffer buffer, std::int32_t offset, bool swap_red_blue)
{
    const auto im = imageOf(image);
    return im ? copyOut(*im, buffer, offset, swap_red_blue) : noImage(image);
}

std::int32_t sd_image_resize(std::int32_t image, std::int32_t width, std::int32_t height)
{
    const auto im = imageOf(image);
    if (!im) return noImage(image);
    if (!goodSize(width, height)) return fail(Err::InvalidArgument, "width and height have to be 1 to 16384");
    return keep(std::make_shared<Image>(resizeImage(*im, width, height)));
}

std::int32_t sd_image_remove_background(std::int32_t image, double tolerance)
{
    const auto im = imageOf(image);
    if (!im) return noImage(image);
    if (!(tolerance >= 0) || tolerance > 255) return fail(Err::InvalidArgument, "tolerance has to be 0 to 255");
    return removeBackground(*im, tolerance);
}

std::int32_t sd_image_save(std::int32_t image, std::string_view path)
{
    const auto im = imageOf(image);
    if (!im) return noImage(image);
    const std::string p = resolveOutput(path);
    if (p.empty()) return fail(Err::InvalidArgument, "Give a file name");
    return savePng(*im, p) ? 0 : fail(Err::NotFound, "Cannot write " + p);
}

std::optional<gm_structs::SDImageStats> sd_image_get_stats(std::int32_t image)
{
    const auto im = imageOf(image);
    if (!im) return std::nullopt;
    const Stats s = imageStats(*im);
    gm_structs::SDImageStats r;
    r.mean_r = s.r; r.mean_g = s.g; r.mean_b = s.b; r.mean_a = s.a;
    r.deviation = s.deviation; r.detail = s.detail; r.checksum = s.checksum;
    return r;
}

std::int32_t sd_get_image_count()
{
    Store& s = store();
    std::lock_guard<std::mutex> lock(s.m);
    return static_cast<std::int32_t>(s.images.size());
}
