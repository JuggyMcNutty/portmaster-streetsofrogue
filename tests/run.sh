#!/bin/sh
# run.sh: every check that needs neither the handheld nor a container engine. Run it before each
# commit. (tests/docker-shim.sh needs podman and the network; run it when tools/bin/docker changes.)
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
FACTS=$HERE/../build/tsp-facts.txt
rc=0
"$HERE/hygiene.sh" || rc=1
"$HERE/assembly-csharp.sh" || rc=1
"$HERE/character-pack.sh" || rc=1
"$HERE/blit-by-gpu.sh" || rc=1
"$HERE/donors.sh" || rc=1
"$HERE/pkg-names.sh" || rc=1
"$HERE/fps-sum.sh" || rc=1
"$HERE/tsp-press-a.sh" || rc=1
"$HERE/tsp-perf-clock.sh" || rc=1
"$HERE/tsp-scn.sh" || rc=1      # about 40 s: its fake game really runs for seconds
if [ -s "$FACTS" ]; then
    "$HERE/tsp-assumptions.sh" "$FACTS" || rc=1
else
    echo "# tsp-assumptions.sh skipped: no build/tsp-facts.txt (tools/dev-ssh.sh tools/tsp-facts.sh > build/tsp-facts.txt)"
fi
exit $rc
