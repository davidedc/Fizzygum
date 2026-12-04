# Toolbars — who a tool works for

How a toolbar is built, where it can stand, and what each of its tools acts on. Present tense, verified
against `src/` on 2026-11-17. The rulings this describes, the alternatives they rejected and the measurements
behind them live in `docs/archive/docked-and-floating-toolbars-plan.md` (§4 rulings R1–R10 and decisions D1–D8,
§11 rejected alternatives).

**The rule in one paragraph.** A toolbar answers one question: *who do I work for*. Docked in a window's edge
slot, it works for that window, and its reach is that window's content and everything inside it; floating, it
works for the person. Each tool resolves its own subject from that answer, by its own kind, so a toolbar that
mixes kinds is right by construction. Where nothing in reach is something a tool applies to, the tool does
nothing: a docked toolbar never falls back to working for the person.

---

## 1. Construction

- **One construction for every toolbar.** `ToolbarWdgt` (`src/app-kit/`) is a `ViewportWdgt` around a
  `ToolPanelWdgt` grid. `ToolPanelWdgt._addNoSettle` stands each item in a **tool cell**
  (`GlassBoxBottomWdgt`). An item that acts on its own press (`actionableAsThumbnail: true`) is wrapped bare,
  and a tap on its cell reaches it. Any other item is there to be dragged out, and the cell puts a **lid**
  over it (`GlassBoxTopWdgt`), which takes the press and hands out a copy.
- **One way out of a cell, at one size.** A lidded cell hands out ONE thing however it is taken:
  `GlassBoxBottomWdgt.copyOfToolToHandOut`, a fresh copy of its tool (no Template), at the size the tool came
  into the cell at. The lid is a creator (§6): a click on it places that copy and a drag out of it carries it.
  The CELL keeps the size (`toolOwnExtent`, recorded by `ToolPanelWdgt._addNoSettle` before the cell fits the
  tool to its mark box), so no size travels on the widget or its copies: a widget a person resizes and puts
  into a toolbar comes out of it, by a click or a drag, at the size it went in at. A toolbar builds its own
  roster at each tool's `toolExtent`, where the tool's class states one (`ToolbarWdgt._rosterAtToolExtents`);
  a tool that states none goes in, and comes out, at the size it is built at.
- **A cell's two roles.** What a tap on a cell reaches (its lid, or the tool itself) is the TARGET and fills the
  44 cell; the tool's PICTURE stands in the 32 **mark box** centred in it (`GlassBoxBottomWdgt._reLayoutSelf`). A
  tool under a lid is sized to the mark box. A tool that is its own target keeps the whole cell and draws its face
  at the mark box's side when its face is a picture filling its box (`drawsFaceInToolMarkBox`, written by the cell
  as `glyphSize`); a face drawn as a glyph for the whole cell keeps its size. The look and the faces:
  [`visual-design-system.md`](visual-design-system.md), "The tool cell".
- **A one-row band is as deep as a strip.** The grid has padding along its strip only (`ToolPanelWdgt`), so a
  one-row toolbar is one cell deep and its band, with its card's two border lines, 46: a frame strip's thickness.
  One-row bands docked on different sides line up, and collapsing one would give no room back, so it offers no
  collapse piece (below). A band's grid runs along the band (its edge spec's run axis, asked of the toolbar), whatever its box's
  shape.
- **A band's strip is its handle.** A band offers its collapse piece only where collapsing gives room back (it is
  thicker than its strip, or collapsed: the way back), so a one-row toolbar band, as deep as its strip, offers none;
  its strip, showing no piece and no title, shows a grip mark, a field of dots (`FrameStripAppearance`; the look in
  `visual-design-system.md`, "The bar's pieces"). A press anywhere on the strip is still the strip's: a drag lifts the
  band. The two-cell paint toolbox and a docked document keep their piece.
- **A toolbar's depth is counted in cells.** A toolbar has a depth of its own (`ToolbarWdgt.depthInCells`: the
  theme's `toolRows`, 1, unless its class states one; `PaintToolbarWdgt` states 2, a two-column toolbox): the depth it
  is born at floating (its window hugs that many columns) and the depth a Maker's own toolbar docks at. A floating
  toolbar whose keyed roster grows or shrinks (§4.3) is hugged again at the depth it stands at. A toolbar that
  arrives from somewhere (a window on the desktop, a frame on the hand) docks at the depth it STANDS at: the band's
  spec records how many whole cells its shorter side holds (`EdgeDockLayoutSpec.depthInCells`, written by
  `FrameWdgt._edgeDockSpecFor`; `ToolbarWdgt.depthInCellsAsIStand`), a count, so the pixels follow the theme at every
  measure; a frame fresh from its constructor has no shape of its own and docks at the toolbar's own depth. A person
  who shapes a floating toolbar into a two-cell column by its grip keeps that shape docked, and lifted out again. The
  toolbar hands its depth to its grid (`ToolbarWdgt.dockThickness`, the floating hug): the grid reads none.
- **A subclass is an item list.** `_toolbarItems` returns the items, each made afresh as it is asked (a `new X`
  inside a method makes no load-order edge and needs none), and `dockSide` names the edge slot it takes by default (`'left'`; the text
  bar, and the sheet bar with it, say `'top'`). Everything else (docking, the refresh, the transfers of a paint tool) is the
  base's. `PaintToolbarWdgt` lists Undo and Redo, then a cell per key of its ROSTER, a table (§4.3).
- **Born locked.** `_buildAndConnectChildrenNoSettle` adds the items and disables drags, drops and editing
  on the strip: its items are tools to use or to drag out, never editable content.
- **Two homes, one object.** A toolbar is always a `FrameWdgt`'s payload. FLOATING, that frame is a desktop
  window (a toolbar creator button builds one, `ToolbarCreatorButtonWdgt._buildToolWindow`; the Super toolbar's app
  another, `world.openFrameHuggingPayload`). DOCKED, it is a
  band in a host window's edge slot. A Maker declares its toolbars with `_toolbarClasses` (a list of toolbar
  classes), and `FrameWdgt._buildDockedToolbarsNoSettle` frames each and docks it at its `dockSide`
  (`FrameWdgt._dockFrameNoSettle`). The same object moves between the homes: a band's grip dragged onto the
  desktop makes it a window, and a toolbar window dropped on a window's edge, after the drag-embed dwell,
  makes it a band.
- **Hidden tools.** Tools the strip cannot show are reached through its overflow chevron
  (`OverflowChevronButtonWdgt`). Each row clicks the widget a tap on that cell reaches
  (`GlassBoxBottomWdgt.thumbnailClickReceiver`, `triggerToolFromMenu`), so a row and a tap obey one dispatch
  contract. A docked bar's chevron stays usable under a person's grip: a drag of a window's resize grip stops at
  the smallest extent at which every docked bar keeps its one-slot run (`ToolbarWdgt.shortestDockedRun`) and
  stays inside the window, and at which a strip carrying a title keeps close, collapse and its edit toggle whole
  (`FrameBarWdgt.shortestStripKeepingEveryPiece`): ONE floor, `FrameWdgt.smallestExtentKeepingMyControlsUsable`,
  asked by `FrameGripWdgt._extentMyDragAsksOfMyTarget`. A strip with no title (a toolbar window's, along its short
  side) is not floored. That is the person's gesture only, never a minimum: code can still force a window to any
  extent; in view mode the tool bands are put away and ask no floor, a band that stands (a docked document) asks
  none either (only a toolbar answers `shortestDockedRun`), and the strip still does.
- **Chrome.** `ToolbarWdgt.excludedFromEditorFocusTracking` answers true: a press anywhere in a toolbar
  neither takes nor clears the editor focus, which is what its property tools act on. Every menu answers it
  too (`MenuWdgt`, pinned or not), a toolbar's overflow menu and the Fonts menu among them, so a menu's rows
  act on the selection without moving it. A prompt is no menu: the field a person types into takes the focus.

The toolbars: `TextToolbarWdgt`, `SheetToolbarWdgt` (the text bar plus the sheet's tools), `PaintToolbarWdgt`,
`SlidesToolbarWdgt`, `DashboardsToolbarWdgt`, `PatchProgrammingToolbarWdgt`, `PlotsToolbarWdgt`,
`WindowsToolbarWdgt` and `SuperToolbarWdgt` (which opens the others).

## 2. Docked means one thing

- **Docked = a band in a window's EDGE SLOT** (`FrameWdgt.dockHost`: my parent, when my layout spec is an
  edge dock; else undefined). A toolbar standing inside a window as its CONTENT is not docked and works for
  the person, exactly like a floating one.
