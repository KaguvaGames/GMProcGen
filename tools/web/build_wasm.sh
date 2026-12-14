#!/bin/bash
# Mac (or Linux) with emscripten: compiles the extension's C++ (core, GML functions, extgen's wrappers: the same files
# as every other platform) to out/web/GMProcGen.wasm. make_js.mjs turns that into GMProcGen.js.
# Runs from tools/web/build_js.sh.
set -eu
cd "$(dirname "$0")/../../source/GMProcGen_gml/extensions/GMProcGen/source"
source "${EMSDK:-$HOME/tools/emsdk}/emsdk_env.sh" > /dev/null 2>&1
mkdir -p out/web/obj
EXPORTS=$(grep -oE "__EXT_NATIVE__[A-Za-z0-9_]+" code_gen/native/GMProcGenInternal_exports.h | sed 's/^/_/' | paste -sd, -)
# strict maths as in procgen_core.cmake: the same results as native code
FLAGS="-std=c++17 -O3 -fno-exceptions -fno-rtti -ffp-contract=off -fno-fast-math -fwrapv -DNDEBUG"
INC="-Icode_gen -Icode_gen/native -Isrc -Isrc/native -Isrc/core -isystem third_party/FastNoiseLite -isystem third_party/Clipper2/include -isystem third_party/earcut"
OBJ=""
for f in src/native/*.cpp src/core/*.cpp third_party/Clipper2/src/*.cpp code_gen/native/*.cpp code_gen/core/*.cpp; do
    o="out/web/obj/$(basename "$f" .cpp).o"
    em++ $FLAGS $INC -Wall -c "$f" -o "$o" &
    OBJ="$OBJ $o"
done
wait
em++ $FLAGS $OBJ --no-entry -sSTANDALONE_WASM -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sSTACK_SIZE=1MB \
    -sEXPORTED_FUNCTIONS="_malloc,_free,$EXPORTS" -o out/web/GMProcGen.wasm
ls -la out/web/GMProcGen.wasm; gzip -9c out/web/GMProcGen.wasm | wc -c
"$EMSDK/upstream/bin/wasm-dis" out/web/GMProcGen.wasm 2>/dev/null | grep "(import" || true
