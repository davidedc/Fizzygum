#!/bin/sh
# HOW MANY TESTS NOTICE EACH CONTROL'S DRAG GOING WRONG: the prototype with one fault, on the build as it stands
# BEFORE the plan's U1, over the tests that reach a control's drag (out/drag-tests.txt, a copy of
# results/drag-tests.txt). One run per fault, one at a time; each log ends with the runner's exit code.
# Run it from anywhere; it must live in Fizzygum-tests/.scratch/<dir>/ beside the plants make-plants.sh writes.
D="$(cd "$(dirname "$0")" && pwd)"
cd "$D/../.." || exit 2
mkdir -p "$D/out"
TESTS=$(paste -sd, "$D/out/drag-tests.txt")
for f in HandleWdgt FrameGripWdgt SliderButtonWdgt PaletteWdgt StackElementsSizeAdjustingWdgt InspectorDividerWdgt SplitGripWdgt teleport raw; do
  node scripts/run-all-headless.js --tests="$TESTS" --prelude="$D/plant-fault-$f.js" > "$D/out/fault-$f.log" 2>&1
  echo "EXIT=$?" >> "$D/out/fault-$f.log"
done
echo FAULTS_DONE
