#!/bin/sh
# audits.sh : on the proving tree as it stands (its dev build FRESH), the three audited-suite gates the presuite does
# not play, each on the tests the plan's units add or edit (prototype/results/touched-tests.txt). One line per gate
# in logs/audits.verdict.
V="$(cd "$(dirname "$0")/.." && pwd)"; T="$V/Fizzygum-all/Fizzygum-tests"
VD="$V/logs/audits.verdict"; : > "$VD"
say() { echo "$*" | tee -a "$VD"; }
L="$(paste -sd, "$V/prototype/results/touched-tests.txt")"
say "touched tests: $(wc -l < "$V/prototype/results/touched-tests.txt" | tr -d ' ')"
for gate in tier-naming-audit/tier-naming-gate notification-settle-audit/settle-gate end-of-cycle-audit/capstone-gate; do
  name="$(basename $gate)"
  ( cd "$T" && node scripts/$gate.js --tests=$L > "$V/logs/audit-$name.log" 2>&1 ); say "$name rc=$? $(grep -a '✓' "$V/logs/audit-$name.log" | tail -1 | cut -c1-260)"
done
say "AUDITS DONE"
