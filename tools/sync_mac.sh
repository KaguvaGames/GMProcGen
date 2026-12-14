#!/bin/bash
# Copies the repo (without build outputs) to the Mac mini (~/Github/GMProcGen) and optionally runs a command there.
# Usage: tools/sync_mac.sh [command to run in ~/Github/GMProcGen, e.g. "bash tools/mac/pg_run_mac.sh"]
set -e
cd "$(dirname "$0")/../.."
tar cf - --exclude=out --exclude=_dl --exclude=.git --exclude='*.dll' --exclude='*.so' --exclude=iOSSourceFromMac GMProcGen | ssh macmini 'mkdir -p ~/Github && cd ~/Github && tar xf - 2>/dev/null' 2>/dev/null
[ -n "${1:-}" ] && ssh macmini "cd ~/Github/GMProcGen && $1" 2>&1 | grep -v '^\*\* '
exit 0
