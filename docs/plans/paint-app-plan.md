# The paint app: from a hackable demo to a basic, proper Draw — PLAN (DRAFT, for review)

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**STATUS: DRAFT 2026-12-02**, written by an Opus session from the owner's brainstorm of the same day.
Nothing is built. The next step is a REVIEW in a Fable session: a general fact-check, and an audit of how
uniform and composable the design is (§9 lists the questions that review must rule on). Only after that
review revises this file does an Opus session execute it. Until then, no unit below is started.

Lines cited as `file:line` were current at Fizzygum `ce3d71a5`. They drift. The method name or the quoted
code is authoritative: grep it fresh before trusting a line number.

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

1. **The "change behaviour" door already exists.** Every paint tool's context menu already has an "Edit code"
   row (`Widget._addEditCodeMenuEntry`, offered when the widget answers `_memberToEdit`). The corner mark is a
   second door to the same action, added by ONE line (`PaintToolbarWdgt._toolbarItems`:
   `new EditableMarkWdgt tool for tool in @_tools()`). Removing the marks keeps the trick whole.
2. **Thin editable recipes over a thick surface vocabulary.** Today a tool is raw canvas code in a string, so
   every real feature (joined strokes, fill, shape preview, undo capture) would make the strings long, and no gate
   reads code inside a string. Instead, the heavy work becomes ordinary class methods of the paint surface (the
   "glass", `CanvasGlassTopWdgt`), which the gates check, and a tool stays a short recipe a person can read and
   change: `@segment from, to, @ink(), @penSize()`.
3. **An edit makes a variant; it never changes what a name means.** Today an edit of "pencil" replaces the
   person's pencil everywhere, and the standard pencil is lost. Instead, editing a standard tool makes "pencil 2",
   a new tool of the person's, shown as a new cell beside the standard ones. "pencil" always means the standard
   pencil, for every holder and every person.

### 0.4 Mandate

