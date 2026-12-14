# ggml-vulkan asks for the SPIRV-Headers package: the copy of tools/fetch_sdcpp.sh
if(NOT TARGET SPIRV-Headers::SPIRV-Headers)
  add_library(SPIRV-Headers::SPIRV-Headers INTERFACE IMPORTED GLOBAL)
  target_include_directories(SPIRV-Headers::SPIRV-Headers INTERFACE "${GMSD_TP}/spirv-headers/include")
endif()
include_directories("${GMSD_TP}/spirv-headers/include")
set(SPIRV-Headers_FOUND TRUE)
