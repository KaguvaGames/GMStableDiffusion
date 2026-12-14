# Builds glslc, the shader compiler that ggml's Vulkan code needs at build time, from source: no Vulkan SDK installer.
# The version matters: an old glslc leaves out the fast paths for newer graphics cards (cooperative matrix, integer dot
# product, bfloat16).
#     cmake -S tools/glslc -B build/glslc -DCMAKE_BUILD_TYPE=Release      (needs Python 3 and a C++ compiler)
#     cmake --build build/glslc --config Release --target glslc_exe
# Then put it in GLSLC:  build/glslc/shaderc/glslc/[Release/]glslc[.exe]
cmake_minimum_required(VERSION 3.22)
project(glslc_tool C CXX)
set(SHADERC v2025.3)
set(S "${CMAKE_BINARY_DIR}/src")

function(get owner_repo ref dir)
  if(NOT EXISTS "${S}/${dir}/CMakeLists.txt")
    message(STATUS "download ${owner_repo} ${ref}")
    file(DOWNLOAD "https://codeload.github.com/${owner_repo}/tar.gz/${ref}" "${S}/pack.tgz" STATUS st)
    list(GET st 0 code)
    if(code)
      message(FATAL_ERROR "download of ${owner_repo} failed: ${st}")
    endif()
    file(REMOVE_RECURSE "${S}/unpack")
    file(ARCHIVE_EXTRACT INPUT "${S}/pack.tgz" DESTINATION "${S}/unpack")
    file(GLOB one "${S}/unpack/*")
    get_filename_component(parent "${S}/${dir}" DIRECTORY)
    file(MAKE_DIRECTORY "${parent}")
    file(REMOVE_RECURSE "${S}/${dir}")
    file(RENAME "${one}" "${S}/${dir}")
  endif()
endfunction()

get(google/shaderc ${SHADERC} shaderc)
file(READ "${S}/shaderc/DEPS" deps)     # the exact versions this shaderc was tested with
foreach(d glslang spirv_tools spirv_headers)
  string(REGEX MATCH "'${d}_revision': '([0-9a-f]+)'" _ "${deps}")
  set(${d}_ref "${CMAKE_MATCH_1}")
endforeach()
get(KhronosGroup/glslang ${glslang_ref} shaderc/third_party/glslang)
get(KhronosGroup/SPIRV-Tools ${spirv_tools_ref} shaderc/third_party/spirv-tools)
get(KhronosGroup/SPIRV-Headers ${spirv_headers_ref} shaderc/third_party/spirv-headers)

foreach(o SHADERC_SKIP_TESTS SHADERC_SKIP_EXAMPLES SHADERC_SKIP_COPYRIGHT_CHECK SPIRV_SKIP_TESTS)
  set(${o} ON CACHE BOOL "" FORCE)
endforeach()
set(SPIRV_WERROR OFF CACHE BOOL "" FORCE)
add_subdirectory("${S}/shaderc" shaderc EXCLUDE_FROM_ALL)
