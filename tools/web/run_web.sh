#!/bin/bash
# Builds the GMProcGen demo for HTML5 (Igor, config Autotest), serves it and runs the autotest in headless Edge:
# plan_autotest.json. Laptop (Windows, Git Bash):  bash tools/web/run_web.sh [work folder]
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-$LOCALAPPDATA/Temp/gmx_gmprocgen_web}"
WIN_WORK="$(cygpath -w "$WORK")"
mkdir -p "$WORK"
[ "${JS:-}" = keep ] || bash "$ROOT/tools/web/build_js.sh"   # JS=keep: use the GMProcGen.js that is there
echo "== build"
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$ROOT/../GameNetworkingSockets/tools/html5_check/build_html5.ps1")" \
    -Project "$(cygpath -w "$ROOT/source/GMProcGen_gml/GMProcGen.yyp")" -Out "$WIN_WORK" -Config Autotest
[ -f "$WORK/out/game.zip" ] || { echo "BUILD FAILED"; grep -iE "error" "$WORK/build.log" | head -20; exit 1; }
rm -rf "$WORK/site"; mkdir -p "$WORK/site"; (cd "$WORK/site" && unzip -q ../out/game.zip)
PORT=$((20000 + RANDOM % 20000))
python "$ROOT/../GameNetworkingSockets/tools/html5_check/serve.py" "$WORK/site" $PORT > "$WORK/serve.log" 2>&1 &
SERVER=$!
sleep 1
RUN="$WORK/run_$(date +%H%M%S)"
echo "== run (port $PORT, output $RUN)"
node "$ROOT/tools/web/pg_cdp.mjs" "http://127.0.0.1:$PORT/index.html" "$RUN" "${PLAN:-$ROOT/tools/web/plan_autotest.json}"
kill $SERVER 2>/dev/null
grep -vE "PASS |SUM " "$RUN/console.txt" | grep -E "GMPG: |\[exception\]|\[timeout\]|\[eval\]|Unhandled|\[cdp-error\]"
