#!/bin/sh
# capture-by-name.sh <abs Fizzygum-tests clone> <abs log dir> <unit> <test names...> : recapture the named tests'
# references on a tree, both densities, under the mouse and -- where the test keeps finger references -- under the
# finger. One line per capture; the capture verifies what it wrote (UNSTABLE fails it). No build: references are
# served through the link.
T="$1"; LOGS="$2"; U="$3"; shift 3
cd "$T" || exit 2
bad=0
for t in "$@"; do
  node scripts/capture-macro-test-references.js SystemTest_$t --dprs=1,2 > "$LOGS/$U-capture-$t-mouse.log" 2>&1; rc=$?
  echo "$t mouse rc=$rc"; [ $rc = 0 ] || bad=1
  if [ -n "$(find tests/SystemTest_$t/automation-assets -type d -name finger 2>/dev/null | head -1)" ]; then
    node scripts/capture-macro-test-references.js SystemTest_$t --dprs=1,2 --pointer=finger > "$LOGS/$U-capture-$t-finger.log" 2>&1; rc=$?
    echo "$t finger rc=$rc"; [ $rc = 0 ] || bad=1
  else
    echo "$t keeps no finger references"
  fi
done
[ $bad = 0 ] && echo "CAPTURES OK" || echo "A CAPTURE FAILED"
exit $bad
