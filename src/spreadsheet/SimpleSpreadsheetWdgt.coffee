# SimpleSpreadsheetWdgt — the spreadsheet's grid (spec docs/specs/dataflow-engine-spec.md §9.1; Phase 8
# "widgetise the grid" + follow-on F5; the page, the formula bar, zoom, formatting and the keys are
# docs/archive/spreadsheet-ux-plan.md). Every visible thing but my page edge is a real child widget:
# the FORMULA BAR across my top (SheetFormulaBarWdgt: the selected cell's address and source, an
# error's message, the zoom control); the data cells (CellWdgt, one per cell of the viewport,
# DERIVED from my extent: a bigger window shows more cells, the last column/row possibly partial —
# each the VIEW of its SheetCellRecord) inside a SheetCellsPanelWdgt; the header cells
# (SheetHeaderCellWdgt: column letters, row numbers, the corner) as direct children, kept OUTSIDE
# the panel so a scroll clip can never touch the frozen headers. Each widget paints its own fill,
# its own TOP+LEFT grid edges (edge-ownership + the crossing rule — see paintGridEdges) and — the
# selected cell — its own selection ring; every label/value is a CHILD widget (hosted value /
# presenter / passive StringWdgt text — "scalar text is a StringWdgt child, period", owner
# direction 2026-07-24). I am a PAGE in my window (wantsWindowPageGutter), and my own paint is only
# the page's edge, over my children (SheetAppearance). I am the model owner, the formula scope,
# the editor focus for every click in me (focusesAsAWhole) and, while I am it, the keyboard's
# receiver, and the geometry authority (the sizes below, times my zoom).
#
# Widgetising is owner direction (2026-07-05 cells; 2026-07-17 headers + chrome — plan §3-F F5,
# with the byte-identity receipts): full Fizzygum composability — everything the user sees is a
# real, inspectable, live-editable widget, not a paint artifact. Widget count is bounded by the
# VIEWPORT, not the sparse model (an off-screen cell — Z99 in a formula — is still a live
# dataflow node whose record recomputes with NO widget; scroll — F1 — materialises/recycles
# the viewport's widgets, hiding-not-destroying the widget-VALUED ones). The dataflow layer
# operates on RECORDS, never widgets, so correctness is independent of what is materialised.
#
# The data lives in @model (a SheetModel, sparse Map keyed "A1"); each cell is a SheetCellRecord
# — a dataflow NODE. Committing an edit compiles the source once (FormulaCompiler) and marks the
# cell stale (world.dataflow.markStale); the once-per-cycle dataflow drain then recomputes it and
# the cell's CellWdgt repaints — the engine's FIRST live client. This widget is also the formula SCOPE
# (`@` inside a formula is this SimpleSpreadsheetWdgt: full world access, no sandbox — spec §9.2).
#
# SCOPE + DEVIATIONS (recorded in the plan's Phase-2a/2b/8 + §3-F F1/F6 notes):
#   - SCROLL (F1) + RESIZE (F6): the LOGICAL sheet (sheetCols×sheetRows, 26×100) is larger
#     than the viewport (DERIVED from the sheet's extent since F6 — default 5×10, partial
#     edge cells when the granted extent isn't cell-quantized, backdrop past the sheet edge);
#     the sheet owns its view origin (viewOriginCol/Row — cell-quantized, never
#     sub-cell) and scrolls by WHEEL (the `scrolledBy` entry below, with the ViewportWdgt-style
#     at-limit escalation), by KEYBOARD scroll-follow (arrows past the viewport edge shift
#     the origin minimally) and through its two PINS, "scroll column" and "scroll row", which a
#     wire drives and a slider bound to them follows (`pins`). Deliberately NOT a
#     ViewportWdgt: frozen headers, the origin-0 byte-identity constraint (an unscrolled sheet
#     renders pixel-for-pixel as pre-F1), and cell-quantized steps don't fit its pixel model.
#     It presents the two scroll indicators every viewport shows all the same, from the base
#     it shares with ViewportWdgt (ScrollIndicatorHostWdgt): over its DATA REGION (never over
#     the frozen headers or the formula bar), each bar driving and following one of the two
#     pins, so a bar moves the view by whole columns or rows ("what I answer my base", below).
#     THE VIEWPORT INVARIANT (maintained by _reconcileViewportNoSettle, re-established on
#     restore whatever mix the snapshot carried): exactly one VISIBLE CellWdgt per on-screen
#     address, at the viewport rect of (address − origin); exactly one HIDDEN CellWdgt per
#     OFF-screen widget-VALUED cell (the hidden-rich-cell exemption — its hosted widget keeps
#     riding the tree so its runtime state survives save/load, spec §13 retain-and-remount
#     extended to scroll); nothing else. @_cells indexes both. An in-progress edit COMMITS
#     before any scroll (the click-away-commits precedent), so the overlay editor never has to
#     move mid-edit.
#   - Cell text is 12px Arial (SWCanvas ships Arial/Times/Courier atlases only —
#     src/boot/extensions/SWCanvasElement-extensions.coffee), left-aligned; centring is later polish.
#     Each CellWdgt now clips to its own rect, so an over-long value no longer bleeds sideways.
#   - EDITING is STANDARD CARET editing (the 2026-07-24 standard-caret arc, replacing 2b's
#     buffer-driven v1): the editing cell mounts a real editable overlay StringWdgt
#     (isEditable + alwaysEditsInline, at the resting scalar-text inset) and the sheet
#     enters it via world._editNoSettle — the standard CaretWdgt does ALL the text work
#     (typing, click-positioning, arrows, selection). The sheet keeps the EDIT STATE and the
#     grid semantics: type-to-edit replace / Enter / F2 / double-click-at-slot start an
#     edit; Enter commits and Escape reverts via the caret's accept/cancel escalations
#     (fired from the editor, landing on the CellWdgt, forwarded to acceptCellEdit /
#     cancelCellEdit); acting elsewhere commits (the pointer funnel accepts, wheel commits
#     before scrolling). A DANGLING edit — a caret torn down by a path that fires no
#     escalation (a put-away, the flip to view mode, among others) — resumes on the sheet's next
#     key while its editor stands, shows and takes typing, the key acting as on the live edit;
#     otherwise that key ends it through the commit, as a click elsewhere in the sheet does
#     either way: the commit writes what the editor holds, but nothing in view mode or once the
#     editor's cell has left the viewport (processKeyDown, _acceptEditNoSettle). While the caret
#     edit is live this widget's processKeyDown IGNORES keys (the caret owns them; the
#     receivers-Set dispatch snapshot in KeydownInputEvent keeps the edit-starting key from
#     double-delivering into the fresh caret); Tab is swallowed at the cell. Multi-line
#     editing stays deferred (spec §9.1).
#
# Keyboard selection + editing use the standard receiver path (world.keyboardEventsReceivers, which
# I join when built, + processKeyDown, which acts while I am the editor focus, show and no caret is
# live); never a DOM listener.
# I HOLD AN EDIT MODE, my own (providesAmenitiesForEditing; my window's strip switches it with its
# pencil, as every Maker's). In VIEW mode I am a sheet to read and to use: I take no entry -- my edit
# start, commit and clear refuse (_takesEntry), and my cells' drop and drag-out with them -- my headers
# are put away, my gridlines recede and my formula bar shows the selected cell's source as plain text;
# the arrows, Tab, the wheel, the zoom and a widget living in a cell (a slider) still act. I take no
# entry either while I sit in view-mode content (sitsInViewModeContent: nested in a document whose
# window shows the eye), whatever my own mode.

