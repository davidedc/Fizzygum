#!/bin/zsh
# THE STROKES ORACLE'S OWN PROOF of its --from-p6 mode, on a build from BEFORE the plan (the lines of the
# prototype's README, "The oracle's own proof", run in order against a fresh copy of Run A's record).
#   zsh .scratch/marks-as-widgets/run-oracle-proof.sh <folder of Run A's record> <new folder for the proof>
# Each stage prints its exit code to out/oracle-proof-chain.log and its own output to out/oracle5-<stage>.log.
# Expected: stages 1 and 3 exit 0, stage 2 exit 0, stages 4 to 7 exit 1 (each a state or a rule that must FAIL).
# (run from anywhere: it goes to the tests repo, two folders above this file)
cd "${0:A:h}/../.." || exit 2
[ -f scripts/run-all-headless.js ] || { echo "not the tests repo: $PWD"; exit 2; }
O=.scratch/marks-as-widgets
FROM=$O/$1
D=$2
[ -d "$FROM" ] || { echo "no record at $FROM"; exit 2; }
[ -e "$O/$D" ] && { echo "$O/$D exists already: name a new folder"; exit 2; }
mkdir "$O/$D" || exit 2
# Run A's record alone: no *.now.png of an earlier comparison, no *.p6.* pins of an earlier proof
for f in "$FROM"/*; do
  case "$f" in *.now.png|*.p6.png|*.p6.json) ;; *) cp "$f" "$O/$D/" ;; esac
done
L=$O/out/oracle-proof-chain.log
: > $L
echo "record copied: $(ls $O/$D | wc -l | tr -d ' ') files in $D" >> $L
stage() {  # stage <name> <state> <oracle arguments...>
  local name=$1 state=$2; shift 2
  echo "### $name: ORACLE_PROTOTYPE=$state strokes-oracle.js $*" >> $L
  ORACLE_DIR=$D ORACLE_PROTOTYPE=$state perl -e 'alarm shift; exec @ARGV' 1500 node $O/strokes-oracle.js "$@" > $O/out/oracle5-$name.log 2>&1
  echo "    exit=$?   $(tail -1 $O/out/oracle5-$name.log | cut -c1-260)" >> $L
}
stage 1-design-compare   design    compare --from-p6 sw@1 sw@2 native@1 native@2
stage 2-design-record    design    record --from-p6 sw@1 sw@2 native@1 native@2
stage 3-design-held      design    compare --from-p6 sw@1 sw@2 native@1 native@2
stage 4-stamped          stamped   compare --from-p6 sw@1 native@1
stage 5-laidagain        laidAgain compare --from-p6 sw@1
stage 6-plant            design    compare --from-p6 --plant sw@1
stage 7-plain-rule       design    compare sw@1
echo "### done" >> $L
