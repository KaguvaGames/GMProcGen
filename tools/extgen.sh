#!/bin/bash
# Runs extgen on the Mac mini and brings the generated files back. Run after every change of spec.gmidl.
set -e
cd "$(dirname "$0")/.."
bash tools/sync_mac.sh 'cd source/GMProcGen_gml/extensions/GMProcGen/source && ~/tools/extgen/extgen --config config.json && rm -rf out/build'
ssh macmini 'cd ~/Github/GMProcGen && tar cf - docs/extgen_docs.js source/GMProcGen_gml/scripts/GMProcGen_API source/GMProcGen_gml/scripts/ExtensionCore_api source/GMProcGen_gml/extensions/GMProcGen/GMProcGen.yy source/GMProcGen_gml/extensions/GMProcGen/AndroidSource/Java source/GMProcGen_gml/extensions/GMProcGen/source/{code_gen,cmake,CMakeLists.txt,CMakePresets.json,extgen.schema.json}' 2>/dev/null | tar xf -
perl tools/patch_extcore_web.pl source/GMProcGen_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