class SimpleSpreadsheetWdgt extends ScrollIndicatorHostWdgt

  # F6: the sheet CLIPS at its bounds, as a ClippingWdgt (my base is one) — ONE clip for
  # everything. Partial edge cells stick past the cells panel's right/bottom edge and the panel's own clip crops them; but
  # partial-column/row HEADERS are direct sheet children OUTSIDE the panel (frozen), and
  # without a sheet-level clip they would paint past the sheet's edge into the window. At
  # the default size the clip crops nothing (chrome + cells tile the sheet rect exactly) —
  # byte-identity proven by the whole pre-F6 suite, not argued.

  # transient UI state (rebuilt by interaction or from the tree, never document data): the
  # in-progress edit is dropped from a snapshot (a mid-edit save restores to a settled,
  # not-editing sheet; the editor WIDGET lives on the editing cell, whose re-index sweep drops
  # it). The cell INDEX (@_cells: address → CellWdgt) and the CHROME handles (@_cellsPanel, the
  # @_headerCells map) are transient too — but note the widgets themselves are ordinary children
  # and DO ride the tree: a widget-valued cell's live widget (a dragged slider's position)
  # survives save/load (spec §13 retain-and-remount), while the CHROME (panel + header cells) is
  # DERIVED and is destroyed + rebuilt from the geometry constants on restore. On restore the
  # index is rebuilt from the snapshot's cells (_reindexCellsNoSettle → _recommitAllCells →
  # drain → reconcile): a DERIVED presenter (a Color's swatch, spec §9.4 "one-way glass") is
  # rebuilt from the value, a scalar repaints, a state-bearing value-widget is RETAINED.
  # @model / @selected* ARE document state and serialize normally.
  @serializationTransients: ["_editing", "_editCol", "_editRow", "_editInBar", "_cells", "_cellsPanel", "_headerCells", "_fillPickAddress"]

  # the grid's geometry at 100% (no column resize in v1): the sizes below are what ZOOM multiplies
  # (zoomFactor, and the _colW / _rowH / _headerW / _headerH readers every placement goes through),
  # so nothing reads them directly to place a pixel. The VIEWPORT — how many cell widgets are
  # materialised + visible at once — is DERIVED from the sheet's applied extent (F6, the
  # _viewportCols/Rows* derivations below): a bigger window shows MORE of the sheet, the last
  # visible column/row possibly PARTIAL (clipped). defaultViewportCols/Rows only size the
  # DEFAULT fresh-sheet extent (defaultExtent). sheetCols/sheetRows are the LOGICAL sheet the
  # viewport scrolls over (F1 — still far under the address grammar's ZZ9999 ceiling). Cells are
  # CONTENT, not chrome targets (visual-design-system §4.2): a finger is served by the formula bar
  # and by zoom, never by 44-tall rows.
  headerColWidth: 48     # the left row-number header column
  headerRowHeight: 36    # the top column-letter header row
  colWidth: 104
  rowHeight: 36
  textInset: 4           # a cell's or a header's text stands this far in from its left edge
  defaultViewportCols: 5   # the default open size's viewport columns…
  defaultViewportRows: 10  # …and rows
  sheetCols: 26          # logical columns A..Z
  sheetRows: 100         # logical rows 1..100

  # ZOOM: the sheet is laid out again at its sizes times this factor — never scaled as a picture,
  # which blurs the text — so the cells, the headers, their text and its inset grow or shrink while
  # every hairline (gridlines, the page edge, the selection ring) keeps its width, and the formula
  # bar, the toolbar and the window keep theirs (they are the controls, at the size a finger needs).
  # A hosted widget grows with its cell, which sizes it. One of ZOOM_LEVELS. The smallest is where
  # the 16 px text reaches 9.6 px, over the 9 px the software renderer can draw. A PROTOTYPE
  # default, own-only-when-zoomed (the viewOrigin idiom below), and DOCUMENT state: a saved zoomed
  # sheet restores zoomed.
  zoomFactor: 1
  ZOOM_LEVELS: [0.6, 0.75, 1, 1.25, 1.5, 2]

  # the view origin (F1): the sheet-space col/row of the viewport's top-left cell. PROTOTYPE
  # defaults, own-only-when-scrolled (the 6a idiom): an unscrolled sheet serializes byte-for-byte
  # as before F1, and a pre-F1 snapshot deserializes to origin 0 through the prototype (the
  # deserialize path skips the constructor). DOCUMENT state — a saved scrolled sheet restores
  # scrolled — so deliberately NOT in @serializationTransients. Read and written from outside as my
  # two scroll pins (`pins`); _scrollByNoSettle is their one writer.
  viewOriginCol: 0
  viewOriginRow: 0

  # the selection: a single cell (0-based col/row); v1 always has one selected
  selectedCol: undefined
  selectedRow: undefined

  # the sparse data model — this widget owns it and is its formula scope
  model: undefined

  # editing state: which cell is being edited, and whether the caret is in the formula bar's text
  # (_editInBar) or in the editor WIDGET the editing cell holds. Either way the other one shows the
  # same text, kept in step as it is typed (reactToKeystroke).
  _editing: undefined
  _editCol: undefined
  _editRow: undefined
  _editInBar: undefined

  # the cell index (address → its CellWdgt) and the chrome handles: the data-cells container and
  # the header-cell index ("kind:index" → SheetHeaderCellWdgt), TRANSIENT — rebuilt on restore by
  # _reindexCellsNoSettle, never adopted from a snapshot — and the formula bar, which IS adopted:
  # it rides a snapshot or a copy as my child and is re-attached and re-synced, never rebuilt there
  # (building its zoom button would open a settle inside the copy and restore notifications). My two
  # scroll bars (my base's vBar and hBar) are adopted the same way and for the same reason: a slider
  # settles as it is built.
  _cells: undefined
  _cellsPanel: undefined
  _headerCells: undefined
  _formulaBar: undefined
  # the cell the fill tool's colour prompt is choosing for (pickFillFor → setFillOfSelection)
  _fillPickAddress: undefined

  constructor: ->
    super()
    # selection is a single cell (0-based col/row); v1 always has one selected
    @selectedCol = 0
    @selectedRow = 0
    # the sparse data model — this widget owns it and is its formula scope (see FormulaCompiler)
    @model = new SheetModel @
    # editing state (which cell is being edited; the editor WIDGET lives on the editing
    # cell, and the standard caret types straight into it); undefined / false until an edit begins
    @_editing = false
    @_editCol = undefined
    @_editRow = undefined
    @_editInBar = false
    # the page's edge, painted over my children (SheetAppearance); otherwise I paint nothing
    @appearance = new SheetAppearance @
    # cell index (spec §9.3/§9.4 classify→present): address → its CellWdgt. Every VISIBLE cell has one
    # (the viewport, materialised by _reconcileViewportNoSettle below — plus one HIDDEN one per
    # off-viewport widget-VALUED cell, F1); each renders its own value —
    # a hosted value-widget (branch 1) / presenter (branch 2) / painted scalar text (branch 3). TRANSIENT
    # (the CellWdgts themselves ride the tree as children; this index is rebuilt from them on restore by
    # _reindexCellsNoSettle, and the drain reconciles each — see _reconcileCellNoSettle).
    @_cells = new Map
    # chrome handles (F5): the data-cells container and the header-cell index ("kind:index" →
    # SheetHeaderCellWdgt). TRANSIENT + DERIVED: destroyed and rebuilt from the geometry
    # constants on restore (_reindexCellsNoSettle), never adopted from a snapshot.
    @_cellsPanel = undefined
    @_headerCells = new Map
    @_formulaBar = undefined
    # the formula bar + headers + one cell — the smallest extent at which the viewport
    # derivations still answer a 1×1 viewport (F6; the __commitExtent leaf enforces this floor on
    # every commit). An OWN field, set after super: the Widget constructor sets its own 5,5, so a
    # prototype default here would be shadowed. (An older snapshot restores its saved floor —
    # harmless: the derivations' Math.max 1 floor degrades gracefully below one cell.)
    @minimumExtent = @_leastExtent()
    @_applyExtent @defaultExtent()
    # materialise the widget chrome and my scroll bars, then the viewport's grid of cell widgets,
    # then arrange the bars: my view funnel (NoSettle: the enclosing openFrameWith settles once — the
    # DegreesConverterApp orphan-construction idiom; a deserialize/duplicate skips the constructor
    # and restores/copies the cells and the bars instead, which _reindexCellsNoSettle then adopts
    # through the same funnel — no double grid).
    @_reDeriveViewNoSettle()
    # I hear the keyboard from the start and act on it while I am the editor focus, show and no
    # caret is live (processKeyDown). A copy and a restore are receivers
    # through the membership they carry (Widget's copy hook, the serializer's marker).
    world.keyboardEventsReceivers.add @
    return

  colloquialName: -> "spreadsheet"

  # I am a PAGE, a surface you work on (visual-design-system §4.10): a window keeps its page gutter
  # around me on every side and between me and a docked toolbar, and I draw my own edge
  # (SheetAppearance), because the window's lines do not run along mine.
  wantsWindowPageGutter: -> true

  # A click anywhere in me makes ME the editor focus, not the cell or label it hit: what the
  # editing tools act on is my SELECTION, whichever way it moved (a click, the arrows, Enter, Tab),
  # and I hand them my selected cell's style (textStyleSubject). WorldWdgt._setEditorFocusNoSettle
  # asks this of the widget a click or drop names and of its ancestors. A press on my scroll bars
  # is the one exception: a bar is chrome excluded from editor-focus tracking
  # (SliderWdgt.excludedFromEditorFocusTracking), so it scrolls me and leaves the focus where it
  # was, as the wheel and my window's title strip do.
  focusesAsAWhole: -> true

  # ...and, being the focus, I show my selection myself (the selected cell's ring), so no
  # editor-focus outline frames me (WorldWdgt._widgetBeingEdited asks focusesAsAWhole).

  # I hold an edit mode: my own dragsDropsAndEditingEnabled, which a window around me switches with
  # its pencil and answers its mode by (FrameWdgt.offersEditToggle, isInEditMode). So everything in
  # me, my cells and what they host, sits in view-mode content while I am viewing
  # (Widget.sitsInViewModeContent stops at a holder answering true), in my own window or bare.
  providesAmenitiesForEditing: true

  # ── my edit mode ─────────────────────────────────────────────────────────────────────────────

  # DO I TAKE ENTRY: a typed source, a clear, an edit's commit? While I am in edit mode myself and
  # sit in no view-mode content. Both halves, as every holder's own funnel asks them: my own mode
  # is mine to read (the walk of sitsInViewModeContent starts at my parent, so it never asks me
  # about me), and content in view mode around me holds me whatever my own mode. The ONE funnel of
  # my three entries (_startEditNoSettle, _acceptEditNoSettle, _clearSelectedCellNoSettle); my
  # cells' drop and drag-out ask the walk, which my own view mode answers for them.
  _takesEntry: ->
    @isInEditMode() and not @sitsInViewModeContent()

  # DO MY HEADERS SHOW? While I am in edit mode: the column letters and row numbers are what a
  # formula names a cell by, so they belong to writing one. In view mode they are put away and my
  # cells take their room. My OWN mode decides, never the content around me: my geometry follows
  # this answer (_headerW, _headerH), and I re-derive it only when my own mode flips, which I hear
  # (_noteMyModeFlippedNoSettle). PUBLIC: my cells' and my formula bar's paint read it.
  showsHeaders: ->
    @isInEditMode()

  # MY TWO MODE CORES (the family every holder of a mode writes: Widget's, ViewportWdgt's). Mine
  # write my flag, tell the world I stand in and the bar of the window around me, and re-derive my
  # look. To view mode an edit open in me is COMMITTED first, while I still take entry: acting
  # elsewhere commits (a click on another cell, a scroll, a zoom), and my own flip is one more
  # elsewhere. I enable no drops on myself: a drop lands on a CELL, whose funnel asks where it
  # stands.
  _enableDragsDropsAndEditingNoSettle: ->
    return if @dragsDropsAndEditingEnabled
    @dragsDropsAndEditingEnabled = true
    @_noteMyModeFlippedNoSettle()
    # told once my mode has changed, as every core in this family tells it
    @parent?.showEditModeInBar?()

  _disableDragsDropsAndEditingNoSettle: ->
    return unless @dragsDropsAndEditingEnabled
    @_acceptEditNoSettle() if @_editing
    @dragsDropsAndEditingEnabled = false
    @_noteMyModeFlippedNoSettle()
    @parent?.showViewModeInBar?()

  # My mode flipped: the world I stand in announces it to whatever reads a mode (its editing tools,
  # a menu left open: WorldWdgt.noteEditModeChanged; the root is asked, never the global world,
  # since I can flip while detached), my least extent and my view re-derive (my headers come or go,
  # so every cell is placed again and my formula bar re-syncs: the view funnel), and I repaint
  # whole: my cells' gridlines and my formula bar's field read my mode as they paint, and a flip
  # moves none of them.
  _noteMyModeFlippedNoSettle: ->
    @root().noteEditModeChanged?()
    @minimumExtent = @_leastExtent()
    @_reDeriveViewNoSettle()
    @_fullChanged()
    return

  # ── geometry at the current zoom: every placement reads these, never the 100% sizes above ──
  _colW: -> Math.round @colWidth * @zoomFactor
  _rowH: -> Math.round @rowHeight * @zoomFactor
  # the headers' room: nothing while they are put away (showsHeaders), so the cells start at my
  # left edge and right under the formula bar
  _headerW: -> if @showsHeaders() then Math.round @headerColWidth * @zoomFactor else 0
  _headerH: -> if @showsHeaders() then Math.round @headerRowHeight * @zoomFactor else 0
  textInsetPx: -> Math.round @textInset * @zoomFactor
  # the formula bar's height: where the column headers start. It does not zoom.
  _gridTop: -> WorldWdgt.theme.spreadsheetFormulaBarHeight

  # the font a cell's text wears at the current zoom: the theme's cell role, its size (the cell's
  # own, from its format, or the role's) times the zoom, its weight, slant and family from the
  # cell's format where it sets them. A fresh object each time: a role is read by the text built
  # from it, never mutated.
  _cellFontRole: (format) ->
    base = WorldWdgt.theme.fonts.spreadsheetCell
    role = {family: base.family, size: base.size, bold: base.bold, italic: false}
    if format?
      role.size = format.fontSize if format.fontSize?
      role.bold = format.bold if format.bold?
      role.italic = format.italic if format.italic?
      role.family = format.fontName if format.fontName?
    role.size = role.size * @zoomFactor
    role

  # the font a header's label wears at the current zoom
  headerFontRole: ->
    base = WorldWdgt.theme.fonts.spreadsheetHeader
    {family: base.family, size: base.size * @zoomFactor, bold: base.bold}

  # the smallest extent: the formula bar, the headers while they show, and one cell
  _leastExtent: ->
    new Point (@_headerW() + @_colW()), (@_gridTop() + @_headerH() + @_rowH())

  # the picture a filed or aliased sheet wears (the generic object frame around it), and the one
  # its launcher wears through AppCatalog: the spreadsheet's own icon. The window (SpreadsheetWdgt)
  # answers through FrameWdgt's representativeIcon, which asks its content -- me.
  representativeIcon: ->
    new SpreadsheetIconWdgt

  # FILL-class window content (F6 — this DELETED the pre-F6 fixed-size overrides: the
  # initialiseDefaultFrameContentLayoutSpec grow-0/height-frozen flip, the fixed
  # preferredExtentForWidth and _setWidthSizeHeightAccordingly, and _gridWidth/_gridHeight).
  # The sheet now takes whatever extent the window grants — the default
  # FrameContentLayoutSpec is already grow 1 + canSetHeightFreely true, and the BASE Widget
  # protocol is exactly the fill-content protocol (V1): _setWidthSizeHeightAccordingly
  # applies the granted width and hands the height back, _applyHeight grants the free height,
  # preferredExtent answers the applied extent (which feeds the first-placement window hug
  # with defaultExtent below). The viewport DERIVES from that extent; a resize re-derives
  # chrome + viewport in _reLayout below. The default open size is SpreadsheetApp's: it opens
  # its window around defaultExtent. The pre-F6 AnalogClockWdgt fixed-size pattern (chosen in
  # Phase 2a for one-cycle settle determinism) is retired: the arrange below is idempotent and
  # settles in the same one pass.

  # the DEFAULT (fresh-sheet) extent: the formula bar over the exact default grid — the
  # construction extent, and what the first-placement window hug reads back through the base
  # preferredExtent. PUBLIC: SpreadsheetApp opens its window around it.
  defaultExtent: ->
    new Point (@_headerW() + @defaultViewportCols * @_colW()),
      (@_gridTop() + @_headerH() + @defaultViewportRows * @_rowH())

  # ── F6: the viewport DERIVES from the applied extent — never stored ──────────────────────
  # TWO derivation pairs; every consumer routes to the right one:
  #   PARTIAL (ceil) — a partially-visible column/row counts as ON-SCREEN. Consumers:
  #     viewport MEMBERSHIP (the reconcile) and — via the origin-clamped _visibleCols/Rows
  #     below — the materialise loops, the header-chrome build/trim, and the hit-test.
  #   FULL (floor) — only WHOLE columns/rows count. Consumers: the SCROLL CLAMP
  #     (_clampedViewOrigin), the wheel at-limit conditions, my scroll bars' overflow
  #     (_scrollAxisOverflows) and their scales (sliderRangeForPin), and scroll-follow
  #     (_scrollToShowSelectionNoSettle: the selection must end up FULLY visible, so the
  #     overlay editor never mounts on a clipped cell). At the max origin every remaining
  #     column is fully visible and residual pixels show BACKDROP (owner decision 2).
  # At the default size ceil == floor == 5/10 exactly (no residual pixels), so every
  # derivation answers the retired constants and the default render is byte-identical.
  # PURITY: these read APPLIED geometry (@width()/@height()) — legal at their call sites
  # (reconcile/clamps/arrange run after the extent is committed); they must never feed a
  # pure measure (preferredExtentForWidth stays the untouched base).
  _viewportColsPartial: -> Math.max 1, Math.min @sheetCols, Math.ceil((@width() - @_headerW()) / @_colW())
  _viewportRowsPartial: -> Math.max 1, Math.min @sheetRows, Math.ceil((@height() - @_gridTop() - @_headerH()) / @_rowH())
  _viewportColsFull: -> Math.max 1, Math.min @sheetCols, Math.floor((@width() - @_headerW()) / @_colW())
  _viewportRowsFull: -> Math.max 1, Math.min @sheetRows, Math.floor((@height() - @_gridTop() - @_headerH()) / @_rowH())

  # the partial viewport clamped to the LOGICAL REMAINDER at the current origin — the bound
  # the header build, the materialise loops and the hit-test share. Without the clamp, at the
  # max origin with residual pixels (there partial == full + 1) the partial count would
  # address a column/row PAST the sheet edge — those pixels are backdrop, not a 27th column.
  # (Found at implementation — recorded as an F6 landing deviation in the plan. For the
  # reconcile's pass-1 MEMBERSHIP test the clamp is a no-op — an indexed cell's address is
  # inside the logical sheet by construction — so one bound serves both passes.)
  _visibleCols: -> Math.min @_viewportColsPartial(), @sheetCols - @viewOriginCol
  _visibleRows: -> Math.min @_viewportRowsPartial(), @sheetRows - @viewOriginRow

  # my DATA REGION: from the headers' inner edges to my bottom-right corner, in my plane — the box
  # the cells panel spans, and the one my scroll bars run along (_scrollBarRunBox)
  _dataRegionBox: ->
    (@position().add new Point @_headerW(), @_gridTop() + @_headerH()).corner @bottomRight()

  # ── what I answer my base about my scroll indicators (ScrollIndicatorHostWdgt) ─────────────
  # The presentation is my base's: where a bar stands, how thick it is, when it shows, the hover pass
  # that fattens it, the frames a press meets, the arrange that announces my view. What I answer is
  # what scrolls here: my bars are built driving my two scroll pins (_buildChromeNoSettle), whose
  # scale I answer (sliderRangeForPin), and below, the box they run along and when each shows. My
  # thickness, margin and colour are my base's defaults (the theme's fat width, none, the role's).
  # Whether I can scroll is never a bar's: the wheel, the keys and the pins ask my own clamp.

  # my bars run along my data region, so neither stands over a frozen header or the formula bar,
  # and my scroll band is the data region's (a pointer over the zoom button or a header leaves the
  # bars thin)
  _scrollBarRunBox: ->
    @_dataRegionBox()

  # an axis overflows while my viewport shows fewer WHOLE columns (rows) than the logical sheet
  # holds: exactly when its pin has a scale (sliderRangeForPin), so a bar shows exactly when there is
  # a thumb to place
  _scrollAxisOverflows: (bar) ->
    if bar is @hBar then @sheetCols > @_viewportColsFull() else @sheetRows > @_viewportRowsFull()

  # ── the widgetised grid: panel + headers + one CellWdgt per visible cell (Phase 8 + F5/F1) ───

  # Materialise + RE-DERIVE the sheet's WIDGET CHROME from the current frame: the
  # SheetCellsPanelWdgt spanning the data region (extent follows the sheet's, F6) and one
  # SheetHeaderCellWdgt per VISIBLE column/row + the corner (direct children, OUTSIDE the
  # panel so the panel's scroll clip never touches the frozen headers). Headers are keyed by
  # viewport SLOT ("kind:index" — their LABELS derive from origin+slot at paint time, so a
  # scroll relabels them in place, F1; cell-quantized scroll means they never move). The
  # header COUNT is _visibleCols/Rows (F6): a resize builds/destroys the difference, and near
  # the sheet edge the count is ORIGIN-dependent too (no header over backdrop) — hence
  # every scroll re-runs this (my view funnel, _reDeriveViewNoSettle). My two SCROLL BARS are
  # chrome too: built here once, over the panel (my base places them, at the funnel's end).
  # Every piece is (re)PLACED absolutely from @position()
  # each pass (the _apply* equal-guards make the steady state free), which is what lets the
  # F6 _reLayout below subsume float-follow. Also re-homes every already-indexed cell into
  # the (fresh) panel — on the restore path the adopted cells (visible AND hidden rich, F1)
  # hang as direct children after the rescue, and the old panel is gone. The CELLS themselves
  # are materialised by _reconcileViewportNoSettle (F1 split this out of the old
  # _buildGridNoSettle: cells follow the view origin, chrome doesn't). IDEMPOTENT: every
  # piece is keyed (panel field / "kind:index" / bar field) and only built when missing —
  # never a double grid. NoSettle: runs from the constructor before the sheet is placed (the enclosing
  # openFrameWith owns the one settle), inside the re-index's enclosing settle on
  # restore/duplicate, inside scroll's settle, and from the _reLayout arrange.
  _buildChromeNoSettle: ->
    unless @_cellsPanel?
      panel = new SheetCellsPanelWdgt
      # my LOWEST child: everything laid over the data region (my scroll bars) stays above the
      # cells, also on a restore or a copy, where this fresh panel joins the bars I adopted
      @_addNoSettle panel, atIndex: 0
      @_cellsPanel = panel
    # my two scroll bars, wired to my two scroll pins by my base's builder: built ONCE, then adopted
    # by a restore or a copy (_reindexCellsNoSettle keeps them, as it keeps the formula bar), so no
    # slider, which settles as it is built, is built inside those two notifications (a restore of a
    # sheet that carries none builds them there, as it builds a missing formula bar)
    @_buildScrollBarsNoSettle "setViewOriginCol", "setViewOriginRow" unless @vBar?
    # the formula bar spans my top, the full width, and does not zoom (SheetFormulaBarWdgt)
    unless @_formulaBar?
      bar = new SheetFormulaBarWdgt
      bar.attachSheet this
      @_addNoSettle bar
      @_formulaBar = bar
    @_formulaBar._applyBounds @position(), new Point @width(), @_gridTop()
    @_formulaBar.syncNoSettle()
    # the panel spans the data region: from the headers to my bottom-right corner, re-applied
    # every pass, since the region follows my extent
    @_cellsPanel._applyBounds @_dataRegionBox()
    @_cells.forEach (cell) =>
      @_cellsPanel._addNoSettle cell unless cell.parent is @_cellsPanel
    @_deriveHeadersNoSettle()
    return

  # MY HEADERS, re-derived from my current frame, my view origin and my mode: the chrome build's
  # second half (_buildChromeNoSettle, which says when it runs). One SheetHeaderCellWdgt per VISIBLE
  # column and row, and the corner, each built when missing, placed and relabelled; the ones past
  # the viewport destroyed. Put away (showsHeaders: view mode) I keep none: the ones a flip left
  # are destroyed, and none is built until my mode shows them again.
  _deriveHeadersNoSettle: ->
    unless @showsHeaders()
      @_headerCells.forEach (header) -> header._fullDestroyNoSettle()
      @_headerCells.clear()
      return
    gridTop = @_gridTop()
    # (kind, topLeftOffset, extent, viewportSlot): the four loose geometry numbers are the two Point
    # tuples they always were, and `viewportSlot` moved to the TAIL because the corner header has none
    # -- with it in slot 2 the corner call had to write `undefined` past it to reach the
    # geometry (R3). Allocation is unchanged: the two Points were already being minted here.
    buildHeader = (kind, topLeftOffset, extent, viewportSlot) =>
      key = kind + ":" + (viewportSlot ? "")
      unless @_headerCells.has key
        header = new SheetHeaderCellWdgt kind, viewportSlot
        header.attachSheet this
        @_addNoSettle header
        @_headerCells.set key, header
      header = @_headerCells.get key
      header._applyBounds (@position().add topLeftOffset), extent
      # label child sync (create/retext/place) — every chrome-ensure path (build, scroll,
      # resize, restore) funnels here, so the origin-derived labels stay current in place
      header._syncLabelNoSettle()
      return
    visibleCols = @_visibleCols()
    visibleRows = @_visibleRows()
    headerW = @_headerW()
    headerH = @_headerH()
    colW = @_colW()
    rowH = @_rowH()
    buildHeader "corner", (new Point 0, gridTop), (new Point headerW, headerH)
    col = 0
    while col < visibleCols
      buildHeader "column", (new Point (headerW + col * colW), gridTop), (new Point colW, headerH), col
      col += 1
    row = 0
    while row < visibleRows
      buildHeader "row", (new Point 0, (gridTop + headerH + row * rowH)), (new Point headerW, rowH), row
      row += 1
    # TRIM (F6): headers beyond the current viewport (the window shrank, or the origin
    # reached the sheet edge and the ex-partial slot is backdrop now) are DERIVED chrome —
    # destroy them; a later grow rebuilds by key.
    @_headerCells.forEach (header, key) =>
      [kind, indexText] = key.split ":"
      index = parseInt indexText, 10
      if (kind is "column" and index >= visibleCols) or (kind is "row" and index >= visibleRows)
        header._fullDestroyNoSettle()
        @_headerCells.delete key
    return

  # Create + index + place ONE CellWdgt for `address` at viewport slot (slotCol, slotRow) —
  # the one birth site every cell goes through (the constructor-time grid, a scroll-in, and the
  # off-viewport widget-value mount all funnel here). The slot may be OUTSIDE the viewport (a
  # hidden rich cell's notional rect — integer, never painted while hidden); the caller hides
  # it in that case.
  _materialiseCellNoSettle: (address, slotCol, slotRow) ->
    cell = new CellWdgt address
    cell.attachSheet this
    @_cellsPanel._addNoSettle cell
    rect = @_cellRectLocal slotCol, slotRow
    cell._applyBounds (@position().add new Point rect.x, rect.y), new Point rect.w, rect.h
    @_cells.set address, cell
    cell

  # ── my view: the one funnel every change of it ends in ──────────────────────────────────────

  # THE VIEW FUNNEL. Every change of my view origin, and of the range it runs over, ends here: the
  # mover (_scrollByNoSettle: the wheel, the keys' scroll-follow, a scroll pin's delivery), my arrange
  # (_reLayout: a resize), the zoom, a restore or a copy (_reindexCellsNoSettle), and my constructor.
  # In order: my origin is held in the range it runs over (an origin past the greatest one, left so by
  # a grow or a zoom-out, would show columns and rows past the sheet's end, and a file can carry one);
  # my chrome re-derives, which reads the origin (header validity near the sheet edge), and builds my
  # scroll bars the first time; my viewport's cells re-derive; and my bars are arranged
  # (ScrollIndicatorHostWdgt._reLayoutScrollbars), which ANNOUNCES my view as its last statement. That
  # one announcement is what earns my two scroll pins their `announces` (pins), and it is what
  # re-ticks an open zoom menu, whose rows are views of currentZoomFactor. markNonValueChange: neither
  # my origin nor my zoom is a value I deliver, and it is DARK while nothing re-reads me. An arrange
  # (_reLayout) raises it inside the layout pass, which the dataflow's one-way law allows that verb
  # alone (DataflowEngine's header; the bars' arrange states the measured cadence: a change born
  # inside the layout pass is re-read one cycle later). ⚠ It is unguarded, and must stay so: an "only
  # when my origin moved" test would leave a zoom menu showing the old level after a zoom that keeps
  # the origin.
  #   The origin is written only when the clamp moves it, so an unscrolled sheet keeps it a PROTOTYPE
  # default (the own-only-when-scrolled idiom of viewOriginCol/Row). Inside the layout pass (a
  # resize) a moved origin commits no open edit: a layout station must never mark a value stale, and
  # the editor's cell, fully visible before the grow, still is after it.
  _reDeriveViewNoSettle: ->
    {col, row} = @_clampedViewOrigin @viewOriginCol, @viewOriginRow
    @viewOriginCol = col unless col is @viewOriginCol
    @viewOriginRow = row unless row is @viewOriginRow
    @_buildChromeNoSettle()
    @_reconcileViewportNoSettle()
    @_reLayoutScrollbars()

  # THE CLAMP my view origin is held by: `col`, `row` pulled into the range they run over, from 0 to
  # the greatest origin, where my last WHOLE column and row stand at my viewport's right and bottom
  # edges (the FULL counts). Two readers, one expression: the mover asks it of the origin it is
  # asked for, and my view funnel of the origin I hold.
  _clampedViewOrigin: (col, row) ->
    col: Math.min (@sheetCols - @_viewportColsFull()), Math.max 0, col
    row: Math.min (@sheetRows - @_viewportRowsFull()), Math.max 0, row

  # ── F1 scroll: the viewport reconcile (materialise / recycle) ────────────────────────────

  # Re-establish THE VIEWPORT INVARIANT (see the header) for the current view origin — the third
  # step of my view funnel (_reDeriveViewNoSettle), so it runs after every origin change (wheel,
  # keyboard scroll-follow, a scroll pin's delivery: all through _scrollByNoSettle), after every
  # change of the range the origin runs over (a resize, through _reLayout; a zoom), at construction
  # (origin 0), and on restore/duplicate for the RESTORED origin, whatever mix of visible +
  # hidden-rich cells the snapshot carried.
  #   pass 1 — every indexed cell: on-screen ⇒ show + place at the viewport rect of
  #     (address − origin); off-screen ⇒ the hidden-rich-cell EXEMPTION (a cell whose hosted
  #     widget IS the record's live value __hide()s in place — repaint-level, out of
  #     fullBounds/paint/hit-testing — so the widget's runtime state keeps riding the tree and
  #     survives save/load); everything else (scalar / presenter / empty) is destroyed — a
  #     presenter is DERIVED and rebuilds from the record on re-entry (spec §9.4).
  #   pass 2 — every on-screen address still missing a cell is materialised and the record's
  #     CURRENT value routed in (an off-screen record kept recomputing, so a scrolled-in cell
  #     is instantly correct, no catch-up).
  # NoSettle core: runs inside the settle its public caller (scrolledBy / processKeyDown / the
  # constructor's enclosing openFrameWith / the restore gesture) owns.
  _reconcileViewportNoSettle: ->
    # ONE bound for membership AND the materialise loops (F6): the origin-clamped visible
    # counts. For pass-1 membership the origin clamp is a no-op (an indexed cell's address is
    # inside the logical sheet by construction), so this is the plan's PARTIAL derivation
    # there — a partially-visible cell counts as on-screen.
    visibleCols = @_visibleCols()
    visibleRows = @_visibleRows()
    @_cells.forEach (cellWdgt, address) =>
      colRow = @model.colRowFor address
      slotCol = colRow.col - @viewOriginCol
      slotRow = colRow.row - @viewOriginRow
      if slotCol >= 0 and slotCol < visibleCols and slotRow >= 0 and slotRow < visibleRows
        cellWdgt.show() unless cellWdgt.isVisible
        rect = @_cellRectLocal slotCol, slotRow
        # bounds, not just a move: a zoom resizes every cell, and its children follow
        cellWdgt._applyBounds (@position().add new Point rect.x, rect.y), new Point rect.w, rect.h
        cellWdgt.placeChildrenNoSettle @textInsetPx()
      else
        record = @model.cellAt address
        # the exemption predicate: the hosted widget IS the record's value (branch 1). On the
        # RESTORE path, and on the COPY path, the record's derived @value is still undefined (a
        # serialization transient, and a copy transient -- the recommit + drain re-derive it AFTER
        # this reconcile), so an adopted already-hosting cell keeps its exemption through the
        # undefined disjunct: a snapshot or a copy only ever carries off-viewport cells for
        # widget-VALUED records (this very invariant at save and copy time).
        keepsWidgetAlive = cellWdgt.hostedWidget? and record? and
          ((record.value is cellWdgt.hostedWidget) or (not record.value?))
        if keepsWidgetAlive
          cellWdgt.__hide()
        else
          cellWdgt._fullDestroyNoSettle()
          @_cells.delete address
    slotRow = 0
    while slotRow < visibleRows
      slotCol = 0
      while slotCol < visibleCols
        address = @model.addressFor (@viewOriginCol + slotCol), (@viewOriginRow + slotRow)
        unless @_cells.has address
          @_materialiseCellNoSettle address, slotCol, slotRow
          record = @model.cellAt address
          @_presentCellNoSettle record, record.value if record?
        slotCol += 1
      slotRow += 1
    @_reflowSpillOfRowNoSettle slotRow for slotRow in [0...visibleRows]
    return

  # ── F6: the resize seam — the sheet's own children-arrange ───────────────────────────────
  # The window grants the sheet its extent (grow-1 width through the base
  # _setWidthSizeHeightAccordingly, free height through _applyHeight); _applyExtent's
  # schedule-valve then enqueues me (I have children) and the settle engine re-lays me HERE,
  # in the same flush, at final geometry. Bounds FIRST (the InspectorWdgt case-law, enforced
  # by check-relayout-bounds-first.js), then my whole view re-derives from the just-applied frame
  # (_reDeriveViewNoSettle: the origin held in its range, the chrome, the viewport's cells, my scroll
  # bars) — every child placed ABSOLUTELY from @position()/@width()/@height(),
  # which subsumes float-follow for any move that arrives here (a plain move that doesn't
  # goes through _applyMoveBy's subtree translate as always; a hidden rich cell's notional
  # off-screen rect is left stale — never painted/hit, re-placed on scroll-in). IDEMPOTENT
  # (the census arrange-twice gate) and visited at most once per flush (the revisits gate).
  # The seam is _reLayout — NOT _positionAndResizeChildren, which is a stack-family dispatch
  # (via _reLayoutChildren) that the plain-Widget _reLayout never calls; the container
  # precedent mirrored here is StretchableWidgetContainerWdgt._reLayout (bounds-first +
  # derive-children-from-own-frame + trailing super). V2 finding, recorded in the plan.
  _reLayout: (newBoundsForThisLayout) ->
    newBoundsForThisLayout = @__calculateNewBoundsWhenDoingLayout newBoundsForThisLayout
    if @_handleCollapsedStateShouldWeReturn() then return
    @_applyGrantedBounds newBoundsForThisLayout
    @_reDeriveViewNoSettle()
    # super: the move/extent re-applies no-op via the equal-guards (bounds already applied);
    # corner-internal children (handles) re-place; _markLayoutAsFixed.
    super

  # Shift the view origin by whole columns/rows (cell-quantized — the sheet never scrolls
  # sub-cell), held in the range it runs over (_clampedViewOrigin), then re-derive my view and
  # repaint (one sheet-level _changed() covers the moved cells and the relabelled frozen headers —
  # the sheet's own rect contains them all). The mover asks the clamp ITSELF, before it writes: a
  # move the clamp refuses (a delivery past the end, at the end) writes nothing, re-derives nothing
  # and announces nothing, and my view funnel's own clamp then finds the origin in range.
  _scrollByNoSettle: (colDelta, rowDelta) ->
    {col, row} = @_clampedViewOrigin @viewOriginCol + colDelta, @viewOriginRow + rowDelta
    return if col is @viewOriginCol and row is @viewOriginRow
    @viewOriginCol = col
    @viewOriginRow = row
    # header VALIDITY is origin-dependent post-F6 (near the sheet edge a partial slot
    # gains/loses its column — no header over backdrop), so the funnel re-runs the idempotent
    # chrome ensure/trim. At the default size the count is origin-invariant: a pure no-op pre-resize.
    @_reDeriveViewNoSettle()
    @_changed()
    return

  # F1 keyboard scroll-follow: shift the view origin MINIMALLY so the selected cell is inside
  # the viewport (Excel-style). A no-op while the selection is visible — in particular the
  # whole pre-F1 behaviour (origin 0, everything in view) reproduces exactly.
  _scrollToShowSelectionNoSettle: ->
    # FULL counts (F6): the selection must end up FULLY visible — never on a clipped partial
    # edge cell (this is also what keeps the overlay editor off clipped cells).
    colsFull = @_viewportColsFull()
    rowsFull = @_viewportRowsFull()
    colDelta = 0
    rowDelta = 0
    colDelta = @selectedCol - @viewOriginCol if @selectedCol < @viewOriginCol
    colDelta = @selectedCol - (@viewOriginCol + colsFull - 1) if @selectedCol > @viewOriginCol + colsFull - 1
    rowDelta = @selectedRow - @viewOriginRow if @selectedRow < @viewOriginRow
    rowDelta = @selectedRow - (@viewOriginRow + rowsFull - 1) if @selectedRow > @viewOriginRow + rowsFull - 1
    @_scrollByNoSettle colDelta, rowDelta if colDelta isnt 0 or rowDelta isnt 0
    return

  # ── my view origin as two PINS: "scroll column" and "scroll row" ──────────────────────────
  # Which column and which row of the logical sheet stand at my viewport's top-left (0-based, whole
  # cells): what the wheel and the keys' scroll-follow move, what a wire can DRIVE, and what a
  # slider bound to me FOLLOWS (SliderWdgt.reflectTarget reads the pin's getter and the scale
  # sliderRangeForPin answers) — my own two scroll bars among them. BOTH ANNOUNCE, and a funnel earns
  # the word: every change of my origin, and of the range it runs over, ends in my view funnel
  # (_reDeriveViewNoSettle), whose last step, my bars' arrange, announces.
  pins: -> super().concat [
    new PinSpec "scroll column", "numerical", set: "setViewOriginCol", get: "getViewOriginCol", announces: true
    new PinSpec "scroll row",    "numerical", set: "setViewOriginRow", get: "getViewOriginRow", announces: true
  ]

  getViewOriginCol: -> @viewOriginCol

  getViewOriginRow: -> @viewOriginRow

  # The pin-setter contract (widget-authoring-guidelines, "The pin-setter contract") in its three
  # parts, because a scroll builds and recycles my children: the public setter is the thin settle
  # over the core, so a script's call returns to a settled sheet; the connector twin is where a
  # WIRE's delivery lands (DataflowEngine._deliverWireValue prefers it) and JOINS the drain's open
  # settle, which the public wrapper refuses mid-drain; the core does the work. A setter and its
  # twin are per pin (a PinSpec names its setter by string, and the engine the twin by the setter's
  # name); the core is ONE, told the axis, so both pins refuse, round and commit alike.
  setViewOriginCol: (col) ->
    @_settleLayoutsAfter => @_setViewOriginAlongNoSettle "column", col

  setViewOriginRow: (row) ->
    @_settleLayoutsAfter => @_setViewOriginAlongNoSettle "row", row

  _setViewOriginColConnector: (col) ->
    @_settleLayoutsAfterOrJoinEnclosingPass => @_setViewOriginAlongNoSettle "column", col

  _setViewOriginRowConnector: (row) ->
    @_settleLayoutsAfterOrJoinEnclosingPass => @_setViewOriginAlongNoSettle "row", row

  # THE CORE of both scroll pins: move my origin along `axis` ("column" or "row") to `value`, a
  # number or the string spelling of one, and answer the column or row I show afterwards. I scroll
  # by WHOLE cells, so the value is rounded, and something that is no number moves nothing; the clamp
  # is the mover's (_scrollByNoSettle asks _clampedViewOrigin: 0 to the greatest origin), so a
  # delivery past either end rests at that end. An edit in progress COMMITS before the scroll, so the overlay editor never
  # moves mid-edit, and it commits whenever the asked origin differs from the shown one, even where
  # the clamp then moves nothing: a delivery past the end I already show commits an open edit, where
  # a wheel at its limit (scrolledBy) commits nothing. A delivery of the origin I show already does
  # nothing at all: no commit, no scroll, no announcement (a wired circuit must settle).
  _setViewOriginAlongNoSettle: (axis, value) ->
    value = parseFloat value  unless typeof value is "number"
    return  if isNaN value
    alongColumns = axis is "column"
    delta = (Math.round value) - (if alongColumns then @viewOriginCol else @viewOriginRow)
    if delta isnt 0
      @_acceptEditNoSettle() if @_editing
      @_scrollByNoSettle (if alongColumns then delta else 0), (if alongColumns then 0 else delta)
    if alongColumns then @viewOriginCol else @viewOriginRow

  # The SCALE each scroll pin of mine lives on, for a slider bound to it (SliderWdgt.reflectTarget):
  # whole columns or rows, the FULL ones my viewport shows of the logical sheet's (the counts the
  # scroll clamps use), so the scale stops at the greatest origin and the thumb covers the share
  # that shows (SliderRange.forScrolling). undefined along an axis where every column or row shows.
  sliderRangeForPin: (pin) ->
    switch pin.label
      when "scroll column" then SliderRange.forScrolling @_viewportColsFull(), @sheetCols
      when "scroll row" then SliderRange.forScrolling @_viewportRowsFull(), @sheetRows
      else undefined

  # ── painting: the sheet paints only its PAGE EDGE (SheetAppearance, over its children) ──
  # Everything else is a child's: the cells panel spans the data region, the header cells fill
  # their strips, the formula bar draws its field, and every widget strokes its own top+left
  # edges + its own text/value/ring. (The old one-pass _paintGrid died here — plan §3-F F5, byte-identical
  # by the segmentation receipt, EXCEPT the selection ring which deliberately moved inside the
  # cell, the budgeted F2 recapture.)

  # PUBLIC (F5): stroke a grid widget's OWN top+left edges into its local, already-translated
  # coordinate space — the ONE home for the edge paint CellWdgt and SheetHeaderCellWdgt share
  # (the sheet is the geometry authority; the colours are the theme's spreadsheet roles, read
  # here at paint time). `leftEdge` and `topEdge` each name what that edge is:
  #   "rule"     — the header rule (spreadsheetHeaderRule): an edge on the line under the letter
  #                row or on the line right of the number column;
  #   "gridline" — a gridline: any other edge between two cells or headers, in spreadsheetGridline
  #                while I am in edit mode and in the fainter spreadsheetGridlineViewing in view
  #                mode, where the grid is nothing to aim at and recedes behind what the cells
  #                say (my own mode, as my headers: showsHeaders);
  #   undefined  — no line: the edge lies on the sheet's OUTER left boundary, where the sheet's
  #                own page edge is the line (SheetAppearance paints it over every child), or
  #                under the formula bar, whose bottom rule is the line (a second one there would
  #                double it), so that pixel row or column shows the widget's own fill.
  # THE CROSSING RULE (F5 receipt A): a gridline strokes BEFORE the rule, so the rule wins every
  # pixel where the two cross. Left edge = a vertical at x 0.5 (rasterises into the widget's
  # FIRST pixel column); top edge = a horizontal at y 0.5. Each runs the widget's whole side, so
  # an inner line meets the outer boundary flush. Nobody strokes right or bottom: a neighbour
  # strokes that line as its own left or top, and along the sheet's outer right and bottom the
  # page edge is the line.
  paintGridEdges: (aContext, width, height, leftEdge, topEdge) ->
    theme = WorldWdgt.theme
    gridline = if @isInEditMode() then theme.spreadsheetGridline else theme.spreadsheetGridlineViewing
    edgeColorString = (edge) ->
      (if edge is "rule" then theme.spreadsheetHeaderRule else gridline).toString()
    aContext.lineWidth = 1
    strokeLeftEdge = ->
      return unless leftEdge?
      aContext.strokeStyle = edgeColorString leftEdge
      aContext.beginPath()
      aContext.moveTo 0.5, 0
      aContext.lineTo 0.5, height
      aContext.stroke()
    strokeTopEdge = ->
      return unless topEdge?
      aContext.strokeStyle = edgeColorString topEdge
      aContext.beginPath()
      aContext.moveTo 0, 0.5
      aContext.lineTo width, 0.5
      aContext.stroke()
    if leftEdge is "rule" and topEdge isnt "rule"
      strokeTopEdge()
      strokeLeftEdge()
    else
      strokeLeftEdge()
      strokeTopEdge()
    return

  # PUBLIC (F2/F5): is `address` the currently-selected cell? The cells ask this to render
  # their own selection ring — they never reach into @selectedCol/@selectedRow directly.
  # scripting API
  isSelectedAddress: (address) ->
    @selectedCol? and @selectedRow? and (address is @model.addressFor @selectedCol, @selectedRow)

  # ── selection: pointer + keyboard ───────────────────────────────────────────────────────

  # click a cell -> select it (the click has already made me the editor focus, so the keys are
  # mine: ActivePointerWdgt writes the focus before it dispatches the click). The dispatcher hands every click
  # handler the pointer position ALREADY inverse-mapped into the receiver's plane
  # (ActivePointerWdgt._pointerPositionInPlaneOf — the affine 4A convention; off any island it
  # IS the raw hand position, and the cell→panel→sheet escalation forwards it verbatim within
  # the one island plane), so subtracting @position() (plane-local top-left) gives the local
  # offset regardless of window nesting AND of tilt. ⚠ never re-read world.hand.position()
  # here — that is the SCREEN-plane point, and mixing it with plane geometry selects the wrong
  # cell under a tilt (the 2026-07-17 tilted-selection bug; the raw-pointer lint now bans it in
  # handler bodies). _cellAtLocal answers VIEWPORT coords, which the view origin maps to
  # sheet-space (@selectedCol/Row are sheet-space — at origin 0 the two coincide, F1). A click
  # elsewhere COMMITS an in-progress edit first (click-away commits). A click on one of my scroll
  # bars never reaches here: it is the bar's (SliderWdgt.activated), so it selects no cell under the
  # bar. PUBLIC event entry: it
  # opens the ONE layout settle for its work (the mount/teardown of the overlay editor happens
  # through NoSettle cores below — the layering discipline, like world.edit).
  activated: (pos) ->
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle() if @_editing
      localPos = pos.subtract @position()
      cell = @_cellAtLocal localPos
      if cell?
        @selectedCol = @viewOriginCol + cell.col
        @selectedRow = @viewOriginRow + cell.row
        @_noteSelectionMovedNoSettle()
    return

  # F1 scroll: the sheet is a wheel surface (ActivePointerWdgt.processWheel climbs from the
  # widget under the pointer to the FIRST `scrolledBy` implementor — CellWdgt and the cells panel
  # deliberately DON'T implement it, so a wheel anywhere over the grid lands here; a hosted
  # value-widget that ever implements `scrolledBy` swallows the scroll over its cell, same as any
  # nested scroll surface — the escalation chain is the general answer). Follows the
  # ViewportWdgt.scrolledBy model: dominant-axis suppression, the invertWheel* prefs, per-axis
  # at-limit ESCALATION (a sheet inside a future scroll surface must not swallow its wheel) —
  # but QUANTIZED to whole rows/cols (the cell-quantized deviation from its pixel model): the
  # delta maps to pixels via wheelScale*, then to at least one whole cell step. POST-inversion
  # sign convention (matches ViewportWdgt._scrollY, where positive steps move the CONTENT
  # down): y > 0 scrolls the view UP (origin decreases), y < 0 down; x likewise left/right —
  # so a raw POSITIVE deltaY (invertWheelY on) scrolls the view DOWN, as documented on
  # MacroToolkit.wheelOn_InputEvents. An in-progress edit COMMITS first (commit-before-scroll,
  # see the header). PUBLIC event entry: opens the ONE settle around the NoSettle cores.
  scrolledBy: (xArg, yArg, zArg, altKeyArg, buttonArg, buttonsArg) ->
    x = xArg
    y = yArg
    # if we don't destroy the resizing handles, they'll follow the contents being moved
    # (the ViewportWdgt.scrolledBy opening move — a hosted value-widget can have handles up)
    world.hand.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem @
    # squelch the minor axis + apply the invert preferences (shared with ViewportWdgt)
    [x, y] = WorldWdgt.preferencesAndSettings.normalizedWheelDeltas x, y
    colDelta = 0
    rowDelta = 0
    escalate = false
    if y isnt 0
      steps = Math.max 1, Math.round((Math.abs(y) * WorldWdgt.preferencesAndSettings.wheelScaleY) / @_rowH())
      delta = if y > 0 then -steps else steps
      # already at the travel limit in the requested direction ⇒ this axis escalates
      # (FULL counts, F6 — the same expressions as _clampedViewOrigin's)
      if (delta < 0 and @viewOriginRow <= 0) or (delta > 0 and @viewOriginRow >= @sheetRows - @_viewportRowsFull())
        escalate = true
      else
        rowDelta = delta
    if x isnt 0
      steps = Math.max 1, Math.round((Math.abs(x) * WorldWdgt.preferencesAndSettings.wheelScaleX) / @_colW())
      delta = if x > 0 then -steps else steps
      if (delta < 0 and @viewOriginCol <= 0) or (delta > 0 and @viewOriginCol >= @sheetCols - @_viewportColsFull())
        escalate = true
      else
        colDelta = delta
    if escalate
      @escalateEvent 'scrolledBy', xArg, yArg, zArg, altKeyArg, buttonArg, buttonsArg
    if colDelta isnt 0 or rowDelta isnt 0
      @_settleLayoutsAfter =>
        @_acceptEditNoSettle() if @_editing
        @_scrollByNoSettle colDelta, rowDelta
    return

  _cellAtLocal: (localPos) ->
    x = localPos.x
    y = localPos.y
    gridY = y - @_gridTop()
    return undefined if x < @_headerW() or gridY < @_headerH()
    return undefined if x >= @width() or y >= @height()
    col = Math.floor (x - @_headerW()) / @_colW()
    row = Math.floor (gridY - @_headerH()) / @_rowH()
    # backdrop past the last visible/logical column-row is NOT a cell (F6). A click on a
    # PARTIAL edge cell selects it — v1: NO auto-scroll on click (arrows/edit follow, clicks
    # don't; the plan's recorded deviation-point, no deviation taken).
    return undefined if col < 0 or col >= @_visibleCols() or row < 0 or row >= @_visibleRows()
    {col: col, row: row}

  # local {x,y,w,h} rect of a viewport SLOT (relative to the widget top-left; sheet-space maps
  # in as address − view origin, F1 — at origin 0 slot == sheet coords). A slot outside the
  # viewport yields the notional off-screen rect (integer; used only for hidden rich cells,
  # never painted).
  _cellRectLocal: (col, row) ->
    x: @_headerW() + col * @_colW()
    y: @_gridTop() + @_headerH() + row * @_rowH()
    w: @_colW()
    h: @_rowH()

  # a single character that should type INTO a cell (starts / extends an edit), an emoji included;
  # Arrow/Enter/etc. are key NAMES, several characters, so the caret's own test excludes them
  # (TextSlots.isOneCharacter). Ctrl/Cmd chords are not text, a PC's AltGr is (the caret's own rule,
  # CaretWdgt.keystrokeMayType).
  _isPrintable: (key, code, ctrlKey, altKey, metaKey) ->
    key? and (TextSlots.isOneCharacter key) and CaretWdgt.keystrokeMayType key, code, ctrlKey, altKey, metaKey, world.user.keyboardFamily

  # standard keyboard path (§1.17): the keys are mine while I am the EDITOR FOCUS — the thing the
  # user works on, which a click in me, or my window's opening, makes me (WorldWdgt.openFrameWith) —
  # I show on a screen, and no caret is live. A live caret owns every key, whether it edits me (in a
  # cell or the formula bar: Enter / Escape / Tab come back through the accept / cancel / nextTab
  # handlers holding the editor) or any other text; and once the user works on something else, keys
  # reach me and I let them pass. So of several sheets, only the focused one acts (a duplicate
  # carries its original's membership and never edits in lockstep), and a sheet clicked earlier
  # never takes the keys typed into another text. In SELECTION mode I drive the grid keys (arrows /
  # Tab / Enter / F2 / Delete / type-to-edit). PUBLIC event entry: it opens the ONE settle; the
  # mode handler + edit lifecycle below are NoSettle cores (mount/teardown of the overlay editor
  # mutate the tree, so they run inside this settle — the layering discipline).
  processKeyDown: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    # early-return-sanctioned: every key reaches every receiver, and a key that is not mine must
    # not open a settle.
    return unless @_keysAreMine()
    # AN EDIT LEFT OPEN -- its caret ended by a path that fires no accept or cancel: my window put away
    # (collapsed, or closed into storage), where the world ends the caret of a text on no screen
    # (WorldWdgt._keepEditingOnScreenNoSettle), or the flip to view mode, among others -- RESUMES on my next
    # key while its editor stands in me, shows and takes typing (owner ruling 2026-11-19). "Shows" is the
    # world's own on-screen rule for a caret, read at the resume: an editor hidden in place (its cell, holding
    # a widget, kept hidden out of my viewport) or detached shows on no screen; "takes typing" is the typing
    # funnel (StringWdgt.isTextEntryField). The caret comes back at the end of the text (where a caret is
    # built, CaretWdgt's constructor) and takes the key as it takes one on the live edit the person sees
    # (Escape cancels, Enter commits and moves down, Backspace deletes one character, a typed character
    # appends). It takes it outside my settle: its accept and cancel settle themselves.
    if @_editing and (editor = @_liveEditorWdgt())? and
        not editor.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage() and editor.isTextEntryField()
      @_settleLayoutsAfter => world._editNoSettle editor
      world.caret.processKeyDown key, code, shiftKey, ctrlKey, altKey, metaKey
      return
    @_settleLayoutsAfter =>
      # the key ENDS any other edit left open through the commit (_acceptEditNoSettle), which writes what its
      # editor holds, but nothing while I sit in view-mode content or once its cell has left my viewport (the
      # commit's unreachable-editor branch drops it); then I handle the key in selection mode. A click
      # elsewhere in me ends an edit left open the same way (activated).
      @_acceptEditNoSettle() if @_editing
      @_processKeyWhileSelectingNoSettle key, code, shiftKey, ctrlKey, altKey, metaKey
    return

  # whether the keys are mine (processKeyDown, above; actsOnKeyAsCommand, below): I am the editor focus, I show on
  # a screen, and no caret is live. Put away (my window collapsed or closed into storage, or I am hidden) I stay
  # the focus, so I am selected again once I show (WorldWdgt._keepEditingOnScreenNoSettle), but a key would act on
  # cells the person cannot see: it passes me, as it passes a sheet that is not the focus.
  _keysAreMine: ->
    world.editorFocusWdgt is @ and not world.caret? and
      not @surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()

  # the arrows I move my selection on in SELECTION mode, whatever modifier is held, each as (dCol, dRow)
  @arrowMoves:
    "ArrowRight": [1, 0]
    "ArrowLeft": [-1, 0]
    "ArrowDown": [0, 1]
    "ArrowUp": [0, -1]

  # the keys that END an edit and move my selection, each as (dCol, dRow): Enter's one "commit and move" verb on two
  # axes. Read by the caret's accept (acceptCellEdit) and by a program's entry (enterSourceAndMove, which looks a
  # key up among the table's OWN names: _entryMoveFor); Tab and Shift+Tab out of an edit come by tabFromEdit.
  @entryMoves:
    "Enter": [0, 1]
    "Shift+Enter": [0, -1]
    "Tab": [1, 0]
    "Shift+Tab": [-1, 0]

  # the move an edit ended by the key `how` makes (entryMoves), undefined for no key and for any key not among the
  # table's own names ("constructor" too, which every plain object answers)
  _entryMoveFor: (how) ->
    if how? and Object::hasOwnProperty.call(SimpleSpreadsheetWdgt.entryMoves, how) then SimpleSpreadsheetWdgt.entryMoves[how]

  # whether I act on this key as a COMMAND, asked of every keyboard receiver by the browser bridge so that the
  # browser's own default stays off such a key (BrowserInputBridge._aKeyboardReceiverActsOnAsCommand): an arrow,
  # while the keys are mine. I move my selection on it whatever modifier is held, so the page's scroll must stay off
  # it; the key's code, which every receiver is asked with, tells me nothing more. Tab, space, Backspace and the
  # browser's page-leaving chords (Back on a Mac's Cmd+Left, on a PC's Alt+Left, among them) already are, on every
  # page (BrowserInputBridge._keydownDefaultIsPrevented); my other keys have no default to keep off in the browsers the
  # suite runs (Chrome, Safari). The arrows' "whatever modifier" is read in two places, here and in
  # _processKeyWhileSelectingNoSettle: a rule on what a modified arrow does changes both.
  actsOnKeyAsCommand: (key, code, ctrlKey, altKey, metaKey) ->
    @_keysAreMine() and SimpleSpreadsheetWdgt.arrowMoves[key]?

  # the text widget the caret edits for this sheet: the formula bar's text when the edit is in the
  # bar, else the editing cell's editor (read-only)
  _liveEditorWdgt: ->
    if @_editInBar then @_formulaBar?.textWdgt else @_editingCellWdgt()?._editorWdgt

  # is the standard caret currently editing THIS sheet's edit, in the cell or in the bar?
  # (read-only predicate; the caret is world chrome, so this is a world read, not a layout mutation)
  _isCaretEditLive: ->
    editor = @_liveEditorWdgt()
    editor? and world.caret? and world.caret.target is editor

  # selection mode: arrows move the single-cell selection over the LOGICAL sheet (clamped to
  # sheetCols/sheetRows — F1) and scroll-follow (past a viewport edge the origin shifts
  # minimally to keep the selection in view); Tab / Shift+Tab move right / left as they do out of
  # an edit; Enter/F2 edit the existing source; Delete and Backspace CLEAR the cell (its content,
  # never its format); a printable key begins an edit seeded with that character (Excel-style
  # type-to-edit).
  _processKeyWhileSelectingNoSettle: (key, code, shiftKey, ctrlKey, altKey, metaKey) ->
    arrowMove = SimpleSpreadsheetWdgt.arrowMoves[key]
    return @_moveSelectionNoSettle arrowMove[0], arrowMove[1] if arrowMove?
    switch key
      when "Tab" then @_moveSelectionNoSettle (if shiftKey then -1 else 1), 0
      when "Enter", "F2" then @_startEditNoSettle @_currentCellSource()
      when "Delete", "Backspace" then @_clearSelectedCellNoSettle()
      else
        @_startEditNoSettle key if @_isPrintable key, code, ctrlKey, altKey, metaKey
    return

  # THE one move of the selection: by (dCol, dRow), clamped to the logical sheet, the view
  # following it, and the move told to whatever mirrors my selection — the editing tools (their
  # active looks read my selected cell's style through the world's style announcement, which only
  # reaches them while I am the editor focus) and my formula bar.
  _moveSelectionNoSettle: (dCol, dRow) ->
    @selectedCol = Math.max 0, Math.min @sheetCols - 1, @selectedCol + dCol
    @selectedRow = Math.max 0, Math.min @sheetRows - 1, @selectedRow + dRow
    @_scrollToShowSelectionNoSettle()
    @_noteSelectionMovedNoSettle()
    return

  # PUBLIC: select the cell at `address` ("B3"), as a click on it selects it: an open edit commits first (acting
  # elsewhere commits), and the selection moves by the one mover, so the view follows it and the bar and the
  # editing tools hear of it. An address off the sheet is refused in words, the selection left where it was
  # (_colRowOnMySheet). A script's way to the state a click, an arrow or an Enter leaves (Enter commits and moves
  # the selection down).
  # scripting API
  selectCell: (address) ->
    @_settleLayoutsAfter => @_selectCellNoSettle address

  # the {col, row} of `address` where it names a cell of my LOGICAL sheet (sheetCols × sheetRows), else undefined:
  # a name that is no address ("a1"), or an address past my last column or row ("AA1", "A101"), which my selection
  # could only reach clamped onto another cell
  _colRowOnMySheet: (address) ->
    colRow = @model.colRowFor address
    return undefined unless colRow? and colRow.col < @sheetCols and colRow.row < @sheetRows
    colRow

  _selectCellNoSettle: (address) ->
    colRow = @_colRowOnMySheet address
    throw new Refusal "#{address} is not a\ncell of this sheet"  unless colRow?
    @_acceptEditNoSettle() if @_editing
    @_moveSelectionNoSettle colRow.col - @selectedCol, colRow.row - @selectedRow
    return

  _noteSelectionMovedNoSettle: ->
    @_formulaBar?.syncNoSettle()
    world.noteStyleChanged @
    @_changed()
    return

  # clear the selected cell: a blank commit through the ordinary path (which also drops a dropped
  # widget entry), keeping the record and so its format. A sheet that takes no entry (_takesEntry: in
  # view mode, or in a document whose window shows the eye) refuses it, as it refuses every entry.
  _clearSelectedCellNoSettle: ->
    return unless @_takesEntry()
    address = @model.addressFor @selectedCol, @selectedRow
    cell = @model.cellAt address
    return unless cell? and (cell.source isnt "" or cell.widgetEntry?)
    cell.widgetEntry = undefined if cell.widgetEntry?
    FormulaCompiler.commit cell, ""
    world.dataflow.markStale cell
    @_formulaBar?.syncNoSettle()
    return

  # ── editing: the edit lifecycle + its live overlay editor (the socket precursor) ──────────
  # All NoSettle: they run inside the ONE settle opened by the public event entry above.

  _currentCellSource: ->
    @sourceAt @model.addressFor @selectedCol, @selectedRow

  # Start an edit of the selected cell, its text `seedText`, with the caret in the cell's editor —
  # or, `inBar`, in the formula bar's text. Both show the text either way: the cell's editor is
  # mounted in both cases and the bar takes the same text, and whichever does not hold the caret
  # follows it as it is typed (reactToKeystroke). A sheet that takes no entry (_takesEntry) starts
  # no edit: the one funnel for typing, Enter and F2, a double-click and the formula bar alike.
  _startEditNoSettle: (seedText, inBar = false) ->
    return if @_editing or !@_takesEntry()
    # F1: the selection can sit OFF-viewport (wheel-scrolled away); editing it needs its
    # CellWdgt on screen for the overlay editor — scroll-follow first (Excel: typing jumps
    # the view back to the active cell). A no-op when the selection is already visible.
    @_scrollToShowSelectionNoSettle()
    @_editing = true
    @_editCol = @selectedCol
    @_editRow = @selectedRow
    @_editInBar = inBar
    @_editingCellWdgt()?._mountEditorNoSettle (seedText ? ""), (@_editorLookFor())
    @_reflowSpillOfAddressNoSettle @model.addressFor @_editCol, @_editRow
    @_formulaBar?.beginEditNoSettle (seedText ? ""), inBar
    # enter the STANDARD caret edit on the editor that takes the caret (the NoSettle twin — we
    # are inside this event's settle): the caret mounts as a child of the editor's parent with
    # its slot at the text end — right for both a type-to-edit seed char and an Enter/F2
    # edit-of-existing-source. The dispatch snapshot (KeydownInputEvent) guarantees this new
    # caret does NOT also receive the very key that started the edit.
    editor = @_liveEditorWdgt()
    world._editNoSettle editor if editor?
    return

  # the CellWdgt of the cell being edited, or undefined when not editing
  _editingCellWdgt: ->
    return undefined unless @_editCol? and @_editRow?
    @_cells.get @model.addressFor @_editCol, @_editRow

  # commit: compile the source ONCE (FormulaCompiler) and mark the cell stale; the once-per-cycle
  # dataflow drain (this same doOneCycle) recomputes the value and the grid repaints. The
  # source is what the user typed = the TEXT of the editor holding the caret (there is no
  # separate buffer). A blank text is a legitimate commit (it EMPTIES the cell); an UNREACHABLE
  # editor must NOT masquerade as one: the edit ends without writing, its typed text dropped. An
  # editor is unreachable once its cell has left my viewport under an edit left open (a resize that
  # shrinks me past the cell recycles it; a scroll commits first). An error never blocks a
  # commit: a #SYNTAX, #ERR or #LOOP is the cell's VALUE (spec §9.6), shown in the cell and
  # explained in the formula bar. An edit left open across a flip to view mode I do not hear (the
  # pencil of a document I stand in, pressed mid-edit; my own flip commits first) ends WITHOUT
  # writing when it is committed while I take no entry: content in view mode takes none, on any
  # commit path. Flipped back to edit mode first, a key resumes it instead (processKeyDown).
  _acceptEditNoSettle: ->
    return unless @_editing
    unless @_takesEntry()
      @_teardownEditorNoSettle()
      return
    source = @_liveEditorWdgt()?.text
    unless source?
      @_teardownEditorNoSettle()
      return
    @_writeSourceNoSettle (@model.addressFor @_editCol, @_editRow), source
    @_teardownEditorNoSettle()
    return

  # WRITE `source` AS THE ENTRY OF THE CELL AT `address` — the one path every entry takes, an edit's commit and a
  # program's (enterSource, enterSourceAndMove) alike; its value follows at the drain. F4: an entry of ANY kind —
  # including blank — REPLACES a dropped widget-entry (the gestures own the entry lifecycle, commit stays pure
  # source machinery). The ex-entry widget is destroyed by the drain's reconcile (the unhost), its engine edges by
  # Widget._destroyNoSettle. (Eject-to-world instead of destroying was considered and rejected for v1 — see
  # src/spreadsheet/CLAUDE.md.)
  _writeSourceNoSettle: (address, source) ->
    cell = @model.getOrCreateCellAt address
    cell.widgetEntry = undefined if cell.widgetEntry?
    FormulaCompiler.commit cell, source
    world.dataflow.markStale cell
    return

  _cancelEditNoSettle: ->
    return unless @_editing
    @_teardownEditorNoSettle()
    return

  # PUBLIC event entry (standard-caret editing): DOUBLE-CLICKING a cell edits its existing
  # source with the caret AT THE CLICKED SLOT (Excel-style; the click-on-already-selected
  # variant was considered and left out — double-click is the standard gesture). The cell
  # forwards its dispatcher-passed plane-mapped pos verbatim (cell/panel/sheet share one
  # island plane — the 4A convention; never world.hand.position(), the raw-pointer gate
  # bans it). Opens the ONE settle for the select + edit mount; the caret's move to the
  # clicked slot is the caret's own PUBLIC self-settling gotoSlot — a discrete event-time
  # entry exactly like a click on any editing text — so it runs AFTER this settle.
  startEditAtPointer: (address, pos) ->
    # early-return-sanctioned: an address that resolves to no cell has nothing to edit, and this is a
    # pointer-event path — opening a settle to discover that is churn, not thinness.
    colRow = @model.colRowFor address
    return unless colRow?
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle() if @_editing
      @selectedCol = colRow.col
      @selectedRow = colRow.row
      @_noteSelectionMovedNoSettle()
      @_startEditNoSettle @_currentCellSource()
    editor = @_liveEditorWdgt()
    world.caret.gotoSlot editor.slotAt pos if editor? and world.caret?
    return

  # PUBLIC event entry: a click on the formula bar's text edits the selected cell THERE, the caret
  # at the clicked slot (the bar forwards its plane-mapped pos, as a cell does). An edit already
  # live in the bar keeps going — the click just places the caret, which is the caret's own
  # business; an edit live in the cell commits first (acting elsewhere commits).
  editInFormulaBarAtPointer: (pos) ->
    # early-return-sanctioned: a click in the bar's text while the bar already holds the caret is
    # the caret's own placement, nothing for me to settle.
    return if @_editing and @_editInBar and @_isCaretEditLive()
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle() if @_editing
      @_startEditNoSettle @_currentCellSource(), true
    editor = @_liveEditorWdgt()
    world.caret.gotoSlot editor.slotAt pos if editor? and world.caret?
    return

  # PUBLIC (standard-caret editing): the accept/cancel handlers of the editing cell or of the
  # formula bar forward here — the caret's escalation fires at event time OUTSIDE any settle
  # (world.stopEditing already self-settled the caret teardown inside CaretWdgt.accept/cancel), so
  # these open the ONE settle for the commit/cancel work, exactly like processKeyDown /
  # activated. `how` is the key that ended the edit: Enter moves the selection down, Shift+Enter
  # up, and an edit ended by acting elsewhere (no key) leaves the selection where it is. Guarded:
  # an accept escalated by an unrelated nested editable text is a no-op.
  acceptCellEdit: (how) ->
    # early-return-sanctioned: an ESCALATION handler — an accept raised by an unrelated nested
    # editable text reaches us too, and for that case this method is the documented no-op above.
    # A no-op must not open a settle.
    return unless @_editing
    move = @_entryMoveFor how
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle()
      @_moveSelectionNoSettle move[0], move[1] if move?
    return

  cancelCellEdit: ->
    # early-return-sanctioned: the cancel twin of acceptCellEdit's guard — same unrelated-escalation
    # no-op, same reason not to open a settle for it.
    return unless @_editing
    @_settleLayoutsAfter => @_cancelEditNoSettle()
    return

  # PUBLIC: Tab (direction 1) or Shift+Tab (-1) pressed in the editor of the cell or the bar —
  # commit, then move the selection right or left: Enter's verb on the other axis.
  tabFromEdit: (direction) ->
    # early-return-sanctioned: the escalation twin of acceptCellEdit's guard.
    return unless @_editing
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle()
      @_moveSelectionNoSettle direction, 0
    return

  # PUBLIC: a keystroke the caret just handled in a text inside me (CaretWdgt escalates it from
  # its target). While I am editing, the view that does not hold the caret takes the text the
  # one that does now shows, so the cell and the formula bar always agree. A keystroke in any
  # other text (a hosted widget's field) is none of my business.
  reactToKeystroke: ->
    # early-return-sanctioned: an escalation from an unrelated nested text reaches me too.
    return unless @_editing and @_isCaretEditLive()
    text = @_liveEditorWdgt().text
    @_settleLayoutsAfter =>
      if @_editInBar
        @_editingCellWdgt()?.mirrorEditTextNoSettle text
      else
        @_formulaBar?.mirrorEditTextNoSettle text
    return

  _teardownEditorNoSettle: ->
    editingCell = @_editingCellWdgt()
    # a caret still LIVE on the mounted editor (a commit reached from the wheel-scroll
    # commit-before-scroll, a zoom chosen from my zoom menu or a toolbar tool's enterSource, all
    # of which leave the caret alive -- not from the caret's own accept/cancel, which tear the
    # caret down first, nor from a key on an edit left open, which no caret holds) must die WITH
    # the editor: the caret is the editor's PARENT's child, not the editor's, so destroying the
    # editor alone would orphan the caret targeting a dead widget (its paint-time re-sync reads
    # the target).
    world._stopEditingNoSettle() if @_isCaretEditLive()
    @_editing = false
    @_editCol = undefined
    @_editRow = undefined
    @_editInBar = false
    editingCell?._teardownEditorNoSettle()
    @_reflowSpillOfAddressNoSettle editingCell.address if editingCell?
    @_formulaBar?.endEditNoSettle()
    @_formulaBar?.syncNoSettle()
    @_changed()
    return

  # ── what a cell looks like: its text's font, alignment and inset at the current zoom ──────

  # the look of a cell's resting text, from its format and its value (CellWdgt.showScalarNoSettle):
  # numbers stand right and everything else left unless the format says otherwise
  _textLookFor: (cell, value) ->
    format = cell?.format
    alignment = if format?.align?
      AlignmentSpecHorizontal[format.align]
    else if typeof value is "number"
      AlignmentSpecHorizontal.RIGHT
    else
      AlignmentSpecHorizontal.LEFT
    {fontRole: (@_cellFontRole format), alignment: alignment, inset: @textInsetPx(), isError: (@isErrorValue value)}

  # the look of the editor an edit mounts on the editing cell (CellWdgt._mountEditorNoSettle)
  _editorLookFor: ->
    cell = @model.cellAt @model.addressFor @_editCol, @_editRow
    {fontRole: (@_cellFontRole cell?.format), inset: @textInsetPx()}

  # a value as its cell shows it: a number to the format's decimal places when the format sets
  # them, anything else as its own text
  _displayTextFor: (cell, value) ->
    return undefined unless value?
    decimals = cell?.format?.decimals
    if typeof value is "number" and decimals?
      value.toFixed decimals
    else
      value.toString()

  # PUBLIC: is `value` an error (a SheetError: #SYNTAX, #ERR, #LOOP)? The ONE place that asks, for
  # my cells' ink and my formula bar's message.
  isErrorValue: (value) ->
    value instanceof SheetError

  # PUBLIC: the fill a cell's format sets, or undefined (CellAppearance paints it under its edges)
  fillOfAddress: (address) ->
    @model.cellAt(address)?.format?.fill

  # ── the selected cell's STYLE, for the editing tools (R4/R5 of docs/archive/spreadsheet-ux-plan.md) ──

  # PUBLIC: what the editing tools act on while I am the editor focus — my selected cell's style
  # (EditorContentPropertyChangerButtonWdgt._styleSubject asks it). A fresh SheetCellStyle each time,
  # its fields read from the cell's format as it stands.
  textStyleSubject: ->
    new SheetCellStyle @, @model.addressFor @selectedCol, @selectedRow

  # PUBLIC: set the cell at `address` in `style`, an object naming, each optional, what the cell is set in --
  # bold and italic (true or false), fontName (a font every fonts menu offers: StringWdgt.isOfferedFont),
  # fontSize (whole px at 100%, in a text's range: StringWdgt.LEAST_FONT_SIZE to MOST_FONT_SIZE), align
  # ("LEFT", "CENTER" or "RIGHT"), fill (a Color) and decimals (a whole number from 0 to 10) -- then show
  # the cell in it and tell the tools; what `style` does not name stays as the cell's format sets it. THE
  # ONE WRITER of a cell's format (SheetCellRecord.format): every tool acting on my selected cell reaches it
  # through the cell's style (SheetCellStyle), the fill tool's colour prompt through setFillOfSelection. An
  # address off the sheet, a font no fonts menu offers, a size or a count of decimals off its range is
  # refused in words, nothing changed; a key no style has, or a value of the wrong kind, is a mistake in the
  # call, thrown as an Error. Every entry is judged before any is written. Formatting an empty cell gives it
  # a record (blank source) to hold the format. Answers nothing: cellStyleAt reads the style back.
  # scripting API
  setCellStyle: (address, style) ->
    throw new Refusal "#{address} is not a\ncell of this sheet"  unless @_colRowOnMySheet(address)?
    throw new Error "setCellStyle: a style is an object, not #{style}"  unless style? and typeof style is "object"
    @_judgeCellStyleEntry key, value  for own key, value of style
    cell = @model.getOrCreateCellAt address
    cell.format = Object.assign {}, (cell.format ? {}), style
    @_settleLayoutsAfter =>
      @_reconcileCellNoSettle cell, cell.value
      @_cells.get(address)?.noteFormatChanged()
    world.noteStyleChanged @
    return

  # THE KEYS OF A CELL'S STYLE (setCellStyle, cellStyleAt), each with its judge: `takes`, the values of its
  # kind, said in an Error's words by `kind`; and `refusal`, for a value of that kind no cell is set in, the
  # words refusing it (none where every value of the kind is taken). A fill is a Color, as the fill tool's
  # colour prompt hands it over: the cell's appearance paints any value's toString() (CellAppearance), so a
  # value of another kind would paint wrong or not at all (a canvas ignores a colour it cannot read) instead
  # of failing; its kind is told by its class, a program's argument judged before anything is written.
  @CELL_STYLE_KEYS:
    bold:
      kind: "true or false", takes: (value) -> typeof value is "boolean"
    italic:
      kind: "true or false", takes: (value) -> typeof value is "boolean"
    fontName:
      kind: "a font's name", takes: ((value) -> typeof value is "string")
      refusal: (value) -> "Not a font the\nfonts menu offers"  unless StringWdgt.isOfferedFont value
    fontSize:
      kind: "a whole number", takes: ((value) -> Number.isInteger value)
      refusal: (value) ->
        least = StringWdgt.LEAST_FONT_SIZE
        most = StringWdgt.MOST_FONT_SIZE
        "A font size goes\nfrom #{least} to #{most}"  unless least <= value <= most
    align:
      kind: "an alignment's name (LEFT, CENTER or RIGHT)", takes: (value) -> AlignmentSpecHorizontal.isAlignmentName value
    fill:
      kind: "a Color", takes: (value) -> value instanceof Color
    decimals:
      kind: "a whole number", takes: ((value) -> Number.isInteger value)
      refusal: (value) -> "A cell shows from\n0 to 10 decimals"  unless 0 <= value <= 10

  # one entry of a style setCellStyle is handed, by its key's judge (CELL_STYLE_KEYS): a key no style has, or
  # a value of the wrong kind, throws an Error; a value of the right kind that no cell is set in is refused
  # in words
  _judgeCellStyleEntry: (key, value) ->
    keys = SimpleSpreadsheetWdgt.CELL_STYLE_KEYS
    unless Object.prototype.hasOwnProperty.call keys, key
      throw new Error "setCellStyle: a style names #{Object.keys(keys).join ", "}, not #{key}"
    judge = keys[key]
    throw new Error "setCellStyle: #{key} is #{judge.kind}, not #{value}"  unless judge.takes value
    refusal = judge.refusal? value
    throw new Refusal refusal  if refusal?
    return

  # PUBLIC: what the cell at `address` is SET in -- a fresh object of the style keys its format states
  # (setCellStyle's), each absent where it states none: the cell then shows the theme's cell font, its
  # content's alignment (numbers right, the rest left), no fill, and a number's own decimals. {} for a
  # cell with no format, and for an address off the sheet (as sourceAt answers "" there).
  # scripting API
  cellStyleAt: (address) ->
    Object.assign {}, @model.cellAt(address)?.format

  # PUBLIC (SheetCellStyle): enter `source` in the cell at `address` through the ordinary commit
  # path (the slider-in-cell tool). A TOOL's entry, imitating no typing: it moves no selection, and it
  # enters in view mode too, where no typing does (the owner's ruling, 2026-12-10: view mode guards a
  # person's accidental typing, not a program). The entry that imitates typing is enterSourceAndMove. An address
  # off the sheet is refused in words, nothing written.
  # scripting API
  enterSource: (address, source) ->
    throw new Refusal "#{address} is not a\ncell of this sheet"  unless @_colRowOnMySheet(address)?
    @_settleLayoutsAfter =>
      @_acceptEditNoSettle() if @_editing
      @_writeSourceNoSettle address, source
      @_formulaBar?.syncNoSettle()
    return

  # PUBLIC: what the cell at `address` SAYS — its source as typed, as my formula bar shows it while the
  # cell is selected; "" for a cell holding none (never written, cleared, or holding a dropped widget).
  # What it computes to is valueAt.
  # scripting API
  sourceAt: (address) ->
    @model.cellAt(address)?.source ? ""

  # PUBLIC: what the cell at `address` computes to — what a reference to it reads (`B3` in another
  # cell's formula): its formula's result, a widget-valued cell's EXPORTED value (a slider's number), its
  # error (a SheetError) where its formula failed, undefined for a cell holding nothing. As of the world's
  # last dataflow drain: an entry is computed at the drain of the cycle it is made in, after the call that
  # made it returns, so a program reads its value from a later cycle (a macro, after a yield).
  # scripting API
  valueAt: (address) ->
    @model.exportedValueAt address

  # PUBLIC: enter `source` in the cell at `address` as typing it there and ending the edit with the key
  # `how` does: the cell selected (an edit open elsewhere committed first, as acting elsewhere commits
  # it), the source written by the one path a typed commit takes (_writeSourceNoSettle: a widget dropped
  # in the cell replaced), then the selection moved as that key moves it (entryMoves: "Enter" down,
  # "Shift+Enter" up, "Tab" right, "Shift+Tab" left) — or, with no `how`, kept on the cell, as an edit
  # ended by acting elsewhere keeps it. A sheet that takes no typing takes no entry imitating it: in view
  # mode, or in view-mode content (_takesEntry; the owner's ruling, 2026-12-10), it REFUSES by a thrown
  # Refusal, changing nothing; so does an address that is no cell of the sheet. A key no edit ends with is
  # a mistake in the call, thrown as an Error. Answers nothing: the value follows at the drain (valueAt), and so
  # does a widget a widget-valued source makes, read then by hostedWidgetAt.
  # scripting API
  enterSourceAndMove: (address, source, how) ->
    throw new Refusal "#{address} is not a\ncell of this sheet" unless @_colRowOnMySheet(address)?
    throw new Refusal "This sheet is shown\nin view mode: it\ntakes no entry" unless @_takesEntry()
    move = @_entryMoveFor how
    if how? and !move?
      throw new Error "enterSourceAndMove: an edit ends with Enter, Shift+Enter, Tab, Shift+Tab or no key, not #{how}"
    @_settleLayoutsAfter =>
      @_selectCellNoSettle address
      @_writeSourceNoSettle address, source
      if move? then @_moveSelectionNoSettle move[0], move[1] else @_formulaBar?.syncNoSettle()
    return

  # PUBLIC (SheetCellStyle): the fill tool's colour prompt, for the cell at `address`; the
  # prompt's choice comes back through setFillOfSelection
  pickFillFor: (address) ->
    @_fillPickAddress = address
    @pickColor "fill:", "setFillOfSelection", (@fillOfAddress(address) ? WorldWdgt.theme.paper)

  # the colour prompt's callback (Widget.pickColor): its colour fills the cell through the one writer
  setFillOfSelection: (aColor) ->
    address = @_fillPickAddress ? @model.addressFor @selectedCol, @selectedRow
    @setCellStyle address, fill: aColor
    return

  # ── zoom (R3) ───────────────────────────────────────────────────────────────────────────

  # PUBLIC: lay me out again at `factor` times my sizes (one of ZOOM_LEVELS): my view (the origin
  # held in its range — a zoom-out shows more whole cells, so the greatest origin falls —, chrome,
  # viewport, scroll bars) and every visible cell's look re-derive, and the selection stays in view.
  # My bars keep their width (the theme's, never zoomed). Every open zoom menu re-ticks — this one, a
  # pinned copy, or one left open while a script zoomed — because my view funnel, which a zoom runs,
  # announces me (_reDeriveViewNoSettle).
  setZoomFactor: (factor) ->
    @_settleLayoutsAfter => @_setZoomFactorNoSettle factor

  _setZoomFactorNoSettle: (factor) ->
    return if factor is @zoomFactor
    @_acceptEditNoSettle() if @_editing
    @zoomFactor = factor
    @minimumExtent = @_leastExtent()
    @_reDeriveViewNoSettle()
    @_cells.forEach (cellWdgt, address) =>
      record = @model.cellAt address
      @_reconcileCellNoSettle record, record.value if record? and cellWdgt.isVisible
    @_scrollToShowSelectionNoSettle()
    @_changed()
    return

  # the zoom menu's row action (SheetFormulaBarWdgt.openZoomMenu): slot 1 is the menu item,
  # slot 2 the subject, slot 3 the level
  setZoomFromMenu: (ignored1, ignored2, factor) ->
    @setZoomFactor factor

  # what a zoom menu row reads to decide whether it is the ticked one (MenuRowReflectionSpec.readerName)
  currentZoomFactor: -> @zoomFactor

  # ── cell reconcile: classify → present into the cell's CellWdgt (spec §9.3/§9.4) ─────────────
  # Called from SheetCellRecord._cacheValue right after a cell recomputes, so it runs INSIDE the
  # dataflow drain's layout settle (DataflowEngine._drainOnePass wraps the pass in
  # world._settleLayoutsAfter) — hence every helper here is a NoSettle core, exactly like the editor.
  # The cell's CellWdgt ALWAYS exists now (the full grid is materialised at construction), so this
  # routes the value into it — it never creates/destroys the cell widget (Phase 8; was the socket
  # create/dispose dance).
  #
  # RETURNS the value to CACHE on the record: normally `value` unchanged, but for a widget-valued cell
  # that keeps its existing widget the RETAINED instance (so the record's @value IS the mounted
  # widget). The fallback chain (spec §9.4):
  #   branch 1 — value IS a Widget → HOST it live in the cell (a slider, a picker). RETAIN an existing
  #     hosted widget of the SAME class: its runtime state IS the cell's live state (a dragged slider's
  #     position; a restored widget's saved position — spec §13 retain-and-remount), so the
  #     just-constructed throwaway is discarded and the live one kept. This is exactly what lets a
  #     widget-valued cell be marked stale by its OWN widget's interaction (cellInput → markStale)
  #     WITHOUT the recompute resetting the widget being dragged. (Re)build only on first mount / class
  #     change. The cell wires the widget so its firings mark the cell stale (interactivity in).
  #   branch 2 — value answers cellPresenter() (a Color → a swatch) → host that presenter. Lifecycle
  #     (spec §13): REBUILD on value change; a churn-skip keeps an unchanged value's presenter, so a
  #     steady cell rebuilds nothing. No reuse-and-update — keeps the sheet value-class-agnostic (it
  #     just calls cellPresenter() again). A presenter is "one-way glass": it is NOT wired.
  #   branch 3 — scalar / error / undefined → no hosted widget: the cell PAINTS toString() (or clears if undefined).
  _reconcileCellNoSettle: (cell, value) ->
    presented = @_presentCellNoSettle cell, value
    @_reflowSpillOfAddressNoSettle cell.address if cell?
    presented

  _presentCellNoSettle: (cell, value) ->
    return value unless cell?
    cellWdgt = @_cells.get cell.address
    unless cellWdgt?
      # off-viewport, no widget (F1). A scalar/presenter/empty value needs none — the record
      # keeps recomputing and a scroll-in materialises + routes. But a value that IS a Widget
      # must mount SOMEWHERE or it would be lost on save (widgets ride the TREE, not the
      # model): materialise its CellWdgt right here, HIDDEN, at its notional off-screen slot —
      # the hidden-rich-cell exemption's other birth path (a formula committed to an
      # off-screen cell yielding `new SliderWdgt`).
      return value unless value instanceof Widget
      colRow = @model.colRowFor cell.address
      return value unless colRow?
      cellWdgt = @_materialiseCellNoSettle cell.address, (colRow.col - @viewOriginCol), (colRow.row - @viewOriginRow)
      cellWdgt.__hide()
    # an OFF-viewport (hidden) cell keeps its CellWdgt only while the record's value IS its
    # hosted widget: a hidden cell whose value just became scalar/presenter/undefined loses the
    # exemption and recycles now (F1 — the viewport invariant; a re-entry rebuilds from the
    # record like any off-screen cell)
    if not cellWdgt.isVisible and not (value instanceof Widget)
      cellWdgt._fullDestroyNoSettle()
      @_cells.delete cell.address
      return value
    # branch 1 — a live Widget value
    if value instanceof Widget
      if cellWdgt.hostedWidget? and cellWdgt.hostedWidget.constructor is value.constructor
        # RETAIN discards the recompute's just-constructed throwaway -- destroy it, or the
        # instances registry keeps one full widget assembly alive PER RECOMPUTE, forever
        # (never mounted, never wired: a pure orphan). NEVER on the F4 widget-entry path,
        # where the value IS the mounted instance itself (identity match, not a throwaway).
        value._fullDestroyNoSettle() unless value is cellWdgt.hostedWidget
        return cellWdgt.hostedWidget               # RETAIN (drag/restore keep the live instance)
      cellWdgt.hostNoSettle value
      cellWdgt.wireValueWidget value
      @_changed()
      return value
    # branch 2 — a value that presents as a widget
    if value? and typeof value.cellPresenter is "function"
      return value if cellWdgt.hostedWidget? and @_presentedValuesEqual cellWdgt.presentedValue, value
      presenter = value.cellPresenter()
      if presenter?
        cellWdgt.hostNoSettle presenter
        cellWdgt.presentedValue = value
        @_changed()
        return value
      # a value class may answer cellPresenter yet decline (undefined) → fall through to branch 3
    # branch 3 — scalar / error / undefined: the cell presents the text via its scalar StringWdgt
    # child (dropping any hosted widget)
    cellWdgt.showScalarNoSettle (@_displayTextFor cell, value), (@_textLookFor cell, value)
    @_formulaBar?.syncNoSettle() if @isSelectedAddress cell.address
    value

  # ── TEXT SPILL (docs/archive/spreadsheet-ux-plan.md R12) ──────────────────────────────────────
  # Left-aligned TEXT runs on into EMPTY cells to its right, stopping at the first cell with content
  # (or the viewport's edge); a covered cell strokes no left edge, so no gridline cuts through the
  # text. Numbers never spill (a number cut short would read as a different number), nor errors, nor
  # right- or centre-aligned text. A row's spill depends on every cell in it, so it is reflowed WHOLE
  # whenever one of its cells is presented, and every visible row after the viewport changes. The
  # editing cell counts as having content: its neighbour's text stops at it.

  _reflowSpillOfAddressNoSettle: (address) ->
    colRow = @model.colRowFor address
    return unless colRow?
    slotRow = colRow.row - @viewOriginRow
    @_reflowSpillOfRowNoSettle slotRow if slotRow >= 0 and slotRow < @_visibleRows()
    return

  _reflowSpillOfRowNoSettle: (slotRow) ->
    row = @viewOriginRow + slotRow
    cols = @_visibleCols()
    inset = @textInsetPx()
    colW = @_colW()
    cellAtSlot = (slotCol) => @_cells.get @model.addressFor (@viewOriginCol + slotCol), row
    spill = []
    covered = []
    slotCol = 0
    while slotCol < cols
      cellWdgt = cellAtSlot slotCol
      need = if @_spillsItsText cellWdgt then cellWdgt.textNeedsWidth inset
      if need? and need > colW
        reach = colW
        next = slotCol + 1
        while reach < need and next < cols and @_isEmptyForSpill cellAtSlot next
          covered[next] = true
          reach += colW
          next += 1
        spill[slotCol] = reach if reach > colW
        slotCol = next
      else
        slotCol += 1
    for slotCol in [0...cols]
      cellAtSlot(slotCol)?.setSpillNoSettle spill[slotCol], (covered[slotCol] is true), inset
    return

  # does this cell's resting text spill? Left-aligned text that is not a number nor an error, shown
  # by a cell that is not being edited
  _spillsItsText: (cellWdgt) ->
    return false unless cellWdgt?._scalarTextWdgt? and cellWdgt.isVisible and not cellWdgt._editorWdgt?
    record = @model.cellAt cellWdgt.address
    value = record?.value
    return false if typeof value is "number" or @isErrorValue value
    (@_textLookFor record, value).alignment is AlignmentSpecHorizontal.LEFT

  # can a neighbour's text run over this cell? Only when it shows nothing at all and is not being
  # edited
  _isEmptyForSpill: (cellWdgt) ->
    return false unless cellWdgt?
    not cellWdgt._scalarTextWdgt? and not cellWdgt.hostedWidget? and not cellWdgt._editorWdgt?

  # a.equals?(b) when the value defines it (Color does), else identity — mirrors the engine's cutoff.
  _presentedValuesEqual: (a, b) ->
    if a?.equals? then a.equals b else a is b

  # the connection target a hosted interactive value-widget fires into (via CellWdgt.cellInput):
  # mark the cell STALE so the drain recomputes its dependents (spec §9.3 — a drag = a per-cycle
  # recompute of the closure). A pooled dataflow mark, NOT a layout settle, so no settle is opened here
  # (the drain owns any settle for the recompute).
  _markCellStaleFromHostedWidgetNoSettle: (address) ->
    cell = @model.cellAt address
    world.dataflow?.markStale cell if cell?
    return

  # PUBLIC: the live widget a cell currently hosts — its value-widget (branch 1, a slider) or
  # presenter (branch 2, a swatch), or undefined for a scalar / empty cell. The public reach into a
  # mounted cell widget (a macro drags `sheet.hostedWidgetAt "A1"`, never the private cell index).
  # scripting API
  hostedWidgetAt: (address) -> @_cells.get(address)?.hostedWidget

  # PUBLIC: the cell widget standing for `address` in my grid -- the one a person drops a widget on, and a
  # program nests one in by `(sheet.cellWidgetAt "A1").embed widget`. I build only the cells in view (and a
  # hidden one hosting a widget), so an address off my sheet, and one with no cell built, are refused in words.
  # scripting API
  cellWidgetAt: (address) ->
    throw new Refusal "#{address} is not a\ncell of this sheet"  unless @_colRowOnMySheet(address)?
    cell = @_cells.get address
    throw new Refusal "#{address} is not\nin view"  unless cell?
    cell

  # ── serialization / duplication (spec §2: the engine index is derived + disposable) ──────────

  # Rebuild every cell's DERIVED state (compiledFn / value / edges) from its persisted @source,
  # then mark all stale so the next drain recomputes the whole sheet in dependency order. A
  # RESTORED (deserialize) or DUPLICATED (deep-copy) sheet re-declares its OWN edges here rather
  # than serializing/copying the shared engine — the two hooks below call this.
  # NoSettle core (not a self-settling wrapper): the notification hooks below call it directly, and
  # the copy/deserialize gesture owns the enclosing settle (layering rule [J]); both hooks fire on a
  # DETACHED sheet (orphan). First RE-INDEX the cells (below) from the restored/copied cell children,
  # so the recompute RETAINS a widget-valued cell's live widget instead of rebuilding it (spec §13);
  # presenters (derived) rebuild from values, scalars repaint.
  _recommitAllCells: ->
    return unless @model?
    @_reindexCellsNoSettle()
    @model.forEachCell (cell) -> FormulaCompiler.commit cell, cell.source
    @model.forEachCell (cell) -> world.dataflow?.markStale cell
    return

  # After restore/duplicate the transient @_cells index + chrome handles are empty, but the
  # widgets rode the tree (the constructor — which would have built them — is SKIPPED on the
  # deserialize/duplicate path, so there is no double grid): the CellWdgts — each carrying its
  # @address and any hosted value/presenter widget (a restored slider keeps its dragged
  # position, spec §13) — inside the snapshot's cells panel (or as direct children in a pre-F5
  # snapshot), plus the DERIVED chrome (panel + header cells), which is DESTROYED and rebuilt
  # from the geometry constants — ONE path serves both snapshot generations. The cells are
  # rescued out of the old chrome first, adopted + re-indexed (back-ref re-attached, so the
  # recompute RETAINS a widget-valued cell's restored widget by class match — a DERIVED
  # presenter is rebuilt from the value, a scalar repaints), and any stray CELL child that is
  # not its hosted widget (a mid-edit overlay editor that rode a subtree snapshot) is
  # destroyed. The formula bar and my two scroll bars are ADOPTED: kept by the sweep, never
  # rebuilt here. Then my view funnel (_reDeriveViewNoSettle) holds the RESTORED view origin in
  # its range, rebuilds the chrome (the fresh panel beneath the adopted bars) + re-homes the
  # adopted cells into the panel, re-establishes the viewport invariant for that origin, whatever
  # mix the snapshot carried (F1): visible cells re-place at
  # their slots, an off-viewport HIDDEN rich cell keeps its exemption (its record's derived
  # value is still undefined here — the predicate's undefined disjunct covers it), anything else recycles,
  # and every on-screen gap fills — and arranges my bars. The transient edit state resets.
  _reindexCellsNoSettle: ->
    @_editing = false
    @_editCol = undefined
    @_editRow = undefined
    @_cells = new Map
    @_cellsPanel = undefined
    @_headerCells = new Map
    # the formula bar is ADOPTED, like the cells: a copy or a snapshot carries it as my child (and
    # my handle to it), so it is re-attached and kept by the sweep below, and the chrome ensure
    # re-syncs it. So are my two scroll bars: a copy or a snapshot carries them as my children, my
    # handles to them and their wires to me, so the sweep keeps them and my base's arrange re-lays
    # them; their tracking edges are declared by the add that brings me into a world
    @_formulaBar?.attachSheet this
    # rescue the data cells out of any snapshot chrome, up to direct children
    for child in @children.slice()
      if child instanceof SheetCellsPanelWdgt
        for inner in child.children.slice()
          @_addNoSettle inner if inner instanceof CellWdgt
    # destroy everything that isn't a data cell, the adopted formula bar or one of my adopted scroll
    # bars: old chrome (now empty of cells) + strays
    for child in @children.slice()
      child._fullDestroyNoSettle() unless child instanceof CellWdgt or child is @_formulaBar or @isMyScrollBar child
    # adopt + index the snapshot's cells; sweep their stray children (a mid-edit editor)
    for child in @children.slice()
      if child instanceof CellWdgt
        child.attachSheet this
        child._editorWdgt = undefined
        child._scalarTextWdgt = undefined
        child._scalarLookKey = undefined
        for grand in child.children.slice()
          grand._fullDestroyNoSettle() unless grand is child.hostedWidget
        @_cells.set child.address, child
    # rebuild chrome + re-home the adopted cells, re-establish the viewport invariant for the
    # restored origin, arrange the adopted bars (see the method comment above)
    @_reDeriveViewNoSettle()
    return

  # after a deep-copy (the duplicate gesture → fullCopy → deepCopy): the copier runs this once the
  # whole subtree — model + records — is cloned, so the copy's fresh records wire THEIR OWN edges
  # (independent of the original's), and a subsequent edit to the original leaves the copy alone.
  _reactToBeingCopied: ->
    @_recommitAllCells()

  # after deserialize (loading a saved world/sheet): the same source-driven rebuild.
  _afterDeserialization: ->
    @_recommitAllCells()

  # NODE DEATH on every cell: drop its edges from the shared engine (the Phase-1 removeAllEdgesOf
  # method) — a destroyed sheet's cells are gone, so leaving their edges is a leak and a ghost
  # recompute. This belongs in the CORE, not on the public destroy() wrapper: bulk teardown
  # (fullDestroyChildren / _fullDestroyNoSettle / resetWorld) recurses core-to-core and never
  # touches the public verb, so cleanup hung there is skipped in exactly the case that needs it —
  # a whole subtree containing a sheet going away. Same rule, same reason, as
  # ShortcutWdgt's tracker cleanup.
  # The @model? guard covers the deserialization path, where an Object.create'd instance can be
  # destroyed before its model lands; forEachCell over an empty Map is a no-op, and
  # removeAllEdgesOf is cheap for a cell that was never a node.
  # My keyboard membership needs no line here — the base core drops me from world.keyboardEventsReceivers
  # itself, and the whole subtree (panel, headers, cells, any live editor on a cell) goes down with
  # super's child destruction.
  _destroyNoSettle: ->
    super
    @model?.forEachCell (cell) -> world.dataflow?.removeAllEdgesOf cell
