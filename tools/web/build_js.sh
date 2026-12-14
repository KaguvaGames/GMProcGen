#!/bin/bash
# Makes extensions/GMProcGen/GMProcGen.js, the extension's HTML5 file: compiles the C++ to WebAssembly on the Mac
# (tools/web/build_wasm.sh) and wraps it (tools/web/make_js.mjs). Run after changing the C++, the spec or the web layer.
# "js" as the argument: only wraps again, without compiling.
set -eu
cd "$(dirname "$0")/../.."
W=source/GMProcGen_gml/extensions/GMProcGen/source/out/web
if [ "${1:-}" != js ]; then
    bash tools/sync_mac.sh 'bash tools/web/build_wasm.sh'
    mkdir -p $W
    scp -q macmini:"~/Github/GMProcGen/$W/GMProcGen.wasm" $W/GMProcGen.wasm
fi
node tools/web/make_js.mjs
