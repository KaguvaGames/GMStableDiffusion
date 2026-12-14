# Used instead of CMake's own FindVulkan: no Vulkan SDK needed.
#  - headers: third_party/vulkan-headers (tools/fetch_sdcpp.sh)
#  - the loader (vulkan-1.dll / libvulkan.so.1) is opened when the game runs, see vk_loader/vk_loader.cpp: a computer
#    without Vulkan still starts the game and uses the processor
#  - glslc (shader compiler, build time only): on PATH, or -DVulkan_GLSLC_EXECUTABLE / the GLSLC environment variable
if(NOT Vulkan_GLSLC_EXECUTABLE AND DEFINED ENV{GLSLC})
  set(Vulkan_GLSLC_EXECUTABLE "$ENV{GLSLC}" CACHE FILEPATH "glslc")
endif()
find_program(Vulkan_GLSLC_EXECUTABLE NAMES glslc HINTS ENV VULKAN_SDK PATH_SUFFIXES bin Bin)
if(NOT Vulkan_GLSLC_EXECUTABLE)
  message(FATAL_ERROR "[third_party] glslc not found. Install it (Ubuntu: apt install glslc; Windows: the Vulkan SDK, or the one in "
                      "the Android NDK's shader-tools) and put it on PATH or in the GLSLC environment variable. "
                      "Or build without Vulkan: -DGMSD_VULKAN=OFF")
endif()
if(NOT TARGET Vulkan::Vulkan)
  add_library(Vulkan::Vulkan INTERFACE IMPORTED GLOBAL)
  target_include_directories(Vulkan::Vulkan INTERFACE "${GMSD_TP}/vulkan-headers/include")
  target_link_libraries(Vulkan::Vulkan INTERFACE gmsd_vk_loader)
endif()
if(NOT TARGET Vulkan::glslc)
  add_executable(Vulkan::glslc IMPORTED GLOBAL)
  set_target_properties(Vulkan::glslc PROPERTIES IMPORTED_LOCATION "${Vulkan_GLSLC_EXECUTABLE}")
endif()
set(Vulkan_FOUND TRUE)
set(Vulkan_glslc_FOUND TRUE)
set(Vulkan_INCLUDE_DIRS "${GMSD_TP}/vulkan-headers/include")
set(Vulkan_LIBRARIES gmsd_vk_loader)