- **A side holds a list of bands** (`FrameWdgt.dockedFrames`, a side to its bands, outermost first). A frame docked
  on a side joins its list at the end, nearest the content, and nothing is destroyed to make room: a side's bands
  measure together as one band would and stand side by side, as far apart as bands of different sides stand where
  they meet (`FrameWdgt._bandBoxesAt`, the one home of each band's place). A band that leaves its side (lifted out,
  floated, re-sided, destroyed) leaves the list and the others close up; one re-sided by its "Dock ▸ side" row
  joins the new side nearest the content. The corners are fixed: top and bottom bands span the body, left and right
  columns stand between them.
- **Every edge-slot dock ties**, whatever the host holds: no content, or content that is itself a toolbar. A band
  never asks its host's content whom it works for.
- **A window docks only the toolbars its own KIND declares.** A Maker answers `_toolbarClasses` (a Drawings Maker
  two: the toolbox and the colour band, each at its own side), and `FrameWdgt._buildDockedToolbarsNoSettle` docks
  each, recording its band as one its content BROUGHT on the band's spec (`EdgeDockLayoutSpec.broughtByContent`). A
  plain window declares none, whatever it holds: a Maker dropped into an empty window wears its own toolbars, and the
  outer window docks nothing for it. So a content change retires no
  band: a widget dropped into an empty window, or a content leaving by any door (`FrameWdgt._reactToChildRemoved`),
  leaves every band where it is, alive, and a Maker whose payload is rebuilt keeps its own bands, with their sides,
  their places and their collapse. A declared toolbar no band its content brought holds is MISSING
  (`FrameWdgt._missingToolbarClasses`, a band holding a toolbar of exactly that class, whatever else is docked): the
  rebuild docks the missing ones, and the Maker's "Toolbar" row is offered while one is missing and docks every
  missing one at the side it names; the row's verb asks again at the click (`FrameWdgt.addToolbarAtSide`), so a
  pinned "Toolbar" submenu docks nothing once none is missing. A band re-sided
  stays its host's own, by its "Dock" row or by its strip: lifted out and docked again on the same host in one
  gesture, the band carries that host across it (`FrameWdgt._liftedAsTheOwnBandOf`, settled at
  `FrameWdgt._reactToBeingDropped`). A band floated away, or dropped anywhere else, and docked again later is a
  person's. A band is a window too: one whose payload leaves it keeps its thickness, the one its payload was granted,
  and holds no longer what its host's content brought.
- **View mode puts away only what is there for editing.** A host that holds an edit mode and is viewing disengages
  a band exactly when its payload answers `isAnAmenityForEditing` (a toolbar: `ToolbarWdgt`); any other band, a
  docked document, a band whose payload left, stands in both modes (`EdgeDockLayoutSpec.engagedUnder`,
  the one home of the rule, read when the mode flips, `FrameWdgt._engageDocksNoSettle`, and by a fresh dock's spec). A
  disengaged band is still docked: hidden, taking no room, and still listed among the host's payloads
  (`FrameWdgt.dockedPayloads`). While the host views, the gestures that compose it refuse: a drag on a band's strip
  moves the host (`FrameWdgt.wantsDetachOfChild` answers only while the host's mode engages every dock), a band's
  "Dock" and "Float" rows are not offered and their verbs refuse, and no band is offered a slot (below); the dev menu's
  generic rows ("Pick up", "Attach", "Close") act on a band as on any widget. A Maker's view mode reaches the content of a document docked
  on it (its text refuses typing: the Maker holds the mode, `providesAmenitiesForEditing`); a plain window whose mode
  lives in its content does not reach a band, which is no content of it.
- **A window in view mode offers no slot.** `FrameWdgt.dockSideAt`, the dock offer the hand asks, answers
  nothing while the window's mode disengages its tool docks (`_myModeEngagesMyDocks`: it holds an edit mode and is
  viewing) or while it stands in view-mode content: the gestures that compose a viewing window refuse, and a tool
  band would land hidden. A frame dragged over it meets the reluctant cue of any view-mode content and lands on the
  desktop. A toolbar is born locked, so its own frame offers no slot either, docked or floating: a frame released over
  a docked band is offered the HOST's slot.
- **The preview of a dock is the band it would make.** While a frame hovers over an offer the hand washes
  `FrameWdgt.bandBoxIfDocked(frame, side)`: where the band would stand and how big, derived from the terms
  the dock itself would produce (the spec, the frame's thickness under it, the host's arrange), with nothing
  docked. A wash, never a ring: the band is a place nothing stands in yet, and a ring marks a thing
  (`HighlighterWdgt.landingAreaStyle`). `dockBandBoxAt(side)` is the strip the offer is made from, a place to
  aim at.
- **The seam.** `ToolbarWdgt.hostWindow` asks the toolbar's frame for its `dockHost` at every asking; nothing
  stores it. `ToolbarWdgt.hostWindowOf(aWidget)` (a static) is the one home every tool asks: it asks the one climb,
  `ToolbarWdgt.toolbarOf(aWidget)`, from the tool, nearest first, to the first ancestor answering `hostWindow`. The climb tests a capability
  (`hostWindow?`), never a class, so a tool stands in any toolbar. A tool standing in no toolbar works for the person.
- **Reach.** "In reach of host H" means inside H's CONTENT subtree (`H.contents` is the widget or an ancestor
  of it). A band is not its host's content.

## 3. Who a tool works for, per kind

The kind belongs to the TOOL, never to the toolbar.

| Kind | Classes | Docked on host H | Floating (or in no toolbar) | Dimmed |
|---|---|---|---|---|
| **Mode** (paint) | `CodeInjectingSimpleRectangularButtonWdgt` | sets its tool on H, drawings inside or not | sets the person's tool | never |
| **Property** | the `EditorContentPropertyChangerButtonWdgt` family | acts on the editor focus only while it is in H's reach | acts on the editor focus wherever it is | while nothing offers its verb |
| **Creator** | `CreatorWdgt`: `CreatorButtonWdgt`, the lid `GlassBoxTopWdgt` | places into H's content when it takes a placed widget, else makes nothing | places into the topmost window that takes it, else beside the tool on the desktop | never |
| **Subject-less** | `ToolbarCreatorButtonWdgt` subclasses, `TemplatesButtonWdgt` | unaffected | unaffected | never |

**Why modes and properties differ.** A property tool is applied when the TOOL is pressed, so "the last thing
the person touched" is a usable subject. A mode tool is applied when the CONTENT is pressed, so its answer must
be known before the content is touched, and cannot depend on a focus that moves only when it is. Two property
bars cannot disagree either: both mirror one paragraph, while a mode is a standing choice two bars could hold
differently. Hence, for modes only, **the nearer holder wins**: the person's tool drives only the drawings that
stand in no window wearing drawing tools. A floating text bar still acts on a paragraph of a Docs Maker that
wears its own bar.

**Content in view mode refuses restyling**, whatever toolbar asks: it hands a property tool nothing
(`WorldWdgt.editableEditorFocus`, §5.1), and a drawing in view mode carries no tool (§4.2). A creator's click
into a window in view mode places nothing there (its content does not take placed widgets). It takes no drop
either: ONE door, `Widget.wantsDropOfChild`, answers "my drops are on and I sit in no view-mode content", and every
receiver's own answer goes through it (a viewport, a sheet's cell), so the hand's two drop climbs and a viewport's
edge auto-scroll all ask it. No drag takes anything out of it, by the mirror door: `Widget.grabsToParentWhenDragged` asks the holder
a widget would LEAVE the drop door's question (`@parent.sitsInViewModeContent()`), so a drag that would lift a widget
out of view-mode content, at any depth, climbs instead, as from an item the flip locked (the flip locks only the
content's own items), and takes the content as a whole; drags that lift nothing out (a slider's thumb, a handle, a
grip) keep their own answers, and a drag on a button there is cancelled, as on any button in content: it is no
payload, whatever its holder declares (`ButtonWdgt.isDetachablePayloadOfMyParent` asks the view-mode question
first), so no lift grip is drawn on it. (The base context menu's rows, "Pick up" among them, await the owner's
row-by-row ruling: BACKLOG.) A widget that answers edit mode itself (a folder link)
is held by its holder's answer too, while what a folder holds still lifts out. And the editor-focus outline never
frames it (`WorldWdgt._widgetBeingEdited` asks `sitsInViewModeContent` first).

