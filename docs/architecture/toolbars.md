# Toolbars — who a tool works for

How a toolbar is built, where it can stand, and what each of its tools acts on. Present tense, verified
against `src/` on 2026-12-04. The rulings this describes, the alternatives they rejected and the measurements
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
  and a tap on its cell reaches it. Any other item is there to be looked at, and the cell puts a **lid**
  over it, which takes the press: a product with no glyph of its own (a piece of art) is pictured in its
  cell by the product itself, under its own creator (`CreatorButtonWdgt.pictureForMyCell`, §6), which makes
  the product afresh; a widget a person puts into a toolbar goes under a `GlassBoxTopWdgt`, which hands out
  a copy of it and whose hover words say which widget it is (below).
- **One way out of a cell, at one size.** A lidded cell hands out ONE thing however it is taken, since every
  lid is a creator (§6): a click on it places what it makes and a drag out of it carries the same thing. A
  product's creator makes its row's product at the row's size. A `GlassBoxTopWdgt` makes
  `GlassBoxBottomWdgt.copyOfToolToHandOut`, a fresh copy of its cell's tool (no Template), as large and laid
  out as the tool.
- **A widget of a person's own is shown small, never made small.** It stands in its cell inside a transform frame
  (`GlassBoxBottomWdgt.miniature`, a `TrackingTransformFrameWdgt` claiming no space), at its own size and in its own
  layout, turned if it came in turned, and the cell fits only the frame to its mark box
  (`TransformFrameWdgt._showSmallInNoSettle`): the whole widget at the scale that fits, never enlarged; a wide one
  never lower than half the box, starting at the box's left edge and cut at the cell's, since a line of text fitted
  by its length is a hair. So its cell shows WHICH window or list it is, and nothing has to be kept or put back for
  what comes out to be what went in: a widget laid out at 32 px and then set back shows other pixels (a list keeps
  the small size's scroll thumbs). ⛔ Never size a person's widget to a cell.
- **It is named.** The lid's hover words are the word the widget states as a tool (`toolName`), else its own
  tooltip, else the name a row gives it with the detail that tells it from another of its kind
  (`Widget.distinguishedRowName`: `Text "my own words"`), read through the frame of a turned widget. The overflow
  menu's row says the same words beside the same picture (§3).
- **A cell's two roles.** What a tap on a cell reaches (its lid, or the tool itself) is the TARGET and fills the
  44 cell; the tool's PICTURE stands in the 32 **mark box** centred in it (`GlassBoxBottomWdgt._reLayoutSelf`). A
  product's picture under its creator is sized to the mark box; a widget of a person's own is shown small in it. A
  tool that is its own target keeps the whole cell and draws its face at the mark box's side when its face is a
  picture filling its box (`drawsFaceInToolMarkBox`, written by the cell as `glyphSize`); a face drawn as a glyph
  for the whole cell keeps its size. The look and the faces:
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
  band. The two-cell paint toolbox and colour band, and a docked document, keep their piece.
- **A toolbar's depth is counted in cells.** A toolbar has a depth of its own (`ToolbarWdgt.depthInCells`: the
  theme's `toolRows`, 1, unless its class states one; `PaintToolbarWdgt` and `PaintColorsToolbarWdgt` state 2, a
  two-column toolbox and a two-row colour band): the depth it
  is born at floating (its window hugs that many columns) and the depth a Maker's own toolbar docks at. A floating
  toolbar whose keyed roster grows or shrinks (§4.3) is hugged again at the depth it stands at. A toolbar that
  arrives from somewhere (a window on the desktop, a frame on the hand) docks at the depth it STANDS at: the band's
  spec records how many whole cells its shorter side holds (`EdgeDockLayoutSpec.depthInCells`, written by
  `EdgeDocks._specFor`; `ToolbarWdgt.depthInCellsAsIStand`), a count, so the pixels follow the theme at every
  measure; a frame fresh from its constructor has no shape of its own and docks at the toolbar's own depth. A person
  who shapes a floating toolbar into a two-cell column by its grip keeps that depth docked, and lifted out again has
  the window they shaped (§2, "A band leaves as the window it was"). The
  toolbar hands its depth to its grid (`ToolbarWdgt.dockThickness`, the floating hug): the grid reads none.
- **A subclass is an item list.** `_toolbarItems` returns the items, each made afresh as it is asked (a `new X`
  inside a method makes no load-order edge and needs none), and `dockSide` names the edge slot it takes by default (`'left'`; the text
  bar, and the sheet bar with it, say `'top'`; the colour band says `'bottom'`). Everything else (docking, the refresh, the transfers of a paint tool) is the
  base's. `PaintToolbarWdgt` lists Undo and Redo, then the pointer (the choice of no tool, in no roster), then a cell per key of its ROSTER: its table's stock tool classes,
  then each tool class made here (§4.3).
- **Born locked.** `_buildAndConnectChildrenNoSettle` adds the items and disables drags, drops and editing
  on the strip: its items are tools to use or to drag out, never editable content.
- **Two homes, one object.** A toolbar is always a `FrameWdgt`'s payload. FLOATING, that frame is a desktop
  window (a tool window's creator makes one, `ToolbarWdgt.inAWindowOfMyOwn`; the Super toolbar's app
  another, `world.openFrameHuggingPayload`; the colour band has no creator: it floats only when lifted off its window,
  and a Drawings Maker missing it docks it again from its "Toolbar" row). DOCKED, it is a
  band in a host's edge slot: a window's, or the desktop's at a screen edge (§2.1). A Maker declares its toolbars with `_toolbarClasses` (a list of toolbar
  classes), and `FrameWdgt._buildDockedToolbarsNoSettle` frames each and docks it at its `dockSide`
  (an add naming the side, `host.add frame, dockSide: side`: `EdgeDocks.dockNoSettle`). The same object moves
  between the homes: a band's grip dragged onto the desktop makes it a window, and a toolbar window dropped on a
  window's edge or a screen edge, after the drag-embed dwell, makes it a band.
- **Hidden tools.** Tools the strip cannot show are reached through its overflow chevron
  (`OverflowChevronButtonWdgt`). Each row clicks the widget a tap on that cell reaches
  (`GlassBoxBottomWdgt.thumbnailClickReceiver`, `triggerToolFromMenu`), so a row and a tap obey one dispatch
  contract, and each row is named as a pointer resting on its cell is told: by the hover words of the cell's lid
  where it wears one (a piece of art's product name), else by its tool's own word. A docked bar's chevron stays usable under a person's grip: a drag of a window's resize grip stops at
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

The toolbars: `TextToolbarWdgt`, `SheetToolbarWdgt` (the text bar plus the sheet's tools), `PaintToolbarWdgt` (the
paint toolbox), `PaintColorsToolbarWdgt` (the colour band), `SlidesToolbarWdgt`, `DashboardsToolbarWdgt`,
`PatchProgrammingToolbarWdgt`, `PlotsToolbarWdgt`, `WindowsToolbarWdgt` and `SuperToolbarWdgt` (which opens the
others but the colour band, which comes with its window).

## 2. Docked means one thing

- **Docked = a band in a host's EDGE SLOT** (`FrameWdgt.dockHost`: my parent, when my layout spec is an
  edge dock; else undefined). The host is a window, or the desktop (§2.1). A toolbar standing inside a window as
  its CONTENT is not docked and works for the person, exactly like a floating one.
- **A host's docks are an object it answers** (`edgeDocks()`, an `EdgeDocks`: a view of the host built at each
  asking, which keeps nothing). That one answer is what makes a widget a dock host; `FrameWdgt` and `WorldWdgt`
  give it. The object holds what docking IS, once for every host: which frames stand at a side, what they take of
  the host's body, where each stands, the offer made to a frame held over an edge, the band a dock would make,
  and the dock itself. A host says only what is its own, each an optional answer with a plain box's for default
  (`EdgeDocks`'s header lists them): the box its bands stand in and its margin (`edgeDockBodyBox`,
  `edgeDockBodyMargin`), the box whose edges it offers (`edgeDockOfferBox`), whether it offers them and holds
  bands now (`offersEdgeDocksNow`, `holdsEdgeBandsNow`), whether its mode engages every dock
  (`engagesEveryEdgeDock`), and how tall its content stands with one more slot (`contentHeightWithEdgeSlot`). A
  window answers every one; the desktop none. And a host is told, each a capability too: `noteBandDocked`,
  `noteBandLeft`.
- **There is one dock** (`EdgeDocks.dockNoSettle`). From outside it is an add naming the side
  (`host.add frame, dockSide: side`): the hand's release docks so, and so does a test. A window building its
  content's own toolbars, a settle already running, calls it itself (`FrameWdgt._buildDockedToolbarsNoSettle`).
