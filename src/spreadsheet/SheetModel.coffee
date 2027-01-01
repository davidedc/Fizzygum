# SheetModel — the spreadsheet's SPARSE data model (spec docs/specs/dataflow-engine-spec.md
# §9.1). A plain class (NOT a Widget): the SimpleSpreadsheetWdgt HAS-A one as @model, and holds a
# back-reference here as @sheetWidget (the "sheet" a cell belongs to == this model; the widget
# that paints it == @sheetWidget). Cells are stored SPARSELY in a Map keyed by address string
# ("A1") — only cells the user has touched exist, so an empty 1000×1000 sheet costs nothing.
#
# This class owns the ADDRESS ALGEBRA (letters<->column-index, "A1"<->{col,row}) and the cell
# store; the CELL's own compute/serialize behaviour lives on SheetCellRecord, and the
# source->function compile lives on Formula (core, src/dataflow). Nothing here is time- or paint-dependent
# (the model is a pure function of the committed sources) — determinism stays intact.

class SheetModel

  # a plain data class, but it lives in the widget tree and must be DEEP-COPIED per sheet (so a
  # duplicated sheet gets its OWN model, not a shared reference) — handled automatically by the
  # Duplicator's generic walk, with no per-class opt-in needed. @cells (a Map) copies via the
  # Duplicator's own Map handler; @sheetWidget maps to the copied widget through the copier's
  # identity tracking.

  # canonical cell-address shape: 1–2 uppercase letters + a 1-based row 1..9999, written ONCE.
  # `looksLikeCellRef` is the ANCHORED full-string test; cellRefScan is the same grammar
  # un-anchored and boundary-guarded, built from this pattern, for finding the references in a
  # formula's source (the client-name pattern a cell hands its Formula: SheetCellRecord.commitSource).
  @cellAddressPattern: /^[A-Z]{1,2}[1-9][0-9]{0,3}$/

  @looksLikeCellRef: (name) -> SheetModel.cellAddressPattern.test name

  # A FRESH global regex each call (a /g regex carries lastIndex between uses). The `(?<![\w$.])`
  # lookbehind excludes property access, so `foo.A1` is NOT a reference; `(?![\w$])` excludes
  # longer identifiers. JS lookbehind is supported on every engine the suite runs (current
  # Chrome/Puppeteer, Playwright WebKit, production Safari >= 16.4).
  @cellRefScan: ->
    new RegExp "(?<![\\w$.])" + SheetModel.cellAddressPattern.source[1...-1] + "(?![\\w$])", "g"

  constructor: (@sheetWidget) ->
    # address string ("A1") -> SheetCellRecord. Insertion order is irrelevant (paint walks it,
    # order-independent) — but a Map keeps lookup O(1) and serializes as a $Map record.
    @cells = new Map

  # ── address algebra ────────────────────────────────────────────────────────────────────────

  # 0-based column index -> spreadsheet letters (0->A, 25->Z, 26->AA, …). Bijective with
  # lettersToCol. (Same loop as SimpleSpreadsheetWdgt._colToLetters, centralised here now that the
  # model owns addressing; the widget delegates.)
  colToLetters: (col) ->
    s = ""
    n = col
    loop
      s = String.fromCharCode(65 + (n % 26)) + s
      n = Math.floor(n / 26) - 1
      break if n < 0
    s

  # spreadsheet letters -> 0-based column index (inverse of colToLetters).
  lettersToCol: (letters) ->
    n = 0
    for i in [0...letters.length]
      n = n * 26 + (letters.charCodeAt(i) - 65 + 1)
    n - 1

  # {col,row} (both 0-based) -> address ("A1"); rows display 1-based, so row 0 -> "1".
  addressFor: (col, row) -> @colToLetters(col) + (row + 1)

  # address ("A1") -> {col,row} (both 0-based), or undefined if it is not a cell address.
  colRowFor: (address) ->
    return undefined unless SheetModel.looksLikeCellRef address
    m = address.match /^([A-Z]{1,2})([0-9]+)$/
    return undefined unless m?
    {col: @lettersToCol(m[1]), row: (parseInt(m[2], 10) - 1)}

  # ── cell store ─────────────────────────────────────────────────────────────────────────────

  cellAt: (address) -> @cells.get address

  # the record for an address, creating an empty one if absent (an edit target always exists).
  getOrCreateCellAt: (address) ->
    existing = @cells.get address
    return existing if existing?
    record = new SheetCellRecord @, address, ""
    @cells.set address, record
    record

  # the raw VALUE at an address (undefined for an untouched cell) — what the grid PAINTS / a Color mounts.
  valueAt: (address) -> @cells.get(address)?.value

  # the EXPORTED value at an address (spec §9.3): what a REFERENCE to the cell yields — a
  # widget-valued cell exports its widget's exportedValue(), everything else exports itself.
  # References resolve through here (SheetCellRecord.dataflowRecompute, as its formula computes), keeping @value the raw
  # widget for presentation while dependents consume the scalar it exports.
  exportedValueAt: (address) -> @cells.get(address)?.exportedCellValue()

  # paint / recompute helper: visit every stored cell as (record, address).
  forEachCell: (fn) -> @cells.forEach fn

  # true while no cell holds anything the user put there: an entry (a source or a dropped widget)
  # or a format. The store's size does not answer this, because a record can exist and be empty: a
  # formula's reference creates the record it names, and Delete clears an entry but keeps the cell.
  # (Whether a closed sheet is worth offering to save: SpreadsheetWdgt.)
  isBlank: ->
    for record from @cells.values()
      return false if record.source.trim() isnt "" or record.widgetEntry? or record.format?
    true
