#!/bin/sh
# capture-both.sh <tests repo> <log dir> <test>... | --from=<list file>: capture each test's references at dpr 1 and 2 under a
# mouse, then under a finger, four tests at once (CAPTURE_POOL=<n> for another number; each test's two captures run one
# after the other); prints one line per test as it ends: `<name> mouse rc=<n> finger rc=<n>`.
# A test declared mouse-only answers TEST SKIPPED under a finger: its line reads `finger rc=2`, which is as it should be.
# Any other rc but 0 is a capture that did not succeed: read <log dir>/cap-<test>-<pointer>.log.
# `--from=/abs/list.txt` names the tests by a file, one a line (a unit's list under prototype/results/).
# Build first: a capture refuses a stale build.
R=$1; L=$2; shift 2
[ -d "$R/scripts" ] || { echo "capture-both.sh: no tests repo at $R"; exit 2; }
mkdir -p "$L" || exit 2
names=""
for a in "$@"; do
  case "$a" in
    --from=*) names="$names $(tr '\n' ' ' < "${a#--from=}")" ;;
    *) names="$names $a" ;;
  esac
done
[ -n "$(echo $names)" ] || { echo "usage: capture-both.sh <tests repo> <log dir> <test>... | --from=<list file>"; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
for t in $names; do echo "$t"; done | xargs -P "${CAPTURE_POOL:-4}" -n 1 sh "$here/capture-one.sh" "$R" "$L"
