#!/bin/sh
# Replays every scenario of the prototype and keeps each transcript under results/.
# Run from Fizzygum-tests, on a fresh dev build, with this directory copied to .scratch/undo-of-moves-and-resizes:
#   sh .scratch/undo-of-moves-and-resizes/run-all-scenarios.sh
D=.scratch/undo-of-moves-and-resizes
R=$D/results
mkdir -p $R $D/out
node $D/scenarios1.js baseline > $R/scenarios1-baseline.txt 2>&1
node $D/scenarios1.js proto > $R/scenarios1-proto.txt 2>&1
node $D/scenarios1.js proto order=false > $R/scenarios1-proto-order-out.txt 2>&1
for m in record pixels made made-proto; do node $D/scenarios2.js $m > $R/scenarios2-$m.txt 2>&1; done
node $D/scenarios3.js > $R/scenarios3-turn-in.txt 2>&1
node $D/scenarios3.js turn=false > $R/scenarios3-turn-out.txt 2>&1
node $D/scenarios4.js baseline > $R/scenarios4-baseline.txt 2>&1
node $D/scenarios4.js proto > $R/scenarios4-proto-windows-in.txt 2>&1
node $D/scenarios4.js proto windows=false > $R/scenarios4-proto-windows-out.txt 2>&1
node $D/scenarios4.js proto windows=false icons=false > $R/scenarios4-proto-windows-and-icons-out.txt 2>&1
node $D/scenarios5.js turned > $R/scenarios5-turned.txt 2>&1
node $D/scenarios5.js left > $R/scenarios5-left-proto.txt 2>&1
node $D/scenarios5.js left-baseline > $R/scenarios5-left-baseline.txt 2>&1
node $D/scenarios6.js > $R/scenarios6-changed.txt 2>&1
node $D/scenarios6.js restore=whole > $R/scenarios6-whole.txt 2>&1
for m in wire least collapsed; do node $D/scenarios7.js $m > $R/scenarios7-$m.txt 2>&1; done
node $D/scenarios8.js > $R/scenarios8-order-in.txt 2>&1
node $D/scenarios8.js order=false > $R/scenarios8-order-out.txt 2>&1
node $D/scenarios9.js > $R/scenarios9-same-frame.txt 2>&1
node $D/scenarios9.js supersede=false > $R/scenarios9-same-frame-not-superseded.txt 2>&1
node $D/scenarios10.js baseline > $R/scenarios10-text-baseline.txt 2>&1
node $D/scenarios10.js > $R/scenarios10-text-focus-first.txt 2>&1
node $D/scenarios10.js subject=surface-first > $R/scenarios10-text-surface-first.txt 2>&1
node $D/scenarios11.js baseline > $R/scenarios11-panel-baseline.txt 2>&1
node $D/scenarios11.js > $R/scenarios11-panel-focus-first.txt 2>&1
node $D/scenarios11.js subject=surface-first > $R/scenarios11-panel-surface-first.txt 2>&1
echo "transcripts: $(ls $R/scenarios*.txt | wc -l | tr -d ' ')"
echo "transcripts not ending in 'errors: 0':"
for f in $R/scenarios*.txt; do tail -1 $f | grep -q '^errors: 0' || echo "  $f"; done