A panel page that leaves its window (its own "Pick up", "Attach", "Delete") leaves a fresh, empty page of its kind
behind, in the window's mode (`StretchableWidgetContainerWdgt._reactToChildRemoved`, owner ruling 2026-11-19), so the
window's pencil, its placements and its drops reach the page it holds, never the departed one. A drawing's canvas is
not replaced, and a tilted page taken out of its rotation island is heard only by the island (BACKLOG).

**Which content is in view mode** (`Widget.sitsInViewModeContent`): view mode is inherited DOWNWARD, bounded by
windows.
- A window that offers its own edit toggle (`FrameWdgt.offersEditToggle`, the one definition its strip's pencil
  reads) answers alone for its content, by its mode. So an edit-mode Maker nested in a view-mode document stays
  editable.
- A mode held FIXED is always edit mode (`alwaysInEditMode`, declared by `FolderWindowWdgt`, `BinWdgt`,
  `FolderShortcutWdgt` and `BinOpenerWdgt`: taking widgets and giving them up is their job). Such a widget answers
  false itself, and a window holding one, itself or in its content, answers edit mode for its content as a window
  with its own toggle does; its chrome (a title, a link's caption) follows the content around it. So a folder window
  nested in a view-mode document, its panel, and a folder or bin link standing in one answer edit mode and keep
  taking drops. A folder
  window offers no pencil (`offersEditToggle`), and a declared widget asked to disable its editing stays on
  (`Widget._disableDragsDropsAndEditingNoSettle`, `FrameWdgt`'s).
- Any other mode holder in view mode makes everything in it view-only, whatever a holder nearer the widget says.
  So a bare drawing in a view-mode document refuses paint, although its own canvas, a holder by class, keeps its
  flag on: its surface carries no tool and its canvas stamps no drop.
- A sheet holds an edit mode of its own (`SimpleSpreadsheetWdgt.providesAmenitiesForEditing`), which its
  window's pencil switches, as every Maker's document does (`MakerDocumentWdgt` declares the toggle once for
  them all). In view mode, its own or that of a document it stands in, it takes no entry. Every door to a
  cell asks: an edit start, a commit, a clear (`_takesEntry`: its own mode, and the content around it), a drop
  into a cell, a drag out of one (the walk, which a viewing sheet answers for its cells). Its own flip commits
  an open edit first; an edit open across a flip of the document around it ends without writing at its next
  key there, and back in edit mode a key resumes it. The arrows still move its selection, the wheel and the
  zoom still act, and a widget living in a cell (a slider) still works: view mode is a use mode. Its own view
  mode is also a look (its headers put away, fainter gridlines, a plain formula field:
  [`visual-design-system.md`](visual-design-system.md), "Spreadsheet grid"), which follows its own mode
  alone.
- A text in view-mode content takes no typing, at any depth, unless its app declared it an INPUT (owner ruling
  2026-11-19). Every edit start asks the text's ONE door, `StringWdgt.isTextEntryField` (editable, and in no
  view-mode content unless `takesTypingInViewMode`): a click, a press, a double or triple click, a click on the
  empty part of a pane holding the text alone, a press on a desktop link's plate, Tab. The flip to view mode
  writes nothing on a text; it ends an edit open inside what it flipped whose text the door now refuses. So the °C↔°F converter's
  two number fields (declared) keep taking typing, while its formula boxes, Info docs' and the Sample Slide's link
  captions and URLs refuse it, and a press on a link's plate in view-mode content opens the link. View mode is a
  USE mode: no world-level or caret-level door refuses typing; the text's own door does.

## 4. Mode tools: the holders and the paint surface

### 4.1 The holders

What a person paints with is a DRAWING CHOICE in three PIECES: the tool (a KEY, one of `DrawingTool.stockRecipes`'
keys, or undefined for an empty hand), the ink (a `Color`) and the pen's size step (a number from 1 to
`User.DRAWING_SIZE_STEPS`, which a tool's `sizes` reads). Each piece is held by one of two HOLDERS, piece by piece,
and both answer the same keyed pair, `heldDrawingChoice(piece)` and `holdDrawingChoice(piece, value)` (the one
write, `User.writeDrawingChoice` for both, idempotent: holding what is already held changes nothing and tells no one), over the one map from a piece
to the field that holds it (`User.DRAWING_CHOICE_FIELDS`: `armedDrawingTool`, `drawingInk`, `drawingSizeStep`):

- **The person**, `world.user` (`User`, a plain collaborator, not a widget). Born holding the pencil, black and the
  middle step, and ALWAYS holding an ink and a step (`User.DRAWING_PIECES_ALWAYS_HELD`): of either, none is no
  choice, so the person's write keeps what the person holds when handed none, while a tool of none is the empty
  hand, held like any tool. A change announces (`markNonValueChange`), which every toolbar hears (§7). Saved with the world, in
  the person's record (the ink by reference, as the desktop's colour is:
  [`serialization-duplication-reference.md`](serialization-duplication-reference.md)).
- **A window**, `FrameWdgt`: one plain field per piece, undefined by default, riding the window's ordinary save and
  copy. A window's choice of a piece counts only while the window WEARS that piece: one of its docked payloads has
  a cell choosing it (`ToolbarWdgt.drawingPiecesHeld`: the toolbox `["tool"]`, the colour band
  `["ink", "sizeStep"]`, any other toolbar none; `ToolbarWdgt.wearsDrawingPiece(aFrame, piece)`). A toolbar
  destroyed in its slot (closed with its band, say) leaves the field set, and nothing reads it until a toolbar
  choosing that piece arrives again. After a real change, `FrameWdgt.holdDrawingChoice` tells each payload it
  wears `noteToolStatesChanged`. A window holds only the value; what a tool's key means is the parts' business.

Two toolbars docked on one window agree, because each choice lives on the WINDOW, never on a toolbar; and a window
wearing the toolbox but not the colour band holds its tool while the person holds its ink and step.

