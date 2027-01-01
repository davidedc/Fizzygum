# FormulaError — a failed computation IS its holder's value (spec docs/specs/dataflow-engine-spec.md
# §9.6: "errors are values"). A formula's holder is a sheet's cell or a calculating node (Formula). A
# holder whose formula is in error is SETTLED: the dataflow drain moves on (it never spins on a
# throwing node) and the holder shows the error's badge where it shows its value. A cell's value IS
# the error, and its references receive and PROPAGATE it (a formula reading an errored cell yields
# that same error, short-circuit: Formula.valueFor). A calculating node shows the badge and delivers
# nothing: what it drives keeps the last value it computed (CalculatingPatchNodeWdgt.recalculateOutput).
#
# Kinds:
#   "SYNTAX"  the source did not compile (Formula)
#   "ERR"     the formula threw at recompute (the holder's dataflowNoteError)
#   "LOOP"    the commit would close a reference cycle (spec §7; a cell's: SheetCellRecord.commitSource)
#
# A plain class (NOT extends Error — same reasoning as SerializationError: avoid a phantom boot
# dependency and keep it a trivial value). Immutable in spirit (see the purity law, spec §9.5):
# operations never mutate it; propagation passes the SAME instance along.

class FormulaError

  # immutable (spec §9.5 purity law) — like Color, a deep copy can KEEP THE REFERENCE rather than
  # clone it (and a holder's error value is rebuilt on recommit anyway). This also spares the copier
  # a deepCopy it would otherwise demand of every error-valued cell.
  keptByReferenceOnDeepCopy: true

  constructor: (@kind, @message = "") ->

  # what the holder paints and what toString-based presenters show: a terse badge like "#SYNTAX".
  # The full message rides in @message (a sheet's formula bar shows it for the selected cell).
  toString: -> "#" + @kind
