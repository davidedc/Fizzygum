# Marks as widgets: a paint tool is a widget class, the hand lays its stroke, the glass goes — PLAN

> **ARCHIVED 2026-12-22 — COMPLETE, final gauntlet 34/34 (52 min).** P0 to P12 landed 2026-12-19 to 2026-12-22, then
> two rulings of the owner's made at the close: the colour picker gives an empty hand back (Fizzygum `a61507a7`, tests
> `fdda157455`), and an eraser's mark casts no shadow (Fizzygum `0e540c23`, tests `f4eb91f56a`). The living rules are
> `docs/architecture/paint.md`, `toolbars.md` and `input-and-gestures.md`; the open items and the follow-ons (§11) are
> BACKLOG lines under this plan.

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**STATUS: EVERY UNIT LANDED, P0 to P12, 2026-12-19 to 2026-12-22 (each unit's "Landed" paragraph in §6 says what was
built); living truth: `docs/architecture/paint.md`, `toolbars.md`, `input-and-gestures.md`. What is left:
the follow-ons (§11), each the owner's word.**

**AS AUTHORED: 2026-12-19 on Fable from the owner's idea of the same day, after a discussion that settled the
design (§5) and a prototype that measured it with no source change (§0.4, Appendix B). An
Opus session executes §6 under the protocol of §0.5 and the prompt of Appendix C.**

**MANDATE: transformation, not accommodation.** At the end of this plan there is no `CanvasGlassTopWdgt`, no
`PaintTool` plain object, and no second way to lay a stroke. One mechanism (a mark class, the hand, a surface that
says what becomes of a mark) serves a drawing, a slide, a dashboard page, a plain panel and the desktop. Nothing is kept
for saved worlds or old names: the owner's words are "we don't care about any saved worlds, backwards compatibility
and legacy code".

Lines cited as `file:line` were current at Fizzygum `f3a5ddc6` and Fizzygum-tests `6ac0472d2`. They drift. The
method name or the quoted code is authoritative: grep it fresh before trusting a line number. Paths are relative to
`Fizzygum/src/` unless they start with another directory.

---

## 0. Orientation

### 0.1 Fizzygum in one paragraph (for a cold reader)

Fizzygum is a CoffeeScript GUI framework (a "web operating system") that renders windows, a desktop, drag and drop
and live editing tools on one HTML5 canvas. The workspace `/Users/davidedellacasa/code/Fizzygum-all/` holds three
sibling repos: `Fizzygum/` (the source, the build, the docs: the only place behaviour is edited), `Fizzygum-tests/`
(the SystemTest suite of screenshot-comparing "macro" tests, the harness and the rigs) and `Fizzygum-builds/`
(generated, never edited). Read `/Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md` first, then
`Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md`. Every build and test goes through
`/Users/davidedellacasa/code/Fizzygum-all/fg` (run it bare for its usage). There are two renderers: the native
canvas (production, anti-aliased) and SWCanvas (a software renderer with no anti-aliasing, which the whole test
suite and every reference picture uses), each at device pixel ratio 1 and 2. Every class is a global; there are no
imports; one class per file, the file named after the class.

Read before touching code, in this order: `docs/architecture/paint.md` (all of it: it describes exactly what this
plan transforms), `docs/architecture/toolbars.md` §4 and §6, `docs/architecture/input-and-gestures.md` ("The
hand's per-stroke model" through "What a drag means"), `docs/architecture/widget-authoring-guidelines.md`,
`src/macros/CLAUDE.md` ("Drive mode"), `docs/architecture/lint-and-static-checks.md` (the gates you will meet).

### 0.2 What the owner asked for

The owner's idea, 2026-12-19, in their words: the paint app's rectangle and ellipse tools should exist in the
Slides app too; "clicking and dragging an ellipse creates a WIDGET of the ellipse, not the drawing, and it just
happens that 'on finish' of the action, the ellipse widget drops on the canvas and leave the mark"; on a drawing
"we should make the original widget disappear"; "this MIGHT also remove the need for the glass surface on top of
the canvas"; it "could apply in fact to ALL the current drawing tools", for example "one could create a squiggly
toothpaste widgets on the desktop".

The prior arc on this code is the paint app revamp (`docs/plans/paint-app-plan.md`, its loop done 2026-12-04) and
"paint tools as ordinary classes" (archived 2026-12-12): a tool is already a class, one file each, held by name.
This plan takes the next step: that class becomes a widget class.

### 0.3 The three ideas that carry the whole design

Read these three before anything else. Every unit of §6 is one of them made real.

1. **A tool class is a mark class.** Today a tool is a plain object (`PaintTool` and its twelve subclasses), made
   at the press, holding the stroke's state, dropped at the release. It becomes a widget class (`MarkWdgt` and
   twelve subclasses) with the same hooks (`strokeBegan`, `strokeMoved`, `strokeEnded`, `hovered`) and the same
   paint verbs (`@dot`, `@segment`, `@shape`, `@ink()` …). A tool's code does not change. A toolbox cell names a
   mark class; "Make my own" makes a subclass of one.

2. **A stroke is a widget over its surface, everywhere; at the release the surface says what becomes of it.** A
   stroke begun on a surface makes a mark: a child of that surface, in front of everything on it, laying on its
   own raster, its box grown to hold what it has laid. That is the same on a drawing, a slide, a panel and the
   desktop, and nothing a stroke does before its release knows which of them it is on. At the release its
   surface is asked one question. A drawing keeps marks as paint: a mark over it holds its ink at the
   drawing's own pixels, and at the release the drawing lays those pixels into its painting where they
   stand, as one step of its history, and the mark is destroyed (D17). So a mark never paints on anything but
   itself, a drawing never takes anything but a picture, and what the mark showed is what the drawing holds.
   Every other surface
   keeps the mark, cut to what it laid, as an ordinary widget that can be moved, resized, copied, saved and
   dropped. A stroke that is cancelled is a mark destroyed: nothing was painted, so nothing is put back.

3. **The glass does three jobs, and each gets a different home.** `CanvasGlassTopWdgt` (the transparent widget
   over every drawing) today (a) owns the pointer handlers of a stroke, (b) shows a tool's feedback (the pen's
   outline under a resting pointer, a shape's preview) on its raster, (c) holds the pending text of the text
   tool. After this plan: (a) the hand lays the stroke, on any surface, as a fourth meaning of a drag beside
   lift, scroll and selection; (b) feedback is shown by a small short-lived widget the world keeps on the surface
   while feedback shows, as it keeps the drag affordances; (c) the drawing itself holds its pending text. Then the
   glass has no job left and is deleted.

### 0.4 What the prototype measured, and what it did not

The prototype is in `docs/archive/marks-as-widgets/prototype/` (its README says how to run it). It changes no
source: it injects a page script into a booted build that adds a mark class, a fill class and a feedback class
through the meta-system, and wraps the hand's press, move and release. Every stroke in it is made by real pointer
events. Every run below ended with 0 console errors. Configurations: `sw@1`, `sw@2` (the SWCanvas page at pixel
ratio 1 and 2), `native@1`, `native@2`. Full tables: Appendix B. Pictures: `review.html` beside the prototype's
drivers (see the README).

Measured:

