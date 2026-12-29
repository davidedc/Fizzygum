#!/bin/sh
# unit-close.sh <u1|u2|u3|u4> : on the proving tree, the unit's close: the docs gate, the PRESUITE, and on green the
# commit in both scratch clones (the plan's suggested messages) and the tag. One line per stage in
# logs/<unit>-close.verdict. Git writes happen only inside the proving clones, never in a working repository.
V="$(cd "$(dirname "$0")/.." && pwd)"; W="$V/Fizzygum-all"; F="$W/Fizzygum"; T="$W/Fizzygum-tests"; u="$1"
VD="$V/logs/$u-close.verdict"; : > "$VD"
say() { echo "$*" | tee -a "$VD"; }
case $u in u1) prev=base;; u2) prev=u1;; u3) prev=u2;; u4) prev=u3;; *) echo "usage: unit-close.sh u1|u2|u3|u4"; exit 2;; esac
cd /
pgrep -f legacyScreenSaver > /dev/null && { pkill -f legacyScreenSaver; say "killed the legacy screensaver"; }
FG_TEST_RAILS=1 FG_TMP="$V/fgtmp" "$F/fg" doc-narration > "$V/logs/$u-doc-narration.log" 2>&1; say "doc-narration rc=$? $(tail -1 "$V/logs/$u-doc-narration.log" | cut -c1-160)"
FG_TEST_RAILS=1 FG_TMP="$V/fgtmp" "$F/fg" presuite > "$V/logs/$u-presuite.log" 2>&1; rc=$?
say "presuite rc=$rc $(cut -c1-90 "$V/fgtmp/fg-presuite.verdict" 2>/dev/null)"
cp "$V/fgtmp/fg-presuite.verdict" "$V/logs/$u-presuite.verdict.kept" 2>/dev/null
[ $rc = 0 ] || { say "CLOSE $u STOPPED: the presuite is not green"; exit 1; }
git -C "$F" add -A && git -C "$F" -c user.name=scratch -c user.email=scratch@example.invalid commit -q -F "$V/apply/msgs/$u-fizzygum.txt" && git -C "$F" tag -f "$u" > /dev/null
git -C "$T" add -A && git -C "$T" -c user.name=scratch -c user.email=scratch@example.invalid commit -q -F "$V/apply/msgs/$u-tests.txt" && git -C "$T" tag -f "$u" > /dev/null
say "committed and tagged $u: Fizzygum $(git -C "$F" rev-parse --short "$u") ($(git -C "$F" diff --shortstat "$prev" "$u" | tr -s ' ')), Fizzygum-tests $(git -C "$T" rev-parse --short "$u") ($(git -C "$T" diff --shortstat "$prev" "$u" | tr -s ' ')); status: $(git -C "$F" status --short | wc -l | tr -d ' ') / $(git -C "$T" status --short | wc -l | tr -d ' ')"
say "CLOSE $u DONE"
