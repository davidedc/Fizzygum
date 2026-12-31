#!/bin/sh
# capture-one.sh <tests repo> <log dir> <test>: capture one test's references at dpr 1 and 2 under a mouse, then under a
# finger, and print one line: `<name> mouse rc=<n> finger rc=<n>`. capture-both.sh runs it, a few tests at once.
R=$1; L=$2; t=$3
cd "$R" || exit 2
node scripts/capture-macro-test-references.js "$t" --dprs=1,2 > "$L/cap-$t-mouse.log" 2>&1; m=$?
node scripts/capture-macro-test-references.js "$t" --dprs=1,2 --pointer=finger > "$L/cap-$t-finger.log" 2>&1; f=$?
echo "$t mouse rc=$m finger rc=$f"
