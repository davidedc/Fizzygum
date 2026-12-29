#!/bin/sh
# rehearse.sh <setup|u1|u2|u3|u4|u5> : THE EXECUTOR'S STEPS OF §7, PLAYED WHOLE on a second workspace of real git
# clones standing at the plan's two base commits (proof/rehearse/Fizzygum-all/), from the plan's folder alone:
#   setup  clone both at `base`; copy the plan's folder and the two notes its authoring edited from the WORKING
#          Fizzygum repository (read only) and commit them, as the run commits the plan first
#   uN     apply the unit's patches (git apply from each root), print git status, BUILD, the new test's follower
#          before any capture, CAPTURE the unit's pictures as §7 says (capture-both.sh, both pointers, dpr 1 and 2),
#          require the tree to equal the proving clone's tag IN EVERY FILE (the references the captures wrote
#          included, by name), check-moved-references, the unit's plants, the followers on the four combinations,
#          the axis matrix the unit's step names, the unit's own check (u2: the serialization rig's world section,
#          alone and under its plant), the whole suite under a finger, the PRESUITE, and commit when it is green
#   u5     the production tree (fg homepage), the three audit gates on the touched tests, the docs gate
# Every program is the PLAN's, run from the plan's folder inside the rehearsal's Fizzygum clone, so that each finds
# the tests repository beside the Fizzygum folder above it as it will in the run.
# One line per stage goes to logs/rehearse-<unit>.verdict. Git writes happen only inside proof/rehearse/.
V="$(cd "$(dirname "$0")/.." && pwd)"
R="$V/rehearse/Fizzygum-all"; F="$R/Fizzygum"; T="$R/Fizzygum-tests"; FGT="$V/fgtmp-rehearse"
PL="$F/docs/plans/commands-as-rows"; PP="$PL/patches"; PR="$PL/prototype"
REAL=/Users/davidedellacasa/code/Fizzygum-all
say() { echo "$*" | tee -a "$VD"; }
noscreensaver() { pgrep -f legacyScreenSaver > /dev/null && { pkill -f legacyScreenSaver; say "killed the legacy screensaver"; }; return 0; }
fgr() { FG_TEST_RAILS=1 FG_TMP="$FGT" "$F/fg" "$@"; }
case "$1" in
setup)
  [ -e "$R" ] && { echo "rehearse/ exists already"; exit 2; }
  mkdir -p "$R" "$FGT"
  git clone -q "$V/Fizzygum-all/Fizzygum" "$F" && git -C "$F" checkout -q -B master base
  git clone -q "$V/Fizzygum-all/Fizzygum-tests" "$T" && git -C "$T" checkout -q -B master base
  ln -s "$REAL/Fizzygum/node_modules" "$F/node_modules"; ln -s "$REAL/Fizzygum-tests/node_modules" "$T/node_modules"
  ln -s "$REAL/Fizzygum/font-assets" "$F/font-assets"
  printf 'font-assets\nnode_modules\n' >> "$F/.git/info/exclude"; printf 'node_modules\n' >> "$T/.git/info/exclude"
  mkdir -p "$F/docs/plans"; cp -R "$REAL/Fizzygum/docs/plans/commands-as-rows" "$F/docs/plans/"
  cp "$REAL/Fizzygum/docs/BACKLOG.md" "$F/docs/BACKLOG.md"; cp "$REAL/Fizzygum/docs/plans/unification-survey-plan.md" "$F/docs/plans/unification-survey-plan.md"
  git -C "$F" add docs/plans docs/BACKLOG.md && git -C "$F" -c user.name=scratch -c user.email=scratch@example.invalid commit -q -m "the plan"
  echo "set up: Fizzygum $(git -C "$F" rev-parse --short HEAD) (the plan committed over $(git -C "$F" rev-parse --short base): $(git -C "$F" diff --shortstat base HEAD | tr -s ' ')), Fizzygum-tests $(git -C "$T" rev-parse --short HEAD), status: $(git -C "$F" status --short | wc -l | tr -d ' ') / $(git -C "$T" status --short | wc -l | tr -d ' ')"
  ;;
