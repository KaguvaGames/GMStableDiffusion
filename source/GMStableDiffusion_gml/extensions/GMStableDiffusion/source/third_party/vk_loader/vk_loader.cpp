// The few Vulkan functions ggml links directly, found when they are first needed instead of when the library loads.
// Without this a computer that has no Vulkan driver could not load the extension at all.
#define VK_NO_PROTOTYPES
#include <vulkan/vulkan_core.h>

#include <mutex>

#if defined(_WIN32)
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#else
#include <dlfcn.h>
#endif

namespace {
PFN_vkGetInstanceProcAddr g_get = nullptr;

PFN_vkGetInstanceProcAddr loader()
{
    static std::once_flag once;
    std::call_once(once, [] {
#if defined(_WIN32)
        if (HMODULE lib = LoadLibraryExW(L"vulkan-1.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32))
            g_get = reinterpret_cast<PFN_vkGetInstanceProcAddr>(reinterpret_cast<void*>(GetProcAddress(lib, "vkGetInstanceProcAddr")));
#else
        void* lib = dlopen("libvulkan.so.1", RTLD_NOW | RTLD_LOCAL);
        if (!lib) lib = dlopen("libvulkan.so", RTLD_NOW | RTLD_LOCAL);
        if (lib) g_get = reinterpret_cast<PFN_vkGetInstanceProcAddr>(dlsym(lib, "vkGetInstanceProcAddr"));
#endif
    });
    return g_get;
}

// No driver: the calls ggml makes to look for one say so, and it goes on without Vulkan
VKAPI_ATTR VkResult VKAPI_CALL noVersion(uint32_t*) { return VK_ERROR_INCOMPATIBLE_DRIVER; }
VKAPI_ATTR VkResult VKAPI_CALL noExtensions(const char*, uint32_t*, VkExtensionProperties*) { return VK_ERROR_INCOMPATIBLE_DRIVER; }
VKAPI_ATTR VkResult VKAPI_CALL noLayers(uint32_t*, VkLayerProperties*) { return VK_ERROR_INCOMPATIBLE_DRIVER; }
VKAPI_ATTR VkResult VKAPI_CALL noInstance(const VkInstanceCreateInfo*, const VkAllocationCallbacks*, VkInstance*) { return VK_ERROR_INCOMPATIBLE_DRIVER; }

bool same(const char* a, const char* b)
{
    while (*a && *a == *b) { a++; b++; }
    return *a == *b;
}

template <class F> PFN_vkVoidFunction cast(F* f) { return reinterpret_cast<PFN_vkVoidFunction>(f); }

VkInstance g_instance = VK_NULL_HANDLE;
}  // namespace

extern "C" {

VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL vkGetInstanceProcAddr(VkInstance instance, const char* name)
{
    if (PFN_vkGetInstanceProcAddr get = loader())
    {
        if (instance) g_instance = instance;
        return get(instance, name);
    }
    if (same(name, "vkEnumerateInstanceVersion")) return cast(noVersion);
    if (same(name, "vkEnumerateInstanceExtensionProperties")) return cast(noExtensions);
    if (same(name, "vkEnumerateInstanceLayerProperties")) return cast(noLayers);
    if (same(name, "vkCreateInstance")) return cast(noInstance);
    return nullptr;
}

VKAPI_ATTR PFN_vkVoidFunction VKAPI_CALL vkGetDeviceProcAddr(VkDevice device, const char* name)
{
    static const auto f = reinterpret_cast<PFN_vkGetDeviceProcAddr>(vkGetInstanceProcAddr(g_instance, "vkGetDeviceProcAddr"));
    return f ? f(device, name) : nullptr;
}

VKAPI_ATTR void VKAPI_CALL vkGetPhysicalDeviceFeatures2(VkPhysicalDevice device, VkPhysicalDeviceFeatures2* features)
{
    static const auto f = reinterpret_cast<PFN_vkGetPhysicalDeviceFeatures2>(vkGetInstanceProcAddr(g_instance, "vkGetPhysicalDeviceFeatures2"));
    if (f) f(device, features);
}

VKAPI_ATTR void VKAPI_CALL vkCmdCopyBuffer(VkCommandBuffer commands, VkBuffer from, VkBuffer to, uint32_t count, const VkBufferCopy* regions)
{
    static const auto f = reinterpret_cast<PFN_vkCmdCopyBuffer>(vkGetInstanceProcAddr(g_instance, "vkCmdCopyBuffer"));
    if (f) f(commands, from, to, count, regions);
}

}  // extern "C"
