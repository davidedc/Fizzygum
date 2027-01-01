# SheetCellRecord — one grid cell, and the dataflow NODE the engine holds by identity (spec
# docs/specs/dataflow-engine-spec.md §9.2/§9.6). A plain class (NOT a Widget): stored in the
# SheetModel's sparse Map; the grid PAINTS it (no widget-per-cell), so it carries data + compute
# behaviour, never geometry.
#
# ── PERSISTENT vs DERIVED state ──────────────────────────────────────────────────────────────
# Persistent (serialized): {@sheet, @address, @source, @widgetEntry}. @source IS the cell's
# CoffeeScript ("everything is CoffeeScript", spec §9.2 — `42`, `"total"`, `A1 * 2` are all just
# source). @widgetEntry (F4) is the OTHER kind of entry: a desktop widget DROPPED into the cell
# IS the cell's value — no formula (source stays blank). Prototype default undefined, own-only-when-set
# (the 6a idiom: a formula cell serializes byte-for-byte as before); when set it serializes as an
# in-structure $r reference to the widget, which rides the tree as the cell's hosted child, and
# the Duplicator remaps it to the copy — save AND duplicate free (spec §2). Its LIFECYCLE is
# owned by the GESTURES, never by commitSource (pure source machinery): SET by the drop
# (CellWdgt._reactToChildDropped), CLEARED by a user edit-commit on the cell
# (SimpleSpreadsheetWdgt._acceptEditNoSettle — typed content of any kind replaces the widget) and by
# the drag-out (CellWdgt._reactToChildGrabbed).
# Derived (rebuilt on load and on duplicate, so neither a save nor a copy carries them — declared in
# @serializationTransients and @copyTransients):
#   @formula      my source compiled, once, at my commit (commitSource): a Formula, the function with
#                 the names bound as its parameters (cell refs / helpers / time). Held only while it
#                 RUNS: a cell that is blank, whose source does not compile or whose commit a loop
#                 rejected holds none, and its @value is known from the commit
#   @value        the last computed value (what the grid paints, what references pull)
#   @errorFlag    true when @value is a FormulaError (the grid paints it distinctly)
# A Formula holds a function, and the serializer THROWS on a function-valued own-property it meets
# (the transients check runs BEFORE that), so declaring @formula is MANDATORY for saving to work
# at all — not hygiene. On restore the SHEET recommits every cell (recompile + re-mark stale),
# rebuilding all three; the same recommit re-declares the engine edges — so the engine
# needs no serialized state (spec §2, the derived-index philosophy the cells share).
#
# ── NODE PROTOCOL (see DataflowEngine header) ────────────────────────────────────────────────
#   dataflowRecompute() -> value   compute my formula, cache @value + reconcile the socket,
#                                  return the EXPORTED form (the engine cutoff compares old vs
#                                  returned; exporting makes a dragged widget-valued cell propagate).
#   dataflowValue()     -> value   the EXPORTED form too (spec §9.3).
#   dataflowNoteError(error)       a throw of my formula becomes my "ERR" value (error-as-value).
#   dataflowApply                  not needed (a cell displays its own value; it pushes onto no
#                                  other node's property).
#
# ── VALUE vs EXPORTED VALUE (spec §9.3, Phase 4) ─────────────────────────────────────────────
# @value is the raw computed value (a number, a Color, a FormulaError, or — Phase 4 — a live Widget
# the sheet mounts in a socket). A REFERENCE to the cell, and the engine's cutoff, see the EXPORTED
# form (exportedCellValue): a widget-valued cell exports its widget's exportedValue() so a mounted
# slider's number flows downstream; everything else exports itself.

