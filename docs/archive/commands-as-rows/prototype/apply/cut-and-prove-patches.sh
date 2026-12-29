#!/bin/sh
# cut-and-prove-patches.sh : cut the plan's patches from the proving clones (tags base, u1 … u4), then PROVE them:
# in a git worktree of each clone at the base commit, apply each unit's patches, commit, and require the result
# to equal the unit's tag -- wholly for Fizzygum; for Fizzygum-tests in everything but the reference pictures
# (automation-assets), which a patch does not carry and the executor captures.
# Git writes happen only inside the proving clones (proof/Fizzygum-all), never in a working repository.
set -e
V="$(cd "$(dirname "$0")/.." && pwd)"
F="$V/Fizzygum-all/Fizzygum"; T="$V/Fizzygum-all/Fizzygum-tests"; OUT="$V/patches"; P="$V/patch-proof"
UNITS="${UNITS:-u1 u2 u3 u4}"
rm -rf "$OUT"; mkdir -p "$OUT"
NOASSETS=':(exclude,glob)tests/*/automation-assets/**'
prev=base
for u in $UNITS; do
  git -C "$F" diff -M $prev $u > "$OUT/$u-fizzygum.patch"
  git -C "$T" diff -M $prev $u -- . "$NOASSETS" > "$OUT/$u-tests.patch"
  prev=$u
done
ls -la "$OUT" | awk 'NR>1 {print $5, $9}'
# ---- the proof
for r in Fizzygum Fizzygum-tests; do
  git -C "$V/Fizzygum-all/$r" worktree remove --force "$P/$r" 2>/dev/null || true
  git -C "$V/Fizzygum-all/$r" branch -q -D proof 2>/dev/null || true
done
rm -rf "$P"; mkdir -p "$P"
git -C "$F" worktree add -q -b proof "$P/Fizzygum" base
git -C "$T" worktree add -q -b proof "$P/Fizzygum-tests" base
for u in $UNITS; do
  git -C "$P/Fizzygum" apply --check "$OUT/$u-fizzygum.patch"; git -C "$P/Fizzygum" apply "$OUT/$u-fizzygum.patch"
  git -C "$P/Fizzygum-tests" apply --check "$OUT/$u-tests.patch"; git -C "$P/Fizzygum-tests" apply "$OUT/$u-tests.patch"
  echo "--- $u applied. git status --short, Fizzygum: $(git -C "$P/Fizzygum" status --short | awk '{print $1}' | sort | uniq -c | tr '\n' ' ')  Fizzygum-tests: $(git -C "$P/Fizzygum-tests" status --short | awk '{print $1}' | sort | uniq -c | tr '\n' ' ')"
  for r in Fizzygum Fizzygum-tests; do git -C "$P/$r" add -A; git -C "$P/$r" -c user.name=scratch -c user.email=scratch@example.invalid commit -q -m "proof $u"; done
  df="$(git -C "$P/Fizzygum" diff --name-only HEAD $u | wc -l | tr -d ' ')"
  dt="$(git -C "$P/Fizzygum-tests" diff --name-only HEAD $u -- . "$NOASSETS" | wc -l | tr -d ' ')"
  da="$(git -C "$P/Fizzygum-tests" diff --name-only HEAD $u | wc -l | tr -d ' ')"
  echo "--- $u proved: Fizzygum differs from the tag in $df file(s); Fizzygum-tests in $dt outside the reference pictures, and in $da reference file(s) the captures write"
  [ "$df" = 0 ] && [ "$dt" = 0 ] || { echo "PROOF FAILED at $u"; exit 1; }
done
echo "PATCHES PROVED: $UNITS reproduce the proving clones' trees"
