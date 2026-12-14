// GMStableDiffusion: the engine behind the GameMaker functions. Knows neither extgen's types nor (in this header)
// stable-diffusion.cpp's: both declare names that start with sd_.
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#define GMSD_VERSION "1.0.0"

namespace gmsd {

// The numbers of SDError in spec.gmidl
enum class Err : int
{
    Ok = 0, InvalidHandle = -1, InvalidArgument = -2, NotFound = -3, LoadFailed = -4, OutOfMemory = -5, GenerationFailed = -6,
    Cancelled = -7, NotReady = -8, BufferTooSmall = -9, UnsupportedModel = -10, UnsupportedCpu = -11, Unsupported = -12, DeviceNotFound = -13
};

// Stores the text for sd_last_error and returns the error as a number
int fail(Err e, const std::string& message);
std::string lastError();

double nowSeconds();                                // a clock that never goes back

// ----- files ---------------------------------------------------------------------------------------------------------
void setFolders(std::string_view save, std::string_view included);
std::string normalPath(const std::string& path);                // one spelling per file: no "..", no links, one kind of slash
std::string resolveInput(std::string_view path);    // "" when there is no such file
std::string resolveOutput(std::string_view path);   // an absolute path; its folder is created
double fileMegabytes(const std::string& path);

// ----- the computer --------------------------------------------------------------------------------------------------
struct Memory { double total = 0, available = 0, game = 0; };   // MB
Memory memory();
bool cpuSupported();
void lowerThreadPriority();                         // of the calling thread

// ----- images --------------------------------------------------------------------------------------------------------
struct Image
{
    int width = 0, height = 0;
    std::vector<std::uint8_t> rgba;
};
using ImagePtr = std::shared_ptr<Image>;

struct Stats { double r = 0, g = 0, b = 0, a = 0, deviation = 0, detail = 0; std::int64_t checksum = 0; };
Stats imageStats(const Image& im);
Image resizeImage(const Image& im, int width, int height);
int removeBackground(Image& im, double tolerance);
bool savePng(const Image& im, const std::string& path);

// ----- models --------------------------------------------------------------------------------------------------------
struct Device { std::string name, description; int type = 0; double total = 0, free = 0; };   // type: SDDeviceType

struct ModelConfig
{
    std::string path, diffusion, vae, clipL, clipG, t5xxl, llm, tinyDecoder, controlNet;       // absolute
    std::string device = "auto";
    int threads = 0;                                // 0 = automatic
    double maxVram = 0, maxRam = 0;                 // MB, 0 = automatic
    bool keepInRam = false, checkMemory = true, warmUp = true, tinyPreviewOnly = false;
    int flashAttention = -1;                        // -1 = automatic
};

struct ModelInfo
{
    std::string path, family, device, deviceDescription;
    int threads = 0;
    double fileSize = 0, loadSeconds = 0;
    bool tinyDecoder = false, controlNet = false;
};

struct ModelEvent { Err error = Err::Ok; std::string message; int model = 0; ModelInfo info; };
enum class ModelState { None, Loading, Ready, Failed };

// ----- jobs ----------------------------------------------------------------------------------------------------------
struct Request
{
    std::string prompt, negative, sampler, scheduler;
    int width = 0, height = 0, steps = 0, count = 1, clipSkip = 0, preview = 0, previewInterval = 1;
    double cfg = -1, distilled = -1, strength = 0.75, controlStrength = 0.9;
    std::int64_t seed = 0;
    ImagePtr init, mask, control;
    std::vector<std::pair<std::string, float>> loras;
    bool tileX = false, tileY = false, tiledDecoding = false;
};

struct Progress
{
    int job = 0;
    std::string stage;
    int step = 0, steps = 0, imageIndex = 0, imageCount = 1;
    double progress = 0, seconds = 0, stepSeconds = 0;
    int previewSerial = 0, previewWidth = 0, previewHeight = 0;
};

struct Result
{
    Err error = Err::Ok;
    std::string message;
    int job = 0;
    std::vector<ImagePtr> images;
    std::int64_t seed = 0;
    int width = 0, height = 0;
    double seconds = 0, samplingSeconds = 0;
};
enum class JobState { None, Queued, Running };

std::string libraryVersion();                       // "stable-diffusion.cpp 86b6201, Vulkan"
// The callbacks run on the worker thread (or inside cancel and free, for jobs that never started)
void listDevices(std::function<void(std::vector<Device>)> done);
void setLog(int level, std::function<void(int, const std::string&)> log);      // empty = off

int modelLoad(const ModelConfig& config, std::function<void(const ModelEvent&)> done);      // handle or SDError
int modelFree(int model);
ModelState modelState(int model);
bool modelInfo(int model, ModelInfo& out);
int modelUnload(int model);
double estimateMemory(double modelMegabytes, int width, int height);

int generate(int model, const Request& request, std::function<void(const Result&)> done, std::function<void(const Progress&)> progress);
int jobCancel(int job);
JobState jobState(int job);
bool jobProgress(int job, Progress& out);
bool jobPreview(int job, Image& out);
int jobCount();

void shutdown();

}  // namespace gmsd
