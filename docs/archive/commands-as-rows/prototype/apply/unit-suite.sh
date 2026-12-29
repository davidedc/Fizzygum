#!/bin/sh
# unit-suite.sh <label> [finger] : on the proving tree as it stands: BUILD (unless the label ends in -nobuild), then
# the whole suite at dpr 1 under the mouse (and, with `finger`, again under a finger). Prints each run's result
# line and its failed tests. Logs: logs/<label>-build.log, logs/<label>-suite-mouse.log, logs/<label>-suite-finger.log.
V="$(cd "$(dirname "$0")/.." && pwd)"; W="$V/Fizzygum-all"; F="$W/Fizzygum"; T="$W/Fizzygum-tests"; L="$1"
pgrep -f legacyScreenSaver > /dev/null && pkill -f legacyScreenSaver
case "$L" in *-nobuild) ;; *)
  FG_TEST_RAILS=1 FG_TMP="$V/fgtmp" "$F/fg" build > "$V/logs/$L-build.log" 2>&1; rc=$?
  echo "build rc=$rc $(cut -c1-60 "$V/fgtmp/fg-build.verdict") | layering: $(grep -a -o '[0-9]*/[0-9]* settling call(s) sanctioned' "$V/logs/$L-build.log" | tail -1)"
  [ $rc = 0 ] || exit 1;;
esac
for pointer in mouse $2; do
  flag=""; [ $pointer = finger ] && flag="--pointer=finger"
  ( cd "$T" && node scripts/run-all-headless.js --shards=16 $flag > "$V/logs/$L-suite-$pointer.log" 2>&1 ); rc=$?
  echo "suite $pointer rc=$rc $(grep -a 'wall-clock' "$V/logs/$L-suite-$pointer.log" | tail -1)"
  grep -a 'failed tests' "$V/logs/$L-suite-$pointer.log" | tail -1 | cut -c1-2000
done
echo "UNIT SUITE $L DONE"
