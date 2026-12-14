# Stores the checksums of an autotest log ("SUM name|value" lines) in scr_pg_expected.gml.
# Usage: python tools/make_expected.py <gmprocgen_autotest_log.txt>
# Only after a change that is meant to change results: the whole point of them is that they stay the same.
import os, re, sys
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMProcGen_gml", "scripts", "scr_pg_expected", "scr_pg_expected.gml")
seen = {}
for line in open(sys.argv[1], encoding="utf8", errors="replace"):
    m = re.search(r"SUM (.+)\|(\d+)\s*$", line)
    if m: seen[m[1]] = m[2]
rows = "\n".join('        ["%s", %s],' % kv for kv in seen.items())
open(out, "w", encoding="utf8", newline="\n").write("""// Written by tools/make_expected.py from an autotest log on Windows: do not edit.
// CRC-32 of what the self-test generates. Every platform must give the same bytes.
function pg_expected()
{
    static _list = [
%s
    ];
    return _list;
}
""" % rows)
print(len(seen), "checksums")