- **A side's bands are the host's children carrying an edge spec of that side, by rank** (`EdgeDocks.framesAt`,
  outermost first; `EdgeDockLayoutSpec.rank`). No list is kept beside the children: a copy, a save and a load
  carry the docks because they carry the children and their specs. A frame docked on a side takes the rank past
  every band there, so it joins nearest the content, and nothing is destroyed to make room: a side's bands
  measure together as one band would and stand side by side, as far apart as bands of different sides stand where
  they meet (`EdgeDocks.placements`, the one home of each band's place). A band that leaves its side (lifted out,
  floated, re-sided, destroyed) drops its spec, or its spec's side, and the others close up; one re-sided by its
  "Dock ▸ side" row joins the new side nearest the content, wherever it stands among the host's children. The
  corners are fixed: top and bottom bands span the body, left and right columns stand between them. A collapsed
  window is its title bar, with no body to hold a band: none counts and none is drawn until it opens
  (`holdsEdgeBandsNow`).
- **A band leaves as the window it was.** A frame that arrives from somewhere (a window on the desktop, a frame
  on the hand) has its extent recorded on its spec (`EdgeDockLayoutSpec.extentAtArrival`, written by
  `EdgeDocks._specFor`; arriving collapsed, the extent it keeps to open at), and takes it back as it leaves the
  slot, by its strip or by its "Float" row (`FrameWdgt._beforeBeingGrabbed`, `floatOutOfDock`): however long the
  edge it stood along, a window a person docked comes out the size it went in. A re-side keeps the record and a
  save carries it. A band its host builds in place has none, and leaves wrapped round its payload as the band
  shaped it. A band lifted out while collapsed leaves as the bar it is.
- **Every edge-slot dock ties**, whatever the host holds: no content, or content that is itself a toolbar. A band
  never asks its host's content whom it works for.
- **A window docks only the toolbars its own KIND declares.** A Maker answers `_toolbarClasses` (a Drawings Maker
  two: the toolbox and the colour band, each at its own side), and `FrameWdgt._buildDockedToolbarsNoSettle` docks
  each, recording its band as one its content BROUGHT on the band's spec (`EdgeDockLayoutSpec.broughtByContent`). Of
  the Makers only a Drawings Maker declares the toolbox and the colour band: a slide's, a dashboard's and a patch's
  page take marks too, and a person paints there from a toolbox they open, floating or docked on the window by hand
  (the owner's ruling: `docs/plans/unification-survey-plan.md` §8). A
  plain window declares none, whatever it holds: a Maker dropped into an empty window wears its own toolbars, and the
  outer window docks nothing for it. So a content change retires no
  band: a widget dropped into an empty window, or a content leaving by any path (`FrameWdgt._reactToChildRemoved`),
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
  the one home of the rule, read when the mode flips, `EdgeDocks.engageNoSettle`, and by a fresh dock's spec). A
  disengaged band is still docked: hidden, taking no room, and still listed among the host's payloads
  (`EdgeDocks.payloads`). While the host views, the gestures that compose it refuse: a drag on a band's strip
  moves the host (`FrameWdgt.wantsDetachOfChild` asks `EdgeDocks.letsLeave`, which answers only while the host's
  mode engages every dock), a band's
  "Dock" and "Float" rows are not offered and their verbs refuse, and no band is offered a slot (below); the dev menu's
  generic rows ("Pick up", "Attach", "Close") act on a band as on any widget. A Maker's view mode reaches the content of a document docked
  on it (its text refuses typing: the Maker holds the mode, `providesAmenitiesForEditing`); a plain window whose mode
  lives in its content does not reach a band, which is no content of it.
- **A window in view mode offers no slot.** `EdgeDocks.sideOfferedAt`, the dock offer the hand asks, answers
  nothing while its host says it offers none (`FrameWdgt.offersEdgeDocksNow`): while the window's mode disengages
  its tool docks (`engagesEveryEdgeDock`: it holds an edit mode and is viewing) or while it stands in view-mode
  content: the gestures that compose a viewing window refuse, and a tool
  band would land hidden. A frame dragged over it meets the reluctant cue of any view-mode content and lands on the
  desktop. A toolbar is born locked, so its own frame offers no slot either, docked or floating: a frame released over
  a docked band is offered the HOST's slot.
- **The preview of a dock is the band it would make.** While a frame hovers over an offer the hand washes
  `EdgeDocks.boxIfDocked(frame, side)`: where the band would stand and how big, derived from the terms
  the dock itself would produce (the spec, the frame's thickness under it, the host's arrange), with nothing
  docked. A wash, never a ring: the band is a place nothing stands in yet, and a ring marks a thing
  (`Highlight.landingAreaStyle`). The host's window paints it, in the host's plane (a turned host's wash
  turns with it) and only inside itself; the desktop paints its own, under whatever stands there.
  `EdgeDocks.offerBoxAt(side)` is the strip the offer is made from, a place to aim at.
- **A frame docks from any figure into any plane.** A frame released on an offer takes its host's turn
  (`Widget._shedFigureForDockNoSettle`): the turn and scale it carried are shed, since a band lies along its
  host's edge and turns only with its host. Every other drop keeps the figure it carries.
- **The seam.** `ToolbarWdgt.hostWindow` asks the toolbar's frame for its `dockHost` at every asking; nothing
  stores it. `ToolbarWdgt.hostWindowOf(aWidget)` (a static) is the one home every tool asks: it asks the one climb,
  `ToolbarWdgt.toolbarOf(aWidget)`, from the tool, nearest first, to the first ancestor answering `hostWindow`. The climb tests a capability
  (`hostWindow?`), never a class, so a tool stands in any toolbar. A tool standing in no toolbar works for the person.
- **Reach.** "In reach of host H" means inside H's CONTENT subtree (`H.contents` is the widget or an ancestor
  of it). A band is not its host's content.

### 2.1 The desktop is a dock host

The screen's edges take docks as a window's edges do, through the same object (`WorldWdgt.edgeDocks`). The desktop
answers none of a host's optional questions: its bands stand in its whole box with no margin of its own, it always
offers and always holds, and no mode of its puts a band away.

- **Any window docks there**, by the gesture a window's edge takes: carried by its strip, held past the dwell over
  the strip `dockBandDepth` deep along a screen edge, released. The hand's climb for an offer goes up from what
  lies under the pointer and asks the desktop LAST (`ActivePointerWdgt._dockBandUnderPointerFor`): a window's own
  edge wins over the screen's where the two meet, and elsewhere along a screen edge the desktop's offer holds
  whatever lies there.
- **The desktop makes room.** What it lays out stands in its WORK AREA (`WorldWdgt.workArea`: its box less what
  its bands take at each side; `PanelWdgt.workArea`, a surface's whole box, is every other surface's answer).
  Each reader of that room asks for it by name: a window's place kept as fractions
  (`StretchLayoutSpec._holderBoxOf`, `Widget._moveInDesktopToFractionalPosition`), the keep-within clamp
  (`Widget._clampedPositionWithin`), a corner-anchored piece (the clock, the bin: the corner branch of
  `Widget._reLayout`), the icon grid's origin (`IconGridPanelWdgt._iconSlotTopLeft`) and the record an undo of a
  move restores (`PanelWdgt._edgesIKeepOf`, `_boxMyRecordGrants`). When the room changes (a band docks, leaves,
  collapses or changes side) the desktop is laid out as at a browser resize (`WorldWdgt._reLayoutDesktop`):
  windows keep their fractions of the room, corner pieces their corners, and the icons move by the shift of the
  room's corner. The desktop remembers the room it last laid out by (`_workAreaLaidOut`), so an arrange that
  finds the room unchanged only places the bands (`_reLayoutEdgeBands`), and a load records the room of the
  desktop it restores, which is then not moved over a second time.
- **A band at a screen edge is a band**: the card look, no close piece, no resize handle, its strip down its side
  or across its top. It is no window of the desktop's (`FrameWdgt.isTopLevelWindow`), so it is never the window
  in front. It stands as far from the screen's edge as a band stands inside a window's body
  (`dockedBandInset`). A band and a window stack as two windows do, and a window can be dragged over a band.
- **A toolbar there works for the person**, as a floating one does (`ToolbarWdgt.hostWindow` answers a window
  only), and the desktop is told nothing of its arrival or its leaving: no tool is handed over.
