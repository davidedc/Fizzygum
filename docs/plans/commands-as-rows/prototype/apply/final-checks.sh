#!/bin/sh
# final-checks.sh <label> : on the proving tree as it stands (its dev build FRESH), the checks the plan quotes for
# the LAST unit's tree: the pinned-menu probe (a copy, a saved world), a file saved before this plan opened on it,
# the serialization rig's world section alone and under its plant, every plant of the table, then the production
# and the appliance trees (their boot smoke and the text-menu probe), and the dev build put back.
# One line per stage in logs/<label>-final.verdict.
V="$(cd "$(dirname "$0")/.." && pwd)"; W="$V/Fizzygum-all"; F="$W/Fizzygum"; T="$W/Fizzygum-tests"; L="$1"; B="$W/Fizzygum-builds/latest"
VD="$V/logs/$L-final.verdict"; : > "$VD"
say() { echo "$*" | tee -a "$VD"; }
pgrep -f legacyScreenSaver > /dev/null && pkill -f legacyScreenSaver
( cd / && node "$V/prototype/probe-pinned-text-menu-copy-and-snapshot.js" --build="$B" > "$V/results/$L-pinned-menu-copy-and-snapshot.txt" 2>&1 ); say "pinned-menu probe rc=$? $(grep -c '^ok' "$V/results/$L-pinned-menu-copy-and-snapshot.txt") ok line(s), $(grep -c '^WRONG' "$V/results/$L-pinned-menu-copy-and-snapshot.txt") WRONG"
( cd / && node "$V/prototype/probe-old-file.js" --load="$V/results/old-windows.json" --build="$B" > "$V/results/$L-old-file-on-the-new-build.txt" 2>&1 ); say "old-file probe rc=$? $(grep -c 'Cannot load this file' "$V/results/$L-old-file-on-the-new-build.txt") refusal(s) in words, $(grep -c 'cannot be loaded here' "$V/results/$L-old-file-on-the-new-build.txt") snapshot refusal(s)"
( cd "$T" && node scripts/serialization-roundtrip-headless.js --sections=world > "$V/logs/$L-rig-control.log" 2>&1 ); say "the serialization rig's world section: rc=$? $(grep -a -c 'MISMATCH\]' "$V/logs/$L-rig-control.log") MISMATCH line(s)"
( cd "$T" && node scripts/serialization-roundtrip-headless.js --sections=world --prelude="$V/plants/rig/a-file-does-not-name-the-catalog.js" > "$V/logs/$L-rig-plant.log" 2>&1 ); say "... under the plant: rc=$? $(grep -a -c 'MISMATCH\]' "$V/logs/$L-rig-plant.log") MISMATCH line(s): $(grep -a 'MISMATCH\]' "$V/logs/$L-rig-plant.log" | grep -a -o 'world\.[A-Za-z.]*' | sort -u | tr '\n' ' ')"
node "$V/prototype/plant-check.js" --tests-repo="$T" --plants="$V/plants" --pool=8 > "$V/logs/$L-plants.log" 2>&1; say "plants (every one) rc=$? $(tail -1 "$V/logs/$L-plants.log")"
sh "$V/apply/profiles-probe.sh" "$L" > "$V/logs/$L-profiles.out" 2>&1; say "profiles: $(tr '\n' ';' < "$V/logs/$L-profiles.verdict" | cut -c1-600)"
say "FINAL CHECKS $L DONE"
