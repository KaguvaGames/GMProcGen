#!/bin/bash
# Runs the tests of the C++ core as an iOS simulator process (no app, so GameMaker's runner is not involved) against
# tests/golden.txt. Uses its own simulator "gmprocgen_autotest_sim" and shuts it down afterwards.
export PATH=$HOME/tools/bin:$PATH
cd "$(dirname "$0")/../../source/GMProcGen_gml/extensions/GMProcGen/source"
SIM=gmprocgen_autotest_sim
cmake -S tests -B out/tests_ios -G Ninja -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphonesimulator -DCMAKE_OSX_ARCHITECTURES=arm64 \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 -DCMAKE_MACOSX_BUNDLE=OFF -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO > /dev/null
cmake --build out/tests_ios 2>&1 | grep -E "error|warning:|FAILED" | head -20
xcrun simctl list devices | grep -q "$SIM" || xcrun simctl create "$SIM" "iPhone 17e" > /dev/null
xcrun simctl bootstatus "$SIM" -b > /dev/null 2>&1
BIN=$(find out/tests_ios -type f -name pg_test | head -1)
xcrun simctl spawn "$SIM" "$PWD/$BIN" "$PWD/tests/golden.txt" 2>&1 | tail -6
xcrun simctl shutdown "$SIM"
