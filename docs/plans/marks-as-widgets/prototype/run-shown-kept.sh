#!/bin/zsh
# WHAT A DRAWING THAT KEEPS ITS SHOWN BUFFER BUYS: the cost driver twice, as built and through the design, first
# with the drawing as it is (it redraws the buffer it shows at every paint), then with that buffer kept until
# the painting or the size changes (SHOWN_KEPT=1). compare-shown.py then holds the two runs' pictures equal.
#   zsh .scratch/marks-as-widgets/run-shown-kept.sh
cd "${0:A:h}/../.." || exit 2
[ -f scripts/run-all-headless.js ] || { echo "not the tests repo: $PWD"; exit 2; }
O=.scratch/marks-as-widgets
L=$O/out/shown-kept-chain.log
: > $L
for kept in 0 1; do
  echo "### SHOWN_KEPT=$kept" >> $L
  SHOWN_KEPT=$kept OUT_NAME=cost-drawing-shown$kept WAYS_ONLY="as built|widget, taken pixel for pixel" \
    perl -e 'alarm shift; exec @ARGV' 1500 node $O/proto-cost-drawing.js sw@2 sw@1 native@2 native@1 > $O/out/cost-drawing-shown$kept.log 2>&1
  echo "    exit=$?   console errors: $(grep -c 'console errors: 0' $O/out/cost-drawing-shown$kept.log) of 4 configurations clean" >> $L
done
echo "### done" >> $L
