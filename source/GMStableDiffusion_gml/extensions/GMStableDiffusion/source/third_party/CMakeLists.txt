cmake_minimum_required(VERSION 3.19)

# =============================================================================
# third_party: stable-diffusion.cpp (MIT) with its ggml (MIT), compiled in. tools/fetch_sdcpp.sh downloads the pinned
# versions; they are not in the repository.
#
#  GMSD_VULKAN   graphics cards on Windows and Linux. Needs glslc at build time, nothing on the player's computer
#  GMSD_METAL    Apple's own graphics chips
#  Processor     AVX2 + FMA + F16C on x86-64 (checked at run time: sd_is_supported), NEON on ARM
# =============================================================================
set(GMSD_TP "${CMAKE_CURRENT_LIST_DIR}")
foreach(_need sdcpp ggml)
  if(NOT EXISTS "${GMSD_TP}/${_need}/CMakeLists.txt")
    message(FATAL_ERROR "[third_party] ${GMSD_TP}/${_need} is missing: run  bash tools/fetch_sdcpp.sh  first.")
  endif()
endforeach()

if(WIN32 OR (UNIX AND NOT APPLE AND NOT ANDROID))
  option(GMSD_VULKAN "Vulkan backend" ON)
else()
  option(GMSD_VULKAN "Vulkan backend" OFF)
endif()

enable_language(C)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_C_VISIBILITY_PRESET hidden)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CMAKE_VISIBILITY_INLINES_HIDDEN ON)

# ggml: static, no OpenMP (an extra runtime on every platform), the same instructions on every computer
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(BUILD_SHARED_LIBS OFF)
foreach(_off GGML_NATIVE GGML_OPENMP GGML_BLAS GGML_CCACHE GGML_BUILD_TESTS GGML_BUILD_EXAMPLES GGML_ALL_WARNINGS GGML_AVX512 GGML_AVX_VNNI)
  set(${_off} OFF CACHE BOOL "" FORCE)
endforeach()
set(_x86 OFF)
if(APPLE)
  if(CMAKE_OSX_ARCHITECTURES STREQUAL "x86_64")
    set(_x86 ON)
    set(CMAKE_SYSTEM_PROCESSOR x86_64)
    option(GMSD_METAL "Metal backend" OFF)     # ggml's Metal code is made for Apple's own graphics chips
  else()
    set(CMAKE_SYSTEM_PROCESSOR arm64)
    option(GMSD_METAL "Metal backend" ON)
  endif()
elseif(NOT ANDROID)
  set(_x86 ON)
endif()
set(GGML_METAL ${GMSD_METAL} CACHE BOOL "" FORCE)
set(GGML_METAL_EMBED_LIBRARY ${GMSD_METAL} CACHE BOOL "" FORCE)
set(SD_METAL ${GMSD_METAL} CACHE BOOL "" FORCE)
foreach(_on GGML_SSE42 GGML_AVX GGML_AVX2 GGML_BMI2 GGML_FMA GGML_F16C)
  set(${_on} ${_x86} CACHE BOOL "" FORCE)
endforeach()

if(ANDROID)
  set(GGML_CPU_ARM_ARCH "armv8.2-a+dotprod+fp16" CACHE STRING "" FORCE)     # checked at run time
endif()

# stable-diffusion.cpp
set(SD_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(SD_WEBP OFF CACHE BOOL "" FORCE)
set(SD_WEBM OFF CACHE BOOL "" FORCE)
set(SD_BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(SD_GGML_SOURCE_DIR "${GMSD_TP}/ggml" CACHE PATH "" FORCE)

if(GMSD_VULKAN)
  if(NOT EXISTS "${GMSD_TP}/vulkan-headers/include/vulkan/vulkan.hpp")
    message(FATAL_ERROR "[third_party] the Vulkan headers are missing: run  bash tools/fetch_sdcpp.sh  first.")
  endif()
  add_library(gmsd_vk_loader STATIC vk_loader/vk_loader.cpp)
  target_include_directories(gmsd_vk_loader PRIVATE "${GMSD_TP}/vulkan-headers/include")
  target_link_libraries(gmsd_vk_loader PRIVATE ${CMAKE_DL_LIBS})
  list(PREPEND CMAKE_MODULE_PATH "${GMSD_TP}/cmake")
  set(SPIRV-Headers_DIR "${GMSD_TP}/cmake" CACHE PATH "" FORCE)
endif()
set(SD_VULKAN ${GMSD_VULKAN} CACHE BOOL "" FORCE)
set(GGML_VULKAN ${GMSD_VULKAN} CACHE BOOL "" FORCE)

add_subdirectory(sdcpp EXCLUDE_FROM_ALL)

# C is only enabled in this folder: the extension itself (C++) must not inherit "needs C11"
set_property(TARGET stable-diffusion PROPERTY INTERFACE_COMPILE_FEATURES cxx_std_17)

add_library(ext_third_party INTERFACE)
target_link_libraries(ext_third_party INTERFACE stable-diffusion)
target_include_directories(ext_third_party SYSTEM INTERFACE "${GMSD_TP}/sdcpp/include" "${GMSD_TP}/sdcpp/thirdparty" "${GMSD_TP}/ggml/include")
if(GMSD_VULKAN)
  target_compile_definitions(ext_third_party INTERFACE GMSD_VULKAN)
endif()
if(GMSD_METAL)
  target_compile_definitions(ext_third_party INTERFACE GMSD_METAL)
endif()
if(APPLE AND NOT CMAKE_OSX_SYSROOT MATCHES "[Mm]ac[Oo][Ss]" AND CMAKE_OSX_SYSROOT)
  # a static library there: GameMaker's runner has other functions with these names
  set(_names -include "${GMSD_TP}/ios_zip_names.h")
  set_property(SOURCE "${GMSD_TP}/sdcpp/src/model_io/torch_zip_io.cpp" "${GMSD_TP}/sdcpp/src/model_loader.cpp" TARGET_DIRECTORY stable-diffusion APPEND PROPERTY COMPILE_OPTIONS ${_names})
  target_compile_options(zip PRIVATE ${_names})
endif()
if(ANDROID)
  # posix_madvise only exists from Android 6; madvise does the same and always did
  set_property(SOURCE "${GMSD_TP}/sdcpp/src/core/util.cpp" TARGET_DIRECTORY stable-diffusion APPEND PROPERTY COMPILE_DEFINITIONS POSIX_MADV_WILLNEED=MADV_WILLNEED posix_madvise=madvise)
  # starting another program (the library's ffmpeg video writer, never used here) needs Android 9: answer "not possible"
  set_property(SOURCE "${GMSD_TP}/sdcpp/src/dgl/ops/ffmpeg_process.cpp" TARGET_DIRECTORY stable-diffusion APPEND PROPERTY COMPILE_OPTIONS -include "${GMSD_TP}/android_no_spawn.h")
endif()
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_options(ext_third_party INTERFACE "-Wl,--no-undefined" "-Wl,--exclude-libs,ALL" "-Wl,-Bsymbolic")
  target_link_libraries(ext_third_party INTERFACE pthread dl m)
endif()
