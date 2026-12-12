# The paint app: from a hackable demo to a basic, proper Draw — PLAN

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**STATUS: REVIEWED 2026-12-02 on Fable, ready for execution.** Drafted the same day by an Opus session from the
owner's brainstorm; reviewed by a Fable session that fact-checked every citation of §1 against the code, ran the
five spikes of §6 on the real build with no source change, audited the design for composability (§3.1, §3.2), ruled
every question of §9 and asked the owner the four that were theirs (D13 to D16). U1, UI and U2 have landed (each
unit's **Landed** paragraph in §5); an Opus session executes the rest of §5 under the brief and prompt of §11.

Lines cited as `file:line` were current at Fizzygum `bc1ace80` and Fizzygum-tests `7af83d317`. They drift. The
method name or the quoted code is authoritative: grep it fresh before trusting a line number. Paths are relative to
`Fizzygum/src/` unless they start with another directory.

---

## 0. Orientation

### 0.1 Fizzygum in one paragraph (for a cold reader)

Fizzygum is a CoffeeScript GUI framework (a "web operating system") that renders windows, desktop, drag and
drop and live editing tools on one HTML5 canvas. It descends from Morphic.js. The workspace
`/Users/davidedellacasa/code/Fizzygum-all/` holds three sibling repos: `Fizzygum/` (the source, the build, the
docs: the only place behaviour is edited), `Fizzygum-tests/` (the SystemTest suite of screenshot-diffing
"macro" tests, plus the harness and the rigs) and `Fizzygum-builds/` (generated, never edited). Read
`/Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md` first, then `Fizzygum/CLAUDE.md`. Every build and test goes
through `/Users/davidedellacasa/code/Fizzygum-all/fg` (run it bare for its usage). There are two renderers: the
native canvas (production) and SWCanvas, a software renderer with no anti-aliasing that the test suite runs on,
at device pixel ratio (dpr) 1 and 2.

The **apps** are "Makers": a window whose content is a document of one kind, with that kind's toolbar docked on
it. Docs (`DocumentWdgt`), Sheets (`SpreadsheetWdgt`), Slides (`SlideWdgt`), Dashboards, Patch programming, and
Draw (`ImageWdgt`, called "Drawings Maker" in the UI).

### 0.2 What Draw is today, and why it is like that

Draw was deliberately kept tiny so that it could demonstrate one thing: **a person can open a paint tool's code
from the tool itself, change it, and paint with the change at once.** Four tools (pencil, brush, toothpaste,
eraser), black ink only, one size, no undo, no shapes, no fill, no text, no colour choice. Each tool's cell wears
a corner "edit mark" (a small pencil triangle) that opens the tool's code in the inspector.

The owner asked (2026-12-02) for "a basic but proper paint app, at a similar level to the other apps", keeping
the hacking trick but making it unintrusive.

### 0.3 The critical reframes (read these before anything else)

1. **The "change behaviour" opener already exists.** Every paint tool's context menu already has an "Edit code"
   row (`Widget._addEditCodeMenuEntry`, offered when the widget answers `_memberToEdit`). The corner mark is a
   second opener for the same action, added by ONE line (`PaintToolbarWdgt._toolbarItems`:
   `new EditableMarkWdgt tool for tool in @_tools()`). Removing the marks keeps the trick whole.
2. **Thin editable recipes over a thick surface vocabulary.** Today a tool is raw canvas code in a string, so
   every real feature (joined strokes, fill, shape preview, undo capture) would make the strings long, and no gate
   reads code inside a string. Instead, the heavy work becomes ordinary class methods of the paint surface (the
   "glass", `CanvasGlassTopWdgt`), which the gates check, and a tool stays a short recipe a person can read and
   change: `@segment @previousPoint(), pos, @ink(), @penSize()`.
3. **An edit makes a variant; it never changes what a name means.** Today an edit of "pencil" replaces the
   person's pencil everywhere, and the standard pencil is lost. Instead, editing a standard tool makes "pencil 2",
   a new tool of the person's, shown as a new cell beside the standard ones. "pencil" always means the standard
   pencil, for every holder and every person.
4. **K2 changes where a drawing is SHOWN, not what a drawing IS.** A drawing already has a pixel grid of its own,
   fixed at its first paint (`StretchableCanvasWdgt.extentWhenCanvasGotDirty`), and a saved drawing already
   carries its pixel ratio and is resampled at load (§1.1). What makes it stretch is its container. So K2 is:
   in its Maker, today's page (container, canvas, glass) stands at its own size inside a scrolling pane. The
   page, its pixel model and its behaviour anywhere else are untouched (measured: spike S1, §6).
5. **Undo is four verbs and one resolver.** `undo`, `redo`, `canUndo`, `canRedo`, answered by whatever is being
   edited (a caret, for the text it edits; a drawing), found by ONE question the Undo cell, the Redo cell and the
   keys all ask (`WorldWdgt.undoSubject`). Nothing about it is paint's.

### 0.4 Mandate

Transform Draw into a basic proper paint app (§4) while keeping the hacking trick whole and unintrusive, by
composing Fizzygum's existing patterns rather than adding parallel mechanisms (§3.1 names each pattern and what
composes it). Where the target needs a mechanism that does not exist, build it GENERAL, in the home where another
app would look for it: the undo protocol, a toolbar whose roster is keyed, a Maker that declares several
toolbars, a holder's choices keyed by piece, the pending stamp, one seeded random source, a window's own subject
for its tools. Delete what the change makes redundant, in the unit that makes it so (the edit mark classes and
their Theme roles, the toothpaste tool, the person's override table, the stock strings' home on the toolbar, the
plots' own seeded random). Not a survey: every unit ends in working, tested, documented product.

### 0.5 The owner's decisions

D1 to D12 were made on 2026-12-02 before the draft; D13 to D16 on the same day, asked by the review with real-build
pictures (`Fizzygum-tests/.scratch/paint-app/review/index.html`). **All are made. Do not reopen them.**

| # | Decision |
|---|---|
| D1 | **One app (P2).** The new Draw replaces the old one. Every tool's code is editable through its "Edit code" menu row. The corner edit marks go, in every mode (not even in edit or dev mode). No separate "hackable paint" app. |
| D2 | **Tool set (R):** 14 cells in a two-column toolbox: Undo, Redo, Pencil, Brush, Spray, Eraser, Fill, Colour picker, Line, Text, Rectangle, Ellipse, Filled rectangle, Filled ellipse. Filled and hollow shapes are separate tools (as in MacPaint), so no per-tool options are needed. Toothpaste goes. Left out of the basic set: selection, zoom, curves, polygons, layers, patterns. |
| D3 | **The holder holds a tray (T1):** tool, ink and size, where today it holds only the tool. One ink, no foreground/background pair (a finger has no right-click). |
| D4 | **A colour band (T4) docked at the BOTTOM**, two rows deep (as MS Paint), beside the toolbox on the left. About 12 colour cells of 44 px, a "More colours…" cell, and 3 size cells drawn as dots in the current ink, which double as the current-colour well. |
| D5 | **K2:** the drawing has its own pixel size, shown 1:1 in Draw with a margin around it, scrolling when the window is smaller, changed by a "Canvas size…" menu row. It no longer stretches with the window. |
| D6 | **Undo A:** one history per drawing. Undo and Redo are property tools acting on the editor focus. Docked, they act on the focus while it is inside their window, else on their window's drawing (a tap on a drawing paints, so "touch it to focus it" is wrong). Cmd/Ctrl-Z works on the drawing that is the editor focus. |
| D7 | **Undo S2:** a step stores only the rectangle the stroke touched (a full-image copy taken at press, cropped at release). Replay was ruled out: tools are editable code, so replaying old strokes with edited code would repaint them differently. |
| D8 | **The text tool is in this arc**, built on the "pending stamp" (§4.7). |
| D9 | **Variants:** editing a tool makes a new tool beside the standard one (§4.8). The person owns variants; they reach every drawing and palette of that person and are saved with the world. |
| D10 | **A variant's cell** shows the original's icon with its number in the lower-right corner: 11 px bold, on a knockout of the colour behind it, 1 px inside the tool plate. Numbers are fixed once given and counted per original ("spray 2", "spray 3"; a copy of spray 3 is spray 4). No renaming for now. (Rendered on the real build and chosen by the owner: `Fizzygum-tests/.scratch/paint-variant-badges/review/index.html`.) |
| D11 | **Stock recipes move off the toolbar class** to the tool's own class side. |
| D12 | **K2 first** in the sequence: every tool maps pointer to pixels through the canvas, and every new paint test captures pictures, which K2 would otherwise invalidate. |
| D13 | **The colour band's cells stand colours first:** the 12 colours, then the 3 sizes, then "More colours…". At the default width the first row is exactly the palette. |
| D14 | **The Draw window opens at 680 × 640.** The 14-cell toolbox needs seven rows, so a window under about 616 px tall hides tools behind the overflow chevron (measured, §6 S4). The default drawing is 542 × 415: what that window's pane shows whole with its 16 px margin. |
| D15 | **Undo and Redo cells ship in Draw only, for now.** They are built general (§4.6) and a test proves it on text; the other Makers' toolbars get them in a follow-on (BACKLOG). |
| D16 | **With a tool taken up, a drag on the drawing paints at once**, by mouse and by finger, whether or not the drawing scrolls. A drawing larger than its window is panned by the wheel, the scroll bars, or by putting the tool down (a second tap on the active tool) and dragging. |

### 0.6 Cold-execution protocol

1. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos clean, build FRESH. If not, stop and
   ask.
2. Read this file whole. Then read `Fizzygum/docs/architecture/toolbars.md` (§1 to §5), the files named in §1 below,
   `Fizzygum/docs/architecture/lint-and-static-checks.md` §3b (how a gate finding is answered),
   `Fizzygum/docs/architecture/viewports-and-planes.md` (before U1) and `Fizzygum-tests/CLAUDE.md`.
3. Every question of §9 carries a ruling. A question the code contradicts (a fact of §1 no longer true, a ruled
   shape that does not work) is a STOP for that unit: correct the fact in place, and if the ruling falls with it,
   ask the owner.
4. Run the units of §5 in order. Each unit: research and a written prediction of its failing set, implement,
   `fg presuite` while iterating, the unit's own proofs, the pixel policy of §7, docs, then `fg gauntlet` (launched
   in the background with its log redirected, never piped), then ASK the owner before committing (standing rule),
   unless the session's prompt grants commits.
5. Never weaken a gate to pass. A class-A finding (an invariant) is fixed at its cause or the unit stops. A class-B
   finding (a convention) is met, or takes its own gate's marker with a reason a reviewer can check. A class-C
   budget (a method ceiling, a stink count) moves in the same change with a dated reason when the right shape needs
   it; the shape is never contorted for a number.
6. Recapture only the predicted set, after looking at the difference page; build first (`fg recapture --auto`
   refuses a stale build).
7. Pictures for the owner are a LOCAL html file, opened, images beside it.
8. Under an execution loop, `Fizzygum-tests/.scratch/paint-app/BRIEF.md` says HOW the loop runs and its `LEDGER.md`
   records what was done; this plan says WHAT each unit is.

---

## 1. Today's mechanism, exactly

### 1.1 The Draw window