Transform Draw into a basic proper paint app (§4) while keeping the hacking trick whole and unintrusive, by
composing Fizzygum's existing patterns (holders, property tools, the editor focus, keyboard receivers, stamping,
typed faces, the colour prompt, the person's record) rather than adding parallel mechanisms. Where the target
needs a mechanism that does not exist (an undo for something other than text; a toolbar whose items change;
a Maker with two toolbars), build it as a GENERAL mechanism other apps can use, and say so in this plan. Delete
what the change makes redundant (the edit mark class, the toothpaste tool, the stock-tool strings' current home).
Not a survey: every unit ends in working, tested, documented product.

### 0.5 The owner's decisions (2026-12-02)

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

### 0.6 Cold-execution protocol

1. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos clean, build FRESH. If not, stop and
   ask.
2. Read this file whole. Then read `Fizzygum/docs/architecture/toolbars.md` (§1 to §5), the files named in §1 below,
   and `Fizzygum/docs/architecture/lint-and-static-checks.md` §3b (how a gate finding is answered).
3. Check §9: every open question must carry a ruling (the review writes them in). If any still reads "OPEN",
   stop and ask the owner.
4. Run the units of §5 in order. Each unit: implement, `fg presuite` while iterating, then `fg gauntlet` (launched
   in the background with its log redirected, never piped), then the unit's own checks, then ASK the owner before
   committing (standing rule), unless the session's prompt grants commits.
5. Never weaken a gate to pass. A class-A finding (an invariant) is fixed at its cause or the unit stops. A class-C
   budget (a method ceiling, a stink count) moves with a dated reason when the right shape needs it; the shape is
   never contorted for a number.
6. Recapture only the predicted set, after looking at the difference page; build first (`fg recapture --auto`
   refuses a stale build).
7. Pictures for the owner are a LOCAL html file, opened, images beside it.

---

## 1. Today's mechanism, exactly

### 1.1 The Draw window

- `authoring/FizzyPaintApp.coffee:12` opens it: `world.openFrameWith (new ImageWdgt), (new Point 460, 400), (new Point 174, 114)`.
- `authoring/ImageWdgt.coffee`: `class ImageWdgt extends GenericPanelWdgt` (which extends `MakerDocumentWdgt`,
  a `FrameWdgt`). `colloquialName` "Drawings Maker". `representativeIcon` `SprayCanIconWdgt`.
  `_buildToolbar: -> new PaintToolbarWdgt`. `_makeStartingPayload` builds
  `StretchableWidgetContainerWdgt` → `StretchableCanvasWdgt` (the painting) → `CanvasGlassTopWdgt` (the glass,
  `overlayCanvas.underlyingCanvasWdgt = mainCanvas`), and disables drops on the container and the glass.
  `_buildDockedToolbarNoSettle` arms `'pencil'` on itself if nothing is armed ("born painting").
- `authoring/StretchableCanvasWdgt.coffee`: the painting lives in `behindTheScenesBackBuffer`, a canvas of
  `extent × ceilPixelRatio` physical pixels created at the first layout. `getContextForPainting` (line 128) is the
  one door every painter uses: it marks the widget changed, and at the FIRST paint it crystallises the aspect
  ratio on the container (`@parent.setRatio`) and records `extentWhenCanvasGotDirty`; every later call scales the
  context by `extentWhenCanvasGotDirty / current extent`. So the painting's resolution freezes at the first stroke
  and every later window resize rescales it (blurry when enlarged). `_paintImage` (line 157) draws a picture into
  the painting. `stampsDroppedWidgets: -> true` (line 191) and `_reactToChildDropped` (line 196) paint a dropped
  widget's `fullImage` into the painting and hand the widget back to the world.
- `authoring/StretchableWidgetContainerWdgt.coffee`: keeps its content's ratio once crystallised.

### 1.2 The tools

- **Stock code** is strings on the toolbar's CLASS side: `PaintToolbarWdgt.PENCIL_TOOL` (line 55), `BRUSH_TOOL`,
  `TOOTHPASTE_TOOL`, `ERASER_TOOL` (line 327), each a record `member name → CoffeeScript source`. The pencil's
  `applyToolAt` clears the glass, and on a left press stamps a 4×4 black rect at the pointer into
  `@underlyingCanvasWdgt.getContextForPainting()`; on hover it outlines the rect in red on the glass. Strokes are
  stamps at each pointer move, so a fast stroke has gaps. `PaintToolbarWdgt.stockToolMembers` (line 385) maps a
  key to its record.
- **The person's edits**: `User.drawingToolOverrides` (`User.coffee:50`), key → record, written by
  `User.overrideDrawingTool` (line 99), replaced wholesale by a world load (`replaceDrawingToolOverrides`, line
  115), saved with the world in the person's record (`Serializer._userRecord`, `serialization/Serializer.coffee:249`).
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
  stands in and that wears drawing tools, else the person.
- **The holders**: a window (`FrameWdgt.armedDrawingTool`, line 87; `armDrawingTool`, line 1867) or the person
  (`User.armedDrawingTool: 'pencil'`, line 40; `armDrawingTool`, line 81). Both answer the same pair.
  `ToolbarWdgt.noteDockedOn` / `noteUndockedFrom` (`app-kit/ToolbarWdgt.coffee:269`, `:281`) transfer the armed
  tool when a palette docks or undocks.
- **The button**: `CodeInjectingSimpleRectangularButtonWdgt` (`authoring/`) holds only `drawingToolKey`. `_holder`
  (line 91) = `ToolbarWdgt.hostWindowOf(@) ? world.user`. `isActiveTool` (line 96): the holder holds my key.
  `activated` (line 109) arms my key on the holder (a second tap puts it down). `_memberToEdit` (line 120) →
  `{subject: DrawingTool.of(key), member: "applyToolAt"}`.
- **Events a tool member can take**: the pointer sends `pressBegan`, `pressMoved`, `pressEnded`,
  `pressCancelled`, `hoverEntered`, `hoverMoved`, `hoverExited` (`ActivePointerWdgt.coffee`). The glass answers
  `hoverMoved`, `pressMoved`, `hoverExited`, and `Widget` answers `pressBegan`, so a tool member may NOT take those
  names. `pressEnded` is free (the toothpaste uses it). So today **a tool cannot hear its stroke begin**.

### 1.3 The edit door

- `Widget._addEditCodeMenuEntry` (`basic-widgets/Widget.coffee:5416`), added when `_memberToEdit?()?` answers;
  action `inspectMemberToEdit` (line 5099), which opens the inspector on that member. Only the paint tool button
  defines `_memberToEdit` today.
- `authoring/EditableMarkWdgt.coffee` (extends `UpperRightTriangleIconicButtonWdgt`): `activated: ->
  @parent?.inspectMemberToEdit()`. Only `PaintToolbarWdgt._toolbarItems` (line 369) creates it.

### 1.4 The toolbar kit (`app-kit/ToolbarWdgt.coffee`, doc `docs/architecture/toolbars.md`)

- A toolbar is a `ViewportWdgt` around a `ToolPanelWdgt` grid of 44 px cells (`Theme.toolThumbnailSize`), each
  face in a 32 px mark box. `depthInCells` (paint: 2) is the number of columns when docked on a side, rows when
  docked across the top or bottom. `dockSide` (default `'left'`). An overflow chevron takes what doesn't fit.
- A subclass is an ITEM LIST: `_toolbarItems` returns its items, built ONCE. `noteToolStatesChanged` (line 224)
  re-derives the cells' looks (active, hovered), not the item list.
- A Maker declares ONE toolbar through `_buildToolbar`; `FrameWdgt._buildDockedToolbarNoSettle` (line 1885) wraps
  it in a band frame and docks it at `toolbar.dockSide`, marking it `broughtByContent`. A side can hold several
  bands (built 2026-11-24). The frame's "Toolbar" menu row is offered while no band the content brought is docked.
- "Who does a toolbar work for": docked, its host window; floating (or inside a window as content), the person
  (`ToolbarWdgt.hostWindowOf`, line 195).
- Tool KINDS (toolbars.md §3): Mode (paint tools: set on the holder), Property (act on the editor focus), Creator
  (place a widget), Subject-less.

### 1.5 Property tools and the editor focus

- `world.editorFocusWdgt`, written only by `WorldWdgt._setEditorFocusNoSettle` (line 1939), set by the pointer on
  any press not excluded from focus tracking (a press in a toolbar or menu neither takes nor clears it). A widget
  answering `focusesAsAWhole` (the spreadsheet) takes the focus for any press inside it.
- `WorldWdgt.editableEditorFocus(hostWindow)` (line 2014): the focus, unless it is in view-mode content or not on
  screen; with a host, only while the host's content is it or contains it.
- `authoring/EditorContentPropertyChangerButtonWdgt.coffee`: the family contract is a SUBJECT, a VERB, ONE REFUSAL.
  A subclass names `verb` as data; `_subjectOfferingMyVerb` (line 124) is the focus's style subject when it offers
  the verb; `hasSomethingToActOn` (line 137) dims the cell when there is none; `activated` (line 143) refuses with
  no subject, else `_actOn` (line 155: calls the verb). Example: `BoldButtonWdgt` (`verb: "toggleWeight"`,
  implemented by `StringWdgt.toggleWeight` and `SheetCellStyle.toggleWeight`).

### 1.6 The keyboard

- Keys go only to `world.keyboardEventsReceivers` (`WorldWdgt.coffee:495`): the caret (added at line 3865) and
  the spreadsheet, which joins at construction (`spreadsheet/SimpleSpreadsheetWdgt.coffee:225`) and acts only while
  `_keysAreMine` (line 980): `world.editorFocusWdgt is @ and not world.caret? and` it shows on screen.
- The undo and redo chords are caret verbs: `CaretWdgt.chordVerbs` (`basic-widgets/CaretWdgt.coffee:139`, per
  keyboard family: `"Meta+z": "undo"` on a Mac, `"Ctrl+z"` / `"Ctrl+y"` on a PC), `CaretWdgt.chordOf` (line 165).

### 1.7 Undo today: text only

- Each `StringWdgt` keeps `undoHistory` / `redoHistory` (arrays of immutable `TextEditingState`), from
  construction (`StringWdgt.coffee:319`). `pushUndoState` (line 516), `popUndoState`, `popRedoState`,
  `forgetUndoHistory` (line 589; the sheet's formula bar calls it at each edit). The CARET drives it
  (`CaretWdgt.undo` / `redo`, around line 659), by keys only. There is no Undo button anywhere, and no undo for
  anything but text being edited: no undo for sheet operations, slides, window moves or drawings.

### 1.8 Stamping and cold glyphs

- A drop on a drawing stamps the widget (§1.1). A stamp keeps its pixels for good, so the hand HOLDS a release
  whose drop would stamp text whose SWCanvas glyph atlas is not loaded yet
  (`ActivePointerWdgt.landingWouldBakeColdText`, the "held drop"; test
  `SystemTest_macroColdTextDroppedOnADrawingStampsItsLetters`).

### 1.9 Colour choosing

- `Widget.pickColor` opens `ColorPromptWdgt` (a prompt whose value editor is a `ColorPickerWdgt`;
  `basic-widgets/Widget.coffee` ~line 5083). The sheet's fill tool (`authoring/FillColorButtonWdgt.coffee`, face
  `PaintBucketIconAppearance`) reaches it through `SheetCellStyle.pickFillColor` → `@sheet.pickFillFor`.
- `basic-widgets/BackBuffer.coffee:114` `pixelColorAt` reads a pixel as a `Color`.

### 1.10 Determinism

- The suite compares pictures byte for byte. `Math.random` is a gated stink (`math-random`); the only seeded source
  is `GraphsPlotsChartsWdgt.seededRandom` (`graphs-plots-charts/GraphsPlotsChartsWdgt.coffee:38`), built on
  `Math.sin`, a member of one plots class, not a shared utility.
- SWCanvas has no anti-aliasing; the native canvas does. A flood fill on native meets anti-aliased edges.

### 1.11 Gates that touch paint

- No gate compiles the code INSIDE the stock tool strings (the syntax gate, `buildSystem/check-coffee-syntax.js`,
  compiles `.coffee` members; a string is a string).
- `buildSystem/check-stinks.js`, stink `raw-chrome-color`: four sanctioned entries name
  `authoring/PaintToolbarWdgt.coffee` members `@PENCIL_TOOL` (3), `@BRUSH_TOOL` (3), `@TOOTHPASTE_TOOL` (5),
  `@ERASER_TOOL` (3), "a paint tool's members' source text, which the user reads and edits: content". An entry
  fails once its member holds a different count, so moving or editing those strings means editing these entries.

### 1.12 Tests that touch paint

33 SystemTests name a paint identifier (grep of `Fizzygum-tests/tests` for
`PaintToolbarWdgt|toothpaste|DrawingTool|EditableMark|ImageWdgt|Drawings Maker|armDrawingTool|CanvasGlassTop|StretchableCanvas`,
2026-12-02). Among them: `macroPencilPaintsStrokeOnLeftDrag`, `macroPaletteDockUndockKeepsTheTool`,
`macroTwoDrawingsKeepTheirOwnTools`, `macroDrawingToolReachesEveryDrawingOfItsHolder`,
`macroEditMarkAndMenuRowOpenTheSameMember`, `macroToolCodeSaveRefusesCodeThatDoesNotCompile`,
`macroToolMemberThatCannotBeMadeErrsOnce`, `macroColdTextDroppedOnADrawingStampsItsLetters`,
`macroViewModeBareDrawingTakesNoPaint`, `macroDrawingsMakerReEnableEditing`, `macroToolbarBandIsAsDeepAsAStrip`,
`macroToolbarDocksAtTheDepthItFloatsAt`, `macroOverflowRowPicturesTheWholeTool`, `macroSuperToolbarOpensEveryToolbar`.
Re-run the grep at the start of each unit; the predicted recapture set of a unit comes from it.

---

## 2. Why it is shaped this way

- **Tools as strings, compiled on the glass**: the original demo injected code into the canvas (hence the class
  name `CodeInjecting…`). The November 2026 inspector work made a tool an object a person edits in the inspector
  (`DrawingTool`), kept each member as source text (what the person's record saves and the glass compiles), and
  moved edits to the person so that every palette and every drawing agree on what a key means. The review should
  confirm, from `docs/archive/INDEX.md` and the inspector plans, any further reason recorded for text over class
  methods.
- **Holders hold a key, not a tool object**: a holder's fact outlives every palette that shows it, and a key
  serialises trivially (`CodeInjectingSimpleRectangularButtonWdgt` header).
- **The stretchable canvas**: the image widget was designed to sit in documents and stacks and keep its look when
  resized; painting was its edit mode ("the paint program and the image widget use the same editing pattern as the
  text editor and the text widget", `ImageWdgt` header).

Those reasons still hold for the trick, and the plan keeps them: recipes stay text, edits stay the person's,
holders keep holding keys. What changes is the SIZE of what is text (thin recipes), what an edit does (variant,
not override) and what the canvas is in its own Maker (its own pixel size).

## 3. The distilled argument

- A proper paint app needs a dozen tools, colours, sizes, undo and text. Written the current way (each tool raw
  canvas code in a string), that is several hundred lines no gate reads, and each tool reinvents segment drawing,
  preview and undo capture. Moving the shared work into the surface's class gives one checked implementation and
  short recipes. The recipes stay the hackable part, so the trick survives and gets better: a person edits ten
  readable lines, not eighty.
- Fizzygum already has the patterns this needs, each built for another app: holders and their transfers
  (paint), the property-tool family and the editor focus (Docs, Sheets), keyboard receivers gated on the focus
  (Sheets), the drop-stamp with its cold-glyph hold (Draw), typed faces on tool cells (Docs' B and I), the colour
  prompt (Sheets' fill, every widget's Color…), the person's saved record (paint). The plan composes them. The
  three genuinely new mechanisms (an undo outside text, a toolbar whose items change, a Maker with two bands) are
  each built general (§9 asks the review to check that).
- Variants fix the one conceptual flaw of today's editing (a name whose meaning changes under the person's feet)
  and make the trick safer: the standard tool is never lost.

---

## 4. The target

### 4.1 The window

- **Toolbox** docked left, 2 columns × 7 rows, in this order (row by row):
  Undo | Redo, Pencil | Brush, Spray | Eraser, Fill | Picker, Line | Text, Rectangle | Ellipse,
  Filled rectangle | Filled ellipse. Then the person's variants, appended, two per row. (Undo/Redo first so
  variants grow at the end without separating the standard tools from the edit actions.)
- **Colour band** docked at the bottom, two rows deep: 3 size cells, 12 colour cells, "More colours…". 16 cells
  = 8 columns × 2 rows, 352 px of cells.
- **The drawing** in the remaining area, shown 1:1 on a desk-coloured margin, scrolling when the window is smaller.
- **Default window size**: large enough to show the 7-row toolbox and the full band without the overflow chevron
  (about 560 × 520; compute it from the theme metrics in U3, never hard-code a measured pixel count where a
  metric exists). The default canvas size: the content area of that default window, rounded (to decide in U1).

### 4.2 K2: the canvas has its own size

- A drawing has a **pixel size W × H** of its own, set at creation and changed only by "Canvas size…" (a menu row on
  the drawing, a two-field prompt). Growing adds paper on the right/bottom; shrinking crops (an undo step that
  keeps the whole old image, §4.6).
- **In its own Maker (edit mode)** the drawing is shown at 1 drawing pixel = 1 logical pixel, top-left aligned on a
  margin, inside a `ViewportWdgt` that scrolls when the window is smaller. Resizing the window never rescales it.
- **Placed elsewhere** (a drawing inside a document or a slide, or a Draw window in view mode), it scales to fit
  its box, as today. OPEN for the review (§9 O8): whether "placed elsewhere" is still an `ImageWdgt` window, and
  which of today's `StretchableWidgetContainerWdgt` behaviours survive.
- **The pixel model** is OPEN (§9 O8): today the buffer is `logical extent × ceilPixelRatio`, so a drawing made at
  dpr 2 holds four times the pixels of one made at dpr 1, and a drawing saved at one dpr and loaded at another
  mismatches. The draft recommends a dpr-independent pixel grid (what "its own pixel size" literally means, and
  what PNG export will need), shown at 1 drawing pixel per logical pixel; the cost is softer strokes on a dpr-2
  screen unless the grid density is 2.

### 4.3 The surface vocabulary (on `CanvasGlassTopWdgt`, ordinary checked class methods)

Names are proposals; U2 fixes them, and every one is documented in the class with what it paints and what it
reports to undo.

- **Reading the tray**: `ink()` (a `Color`), `penSize()` (the size step's pixels for this tool: the recipe maps a
  step 1/2/3 to pixels, so a variant can change the mapping).
- **Stroke state**: `previousPoint()`, `strokeStart()`, `strokeLength()` (distance drawn so far); hooks the glass
  CALLS on the tool if it defines them: `strokeBegan(pos)`, `strokeEnded(pos)` (the glass hears `pressBegan` and
  `pressEnded` and forwards, which closes the "a tool cannot hear its stroke begin" gap of §1.2).
- **Painting** (into the drawing, each reporting its damage rectangle to the stroke's undo step):
  `segment(from, to, ink, size)` (round caps, joined), `dot(at, ink, size)`, `sprayAt(at, ink, radius, density)`,
  `fillAt(at, ink, tolerance)`, `shape(kind, from, to, ink, size, filled)` with `kind` one of `line`, `rectangle`,
  `ellipse`, `roundedRectangle`, `polygon(points)`, `stamp(widget, at)` (a picture of a widget, the drop-stamp path).
- **Preview** (on the glass only, cleared at the next move): `previewShape(...)` with the same arguments as
  `shape`, `previewDot(at, size)` (the brush outline under the pointer), `clearPreview()`.
- **Reading pixels**: `pixelAt(at)` (`BackBuffer.pixelColorAt` underneath).
- **Randomness**: `random()`, repeatable: a shared seeded integer generator (§9 O10), reseeded per stroke from a
  counter, so replays paint the same.
- **Escape hatch**: `paintContext()` hands the raw canvas context; a stroke that used it gets a whole-image undo
  step (the surface cannot know its rectangle).

### 4.4 The tools as recipes

Each stock tool is a record of a few short members, living on the tool's class side
(`DrawingTool.stockMembers key`, D11), not on the toolbar. Sketches (the U2/U5 code is authoritative):

| Tool | Recipe in one line |
|---|---|
| Pencil | `segment previousPoint, pos, ink, 1` while pressed; hover: `previewDot pos, 1`. |
| Brush | `segment` at `penSize` (steps 2/6/14 px). |
| Spray | `sprayAt pos, ink, penSize` (radii 8/16/28) at every move while pressed. |
| Eraser | `segment` in the paper colour at `penSize` (steps 6/14/30). |
| Fill | on `strokeBegan`: `fillAt pos, ink, tolerance`. |
| Picker | on `strokeBegan`: set the holder's ink to `pixelAt pos`, then re-arm the previous tool (as MS Paint). |
| Line | preview `line` from `strokeStart` while pressed; `shape line` on `strokeEnded`. |
| Rectangle, Ellipse, Filled… | as Line, with their kind and `filled`. |
| Text | on `strokeBegan`: open a pending text at `pos` (§4.7). |

The roster of keys and their icons is DATA in one place (the toolbox reads it); a key's meaning (its members) is
the tool's class's.

### 4.5 The tray and the colour band (T1, T4)

- Each holder (a window, the person) holds `armedDrawingTool`, `ink` and `sizeStep`, with one write each (the
  `armDrawingTool` twin), announced like the tool is (`world.dataflow?.markNonValueChange`). Docking and undocking
  transfer the whole tray as they transfer the tool today.
- **Choice cells**: a cell is active while its holder holds its value. Today's `isActiveTool` is that rule for
  tools; the colour and size cells use the same rule for ink and size step (one look, the active plate).
- **The colour band** (`PaintColorsToolbarWdgt`, a `ToolbarWdgt`, `dockSide: 'bottom'`, `depthInCells: 2`): 3 size
  cells (dots of the step's size in the current ink: the current-colour well), 12 swatches (palette as content
  data, sanctioned for `raw-chrome-color` like the tool strings), and "More colours…", which opens the colour prompt
  through `Widget.pickColor` (the same door as the sheet's fill and every widget's Color…) and shows the chosen
  custom colour on its face.
- **A Maker with two bands**: `ImageWdgt` docks the toolbox and the colour band. How a Maker declares several
  toolbars, and what the "Toolbar" menu row means then, is OPEN (§9 O6).
- **All cells 44 px**, touch-workable (the owner's 44 rule), checked under the finger leg.

### 4.6 Undo and redo (A + S2)

- **History per drawing** (`DrawingHistory`, or a better name from the review), in memory only: not saved, not
  copied with a duplicate, gone with the drawing. Linear: a new step after an undo drops the redo list. Capped by
  memory per drawing (e.g. 20 steps or ~30 MB, whichever first).
- **A step**: at `strokeBegan` the surface copies the whole image once; the painting verbs widen the stroke's
  damage rectangle; at `strokeEnded` the step keeps only that rectangle of the copy (and drops the copy). A raw
  `paintContext()` stroke keeps the whole copy. Undo saves the rectangle's current content as the redo image,
  then puts the old one back.
- **What is a step**: one press-to-release (stroke, shape, fill, spray), one committed text, one dropped widget
  stamped, one canvas size change. Not a step: choosing a tool, ink or size; editing a tool's code.
- **The buttons**: `UndoButtonWdgt`, `RedoButtonWdgt`, property tools (`verb: "undo"` / `"redo"`), dimmed while
  the subject cannot undo/redo (the family's `hasSomethingToActOn`, extended to ask `canUndo` / `canRedo`).
  The drawing (the widget that takes the editor focus as a whole, §9 O1) answers `undo`, `redo`, `canUndo`,
  `canRedo`.
- **Docked fallback** (D6): a docked Undo acts on the focus while it is in its window's reach, else on its window's
  drawing. Whether that is an Undo-only exception or a family rule is OPEN (§9 O3).
- **Keys**: the drawing joins `world.keyboardEventsReceivers` and acts on the undo/redo chords while it is the
  editor focus and no caret is live (the spreadsheet's `_keysAreMine` rule), reading the chords from the one table,
  `CaretWdgt.chordVerbs`. Whether this should instead be ONE world-level route from the chords to the focus's
  `undo`/`redo`, shared with text, is OPEN (§9 O1, O2).
- **While a text is pending** (§4.7), it is the focus and has a caret, so undo undoes typing (the existing text
  undo). Once committed, the next undo removes the text as one drawing step.

### 4.7 The text tool and the pending stamp

- **The pending stamp** is ONE mechanism on the drawing: a widget HELD on the drawing, above the glass, editable
  and movable, until it is COMMITTED (painted into the pixels through the drop-stamp path, `_paintImage` of its
  `fullImage`, behind the cold-glyph hold of §1.8) or CANCELLED (removed). Commit is one undo step. This arc uses it
  for text; phase 2 reuses it for a moved selection and a paste.
- **The text tool**: a press on the drawing commits any pending text, then opens a new pending text (a
  `TextWdgt`, ink and size from the tray: size steps 12/18/28 px) at the press, with a caret. Commit: a press
  elsewhere on the drawing, a tool change, or the focus leaving. Cancel: Esc. Enter makes a new line.

### 4.8 Variants

- **The model**: the person holds `drawingToolVariants`, an ordered list of `{key, basedOn, number, members}`
  ("spray 2", "spray", 2, {...}). Stock keys are immutable: `DrawingTool.of 'spray'` always makes the stock spray.
  `User.drawingToolOverrides` and its record shape go (no serialization compatibility is owed; the owner's
  standing rule).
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
- **The toolbox shows the person's variants**: today a toolbar builds its items once (§1.4). The paint toolbox must
  re-derive its item list when the person's variants change (an announce the person already makes). Whether this
  is a general "a toolbar's items are derived" capability of `ToolbarWdgt` is OPEN (§9 O7).

### 4.9 The edit door

- `new EditableMarkWdgt …` goes from `_toolbarItems`; `EditableMarkWdgt` is deleted (no other creator), and
  `UpperRightTriangleIconicButtonWdgt` is deleted too if nothing else uses it (check). The Theme comment at
  `Theme.coffee:491` and the `Widget.coffee:5093` comment that name the mark are updated.
- "Edit code" stays on every paint tool cell, standard or variant. Undo/Redo and colour cells offer none (they are
  not recipes).

### 4.10 Icons

Existing: `Pencil2IconAppearance`, `BrushIconAppearance`, `SprayCanIconAppearance`, `EraserIconAppearance`,
`PaintBucketIconAppearance` (the sheet's fill tool already wears it), `TextIconAppearance` (check its look). New:
colour picker (eyedropper), line, rectangle, ellipse, filled rectangle, filled ellipse, undo, redo. New icons are
size-aware, made with the workspace skill `convert-icon-size-aware`, and shown to the owner on a local review page
before they land. An icon is a control face (an ICON, never typed); a variant's number is wording (TYPED).

---

## 5. Units

Each unit: a working, tested, documented state; `fg gauntlet` green; the owner asked before commit (unless
granted). Tests are macro SystemTests (`Fizzygum-tests/CLAUDE.md`), at least one new test per behaviour, each new
test's rules planted once to see it fail.

- **U0 — Spikes (no commit).** S1: K2 pixel model and a scrolling 1:1 viewport, as a page-side prototype on the
  real build (the probe pattern of `Fizzygum-tests/.scratch/paint-variant-badges/shoot.js`). S2: the cost of a
  full-image copy per press, and of a rectangle crop, at 2000 × 2000 on SWCanvas and native. S3: flood fill speed
  and the tolerance native's anti-aliased edges need. S4: re-deriving a toolbar's items at run time. S5: a text
  widget held over the glass takes presses and the caret. Write the measurements into §6 of this file.
- **U1 — K2 canvas** (§4.2). "Canvas size…" row. Recapture the drawings' tests.
- **U2 — The surface vocabulary and the first recipes** (§4.3, §4.4 for pencil, brush, eraser). Stroke hooks.
  Stock records move to `DrawingTool` (update the `raw-chrome-color` entries). Edit marks, `EditableMarkWdgt` and
  toothpaste removed. Rewrite the tool-editing tests for the new members.
- **U3 — The tray and the colour band** (§4.5), the Maker's two bands, the default window size.
- **U4 — Undo and redo** (§4.6), with the keyboard route and the docked fallback.
- **U5 — The other tools**: spray, fill, picker, line, rectangle, ellipse, filled variants, with their icons.
- **U6 — The text tool** on the pending stamp (§4.7).
- **U7 — Variants** (§4.8): copy-on-edit, numbered cells, Duplicate/Remove, the person's record, the toolbox
  re-deriving its items.
- **U8 — Close**: `docs/architecture/toolbars.md` (§3 kinds, §4 paint), a paint section in the architecture docs
  (the vocabulary, the recipes, variants, the undo protocol), `widget-authoring-guidelines.md` if a pattern became
  general, BACKLOG lines for phase 2, the owner's review page (pictures of every tool, the band, a variant), the
  end-of-arc review (`close-arc` skill).

## 6. Risks (and the spike that answers each)

- **K2 is the biggest unknown** (S1): the container's ratio logic, view mode, embedded drawings, saved drawings.
- **Undo memory and speed on SWCanvas** (S2).
- **Fill on native**: anti-aliased edges leave halos without a tolerance; byte-exact tests run on SWCanvas, so the
  native look needs eyes (S3).
- **A dynamic toolbar roster** touches the toolbar kit's build-once assumption, the overflow chevron and the
  docked-depth rules (S4).
- **Pending text over the glass**: the glass catches every press on the drawing (`catchesPointerAt` is its whole
  box) (S5).
- **Cold glyphs**: committing text before its atlas loads would bake placeholder boxes; the commit must take the
  held-drop path.
- **Determinism**: spray and any random recipe must use the seeded source; `Math.random` is gated.
- **Test churn**: about 33 tests name paint today; most toolbox pictures change in U2, U3 and U7. Churn never
  decides a design.

## 7. Verification protocol

- Inner loop: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite`.
- Per unit: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the
  background; read `/tmp/fg-gauntlet.verdict`. All legs green. Legs that matter most here: `finger` (44 px cells,
  touch), `menusweep` (the new rows: Canvas size…, Duplicate tool, Remove this tool), `serialization` (the
  person's record, transient history), `vmtruth` (no destroyed widget kept by a history or a pending stamp), `parts`
  (Draw is in the lazy `authoring` part), the paint audit.
- Recapture: `fg recapture --auto` after a build, the predicted set only, the difference page looked at first.
- Pictures for the owner after U3, U5 and U7 (local html, opened).

## 8. Rejected alternatives (do not re-attempt)

- **P1, two apps** (keep the old Draw as "Hackable paint"): two paint systems to maintain. Owner chose P2.
- **P3, tools as real classes** edited in the code browser: undoes the November tool-as-object work, and a class
  edit changes the tool for everyone in the world, which is the "system" edit scope rejected below.
- **K1, keep stretching**: every reference paint app has its own pixel size; a rescale on resize reads as a bug.
- **Undo B** (one history per holder: undo can change a drawing you can't see), **C** (a world-wide undo: a separate
  large project; A does not block it), **D** (undo only in a menu: hides a control every paint app shows).
- **Undo S1** (whole image per step: a pencil dot costs as much as a fill), **S3** (replay: edited tool code would
  repaint old strokes differently).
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

## 9. Open architecture questions — for the Fable review to rule on

The owner's ambition: **a few code patterns that compose and multiply one another**, so that a vast variety of
features comes from a few composable ones. Each question below asks whether this plan meets that, with the draft's
tentative answer. The review replaces each "Draft:" with a ruling (or an owner question).

- **O1 — Undo as a protocol across apps.** Today undo exists only for text being edited, driven by the caret, by
  keys only. Should undo become one protocol (`undo`, `redo`, `canUndo`, `canRedo`, answered by whatever the editor
  focus hands over), implemented by text (its existing history) and by drawings (§4.6), so the same Undo/Redo
  cells work in Docs, Sheets and Draw, and later apps (slides, sheets' operations) only implement the four verbs?
  Draft: yes, and the Undo/Redo buttons live in `app-kit`, not `authoring`; whether Docs and Sheets get the cells
  in THIS arc is the review's call.
- **O2 — One keyboard route for undo.** Per-receiver (each focus-taking widget joins the keyboard receivers, as the
  sheet does) or one world-level route (no caret live → the undo/redo chords go to the focus's `undo`/`redo`)?
  Draft: one route, with the chord table staying `CaretWdgt.chordVerbs` (or moving to a neutral home).
- **O3 — The docked fallback.** "A docked property tool with no focus in its window's reach acts on its window's
  content, when that offers the verb": an Undo-only exception, or a family rule? Draft: a family rule, harmless for
  tools whose verb the host content does not offer.
- **O4 — Editing tools beyond paint.** "Edit code" and variants exist only for paint tools. Should every toolbar
  tool (Bold, a creator, a sheet tool) be editable the same way, as a recipe with a person's variant? Should the
  variant store and names be generic (`ToolRecipe`, `ToolVariant`) rather than `Drawing…`? Draft: design the
  person's variant store generically (keyed by tool kind and key), ship it for paint only in this arc, and list
  the generalisation as a follow-on, unless the review finds it costs nothing extra now.
- **O5 — The tray across holders.** If the toolbox floats but the colour band stays docked, who holds the ink?
  Draft: each piece of the tray is held by the nearest holder wearing a band for it (the glass's
  `_toolHolder` rule, per piece), so a split is consistent; the review should check this does not make the rule
  harder to explain than "the window holds the tray".
- **O6 — A Maker with several toolbars.** `_buildToolbar` returning a list, or a second hook? What does the frame's
  "Toolbar" row offer when one of two bands is gone? Draft: `_buildToolbars` returning a list (the single form
  kept as its one-item case), the row offered while any declared band is missing.
- **O7 — Derived toolbar items.** Should `ToolbarWdgt` support items derived from a source that announces changes
  (the person's variants), as a general capability (a future "favourites" bar, a recent-colours row), rather than a
  paint special case? Draft: yes, general, if S4 shows it fits the build-once construction cleanly.
- **O8 — The pixel model and embedded drawings.** dpr-dependent buffer (today) or a drawing pixel grid of its own;
  what an embedded drawing is. Draft: its own grid (§4.2), embedded drawings scale to fit.
- **O9 — Where stock recipes live, and gating them.** Strings on `DrawingTool`'s class side (draft), and should the
  build's syntax gate compile every stock recipe string (a cheap check that closes the "no gate reads the strings"
  gap)? Draft: yes, add them to the syntax gate.
- **O10 — One seeded random source.** A shared integer generator (deterministic on both backends, unlike
  `Math.sin`), used by the paint surface and by the plots class that has its own today? Draft: yes, in core.
- **O11 — The pending stamp as a general mechanism.** One "held until committed" protocol on the drawing (text now;
  selection and paste later), reusing the drop-stamp path and its cold-glyph hold. Is a held widget a child of the
  canvas, above the glass, the right shape? Does it compose with drag and drop (dropping onto a drawing could make a
  pending stamp rather than stamping at once)? Draft: yes to the protocol; the drop question is the review's.
- **O12 — The hacking spirit.** Are the verbs rich enough that variants are fun (the examples in §10.2 must be a
  few lines each), and visible enough (the inspector on a tool shows the glass's verbs under its Inherited filter;
  the code browser shows their source)? Should a variant be able to call another tool's recipe (a "spray then
  smudge")? Draft: the §10.2 examples are the acceptance test for the vocabulary.
- **O13 — Variant identity and sharing.** Person-owned, saved with the world. Should the record shape leave room for
  giving a variant to someone else (dragging its cell out as an object)? Draft: leave room, build nothing.
- **O14 — Where Undo/Redo stand.** In each Maker's toolbar (draft: the paint toolbox's first row), or in a shared
  place every Maker gets (its window strip, a common band)?

## 10. Later, and what the vocabulary must allow

### 10.1 Phase 2 (a later plan; BACKLOG lines at U8)

Rectangle selection, moving it (the pending stamp), copy and paste, PNG import and export (the K2 pixel grid makes
both exact).

### 10.2 Variants a person should be able to make in a few lines (the vocabulary's acceptance test)

Spray wider or denser; pencil always 1 px or always red; a higher fill tolerance; rounded rectangles; a rainbow pen
(colour from `strokeLength`); a kaleidoscope pen (each segment mirrored around the centre, 2/4/6 copies); a dashed
pen; a speed brush (width from the distance between moves); a sketchy pen (seeded wobble); a calligraphy nib; a
confetti spray; a stamp brush (a star every 15 px); a string-art line (keep every intermediate line); an ellipse
from its centre; star, heart, arrow and polygon shapes; a text stamp of the time; a widget stamp. Not easy, by
design or by cost: smudge and blur (pixel read-write per move, slow on SWCanvas), per-tool options UI, pen
pressure and multi-touch, changing the rest of the app, a variant's own icon.

## 11. References

- `Fizzygum/docs/architecture/toolbars.md` — the toolbar kit, tool kinds, holders, docking, paint (§4).
- `Fizzygum/docs/architecture/lint-and-static-checks.md` — every gate, and §3b on answering a finding.
- `Fizzygum/docs/architecture/visual-design-system.md` — the theme, the tool cell's look, icons vs glyphs.
- `Fizzygum/docs/architecture/widget-authoring-guidelines.md`, `input-and-gestures.md`,
  `serialization-duplication-reference.md`.
- `Fizzygum-tests/CLAUDE.md` — writing macro tests, the finger axis, recapture.
- `Fizzygum-tests/.scratch/paint-variant-badges/` — the number-style probe and its review page.
- The previous loop's brief, prompt and ledger, as the template for an execution loop:
  `Fizzygum-tests/.scratch/inspector-browser-loop/BRIEF.md`, `LOOP-PROMPT.md`, `LEDGER.md`.
- Workspace memory (the owner's standing rules): clean, minimal, uniform architecture; ratchets must not dictate
  design; a control must work by touch; symbols: glyph vs icon by meaning; plans must be self-contained; plan on
  Fable, execute on Opus; ask before commit and push; visual reviews as local html.
