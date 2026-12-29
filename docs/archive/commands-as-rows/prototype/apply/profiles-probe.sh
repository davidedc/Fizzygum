#!/bin/sh
# profiles-probe.sh <label> : on the proving tree as it stands, build the PRODUCTION tree (--profile homepage) and
# the APPLIANCE tree (--profile lean), run the boot smoke each ships with and the text-menu probe on each, then put
# the dev build back. One line per stage in logs/<label>-profiles.verdict; the probes' words in results/.
V="$(cd "$(dirname "$0")/.." && pwd)"; W="$V/Fizzygum-all"; F="$W/Fizzygum"; T="$W/Fizzygum-tests"; L="$1"
VD="$V/logs/$L-profiles.verdict"; : > "$VD"
say() { echo "$*" | tee -a "$VD"; }
pgrep -f legacyScreenSaver > /dev/null && pkill -f legacyScreenSaver
for prof in homepage lean; do
  ( cd "$F" && ./build_it_please.sh --profile $prof > "$V/logs/$L-build-$prof.log" 2>&1 ); say "$prof build rc=$?"
  flag="--production"; [ $prof = lean ] && flag="--lean"
  ( cd "$T" && node scripts/smoke-boot-headless.js $flag > "$V/logs/$L-smoke-$prof.log" 2>&1 ); say "$prof boot smoke ($flag) rc=$? $(grep -a -c '\[PASS\]' "$V/logs/$L-smoke-$prof.log") PASS lines, $(grep -a -c '\[FAIL\]' "$V/logs/$L-smoke-$prof.log") FAIL lines"
  ( cd / && node "$V/prototype/probe-text-menu-without-authoring.js" --build="$W/Fizzygum-builds/latest" > "$V/results/$L-text-menu-on-$prof.txt" 2>&1 ); say "$prof text-menu probe rc=$? $(grep -c '^ok' "$V/results/$L-text-menu-on-$prof.txt") ok lines, $(grep -c '^WRONG' "$V/results/$L-text-menu-on-$prof.txt") WRONG lines; $(grep '^the tree' "$V/results/$L-text-menu-on-$prof.txt")"
done
FG_TEST_RAILS=1 FG_TMP="$V/fgtmp" "$F/fg" build > "$V/logs/$L-build-dev-again.log" 2>&1; say "dev build back rc=$?"
say "PROFILES $L DONE"