- **A dock and a lift are no steps of the desktop's undo** (`PanelWdgt.standingOf` and `noteGestureEnded` pass a
  band over): a band is not a widget standing in the room. A move made beside a band is undone to where the
  widget stood.
- **The words of the gesture show at every edge.** The charging ring and the armed label stand below what the
  hand carries, or above it where below would fall past the screen's bottom, and inside the screen
  (`WorldWdgt.dragAffordancePlaceBy`, from the carried box the hand declares): a window held at a screen edge
  hangs past it, and its label still shows whole.

## 3. Who a tool works for, per kind

The kind belongs to the TOOL, never to the toolbar.

| Kind | Classes | Docked on host H | Floating (or in no toolbar) | Dimmed |
|---|---|---|---|---|
| **Mode** (a drawing choice) | the choice cells, `HolderChoiceButtonWdgt` (§4.1): the paint tool cell, the ink, the size step, More colors | sets its choice of its piece on H, drawings inside or not; a swatch, and More colors' answer, also colour the text in H's reach (§5.5) | sets the person's choice of its piece; a swatch, and More colors' answer, also colour the text in focus (§5.5) | a size step's dot, while the tool in hand takes no size (§4.1); the rest never |
| **Property** | a command's cell, `CommandButtonWdgt` (§5.2; Undo and Redo among them) | acts on the editor focus while it is in H's reach, else on H's own subject where H names one (§5.1) | acts on the editor focus wherever it is | while nothing offers what its command needs (Undo and Redo: while their subject's `canUndo` or `canRedo` answers false, §5.4) |
| **Creator** | `CreatorWdgt`: `CreatorButtonWdgt`, the lid `GlassBoxTopWdgt` | places into H's content when it takes a placed widget, else makes nothing | places into the topmost window that takes it, else beside the tool on the desktop | never |
| **Subject-less** | a `CreatorButtonWdgt` whose product is a tool window (its row says `opensOnTheDesktop`), the cell of a command that `launches` (the snippets window) | unaffected | unaffected | never |

**Why modes and properties differ.** A property tool is applied when the TOOL is pressed, so "the last thing
the person touched" is a usable subject. A mode tool is applied when the CONTENT is pressed, so its answer must
be known before the content is touched, and cannot depend on a focus that moves only when it is. Two property
bars cannot disagree either: both mirror one paragraph, while a mode is a standing choice two bars could hold
differently. Hence, for modes only, **the nearer holder wins**, piece by piece: the person's choice of a piece drives
only the surfaces that stand in no window wearing a cell for that piece, and, for the ink and the step, those whose
window holds none (`MarkWdgt._holderOf`, `_choiceToPaintWith`, §4.2). A floating text bar still acts on a paragraph of a Docs Maker that
wears its own bar.

