#!/bin/bash
# Builds and runs the tests of the C++ core on the Mac: native, and as WebAssembly with "wasm" (needs ~/tools/emsdk).
# Usage (on the Mac, in the repo): bash tools/mac_test.sh [native|wasm|x86]
export PATH=$HOME/tools/bin:$PATH
cd "$(dirname "$0")/../source/GMProcGen_gml/extensions/GMProcGen/source"
case "${1:-native}" in
    native) cmake -S tests -B out/tests -G Ninja > /dev/null ;;
    x86) cmake -S tests -B out/tests_x86 -G Ninja -DCMAKE_OSX_ARCHITECTURES=x86_64 > /dev/null ;;
    wasm) source ~/tools/emsdk/emsdk_env.sh > /dev/null 2>&1; emcmake cmake -S tests -B out/tests_wasm -G Ninja > /dev/null ;;
esac
D=out/tests; [ "$1" = wasm ] && D=out/tests_wasm; [ "$1" = x86 ] && D=out/tests_x86
cmake --build $D 2>&1 | grep -E "error|warning|note:|FAILED" | head -40
shift
if [ -f $D/pg_test.js ]; then node=$(ls -d ~/tools/emsdk/node/*/bin/node | tail -1); $node $D/pg_test.js tests/golden.txt "$@"; else $D/pg_test tests/golden.txt "$@"; fi
