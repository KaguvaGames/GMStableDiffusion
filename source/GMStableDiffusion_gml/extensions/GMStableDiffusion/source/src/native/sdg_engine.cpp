// One worker thread that owns every stable-diffusion.cpp context and runs one task after the other: list the devices,
// load, generate, free. The game thread only puts tasks in the queue and reads small structs.
#include "sdg_engine.h"

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#include "stable-diffusion.h"

#include "ggml-backend.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <exception>
#include <map>
#include <mutex>
#include <set>
#include <thread>

// tools/patches/ggml-cpu-abort.patch: the callback every CPU backend starts with
extern "C" ggml_abort_callback ggml_cpu_default_abort_callback;

namespace gmsd {

namespace {

struct TensorDel { void operator()(sd_tensor_t* t) const { sd_tensor_free(t); } };
struct OptDel { void operator()(sd_opt_t* o) const { sd_opt_free(o); } };
struct ResultDel { void operator()(sd_result_t* r) const { sd_result_free(r); } };
using TensorPtr = std::unique_ptr<sd_tensor_t, TensorDel>;
using OptPtr = std::unique_ptr<sd_opt_t, OptDel>;
using ResultPtr = std::unique_ptr<sd_result_t, ResultDel>;

struct Model
{
    int id = 0;
    ModelConfig config;
    std::function<void(const ModelEvent&)> done;
    sd_ctx_t* ctx = nullptr;                        // only the worker touches it
    std::set<std::string> files;                    // what the library may open (worker only)
    std::string deviceName;                         // worker only, like the type
    int deviceType = 0;
    // below: under State::m
    ModelState state = ModelState::Loading;
    bool dead = false;
    ModelInfo info;
    std::string error;
};
using ModelPtr = std::shared_ptr<Model>;

struct Job
{
    int id = 0;
    ModelPtr model;
    Request rq;
    std::function<void(const Result&)> done;
    std::function<void(const Progress&)> report;
    std::atomic<bool> cancel{ false };
    double started = 0, lastReport = 0, sampling = 0;
    // below: under State::m
    JobState state = JobState::Queued;
    Progress progress;
    Image preview;
};
using JobPtr = std::shared_ptr<Job>;

struct Task
{
    std::function<void()> run;
    int job = 0, load = 0;                          // the job or the model this is about
};

struct State
{
    std::mutex m;
    std::condition_variable wake, idle;
    std::deque<Task> queue;
    std::map<int, ModelPtr> models;
    std::map<int, JobPtr> jobs;
    std::thread thread;
    bool stop = false, alive = false;
    int nextModel = 1, nextJob = 1;
    sd_ctx_t* active = nullptr;                     // the context that is generating, for sd_cancel_generation
    std::atomic<bool> abort{ false };               // stops the processor in the middle of a step
    JobPtr current;
    ModelPtr loading;
};
// Never destroyed: the worker may outlive main
State& state() { static auto* s = new State; return *s; }

// ----- the library's log -----------------------------------------------------------------------------------------------
struct Log
{
    std::mutex m;
    int level = -1;
    std::function<void(int, const std::string&)> f;
    std::string lastProblem;                        // of the library, for messages that only say "failed"
};
Log& logState() { static auto* l = new Log; return *l; }

void onLog(sd_log_level_t level, const char* text, void*)
{
    static constexpr int kLevels[] = { 0, 0, 1, 2, 3 };
    const int l = kLevels[std::clamp(static_cast<int>(level), 0, 4)];
    std::string t = text ? text : "";
    while (!t.empty() && (t.back() == '\n' || t.back() == '\r')) t.pop_back();
    if (t.empty()) return;
    Log& log = logState();
    std::lock_guard<std::mutex> lock(log.m);
    const auto where = t.rfind(" --- ");            // the library's own file and line
    if (l == 3) log.lastProblem = t.substr(0, where);
    if (log.f && l >= log.level) log.f(l, t);
}

// ----- worker ----------------------------------------------------------------------------------------------------------
void setEnvironment(const char* name, const char* value)
{
    if (std::getenv(name)) return;
#if defined(_WIN32)
    _putenv_s(name, value);
#else
    setenv(name, value, 0);
#endif
}

void startLibrary()
{
    static std::once_flag once;
    std::call_once(once, [] {
        // The game draws with the same card: many small pieces of work let its frames in between
        setEnvironment("GGML_VK_MAX_NODES_PER_SUBMIT", "4");
        ggml_cpu_default_abort_callback = [](void*) { return state().abort.load(std::memory_order_relaxed); };
        sd_set_log_callback(&onLog, nullptr, false);
    });
}

void work()
{
    lowerThreadPriority();
    State& s = state();
    std::unique_lock<std::mutex> lock(s.m);
    for (;;)
    {
        s.wake.wait(lock, [&] { return s.stop || !s.queue.empty(); });
        if (s.queue.empty()) break;                 // stop: only after everything queued (freeing) is done
        Task t = std::move(s.queue.front());
        s.queue.pop_front();
        lock.unlock();
        try { startLibrary(); t.run(); }
        catch (const std::exception& e) { fail(Err::GenerationFailed, e.what()); }
        catch (...) { fail(Err::GenerationFailed, "Unknown error"); }
        t = {};
        lock.lock();
    }
    s.alive = false;
    s.idle.notify_all();
}

// under State::m
void push(State& s, Task t, bool first = false)
{
    if (first) s.queue.push_front(std::move(t));
    else s.queue.push_back(std::move(t));
    if (!s.alive)
    {
        if (s.thread.joinable()) s.thread.detach();
        s.stop = false;
        s.alive = true;
        s.thread = std::thread(&work);
    }
    s.wake.notify_one();
}

// ----- devices ---------------------------------------------------------------------------------------------------------
double mb(std::size_t bytes) { return static_cast<double>(bytes) / 1048576.0; }

std::vector<Device> devices()
{
    std::vector<Device> list;
    sd_list_devices(nullptr, 0);                    // registers the backends
    for (std::size_t i = 0; i < ggml_backend_dev_count(); i++)
    {
        const ggml_backend_dev_t dev = ggml_backend_dev_get(i);
        const auto type = ggml_backend_dev_type(dev);
        Device d;
        d.name = ggml_backend_dev_name(dev);
        d.description = ggml_backend_dev_description(dev);
        d.type = type == GGML_BACKEND_DEVICE_TYPE_GPU ? 1 : type == GGML_BACKEND_DEVICE_TYPE_IGPU ? 2 : 0;
        if (type != GGML_BACKEND_DEVICE_TYPE_GPU && type != GGML_BACKEND_DEVICE_TYPE_IGPU && type != GGML_BACKEND_DEVICE_TYPE_CPU) continue;
#if defined(__APPLE__)
        if (d.type == 1) d.type = 2;                // Apple's chips share the computer's memory
#endif
        std::size_t free = 0, total = 0;
        ggml_backend_dev_memory(dev, &free, &total);
        d.free = mb(free);
        d.total = mb(total);
        if (d.type == 0)
        {
            const Memory m = memory();
            d.total = m.total;
            d.free = m.available;
        }
#if defined(__APPLE__) && TARGET_OS_SIMULATOR
        if (d.type != 0) continue;                  // the iOS simulator's pretended graphics chip crashes in Metal's own code
#endif
        while (!d.description.empty() && d.description.back() == ' ') d.description.pop_back();
        list.push_back(std::move(d));
    }
    return list;
}

// Cards that stopped answering (worker only): nothing can use them again until the game restarts
std::set<std::string>& lostDevices() { static std::set<std::string> s; return s; }

// Vulkan "cards" that are really the processor: slower than using it directly
bool software(const Device& d)
{
    for (const char* name : { "llvmpipe", "SwiftShader", "Basic Render", "lavapipe" })
        if (d.description.find(name) != std::string::npos) return true;
    return false;
}

std::string lower(std::string s)
{
    for (char& c : s) c = static_cast<char>(c >= 'A' && c <= 'Z' ? c + 32 : c);
    return s;
}

bool chooseDevice(const std::string& wanted, Device& out)
{
    auto list = devices();
    for (const std::string& name : lostDevices())
        list.erase(std::remove_if(list.begin(), list.end(), [&](const Device& d) { return d.name == name; }), list.end());
    const std::string w = lower(wanted);
    if (w.empty() || w == "auto")
    {
        for (const int type : { 1, 2, 0 })
            for (const Device& d : list)
                if (d.type == type && !software(d)) { out = d; return true; }
        return false;
    }
    for (const Device& d : list)
        if (lower(d.name) == w || (w == "cpu" && d.type == 0)) { out = d; return true; }
    return false;
}

// ----- errors ----------------------------------------------------------------------------------------------------------
Err mapStatus(sd_status_t st, const std::string& text, Err other)
{
    switch (st)
    {
    case SD_STATUS_OK: return Err::Ok;
    case SD_STATUS_OUT_OF_MEMORY: return Err::OutOfMemory;
    case SD_STATUS_CANCELLED: return Err::Cancelled;
    case SD_STATUS_INVALID_ARGUMENT:
    case SD_STATUS_OUT_OF_RANGE:
    case SD_STATUS_TYPE_MISMATCH:
    case SD_STATUS_UNKNOWN_KEY: return Err::InvalidArgument;
    case SD_STATUS_UNSUPPORTED: return Err::UnsupportedModel;
    default: break;
    }
    const std::string t = lower(text);
    for (const char* word : { "out of memory", "failed to allocate", "alloc_buffer", "not enough memory", "outofdevicememory", "outofhostmemory", "bad_alloc", "bad alloc" })
        if (t.find(word) != std::string::npos) return Err::OutOfMemory;
    return st == SD_STATUS_LOAD_FAILED ? Err::LoadFailed : other;
}

std::string statusText()
{
    const char* t = sd_get_last_error();
    std::string r = t ? t : "";
    Log& log = logState();
    std::lock_guard<std::mutex> lock(log.m);
    if (!log.lastProblem.empty() && r.find(log.lastProblem) == std::string::npos) r += (r.empty() ? "" : " (") + log.lastProblem + (r.empty() ? "" : ")");
    log.lastProblem.clear();
    return r.empty() ? "The library gave no reason" : r;
}

struct OptionError : std::runtime_error { using std::runtime_error::runtime_error; };

void ok(sd_status_t st)
{
    if (st == SD_STATUS_OK) return;
    const char* t = sd_get_last_error();
    throw OptionError(t && *t ? t : "An option was refused");
}

// ----- loading ---------------------------------------------------------------------------------------------------------
bool fileAccess(const char* path, sd_dgl_file_access_t access, void* user)
{
    // A prompt can name files (<lora:...>, <embedding:...>): text typed by a player must not open any
    const auto* m = static_cast<const Model*>(user);
    return access != SD_DGL_FILE_WRITE && path && m->files.count(normalPath(path)) > 0;
}

std::string gib(double megabytes)
{
    char b[32];
    std::snprintf(b, sizeof b, "%.3f", megabytes / 1024.0);
    for (char* c = b; *c; c++) if (*c == ',') *c = '.';
    return b;
}

std::string megabytes(double v)
{
    char b[32];
    std::snprintf(b, sizeof b, "%.0f MB", v);
    return b;
}

TensorPtr tensorOf(const Image& source, int width, int height, bool mask)
{
    const Image im = resizeImage(source, width, height);
    const std::size_t n = static_cast<std::size_t>(width) * static_cast<std::size_t>(height);
    const std::size_t channels = mask ? 1 : 3;
    std::vector<std::uint8_t> data(n * channels);
    for (std::size_t i = 0; i < n; i++)
    {
        const std::uint8_t* p = &im.rgba[i * 4];
        const int a = p[3];
        if (mask) data[i] = static_cast<std::uint8_t>(((299 * p[0] + 587 * p[1] + 114 * p[2]) / 1000) * a / 255);
        // clear pixels have no colour of their own: white paper
        else for (std::size_t c = 0; c < 3; c++) data[i * 3 + c] = static_cast<std::uint8_t>((p[c] * a + 255 * (255 - a)) / 255);
    }
    const std::int64_t shape[3] = { static_cast<std::int64_t>(channels), width, height };
    TensorPtr t(sd_tensor_create(SD_TENSOR_U8, 3, shape, data.data(), data.size()));
    if (!t) throw std::bad_alloc();
    return t;
}

bool toImage(const sd_tensor_t* t, Image& out)
{
    if (!t || sd_tensor_type(t) != SD_TENSOR_U8 || sd_tensor_rank(t) != 3) return false;
    const auto c = static_cast<std::size_t>(sd_tensor_dim(t, 0));
    out.width = static_cast<int>(sd_tensor_dim(t, 1));
    out.height = static_cast<int>(sd_tensor_dim(t, 2));
    const auto* p = static_cast<const std::uint8_t*>(sd_tensor_data(t));
    if (!p || c < 1 || c > 4 || out.width < 1 || out.height < 1) return false;
    const std::size_t n = static_cast<std::size_t>(out.width) * static_cast<std::size_t>(out.height);
    out.rgba.resize(n * 4);
    for (std::size_t i = 0; i < n; i++, p += c)
    {
        out.rgba[i * 4] = p[0];
        out.rgba[i * 4 + 1] = c >= 3 ? p[1] : p[0];
        out.rgba[i * 4 + 2] = c >= 3 ? p[2] : p[0];
        out.rgba[i * 4 + 3] = c == 4 ? p[3] : 255;
    }
    return true;
}

// Checks every value: throws OptionError with the library's words
OptPtr imageOptions(const Request& r, bool tensors)
{
    OptPtr o(sd_img_gen_opt_create());
    if (!o) throw std::bad_alloc();
    ok(sd_opt_set_string(o.get(), "prompt", r.prompt.c_str()));
    ok(sd_opt_set_string(o.get(), "negative_prompt", r.negative.c_str()));
    ok(sd_opt_set_int(o.get(), "width", r.width));
    ok(sd_opt_set_int(o.get(), "height", r.height));
    if (r.steps > 0) ok(sd_opt_set_int(o.get(), "sample.steps", r.steps));
    if (r.cfg >= 0) ok(sd_opt_set_float(o.get(), "sample.guidance.txt_cfg", r.cfg));
    if (r.distilled >= 0) ok(sd_opt_set_float(o.get(), "sample.guidance.distilled_guidance", r.distilled));
    if (!r.sampler.empty()) ok(sd_opt_set_string(o.get(), "sample.method", r.sampler.c_str()));
    if (!r.scheduler.empty()) ok(sd_opt_set_string(o.get(), "sample.scheduler", r.scheduler.c_str()));
    if (r.clipSkip > 0) ok(sd_opt_set_int(o.get(), "clip_skip", r.clipSkip));
    ok(sd_opt_set_float(o.get(), "strength", r.strength));
    if (r.control) ok(sd_opt_set_float(o.get(), "control_strength", r.controlStrength));
    if (r.tileX) ok(sd_opt_set_bool(o.get(), "circular_x", true));
    if (r.tileY) ok(sd_opt_set_bool(o.get(), "circular_y", true));
    if (r.tiledDecoding) ok(sd_opt_set_bool(o.get(), "vae_tiling.enabled", true));
    if (!r.loras.empty())
    {
        std::vector<sd_lora_t> l;
        for (const auto& x : r.loras) l.push_back({ false, x.second, x.first.c_str() });
        ok(sd_opt_set_loras(o.get(), "loras", l.data(), l.size()));
    }
    if (tensors)
    {
        if (r.init) ok(sd_opt_set_tensor(o.get(), "init_image", tensorOf(*r.init, r.width, r.height, false).get()));
        if (r.mask) ok(sd_opt_set_tensor(o.get(), "mask_image", tensorOf(*r.mask, r.width, r.height, true).get()));
        if (r.control) ok(sd_opt_set_tensor(o.get(), "control_image", tensorOf(*r.control, r.width, r.height, false).get()));
    }
    return o;
}

// Lets jobCancel reach the context while it works
struct Active
{
    explicit Active(sd_ctx_t* ctx, bool already)
    {
        State& s = state();
        std::lock_guard<std::mutex> lock(s.m);
        s.active = ctx;
        s.abort = already;
    }
    ~Active()
    {
        State& s = state();
        std::lock_guard<std::mutex> lock(s.m);
        s.active = nullptr;
        s.abort = false;
    }
};

// What the picture itself needs while it is made, in MB, measured (docs/MEMORY.md): the steps about 130 and the tiny
// decoder 480 at 512 x 512. The full VAE wants 1664 there, but decodes in tiles when that is not free
double workingMemory(int width, int height) { return 150.0 + 480.0 * (static_cast<double>(width) * height / (512.0 * 512.0)); }

// What a check may count on. macOS compresses the memory of idle programs before it swaps: half as much again fits well
double usableMemory()
{
#if defined(__APPLE__) && !TARGET_OS_IPHONE
    return memory().available * 1.5;
#else
    return memory().available;
#endif
}

bool isDead(const ModelPtr& m)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    return m->dead;
}

Err loadModel(const ModelPtr& model, ModelInfo& info, std::string& message)
{
    const ModelConfig& c = model->config;
    const double t0 = nowSeconds();
    Device dev;
    if (!chooseDevice(c.device, dev)) { message = "No device \"" + c.device + "\": see sd_get_devices"; return Err::DeviceNotFound; }
    for (const std::string* p : { &c.path, &c.diffusion, &c.vae, &c.clipL, &c.clipG, &c.t5xxl, &c.llm, &c.tinyDecoder, &c.controlNet })
        if (!p->empty() && model->files.insert(*p).second) info.fileSize += fileMegabytes(*p);

    model->deviceName = dev.name;
    model->deviceType = dev.type;
    info.path = c.path.empty() ? c.diffusion : c.path;
    info.device = dev.name;
    info.deviceDescription = dev.description;
#if defined(__APPLE__)
    constexpr int kept = 0;                         // counts the fast cores: the small ones are left for the game
#else
    constexpr int kept = 1;
#endif
    info.threads = c.threads > 0 ? c.threads : std::clamp(static_cast<int>(sd_get_num_physical_cores()) - kept, 1, 16);
    info.tinyDecoder = !c.tinyDecoder.empty();
    info.controlNet = !c.controlNet.empty();

    if (c.checkMemory)
    {
        const double need = estimateMemory(info.fileSize, 256, 256);      // each picture checks its own size later
        const double ram = usableMemory();
        const double card = dev.type == 1 ? (c.maxVram > 0 ? std::min(c.maxVram, dev.free) : dev.free) : 0.0;
        if (ram > 0 && need > ram + card)
        {
            message = "Not enough memory: this model needs about " + megabytes(need) + ", there is room for " + megabytes(ram)
                + (card > 0 ? " and " + megabytes(card) + " on the graphics card" : "") + ". Close programs or use a smaller model";
            return Err::OutOfMemory;
        }
    }

    OptPtr o(sd_ctx_opt_create());
    if (!o) return Err::OutOfMemory;
    try
    {
        const auto path = [&](const char* key, const std::string& v) { if (!v.empty()) ok(sd_opt_set_string(o.get(), key, v.c_str())); };
        path("model_path", c.path);
        path("diffusion_model_path", c.diffusion);
        path("vae_path", c.vae);
        path("clip_l_path", c.clipL);
        path("clip_g_path", c.clipG);
        path("t5xxl_path", c.t5xxl);
        path("llm_path", c.llm);
        path("taesd_path", c.tinyDecoder);
        path("control_net_path", c.controlNet);
        ok(sd_opt_set_bool(o.get(), "tae_preview_only", c.tinyPreviewOnly));
        ok(sd_opt_set_string(o.get(), "backend", dev.name.c_str()));
        if (c.keepInRam) ok(sd_opt_set_string(o.get(), "params_backend", "cpu"));
        ok(sd_opt_set_int(o.get(), "n_threads", info.threads));
        // With all of a card's memory taken, Windows moves the weights and the game's textures in and out while operations wait:
        // some then take over 2 s, and it restarts the card (seen on a 2 GB GTX 1050). So a quarter stays free, at most 1.5 GB
        const double vram = c.maxVram > 0 ? c.maxVram : dev.type == 1 && dev.free > 0 ? std::max(256.0, dev.free - std::clamp(dev.total * 0.25, 384.0, 1536.0)) : 0.0;
        if (vram > 0) ok(sd_opt_set_string(o.get(), "max_vram", gib(vram).c_str()));
        if (c.maxRam > 0) ok(sd_opt_set_string(o.get(), "max_ram", gib(c.maxRam).c_str()));
        // Left alone, the library times both ways on a Vulkan card at each load: a busy moment then changes the speed, the
        // memory and (a little) the pictures of a seed. Direct convolution is off for the steps, where one such operation
        // took 1.1 s on a GTX 1050 (Windows restarts a card after 2), and on for the decoder, where it saves most of the memory
        const bool vulkan = dev.name.rfind("Vulkan", 0) == 0;
        if (c.flashAttention >= 0 || vulkan) ok(sd_opt_set_string(o.get(), "attn_type", c.flashAttention ? "flash" : "off"));
        if (vulkan) ok(sd_opt_set_string(o.get(), "conv_direct_mode", "diffusion=off,controlnet=off,vae=on"));
    }
    catch (const OptionError& e) { message = e.what(); return Err::InvalidArgument; }

    statusText();                                   // forgets older problems
    sd_status_t st = sd_ctx_create(o.get(), &model->ctx);
    if (st != SD_STATUS_OK) { message = statusText(); return mapStatus(st, message, Err::LoadFailed); }
    sd_ctx_set_file_access_callback(model->ctx, &fileAccess, model.get());
    sd_progress_options_t quiet = {};
    const auto silent = [](const sd_generation_progress_t*, void*) {};
    sd_ctx_set_progress_callback(model->ctx, silent, nullptr, &quiet);

    if (isDead(model)) return Err::Cancelled;
    const char* family = sd_get_model_version_name(model->ctx);
    info.family = family ? family : "Unknown";
    if (!sd_ctx_supports_image_generation(model->ctx))
    {
        message = statusText();
        if (info.family == "Unknown") return mapStatus(SD_STATUS_LOAD_FAILED, message, Err::LoadFailed);
        message = info.family + " makes no images";
        return Err::UnsupportedModel;
    }
    if (c.warmUp)
    {
        Request r;
        r.prompt = "a";
        r.width = r.height = 128;
        r.steps = 1;
        r.cfg = 1;
        const OptPtr io = imageOptions(r, false);
        sd_result_t* raw = nullptr;
        {
            const Active active(model->ctx, isDead(model));
            st = sd_generate_image(model->ctx, io.get(), &raw);
        }
        const ResultPtr result(raw);
        if (isDead(model)) return Err::Cancelled;
        if (st != SD_STATUS_OK) { message = statusText(); return mapStatus(st, message, Err::LoadFailed); }
    }
    info.loadSeconds = nowSeconds() - t0;
    return Err::Ok;
}

// The driver restarted the card: it ran out of memory or took too long. Freeing what is on it would end the game
// inside the library, so it is given up. True when that is what happened.
bool loseDevice(Model& model, std::string& message)
{
    if (message.find("DeviceLost") == std::string::npos) return false;
    lostDevices().insert(model.deviceName);
    model.ctx = nullptr;
    message = model.deviceName + " stopped working (" + message + "). It can't be used again before the game restarts: load the model on another device";
    return true;
}

void runLoad(const ModelPtr& model)
{
    State& s = state();
    {
        std::lock_guard<std::mutex> lock(s.m);
        s.loading = model;
    }
    ModelEvent e;
    e.model = model->id;
    try { e.error = loadModel(model, e.info, e.message); }
    catch (const std::bad_alloc&) { e.error = Err::OutOfMemory; e.message = "Out of memory"; }
    catch (const std::exception& x) { e.error = Err::LoadFailed; e.message = x.what(); }
    if (e.error != Err::Ok) loseDevice(*model, e.message);
    if (e.error != Err::Ok && model->ctx) { sd_ctx_free(model->ctx); model->ctx = nullptr; }
    {
        std::lock_guard<std::mutex> lock(s.m);
        s.loading.reset();
        if (model->dead) { e.error = Err::Cancelled; e.message = "The model was freed"; }
        model->state = e.error == Err::Ok ? ModelState::Ready : ModelState::Failed;
        model->info = e.info;
        model->error = e.message;
    }
    if (e.error != Err::Ok) fail(e.error, e.message);
    if (model->done) model->done(e);
    model->done = nullptr;
}

// ----- generating ------------------------------------------------------------------------------------------------------
struct Running { Job* job; sd_ctx_t* ctx; };

void onProgress(const sd_generation_progress_t* p, void* user)
{
    const auto* run = static_cast<const Running*>(user);
    Job& job = *run->job;
    // a request to stop that came before the library listened
    if (job.cancel) { sd_cancel_generation(run->ctx, SD_CANCEL_ALL); return; }
    const double now = nowSeconds();
    const std::string stage = p->stage ? p->stage : "";
    const bool sampling = stage == "sampling";
    Progress copy;
    {
        State& s = state();
        std::lock_guard<std::mutex> lock(s.m);
        Progress& g = job.progress;
        const std::string before = g.stage;
        if (sampling)
        {
            const auto* d = static_cast<const sd_sampling_progress_t*>(p->stage_data);
            g.stage = "sampling";
            g.step = static_cast<int>(p->completed);
            g.steps = static_cast<int>(p->total);
            if (d && p->completed > 0)
            {
                g.stepSeconds = d->step_seconds;
                job.sampling += d->step_seconds;
                if (job.rq.preview && d->denoised.frame_count > 0 && d->denoised.frames && toImage(d->denoised.frames[0], job.preview))
                {
                    g.previewSerial++;
                    g.previewWidth = job.preview.width;
                    g.previewHeight = job.preview.height;
                }
            }
        }
        else if (stage == "loading" || stage == "preparing") g.stage = "loading";
        else if (stage == "vae_decode") g.stage = "decoding";
        else if (g.stage != "sampling" && g.stage != "decoding") g.stage = "working";
        // turning the result into pixels counts as the last tenth
        const double one = g.stage == "decoding" ? 0.9 : g.steps > 0 ? 0.9 * g.step / g.steps : 0.0;
        g.progress = std::max(g.progress, (g.imageIndex + one) / g.imageCount);
        g.seconds = now - job.started;
        if (!sampling && before == g.stage && now - job.lastReport < 0.2) return;
        job.lastReport = now;
        copy = g;
    }
    if (job.report) job.report(copy);
}

void generateImages(Job& job, Result& r)
{
    Model& model = *job.model;
    r.seed = job.rq.seed;
    r.width = job.rq.width;
    r.height = job.rq.height;
    if (!model.ctx) { r.error = Err::NotReady; r.message = "The model is not loaded: " + model.error; return; }
    for (const auto& l : job.rq.loras) model.files.insert(l.first);
    if (model.config.checkMemory)
    {
        const double need = workingMemory(r.width, r.height), ram = usableMemory();
        double free = ram;
        if (model.deviceType == 1)
        {
            Device d;
            if (chooseDevice(model.deviceName, d)) free = std::max(ram, d.free);
        }
        if (ram > 0 && need > free)
        {
            r.error = Err::OutOfMemory;
            r.message = "Not enough memory: a picture of " + std::to_string(r.width) + " x " + std::to_string(r.height) + " needs about " + megabytes(need) + ", there is room for " + megabytes(free);
            return;
        }
    }

    Running run{ &job, model.ctx };
    sd_progress_options_t po = {};
    po.preview.mode = job.rq.preview == 1 ? "proj" : job.rq.preview == 2 ? "tae" : "none";
    po.preview.interval = job.rq.previewInterval;
    po.preview.denoised = job.rq.preview != 0;
    statusText();
    sd_status_t st = sd_ctx_set_progress_callback(model.ctx, &onProgress, &run, &po);
    if (st != SD_STATUS_OK) { r.message = statusText(); r.error = mapStatus(st, r.message, Err::GenerationFailed); return; }
    struct Reset
    {
        Model& model;
        ~Reset()
        {
            if (!model.ctx) return;                 // lost with its card
            sd_progress_options_t quiet = {};
            sd_ctx_set_progress_callback(model.ctx, [](const sd_generation_progress_t*, void*) {}, nullptr, &quiet);
        }
    } reset{ model };

    const OptPtr o = imageOptions(job.rq, true);
    for (int i = 0; i < job.rq.count && !job.cancel; i++)
    {
        {
            State& s = state();
            std::lock_guard<std::mutex> lock(s.m);
            job.progress.imageIndex = i;
            job.progress.step = 0;
            job.progress.stage = "working";
        }
        ok(sd_opt_set_int(o.get(), "seed", job.rq.seed + i));
        sd_result_t* raw = nullptr;
        {
            const Active active(model.ctx, job.cancel);
            st = sd_generate_image(model.ctx, o.get(), &raw);
        }
        const ResultPtr result(raw);
        if (st != SD_STATUS_OK)
        {
            r.message = statusText();
            r.error = mapStatus(st, r.message, Err::GenerationFailed);
            if (loseDevice(model, r.message))
            {
                State& s = state();
                std::lock_guard<std::mutex> lock(s.m);
                model.state = ModelState::Failed;
                model.error = r.message;
                return;
            }
        }
        if (job.cancel) break;
        if (st != SD_STATUS_OK) return;
        auto image = std::make_shared<Image>();
        if (!toImage(sd_result_get_image(result.get(), 0), *image)) { r.error = Err::GenerationFailed; r.message = "The library gave no image"; return; }
        r.width = image->width;
        r.height = image->height;
        r.images.push_back(std::move(image));
    }
    if (job.cancel) { r.error = Err::Cancelled; r.message = "Cancelled"; }
}

Result cancelled(const Job& job)
{
    Result r;
    r.job = job.id;
    r.error = Err::Cancelled;
    r.message = "Cancelled";
    r.seed = job.rq.seed;
    return r;
}

void runJob(const JobPtr& job)
{
    State& s = state();
    {
        std::lock_guard<std::mutex> lock(s.m);
        job->state = JobState::Running;
        job->started = nowSeconds();
        s.current = job;
    }
    Result r;
    try { generateImages(*job, r); }
    catch (const std::bad_alloc&) { r.error = Err::OutOfMemory; r.message = "Out of memory"; }
    catch (const OptionError& e) { r.error = Err::InvalidArgument; r.message = e.what(); }
    catch (const std::exception& e) { r.error = Err::GenerationFailed; r.message = e.what(); }
    r.job = job->id;
    r.seconds = nowSeconds() - job->started;
    r.samplingSeconds = job->sampling;
    if (r.error != Err::Ok) { fail(r.error, r.message); r.images.clear(); }
    {
        std::lock_guard<std::mutex> lock(s.m);
        job->state = JobState::None;
        s.current.reset();
        s.jobs.erase(job->id);
    }
    job->report = nullptr;
    if (job->done) job->done(r);
    job->done = nullptr;
}

// under State::m: stops what runs now
void stopActive(State& s)
{
    s.abort = true;
    if (s.active) sd_cancel_generation(s.active, SD_CANCEL_ALL);
}

void freeContext(const ModelPtr& m)
{
    if (m->ctx) { sd_ctx_free(m->ctx); m->ctx = nullptr; }
}

}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// What the GameMaker functions call
// ---------------------------------------------------------------------------------------------------------------------
std::string libraryVersion()
{
    std::string r = "stable-diffusion.cpp " GMSD_SDCPP ", ";
#if defined(GMSD_VULKAN)
    r += "Vulkan";
#elif defined(GMSD_METAL)
    r += "Metal";
#else
    r += "CPU only";
#endif
    return r;
}