Beside its tool, a holder keeps the tool it held BEFORE (`previousDrawingTool`, a key or undefined), written by the
one write as the tool changes (and set from the person's record as a load restores them), so a tool that hands
the tool back re-arms it (the colour picker, once it has picked: the glass's `armPreviousTool`). It rides the
person's record and a window's save and copy as the tool does, and a load vets it as it vets the tool.

**A choice cell** (`HolderChoiceButtonWdgt`: its piece `drawingPiece`, its value `drawingChoice`) answers its own
press. Its holder is `ToolbarWdgt.hostWindowOf(@) ? world.user`, read at every asking, and a press states
`holder.holdDrawingChoice drawingPiece, <the choice a press holds>`; `isActiveTool` reads the same holder. "The same choice" has one
meaning, `User.sameDrawingChoice` (the same value, or an equal `Color`): a cell is lit by it, and a holder's write
finds by it that what it is handed is already held, so re-stating an equal ink announces nothing. The paint tool cell
(`CodeInjectingSimpleRectangularButtonWdgt`) is one, and a second tap on the tool in hand puts it down, an empty
hand: a meaning of the GESTURE, so nothing that merely re-states a tool (a restored snapshot) can be mistaken for
one. The colour band (`PaintColorsToolbarWdgt`, docked along a Drawings Maker's bottom, two cells deep) holds the
others: an ink cell per colour of its palette (`DrawingInkButtonWdgt`, a swatch), a cell per size step
(`DrawingSizeButtonWdgt`, a dot in the ink its holder holds, read as it paints, so the dots show the ink in hand;
a copy standing in no toolbar, the one an overflow row photographs, is pictured in the toolbar glyph ink, as every
copy's face is),
and "More colors…" (`MoreColorsButtonWdgt`: the colour prompt, seeded with the holder's ink, whose answer becomes
the holder's ink; active while that ink is none of the palette's). A docked choice cell always sets its host's
choice, drawings inside or not: a window wearing a toolbox has a tool, as a drawing board has a tray. A mode tool
always has something to act on, so it never dims.

### 4.2 The surface takes its tool up at use

Nothing pushes a tool onto a drawing. The paint surface, `CanvasGlassTopWdgt` ("the glass", over the
drawing's canvas), owns the six pointer handlers as CLASS methods. A STROKE is a press, and those handlers are its
whole life: each maps its point ONCE, through the canvas's `drawingPointAt` (the one mapping, which a stamp's
caller maps the stamped widget's top left through too), to a drawing pixel before any tool code sees it, and calls
the tool's HOOKS, each of which a tool may leave out:

- `pressBegan`, while a tool is in reach (below): on the glass's PENDING STAMP (below), the press is kept and opens
  no stroke, so its release puts the caret back in the text; anywhere else on the glass, the pending stamp, if
  there is one, is COMMITTED first, a step of its own, then the press takes the tool up (`_takeUpToolInReach`),
  opens a STEP on the canvas (`beginStep`) and the stroke, started at that pixel (`strokeStart`) with no length run yet
  (`strokeLength`) and a random source of its own (a `SeededRandom` seeded with the drawing's next stroke number,
  `StretchableCanvasWdgt.nextStrokeSeed`, so the same strokes on the same drawing draw the same numbers), then
  `strokeBegan point`.
- `pressMoved`, with a stroke open on this glass and a point other than the stroke's last: `strokeMoved point`,
  the stroke's length takes in the step from its last point, and the point becomes the stroke's last
  (`previousPoint`). A pressed move at the stroke's last point does
  nothing: the pointer re-sends a pressed move at a standing position every cycle, and paint is a function of the
  pointer's events, never of the clock, so a stroke held still paints once, whatever its ink. With none open here (a stroke begun on another drawing passing over, a press that is not
  primary) the move lays no paint: it is a hover, so ink stays on the drawing its stroke began on.
- `pressEnded`: the feedback goes (a shape's preview never outlives the release that paints it, nor waits for a
  move that, under a finger, never comes), `strokeEnded point`, then the stroke and the step close (`endStep`)
  whatever the hook did.
- `pressCancelled` (a scroll took the press, a lift, an abort, a close: the pointer's ending contract): no hook
  runs, and the canvas puts the drawing back as the step found it (`cancelStep`): its pixels, and on a drawing the
  step found never painted what a first paint sets, so a cancelled first stroke leaves it as never painted.
- `hoverMoved`, a move that lays no paint: takes the tool up, then `hovered point`, unless the hand carries a
  widget, whose drop is what a person aims then, or the pointer stands on the pending stamp, where a press types
  rather than paints.
- `hoverExited`: the feedback goes and the run BREAKS, so the stroke's next point over the glass starts it again
  and no join crosses the drawing where the pointer never went.

The glass holds at most one PENDING STAMP (`pendingStamp`, a field naming its child, so a save keeps it and a copy
names its own): a widget over the drawing, not in it yet — the text the text tool opens (`openPendingText`, at the
stroke's RELEASE, so the click lands on the glass and the drawing takes the focus) — typed in at once, the style
the drawing hands the text tools (`StretchableCanvasWdgt.textStyleSubject`, §5.1), and refusing the lift
(`lockToPanels`: a grab climbs to the glass, which rejects drags), and going where the drawing goes, at its offset
from the drawing's top left (the drawing's layout moves its glass with the glass's children:
`StretchableCanvasWdgt._reLayout`). The next press on the glass off it, while the glass owns the drags that start
on it (a tool in reach, `ownsDragsStartingOnMe`), COMMITS it:
its picture is stamped into the drawing with no shadow, where it shows, then it is destroyed; Esc while it is
typed in CANCELS it (the caret's `cancel`, escalated to the glass); a press elsewhere only ends its edit. Its
arrival and its leaving are announced (`WorldWdgt.noteStyleChanged` of the drawing), the field cleared in one
place, as it leaves (`_reactToChildRemoved`). A press that would commit one whose letters are not in yet waits in
the input queue, as a drop does (`ActivePointerWdgt.pressWouldBakeColdText`, the input doc).

A hook paints only through the glass's PAINT VERBS (its `#: paint verbs` category), in whole drawing pixels:
- **reading**: `ink` (its nearest holder's of the ink), `paper` (the drawing's, `CanvasWdgt.paperColor`), `penSize`
  (the tool's `sizes` at its nearest holder's size step), `previousPoint`, `strokeStart`, `strokeLength` (the
  stroke's run so far: the distances between its points, a run the pointer broke adding nothing across the gap),
  `drawingExtent`, `random` (the stroke's seeded source: never `Math.random`, whose numbers differ at every run) and
  `pixelAt` (a pixel's colour, read with no step);
- **painting**, each laid in whole pixels through the canvas's one painting door, `getContextForPainting`, told
  the rectangle it covers (by integer `fillRect` framed in drawing pixels; the fill in the painting's own device
  pixels), so every backend lays the same pixels and a step keeps exactly what it changed: `dot`, `segment` (the integer line between two pixels, both ends included, the round nib
  stamped at every step), `sprayAt` (one-pixel dots at whole offsets inside a disc, drawn from `random`), `fillAt`
  (the region joined side by side and above and below to a pixel, within a tolerance of its colour in every
  channel, 64 unless told: `StretchableCanvasWdgt.fillFrom`, read and flooded in the painting's own device pixels,
  so a line one drawing pixel wide holds it at every pixel ratio), `shape(kind, from, to, ink, size, filled)` (a
  line, or a rectangle, an ellipse or a rounded rectangle in the box of its two corners, both included: filled, or
  a ring `size` thick, the shape less its erosion by `size`, so a ring is closed and holds a fill) and `polygon` (a
  closed outline of segments, or its inside by scanlines through the pixels' centres), `stamp(widget, at)` (a
  widget's picture, with no shadow, its top left at a drawing pixel: the canvas's one stamp verb,
  `stampPictureOf`) and `openPendingText(at)` (a pending text there, in the ink and at the pen's size as they stand
  as it opens); and, for what no verb says,
  `paintContext`, the drawing's own context, through the door told no rectangle, so its step keeps the whole drawing;
- **choosing**: `setInk` (the nearest ink holder's ink becomes a colour) and `armPreviousTool` (§4.1);
- **feedback**, on the glass's own raster, never on the drawing: `previewDot` (the nib's outline, in
  `Theme.paintPreviewOutline`), `previewShape` and `previewPolygon` (what the painting verb with the same arguments
  would lay) and `clearPreview`.

The step is what an undo takes back: the canvas keeps the picture as the step found it, and its close keeps, in the
drawing's history, what the step changed (§5.4).

- `_takeUpToolInReach` compares the member code (`DrawingToolBase.memberCode`, a JSON text of member name →
  source) of the tool it should carry now (`_toolInReach`) with the code it last took up (`_takenUpToolCode`, a
  plain saved field). Unchanged: one string compare, the same string while nothing changed. Changed: it removes
  every member it put on itself at its last take-up (`_takenUpMemberNames`, saved beside the code), then compiles
  the members of the new code, read once, on itself from their sources, so two tools never mix on one surface.
  A member under a name the surface answers is never put on it (§4.3). Each other member is put on in its own
  try, and the code and the names made are recorded whatever happens, so a member whose text throws as it is
  evaluated is simply absent, the first such failure is rethrown once (the pointer event's catch says it in the
  Error log), and no later move tries it again.
- `_toolInReach`: none while the drawing sits in view-mode content (`Widget.sitsInViewModeContent`); else the
  person's tool for the key its holder of the tool holds (`DrawingTool.of`, §4.3); none while that holder holds no
  key.
- `_holderOf(piece)`: climbing the surface's ancestors, the first window whose CONTENT the climb came through and
  that wears that piece; none, and the person. Asked for each piece at its use (`_toolInReach`, `ink`, `penSize`).
  A bare drawing nested in a Docs Maker that wears a toolbox follows that window for its tool and the person for
  its ink; a Drawings Maker nested there wears its own toolbars and follows its own window.
- `ink` and `penSize` read their piece through `_choiceToPaintWith`: the holder's choice, else the person's, the
  holder every climb ends at, who always holds both (`User.DRAWING_PIECES_ALWAYS_HELD`). A window wearing a cell of a piece may hold none of it (a cell
  put into a band already docked brings nothing), and a stroke there still paints. The tool is never deferred: a
  holder holding no tool is an empty hand.
- **The press, while a tool is in reach** (`CanvasGlassTopWdgt.pressBegan`, `ownsDragsStartingOnMe`): the surface
  keeps the press (it answers `false`, so no holder takes it) and owns a drag that starts on it (so a
  finger's press is armed at once, with no hold), so a stroke on a drawing that scrolls in its pane paints and never
  scrolls it. With no tool in reach (the tool put down, or view mode) the surface passes the press on as any widget
  does and owns no drag, and a drag on a scrolling drawing pans it (`input-and-gestures.md`, "Arming and its two
  capabilities").
- **Rasters are made at use**: a drawing laid out but never shown has neither its painting nor the glass's raster.
  The canvas's painting door makes the painting at the first paint (`getContextForPainting`), and the glass makes its
  own raster when it first shows an outline (`_previewContext`), so a drawing that appears under a resting pointer
  can be hovered, and painted, before anything has drawn it.

So no change of hand, of a window's choice, of docking, of nesting or of mode can leave a surface carrying a stale
tool: the question is asked at the event that uses the answer. A finger has no hover of its own: its press takes
the tool up, and so does its pressed move over a drawing its stroke did not begin on, a hover there. A take-up compiles CoffeeScript, a few milliseconds once per change; every profile ships the
compiler.

### 4.3 What a tool key means: the person's tool and the person's own tools

- **A tool is MEMBERS**: a record of member name → CoffeeScript source, each a function literal or a value written
  as code, which the surface carries as its own instance members — the hooks the glass calls (§4.2), any helpers
  they call, and `sizes`, the pen's pixels at the three size steps a holder may hold. The stock tools are the records of
  `DrawingTool.stockRecipes` (pencil, brush, spray, eraser, fill, color picker, line, text, rectangle, ellipse,
  filled rectangle, filled ellipse), answered by `DrawingTool.stockMembers`. The toolbox shows a cell for each key of its
  ROSTER, a table (`PaintToolbarWdgt._toolFaces`: key → the icon class of its face, in strip order), then a cell for
  each of the person's own tools (below), each cell named by its key (its tooltip and its overflow row, whatever its
  face would say). Each record's first
  member, the one "Edit code" opens, starts with a comment line naming the verbs the record uses, and the build's
  syntax gate compiles every stock member as a tool compiles it (`STOCK_RECIPE_UNCOMPILABLE`), so a stock recipe
  that does not compile fails the build, not a person's first stroke. "No tool" is the absence of tool members.
- **The person's tool for a key** is one object, a `DrawingTool` (`src/authoring`), kept on the person
  (`User.drawingTools`) and made by `DrawingTool.of key` from what the key means now: a stock key its stock members,
  which no edit changes, a key of the person's own tools that tool's members (below), made again whenever that
  meaning is another record than the one it was made from. Its own
  members ARE the tool, each a function kept with its source; every other member it has is its base's,
  `DrawingToolBase`, which services the instance edit protocol (the inspector's: `MemberRef`'s header), so the
  inspector edits a tool as it edits a widget's members — with no run rows: its members run with `@` the paint
  surface, so a tool answers no run verb. A tool and its palette button share one name (`"pencil tool"`,
  `DrawingToolBase.colloquialNameForKey`). A member whose text cannot be made (it does not compile, or it throws as
  it is evaluated: a field holding a lazy part's class, loaded where the part is not) stands on the tool as a
  STAND-IN, a function that does nothing and keeps the person's text as its source (`DrawingToolBase._standInFor`):
  the making tries every member, remembers the record first, and rethrows the first failure once (the asking
  gesture's catch says it in the Error log), so the tool's own door (its button's menu and its "Edit code" row) opens
  afterwards; the inspector shows the text, a Save of mended text makes the member, and the person's record keeps the
  text throughout. No surface gets a stand-in: its take-up fails the same text once and leaves the member off (§4.2).
- **No member takes a name the paint surface already answers**, owned or inherited
  (`DrawingToolBase.nameTheSurfaceAnswers`: `name of CanvasGlassTopWdgt.prototype`): every member is put on
  each surface that takes the tool up as an own member and deleted from it at the next change of tool, so under
  such a name it would stand over the surface's own (`hoverMoved` / `pressMoved` over the class entries that take
  the tool up; `width` over the surface's own `width()`) or overwrite a field of the surface's and then
  delete it (`bounds`, `parent`). The one rule is asked at TWO doors and no third: the gestures that make a member
  under a new name, which say it to the person (Add…, Duplicate…, Rename…: `DrawingToolBase._refusesAsAToolMemberName`),
  and the surface's take-up, the point of damage, which never puts such a member on a surface, whatever brought it
  into the tool (a loaded file's tools, vetted only as text: §4.4, the load; code run elsewhere). A record carrying
  one is inert on every surface; the inspector on the tool still lists the member, and its Remove removes it.
- **A stock tool is never edited: the person's own tools are VARIANTS of the stock ones**
  (`User.drawingToolVariants`, an ordered list of `{key, basedOn, number, members}`: `"spray 2"` is the spray's
  second, its `basedOn` the stock key its family starts at). The tool button's "Edit code" row, in a palette docked or
  floating (its `_memberToEdit`, `Widget.inspectMemberToEdit`; in user mode the first row of the menu a right-click or
  a finger's hold on the cell opens), opens the inspector on the person's tool for that key, its FIRST member chosen
  (`Widget.spawnInspector`'s `member:`), naming the holder a press on that cell arms (`holder:`, its window, else
  the person). The inspector's door tells the tool that holder as it opens (`DrawingToolBase.noteEditDoorOpenedFor`,
  kept as a `WeakRef`, since a tool holds no widget), and every other door tells it none — "Open in a new
  inspector", a step of an inspector browser (`InspectorBrowserWdgt.showChoice`) — so the last door opened on a
  tool is the one its next variant is armed by. A Save
  there compiles the member as typed and keeps it only if it can be written back as text (a function literal, or a
  value with a code form: `DrawingToolBase.injectProperty`); then the tool writes itself to the person
  (`DrawingToolBase.sourceChanged`), one of two ways. The person's own tool for its key is REWRITTEN in place
  (`User.rewriteDrawingToolVariant`). Any other — a stock tool, whatever the gesture (Save, Add…, Duplicate…,
  Rename…, Remove all end there), or a tool that is no longer the person's own for its key — becomes a NEW variant
  of its family (`User.addDrawingToolVariant`: its number one more than the highest its family has standing, 2 while
  it has none), and the same object is RE-KEYED as it, so the open inspector goes on editing it and reads its new
  name (`InspectorWdgt.noteSubjectsNameMayHaveChanged`, "spray 2 tool"); the person's next ask of the stock key makes
  a fresh stock tool, and the holder the door came from, while it stands, holds the variant. The record keeps exactly
  the members that can be read back as text, the same test the Save asks (`DrawingToolBase._sourceOfMember`): a
  member with no source to state, which only code run elsewhere can stitch onto a tool, is left out, stays on the
  tool for the session and reaches no drawing. Every surface using that key takes the edit up at its next use.
  Holders hold only a key, so a key means the same tool for every holder.
- **A variant's cell** wears its original's face with its number TYPED at the lower right, 1 px inside the plate, on
  a knockout of the colour behind it, read as it paints (`ToolVariantNumberWdgt`, the theme's `toolVariantNumber`
  role: Arial 11 px bold). Every paint tool cell's menu adds "Paint verbs", the code browser opened on
  `CanvasGlassTopWdgt` at its `paint verbs` category (`MenusHelper.openCodeBrowserAt`, through the browser's own walk);
  a variant's adds "Duplicate tool" (a new variant with a copy of its members, armed nowhere) and "Remove this tool"
  (`User.removeDrawingToolVariant`: every window holding it — `FrameWdgt.instances`, the bin's and the shelf's among
  them — and the person fall back to its original, and a tool held before that names it names the original). Both
  modes offer the same rows (`CodeInjectingSimpleRectangularButtonWdgt._addPaintToolMenuEntries`).
- **A keyed roster follows the person's tools.** A toolbar whose items stand for keys that change under it declares
  them (`_rosterKeys`, the keys it shows now; `_toolbarItemFor`, the item for a key; `_rosterKeyOf`, the key an item
  stands for): the paint toolbox's are the stock keys, then the person's variants of a stock family, in the order
  made. Only the person changes those keys, so the person's announcement, and nothing else, reconciles its cells to
  them before any look is read (`ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged`, `_reconcileRosterNoSettle`):
  equal keys change nothing; else a cell whose key went is destroyed, a cell whose key stays is KEPT, the very cell
  (a pinned copy of the overflow chevron's menu goes on acting on it), and a key that came gets a cell just after
  the cell of the key before it, locked as the build locks them. Staying keys in another order than their cells
  stand, which only a load can hold, are kept up to the first out of order and made again from there. A floating
  one is hugged again AS IT STANDS: at its depth, running the way it runs (`ToolPanelWdgt.runsVerticallyIn`: along
  its longer side, so one laid wider than tall stays wide) (`FrameWdgt._sizeToPayloadNaturalExtentNoSettle`), its
  window then kept inside the desktop as any window sized by code is (`_moveWithinNoSettle`); a docked one keeps its
  depth, and its overflow chevron offers what its strip no longer shows. The announcement arrives inside the dataflow
  drain's settle, and a toolbar made, restored or copied runs it once as it subscribes; a window's write and a dock or
  undock re-derive looks only, so they change no cell wherever they run, at event time too.

### 4.4 Docking and undocking a toolbar of drawing choices

One invariant: **moving a toolbar changes neither what it shows nor what the drawing it leaves or joins paints
with.** The frame tells its payload of its own arrival and departure, as guarded capability calls, so core stays
paint-agnostic; the logic lives on `ToolbarWdgt`, so a mixed bar transfers too.

- **Arrival** (`FrameWdgt._dockFrameNoSettle` ends with `payload.noteDockedOn? @`): for each piece the toolbar
  chooses that no other payload the host wears chooses, the host adopts the person's choice of it as it stands (an
  empty hand included). A piece the host already wears it keeps, and the arriving toolbar shows its choice. A
  toolbox dropped onto a side another toolbox holds joins it, so the host keeps its own tool.
- **Departure by re-homing** (`FrameWdgt._reactToChildRemoved` tells `noteUndockedFrom` to the payload of a band
  that was docked and is not destroyed): for each piece the toolbar chooses that the host is left not wearing, the
  person takes the host's choice of it and the host gives it up. Every other drawing that follows the person for
  that piece changes with it. A host holding no ink or no step hands over no choice of it: the person keeps theirs
  (the write's keep, above), and the toolbar shows it from then on.
- **Not a departure:** a re-side, a view-mode disengage, a collapse, a destroy, a content change (a toolbar a
  person docked stays where it is, and the window keeps its choices; a drawing that arrives reads them at its first use). Closing a window never writes
  the hand.
- **Both** end in `noteToolStatesChanged`, for every toolbar: one that docks or leaves changes whom it works for.
- **A new drawing** (`ImageWdgt._buildDockedToolbarsNoSettle`): a call that docks the drawing's TOOLBOX (missing as
  the call begins) leaves the window holding `'pencil'` if it holds no tool once the toolbox has arrived. The
  toolbox's arrival has already adopted the hand's tool, so this is the empty hand's fallback, and it is the
  drawing's own choice: it puts nothing in the person's hand (the person always holds an ink and a size step, so
  those need none). It runs at birth, at a payload reset that finds the toolbox gone, and from the "Toolbar" row
  while the toolbox is missing. A call docking the colour band alone leaves the tool as it is, an empty hand
  included: a person who put the tool down and brings the band back still holds none.
- **A load re-docks nothing** (the deserializer restores structure directly), so no transfer runs and the
  saved choices stand. The person's choices and table come back from the file's `users` section, each edit vetted as a string
  and not compiled ([`serialization-duplication-reference.md`](serialization-duplication-reference.md), the `world`
  envelope section).

## 5. Property tools: the door and the contract

### 5.1 The door

ONE query decides what every property tool is handed, in core (`WorldWdgt`):

- `editableEditorFocus(hostWindow)`: with no host, the focus wherever it is; with a host, the focus while
  `hostWindow.contents` is it or an ancestor of it, else the WINDOW'S OWN SUBJECT where the window names one
  (`subjectForToolsWithNoFocusInReach`: a Drawings Maker, `ImageWdgt`, names its drawing's canvas; `FrameWdgt`
  names none), else nothing. Whichever it is then meets the two refusals: undefined while it sits in view-mode
  content (its own `sitsInViewModeContent`), or is on no screen
  (`surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage`: filed to the bin, hidden, in a collapsed
  window; a widget the hand carries is on screen). So a tool docked on a Draw window acts on its drawing while the
  focus is in another window, and a focus in view mode elsewhere does not hide it.
- `editorStyleSubject(hostWindow)`: what that focus hands over, its `textStyleSubject` when it has one (a sheet
  hands over its selected cell's `SheetCellStyle`; a drawing, the text its glass holds pending, §4.2, and none
  while it holds none), else the focus itself.

The editor focus itself stands: a click in view mode still sets it, and putting the focus away (a close to the
bin, a hide, a collapse) does not clear it, so once it shows again the tools act on it again. Every reader of the
subject goes through this
door: the family's `_styleSubject` (which passes `ToolbarWdgt.hostWindowOf @`), `AlignButtonWdgt`'s second
subject, `ChangeFontButtonWdgt.currentFontName` (its `_styleSubject()?.fontName`), which its Fonts menu's rows read
to decide which is ticked, and what an undo acts on (`WorldWdgt.undoSubject`, §5.4).

### 5.2 The contract (`EditorContentPropertyChangerButtonWdgt`)

- **A verb, named once, as data** (`verb`): the one method or field a subject must offer for the tool to act on
  it (`BoldButtonWdgt`: `"toggleWeight"`; a font size: `"originallySetFontSize"`, the size it steps from).
- **A subject** (`_subjectOfferingMyVerb`): what the door hands over, when it offers the verb (`_offersMyVerb`).
  A tool with a second kind of subject resolves it there too (`AlignButtonWdgt`: a stack element's layout spec).
- **Whether it has something to act on** (`hasSomethingToActOn`): the same answer, asked without pressing.
- **One refusal** (`activated`): act on the subject, or do nothing when there is none. A tap on the cell and a
  toolbar overflow row (`OverflowChevronButtonWdgt.triggerToolFromMenu`) both arrive here. The refusal holds
  wherever the tool stands, in a cell or not: the font tool with nothing selected opens no menu.
- **The act** (`_actOn`): by default the verb called on the subject; an override does more (the size tools step a
  ladder, the font tool opens its Fonts menu instead). It is the family's private act hook, reached only by
  `activated`, so at event time and outside any pass: an act that sets a property of the subject calls the subject's
  own public setter, whose settle is the point (a text's settles the text, a `SheetCellStyle`'s its cell through its
  sheet), and an override that names such a call marks it `# settling-call-sanctioned:` (`check-layering` [A] [G];
  lint §5).
- **Whether it is the active tool** (`isActiveTool`), for a tool that toggles a state of the text (bold, italic,
  the mono font, an alignment): true while its subject has that state, so its cell MIRRORS the edited text.
- `TemplatesButtonWdgt` is the family's subject-less member: it keeps its own `activated` and always has
  something to act on.

### 5.3 Dimming

A tool with nothing to act on shows DIMMED. The CELL derives it: `GlassBoxBottomWdgt.holdsToolWithNothingToActOn`
(its tool answers `hasSomethingToActOn` false; a tool answering nothing never dims) drives both the cell's fill
and the tool's ink (`EditorContentPropertyChangerButtonWdgt._fillForMyState`), so the two cannot disagree. A tool in
no cell (the detached copy an overflow row photographs) wears the plain ink. The look itself (the glyph re-inked
`toolbarGlyphDimmed`, no hover, pressed or active fill) is in [`visual-design-system.md`](visual-design-system.md),
"The tool cell". Only property tools dim: creators, drawing tools and subject-less actions never do. An overflow
row of a dimmed tool is DISABLED exactly while its cell dims the tool: its row carries the enablement
`MenuRowReflectionSpec.enabledWhile cell, "holdsToolWithNothingToActOn", false`
(`OverflowChevronButtonWdgt.actOnClick`), so it greys and refuses its tap, leaving the menu open, and it re-reads
whenever the cell announces, as its tick does. The tool's own refusal stays behind it. The font tool's Fonts menu
follows its tool the same way: each row is enabled while the tool has something to act on
(`MenuRowReflectionSpec.enabledWhile tool, "hasSomethingToActOn", true`, announced by the toolbar the tool stands in,
`ToolbarWdgt.noteToolStatesChanged`, else by the world: `ChangeFontButtonWdgt._fontsMenuAnnouncer`, decided as the
menu is built), so a pinned copy greys while the tool's cell dims; a destroyed tool has nothing
to act on, so a copy left open past its window's end greys and refuses. The tool keeps nothing about its menu: a
press re-pops the open Fonts menu it opened, found among `world.openPopUps`, else builds one, so a COPIED tool (its
own Duplicate, a duplicated window) opens a menu of its own, and a window whose Fonts menu was opened saves. A text's own menu follows
the same rule as the tools in view mode: a menu built there leaves its editing rows out, and one built in edit mode
and left open (pinned) across a flip to view mode greys them and they refuse, its Fonts menu's rows and "Soft wrap"
included (`StringWdgt._editingRowEnablement`: enabled while the text does not sit in view-mode content, announced
by the world at every flip).

### 5.4 Undo and redo

The UNDO PROTOCOL is four messages, `undo`, `redo`, `canUndo` and `canRedo`, answered by whatever keeps a history:
the caret for the text it edits (`CaretWdgt`, over its text's typing history) and a drawing's canvas for its
picture (`StretchableCanvasWdgt`, over its `DrawingHistory`).

- **What an undo acts on** is ONE query in core, `WorldWdgt.undoSubject(hostWindow)`: the live caret, while the
  text it edits stands in the host's reach (or no host is given); else the door's answer (§5.1), where it answers
  `undo`; else nothing. So an Undo docked on a Draw window acts on its drawing while the focus is in another window
  (the window's own subject), and on the typing while a caret is live in its reach.
- **The cells**: `UndoButtonWdgt` and its subclass `RedoButtonWdgt` (`authoring/`), the first row of a Drawings
  Maker's toolbox, are property tools: their verb is `undo` or `redo`, and their subject is their window's
  `undoSubject`, handed over only while its `canUndo` or `canRedo` (the cell's `canReader`) answers true. So a cell
  dims while its subject has nothing to take back or bring again (§5.3), and its overflow row greys with it; a
  drawing in the middle of a stroke answers yes and still refuses until the stroke ends.
- **The announce**: a keeper of a history tells the world when what it answers to `canUndo` or `canRedo` FLIPS
  (`WorldWdgt.noteUndoAnswersChanged`, one `markNonValueChange`), never per step: a text through
  `StringWdgt._changingUndoHistory`, the one wrapper of its history's writes; a canvas through
  `_changingMyHistory`; the world itself where a caret is built or torn down (what an undo acts on changes there
  while the focus stands); a Drawings Maker where its own subject changes (its page leaving, alive or destroyed,
  and its payload rebuilt). Every toolbar re-reads (§7).
- **The keys** take one route, through the world, while no caret is live: `input-and-gestures.md`, "The keyboard
  family".
- **A drawing's history** (`DrawingHistory`, a plain class the canvas makes at its first step, `_history`, in both
  `@serializationTransients` and `@copyTransients`: a loaded or copied drawing has nothing to undo, and the
  original keeps its history) holds two lists of steps, linear (a new step drops the redo list) and capped, at each
  step recorded, at 32 MB of step pixels (`DrawingHistory.MAXIMUM_BYTES`), the oldest dropped first, the newest
  always kept. A step
  holds pixels, never a widget: a PAINT step is the rectangle of physical pixels its painters touched (the step's
  damage, rounded outward and clipped to the painting) cut from the copy `beginStep` took; a SIZE step is the
  whole painting, grid and extent the change found. A step is one press to release on the glass (§4.2), one
  stamp (`stampPictureOf`, the one stamp verb: a dropped widget, a committed pending stamp, a tool's `stamp`; a step
  of its own unless one is open, and none for a picture that lays no pixel) and one size change ("Canvas
  size…"); a step that touched no pixel records nothing, and neither does a cancelled one. An undo SWAPS the step
  with the drawing, so the step holds what it replaced and a redo takes that back (the world's key route sends
  the verb and the canvas refuses it when it has nothing); a size step goes through the
  one private core the change itself goes through (`_takeDrawingSizeNoSettle`), so neither records again. Pixels
  and size only: what a first paint sets (the grid, the page's ratio, `anythingPaintedYet`) is given back by a
  cancel, never by an undo, so a drawing whose every step is undone still reads as painted. Neither runs while a
  step is open: a stroke under way owns the painting until it closes.
- **A drawing is a whole focus** (`StretchableCanvasWdgt.focusesAsAWhole`): a press on it makes its canvas the
  editor focus, and it shows no selection ring, the drawing being all it edits.

## 6. Creators

`CreatorWdgt.activated` asks `ToolbarWdgt.hostWindowOf @`, then takes one of two paths:

- **Docked: `_placeIntoMyHost(host)`.** Into `host.contents` when it `acceptsSmartPlacedWidgets`, otherwise
  nowhere. Decided BEFORE `_createWidgetToBeHandled`: a refused copy tells the person why, so a widget that cannot
  be placed must never be made.
- **Floating: `_placeForThePerson()`.** Into the topmost window whose content `acceptsSmartPlacedWidgets`, else
  beside the tool on the desktop.

A content takes no placed widget while its editing is off (a window in view mode), nor when it stamps what is
dropped on it (`StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets` asks its canvas
`stampsDroppedWidgets`: a drawing). So a click ends in the same KIND of result a drop there would, and a floating
creator's search passes over such a window to the next one down. A DRAG out of a creator carries what a click
would place, made by the same method (`CreatorWdgt.grabbedWidgetSwitcheroo` answers `_createWidgetToBeHandled`),
and the drop names its own target, docked or not. The drag takes hold of the creator itself, never of the cell it
stands in (`grabsToParentWhenDragged` answers false); the hand centres what it is handed under the pointer, and
carries nothing when nothing is made (a refused copy, the person told why). The lid of a drag-out cell
(`GlassBoxTopWdgt`) is a creator and inherits all of this: what it makes is its cell's one copy (§1). `ToolbarCreatorButtonWdgt` overrides `activated`: it opens a window beside itself (a toolbar, or the snippets
window) and is untouched by docking.

## 7. The refresh

What a tool SHOWS (active, dimmed) is read when its cell is painted; the refresh only tells cells to repaint.

- **Two edges per toolbar**, made by `ToolbarWdgt._subscribeToWhatMyToolsShow` at build, after deserialization
  and after a copy (each guarded by `world.dataflow.hasEdge`, then one refresh):
  - `world → toolbar`: the editor focus moved (`WorldWdgt._setEditorFocusNoSettle`), its style moved
    (`noteStyleChanged`), an edit mode flipped (`noteEditModeChanged`: EVERY flip, whatever the focus, because a
    text's editing rows in a menu left open read a mode too, §5.3), what an undo would do flipped
    (`noteUndoAnswersChanged`, §5.4), or where the focus stands moved. That last one has no writer to tell it: a close to the bin, a hide, a collapse, a drag out of a window's
    reach are generic writes that know nothing of the focus. So the world DERIVES it once per cycle, just before
    the dataflow station (`WorldWdgt._keepEditingOnScreenNoSettle`): the focus with every widget above it, and
    whether the door hands it over, compared with its last look. A change is announced like a new focus, so a
    tool's look follows the door whatever moved it. The same station ends an edit whose text is on no screen, so
    no caret is left behind and keys edit nothing the person cannot see;
  - `world.user → toolbar`: the person's drawing choices or own tools moved (`User.holdDrawingChoice`,
    `addDrawingToolVariant`, `rewriteDrawingToolVariant`, `removeDrawingToolVariant`, `replaceDrawingToolVariants`).

  Both are `firesOnAnyChange`: the world's with the action `noteToolStatesChanged`, the person's with
  `notePersonsDrawingChoicesOrToolsChanged` (a keyed roster's reconcile, then the same refresh). Neither announcement is a value, and
  nothing reads what is delivered. Every toolbar holds both, creator-only ones included. There is no list of
  toolbars anywhere: the dataflow engine's edge index is the set, and a destroyed toolbar leaves it.
- **Told directly:** a window whose own drawing choice changes (`FrameWdgt.holdDrawingChoice`), and a toolbar that docks or
  leaves (`noteDockedOn` / `noteUndockedFrom`).
- **`ToolbarWdgt.noteToolStatesChanged`**, looks only (it adds, removes and moves no cell), tells every cell `noteItemStateChanged` (hidden ones too, so a cell the
  strip shows later is already right), then announces the toolbar itself (`markNonValueChange @`), which the rows
  of its font tool's Fonts menu re-read (they name the toolbar as their announcer): their ticks on the tool's
  `currentFontName`, and their enablement on its `hasSomethingToActOn`.
- **`GlassBoxBottomWdgt.noteItemStateChanged`** repaints the cell, its tool's glyph with it, and announces the cell,
  so a pinned overflow row for that tool re-reads its tick (`holdsActiveTool`).
- **Pointer state** is separate: the hand tells a tool `notePointerStateChanged`, and every tool family passes it to
  its cell (`@parent?.noteItemStateChanged?()`). Tools `lightsAToolCell`, so the cell shows their hover and press.

The drain runs in the cycle's dataflow station, before layout and paint, so what a cell shows is a function of the
event stream, with no timer.

## 8. Writing a tool

- **A property tool.** Subclass `EditorContentPropertyChangerButtonWdgt`. Name the `verb`; give
  `createAppearance` no colour of its own (the ink comes from `_fillForMyState`); set `toolTipMessage`. Override
  `_actOn` only when the act is more than calling the verb (marking any subject setter call it names), and answer
  `isActiveTool` only when the tool toggles a state. Never read `world.editorFocusWdgt` directly: a reader that bypasses the door acts across windows and in
  view mode. The subject's setters must announce while it is the focus (`noteStyleChanged`), or no toolbar refreshes.
- **A paint tool.** Add its recipe to `DrawingTool.stockRecipes` under a new key: the hooks it uses (§4.2), speaking
  the glass's paint verbs, its first member's text opening with the comment line naming those verbs, `sizes` if it
  reads `penSize`, no member under a name the surface answers (§4.3); the build compiles it. Then add its key and
  its face's icon class to the toolbox's roster (`PaintToolbarWdgt._toolFaces`, in strip order): the toolbox makes
  its cell, named by its key, its face built in `toolbarGlyph`. Nothing else: holders, take-up,
  transfers and the refresh are keyed generically.
- **A creator.** Subclass `CreatorButtonWdgt` (or `CreatorWdgt`) and answer `_createWidgetToBeHandled`. Placement
  is the base's; never search for a target yourself.
- **A Template.** Any widget with no drag product of its own: list it in `_toolbarItems`, and its cell puts a lid
  over it and hands out copies of it (§1). One that should come out at a size of its own declares
  `toolExtent: new Point w, h` at class level, beside its `toolName` (`SpeechBubbleWdgt` states the rule); its
  thumbnail is the mark box's whatever that size is.
- **Its face, in a cell.** A tool that is its own target (`actionableAsThumbnail: true`) and whose face is a
  PICTURE filling its box declares `drawsFaceInToolMarkBox: true` and a `glyphSize` field its appearance reads (the
  creator and paint-tool bases declare both); one whose face is a GLYPH drawn for the whole cell, with its own white
  space, declares false (the property-tool base does, and its picture-faced tools say true). A tool under a lid
  declares nothing: the cell sizes it to the mark box.
- **A subject-less action.** Its own `activated`; answer no `hasSomethingToActOn` (or `true`, as Templates does).
- **A toolbar.** Subclass `ToolbarWdgt`: `_toolbarItems` (the items, made afresh), `dockSide` when not `'left'`, and
  `depthInCells` when its strip should be more than one cell deep.
  A Maker docks it by listing its class in `_toolbarClasses`. A toolbar may mix kinds freely.

## 9. What guards it

SystemTests:

- view-mode refusal and click placement: `SystemTest_macroViewModeTextRefusesFloatingBold`,
  `SystemTest_macroDrawingTakesNoClickPlacedWidget`;
- a sheet's view mode, its own (`SystemTest_macroSheetsMakerViewMode`) and that of a document a grid stands
  bare in (`SystemTest_macroViewModeSheetRefusesEditing`);
- the dock offer in view mode and the preview of a dock: `SystemTest_macroViewModeWindowOffersNoDockSlot`,
  `SystemTest_macroDockPreviewIsTheBandItMakes`;
- a side's list of bands (a dock and a re-side join it, a lifted band lets the others close up, a copy holds its
  own): `SystemTest_macroSecondBandJoinsItsSide`;
- a content change retiring only the band its content brought, and a band docked into a standing window filling its
  grant: `SystemTest_macroContentChangeKeepsThePersonsBands`;
- view mode putting away only the tool bands, a docked document standing where it stood, and a viewing host keeping its
  bands (a strip drag moves the host; no "Dock" or "Float" row): `SystemTest_macroViewModeHidesOnlyToolBands`;
- a toolbar docking at the depth it floats at, in cells, and the paint toolbox two cells deep:
  `SystemTest_macroToolbarDocksAtTheDepthItFloatsAt`;
- a band's strip offering its collapse piece only where collapsing gives room back, and a bare strip's field of dots:
  `SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom`;
- holders, take-up, transfers, the one table: `SystemTest_macroTwoDrawingsKeepTheirOwnTools`,
  `SystemTest_macroPaletteDockUndockKeepsTheTool`, `SystemTest_macroDrawingToolReachesEveryDrawingOfItsHolder`;
- the tool-code save and its refusal of a member under a name the surface answers: `SystemTest_macroToolCodeSaveRefusesCodeThatDoesNotCompile`;
- the paint verbs (§4.2), each reached by a recipe of its own: `SystemTest_macroPaintVocabularyReachesEveryVerb`;
  and the stock tools that compose them: the spray's dots set by the stroke's number
  (`SystemTest_macroSprayPaintsTheSameDotsForTheSameStroke`), the fill held by a one-pixel line
  (`SystemTest_macroFillStopsAtAOnePixelLine`), the picker taking the ink and giving the tool back
  (`SystemTest_macroPickerTakesTheInkAndGivesTheToolBack`), the line's preview and its paint
  (`SystemTest_macroLinePreviewsThenPaints`) and the shapes inside their drag
  (`SystemTest_macroRectanglePaintsInsideItsDrag`, `SystemTest_macroEllipsePaintsTheInscribedRing`,
  `SystemTest_macroFilledShapesPaintTheirWholeBox`);
- one way out of a cell, at one size, and a refused copy carried nowhere:
  `SystemTest_macroToolCellHandsOutOneSizeHoweverTaken`, `SystemTest_macroTemplateDraggedOutOfToolbarInflates`,
  `SystemTest_macroRefusedToolCopyIsNotCarried`;
- reach of docked tools and the mixed bar's refresh: `SystemTest_macroDockedTextBarActsOnlyInItsWindow`,
  `SystemTest_macroDockedCreatorPlacesOnlyIntoItsHost`, `SystemTest_macroMixedToolbarKeepsEveryLookCurrent`;
- dimming: `SystemTest_macroDimmedToolsWakeWithTheirSubject`, `SystemTest_macroDimmedToolCellStaysDarkUnderThePointer`,
  `SystemTest_macroPinnedToolbarFontsMenuGreysWithItsTool`;
- undo and redo (§5.4): the cells and the history (`SystemTest_macroUndoRemovesTheLastStrokeAndRedoBringsItBack`,
  `SystemTest_macroUndoCellIsDimmedWithNothingToUndo`, `SystemTest_macroANewStrokeDropsTheRedo`), the keys
  (`SystemTest_macroUndoKeysActOnTheFocusedDrawing`, `SystemTest_macroUndoKeysStayTheCaretsWhileATextIsEdited`), the
  subject (`SystemTest_macroDockedUndoActsOnItsWindowsDrawing`, `SystemTest_macroFloatingUndoUndoesTypingInAText`),
  what a step is (`SystemTest_macroUndoOfAStampedWidget`, `SystemTest_macroUndoOfACanvasSizeChange`,
  `SystemTest_macroACancelledStrokeIsNoUndoStep`) and a history left out of saves and copies
  (`SystemTest_macroAReloadedDrawingHasNothingToUndo`);
- a copied font tool's own Fonts menu, and a window whose Fonts menu was opened saving:
  `SystemTest_macroCopiedFontToolOpensItsOwnFontsMenu`.

Macro authors: `src/macros/MACRO-PATTERNS.md` teaches that a tool acts on the focus only within the window its
toolbar works for, and how to assert a dimmed tool.