- **The hand can lay the stroke** on a drawing, a Slides page, the desktop, a plain panel and a turned (20°)
  slide, with a mouse and with a finger (a finger's drag with a tool in hand draws at once).
- **On a drawing, what an opaque stroke or fill leaves is today's painting, at any size the drawing shows; a
  half-transparent ink lands within a rounding.** The same real stroke through the glass and through the
  design (the hand lays it; a mark stands over the drawing, its ink at the drawing's own pixels, its box grown
  with the stroke; at the release the drawing lays the mark's raster into its painting, pixel for pixel;
  feedback shows on the small widget of §4.5), compared at three moments: the painting once the stroke has
  landed, the screen in the middle of the stroke, the screen at rest after it (where the pen's outline
  stands). Nine stroke tools, an opaque and a half-transparent ink, the drawing at its own size and shown
  scaled: 24 cases a configuration (Appendix B.1), and the fill in four more (Appendix B.7).
  - The painting, and with it the screen at rest: identical in 19 of 24 on SWCanvas, which every reference is
    taken on: every opaque ink, at the drawing's own size and on the drawing shown scaled, and seven of the
    twelve half-transparent ones. The five that differ are the strokes that overlap themselves, in the
    half-transparent ink: a pencil and a toothpaste (at both sizes) and a line, by 1 level of 255 (the whole
    stroke is composited once, where today each dab is).
  - On the native page: every opaque painting identical too; every half-transparent ink but the eraser's
    differs by 1 level (the mark's raster rounds its half-transparent pixels), the three that overlap
    themselves by up to 3.
  - The fill: an opaque fill is today's, pixel for pixel, at both sizes on all four configurations; a
    half-transparent one is identical on SWCanvas and 1 level off on the native page.
  - The screen DURING the stroke: identical in 18 of 24 on SWCanvas: every shape, and every opaque ink at the
    drawing's own size. The six that differ: a pencil and a toothpaste in a half-transparent ink, by 1 level;
    and a pencil and a toothpaste on the drawing shown scaled, in the pixels along the ink's edge, by up to
    54 levels (the open mark's raster is stretched apart from the painting under it, and the two blend
    differently at an edge). The release ends that: the painting is exact. A Draw window never shows its
    drawing scaled (`paint.md` §1): this is a drawing on a slide resized after its first paint.
  - What the mark shows over the drawing is what lands: its pixels are the drawing's.
  - One difference by design: a stroke that leaves the drawing and returns (§5, D12).
- **Three other ways for a drawing to take the mark were run, and rejected** (D17, §10). The mark's picture
  as it shows on screen, taken by the drawing's stamp verb, is exact at the drawing's own size and wrong on a
  drawing shown scaled, where the picture has to be resampled: a stroke lands softer, and a fill fringed
  with the colour it replaced (striped with it, on the native page). The mark laying its stroke again into
  the painting is exact (24 of 24 everywhere), and pays the stroke's whole laying a second time at the pen's
  lift: for the toothpaste, the heaviest stock brush, a 60-move stroke adds 120 to 220 ms on SWCanvas and
  about 100 ms on the native page. A mix of those two (the stamp at the drawing's own size, the stroke laid
  again on a scaled drawing) is a fork inside the taking. The last two make the mark's tool paint on
  something that is not the mark.
- **Run A's variant** (the mark laying straight into the painting as the stroke goes, standing in no tree): all
  three moments identical in 24 of 24 on SWCanvas (Appendix B.6). It is how Run A leaves Draw, which is why
  Run A changes no picture; P6 replaces it (D15).
- **The rule for what a press with a tool in hand lands on** (§4.3), tried on every 6th pixel of a full desktop of
  apps: chrome keeps its press (title bars, toolbars and their cells, menus, grips, handles, close buttons), a
  Maker page, the desktop and a drawing take a mark, a document, a sheet, a folder and a window's body do not.
- **Marks behave as widgets**: a kept mark follows a Slides window's resize and is laid again crisply from its
  stroke; it is picked up by its ink with an empty hand; dropped on a drawing it is stamped as any dropped widget
  is; a copy leaves the feedback widget out.
- **A fill works off a drawing** as a widget keeping the rows a flood took of its surface's picture.
- **Cost: a stroke costs by the box of what it has laid, on every surface, a drawing included.** A move
  repaints the mark's box, not its surface's. A 480 × 200 pencil stroke on the SWCanvas page at ratio 2 takes,
  a move: 8.3 ms on a Draw window's drawing as built and 5.8 through the design; 96 ms on a screen-sized drawing
  as built and 13 through the design; 5.6 on the desktop (Appendix B.2, all four configurations). So the same
  stroke at the same size costs about the same wherever it is drawn, which is the owner's expectation (D16),
  and a large drawing stops costing by its size. A mark whose box stays its surface's for the whole stroke
  costs 37.5 ms a move for that pencil stroke on the desktop: rejected (§10).
- **One place a move still cost by the drawing, and its remedy (D18, unit P5b).** A drawing redraws the whole
  buffer it shows at every paint of it, whoever caused the paint. At the drawing's own size that is a copy;
  on a drawing shown scaled it is a resampling, and on the SWCanvas page it is the cost of every move over
  such a drawing, today and through the design alike (a 1096 × 685 drawing at ratio 2: 160 to 189 ms a move
  as built, 124 to 144 through the design), and of the design's release two or three times over (297 to 406
  ms, where as built's is 166 to 203). With the drawing redrawing what it shows only when its painting
  changed, a move through the design costs 7 to 25 ms there and the release 109 to 114; no picture changes;
  nothing changes on the native page (2 to 7 ms a move either way). Measured by patching the booted page
  (Appendix B.2); the whole suite passes with the rule planted into the page, and an observer over the whole
  suite found no paint the rule would show stale (Appendix B.9).
- **The release costs about what it costs today.** In a Draw window the cycle that holds the release of a
  60-move stroke takes 0 to 20 ms more than today's (three runs of the four configurations, one reading of 28
  on the SWCanvas page at ratio 2; a release is one cycle, good to about 10 ms): the copy of the painting an
  undo step keeps is taken at the release, where today it is taken at the press. On a screen-sized drawing on
  SWCanvas, with P5b's rule: today's at ratio 2 (119 to 124 ms against 124) and 7 to 13 ms over it at ratio 1
  (P5b alone brings today's own path to 100 to 111 ms and 26 to 31); on the native page 4 to 24 ms over
  today's 2 to 5 (Appendix B.2).
- The pen's outline under a resting pointer on the desktop costs 2.5 ms a cycle against 0.5 with an empty hand
  (`sw@1`).

NOT prototyped (each is a named risk in §7 with the unit that meets it): the tool class itself as a widget class
(the prototype wraps today's plain tool object in a widget, so that no source changes: §10); the text tool and the
colour picker off a drawing; undo off a drawing; the pointer cell; swatches and size dots acting on a selected
mark; a mark through a save and a load; WebKit; the pending text held by the drawing, and its commit as a
stroke opens; on a drawing, the picker, `stamp` and `paintContext` through a mark (P6).

A census of the whole suite, taken with an instrument on the stroke's opening (`census-strokes-prelude.js`,
Appendix B.8), counted the strokes P6 could change: of the 153 the suite lays, none is on a drawing shown
scaled and one is in an ink that is not opaque.

### 0.5 Cold-execution protocol

1. Run `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos must be clean and the build FRESH or
   rebuildable. Kill the legacy screensaver if `fg status` names it. Run `fg presuite` once before any edit and
   keep its verdict: it is your baseline.
2. Before any edit, while the build is still the one this plan was measured on: copy the prototype where it runs
   and run its first-contact driver, to see the design working before you write it; then RECORD the strokes
   oracle (`strokes-oracle.js record sw@1 sw@2 native@1 native@2`: what 30 real strokes and fills on a drawing
   leave, at three moments each). Both are in the prototype README. The prototype names
   `ToolbarWdgt.holderOfDrawingPieceFor`, `PaintTool` and the glass, so it works only until P1 lands (it still
   installs after it, and throws at the first stroke it hosts); the oracle
   names nothing this plan renames and is your pixel check
   after every unit that touches a drawing (§8).
3. Execute §6 in order, one unit at a time. A unit is one commit in each repo it touches. **Never commit or push
   on your own: at the end of each unit present the summary and the commit message and wait for the owner's
   word.** (The owner may grant "commit and continue while gates pass" for this arc; a push always asks.
   Run as an unattended loop, the owner's prompt states the grants and a brief beside the prototype's working
   copy says how the loop runs: `Fizzygum-tests/.scratch/marks-as-widgets/BRIEF.md`, on the owner's machine.)
4. A unit closes on `fg presuite` (about 5 minutes, launched once in the background with its output redirected to
   a log; never piped through `tail` or `grep`). A RUN (§6 groups units into three) closes on `fg gauntlet` (about
   50 minutes). A unit whose risk lies in a leg the presuite does not hold names that leg (§8).
5. **A changed picture is looked at, every one, before it is recaptured** (`fg diffpage <test>`). A picture that
   changed and should not have is a bug to fix, never a reference to recapture. Units P1 to P5 are meant to
   change NO picture except those each unit lists, and P6 none of an opaque stroke on a drawing, at any
   size it shows.
6. A new test is looked at on both pointers (mouse and finger), run by script too (`--drive=script`), and proven
   with a follower (`node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_<any>` on both pointers,
   zero `WORLD_INVENTORY_` lines).
7. A gate finding is answered by its class (`lint-and-static-checks.md` §3b): fix an invariant at its cause, meet
   a convention or take its marker with a real reason, raise a budget with a dated reason. Never bend the design
   to fit a count. If two attempts at a fix are falsified, stop and re-frame with the owner.
8. Comments and docs are part of every unit: present tense, no history, plain words (`docs/architecture/words.md`).
   The durable description of this design lands in `paint.md`, `toolbars.md` and `input-and-gestures.md` in the
   unit that makes it true (P12 sweeps what is left).
9. Rules that bite here: never `git stash` in either repo; never hand-edit `Fizzygum-builds/`; never aim a
   recursive delete or `find` at `Fizzygum-builds/latest/js/tests/`; Node probes go under
   `Fizzygum-tests/.scratch/`; a blanket edit of test sources is made by a script whose WHOLE diff you read before
   running anything (§6 P5).

---

## 1. How it works today (exact current state)

`docs/architecture/paint.md` is the full description. What this plan needs of it:

**The drawing.** A Draw window is `ImageWdgt` → `DrawingViewportWdgt` → `StretchableWidgetContainerWdgt` (the
page) → `StretchableCanvasWdgt` (the drawing: a painting buffer `behindTheScenesBackBuffer` at the drawing's grid,
shown through `_createRefreshOrGetBackBuffer`) → one child, `CanvasGlassTopWdgt` ("the glass", 373 lines). The
drawing lays its glass over itself (`StretchableCanvasWdgt._reLayout`, "MY CHILDREN LIE OVER ME": every child
that is no handle and no caret is moved to the drawing's top left by a move that carries the child's own children,
then granted the drawing's bounds). What stands on the glass (a pending text, a caret over it) is carried by that
move and so keeps its offset from the drawing's top left.

**The glass** (`authoring/CanvasGlassTopWdgt.coffee`):

- the stroke: `pressBegan`, `pressMoved`, `pressEnded`, `pressCancelled`, `hoverMoved`, `hoverExited`;
  `_openStrokeAt(point, toolClass)` = `@underlyingCanvasWdgt.beginStep()`, `@_strokeTool = new toolClass @`,
  `@_strokeTool.strokeOpensAt point, @underlyingCanvasWdgt.nextStrokeSeed()`; `_closeStrokeAt(point)` =
  `clearPreview`, `strokeEnded? point`, then `@_strokeTool = undefined` and `endStep()`; a cancelled press is
  `cancelStep()`; `hoverExited` breaks the stroke's run (`PaintTool.strokeRunBreaks`);
- a stroke by a call: `strokeThrough(points)` (scripting API), `holdTool(name)`, `holdPenSizeStep(step)`
  (scripting API);
- the tool in reach: `_toolClassInReach()` = none in view-mode content, else
  `PaintTool.named ToolbarWdgt.holderOfDrawingPieceFor(@, "tool").heldDrawingChoice "tool"`;
  `ownsDragsStartingOnMe: -> @_toolClassInReach()?` (the hand asks it so a finger's drag draws at once);
- feedback: `showPreview(paint)`, `clearPreview()`, `_previewContext()` (the glass's raster, framed in drawing
  pixels by `setTransform ceilPixelRatio * @width() / grid.x, 0, 0, ceilPixelRatio * @height() / grid.y, 0, 0`);
- the pending stamp: `pendingStamp`, `openPendingText(at, fontSize, color)`, `_holdPendingStampNoSettle`,
  `_layPendingStamp`, `_layPendingStampNoSettle`, `cancel`, `pendingStampAPressWouldCommit`,
  `_reactToChildRemoved`;
- as a widget: `catchesPointerAt: (aPoint) -> @boundsContainPoint aPoint` (its whole box takes the pointer),
  `defaultRejectDrags: true`, `@isLockingToPanels = true`, `colloquialName: -> "paint surface"`, no paper and the
  panel's border.

**A tool** (`authoring/PaintTool.coffee`, 550 lines, a plain object, `constructor: (@surface) ->`):

- hooks a subclass writes: `strokeBegan`, `strokeMoved`, `strokeEnded`, `hovered`, and `sizes`;
- the stroke: `strokeOpensAt(point, seed)`, `strokeReaches(point)` (which calls `@surface.clearPreview()` before
  the hook and ignores a point equal to the last), `strokeRunBreaks()`; state `_previousPoint`, `_strokeStart`,
  `_strokeLength`, `_strokeTrail`, `_random`;
- paint verbs: `ink`, `penSize`, `paper`, `previousPoint`, `setInk`, `armPreviousTool`, `strokeStart`,
  `strokeLength`, `strokePointAt`, `drawingExtent`, `random`, `pixelAt`, `paintContext`, `dot`, `dots`, `segment`,
  `sprayAt`, `fillAt`, `shape`, `polygon`, `stamp`, `openPendingText`, `previewDot`, `previewShape`,
  `previewPolygon`, `clearPreview`. Every painting verb reaches the drawing through
  `@surface.underlyingCanvasWdgt.getContextForPainting(damage)`; the three feedback verbs through
  `@surface.showPreview (context) => …`;
- holders: `_holderOf(piece)` = `ToolbarWdgt.holderOfDrawingPieceFor @surface, piece`; `_choiceToPaintWith`;
- rasterizers (private, whole pixels): `_wholeSize`, `_nibBoxOver`, `_laySegment`, `_layRuns`, `_layPolygon`,
  `_nibRows`, `_shapeRuns`, `_filledRuns`, `_ringRuns`, `_holeSpan`, `_reachAcross`, `_ellipseSpans`,
  `_inEllipse`, `_roundedRectangleSpans`, `_inRoundedRectangle`, `_polygonRuns`, `_rowCrossings`;
- statics: `@named(name)` (through boot's `classNamed`, only a subclass), `@takesASize`, `@wordsFor` (the words a
  person reads, off the class NAME: "FilledRectangleTool" → "filled rectangle", "Spray2Tool" → "spray 2"),
  `@numberIn`, `@namesMadeHere`, `@aNameAToolMadeFromCanTake`.

The twelve stock tools, one file each in `authoring/`, a few lines each: `PencilTool`, `ToothpasteTool`,
`SprayTool`, `EraserTool`, `FillTool`, `ColorPickerTool`, `LineTool`, `TextTool`, `RectangleTool`, `EllipseTool`,
`FilledRectangleTool`, `FilledEllipseTool`. For example, all of `EllipseTool`:

```coffee
class EllipseTool extends PaintTool
  strokeMoved: (pos) -> @previewShape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false
  strokeEnded: (pos) -> @shape 'ellipse', @strokeStart(), pos, @ink(), @penSize(), false
  sizes: [1, 4, 12]
```

**The drawing's own verbs** (`authoring/StretchableCanvasWdgt.coffee`): `getContextForPainting(damage)` (the one
funnel), `beginStep`, `endStep`, `cancelStep`, `nextStrokeSeed`, `stampPictureOf(widget, at, opts)`,
`stampsDroppedWidgets`, `_reactToChildDropped` (a dropped widget is stamped with its shadow and handed back to the
world), `fillFrom(at, ink, tolerance)` (= `_wholePainting()` → `_floodedSpans(pixels, seed, tolerance)` →
`_layPaintingSpans(context, spans, ink)`), `paintingColorAt`, `drawingExtent`, `drawingPointAt`, `planePointOf`,
`paintSurface()` (scripting API: finds the glass), `textStyleSubject: -> @paintSurface()?.pendingStamp`,
`focusesAsAWhole: -> true`, `undo`/`redo`/`canUndo`/`canRedo`, `clear`.

**The holders** (`toolbars.md` §4). A drawing choice has three pieces (`tool`, `ink`, `sizeStep`:
`User.DRAWING_CHOICE_FIELDS`), each held by the person (`world.user`, `src/User.coffee`, born holding
`armedDrawingTool: 'PencilTool'`, black, step 2) or by a window (`FrameWdgt`, counted only while it wears a docked
toolbar choosing that piece). The climb that finds a widget's holder of a piece is
`ToolbarWdgt.holderOfDrawingPieceFor(aWidget, piece)` (`app-kit/ToolbarWdgt.coffee`, scripting API), with
`ToolbarWdgt.wearsDrawingPiece(aFrame, piece)`; both are duck-typed. A toolbox cell is a `PaintToolButtonWdgt`
(a `HolderChoiceButtonWdgt`); its `_choiceAPressHolds: -> if @isActiveTool() then undefined else @drawingChoice`
makes a second tap on the lit tool an empty hand. `PaintToolbarWdgt._toolFaces()` maps each stock class name to
its icon class; `_rosterKeys()` adds `PaintTool.namesMadeHere()`. A new Draw window holds `"PencilTool"` if it
holds none once its toolbox has arrived (`ImageWdgt._buildDockedToolbarsNoSettle`).

**The hand** (`src/ActivePointerWdgt.coffee`; method map at the cited commit): `processPointerDown` 1421,
`processPointerUp` 1520, `processPointerCancel` 1718, `processPointerMove` 1850,
`_dispatchEventsFollowingMouseMove` 2148, `strokeMeansMouseDrag` 1178, `_touchPressArmsAtOnce` 1026,
`_beginPressAndHoldRecognition` 1008, `pressWouldBakeColdText` 468, `_focusAsAClickOnNoSettle` 2121,
`_excludedFromEditorFocusTrackingByAncestry` 2124, `cleanupMenuWdgts` 1749, `determineGrabs` 1972. A press finds
`w = @topWdgtUnderPointer()`, books `wdgtToGrab`, `textToSelectIn`, `mouseDownWdgt` and climbs the press through
`pressBegan`. A hover move reaches a widget only when the pointer stands off its last press
(`!@mouseDownPosition? or !@mouseDownPosition.equals @position()`), and it is re-sent every cycle by the
per-cycle re-sync (`reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`).

**The world's short-lived overlays.** `WorldWdgt.addDragAffordanceWidgets` reconciles, once a cycle just before
paint, three widgets from three declarations the hand sets (`dragEmbedChargeRingDeclared`,
`dragEmbedLabelDeclared`, `dragEmbedLockBadgeDeclared`). Each is an EPHEMERAL (`Widget._ephemeralOverlay`,
`isEphemeral()`): never hit, never saved or copied (`isLeftOutOfCopiesAndSaves`), never shadowed.

**Two facts of the engine that shape the design.** (1) Damage is per widget: `Widget._changed()` marks the whole
widget's box; there is no way to mark a part of it. So a small widget is cheap to change and a large one is not.
(2) Every widget registers itself when constructed (`Widget.registerThisInstance`, into each class's `instances`
set, left only by a destroy). So a widget that is made must be destroyed, and a class with a live instance cannot
be removed (`PackageRef._hasInstancesWords`).

**The parts** (`buildSystem/parts.json`). `core` holds `ActivePointerWdgt`, `WorldWdgt`, `User`, `FrameWdgt`,
`PanelWdgt`, `CanvasWdgt`, `Widget`. `app-kit` (lazy) holds `ToolbarWdgt`. `authoring` (lazy, requires `app-kit`)
holds every paint class, `StretchableCanvasWdgt`, `StretchablePanelWdgt`, `StretchableWidgetContainerWdgt`. Core
may not name a part's class without a guard (`buildSystem/check-part-edges.js`); a class name that arrives as data
goes through `classNamed`.

**The tests and rigs that reach this code** (counted at the cited commits; re-count before each unit):

| what | src files | test directories | harness + scripts |
|---|---|---|---|
| a stock or made tool class by name (`PencilTool`, `Spray2Tool` …) | 18 | 63 | 3 |
| `PaintTool` | 23 | 32 | 2 |
| `CanvasGlassTopWdgt` | 16 | 55 (42 are only a class tag in metadata; 13 use `instanceof CanvasGlassTopWdgt`) | 5 |
| `.underlyingCanvasWdgt` | 4 | 61 | 1 |
| `strokeOnDrawing` / `clickOnDrawing` (macro verbs) | 1 | 53 | 1 |
| `armedDrawingTool` | 5 | 41 | 1 |
| `pendingStamp` | 4 | 9 | 2 |
| `.paintSurface()` | 1 | 8 | 0 |
| `.strokeThrough` | 3 | 4 | 0 |
| `holderOfDrawingPieceFor` | 6 | 4 | 0 |
| `PaintToolButtonWdgt` | 16 | 18 | 2 |

Rigs: `Fizzygum-tests/scripts/menu-click-sweep-headless.js` (`PaintTool.namesMadeHere`, `PaintToolButtonWdgt`
recipes, a line that finds the glass), its self-test, `scripts/serialization-roundtrip-headless.js` (finds the
glass; `stretchable.pendingStampNamedAfterSaveAndCopy`; tool names) and `scripts/lib/serialization-expectations.js`.
Harness: `src/macros/MacroToolkit.coffee` (`strokeOnDrawing_InputEvents`, `clickOnDrawing_InputEvents`,
`_strokeByScript`, `_glassAStrokeLaysOn`), `src/macros/MACRO-PATTERNS.md` ("Paint"). The guarding SystemTests are
listed by name in `paint.md` §11 and `toolbars.md` §9: that list is this plan's regression set.

## 2. Why it is shaped this way

A stroke needs three things a widget under the pointer cannot give by being painted: every press and move over
the drawing whatever the pixels there are, a place to show feedback that is not the drawing, and somewhere to
hold a text until it is stamped. A transparent widget over the drawing gave all three at once with the ordinary
widget protocol (it takes the press, so nothing under it does), and it kept the hand free of paint knowledge:
"core stays paint-agnostic". A tool stayed a plain object because it never had to be seen: what it laid went into
the drawing at once.

The cost of that shape is the one the owner named. Painting exists only where a glass has been put: over a
drawing. A slide cannot take an ellipse; the desktop cannot take a squiggle; the rectangle a slide offers
(`RectangleWdgt`, placed by a creator's click) and the rectangle a drawing offers (`RectangleTool`, drawn out by a
drag) are two mechanisms with nothing in common.

## 3. The argument, distilled

- A stroke is a gesture, and gestures belong to the hand. The hand already gives a drag three meanings (lift,
  scroll, selection) by asking the widgets under the press. A fourth meaning, "lay a mark with the tool in hand",
  asked the same way, works on every surface with no glass anywhere. Measured: §0.4.
- What a stroke leaves is a thing, and things here are widgets. A stroke in progress is one too: a mark standing
  over its surface, the same on every surface, a drawing included. So there is one way a stroke is laid and
  shown, and what it leaves on a drawing is still today's painting, at any size the drawing shows (byte for
  byte in every opaque ink, within 1 to 3 levels of 255 in a half-transparent one: §0.4, D17). Off a drawing the
  mark can be moved, resized, copied, saved, dropped on a drawing, removed, undone.
- The surface, not the tool, knows what becomes of a mark. A drawing keeps paint; a page keeps widgets. One
  question to the surface (§4.4), asked once, at the release, replaces a per-tool or per-place fork. No verb of
  a stroke asks where it is.
- Nothing about a tool's own code has to change, so the twelve stock tools, every tool a person made, the paint
  verbs' documentation and "Make my own" carry over as they are.
- Why now: the tools became ordinary classes a week ago, which is what makes "the class is a widget class" a
  rename and a change of base, not a rewrite. Why this is not the earlier "ONE design" attempt at a general
  overlay: nothing here adds a layer; it removes one.

## 4. The design

Names below are the working names. Keep them unless a gate or a clash says otherwise, and then change them
everywhere in one unit.

### 4.1 Words

- **mark**: a stroke kept as a widget; also the class of it (`MarkWdgt`). A **tool** is a mark class in someone's
  hand. "Tool" stays the word a person reads on a toolbox.
- **surface**: a container that takes marks (§4.4).
- **grid**: the pixels a mark is laid in. A **grid point** is a whole pixel of it. On a drawing the grid is the
  drawing's; elsewhere one grid pixel is one unit of the surface's plane.
- **feedback**: what a tool shows without laying it: the pen's outline, a shape's preview.
- **the pointer tool**: the empty hand (a holder's tool of `undefined`).

### 4.2 `MarkWdgt` (in `authoring/`, replaces `PaintTool`)

`class MarkWdgt extends CanvasWdgt`. It takes `PaintTool`'s members whole: the hooks' protocol, the stroke state,
every paint verb with its name and signature, every rasterizer, the statics. The prototype checked that no member
of `PaintTool` is already answered by `CanvasWdgt` or `Widget` (`Proto.nameClashes()` = none); re-check the
statics by hand.

What it adds:

- **What it keeps of its stroke** (saved and copied): `points` (grid points, counted from its own top left once
  it is cut), `closedAt`, `seed`, `inkColor`, `penSizeAsMade`, `madeGridExtent`, `_reads` (what its stroke read of
  its surface, in order: each colour `pixelAt` answered, each set of rows a flood took). Its raster is a cache:
  whenever the raster is remade (a resize, a load, a copy) the mark lays its stroke on it again from these.
  As built at P8: the points stay in the frame they were laid in (the surface's grid as the stroke stood), with
  the box the cut kept (`madeBox`) in that frame, since a toothpaste's speckle reads absolute grid points: shifted
  to the mark's own top left, the same stroke at the same size would lay another shine. One carrier takes the
  points, `closedAt` and the grid to the box as it is, and what the re-lay lays is cut at the grid carried, so at
  the made size a re-lay is the cut raster, byte for byte (`MarkWdgt._relayOnMyRaster`, `_myCarrier`,
  `_cutAtTheGrid`). The paper a stroke read is kept (`paperAsMade`) for a container that hands none (the hand
  carrying the mark), and a mark whose stroke read the paper is laid again when its container's paper changes;
  as built at P9, never for a move (the owner's ruling, 2026-12-21: "just drop it where it drops"): what it shows
  travels with it, a pattern's phase included, and laid again for a reason of its own it is laid at the phase of
  where it stands then (`_phaseLaidAt`, `_containersPhase`, `Paper.phaseAt`: a flat paper's phase is one everywhere).
  Transient (class-level `@serializationTransients`, and `@copyTransients` where a copy must not share it):
  `_previousPoint`, `_strokeStart`, `_strokeLength`, `_strokeTrail`, `_random`, `_surface`, `_laidBox`,
  `_relaying`, `_strokeOpen` (as built, the list grew with each unit: MarkWdgt's own `@serializationTransients` is
  its statement; P9 took `_surfacePicture` out, a stroke keeping no picture).
- **Where it lays** — on itself, always. One private funnel every painting verb calls instead of
  `@surface.underlyingCanvasWdgt.getContextForPainting`; it never asks what kind of surface I am on, and it
  never answers any raster but mine:

  ```coffee
  # THE CONTEXT MY STROKE LAYS ON: my own raster, framed in grid pixels. I am told the box about to be laid
  # (none said: my whole surface) and my box first grows to hold it: what I have laid is what I am cut to
  _layingContext: (damage) ->
    unless @_relaying
      damage ?= new Point(0, 0).extent @drawingExtent()
      @_laidBox = @_laidBox?.merge(damage) ? damage
      @_growToHold damage
    @_myRasterContext()
  ```

  `_myRasterContext()` answers my raster's context framed in grid pixels counted from the SURFACE's top left
  (`setTransform ceilPixelRatio, 0, 0, ceilPixelRatio, -origin.x * ceilPixelRatio, -origin.y *
  ceilPixelRatio`, `origin` the grid pixel my raster's top left stands on; zero once I am cut), then
  `_changed()`.
- **My raster is at my surface's grid.** The grid pixels a plane unit covers are my surface's grid over its extent
  (§4.4), read AS THEY STAND wherever asked, never kept from the press (`_gridPixelsPerPlaneUnit()`, as built after
  P6's reviews: a program can resize a drawing under a held stroke), and my raster holds whole grid pixels at the
  pixel ratio: the pixels my tool lays are my surface's own. Everywhere but on a drawing shown at another size than
  its grid's, that is 1 and 1, a grid pixel is a plane unit,
  and my raster is my picture, as any canvas widget's is. On such a drawing a grid pixel is not a plane unit,
  and I show my raster stretched over my box, the way the drawing shows its painting over its own: what I
  show (`backBuffer`) is then a second canvas at my box's size, drawn from the raster whenever the raster
  changed (`StretchableCanvasWdgt._createRefreshOrGetBackBuffer` is the same scheme, and the prototype's
  `_createRefreshOrGetBackBuffer` this one: a grid pixel `g` of my raster lands at the plane unit
  `g` over the grid pixels a plane unit covers, counted from the surface's top left, a fraction of a unit inside my box, and my box cuts it).
  Two readers for the surface that takes me as paint (§4.6): `strokeRaster()`, the raster itself, and
  `strokeRasterOrigin()`, the grid pixel its top left stands on.
- **My box is what I have laid** (`_growToHold damage`; the prototype's `_growSheetToHold` and
  `_growGridRasterToHold`). While my stroke is open my box is not my surface's, on any surface. I start as
  one plane unit under the press (shown as 5 × 5: every widget's `minimumExtent`, set in `Widget`'s
  constructor), and before a verb lays, my raster comes to hold the verb's box: outward to whole chunks of 64
  grid pixels counted from the surface's top left, and never past the surface's grid (which is the cut at the
  surface's edge, D3); my box is the whole plane units that hold the raster. A growth makes my raster anew,
  copies across what I have laid, and is one `setBounds`; a verb that names no box (`paintContext`) grows me
  to my whole surface. My points stay counted from the surface's top left until I am cut. So a stroke costs
  by the box of what it has laid, on every surface: the same stroke at the same size costs the same on the
  desktop, on a slide and on a drawing of any size
  (measured: Appendix B.2; a 480 × 200 stroke changes its box 8 or 9 times in 60 moves). The chunk is a
  class-level number: the mark kept at the release does not depend on it (measured against a box held at the
  surface's for the whole stroke: the same box, the same pixels, on a slide and on the desktop).
- **My stroke laid again** (`_relaying`). My raster is a cache of my stroke: whenever it is remade (a resize, a
  load, a copy) I run my hooks again over my kept points, with my seed, ink and size (`_relayOnMyRaster`), on
  my own raster as ever. Nothing else lays my stroke again: a drawing that takes me takes my raster (§4.6).
- **The reading verbs ask the surface** (§4.4): `paper()` = `@_surface.paperForMarks()`; `pixelAt(at)` and
  `fillAt` read `@_surface.pictureForMarks(box)`, a stroke reading its surface before it lays (no stock tool reads
  after it lays, so it reads the surface as the press found it, never its own ink; as built at P9 each read asks
  the box it needs, nothing kept from the press: `_surfacePicture` is gone); a
  hover's `pixelAt` (no stroke open) asks only the pixel it reads, `pictureForMarks(box)` told a one-pixel box, and
  keeps nothing (as built after P6's reviews: a whole picture at every hover would cost by the drawing's size);
  `drawingExtent()` = `@_surface.gridExtentForMarks()` (never my own box, which grows). While the mark lays its
  stroke again (`_relaying`), `pixelAt` and the
  flood answer from `_reads` (as built at P9: keyed by the PLACE of the hook that read, its point's index in the
  trail, `_hookRunsAt`, `_keepRead`, `_readAgain`, never by the order hooks run in; and the picture is read in
  boxes, never taken whole: the picker's one pixel, the flood's chunk-aligned boxes doubling as it reaches their
  edge, `_floodGrowingFrom`), the three choosing verbs (`setInk`, `armPreviousTool`,
  `openPendingText`) and the feedback verbs do nothing.
- **While my stroke is open** (`strokeIsOpen: -> @_strokeOpen`, a transient field `beginOn` sets and `finishAt`
  and `abandon` clear) I am left out of every copy and save (`isLeftOutOfCopiesAndSaves: -> @_strokeOpen`): a
  world saved with the button down holds no half-made mark, on a drawing or anywhere. Once I am kept, the
  surface my reading verbs ask on a re-lay is the container I stand on then (`@_surface ? @parent`: the
  prototype's `paperForMyTool`), so an eraser's mark moved to another page lays that page's paper.
- **`ink()` and `penSize()`**: `@inkColor ?= <the holder's, read as today>`, and the same for the size; `setInk`
  writes the holder and `@inkColor`. So a mark has the ink and size of its first use, and a re-lay paints with
  them. As built at P8: `inkColor` is the ink at the press; what `ink()` answers during a stroke and a re-lay is a
  transient (`_inkNow`) the re-lay starts from `inkColor`, which `setInk` writes as the stroke runs and as it is
  laid again, the holder only while the stroke is open; so a hook that sets the ink mid-stroke is followed by its
  re-lay too, and a re-lay changes no one's choice. On a re-lay under a resize `penSize()` answers the size scaled (§4.7).
- **Its protocol with the hand** (four calls, plane points of the surface):
  - `beginOn(surface, planePoint)`, the same on every surface: `@_surface = surface`; the surface is told a
    stroke opens on it (`surface.aStrokeOpens?()`: only a drawing has something to do then, §4.6); nothing of
    the grid is kept (what needs the grid pixels a plane unit covers asks `_gridPixelsPerPlaneUnit()`,
    `gridExtentForMarks()` over the surface's extent as they stand, §4.4); I become the surface's front child,
    my box at the press the least a widget takes, 5 × 5 (`setBounds` before and after the add, as
    the prototype does, so a page that keeps records of its children keeps mine; I grow from there as I lay:
    `_growToHold`);
    seed = the surface's `nextStrokeSeed?()` (a drawing's count of strokes, as today) or, where none answers, a
    number derived from the press's grid point
    (`x * 73856093 ^ y * 19349663`, any fixed mix: no new world state). Then `strokeOpensAt gridPoint, seed`.
    A plane point becomes a grid point one way, wherever it is needed: `floor((planePoint - the surface's top
    left) * the grid pixels a plane unit covers)`, which on a drawing is `drawingPointAt`'s arithmetic (call `drawingPointAt` itself where
    the surface has one, so the two cannot drift).
  - `goTo(planePoint)`: `strokeReaches gridPoint`.
  - `finishAt(planePoint)`: feedback goes, `strokeEnded? gridPoint` in a `try`, and in its `finally`, in this
    order: where I laid nothing (the colour picker, the text tool, a fill that took no row) I am destroyed;
    where my surface keeps marks as paint it takes me (`@_surface.takeAsPaint @`: my raster laid into its
    painting as one step, then I am destroyed, §4.6); else I am cut to what I laid (`_cutToWhatILaid`:
    `_laidBox`, outward to whole plane units; my points shifted; `madeGridExtent` set; one `setBounds`) and
    stay. `@_surface` and `@_strokeOpen` are cleared last. As built at P6, where every surface that takes marks
    is a drawing: the first two endings only (a mark destroyed already, by a hook that destroyed its drawing,
    has neither); the cut lands at P7 with the first surface that keeps a mark, `madeGridExtent` with P8's
    kept mark (the grid is asked of the surface at `beginOn`, a local).
  - `abandon()`: a cancelled press: `@fullDestroy()`, on every surface. No hook runs, and nothing is put back
    anywhere: all I laid, I laid on my own raster. As built: the thin settling wrap of `_abandonNoSettle`, which
    clears the feedback first (a cancelled line's preview must not stay on screen), destroys me once (not where
    I died already as my drawing's child) and closes my stroke last.
  - `hoverAt(surface, planePoint)`: `@_surface = surface`, then `@hovered? gridPoint`. Asked of an instance the
    hand keeps for this alone (§4.3); it is never in the tree.
- **A stroke by a call** (scripting API, replaces `CanvasGlassTopWdgt.strokeThrough`):
  `MarkWdgt.strokeThrough(surface, planePoints)` = the mark class in reach of `surface`, `beginOn`, `goTo` each,
  `finishAt`, with today's refusals in today's words (no tool in reach; a stroke open). The drawing keeps a thin
  `strokeThrough(points)` in drawing pixels that maps and delegates, so `SystemTest_scriptStrokeByACall` reads the
  same.
- **As a kept widget**: it extends `CanvasWdgt` for its raster (as the prototype's does), which makes it a panel
  by inheritance: it turns off what a panel offers and a mark must not (it accepts no drops, it is no surface:
  `takesMarks` answers false for it by §4.4's rule). No paper, no border (`_surfaceFill`, `_surfaceStroke` answer
  `undefined`),
  `colloquialName: -> MarkWdgt.wordsFor(@constructor.name) + " mark"`, `catchesPointerAt` = a painted pixel of
  mine or one within 3 plane units of it (thin marks stay pickable; D8), and its menu is a plain widget's.
- **Statics**: `@named` (a subclass of mine, through `classNamed`), `@takesASize`, `@wordsFor` (strip a closing
  `MarkWdgt`: the words are exactly today's, so no tooltip, overflow row or menu title changes), `@numberIn`,
  `@namesMadeHere`, `@aNameAToolMadeFromCanTake` (`"SprayMarkWdgt"` → `"Spray2MarkWdgt"`).

The twelve stock classes are renamed `XTool` → `XMarkWdgt` (`PencilMarkWdgt` … `FilledEllipseMarkWdgt`), each
`extends MarkWdgt`, its body untouched (D11).

### 4.3 The hand lays the stroke

All in `src/ActivePointerWdgt.coffee` (core). Two transient fields (never saved, never copied): `_strokeMark` (the
mark whose stroke is open) and `_hoverMark` (the one instance kept to ask `hovered` of).

**The two instances' lives, exactly.** A widget registers itself when constructed (§1), so each is DESTROYED
(`fullDestroy`), never dropped, and neither is ever made per cycle: a class's instance numbers
(`Widget.assignUniqueID`, drawn wherever a widget is named `Class#n`) must stay a function of the event stream,
and the number of cycles a pointer rests is not one.

- `_strokeMark`: made at a hosted press, and from then until the release a child of its surface. It ends at
  the release (`finishAt`: destroyed where it laid nothing, taken as paint and destroyed by a drawing, kept as
  the surface's child otherwise), at a cancelled press (`abandon`), and wherever the hand
  forgets its press without an ending (`_forgetPressBookkeeping`: `abandon`). A surface that asks whether a stroke
  is open on it (a drawing's undo, §4.6) asks its own children, not the hand (`MarkWdgt.strokeIsOpen`, as built
  after P6's reviews: the hand lets go of `_strokeMark` before `finishAt`, so its own `strokeEnded` would not count).
- `_hoverMark`: made the first time `hovered` is asked for a tool class on a surface (`_hoverMarkOf`), reused while
  that class and that surface stay the host's, and destroyed the moment the feedback is cleared for any of the
  reasons below (no host, another tool, another surface, a carry, an absent pointer), at a hosted press, and in
  `_forgetPressBookkeeping`. It is never in the tree. So no instance of a tool class outlives the pointer's stay
  on a surface with that tool: a class the person made can be removed the moment the pointer is on its toolbox
  (`SystemTest_macroDuplicateAndRemoveAVariant`), and a world reset finds none (the world's teardown reaches
  `_forgetPressBookkeeping` through `_forgetGestureBookkeepingNoSettle`; the recovery after a thrown error,
  `forgetHoverAndNonFloatDrag`, lets the hover instance go too; the object-lifetime audit, `WORLD_INVENTORY_*`,
  counts live instances across resets and would name a survivor).

**Who hosts.** One private query, asked at a primary press and at a hover:

```coffee
# THE SURFACE A STROKE BEGUN ON `pressed` LAYS ITS MARK ON, with the mark class in its reach; undefined where a
# press is an ordinary press. Climbing from the pressed widget: chrome keeps its press (the editor-chrome answer,
# the one a click's focus asks); a widget a tool is still making keeps its press (the text holding the caret, a
# drawing's pending stamp); the first widget that takes marks is the surface; a window's edge ends a tool's reach.
_strokeHostOf: (pressed) ->
  each = pressed
  while each?
    return undefined if each.excludedFromEditorFocusTracking?()
    return undefined if each.isStillBeingMadeByATool?()
    break if each.takesMarks()     # every widget answers (Widget: false), as built at P7
    return undefined if each.isFrame?()
    each = each.parent
  return undefined unless each?
  toolName = User.holderOfDrawingPieceFor(each, "tool").heldDrawingChoice "tool"
  toolClass = classNamed toolName  if typeof toolName is "string"
  {surface: each, toolClass}  if toolClass?.prototype.beginOn?
```

`isStillBeingMadeByATool` is answered true by a text while it is a drawing's `pendingStamp` or while it holds the
caret and was opened by the text tool (a flag the opening sets and the end of its edit clears). `takesMarks` is
§4.4. `User.holderOfDrawingPieceFor` is the climb in its core home (P1).

**The press** (`processPointerDown`). Everything up to and including `@mouseDownPosition = @position()` stays
shared. In the last arm (the ordinary press), after `w = @topWdgtUnderPointer()`:

```coffee
      host = @_strokeHostOf w  unless e.button is 2 or e.ctrlKey
      if host?
        # A PRESS WITH A TOOL IN HAND ON A SURFACE THAT TAKES MARKS is the start of a stroke and nothing else:
        # what a press puts away is put away, nothing is booked to grab, select in, hold or click, and a
        # finger's drag draws at once
        @destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem w
        @stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere w
        @cleanupMenuWdgts w, alsoKillFreshMenus: true
        @mouseButton = "left"
        @mouseDownWdgt = undefined
        @pressOriginPoint = @position()
        @pressOriginEventTime = WorldWdgt.timeOfEventBeingProcessed
        @_pressArmedForMouseSemantics = true
        # the feedback goes at once, declaration and widget: a tool that reads its surface's picture at the
        # press (a fill, the picker) must not read a pen's outline
        world.dropToolFeedback()
        @_letHoverMarkGo()
        host.surface.bringToForeground()
        @_strokeMark = new host.toolClass
        @_strokeMark.beginOn host.surface, host.surface.screenPointToMyPlane @position()
      else
        … the ordinary press, as it stands …
```

This is the recipe the prototype runs (`prototype/proto-page.js`, `H.processPointerDown`), measured. A press ON a
drawing's pending stamp is no host (the climb), so it stays the ordinary press that puts the caret back.
`pressWouldBakeColdText` keeps working because the drawing now answers `pendingStampAPressWouldCommit` (§4.6).

**The moves.** In `processPointerMove`, after the move pipeline: `@_strokeMark?.goTo
@_strokeMark.surfacePlanePointOf @position()` (the mark maps through its surface's `screenPointToMyPlane`). A
drained event only, so a replayed stroke is a function of its events. In `_dispatchEventsFollowingMouseMove`,
`pressedMovesAreWithheld` also holds while `@_strokeMark?`: no widget is handed a pressed move of a stroke the
hand is laying.

**The release** (`processPointerUp`). A first arm, before the float-drag arm:

```coffee
    if @_strokeMark?
      mark = @_strokeMark
      surface = mark.surfaceBegunOn()
      @_strokeMark = undefined
      mark.finishAt mark.surfacePlanePointOf @position()
      # the focus a click there names, and the menus a click there leaves put away
      @_focusAsAClickOnNoSettle surface
      @cleanupMenuWdgts surface
```

then the shared tail (`@mouseButton = undefined` … `@_dissolveHoverStateOfTouchStroke()`). A stroke's press has no
audience (`_pressAudience` is empty: the shared head of `processPointerDown` ended the last press's, and a hosted
press climbs none), so no `pressEnded` is owed. The focus line is NOT in the prototype and is needed: today the
release is a click on the glass, which makes the drawing the editor focus (`focusesAsAWhole`), and the undo keys
act on the focus. The macro toolkit's script stroke does the same
three things by hand today (`_strokeByScript`).

**The cancel** (`processPointerCancel`): `@_strokeMark?.abandon()`, then `@_strokeMark = undefined`, before
`_cancelPressOf`.

**A finger.** `_pressArmedForMouseSemantics = true` at a hosted press replaces what
`CanvasGlassTopWdgt.ownsDragsStartingOnMe` did through `_touchPressArmsAtOnce`. Measured with real touch events
on all four configurations.

**Feedback at a hover.** In `_dispatchEventsFollowingMouseMove`, after the loop over `mouseOverNew`, one call that
shows or clears the tool's feedback, written so that on a drawing it shows and clears exactly when the glass does
today (this timing is in most paint references: the pen's outline stands where a stroke ended, and does not stand
after a click that never moved):

- nothing is asked while `@_strokeMark?` (the open stroke's own verbs show and clear feedback);
- **cleared** when the hand carries or drags something (`isThisPointerDraggingSomething()`), when the pointer is
  absent, when `_strokeHostOf @topWdgtUnderPointer()` answers none or a tool with no `hovered`, or when it
  answers another surface than the one the feedback stands on;
- **asked** (`@_hoverMarkOf(host).hoverAt host.surface, <plane point>`) exactly where the loop would send the
  surface a hover move or a pressed move today: the pointer stands off its last press
  (`!@mouseDownPosition? or !@mouseDownPosition.equals @position()`), and either no button is down or the
  pressed-move channel is open (`not (pressedMovesAreWithheld or pressedMovesAreEventOnly)`);
- otherwise the declaration stands as it is.

`_hoverMarkOf(host)` answers the kept instance while its class and surface are the host's, else destroys it and
makes one.

### 4.4 A surface

A surface answers six questions. `Widget` answers the first with `false`; the others are asked only of a widget
that answered `true`. A stroke is the same on every surface until its release: `keepsMarksAsPaint` is asked
there, once (and by the `stamp` verb, §4.8), and nowhere else.

| question | the desktop (`WorldWdgt`) | a Maker page (`StretchablePanelWdgt`) | a plain panel (`PanelWdgt` itself) | a drawing (`StretchableCanvasWdgt`) |
|---|---|---|---|---|
| `takesMarks()` | `true` | not `sitsInViewModeContent()` | `@constructor is PanelWdgt and not @sitsInViewModeContent()` (D7) | not `sitsInViewModeContent()` |
| `keepsMarksAsPaint()` (asked at a stroke's release) | no: the mark stays its child | no | no | `true`: it lays the mark's raster into its painting, pixel for pixel, and destroys the mark (`takeAsPaint`, §4.6) |
| `gridExtentForMarks()` (its box in grid pixels) | its extent: one grid pixel a plane unit (D5) | its extent | its extent | `drawingExtent()` |
| `paperForMarks()` (as built at P9: a `Paper`, a ground colour and the wallpaper pattern it wears or none, laid by one road, §4.8) | its colour under its wallpaper's pattern | its PRESENTING fill, even while it is edited | its fill as shown | `paperColor()`, flat |
| `pictureForMarks(box)` (what a fill and the picker read; told a box, only that part of it, undefined off it: a hover's one pixel, as built after P6's reviews) | as built at P9: the box painted in the world's picture mode (`WorldWdgt.paintingAPictureForMarksOf`: the open mark, feedback, the caret, the grip, overlays, highlights, selection rings, the hand and the surface's own shadow left out; kept marks and windows in) | the same (`PanelWdgt.pictureForMarks`) | the same | its painting (`_wholePainting()`), in drawing pixels |
| undo of marks (§4.10) | its own history | its own history | its own history | its drawing's history, as today |

`IconGridPanelWdgt` is the base of both the desktop and a folder's panel: the `true` goes on `WorldWdgt` itself,
so a folder takes no marks. A document, a sheet, a scrolled pane, a toolbar's panel take none: they place their
children.

With a tool in hand everything standing on a surface is paper: a press on a text, a button or a slider's track
on a slide begins a stroke (the climb passes them). Two known edges, accepted (D9): a slider's KNOB keeps its
press (it answers as chrome always), and a desktop icon is paper.

### 4.5 Feedback

Core, beside the drag affordances:

- `WorldWdgt.toolFeedbackDeclared` (`{surface, box, paint}`: `box` a Rectangle in grid pixels of the surface,
  `paint` a function laying the feedback on a context framed in those grid pixels; or `undefined`),
  `WorldWdgt.toolFeedbackWdgt`, both cleared in `_teardownWorldStructureNoSettle` with the three drag-embed
  declarations.
- `WorldWdgt.dropToolFeedback()`: the declaration cleared and the widget destroyed at once (the hand's hosted
  press asks it, §4.3).
- A reconcile step run where `addDragAffordanceWidgets` runs (once a cycle, before paint): no declaration, or its
  surface an orphan → the widget is destroyed. A declaration that is not the one shown → the widget is made if
  absent (or re-homed if its parent is another surface) as the surface's front child, placed on the declaration's
  box outward to whole plane units (`_applyMoveTo`, `_applyGrantedBounds`), its raster cleared and painted
  through `setTransform scaleX, 0, 0, scaleY, -left * ceilPixelRatio, -top * ceilPixelRatio` where the scale is
  device pixels per grid pixel **spelled as the glass spells it for a drawing** (`ceilPixelRatio * @width() /
  grid.x`: the same number to the last bit, which is what makes the pixels identical) and `left`, `top` are the
  placed box's offset from the surface in plane units. The same declaration object shown again does nothing.
- `ToolFeedbackWdgt` (`src/ToolFeedbackWdgt.coffee`, core, about 15 lines): `extends CanvasWdgt`,
  `_ephemeralOverlay: true`, no paper, no border, `colloquialName: -> "tool feedback"`.

The mark's three feedback verbs each know their box (`previewDot`: the nib's box; `previewShape`,
`previewPolygon`: `_nibBoxOver`) and declare `{surface: @_surface, box, paint}`; `clearPreview` clears the
declaration. A drawing must leave an ephemeral child where the reconcile put it (§4.6). The feedback widget
always stands in front of an open mark: the hosted press drops the feedback before it adds the mark (§4.3), so
whatever feedback the stroke then declares is made after the mark, as the surface's front child.

This is the prototype's `Proto.declareFeedback` / `Proto.reconcileFeedback` / `ProtoFeedbackWdgt`, measured
(§0.4). The prototype finds the box by running `paint` on a measuring context; the product passes the box.

### 4.6 The drawing, without a glass

`StretchableCanvasWdgt` takes from the glass:

- the pending stamp, whole: `pendingStamp`, `openPendingText`, `_holdPendingStampNoSettle`, `_layPendingStamp`,
  `_layPendingStampNoSettle`, `cancel`, `pendingStampAPressWouldCommit` (now "while a tool is in my reach":
  `User.holderOfDrawingPieceFor`, not in view-mode content), the clearing in `_reactToChildRemoved`;
  `textStyleSubject: -> @pendingStamp`;
- `aStrokeOpens()`: commit the pending stamp, as a step of its own. No step is opened for the stroke: until
  its release a stroke touches nothing of mine (through Run A, where the mark still lays straight into my
  painting, this also opens the stroke's step: §6, P4 and P6);
- `keepsMarksAsPaint: -> true`, and the taking, the ONE place a stroke meets my painting:

  ```coffee
  # A MARK WHOSE STROKE CLOSED ON ME BECOMES MY PAINT, as one step of my history, and is gone. Its raster is
  # at my grid (MarkWdgt: "my raster is at my surface's grid"): its pixels are mine already, so I lay them
  # where they stand, pixel for pixel, whatever size I show at. What the mark showed over me is what I hold
  takeAsPaint: (mark) ->
    @beginStep()
    try
      @_paintImage mark.strokeRasterOrigin(), mark.strokeRaster(), new Point 1, 1
    finally
      @endStep()
      mark.fullDestroy()
  ```

  `_paintImage` is the ONE body that lays a picture into my painting (the stamp's, today). It gains a third
  argument, and its four laying lines become a class-level function a mark's own `stamp` verb calls too
  (§4.8):

  ```coffee
  # LAY `image` INTO MY PAINTING, its top left at the drawing pixel `at`. `scale`: the drawing pixels one
  # logical pixel of the image covers. A picture taken as it shows on me (a dropped widget's, my pending
  # text's) covers my grid over my extent, the default; a raster at my grid (a mark's) covers 1 and 1,
  # and is then copied pixel for pixel
  _paintImage: (at, image, scale) ->
    scale ?= new Point @drawingExtent().x / @width(), @drawingExtent().y / @height()
    size = new Point Math.ceil(image.width * scale.x / ceilPixelRatio), Math.ceil(image.height * scale.y / ceilPixelRatio)
    StretchableCanvasWdgt.layImageOn (@getContextForPainting at.extent size), at, image, scale

  # THE LINES THAT LAY A PICTURE on a context framed in drawing pixels. Class-level: I lay into my painting
  # with them, and a mark onto its own raster (MarkWdgt.stamp)
  @layImageOn: (context, at, image, scale) ->
    context.save()
    context.translate at.x, at.y
    context.scale scale.x / ceilPixelRatio, scale.y / ceilPixelRatio
    context.drawImage image, 0, 0
    context.restore()
  ```

  With the default this is today's `_paintImage`, line for line (read it before editing: the method's body
  is authoritative, not this copy). So a dropped widget, my pending text and a mark are laid by the same
  lines, and only a picture that is not at my grid is resampled. The step's damage is the box the stroke
  LAID (`MarkWdgt.strokeLaidBox`, the merge of every box its funnel was told), as the prototype declares it
  (`Proto.land`, `'pixels'`), never the raster's chunk-wide box: so the undo keeps exactly what the stroke
  touched. As built, `takeAsPaint` follows the drawing's one rule for its writers (it joins a step open on me,
  else opens its own and closes it, as a stamp and a clear do), and `_paintImage(at, image, scale, damage)`
  takes the damage as a fourth argument, the picture's box by default. Measured with the raster's box first:
  `SystemTest_macroLinePreviewsThenPaints` and `SystemTest_macroSprayPaintsTheSameDotsForTheSameStroke`, which
  read a step's box, read 0,0,64,64 and 64,256,128,64 where the stroke laid 10,10,41,21 and 84,284,93,33.

  What a first paint sets (`getContextForPainting`: painted, the grid, the page's ratio) is therefore set at a
  first stroke's RELEASE. A stroke that is cancelled never reaches me, so there is nothing to put back:
  `cancelStep` is deleted, with the three things `beginStep` kept for it alone (`painted`, `grid`, `ratio` of
  `_openStep`) and `StretchableWidgetContainerWdgt.uncrystallizeRatio`, its only caller's helper (grep each
  first; their long comments go with them). The tests of a cancelled stroke keep their assertions and lose the
  names: `SystemTest_macroACancelledStrokeLeavesNoPaint`, `SystemTest_macroACancelledStrokeIsNoUndoStep`,
  `SystemTest_macroADrawingOutOfAnyPageKeepsItsStrokes`;
- **what I show is kept until my painting changes** (D18; unit P5b, before any stroke is a mark over me). I
  show my painting through a second buffer, at my extent (`backBuffer`; my painting is at my grid). Today
  `_createRefreshOrGetBackBuffer` draws the whole painting into that buffer at EVERY paint of me, so
  anything that moves over me (a mark, the pen's outline, a carried widget, a menu) costs a redraw of my
  whole picture: a copy at my own size, a resampling where I show scaled (measured: Appendix B.2). The rule:
  I draw it when it is stale, and it is stale when my painting changed or the buffer is new.

  ```coffee
  # WHAT I SHOW IS STALE: my painting, or the buffer I show it through, changed since I last drew the one
  # into the other (_createRefreshOrGetBackBuffer). Never saved, never copied: a restored or a copied
  # drawing starts stale
  _shownIsStale: true

  # MY PAINTING CHANGED: what I show is stale, and I am to be repainted. The ONE place a writer of my
  # painting says so (a painter taking my funnel, an undo's swap, a new size): never _changed() alone
  _paintingChanged: ->
    @_shownIsStale = true
    @_changed()
  ```

  The writers of my painting are the places I call `@_changed()` on myself today (grep it in the file: at
  the plan's commit, `getContextForPainting`, `_swapPixelsWith`, `_takeDrawingSizeNoSettle`, and
  `cancelStep` until P6 deletes it): each calls `@_paintingChanged()` in its place.
  `_createNewFrontFacingBuffer` sets `@_shownIsStale = true` (a new buffer holds nothing; a resize makes a
  new one, `_reLayoutSelf`). In `_createRefreshOrGetBackBuffer`, right after the front buffer is made where
  missing: `return @backBuffer  if @anythingPaintedYet and !@_shownIsStale`, and `@_shownIsStale = false`
  after the three lines that draw my painting. The kept path touches nothing, the context's transform
  included (`useLogicalPixelsUntilRestore` scales on top of the transform it finds, so it must not run where
  nothing reset the transform first). The paper of a drawing never painted is laid at every paint, as today
  (one fill; its colour is read at each use). `_shownIsStale` joins both transient lists. The method's
  comment ("There is really little hope to cache this buffer…") is rewritten to say the rule;
- an undo or a redo while a stroke is open on me is refused in today's words ("A stroke is\nunder way",
  `SystemTest_macroAStrokeUnderWayRefusesAnUndo`). Today the open step says so (`@_openStep?`); with no step
  open during a stroke the open mark says so: `aStrokeIsOpenOnMe` asks my children `strokeIsOpen?()` (as built
  after P6's reviews, one fact for a press's stroke and a call's, through the stroke's own `strokeEnded` too; the
  hand's `isLayingAStrokeOn`, built first, missed the hand's own ending and is deleted); and a program's own open
  step (`beginStep` without its `endStep` yet) still refuses an undo and a redo, in words of its own, "A step is
under
  way";
- what a press and a drag on a drawing do with no tool in reach stays as it is
  (`SystemTest_macroDragPansTheDrawingWhenTheToolIsDown`, `SystemTest_macroAPendingTextCannotBeCarriedOff`). Two
  answers of the glass move to me, because the glass covered me wholly and so gave them for me: I reject drags
  (`defaultRejectDrags: true`: `Widget.findFirstLooseWidget` answers no root to grab where a widget on the grab's
  chain rejects drags, so a drag that starts on me, or climbs to me from my pending text, which refuses its own
  lift by `lockToPanels()`, lifts nothing and is the pane's to pan with); and I take the pointer on my whole box
  (`catchesPointerAt: (aPoint) -> @boundsContainPoint aPoint`; check a drawing with a transparent paper). The
  glass's `isLockingToPanels` does not move: a widget that rejects drags is never asked whether it grabs to its
  parent. A drop on me reaches me as today (the glass refused drops so that it would);
- `_reLayout`: no child "lies over me" any more, so the loop that moves each child to my top left and grants it
  my bounds goes. In its place: I note my position before I apply my granted bounds, and move the pending stamp
  and a caret standing with it by the distance I moved (`_applyMoveTo`, the move that carries a child's own
  children), so both keep their offset from my top left as today (a stretch of me keeps the offset too, not the
  drawing pixel under it: today's rule, in the comment above the method). A mark whose stroke is open on me
  rides the same move (P6). An ephemeral child is left alone (the
  reconcile places it every cycle), and so is a handle. Rewrite the method's comment to say this. Guards:
  `SystemTest_macroASavedDrawingKeepsItsPendingText`, `SystemTest_macroDrawingKeepsItsPixelsWhenItsWindowResizes`,
  and a new assertion in the pending-text test that the text follows a window move;
- `strokeThrough(points)`, `holdTool(name)`, `holdPenSizeStep(step)` (scripting API, bodies as today with the
  climb's new home); `paintSurface()` is deleted;
- `_buildAndConnectChildrenNoSettle` builds no glass; `_reactToChildRemoved` and `freshPageOfMyKind` lose their
  glass lines.

### 4.7 A kept mark as a widget

- **Cut.** At `finishAt`, where the surface keeps the mark: one `setBounds` from the box the stroke grew to
  (whole chunks) to the
  laid box (outward to whole plane units), the raster copied, the points shifted to count from my own top left.
  As built at P7 (`_cutToWhatILaid`): the copy is held as the canvas's `drawnRaster`, the field a canvas's one
  copy of its drawing rides a save under, so a kept mark paints, is hit by its ink and keeps its pixels before P8
  lays its stroke again; a mark whose laid box is off the surface's grid by the release is destroyed instead.
  During the stroke the box grows a chunk at a time and not at every move: a Maker page records a child's place
  at each `setBounds`, and a 480 × 200 stroke changes its box 8 times in 60 moves (measured on a Slides page: no
  error, the same mark).
- **Resize.** The raster is remade at the new extent and the stroke laid again, each point carried from the made
  box to the box as it is (corners to corners, the pen's margin kept: the prototype's `_carrierOfPoints`), the
  pen's size scaled by the smaller of the two factors (D6: thickness follows the box). So a mark stays crisp at
  any size, on every surface that stretches its children (a Slides page does).
- **Grid.** One grid pixel per plane unit, shown as `ceilPixelRatio` squared device pixels, as a drawing is (D5).
  A pencil is the same size on every screen, and a saved mark shows the same everywhere.
- **Selected.** A press with the pointer tool on a mark's ink selects it as any widget is selected. While a mark
  is the editor focus, a swatch and a size dot act on it (set `inkColor` / `penSizeAsMade`, remake the raster) as
  well as on the holder. This rides the property-tool funnel of `toolbars.md` §5 (D8).
- **Dropped on a drawing.** Unchanged rule: stamped with its shadow as any dropped widget, and it stays yours.
  Only a stroke BEGUN on a drawing becomes paint with no widget left (D10). Both reach the painting through
  the drawing's one picture-laying body (`_paintImage`, §4.6): the drop hands the picture the carried widget
  shows, shadow and all, scaled to the drawing's grid, and leaves the widget; the release hands a raster that
  is at the grid already, and destroys the mark.
- **A person's own tool classes.** A kept mark is an instance of its class, so a class with marks in the world
  cannot be removed until they are gone, with the words every such class gets. Guards:
  `SystemTest_macroDuplicateAndRemoveAVariant`, `SystemTest_macroRemovedVariantFallsBackToItsOriginal`.

### 4.8 The three tools that are not brushes

Their code does not change; their verbs do the right thing by asking the surface, and each verb has ONE body
for every surface (from P6; through Run A `fillAt` and `pixelAt` call the drawing's `fillFrom` and
`paintingColorAt`, as today).

- **Fill** (`strokeBegan: (pos) -> @fillAt pos, @ink()`). `fillAt` floods `@_surface.pictureForMarks()` (as built at P9: read in boxes as it grows, the flood run in the
  picture's own pixels, its runs kept with the pixel ratio they were read at, and a kept fill laid again at its
  carried scale, carried by its made box's corners: `_scaleCarried`, `_readsAFlood`; a press of a tool whose class
  reads its surface, `readsItsSurface`, waits on the SWCanvas page while letters are still loading, as a press that
  would bake a cold pending text does, asked of a trial of the read the stroke begins with, the chunk the press lies
  in: `MarkWdgt.pressWouldReadColdText`) from
  the picture pixel where the grid point begins, with the drawing's own flood (`_floodedSpans`, moved in P6 to
  where both reach it: a static of `MarkWdgt`, or a small plain class beside it; the drawing's `fillFrom`, a
  fill by a call, keeps its body and calls the same code; as built: `PictureFlood`, a plain class in
  `authoring/`, one instance a flood, and `fillFrom` deleted with the flood helpers, no caller being left,
  the picker's read `PictureFlood.pixelOf` beside it), remembers the rows in
  `_reads`, and lays them through `_layingContext`, told the rows' box in grid pixels, one `fillRect` a row in
  the PICTURE's pixels (the context's frame of grid pixels divided by `ceilPixelRatio`: on a drawing's own
  context that is the identity, which is what `_layPaintingSpans` sets today). The mark is then the rows
  it laid, of any shape, in front of what it flooded. On a drawing it is taken as paint at the release like any
  mark (§4.6): the rows are laid on whole pixels of the mark's raster, which are the drawing's, so they land
  as today's fill lays them. Measured (the strokes oracle's four fill cases, Appendix B.7): an opaque fill is today's, pixel for pixel,
  at the drawing's own size and on a drawing shown scaled, on all four configurations; a half-transparent
  one is identical on SWCanvas and 1 level of 255 off on the native page. Elsewhere it stays, cut
  to the rows' box: a frozen moment (D4). The picture is read
  with the open mark and every ephemeral left out. Measured off a drawing: Appendix B.4. One visible change
  on a drawing: the fill shows at the press, as today, but is IN the painting (and is an undo step) from the
  release.
- **Colour picker** (`@setInk @pixelAt pos`, `@armPreviousTool()`). `pixelAt` reads the same picture a fill
  reads (on a drawing: its painting). It lays nothing, so its mark is destroyed at the release, on every
  surface.
- **Text** (`strokeEnded: (pos) -> @openPendingText @strokeStart()`). `openPendingText` asks the surface: a
  drawing opens its pending stamp as today; any other surface gets an editable `TextWdgt` at that point, in the
  ink and at the pen's size, typed in at once, which simply stays a text widget when its edit ends. The mark
  itself lays nothing and is destroyed. As built at P9 (the owner's rulings of 2026-12-21): `PanelWdgt.openPendingText`;
  a text-tool press on ANY text that takes typing edits that text, never stacks a second one
  (`TextMarkWdgt.leavesThePressTo`, asked by the climb, `ActivePointerWdgt.strokeHostOf`); a text the tool
  opened whose edit ends EMPTY disappears, on a drawing too (`goesWhenLeftEmpty`, from both caret teardowns:
  `WorldWdgt._editOfTextEnded`); a stroke of another tool pressed on the text being typed ends its edit. Off a
  drawing the text is a text box, one line at the pen's size at first, its box following its letters through its
  first edit (P9's follow-up, §6).
- **Eraser**: a brush laying `paper()`, the paper of the surface it stands on, read as it lays. Off a drawing it
  covers; it removes nothing (D3). As built at P9 (the owner's direction of 2026-12-21: "take care of the
  background in a uniform way whether there is a pattern on a desktop or a flat color on a content area"): the
  paper is the surface's BACKGROUND, a `Paper` (§4.4), and every laying verb of a mark lays its ink by ONE road
  (`MarkWdgt._layInkOver`): a colour filled as it is; a paper laid as its background where the laying covers
  (`_layPaperOver`: the laying run once onto an opaque cover framed as the raster is, the paper's ground and its
  pattern's tile painted in device pixels from where the surface's own tile starts, cut to the cover, drawn at
  whole device pixels, one composite a laying), a flat paper by the same road. The desktop paints its wallpaper
  through the same fill (`Wallpaper.fillPattern`), so an eraser on the desktop lays the very pixels the desktop
  shows, and a toothpaste's shine the pattern too. A Maker page's paper is its presenting fill, never the tone it
  is edited in (the owner's ruling).
- **`stamp(widget, at)`** lays the widget's picture, no shadow, on the mark's raster through `_layingContext`
  (told the picture's box), with the drawing's own picture-laying lines (`StretchableCanvasWdgt.layImageOn`,
  §4.6, handed the grid pixels a plane unit covers, as they stand, as the scale: the drawing and the mark call the same code). On a drawing the
  picture then reaches the painting with the rest of the mark's raster, at the release, inside the stroke's
  one step (`SystemTest_macroPaintVocabularyReachesEveryVerb` (g), and (c) for `paintContext`: its guard).
  Where the surface KEEPS marks the verb is refused in words in this plan ("A stamp is laid\non a drawing",
  asked through `keepsMarksAsPaint`): a kept mark would have to hold the picture in its record, which needs
  the serializer's canvas path (BACKLOG line). No stock tool calls it. Not prototyped: §7.

### 4.9 Holders and the toolbox

- **The climb's core home (P1).** `ToolbarWdgt.holderOfDrawingPieceFor` → `User.holderOfDrawingPieceFor(aWidget,
  piece)` (static, scripting API marker moves with it); `ToolbarWdgt.wearsDrawingPiece(aFrame, piece)` →
  `aFrame.wearsDrawingPiece piece` on `FrameWdgt`. Both bodies are already duck-typed and name no part class.
  The hand (core) needs the climb, and core must not reach into `app-kit` (D13).
- **The pointer tool.** `PaintToolbarWdgt` gains the pointer, first of its tools, after Undo and Redo: a
  `HolderChoiceButtonWdgt` whose `drawingChoice` is `undefined`, lit while its holder holds no tool (its own lit
  test, so a name that names no tool lights it too). A second tap on a lit tool still puts it
  down (owner's ruling), which lights the pointer.
- **The person is born with an empty hand** (`User.armedDrawingTool: undefined`), so nothing in the world leaves
  marks until a tool is picked from a toolbox floating there. A Draw window still holds the pencil if it holds
  none (`ImageWdgt._buildDockedToolbarsNoSettle`). 41 test directories name `armedDrawingTool`: most read a
  window's; each that relies on the person's pencil states it (`world.user.holdDrawingChoice "tool", …`). Landed
  at P7's start, ahead of the pointer cell (P7's research: with the pencil in every person's hand from birth, a
  desktop, a plain panel and a page taking marks would turn every press on them into a stroke): a run of the
  suite with an empty hand at birth failed 12 tests, the same on both pointers, and each now states the pencil.
- **The Slides app looks as it does now** (owner, 2026-12-19): no toolbox is docked there by this plan. Marks
  reach a slide through a toolbox floating in the world (the Super toolbar offers one) or held by a program.
  Toolbars for Slides are a later, separate piece of work (BACKLOG).

### 4.10 Undo off a drawing

On a drawing nothing changes: a stroke is one step of `DrawingHistory`. Off a drawing each surface keeps a small
history of the marks made on it (a plain collaborator, `MarkHistory`, the `DrawingHistory` pattern; transient in
saves and copies): `finishAt` records the kept mark; `undo` sends the last recorded mark that still stands on the
surface to the bin (or destroys it where the world has no bin) and `redo` puts it back where it was; a mark the
person moved off the surface or removed is skipped. The surface answers the existing four messages (`undo`,
`redo`, `canUndo`, `canRedo`) by forwarding to it, and tells the world its answers changed
(`noteUndoAnswersChanged`), so the undo keys and the Undo and Redo cells find it through
`WorldWdgt.undoSubject` with no new mechanism. Read `undoSubject` before writing P11: a stroke's release makes
its surface the editor focus (§4.3), which is what makes a slide page the subject; whether the DESKTOP can be the
subject (the world as a focus) is the one open point of P11. If it cannot without a special case, undo on the
desktop is left out of this plan and gets a BACKLOG line: say so to the owner in P11's summary. ⚠ Four new members on `PanelWdgt` and `WorldWdgt` move inspector
pictures: run `fg recapture-inspector` in that unit and look at what moved.

### 4.11 The macro toolkit and the scripting API

`MacroToolkit.coffee`: `strokeOnDrawing_InputEvents` and `clickOnDrawing_InputEvents` take the drawing (the
`StretchableCanvasWdgt`) where they took its glass; `_glassAStrokeLaysOn` becomes "the surface a stroke through
these points lays on" (the hand's `_strokeHostOf` at the first point, the same surface under every later point is
no longer required on a drawing: the run does not break; keep the requirement that the press meets the surface
bare of a pending stamp); `_strokeByScript` calls `MarkWdgt.strokeThrough` (as built at P7, through the tool
class in reach, `(User.toolClassHeldFor surface).strokeThrough`: the harness may not name a lazy part's class, §4.12,
and every tool class carries `MarkWdgt`'s statics; the call answers the mark it kept, undefined where none is kept,
as `duplicate()` answers its copy, so a `scriptingApi` test reads no tree). A click the toolkit aims at the bare
desktop (`clickOnDesktopAt`) fails by name, `CLICK LAYS A STROKE`, where its press would lay one. Add the general pair
`strokeOnSurface_InputEvents` / `clickOnSurface_InputEvents` (any surface that takes marks) and make the two
drawing verbs thin names over them, or rename all call sites in the P5 sweep: choose by the size of the diff, and
say which in the unit's summary. `src/macros/MACRO-PATTERNS.md` "Paint" and `src/macros/CLAUDE.md` follow.

Scripting API calls after this plan: `MarkWdgt.strokeThrough`, `StretchableCanvasWdgt.strokeThrough`,
`.holdTool`, `.holdPenSizeStep`, `User.holderOfDrawingPieceFor`. Each keeps its `# scripting API` marker and a
`scriptingApi` test that calls it (`scripts/scripting-api-gate.js` holds them to each other; the gauntlet's
`apihold` leg holds each by its no-op).

### 4.12 Parts and gates

- `MarkWdgt`, the twelve stock classes: `authoring`. `ToolFeedbackWdgt`, the hand's host, the world's declaration
  and reconcile, `takesMarks` on `Widget`/`PanelWdgt`/`WorldWdgt`, the holder climb, and `MarkHistory` (`PanelWdgt`
  makes it: P11's record): core.
- The hand names no part class: the tool class arrives as data (`classNamed`), the mark is asked by capability
  (`.prototype.beginOn?`), surfaces by capability.
- Gates to expect: `check-part-edges` (a core mention of `MarkWdgt` outside a comment fails: do not write one),
  `check-call-separation` / layering (public vs `_private` across objects: the surface questions are public),
  tier naming (a new `_commit*` / `_apply*` name meets its name table: run its self-test before the gauntlet),
  `check-invalidation-receivers` (a mark invalidates only itself), dead methods, unresolved sends, the stinks'
  ratchets, the scripting-API gate, `check-source-vault`, the doc-narration ceilings.

---

## 5. Decisions

Settled with the owner (do not reopen):

| # | decision |
|---|---|
| D1 | The widget class per kind IS the tool ("approach 3"). A toolbox cell names a mark class; "Make my own" makes a subclass. |
| D2 | The pointer tool exists; a toolbox in the world defaults to it, a Draw window's to the pencil; a second tap on the lit tool ALSO puts it down. |
| D3 | The hand lays the stroke; the glass goes. The mark belongs to the surface of the STARTING press. With a tool in hand everything on that surface is paper; chrome is never paper; a tool's reach stops at a window's edge. The eraser lays the paper of the surface it stands on. |
| D4 | The fill is a widget of the shape its flood took of the surface's picture ("it would be an odd tool to use on the desktop or on a slide, but hey you CAN"). The picker reads the same picture. |
| D14 | The Slides app keeps its present look for now; tests prove the ellipse and the others work on a slide; Slides toolbars are finessed later. |
| D15 | A stroke is a mark over its surface until its release on EVERY surface, a drawing included; a drawing then takes it as paint. No verb of a stroke asks what it is on. The owner, of a mark that painted straight into a drawing and never stood in the tree: "this seems a special case and asymmetrical, the type of thing ideally we'd avoid in Fizzygum". What that special case bought was the screen DURING a stroke staying today's to the pixel; what it cost was a second way to lay, a second way to cancel and a second home for the fill. Measured for the symmetric version (Appendix B.1): the painting a stroke leaves on a drawing and the screen at rest are still today's, at any size the drawing shows, byte for byte in every opaque ink and within a rounding in a half-transparent one (D17). |

Taken by the author under "settle these remaining open points as per your own suggestions" (each can be
overruled; the pictures are in `review.html`). Two came later, out of measurements: the refinement in D17
and the whole of D18. The owner agreed to both on 2026-12-19, with the measurements before them, so they stand
with the settled ones; and D19, the answer to three questions P2 raised, agreed on 2026-12-20:

| # | decision | why | to overrule |
|---|---|---|---|
| D5 | Off a drawing a mark's grid is one pixel per plane unit (as a drawing's), not the device's | in device pixels every pen is half as thick at ratio 2, and a saved world shows other sizes on another screen (pictures: both, side by side) | `_gridPixelsPerPlaneUnit` (read as it stands) |
| D6 | Under a resize a mark's thickness follows its box | a slide scaled down keeps its drawing's proportions (pictures: both) | `sizeAt` answers `penSizeAsMade` |
| D7 | A plain `PanelWdgt` takes marks; its subclasses each say their own answer | thirteen subclasses place, scroll or file their children; saying no once beats saying it thirteen times | drop the `PanelWdgt` row of §4.4 |
| D8 | A thin mark is picked up within 3 units of its ink; swatches and size dots act on a selected mark | a 1-pixel pencil line is otherwise unhittable, by finger above all | `catchesPointerAt`; P8 |
| D9 | A slider's knob on a slide keeps its press; a desktop icon is paper with a tool in hand; a desktop mark wears the desktop's shadow (the eraser's casts none: owner, 2026-12-22); a desktop stroke carried over a window shows in front of it | each is what the existing rule gives; none needed a special case | per item, a line in the climb |
| D10 | A mark dragged onto a drawing is stamped with its shadow and stays (today's drop rule); only a stroke begun on a drawing becomes paint | the rule is by ACT, not by class: one drop rule for every widget | `_reactToChildDropped` |
| D11 | Names: `PaintTool` → `MarkWdgt`, `XTool` → `XMarkWdgt`, uniformly | `Wdgt` is the widget suffix; `RectangleWdgt` already exists and means the FILLED box, so the outline rectangle cannot take it; a uniform rule keeps `wordsFor` one line and every tooltip unchanged. The owner's shorter names (an ellipse widget, a segment widget) are one later rename | one rename unit |
| D12 | A stroke that leaves its drawing and returns follows the pointer, cut at the edge; `strokeRunBreaks` is deleted | the hand has the stroke wherever the pointer goes; the break existed because the glass lost the pointer | — |
| D13 | The holder climb moves to `User` / `FrameWdgt` | core needs it; a guard into `app-kit` would also work and is the fallback | `ToolbarWdgt?.holderOfDrawingPieceFor(…) ? world.user` |
| D16 | A mark's box is what it has laid so far, grown a chunk of 64 grid pixels at a time (plane units, wherever the grid is the screen's); it is not its surface's box for the whole stroke | the owner: "If we draw an ellipse on a desktop rather than on a small canvas, same size ellipse, it should cost the same, no?" Measured: it then does (Appendix B.2), and the kept mark is the same | the chunk's size is one number; a box at the surface's is §10's rejected alternative |
| D17 | A drawing takes a mark as its PICTURE, and the picture is at the drawing's own pixels: a mark's raster is at its surface's grid (§4.2), so at the release the drawing lays it into its painting where it stands, pixel for pixel, and destroys the mark. On every drawing, at any size it is shown. The owner's first sentence of the idea was this: "the ellipse widget drops on the canvas and leave the mark"; asked which of the measured ways was the cleanest, I answered the picture on every drawing, and the owner said to go ahead. The raster at the grid is the author's, added when the picture taken as it SHOWS measured badly on a drawing shown scaled (§10); the owner agreed to it on 2026-12-19 | it adds no way to paint into a drawing (the drawing's one picture-laying body, which a dropped widget meets); a mark never paints on anything but itself, so its laying funnel has no second target; what the mark showed over the drawing is what lands, on every drawing; nothing is resampled, so nothing is softened and a fill lands on whole pixels; the release costs about what it costs today (Appendix B.2). Its price, measured (Appendix B.1): a half-transparent ink lands within a rounding of today's (SWCanvas: a pencil, a toothpaste and a line by 1 level of 255; the native page: every half-transparent ink by 1 level, those three by up to 3), because the whole stroke is composited once where today each dab is; and on a drawing shown scaled the mark shows its raster stretched, as that drawing shows its painting, which is one more buffer in that one situation | the rejected ways of §10, each a change of `takeAsPaint` and of the mark's raster or funnel |
| D18 | A drawing redraws the buffer it shows only when its painting changed (§4.6, unit P5b). The author's, agreed to by the owner on 2026-12-19: it came out of measuring a stroke on a drawing shown scaled, where every paint over the drawing redraws its whole scaled picture | the reasoning of D16 (the owner's question: the same ellipse should cost the same wherever it is drawn), applied to the drawing itself: a stroke should cost by what is drawn, not by what it is drawn on. Without it, on the SWCanvas page at ratio 2 a move over a 1096 × 685 scaled drawing costs 124 to 144 ms whatever is drawn (as built: 160 to 189), and the design's release 297 to 406 ms where as built's is 166 to 203: the release repaints the drawing two or three times, and each is a full redraw. With it: a move 7 to 25 ms, the release 109 to 114 (Appendix B.2). It changes no picture: the 72 measured strokes show the same drawing with and without it; the whole suite passes with the rule planted into the page (618 tests, 0 failed); and an observer over the whole suite compared 2250 paints the rule would keep with a fresh redraw, none stale (Appendix B.9) | leave unit P5b out: nothing else depends on it. The price is B.2's rows without it: on SWCanvas a stroke on a scaled drawing costs about what it costs today a move, and one to two redraws of the drawing more than today at the release |
| D19 | A tool's vocabulary ends at `MarkWdgt`, and a tool's code view and the editing of its members read that one line (unit P5c). `MarkWdgt` declares it class-side (`@inheritedMembersEndAt: -> MarkWdgt`, which every tool class inherits), and a reader takes the OUTERMOST line any class on a chain declares, so nothing below `MarkWdgt` moves it down: (a) a tool's member list with Inherited on lists the members from `MarkWdgt` down (its hooks, its sizes, the paint verbs: a few dozen), not a widget's 600; (b) Save, Add and Rename refuse, on a tool class, a name a class above the line holds (`step`, `color`, `children`, `bounds`), in words like "'step' is a widget's own member: a tool can't redefine it", and accept a hook or a paint verb, a parent tool's included; (c) removing a tool class discards the hover marks of it that a pointer keeps, and refuses only while a mark of it stands (a stroke in progress, or a mark kept on a surface). Raised at P2 as the review page's three questions; the author's recommendations, agreed to by the owner on 2026-12-20, who asked whether the line should rather be a parameter the door passes to the inspector, and agreed it is the class's | the line is a fact about the tool, not about the door that opens it: every way to reach a tool class (Make my own, Edit code, the code browser, Find in code, an inspector copied or loaded) gets it, and the refusal, which no view parameter reaches, reads the same line, so it is drawn once; the outermost line is taken because a variant overriding its parent tool's hook is what a variant is for, and an inner line would refuse it; a hover mark is made again at the pointer's next move, so discarding it loses nothing a person sees | leave P5c out: a tool's code view lists about 600 members; a member named like a widget's overrides the widget's on every mark, with no word, and once marks stand in the tree (P6) it can break their paint or layout; a program removing a class while the pointer rests on a drawing using it meets "has 1 instance" |

---

## 6. The units

Three runs. Run A transforms what exists and changes almost no picture. Run B is the new behaviour. Run C is the
holders, undo and the close. A unit's "pictures" line says every reference it is allowed to move.

### Run A — the same Draw, without a glass and with widget tools

**Run A's stroke, exactly.** Run A changes WHO hosts a stroke (the glass, then the hand) and what a tool IS (a
widget class). It does not change where a stroke is laid: through all of Run A the mark lays straight into the
drawing's painting, inside a step the press opens, exactly as a tool does today, and it stands in no tree. That
is what keeps every picture of Run A still (measured: Appendix B.6). §4.2's bodies arrive in P6, the first unit
of Run B, which replaces these and nothing else:

- `_layingContext: (damage) -> @_surface.getContextForPainting damage` (the drawing is the only surface);
- `beginOn`: `@_surface = surface`; `surface.aStrokeOpens()` (the pending stamp committed as a step of its own,
  then `beginStep()`: today's order); seed = `surface.nextStrokeSeed()`; `strokeOpensAt gridPoint, seed`. The
  mark is NOT added to the tree;
- `finishAt`: feedback goes; `strokeEnded? gridPoint` in a `try`; in its `finally` `surface.endStep()` and
  `@fullDestroy()`;
- `abandon`: `surface.cancelStep()`, `@fullDestroy()`;
- the reading and laying verbs keep today's bodies with `@surface.underlyingCanvasWdgt` spelled `@_surface`:
  `fillAt` → `fillFrom`, `pixelAt` → `paintingColorAt`, `stamp` → `stampPictureOf widget, at, noShadow: true`,
  `paintContext` → `getContextForPainting()`, `paper` → `paperColor()`, `drawingExtent` → `drawingExtent()`.

**P0. Baseline.** §0.5 steps 1 and 2: the presuite's verdict kept, the prototype seen running, the strokes oracle
recorded on all four configurations and compared once against itself (`compare`: OK, 0 moved) and once planted
(`compare --plant sw@1`: FAILED, as it must). No edit.

**P1. The holder climb's core home.** Move the two statics as §4.9 says; update the 6 src callers, the 4 + 3 test
directories, `toolbars.md` §4, the comments that cite the old names (`User.coffee`, `FrameWdgt.coffee`,
`PaintTool.coffee`, `DrawingSizeButtonWdgt.coffee`). Pictures: none (two members on `FrameWdgt`/`User` may move
inspector pictures: `fg recapture-inspector`, look). Gate: presuite. Its `script` leg runs the scripting-API
gate.

**Landed 2026-12-19.** `User.holderOfDrawingPieceFor` (static, scripting API, the body as before with
`holder.wearsDrawingPiece piece`) and `FrameWdgt#wearsDrawingPiece(piece)` (under `#: docking`, beside
`dockedPayloads`); both `ToolbarWdgt` statics deleted with no delegate, `noteUndockedFrom` asks the window. Ported:
the glass (3 calls), `PaintTool._holderOf`, `DrawingSizeButtonWdgt.hasSomethingToActOn`, 13 test files in 8
directories (the scripting-API key is `User.@holderOfDrawingPieceFor`), the comments, `toolbars.md` §4,
`paint.md`. Ruled: three comments citing a member that does not exist (`CanvasGlassTopWdgt._holderOf`) name the
climb's home. Fact corrected: the prototype calls the climb on `ToolbarWdgt`, so it stops working here, not at
P2. Evidence: the predicted failing set was empty and the presuite met it (`PRESUITE EXIT=0 OK … total=235s`);
the scripting-API hold (`--unnoticed --keys=User.@holderOfDrawingPieceFor`) noticed by
`SystemTest_scriptStrokeByACall`; the strokes oracle OK, 120 cases, 0 moved; no picture moved (no inspector
recapture was needed). Ratchet: `METHOD_CEILINGS.FrameWdgt` 193 → 194 (`wearsDrawingPiece`, the window's own
question, so the climb lives in core and names no toolbar class).

**P2. A tool is a mark class.** `PaintTool.coffee` → `MarkWdgt.coffee` (`extends CanvasWdgt`), the twelve files
renamed, the funnel `_layingContext` and `_surface` in place of `@surface.underlyingCanvasWdgt…`, with Run A's
bodies (above). In this unit the GLASS STILL HOSTS: its `_openStrokeAt` makes the mark
(`new toolClass`), sets its surface to the drawing, and `_closeStrokeAt` / `pressCancelled` / every hover
`fullDestroy` what they made (the registry: §1; the hover instance is kept and reused, not made per move). The
mark is never added to the tree. Feedback verbs still call the glass. Sweep the names: 18 src files, 63 + 16 test
directories (tool names are strings in macro sources: `.js` files; made-here names `Spray2Tool` →
`Spray2MarkWdgt`), the two rigs, `PaintToolbarWdgt._toolFaces`, `User.armedDrawingTool`,
`ImageWdgt._buildDockedToolbarsNoSettle`, `Deserializer`'s comment, `MenusHelper`'s "Paint verbs" door.
Pictures: only those that DRAW a class name (the code windows of "Make my own", "Edit code", "Paint verbs"; the
inspector on a tool) — look at each: the only difference is the name. Every painting stays byte-identical.
The strokes oracle: 0 moved. Risks: a widget constructor per stroke (measure one stroke's cost before and after;
expected: noise); the `instances` registry (each class keeps its own set: assert in a probe that no mark class has
a live instance after a stroke, after a hover once the pointer has left the drawing, and after a cancelled
press); `SystemTest_macroDuplicateAndRemoveAVariant` (a leaked instance blocks the Remove). Gate: presuite; then
`fg vmtruth` alone (a destroyed-but-held mark is exactly what it sees).

**Landed 2026-12-19.** `PaintTool` → `MarkWdgt` (`extends CanvasWdgt`; `_surface` is the drawing; no constructor,
so no `initialization` category), the twelve stock classes → `<Name>MarkWdgt` by `git mv`, each changing only its
class line. The protocol as built: `beginOn(surface, planePoint)` (`beginStep`, the seed, then `_strokeOpensAt`),
`goTo` (`_strokeReaches`; both PRIVATE now, the mark alone calling them), `finishAt` (`clearPreview`, `strokeEnded?`,
then in a `finally` `endStep` and `fullDestroy`), `abandon` (`cancelStep`, `fullDestroy`), `hoverAt` (`_surface`, a
fresh `_random`, `hovered?`). One deviation from Run A's body: `beginOn` asks `surface.beginStep()`, not
`aStrokeOpens()`, since the glass still commits its pending stamp before it opens a stroke, for a press and a call
alike (P4 moves the stamp). The glass keeps `_strokeMark` and `_hoverMark` (declared, transients of a copy and a
save, destroyed with the glass by its `_destroyNoSettle`); the hover mark is made at the first hover whose class
has `hovered` (the pencil, the eraser, the toothpaste and their subclasses), remade only when another class comes
into reach, and goes at `hoverExited`, at a press, and where the hand forgets the glass after a thrown error with
no exit (`notePointerStateChanged`: Review A's A1, seen failing in the probe before the fix). `strokeThrough` hands
each drawing pixel on as the point at its centre (`StretchableCanvasWdgt.planePointAtCentreOf`, which maps back at
every scale). Swept: 26 src files (13 moved, 13 edited), 101 test files in 64 directories, 4 rigs
(`staleness-census.js` and the serialization expectations' comments besides the two named), `check-stinks.js`'s
exemption path, `kept-public-allowlist.txt`'s comments, `paint.md`, `toolbars.md`, `MACRO-PATTERNS.md`,
`BACKLOG.md`, the lint index, the serialization reference; two tests' tool code reads `@_surface`, now the drawing.
Count corrected: 64 test directories name a tool class (33 of them `PaintTool`), not "63 + 16". Wording ruled with
the owner: a tool is a WIDGET CLASS, a subclass of `MarkWdgt`; a mark is one stroke's instance of it (docs and src
comments say "tool class", never "mark class"). Pictures: `SystemTest_macroFindInCodeInUserModeAndWithNoReceiver`
images 2 and 3, both pointers, both ratios, which show MORE than the name: a widget class's Instances view, its
superclass button and wider column, no `initialization` category, and under Inherited the widget chain's members;
looked at, recaptured. A port the plan did not foresee: `SystemTest_macroToolCodeSaveRefusesCodeThatDoesNotCompile`
removed its made class while the pointer rested on the drawing, which §4.3's rule refuses (the hover mark is an
instance): its clean-up destroys the window first, and `MACRO-PATTERNS.md` states the rule. Evidence: the presuite
OK with an empty failing set once the port was made (`PRESUITE EXIT=0 OK … total=326s`), and again after the
reviews' fixes (`total=234s`); the strokes oracle OK, 120 cases, 0 moved; `fg vmtruth` alone OK (0 suspects); the
registry probe OK at every moment the plan names and more (a window closed mid-stroke, a window destroyed by a call
mid-stroke and under a resting pointer, `strokeThrough`, the error recovery, a world reset under a resting
pointer), each of its three plants (a stroke's, a cancel's and a destroyed glass's mark kept) failing it FIRST on
its own case. Fact found: a close with a save files the window to the bin, so the glass's own destroy releases a
mark only where a window is destroyed outright. A stroke's cost is unchanged (200 strokes of 60 points, median
4.0 ms before and after). Owner questions raised, not decided: the review page's three (Make my own's inspector
lists about 600 inherited members; a person's member named like a widget member overrides the widget's; "has 1
instance" names a mark nobody sees); answered on 2026-12-20 by D19, unit P5c.

**P3. Feedback off the glass.** §4.5 in core; the mark's three feedback verbs declare; the glass's `showPreview`,
`clearPreview`, `_previewContext`, `_previewShown` are deleted and its callers clear the declaration. The
drawing's `_reLayout` leaves an ephemeral child alone. Pictures: no painting and no feedback (measured identical on
SWCanvas at ratio 1 and 2: Appendix B.5); the one picture change is the code browser's list of core's classes, one
row longer with the new core class (`SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod` image_1, the list
scrolled to Point; `SystemTest_macroFindInCodeFromASelectedName` images 2 and 3, its scroll thumb), looked at,
recaptured on both pointers;
the strokes oracle: 0 moved on the two SWCanvas configurations (the native ones: §8). Tests that read `_previewShown` (9 directories read one of `_strokeTool`, `_previewShown`, `_toolClassInReach`) read
`world.toolFeedbackDeclared?` instead. Gate: presuite (its `serialization` leg runs both serialization rigs: a
save and a copy made while feedback shows must leave it out; add that case to
`serialization-roundtrip-headless.js` under an `EXPECTATIONS` name, `drawing.toolFeedbackLeftOutOfSaveAndCopy`).

**Landed 2026-12-20.** As §4.5 says, with these as built: a mark's three feedback verbs declare `{surface, box,
paint}` in `WorldWdgt.toolFeedbackDeclared` (`clearPreview` clears it; the glass's six clearing sites write the field;
`previewPolygon` copies its points), and `WorldWdgt.reconcileToolFeedback`, right after the drag affordances, shows it
in one `ToolFeedbackWdgt` (core: an ephemeral overlay, layout-inert, the drawing's front child over the declared box),
made at the first cycle a declaration stands and destroyed at the first that finds none, or with its surface. The
glass's `showPreview`, `clearPreview`, `_previewContext` and `_previewShown` are deleted. Ruled on their merits: the
drawing's `_reLayout` needed no edit (`isLayoutInert`, which the handles and carets already have, keeps the widget out
of its arrange); `dropToolFeedback` waits for P5, where its one caller, the hand's press, comes (here it would be a
dead method); the placement goes through the drawing's own `planePointOf`, so there is one mapping from drawing pixels
to the plane; no `colloquialName` (no other ephemeral overlay declares one and nothing reads it, and the inspector
test counting the classes that declare one failed on it: §4.5's list is short of that line). The serialization case is
named `stretchable.toolFeedbackLeftOutOfSaveAndCopy`, the rig's prefix for a drawing's cases; the teardown fixture
shows a feedback (a pencil's hover, the reconcile driven once) and throws when it shows none. The tests that read the
glass's raster read the widget's after a cycle, and the declaration inside an event, where the world has shown
nothing yet. Two predictions missed and were corrected: this unit's Pictures line first named
`CodeBrowserMakesAndRemovesAClass`, whose shot shows `RectangleWdgt`'s subclasses, not core's list; and
`InspectorFindsByName`'s count of the classes declaring `colloquialName` (above). The plane-discipline gate, missing
from the worker's brief, counted a hand-rolled mapping (now `planePointOf`). Review A's A1 was the one real fault: a
preview's paint ran at the reconcile outside every catch, so a person's tool passing a shape kind no shape has ended
the world's animation loop (a probe saw the cycle count stop, on the build before the fix); the reconcile now reports
such a throw as a paint error (`notePaintError`) and drops the feedback, and a box that is no number shows nothing, as
the painting verb lays nothing (the same probe then saw the cycle go on, PAINT_ERROR printed, the feedback cleared;
a third case, a box with a NaN corner, shows nothing and prints nothing, and fails with `NON_FINITE_GEOMETRY`
with the finiteness check planted out). Also noted: the outline paints over a pending text (the widget is the front child, as §4.5 places it); a
person's `hovered` hook that throws froze the world before this plan and still does — the hover re-sync's, filed (§11).
Review B's fixes: two comments on the widget's lifetime, two tests' wording, the fixture's throw, and the cold-text
test's guard line given its counted premise (a hover reaching the drawing's paint surface while the hand carries the
text; under a plant of the hover without its guard the guard line fails and its premise holds, the first time
that line is seen failing). Ratchets: `METHOD_CEILINGS.WorldWdgt` 158 → 159 (the reconcile station), `CROSS_PLANE_MIX_BASELINE` 35 → 36
(the widget framed within its own parent). Evidence: the presuite OK on the tree committed (`PRESUITE EXIT=0 OK … total=266s`); the strokes oracle 0 moved on SWCanvas,
on native exactly the predicted 6 a configuration (the scaled pencil and toothpaste at rest, the scaled ellipse
mid-stroke; every painting identical), looked at (an outline's anti-aliased ring; one level), recorded again, then OK,
120 cases, 0 moved; `CodeBrowserWalksPackageClassCategoryMethod` image_1 and `FindInCodeFromASelectedName` images 2
and 3 recaptured, mouse and finger, ratios 1 and 2, after looking (only the list's rows and thumb moved), each run
RECAPTURE COMPLETE; teardowns planted to keep the widget and to keep the declaration fail the serialization rig
(`noDanglingSlots` naming `toolFeedbackWdgt`; `loadLeavesNoOrphanedWidgets` naming
`world.toolFeedbackDeclared.surface`, the drawing kept), so both teardown lines are held.

**P4. The drawing holds its pending text.** §4.6's bullets on the pending stamp, `aStrokeOpens` (Run A's: it
also opens the stroke's step), the grab and the pointer, and `_reLayout`. The glass stays for this one unit, as the stroke's host only: its handlers call the
drawing's, and a press on the pending text must still reach the text (the glass stands in front of it no longer:
the text is the drawing's child, added in front of the glass). In this unit `_reLayout` still lays the glass over
the drawing; only the pending stamp and its caret leave that loop, moved by the drawing's own move instead.
Pictures: none; the strokes oracle: 0 moved.
Guards: the pending-stamp tests of `paint.md` §11, `stretchable.pendingStampNamedAfterSaveAndCopy` in the
serialization rig (re-point it at the drawing).

**Landed 2026-12-20.** As §4.6 says for the pending stamp, with these as built: the drawing holds `pendingStamp` (its
child, added in front of the glass) and its verbs, `openPendingText`, `_holdPendingStampNoSettle`,
`_layPendingStamp(NoSettle)` and `cancel`, moved whole off the glass; `MarkWdgt.beginOn` asks the drawing's
`aStrokeOpens`, which commits a pending stamp, then opens the stroke's step. Ruled on their merits: the text is kept
from being lifted off the drawing by the drawing's `takesNoDragThrough` (the parent-side question the grab already
asks, which a window and a stack answer), not by its lock: an edit flip unlocks the drawing's direct children
(`_enableDragsDropsAndEditingNoSettle`), so a text kept by `lockToPanels` alone was carried off after a Draw window
went from edit to view mode and back (`lockToPanels` stays, for its menu row). A press on the text stays the text's,
and the drawing keeps it from a pane around it while a tool is in reach: its `pressBegan` answers false over the stamp
while it owns drags (`ownsDragsStartingOnMe` reads the glass's), so a drag from the text pans no pane under either
pointer, and a finger's press there is armed at once, so its drag across the text holding the caret selects, as both
did with the glass in front; measured under a plant, the arming decides that selection alone (a finger's hold opens
the text's menu armed or not, and an unarmed travel the pane never took scrolls nothing). This keeps today's
behaviour; whether a drag from a pending text should pan the pane is offered to the owner on the review page, not
parked. The glass yields the pointer over the stamp's box (`yieldsPointerAt`), for this unit only, and the two stamp
guards in its handlers are deleted. `pendingStampAPressWouldCommit` and `_toolClassInReach` stay on the glass, reading
the drawing (§4.6 moves the first to the drawing, §4.3 the second to the hand; P5 deletes the glass and moves them
then). For P5: the drawing's surface rule must read `not @sitsInViewModeContent() and @isInEditMode()`, and §4.3's
ordinary press needs the drawing's `pressBegan` and `ownsDragsStartingOnMe` as written here, the latter's body
becoming the tool's reach itself (here it reads the glass's). The drawing's `_reLayout` MOVES first, to its granted
top left, and the move carries every child with it, the float-follow every move does (`_applyMoveTo`): the glass,
the pending stamp, the caret standing on the drawing, an island; then it takes its granted extent and the glass its
box. Not §4.6's "note my position before I apply my granted bounds": a first version did that and carried each child
by the distance by hand, behind a `# relayout-bounds-first-exempt:`; Review A found the house's own move does the
carry, so the method holds no marker and no second carry (one `# public-call-sanctioned:` stays, on
`_layPendingStampNoSettle`). The
nine pending-stamp tests and the serialization rig's `stretchable.pendingStampNamedAfterSaveAndCopy` read the
drawing's field; `APendingTextCannotBeCarriedOff` gains the edit flip ((c), (d)), `TextToolTypesOnADrawingAndAPressCommitsIt`
a press past a short line's end ((j)), and `SystemTest_macroAPendingTextStaysOnItsDrawing` is new, both pointers, no
pictures, (e) among its checks (a move granted while the text holds the caret). Evidence, on the tree committed: the
presuite OK (`total=227s`, 619 tests, 0 failed); the finger suite at ratio 1, 602 tests, 0 failed; the strokes oracle
OK, 120 cases, 0 moved; each new check seen failing under its plant, its premise holding — the edit flip's lift
(`takesNoDragThrough` deleted) fails `APendingTextCannotBeCarriedOff` (c) and (d) on both pointers; the drawing's move
removed from its `_reLayout` fails the new test's (b) on both pointers (the text at -70,100, (a) holding as predicted:
a window's move moves the whole window, the drawing's layout reading no distance) and `ASavedDrawingKeepsItsPendingText`
(b2); the same removed only while a caret stands on the drawing fails (e) on both pointers (the text at -20,100), (b)
passing; the drawing's `pressBegan` removed, or `ownsDragsStartingOnMe` answering false, fails (c) on both pointers
(the pane at 150,0); the arming alone removed fails (d) under a finger (nothing selected) and not under a mouse; the
glass's `yieldsPointerAt` removed fails `TextToolTypes…` (j) on both pointers. The plant of the arming was first aimed
at (c) and measured blind there, so (d) was added for it. The move withheld from the caret alone leaves (e) passing:
the caret re-places itself at its slot whenever its own layout runs (`CaretWdgt._reLayout`), so its ride on the
drawing's move is not what keeps it in place. The new test's follower proof is clean on both pointers, and the ten
touched tests pass by script under a finger.

**P5. The hand lays the stroke; the glass is deleted.** §4.3 whole, §4.6's remaining bullets but the three of
P6 (`keepsMarksAsPaint` and `takeAsPaint`, the undo's refusal, the open mark riding a move), §4.11. Delete
`CanvasGlassTopWdgt.coffee`. Sweep the tests with a script kept under `Fizzygum-tests/.scratch/` whose whole diff
you read first; the patterns, counted at the cited commit:

| pattern | → | directories / hits |
|---|---|---|
| `instanceof CanvasGlassTopWdgt` | `instanceof StretchableCanvasWdgt` | 13 / 15 |
| `"CanvasGlassTopWdgt",` in a test's metadata tags | removed (add `"StretchableCanvasWdgt"` where absent) | 42 / 42 |
| `.underlyingCanvasWdgt` | removed (the variable now names the drawing) | 61 / 69 |
| `.paintSurface()` | removed | 8 / 13 |
| `children[0]` where it meant the glass | rewritten by hand, per test | read all 21 / 33 |
| `_strokeTool`, `_toolClassInReach` | `world.hand._strokeMark`, the hand's `_strokeHostOf` (or a public query you add for tests' sake only if a test needs it) | 9 / 22 |

After the script, rename the tests' local variables called `glass` by hand where the name would now mislead.
Rigs: `menu-click-sweep-headless.js` (the line that finds the glass), `serialization-roundtrip-headless.js` and
its expectations. Pictures allowed to move, each looked at:

- a context menu opened over a drawing (its rows no longer list a "paint surface"; the press lands on the
  drawing itself);
- a hierarchy or inspector view of a Draw window (one widget fewer);
- nothing else. In particular no painting, no pen outline, no preview.

If any test strokes out of its drawing and back, its painting changes by D12: look, then recapture. The strokes
oracle: 0 moved, the leaving pencil stroke changed; look at it, then `record` again on all four configurations
(§8): Run B is compared with Run A's record.
Gate: presuite, then at this unit `fg finger` alone (the finger's drag-draws-at-once now rides the hand) and
`fg suite --drive=script` on both pointers (the script stroke was rewritten).

**Landed 2026-12-20.** As §4.3 and §4.6 say, with these as built. The climb is PUBLIC,
`ActivePointerWdgt.strokeHostOf` (the plan's `_strokeHostOf`): the hand asks it at a press and at every dispatch,
a press waiting for cold letters asks it (`pressWouldBakeColdText`), and the macro toolkit asks it where a script
lays a stroke (`_surfaceAStrokeLaysOn`), so what a press lays, what it waits for and where a program lays it cannot
disagree. The tool class comes from one core home, `User.toolClassHeldFor`, asked by the climb and by the drawing's
own reach (`StretchableCanvasWdgt._toolClassInReach`); a class answers there only when its prototype opens a stroke
AND its superclass's does too, so the base `MarkWdgt`, which paints nothing, is no tool (a held "MarkWdgt" made a
hookless stroke: Review A, A2). The hand's fields are `_strokeMark` (P2 had already named the plan's `_strokeTool`
so) and `_hoverMark`; the hosted press is `_beginHostedStroke`, which clears the field before abandoning a stroke
never released, its release `_finishHostedStroke` (focus and menu sweep only where the drawing still stands in the
world: a person's `strokeEnded` may take it away, Review A, A4), the ordinary press `_bookThePressOn`
(`processPointerDown` split at the hosted branch), the hover `_showTheToolInReach` + `_hoverMarkOf`, run once per
dispatch from the widget the dispatch's caller hit-tested (it hit-tested the whole tree a second time every cycle
until Review A's A1), and the one release of both marks `_letMarksGo` (a forget, a cancel, a widget leaving through
`noteWidgetDestroyed`/`noteWidgetClosed`; `processPointerCancel` relies on it, no abandon of its own).
`world.dropToolFeedback` was never built: the hand clears the declaration itself. `takesMarks` is the drawing's alone
in this unit, `@isInEditMode() and not @sitsInViewModeContent()` (the glass asked view mode of ITSELF, so the
drawing's own mode counted). The drawing took the glass's calls (`strokeThrough`, `holdTool`, `holdPenSizeStep`,
scripting API), a call's `_strokeMark` (refused while the hand lays one there: `isLayingAStrokeOn`, which P6's
reviews replaced by the drawing asking its own children, §4.6) and
`ownsDragsStartingOnMe`; deleted: the glass, the drawing's constructor and `_buildAndConnectChildren` pair, the
glass's rebuild, `paintSurface`, `MarkWdgt.strokeRunBreaks`, and `pendingStampAPressWouldCommit`, whose one reader
now asks the climb, which closes a gap the glass had: a press over a widget standing on the drawing (a turned text's
island) committed the pending stamp without waiting for its cold letters. `keepsItsBorder` went private, its one
outside caller the glass. The script stroke (`MacroToolkit._strokeByScript`) does what the hosted press and release
do: the raise, `strokeThrough`, the release's effects, the focus, the menus, no click. Two BACKLOG items closed into
this plan's ledger below (a program's strokes on its drawing; a finger's hold on a drawing with a tool in reach lays
its dot and opens no menu, on the review page for the owner's second look); 106, 271 and 272 reworded (the freeze's
one seat, a throwing `strokeEnded`, a tool that cannot be made). Predictions missed: RESEARCH missed six tests that
SPY on the glass's handlers (each re-seated on the mark's public verbs), and `InspectorFindsByName` counts the classes
declaring `colloquialName`, the glass one of them (82 → 81). Plants (`p5/plants/`, each on the tests its header names,
both pointers): 1 (no hosted branch), 2 (the pending text not being made), 3 (no focus at the release), 4
(`_letMarksGo` a no-op: the new `SystemTest_macroADrawingLeavingMidStrokeTakesTheStrokeWithIt`, written because no
test reached it, fails all three claims under a mouse and (a), (b) under a finger, beside both cancel tests), 5 (no
hover: mouse; a finger rests nowhere), 7 (no dragging guard) and 8 (the run broken at the edge, D12) each fail by
their own lines; 6 (no arming at a hosted press) fails nothing, as read beforehand: while the hand lays a stroke no
reader of the arming answers anything a person sees, and the line stays as the truth of the hand's state. Review A:
nothing chosen for a number, no second mechanism; A1–A4 fixed as above; B1–B3 reworded the BACKLOG; B5 (a view-mode
drawing on an edit-mode slide) and the numbering of a gesture's two marks against a script's one go to P7's and P6's
PREP. Review B found two lines that could not fail, both fixed with a plant seen failing: ColdText's spy dropped the
dispatch's second argument (A1's), so the dragging guard's one line passed whatever (plant 7); FastPencil's (e) read
only values the old break laid too, so no test saw D12 (now the rows both legs cross, 34|34, derived from the integer
line: plant 8); the new test's feedback claim moved to scene (b), held with the line, whose stroke declares a preview
(the pencil's declares none); and the untrue sentences it quoted, in docs and tests. Ratchets:
`METHOD_CEILINGS.ActivePointerWdgt` 87 → 96 (the §4.3 home's helpers and the drawing's question),
`_dispatchEventsFollowingMouseMove` 30 → 31 (the withholding's operand), `processPointerDown` 21 → 17 (lowered: the
split), layering's sanctioned settling calls 37 → 36 (the glass's `activated` gone), scripting-API statements'
unstated 42 → 41 (the glass gone). Evidence: the presuite OK on every leg (static, dpr1, script, apps, parts, menusweep, pinsweep, graph, paint, refs,
census, serialization, fracplane; 4m15s); finger suite dpr 1 OK; `fg finger` OK; script suite under a
finger OK (under a mouse, the presuite's `script` leg); the strokes oracle 0 moved, the leaving pencil changed on all
four configurations as D12 says (looked at: the line runs to the drawing's edge and back from it, where it broke at
the last point inside), then recorded, then 0 moved; the new test's follower proof, both pointers, rc 0 and no
`WORLD_INVENTORY_` line. No reference picture moved in any of those runs (dpr 1 and 2, both pointers, both drives),
so nothing was recaptured.

**Run A closes on `fg gauntlet`.** After it: `grep -rn "CanvasGlassTopWdgt\|PaintTool\b\|underlyingCanvasWdgt"`
over `Fizzygum/src`, `Fizzygum/docs/architecture`, `Fizzygum-tests/tests`, `Fizzygum-tests/scripts`,
`Fizzygum-tests/Automator-and-test-harness-src` answers nothing but archived history.

### Run B — marks everywhere

**P5b. A drawing redraws what it shows only when its painting changed.** §4.6's bullet "what I show is kept
until my painting changes" (D18), on `StretchableCanvasWdgt` alone. It comes first in this run because P6's
strokes repaint over the drawing without changing its painting: with the rule that costs the stroke, without
it the drawing. What must NOT move: any picture. A drawing shows what it showed; only how often it redraws
it changes.

How it is proven. All three proofs ran at the plan's commit with no source change (Appendix B.9), and the
unit runs them again around its edit:

1. The rule beside the build. `prototype/shown-truth-prelude.js` is an observer on the audit rail: at every
   paint of a painted drawing that the rule answers from the kept buffer, it keeps those pixels, has the
   drawing redraw, and compares; a difference is a writer of the painting that did not say so, printed as
   `SHOWNTRUTH STALE <test>`. On a build without the rule it marks at the build's writers itself (its
   `WRITERS` list is the build's own method names). BEFORE the edit: the whole suite, no `STALE` line (at the
   plan's commit: none in 2250 paints judged, over 58 tests).
2. The rule in force, as a plant. `prototype/p5b-rule-plant-prelude.js` is this unit's edit put into the page
   (the two members, every writer marking, the early return, the two transient lists). The whole suite under
   it is the suite with the rule in force: at the plan's commit 618 tests, 0 failed, no picture moved (an
   inspector picture included), with 2388 paints of a drawing answered from the kept buffer. BEFORE the edit:
   run it once, and expect the same.
3. The rule in the product. AFTER the edit the observer needs no change: it finds `_paintingChanged` on the
   drawing, wraps no writer, and judges the product's own flag (its `installed` line says "judging the rule
   the page has"). The whole suite, no `STALE` line (at the plan's commit, over the plant of 2: none in 2238
   paints judged).

The observer's bite, in both forms: with the undo's swap left out of the writers it reports 8 stale paints in
three undo tests (`shown-truth-bite-prelude.js` beside the build; `p5b-rule-bite-plant-prelude.js` under the
observer). The README has every line.

The edit: §4.6's two members; `@_paintingChanged()` in place of `@_changed()` at each writer (grep
`@_changed()` in the file: every one of them is a painting writer, and if one is not, it stays `@_changed()`
and says why); `@_shownIsStale = true` in `_createNewFrontFacingBuffer`; the guard in
`_createRefreshOrGetBackBuffer`; the two transient lists; the comments. Two things seen in that method
while measuring, to say in the unit's summary and leave as they are unless the owner says otherwise: the
painting is drawn OVER what the shown buffer held, with no clear first (nothing to see while a painting is
opaque, as every paper the theme gives makes it); and the never-painted path ends by scaling the context
again at every paint, with no reset before it (at ratio 2 the transform doubles a paint; nothing reads it).
Docs in the same unit:
`docs/architecture/paint.md`, where it describes a drawing's two buffers, says that the shown one is drawn from
the painting when the painting changed, and names `_paintingChanged` as the one place a writer says so.

Pictures: none (measured: proof 2, whose plant adds the two members too; should an inspector picture that
lists a drawing's members move all the same: `fg recapture-inspector`, look). One new test, because the
suite's undo tests read the PAINTING (its `behindTheScenesBackBuffer`, read by 51 tests) and few take a
picture right after an undo, so a stale shown buffer passes them (measured: under the plant that leaves the
undo out, the three undo tests of the bite still pass while the drawing shows its old picture):
`SystemTest_macroADrawingShowsEachChangeOfItsPainting`. A stroke, an undo, a redo, a clear, a new canvas
size: after each, with nothing moved over the drawing in between, the colour the drawing SHOWS at a point
the change touched (`BackBuffer.pixelColorOf drawing, point`) equals the colour its painting holds there
(`paintingColorAt`), and differs from what it was before the change; one picture at the end. Looked at on
both pointers, run by script, with a follower. Prove it bites once, by hand: with `_swapPixelsWith` calling
`@_changed()` alone it must fail at the undo.

Gate: presuite. Cost, with `prototype/proto-cost-drawing.js`'s scaled scene against the product (or by hand:
a drawing painted once, its window made larger, an ellipse dragged over it on the SWCanvas page at ratio 2):
a move must cost by what moves, not by the drawing (the prototype's: 167 ms as built, 47 with the rule; and
through the design 6.5).

**Landed 2026-12-20.** As §4.6 says, on `StretchableCanvasWdgt` alone. The field `_shownIsStale` (true at the
class, in both transient lists: the serialization one FORCED by the build's `check-back-buffer-memos.js`, the copy
one so a clone does not inherit `false` with a buffer one change behind); the private `_paintingChanged`; all four
`@_changed()` of the file (the funnel `getContextForPainting`, `cancelStep`, `_swapPixelsWith`,
`_takeDrawingSizeNoSettle`: each a writer of the painting) now `@_paintingChanged()`; `_createNewFrontFacingBuffer`
marks its new buffer stale; `_createRefreshOrGetBackBuffer` answers a painted drawing's kept buffer while what it
shows is not stale, and marks it fresh after drawing the painting in. No public verb: every outside writer already
reaches the drawing through the funnel or one of its public methods. Measured at P5's commit (Run A closed), the
three proofs: 1, the observer beside the build, 620 tests, no `STALE` over 2481 judged paints in 109 tests; 2, the
rule as a plant, 620 tests, 0 failed, no picture moved, 2649 paints answered from the kept buffer; 3, AFTER the
edit, the observer judging the product's own flag, 621 tests, no `STALE` over 2519 judged paints in 105 tests, and
with the undo's swap planted without its word (`p5b/plants/swap-without-mark.js`) 10 `STALE` lines in the four undo
tests, which all PASS under it: the gap the new test closes. The new test,
`SystemTest_macroADrawingShowsEachChangeOfItsPainting`, claims after each of five changes (a second stroke, Undo,
Redo, a clear by call, a new size that keeps the drawing's box) that the drawing shows what its painting holds, that
it changed, and that it shows it through the SAME buffer as before (a new buffer is drawn whatever any writer says,
so a claim cannot pass behind one); the size claim gives the page, by call, twice the drawing's extent at its ratio,
then regrids the drawing to it through "Canvas size…", so the box stays and only `_takeDrawingSizeNoSettle`'s own
word can make what it shows follow (the plan's 1:1 window would have proven the new front buffer's mark instead).
Bites: `swap-without-mark.js` fails its Undo and Redo claims, `size-without-mark.js` its size claim and its picture
(the old picture's blue where the new size's paper shows, three pixels at the pane's right and bottom edges), on
both pointers; mouse and finger, dpr 1 and 2, by script, a follower clean. `cancelStep`'s word has no standing test
of its own (the observer of proof 3 judged it), and P6 deletes `cancelStep`. The two reviews found what the suite
cannot see, both fixed in the drawing. A painted drawing opened from a file: its painting's saved pixels land at
the `$Canvas` record's decode, after the restore hands the drawing over, and no writer hears it; a paint between
the attach and the decode would keep the empty buffer, and the load's later repaint answer from it (the suite's
virtual clock holds page time during a decode, so no test paints there). So `_afterDeserialization` sets
`_paintingMayStillArrive` (both transient lists), `_paintingChanged` clears it, and while it is set nothing is
kept: a restored drawing nobody has painted on costs as built. The serialization rig's new
`stretchable.showsItsPaintingOnceDecoded` asks what the drawing shows in the attach's own turn and again after the
decode; `p5b/plants/decode-unheard.js` (the flag never set) fails it on both backends, the painting holding black
where the drawing shows nothing. And a buffer of another size (a resize that skips `_reLayoutSelf`, the dev-mode
droplet's `_commitBounds`): the builder now makes a new buffer where it has none or the one it has is not its
extent at its ratio, `CanvasWdgt`'s own check. The cost, `p5b/cost-scaled.js` (the prototype's driver installs
`proto-page.js`, which reads the glass P5 deleted), an ellipse held where the drawing finds its tool (a Drawings
Maker holds its own), a move's cycle median, the rule held off by a plant (`p5b/plants/rule-off.js`) against the
product: over an 800 × 500 drawing shown at 1096 × 685, 150.7 ms to 6.8 at ratio 2, 40.6 to 6.0 at ratio 1; in a
1:1 Draw window 6.8 to 5.7 and 5.2 to 4.1. The prototype's "167 as built, 47 with the rule, 6.5 through the
design" was measured with the glass's preview; P5 had already moved the outline into a widget of its own, so the
rule alone reaches the design's number. Strokes oracle: 120 cases, 0 moved. Presuite: every leg. Pictures: none
moved; the new test's own. Left as they are, said for the owner on the review page: the painting is drawn over what
the shown buffer held with no clear (only a translucent paper shows it); the never-painted path scales its context
again at every paint (nothing reads it); and two questions parked, answered by the owner on 2026-12-20. An edit
of the drawing's OWN display code showed on a painted drawing only at its next painting change, since the kept
buffer is answered: the owner's answer, the kept picture is a cache filled by running code, dropped at a code
change as `WorldWdgt.noteCodeChanged` drops every such cache, through the step every widget runs then
(`_codeChangedNoSettle`), a follow-up commit of this unit. Whether a load should tell a restored widget its decoded
pixels arrived (a receiver-side verb the load's tails call), which would let a restored drawing keep its buffer from
its first paint: left as it is, filed (§11, "A loaded drawing keeps no picture until its first change").

**P5c. A tool's vocabulary ends at `MarkWdgt`.** D19, before P6: a member a tool names like a widget's matters
once marks stand in the tree.
- **The line:** `MarkWdgt`'s class-side `@inheritedMembersEndAt: -> MarkWdgt`, with its comment.
- **Its one reader,** a static helper of the member list: the prototypes a list shows for a holder, its class's
  up to the OUTERMOST line any class on its chain declares, the whole chain where none does. It is used by
  `MemberListWdgt._filteredMemberNames`, and by `MemberListWdgt.namesAFreshListShows` (so a find and a package's row
  read the same list). (`ObjectListWdgt._categoriesOfMySubject` was named here too, but it lists a class's OWN
  categories and walks no chain, so the line has nothing to cut there: a tool's categories reach the line through a
  category's member list, which `_filteredMemberNames` answers. P5c's research, F1.)
- **The refusal,** wherever a member is saved, added or renamed: `ClassMemberRef`, `MemberRef`, the member list's
  prompts, the code browser's editor among them; the unit's research names every site. On a class whose chain
  declares a line, a name a prototype above the line holds is refused before anything changes, its words naming
  the member and why.
- **The removal:** `PackageRef.removeClass` (its refusal is the one that says "has 1 instance") first has the
  pointers discard their hover marks of the class (P5 gave the hand the hover mark); a mark of the class still
  standing still refuses.

New tests:
- a tool's member list with Inherited on shows a paint verb and no widget member;
- Save refuses `step` on a made tool, in its words, with the class left unchanged;
- a made variant redefines its parent tool's hook, and the next stroke uses it;
- a class removed while the pointer rests on a drawing that uses it is removed with no refusal, and is refused
  during a stroke.

Each runs by script too, with a follower. Prove each bites once, by hand: a reader taking the INNERMOST line fails
the variant test, and a removal that skips the discard fails the removal test.

Pictures: the shots showing a tool class's member list with Inherited on, which get shorter. The unit's research
names each one here before the unit runs; anything else is a finding. Named by the research: one shot,
`SystemTest_macroFindInCodeInUserModeAndWithNoReceiver` image_2 (a made pencil's inspector, Inherited on), its four
references (mouse and finger, ratio 1 and 2). Gate: presuite.

**Landed 2026-12-20.** As D19 and this unit say, with these as built. The line is `MarkWdgt`'s
`@inheritedMembersEndAt: -> MarkWdgt` (every tool class owns a copy: `extend` copies a class's statics down as it is
defined). Its one reader is `MemberListWdgt.prototypesListedFor holder`: the chain walked up from `holder`'s class
(`superclassOf`), every class owning the static asked, and the line the answer standing FURTHEST UP the chain (an
answer that is no class of the chain ignored), whichever class declared it; the prototypes from `holder`'s class to
the line's are what a list with Inherited on shows (`_namesUpToTheLine`, read by `_filteredMemberNames` and by
`namesAFreshListShows`, so the browser's find and `PackagesRef.codeNamed` read the same list); no line on the chain,
the whole chain, as before. The refusal is one statement, `ClassMemberRef.whyNameIsAboveTheLine name`: a name the
prototype just above the line answers on this page (a widget's member, or one every object answers), `constructor`
excepted (its own rule), in D19's words; asked first by `ClassMemberRef.save` and `changeSource` (so
`world.changeMethod` rejects with it), by `MemberRef.whyNameCannotBeTaken` (Add, Duplicate, Rename), by the editor
(read-only on such a member, its Save disabled with the reason, guarded against a program's `setText` too), and by
`MemberListWdgt.chooseMember`, which says the line's words only for a name the line, not a toggle, hides. A load's
replay is not refused (`Class.applyMemberEdit` untouched). The removal: `PackageRef.whyClassCannotBeRemoved` counts
the instances standing without the hand's hover mark of the class (`_instancesStanding`, asking
`ActivePointerWdgt.keepsAHoverMarkOf`, a yes/no question that hands out nothing), and `removeClass`, once its refusal
passes, has the hand let that mark go (`letGoTheHoverMarkOf`) before any tool on the class is destroyed; a stroke's
mark still counts ("has 1 instance"). Two public methods on the hand, its ceiling 96 → 98 (dated in
`check-complexity-ratchets.js`): one method would be a question with a side effect. The categories list is unchanged
(the research found it walks no chain). Four new tests, each by script too, each with a follower, mouse = finger:
`SystemTest_macroAToolsMemberListEndsAtTheMark` (the pencil's list, Inherited off then on: its hooks and the paint
verbs, no `step`, no `bounds`; its rows exactly the names the pencil's class and `MarkWdgt` hold; the browser's choice
of `step` says the line's words; the find finds no `PencilMarkWdgt.step` and does find `CanvasWdgt.step`),
`SystemTest_macroAToolsSaveRefusesAWidgetsOwnMember` (the call, a Save, an Add, a Duplicate and a Rename onto widget
names, each refused in the words with the class and its records unchanged; the controls `hovered` and the paint verb
`dot` accepted; the editor on `step` read-only, its Save disabled through a program's `setText`),
`SystemTest_macroAVariantRedefinesItsParentToolsHook` (Pencil2 with a red `strokeBegan` and, by code, a line of its
own answering itself; Make my own makes Pencil3, whose list still shows `segment`, and whose Save makes the green dot
its own while Pencil2's stays red; the next click paints green) and
`SystemTest_macroAToolClassGoesUnderAHoverNotDuringAStroke` (refused while a stroke is held, "has 1 instance"; after
the release, under the mouse, removed with the hover mark let go and destroyed in the same step, the next hover
making none; under a finger, no hover mark kept, stated). Bites, each on both pointers: the plant taking the nearest
class owning the static as the line (`p5c/plants/innermost-line.js`) and the plant taking the lowest declarer's
answer (`first-answer.js`) fail the variant test; the removal without its let-go (`removal-skips-discard.js`) fails
the removal test under the mouse and passes under a finger, which keeps no hover mark. Pictures: FindInCode image_2
alone moved (the list behind the menu shorter, its thumb taller), recaptured after its difference page was looked
at, mouse then finger.

The owner's answers to P5c's reviews (2026-12-20): the line holds `MarkWdgt` itself too, as this unit words it ("a
class whose chain declares a line"; a member of `MarkWdgt` runs on every mark of every tool), so a widget's name is
refused there in the same words; and a small follow-up commit, after P5c and before P6, makes EVERY removal of a tool
class hand its holders the class it was made from, whichever door removes it (§11, "A tool class removed in the code
browser stays held": before it only the cell's "Remove this tool" did, `User.everyHolderOfTheToolHolds`), with a
test removing a held tool by the code browser's Remove and a plant that leaves the re-arm out.

**The follow-up, landed 2026-12-20.** One step does it, the removal: `PackageRef.removeClass` asks the class it
removes `beforeBeingRemoved?()` right after its refusal, while the class still answers its name and its superclass, a
capability asked, no class of another part named; `MarkWdgt.beforeBeingRemoved`, which every tool class owns a copy
of, hands every holder of it its superclass (`User.everyHolderOfTheToolHolds`). `removeThisTool` no longer re-arms,
and the test clean-ups that re-armed before or after a removal no longer do (the serialization rig's included: its
`goneBefore` now judges the removal's own re-arm). `SystemTest_macroAToolClassGoesUnderAHoverNotDuringAStroke`'s
claim (c) follows: after the removal the person holds the pencil, whose own hover mark the next hover makes under the
mouse. New: `SystemTest_macroAToolRemovedInTheCodeBrowserFallsBackToItsOriginal` (a held variant removed by the code
browser's Remove: the window and the person hold the pencil, a click lays the pencil's dot, and the tool made again
under the freed name is held by nobody unasked); one picture, mouse = finger. Bite: the removal without its send
(`p5c/followup/plants/removal-rearms-none.js`) fails the new test and the cell's own,
`SystemTest_macroRemovedVariantFallsBackToItsOriginal`, on both pointers.

**P6. A stroke is a mark over its surface (on a drawing, the one surface there is so far).** §4.2 but what a
KEPT mark needs (its stroke laid again on a remade raster, `_relaying` and `_reads`: P8): the mark's own raster
and its funnel, the growing box, the cut, the reading verbs through the surface with the fill's and the stamp's
one body (§4.8), the open mark left out of saves, and `beginOn` / `finishAt` / `abandon` as §4.2 writes them,
in place of Run A's. On the drawing: `gridExtentForMarks`, `paperForMarks`, `pictureForMarks`,
`keepsMarksAsPaint`, `takeAsPaint`; `aStrokeOpens` no longer opens a step; `cancelStep` and what served it
alone are deleted; the undo's refusal asks the hand (as built after the unit's reviews: the drawing's own children,
`strokeIsOpen`); an open mark rides the drawing's move (§4.6). In this
order, the suite green between each: (a) the raster, the growth, the cut and `takeAsPaint` for the stroke
tools, with `abandon`; (b) the deletion of `cancelStep` and its three tests' wording; (c) the fill, the picker,
`stamp` and `paintContext` through the mark. As run: (a), (c), (b) — until (c) a fill and a stamp still lay
straight into the painting at the press, so (b)'s step gone at the press would leave a fill with no undo step
and a cancel unable to take one back; (a) kept the press's step and `takeAsPaint` joined it. The undo's
refusal asks the drawing one private question, `_aStrokeIsOpenOnMe` (a call's stroke, or the one the hand
lays: the hand alone would miss a call's); the cut is P7's (§4.2).

What must NOT move: the painting an OPAQUE stroke or fill leaves, and the screen at rest after it, on a
drawing at any size it shows; and, on a drawing at its own size, the screen during the stroke too. The census
of the suite (Appendix B.8) says that is every stroke the suite lays but one: of its 153 strokes, in 60 tests,
none is on a drawing shown scaled, and one is in an ink that is not opaque (the pencil of
`SystemTest_macroAStrokeHeldStillPaintsOnce`).

What moves, and nothing else (measured: Appendix B.1, B.7):

- a HALF-TRANSPARENT ink: the painting, the screen at rest and (for a brush or a fill) the screen during the
  stroke, within 3 levels of 255: the whole stroke is composited over the drawing once, where today each dab
  is. On SWCanvas: 1 level, and only where a stroke overlaps itself (a pencil, a toothpaste, a line). On the
  native page: every half-transparent ink by 1 level, and those three by up to 3.
- the screen DURING a brush's stroke or a fill on a drawing shown SCALED, in the pixels along the ink's edge
  (up to 54 levels there): the open mark's raster is stretched apart from the painting under it, and the two
  blend differently at an edge. The release ends it: the painting is exact. Look at these pictures once;
  `review.html` has the prototype's.

The strokes oracle from this unit on: `compare --from-p6` (§8). It holds every opaque case exactly in its
painting and at rest, on the drawing at its own size and on the scaled one, and at the drawing's own size
during the stroke too; it reports apart the cases above. Look at each such case's `*.now.png` beside the
recorded picture once, then `record --from-p6` with the four tags: it keeps what P6 moved, and
`compare --from-p6` holds everything exactly from then on. Expected (Appendix B.7): 0 moved; reported apart at
rest, 5 cases a SWCanvas configuration and 13 a native one; during the stroke, 8 and 10. Measured: SWCanvas 5
and 8 at each ratio, exactly; native 12 and 9 at ratio 1, 14 and 11 at ratio 2 — the same 26 and 20 over the
two, one case (the spray in a half-transparent ink on plain paper) identical at ratio 1 and a level off at 2.

In the suite: of the tests that use a paint tool, two lay a half-transparent ink
(`SystemTest_macroAStrokeHeldStillPaintsOnce`, by its pencil; `SystemTest_macroPaintVocabularyReachesEveryVerb`,
by an ink its `dots` verb is handed, which the census does not see: it reads the tool's own ink), neither
takes a screenshot, and both state their expected pixels as layers of the ink "within a level", which a
stroke composited whole satisfies; if either fails, read its numbers before touching it (a pixel more than a
level off is a finding about the taking, not a tolerance to widen). So no picture of the suite is expected to
move at P6: a picture that moves is to be explained before it is recaptured. New assertions, added to
existing tests (no new picture):

- `SystemTest_macroPencilPaintsStrokeOnLeftDrag`: with the button down the drawing has one child more, a
  pencil's mark; its box holds what the stroke has laid and is within one chunk of it on each side; the
  drawing's painting is still as the press found it. After the release: no mark is the drawing's child, no
  instance of the class lives, the painting holds the stroke, and Undo has one step to take back.
- `SystemTest_macroAStrokeHeldStillPaintsOnce`: with the button down, the screen pixel over a drawing pixel of
  the stroke that the pen's outline does not cover (say (303, 380), the pointer resting on (310, 380)) is
  already the colour the painting's pixel has after the release (what the mark shows is what lands).
- `SystemTest_macroACancelledStrokeLeavesNoPaint`, `…IsNoUndoStep`: after the cancel no mark instance lives.
- `SystemTest_macroAStrokeUnderWayRefusesAnUndo`: unchanged assertions (the refusal's new source).
- the serialization rig: a save and a copy of a drawing made with a stroke open hold no mark
  (`EXPECTATIONS` name `stretchable.openMarkLeftOutOfSaveAndCopy`, the rig's prefix for a drawing's checks).

One new test, because no test of the suite strokes on a drawing shown scaled (the census) and the oracle is
not part of the suite: `SystemTest_macroAStrokeOnAScaledDrawingLandsOnItsPixels`. A drawing bare on the
desktop, a filled rectangle laid on it, then made larger by its corner; a pencil stroke and a fill inside the
rectangle. It asserts, by reading the painting (`paintingColorAt`), that the stroke's pixels and the fill's
are the ink through and through (no pixel of the fill holds a trace of the colour it replaced, none outside
the flooded region changed), that the painting keeps its grid, and that with the button down the drawing has
a mark whose box holds the stroke; and it takes ONE picture at rest. Looked at on both pointers, run by
script, with a follower.

A member `MarkWdgt` comes to hold under a widget's name (its own paint or bounds as a widget, say) is above the line
for every tool (D19, P5c): a tool's code view lists it, and its editor there is read-only with the line's words. The
owner accepted this on 2026-12-20: a tool changes what it draws through its hooks and the paint verbs, never how a
mark works as a widget. The unit names each such member it adds, in its report and on the review page.

Gate: presuite; `fg vmtruth` alone (a mark is now a child for the length of a stroke: a destroyed-but-held one
is what it sees); `fg finger` alone; `fg suite --drive=script`. Cost, measured before and after on the SWCanvas
page at ratio 2 with `prototype/proto-cost-drawing.js`'s scenes rewritten against the product (or by hand with
the same strokes): a move on a Draw window's drawing must not cost more than today, and a move on a screen-sized
drawing must cost by the stroke, not by the drawing. Time the cycle that holds the release of a 60-move
toothpaste stroke too, before and after, and put both in the unit's summary (the prototype's: 0 to 20 ms over
today's in a Draw window, Appendix B.2): a release several times today's means the stroke is laid twice or the
whole drawing is redrawn more than once (P5b's rule not holding), and is a finding. The same on a drawing
shown scaled: a move must cost by the stroke, and the release no more than today's.

**Landed 2026-12-20.** As §4.2 and §4.6 say for a stroke on a drawing, with these as built. `MarkWdgt` holds its
raster (`_raster`, `_rasterContext`, `_rasterBox`), grown by whole chunks of `@RASTER_CHUNK` (64) grid pixels and cut
at the grid (`_rasterBoxToHold`, `_growToHoldNoSettle`), and the one funnel every verb asks (`_layingContext`, told the
box about to be laid; `_contextLayingNowhere` with no stroke open); what it laid is `strokeLaidBox`, its raster's two
readers `strokeRaster` and `strokeRasterOrigin`. While its stroke is open (`strokeIsOpen`) it is `isLayoutInert`, no
pointer target (`catchesPointerAt`) and left out of copies and saves (`isLeftOutOfCopiesAndSaves`); its box at the
press is the least a widget takes, 5 × 5. At 1:1 what it shows IS its raster; scaled, the raster stretched
(`_drawMyRasterStretched`), the grid pixels a plane unit covers read as they stand (`_gridPixelsPerPlaneUnit`), never
kept from the press. The reading verbs ask the surface: `paper` its `paperForMarks`, `drawingExtent` its
`gridExtentForMarks`, `pixelAt` and `fillAt` its `pictureForMarks`, taken once a stroke at its first read
(`_surfacePictureAsFound`) — a hover's `pixelAt` asks a one-pixel box and keeps nothing. The flood is a small class of
the `authoring` part, `PictureFlood`, an instance one flood, its `@pixelOf` the one picture-pixel arithmetic the
flood's seed, `pixelAt` and `paintingColorAt` share; `fillFrom` and the drawing's seven flood helpers are deleted
(nothing reached them). The stamp's rules are the drawing's statics (`@pictureToStampOf`, `@boxOfImage`,
`@layImageOn`, `@_laysNoPixel`), called by the mark's `stamp` and the drawing's `_stampPictureOf` alike (renamed
private: its outside caller is gone); `BackBuffer.colorOfImageBytes` builds the Color both reads answer. The drawing:
`takeAsPaint` lays the mark's raster at 1:1 as one step (`_paintImage`'s third argument, the damage
`strokeLaidBox`); `aStrokeOpens` only commits a pending stamp; `cancelStep` is deleted, with
`StretchableWidgetContainerWdgt.uncrystallizeRatio` and the open step's `painted`, `grid` and `ratio`; `beginStep` and
`endStep` stay public, a program's step. An undo or a redo is refused while a child's stroke is open
(`_aStrokeIsOpenOnMe` asks the children `strokeIsOpen?()`: one fact for a call's stroke and a press's, through the
stroke's own `strokeEnded` too) and while a program's step is open ("A step is\nunder way"). The hand lets go of
`_strokeMark` before `finishAt` (`_finishHostedStroke`); `isLayingAStrokeOn`, built first, missed the hand's own ending
and is deleted. The members `MarkWdgt` now holds under a widget's name, above the line for every tool (D19), are four:
`catchesPointerAt`, `isLeftOutOfCopiesAndSaves`, `_createRefreshOrGetBackBuffer` and `_surfaceStroke`.

Cost, SWCanvas at ratio 2, 60-move strokes (`p6/cost-p6.js`): a move on a screen-sized drawing 67.5 → 10.3 ms, on an
800 × 500 drawing shown at 1096 × 685 101.6 → 17.7 ms, in a Draw window 7.2 → 4.6 ms; the whole stroke 4052 → 722,
6097 → 1168 and 467 → 323 ms. The release pays what the press and every move paid before: on the screen-sized drawing
1.5 → 103.9 ms, of which keeping the painting for the step 23 ms, the take 41 ms and the one show 12 ms
(`p6/release-parts.js`; native at ratio 2: 23, 11 and none); the keeping follows the drawing's size, which the
follow-up below makes follow the stroke's. Strokes oracle: `compare --from-p6`, 0 moved over 120 cases; reported
apart, as predicted, a half-transparent ink composited once at the release (SWCanvas 5 at rest and 8 during the
stroke at each ratio; native 12 and 9 at ratio 1, 14 and 11 at ratio 2), each looked at, then `record --from-p6`.

Tests: the twenty that name or read what moved read it again, each judging what it judged (`AStrokeUnderWayRefusesAnUndo`
gains the stroke's own `strokeEnded` refused an undo, and a program's open step refusing an undo and a redo;
`ACancelledStrokeLeavesNoPaint` restores its spy in a `finally`); the pencil test reads the mark while held and the
one step after; a held stroke's screen pixel is the painting's after the release; a cancelled stroke leaves no mark;
a drawing leaving mid-stroke destroys its mark once, a mark leaving alone is let go too; the serialization rig's
`stretchable.openMarkLeftOutOfSaveAndCopy`. New: `SystemTest_macroAStrokeOnAScaledDrawingLandsOnItsPixels` (one
picture, a line and a fill on a drawing shown 1.5 times its size each on the drawing's pixels; and, after it, a stamp
laid by a tool's ending into a drawing a program resizes under the held stroke, at its new scale) and
`SystemTest_macroAHoverReadsOnePixel` (mouse only by meaning, values only). Pictures moved: the member lists that show
`MarkWdgt`'s names (`AToolsMemberListEndsAtTheMark` image_1, `FindInCodeInUserModeAndWithNoReceiver` images 2 and
3), looked at, recaptured mouse then finger. Ratchets: plane-discipline 36 → 38 (the raster box mapped between drawing
pixels and the mark's plane in two places), the stinks sanction re-keyed to `BackBuffer.@colorOfImageBytes` (the code
it sanctions moved), `ActivePointerWdgt`'s method ceiling 98 → 97, the `pixelAt` entry gone from
`kept-public-allowlist.txt` (a person's tool calls it: the new hover test's). Bites, each alone: a cancel keeping its
mark, a mark destroyed twice, a held mark taking the pointer, the let-go keyed on the drawing, a held mark saved, the
refusal reading the open step, the two-holder refusal, an undo inside a program's open step, the grid kept from the
press, a hover reading the whole painting, the take resampled, a fill past its region (`p6/plants/`).

**P6's follow-up: a step keeps the box it is told** (the owner, 2026-12-20, answering §11's "A stroke's step keeps
the whole painting"). A commit of its own after P6's, before P7. `StretchableCanvasWdgt.beginStep` takes an
optional box of drawing pixels: told one, the step keeps only the painting's pixels under it (the area
`_paintingAreaOf` gives), and `endStep` records that same area whatever was painted (a step told its box paints
nowhere else); told none, it keeps the whole painting and cuts it to the painted box at `endStep`, as today.
`takeAsPaint` tells it the mark's `strokeLaidBox()`, and `_stampPictureOf` the stamp's `boxOfImage`; a step one of
them joins (an open program step) is not changed. Guards: every undo and redo test of the suite (an area too small
fails them: plant it, a box one pixel short, and see them fail); a new claim where a stroke's release is undone and
redone on a drawing larger than the stroke, the pixels back exactly, the history's kept pixels the laid box's area
(read once through the step's own record). Cost: `p6/release-parts.js` and `cost-p6.js` again; the release's read
must then follow the stroke, not the drawing. The rest of the unit's gate: presuite; the strokes oracle
(`compare --from-p6`, 0 moved); the undo tests by script and by finger.

**The follow-up, landed 2026-12-21.** `beginStep box` keeps the painting under the box alone, one read of the area
`_paintingAreaOf` gives (`_paintingPixelsUnder`, the one read of a part of the painting, which `pictureForMarks` asks
too), and the painting's size then (`paintingExtent`, the one size check for both kinds of step); `endStep` records
that area as kept. `takeAsPaint` tells it `strokeLaidBox()`, `_stampPictureOf` the stamp's `boxOfImage`, each the same
box it hands the funnel; the stamp's scale (grid over extent) is said in `_stampPictureOf` alone, and `_paintImage`
takes what it is told. The history's records are the size they were (a step always recorded only the box painted):
what shrank is the read. Cost (`p6/release-parts.js`, a screen-sized drawing): the take 41.1 → 18.3 ms on SWCanvas at
ratio 2, 7.2 ms on native, and a pencil stroke's release cycle 103.9 → 82.3 ms on SWCanvas (`p6/cost-p6.js`, the
rest is the one show); the 18 strokes' paintings byte-identical to P6's. New claims, values only: a stroke's release
(`SystemTest_macroUndoRemovesTheLastStrokeAndRedoBringsItBack` (d)) and a stamp's drop
(`SystemTest_macroUndoOfAStampedWidget` (c)) read no more of the painting than their box at the pixel ratio (a spy on
the painting context's `getImageData`, every argument handed on), with their records and exact undo and redo as
controls. Bites, each alone: the boxes untold (`p6fu/plants/box-untold.js`) fails those two claims alone, on both
pointers, both drives and at ratio 2, the ten other undo tests passing; a told box one pixel short
(`box-one-pixel-short.js`) fails the claims its worker predicted in eight tests, and holds where it predicted.

The owner's other ruling at P6's close (2026-12-20): a tool's hook calling a widget's own member above the line
(`clear`, `drawLine`, `close`, `moveToTrash`) acts on the mark as a widget, outside its stroke's step; it is said in
`paint.md` §10 and not guarded.

**P7. A stroke on a slide, a plain panel, the desktop.** `takesMarks` and the other surface questions on the
three non-drawing surfaces (§4.4; a `StretchablePanelWdgt` is the page `StretchableWidgetContainerWdgt` builds, so
this covers Slides and whatever else builds that page: check Dashboards and the Generic panel, and say in the
unit's summary which windows gained marks). These surfaces answer no to `keepsMarksAsPaint`, so the mark is cut
and stays (§4.7 "Cut" and "Grid"): the cut, `_cutToWhatILaid`, and `finishAt`'s third ending (§4.2) land HERE,
with the first surface that keeps a mark and the tests that see it (at P6 every surface taking marks was a
drawing, so a cut would have been code no path reached). New tests (each: mouse and
finger looked at, script-driven, a follower):

- `SystemTest_macroEllipseDrawnOnASlideIsAWidget`: with the ellipse in the person's hand, a drag on a Slides
  page leaves an ellipse; it is a child of the page with the box of the drag; the empty hand moves it.
- `SystemTest_macroEveryStrokeToolLeavesAMarkOnASlide`: the nine stroke tools, one picture.
- `SystemTest_macroToothpasteSquiggleOnTheDesktop`: the owner's example; the mark wears the desktop's shadow and
  is picked up by its ink. It asserts, with the button still down, that the mark's box holds what it has laid
  and is within one chunk of it on each side (a box at the desktop's would cost a screen's repaint per move).
- `SystemTest_macroAToolInHandMakesNoMarkOnChrome`: presses on a title bar, a toolbar cell, a menu, a slider's
  knob, a document, a sheet with the pencil in hand do what they do with an empty hand; a press on a text and on
  a button standing on a slide begins a mark.
- `SystemTest_macroAStrokeBelongsToTheSurfaceItBeganOn`: begun on a slide and carried off the window, the mark is
  cut at the page's edge; begun on the desktop and carried over a window, it shows in front of it.
- `SystemTest_macroPenOutlineFollowsThePointerOnASlide`: feedback on a slide, over a widget on it, gone over the
  window's bar and with an empty hand.
- `SystemTest_macroAFingerDrawsAtOnceOnASlide` (finger-only by meaning is NOT declared: under a mouse it is the
  plain stroke).
- `SystemTest_macroAStrokeOnATurnedSlideLandsUnderThePointer`.
- `SystemTest_scriptStrokeOnASurfaceByACall` (`scriptingApi`): `MarkWdgt.strokeThrough` on a slide and its
  refusals.

Pictures: the new tests; and, measured at P7 (a prediction the line first missed), two kinds of existing shot,
each the unit's own target. (1) The tool's outline at a test's parking spot: a test that holds a tool and parks the
pointer on the bare desktop, out of everything's way, now shows the nib's outline there, since the desktop takes
marks (§4.5), under the mouse only (a finger has no hover between touches). (2) A member list one row or more longer
(`takesMarks` on `Widget`, a plain panel's answers, a kept mark's own members): rows shifted, a thumb moved or come to
show. (3) One finger picture, `SystemTest_macroToolbarBandIsAsDeepAsAStrip` image_0: the pencil's outline, 2 × 2, at the
top-left corner, where a fresh page's hand stands before the first touch (`ActivePointerWdgt._pointerIsAbsent` starts
false), now that the desktop under it takes marks; whether a fresh page should take no pointer to rest anywhere is
the owner's question on the review page, and that picture goes back if the answer is yes.
Gate: presuite; `fg menusweep` and `fg pinsweep` ride it (a mark is a new widget
class with a context menu). Rig: add a mark to the menu sweep's `REPRESENTATIVES` only if the sweep reports its
class as an unswept contributor.

**Landed 2026-12-21.** As §4.2, §4.4 and §4.7 say for the three surfaces, with these as built. First, as a commit of
its own, the person is born with an empty hand (`User.armedDrawingTool` undefined: §4.9's change, ahead of P10,
since a surface answering yes would otherwise turn ordinary presses across the suite into pencil strokes); the twelve
tests that relied on the pencil hold it themselves (`holdDrawingChoice "tool"`), no picture moved. Every widget
answers `takesMarks` (`Widget`: no); yes on the desktop (`WorldWdgt`, always), on a plain panel (`PanelWdgt`: that
class itself, in no view-mode content) and on a Maker's page in edit mode (`StretchablePanelWdgt`, the drawing's own
rule: `isInEditMode() and not sitsInViewModeContent()`), so a bare page put in view mode by its own "Disable
editing" takes none. The windows that gained marks: Slides, Dashboards, the Generic panel and the elastic panel,
Patch programming (a press on a patch node in edit mode, a tool in hand, lays a stroke: D3), the three examples'
windows while in edit mode, the bare demo container; and the desktop, its icons included (D9). A plain panel stands
in the dev tools alone. `PanelWdgt` answers `keepsMarksAsPaint` (no), `gridExtentForMarks` and `paperForMarks` (the
colour it is shown with) for the three; `pictureForMarks` off a drawing stays P9's (a mark off a drawing reads one
grid pixel a plane unit, D5, where `fullImage` gives physical pixels and cannot leave out the feedback or an open
mark): until then a fill or a picker press off a drawing is a recovered INPUT_ERROR, its mark destroyed at the release.
`MarkWdgt`: one plane-to-grid rule (`_gridPointOf`: the surface's `drawingPointAt` where it has one, else the floor
of the plane point less the surface's top left); the seed off a drawing from the press's grid point
(`@seedOfAStrokeAt`); `finishAt`'s three endings (where it laid nothing, destroyed; on a surface that
`keepsMarksAsPaint`, taken as paint; else `_cutToWhatILaid`, its raster cut to what it laid and held as
`CanvasWdgt`'s `drawnRaster`, so a kept mark paints, is hit by its ink and keeps its pixels through a save and a copy
until P8 lays it again), then the surface's one add takes it as content (its proportional record seeded, a page's
ratio set, the desktop's shadow, which the open mark wears from the press's add); `_acceptsDrops: false`, no
amenities for editing, `colloquialName`. `MarkWdgt.strokeThrough surface, planePoints` (`# scripting API`) answers
the mark it kept, undefined where none is; the drawing's `strokeThrough` delegates to it. The toolkit's stroke by
script asks the tool class in reach (`(User.toolClassHeldFor surface).strokeThrough`: the harness names no lazy
part's class) and lays on any surface the hand's climb finds (`_surfaceAStrokeLaysOn`); `clickOnDesktopAt` refuses a
press the hand would make a stroke (`CLICK LAYS A STROKE`). The feedback reads a surface's grid
(`ToolFeedbackWdgt._planePointOfGridPoint`, `gridExtentForMarks`).

Tests: the nine the unit names, mouse and finger (`PenOutlineFollowsThePointerOnASlide` mouse only by meaning), by
script, each with a follower; `AToolInHandMakesNoMarkOnChrome` also strokes a plain panel and a desktop icon (the
bin's opener), each of its claims reading the marks its own press laid. Ported: `InspectorFindsByName` 81 → 82
(`colloquialName`), three tests whose desktop click now lays a stroke (the hand emptied around it), `PinnedMenuTicks`
under a finger (a hold on the desktop now draws), `ADrawingLeavingMidStroke`'s desktop hover, the serialization rig.
Pictures, measured, each looked at, recaptured mouse then finger (17 mouse tests, 6 finger, 58 shots): the tool's
outline at a test's parking spot on the desktop (12, mouse), member lists grown (5, both pointers), the fresh page's
corner outline (1, finger); the Pictures line above was corrected for each before the recapture. Ratchets: `Widget`'s
method ceiling 421 → 422, `WorldWdgt`'s 159 → 160 (`takesMarks`). Bites, each alone (`p7/plants/`), on both pointers: the
third ending destroying every mark fails the eight tests that keep one; a skipped cut fails five of the six that
read a kept mark's box (the nine tools' classes and order hold); a mark not made content and one accepting drops
fail the ellipse test; a page taking marks in view mode fails the chrome test's (k); a climb ignoring chrome fails
its (e) alone, a slider's knob on a page; a climb passing a window's edge fails (f) the document, (g) the sheet and
(k) the view-mode page in a window, each by the mark its own press laid on the desktop; a plain panel taking none
fails (l); the outline shown on drawings alone, and the feedback reading the drawing, fail the outline test's
claims on the page and over the widget at their moment, those over the bar and with an empty hand holding.
Asked of the owner: whether a fresh page takes the pointer as absent until its first move or touch (the corner
outline).

**P8. A kept mark behaves.** §4.7: the re-lay on a remade raster and under a resize, the hit slack, a save and a
load, a copy, swatches and size dots on a selected mark, the class-removal words. New tests:
`SystemTest_macroMarksFollowASlideWindowsResize` (larger, smaller, back: the "back" picture equals the first),
`SystemTest_macroAThinMarkIsPickedUpNearItsInk`, `SystemTest_macroAMarkSurvivesASaveAndACopy`,
`SystemTest_macroASwatchRecoloursASelectedMark`, `SystemTest_macroAMarkDroppedOnADrawingIsStamped`,
`SystemTest_macroAVariantWithMarksCannotBeRemoved`; and, from P8's code review,
`SystemTest_macroAMarkRunOffItsPageFollowsAResize` (a stroke run off its page follows a resize, its ink kept at
the page's edge) and `SystemTest_macroASelectedMarkIsRingedByWhatHoldsIt` (the ring's host, its damage, a window
in front covering it). Serialization rig: one `EXPECTATIONS` name for a mark's round
trip (`mark.strokeKeptAfterSaveAndCopy`). Gate: presuite. Pictures: the new tests; and, measured at P8 (a
prediction the line first missed), the member lists that show `MarkWdgt`'s own members, which its new private
members lengthen (`AToolsMemberListEndsAtTheMark` image_1, `FindInCodeInUserModeAndWithNoReceiver` image_2, both
pointers); by the owner's desktop ruling below, `ToothpasteSquiggleOnTheDesktop` image_1, its selected desktop mark
now ringed outside its box (both pointers); and `InspectorGreyedVerbsSayWhy` image_1, whose member list's scroll
dot moves one row as `Widget.shadowExtendedRect` becomes `drawnAreaAround` (the area painted at a widget's place,
a mark's ring included), a name ruled at P8 (both pointers): looked at on the difference page, recaptured once
after the unit's last source change.
The owner, 2026-12-21, on P8's second-look rulings: a thin mark is reached on both sides. Where a mark's ink is
thinner than a widget's least extent on an axis, the cut centres its least box on the ink on that axis (the spare
split, the odd unit after the ink), so a 1-unit line is picked up within 2 units above it and 2 below; the reach
stays inside the box (spreading every kept box by the reach was declined). The rest stand as ruled: a mark keeps
the ink and size of its press, a mark laid again takes the paper of what holds it (a toothpaste copied onto the
desktop shines with the desktop's colour), a code edit lays a tool's marks again at once, a binned mark keeps its
tool class from being removed. A live resize was measured rather than assumed (§6 P8's Landed), so no stretched
picture while a resize drags is needed.
The owner, 2026-12-21, on two questions P8's checkpoints raised (a person sees each; the plan was silent): a size
dot on a selected mark RE-CUTS its box, the stroke laid again at the new size and cut to what it laid as every
stroke is (a thicker pen grows the box and is never cropped, a thinner one shrinks it); and a selected mark's
selection ring stands OUTSIDE its box, painted by the surface it stands on through the hosted-ring flow a window
uses for its page, since a ring drawn inside a box cut to its ink lies over the ink (a selected 4-thick pencil line
showed one red row between four blue ones).
The owner, the same day, on a question P8's review raised: a selected kept mark on the DESKTOP wears that ring
too, drawn by the desktop (every other bare desktop selection stays unframed), since a floating band's swatch or
size dot acts on the mark the click selected and the ring is what says so.

**Landed 2026-12-21.** As §4.2, §4.7 and the owner's rulings above say, with these as built. A kept mark holds
its stroke (`points`, `closedAt`, `seed`, `inkColor`, `penSizeAsMade`, `madeBox`, `madeGridExtent`, `_reads`,
`paperAsMade`) and builds its raster from it whenever it is remade, at any extent: one chain
(`_bufferOfMyKeptStroke` → `_myRasterStands` → `_relayOnMyRaster` → `_layMyStrokeAgainThrough`) lays it through
its carrier (`_myCarrier`: each side of an axis anchored, a side the stroke stayed on by its extreme point plus the
pen's margin, a side it ran off by the made box's own edge, so ink run off a page stays at the page's edge) and cuts
what it laid at the grid carried (`_cutAtTheGrid`); at the made size a re-lay is the cut raster, byte for byte. A
thin mark's least box is centred on its ink (`_keptBoxAround`); a press takes it only within `REACH` (3) of its ink
(`_reachAt`, a mask kept with the raster); a selected kept mark answers a swatch (`setTextColor`, the ink of its
stroke) and a size dot (`takesASizeStep`, `setPenSizeAtStep`: the stroke laid again at the step's size and cut to
what it laid, `_cutOfMyStrokeAtSize`, its new box carried as its stroke is, `_boxCarriedFromMadeBox`, and stated
through `setBounds`, which re-records the page's place), none in view mode and no undo step; dropped on a drawing it
is stamped as pixels with the desktop's shadow, and a stamp is refused off a drawing; a tool class is not removed
while a kept mark of it stands, the bin's included. Its selection ring stands outside its box, painted by the panel
holding it (`hostOfMySelectionRing` asks its parent `hostsSelectionRingsOfMarks?()`: every `PanelWdgt`, the desktop
among them, where a kept mark is the one bare selection framed; a transform island and a mark answer no) right
after the mark among the panel's children (`PanelWdgt._paintRingOfHostedMark`), in the one scope every ring painter
shares (`Highlight.paintSelectionRing`); to the damage machinery the ring is part of the mark's drawn area
(`MarkWdgt.drawnAreaAround`, the base's `Widget.drawnAreaAround`, which was `shadowExtendedRect`), so a select, a
deselect, a move or a re-cut repaints the mark's place and its ring, never the panel's box (the desktop's whole
screen). The cost of a live resize, measured (`p8/probe-resize-cost.js`): a page-wide toothpaste laid again in a
median 4.6–5.3 ms on SWCanvas, 2.6–2.9 ms native, the frame held at 16.7 ms.

Tests: the eight new ones (above), mouse and finger, by script, each with a follower, values only but the resize
test's four pictures, the swatch test's one and the drop test's two; the ring test also reads a window in front
covering the ring, the ring erased at deselect, a hidden mark's ring gone, and a mark on a turned slide's page
ringed by that page. Ported: `DocumentKeepsItsMargin` and `ViewportPaintsItsPlanesRing` tell the host the widget,
the three oversized-shadow tests the rename, the serialization rig's `mark.strokeKeptAfterSaveAndCopy` (the stroke
rides and no transient does; the loaded mark and the copy laid again at a larger extent, their ink at their far
edges). Pictures: the four in the Pictures line above, recaptured mouse then finger, each looked at. Ratchets: none.
Bites, each alone on the final source (`p8/plants/`, 28): the stroke's fields made transient, shifted, read from
the person, or the size not scaled; no re-lay; the preview cleared while laying again; a code edit's re-lay skipped;
the paper read anew; the reach everywhere, on the ink only, or never; the least box kept at its top left; the carrier
anchoring every side by its points; a mark taking no swatch, the dots ignoring it, view mode ignored, a step keeping
the box; the drop without its shadow or taken as paint; kept marks not counted at a class's removal; a stamp off a
drawing; the ring inside the mark, its host any widget, no desktop ring, a panel repainting its box for it, the
mark's damage leaving it out, a hidden mark keeping it; a transient riding a save. Strokes oracle: 120 cases, 0
moved. `fg islandtruth` and `fg vmtruth` OK. Carried to P9: a kept mark's `_reads` answered while it lays again
(above, P9's note).

**P8's follow-up: no resting pointer before the first touch** (the owner, 2026-12-21, a commit of its own after P8,
before P9). A fresh page and a loaded world take NO pointer to be resting anywhere until the first move or press,
the state a finger's lift already leaves; today they take it to rest where the hand stands (at first the top-left
corner), so a tool a program puts in the hand before the first touch shows its outline there, under a finger too
(P7's §6 Pictures item 3, the finger `ToolbarBandIsAsDeepAsAStrip` image_0 corner, which goes back to what it
was). A first hover then waits for the first move (a tooltip under a mouse resting since a load). Gate: presuite,
the finger suite. Pictures: that finger picture back, and any other the run shows, each looked at first.

**Landed 2026-12-21.** `ActivePointerWdgt._pointerIsAbsent` is true at birth and a world teardown leaves it true
(`_forgetGestureBookkeepingNoSettle`, both callers); a mouse's or a pen's move, or any press, ends it, as after a
finger's lift. Measured first, the change planted on the built product: by mouse and by script nothing moved (the
toolkit's opening placement is a mouse's first move); by finger two tests moved — the predicted picture, and
`SystemTest_macroListWdgtAutoScrollsNearDraggedEdge`, whose finger half walked a program's `pickUp()` by buttonless
touch carry moves, which hover nothing while no finger is on the glass (as after any touch before): it now carries
the rectangle by a press, `pressToCarry` and "left button" moves, its judgment unchanged. New test
`SystemTest_macroNoPointerRestsBeforeTheFirstTouch` (values; a fresh page under a finger, a world loaded under both
pointers; plants `born-resting`, `load-leaves-resting`).

**P9. Fill, picker and text off a drawing.** §4.8: `pictureForMarks` on the three surfaces (the fill's and the
picker's one body is P6's), the text tool's text widget, the eraser's paper. New
tests: `SystemTest_macroFillOnASlideIsAWidgetOfItsShape` (inside a ring; the page's paper round everything),
`SystemTest_macroPickerTakesAnInkFromTheDesktop`, `SystemTest_macroTextToolLeavesATextWidgetOnASlide` (typed at
once; a press inside it puts the caret back and makes no second text; it stays a text when the edit ends),
`SystemTest_macroEraserOnASlideLaysThePagesPaper`. The fill tests on a drawing
(`SystemTest_macroFillStopsAtAOnePixelLine` and the vocabulary test) stay byte-identical. Gate: presuite.
Carried from P8: a kept mark records each colour `pixelAt` answers its stroke (`_reads`), but nothing off a
drawing reads one until this unit; P9 builds the laying again of a read (R6: the flood and the picker answer from
`_reads` while `_relaying`, never from a surface a kept mark no longer has), and keys each read to its place in the
trail rather than to the order hooks run in, since a laying again at a shrunk extent skips a point that rounds onto
the one before it and its hook with it.

**Landed 2026-12-21.** As §4.2, §4.4 and §4.8 say as built at P9, with the owner's rulings of 2026-12-21. Every
surface answers `pictureForMarks(box)`, told the box a stroke reads, only that part of it and undefined off it: a
drawing its painting, any panel (the desktop and a slide's page among them) a picture of its plane painted in the
picture mode of the paint walk (`WorldWdgt.paintingAPictureForMarksOf`: no selection ring, no caret, no hand, no
mark whose stroke is still open). The picker reads one pixel; the fill reads in growing boxes, the first the chunk
holding the press (`MarkWdgt._chunkHolding`, `_floodGrowingFrom`), flooded in the picture's own device pixels
(`PictureFlood`), its runs kept as its reads by the place of the hook that read (`_reads`, `_hookRunsAt`, `_keepRead`,
`_readAgain`), so a kept fill laid again at another extent lays its runs carried by its box's scales, edge to edge,
and never reads a surface again; a stroke keeps no picture (`_surfacePicture` gone). A press whose tool reads its
surface (`readsItsSurface`) waits on the SWCanvas page while any text's letters are not in, asked by a trial of the
read its stroke begins with (`MarkWdgt.pressWouldReadColdText`, from `ActivePointerWdgt.pressWouldBakeColdText`), so a
text put down in the press's own step is waited for too (Review A's B1, found by a test). The text tool off a drawing
opens a text on its surface (`PanelWdgt.openPendingText`), typed into at once, which goes when its edit ends empty
(`goesWhenLeftEmpty`, `WorldWdgt._destroyTextLeftEmpty` at both caret teardowns); a text-tool press on any text edits
that text (`TextMarkWdgt.leavesThePressTo`), and any other tool's stroke pressed on a text being typed in ends its
edit. The paper (the owner: one road, flat or patterned): a surface's paper is a `Paper` (core, immutable: a ground
colour and the wallpaper pattern it wears or none), the desktop's its colour under its wallpaper, a page's its
presenting fill; every laying of a paper lays coverage and paints the paper's background through it at the phase of
the mark's place (`MarkWdgt._layInkOver`, `Paper.paintBackgroundInto`, the one fill `Wallpaper.fillPattern` the
desktop paints with), so an eraser on a patterned desktop lays the very pixels the desktop shows; a kept mark is laid
again when its container's paper changes, never for a move (the owner: "just drop it where it drops"). The
wallpaper's patterns are kept on the class (`Wallpaper._patternsMade`) and let go at a change of code and at a
world's teardown (`forgetPatternsMade`). Not in P9: the text tool's text on a slide (it is crushed into the share the
page took of it empty) — its follow-up, which makes it the slide's own text box (below).

Tests: five new, mouse and finger, by script, each with a follower: `SystemTest_macroFillOnASlideIsAWidgetOfItsShape`
(inside a ring; the page's paper round everything; resized larger, smaller and back),
`SystemTest_macroPickerTakesAnInkFromTheDesktop` (one pixel, a kept mark, a selected mark's ring, a window's content,
two cold-letter presses), `SystemTest_macroTextToolLeavesATextOffADrawing` (on a plain panel in a window, the
drawing's pending text and the desktop; the slide's claims wait for the follow-up),
`SystemTest_macroEraserOnASlideLaysThePagesPaper` and `SystemTest_macroEraserOnAPatternedDesktopLaysThePattern`.
Ported: the serialization rig's text fixture (letters before the edit ends), `AMarkSurvivesASaveAndACopy` (a paper
compared as a `Paper`). Pictures: the eraser's and toothpaste's paper on a slide's page becomes the page's presenting
white (`EveryStrokeToolLeavesAMarkOnASlide`, `MarksFollowASlideWindowsResize` ×4, `ASwatchRecoloursASelectedMark`:
one colour change, 250,250,248 → 255,255,255, every pixel), and two code-browser lists holding the new class
(`CodeBrowserWalksPackageClassCategoryMethod`, `FindInCodeInUserModeAndWithNoReceiver`), recaptured mouse then finger,
each looked at. Ratchets: WorldWdgt ceiling 160 → 162 (`_destroyTextLeftEmpty`, `paperForMarks`),
`SETTLING_CALL_MARKER_CEILING` 36 → 37 (`_layInkOver`), the raw-colour sanction moved with the tile to `Wallpaper` and
one for `_layPaperOver`'s cover; `BASELINE_U_QUERY` 97 → 96 and comment-narration 72 → 70 locked. Bites (`p9/plants/`,
24): every plant fails the claim its header names first, on both pointers and by script. Review A found the cold-
letter hole and the patterns kept past a code edit, Review B a fill claim blinded by the trial and the patterns kept
past a teardown (the presuite's `WORLD_INVENTORY_DRIFT`): each fixed and its witness run.

**P9's follow-up: the text tool's text off a drawing is a text box** (the owner, 2026-12-22, a commit of its own
after P9). "Why is there any difference at all between a note and a slide text? Should those just be unified?" —
yes: off a drawing the text tool makes the same text box the Text button of a toolbar makes (letters fitting its
box), started at the tap as ONE LINE AT THE PEN'S SIZE whose box follows its letters while its first edit lasts, in
the pen's ink, typed into at once, gone if left empty; then an ordinary text box, whose handle and a slide's resize
scale its letters. On a drawing the text stays a stamp at the pen's size. It answers the owner's Q-a (a text's
letters follow its own handle, everywhere), Q-b (a one-size drift after typing on a slide shown at another size is
accepted) and Q-c (an empty one's caret scales with the slide) by what every text box already does. Pictures of the
start first, on the review page. Gate: presuite, the finger suite; the text test's slide claims join it.

**Parked 2026-12-22, on the owner's word.** Researched and prototyped (patched onto a running build: the whole
suite played green on it at dpr 1 by mouse, the text tests by finger too, and no inspector picture moves). The
shape: one maker in core, `TextWdgt.textBox`, which the Text button and `PanelWdgt.openPendingText` both call; while
its first edit lasts, the text's box hugs its letters at the one seam every change of its letters passes, measuring a
line of two words or more with the space after it (soft wrap measures so, and would otherwise wrap the last word and
shrink the line a size); re-takes the far edges of a slide page's record at once (`StretchLayoutSpec`: a new moment of
the record law, the extent stated, the place kept); and restates its set size as the shown one when a box is imposed
on it (else the next letter jumps back to the pen's size). The first edit ends at the world's end-of-edit seam and is
left out of saves and copies. The code contradicts "by what every text box already does" for Q-c: an EMPTY text whose
letters fit their box answers the size search's cap (96 on a SWCanvas page, 200 native), so its caret stands 116 px
tall over its box — a Text-button box emptied today, and the text tool's text at its very tap once it is a text box.
The unify needs a rule for an empty text: the largest size whose one line fits the box, a rule of the size search
alone (stated in "does it fit" instead, a cropped text's floor fails its own assertion and its alert blocks the page,
in `SystemTest_macroDragEmbedRepositionNestedWindowStaysWithoutDwell`). That rule changes every emptied text box the
Text button makes too, which is half of §11's giant-caret item, outside this loop. The owner decides: that rule
(recommended yes); that a finished text-tool text no longer grows with the size tools, as no text box does (recommended
accept, §11's other half kept open); that a two-word line's box is a space wider than its letters (recommended accept);
what a long line does: the caret's clamp slides it left to keep the caret in view, unrecorded, so on a slide's page
the next re-lay puts it back at the tap's edge, past the page's (the record also keeps the slid place, as a plain
panel keeps it, recommended; or it wraps at the page's edge, a second rule); and the record law's new moment
(recommended yes). Kept as built or decided: gone whenever an edit leaves it empty (P9), later
edits wrap and shrink inside the box, the one-size drift (Q-b), the size dots meaning the next tap's size. Once
answered it lands as a commit of its own in Run C's span, under Run C's gauntlet.

**Answered 2026-12-22 (the owner: "I agree with all your recommendations").** An empty text box's line is the
largest size whose one line fits its box (its caret as tall as that line; the Text button's emptied boxes too); a
finished text-tool text no longer grows with the size tools (§11's size-tools half stays open); a two-word line's box
is a space wider than its letters; a long line's slid place is kept by the slide page's record, as a plain panel
keeps it; the record law gains the first edit's moment (the extent stated, the place kept). It lands as a commit of
its own, before P10.

**Run B closes on `fg gauntlet`.**

### Run C — holders, undo, the close

**Landed 2026-12-22.** As researched, with the owner's five answers. `TextWdgt.textBox` makes every text box;
`TextWdgt.boxFollowsItsLetters` (left out of saves and copies) holds from the opening to the first edit's end, which
the world tells the text (`WorldWdgt._editOfTextEnded`, the seam that also destroys a text left empty). Read as built:
- The slid place of a long line is kept for EVERY text whose caret slides it, a finished one standing past a page's
  edge too, as a plain panel keeps it.
- Letters typed while the slide shows at another size may come back a size smaller (the accepted one-size drift).
- Found by the review and fixed: letters set in the very turn the text is opened came out at half size, since the
  page's first record of the text was left as its first letter made it.
Pictures: the text test's second shot, new; no other moved. No ratchet moved.

**P10. The pointer cell, the empty hand at birth.** §4.9. The empty hand at birth landed at P7's start (§4.9); P10 builds the cell. Pictures: every picture showing a Draw toolbox gains a
cell (many: this is the plan's one large recapture; do it with `fg recapture --auto` AFTER looking at a sample of
each kind with `fg diffpage`, on both pointers, at both ratios). ⚠ Before building the cell, measure it by finger
(the owner's rule: a control must work by touch, at least 44 px across under a finger, and each pointer's control
stays on screen) and check `SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize` and the small-window
overflow tests still hold with one more cell. New tests:
`SystemTest_macroPointerCellIsLitWhileTheHandIsEmpty`, `SystemTest_macroAToolboxInTheWorldStartsOnThePointer`,
`SystemTest_macroSecondTapOnTheLitToolLightsThePointer`.

**Parked 2026-12-22, on the owner's word.** Researched, by reading: the cell is one guard removed
(`HolderChoiceButtonWdgt.isActiveTool` asks `held?`, the one place a choice of `undefined` reads as no choice; the
press and a second tap on the lit tool already write `undefined`) and one new `HolderChoiceButtonWdgt` subclass built
as `MoreColorsButtonWdgt` is, with a new size-aware face (no icon in the tree means the pointer). Two points a person
sees that this entry does not decide: at the Draw window's default 680 × 640 the docked toolbox shows 14 cells, so a
fifteenth puts two behind the chevron and `SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize` cannot hold
(recommended: the window 680 × 666 and a fresh drawing 542 × 441, so every cell shows and the drawing still fills its
pane at one to one); and where the cell stands, since "a first cell" before Undo and Redo splits that pair across two
rows (recommended: first of the tools, after Undo and Redo). Kept as built, for the owner's second look: a toolbox
floated off a Draw window still hands the person the window's tool, so it floats lit on that tool; a Draw window's
own pointer empties that window's hand. P11 goes on: it uses nothing the cell builds (§4.10: each surface's history,
the existing Undo and Redo cells, `undoSubject`).

**Answered 2026-12-22 (the owner: "I agree with all your recommendations").** The Draw window's default size
becomes 680 × 666 and a fresh drawing 542 × 441, so every cell shows at the default size; the pointer cell stands
first of the tools, just after Undo and Redo. The two points kept as built stand.

**Landed 2026-12-22.** As answered. `PointerButtonWdgt` answers its own lit test (does the name its holder holds name
a tool), so a window restored from a file whose tool made there is missing lights its pointer; the shared
`HolderChoiceButtonWdgt` is unchanged. The face is `PointerIconAppearance`, an outline arrow at the tools' line, a FIRST
version for the owner's look; the cell is the toolbox's 44 px. Filed for the owner: the colour picker does not give an
empty hand back (as before this unit). In a window short enough to show three cells the pointer stands where the
pencil stood, so a tool in hand lights no cell in sight (its overflow row is ticked).

**P11. Undo off a drawing.** §4.10. New tests: `SystemTest_macroUndoTakesBackTheLastMarkOnASlide` (keys and, in
a Draw window nested on a slide, that each surface undoes its own), `SystemTest_macroUndoSkipsAMarkThePersonMoved`.
`fg recapture-inspector` for the four members.

**Landed 2026-12-22.** As §4.10 says, with these as built and the readings below (the loop's rulings r1–r12, the
reviews' findings answered; the owner's second look is on the review page):
- **A surface's history** is `MarkHistory` (`src/MarkHistory.coffee`), in CORE, not in `authoring` as §4.12 placed it:
  `PanelWdgt`, a core class, makes it, and the part-edges gate refuses a core class reaching into a part. Each surface
  keeps its own (`PanelWdgt._markHistory`, transient in saves and copies, let go of by the world's teardown).
- **Undo sends the mark to the bin** (a close): the world always has one, so there is no destroy branch. Redo puts back
  the newest undone mark still resting in the bin or on the shelf, at its offset from the surface's top left as at its
  undo, in front. A mark kept after an undo drops the redo. Capped at 100 marks.
- **What counts:** a mark moved within its surface stays undoable; one moved off is passed over and counts again once
  back; a destroyed one is dropped. Not recorded: a text (the note is a text box, with its own history), a recolour
  or a resize of a mark, a copy or a load (neither carries a history).
- **The desktop is in**, with no special case: a stroke's release on it makes it the editor focus, and it answers the
  four messages as every panel does. **Every `PanelWdgt` answers them** (the surface class): a panel that takes no
  marks, and a selected mark, answer that there is nothing to undo, so the Undo cell is dimmed and a key does nothing;
  the browser's own default stays off Cmd+Z while a panel has the focus.
- **§4.10's "tells the world its answers changed" is read as the world DERIVING them.** A surface's answers follow
  where its marks stand, and marks leave and come back through generic writes no teller could list (the bin emptied,
  a program's add elsewhere, a death inside an island). So the world's per-cycle station
  (`WorldWdgt._keepEditingOnScreenNoSettle`) reads the hostless undo subject's two answers each cycle and announces a
  flip, as it announces where the focus stands; a surface tells nothing. A history whose answers are its own (a text,
  a drawing) keeps telling (`noteUndoAnswersChanged`): that reaches a toolbar docked on a window that names its own
  subject, which the station does not read.
- **The drawing's `undo` and `redo` are `PanelWdgt`'s**: the hierarchy-duplication gate found them identical once
  `PanelWdgt` had them. The drawing keeps its own answers and cores; the question every surface answers before an undo
  or a second stroke, `aStrokeIsOpenOnMe`, is `PanelWdgt`'s, and `MarkWdgt.aStrokeIsOpenOn` is gone.
- **Pictures:** the first test's one shot, new; and the code browser's list of core classes, one row longer
  (`SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod` and `SystemTest_macroFindInCodeFromASelectedName`,
  3 shots, at both ratios), since `MarkHistory` is a core class. That move was not predicted before the run; the
  ruling that put the class in core explains it, as a new core class did at P3 and P9, and the difference page
  showed nothing else. No inspector picture moved, though this entry names `fg recapture-inspector`: none of the 24
  tests whose shots show an inspector inspects a panel, the desktop or a drawing (a mark's inspector stops at
  `MarkWdgt`), so it was not run.
- Filed (§11): an undo subject whose `canUndo` or `canRedo` throws freezes the world; an undone mark dragged back by
  hand out of the bin is stuck.

**P12. Close.** Docs made true in full: `paint.md` rewritten around §0.3's three ideas (its §2 "A stroke is a
press of one glass, or a call" becomes "A stroke is the hand's, or a call", §4 the drawing's pending stamp, §5 "A
tool is a widget class", a new section "A mark off a drawing"); `toolbars.md` §4 (the pointer, the climb's home);
`input-and-gestures.md` "What a drag means" (the fourth meaning) and "Arming"; `serialization-duplication-reference.md`
(a mark's record; the feedback left out); `widget-authoring-guidelines.md` if a rule changed; `src/macros/CLAUDE.md`,
`MACRO-PATTERNS.md`; both `CLAUDE.md` files where they name the glass. BACKLOG lines (§11). This plan `git mv`'d
to `docs/archive/` with its status stamped and an `INDEX.md` line; `paint-app-plan.md`'s open items re-read and
re-pointed where they named the glass. `fg gauntlet`, end-of-arc review, commit messages proposed, wait.

---

## 7. Central risks

| risk | how it is met |
|---|---|
| A reference moves that should not (Run A is meant to be pixel-neutral) | every changed picture is looked at; P3's identity is measured; the hover timing rule of §4.3 is written from the dispatch's own conditions; if the pen outline's timing differs in ONE test, the rule is wrong: fix the rule, do not recapture |
| A mark instance leaks (the registry), blocking a class's removal and failing the object-lifetime legs | §4.3 "The two instances' lives"; P2's probe on `instances.size` (0 after a stroke, after a hover once the pointer left, after a cancelled press, after a reset with the pointer resting on a drawing); `fg vmtruth` alone at P2 and P5; followers on every new test |
| The hand's new arm breaks an ordinary press | the arm is entered only for a host; the census (Appendix B.3) lists what is and is not a host; `fg finger`, the script twin and the whole suite replay every other gesture |
| Determinism: a stroke's pixels depend on cycle timing | the stroke is fed from drained events only; feedback at the per-cycle seat is idempotent at a standing position; `strokeReaches` ignores a repeated point |
| A touch stroke's hover state, a cancel mid-stroke, a widget that dies under an open stroke | `processPointerCancel` → `abandon`; the surface dying destroys its mark child with it, and the hand's `_strokeMark` is cleared when its mark is destroyed (`input-and-gestures.md` "A widget that dies or is put away mid-stroke": follow that section's pattern); a test: close the window mid-stroke |
| A stroke's cost while it is drawn | the mark's box is what it has laid (§4.2), so a move costs by the stroke's own size on every surface: measured about equal for the same stroke on a Draw window's drawing, a screen-sized drawing, a slide and the desktop (Appendix B.2). A mark that IS large costs by its box (a pencil across 1400 × 500 on the SWCanvas page at ratio 2: 14.8 ms a move at the median, 21.6 at the 90th percentile); the remedy is damage for part of a widget (BACKLOG). P6 and P7 assert mid-stroke that the mark's box is not its surface's |
| On a drawing shown scaled the mark shows its raster stretched: a second canvas, a raster placed at a fraction of a plane unit inside a box of whole units, and a blend along the ink's edge that is not the painting's own | the one situation where a mark's grid is not the screen's (§4.2); never in a Draw window. The prototype does it (`showsGridRasterStretched`, `_growGridRasterToHold`) and the oracle measured it on all four configurations: every painting exact, the screen during the stroke off only in the pixels along the ink's edge, by up to 54 levels of 255, until the release (Appendix B.1, B.7). A mark's box must still be whole plane units (`NON_INTEGER_GEOMETRY` fails the suite): the box is the outward rounding of the raster's plane rectangle, cut at the surface's. P6's new test holds the case in the suite |
| A kept mark lays its stroke again when its raster is remade (a resize, a load, a copy): a hook that is not a function of its points, seed, ink and size would then lay something else | the twelve stock tools are such functions (measured: a mark laid again lands the same pixels in 24 of 24 cases, the spray's random source included, since the seed is kept). A person's tool that reads a clock or a global is not: its kept mark changes when resized. Never on a drawing: a drawing takes the picture the stroke made. `paint.md`'s section on a tool's hooks says so in P7 |
| P6 changes what a half-transparent stroke leaves: a reference or an assertion that pins it moves | within a rounding: 1 level of 255 on SWCanvas where a half-transparent stroke overlaps itself, 1 to 3 levels for every half-transparent ink on the native page (measured, Appendix B.1). The census (Appendix B.8) found one half-transparent stroke in the suite and a scan of the sources one more ink handed to a verb; both tests state their pixels as layers within a level and take no screenshot. The oracle's `--from-p6` bounds the change at 3 levels and holds every opaque stroke exactly, on a scaled drawing too; anything larger is a finding about the taking (`_paintImage` at a scale of 1 and 1 must be a copy, pixel for pixel) |
| P5b: a writer of the painting that does not say so leaves the drawing showing its old picture | the writers are the places the drawing calls `_changed()` on itself (four at the plan's commit) and the making of its front buffer; the observer (`shown-truth-prelude.js`, Appendix B.9) compares the kept buffer with a fresh redraw at every paint the rule would keep, over the whole suite, before the edit and after it, and is proven to see a missing writer (the undo's swap left out: 8 stale paints in three tests); the suite passes with the rule planted into the page; P5b's new test reads what the drawing SHOWS after an undo, a redo, a clear and a size change |
| A mark is its drawing's child for the length of a stroke: something walks the drawing's children then | the drawing's layout lets it ride (§4.6); no hit test reaches it (the hand owns the gesture); a save and a copy leave it out (§4.2, the serialization rig's new expectation); no test was found reading a drawing's `children` with the button down; `fg vmtruth` alone at P6 |
| What a first paint sets (painted, the grid, the page's ratio) is set at a first stroke's release, no longer at its first lay | between the press and the release of a first stroke the drawing reads as never painted, which is true; guards: `SystemTest_macroADrawingOutOfAnyPageKeepsItsStrokes`, the two cancelled-stroke tests, `SystemTest_macroDrawingKeepsItsPixelsWhenItsWindowResizes` |
| On a drawing the picker, `stamp`, `paintContext` and the pending text's commit as a stroke opens were not prototyped through a mark | they are step (c) of P6, after the stroke tools are green; guards: `SystemTest_macroPaintVocabularyReachesEveryVerb` (its (c) and (g) assert one undo step for a whole-drawing paint and for a stamp), the picker's and the pending-stamp tests of `paint.md` §11. The fill through a mark IS prototyped, and held by the strokes oracle's four fill cases |
| A Maker page keeps a record per child (its place as a share of the page): the open mark and the feedback widget come and go as children | the record must go with the child; measured clean in the prototype (0 errors, a copy leaves the feedback out); `fg vmtruth` at P7, followers on the new tests |
| The sweep of 60+ test directories corrupts a macro source | a script with anchored patterns, its whole diff read, `fg lint`, then the suite |
| New members on `PanelWdgt` / `WorldWdgt` / `Widget` move inspector pictures in unrelated tests | `fg recapture-inspector` in the unit that adds them; look at a sample |
| WebKit and the native page were not all measured | the gauntlet's `webkit` and `finger` legs at each run's close; `fg apps` and `fg homepage` boot the native page |
| A lazy part: the person holds a tool whose class is not loaded yet | `classNamed` answers none → an empty hand until the part is in; a toolbox exists only once `authoring` is loaded; say so in `User`'s comment |

## 8. Verification

- Build + suite + rigs: `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1`
  in the background; read `/tmp/fg-presuite.verdict` when notified.
- One test: `cd Fizzygum-tests && node scripts/run-macro-test-headless.js SystemTest_<name> [--dpr=2]
  [--pointer=finger] [--drive=script]`. Its pictures: `fg diffpage <name>`.
- Which tests a change can reach: `fg whoruns <Class.method>` (a prediction, not a verdict).
- Legs run alone where a unit says so: `fg vmtruth`, `fg finger`, `fg suite --drive=script`, `fg menusweep`,
  `fg pinsweep`, `fg recapture-inspector`. There is no `fg serialization`: the two serialization rigs run as the
  presuite's `serialization` leg, or by hand (`cd Fizzygum-tests && node scripts/serialization-roundtrip-headless.js`,
  then `node scripts/serialization-file-roundtrip-headless.js`).
- A run's close: `fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the background (about 50 minutes; status every
  5 minutes, not every turn).
- **The strokes oracle, after every unit that touches a drawing** (P1 to P6, P5b among them, and P9):
  `cd Fizzygum-tests && node .scratch/marks-as-widgets/strokes-oracle.js compare sw@1 sw@2 native@1 native@2`
  (about a minute and a half a configuration; run it alone, never beside another browser rig). It replays 30 real
  strokes on a drawing (nine stroke tools, an opaque and a half-transparent ink, a drawing at its own size and
  shown scaled, a stroke that leaves the drawing, four fills) and compares the painting, the screen during the
  stroke and the screen at rest with what P0 recorded.
  - Run A: expected `STROKES ORACLE OK`, 0 moved, after P1, P2, P3 and P4. After
    P3 on the NATIVE page only, the scaled cases may differ at rest and in an ellipse's preview by anti-aliased
    edge pixels (Appendix B.5): look at them once, then record the native configurations again. After P5 the
    leaving pencil stroke changes (D12; a leaving stroke is reported apart and never fails the run; the leaving
    ellipse does not change, a shape being drawn from its two ends) and nothing else: look at
    it, then `record` again on all four configurations, so that the record every later unit is compared with
    is Run A's and holds the leaving strokes too. After P5b: `STROKES ORACLE OK`, 0 moved (it changes how
    often a drawing redraws what it shows, never what it shows).
  - From P6 on: `compare --from-p6` with the same tags. Every opaque ink is held exactly as before in its
    painting and at rest, on the drawing at its own size and on the scaled one, and at the drawing's own size
    during the stroke too. What P6 moves is reported apart, its pictures written beside the recorded ones
    (`*.now.png`), and does not fail the run: a half-transparent ink, within 3 levels of 255 (the painting,
    the screen at rest and, for a brush or a fill, the screen during the stroke); and the screen during a
    brush's stroke or a fill on the drawing shown scaled, by any difference (the pixels along the ink's
    edge). Look at those pictures once (the prototype's are in `review.html`), then run `record --from-p6`
    with the same tags: it keeps what P6 moved (`<name>-mid.p6.png`, `<name>-after.p6.png`, the paintings in
    `<tag>.p6.json`) and nothing else, and from then on `compare --from-p6` holds everything exactly.
    Expected after P6 (Appendix B.7): 0 moved, 0 leaving strokes changed (the record is Run A's). Reported
    apart at rest: 5 cases a SWCanvas configuration (the pencil, the toothpaste and the line in the
    half-transparent ink, and the pencil and the toothpaste in it on the scaled drawing: 1 level) and 13 a
    native one (every half-transparent case at the drawing's own size but the eraser's, nine, and the four
    on the scaled drawing: 1 to 3 levels). During the stroke: 8 a SWCanvas configuration (the half-transparent
    pencil and toothpaste by 1 level; the pencil, the toothpaste and the fill on the scaled drawing in both
    inks) and 10 a native one (those, and the spray and the fill in the half-transparent ink by 1 level).
  - It covers what the suite's references do not: half-transparent inks, a scaled drawing, the native page.
  - Its own proof, on the build this plan was measured on: Appendix B.7.
- The prototype (`proto-identity.js` and the other `proto-*.js` drivers) compares the design against the glass on
  the build as it stood at the cited commits. It names `ToolbarWdgt.holderOfDrawingPieceFor`, `PaintTool` and
  `CanvasGlassTopWdgt`, so it stops working when P1 lands (its stroke host asks the climb on `ToolbarWdgt`): it is
  the evidence for the design, not a gate of the execution.

## 9. Expected reference changes, in one place

Run A: class names drawn in code and inspector windows (P2); context menus and hierarchy views over a drawing
(P5); strokes leaving a drawing, if any test has one (P5). Run B: at P5b none but an inspector picture that
lists a drawing's members, if one does, and the one picture of its new test; at P5c the shots of a tool
class's member list with Inherited on (shorter), named in the unit before it runs; at P6 none (a picture of a
half-transparent
ink on a drawing would move within 3 levels, and the census found no test that takes one; no test strokes on
a drawing shown scaled), and the one new picture of the unit's new test; then new tests only.
Run C: every picture of a Draw toolbox (P10, one cell more); inspector pictures of panels and the world (P11).
Anything else that moves is a finding.

## 10. Rejected alternatives (do not re-attempt)

- **A glass over every surface** (a transparent widget on each slide page and on the desktop). It doubles a
  screen-sized raster per surface, puts a widget in every hit path, and answers "what is paper" by z-order
  instead of by a rule. The census shows the rule is simple without it.
- **A mark at its surface's box for the whole stroke, cut at the release** (the first prototype's sheet). Every
  move then repaints the surface's whole box: on the SWCanvas page at ratio 2, 37.5 ms a move on the desktop for
  a 480 × 200 pencil stroke that costs 8.3 on a drawing, and 15.9 on a screen-sized Slides page against 4.4
  (Appendix B.2). The owner's expectation decided it: the same ellipse at the same size costs the same wherever
  it is drawn. The kept mark is the same either way.
- **A mark whose bounds change at every move.** A Maker page records each child's place at every `setBounds`.
  The box grows a chunk at a time instead (§4.2).
- **Feedback as a paint-time highlight record** (`Highlight`, painted by the window over its subtree). Its damage
  is the painter's whole box at every move, and the desktop paints its own records UNDER its children
  (`WorldWdgt.paintIntoAreaOrBlitFromBackBuffer`), so an outline would hide behind a widget that is paper.
- **Feedback as a child of the world** (like the charging ring). It would show over a window that covers the
  drawing, would not turn with a turned slide, and would need clipping by hand at the drawing's edge.
- **Feedback on the open mark's own raster** (the prototype's first shape). A tool that lays ink and shows a
  preview in the same move would wipe its own ink; and a hover needs a carrier when no stroke is open.
- **A fresh mark instance per hover move** (what the glass does today with its plain tool object, and what the
  prototype does). A widget registers itself and takes its class's next instance number when constructed: made
  per hover, at the per-cycle re-sync, the numbers would depend on how many cycles the pointer rested, which is
  load, not input (`Fizzygum-tests/DETERMINISM.md`). One instance per stay, destroyed on leaving (§4.3). The
  fallback if that lifecycle proves troublesome: ask `hovered` of a receiver made with
  `Object.create toolClass.prototype` (no constructor, so no registration and no number), as the deserializer
  makes an instance; take it to the owner first.
- **On a drawing, the mark laying straight into the painting as the stroke goes, standing in no tree** (this
  plan's first D15, and Run A's intermediate state). It keeps every pixel at every moment today's (Appendix
  B.6), and that is all it buys. It costs a second way to lay (a branch in the mark's funnel on the kind of
  surface), a second way to cancel (`cancelStep` and the first-paint state it gives back), a second home for the
  fill and the picker, and a move that repaints the whole drawing (96 ms a move on a screen-sized drawing where
  the mark's box costs 13). The owner's ruling: "a special case and asymmetrical, the type of thing ideally we'd
  avoid in Fizzygum".
- **A drawing taking the mark's picture AS IT SHOWS, by its stamp verb** (`stampPictureOf mark`: the mark's
  raster at the screen's pixels on every surface, the picture resampled to the drawing's grid where the
  drawing shows scaled). The simplest to write, and what this plan held for a few hours. At a drawing's own
  size it is exact, as the design is. On a drawing shown scaled it is wrong, not only soft (Appendix B.1;
  pictures in `review.html`): a stroke lands softer and up to a pixel off; a FILL leaves a fringe of the old
  colour along its edge and a halo outside it on SWCanvas, and on the native page lets the old colour show
  through its whole area in stripes (its rows, laid at fractions of a screen pixel, are anti-aliased at every
  seam); and the stroke visibly changes at the release, when the sharp mark is replaced by its resampled
  copy. The cause is one: the mark's pixels are not the drawing's. The design removes the cause.
- **A drawing having the mark lay its stroke AGAIN into the painting** (`layStrokeOn`: the mark's funnel aimed,
  for one replay, at the drawing's own context). Exact: the painting is today's in 24 of 24 cases on all four
  configurations, the fills included (Appendix B.1, B.7). Rejected for what it is, and for what it costs. It
  is the special case again, moved to the release: the mark's tool paints on something that is not the mark,
  through a second target in the funnel that exists for a drawing alone; what the mark showed is thrown away
  and something else lands (each dab composited, where the mark showed the whole stroke composited once). And
  the stroke is laid twice, the second time in one cycle at the pen's lift: 2 to 3 ms a move for the
  toothpaste, so a 60-move stroke adds 120 to 220 ms on SWCanvas and about 100 ms on the native page, a tenth
  to a fifth of the time it took to draw (Appendix B.2).
- **A mix: the stamp where the drawing shows at its own size, the stroke laid again where it shows scaled.**
  Exact paintings on a scaled drawing and no pause in a Draw window, at the price of both mechanisms and a
  fork between them inside `takeAsPaint`; and between a fill's press and its release on a scaled drawing the
  mark still shows the stripes above.
- **Device-pixel grid off a drawing** (D5): pictures show pens at half size at ratio 2.
- **Keeping `PaintTool` as a plain object and wrapping it in a widget** (an adapter, which is what the prototype
  does to avoid source changes). Two objects per stroke and two class families for one idea: this is the shape
  the owner's "approach 3" rejects.
- **The filled rectangle tool making a `RectangleWdgt`.** Its pixels are not the tool's, and "any widget class
  drawn out by its box" is a different piece of work (BACKLOG).

## 11. Follow-ons → `docs/BACKLOG.md` lines (written in P12, each pointing here)

- Damage for part of a widget: a move repaints its mark's whole box. With it a mark that is itself large costs
  by what a move lays (a pencil across 1400 × 500: 14.8 ms a move on SWCanvas at ratio 2).
- A WIDGET dropped on a drawing shown scaled lands resampled, today and after this plan (its picture is taken
  at the screen's pixels and scaled to the drawing's grid). A mark does not: its raster is at the grid. If the
  softness of a dropped widget matters: the stamp asks the widget to paint itself at the drawing's scale.
  `Widget.fullImage` takes no scale today (it makes its canvas at the extent times the pixel ratio).
- Any widget class drawn out by its box with a drag (creators as tools; `RectangleWdgt` as the filled rectangle).
- Toolbars for the Slides and Dashboards apps (the toolbox, the pointer, the swatches).
- `stamp` where the mark is kept (a picture in a mark's record).
- The owner's shorter class names (D11), if wanted.
- A slider's knob as paper under a tool; desktop icons not paper (D9), if wanted.

### Filed on the way

Each open item here has its line in `docs/BACKLOG.md` under this plan's heading, its bold title this heading's; a
closed one is in this plan's BACKLOG ledger.

#### A person's paint tool whose `hovered` hook throws freezes the world

Found by P3's Review A (its B3), read in the code, not run. The world cycle's hover re-sync
(`WorldWdgt.doOneCycle` → `ActivePointerWdgt.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`, after
the layout flush) runs every `hoverMoved` outside any catch, and a drawing's glass hands its hover to the tool's
`hovered` hook (`MarkWdgt.hoverAt`). A tool a person made ("Make my own") whose `hovered` throws therefore throws out
of `doOneCycle` while the pointer rests on the drawing, and `animloop` asks for no further frame: the world stops,
with no error log. It did before this plan too (the glass's `hoverMoved` called the tool the same way). A press,
a move and a release are caught (`_playQueuedEvents`: INPUT_ERROR, a soft reset); the re-sync is the one hover path
that is not. Shape to weigh: the re-sync's handlers are a person's code as much as an event's, so the station could
catch as the step station does (`WorldWdgt._stepWidget`: banned and reported). P3's own station, the feedback's
reconcile, catches its throw as a paint error (`notePaintError`). Severity medium: a person's mistake ends the world's
loop, unsaved work stranded.
Since P5 the hook has one seat: the hand asks it, and makes the hover's mark (`new` of the tool class, whose
constructor a person writes too), in one method outside any catch, `ActivePointerWdgt._showTheToolInReach`, run at
every dispatch of the pointer's position, the per-cycle re-sync's included (P5's Review A, B1). A catch there, as the
feedback's reconcile catches, is the whole fix.

#### A loaded drawing keeps no picture until its first change

Found by P5b's Review A; left as it is by the owner on 2026-12-20. A painted drawing restored from a file gets its
saved pixels at its `$Canvas` record's decode, after the restore hands it over, and nothing tells the drawing the
decode landed; so a restored drawing keeps no buffer (`StretchableCanvasWdgt._paintingMayStillArrive`) and draws its
painting at every paint until its painting first changes: correct, and as costly as every drawing was before P5b.
Shape to weigh: the load already waits for every decode (`Deserializer`'s `whenReady`) and then repaints what it
placed (`FileLoading.loadWidgetEnvelope`'s tail, `widget._fullChanged?()`, a cross-invalidation the gate sanctions
because no receiver-side verb exists; `WorldWdgt`'s snapshot load repaints itself). A receiver-side verb the two
tails call on what they restored ("your restored pixels have arrived"), which a drawing answers by keeping its
picture again, would give a loaded drawing the kept picture from its first paint, and would retire that sanctioned
exception. A new mechanism, so not this plan's. Severity low: it matters only for a loaded drawing shown scaled, with
something moving over it before anyone paints on it.

#### A tool class removed in the code browser stays held

Found by P5c's Review A (its B1), read in the code, not run; it predates this plan. A tool made here goes two ways:
its cell's "Remove this tool" (`PaintToolButtonWdgt.removeThisTool`), which then hands every holder of it the class
it was made from (`User.everyHolderOfTheToolHolds`), and the code browser's Remove on its class
(`ObjectListWdgt.removeChosenClass` → `PackageRef.removeClass`), which hands no holder anything: a window or the
person holding the class keeps its name, and a press on its drawings finds no tool of that name and lays nothing.
The next "Make my own" from the same stock tool takes the freed name (`MarkWdgt.aNameAToolMadeFromCanTake`), and
that holder then holds the new class without being asked. P5c lets a removal pass while the pointer rests on a
drawing using the class, so the path is easier to walk. Shape to weigh: the holders' re-arm belongs to the removal
of ANY tool class, whichever door removes it, so to `PackageRef.removeClass`'s step or to a holder that reads its
held name again at a code change; meta-tools names no authoring class, so the step would ask the removed class
something generic. Severity low to medium: dev mode, a person's own tool, a drawing that stops painting without a
word. The owner, 2026-12-20: fixed in this plan, as P5c's follow-up (§6 P5c). **Landed 2026-12-20** as that
follow-up: `PackageRef.removeClass`, once its refusal passes and before anything of the class goes, asks the class
`beforeBeingRemoved?()`, which `MarkWdgt` answers for every tool class (`User.everyHolderOfTheToolHolds` with the
class's own name and its superclass's); the cell's row no longer re-arms on its own.

#### A stroke's step keeps the whole painting

Found by P6's two reviews (Review A B1, Review B A6) and measured then
(`Fizzygum-tests/.scratch/marks-as-widgets/p6/release-parts.js`, a 1900 × 860 drawing, the median of seven). A step keeps its "before" as the whole painting
(`StretchableCanvasWdgt.beginStep` → `_wholePainting`) and cuts it to the box painted at `endStep`. Before P6 a
stroke's step opened at the press, so the press paid that read; since P6 the release does (`takeAsPaint`). The read
is 23 ms at ratio 2 on SWCanvas and on native, and 6 to 10 ms at ratio 1. With the drawing's one re-show (69 ms on
SWCanvas at ratio 2, 2 ms on native), which every pressed move paid before P6, it makes the release of a stroke on a
large drawing about 104 ms on SWCanvas and 35 ms on native at ratio 2, while the whole stroke is 3 to 5 times
cheaper. The read follows the drawing's size, not the stroke's. Shape to weigh: at a take and at a stamp the step's
box is known before it opens (`MarkWdgt.strokeLaidBox`, `boxOfImage`), so a `beginStep` told its box could keep only
that box; a program's step (`getContextForPainting` between `beginStep` and `endStep`), whose box is known only at
its end, keeps the whole. This changes how a step keeps its pixels, which is older than this plan, so it is offered
to the owner, not done. Severity low to medium: a hitch at the pen's lift on a large drawing, on the SWCanvas page
above all. The owner, 2026-12-20: fixed in this plan, as P6's follow-up (§6 P6): a step at a take and at a stamp
keeps only the box it is told; a program's step keeps the whole. **Landed 2026-12-21** as that follow-up. As built,
the history's records are the same size
as before (a step always recorded only the box painted); what shrank is the read when the step opens.

#### The pen's outline can vanish over a widget of its own colour

Found at P7, seen on a slide. The pen's outline is drawn in the colour it has always had on a drawing, so over a
widget of that colour on a slide (a blue widget) it does not show. Predates this plan in kind (a drawing in that
colour hid it too); P7 makes it more likely, since an outline now stands over pages holding coloured widgets.
Shape to weigh: an outline that carries its own contrast (two tones, or one chosen against what it covers). Filed
by the owner on 2026-12-21, not this plan's. Severity low.

#### A cache of what code computes stays stale after a code edit

Found at P9 (Review A: the wallpaper's patterns, kept per name and pixel ratio, survived an edit of their tile's
code; fixed in P9 by `Wallpaper.forgetPatternsMade`, called from `WorldWdgt.noteCodeChanged`). The third time this
plan met the kind: a drawing's shown picture at P5b (its code-change follow-up) and a kept mark's raster at P8
(`MarkWdgt._codeChangedNoSettle`). Today a cache joins a code edit by hand, in one of two places:
`WorldWdgt.noteCodeChanged`'s list (the six text caches, the immutable back buffers, the wallpaper's patterns) or a
class's own `_codeChangedNoSettle` (seven classes); nothing makes a new cache join either. Live when filed: the four
gradient icon appearances keep the gradient their first paint built (`VaporwaveSunIconAppearance.sunGradient`,
`VaporwaveBackgroundIconAppearance.backgroundGradient`, `ColorPalettePatchProgrammingIconAppearance.colorGradient`,
`GrayscalePalettePatchProgrammingIconAppearance.grayscaleGradient`), so an edit of their colours shows only after a
reload. The owner's ruling, 2026-12-21: handled uniformly, as its own small arc after Run B closes, not in this
plan: ONE code version the world steps at each code change, every cache of what code computed stamped with the
version it was filled at and filled again when it moved (the shape the world's geometry, structure and visibility
caches already have: `WorldWdgt.geometryVersion` and its two siblings), and a build check that fails on a new
lazily built cache of computed values that is not stamped (it must tell such a cache from a field holding a
widget's own state). Severity medium: every cache a person's live edit can reach.

#### A fill can still keep a placeholder past its first chunk

Found at P9 (Review A, B1; worker 5). A press whose stroke reads its surface waits while letters are not in, asked of
a trial of the read its stroke begins with (`MarkWdgt.pressWouldReadColdText`: the chunk the pressed grid pixel lies
in), so a text put down in the step of the press asks for its letters before the press goes through. A FILL reads on
past its first chunk as its region grows (`_floodGrowingFrom`); a text put down in the press's own step out there,
never painted yet, is drawn cold by that later read, and the kept fill keeps its placeholder's edge. Reach: a
program that puts a text down and fills in one step, or a person whose frame is longer than the text's creation and
the fill's press together. A trial of the whole surface would close it at a cost that follows the surface's size, not
the fill's; the shapes that would not are a read that notes letters it drew cold and lays the fill again once they
land, or a text that asks for its letters when it is made. Severity low.

#### The size tools change nothing seen on a text box

Found at P9's research for the slide note (by reading). The size tools step a text box's set size
(`IncreaseFontSizeButtonWdgt`), which a box fitting its letters (SCALEUP and SCALEDOWN) ignores, so a press of them
shows nothing: on a slide's text box, and since P9's follow-up on the text tool's text once its first edit ends (the
owner accepted that on 2026-12-22, this item kept open). Severity low to medium: a person editing a slide meets it.
The item's other half, a giant caret in an emptied text box, is fixed by that follow-up (an empty text shows the
largest size whose one line fits its box) and held by `SystemTest_macroTextToolLeavesATextOffADrawing` (h) and (10).

#### An undo subject whose canUndo or canRedo throws freezes the world

Found by P11's Review A (its B5), read in the code, not run. Since P11 the world's per-cycle look at where the editor
focus stands (`WorldWdgt._keepEditingOnScreenNoSettle`) also reads what the undo subject (`undoSubject`) answers to
`canUndo` and `canRedo`, every cycle, outside any catch: it is how a surface's undo answers reach the Undo and Redo
cells, since a surface tells nothing. Every panel answers them (`PanelWdgt`), so a person's class that overrides one,
or an edit of one in the code browser, that throws ends `doOneCycle` and `animloop` with it: the world stops, with no
error log. The same class and shape as the `hovered` hook's above; the same fix would serve both (the station catches
a person's code as the step station does). Severity medium: a person's mistake ends the world's loop.

#### An undone mark dragged back by hand out of the bin is stuck

Found by P11's Review A (its B3), read in the code, not run. A surface's undo puts its mark in the bin and keeps it
for redo while it RESTS there (`MarkHistory._rests`). A person who opens the bin and drags the mark back onto its
surface takes it out of storage: it is no longer to redo (it does not rest), and it is not in the undo list (the
undo moved it out), so neither key reaches it until the next mark kept there drops the redo list. Cmd+Z then takes an
older mark instead. One shape to weigh: a mark of the redo list found standing on its surface again goes back to the
undo list. Severity low.

## 12. References

- `docs/architecture/paint.md`, `toolbars.md`, `input-and-gestures.md`, `widget-authoring-guidelines.md`,
  `serialization-duplication-reference.md`, `lint-and-static-checks.md`, `words.md`.
- `docs/plans/paint-app-plan.md` (the open paint plan), `docs/archive/` (paint tools as classes; the highlights
  paint-time records plan: why highlights are not widgets; hit shapes; drag meanings), `docs/BACKLOG.md` (the
  paint section).
- `docs/specs/drag-embed-interaction-spec.md` §11–12 (the declared, reconciled ephemerals this plan's feedback
  reuses).
- The prototype: `docs/archive/marks-as-widgets/prototype/` (README first).

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The closed items this plan closed, moved VERBATIM from `docs/BACKLOG.md` as each closed, ticked, with what closed it
after the item and the section it was filed under.

- [x] **A program reaches a drawing's strokes through its paint surface** — `drawing.paintSurface().strokeThrough points`, `holdTool`, `holdPenSizeStep` (paint-tools-as-classes U4) — OWNER-PENDING: or the drawing answering them itself, beside `clear` and `drawingPixels`? (§9.2 Q8) — low.
  Filed under `plans/paint-app-plan.md`. CLOSED by P5 (2026-12-20): the glass is gone, and the drawing answers the
  three calls itself (`StretchableCanvasWdgt.strokeThrough`, `holdTool`, `holdPenSizeStep`, each marked
  `# scripting API`), beside `clear` and `drawingPixels`; `paintSurface` is deleted.
- [x] **A finger held on a drawing with a tool in hand lays the press dot, then opens the drawing's menu** — a stroke opens at its press, and a hold that opens a menu ends its press normally (U2) — OWNER-PENDING: keep the dot, take it back when the menu opens, or wait for a move or a lift? — reachable, low.
  Filed by U2's preparation, from the pointer's contract (`ActivePointerWdgt`'s header: a hold that opens a menu ends
  its press normally, `pressEnded` at the release; `pressCancelled` comes at a scroll, a lift, an abort, a close).
  OWNER-PENDING (what a person feels). A stroke opens at its press and the stock tools lay a dot there (§4.4: a tap
  paints a dot), so a finger held on a drawing with the pencil in hand leaves the dot under it, then the drawing's menu
  opens ("Canvas size…", the user-mode opener). A mouse's right-click lays nothing. Landed: the dot stays (the two rules
  as written). The other answers: the hold takes its dot back when the menu opens (the pointer's ending contract would
  read a hold that opens a menu as a cancelled press), or a tool's first dot waits for the finger to move or lift.
  Filed under `plans/paint-app-plan.md`. CLOSED by P5 (2026-12-20): a primary press with a tool in reach is the
  tool's stroke, which the hand lays and books on no widget, so a finger's hold lays the stroke's dot and opens no
  menu, and a mouse's right-click still opens it (`SystemTest_macroEveryPressIsToldItsEnding`, (f)); to open the
  drawing's menu by finger, the tool in hand is put down first. Shown on the loop's review page for the owner's
  second look.
- [x] **A tool class removed in the code browser stays held** — only the cell's "Remove this tool" re-arms the holders; the browser's Remove leaves them naming a class gone, and the next "Make my own" reuses the name. Low–medium
  Filed under this plan's §11, "Filed on the way". CLOSED by P5c's follow-up (2026-12-20): `PackageRef.removeClass`,
  once its refusal passes, asks the class `beforeBeingRemoved?()`, which `MarkWdgt` answers for every tool class
  (`User.everyHolderOfTheToolHolds`), so every door that removes a tool class gives its holders the class it was made
  from (`SystemTest_macroAToolRemovedInTheCodeBrowserFallsBackToItsOriginal`).
- [x] **A tool class removed by the code browser's own Remove leaves its holders empty** — "Remove this tool" gives every holder the class it was made from; the browser's Remove of the same class does not, so a hand holding it names no class (paint-tools-as-classes §9.2 Q2) — reachable, low.
  Filed under `plans/paint-app-plan.md`. CLOSED by P5c's follow-up (2026-12-20), with this plan's "A tool class
  removed in the code browser stays held": every removal of a tool class, by any door, gives its holders the class it
  was made from (`MarkWdgt.beforeBeingRemoved`, `SystemTest_macroAToolRemovedInTheCodeBrowserFallsBackToItsOriginal`).
- [x] **A stroke's step keeps the whole painting** — the release of a stroke on a large drawing reads the whole painting for Undo (23 ms at ratio 2), where the take knows the box the stroke laid; a step told its box could keep only that. The owner: yes, as P6's follow-up (plan §6 P6). Low to medium
  Filed under this plan's §11, "Filed on the way". CLOSED by P6's follow-up (2026-12-21): a step at a take and at a
  stamp keeps only the box it is told (`StretchableCanvasWdgt.beginStep box`, `_paintingPixelsUnder`), read in one
  go; a clear and a program's step keep the whole.
- [x] **Every press on a drawing reads its whole painting back** — `beginStep` copies it (`_wholePainting`), a painting made without `willReadFrequently`: native Chrome warns, and a 2000 × 2000 drawing at dpr 2 copies 64 MB per press — measure, then keep only what a step can touch — reachable, low.
  Filed under `plans/paint-app-plan.md`. CLOSED by P6 and its follow-up (2026-12-21): a press opens no step, and a
  stroke's release and a stamp keep only the box they are told (`beginStep box`); a clear and a program's step still
  read the whole painting, and the painting is still made without the hint: the line that stays open, "A drawing's
  painting is read back without `willReadFrequently`".

## Appendix A. The prototype's hosted press, as measured

`prototype/proto-page.js`, `Proto.install`: the wrappers of `processPointerDown`, `processPointerMove`,
`processPointerUp`, `processPointerCancel`, `_dispatchEventsFollowingMouseMove` and `strokeMeansMouseDrag`.
§4.3 is that code moved into the methods it wraps, plus the focus at the release. Read the file beside §4.3 when
writing P5; where they differ, §4.3 is the design and the file is the evidence. The prototype's options
(`window.Proto`): `enabled` (the hand lays strokes), `feedbackAsWidget` (§4.5: `declareFeedback`,
`reconcileFeedback`, `hover`), `sheetGrows` with `sheetChunk` (D16: the mark's box grows with its stroke, on
every surface; the drivers turn it on with `SHEET_GROWS=1`, `proto-identity.js` with `GROWS=1`), `landBy` (how a
drawing takes a mark, `Proto.land`: `'pixels'` is D17, the mark's raster at the drawing's grid, shown stretched
where the drawing shows scaled (`showsGridRasterStretched`, `_growGridRasterToHold`) and laid pixel for pixel;
`'stamp'`, the mark's picture as it shows taken by the drawing's stamp verb, `'relay'`, the stroke laid again
into the painting, and `'picture'`, the stamp at the drawing's own size and the stroke laid again on a scaled
one, are §10's three rejected ways; `proto-identity.js` reads `LAND=`), `fillThroughTheMark` (§4.8: on a drawing too the fill is a mark's, `fillThrough`), `straightOnDrawings`
(Run A's variant: `Proto.begin` opens the drawing's step and the mark's tool lays through the drawing's own
funnel; `Proto.close` ends the step and destroys the mark), `gridOffADrawing` (`'logical'` is D5),
`thicknessFollowsBox` (D6), `hitSlack` (D8). The design of this plan is `enabled`, `feedbackAsWidget`,
`sheetGrows`, `landBy: 'pixels'` and `fillThroughTheMark` on, `straightOnDrawings` off. Run A's state is
`enabled`, `feedbackAsWidget` and `straightOnDrawings`.

## Appendix B. Measurements (2026-12-19, build of 2026-12-16)

**B.1 Identity on a drawing: the design.** The same real stroke through the glass (as built) and through the
design: the hand lays it, a mark stands over the drawing with its ink at the drawing's own pixels and its box
grown to the stroke, the drawing lays the mark's raster into its painting pixel for pixel at the release,
feedback shows on the feedback widget (`GROWS=1 FEEDBACK=widget LAND=pixels node proto-identity.js sw@1 sw@2
native@1 native@2`; `LAND=stamp`, `LAND=relay` and `LAND=picture` for the three rejected ways of taking the
mark, §10).
Cases per configuration: 9 tools × 2 inks at the drawing's own size; pencil, toothpaste, ellipse × 2 inks on a
drawing of grid 400 × 300 shown 548 × 411; pencil and ellipse leaving the drawing. Of the 24 that stay inside,
the cases identical to as built at each moment:

| configuration | the mark is taken by | the painting | the screen at rest | the screen during the stroke |
|---|---|---|---|---|
| sw@1 | its raster, at the drawing's pixels, laid pixel for pixel (D17) | 19 of 24 | 19 | 18 |
| sw@2 | its raster, pixel for pixel | 19 of 24 | 19 | 18 |
| native@1 | its raster, pixel for pixel | 13 of 24 | 11 | 15 |
| native@2 | its raster, pixel for pixel | 13 of 24 | 11 | 15 |
| sw@1 | the drawing's stamp of its picture as it shows (rejected) | 15 of 24 | 15 | 18 |
| sw@2 | the drawing's stamp of its picture | 15 of 24 | 15 | 18 |
| native@1 | the drawing's stamp of its picture | 10 of 24 | 10 | 15 |
| native@2 | the drawing's stamp of its picture | 10 of 24 | 10 | 15 |
| sw@1 | its stroke laid again into the painting (rejected) | 24 of 24 | 24 | 18 |
| sw@2 | its stroke laid again | 24 of 24 | 24 | 18 |
| native@1 | its stroke laid again | 24 of 24 | 20 | 15 |
| native@2 | its stroke laid again | 24 of 24 | 20 | 15 |
| sw@1 | the stamp at the drawing's own size, the stroke laid again on the scaled drawing (rejected) | 21 of 24 | 21 | 18 |
| sw@2 | the same | 21 of 24 | 21 | 18 |
| native@1 | the same | 16 of 24 | 12 | 15 |
| native@2 | the same | 16 of 24 | 12 | 15 |

The raster laid pixel for pixel (the design). Every opaque ink lands today's painting, at the drawing's own
size and on the scaled drawing, on all four configurations. The paintings that differ are all in the
half-transparent ink. On SWCanvas: the pencil (856 pixels at ratio 1, 3424 at ratio 2), the toothpaste (499,
1996) and the line (564, 2256) at the drawing's own size, and the pencil (741, 2964) and the toothpaste (399,
1596) on the scaled drawing, each by 1 level of 255. On the native page: at the drawing's own size those
three (by 3, 2 and 3 levels) and the spray, the rectangle, the ellipse, the filled rectangle and the filled
ellipse, each by 1 level; on the scaled drawing the pencil and the toothpaste by 3 and the ellipse by 1. The
eraser's is identical everywhere. At rest on the native page the two opaque brush cases on the scaled drawing
also differ, in 27 to 363 pixels: the pen outline's anti-aliasing, B.5's counts exactly, nothing of the
stroke.

During the stroke. At the drawing's own size the open mark is the same in all four ways: on SWCanvas the
pencil and the toothpaste in a half-transparent ink differ by 1 level of 255 (856 and 502 pixels at ratio 1,
3424 and 2008 at ratio 2); on the native page the half-transparent pencil, toothpaste and spray by up to 3
levels. On the scaled drawing, with the design: the pencil differs in 813 pixels (opaque) and 2831
(half-transparent) at sw@1, by up to 35 levels, and the toothpaste in 711 and 1768, by up to 43 (1401 to 9132
pixels at sw@2, up to 53 levels; 1686 to 40415 on the native page, up to 54): the pixels along the ink's edge,
where the mark's raster, stretched apart from the painting under it, blends differently from ink laid in the
painting and stretched with it. With the three rejected ways the open mark is at the screen's pixels there,
and differs in 2533 to 14790 pixels by up to 143 levels (pencil) and 10572 to 26420 by up to 169 (toothpaste).
The ellipse on the scaled drawing is identical on SWCanvas (a shape's drag shows feedback alone); on the
native page its preview differs in 2 to 134 pixels by 1 level.

The stamp of the picture as it shows (rejected). At the drawing's own size its paintings are the design's
(there the two are the same act: a drawing pixel is a screen pixel). On the scaled drawing all six cases
differ (909 to 6160 pixels at ratio 1, up to 17716 at ratio 2, by 84 to 225 levels): the mark's picture at
548 × 411 is resampled to the 400 × 300 grid, then shown stretched again; the stroke is softer, and its edge
up to a pixel off. A fill taken this way on the scaled drawing (the oracle's fill cases, `ORACLE_PROTOTYPE=stamped`):
on SWCanvas 1773 pixels of the opaque fill differ from today's at ratio 1, by up to 154 levels (a fringe of
the colour it replaced along its edge, a faint halo outside it); on the native page 36634 pixels differ, the
whole fill: the colour it replaced shows through in horizontal stripes ((191, 39, 57) to (209, 34, 40) where
the ink is (220, 30, 30)), because the fill's rows fall at fractions of a screen pixel on a raster at the
screen's pixels and are anti-aliased at every seam. Pictures: `review.html`, section 0.

The stroke laid again (rejected). Every painting identical. At rest on the native page the four scaled brush
cases differ in 27 to 363 pixels: the pen outline's anti-aliasing again.

The mix (rejected). The paintings that differ are the stamp's at the drawing's own size; every case on the
scaled drawing is identical (the stroke laid again).

The leaving pencil stroke differs from as built in all runs (191 pixels at ratio 1, 764 at ratio 2: D12); the
leaving ellipse is identical. 0 console errors in every run. A first run with the mark at the drawing's whole
box, laid again at the release, landed identical paintings in the same 24 cases on all four configurations.

**B.2 Cost.** A stroke costs by the box of what it has laid. The same strokes at the same places, 60 moves
each (a 480 × 200 zigzag for the pencil and the toothpaste, an ellipse dragged over the same box): a move's world
cycle in ms, median / 90th percentile (`proto-cost-samesize.js`).

| stroke | sw@1 | sw@2 | native@1 | native@2 |
|---|---|---|---|---|
| pencil: a Draw window's drawing (542 × 415), as built | 4.8 / 6.3 | 8.3 / 8.6 | 2 / 2.6 | 2.1 / 2.7 |
| pencil: the same drawing, the design | 4.9 / 6.3 | 8.3 / 8.9 | 2.6 / 3.3 | 3 / 3.6 |
| pencil: the desktop, the box grown with the stroke | 4.2 / 5.8 | 5.6 / 6.6 | 2.4 / 4.5 | 2.9 / 4.2 |
| pencil: the desktop, the box at the desktop's (rejected) | 12.1 / 13.4 | 37.5 / 38.2 | 2.2 / 2.6 | 3 / 3.3 |
| toothpaste: a Draw window's drawing (542 × 415), as built | 6.6 / 7 | 10 / 10.4 | 5.4 / 6.6 | 5.1 / 6.2 |
| toothpaste: the same drawing, the design | 6.2 / 6.8 | 9.7 / 10.5 | 5.5 / 6.6 | 5.3 / 6.8 |
| toothpaste: the desktop, the box grown with the stroke | 5.9 / 6.6 | 8.7 / 10.2 | 4.9 / 8.3 | 5.6 / 8.7 |
| toothpaste: the desktop, the box at the desktop's (rejected) | 14.3 / 14.8 | 41.9 / 43.1 | 3.9 / 4.2 | 5.9 / 6.1 |
| ellipse: a Draw window's drawing (542 × 415), as built | 4.4 / 5.6 | 6.2 / 8.6 | 2.5 / 2.8 | 2.7 / 3.1 |
| ellipse: the same drawing, the design | 4.7 / 5.7 | 6.4 / 8.7 | 2.4 / 2.8 | 2.6 / 2.9 |
| ellipse: the desktop, the box grown with the stroke | 3.1 / 3.9 | 4.2 / 6.1 | 1.8 / 2.2 | 1.8 / 2.2 |
| ellipse: the desktop, the box at the desktop's (rejected) | 3.4 / 4.8 | 4.5 / 7 | 2.1 / 2.7 | 2.3 / 2.8 |
| pencil across 1400 × 500 on the desktop, the box grown | 6.3 / 8.3 | 14.8 / 21.6 | 3.1 / 5.7 | 3.5 / 6.2 |
| pencil across 1400 × 500 on the desktop, the box at the desktop's (rejected) | 13.4 / 14.1 | 39.8 / 41.2 | 2.6 / 2.9 | 3.6 / 3.9 |
| pencil: a Slides page (568 × 415), the box grown | 3.7 / 4.8 | 4.3 / 5.7 | 2.6 / 6 | 2.9 / 6.5 |
| pencil: a Slides page (568 × 415), the box at the page's (rejected) | 5.4 / 6.5 | 7 / 7.8 | 3.9 / 4.5 | 4.4 / 4.9 |
| pencil: a screen-sized Slides page (1808 × 735), the box grown | 3.6 / 4.6 | 4.4 / 5.2 | 2.5 / 5.5 | 3.2 / 6.1 |
| pencil: a screen-sized Slides page (1808 × 735), the box at the page's (rejected) | 7.4 / 7.9 | 15.9 / 16.6 | 3.7 / 4.5 | 2.4 / 2.7 |

On the desktop the same stroke costs what it costs on a drawing, once the mark's box is what it has laid (D16).
An ellipse costs the same with either box: its drag moves only the feedback widget, and the shape is laid once,
at the release. A mark that is itself large costs by its own box, growing as it goes (the 1400 × 500 rows). On
the native page a growth is the one costly move (the 90th percentiles of the grown rows).

The mark kept is the same with the box grown and with the box at the surface's: the same box and the same
pixels in every pair of this run on SWCanvas at both ratios (opaque and half-transparent ink), and for the
pencil, the toothpaste, the spray and the eraser in a half-transparent ink, by a call and by the mouse
(`probe-grow-diff.js`). On the native page: the same in an opaque ink and whenever the stroke is made by one
call; drawn by the mouse in a half-transparent ink, up to 2 levels of 255 apart (not investigated further:
native only, no reference is native). The picture drivers run again with the grown box (`SHEET_GROWS=1
OUT_DIR=out-grown`, `proto-pictures.js` and `proto-feedback.js` on `sw@1` and `sw@2`, then `cmp-dirs.js`): of 54
pictures 48 are identical and 6 differ only inside the corner the desktop's clock stands in (its hands show the
wall time); the marks each scene records have the same boxes; 0 console errors.

**A stroke on a drawing, five ways, on three drawings** (`OUT_NAME=cost-drawing-pixels node
proto-cost-drawing.js sw@2 sw@1 native@2 native@1`; the same 480 × 200 strokes, 60 moves, on a fresh drawing
each time: a Draw window's drawing, a screen-sized drawing, and a drawing of grid 800 × 500 shown at
1096 × 685; ms: a move's world cycle at the median / at the 90th percentile / the release's cycle, one release
a row, so read it to about 10 ms; † the painting differs from as built):

| stroke | sw@1 | sw@2 | native@1 | native@2 |
|---|---|---|---|---|
| pencil, a Draw window (542 × 415): as built | 5 / 6.4 / 25 | 8.3 / 9 / 30.9 | 2.3 / 2.8 / 12.9 | 2 / 2.4 / 13.8 |
| pencil, a Draw window (542 × 415): Run A's variant (straight into the painting) | 5 / 6.5 / 31 | 8.3 / 9 / 41.5 | 2.1 / 2.6 / 18.3 | 2.2 / 2.5 / 15.9 |
| pencil, a Draw window (542 × 415): a mark over the drawing, its stroke laid again at the release (rejected) | 5 / 6.6 / 37.7 | 5.9 / 7.6 / 53.9 | 2.9 / 5.2 / 28.9 | 2.9 / 5.8 / 30.4 |
| pencil, a Draw window (542 × 415): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 5.2 / 6.3 / 32.1 | 5.5 / 7.2 / 37.3 | 2.8 / 5.1 / 18.5 | 2.8 / 5.4 / 22.7 |
| pencil, a Draw window (542 × 415): the design (a mark at the drawing's pixels, taken pixel for pixel) | 5.1 / 6.2 / 27.5 | 5.8 / 7.2 / 47.9 | 2.9 / 6.8 / 18 | 2.8 / 6 / 13 |
| toothpaste half-transparent, a Draw window (542 × 415): as built | 7 / 7.4 / 19.6 | 11.2 / 11.6 / 24.3 | 4 / 5.6 / 11.7 | 4 / 4.9 / 10.8 |
| toothpaste half-transparent, a Draw window (542 × 415): Run A's variant (straight into the painting) | 6.7 / 7 / 21.2 | 10.8 / 11.3 / 27.7 | 3.9 / 4.4 / 15.3 | 3.5 / 4.5 / 13.4 |
| toothpaste half-transparent, a Draw window (542 × 415): a mark over the drawing, its stroke laid again at the release (rejected) | 6.3 / 7.2 / 141.4 | 8.7 / 10.2 / 211.8 | 5.6 / 9.9 / 111.9 | 5.4 / 8.5 / 111.1 |
| toothpaste half-transparent, a Draw window (542 × 415): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 6.5 / 7.5 / 26 † | 8.5 / 10.1 / 36.5 † | 5.7 / 9.1 / 20.8 † | 5.4 / 8.4 / 18.8 † |
| toothpaste half-transparent, a Draw window (542 × 415): the design (a mark at the drawing's pixels, taken pixel for pixel) | 6.3 / 7.5 / 23.6 † | 8.6 / 10.3 / 40.8 † | 5.6 / 9.3 / 15.9 † | 5.5 / 8.5 / 14.2 † |
| ellipse, a Draw window (542 × 415): as built | 5.9 / 6.3 / 24.3 | 10.3 / 11.1 / 27.6 | 1.9 / 2.3 / 14.4 | 2.1 / 2.6 / 13.6 |
| ellipse, a Draw window (542 × 415): Run A's variant (straight into the painting) | 3.9 / 5.6 / 28.3 | 5.1 / 6.9 / 47.5 | 2.5 / 3.1 / 12.6 | 2.5 / 2.8 / 14 |
| ellipse, a Draw window (542 × 415): a mark over the drawing, its stroke laid again at the release (rejected) | 4.2 / 5.6 / 26.1 | 5.3 / 7.2 / 42.6 | 2.5 / 3.1 / 14.3 | 2.7 / 3 / 17.6 |
| ellipse, a Draw window (542 × 415): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 4.1 / 5.4 / 29.8 | 5 / 7.3 / 53.9 | 2.5 / 3 / 17.7 | 2.7 / 3 / 22.5 |
| ellipse, a Draw window (542 × 415): the design (a mark at the drawing's pixels, taken pixel for pixel) | 4.1 / 5.8 / 27.4 | 4.5 / 7.1 / 39.1 | 2.5 / 3 / 22 | 2.5 / 2.8 / 11.5 |
| pencil, a screen-sized drawing (1900 × 860): as built | 26.2 / 27.6 / 33.2 | 96.3 / 97.2 / 148.6 | 3.4 / 4 / 4 | 3.4 / 4.1 / 4.1 |
| pencil, a screen-sized drawing (1900 × 860): Run A's variant (straight into the painting) | 25.8 / 26.4 / 6.9 | 96.2 / 97.7 / 26.1 | 3.3 / 3.9 / 3.1 | 3.4 / 3.9 / 3.8 |
| pencil, a screen-sized drawing (1900 × 860): a mark over the drawing, its stroke laid again at the release (rejected) | 7 / 7.8 / 61 | 12 / 16.4 / 170.8 | 3.3 / 4.7 / 27.6 | 2.1 / 3.6 / 34 |
| pencil, a screen-sized drawing (1900 × 860): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 6.9 / 7.9 / 51.4 | 12.1 / 16.6 / 162.5 | 3.1 / 4.5 / 8.7 | 2.5 / 3.9 / 25 |
| pencil, a screen-sized drawing (1900 × 860): the design (a mark at the drawing's pixels, taken pixel for pixel) | 6.6 / 7.8 / 51.2 | 13.2 / 16.5 / 162 | 3.1 / 5.4 / 8.4 | 2.6 / 4.8 / 25.8 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): as built | 28.5 / 29.2 / 32.9 | 99 / 99.6 / 124.3 | 3.4 / 4.2 / 3 | 3.2 / 3.8 / 3.5 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): Run A's variant (straight into the painting) | 28.5 / 29.2 / 27 | 99.2 / 100.3 / 97.7 | 3.4 / 4.3 / 3.5 | 3.2 / 3.6 / 3.7 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): a mark over the drawing, its stroke laid again at the release (rejected) | 8.4 / 9.5 / 163.1 | 16.2 / 20.3 / 342.8 | 4.6 / 6.7 / 98.9 | 4.3 / 6.6 / 110.1 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 8.4 / 9.4 / 47.8 † | 16.4 / 19.4 / 160.3 † | 4.7 / 6.4 / 12.1 † | 4.3 / 6.3 / 21.1 † |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): the design (a mark at the drawing's pixels, taken pixel for pixel) | 8.4 / 9.2 / 48.8 † | 16.2 / 19.4 / 156.5 † | 4.8 / 6.9 / 10.2 † | 4.3 / 6.5 / 20.2 † |
| ellipse, a screen-sized drawing (1900 × 860): as built | 28 / 28.5 / 34 | 101.6 / 102.3 / 124.9 | 3.2 / 3.7 / 4 | 3.1 / 3.6 / 4.6 |
| ellipse, a screen-sized drawing (1900 × 860): Run A's variant (straight into the painting) | 5.3 / 6.8 / 49 | 7.6 / 11.7 / 130.2 | 2.4 / 2.8 / 7.9 | 2.1 / 2.6 / 5 |
| ellipse, a screen-sized drawing (1900 × 860): a mark over the drawing, its stroke laid again at the release (rejected) | 5.6 / 7 / 64.3 | 7.7 / 11.8 / 180.5 | 2.4 / 3 / 16.4 | 2 / 2.9 / 23.2 |
| ellipse, a screen-sized drawing (1900 × 860): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 5.6 / 6.8 / 65.1 | 7.5 / 11.5 / 181.7 | 2.3 / 3.4 / 13.6 | 2.1 / 2.9 / 24.9 |
| ellipse, a screen-sized drawing (1900 × 860): the design (a mark at the drawing's pixels, taken pixel for pixel) | 5.6 / 6.8 / 63 | 8.1 / 11.9 / 177.4 | 2.3 / 2.9 / 12.1 | 2.3 / 2.8 / 22.4 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 49.3 / 49.7 / 54.8 | 157.3 / 163.5 / 171.6 | 2.9 / 3.6 / 3 | 3.1 / 3.7 / 4.3 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): Run A's variant (straight into the painting) | 49 / 49.9 / 39.3 | 157.5 / 165.8 / 124.5 | 2.8 / 3.6 / 4.9 | 3.1 / 3.5 / 5.7 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark over the drawing, its stroke laid again at the release (rejected) | 42.1 / 43 / 101.8 | 132 / 136.2 / 325.1 | 3.1 / 4.7 / 18.9 | 3.2 / 4.5 / 22 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 41.4 / 43.6 / 88.5 † | 132.4 / 139.5 / 314.3 † | 3 / 5.3 / 10.5 † | 3 / 4.4 / 11.5 † |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design (a mark at the drawing's pixels, taken pixel for pixel) | 36.4 / 39.1 / 78.3 | 139.2 / 149.1 / 295.8 | 4.7 / 6 / 8.4 | 4.2 / 5.3 / 6.4 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 43.6 / 44.8 / 46.2 | 160.3 / 163.5 / 183.4 | 3.8 / 4.6 / 4 | 3.9 / 4.7 / 4 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): Run A's variant (straight into the painting) | 43.5 / 44.7 / 43.9 | 160.8 / 163.8 / 161.3 | 3.9 / 4.7 / 3.5 | 3.5 / 4.6 / 3.3 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark over the drawing, its stroke laid again at the release (rejected) | 35.5 / 37.1 / 167.3 | 133.9 / 139.6 / 431.6 | 4.5 / 6.6 / 92.1 | 4.2 / 6 / 87.2 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 35.5 / 36.9 / 85.6 † | 132.3 / 136.8 / 319.9 † | 4.4 / 6.3 / 8.4 † | 4.2 / 5.4 / 11.7 † |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design (a mark at the drawing's pixels, taken pixel for pixel) | 38.7 / 42.1 / 82 † | 143.7 / 154.5 / 301.7 † | 6.6 / 8.1 / 8.2 | 6.1 / 6.8 / 6.6 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 43.8 / 45.8 / 44.2 | 166 / 166.9 / 166.7 | 2.8 / 3.7 / 3.3 | 3.2 / 3.5 / 3.8 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): Run A's variant (straight into the painting) | 31.8 / 33.7 / 75.7 | 122.8 / 129.9 / 279.6 | 2.2 / 2.6 / 6 | 2 / 2.7 / 5.1 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark over the drawing, its stroke laid again at the release (rejected) | 31.8 / 33.6 / 105.5 | 122.6 / 127.7 / 407.2 | 2.2 / 3 / 8.2 | 2.1 / 2.7 / 10.4 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): a mark at the screen's pixels, its picture taken by the stamp (rejected) | 31.8 / 33.8 / 107 † | 122.8 / 127.2 / 411.9 † | 2.3 / 2.8 / 10.5 † | 2.1 / 2.8 / 12.4 † |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design (a mark at the drawing's pixels, taken pixel for pixel) | 31.8 / 33.3 / 105.7 | 122.4 / 128.7 / 403.2 | 2.1 / 2.6 / 14.2 | 2.2 / 2.7 / 11.2 |

A move, at the drawing's own size (the same for every way that makes a mark: the open mark is the same). On a
Draw window's drawing it costs what as built costs or less on SWCanvas (a move repaints the mark's box, not the
drawing and its glass) and about 1 ms more on the native page; on a screen-sized drawing it costs 13 ms where
as built costs 96 (SWCanvas, ratio 2), because as built every move repaints the whole drawing.

The release, the design, at the drawing's own size. In a Draw window: within 17 ms of as built on all four
configurations (−2 to +17: the mark's removal, the taking, the drawing's one repaint). On a screen-sized
drawing: 13 to 53 ms over as built on SWCanvas, where as built already spends 33 to 149 ms in that cycle, and
4 to 22 on the native page. The stamp of the picture as it shows costs the same there (the two are the same
act at the drawing's own size). The stroke laid again costs the same for the pencil and the ellipse, and for
the toothpaste the whole of its laying a second time: 120 to 220 ms over as built on SWCanvas and about 100 on
the native page for 60 moves.

A stroke on a drawing shown scaled. On the native page a move costs 2 to 7 ms every way; through the design
a brush's move costs 1 to 3 ms more than as built (the mark's stretched buffer is redrawn as its raster
changes), and the release 2 to 11 ms more. On the SWCanvas page the cost is not the stroke's at all: a move
costs 32 to 49 ms at ratio 1 and 122 to 166 at ratio 2 in EVERY row of the table, as built included, an
ellipse's drag (which moves the feedback widget alone) as much as a brush's. A drawing draws its whole
painting into the buffer it shows at every paint of it (`StretchableCanvasWdgt._createRefreshOrGetBackBuffer`,
asked by `BackBuffer.blitOf` each time), whoever caused the paint: a copy at the drawing's own size, a
resampling where it shows scaled. The release pays it once as built and two or three times through a mark
(the mark's removal, the painting's change and the feedback's are separate paints of the drawing): 24 to 62
ms over as built at ratio 1, 118 to 237 at ratio 2.

**The same strokes with the drawing keeping what it shows** (D18, unit P5b; `run-shown-kept.sh`:
`proto-cost-drawing.js` twice, as built and through the design, the second time with `SHOWN_KEPT=1`, which
patches the booted page so that a drawing redraws the buffer it shows only when a painter took its funnel,
its front buffer was made anew or its extent changed; `compare-shown.py` reads the two). In all 72 strokes
the drawing as it shows at rest is the same picture with and without the rule, and the painting the same.
The Draw window's rows do not move (within 8 ms either way; they are in the results). The other two scenes
(ms: a move at the median / at the 90th percentile / the release):

| stroke | sw@1 | sw@2 | native@1 | native@2 |
|---|---|---|---|---|
| pencil, a screen-sized drawing (1900 × 860): as built | 25.5 / 25.9 / 32.3 | 96.6 / 97.3 / 124.1 | 3.4 / 4 / 4.1 | 3.5 / 4.1 / 4.6 |
| pencil, a screen-sized drawing (1900 × 860): as built, the drawing keeping what it shows | 22.5 / 22.9 / 26.5 | 84 / 84.4 / 100.2 | 3.3 / 3.9 / 3.4 | 3.6 / 4 / 3.8 |
| pencil, a screen-sized drawing (1900 × 860): the design | 6.9 / 7.9 / 51.1 | 12.3 / 16.3 / 157.4 | 3 / 4.7 / 12.8 | 2.2 / 3.8 / 28.7 |
| pencil, a screen-sized drawing (1900 × 860): the design, the drawing keeping what it shows | 6.5 / 7.4 / 45.5 | 11.1 / 15.7 / 124.4 | 3.1 / 4.5 / 11.6 | 2.4 / 4 / 20.8 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): as built | 28.1 / 29 / 32.4 | 99.5 / 100.6 / 124.2 | 3.4 / 4.5 / 3 | 3.4 / 3.8 / 4.6 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): as built, the drawing keeping what it shows | 24.3 / 25 / 26 | 86.7 / 87.9 / 101.2 | 3.4 / 4.3 / 2.4 | 3.3 / 3.7 / 4 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): the design | 8.3 / 9.7 / 47.4 | 16.1 / 19.6 / 154.5 | 4.5 / 6.4 / 8.8 | 4.1 / 6.3 / 18.1 |
| toothpaste half-transparent, a screen-sized drawing (1900 × 860): the design, the drawing keeping what it shows | 8.3 / 9 / 39.2 | 14.8 / 18.7 / 123.3 | 4.7 / 6.9 / 8.2 | 4.3 / 6.6 / 18.9 |
| ellipse, a screen-sized drawing (1900 × 860): as built | 27.7 / 28.4 / 33.4 | 101 / 102.2 / 124.3 | 3.2 / 3.7 / 4.1 | 3.2 / 3.6 / 4.7 |
| ellipse, a screen-sized drawing (1900 × 860): as built, the drawing keeping what it shows | 26.9 / 28.1 / 30.7 | 98.8 / 99.4 / 111.1 | 3.2 / 3.7 / 2.5 | 3.5 / 4 / 4.7 |
| ellipse, a screen-sized drawing (1900 × 860): the design | 5.5 / 6.9 / 68.9 | 7.7 / 11.8 / 178.8 | 2.3 / 2.9 / 8.8 | 2.2 / 2.6 / 27.7 |
| ellipse, a screen-sized drawing (1900 × 860): the design, the drawing keeping what it shows | 5.5 / 6.8 / 44.9 | 7 / 10.9 / 118.7 | 2.3 / 2.9 / 12.8 | 2.1 / 3 / 26.7 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 48.8 / 49.6 / 52.4 | 188.6 / 192.4 / 202.9 | 2.9 / 3.9 / 3.8 | 3.1 / 3.3 / 3.3 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built, the drawing keeping what it shows | 25.2 / 26.2 / 13 | 110.9 / 113.9 / 46.9 | 2.9 / 3.6 / 2.6 | 3.3 / 3.9 / 4.1 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design | 36.3 / 39 / 78 | 137.4 / 147.8 / 296.5 | 4.7 / 6.3 / 5 | 4.3 / 5.4 / 6.4 |
| pencil, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design, the drawing keeping what it shows | 9.1 / 11 / 35.4 | 19.7 / 29.1 / 112.7 | 4.7 / 5.9 / 4.9 | 3.8 / 4.8 / 6.8 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 43.5 / 44.6 / 45.9 | 160.5 / 166.3 / 173.6 | 4 / 5 / 2.6 | 3.7 / 4.7 / 4.6 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built, the drawing keeping what it shows | 27.7 / 28.5 / 27.7 | 98.5 / 103.4 / 97.6 | 3.9 / 4.7 / 3.6 | 3.8 / 4.9 / 2.6 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design | 38.6 / 42.3 / 82.8 | 144.3 / 156.1 / 307.3 | 6.5 / 7.6 / 6 | 6.4 / 8 / 6.4 |
| toothpaste half-transparent, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design, the drawing keeping what it shows | 10.3 / 12.9 / 34.2 | 24.6 / 35.8 / 114.3 | 6.6 / 7.8 / 7.6 | 6.1 / 7 / 6.3 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built | 43.7 / 44.1 / 44.4 | 167.2 / 169.7 / 166.1 | 3 / 3.7 / 4.1 | 2.9 / 3.2 / 2.6 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): as built, the drawing keeping what it shows | 15.1 / 16.1 / 31 | 47 / 48 / 114.3 | 2.9 / 3.5 / 3.9 | 3.1 / 3.9 / 5.1 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design | 32 / 33.2 / 104.7 | 123.8 / 128.5 / 405.8 | 2.2 / 2.8 / 10.5 | 2.1 / 2.6 / 9.8 |
| ellipse, a drawing shown scaled, grid 800 × 500 (1096 × 685): the design, the drawing keeping what it shows | 5.6 / 6.5 / 43.3 | 6.5 / 10.6 / 109.4 | 2 / 2.8 / 7.4 | 2.3 / 2.7 / 11.2 |

On the scaled drawing, through the design with the rule: a move costs 6 to 10 ms at ratio 1 and 7 to 25 at
ratio 2 (the mark's box and its stretched buffer), where it costs 32 to 39 and 124 to 144 without it and 44
to 49 and 160 to 189 as built; the release costs 34 to 43 ms and 109 to 114, under as built's 44 to 52 and
166 to 203. On the screen-sized drawing the design's release comes to as built's at ratio 2 (119 to 124 ms
against 124) and 7 to 13 ms over it at ratio 1. As built gains too where a stroke lays nothing as it goes
(the ellipse on the scaled drawing: 167 ms a move to 47), and less where each move changes the painting.
Nothing moves on the native page. Not covered by the patch, and so by these numbers: an undo, a size change
and a load (the observer of B.9 covers what the suite does of them).

Earlier runs (`proto-census-cost.js cost`; median / 90th percentile / max over every cycle of the stroke, idle
ones included, which is why some medians read 0.1):

| stroke | sw@1 | sw@2 | native@1 | native@2 |
|---|---|---|---|---|
| today: pencil in a Draw window | 3.5 / 6.1 / 7.2 | 7.5 / 8.5 / 9.8 | 0.9 / 2.5 / 2.9 | 0.7 / 2.5 / 4.3 |
| the hand, same drawing (the first variant: a mark at the drawing's whole box, laid again at the release) | 3.9 / 5.9 / 7.5 | 8.3 / 9.7 / 10.9 | 0.6 / 3.2 / 3.9 | 1.1 / 3.1 / 3.9 |
| today: pencil on a screen-sized drawing | 0.1 / 25.9 / 27 | 0.1 / 96.9 / 121.8 | 1.3 / 3.7 / 4.6 | 1.1 / 3.7 / 4.2 |
| the hand: pencil across 1400 × 500 on the bare desktop, the box at the desktop's | 0.1 / 13.8 / 14.9 | 0.1 / 40.3 / 41.9 | 2.2 / 2.9 / 3.2 | 3 / 3.8 / 5.3 |
| the hand: toothpaste across 1400 × 500 on the bare desktop, the box at the desktop's | 0.1 / 20 / 22.3 | 0.1 / 60.2 / 62.5 | 5.7 / 6.5 / 14.8 | 0.4 / 9.9 / 15 |
| the hand: pencil on a slide, the box at the page's | 5.7 / 6.8 / 7.5 | 10.2 / 10.7 / 16.4 | 2 / 4.3 / 5.1 | 2.1 / 5 / 5.7 |
| idle | 0.2 | 0.2 | 0.3 | 0.3 |

**B.3 What a press with a tool in hand lands on** (every 6th pixel of 1920 × 1040; `sw@1`). A mark on the Maker
page: pressed widgets `StretchablePanelWdgt`, `TextWdgt`, `RectangleWdgt`, `SliderWdgt` (track). A mark on the
desktop: `WorldWdgt`, `AppLauncherWdgt` and its label, loose `TextWdgt` / `PanelWdgt` / `RectangleWdgt`,
`AnalogClockWdgt`. A mark on the drawing: its glass. Keeps its press as chrome: menus and their rows,
`FrameBarWdgt`, every toolbar, its cells and creator buttons, close / collapse / edit buttons, `FrameGripWdgt`,
`ItemGripWdgt`, `OverflowChevronButtonWdgt`, `SliderButtonWdgt`. Keeps its press as a window's own:
`SpreadsheetWdgt`, `DocumentWdgt`, `ImageWdgt` round its drawing, `PatchProgrammingWdgt`, `GenericPanelWdgt`,
`SlideWdgt`, `DashboardWdgt`, `FrameWdgt` bodies. (Run before the plain-panel rule was added.)

**B.4 A fill off a drawing** (ms: reading the picture + the flood). Inside a ring on a slide: 3.4 + 1.4 (sw@1),
3.9 + 3 (native@2). A slide's paper round everything (2212 rows, one widget 568 × 415): 2.9 + 10.1 (sw@1),
7.5 + 18.1 (sw@2), 5 + 31.3 (native@2). Inside a ring on the desktop (reads the whole desktop): 22.6 + 0.3
(sw@1), 89.2 + 0.6 (sw@2), 8 + 2 (native@1), 19 + 3.6 (native@2).

**B.5 Feedback off the glass, alone.** Nothing changed but where feedback shows (the stroke still the glass's):
painting, screen during the stroke and screen at rest all identical in 26 of 26 cases on sw@1 and sw@2 (the pen's
outline stood at rest for pencil, toothpaste and eraser in both paths: a widget of 5 × 5 to 30 × 30 against the
glass's raster). native@1 and native@2: identical in the 20 cases at the drawing's own size; on the drawing shown
scaled the outline at rest differs in 27 to 363 pixels (up to 58 levels of 255) and an ellipse's preview in 2 to
134 pixels by 1 level. Why, measured on a blank page with no Fizzygum code
(`prototype/probe-small-canvas-aa.js`): the browser lays the same 1 × 1 rectangles under a 1.37 scale differently
in its two ways of rasterizing a canvas (31 of 42 pixels, up to 67 levels of alpha), and which way a canvas gets is
the browser's choice. Rectangles on whole pixels (a drawing at its own size) and SWCanvas (no anti-aliasing) are
not touched by it. A stale outline left on the glass was ruled out first (clearing it changed nothing).

Off a drawing (`sw@1`; the other three configurations ran with 0 errors): the outline shows on a slide for
pencil, toothpaste and eraser and not for the ellipse; an ellipse's preview mid-stroke is a 181 × 121 feedback
widget in front of the 568 × 415 mark (its box then its surface's) and is gone at the release, the kept mark taking exactly its box; shown
over a widget standing on the slide; gone over the window's bar and with an empty hand; shown on the desktop and
on a turned slide; left out of a copy of the page. A hover move over the desktop with a pen in hand: 2.5 / 3.6 /
4.7 ms a cycle against 0.5 / 0.8 / 4.3 with an empty hand.

**B.6 Run A's variant on a drawing** (§6, "Run A's stroke, exactly", with §4.5's feedback). The hand lays the
stroke, the mark's tool paints straight
into the drawing through `getContextForPainting` inside one step, feedback shows on the feedback widget
(`STRAIGHT=1 FEEDBACK=widget node proto-identity.js`). Cases identical in ALL of painting, screen during the
stroke and screen at rest, of the 24 that stay inside the drawing:

| configuration | painting identical | all three moments identical | the cases that are not |
|---|---|---|---|
| sw@1 | 24 of 24 | 24 of 24 | none |
| sw@2 | 24 of 24 | 24 of 24 | none |
| native@1 | 24 of 24 | 18 of 24 | the six on the scaled drawing: outline at rest 27 to 164 px, ellipse preview 4 to 33 px by 1 level |
| native@2 | 24 of 24 | 18 of 24 | the six on the scaled drawing: outline at rest 57 to 363 px, ellipse preview 2 to 134 px by 1 level |

The native differences are B.5's, pixel for pixel the same counts: the feedback widget's anti-aliasing on a
scaled drawing, nothing of the stroke. The leaving pencil stroke differs in all four (191 px at ratio 1, 764 at
ratio 2: D12); the leaving ellipse is identical. 0 console errors in every run.

**B.7 The strokes oracle, proven.** On the build this plan was measured on, all four configurations (120
cases; the lines are in the prototype's README).

- `record`, then `compare`: 120 of 120 identical, exit 0.
- `compare --plant sw@1` (one middle point of every stroke moved by a pixel): exit 1, 12 cases moved (every
  brush: pencil, toothpaste, spray and eraser, at the drawing's own size and scaled) and the leaving pencil
  stroke changed; a line and a shape are drawn from their two ends, and a fill from one point, and do not see
  a middle point.
- The prototype in Run A's state (`ORACLE_PROTOTYPE=runA`) against that record, which is what P5 leaves: on
  SWCanvas 0 moved, the leaving pencil stroke changed. On the native page the six cases on the scaled drawing
  moved, by the feedback widget's anti-aliasing alone (B.5: the four brushes at rest in 27 to 363 pixels, the
  ellipse's preview in 2 to 134 by 1 level; every painting identical). This is §8's expectation for Run A.
- Run A's state recorded apart (`ORACLE_DIR=<a folder>`), then the proof of `--from-p6`, stage by stage
  (`run-oracle-proof.sh`, the lines of the prototype's README):
  1. the prototype in P6's state (`ORACLE_PROTOTYPE=design`) under `compare --from-p6`, all four
     configurations: exit 0, 0 moved. Every opaque case identical in its painting and at rest, the fills
     included, at the drawing's own size and on the scaled drawing. Reported apart at rest: 5 cases a SWCanvas
     configuration, 13 a native one; during the stroke: 8 and 10 (§8 lists them);
  2. `record --from-p6`: exit 0;
  3. `compare --from-p6` again: exit 0, 0 moved, nothing reported apart (everything held exactly);
  4. the plain stamp (`ORACLE_PROTOTYPE=stamped`, sw@1 and native@1): exit 1, the 8 cases on the scaled
     drawing moved on each (every painting there differs: 1761 to 15841 pixels at rest on sw@1, by 78 to 219
     levels; the two fills among them). At the drawing's own size it moves nothing: there it is the design;
  5. the stroke laid again (`ORACLE_PROTOTYPE=laidAgain`, sw@1): exit 1, 9 moved (the three half-transparent
     strokes that overlap themselves, by the 1 level P6 recorded; the six brush and fill cases on the scaled
     drawing, whose open mark is at the screen's pixels);
  6. a planted fault (`--plant`, sw@1): exit 1, the 12 brush cases moved and the leaving stroke changed;
  7. P6's state under the plain `compare` (Run A's rule, sw@1): exit 1, 9 moved.
  So `--from-p6` lets P6's change through and nothing else, and once recorded holds it against each of the
  rejected ways.

**B.8 The suite's strokes, counted.** An instrument on the stroke's opening (`census-strokes-prelude.js`, run
as an audit prelude of the whole suite; the line is in the prototype's README) prints, for every stroke a test
lays, the tool, whether the drawing shows at another size than its grid's, and the alpha of the tool's ink.
The suite as it stood (618 tests, all passing under the instrument, which was installed in all 8 shards): 153
strokes in 60 tests, by 20 tool classes (the pencil 78, the text tool 13, the toothpaste 12, `Pencil2Tool`,
a variant some tests make, 10, the eraser 7, …). On a drawing shown scaled: 0. In an ink that is not opaque: 1, the pencil
at alpha 0.5 of `SystemTest_macroAStrokeHeldStillPaintsOnce`. The instrument reads the tool's own ink: an ink
a tool's body hands a verb itself is found by a scan of the macro sources instead (one test:
`SystemTest_macroPaintVocabularyReachesEveryVerb`, its `dots` in black at half alpha). So what P6 changes in
what a stroke leaves (a half-transparent ink, within a rounding) is met by two tests, neither of which takes
a picture, and a stroke on a scaled drawing by none, which is why P6 adds one.

**B.9 P5b's rule, over the whole suite, three ways** (no source change; the lines are in the prototype's
README; every run: 618 tests, 0 failed, 8 of 8 shards with the instrument installed, 0 instrument errors).

1. The rule played beside the build (`shown-truth-prelude.js` as an audit prelude). The four places a
   drawing calls `_changed()` on itself (`getContextForPainting`, `_swapPixelsWith`,
   `_takeDrawingSizeNoSettle`, `cancelStep`) and the making of its front buffer each mark what it shows
   stale; at every paint of a painted drawing with nothing marked since its last redraw, the observer keeps
   the shown buffer's pixels, lets the drawing redraw as the build does, and compares the two byte for byte.
   6535 paints of a drawing in 92 tests; 2250 of them, in 58 tests, the rule would have answered from the
   kept buffer; in every one the kept buffer equalled the fresh redraw (0 `SHOWNTRUTH STALE` lines).
2. The rule in force (`p5b-rule-plant-prelude.js`: the unit's edit as a page plant, its two members and its
   transient entries included). The suite passes: no reference picture moves. 2388 paints of a drawing were
   answered from the kept buffer and 4299 redrawn, so the rule was live in what passed.
3. The rule in force and judged (the plant on the plant rail, the observer on the audit rail, which then
   judges the page's own flag: 8 of 8 shards said so). 2238 paints the page was about to answer from its
   kept buffer, in 57 tests, each compared with a forced redraw: 0 stale.

The observer's own proof, in both forms, on three tests that undo (`SystemTest_macroANewStrokeDropsTheRedo`,
`SystemTest_macroDockedUndoActsOnItsWindowsDrawing`, `SystemTest_macroACancelledStrokeIsNoUndoStep`): with
`_swapPixelsWith` left out of the writers, 8 stale paints, each 2436 bytes apart, beside the build
(`shown-truth-bite-prelude.js`) and under the plant that leaves it out (`p5b-rule-bite-plant-prelude.js`).
Under that plant the drawing really shows its old picture after an undo, and the three tests still pass:
they read the painting, not what the drawing shows, which is why P5b adds a test that reads what a drawing
SHOWS after an undo. What none of this can say: anything the suite does not do (a writer of the painting
that no test reaches); the rule's remaining guard there is that the writers are, by construction, the
callers of the one method.

## Appendix C. Start prompt for the executing session

```
Execute the plan Fizzygum/docs/archive/marks-as-widgets/marks-as-widgets-plan.md, cold.

1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, then the plan from its first line to the end of §5,
   then the docs its §0.1 lists. Do not skim §0.3, §0.5 and §4.
2. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. All three repos must be clean. Run fg presuite once as
   the baseline (background, output to a log, wait for the notification).
3. Follow the prototype's README (Fizzygum/docs/archive/marks-as-widgets/prototype/README.md): copy the prototype
   where it runs, run its first-contact driver and look at its picture, then record the strokes oracle on all
   four configurations and prove it (compare: OK; compare --plant sw@1: FAILED).
4. Start at §6 P0 and go one unit at a time, in order. Each unit: re-count the exposure it names with grep, make
   the change, run the unit's gates, look at every changed picture, then present a summary and a commit message
   for each repo and wait for the owner. Never commit or push on your own.
5. Run A (P1–P5) is meant to change no painting, no pen outline and no preview. After each of its units run the
   strokes oracle's compare (plan §8) beside the presuite. If something moves that the unit does not list, stop
   and find why: never recapture it away.
6. Run B opens with P5b, which changes no picture: a drawing redraws what it shows only when its painting
   changed. Run its observer (prototype/shown-truth-prelude.js) over the whole suite before the edit and
   after it, as the unit says: no STALE line.
   P6 makes a stroke a widget over its drawing, its ink at the drawing's own pixels, which the drawing takes
   pixel for pixel at the release. From it on run the oracle with --from-p6. An opaque stroke or fill must not
   move in its painting or at rest, at any size the drawing shows. What P6 moves (a half-transparent ink
   within 3 levels of 255; the screen DURING a stroke on a drawing shown scaled) the oracle reports apart:
   look at every such picture, then record --from-p6 as the unit says.
7. Close each run with fg gauntlet before proposing a push.
Report after each unit: what changed, what the gates said (with the verdict lines), which pictures moved and why.
```