void listDevices(std::function<void(std::vector<Device>)> done)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    push(s, { [done = std::move(done)] { done(devices()); } });
}

void setLog(int level, std::function<void(int, const std::string&)> f)
{
    Log& log = logState();
    std::lock_guard<std::mutex> lock(log.m);
    log.level = level;
    log.f = std::move(f);
}

// Weights are kept as they are in the file; the rest is working memory for the picture
double estimateMemory(double modelMegabytes, int width, int height) { return modelMegabytes * 1.05 + workingMemory(width, height); }

int modelLoad(const ModelConfig& config, std::function<void(const ModelEvent&)> done)
{
    State& s = state();
    auto m = std::make_shared<Model>();
    m->config = config;
    m->done = std::move(done);
    std::lock_guard<std::mutex> lock(s.m);
    m->id = s.nextModel++;
    s.models[m->id] = m;
    Task t{ [m] { runLoad(m); } };
    t.load = m->id;
    push(s, std::move(t));
    return m->id;
}

int modelFree(int id)
{
    State& s = state();
    std::vector<JobPtr> gone;
    std::function<void(const ModelEvent&)> loadDone;
    {
        std::lock_guard<std::mutex> lock(s.m);
        const auto it = s.models.find(id);
        if (it == s.models.end()) return fail(Err::InvalidHandle, "No model " + std::to_string(id));
        const ModelPtr m = it->second;
        s.models.erase(it);
        m->dead = true;
        for (auto q = s.queue.begin(); q != s.queue.end();)
        {
            const auto j = q->job ? s.jobs.find(q->job) : s.jobs.end();
            if (j != s.jobs.end() && j->second->model == m)
            {
                gone.push_back(j->second);
                s.jobs.erase(j);
                q = s.queue.erase(q);
            }
            else if (q->load == id) { loadDone = std::move(m->done); m->done = nullptr; q = s.queue.erase(q); }
            else ++q;
        }
        if (s.current && s.current->model == m) { s.current->cancel = true; stopActive(s); }
        if (s.loading == m) stopActive(s);
        push(s, { [m] { freeContext(m); } }, true);
    }
    if (loadDone)
    {
        ModelEvent e;
        e.model = id;
        e.error = Err::Cancelled;
        e.message = "The model was freed";
        loadDone(e);
    }
    for (const auto& j : gone) if (j->done) j->done(cancelled(*j));
    return 0;
}

