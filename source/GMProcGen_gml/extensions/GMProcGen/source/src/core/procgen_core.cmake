# The GMProcGen C++ core (src/core) and the libraries it uses, for any CMake project:
#     include(<...>/src/core/procgen_core.cmake)
#     procgen_core_sources(my_target)
# The sources go straight into the target (a separate static library would be left out of an iOS .a).
set(PROCGEN_CORE_DIR "${CMAKE_CURRENT_LIST_DIR}")
get_filename_component(PROCGEN_THIRD_PARTY_DIR "${PROCGEN_CORE_DIR}/../../third_party" ABSOLUTE)

function(procgen_core_sources target)
  set(_core
    ${PROCGEN_CORE_DIR}/pg_common.cpp ${PROCGEN_CORE_DIR}/pg_math.cpp ${PROCGEN_CORE_DIR}/pg_noise.cpp
    ${PROCGEN_CORE_DIR}/pg_delaunay.cpp ${PROCGEN_CORE_DIR}/pg_points.cpp ${PROCGEN_CORE_DIR}/pg_shape.cpp
    ${PROCGEN_CORE_DIR}/pg_wfc.cpp ${PROCGEN_CORE_DIR}/pg_grid.cpp)
  set(_vendor
    ${PROCGEN_THIRD_PARTY_DIR}/Clipper2/src/clipper.engine.cpp ${PROCGEN_THIRD_PARTY_DIR}/Clipper2/src/clipper.offset.cpp)
  target_sources(${target} PRIVATE ${_core} ${_vendor})
  target_include_directories(${target} PRIVATE ${PROCGEN_CORE_DIR})
  target_include_directories(${target} SYSTEM PRIVATE
    ${PROCGEN_THIRD_PARTY_DIR}/FastNoiseLite ${PROCGEN_THIRD_PARTY_DIR}/Clipper2/include ${PROCGEN_THIRD_PARTY_DIR}/earcut)
  # The same seed gives the same result everywhere only with strict maths: no fused multiply-add, no fast-math, and
  # integers that wrap around.
  if(MSVC)
    target_compile_options(${target} PRIVATE /fp:precise)
    set_source_files_properties(${_vendor} PROPERTIES COMPILE_OPTIONS "/W1")
  else()
    target_compile_options(${target} PRIVATE -ffp-contract=off -fno-fast-math -fwrapv)
    set_source_files_properties(${_vendor} PROPERTIES COMPILE_OPTIONS "-w")
  endif()
endfunction()