- Two openers open it, both at a hard-coded 460 × 400: `authoring/FizzyPaintApp.coffee:12`
  (`world.openFrameWith (new ImageWdgt), (new Point 460, 400), (new Point 174, 114)`) and
  `demos/DemoMenus.coffee:70` (`createImageWdgt`, the dev menu's "Fizzypaint" row).
- `authoring/ImageWdgt.coffee`: `class ImageWdgt extends GenericPanelWdgt` (which extends `MakerDocumentWdgt`,
  a `FrameWdgt`). `colloquialName` "Drawings Maker". `representativeIcon` `SprayCanIconWdgt`.
  `_buildToolbar: -> new PaintToolbarWdgt`. `_makeStartingPayload` builds
  `StretchableWidgetContainerWdgt` → `StretchableCanvasWdgt` (the painting) → `CanvasGlassTopWdgt` (the glass,
  `overlayCanvas.underlyingCanvasWdgt = mainCanvas`), and disables drops on the container and the glass.
  `_buildDockedToolbarNoSettle` arms `'pencil'` on itself if nothing is armed ("born painting").
- `authoring/GenericPanelWdgt.coffee`: `hasStartingContentBeenChangedByUser: -> @contents?.ratio?` (what a close
  asks before offering to save, `MakerDocumentWdgt._closeFromFrameBarWhenSaveOrAsk`). It reads the frame's content
  as the ratio container. `FrameWdgt.isInEditMode: -> @contents.isInEditMode()`. `authoring/DocumentWdgt.coffee`
  is the one Maker whose payload is a viewport today (`DocumentViewportWdgt`, a `ViewportWdgt` subclass that names
  its pane's fill and stroke through `_defaultPaneFill` and `_surfaceStroke`).
- `authoring/StretchableCanvasWdgt.coffee` (extends `CanvasWdgt`, a `PanelWdgt`): the painting lives in
  `behindTheScenesBackBuffer`, a canvas of `extent × ceilPixelRatio` physical pixels created at the first layout.
  `getContextForPainting` (line 128) is the one funnel every painter uses: it marks the widget changed, and at the
  FIRST paint it crystallises the aspect ratio on the container (`@parent.setRatio`, only when the parent offers
  it) and records `extentWhenCanvasGotDirty`; every later call scales the context by
  `extentWhenCanvasGotDirty / current extent`. So the painting's grid is fixed at the first stroke, and a later
  resize of its box rescales the picture (blurry when enlarged). `_paintImage` (line 223) draws a picture into
  the painting. `stampsDroppedWidgets: -> true` (line 276) and `_reactToChildDropped` (line 305) paint a dropped
  widget's `fullImage(forceShadow: true)` into the painting and hand the widget back to the world.
  ⚠ Its `_reLayout` gives EVERY child its own bounds (each child that is no handle or caret moved to its top left with
  `_applyMoveTo`, carrying the child's children, then `_applyGrantedBounds @bounds`): a widget added to the canvas is
  stretched over the whole drawing at the next layout (measured, §6 S5). `clear` and `drawLine` throw "not implemented yet".
- `authoring/StretchableWidgetContainerWdgt.coffee`: keeps its content's ratio once crystallised (letterboxes it
  in `_layOutOwnContents`), answers the window-page roles (`wantsWindowPageGutter`, `standsInWindowPageGutter`,
  `receiverOfDropsAroundMe`, `dropReceiverForPointsOnMyBody`), coordinates edit mode for its children and tells
  its PARENT when the mode flips (`@parent?.showEditModeInBar?()`).
- **A saved drawing keeps its pixels and its pixel ratio.** The canvas is saved as a `$Canvas` record
  (`w`, `h`, `pr`, `data`, a PNG data URL), and the deserializer RESAMPLES it to the loading page's ratio
  (`serialization/`, documented in `docs/architecture/serialization-duplication-reference.md`). A drawing made at
  one dpr and loaded at another keeps its logical size and its look.

### 1.2 The tools

- **Stock code** is strings on the toolbar's CLASS side: `PaintToolbarWdgt.PENCIL_TOOL` (line 55), `BRUSH_TOOL`,
  `TOOTHPASTE_TOOL`, `ERASER_TOOL` (line 327), each a record `member name → CoffeeScript source`. The pencil's
  `applyToolAt` clears the glass, and on a left press stamps a 4×4 black rect at the pointer into
  `@underlyingCanvasWdgt.getContextForPainting()`; on hover it outlines the rect in red on the glass. Strokes are
  stamps at each pointer move, so a fast stroke has gaps. Each stock `applyToolAt` reads
  `@backBuffer.canvasContext` raw, so a hover that reaches a glass never painted yet throws (seen in spike S1 when
  a window was built under a resting pointer). `PaintToolbarWdgt.stockToolMembers` (line 385) maps a key to its
  record; `_tools` (line 394) builds the four cells.
- **The person's edits**: `User.drawingToolOverrides` (`User.coffee:50`), key → record, written by
  `User.overrideDrawingTool` (line 99), replaced wholesale by a world load (`replaceDrawingToolOverrides`, line
  115), saved with the world in the person's record (`Serializer._userRecord`, `serialization/Serializer.coffee:249`).
  Each write announces the person (`world.dataflow?.markNonValueChange @`).
- **The edited object**: `DrawingTool.of key` (`authoring/DrawingTool.coffee`) makes one `DrawingTool` per key per
  person, kept in `User.drawingTools`, built from the person's edit, else the stock record. It is edited in the
  inspector (members are the tool) but never runs. `DrawingToolBase` (`authoring/DrawingToolBase.coffee`) holds the
  instance edit protocol: `injectProperty`, add/duplicate/rename/remove twins, `sourceChanged` (line 156, writes the
  person's table), `memberCode`, `_takeMembersFrom` (line 201), `_standInFor` (a member whose text cannot be made
  stands in as a do-nothing function keeping its text). `@nameTheSurfaceAnswers` (line 133) refuses a member name
  the glass already answers.
- **Where it runs**: the glass compiles the tool's members onto ITSELF at use. `CanvasGlassTopWdgt.hoverMoved` /
  `pressMoved` → `_applyToolInReach` (line 86) → `_takeUpToolInReach` (line 106: compares the tool's `memberCode`
  string with the one it took up; on a change removes its old members and injects the new) → `@applyToolAt? pos,
  mouseButton`. `@` inside tool code is the glass. `_toolInReach` (line 130) answers none in view mode, else
  `DrawingTool.of` of the holder's armed key. `_toolHolder` (line 139): the nearest window whose content the glass
  stands in and that wears drawing tools (`ToolbarWdgt.wearsDrawingTools`), else the person.
- **The holders**: a window (`FrameWdgt.armedDrawingTool`, line 87; `armDrawingTool`, line 1867) or the person
  (`User.armedDrawingTool: 'pencil'`, line 40; `armDrawingTool`, line 81, idempotent, announcing). Both answer the
  same pair. `ToolbarWdgt.holdsDrawingTools` (`app-kit/ToolbarWdgt.coffee:203`) says whether a toolbar's cells are
  drawing tools; `@wearsDrawingTools` (line 209) asks a window's docked payloads. `noteDockedOn` /
  `noteUndockedFrom` (lines 269, 281) transfer the armed tool when a palette docks or undocks.
- **The button**: `CodeInjectingSimpleRectangularButtonWdgt` (`authoring/`) holds only `drawingToolKey`. `_holder`
  (line 91) = `ToolbarWdgt.hostWindowOf(@) ? world.user`. `isActiveTool` (line 96): the holder holds my key.
  `activated` (line 109) arms my key on the holder (a second tap puts it down). `_memberToEdit` (line 120) →
  `{subject: DrawingTool.of(key), member: "applyToolAt"}`.
- **Events a tool member can take**: the pointer sends `pressBegan`, `pressMoved`, `pressEnded`,
  `pressCancelled`, `hoverEntered`, `hoverMoved`, `hoverExited` (`ActivePointerWdgt.coffee`). The glass answers
  `hoverMoved`, `pressMoved`, `hoverExited`, and `Widget` answers `pressBegan`, so a tool member may NOT take those
  names. `pressEnded` is free (the toothpaste uses it). So today **a tool cannot hear its stroke begin**, and
  nothing answers a cancelled press.

### 1.3 The edit opener

- `Widget._addEditCodeMenuEntry` (`basic-widgets/Widget.coffee:5416`), added when `_memberToEdit?()?` answers;
  action `inspectMemberToEdit` (line 5099), which opens the inspector on that member. Only the paint tool button
  defines `_memberToEdit` today. The opener is general: any widget that answers `_memberToEdit` gets the row.
- `authoring/EditableMarkWdgt.coffee` (extends `UpperRightTriangleIconicButtonWdgt`): `activated: ->
  @parent?.inspectMemberToEdit()`. Only `PaintToolbarWdgt._toolbarItems` (line 369) creates it, and it is the only
  subclass of `UpperRightTriangleIconicButtonWdgt`. The Theme roles `editMarkFill`, `editMarkHoverFill`,
  `editMarkPressFill`, `editMarkInk` (`Theme.coffee:494`) are read by that class alone.
  (`UpperRightTriangleWdgt` and `UpperRightTriangleAppearance` are another family: `ModifiedTextTriangleAnnotationWdgt`
  uses them.)

### 1.4 The toolbar kit (`app-kit/ToolbarWdgt.coffee`, doc `docs/architecture/toolbars.md`)

- A toolbar is a `ViewportWdgt` around a `ToolPanelWdgt` grid of 44 px cells (`Theme.toolThumbnailSize`), each
  face in a 32 px mark box (a cell is a `GlassBoxBottomWdgt`, `src/GlassBoxBottomWdgt.coffee`). `depthInCells`
  (paint: 2) is the number of columns when docked on a side, rows when docked across the top or bottom. Cells fill
  a row from the left, then the next row. `dockSide` (default `'left'`). An overflow chevron takes what doesn't fit.
- A subclass is an ITEM LIST: `_toolbarItems` returns its items, built ONCE. `noteToolStatesChanged` (line 224)
  re-derives the cells' looks (active, hovered), not the item list. Every toolbar subscribes to the world and to
  the person (`_subscribeToWhatMyToolsShow`: two dataflow edges, the world's with `action: "noteToolStatesChanged"`,
  the person's with `"notePersonsDrawingChoicesOrToolsChanged"`, which reconciles a keyed roster first: U7), so it
  re-reads on every announce either makes.
- The grid itself takes cells added and removed at run time, docked or floating (measured, §6 S4): people already
  drop widgets into a toolbar.
- A Maker declares ONE toolbar through `_buildToolbar` (six implementors: `SpreadsheetWdgt`, `ImageWdgt`,
  `DashboardWdgt`, `SlideWdgt`, `DocumentWdgt`, `PatchProgrammingWdgt`); `FrameWdgt._buildDockedToolbarNoSettle`
  (line 1885) wraps it in a band frame and docks it at `toolbar.dockSide`, marking it `broughtByContent`. A side can
  hold several bands (built 2026-11-24). The frame's "Toolbar" menu row is offered while no band the content
  brought is docked (`_bandsMyContentBrought().length is 0`).
- "Who does a toolbar work for": docked, its host window; floating (or inside a window as content), the person
  (`ToolbarWdgt.hostWindowOf`, line 195).
- Tool KINDS (toolbars.md §3): Mode (paint tools: set on the holder), Property (act on the editor focus), Creator
  (place a widget), Subject-less.

### 1.5 Property tools and the editor focus

- `world.editorFocusWdgt`, written only by `WorldWdgt._setEditorFocusNoSettle` (line 1939), set by the pointer on
  any press not excluded from focus tracking (a press in a toolbar or menu neither takes nor clears it, and does
  not end a live edit). A widget answering `focusesAsAWhole` (the spreadsheet) takes the focus for any press
  inside it, and a whole focus shows no selection ring (`WorldWdgt.coffee:2117`).
- `WorldWdgt.editableEditorFocus(hostWindow)` (line 2035): the focus, unless it is in view-mode content or not on
  screen; with a host, only while the host's content is it or contains it. `editorStyleSubject(hostWindow)`
  (line 2051): what the focus hands the tools, `focus?.textStyleSubject?() ? focus` (a spreadsheet hands over its
  selected cell's style).
- What moves a tool's answer is ANNOUNCED on the world (`world.dataflow?.markNonValueChange world`): a new focus,
  `noteStyleChanged aWdgt` (when `aWdgt` is the focus or inside the widget focused as a whole that is the focus), `noteEditModeChanged` (every flip), and where the
  focus stands (`_keepEditingOnScreenNoSettle`, once per cycle).
- `authoring/EditorContentPropertyChangerButtonWdgt.coffee`: the family contract is a SUBJECT, a VERB, ONE REFUSAL.
  A subclass names `verb` as data; `_subjectOfferingMyVerb` (line 124) is the focus's style subject when it offers
  the verb (a tool with a second kind of subject resolves it there too: `AlignButtonWdgt`); `hasSomethingToActOn`
  (line 137) dims the cell when there is none; `activated` (line 143) refuses with no subject, else `_actOn`
  (line 155: calls the verb). Example: `BoldButtonWdgt` (`verb: "toggleWeight"`, implemented by
  `StringWdgt.toggleWeight` and `SheetCellStyle.toggleWeight`). The family lives in the `authoring` part;
  `app-kit` is the base layer `authoring` requires, so a class in `app-kit` cannot derive from it.

### 1.6 The keyboard

- A keydown goes to every member of `world.keyboardEventsReceivers` (`WorldWdgt.coffee:495`;
  `events-input/KeydownInputEvent.coffee` calls `processKeyDown` on a snapshot of the set): the caret (added at
  line 3865) and the spreadsheet, which joins at construction (`spreadsheet/SimpleSpreadsheetWdgt.coffee:225`) and
  acts only while `_keysAreMine` (line 980): `world.editorFocusWdgt is @ and not world.caret? and` it shows on
  screen. The browser's own default is kept off a key some receiver acts on as a COMMAND
  (`BrowserInputBridge._aKeyboardReceiverActsOnAsCommand`, asking each receiver `actsOnKeyAsCommand`).
- The undo and redo chords are caret verbs: `CaretWdgt.chordVerbs` (`basic-widgets/CaretWdgt.coffee:139`, per
  keyboard family: `"Meta+z": "undo"` on a Mac, `"Ctrl+z"` / `"Ctrl+y"` on a PC), `CaretWdgt.chordOf` (line 165),
  `CaretWdgt.verbFor`. Shift with the undo chord redoes (`CaretWdgt.undo`, line 659).

### 1.7 Undo today: text only

- Each `StringWdgt` keeps `undoHistory` / `redoHistory` (arrays of immutable `TextEditingState`), from
  construction (`StringWdgt.coffee:319`). `pushUndoState` (line 516), `popUndoState`, `popRedoState`,
  `forgetUndoHistory` (line 589; the sheet's formula bar calls it at each edit). The CARET drives it
  (`CaretWdgt.undo` / `redo`, line 659, which need the caret to restore text, cursor and selection), by keys only.
  There is no Undo button anywhere, and no undo for anything but text being edited: no undo for sheet operations,
  slides, window moves or drawings.

### 1.8 Stamping and cold glyphs

- A drop on a drawing stamps the widget (§1.1). A stamp keeps its pixels for good, so the hand HOLDS an event
  whose drop would stamp text whose SWCanvas glyph atlas is not loaded yet:
  `InputEvent.waitsBeforeProcessing` → `ActivePointerWdgt.landingWouldBakeColdText(pointerEvent)` (line 420), which
  resolves the landing target at the event's point, asks it `stampsDroppedWidgets?()`, and asks the one trial
  (`_wouldBakeColdText`, line 463: it paints the payload, `payload.fullImage noShadow: true`, and answers
  `world.anyTextDirty() and window.swCanvasAnyDrewColdGlyphs payload.allChildrenBottomToTop()`) (the "held drop"; test
  `SystemTest_macroColdTextDroppedOnADrawingStampsItsLetters`).
- `fullImage()` and `fullImage(forceShadow: true)` are 2 px larger than `fullImage(noShadow: true)` and carry the
  widget's shadow (measured on a text, §6 S5).

### 1.9 Prompts a menu row can open

- `Widget.prompt(msg, target, callback, opts)` opens a `NumberPromptWdgt` (when `opts.ceilingNum?` or a slider is
  asked) else a `TextPromptWdgt`. `Widget.pickColor` (`basic-widgets/Widget.coffee:5082`) opens `ColorPromptWdgt`
  (a prompt whose value editor is a `ColorPickerWdgt`). The sheet's fill tool
  (`authoring/FillColorButtonWdgt.coffee`, face `PaintBucketIconAppearance`) reaches it through
  `SheetCellStyle.pickFillColor` → `@sheet.pickFillFor`. No prompt takes two fields.
- `basic-widgets/BackBuffer.coffee:114` `pixelColorAt` reads a pixel as a `Color`.
- `fg menusweep` clicks every menu row of every class that defines `addWidgetSpecificMenuEntries` (a class not
  swept fails as `MENU_CONTRIBUTOR_UNSWEPT`), presses every prompt's OK, and proves each row's `opensSubmenu` flag.

### 1.10 Determinism

- The suite compares pictures byte for byte. Paint is a function of the event stream, never of timers or frame
  counts (`Fizzygum-tests/DETERMINISM.md`). `Math.random` is a gated stink (`math-random`); the only seeded source
  is `GraphsPlotsChartsWdgt.seededRandom` (`graphs-plots-charts/GraphsPlotsChartsWdgt.coffee:38`), built on
  `Math.sin`, a member of one plots class (read by that class, `ExampleBarPlotWdgt` and `ExampleFunctionPlotWdgt`).
- SWCanvas has no anti-aliasing; the native canvas does. A flood fill on native meets anti-aliased edges.

### 1.11 Gates that touch paint

- No gate COMPILES the code inside the stock tool strings: the syntax gate
  (`buildSystem/check-coffee-syntax.js`) compiles `.coffee` class members, and a string member is a string, so a
  parse error in a stock tool shows only when a person takes the tool up. The dead-method gate does see what a
  tool string calls: its reader (`buildSystem/lib/method-references.js`) reads strings as code ("because this
  codebase keeps code in strings (macro sources, tool-code blurbs…)"), so a method reached only from tool text
  counts as reached. The unresolved-sends gate does not: it reads calls off code with string contents blanked
  (macro sources are its one exception, through `buildSystem/lib/macro-sources.js`), and paren calls only.
- `buildSystem/check-stinks.js`, stink `raw-chrome-color`: four sanctioned entries name
  `authoring/PaintToolbarWdgt.coffee` members `@PENCIL_TOOL` (3), `@BRUSH_TOOL` (3), `@TOOTHPASTE_TOOL` (5),
  `@ERASER_TOOL` (3), "a paint tool's members' source text, which the user reads and edits: content". An entry
  fails once its member holds a different count, so moving or editing those strings means editing these entries.
- `buildSystem/check-part-edges.js` fails a reference from one part into a part it does not require.
  `PaintBucketIconWdgt` and `TextIconWdgt` live in `src/demos-icons/` (the dev-only `demos` part), though their
  appearances are in `src/authoring-icons/`: the paint toolbox (part `authoring`) cannot name them where they are.
  Unit UI moves them beside their appearances.

### 1.12 Tests that touch paint

33 SystemTests name a paint identifier (grep of `Fizzygum-tests/tests` for
`PaintToolbarWdgt|toothpaste|DrawingTool|EditableMark|ImageWdgt|Drawings Maker|armDrawingTool|CanvasGlassTop|StretchableCanvas`,
2026-12-02). Among them: `macroPencilPaintsStrokeOnLeftDrag`, `macroPaletteDockUndockKeepsTheTool`,
`macroTwoDrawingsKeepTheirOwnTools`, `macroDrawingToolReachesEveryDrawingOfItsHolder`,
`macroEditMarkAndMenuRowOpenTheSameMember`, `macroToolCodeSaveRefusesCodeThatDoesNotCompile`,
`macroToolMemberThatCannotBeMadeErrsOnce`, `macroColdTextDroppedOnADrawingStampsItsLetters`,
`macroViewModeBareDrawingTakesNoPaint`, `macroDrawingsMakerReEnableEditing`, `macroToolbarBandIsAsDeepAsAStrip`,
`macroToolbarDocksAtTheDepthItFloatsAt`, `macroOverflowRowPicturesTheWholeTool`, `macroSuperToolbarOpensEveryToolbar`.
A grep finds the tests that NAME paint, not the tests whose pictures SHOW it: the predicted set of a unit is
MEASURED, by running the suite under a stand-in of the unit's change (§7.2 holds the two measured for this plan).
Other readers of the names this plan changes, outside `tests/`: `Fizzygum-tests/scripts/staleness-census.js`,
`serialization-roundtrip-headless.js` and `lib/serialization-expectations.js` (they name the edit mark),
`src/macros/MACRO-PATTERNS.md`, `src/macros/CLAUDE.md`, `buildSystem/parts.json` (a comment),
`docs/architecture/visual-design-system.md` (the edit mark's roles).

### 1.13 The press, and the touch grammar

- `Widget.pressBegan` states whether the press goes on: "answer true to pass it to my parent, false to keep it
  here". Every receiver of a press is told exactly one ending, `pressEnded` or `pressCancelled`.
- A touch press means mouse semantics at once if an ancestor answers `ownsDragsStartingOnMe`, or if no ancestor
  `claimsPlainDragsForScrolling`; else the finger must hold first (`ActivePointerWdgt._touchPressArmsAtOnce`). A
  `ViewportWdgt` claims plain drags while it scrolls by float-dragging and is scrollable now.
- Raw pointer reads are banned by a gate: a widget consumes the mapped `pos` its handler is handed, or
  `screenPointToMyPlane`.

### 1.14 Viewports

- `new ViewportWdgt` builds a `ScrolledPaneWdgt` plane. `setContents(aWdgt, extraPadding)` puts a widget into the
  plane at `planeMargin + extraPadding`; a loose content keeps its extent, and the pane scrolls when the content
  is larger. The scroll offset is a paint-time translation. A subclass names its pane's look through
  `_defaultPaneFill` and `_surfaceStroke` (`DocumentViewportWdgt` does).

### 1.15 Text editing

- `StringWdgt.edit` edits inline only when `@alwaysEditsInline` or the text is not cropped to fit; else it opens a
  pop-out prompt. `sizeToTextAndDisableFitting()` makes a text hug its content and re-hug as it changes.
  `TextWdgt.enterKeyAccepts: -> false` (Enter is a new line). `CaretWdgt.cancel` (Esc) ends the edit and escalates
  `cancel` from the text upward (`target.escalateEvent 'cancel'`); `accept` escalates `accept`. The world tells a
  text nothing when its edit ends another way (`WorldWdgt._stopEditingTearingCaretDownWith`).

---

## 2. Why it is shaped this way

- **Tools as strings, compiled on the glass**: the original demo injected code into the canvas (hence the class
  name `CodeInjecting…`). The November 2026 inspector work (`docs/plans/inspector-overhaul-plan.md`) made a tool an
  object a person edits in the inspector (`DrawingTool`), kept each member as source text (what the person's
  record saves and the glass compiles), and moved edits to the person so that every palette and every drawing
  agree on what a key means.
- **Holders hold a key, not a tool object, and a surface takes its tool up when it is used**: the toolbar arc
  (`docs/archive/docked-and-floating-toolbars-plan.md`) started from a drawing that painted with the previous tool
  while every palette showed the new one. Its answer: the fact lives on the holder, a cell pushes nothing onto a
  drawing, a surface reads its nearest holder at use. A holder's fact outlives every palette that shows it, and a
  key serialises trivially.
- **The stretchable canvas**: the image widget was designed to sit in documents and stacks and keep its look when
  resized; painting was its edit mode ("the paint program and the image widget use the same editing pattern as the
  text editor and the text widget", `ImageWdgt` header).

Those reasons still hold, and the plan keeps them: recipes stay text, edits stay the person's, holders keep
holding keys and surfaces keep reading them at use, a drawing placed in a document still stretches. What changes
is the SIZE of what is text (thin recipes), what an edit does (variant, not override), what a holder holds (a tray)
and how a drawing is shown in its own Maker (at its own size).

## 3. The distilled argument

- A proper paint app needs a dozen tools, colours, sizes, undo and text. Written the current way (each tool raw
  canvas code in a string), that is several hundred lines no gate reads, and each tool reinvents segment drawing,
  preview and undo capture. Moving the shared work into the surface's class gives one checked implementation and
  short recipes. The recipes stay the hackable part, so the trick survives and gets better: a person edits a few
  readable lines, not eighty.
- Fizzygum already has the patterns this needs, each built for another app. The plan composes them (§3.1), and
  each mechanism it adds is built where another app would use it.
- Variants fix the one conceptual flaw of today's editing (a name whose meaning changes under the person's feet)
  and make the trick safer: the standard tool is never lost.

### 3.1 The patterns, and what composes them

**Existing patterns (each has one home today):**

| Id | Pattern | Home |
|---|---|---|
| P1 | A HOLDER holds a choice; a band works for its host window, else for the person; docking transfers | `FrameWdgt.armDrawingTool`, `User.armDrawingTool`, `ToolbarWdgt.hostWindowOf`, `noteDockedOn` |
| P2 | A CHOICE CELL is active while its holder holds its value | `CodeInjectingSimpleRectangularButtonWdgt.isActiveTool` |
| P3 | A PROPERTY TOOL: a subject, a verb, one refusal, dimmed with nothing to act on | `EditorContentPropertyChangerButtonWdgt` |
| P4 | The EDITOR FOCUS, a whole focus, and the subject it hands over | `WorldWdgt.editableEditorFocus`, `focusesAsAWhole`, `textStyleSubject` |
| P5 | KEYS go to receivers; chords are ONE table per keyboard family | `world.keyboardEventsReceivers`, `CaretWdgt.chordVerbs` |
| P6 | The STAMP: a widget's picture painted into a drawing, held while its text is cold | `StretchableCanvasWdgt._reactToChildDropped`, `ActivePointerWdgt.landingWouldBakeColdText` |
| P7 | A RECIPE: a tool is a keyed record of source text, compiled onto the surface at use, edited as an object | `DrawingTool`, `DrawingToolBase`, `Widget._memberToEdit` → "Edit code" |
| P8 | The PERSON'S RECORD, saved with the world, announced on change | `User`, `Serializer._userRecord`, `markNonValueChange` |
| P9 | The TOOLBAR KIT: an item list in a 44 px grid, bands, docking, overflow | `ToolbarWdgt`, `ToolPanelWdgt`, `FrameWdgt` docks |
| P10 | A face is an ICON; wording is TYPED from the glyph atlases | `IconAppearance`, `TypedFaceIconAppearance` |
| P11 | A menu row opens a PROMPT | `Widget.prompt`, `Widget.pickColor` |
| P12 | A SCROLLING PANE around a content, and the touch grammar | `ViewportWdgt`, `ownsDragsStartingOnMe` |
| P13 | The PRESS lifecycle: began, moved, one ending | `Widget.pressBegan`, `pressEnded`, `pressCancelled` |
| P14 | ONE painting funnel, one saved record | `StretchableCanvasWdgt.getContextForPainting`, `$Canvas` |

**New mechanisms (each general, each justified):**

| Id | Mechanism | Generalises | Why new, and who else can use it |
|---|---|---|---|
| N1 | The UNDO PROTOCOL: `undo`, `redo`, `canUndo`, `canRedo`; `WorldWdgt.undoSubject(hostWindow)`; one key route | P3, P4, P5 | Undo exists only inside the caret. Any widget that answers the four verbs gets the cells and the keys: sheets' operations, slides. |
| N2 | A HOLDER'S CHOICES keyed by piece (`tool`, `ink`, `sizeStep`), one read, one write, one transfer rule | P1, P2 | Today the pair is spelled for the tool alone. Keyed, the same cell rule and the same transfer serve any choice a band offers. |
| N3 | A WINDOW'S OWN SUBJECT for its tools when no focus is in its reach | P3, P4 | One line in `editableEditorFocus`, so every property tool has it. A window whose content is one thing names it. |
| N4 | A Maker declares SEVERAL toolbars (`_buildToolbars`) | P9 | A side already holds several bands; the Maker hook still names one. Any Maker can split its tools. |
| N5 | A KEYED toolbar roster, reconciled on an announce | P9, P8 | The grid already takes adds and removes. A favourites bar or a recent-colours row needs the same. |
| N6 | The SURFACE VOCABULARY: checked verbs a recipe calls | P7, P14 | The reframe of §0.3. |
| N7 | The PENDING STAMP: a widget held on a drawing until committed or cancelled | P6, P13 | Text now; a moved selection and a paste later. Commit IS the stamp, held by the same cold-text question. |
| N8 | `SeededRandom`, in core | — | Replaces the plots class's own generator: one source in the tree. |

**Feature × pattern** (what each feature of §4 is made of; a feature with no entry under "new" adds no mechanism):

| Feature | Existing patterns it composes | New |
|---|---|---|
| The drawing at its own size, scrolling (K2) | P12 (the pane; `ownsDragsStartingOnMe`), P13 (the glass keeps the press), P14 | — (a `DrawingViewportWdgt` in the mould of `DocumentViewportWdgt`) |
| "Canvas size…" | P11 (the text prompt), P14 | N1 (one step) |
| The 14-cell toolbox | P9, P2, P10 | N2 |
| Ink and size in the tray | P1, P8 | N2 |
| The colour band | P9, P2, P11 ("More colours…" is `Widget.pickColor`) | N2, N4 |
| Joined strokes, shapes, previews | P13, P14 | N6 |
| Fill, colour picker | P14 (`BackBuffer.pixelColorAt`), P1 (the picker writes the holder's ink) | N6 |
| Spray | P14 | N6, N8 |
| Undo and Redo cells | P3, P4 | N1, N3 |
| Cmd/Ctrl-Z | P5 | N1 |
| A widget dropped on a drawing | P6 | N1 (one step) |
| The text tool | P6, P13, P4 (the drawing hands its pending text to the text tools), the text widget and its caret | N7, N1 (typing is the caret's; the commit is one step) |
| Variants | P7, P8, P10 (the typed number) | N5 |
| The edit opener | P7 (`_memberToEdit`) | — |

### 3.2 The audit's four answers, with the evidence

1. **Is undo managed consistently across apps?** Today there is one undo (text, inside the caret, keys only), so
   nothing is inconsistent yet, and nothing is shared. The draft would have added a second, unrelated undo (a
   drawing joining the keyboard receivers with its own gate rule, beside an Undo cell with its own fallback). The
   plan now has ONE protocol (N1): the caret answers the four verbs for the text it edits (`undo` and `redo` exist,
   `CaretWdgt.coffee:659`; `canUndo` and `canRedo` are two one-line readers of `undoHistory` / `redoHistory`), a
   drawing answers them, and the cells and the keys ask the same resolver. So the Undo cell that undoes a stroke
   undoes typing in a Docs text, with no code that knows either (the test `macroFloatingUndoUndoesTypingInAText`
   proves it). What is NOT consistent, and is out of this arc (D15): Sheets, Slides and Dashboards have no undo of
   their own operations; when they answer the four verbs, the cells and the keys already reach them.
2. **Can every tool in every app be edited the same way?** The OPENER is one and already general:
   `Widget._addEditCodeMenuEntry` offers "Edit code" to any widget that answers `_memberToEdit`
   (`Widget.coffee:5416`). What a tool's code IS differs. A paint tool is a recipe (P7): text the person owns,
   keyed, compiled at use, so it can have variants. A property tool's act is class code (`BoldButtonWdgt` names
   `verb: "toggleWeight"`, implemented by `StringWdgt`), edited in the code browser for the whole world. Letting a
   property tool answer `_memberToEdit` with its own `_actOn` would work today, but as a per-widget edit of one
   button in one toolbar: the edit scope the owner rejected for paint (§8, "the window"). Making every tool a
   person's recipe is a redesign of the property family, not a by-product of this arc. Ruled: paint only (§9 O4),
   filed in BACKLOG, and nothing here blocks it: the variant record (§4.8) holds nothing paint-specific.
3. **Are code paths shared wherever they can be?** After the review, yes, at each seat the draft had doubled:
   - colour: "More colours…" calls `Widget.pickColor`, the funnel of every widget's "Color…" row and the sheet's fill;
   - stamping: ONE verb on the canvas (`stampPictureOf`), called by the drop path, by the text commit and by a
     recipe's `@stamp`; one cold-text question for all three (§4.7);
   - choice cells: ONE rule, "active while my holder holds my value for my piece" (N2), for tools, inks and sizes;
     one transfer rule on docking, by piece;
   - randomness: ONE `SeededRandom`; the plots class's generator is deleted onto it (§5 U5);
   - chords: ONE table, `CaretWdgt.chordVerbs`, read by the caret and by the world's undo route; the Shift rule
     is read in one place (§4.6);
   - prompts: "Canvas size…" is the existing text prompt, not a new two-field prompt;
   - the pixel model: the house one (§0.3 reframe 4), not a second grid.
4. **Is the hacking spirit preserved, and at least as good?** Preserved: every paint tool keeps "Edit code", the
   edited thing is still a tool object in the inspector, a Save still paints at the next stroke. Better: a recipe
   is a few lines; a broken edit can no longer lose the standard tool (variants); two versions can be kept side by
   side. Worse unless answered: with thin recipes the interesting code is the VERBS, and a tool object's inherited
   members are the edit protocol, not the glass's verbs, so a person would not find them. Answer (§4.9): each
   stock recipe opens with a comment line naming the verbs it uses, the verbs carry one method category in the
   glass's class, and a tool cell's menu has a "Paint verbs" row that opens the code browser there. The acceptance
   test of the vocabulary is §10.2: six of its variants are written as a SystemTest, each in a few lines (§5 U7).

---

## 4. The target

### 4.1 The window

- **Opens at 680 × 640** (D14), through ONE funnel both of today's openers call.
- **Toolbox** docked left, 2 columns × 7 rows, in this order (row by row):
  Undo | Redo, Pencil | Brush, Spray | Eraser, Fill | Picker, Line | Text, Rectangle | Ellipse,
  Filled rectangle | Filled ellipse. Then the person's variants, appended, two per row. (Undo/Redo first so
  variants grow at the end without separating the standard tools from the edit actions.) An eighth row goes behind
  the overflow chevron until the window is taller: the grid's existing rule.
- **Colour band** docked at the bottom, two rows deep, colours first (D13): the 12 colours, the 3 sizes, "More
  colours…". 16 cells. At 680 px the first row is the palette and the second the sizes and "More colours…"; in the
  narrowest window that shows everything (476 px, 8 cells per row) both rows are full.
- **The drawing** in the remaining area: today's page at its own size, 16 px inside a pane that shows the window's
  body tone, scrolling when the window is smaller. Until U3 docks the colour band, the pane at 680 × 640 is
  574 × 551 (measured on U1's build).
- Measured on the real build (§6 S4, pictures in `Fizzygum-tests/.scratch/paint-app/review/`): at 680 × 640 the
  pane is 574 × 447 and every one of the 30 cells shows. A SystemTest asserts both (§5 U3), so a theme metric
  that moves and breaks the pairing fails a test instead of shipping a chevron.

### 4.2 K2: the drawing at its own size

- **A drawing's size is its grid:** `extentWhenCanvasGotDirty`, in logical pixels, backed by
  `extent × ceilPixelRatio` physical pixels, saved as a `$Canvas` record with its ratio and resampled at load.
  This is today's model, unchanged (§0.3 reframe 4). A fresh drawing in its Maker is 542 × 415 (D14).
- **In its Maker** the payload is a `DrawingViewportWdgt` (a `ViewportWdgt`, `authoring/`), whose content is
  today's page (`StretchableWidgetContainerWdgt` → `StretchableCanvasWdgt` → `CanvasGlassTopWdgt`) as a LOOSE
  content at the drawing's extent, `Theme.drawingPaneMargin` (16) inside the pane. The page keeps its extent, so
  the canvas's scale factor is 1 and a window resize never rescales it. The pane's fill is the window body's tone
  through `_defaultPaneFill` (the role the window's page gutter shows today: find it at the gutter's paint; if no
  role fits, PARK, never a raw colour). Landed: `theme.windowBodyFill`, the window body's own colour, which its
  page gutter shows (white); the review's pictures paint the pane the desk's grey `theme.desk` (#ECECE8), set by
  hand (`Fizzygum-tests/.scratch/paint-app/spikes/layout.js:81`), so the tone is the owner's to confirm. The same
  in edit mode and in view mode: a mode flip changes neither the pane's tone nor the drawing's scale (the drawing
  moves with the pane when view mode puts the toolbox away; `macroViewModeDisengagesDocks` asserts that the pane
  moves).
- **Anywhere else** (the page picked out of its Maker into a document or a slide, a bare drawing from a menu) the
  page behaves exactly as today: its container letterboxes it at its ratio. No code of the page changes for K2.
- **The glass claims the drag** (D16): while a tool is in reach, `pressBegan` answers false (the press stays on
  the glass, so the pane does not scroll under a stroke) and `ownsDragsStartingOnMe` answers true (a finger paints
  at once). With no tool in reach (the tool put down, or view mode) the glass passes the press on as any widget
  does and owns no drag, so a drag pans.
  The wheel and the scroll bars scroll in every state. Measured in all four combinations of backend and dpr (§6 S1).
- **"Canvas size…"**: a row on the drawing's canvas's menu, offered while the drawing's page places itself (a Draw
  window's page on its pane's plane, a page bare on the desktop; not a page a stack or a window lays out, whose
  holder grants it its size) and not in view mode (`StretchableCanvasWdgt._takesADrawingSize`). Two openers
  reach it: the developer's, the canvas's row in the hierarchy menu; and, by the owner's ruling of 2026-12-02, the
  person's: in user mode a right-click (a finger's hold) on the drawing opens the canvas's own menu, titled by its
  pane's name, "drawing", holding that one row (`Widget.buildContextMenu`'s third user-mode case, a widget
  answering `_userModeMenuTitle` and `_addUserModeMenuEntries`). The row opens the existing text prompt (`Widget.prompt`) pre-filled
  with the size as `542 x 415`. It accepts two whole numbers from 1 to 2000 (the largest size the spikes
  measured: a whole copy is 16 MB at dpr 1 and 64 MB at dpr 2) separated by `x` or `×`, spaces free; anything
  else changes nothing (`setDrawingExtentFromText`, the prompt's callback). `StretchableCanvasWdgt._setDrawingExtent(extent)` regrids: a new buffer at the
  new extent, the old picture drawn at the top-left (growing adds paper right and below, shrinking crops), the
  grid and the page's extent and ratio set to it. A drawing never painted just takes the extent. It is one undo
  step that keeps the whole old picture and the old extent (§4.6).

### 4.3 The surface vocabulary (ordinary checked methods of `CanvasGlassTopWdgt`)

Every verb takes and answers points in DRAWING pixels (logical, the canvas's own plane); the glass maps the
pointer once, from the `pos` its handlers are handed. Every painting verb paints through the canvas's one funnel
(`getContextForPainting`) and reports its damage rectangle to the canvas's open undo step. All verbs carry the
method category `#: paint verbs` (§4.9). Names are fixed here; U2 may change one only for a collision, and says so.

- **Reading the tray**: `ink()` (a `Color`), `penSize()` (pixels: the recipe's own `sizes` table read at the
  holder's size step, §4.4), `paper()` (the drawing's paper colour).
- **Writing the tray**: `setInk(color)` (the picker), `armPreviousTool()` (re-arms the tool the holder held before
  this one, if any).
- **Stroke state**: `previousPoint()`, `strokeStart()`, `strokeLength()` (distance drawn so far),
  `drawingExtent()`.
- **Hooks the glass CALLS on the tool, each optional**: `strokeBegan(pos)`, `strokeMoved(pos)`, `strokeEnded(pos)`,
  `hovered(pos)`. The glass answers the pointer's own `pressBegan`, `pressMoved`, `pressEnded`, `pressCancelled`,
  `hoverMoved`, `hoverExited` and forwards (a tool member may not take those names:
  `DrawingToolBase.nameTheSurfaceAnswers`). A cancelled press calls no hook: the glass rolls the stroke back
  (§4.6) and clears the preview.
- **Painting**: `segment(from, to, ink, size)` (joined: no gap however fast the stroke; size 1 paints whole
  pixels, so native and SWCanvas agree and a fill meets hard edges), `dot(at, ink, size)`,
  `sprayAt(at, ink, radius, density)`, `fillAt(at, ink, tolerance = 64)`,
  `shape(kind, from, to, ink, size, filled)` with `kind` one of `line`, `rectangle`, `ellipse`,
  `roundedRectangle`, and `polygon(points, ink, size, filled)`, `stamp(widget, at)` (a picture of a widget, through
  the canvas's one stamp verb, §4.7), `openPendingText(at, text)` (§4.7).
- **Preview** (on the glass only, cleared at the next move and whenever a pending stamp opens):
  `previewShape(...)` and `previewPolygon(...)` with the painting twins' arguments, `previewDot(at, size)` (the
  brush outline under the pointer), `clearPreview()`. A preview on a glass with no raster yet makes the raster then
  and shows, and never throws.
- **Reading pixels**: `pixelAt(at)` (`BackBuffer.pixelColorAt` underneath).
- **Randomness**: `random()`, a float in [0, 1) from the glass's `SeededRandom` (§5 U5), reseeded at each
  `strokeBegan` from the drawing's stroke counter, so the same strokes paint the same pixels.
- **Escape hatch**: `paintContext()` hands the raw canvas context; a stroke that used it gets a whole-image undo
  step (the surface cannot know its rectangle).
- **Deliberate limit**: paint happens at pointer events only. A spray held still does not keep spraying: a timer
  or a step function would make pixels depend on the clock (§1.10).

### 4.4 The tools as recipes

Each stock tool is a record of a few short members, strings on the tool's own class side
(`DrawingTool.stockMembers key`, D11), each compiled by the build's syntax gate (§9 O9). A record's FIRST member is the one
"Edit code" opens. `sizes` is a member like any other (a three-entry list: the pixels at steps 1, 2, 3), so a
variant changes the mapping by editing it. Sketches (U2 and U5 fix the code):

| Tool | Recipe |
|---|---|
| Pencil | `strokeBegan: (pos) -> @dot pos, @ink(), 1`; `strokeMoved: (pos) -> @segment @previousPoint(), pos, @ink(), 1`; `hovered: (pos) -> @previewDot pos, 1`. |
| Brush | as Pencil at `@penSize()`; `sizes: [2, 6, 14]`. |
| Spray | `strokeBegan` and `strokeMoved: (pos) -> @sprayAt pos, @ink(), @penSize(), 12`; `sizes: [8, 16, 28]` (radii). |
| Eraser | as Brush with `@paper()` for the ink; `sizes: [6, 14, 30]`. |
| Fill | `strokeBegan: (pos) -> @fillAt pos, @ink()`. |
| Picker | `strokeBegan: (pos) -> @setInk @pixelAt pos; @armPreviousTool()`. |
| Line | `strokeMoved: (pos) -> @previewShape 'line', @strokeStart(), pos, @ink(), @penSize(), false`; `strokeEnded` paints the same with `@shape`; `sizes: [1, 3, 6]`. |
| Rectangle, Ellipse, Filled rectangle, Filled ellipse | as Line, with their kind and `filled`. Each is whole in itself (two one-line members): the repetition is the point, a person who opens one sees all of it. |
| Text | `strokeBegan: (pos) -> @openPendingText pos`; `sizes: [12, 18, 28]` (font sizes). |

The roster of keys and their icons is DATA in one place (`PaintToolbarWdgt`, which the toolbox reads); a key's
meaning (its members) is the tool's class's.

### 4.5 The tray and the colour band (T1, T4)

- **A holder's choices are keyed by PIECE** (N2). Each holder (a window, the person) holds three declared fields
  (`armedDrawingTool`, `drawingInk`, `drawingSizeStep`, plus `previousDrawingTool` kept by the tool write) behind
  ONE pair: `heldDrawingChoice(piece)` and `holdDrawingChoice(piece, value)`, with `piece` one of `"tool"`,
  `"ink"`, `"sizeStep"`. The write is idempotent and announces the holder (`markNonValueChange`), as
  `armDrawingTool` does today; today's pair is RENAMED into this one at every caller in both repos, not kept
  beside it. The person starts with pencil, black, step 2.
- **Who holds a piece**: a band works for its host window, else for the person (P1, unchanged), so a cell writes
  the piece on its toolbar's host. A surface reads each piece from the nearest window that wears a band holding
  THAT piece, else from the person: `CanvasGlassTopWdgt._toolHolder` becomes `_holderOf(piece)`,
  `ToolbarWdgt.holdsDrawingTools` becomes `drawingPiecesHeld()` (the toolbox: `["tool"]`; the colour band:
  `["ink", "sizeStep"]`; any other toolbar: none), `@wearsDrawingTools(frame)` becomes
  `@wearsDrawingPiece(frame, piece)`. Docking and undocking transfer the pieces the moving toolbar holds, by the
  rule that transfers the tool today. So a floating toolbox and a docked colour band are consistent: the tool is
  the person's, the ink is the window's, and each cell shows what it writes.
- **Choice cells** (P2, generalised): `HolderChoiceButtonWdgt` (`authoring/`) holds a `piece` and a `value`, is
  active while its holder holds that value for that piece (`Color.equals` for an ink), and writes it on a press.
  The paint tool cell becomes its subclass (piece `"tool"`; it adds the second-tap put-down, `_memberToEdit`,
  its name). `DrawingInkButtonWdgt` (face: a swatch of its colour) and `DrawingSizeButtonWdgt` (face: a dot of its
  step's nominal diameter, 4, 8 or 16 px, in its holder's CURRENT ink: the current-colour well of D4) are the
  other two. All 44 px cells, one look (the active plate).
- **The colour band** (`PaintColorsToolbarWdgt`, a `ToolbarWdgt`, `dockSide: 'bottom'`, `depthInCells: 2`):
  12 ink cells, 3 size cells, "More colours…" (D13). The palette is content data on its class side (first
  version: black, grey, red, orange, yellow, green, white, light grey, blue, purple, pink, brown; shown to the
  owner on the U3 review page), sanctioned for `raw-chrome-color` with the reason "a paint palette's values are
  content a person paints with". "More colours…" (`MoreColoursButtonWdgt`, an icon face) opens `Widget.pickColor`
  seeded with the holder's ink and writes the chosen colour as the holder's ink; it is active while the holder's
  ink is none of the twelve. It stores nothing: the size dots show the ink.
- **A Maker with several toolbars** (N4): the hook is `_buildToolbars`, answering a list (the six Makers'
  `_buildToolbar` are renamed, each answering a one-item list; `ImageWdgt` answers the toolbox and the colour
  band). `FrameWdgt._buildDockedToolbarNoSettle` docks each at its own `dockSide`. The frame's "Toolbar" row is
  offered while a declared toolbar's class is not among the bands the content brought, and brings back the
  missing ones.

### 4.6 Undo and redo (A + S2)

- **The protocol** (N1): `undo()`, `redo()`, `canUndo()`, `canRedo()`. Answered by `CaretWdgt` for the text it
  edits (the two verbs exist; the two readers are added; Shift is no argument of the protocol) and by
  `StretchableCanvasWdgt` for its picture.
- **The resolver**: `WorldWdgt.undoSubject(hostWindow)` answers the live caret when its text stands in
  `hostWindow`'s reach (or no host is given), else `@editableEditorFocus(hostWindow)` when it answers `undo`,
  else nothing.
- **A drawing is a whole focus**: `StretchableCanvasWdgt.focusesAsAWhole: -> true`, so a press anywhere on the
  drawing (the glass, a pending text) makes the CANVAS the editor focus, as a press in a sheet makes the sheet the
  focus. It hands its pending text to the text tools (`textStyleSubject: -> the glass's pending stamp`, the
  sheet's hand-over of its selected cell), so Bold from a text toolbar acts on a text being typed on a drawing.
  A whole focus shows no selection ring (§1.5): a focused drawing loses the ring it shows today.
- **A window's own subject** (N3, D6): `WorldWdgt.editableEditorFocus(hostWindow)`, when the focus is outside the
  host's reach, answers `hostWindow.subjectForToolsWithNoFocusInReach?()` under the same view-mode and on-screen
  refusals. `FrameWdgt` answers nothing; `ImageWdgt` answers its drawing. One line, so every property tool docked
  on a Draw window has the rule, and Undo needs no exception.
- **The cells**: `UndoButtonWdgt`, `RedoButtonWdgt` (`authoring/`, beside `BoldButtonWdgt`: the family's home),
  property tools with `verb: "undo"` / `"redo"` whose subject is `world.undoSubject host` when it can
  (`_subjectOfferingMyVerb` answers it only while `canUndo()` / `canRedo()`; `AlignButtonWdgt` is the precedent
  for a tool that resolves its own subject). So a cell is dimmed exactly while its press would be refused.
- **The announce**: whoever keeps a history tells the world when `canUndo` or `canRedo` FLIPS
  (`WorldWdgt.noteUndoAnswersChanged`, one `markNonValueChange` like `noteEditModeChanged`), never per step, so the
  toolbars re-read. The canvas tells it from its history; `StringWdgt` from its five history writes.
- **The keys**: ONE route. `KeydownInputEvent.processEvent`, after the receivers, hands the key to
  `WorldWdgt.processKeyDownAsFocusVerb`, which acts only when no caret was live as the event arrived: it reads
  the chord through
  `CaretWdgt.historyVerbFor` (the one place that turns a chord and Shift into `"undo"` or `"redo"`, which the
  caret's own dispatch reads too) and sends the verb to `@undoSubject()` when it can. The browser bridge asks the
  world the same question for its default (`_aKeyboardReceiverActsOnAsCommand`). The caret's own handling is
  untouched: while a caret is live, the keys are its own, as today.
- **A drawing's history** (`DrawingHistory`, a plain class owned by the canvas): in memory only (left out of
  copies and saves by the serializer's declared-field rule), gone with the drawing. Linear: a new step drops the
  redo list. Capped by bytes, 32 MB of step pixels per drawing, oldest dropped first, the newest always kept.
- **A step** (D7): `beginStep` copies the whole picture once (`getImageData`: 15 ms at 2000 × 2000 on SWCanvas,
  §6 S2); the painting verbs widen the step's damage rectangle; `endStep` keeps only that rectangle of the copy,
  or nothing if no pixel was touched; `cancelStep` puts the copy back, and on a drawing never painted the state its
  first paint set (the grid, the page's ratio, `anythingPaintedYet`). Undo saves the rectangle's current pixels
  as the redo image, then puts the old ones back. A `paintContext()` stroke keeps the whole copy. A size change
  keeps the whole old picture and extent, undone through `_setDrawingExtent`.
- **What is a step**: one press-to-release (stroke, shape, fill, spray), one committed text, one dropped widget
  stamped, one canvas size change. Not a step: choosing a tool, ink or size; editing a tool's code.
- **While a text is pending** (§4.7) and being typed, the caret is live, so Undo (cell and keys) undoes typing.
  Once committed, the next undo removes the text as one drawing step.

### 4.7 The text tool and the pending stamp

- **The pending stamp** (N7) is one protocol on the GLASS: a widget held as the glass's child (never the canvas's:
  the canvas stretches its children, §1.1), named by the declared field `pendingStamp`, until it is COMMITTED or
  CANCELLED. `holdPendingStamp(widget, at)` commits any earlier one, adds the widget, clears the preview.
  `commitPendingStamp()` stamps it and destroys it; `cancelPendingStamp()` destroys it.
- **One stamp verb**: `StretchableCanvasWdgt.stampPictureOf(widget, at, opts)` paints the widget's picture as one
  undo step. The drop path calls it with the shadow it paints today (`forceShadow: true`); a commit and a recipe's
  `@stamp` call it with `noShadow: true` (a committed text must not gain a shadow, §6 S5).
- **Commit**: a press on the glass outside the pending widget, with whatever tool is in reach, commits first, and
  then the tool acts (the text tool then opens a new one). **Cancel**: Esc while typing, through the `cancel` the
  caret already escalates from the text (the glass answers it). An edit that ends any other way (a press elsewhere
  in the world, the window collapsing) leaves the text pending: it stays a text on the drawing, a click on it
  resumes typing, and the next press on the drawing commits it. A pending stamp is an ordinary child plus a
  declared field, so it is saved, restored and duplicated as such.
- **The pending text** is a `TextWdgt` that hugs its content (`sizeToTextAndDisableFitting`, else a click opens a
  pop-out prompt, §6 S5), in the ink and at the size the tray holds when it opens (a tray change while it is
  pending does not restyle it), with a caret at once. It refuses the lift: a drag from it would carry it off and
  the drop would stamp it and leave the widget on the desktop (§6 S5). A pending stamp the person can MOVE is
  phase 2.
- **The cold-text hold, one question**: `landingWouldBakeColdText`'s trial (paint the widget's own picture, ask
  whether its text drew cold) becomes `ActivePointerWdgt._wouldBakeColdText(widget)`, asked for a carried payload
  about to land on a stamping surface (today) and for the pending stamp of the surface a press would reach (a
  press is the only commit, so a pointer-down is the only event that waits). Typing a character and clicking away
  at once therefore stamps letters, never placeholder boxes.

### 4.8 Variants

- **The model**: the person holds `drawingToolVariants`, an ordered list of `{key, basedOn, number, members}`
  ("spray 2", "spray", 2, {...}). Stock keys are immutable: `DrawingTool.of 'spray'` always makes the stock spray.
  `User.drawingToolOverrides`, its three methods and its record shape go (no serialization compatibility is owed;
  the owner's standing rule). Nothing in the record is paint's: it is a keyed recipe with an origin.
- **Making one**: "Edit code" on a standard tool opens the inspector on that tool. The FIRST Save does not write
  the standard tool: it makes the variant (next number of that family, `max + 1`), and the edited `DrawingTool`
  object BECOMES the variant's (it is re-keyed, so the open inspector goes on editing it; a fresh stock object is
  made for the standard key at its next ask). The holder the edit came from arms the new variant. Later Saves edit
  the variant in place. A Save that fails to compile makes nothing.
- **A variant's own menu**: "Edit code" (edits in place), "Duplicate tool" (a copy, next number of the family),
  "Remove this tool" (holders that held it fall back to its original).
- **The cell**: the original's icon, the number typed lower-right (D10). The number is wording, so it is TYPED
  (a glyph), in a theme font role (`Theme` fonts, like `boldToolFace`), through the typed-face drawing
  (`TypedFaceIconAppearance` shows the atlas-safe way: logical-pixel scope, sizes inside
  `SWCANVAS_MIN_FONT_SIZE`, 9). 11 px bold is the smallest that reads bold on SWCanvas (10 px bold types as thin
  as regular). The tooltip, the overflow row and the inspector title say "spray 2".
- **The toolbox shows the person's variants** (N5): a toolbar may declare a KEYED roster (`_rosterKeys`, the
  ordered keys it shows now, and `_toolbarItemFor key`); `_toolbarItems` is then the items of those keys. On every
  announce it already hears (`noteToolStatesChanged`), a keyed toolbar compares its cells' keys with
  `_rosterKeys()` and reconciles: cells whose key is gone are destroyed, new keys get cells in place, and a
  floating toolbar re-hugs its frame (`sizeToPayloadNaturalExtent`; a docked one keeps its depth and lets the
  chevron take the rest). A toolbar that declares no keys is built once, as today. The paint toolbox's keys are
  the stock roster, then the person's variants.

### 4.9 The edit opener, and finding the verbs

- `new EditableMarkWdgt …` goes from `_toolbarItems`. `EditableMarkWdgt`, `UpperRightTriangleIconicButtonWdgt`
  and the four `editMark*` Theme roles are deleted (§1.3: no other reader), with every mention §1.12 lists.
- "Edit code" stays on every paint tool cell, standard or variant, opening the tool's first member. Undo, Redo,
  ink and size cells offer none (they are not recipes).
- **Finding the verbs** (§3.2, answer 4): each stock recipe's first member opens with one comment line naming the
  verbs it uses; the vocabulary's methods carry the category `#: paint verbs`; a paint tool cell's menu has a
  "Paint verbs" row that opens the code browser on `CanvasGlassTopWdgt` at that category, through the code
  browser's existing opener (if that opener takes no category, it opens on the class and the jump is filed).

### 4.10 Icons

Existing faces: `Pencil2IconWdgt`, `BrushIconWdgt`, `EraserIconWdgt` (`authoring-icons/`), `SprayCanIconWdgt`
(`icons/`), and `PaintBucketIconWdgt` and `TextIconWdgt`, which MOVE from `demos-icons/` to `authoring-icons/`
beside their appearances (§1.11). New, nine: undo, redo, colour picker (eyedropper), line, rectangle, ellipse,
filled rectangle, filled ellipse, more colours. New icons are size-aware, made with the workspace skill
`convert-icon-size-aware`, and shown to the owner on a local review page. An icon is a control face (an ICON,
never typed); a variant's number is wording (TYPED). The faces on the review page of 2026-12-02 are the probe's
placeholders, not designs.

---

## 5. Units

Each unit: a working, tested, documented state; `fg gauntlet` green; the owner asked before commit (unless
granted). Tests are macro SystemTests (`Fizzygum-tests/CLAUDE.md`, the `/author-macro-test` skill), at least one
new test per behaviour, expected values written before the first run, each rule of a new test planted once and
seen failing (`--prelude=`), each new test's FOLLOWER run on both pointers. A test that cannot run under a finger
says why (`mouseOnlyReason`). "Gates" names the ones a unit is most likely to meet and how each is answered; every
other gate applies as always.

- **U0 — Spikes. DONE in the review (2026-12-02), no source change.** Results in §6; probes and pictures in
  `Fizzygum-tests/.scratch/paint-app/spikes/`.

- **U1 — K2: the drawing at its own size** (§4.1 first line, §4.2).
  - Build: `DrawingViewportWdgt`; `ImageWdgt._makeStartingPayload` and its default drawing extent;
    `Theme.drawingPaneMargin`; the glass's `pressBegan` and `ownsDragsStartingOnMe`; the one opener at 680 × 640;
    `_setDrawingExtent` and the "Canvas size…" row.
  - Research first, each a named check (the spike measured painting, scrolling and view mode, not these):
    `hasStartingContentBeenChangedByUser` (it must ask the drawing whether anything is painted, not the frame's
    content for a ratio) and the close-ask that reads it; `_resetToDefaultContents`; edit mode both ways (the bar's
    toggle reaches the page; the page's own flip reaches the bar, which today is `@parent?.showEditModeInBar?()`
    with the frame as parent); the window-page roles the container answered as the frame's content
    (`wantsWindowPageGutter`, `standsInWindowPageGutter`, `receiverOfDropsAroundMe`,
    `dropReceiverForPointsOnMyBody`) and the drop of a widget onto the window (it must still stamp); the page
    picked up out of the pane, and BACKLOG's stale-`@contents` item for "Pick up"; save, load and duplicate of a
    Draw window; which widget's menu a person gets on the drawing (the row's home). The stand-in run of §7.2
    turned five of these from guesses into failing tests: click-placed widgets, the edit-mode rows, the selection
    ring, the drop-stamp, and a recipe reaching a glass with no back buffer. Start from its nine findings.
  - New tests: `macroDrawingKeepsItsPixelsWhenItsWindowResizes`, `macroDrawingLargerThanItsWindowScrolls` (wheel,
    then a stroke lands on the drawing pixel under the pointer), `macroStrokeOnAScrollingDrawingPaintsAndDoesNotScroll`
    (both pointers), `macroDragPansTheDrawingWhenTheToolIsDown` (both pointers),
    `macroCanvasSizeGrowsAndCropsADrawing`, `macroDrawWindowOpensShowingItsWholeDrawing`.
  - Predicted failing set: §7.2, set K. Every picture of a Draw window changes (size, pane).
  - Gates: `menusweep` (the new row, its prompt's OK pressed with the default: no change); `serialization` (a Draw
    window's saved shape: update the rigs' expectations where they name the payload, what each rig JUDGES
    unchanged); `finger`; the raw-pointer gate (the glass consumes `pos`). A viewport-contract finding
    (`NON_INTEGER_GEOMETRY`, a settle re-visit) is class A: fix the cause.
  - **Landed** (2026-12-02; Fizzygum `e596a5f8`, tests `a99e81e99`). The one funnel is the class side `ImageWdgt.openInWindowAt(position)`, the window at
    680 × 640 and the fresh drawing at 542 × 415 stated beside it (`ImageWdgt.windowExtent`,
    `freshDrawingExtent`); `FizzyPaintApp.buildWindow` and `DemoMenus.createImageWdgt` call it. The payload is a
    `DrawingViewportWdgt` named "drawing" (`colloquialName`), its margin the content padding
    `theme.drawingPaneMargin`; it finds its page by meaning (`drawingPage`, `pageInFigure`, through a rotation's
    transform island), and holds a fresh page when its page leaves (`ImageWdgt._reactToChildRemovedInViewport`,
    `_holdPageNoSettle`). The research's answers: the close-ask reads the drawing (`anythingPaintedYet`); drops
    around the drawing stamp it (`DrawingViewportWdgt.receiverOfDropsAroundMe`, asked for the pane's own body by
    `DrawingViewportWdgt.dropReceiverForPointsOnMyBody` and for its plane's by
    `ScrolledPaneWdgt.dropReceiverForPointsOnMyBody`), and a widget dropped on a scrolled drawing goes back to the
    world where it was released (`StretchableCanvasWdgt._reactToChildDropped`); edit mode flips both ways (the
    pane's cores reach its page, and the page's own flip hands itself to the pane showing it,
    `StretchableWidgetContainerWdgt._paneShowingMeAsItsPage`, as `StretchablePanelWdgt` hands its toggle to a
    coordinator); the pane carries the editing lock rows; the glass keeps a press and owns a drag while a tool is
    in reach, and rasters itself on demand (a recipe reaching a glass with no back buffer); a ratio change re-lays
    the page (`StretchableWidgetContainerWdgt.setRatio`); a copy (`fullCopy`) and a saved and loaded window each hold
    their own pane, page and ink (measured), and both serialization rigs pass, their expectations unchanged (none
    names the payload); the window's reset (`MakerDocumentWdgt._resetToDefaultContents`, when its content leaves)
    builds a fresh pane through `ImageWdgt._makeStartingPayload`. "Canvas size…" as §4.2 says, with the owner's user-mode
    opener. A focused drawing's selection ring stands inside its own box (no host: the pane hosts its plane's ring
    alone); a ring in the window gutter is U4's (a whole focus). Eight new tests: the six above (the stroke
    test also drags the pane's scroll bar with a tool in reach: it scrolls and lays no ink, D16), and
    `macroDropAroundOrOnAScrolledDrawingStampsIt` (a drop in the margin, below the drawing, on the window's strip, and
    on a scrolled drawing) and `macroDrawingPageHandsItsEditingToItsWindow` (the page's own edit rows, the page picked
    out into an empty window, a creator's click passing over it, the fresh page turned and still painted). Fifteen
    ports: each Draw window opens through the funnel or fits its drawing to its pane, so every stroke and stamp stays
    on its own drawing in full view (one port is the code browser's count of classes declaring `colloquialName`, 82
    to 83). The menu sweep's three roots for the pane, the drawing and the drawing in user mode.

- **UI — The nine new faces, and two faces re-homed** (§4.10). Standalone classes in `authoring-icons/`, used by
  nothing until U3, so no picture moves; `PaintBucketIconWdgt` and `TextIconWdgt` move parts (grep both repos for
  the names; `DemoMenus` reaches them through its part's `requires`). Made with the icon skill, shown to the owner
  on the review page. May land on U2's gauntlet (fewer gauntlets). Gates: `check-part-edges` (the two re-homed
  faces). If a gate objects to a class nothing names yet, land each face with its first user instead; never an
  allowlist entry.
  - **Landed** (2026-12-03, with U2's commits). Fifteen classes in `src/authoring-icons/`: `UndoIconAppearance`, `RedoIconAppearance`
    (its mirror, `POINTS: "right"`), `MoreColorsIconAppearance` (an artist's palette, ink only), and the appearance +
    `IconWdgt` pairs `ColorPickerIcon…`, `LineIcon…`, `RectangleIcon…`, `FilledRectangleIcon…`, `EllipseIcon…`,
    `FilledEllipseIcon…`, each size-aware in the toolbar glyphs' family (ink only, one line), each previewed for the
    owner at every size on both backends (a first version: the line weight, the undo arrow's shape and the palette
    face are the owner's to change). Each is marked whole by method category. `PaintBucketIconWdgt` and
    `TextIconWdgt` moved to `src/authoring-icons/` beside their appearances, contents unchanged; the demos part's
    comments in `buildSystem/parts.json` and `DemoMenus`' header count what `src/demos-icons/` now holds. No gate
    objects to a class nothing names: no gate reads dead classes (`lint-and-static-checks.md` lists them deferred).

- **U2 — The surface vocabulary, the first recipes, the marks gone** (§4.3, §4.4 for pencil, brush, eraser; §4.9).
  - Build: the stroke lifecycle on the glass (the six pointer handlers, the four hooks, stroke state,
    `pressCancelled`); the reading, painting and preview verbs the three tools need (`ink` and `penSize` answer
    the person's defaults until U3 gives them a tray to read); the glass's new state declared for copies and saves
    as its existing fields are; stock records on `DrawingTool`'s class side as strings; the syntax gate compiling
    each stock recipe member, its new rule registered and planted (§9 O9); the four `raw-chrome-color` entries deleted with the strings they sanctioned; the toothpaste tool
    deleted (its icon classes stay: the dev menu shows them); the edit marks, their two classes and four Theme
    roles deleted; `_memberToEdit` opening a tool's first member.
  - Tests: ports of the tool-editing tests to the new members (`macroEditMarkAndMenuRowOpenTheSameMember` becomes
    the menu row's test; `macroToolCodeSaveRefusesCodeThatDoesNotCompile`,
    `macroToolMemberThatCannotBeMadeErrsOnce`; each port's `intent` re-read against what it proves). New:
    `macroFastPencilStrokeHasNoGaps`, `macroBrushAndEraserPaintAtTheirSizes`,
    `macroACancelledStrokeLeavesNoPaint`, `macroHoverOverAFreshDrawingThrowsNothing`.
  - Predicted failing set: about set L of §7.2 (every picture showing a paint toolbox loses its marks and its
    toothpaste cell; every stroke's pixels change).
  - Gates: syntax (the new rule); dead-method (a verb only recipe text calls is reached, since the reader reads
    strings as code: confirm on the first build, and never an allowlist entry in its place); `nameTheSurfaceAnswers` (the hooks' names must not be the glass's
    own), stinks (`raw-chrome-color`: a preview's colour is a Theme role), the method-category marker gate (the
    new verbs carry their category), the paint audit.
  - **Landed** (2026-12-03; Fizzygum `8e4e78ff`, tests `ba64debae`). A stroke is a press of ONE glass (`CanvasGlassTopWdgt`): `pressBegan` takes up the tool
    in reach and opens the stroke (`strokeBegan`), a pressed move extends it (`strokeMoved`, the run kept in
    `previousPoint`), `pressEnded` closes it (`strokeEnded`, then the step closes) and `pressCancelled` closes it with
    no hook, the step put back; a move with no stroke open is a hover (`hovered`), whatever the buttons, so ink stays on the drawing the
    press began on; `hoverExited` breaks the run, so a stroke that leaves and comes back joins nothing across the
    gap; while the hand carries a widget the glass previews nothing. Each handler maps its point once, through the
    canvas's `drawingPointAt`. The paint verbs (`#: paint verbs`): `ink` and `penSize` read the person's
    `User.drawingInk` and `drawingSizeStep` until U3, `paper` the canvas's `paperColor` (its one reader since U2),
    `dot`, `segment` (the integer line, both ends included, at the nib's rows) and `previewDot` (the nib's edge
    pixels on the glass's own raster, in `theme.paintPreviewOutline`). The canvas paints in drawing pixels through
    `getContextForPainting(damage)`, which makes its buffers when none exist yet, and holds one open step
    (`beginStep`, `endStep`, `cancelStep`), the seam U4's history plugs into. The stock records are strings in
    `DrawingTool.stockRecipes` (pencil 1 px; brush `[2, 6, 14]`, eraser `[6, 14, 30]`, each at the person's step 2),
    read through `stockMembers`; the syntax gate compiles each member as a tool compiles it
    (`STOCK_RECIPE_UNCOMPILABLE`, planted in its self-test). The toothpaste, the three edit-mark classes and their
    four Theme roles are gone; a tool button's "Edit code" row opens its first member, and the menu asks for the
    tool before it is built, so a tool that cannot be made leaves no menu behind. Four new tests as listed, the
    first with two more rules (the run breaks at the drawing's edge; a stroke dragged over a second drawing lays
    no ink there); twelve tests ported in their code (`macroEditMarkAndMenuRowOpenTheSameMember` renamed
    `macroEditCodeRowOpensTheToolsFirstMember`) and eight more made true in their comments or descriptions alone;
    `macroColdTextDroppedOnADrawingStampsItsLetters` asserts no outline under a carried widget, and
    `macroCanvasSizeGrowsAndCropsADrawing` puts the tool down before its
    openers (a finger's hold with a tool in hand lays the press dot: BACKLOG). The method-category budget moves 433 to
    429 (the glass marked, three classes gone); the four `raw-chrome-color` entries make way for one, the person's
    ink. From the unit's review: a step keeps the state a first paint sets beside the pixels, so a cancelled first
    stroke leaves the drawing as never painted (its page's ratio given back by
    `StretchableWidgetContainerWdgt.uncrystallizeRatio`; a fourth rule in `macroACancelledStrokeLeavesNoPaint`); the
    syntax gate loads the injection's assignment from its records; `comment-narration` moves 78 to 77. An eraser on
    blank paper lays nothing whether or not it ran, so the two ports where it took the toothpaste's place lay a
    pencil line first and read the eraser's crossing; `macroOverflowRowPicturesTheWholeTool` gives a tool button a
    second child, since a button now holds only its face.

- **U3 — The tray, the choice cells, the colour band, two toolbars** (§4.5, §4.1).
  - Build as §4.5. Research: every caller of `armDrawingTool` / `armedDrawingTool` / `holdsDrawingTools` /
    `wearsDrawingTools` in both repos (the rename's list); how a holder's fields are saved (a window's with the
    window, the person's in `Serializer._userRecord`).
  - Tests: `macroInkCellSetsTheInk`, `macroSizeCellSetsThePenSize`, `macroSizeDotsShowTheCurrentInk`,
    `macroMoreColoursOpensTheColourPrompt`, `macroFloatingToolboxAndDockedColourBandAgree`,
    `macroColourBandUndockedWorksForThePerson`, `macroToolbarRowBringsBackAMissingBand`,
    `macroDrawWindowShowsEveryCellAtItsDefaultSize`; ports of the holder tests to the keyed pair.
  - Predicted failing set: §7.2, set L (the Draw window gains a band; the toolbox is unchanged until U4).
  - Gates: `menusweep` (the "Toolbar" row's new rule on six Makers), `finger` (30 cells of 44 px), `serialization`
    (the tray's fields), stinks (the palette's sanction, class B, with its reason), method
    ceilings on `FrameWdgt` and `User` (class C: the keyed pair replaces three would-be pairs; if a ceiling must
    still move, move it with a dated reason).
  - Closes the tray and several-toolbars parts of BACKLOG's "The paint revamp's toolbar pieces" (flyout cells stay
    open there).
  - **Landed** (2026-12-03; Fizzygum `b2540193`, tests `ecdde91bc`). Each holder (a window, the person) answers ONE keyed pair,
    `heldDrawingChoice(piece)` / `holdDrawingChoice(piece, value)`, `piece` one of `"tool"`, `"ink"`, `"sizeStep"`,
    over one map, `User.DRAWING_CHOICE_FIELDS`, whose fields (`armedDrawingTool`, `drawingInk`, `drawingSizeStep`)
    hold the pieces; `armDrawingTool` is renamed into it at every caller in both repos. A write is idempotent by one meaning of "the same choice", `User.sameDrawingChoice`
    (`Color.equals` for an ink), which the cells read too, and announces its holder. The person always holds an ink
    and a size step (`User.DRAWING_PIECES_ALWAYS_HELD`: the person's write handed none of either keeps what it holds);
    a window may hold none of any piece, and the glass's `_choiceToPaintWith` then defers to the person for an ink or
    a step, never for the tool (an empty hand). Who holds a piece: `ToolbarWdgt.drawingPiecesHeld` (derived from its
    cells) and `wearsDrawingPiece(frame, piece)`, and the glass climbs to `_holderOf(piece)`; docking and undocking
    hand over each piece the moving toolbar holds, and a host holding none of a piece hands over nothing. The cells:
    `HolderChoiceButtonWdgt` (the paint tool cell is its subclass), `DrawingInkButtonWdgt` (its colour inside one 1-px
    outline in the glyph ink), `DrawingSizeButtonWdgt` (a dot 4, 8 or 16 px across in its holder's ink; an overflow
    row's copy, standing in no toolbar, in the glyph ink) and `MoreColorsButtonWdgt` (`pickColor` seeded with the
    holder's ink, active while that ink is none of the twelve). The colour band, `PaintColorsToolbarWdgt` (bottom, two
    cells deep: the twelve inks of `paletteInks()`, a first version, three sizes, "More colors…"), docks on a new Draw
    window beside the toolbox. The Makers' hook answers CLASSES, `_toolbarClasses`, where this plan wrote
    `_buildToolbars` (a hook that builds cannot say which toolbars are missing without building them; for the
    owner's second look): the frame docks each at its own side (`_buildDockedToolbarsNoSettle`), and the "Toolbar"
    row is offered while one is missing (`_missingToolbarClasses`) and brings the missing ones back; a window is
    handed the pencil only when its toolbox arrives. The person's ink (by reference, as `desktopColor`) and size step
    are saved with the world, vetted on load (a non-Color ink, a step outside 1..3) and restored through the keyed
    pair, a record with no live person skipped. A pressed move that has not moved lays nothing (the glass's
    `pressMoved`): the pointer re-sends a standing press each cycle, which re-laid a translucent ink by the clock.
    Names spell "Color", as the house does. Nine new tests: the eight above (`macroMoreColorsOpensTheColorPrompt`,
    `macroFloatingToolboxAndDockedColorBandAgree`, `macroColorBandUndockedWorksForThePerson` in the house spelling)
    and `macroAStrokeHeldStillPaintsOnce`, their 30 rules each seen failing by its own plant under both pointers;
    nine tests ported in their code (three fixtures the band's height moved: a point below the drawing, two nested
    panes; the readers of a holder's ink and step; the renames) and nine more made true in their descriptions; the
    serialization rig refuses a bad ink and step and round-trips both (five expectations). Sixteen tests'
    pictures recaptured, mouse and finger, dpr 1 and 2, exactly the predicted set. `FrameWdgt`'s ceiling moves 184 to
    185 (`heldDrawingChoice`), the method-category budget 429 to 428 (the tool cell marked whole), one
    `raw-chrome-color` sanction (the palette's inks), and the complexity gate records the people's restore at 16. From
    the unit's first review: the pencil comes with the toolbox only, the overflow copy's dot, the deferral of a held
    none, the one meaning of the same choice, the person's always-held ink and step, and the restore's guarded loop.

- **U4 — Undo and redo** (§4.6).
  - Build as §4.6: `DrawingHistory`; the step lifecycle wired into the glass's stroke, the canvas's stamp verb
    and `_setDrawingExtent`; the four verbs on the canvas and the caret; `undoSubject`; the window's own subject;
    the two cells (with UI's faces) as the toolbox's first row; `noteUndoAnswersChanged`; the key route and
    `CaretWdgt.historyVerbFor`; `focusesAsAWhole` and `textStyleSubject` on the canvas.
  - Research: the serializer's rule for a field left out of copies and saves; what today takes the focus on a
    press on a drawing, and every picture that shows a drawing's selection ring (it goes); the caret's dispatch,
    so `historyVerbFor` replaces what it reads today rather than standing beside it.
  - Tests: `macroUndoRemovesTheLastStrokeAndRedoBringsItBack`, `macroUndoCellIsDimmedWithNothingToUndo`,
    `macroANewStrokeDropsTheRedo`, `macroUndoKeysActOnTheFocusedDrawing`,
    `macroUndoKeysStayTheCaretsWhileATextIsEdited`, `macroDockedUndoActsOnItsWindowsDrawing` (the focus in another
    window), `macroFloatingUndoUndoesTypingInAText` (the generality proof of D15),
    `macroUndoOfAStampedWidget`, `macroUndoOfACanvasSizeChange`, `macroACancelledStrokeIsNoUndoStep`,
    `macroAReloadedDrawingHasNothingToUndo`.
  - Predicted failing set: set L (two more cells in every toolbox picture), plus the pictures of a focused
    drawing's ring.
  - Gates: `vmtruth` (a history holds pixels, never a widget), `serialization`, `check-part-edges` (the world's
    key route is core and names nothing of a part), `WORLD_CONSTRUCTION_DRIFT` (no new world field that a
    reconstruction does not reset), the teardown obligations of `Fizzygum/CLAUDE.md` (the world gains no
    collection).
  - **Landed** (2026-12-03; Fizzygum `ba1a7f86`, tests `46efa8902`). The protocol is four messages, `undo`, `redo`,
    `canUndo`, `canRedo`: the caret answers them for the text it edits, from the text's own `keepsAStateToGoBackTo` /
    `keepsAStateToBringBack`, and the canvas for its picture. `WorldWdgt.undoSubject(hostWindow)` says what they act
    on: the live caret when its text stands in the host's reach, else `editableEditorFocus(hostWindow)` when it offers
    `undo`. N3 sits in `editableEditorFocus`: the window's own subject (`subjectForToolsWithNoFocusInReach`, which
    `ImageWdgt` answers with its drawing) comes first, then the view-mode and on-screen refusals. A drawing's
    `DrawingHistory` (`_history`, left out of saves and copies) holds two linear lists of steps, capped at each step
    recorded at 32 MB of step pixels, the oldest dropped first: a paint step is the rectangle of physical pixels a
    press or a stamp changed, a size step the painting, grid and extent a "Canvas size…" change replaced. An undo or a
    redo swaps a step with the drawing (a size step through the one size core, `_takeDrawingSizeNoSettle`) and gives
    back pixels and size only, so a drawing whose every step is undone still reads as painted (a cancel alone gives
    back the unpainted state). The toolbox's first row is `UndoButtonWdgt` and its subclass `RedoButtonWdgt` (a verb,
    a can-reader and a face), property tools whose subject is `world.undoSubject` of their window, dimmed while it
    cannot. Whoever's answer flips tells the world (`noteUndoAnswersChanged`): the text's five history writers, the
    canvas, the world where a caret is built or torn down, and a Drawings Maker where its own subject changes (its
    page leaving, alive or destroyed, its payload rebuilt). The keys take one route: `KeydownInputEvent` hands every
    key, once the receivers are done, to `WorldWdgt.processKeyDownAsFocusVerb`, and `focusVerbForKey` answers no verb
    while a caret is live, asked then because a sheet with an edit left open builds its caret inside the receivers
    (which §4.6's words missed); the world reads the chord through `CaretWdgt.historyVerbFor` (the caret's own
    `processKeyDown` reads it there too) and sends the verb, which a subject with nothing to do refuses; the browser
    bridge asks `focusVerbForKey` too. A drawing is a whole focus (`focusesAsAWhole`) and shows no ring. The canvas's
    `textStyleSubject` moved to U6, which makes the pending text it answers. Eleven new tests (§5 U4's list;
    `macroACancelledStrokeIsNoUndoStep` judges a cancel after an undo keeping the redo, since U2's
    `macroACancelledStrokeLeavesNoPaint` judges a cancelled first stroke), their 30 rules each seen failing by its own
    plant under both pointers; five tests ported in their code (the ring proof moved onto a rectangle, the dimmed rule
    narrowed to the drawing tools, every cell of a band and of a Draw window judged, windows tall enough for the
    pencil), the lines they gained seen failing by nine plants, and ten more made true in their words; the
    serialization rig's `stretchable.historyLeftOutOfSaveAndCopy`. Twenty-nine tests' pictures recaptured, mouse and
    finger, dpr 1 and 2: the predicted nineteen, and ten inspector member lists the new members move, measured by a
    stand-in that hides them. `WorldWdgt`'s ceiling moves 136 to 140 (the protocol's four world seats); the
    unresolved-sends gate's table of platform facts takes `subarray`. From the unit's reviews: the text's rule and the
    key route's caret rule each stated once, the world route leaving the refusal to its subject, and the window's
    subject announced on every path that changes it. Seven questions for the owner are filed in BACKLOG (the paint
    revamp's section).

- **U5 — The other tools**: spray, fill, picker, line, rectangle, ellipse, the two filled shapes (§4.3, §4.4).
  - Build: the remaining verbs; `SeededRandom` (core: an instance holds one integer state; `next()` answers a
    float in [0, 1) from integer-only mixing with `Math.imul`, identical on every engine); the plots classes
    moved onto it and `GraphsPlotsChartsWdgt.seededRandom` deleted; the fill's tolerance default 64 (§6 S3).
  - Tests: one per tool (`macroSprayPaintsTheSameDotsForTheSameStroke`, `macroFillStopsAtAOnePixelLine`,
    `macroPickerTakesTheInkAndGivesTheToolBack`, `macroLinePreviewsThenPaints`, the three shape tests, hollow and
    filled). The fill on native is looked at by eye on the review page (byte-exact tests run on SWCanvas).
  - Predicted failing set: set L, plus every test that pictures a plot drawn with the old generator (measure it:
    a prelude that replaces `seededRandom`).
  - Gates: `math-random` stays at its count (no `Math.random`); `clock-read` and `timer` (none: §4.3's limit).
  - **Landed** (2026-12-03; Fizzygum `8440c6aa`, tests `d6f05519a`). `DrawingTool.stockRecipes` holds eleven tools,
    each a recipe of a few lines over the surface's verbs: spray (`sprayAt`, twelve one-pixel dots a puff at whole
    offsets inside the disc of the size, sizes 8, 16 and 28), fill (`fillAt`), colour picker (`setInk` of `pixelAt`,
    then `armPreviousTool`), line, rectangle, ellipse and the two filled shapes (`previewShape` while dragged, `shape`
    at the release, from `strokeStart`, sizes 1, 3 and 6). The glass keeps a stroke's start, its length and a
    `SeededRandom` seeded by the drawing's `nextStrokeSeed` (its stroke count, saved with it), so a stroke sprays the
    same dots again on a fresh drawing; undo does not count back. The canvas's `fillFrom` floods, in physical pixels,
    the 4-joined region within 64 of the pressed pixel on each channel, its step exactly the region's box;
    `paintingColorAt` reads a pixel for the picker. The rasterizers are integer and the same on every engine: a nib's
    rows come from the ellipse's spans (the pencil, brush and eraser unchanged, pixel for pixel), an ellipse is the
    pixels whose centres lie inside the inscribed ellipse, a ring the shape less its erosion by the size, a filled
    polygon takes the top-left rule. A release clears the preview before `strokeEnded`. A holder keeps the tool before
    its current one (`previousDrawingTool`, on the window and the person, written by `User.writeDrawingChoice` on a
    real change only; the person's is saved and vetted on load). The toolbox's roster is a table
    (`PaintToolbarWdgt._toolFaces`): Undo, Redo, then a cell per key in D2's order, each named by its key. `SeededRandom`
    (core, mulberry32) is the house's one seeded source: the plots draw their sample data from one each, and their own
    generator is deleted. Eight new tests (§5 U5's seven and `macroPaintVocabularyReachesEveryVerb`); every rule,
    and every line a ported test gained, seen failing by its own plant under both pointers (40 plants, 80 runs); 22
    test files ported to find a cell by its key, the toolbox's order, count and faces derived or written per key,
    four more in their words; the serialization rig's `world.users.previousToolSurvivesASnapshot` and
    `world.loadGuard.userPreviousToolNotAKeyRefused`, each seen failing under its plant. Twenty-one tests' pictures
    recaptured, mouse and finger, dpr 1 and 2: the twenty the stand-in measured (each Draw toolbox's eleven tools, the
    plots' new data) and the code browser's core list, one class longer. The unresolved-sends gate's table of platform
    facts takes `imul`; call separation's public-query count moves 101 to 100. Six questions for the owner are filed
    in BACKLOG (the paint revamp's section).

- **U6 — The text tool** on the pending stamp (§4.7).
  - Build as §4.7, with the canvas's `textStyleSubject` (§4.6: the pending stamp handed to the text tools; it moved
    here from U4, which had no pending text for it to answer). Research: the hand's hit test at an event's point
    before the event is processed (what
    `landingWouldBakeColdText` does for a release), for the press's twin; how a widget refuses the lift.
  - Tests: `macroTextToolTypesOnADrawingAndAPressCommitsIt`, `macroEscCancelsAPendingText`,
    `macroPendingTextStampsNoShadow`, `macroColdPendingTextStampsItsLetters` (the held press; the cold-text test's
    twin), `macroUndoWhileTypingIsTheTextsThenTheDrawings`, `macroAPendingTextCannotBeCarriedOff`,
    `macroASavedDrawingKeepsItsPendingText`, `macroBoldActsOnAPendingText`.
  - Predicted failing set: set L (the text cell).
  - Gates: `vmtruth` and the world inventory (a committed or cancelled stamp is destroyed, nothing holds it),
    `serialization` (the declared field), the cold-glyph fuzz (`fg fuzz`: a failure is never a reason to
    recapture).
  - **Landed** (2026-12-04; Fizzygum `f26c9c5a`, tests `d39b03bc8a`). `DrawingTool.stockRecipes.text`, after the
    line, opens a pending text at the stroke's start from `strokeEnded` (so the release lands on the drawing and the
    drawing takes the focus), its `sizes` the font sizes 12, 18 and 28; the roster gains `text: TextIconWdgt`. The
    glass's `pendingStamp` is a declared field naming its child, saved, restored and copied as the structure is, and
    cleared in one place, `_reactToChildRemoved`. `openPendingText(at)` holds an editable, hugging `TextWdgt`, locked
    to its panel (`lockToPanels`: a drag does not carry it off), at the drawing pixel given, in the ink and size held
    when it opens (O21), and gives it the caret. `pressBegan`, inside its `ownsDragsStartingOnMe` branch, keeps a
    press on the pending text (it opens no stroke; its release resumes typing) and commits it for any other press
    before the tool is taken up, so the stamp and the stroke are two steps; `cancel` (the caret's Esc) destroys it;
    `hoverMoved` shows no preview over it. One stamp verb, `StretchableCanvasWdgt.stampPictureOf(widget, at, opts)`
    (the drop's `_stampAsOneStep` renamed and widened), serves a drop (`forceShadow`), a commit and a recipe's
    `stamp` (no shadow), at a drawing pixel; a picture that lays no pixel (`_laysNoPixel`, an empty text) records no
    step; `planePointOf(at)` is `drawingPointAt`'s inverse; `textStyleSubject` hands the text tools the pending
    text. The press's cold-text hold asks the drop's own trial: `ActivePointerWdgt.pressWouldBakeColdText` (at the
    event's own point, through the glass's `pendingStampAPressWouldCommit`) and `landingWouldBakeColdText` both ask
    `_wouldBakeColdText`, and `PointerdownInputEvent` waits on either. `WorldWdgt.noteStyleChanged` announces a
    change of a widget inside the one focused as a whole, so a text bar lights Bold for the pending text. A drawing
    moved by its own layout carries its glass's children (`_reLayout` moves each with `_applyMoveTo` before
    granting it the bounds): a loaded drawing moved after the load had left its pending text behind, found by a new
    test. Eight new tests (§5 U6's list); every rule, and every line a ported test gained, seen failing by its own
    plant under both pointers on the final source (32 plants, 62 runs); the serialization rig's
    `stretchable.pendingStampNamedAfterSaveAndCopy`, seen failing under a save-transient and a copy-transient plant;
    `fg fuzz` OK. Fourteen tests' pictures recaptured, mouse and finger, dpr 1 and 2: exactly the set the stand-in
    measured (every Draw toolbox one cell longer, the pinned tool menu's Text row, a docked band's order).
    ActivePointerWdgt's method ceiling moves 80 to 82 (the press's question and the trial it shares); the
    tier-naming gate's NON_GEOMETRY names `_commitPendingStamp` and `_commitPendingStampNoSettle` (pixels stamped,
    not a frame). R-g (a fitted text refitting when its style changes) is PARKED: it moves a picture outside the
    unit. Thirteen questions for the owner are filed in BACKLOG (the paint revamp's section).

- **U7 — Variants** (§4.8, §4.9's "Paint verbs" row).
  - Build as §4.8. Touches BACKLOG's "An inspector saved open on a paint tool restores a detached copy of it":
    re-read it against the new record, and close or re-word it.
  - Tests: `macroFirstSaveOfAStandardToolMakesAVariant`, `macroAVariantCellShowsItsNumber`,
    `macroDuplicateAndRemoveAVariant`, `macroRemovedVariantFallsBackToItsOriginal`,
    `macroVariantsReachEveryToolboxOfThePerson` (docked and floating; the floating one re-hugs),
    `macroVariantsAreSavedWithTheWorld`, `macroPaintVerbsRowOpensTheVocabulary`, and the acceptance test of §10.2,
    `macroSixVariantsInAFewLinesEach`.
  - Predicted failing set: none beyond the new tests (a toolbox with no variant is unchanged); the ports of the
    tests that edited a tool in place.
  - Gates: `menusweep` (three new rows), `serialization` (the person's record; the rigs' expectations name
    `drawingToolOverrides` today), dead-method (the override table's methods go with it).
  - **Landed** (2026-12-04; Fizzygum `8cc0602e`, tests `f5dd3285ea`). `User.drawingToolVariants`, an ordered list of
    `{key, basedOn, number, members}`, replaces the override table and its verbs (`addDrawingToolVariant`,
    `rewriteDrawingToolVariant`, `removeDrawingToolVariant`, `replaceDrawingToolVariants`, `drawingToolVariantFor`);
    `DrawingTool.of` answers a stock key's stock tool and a variant's own. Any edit of a tool that is not the
    person's own for its key (a stock tool, whatever the member gesture: Save, Add…, Duplicate…, Rename…, Remove)
    makes a NEW variant of its family, numbered one past its family's highest standing (`DrawingToolBase.sourceChanged`
    → `_writeMyselfToThePersonNoSettle`); the same object is re-keyed, so the open inspector goes on editing it, and
    its title follows (`InspectorWdgt.noteSubjectsNameMayHaveChanged`, from `MemberRef._notifyOfEdit` after the member
    list hears). The holder armed is the one the LAST opener used on the tool named: `Widget.spawnInspector`'s
    `holder:` (a paint cell's "Edit code": its window, else the person) tells the tool through
    `noteEditOpenerUsedFor` (a `WeakRef`), and every other opener, a browser's step included
    (`InspectorBrowserWdgt.showChoice`), tells it none. A keyed roster (`_rosterKeys`, `_toolbarItemFor`,
    `_rosterKeyOf`) reconciles on the person's announcement only, since only the person changes its keys
    (`ToolbarWdgt.notePersonsDrawingChoicesOrToolsChanged`, the user edge's action, in the drain's settle, and once as a
    toolbar subscribes; `_reconcileRosterNoSettle`), `noteToolStatesChanged` staying the looks-only refresh (a window's
    write reconciling off-settle was the capstone gate's finding): the cells of staying keys are KEPT, a gone key's destroyed, a new key's added after the key before it; a floating toolbox is
    re-hugged as it stands, at its depth and along its run (`ToolPanelWdgt.runsVerticallyIn`, the measure told the
    axis), then kept inside the desktop (`FrameWdgt._sizeToPayloadNaturalExtentNoSettle`, `_moveWithinNoSettle`); a
    docked one keeps its depth. A tool cell answers its own box to its strip's plane measure
    (`GlassBoxBottomWdgt.scrollOverflowBoundsInParentPlane`): a new cell in a row's empty slot had made a scroll
    indicator over nothing, found by looking at a probe's picture. A variant's cell wears its original's face with
    its number typed lower right (`ToolVariantNumberWdgt`, the theme's `toolVariantNumber`, Arial 11 bold, on a
    knockout of the colour behind it). Every paint tool cell's menu adds "Paint verbs" (the code browser at
    `CanvasGlassTopWdgt`'s paint verbs: `MenusHelper.openCodeBrowserAt`, `InspectorBrowserWdgt.standOnTheCategory`), a
    variant's "Duplicate tool" and "Remove this tool" (every holder, the bin's and the shelf's windows among them,
    and every previous tool naming it fall back to its original). The record is saved; the load vets its SHAPE only
    (`Deserializer._toolVariantsProblem`, PREP R-h amended: the core cannot tell a stock key) and states it before
    the object table is read (`WorldWdgt._restoreSnapshotToolVariants`), so a restored toolbox meets the file's
    tools; the table is read as a declared deferral (`_deferredSettleDeclare`: the desktop children name the world as
    their parent until the attach's settle lays them out). `Color.fromHueSaturationLightness` (the inverse of `hueSaturationLightness`) for a rainbow pen. Eight new
    tests (§5's list); every rule, and every line the seven ported tests gained, seen failing by its own plant under
    both pointers (54 plants, 108 runs); the serialization rig's renamed and rewritten checks each seen failing under a
    plant; `menusweep` dispatches the paint cell's four rows. One test's picture recaptured, mouse and finger, dpr 1
    and 2 (`DrawingToolReachesEveryDrawingOfItsHolder`: its palettes gain "pencil 2", two docked ones push a cell
    behind their chevron) — the stand-in's measured set. FrameWdgt's method ceiling 185 → 186 and WorldWdgt's
    140 → 141; the layering gate's settling-call marker ceiling 19 → 20; `deref` and `bind` in the unresolved-sends
    platform table. Thirteen questions for the owner are filed in BACKLOG (the paint revamp's section).

- **U8 — Close**: `docs/architecture/toolbars.md` (§3 kinds, §4 paint, the keyed roster, several toolbars, the
  holder's pieces), a paint section in the architecture docs (the vocabulary, the recipes, variants, the pending
  stamp), the undo protocol where the editor focus is documented, `viewports-and-planes.md` (the drawing pane),
  `widget-authoring-guidelines.md` (answering the four verbs; naming a window's own subject),
  `visual-design-system.md` (the edit mark's roles gone, the pane margin), `src/macros/` docs, BACKLOG lines for
  phase 2 and what the units filed, the owner's review page (every tool, the band, a variant, native and
  SWCanvas), the end-of-arc review (`close-arc` skill).
  - **Landed** (2026-12-04, docs only, in the commit carrying this paragraph). `docs/architecture/paint.md` is the
    paint subsystem's one home: the drawing (its funnel, its pixels and the two mappings, the first paint, "Canvas
    size…"), the stroke, the paint verbs and the integer rules each lays its pixels by, the pending stamp and the one
    stamp verb, a tool as a recipe with the stock sizes, the person's own tools, `SeededRandom`, a drawing's history.
    `toolbars.md`'s paint half moved there; it keeps the holders, the take-up, the keyed roster, docking and the
    undo protocol, each section re-read against `src/` and corrected where the code said otherwise (§3's kinds, the
    colour band, the load). `widget-authoring-guidelines.md` gains the two rules (answering the four verbs; a window
    naming its own subject), `visual-design-system.md` a drawing wearing no ring and the toolbox's faces (the edit
    mark's roles were already gone, the pane margin already stated), `viewports-and-planes.md` the drawing pane,
    `src/macros/MACRO-PATTERNS.md` a Paint section. BACKLOG: phase 2's sixth item, the three owner questions the units
    had asked only on the review page, a finding of the close's tour of the product (a press reads the whole painting
    back; the tour met U3's filed stroke-gap item again, its line now naming the method), and the FizzyPaint ghost closed into the
    ledger below. The review page's tour (every tool, the band, undo, a variant, a finger; native and SWCanvas) is
    `Fizzygum-tests/.scratch/paint-app/review/loop.html` §10. `Fizzygum/CLAUDE.md` routes the new doc: its byte
    ceiling 35555 → 35671. The plan stays here for the owner to close the arc.

## 6. Risks, and what the spikes measured

All five spikes ran on the real build at `bc1ace80`, on native and SWCanvas at dpr 1 and 2, as page-side probes
with no source change (`Fizzygum-tests/.scratch/paint-app/spikes/`: `k2.js`, `bench.js`, `bench2.js`, `s45.js`,
`layout.js`, with their `.json`, `.log` and `shots/`). A probe patches prototypes at load; that is no model for
the code.

- **S1, K2.** A Draw window whose payload is a viewport holding today's page at its own size works identically in
  all four configurations, with 0 console errors. A 300 × 200 drawing in a 520 × 420 window: not scrollable, the
  drawing at the margin. 900 × 700: scrollable both ways; the buffer is 900 × 700 at dpr 1 and 1800 × 1400 at dpr 2.
  On the overflowing drawing: with the stock glass a mouse drag SCROLLS AND PAINTS at once (broken) and a finger
  drag scrolls; with the glass keeping the press, the mouse paints and the finger does nothing; with the glass
  also answering `ownsDragsStartingOnMe`, both paint at once and nothing scrolls. The wheel scrolls (90, 120) and
  a stroke after it lands on the exact drawing pixel. With the tool put down, a mouse or finger drag pans. View
  mode paints nothing. The page needs no canvas change (its container crystallises the ratio at the first paint).
  *Still unknown, U1's research:* the frame-facing roles of §5 U1.
- **S2, an undo step's cost** (ms). Whole-image copy by `getImageData`: native 0.8 / 1.1 / 9.6 at 460 × 330 /
  1000 × 800 / 2000 × 2000; SWCanvas 0.9 / 2.9 / 15.2. By canvas-to-canvas `drawImage`: native about 0, SWCanvas
  1.2 / 5.4 / 27.8, so `getImageData` is the one copy for both. Cropping or putting back a 200 × 100 rectangle:
  under 0.2 on both. Putting back a whole image: native 1, SWCanvas 27.3 at 2000 × 2000. Memory: 4 bytes per
  physical pixel per whole copy (15.3 MB at 2000 × 2000, dpr 1), one at a time. D7 is cheap.
- **S3, flood fill.** Scanline fill (read, fill, write) of a ring's inside / a whole sheet: native 3 / 4 ms at
  460 × 330, 5 / 13 at 1000 × 800, 25 / 54 at 2000 × 2000; SWCanvas 5 / 4, 19 / 16, 93 / 81. Tolerance on native,
  against anti-aliased rings 1, 2 and 4 px wide: 0 to 32 leaves a pale rim; **64 to 96 leaves no rim, leaks
  through nothing and eats no ink**; 128 and above leaks through a 1 px line; 200 and above eats ink. SWCanvas
  paints the same pixels at every tolerance. Default 64.
- **S4, a toolbar's cells at run time.** Identical in all four configurations. Docked: ten cells added to the
  paint band give 14 cells, 7 shown and the chevron, depth unchanged; the window grown shows all 14; three
  destroyed leave 11, contiguous. Floating: six added give 3 shown and the chevron in an unchanged frame;
  `sizeToPayloadNaturalExtent` then shows all. The smallest window showing 14 tools and 16 colour cells with no
  chevron is 476 × 616; at 680 × 640 the pane is 574 × 447.
- **S5, a text held over the glass.** Identical in all four configurations. A child of the CANVAS is stretched to
  the canvas's whole box at the next layout; a child of the GLASS keeps its box. A text that does not hug opens a
  pop-out prompt on a click; hugging, a click puts a caret in place, the text is the editor focus, typing grows
  the box, Enter makes a second line, the Mac undo chord undoes one character, Esc ends the edit and the glass
  hears `cancel`, and the pencil paints nothing meanwhile. A drag from the text lifts it, and its drop on the
  drawing stamps it and leaves the widget on the desktop. `fullImage()` is 2 px larger than
  `fullImage(noShadow: true)` and paints a shadow. The glass's hover preview stays painted when the pointer moves
  onto a child of the glass.

Risks that remain:

- **K2's frame-facing roles** (U1's research list). The biggest unknown left.
- **A whole focus changes pictures**: the ring around a focused drawing goes (U4); predicted by measure, shown to
  the owner on the review page before the gauntlet.
- **The rename of the holder pair** touches tests and rigs in the other repo (U3): find every instance first.
- **The syntax gate compiling recipe strings** (U2) is gate work with its own proof; it is the one place this
  plan adds a rule to a gate, and it needs the owner's grant.
- **Cold glyphs at a commit**: the press must be held (U6); a fuzz failure there is a finding, never a recapture.
- **Test churn**: every unit from U1 to U6 changes the Draw window's pictures (§7.2). Churn never decides a
  design; the difference page is looked at each time.

## 7. Verification protocol

### 7.1 Commands

- Inner loop: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite`. For a unit that changes pixels or input,
  also the finger suite (`node scripts/run-all-headless.js --pointer=finger`, from `Fizzygum-tests/`, in the
  background with a log).
- Per unit: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the
  background; read `/tmp/fg-gauntlet.verdict`. All legs green. Legs that matter most here: `finger` (44 px cells,
  touch), `menusweep` (the new rows), `serialization` (the tray, the person's record, the transient history, the
  pending stamp), `vmtruth` (no destroyed widget kept by a history or a pending stamp), `parts` (Draw is in the
  lazy `authoring` part), the paint audit. Then `fg homepage` for U1, U3 and U7 (the production profile loads
  `authoring` lazily), and `fg build` to return to the dev tree.
- The pixel policy: the measured failing set must EQUAL the unit's predicted set, test for test, under each
  pointer; then `fg diffpage <names> --dprs=1,2` and every changed shot looked at; only then `fg build`,
  `fg recapture --auto --dprs=1,2`, `fg recapture --auto --pointer=finger --dprs=1,2`.
- Pictures for the owner after U1, U3, U5 and U7, and UI's faces (local html, opened).

### 7.2 The predicted failing sets, measured

Measured 2026-12-02 by running the dpr-1 mouse suite on the real build under two stand-in preludes
(`Fizzygum-tests/.scratch/paint-app/prediction/`: `make-prelude.js` writes them; logs beside them). A stand-in
approximates a unit; each unit re-measures with its own before it recaptures.

**Set K — U1's shape** (the pane, the default drawing, the 680 × 640 window, the glass claiming the drag):
**17 of 509 fail**, all 8 shards complete.

- By pixels alone (8), the Draw window pictured at its new size: `macroBandStripOffersCollapseOnlyWhereItGivesRoom`,
  `macroDimmedToolsWakeWithTheirSubject`, `macroDockedTextBarActsOnlyInItsWindow`,
  `macroPaletteDockUndockKeepsTheTool`, `macroPencilPaintsStrokeOnLeftDrag`,
  `macroToolbarDocksAtTheDepthItFloatsAt`, `macroTwoDrawingsKeepTheirOwnTools`, `macroViewModeDisengagesDocks`.
- By an assertion, a missed aim or a throw (9). Each is a FINDING that U1 explains before any recapture; none is
  recaptured to make it pass:
  - `macroDockedCreatorPlacesOnlyIntoItsHost` (throws: the test asks `drawing.contents.acceptsSmartPlacedWidgets`,
    and the frame's content is the pane) and `macroDrawingTakesNoClickPlacedWidget` (assertion): the pane must
    refuse click-placed widgets as the page's container does today, and tests that read a Draw window's
    `contents` as the page are ported.
  - `macroEditModeSlidingToggle` (throws: the menu it opens has no "Enable editing" row) and
    `macroDrawingsMakerReEnableEditing` (assertion): edit mode's rows and its plumbing between the frame and the
    page.
  - `macroPageSelectionRingInWindowGutter`, `macroViewModeContentShowsNoSelectionRing` (assertion; a missed aim):
    the page's selection ring, drawn by the frame for a page in its gutter and by a viewport for a page in its
    pane.
  - `macroColdTextDroppedOnADrawingStampsItsLetters` (assertion): the drop-stamp onto a drawing inside a pane.
    Spike S1 did not measure it. Prove the drop still stamps, lands where it is dropped, and is still held.
  - `macroDrawingToolReachesEveryDrawingOfItsHolder` (throws `reading 'canvasContext'`): a stock recipe reaching a
    glass that has no back buffer yet (§1.2).
  - `macroToolMemberThatCannotBeMadeErrsOnce` (a missed aim, an assertion).

The stand-in turned EVERY `openFrameWith(ImageWdgt, 460 × 400)` into 680 × 640, while six tests open Draw at
460 × 400 by copying `FizzyPaintApp.buildWindow`; under the real shape five of them open through the one funnel
(`ImageWdgt.openInWindowAt`; `macroToolCodeSaveRefusesCodeThatDoesNotCompile` fails until so ported), and the sixth,
`macroPageSelectionRingInWindowGutter`, judges its page-in-the-gutter ring on a Generic panel, a Maker that keeps
its page in its window's gutter. U1's own measurement (its build, dpr 1, the mouse and the finger alike): 15 tests
fail by their pictures alone, exactly the set U1 predicted: K's 8, and seven of K's nine findings once each was
answered at its cause and the tests that read the old shape were ported (DockedCreator, DrawingTakesNoClick,
ColdText, EditModeSlidingToggle, DrawingsMakerReEnableEditing, PageSelectionRing, DrawingToolReachesEvery);
ViewModeContentShowsNoSelectionRing and ToolMember pass once ported. Five of the 15 (TwoDrawings,
DrawingToolReachesEvery, PaletteDockUndock, ColdText, DrawingTakesNoClick) open Draw windows narrower than a fresh
drawing and aim at fractions of its whole glass or at its centre, so each fits its drawing to its pane through the
canvas's prompt answer: unfitted, their strokes run past the pane onto the neighbouring drawings, which paint them
(the filed "A stroke dragged off its drawing…"), and their stamps are cut at the pane's edge (U1's difference page).

**Set L — the Draw look** (K, plus the paint toolbox's roster changed: no edit marks, two more cells):
**25 of 509 fail**: K's 17 and `macroDockPreviewIsTheBandItMakes`, `macroEditMarkAndMenuRowOpenTheSameMember`,
`macroGripStopsWhereDockedBarsStayUsable`, `macroMixedToolbarKeepsEveryLookCurrent`,
`macroOverflowRowPicturesTheWholeTool`, `macroPinnedMenuTicksFollowTheirState`,
`macroToolCodeSaveRefusesCodeThatDoesNotCompile`, `macroToolbarBandIsAsDeepAsAStrip`. L is every test whose
pictures show a paint toolbox or a Draw window. Each unit from U2 to U6 changes the toolbox or the window, so each
one's predicted set is about L, plus the tests it ports and adds.

Of the 33 tests that name a paint identifier (§1.12), 8 pass under both stand-ins: a name is not a picture. Both
runs used the mouse at dpr 1; the finger and dpr 2 sets are measured by each unit.

## 8. Rejected alternatives (do not re-attempt)

- **P1, two apps** (keep the old Draw as "Hackable paint"): two paint systems to maintain. Owner chose P2.
- **P3, tools as real classes** edited in the code browser: undoes the November tool-as-object work, and a class
  edit changes the tool for everyone in the world, which is the "system" edit scope rejected below. Superseded
  2026-12-08: `archive/paint-tools-as-classes-plan.md`.
- **Stock recipes as methods of a recipe class, their text read from the meta-object**
  (`Class.nonStaticPropertiesSources`): every gate would read them with no gate work. Not chosen: a surface takes
  its tool up synchronously, and whether a class's member text is at hand synchronously in a page booted from a
  pre-compiled image with lazy sources was not verified. Strings are always present (D11 as decided), and the
  syntax gate learns to compile them (§9 O9). Superseded 2026-12-08: `archive/paint-tools-as-classes-plan.md`.
- **K1, keep stretching**: every reference paint app has its own pixel size; a rescale on resize reads as a bug.
- **A drawing pixel grid independent of the page's pixel ratio** (the draft's proposal): its premise was false.
  A saved drawing carries its ratio and is resampled at load (§1.1), so nothing mismatches, and a second pixel
  model would sit beside the one every canvas uses.
- **A drawing that follows its window until the first stroke**: it needs the pane to size its content by a rule,
  for a gain "Canvas size…" already gives. A fresh drawing has one stated size (D14).
- **A Draw window that scales to fit in view mode**: a mode flip would move pixels and the payload would need two
  layouts. A drawing scales to fit where its container does it today: outside its Maker.
- **The house touch grammar on a scrolling drawing** (a finger drag pans, a hold paints): the same gesture would
  change meaning with the window's size. Owner chose D16.
- **A two-field prompt for "Canvas size…"**: a new prompt kind for one row. The text prompt reads `W x H`.
- **Undo B** (one history per holder: undo can change a drawing you can't see), **C** (a world-wide undo: a separate
  large project; A does not block it), **D** (undo only in a menu: hides a control every paint app shows).
- **Undo S1** (whole image per step: a pencil dot costs as much as a fill), **S3** (replay: edited tool code would
  repaint old strokes differently).
- **A drawing as a keyboard receiver with its own `_keysAreMine`** (the draft's first route): a second copy of the
  sheet's gate rule and of the chord reading, and the next undoable widget would add a third. One route (§4.6).
  The sheet stays a receiver: arrows are its own keys, not a verb every focus shares.
- **Undo and Redo in `app-kit`** (the draft): the property family lives in `authoring`, which `app-kit` cannot
  derive from. They stand beside Bold.
- **A pending stamp as a child of the canvas**: the canvas stretches every child over the drawing (§6 S5).
- **A commit that waits for warm glyphs** (stamp at a later cycle): a stroke made meanwhile would land UNDER the
  text. The event is held instead, the owner's design for the drop.
- **A drop that makes a pending stamp instead of stamping**: changes a tested behaviour and needs the movable
  stamp of phase 2.
- **"More colours…" keeping a custom colour of its own**: the size dots already show the current ink; the cell's
  state is derived (active while the ink is none of the twelve).
- **A variant calling another tool's recipe**: a variant composes verbs, not tools; "spray then smudge" is two
  verbs in one recipe.
- **Edit scope**: the system (one person's whim changes everyone's), the window (undocking hides the window's
  tools; a good edit redone per window), the drawing (tools are not part of a picture), and **edit-in-place plus a
  "back to standard" row** (loses having both; that row would be thrown away).
- **T2 flyout cells** (14 tools fit), **T3 an options bar** (dropped 2026-11; a variant IS "the same tool set
  differently").
- **A foreground/background colour pair**: a finger has no right-click.
- **Number styles** (rendered 2026-12-02): 10 px (thin on SWCanvas), 12 px (heavy, wide), no knockout (no real
  gain but no protection), regular weight (faint at dpr 1), a filled disc (reads as a notification count, smudges at
  dpr 1), upper-right (reads as an exponent, hits the spray's dots).
- **Corner marks in dev or edit mode**: the owner ruled no marks in any mode.
- **Renaming `CodeInjectingSimpleRectangularButtonWdgt`** in this arc: its name is history, and a rename is a
  whole-tree sweep that proves nothing here.

## 9. The architecture questions, ruled

The owner's ambition: **a few code patterns that compose and multiply one another**, so that a vast variety of
features comes from a few composable ones. O1 to O14 were the draft's questions; O15 to O22 are the ones it
missed. Each is ruled by the review (2026-12-02) unless it says the owner ruled it.

- **O1 — Undo as a protocol across apps.** RULED: yes, four verbs and one resolver (§4.6, N1). The caret answers
  them for text (it owns the restore), a drawing for its picture. The cells live in `authoring/` beside the
  property family. Which Makers show the cells: the owner, D15 (Draw only, for now).
- **O2 — One keyboard route for undo.** RULED: one world-level route for the verbs every focus shares, reading
  the one chord table; receivers stay for keys that are a widget's own (§4.6, §8).
- **O3 — The docked fallback.** RULED: a family rule, in one line of `editableEditorFocus` (N3): a window may name
  its own subject for its tools. Harmless where no window names one.
- **O4 — Editing tools beyond paint.** RULED: paint only in this arc (§3.2, answer 2). The opener is already general;
  what differs is whose the code is. The variant record holds nothing paint-specific, so a later arc that makes
  property tools recipes reuses it. Named for what it is today (`drawingToolVariants`): a generic name with one
  kind behind it would be a guess. Filed in BACKLOG.
- **O5 — The tray across holders.** RULED: by piece, with ONE rule (§4.5): a cell writes on its band's host, a
  surface reads a piece from the nearest window wearing a band for that piece, else the person. This is today's
  rule with the word "tool" replaced by "piece", so it is no harder to explain: "a band works for the window it
  is docked on, else for you".
- **O6 — A Maker with several toolbars.** RULED: `_buildToolbars` answers a list; the six Makers are renamed onto
  it (no second hook); the "Toolbar" row brings back what is missing (§4.5).
- **O7 — Derived toolbar items.** RULED: yes, general, as a KEYED roster reconciled on the announces a toolbar
  already hears (§4.8, N5). S4 showed the grid takes it.
- **O8 — The pixel model and embedded drawings.** RULED: the house model, unchanged; the draft's mismatch does
  not exist (§0.3 reframe 4, §8). An embedded drawing is today's page, stretching in its container as today.
- **O9 — Where stock recipes live, and gating them.** RULED: strings on `DrawingTool`'s class side (D11), under
  three checks. (1) The syntax gate gains ONE rule: each stock recipe member must compile, the way a tool compiles
  a member (`DrawingToolBase._evaluateAgainstMe`: `compileFGCode`), so a broken stock recipe fails the build and
  not a person's first stroke. The rule is registered and planted like every gate rule; the execution prompt
  carries the grant for it. (2) The dead-method gate already reads strings as code (§1.11), so a verb that only
  recipes call is reached, with no gate work. (3) A misspelt verb in a recipe is caught at RUN time: every stock
  tool has a test that paints with it (U2, U5), and a tool member that throws fails that test. The
  unresolved-sends gate is left alone: it would see paren calls only, and recipes are written without them.
  Superseded 2026-12-08: `archive/paint-tools-as-classes-plan.md`.
- **O10 — One seeded random source.** RULED: `SeededRandom` in core, integer-only; the plots classes move onto it
  in U5 and their own generator is deleted, their pictures recaptured as a predicted set.
- **O11 — The pending stamp as a general mechanism.** RULED: a child of the GLASS, one commit verb shared with the
  drop path, one cold-text question, not liftable in this arc (§4.7). A drop stamps at once, as today.
- **O12 — The hacking spirit.** RULED: the vocabulary of §4.3 is the contract, §10.2 its acceptance (six variants
  as a SystemTest), and the verbs are made findable (§4.9). A variant composes verbs, not tools.
- **O13 — Variant identity and sharing.** RULED: build nothing and reserve nothing. The record is a plain keyed
  record; giving one away is a later design that will choose its own shape.
- **O14 — Where Undo/Redo stand.** The owner, D15: the paint toolbox's first row, in Draw only for now.
- **O15 — A cancelled press.** RULED: the glass answers `pressCancelled`: the open undo step is rolled back, the
  preview cleared, no hook called (§4.3, §4.6).
- **O16 — Touch on a scrolling drawing.** The owner, D16.
- **O17 — The shadow on a stamp.** RULED: the stamp verb takes the picture options; the drop keeps its shadow, a
  commit and a recipe's stamp paint none (§4.7).
- **O18 — A band with no tool cells and the tray's transfer.** RULED with O5: `drawingPiecesHeld()` replaces the
  yes/no of `holdsDrawingTools`.
- **O19 — The pane's look.** RULED: the window body's tone through `_defaultPaneFill`, so the sheet reads as a
  page on the window, as the page gutter does in every Maker. The pane's own default (paper) hides a drawing that
  fits (picture on the review page).
- **O20 — The colour band's order, the default window.** The owner, D13 and D14.
- **O21 — What a pending text does when the tray changes.** RULED: nothing in this arc; ink and size are read when
  it opens. Filed when U6 lands.
- **O22 — The Theme's edit-mark roles.** RULED: deleted with their one reader (U2).

For the owner's second look (rulings a person would see): a focused drawing shows no selection ring (§4.6); a
spray held still does not keep spraying (§4.3); a text left pending stays a text until the next press on the
drawing (§4.7); a fresh drawing does not follow its window (§8); the twelve palette values (§4.5).

## 10. Later, and what the vocabulary must allow

### 10.1 Phase 2 (a later plan; BACKLOG)

Rectangle selection, a pending stamp the person can move (so: moving a selection, nudging a text before it
commits), copy and paste, PNG import and export (a drawing's `$Canvas` record already holds a PNG), a dropped
widget held as a pending stamp, a pending text that follows the tray.

### 10.2 Variants a person should be able to make in a few lines (the vocabulary's acceptance test)

Spray wider or denser; pencil always 1 px or always red; a higher fill tolerance; rounded rectangles; a rainbow pen
(colour from `strokeLength`); a kaleidoscope pen (each segment mirrored around the centre, 2 or 4 copies); a dashed
pen; a speed brush (width from the distance between moves); a sketchy pen (seeded wobble); a calligraphy nib; a
confetti spray; a stamp brush (a star every 15 px); a string-art line (keep every intermediate line); an ellipse
from its centre; star, heart, arrow and polygon shapes; a text stamp of the time (`openPendingText`); a widget
stamp. Two small general additions serve several of these and are made when U7's test needs them:
`Color.fromHueSaturationLightness` (the inverse of the existing `hueSaturationLightness`) and a point mirrored or
turned about another. **The SystemTest of U7 writes six** (a wider spray, an always-red pencil, a rainbow pen, a
dashed pen, a string-art line, an ellipse from its centre), none with trigonometry (its last bits differ between
engines). Not easy, by design or by cost: smudge and blur (pixel read-write per move, slow on SWCanvas), per-tool
options UI, pen pressure and multi-touch, changing the rest of the app, a variant's own icon.

## 11. References

- `Fizzygum/docs/architecture/toolbars.md` — the toolbar kit, tool kinds, holders, docking, paint (§4).
- `Fizzygum/docs/architecture/lint-and-static-checks.md` — every gate, and §3b on answering a finding.
- `Fizzygum/docs/architecture/viewports-and-planes.md` — the scrolling pane, the scrolled-content contract.
- `Fizzygum/docs/architecture/visual-design-system.md` — the theme, the tool cell's look, icons vs glyphs.
- `Fizzygum/docs/architecture/widget-authoring-guidelines.md`, `input-and-gestures.md`,
  `serialization-duplication-reference.md`.
- `Fizzygum-tests/CLAUDE.md` — writing macro tests, the finger axis, recapture; `Fizzygum-tests/DETERMINISM.md`.
- `Fizzygum-tests/.scratch/paint-app/` — the review's work: `spikes/` (the five probes, their measures and
  pictures), `prediction/` (the two stand-in preludes and the suite logs), `review/index.html` (the layout
  pictures the owner ruled D13 and D14 on).
- `Fizzygum-tests/.scratch/paint-app/BRIEF.md`, `LEDGER.md`, `EXECUTE-PROMPT.md` — how the execution loop runs,
  its record, and the prompt that starts it.
- `Fizzygum-tests/.scratch/paint-variant-badges/` — the number-style probe and its review page (D10).
- Workspace memory (the owner's standing rules): clean, minimal, uniform architecture; ratchets must not dictate
  design; a control must work by touch; symbols: glyph vs icon by meaning; plans must be self-contained; plan on
  Fable, execute on Opus; ask before commit and push; visual reviews as local html.

## BACKLOG detail

### Undo and Redo cells in the other Makers' toolbars

The two cells are property tools on the undo protocol (§4.6) and ship in the paint toolbox only (D15). In a Docs
window they would undo typing today, with no further code; in Sheets, Slides and Dashboards they would be dimmed
except while a text is typed, since those apps keep no history of their own operations. Docs first (two items in
its toolbar's list and a recapture of its pictures); the others when their content answers the four verbs.

### Paint, phase 2

§10.1: rectangle selection, a pending stamp the person can move, copy and paste, PNG import and export, a dropped
widget held as a pending stamp, a pending text that follows the tray. A later plan; the pending stamp (§4.7) and
the `$Canvas` record are what it builds on.

### Tools outside paint are not recipes

§3.2 answer 2 and §9 O4. "Edit code" and variants exist for paint tools, whose code is the person's text. A
property tool's act is class code, edited in the code browser for the whole world. Making every toolbar tool a
person's recipe with variants is a redesign of the property family (what a recipe of Bold is, where its mirror
and its icon live); the variant record of §4.8 is already free of paint.

### A press on a drawing does not stop its pane's glide

Filed by U1's review A (A7). `CanvasGlassTopWdgt.pressBegan` keeps the press while a tool is in reach (§4.2, D16),
so the pane's own `pressBegan` (`ViewportWdgt`), which calls `_stopScrollStep`, never runs for a press on the
drawing. A flick on the pane's margin followed within about 0.2 s by a stroke lays paint while the drawing still
slides under it. Interactive only: glides are suppressed during tests. A fix stops the glide of the pane showing the
drawing at the glass's press, through the pane's own verb.

### A stroke dragged off its drawing onto another drawing

Filed by U1's review B; OWNER-PENDING (what a person feels, which neither the plan nor the pictures cover). Before
U2 a drawing laid paint on every pressed move over it, wherever the press began: `ActivePointerWdgt` sends
`pressMoved` to every widget under the pointer, and the glass applied its own holder's tool there, so a stroke begun
on one drawing and dragged across another window's drawing painted that second drawing with the second window's tool
(seen in U1's difference page). Since U2 a stroke is a press of ONE glass (§4.3): a pressed move over a glass that
heard no press opens no stroke there and is a hover (the pointer's own rule: a paint tool lays paint under the primary
button and previews under any other), so ink stays on the drawing the stroke began on, as in most paint programs
(`macroFastPencilStrokeHasNoGaps`, rule (f)). The question stays: keep that, or let every drawing a stroke crosses
take ink? The second needs a stroke opened mid-gesture on a glass that heard no press, with an ending no press
audience gives it: a mechanism the plan does not name.

### A finger held on a drawing with a tool in hand lays the press dot, then opens the drawing's menu

Filed by U2's preparation, from the pointer's contract (`ActivePointerWdgt`'s header: a hold that opens a menu ends
its press normally, `pressEnded` at the release; `pressCancelled` comes at a scroll, a lift, an abort, a close).
OWNER-PENDING (what a person feels). A stroke opens at its press and the stock tools lay a dot there (§4.4: a tap
paints a dot), so a finger held on a drawing with the pencil in hand leaves the dot under it, then the drawing's menu
opens ("Canvas size…", the user-mode opener). A mouse's right-click lays nothing. Landed: the dot stays (the two rules
as written). The other answers: the hold takes its dot back when the menu opens (the pointer's ending contract would
read a hold that opens a menu as a cancelled press), or a tool's first dot waits for the finger to move or lift.

### A macro that does not compile stalls the next test

Found by U2's first presuite (2026-12-03): two new tests whose macro did not compile each stalled their shard on the
test after them. `Macro.start` (`src/macros/Macro.coffee`) sets `world.macroToolkit.aMacroIsRunning = true` and then
compiles (`evaluateString`); the compile throws, the player fails the test as a command exception and stops it
(`AutomatorPlayer`'s step catch), and the flag stays on, so the next test waits for a macro that never runs. Loud
(the runner abandons the shard: `SHARD_INCOMPLETE`), never a false pass; its cost is a lost run. A fix sets the flag
once the macro compiled, or clears it in the step catch.

### The macro-source gate misses a name that starts with "Macro"

Found by U2's first presuite (2026-12-03). `Macro._replaceMacroInvocationWithYieldingInvocations` turns every
`…Macro` not followed by `(` into a `yield from …Macro.call this, …`, so `MacroToolkit.dragFloorMs` in a macro's code
became a call (in a `=>` function, a compile error: "yield cannot occur inside bound (fat arrow) functions").
`check-macro-source-discipline.js` rule 3 says "Macro" may appear only as a TRAILING suffix, but its pattern
(`\b[A-Za-z_][A-Za-z0-9_]*Macro[A-Za-z0-9_]+`) needs a letter before "Macro", so a name that starts with it passes.
The two tests now read the floor through the toolkit (`@constructor.dragFloorMs`). OWNER-PENDING, as a change to
what an existing gate judges: widen the pattern to the rule as written (comments are rewritten too, harmlessly, so
the scan stays on code), or leave it.

### A press ending that throws leaves the pointer's button down

Found by U2's review A (2026-12-03). `ActivePointerWdgt._endPressAt` tells each member of the press's audience
`pressEnded` in turn, and the release's handler clears `@mouseButton` only after it. A receiver that throws (since U2,
a person's tool with a `strokeEnded` member that throws: the glass runs it from `pressEnded`) skips that clearing, and
the members still in the audience are not told. Until the next press, a move with no button is routed as a pressed
move (`@mouseButton` still "left"), to every widget under the pointer. On a drawing that is a hover (a pressed move
with no stroke open previews), so the paint surface is unharmed; what a pressed move does to every other widget it
reaches was not traced. The error itself is reported (the gesture's catch). The cause is the pointer's: its own state
is not settled whatever a receiver throws, a gap older than U2. A fix ends the press's bookkeeping in a `finally`
around the audience's endings.

### A finger's first press on a drawing whose tool cannot be made is lost

Found by U2's review A (2026-12-03). A person's tool made from a record with a member it cannot make throws ONCE, at
its making, to the asking gesture's catch (the owner's ruling), and is a stand-in from then on. Under a finger the
first ask is the press itself: `ActivePointerWdgt.processPointerDown` starts the press-and-hold recognizer before it
sets the button, the recognizer asks the glass `ownsDragsStartingOnMe` (does a tool stand in my reach?), and the
making throws there, so that press opens no stroke, reaches no audience and is reported once; the next press paints
with the stand-in. Under a mouse the first ask is a hover, so no press is lost. Low: one press, once per broken
record, with its error said.

### A carried widget released on a drawing pane's fattened bar lands unstamped

Filed by U1's checkpoint 3 (the worker's open question), by reading, not measured. A carry with no button held
(after a developer's "Pick up") sends hover moves, which fatten a pane's scroll bars within a bar's width of its
right and bottom edges; a release there meets the bar, which names no receiver, and the climb reaches the pane, which
takes the payload as released into its plane (`ViewportWdgt.dropReceiverForPointsOnMyBody`, its stated limit, the
same on every viewport). On a Drawings Maker's pane that leaves a live widget in the plane beside the drawing instead
of a stamp on it, against "the room around the drawing is the drawing's" (§4.2). A mouse drag under a held button
and a finger keep the bars thin, so only a buttonless carry reaches it. A fix routes a drop the pane takes to its
drawing's receiver (`receiverOfDropsAroundMe`), as its body already does.

## BACKLOG ledger

The closed items this plan owned, moved VERBATIM from `docs/BACKLOG.md` as each closed, ticked, with what
closed it after the item.

- [x] **An inspector saved open on a paint tool restores a detached copy of it** — the copy's Save writes its whole member record over the person's, so an edit made since through the cell's "Edit code" is lost — reachable, low; by reading, not pressed.
  CLOSED by U7 (2026-12-04): a stock tool is never edited, and a tool that is not the person's own for its key -- a
  restored copy among them -- makes a new variant when it is edited (`DrawingToolBase.sourceChanged`), so no edit
  writes over the person's. What the person then sees is an owner question in BACKLOG ("A Save in an inspector
  restored from a file makes a new variant").
- [x] `archive/layout-regressions-2026-07-icons-plots-editghosts-plan.md` §8-C follow-up 4a: FizzyPaint canvas-resize ghost — fix identified, couldn't reproduce to verify
  CLOSED by U1 (2026-12-02, `e596a5f8`): the drawing keeps its own size in its pane, so the edit and view toggle
  the ghost was recorded under no longer resizes it, and a real resize reconciles both buffers to the committed
  extent (`StretchableCanvasWdgt._reLayoutSelf`), the front buffer whenever its physical size differs: the
  hardening the item names. Closed at U8 by reading; nothing was reproduced.
- [x] **A never-painted drawing dragged into a document loses its strokes at the next resize** — the stack gives its page a ratio, so the first paint never marks it painted and the next extent change remakes the painting (`StretchableCanvasWdgt._reLayoutSelf`; U4's review, traced, not run) — reachable, medium.
  CLOSED 2026-12-04, after the loop (the owner's word): a probe found the traced path not taken -- a document's
  stack sizes a drawing's page as a leaf through the pure measure (`preferredExtentForWidth`), which writes no
  ratio -- but the defect it names was real where a first paint takes no ratio: a canvas out of any page (picked
  up alone) painted while showing the paper, and lost its painting at its next resize. The first paint now fixes
  the grid and marks the drawing painted wherever the canvas stands, the ratio taken only from a page holding none,
  and a cancelled first stroke gives back only a ratio its paint took (`StretchableCanvasWdgt.getContextForPainting`,
  `cancelStep`); `SystemTest_macroADrawingOutOfAnyPageKeepsItsStrokes`.