ModelState modelState(int id)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.models.find(id);
    return it == s.models.end() ? ModelState::None : it->second->state;
}

bool modelInfo(int id, ModelInfo& out)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.models.find(id);
    if (it == s.models.end() || it->second->state != ModelState::Ready) return false;
    out = it->second->info;
    return true;
}

int modelUnload(int id)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.models.find(id);
    if (it == s.models.end()) return fail(Err::InvalidHandle, "No model " + std::to_string(id));
    const ModelPtr m = it->second;
    if (m->state == ModelState::Failed) return fail(Err::NotReady, "The model could not be loaded: " + m->error);
    push(s, { [m] { if (m->ctx) sd_dgl_ctx_unload_models(sd_ctx_get_dgl_ctx(m->ctx)); } });
    return 0;
}

int generate(int id, const Request& request, std::function<void(const Result&)> done, std::function<void(const Progress&)> progress)
{
    State& s = state();
    ModelPtr m;
    {
        std::lock_guard<std::mutex> lock(s.m);
        const auto it = s.models.find(id);
        if (it == s.models.end()) return fail(Err::InvalidHandle, "No model " + std::to_string(id));
        m = it->second;
        if (m->state == ModelState::Failed) return fail(Err::NotReady, "The model could not be loaded: " + m->error);
    }
    if (request.control && m->config.controlNet.empty()) return fail(Err::InvalidArgument, "control_image needs a model that was loaded with controlnet_path");
    if (request.preview == 2 && m->config.tinyDecoder.empty()) return fail(Err::InvalidArgument, "SDPreview.TinyDecoder needs a model that was loaded with tiny_decoder_path");
    auto job = std::make_shared<Job>();
    job->model = m;
    job->rq = request;
    job->done = std::move(done);
    job->report = std::move(progress);
    try { imageOptions(request, false); }           // names and ranges: say so now, not in a callback
    catch (const std::exception& e) { return fail(Err::InvalidArgument, e.what()); }
    std::lock_guard<std::mutex> lock(s.m);
    if (m->dead) return fail(Err::InvalidHandle, "No model " + std::to_string(id));
    job->id = s.nextJob++;
    job->progress.job = job->id;
    job->progress.stage = "queued";
    job->progress.imageCount = request.count;
    job->progress.steps = request.steps;
    s.jobs[job->id] = job;
    Task t{ [job] { runJob(job); } };
    t.job = job->id;
    push(s, std::move(t));
    return job->id;
}

