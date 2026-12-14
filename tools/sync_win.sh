#!/bin/bash
# Copies the repo (without build outputs) to the Windows PC (C:\gmx\procgen\GMProcGen).
# Usage: tools/sync_win.sh [script under tools/windows to run there, e.g. pg_build.ps1 or pg_task.ps1]
set -e
cd "$(dirname "$0")/../.."
TAR="$(cygpath -u "${TMP:-/tmp}")/gmprocgen_sync.tar"
tar cf "$TAR" --exclude=out --exclude=_dl --exclude='*.zip' --exclude='*.dylib' --exclude='*.so' --exclude=iOSSourceFromMac GMProcGen
ssh windowspc 'if not exist C:\gmx\procgen mkdir C:\gmx\procgen' >/dev/null 2>&1
scp -q "$TAR" windowspc:C:/gmx/procgen/gmprocgen.tar
ssh windowspc 'cd C:\gmx\procgen && tar xf gmprocgen.tar' 2>/dev/null
[ -n "${1:-}" ] && ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\gmx\procgen\GMProcGen\tools\windows\\$1" 2>/dev/null \
  | grep -v '^\*\*\*\*\|^Windows PowerShell\|^Start time\|^Username\|^RunAs\|^Configuration\|^Machine\|^Host Application\|^Process ID\|^PS\|^BuildVersion\|^CLRVersion\|^WSManStack\|^SerializationVersion\|^Transcript\|^End time'
exit 0
