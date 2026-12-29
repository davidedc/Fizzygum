#!/bin/sh
# capture-both.sh <tests repo> <log dir> <test>... | --from=<list file>: capture each test's references at dpr 1 and 2 under a
# mouse, then under a finger, one test after the other; prints one line per test: `<name> mouse rc=<n> finger rc=<n>`.
# A test declared mouse-only answers TEST SKIPPED under a finger: its line reads `finger rc=2`, which is as it should be.
# `--from=/abs/list.txt` names the tests by a file, one a line (a unit's list under prototype/results/).
# Build first: a capture refuses a stale build. A capture's own log is <log dir>/cap-<test>-<pointer>.log.
R=$1; L=$2; shift 2
cd "$R" || exit 2
names=""
for a in "$@"; do
  case "$a" in
    --from=*) names="$names $(tr '\n' ' ' < "${a#--from=}")" ;;
    *) names="$names $a" ;;
  esac
done
[ -n "$names" ] || { echo "usage: capture-both.sh <tests repo> <log dir> <test>... | --from=<list file>"; exit 2; }
for t in $names; do
  node scripts/capture-macro-test-references.js "$t" --dprs=1,2 > "$L/cap-$t-mouse.log" 2>&1; m=$?
  node scripts/capture-macro-test-references.js "$t" --dprs=1,2 --pointer=finger > "$L/cap-$t-finger.log" 2>&1; f=$?
  echo "$t mouse rc=$m finger rc=$f"
done