int jobCancel(int id)
{
    State& s = state();
    JobPtr queued;
    {
        std::lock_guard<std::mutex> lock(s.m);
        const auto it = s.jobs.find(id);
        if (it == s.jobs.end()) return fail(Err::InvalidHandle, "No job " + std::to_string(id));
        const JobPtr job = it->second;
        job->cancel = true;
        const auto q = std::find_if(s.queue.begin(), s.queue.end(), [&](const Task& t) { return t.job == id; });
        if (q != s.queue.end())
        {
            s.queue.erase(q);
            s.jobs.erase(it);
            queued = job;
        }
        else if (s.current == job) stopActive(s);
    }
    if (queued && queued->done) queued->done(cancelled(*queued));
    return 0;
}

JobState jobState(int id)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.jobs.find(id);
    return it == s.jobs.end() ? JobState::None : it->second->state;
}

bool jobProgress(int id, Progress& out)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.jobs.find(id);
    if (it == s.jobs.end()) return false;
    out = it->second->progress;
    if (it->second->started > 0) out.seconds = nowSeconds() - it->second->started;
    return true;
}

bool jobPreview(int id, Image& out)
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    const auto it = s.jobs.find(id);
    if (it == s.jobs.end() || it->second->progress.previewSerial == 0) return false;
    out = it->second->preview;
    return true;
}

int jobCount()
{
    State& s = state();
    std::lock_guard<std::mutex> lock(s.m);
    return static_cast<int>(s.jobs.size());
}

void shutdown()
{
    State& s = state();
    std::vector<int> ids;
    {
        std::lock_guard<std::mutex> lock(s.m);
        for (const auto& m : s.models) ids.push_back(m.first);
    }
    for (const int id : ids) modelFree(id);
    std::thread t;
    bool ended = true;
    {
        std::unique_lock<std::mutex> lock(s.m);
        s.stop = true;
        s.wake.notify_all();
        // A graphics card finishes the step it is at. Longer than this means the driver hangs: the game may still close
        ended = s.idle.wait_for(lock, std::chrono::seconds(15), [&] { return !s.alive; });
        t = std::move(s.thread);
        s.thread = std::thread();
    }
    if (t.joinable()) { if (ended) t.join(); else t.detach(); }
}

}  // namespace gmsd