u1|u2|u3|u4)
  u="$1"; VD="$V/logs/rehearse-$u.verdict"; : > "$VD"; LG="$V/logs/rehearse-$u"; mkdir -p "$LG"
  git -C "$F" fetch -q --tags --force origin; git -C "$T" fetch -q --tags --force origin
  say "the tags held to: Fizzygum $u $(git -C "$F" rev-parse --short "$u"), Fizzygum-tests $u $(git -C "$T" rev-parse --short "$u")"
  git -C "$F" apply --check "$PP/$u-fizzygum.patch" && git -C "$F" apply "$PP/$u-fizzygum.patch" || { say "APPLY FAILED $u-fizzygum"; exit 1; }
  git -C "$T" apply --check "$PP/$u-tests.patch" && git -C "$T" apply "$PP/$u-tests.patch" || { say "APPLY FAILED $u-tests"; exit 1; }
  say "applied. git status --short, Fizzygum: $(git -C "$F" status --short | awk '{print $1}' | sort | uniq -c | tr '\n' ' ') | Fizzygum-tests: $(git -C "$T" status --short | awk '{print $1}' | sort | uniq -c | tr '\n' ' ')"
  noscreensaver
  fgr build > "$LG/build.log" 2>&1; rc=$?; say "build rc=$rc $(cut -c1-60 "$FGT/fg-build.verdict" 2>/dev/null)"
  [ $rc = 0 ] || exit 1
  say "the two gate numbers, each gate run alone: $( (cd "$F" && node buildSystem/check-layering.js 2>&1) | grep -a -o '[0-9]*/[0-9]* settling call(s) sanctioned' | tail -1) | $( (cd "$F" && node buildSystem/check-scripting-api-statements.js 2>&1) | grep -a -o 'state neither (budget [0-9]*) -- OK' | tail -1)"
  NEW=""
  case $u in
    u1) NEW="SystemTest_macroEachCommandCellDoesItsOwnAct";;
    u2) NEW="SystemTest_macroTextMenuRowsAreTheToolbarsCommands";;
  esac
  FOL=SystemTest_macroAnalogClockInspectEdit
  if [ -n "$NEW" ]; then
    ( cd "$T" && node scripts/run-sequence-headless.js $NEW $FOL > "$LG/follower-before.log" 2>&1 ); say "the new test's follower before any capture: rc=$? WORLD_INVENTORY_ lines: $(grep -c WORLD_INVENTORY_ "$LG/follower-before.log")"
  fi
  ( cd "$R" && sh Fizzygum/docs/plans/commands-as-rows/prototype/capture-both.sh "$T" "$LG" --from="$PR/results/$u-pictures.txt" > "$LG/captures.txt" 2>&1 )
  say "captures: $(wc -l < "$LG/captures.txt" | tr -d ' ') test(s); not 'mouse rc=0 finger rc=0': $(grep -v 'mouse rc=0 finger rc=0' "$LG/captures.txt" | tr '\n' ';')"
  bad=0; for repo in "$F" "$T"; do
    git -C "$repo" -c core.quotepath=false ls-tree -r --name-only $u | while read -r f; do [ -f "$repo/$f" ] || echo "MISSING $f"; done > "$LG/missing.txt"
    [ -s "$LG/missing.txt" ] && { bad=1; head -3 "$LG/missing.txt"; }
    git -C "$repo" add -A -N . 2>/dev/null
    # A reference's NAME carries the hash of its pixels, so a file of the tag's name holds the tag's picture: a
    # reference that differs from the tag only in its BYTES (a record's provenance, a PNG's packing) is counted and
    # said, never a failure. Any other difference -- a source, a test's text, a reference added or missing -- is.
    # The plan's own folder and the two notes its authoring edited are the rehearsal's first commit, not a unit's.
    git -C "$repo" -c core.quotepath=false diff --name-status $u -- . ':(exclude)docs/plans/commands-as-rows' ':(exclude)docs/BACKLOG.md' ':(exclude)docs/plans/unification-survey-plan.md' > "$LG/differs-$(basename "$repo").txt"
    fatal="$(grep -v -c '^M.*automation-assets/' "$LG/differs-$(basename "$repo").txt")"; bytes="$(grep -c '^M.*automation-assets/' "$LG/differs-$(basename "$repo").txt")"
    say "against the tag $u, $(basename "$repo"): $fatal file(s) differ in name or text, $bytes reference file(s) of the same name differ in bytes"
    [ "$fatal" = 0 ] || { bad=1; say "  first: $(grep -v '^M.*automation-assets/' "$LG/differs-$(basename "$repo").txt" | head -3 | tr '\n' ' ')"; }
    git -C "$repo" reset -q
  done
  say "the tree is the tag $u's in every source, test text and reference name: $([ $bad = 0 ] && echo YES || echo NO)"
  ( cd "$R" && node Fizzygum/docs/plans/commands-as-rows/prototype/check-moved-references.js --unit=$u > "$LG/refs.log" 2>&1 ); say "check-moved-references rc=$? $(grep -a 'expected:' "$LG/refs.log" | tail -1 | cut -c1-120) | $(tail -1 "$LG/refs.log" | cut -c1-160)"
  case $u in
    u1) ( cd "$R" && node Fizzygum/docs/plans/commands-as-rows/prototype/plant-check.js --tests-repo="$T" --unit=u1 --pool=8 > "$LG/plants.log" 2>&1 ); say "plants (u1's) rc=$? $(tail -1 "$LG/plants.log")";;
    *) ( cd "$R" && node Fizzygum/docs/plans/commands-as-rows/prototype/plant-check.js --tests-repo="$T" --pool=8 > "$LG/plants.log" 2>&1 ); say "plants (every one) rc=$? $(tail -1 "$LG/plants.log")";;
  esac
  if [ -n "$NEW" ]; then
    for combo in "mouse-events" "finger-events" "mouse-script" "finger-script"; do
      flags=""
      case $combo in finger-*) flags="--pointer=finger";; esac
      case $combo in *-script) flags="$flags --drive=script";; esac
      # shellcheck disable=SC2086
      ( cd "$T" && node scripts/run-sequence-headless.js $flags $NEW $FOL > "$LG/follower-$combo.log" 2>&1 ); say "follower $combo: rc=$? WORLD_INVENTORY_ lines: $(grep -c WORLD_INVENTORY_ "$LG/follower-$combo.log")"
    done
    ( cd "$R" && node Fizzygum/docs/plans/commands-as-rows/prototype/axis-matrix.js --tests-repo="$T" --times=3 --at-once=8 $NEW > "$LG/matrix.log" 2>&1 ); say "axis matrix, the new test three times per axis: rc=$? $(tail -1 "$LG/matrix.log")"
  else
    ( cd "$R" && node Fizzygum/docs/plans/commands-as-rows/prototype/axis-matrix.js --tests-repo="$T" --times=1 --at-once=8 --from="$PR/results/$u-edited-tests.txt" > "$LG/matrix.log" 2>&1 ); say "axis matrix, the edited tests once per axis: rc=$? $(tail -1 "$LG/matrix.log")"
  fi
  if [ $u = u2 ]; then
    ( cd "$T" && node scripts/serialization-roundtrip-headless.js --sections=world > "$LG/rig-control.log" 2>&1 ); say "the serialization rig's world section: rc=$? $(grep -a -c 'MISMATCH\]' "$LG/rig-control.log") MISMATCH line(s) | $(grep -a 'SERIALIZATION RIG' "$LG/rig-control.log" | tail -1)"
    ( cd "$T" && node scripts/serialization-roundtrip-headless.js --sections=world --prelude="$PR/plants/rig/a-file-does-not-name-the-catalog.js" > "$LG/rig-plant.log" 2>&1 ); say "... under the plant (a file does not name the catalog): rc=$? $(grep -a -c 'MISMATCH\]' "$LG/rig-plant.log") MISMATCH line(s): $(grep -a 'MISMATCH\]' "$LG/rig-plant.log" | grep -a -o 'world\.[A-Za-z.]*' | sort -u | tr '\n' ' ')"
  fi
  ( cd "$T" && node scripts/run-all-headless.js --clock=virtual --pointer=finger > "$LG/finger.log" 2>&1 ); say "the whole suite under a finger at dpr 1: rc=$? $(grep -a 'wall-clock' "$LG/finger.log" | tail -1)"
  noscreensaver
  fgr presuite > "$LG/presuite.log" 2>&1; rc=$?; say "presuite rc=$rc $(cat "$FGT/fg-presuite.verdict" 2>/dev/null)"
  [ $rc = 0 ] || exit 1
  for repo in "$F" "$T"; do git -C "$repo" add -A; git -C "$repo" -c user.name=scratch -c user.email=scratch@example.invalid commit -q -m "rehearsal $u"; done
  say "committed: Fizzygum $(git -C "$F" rev-parse --short HEAD), Fizzygum-tests $(git -C "$T" rev-parse --short HEAD); REHEARSAL $u DONE"
  ;;
u5)
  VD="$V/logs/rehearse-u5.verdict"; : > "$VD"; LG="$V/logs/rehearse-u5"; mkdir -p "$LG"
  noscreensaver
  fgr homepage > "$LG/homepage.log" 2>&1; rc=$?; say "homepage rc=$rc $(cat "$FGT/fg-homepage.verdict" 2>/dev/null | cut -c1-200)"
  L="$(paste -sd, "$PR/results/touched-tests.txt")"
  for gate in tier-naming-audit/tier-naming-gate notification-settle-audit/settle-gate end-of-cycle-audit/capstone-gate; do
    name="$(basename $gate)"
    ( cd "$T" && node scripts/$gate.js --tests=$L > "$LG/$name.log" 2>&1 ); say "$name on the touched tests: rc=$? $(grep -a '^ *✓' "$LG/$name.log" | tail -1 | cut -c1-220)"
  done
  fgr doc-narration > "$LG/doc-narration.log" 2>&1; say "doc-narration rc=$? $(tail -1 "$LG/doc-narration.log" | cut -c1-200)"
  say "REHEARSAL u5 (before the gauntlet) DONE"
  ;;
*) echo "usage: rehearse.sh setup|u1|u2|u3|u4|u5"; exit 2;;
esac
