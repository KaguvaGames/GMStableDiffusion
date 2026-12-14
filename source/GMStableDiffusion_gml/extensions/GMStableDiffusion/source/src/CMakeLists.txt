set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")
set(EXT_PUBLIC_HEADERS_TVOS "" CACHE STRING "not built")

# =============================================================================
# Sources: one engine (src/native) on every platform; iOS adds its Objective-C++ entry points.
#  sdg_engine.cpp is the only file that sees stable-diffusion.h, GMStableDiffusion_native.cpp the only one with extgen's
#  header: both use names that start with sd_.
# =============================================================================
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp")
if(APPLE AND CMAKE_OSX_SYSROOT MATCHES "iphone")
  file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm")
  list(APPEND TARGET_SRCS ${_IOS_SRCS})
  target_compile_definitions(${PROJECT_NAME} PRIVATE GMSD_IOS)
endif()
target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})

# Android 15+ devices may use 16 KB memory pages: NDK r27 still aligns shared libraries for 4 KB by default
if(ANDROID)
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
endif()
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")

# the pinned version, as tools/fetch_sdcpp.sh wrote it
file(STRINGS "${CMAKE_SOURCE_DIR}/third_party/sdcpp/.ref" _sdref LIMIT_COUNT 1)
string(SUBSTRING "${_sdref}" 0 7 _sdref)
target_compile_definitions(${PROJECT_NAME} PRIVATE GMSD_SDCPP="${_sdref}")

# The engine without GameMaker, for timings on the command line: -DGMSD_BENCH=ON, see tools/bench/bench.cpp
if(GMSD_BENCH)
  add_executable(gmsd_bench "${CMAKE_SOURCE_DIR}/../../../../../tools/bench/bench.cpp" "${SRC_DIR}/native/sdg_engine.cpp" "${SRC_DIR}/native/sdg_image.cpp" "${SRC_DIR}/native/sdg_system.cpp")
  target_include_directories(gmsd_bench PRIVATE "${SRC_DIR}/native")
  target_compile_definitions(gmsd_bench PRIVATE GMSD_SDCPP="${_sdref}")
  target_link_libraries(gmsd_bench PRIVATE ext_third_party)
endif()
