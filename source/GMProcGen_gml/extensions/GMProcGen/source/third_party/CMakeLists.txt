cmake_minimum_required(VERSION 3.18)

# The vendored libraries (see README.txt in this folder) are header-only or are compiled straight into the extension by
# procgen_core_sources() (src/core/procgen_core.cmake), so there is nothing to build or link here.
add_library(ext_third_party INTERFACE)
