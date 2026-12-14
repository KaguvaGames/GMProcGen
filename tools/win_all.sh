#!/bin/bash
# Builds GMProcGen.dll on the Windows PC, brings it here, then runs the demo's autotest there and its screenshots back to _dl/.
cd "$(dirname "$0")/.."
bash tools/sync_win.sh pg_build.ps1 | grep -iE "error|warning|FAILED|GMProcGen.dll "
scp -q windowspc:C:/gmx/procgen/GMProcGen/source/GMProcGen_gml/extensions/GMProcGen/GMProcGen.dll source/GMProcGen_gml/extensions/GMProcGen/ 2>/dev/null
bash tools/sync_win.sh pg_task.ps1 > _dl/win.log 2>&1
scp -q 'windowspc:C:/gmx/procgen/work/out/gmprocgen_autotest_*' _dl/ 2>/dev/null
grep -v "^PASS\|^SUM" _dl/win.log