**Content in view mode refuses restyling**, whatever toolbar asks: it hands a property tool nothing
(`WorldWdgt.editableEditorFocus`, §5.1), and a drawing in view mode carries no tool (§4.2). A creator's click
into a window in view mode places nothing there (its content does not take placed widgets). It takes no drop
either: ONE funnel, `Widget.wantsDropOfChild`, answers "my drops are on and I sit in no view-mode content", and every
receiver's own answer goes through it (a viewport, a sheet's cell), so the hand's two drop climbs and a viewport's
edge auto-scroll all ask it. No drag takes anything out of it, by the mirror funnel: `Widget.grabsToParentWhenDragged` asks the holder
a widget would LEAVE the drop funnel's question (`@parent.sitsInViewModeContent()`), so a drag that would lift a widget
out of view-mode content, at any depth, climbs instead, as from an item the flip locked (the flip locks only the
content's own items), up to the window the content stands in, which takes no drag through its content
(`FrameWdgt.takesNoDragThrough`): the drag lifts nothing, and is the content's own (a pane pans by it, a declared
selectable text selects by it); drags that lift nothing out (a slider's thumb, a handle, a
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
- A mode held FIXED is always edit mode (`alwaysInEditMode`, declared by `FolderWindowWdgt`, `BinWdgt` and
  `BinOpenerWdgt`, and written at construction by a folder's shortcut, a `ShortcutWdgt` whose referent files what is
  dropped on it: taking widgets and giving them up is their job). Such a widget answers false itself, and a window holding one, itself or in its content, answers edit mode for its content as a window
  with its own toggle does; its chrome (a title, a link's caption) follows the content around it. So a folder window
  nested in a view-mode document, its panel, and a folder or bin link standing in one answer edit mode and keep
  taking drops. A folder
  window offers no pencil (`offersEditToggle`), and a declared widget asked to disable its editing stays on
  (`Widget._disableDragsDropsAndEditingNoSettle`, `FrameWdgt`'s).
- Any other mode holder in view mode makes everything in it view-only, whatever a holder nearer the widget says.
  So a bare drawing in a view-mode document refuses paint, although its own canvas, a holder by class, keeps its
  flag on: it takes no marks (`takesMarks`), so no tool reaches it, and it stamps no drop.
- A sheet holds an edit mode of its own (`SimpleSpreadsheetWdgt.providesAmenitiesForEditing`), which its
  window's pencil switches, as every Maker's document does (`MakerDocumentWdgt` declares the toggle once for
  them all). In view mode, its own or that of a document it stands in, it takes no entry. Every act on a
  cell asks: an edit start, a commit, a clear (`_takesEntry`: its own mode, and the content around it), a drop
  into a cell, a drag out of one (the walk, which a viewing sheet answers for its cells). Its own flip commits
  an open edit first; an edit open across a flip of the document around it ends without writing at its next
  key there, and back in edit mode a key resumes it. The arrows still move its selection, the wheel and the
  zoom still act, and a widget living in a cell (a slider) still works: view mode is a use mode. Its own view
  mode is also a look (its headers put away, fainter gridlines, a plain formula field:
  [`visual-design-system.md`](visual-design-system.md), "Spreadsheet grid"), which follows its own mode
  alone.
- A text in view-mode content takes no typing, at any depth, unless its app declared it an INPUT (owner ruling
  2026-11-19). Every edit start asks the text's ONE funnel, `StringWdgt.isTextEntryField` (editable, and in no
  view-mode content unless `takesTypingInViewMode`): a click, a press, a double or triple click, a click on the
  empty part of a pane holding the text alone, a press on a desktop link's plate, Tab. The flip to view mode
  writes nothing on a text; it ends an edit open inside what it flipped whose text the funnel now refuses. So the °C↔°F converter's
  two number fields (declared) keep taking typing, while its formula boxes, Info docs' and the Sample Slide's link
  captions and URLs refuse it, and a press on a link's plate in view-mode content opens the link. View mode is a
  USE mode: no world-level or caret-level funnel refuses typing; the text's own funnel does.

## 4. Mode tools: the holders and the stroke the hand lays

### 4.1 The holders

What a person paints with is a DRAWING CHOICE in three PIECES: the tool (a tool class's NAME: a stock tool's,
`"PencilMarkWdgt"`, or one made here, `"Spray2MarkWdgt"`, or undefined for an empty hand), the ink (a `Color`) and the pen's size step (a number from 1 to
`User.DRAWING_SIZE_STEPS`, which a tool's `sizes` reads). Each piece is held by one of two HOLDERS, piece by piece,
and both answer the same keyed pair, `heldDrawingChoice(piece)` and `holdDrawingChoice(piece, value)` (the one
write, `User.writeDrawingChoice` for both, idempotent: holding what is already held changes nothing and tells no one), over the one map from a piece
to the field that holds it (`User.DRAWING_CHOICE_FIELDS`: `armedDrawingTool`, `drawingInk`, `drawingSizeStep`):

- **The person**, `world.user` (`User`, a plain collaborator, not a widget). Born with an empty hand, black and the
  middle step: nothing that follows the person's hand leaves marks until a tool is picked from a toolbox, while a
  Draw window holds the pencil if it holds none (`DrawingWdgt._buildDockedToolbarsNoSettle`). ALWAYS holding an ink
  and a step (`User.DRAWING_PIECES_ALWAYS_HELD`, read by `User.alwaysHolds`):
  of either, none is no choice, so the person's write refuses none in words ("A person always holds an ink") and a
  toolbar floating off a window that holds none hands the person nothing, while a tool of none is the empty
  hand, held like any tool. A change announces (`markNonValueChange`), which every toolbar hears (§7). Saved with the world, in
  the person's record (the ink by reference, as the desktop's colour is:
  [`serialization-duplication-reference.md`](serialization-duplication-reference.md)).
- **A window**, `FrameWdgt`: one plain field per piece, undefined by default, riding the window's ordinary save and
  copy. A window's choice of a piece counts only while the window WEARS that piece: one of its docked payloads has
  a cell choosing it (`ToolbarWdgt.drawingPiecesHeld`: the toolbox `["tool"]`, the colour band
  `["ink", "sizeStep"]`, any other toolbar none; the window's own query, `FrameWdgt.wearsDrawingPiece(piece)`). A
  toolbar destroyed in its slot (closed with its band, say) leaves the field set, and nothing reads it until a toolbar
  choosing that piece arrives again. After a real change, `FrameWdgt.holdDrawingChoice` tells each payload it
  wears `noteToolStatesChanged`. A window holds only the value; what a tool's name means is the class it names.

Two toolbars docked on one window agree, because each choice lives on the WINDOW, never on a toolbar; and a window
wearing the toolbox but not the colour band holds its tool while the person holds its ink and step.

Beside its tool, a holder keeps the tool it held BEFORE (`previousDrawingTool`, a name or undefined), written by the
one write as the tool changes (and set from the person's record as a load restores them), so a tool that hands
the tool back re-arms it (the colour picker, once it has picked: the mark's paint verb `armPreviousTool`; held after an
empty hand, it gives the empty hand back). It rides
the person's record and a window's save and copy as the tool does, and a load vets it as it vets the tool.

**A choice cell** (`HolderChoiceButtonWdgt`: its piece `drawingPiece`, its value `drawingChoice`) answers its own
press. Its holder is `ToolbarWdgt.hostWindowOf(@) ? world.user`, read at every asking, and a press states
`holder.holdDrawingChoice drawingPiece, <the choice a press holds>`; `isActiveTool` reads the same holder. "The same choice" has one
meaning, `User.sameDrawingChoice` (the same value, or an equal `Color`): a cell is lit by it, and a holder's write
finds by it that what it is handed is already held, so re-stating an equal ink announces nothing. The paint tool cell
(`PaintToolButtonWdgt`) is one, and a second tap on the tool in hand puts it down, an empty
hand: a meaning of the GESTURE, so nothing that merely re-states a tool (a restored snapshot) can be mistaken for
one. The colour band (`PaintColorsToolbarWdgt`, docked along a Drawings Maker's bottom, two cells deep) holds the
others: an ink cell per colour of its palette (`DrawingInkButtonWdgt`, a swatch), a cell per size step
(`DrawingSizeButtonWdgt`, a dot in the ink its holder holds, read as it paints, so the dots show the ink in hand;
a copy standing in no toolbar, the one an overflow row photographs, is pictured in the toolbar glyph ink, as every
copy's face is),
and "More colors…" (`MoreColorsButtonWdgt`: the colour prompt, seeded with the holder's ink, whose answer becomes
the holder's ink and, as a swatch's press, the colour of the text in reach (§5.5); active while that ink is none of
the palette's). A docked choice cell always sets its host's
choice, drawings inside or not: a window wearing a toolbox has a tool, as a drawing board has a tray. A mode tool
has something to act on, but for one: a size dot has nothing while the TOOL IN HAND takes no size
(`DrawingSizeButtonWdgt.hasSomethingToActOn`: `MarkWdgt.takesASize`, its class answers `sizes`, [`paint.md`](paint.md)
§5): the fill, the colour picker, a filled shape, an empty hand -- unless a kept mark that takes a size is in the
dot's reach, the editor's subject the funnel finds for its window (§5.1; `_markInReach`, `MarkWdgt.takesASizeStep`):
a press then sets its holder's step and lays that mark again at the pen's size of that step, its box re-cut round
it (`MarkWdgt.setPenSizeAtStep`, [`paint.md`](paint.md) §3), and a dot stays lit by its holder's step alone, never
the mark's. The tool in hand is the one a drawing in the
dot's window's content would paint with, found by the climb a stroke's mark makes for each piece
(`User.holderOfDrawingPieceFor`, §4.2), and the person's while the band floats. Its cell then dims it (§5.3)
and keeps the active plate while its step is held, so the step a sized tool will take shows through; a press on it
is refused (`DrawingSizeButtonWdgt.activated`). Each change of the tool in hand reaches the dots by the refresh every
holder's write already makes (a window's through its docked toolbars, the person's through the toolbars working
for the person).
The pointer (`PointerButtonWdgt`) is the choice cell of no tool: lit exactly while its holder holds none, a name that
names no tool included, and a press on it empties that hand, as a second tap on the tool in hand does. A docked
toolbox's pointer empties its window's hand, a floating one's the person's.

### 4.2 The hand asks for the tool at use

Nothing pushes a tool onto a drawing. The hand asks which tool class is in reach at the event that uses it — a
primary press, a move that lays no paint — and makes a mark of it there, an instance of that class, which holds
that stroke ([`paint.md`](paint.md) §2: the stroke and its hooks, the paint verbs, the pending stamp). What it asks,
and of whom:

- the climb (`ActivePointerWdgt.strokeHostOf`), from the widget the pointer meets: the first widget up that takes
  marks (`Widget.surfaceTakingMarksOnMe`, asking each `takesMarks`: a drawing or a Maker's page in edit mode and a
  plain panel, each in no view-mode content, `Widget.sitsInViewModeContent`, and the desktop; [`paint.md`](paint.md)
  §2, "The surfaces") is the surface, short of editor chrome, of a widget a tool is still making (a drawing's pending
  text) and of a window's
  edge; its tool is the class whose name the surface's holder of the tool holds (`User.toolClassHeldFor`, the class
  a name names, §4.3, that opens a stroke); none while that holder holds no name, or a name naming no tool (a loaded
  hand naming a tool the file does not make). The drawing asks the same two questions of itself
  (`StretchableCanvasWdgt._toolClassInReach`) for what it owns and for a call's stroke (`strokeThrough`). Nothing
  keeps a class: the hand's marks are the one whose stroke is open, made at the press and destroyed at its release
  or cancel, or when its surface leaves the world, and the one it asks where the tool would land between strokes,
  made anew whenever another class or another surface comes into reach, so an edit of a tool's class reaches every
  surface's next stroke through the class itself.
- `_holderOf(piece)`, a mark's: climbing the ancestors of the surface its stroke is on, the first window whose CONTENT
  the climb came through and that wears that piece; none, and the person (`User.holderOfDrawingPieceFor`, the one
  climb, kept in core with the holders it finds and naming no toolbar class, which the hand's climb asks for the tool
  and a size dot asks from its window's content too, §4.1). Asked for each piece at its use (`toolClassHeldFor`,
  `ink`, `penSize`). A bare drawing nested in a Docs Maker that wears a toolbox follows that window for its tool and the
  person for its ink; a Drawings Maker nested there wears its own toolbars and follows its own window. A toolbox
  docked on a Slides window makes that window the holder of the tool its page's strokes lay, the person's hand
  unchanged, as on any window: the window wears the piece, and the climb from its page comes through its content.
- `ink` and `penSize`, a tool's paint verbs, read their piece through `_choiceToPaintWith`: the holder's choice, else
  the person's, the holder every climb ends at, who always holds both (`User.DRAWING_PIECES_ALWAYS_HELD`). A window
  wearing a cell of a piece may hold none of it (a cell put into a band already docked brings nothing), and a stroke
  there still paints. The tool is never deferred: a holder holding no tool is an empty hand.
- **The press, while a tool is in reach** (`ActivePointerWdgt._beginHostedStroke`): the hand lays the stroke, books
  the press on no widget (no holder or pane takes it, its release is no click, a finger's hold opens no menu) and
  arms it at once under every pointer, so a finger draws with no hold and a stroke on a drawing that scrolls in its
  pane paints and never scrolls it. A press on the drawing's pending text, where no tool is in reach, is the
  drawing's own: it keeps it (`StretchableCanvasWdgt.pressBegan`) and owns the drags that start there
  (`ownsDragsStartingOnMe`, so a finger's selection there arms at once, [`paint.md`](paint.md) §5). With no tool in
  reach (the tool put down, or view mode) the press is an ordinary one: the drawing passes it on as any widget does
  and owns no drag, and a drag on a scrolling drawing pans it (`input-and-gestures.md`, "What a drag means" and
  "Arming and its two capabilities").

So no change of hand, of a window's choice, of docking, of nesting, of mode or of a tool's code can leave a drawing
painting with a stale tool: the question is asked at the event that uses the answer. A finger has no hover of its
own: its press asks for the tool, and while its stroke is open nothing else does (a pressed move over another
surface is the stroke's, and shows nothing there: `ActivePointerWdgt._showTheToolInReach`). A press makes a mark, a widget of the tool's class: nothing is compiled at a press.

### 4.3 A tool's name, and the keyed roster

A holder holds a tool class's NAME: a stock tool's (`"PencilMarkWdgt"`) or one made here (`"Spray2MarkWdgt"`), and
`MarkWdgt.named` turns it back into the class — a tool as a class, the stock tools and the person's own tools are
[`paint.md`](paint.md) §6–§7. Holders hold only a name, so a name means the same tool for every holder.

- **A keyed roster follows the tool classes.** A toolbar whose items stand for keys that change under it declares
  them (`_rosterKeys`, the keys it shows now; `_toolbarItemFor`, the item for a key; `_rosterKeyOf`, the key an item
  stands for): the paint toolbox's are its table's stock tool classes, then each tool class made here that descends
  from one of them, in the order made (`MarkWdgt.namesMadeHere`). A tool class comes and goes through the code, so
  the code change's notice, under every widget (`WorldWdgt.noteCodeChanged`, `ToolbarWdgt._codeChangedNoSettle`),
  and the person's announcement both reconcile its cells to them before any look is read
  (`ToolbarWdgt.noteDrawingChoicesOrToolsChanged`, `_reconcileRosterNoSettle`):
  equal keys change nothing; else a cell whose key went is destroyed, a cell whose key stays is KEPT, the very cell
  (a pinned copy of the overflow chevron's menu goes on acting on it), and a key that came gets a cell just after
  the cell of the key before it, locked as the build locks them. Staying keys in another order than their cells
  stand, which only a load can hold, are kept up to the first out of order and made again from there. A floating
  one is hugged again AS IT STANDS: at its depth, running the way it runs (`ToolPanelWdgt.runsVerticallyIn`: along
  its longer side, so one laid wider than tall stays wide) (`FrameWdgt._sizeToPayloadNaturalExtentNoSettle`), its
  window then kept inside the desktop as any window sized by code is (`_moveWithinNoSettle`); a docked one keeps its
  depth, and its overflow chevron offers what its strip no longer shows. The person's announcement arrives inside
  the dataflow drain's settle, the code change's inside the one settle it wraps every widget's step in, and a
  toolbar made, restored or copied runs it once as it subscribes; a window's write and a dock or undock re-derive
  looks only, so they change no cell wherever they run, at event time too.

### 4.4 Docking and undocking a toolbar of drawing choices

One invariant: **moving a toolbar changes neither what it shows nor what the drawing it leaves or joins paints
with.** The frame tells its payload of its own arrival and departure, as guarded capability calls, so core stays
paint-agnostic; the logic lives on `ToolbarWdgt`, so a mixed bar transfers too.

- **Arrival** (`EdgeDocks.dockNoSettle` tells the host, `FrameWdgt.noteBandDocked`, which tells the payload:
  `noteDockedOn`): for each piece the toolbar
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
- **A new drawing** (`DrawingWdgt._buildDockedToolbarsNoSettle`): a call that docks the drawing's TOOLBOX (missing as
  the call begins) leaves the window holding `"PencilMarkWdgt"` if it holds no tool once the toolbox has arrived. The
  toolbox's arrival has already adopted the hand's tool, so this is the empty hand's fallback, and it is the
  drawing's own choice: it puts nothing in the person's hand (the person always holds an ink and a size step, so
  those need none). It runs at birth, at a payload reset that finds the toolbox gone, and from the "Toolbar" row
  while the toolbox is missing. A call docking the colour band alone leaves the tool as it is, an empty hand
  included: a person who put the tool down and brings the band back still holds none.
- **A load re-docks nothing** (the deserializer restores structure directly), so no transfer runs and the
  saved choices stand. The tool classes made here come back first, with every class the file defines, before the
  object table (`SourceEditsRegistry.replayClassEdits`), so a restored toolbar reconciles its cells to the file's
  tools; a held tool is vetted by its shape alone, a name or none (`Deserializer._userRecordProblem`), and a name
  that names no tool is an empty hand. The person's choices are then re-stated through the holder's one write
  (`holdDrawingChoice`)
  ([`serialization-duplication-reference.md`](serialization-duplication-reference.md), the `world` envelope section).

## 5. Property tools: the funnel and the contract

### 5.1 The funnel

ONE query decides what every property tool is handed, in core (`WorldWdgt`):

- `editableEditorFocus(hostWindow)`: with no host, the focus wherever it is; with a host, the focus while
  `hostWindow.contents` is it or an ancestor of it, else the WINDOW'S OWN SUBJECT where the window names one
  (`subjectForToolsWithNoFocusInReach`: a Drawings Maker, `DrawingWdgt`, names its drawing's canvas; any
  other window answers no such capability, asked through `?()`), else nothing. Whichever it is then meets the two refusals: undefined while it sits in view-mode
  content (its own `sitsInViewModeContent`), or is on no screen
  (`surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage`: filed to the bin, hidden, in a collapsed
  window; a widget the hand carries is on screen). So a tool docked on a Draw window acts on its drawing while the
  focus is in another window, and a focus in view mode elsewhere does not hide it.
- `editorStyleSubject(hostWindow)`: what that focus hands over, its `textStyleSubject` where that answers one (a
  sheet hands over its selected cell's `SheetCellStyle`; a drawing, the text it holds pending,
  [`paint.md`](paint.md) §5), else the focus itself: a drawing holding no pending text hands over its canvas, which
  offers no text tool's verb.

The editor focus itself stands: a click in view mode still sets it, and putting the focus away (a close to the
bin, a hide, a collapse) does not clear it, so once it shows again the tools act on it again. Every reader of the
subject goes through this
funnel: a command cell's `_handedSubject` (which passes `ToolbarWdgt.hostWindowOf @`), an alignment's second
subject, the font cell's `currentChoice` (the handed subject's `fontName`), which its Fonts menu's rows read
to decide which is ticked, and what an undo or a redo acts on (`WorldWdgt.undoSubject`, `redoSubject`, §5.4).

### 5.2 The contract (a command's row, read by `CommandButtonWdgt`)

A property tool is no class of its own. WHAT IT IS stands in one ROW of a COMMAND TABLE, keyed by the command's
name, which is also its cell's hover words: `CoreCommands` (core: what a text's style is asked, and the undo pair)
and `AuthoringCommands` (the authoring part: a sheet cell's tools and the snippets window, whose app class core
cannot name). `CommandCatalog` (core) is the one reader of the tables, as `ProductCatalog` is of the product tables
(§6). `CommandButtonWdgt` (authoring) is the one class of every command's cell: it holds its command's name, draws
the face its own table states for that name (`CommandButtonWdgt.faces`: an icon is the authoring part's, so a
core row holds none), finds its subject at each press and asks the catalog. A toolbar lists its commands by name
(`CommandButtonWdgt.cellsFor`, as it lists its creators through `ToolbarWdgt._creatorsOf`).

- **A row states ONE ACT**: `does` (the subject's method, `with` its arguments: an alignment, an undo, a cell's
  fill), `flag` (a field flipped between two values through its setter: bold, italic, the mono font), `steps` (a
  field read, the next value computed, a setter handed it: a font size, a cell's decimals), `choice` (one value of a
  list: the font) or `launches` (an app's class: a command with no subject, the snippets window). Beside the act:
  `lit` (the state a `does` shows: an alignment), `subject` (whose the subject is, where it is not the style the
  focus hands over: `"undoSubject"`, `"redoSubject"`, §5.4), `onlyWhile` (a query of the subject that must answer true: `"canUndo"`)
  and `orInAStack` (an alignment's second kind of subject).
- **What a subject must offer** is read off the act (`CommandCatalog.needOf`): the method called, the setter of the
  flag or the choice, the field a step is taken from (`"originallySetFontSize"`, the size it steps from). A sheet's
  cell and a text are told apart by what each offers, never by class.
- **A subject** (`CommandButtonWdgt._subjectNow`): what the funnel hands over (`_handedSubject`), when the command can
  be asked of it (`CommandCatalog.canBeAskedOf`: it offers what the act needs, and answers true to the row's
  `onlyWhile`). An alignment resolves its second kind of subject there too: a stack element's layout spec, whose
  widget its press aligns by the widget's own `alignInStack`.
- **Whether it has something to act on** (`hasSomethingToActOn`): the same answer, asked without pressing.
- **One refusal** (`activated`): ask the command of the subject, or do nothing when there is none. A tap on the cell
  and a toolbar overflow row (`OverflowChevronButtonWdgt.triggerToolFromMenu`) both arrive here. The refusal holds
  wherever the tool stands, in a cell or not: the font tool with nothing selected opens no menu. A refusal the act
  itself meets, thrown by the subject (a sheet's cell asked for decimals past ten, a drawing asked to undo in the
  middle of a stroke), is said in a bubble beside the hand (`Refusal.saidBy`).
- **The program's call** for the act: the setter on the content that the press reaches too, naming the target and
  the result, so there is one path. A text: `setBold`, `setItalic` (the toggle is the row's `flag`, which flips what
  the subject holds now), `setFontName`, `setFontSize`, `alignLeft`/`alignCenter`/`alignRight`, each read back
  (`drawsBold`, `drawsItalic`, `currentFontName`, `currentFontSize`, `currentHorizontalAlignment`); a font no fonts
  menu offers and a size off 4 to 500 refused in words. A sheet's cell: `SimpleSpreadsheetWdgt.setCellStyle address,
  style`, the scripting API's one writer of a cell's format (every style tool's act on a cell, the fill tool's
  colour, the decimals tools' count; a value no cell is set in refused in words, the same words as the text's), read
  back by `cellStyleAt`; the slider tool's act is `enterSource`. A widget standing in a document's column:
  `Widget.alignInStack "LEFT"|"CENTER"|"RIGHT"`, read back by `alignmentInStack`, refused where it stands in no stack.
  The one cell class states them all (its `# scripting API calls:` line, lint §3).
- **The act** (`CommandCatalog.perform`): the row's act done on the subject. A public method, called by a cell's
  press, so at event time and outside any pass: an act that sets a property of the subject calls the subject's own
  public setter, whose settle is the point (a text's settles the text, a `SheetCellStyle`'s its cell through its
  sheet). A `choice` is not done there: the cell opens the values in a menu of its own (§5.3).
- **Whether it is the active tool** (`isActiveTool`, by `CommandCatalog.isOnFor`), for a command that shows a state
  of the text (a `flag`, or a `lit`: bold, italic, the mono font, an alignment): true while its subject has that
  state, so its cell MIRRORS the edited text. One class holds the commands that show a state and those that show
  none, so the cell says which its command is (`showsAState`): a toolbar overflow row ticks for the first kind
  and reserves no tick for the second.
- A command that `launches` has no subject: its cell always has something to act on.
- **A command's row in a widget's own menu** (`CommandCatalog.addRowTo menu, name, subject`): a text's menu shows
  bold, italic, the three horizontal alignments and the font from the rows its toolbar's cells read. The menu's row
  dispatches to the catalog (`performFromMenu`, the gesture's adapter; the font's row opens its values beside it,
  `openChoiceFromMenu`, and a value's row is `chooseFromMenu`), its subject the widget the menu is about, bound as
  an argument where a cell finds its subject at each press. It is ticked by the catalog's own readers (`isOnFor`,
  `chosenFor`), announced by the subject's changes, and enabled by the menu's own answer (a text's
  `_editingRowEnablement`: an edit, so greyed in view-mode content). A text holds no menu action of its own for a
  command: the words, the act, the tick and the font's values are stated once, in the row. The row says the
  command's name as a row words it (`CommandPanelWdgt.rowLabelOfValue`: "Change font", "Align left"), the words
  its cell says on hover.

### 5.3 Dimming

A tool with nothing to act on shows DIMMED. The CELL derives it: `GlassBoxBottomWdgt.holdsToolWithNothingToActOn`
(its tool answers `hasSomethingToActOn` false; a tool answering nothing never dims) drives both the cell's fill
and the tool's ink (`CommandButtonWdgt._fillForMyState`), so the two cannot disagree. A tool in
no cell (the detached copy an overflow row photographs) wears the plain ink. The look itself (the glyph re-inked
`toolbarGlyphDimmed`, no hover or pressed fill, the active fill only while the tool is active, which a property tool
never is without a subject and a size dot is while its step is held) is in [`visual-design-system.md`](visual-design-system.md),
"The tool cell". Property tools dim, and of the mode tools the size dots (§4.1): creators, drawing tools and
subject-less actions never do. An overflow
row of a dimmed tool is DISABLED exactly while its cell dims the tool: its row carries the enablement
`MenuRowReflectionSpec.enabledWhile cell, "holdsToolWithNothingToActOn", false`
(`OverflowChevronButtonWdgt.actOnClick`), so it greys and refuses its tap, leaving the menu open, and it re-reads
whenever the cell announces, as its tick does. The tool's own refusal stays behind it. The font tool's Fonts menu
follows its tool the same way: each row is enabled while the tool has something to act on
(`MenuRowReflectionSpec.enabledWhile tool, "hasSomethingToActOn", true`, announced by the toolbar the tool stands in,
`ToolbarWdgt.noteToolStatesChanged`, else by the world: `CommandButtonWdgt._choiceMenuAnnouncer`, decided as the
menu is built), so a pinned copy greys while the tool's cell dims; a destroyed tool has nothing
to act on, so a copy left open past its window's end greys and refuses. The tool keeps nothing about its menu: a
press re-pops the open Fonts menu it opened, found among `world.openPopUps`, else builds one, so a COPIED tool (its
own Duplicate, a duplicated window) opens a menu of its own, and a window whose Fonts menu was opened saves. A text's own menu follows
the same rule as the tools in view mode: a menu built there leaves its editing rows out, and one built in edit mode
and left open (pinned) across a flip to view mode greys them and they refuse, its Fonts menu's rows and "Soft wrap"
included (`StringWdgt._editingRowEnablement`: enabled while the text does not sit in view-mode content, announced
by the world at every flip).

### 5.4 Undo and redo

The UNDO PROTOCOL is four messages, `undo`, `redo`, `canUndo` and `canRedo`, answered by whatever keeps a history,
its KEEPER, and ONE class is behind every history, `UndoHistory` (core): two lists of STEPS, the ones to undo and the
ones to redo; each step STAMPED with the world's count of steps when it last changed sides
(`WorldWdgt.stampForAStep`), so the newest steps of two histories can be told apart; linear (a step recorded drops
the redo list); capped by a budget its keeper states, in the unit its steps weigh in; and taking the newest step its
keeper says can be taken. A step is its keeper's own record, and taking one SWAPS: the keeper puts back what the step
holds and leaves in it what it replaced, so the undo and the redo of a step are one act. The keepers: a text for its
typing (`StringWdgt`: a step is the state it stood at), the caret answering for the text it edits (`CaretWdgt`,
asking the text, and bringing back its own slot and the text's selection with the text), every panel for the widgets
a person made, moved, resized, turned or deleted on it (`PanelWdgt`: a slide's page, a plain panel, the
desktop; [`paint.md`](paint.md) §3, "The undo of what is made, moved and deleted on a surface") and a drawing's canvas for its
picture (`StretchableCanvasWdgt`, a panel whose steps are pixels: its own cores under `PanelWdgt`'s two verbs). A
keeper also answers `undoStamp` and `redoStamp`, the stamp of the step its undo or its redo would take, and
`forgetRedo`.
Each acts only when it has something to take back or bring again: a caret's does nothing otherwise, a text's, a panel's
and a canvas's refuse in words ("Nothing to undo", a program's call of the scripting API), so the cells and the keys
ask `canUndo` or `canRedo` first. A text's undo hands over to the caret's while one edits it, so a program's undo and a
person's leave the same text, slot and selection. A panel and a canvas also refuse while a stroke is under way on them
("A stroke is under way"), which the cells and the keys meet too, and say in a bubble beside the hand
(`Refusal.saidBy`), and a canvas while a program's own painting step is open ("A step is under way",
[`paint.md`](paint.md) §9).

- **What an undo acts on** is ONE query in core, `WorldWdgt.undoSubject(hostWindow)`, and what a redo acts on is its
  twin, `redoSubject` (one core, `_historySubject`): the live caret, while the text it edits stands in the host's
  reach (or no host is given); else, from the funnel's answer (§5.1), THE KEEPER WHOSE STEP IS THE NEWEST IN THAT
  FOCUS'S REACH (`UndoHistory.keepersInReachOf`, by `undoStamp`; a redo's, the step taken back last, by `redoStamp`).
  The REACH of a widget is the PAGE it stands on (`UndoHistory.pageOf`: the outermost surface taking marks at or
  above it, `Widget.surfaceTakingMarksOnMe` asked again of each one's holder, short of a window's edge: a slide's
  page, the desktop) with every keeper standing on that page at any depth, short of the windows nested on it and of
  what the hand carries; a focus standing on no page (in a document's flow, in a folder, a window's own content) is
  its own reach. With no step in the reach the subject is its first keeper (the page, or the focus alone), which
  answers that it cannot; with no focus, or one that keeps no steps, there is none.
  So inside a text the keys are the text's, a letter or so at a time; anywhere else they take back the last thing
  done on the page a person works on, WHATEVER IS SELECTED THERE: a widget made, moved, resized or removed on it or
  on a panel standing on it, or the typing of a text box on it. From outside a text its typing goes back a whole EDIT
  at a time, from the click that began it to the one that ended it (`StringWdgt.undo`, `_takeAnEdit`: the steps of
  one edit carry one count, `_edit`), as the nudges of one widget are one step. Within a reach the steps are ONE
  LINE, whoever holds each: a step recorded by one keeper drops what every other keeper in its reach kept for redo
  (`UndoHistory.endRedosAround`). The undo's subject and the redo's can be two keepers: with a text's typing taken
  back and a shape's move still to take back, the redo is the text's and the undo the page's. A window's edge ends
  the reach, so a paragraph or a sheet never hands the keys to the desktop behind its window, and a Draw window
  standing on a slide keeps its drawing's steps to itself. What a person makes on a surface comes to be the focus
  (a drop's payload, a creator's click placement) or makes the surface it (a stroke's release), so the undo keys
  act on that page next. So an Undo docked on a Draw window acts on its drawing while the focus is in another
  window (the window's own subject), and on the typing while a caret is live in its reach.
- **The cells**: the cells of the `undo` and `redo` commands (`CoreCommands`), the first row of a Drawings
  Maker's toolbox, are property tools: their act is the subject's `undo` or `redo`, and their subject is their
  window's `undoSubject` or `redoSubject` (each row's `subject`), asked only while its `canUndo` or `canRedo` (the
  rows' `onlyWhile`) answers true. So a cell
  dims while its subject has nothing to take back or bring again (§5.3), and its overflow row greys with it; a
  surface in the middle of a stroke, a drawing or a panel, answers as its history stands and still refuses until the
  stroke ends, its words said beside the
  hand (a command cell's press says a subject's refusal: `CommandButtonWdgt.activated`).
- **The announce**: a history tells the world when its lists FLIP (`UndoHistory._changing`, the one wrapper of their
  writes: where its undo list, or its redo list, comes to hold a step or to hold none it calls
  `WorldWdgt.noteUndoAnswersChanged`, one `markNonValueChange`), never per step, whoever its keeper is; the world
  itself tells where a caret is built or torn down (what an undo acts on changes there while the focus stands); a
  Drawings Maker where its own subject changes (its page leaving, alive or destroyed, and its payload rebuilt). Two
  things no teller could list: a panel's answers follow where the widgets of its steps stand, and they leave it and
  come back through generic writes (the bin emptied, a program's add elsewhere); and which keeper of a reach holds
  the newest step moves with every step taken anywhere in it. So the world reads the answer of the undo subject and
  of the redo subject no window names once a cycle and announces a flip (§7). Every toolbar re-reads (§7).
- **The keys** take one route, through the world, while no caret is live: `input-and-gestures.md`, "The keyboard
  family".
- **A drawing's history**, its steps and what an undo or a redo of one swaps: [`paint.md`](paint.md) §9; a surface's
  history: [`paint.md`](paint.md) §3, "The undo of what is made, moved and deleted on a surface".
- **A drawing is a whole focus** (`StretchableCanvasWdgt.focusesAsAWhole`): a press on it makes its canvas the
  editor focus, and it shows no selection ring, the drawing being all it edits.

### 5.5 A swatch's second role

An ink cell is a MODE cell (§4) that also acts on the selection, as a property tool does: a press on a swatch
(`DrawingInkButtonWdgt.activated`) makes its colour the ink its holder holds, then hands it to the text in its
reach (`HolderChoiceButtonWdgt._inkTheTextInReach`, the ink cells' one verb). The reach is the funnel's (§5.1), asked for the window the band works for
(`ToolbarWdgt.hostWindowOf`), so it is Bold's: a band docked on a window colours a focus in that window's reach,
a floating band the focus anywhere, content in view mode hands over nothing, and a drawing hands over the text
being typed on it (`StretchableCanvasWdgt.textStyleSubject`), which is then stamped in the colour it took.
"More colors…" (`MoreColorsButtonWdgt`, the ink cell whose colour a prompt asks) does the same with the colour
picked there (`holdInkFromPrompt`: the holder's ink, then the same verb, the reach asked as the prompt answers).
The text is still in reach then because a COLOUR PROMPT IS EDITOR CHROME (`ColorPromptWdgt.excludedFromEditorFocusTracking`):
it has no field a person types into, the reason a prompt is otherwise no chrome (`MenuWdgt`), so a press in its
picker or on its OK neither takes the editor focus nor ends the edit.
- **The verb is the text's own**, `StringWdgt.setTextColor`, never `Widget.setColor`, which every widget answers:
  a drawing with no text pending hands over ITSELF (the funnel's fallback), and a swatch must not repaint its paper.
  A subject that wants a swatch to colour it answers `setTextColor` its own way: a selected kept mark answers
  with the ink its stroke is laid in, laid again in it (`MarkWdgt.setTextColor`, [`paint.md`](paint.md) §3).
- **A swatch is lit by its holder's ink**, never by the text's colour: one meaning of "active" (§4.1). A text's
  colour is no style a toolbar mirrors, so nothing is announced.

## 6. Creators

`CreatorWdgt.activated` asks `ToolbarWdgt.hostWindowOf @`, then takes one of two paths:

- **Docked: `_placeIntoMyHost(host)`.** Into `host.contents` when it `acceptsSmartPlacedWidgets`, otherwise
  nowhere. Decided BEFORE `_createWidgetToBeHandled`: a refused copy tells the person why, so a widget that cannot
  be placed must never be made.
- **Floating: `_placeForThePerson()`.** Into the topmost window whose content `acceptsSmartPlacedWidgets`, else
  beside the tool on the desktop.

Either ends as a drag's drop does (`_noteMadeByMyClick`): the surface the widget stands on is told it was made there,
so an undo there takes it back (§5.4), and the widget is the editor focus.

A content takes no placed widget while its editing is off (a window in view mode), nor when it keeps what
arrives on it as paint (`StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets` asks its canvas
`keepsArrivalsAsPaint`: a drawing). So a click ends in the same KIND of result a drop there would, and a floating
creator's search passes over such a window to the next one down. A DRAG out of a creator carries what a click
would place, made by the same method (`CreatorWdgt.grabbedWidgetSwitcheroo` answers `_createWidgetToBeHandled`),
and the drop names its own target, docked or not. The drag takes hold of the creator itself, never of the cell it
stands in (`grabsToParentWhenDragged` answers false); the hand centres what it is handed under the pointer, and
carries nothing when nothing is made (a refused copy, the person told why). The lid over a widget a person put
into a toolbar (`GlassBoxTopWdgt`) is a creator and inherits all of this: what it makes is its cell's one copy
(§1).

**Which product a creator makes is data.** `CreatorButtonWdgt` is the one class of every creator a toolbar lists:
it holds the name of its PRODUCT and the product table that name is a row of, and reads its face, its
hover words, its recipe and its size off that row (`ProductCatalog` says what a row holds). A row with a face is
a glyph in its cell, and the creator is the cell's tool. A row with NO face is a piece of art (a rectangle, a map
pin, an arrow), which is its own best picture: the creator brings the product itself for its cell
(`pictureForMyCell`), the tool panel shows that as the cell's tool and lays the creator over it as the cell's
lid (`ToolPanelWdgt._cellFor`), and the creator paints nothing. Either way a click places the row's product, a
drag carries one, and the hover words are the row's name. A table stands in the
part of what its rows make (`AuthoringProducts`, `PlotProducts`, `MapProducts`), and a toolbar lists its creators
by product name (`_creatorsOf`), getting one only for a product a table in the page offers: a lazy part's
products appear in a toolbar built once the part is in. A row that says `opensOnTheDesktop` is a TOOL WINDOW's (a
toolbar in a window of its own, or the snippets window): a click on its creator stands it on the desktop beside
the creator (`CreatorWdgt._standBesideMeOnTheDesktop`), whatever windows are open, as no step of any surface and
not as the editor focus, and is untouched by docking.

## 7. The refresh

What a tool SHOWS (active, dimmed) is read when its cell is painted; the refresh only tells cells to repaint.

- **Two edges per toolbar**, made by `ToolbarWdgt._subscribeToWhatMyToolsShow` at build, after deserialization
  and after a copy (each guarded by `world.dataflow.hasEdge`, then one refresh):
  - `world → toolbar`: the editor focus moved (`WorldWdgt._setEditorFocusNoSettle`), its style moved
    (`noteStyleChanged`), an edit mode flipped (`noteEditModeChanged`: EVERY flip, whatever the focus, because a
    text's editing rows in a menu left open read a mode too, §5.3), what an undo would do flipped
    (`noteUndoAnswersChanged`, §5.4), or where the focus stands moved. That last one has no writer to tell it: a close to the bin, a hide, a collapse, a drag out of a window's
    reach are generic writes that know nothing of the focus. So the world DERIVES it once per cycle, just before
    the dataflow station (`WorldWdgt._keepEditingOnScreenNoSettle`): the focus with every widget above it, whether
    the funnel hands it over, and what the undo subject no window names answers to `canUndo` and `canRedo` (a
    surface tells nothing, §5.4), compared with its last look. A change is announced like a new focus, so a
    tool's look follows the funnel whatever moved it. The same station ends an edit whose text is on no screen, so
    no caret is left behind and keys edit nothing the person cannot see;
  - `world.user → toolbar`: the person's drawing choices moved (`User.holdDrawingChoice`); a tool class that comes
    or goes reaches every toolbar through the code change instead (§4.3).

  Both are `firesOnAnyChange`: the world's with the action `noteToolStatesChanged`, the person's with
  `noteDrawingChoicesOrToolsChanged` (a keyed roster's reconcile, then the same refresh). Neither announcement is a value, and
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

- **A property tool.** No class: write the command's ROW in the command table of the part that can name what the
  row names (`CoreCommands`, `AuthoringCommands`: its name, which its cell's hover says, and its one act, §5.2),
  its face in `CommandButtonWdgt.faces` (an icon appearance given no colour of its own: the ink comes from
  `_fillForMyState`), and its name in the item list of each toolbar that offers it. A subject's method the row
  names is a public one, marked `# scripting API`, and stated in `CommandButtonWdgt`'s calls line. Never read
  `world.editorFocusWdgt` directly: a reader that bypasses the funnel acts across windows and in
  view mode. The subject's setters must announce while it is the focus (`noteStyleChanged`), or no toolbar refreshes.
- **A paint tool.** A widget class, a subclass of `MarkWdgt`, and a row of the toolbox's table: [`paint.md`](paint.md)
  §9.
- **A creator.** No class: write the product's ROW in the product table of the part the product is made from
  (its name, its recipe, its size, and its face unless the product is its own picture: `ProductCatalog`) and
  name the product in the toolbar's roster (`@_creatorsOf ["text box", …]`). Placement is `CreatorWdgt`'s;
  never search for a target yourself. (A creator
  of another kind, as a Template's lid is, subclasses `CreatorWdgt` and answers `_createWidgetToBeHandled`.)
- **A Template.** Any widget with no drag product of its own: list it in `_toolbarItems`, and its cell puts a lid
  over it and hands out copies of it (§1); its cell shows it small, at its own size, and its lid's hover words
  name it: its `toolName`, where its class states one, else its tooltip or its row's name. (A toolbar's own art
  is no Template: it is a product, listed by name.)
- **Its face, in a cell.** A tool that is its own target (`actionableAsThumbnail: true`) and whose face is a
  PICTURE filling its box declares `drawsFaceInToolMarkBox: true` and a `glyphSize` field its appearance reads (the
  creator and paint-tool bases declare both); one whose face is a GLYPH drawn for the whole cell, with its own white
  space, declares false (the property-tool base does, and its picture-faced tools say true). A tool under a lid
  declares nothing: the cell sizes a product's picture to the mark box, and shows a person's widget small in it.
- **A subject-less action.** Its own `activated`; answer no `hasSomethingToActOn` (or `true`, as Templates does).
- **A toolbar.** Subclass `ToolbarWdgt`: `_toolbarItems` (the items, made afresh), `dockSide` when not `'left'`, and
  `depthInCells` when its strip should be more than one cell deep. A toolbar whose items stand for keys that change
  under it also answers `_rosterKeys`, `_toolbarItemFor` and `_rosterKeyOf`, and its cells follow those keys (§4.3).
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
- holders, the tool asked for at use, transfers, a name meaning one tool for every holder: `SystemTest_macroTwoDrawingsKeepTheirOwnTools`,
  `SystemTest_macroPaletteDockUndockKeepsTheTool`, `SystemTest_macroDrawingToolReachesEveryDrawingOfItsHolder`; the
  colour band's ink and size, docked and floating, and a bare drawing in view mode: `SystemTest_macroInkCellSetsTheInk`,
  `SystemTest_macroSizeDotsShowTheCurrentInk`, `SystemTest_macroColorBandUndockedWorksForThePerson`,
  `SystemTest_macroFloatingToolboxAndDockedColorBandAgree`, `SystemTest_macroViewModeBareDrawingTakesNoPaint`;
- the pointer and the empty hand: `SystemTest_macroPointerCellIsLitWhileTheHandIsEmpty`,
  `SystemTest_macroAToolboxInTheWorldStartsOnThePointer`, `SystemTest_macroSecondTapOnTheLitToolLightsThePointer`;
- a drawing and the stroke the hand lays on it, the paint verbs, the stock tools, the pending stamp and the person's own tools: [`paint.md`](paint.md) §11;
- one way out of a cell, at one size, and a refused copy carried nowhere:
  `SystemTest_macroToolCellHandsOutOneSizeHoweverTaken`, `SystemTest_macroTemplateDraggedOutOfToolbarInflates`,
  `SystemTest_macroRefusedToolCopyIsNotCarried`;
- reach of docked tools and the mixed bar's refresh: `SystemTest_macroDockedTextBarActsOnlyInItsWindow`,
  `SystemTest_macroDockedCreatorPlacesOnlyIntoItsHost`, `SystemTest_macroMixedToolbarKeepsEveryLookCurrent`;
- dimming: `SystemTest_macroDimmedToolsWakeWithTheirSubject`, `SystemTest_macroDimmedToolCellStaysDarkUnderThePointer`,
  `SystemTest_macroSizeDotsDimForAToolThatTakesNoSize`,
  `SystemTest_macroPinnedToolbarFontsMenuGreysWithItsTool`;
- undo and redo (§5.4): the cells and the history (`SystemTest_macroUndoRemovesTheLastStrokeAndRedoBringsItBack`,
  `SystemTest_macroUndoCellIsDimmedWithNothingToUndo`, `SystemTest_macroANewStrokeDropsTheRedo`), the keys
  (`SystemTest_macroUndoKeysActOnTheFocusedDrawing`, `SystemTest_macroUndoKeysStayTheCaretsWhileATextIsEdited`), the
  subject (`SystemTest_macroDockedUndoActsOnItsWindowsDrawing`, `SystemTest_macroFloatingUndoUndoesTypingInAText`,
  `SystemTest_macroUndoKeysReachTheSurfaceUnderASelectedWidget`, `SystemTest_macroUndoTakesTheNewestStepOnThePage`),
  what a step is (`SystemTest_macroUndoOfAStampedWidget`, `SystemTest_macroUndoOfACanvasSizeChange`,
  `SystemTest_macroACancelledStrokeIsNoUndoStep`), a stroke under way refusing an undo
  (`SystemTest_macroAStrokeUnderWayRefusesAnUndo`), the undo of what is made, moved, resized, turned or deleted off a
  drawing
  (`SystemTest_macroUndoTakesBackTheLastMarkOnASlide`, `SystemTest_macroUndoSkipsAMarkThatStandsElsewhere`,
  `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`, `SystemTest_macroACreatorsClickIsAStepOfItsSurface`,
  `SystemTest_macroRedoPutsAWidgetBackAsItsSurfaceKeptIt`, `SystemTest_macroUndoPutsBackAWidgetMovedOnASlide`,
  `SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept`, `SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces`,
  `SystemTest_macroUndoPutsBackAWidgetAHandleChanged`,
  `SystemTest_macroUndoPutsBackAWidgetAPersonDeleted`, `SystemTest_scriptUndoOffADrawingByACall`) and a history left
  out of saves and copies
  (`SystemTest_macroAReloadedDrawingHasNothingToUndo`, `SystemTest_macroACopiedOrLoadedTextHasNothingToUndo`);
- a copied font tool's own Fonts menu, and a window whose Fonts menu was opened saving:
  `SystemTest_macroCopiedFontToolOpensItsOwnFontsMenu`.

Macro authors: `src/macros/MACRO-PATTERNS.md` teaches that a tool acts on the focus only within the window its
toolbar works for, and how to assert a dimmed tool.