class SheetCellRecord

  # deep-copied per sheet (a duplicated sheet gets its OWN records). The three derived fields are left
  # out of a copy as they are left out of a save, and rebuilt the same way: the copied sheet recommits
  # every cell (SimpleSpreadsheetWdgt._reactToBeingCopied marks each stale; the next drain computes its
  # value), as a loaded one does (_afterDeserialization). Until then the copy's records hold none of
  # them. So a formula's value of any kind -- a RegExp, an Error, a DOMRect, which no copy carries --
  # never meets the copier (Duplicator's Note 5).

  @serializationTransients: ["formula", "value", "errorFlag"]
  @copyTransients: ["formula", "value", "errorFlag"]

  # F4 widget-entry kind (see the header): a DROPPED desktop widget as the cell's value.
  # PERSISTENT (deliberately NOT in @serializationTransients) but a PROTOTYPE default — only a
  # cell that actually received a drop carries the own property.
  widgetEntry: undefined

  # the cell's FORMAT (docs/archive/spreadsheet-ux-plan.md R5): how its value shows — a plain object
  # whose keys, each optional, are bold, italic, fontName, fontSize (px at 100%), align ("LEFT" /
  # "CENTER" / "RIGHT"), fill (a Color) and decimals. DOCUMENT state, so it is saved, copied with
  # the sheet, and survives scroll and zoom; never touched by a commit, so clearing a cell keeps it.
  # Written through SimpleSpreadsheetWdgt.setCellStyle (a fresh object each time, never mutated in
  # place), or set whole as a sheet is built (SampleSheetApp). A PROTOTYPE default: only a formatted
  # cell carries the own property.
  format: undefined

  # @sheet is the owning SheetModel ("the sheet the cell belongs to"); @sheet.sheetWidget is the
  # SimpleSpreadsheetWdgt that paints it and serves as the formula scope (@ inside a formula).
  constructor: (@sheet, @address, @source = "") ->
    @formula   = undefined
    @value     = undefined
    @errorFlag = false

  # ── commit: my source, compiled, and my reactive edges (re)declared ──────────────────────

  # TAKE `newSource` AS MY SOURCE: compile it ONCE (Formula) and (re)declare my reactive dataflow edges.
  # The single entry every entry of a cell takes (the sheet's commit path, a clear, a dropped widget's
  # blank-commit, a program) and the recommit that rebuilds a restored or duplicated sheet (spec §2), so
  # it is idempotent: every path first drops the edges of the formula I held (my reference edges, a cell
  # I named and a time source). A cell-shaped reference `A1` becomes an edge refCell -> me, so editing A1
  # re-runs me; a time name becomes an edge from its source (Formula.declareTimeEdgesInto). My VALUE
  # follows at the drain: whoever commits marks me stale.
  #   What holds NO formula afterwards, its value known now: a BLANK source (undefined; I stay a node, so
  # my downstream references reactively see `undefined` -- full node-death, removeAllEdgesOf, is the
  # sheet's destroy), a source that does not compile (the formula's "SYNTAX" error), and a reference
  # that would close a directed cycle, which rejects the commit with a "LOOP" value and declares NO
  # edges (spec §7).
  commitSource: (newSource) ->
    @source = newSource
    engine = world?.dataflow
    engine?.removeReferenceEdgesInto this
    formula = new Formula newSource, SheetModel.cellRefScan()
    unless formula.compiledFn?
      @formula   = undefined
      @value     = formula.error
      @errorFlag = @value?
      return this

    # cycle check BEFORE wiring: check each new edge (refCell -> me) against the pre-commit graph
    # (my old reference edges already dropped). Any cycle ⇒ reject with "#LOOP", declare NO
    # edges. wouldCloseCycle also catches the trivial self-reference (`A1` inside A1).
    refCells = []
    for name in formula.clientNames
      refCell = @sheet.getOrCreateCellAt name
      if engine?.wouldCloseCycle refCell, this
        @formula   = undefined
        @value     = new FormulaError "LOOP"
        @errorFlag = true
        return this
      refCells.push refCell
    refCells.forEach (refCell) => engine?.addEdge refCell, this
    formula.declareTimeEdgesInto this, engine  if engine?
    @formula   = formula
    @errorFlag = false
    this

  # ── dataflow node protocol ───────────────────────────────────────────────────────────────

  dataflowRecompute: ->
    # F4 widget-entry FIRST: a dropped widget IS the value — no formula runs, and the branch-1
    # reconcile RETAINS the mounted instance (identity match). Checked before everything so the
    # entry kind wins over any leftover compiled state (there is none by construction: the drop
    # blank-commits the source).
    return @_cacheValue @widgetEntry if @widgetEntry?
    # A blank, syntax-errored or loop-rejected cell holds no formula: its @value is already
    # resolved (undefined, or a FormulaError set by commitSource). Route it through _cacheValue
    # anyway so the socket reconcile drops any widget the cell used to show (e.g. blanking a Color).
    return @_cacheValue @value unless @formula?
    # `@` inside my formula is the sheet widget (full world access, no sandbox — spec §9.2), and a
    # cell reference reads the referenced cell's EXPORTED value (a widget-valued cell yields its
    # widget's exportedValue; a scalar/Color yields itself — spec §9.3). A reference to an errored
    # cell makes me that SAME error, before my formula runs (Formula.valueFor). A formula THROW is
    # caught by the engine (_processNode) → dataflowNoteError below turns it into an "ERR" value.
    @_cacheValue @formula.valueFor @sheet.sheetWidget, (address) => @sheet.exportedValueAt address

  # What the engine's equal-value cutoff compares and what dataflowValue exposes: the EXPORTED form
  # (spec §9.3). A widget-valued cell exports its widget's value, so dragging a mounted slider —
  # which changes its number but NOT the widget's identity — reads as a change and propagates to
  # dependents (a Widget has no `.equals`, so an identity cutoff on the widget would wrongly stop).
  dataflowValue: -> @exportedCellValue()

  # The value a REFERENCE to this cell yields (spec §9.3): a widget-valued cell exports its widget's
  # value — read through Widget.exportedValue, i.e. from the widget's declared PRINCIPAL PIN, and
  # this is that reader's first live CONSUMER — or the widget itself if it exports nothing; a scalar
  # / Color / FormulaError exports itself. @value stays the raw widget so the sheet can present it
  # (branch 1); THIS is what flows.
  exportedCellValue: ->
    v = @value
    return v unless v instanceof Widget
    v.exportedValue() ? v

  # The engine calls this when my formula THREW mid-recompute: force-resolve to an "ERR" value so
  # the drain cannot spin on the cell and references propagate the error (spec §5/§9.6). Detail is
  # logged to the console OUTSIDE the drain by the engine.
  dataflowNoteError: (error) ->
    @_cacheValue new FormulaError "ERR", (error?.message ? textOfThrownValue error)

  # Cache the computed value AND reconcile the cell's CellWdgt (spec §9.4 classify → present): the sheet
  # hosts/RETAINS a live widget (branch 1), mounts a swatch (branch 2), or paints the scalar text
  # (branch 3) into the cell's widget. The reconcile RETURNS the value to actually cache — for a
  # widget-valued cell that keeps its existing widget, the RETAINED instance (so a dragged/restored
  # widget survives its own markStale, spec §13), else `v` unchanged. This runs inside the drain's
  # layout settle (DataflowEngine._drainOnePass wraps the pass), so the reconcile is a NoSettle core.
  # Then RETURN the EXPORTED form — the engine's cutoff compares old vs returned (NOMENCLATURE: dataflow
  # "caches/recomputes", it does not "settle"). Repaint is the VIEW's business, not this record's:
  # every reconcile branch self-invalidates (the sheet's own _changed() on host, the cell's own
  # _changed() in showScalarNoSettle) — a damage rect, never a relayout.
  #   The record holds `v` BEFORE the sheet presents it: what the presentation reads of the record
  # (the formula bar's error message for the selected cell, the row's text spill, a number's default
  # alignment) is the value being presented, never the one it replaces.
  _cacheValue: (v) ->
    sheetWidget = @sheet.sheetWidget
    @value     = v
    @value     = sheetWidget._reconcileCellNoSettle this, v if sheetWidget?
    @errorFlag = @value instanceof FormulaError
    @exportedCellValue()
