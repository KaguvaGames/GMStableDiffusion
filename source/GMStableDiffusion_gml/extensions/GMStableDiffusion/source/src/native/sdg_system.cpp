// Errors, files, memory and the processor
#include "sdg_engine.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <filesystem>
#include <mutex>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <psapi.h>
#elif defined(__APPLE__)
#include <TargetConditionals.h>
#include <mach/mach.h>
#include <pthread.h>
#include <sys/sysctl.h>
#if TARGET_OS_IPHONE
#include <os/proc.h>
#endif
#else
#include <cstdio>
#include <cstring>
#include <sched.h>
#include <sys/resource.h>
#if defined(__ANDROID__)
#include <asm/hwcap.h>
#include <sys/auxv.h>
#endif
#include <sys/syscall.h>
#include <unistd.h>
#endif

#if defined(_MSC_VER) && defined(_M_X64)
#include <intrin.h>
#endif

namespace fs = std::filesystem;

namespace gmsd {

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------
static std::mutex g_errorMutex;
static std::string& errorText() { static auto* s = new std::string; return *s; }

int fail(Err e, const std::string& message)
{
    std::lock_guard<std::mutex> lock(g_errorMutex);
    errorText() = message;
    return static_cast<int>(e);
}

std::string lastError()
{
    std::lock_guard<std::mutex> lock(g_errorMutex);
    return errorText();
}

double nowSeconds() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// ---------------------------------------------------------------------------------------------------------------------
// Files
// ---------------------------------------------------------------------------------------------------------------------
static std::mutex g_pathMutex;
static std::string g_save, g_included;

static bool exists(const std::string& p)
{
    std::error_code ec;
    return fs::is_regular_file(fs::u8path(p), ec);
}

static std::string withSlash(std::string_view s)
{
    std::string r(s);
    if (!r.empty() && r.back() != '/' && r.back() != '\\') r += '/';
    return r;
}

void setFolders(std::string_view save, std::string_view included)
{
    std::lock_guard<std::mutex> lock(g_pathMutex);
    g_save = withSlash(save);
    g_included = withSlash(included);
}

static bool isAbsolute(std::string_view p)
{
    if (p.empty()) return false;
    if (p[0] == '/' || p[0] == '\\') return true;
    return p.size() > 2 && std::isalpha(static_cast<unsigned char>(p[0])) && p[1] == ':';
}

std::string normalPath(const std::string& path)
{
    if (path.empty()) return path;
    // the library asks for a file by its real place: /sdcard is a link on Android, /tmp on a Mac
    std::error_code error;
    fs::path real = fs::weakly_canonical(fs::u8path(path), error);
    if (error) real = fs::u8path(path).lexically_normal();
    return real.make_preferred().u8string();
}

static std::string findInput(std::string_view path)
{
    const std::string p(path);
    if (p.empty()) return {};
    if (isAbsolute(p)) return exists(p) ? p : std::string();
    std::lock_guard<std::mutex> lock(g_pathMutex);
    if (exists(g_save + p)) return g_save + p;
    if (exists(g_included + p)) return g_included + p;
    // GameMaker stores included files in lower case on macOS and Linux
    std::string low = p;
    std::transform(low.begin(), low.end(), low.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    if (exists(g_included + low)) return g_included + low;
    return {};
}

std::string resolveInput(std::string_view path) { return normalPath(findInput(path)); }

std::string resolveOutput(std::string_view path)
{
    std::string p(path);
    if (p.empty()) return {};
    if (!isAbsolute(p))
    {
        std::lock_guard<std::mutex> lock(g_pathMutex);
        p = g_save + p;
    }
    std::error_code ec;
    const auto parent = fs::u8path(p).parent_path();
    if (!parent.empty()) fs::create_directories(parent, ec);
    return p;
}

double fileMegabytes(const std::string& path)
{
    std::error_code ec;
    const auto n = path.empty() ? 0 : fs::file_size(fs::u8path(path), ec);
    return ec ? 0.0 : static_cast<double>(n) / 1048576.0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Memory
// ---------------------------------------------------------------------------------------------------------------------
Memory memory()
{
    constexpr double mb = 1048576.0;
    Memory m;
#if defined(_WIN32)
    MEMORYSTATUSEX s = {};
    s.dwLength = sizeof s;
    if (GlobalMemoryStatusEx(&s))
    {
        m.total = static_cast<double>(s.ullTotalPhys) / mb;
        // what can still be promised to programs may be less than what is free
        m.available = static_cast<double>(std::min(s.ullAvailPhys, s.ullAvailPageFile)) / mb;
    }
    PROCESS_MEMORY_COUNTERS_EX c = {};
    if (K32GetProcessMemoryInfo(GetCurrentProcess(), reinterpret_cast<PROCESS_MEMORY_COUNTERS*>(&c), sizeof c)) m.game = static_cast<double>(c.PrivateUsage) / mb;
#elif defined(__APPLE__)
    std::uint64_t total = 0;
    std::size_t size = sizeof total;
    if (sysctlbyname("hw.memsize", &total, &size, nullptr, 0) == 0) m.total = static_cast<double>(total) / mb;
#if TARGET_OS_IPHONE && !TARGET_OS_SIMULATOR
    m.available = static_cast<double>(os_proc_available_memory()) / mb;
#else
    vm_statistics64_data_t v = {};
    mach_msg_type_number_t n = HOST_VM_INFO64_COUNT;
    if (host_statistics64(mach_host_self(), HOST_VM_INFO64, reinterpret_cast<host_info64_t>(&v), &n) == KERN_SUCCESS)
    {
        // pages of files and idle programs are given up before anything is swapped
        const double pages = static_cast<double>(v.free_count) + static_cast<double>(v.inactive_count) + static_cast<double>(v.purgeable_count);
        m.available = pages * static_cast<double>(vm_kernel_page_size) / mb;
    }
#endif
    task_vm_info_data_t t = {};
    mach_msg_type_number_t tn = TASK_VM_INFO_COUNT;
    if (task_info(mach_task_self(), TASK_VM_INFO, reinterpret_cast<task_info_t>(&t), &tn) == KERN_SUCCESS) m.game = static_cast<double>(t.phys_footprint) / mb;
#else
    if (FILE* f = std::fopen("/proc/meminfo", "r"))
    {
        char line[256];
        unsigned long long kb = 0;
        while (std::fgets(line, sizeof line, f))
        {
            if (std::sscanf(line, "MemTotal: %llu", &kb) == 1) m.total = static_cast<double>(kb) / 1024.0;
            else if (std::sscanf(line, "MemAvailable: %llu", &kb) == 1) m.available = static_cast<double>(kb) / 1024.0;
        }
        std::fclose(f);
    }
    if (FILE* f = std::fopen("/proc/self/status", "r"))
    {
        // with what was moved out: Android compresses the memory of a game that is short of it
        char line[256];
        unsigned long long kb = 0;
        while (std::fgets(line, sizeof line, f))
            if (std::sscanf(line, "VmRSS: %llu", &kb) == 1 || std::sscanf(line, "VmSwap: %llu", &kb) == 1) m.game += static_cast<double>(kb) / 1024.0;
        std::fclose(f);
    }
#endif
    return m;
}

// ---------------------------------------------------------------------------------------------------------------------
// Processor
// ---------------------------------------------------------------------------------------------------------------------
#if defined(_MSC_VER) && defined(_M_X64)
static bool detectCpu()
{
    int r[4] = {};
    __cpuid(r, 0);
    if (r[0] < 7) return false;
    __cpuid(r, 1);
    const bool fma = (r[2] >> 12) & 1, osxsave = (r[2] >> 27) & 1, avx = (r[2] >> 28) & 1, f16c = (r[2] >> 29) & 1;
    if (!fma || !osxsave || !avx || !f16c || (_xgetbv(0) & 6) != 6) return false;
    __cpuidex(r, 7, 0);
    return ((r[1] >> 5) & 1) && ((r[1] >> 8) & 1);      // AVX2, BMI2
}
#elif defined(__x86_64__)
static bool detectCpu()
{
    __builtin_cpu_init();
    unsigned a = 1, b = 0, c = 0, d = 0;
    __asm__("cpuid" : "+a"(a), "=b"(b), "+c"(c), "=d"(d));
    return __builtin_cpu_supports("avx2") && __builtin_cpu_supports("fma") && __builtin_cpu_supports("bmi2") && ((c >> 29) & 1);
}
#elif defined(__ANDROID__)
// the library is built for ARMv8.2 with the dot product and half floats: phones from about 2018 on
static bool detectCpu()
{
    const unsigned long caps = getauxval(AT_HWCAP);
    return (caps & HWCAP_ASIMDDP) && (caps & HWCAP_ASIMDHP) && (caps & HWCAP_FPHP);
}
#else
static bool detectCpu() { return true; }
#endif

bool cpuSupported()
{
    static const bool ok = detectCpu();
    return ok;
}

void lowerThreadPriority()
{
#if defined(_WIN32)
    SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_BELOW_NORMAL);
#elif defined(__APPLE__)
    // The class of the threads ggml starts: below the game's own (user interactive). With a lower one this thread lands
    // on a small core and all the others wait for it
    pthread_set_qos_class_self_np(QOS_CLASS_DEFAULT, 0);
#else
    setpriority(PRIO_PROCESS, static_cast<id_t>(syscall(SYS_gettid)), 10);     // threads it starts inherit this
#endif
}

}  // namespace gmsd
