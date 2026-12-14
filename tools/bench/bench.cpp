// The engine without GameMaker: devices, loading, timings, memory, images. Built with -DGMSD_BENCH=ON.
//     gmsd_bench model=<file> [device=auto] [steps=1] [cfg=1] [size=512] [count=1] [seed=42] [prompt=...] [out=<folder>/name]
//                [taesd=<file>] [lora=<file>] [vram=<MB>] [ram=<MB>] [threads=n] [cancel=<seconds>] [preview=0..2] [sampler=...]
//                [control=<file>] [init=1 | init=2 strength=0.7] [warm=1] [check=1] [log=2] [twice=1] [keep=0]
#include "sdg_engine.h"

#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <map>
#include <string>
#include <thread>

using namespace gmsd;

int main(int argc, char** argv)
{
    std::map<std::string, std::string> a = { { "device", "auto" }, { "size", "512" }, { "count", "1" }, { "seed", "42" }, { "prompt", "a red potion bottle, game icon, white background" },
        { "warm", "1" }, { "check", "1" }, { "log", "2" }, { "cfg", "1" }, { "steps", "1" }, { "preview", "0" } };
    for (int i = 1; i < argc; i++)
    {
        const std::string s = argv[i];
        const auto n = s.find('=');
        if (n != std::string::npos) a[s.substr(0, n)] = s.substr(n + 1);
    }
    const auto num = [&](const char* k) { return std::atof(a[k].c_str()); };
    setLog(static_cast<int>(num("log")), [](int l, const std::string& t) { std::printf("  [%d] %s\n", l, t.c_str()); });
    std::printf("%s, processor ok: %d\n", libraryVersion().c_str(), cpuSupported());
    std::atomic<bool> go{ false };
    const auto wait = [&] { while (!go) std::this_thread::sleep_for(std::chrono::milliseconds(5)); go = false; };
    listDevices([&](const std::vector<Device>& l) {
        for (const auto& d : l) std::printf("device %s: %s, type %d, %.0f of %.0f MB free\n", d.name.c_str(), d.description.c_str(), d.type, d.free, d.total);
        go = true;
    });
    wait();
    std::setvbuf(stdout, nullptr, _IONBF, 0);       // a crash must not eat the last lines
    const auto mem = [](const char* when) { const Memory m = memory(); std::printf("memory %s: game %.0f, available %.0f of %.0f MB\n", when, m.game, m.available, m.total); };
    mem("start");
    if (a["model"].empty()) { shutdown(); return 0; }
    ModelConfig c;
    c.path = a["model"]; c.tinyDecoder = a["taesd"]; c.controlNet = a["control"]; c.device = a["device"];
    c.threads = static_cast<int>(num("threads")); c.maxVram = num("vram"); c.maxRam = num("ram"); c.warmUp = num("warm") != 0; c.checkMemory = num("check") != 0; c.keepInRam = num("keep") != 0; if (!a["flash"].empty()) c.flashAttention = static_cast<int>(num("flash"));
    bool good = false;
    const int model = modelLoad(c, [&](const ModelEvent& e) {
        std::printf("load: %d %s | %s on %s (%s), %d threads, %.0f MB, %.2f s\n", static_cast<int>(e.error), e.message.c_str(), e.info.family.c_str(), e.info.device.c_str(),
            e.info.deviceDescription.c_str(), e.info.threads, e.info.fileSize, e.info.loadSeconds);
        good = e.error == Err::Ok;
        go = true;
    });
    wait();
    mem("loaded");
    double peak = 0;
    std::atomic<bool> watch{ true };
    std::thread w([&] { while (watch) { peak = std::max(peak, memory().game); std::this_thread::sleep_for(std::chrono::milliseconds(50)); } });
    ImagePtr last;
    for (int run = 0; good && run < (num("twice") != 0 ? 2 : 1); run++)
    {
        Request r;
        r.prompt = a["prompt"]; r.negative = a["negative"]; r.sampler = a["sampler"]; r.width = r.height = static_cast<int>(num("size")); r.steps = static_cast<int>(num("steps")); r.cfg = num("cfg");
        r.count = static_cast<int>(num("count")); r.seed = std::atoll(a["seed"].c_str()); r.preview = static_cast<int>(num("preview"));
        if (!a["lora"].empty()) r.loras.emplace_back(a["lora"], 1.0f);
        if (num("init") == 1) r.init = last;
        if (num("init") == 2)       // the demo's sketch: a red bottle with black lines
        {
            auto im = std::make_shared<Image>();
            im->width = r.width; im->height = r.height;
            im->rgba.assign(static_cast<std::size_t>(r.width) * static_cast<std::size_t>(r.height) * 4, 255);
            const auto blob = [&](double x1, double y1, double y2, double d, int cr, int cg, int cb) {
                const double k = r.width / 512.0;
                for (int y = 0; y < r.height; y++) for (int x = 0; x < r.width; x++)
                {
                    const double dy = y / k < y1 ? y / k - y1 : y / k > y2 ? y / k - y2 : 0.0, dx = x / k - x1;
                    if (dx * dx + dy * dy > d * d / 4) continue;
                    std::uint8_t* p = &im->rgba[(static_cast<std::size_t>(y) * static_cast<std::size_t>(r.width) + static_cast<std::size_t>(x)) * 4];
                    p[0] = static_cast<std::uint8_t>(cr); p[1] = static_cast<std::uint8_t>(cg); p[2] = static_cast<std::uint8_t>(cb);
                }
            };
            blob(256, 330, 330, 270, 0, 0, 0); blob(256, 330, 330, 246, 214, 40, 40);
            blob(256, 130, 220, 96, 0, 0, 0); blob(256, 130, 225, 74, 128, 128, 128); blob(256, 84, 96, 80, 130, 80, 40);
            if (!a["control"].empty())      // white lines on black, as the canny ControlNet wants them
            {
                im->rgba.assign(im->rgba.size(), 0);
                blob(256, 330, 330, 270, 255, 255, 255); blob(256, 130, 220, 96, 255, 255, 255);
                blob(256, 330, 330, 264, 0, 0, 0); blob(256, 130, 220, 90, 0, 0, 0);
                for (std::size_t i = 3; i < im->rgba.size(); i += 4) im->rgba[i] = 255;
                r.control = im;
            }
            else r.init = im;
            r.strength = static_cast<float>(num("strength"));
        }
        if (num("init") == 3)       // the autotest's inpainting: a blue disc, only its middle may change
        {
            auto im = std::make_shared<Image>(), mask = std::make_shared<Image>();
            im->width = mask->width = r.width; im->height = mask->height = r.height;
            im->rgba.assign(static_cast<std::size_t>(r.width) * static_cast<std::size_t>(r.height) * 4, 255);
            mask->rgba = im->rgba;
            for (int y = 0; y < r.height; y++) for (int x = 0; x < r.width; x++)
            {
                const std::size_t at = (static_cast<std::size_t>(y) * static_cast<std::size_t>(r.width) + static_cast<std::size_t>(x)) * 4;
                const double dx = (x + 0.5) / r.width - 0.5, dy = (y + 0.5) / r.height - 0.5;
                const bool in = std::abs(dx) < 0.25 && std::abs(dy) < 0.25, disc = dx * dx + dy * dy < 0.09;
                const std::uint8_t c[3] = { 40, 90, 220 };
                for (std::size_t i = 0; i < 3; i++) { im->rgba[at + i] = disc ? c[i] : 250; mask->rgba[at + i] = in ? 255 : 0; }
            }
            r.init = im; r.mask = mask; r.strength = static_cast<float>(num("strength"));
        }
        const int job = generate(model, r, [&](const Result& x) {
            std::printf("result: %d %s | %d images %dx%d, seed %lld, %.2f s, sampling %.2f s\n", static_cast<int>(x.error), x.message.c_str(), static_cast<int>(x.images.size()), x.width, x.height,
                static_cast<long long>(x.seed), x.seconds, x.samplingSeconds);
            int n = 0;
            for (const auto& im : x.images)
            {
                const Stats s = imageStats(*im);
                std::printf("  mean %.1f %.1f %.1f, deviation %.1f, detail %.2f, checksum %lld\n", s.r, s.g, s.b, s.deviation, s.detail, static_cast<long long>(s.checksum));
                last = im;
                if (!a["out"].empty()) savePng(*im, a["out"] + "_" + std::to_string(run) + "_" + std::to_string(n++) + ".png");
            }
            go = true;
        }, [](const Progress& p) { std::printf("  %s %d/%d %.0f%% %.2f s, step %.2f s, preview %d %dx%d\n", p.stage.c_str(), p.step, p.steps, p.progress * 100, p.seconds, p.stepSeconds, p.previewSerial, p.previewWidth, p.previewHeight); });
        if (job < 0) { std::printf("refused: %d %s\n", job, lastError().c_str()); break; }
        if (num("cancel") > 0)
        {
            std::this_thread::sleep_for(std::chrono::milliseconds(static_cast<int>(num("cancel") * 1000)));
            const double t = nowSeconds();
            jobCancel(job);
            wait();
            std::printf("cancelled after %.3f s\n", nowSeconds() - t);
        }
        else wait();
        mem("after the image");
    }
    watch = false;
    w.join();
    std::printf("highest use: %.0f MB\n", peak);
    modelFree(model);
    const double t = nowSeconds();
    shutdown();
    std::printf("shutdown %.2f s\n", nowSeconds() - t);
    mem("end");
    return 0;
}
