# A highlight is painted by the widget it belongs to; a turned frame docks; a picked-out figure lands on whole pixels

**STATUS: AUTHORED 2026-12-08 — ✅ COMPLETE 2026-12-08, ARCHIVED.** One landing (D4), executed the same day in the
order of §0.5: U1 (a release on a dock offer sheds the figure the frame rides in, `_shedFigureForDockNoSettle`), U2
(the pick-out's re-home rounded), U3 (a highlight is a record its painter paints; `HighlighterWdgt`, its two
appearances and the reconciler deleted, §9's grep clean over both repos). Found during execution and ruled by the
owner the same day: D5 (§8), the desktop washes itself under every window. Four new tests, each rule planted and
seen failing (13 plants); R-e measured on the landed source: a transition repaints its painter in 7.6 ms at most at
dpr 1 and 14.6 at dpr 2, under a frame, so a record's change damages its painter whole. References moved, each shown
to the owner first and recaptured mouse and finger, dpr 1 and 2: §6.2's wash under the menu (and, by D1, under the
palette in front of its target), the pick-out, the inspector member lists, and four tests the plan did not predict,
put to the owner and approved: a wash under a tooltip, and three class lists without the deleted classes.
`fg gauntlet` OK, 21/21 legs (load-flake warning: six legs timed out in parallel on a machine at a load average near
100 and passed run alone). Its BACKLOG ledger is below §12.

The plan as executed follows. Written to be executed COLD by an LLM/engineer with ZERO
prior context: everything needed is in this file or one named-doc hop away. It comes from a measured investigation
with runtime prototypes (eleven scenes played with the real pointer, the whole suite run three times under the
prototypes, no source changed at any point); every citation was re-read against both repos on the day it was
written. **Line numbers drift: the method name and the quoted code are the authority, grep them fresh.**

The owner's standing rules apply throughout: ask before any commit or push, never recapture a reference silently
(look at every changed picture, show the owner real pictures before the last gauntlet), raise a ratchet with a
dated reason rather than contort the design, `fg` only by its absolute path.

**The owner's rulings (§8) are SETTLED (2026-12-08)**, each the answer the prototypes measured: D1 a highlight
is painted by the outermost widget of its target's plane; D2 a frame released on a dock offer takes its host's
turn, and every other drop keeps the look it had on the hand, as today; D3 the pick-out re-home is rounded; D4
one landing, one gauntlet for all three units. The executor does not reopen them; a ruling that turns out not to
fit what the code does is a stop-and-ask (§0.5).

**Mandate.** Not "the dock preview is turned" and not "the hover wash goes under the menu". After this plan a
highlight is no widget: it is a record the world derives once a cycle and a widget of the tree paints after its
own subtree, so its plane, its turn, its clip, its place in the stacking order and its damage are that widget's,
by construction, in every case there is and every case added later. `HighlighterWdgt`, its two appearances as
widget skins, their reconciler and its bookkeeping are deleted, not kept beside the new path. Beside it, two
faults found on the way are fixed at their cause: a frame released on a dock offer docks whatever figure it rode
the hand in and whatever plane its host stands in, and a figure picked out of a turned container stands on whole
pixels.

---

## 0. Orientation

### 0.1 The project, in six lines

Fizzygum is a CoffeeScript GUI framework drawn on one `<canvas>`. The workspace `Fizzygum-all/` holds three sibling
repos: `Fizzygum/` (source, the build, these docs), `Fizzygum-tests/` (the SystemTest suite and its harness),
`Fizzygum-builds/` (generated output, never edited). Every build and test command goes through the wrapper
`/Users/davidedellacasa/code/Fizzygum-all/fg` (bare, it prints its subcommands). Read `Fizzygum-all/CLAUDE.md`, then
`Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md`, before the first command. The suite draws on SWCanvas, a software
canvas that is byte-exact across engines, so a test can compare raw pixels.

### 0.2 What came before, and why this plan exists

On 2026-12-08 the owner reported three things about highlights (the ring round a drop target, the wash over the
band a dock would make, the wash over the widget a hovered menu row names):

1. They lie in front of everything, the menu that asks for them included ("a little ridiculous"), where they should
   lie in front of the window they belong to and nothing else.
2. On a tilted window the highlighted area is not turned.
3. A toolbar pulled out of a tilted drawing app cannot be put back.

and asked two questions: can a highlight stay out of the tree and still know something of the tree, and would
that make the code simpler or more complicated.

The owner remembered highlights as geometry outside the widget tree. They are not: each is a widget
(`HighlighterWdgt`), a child of the world kept on top, or, for a target inside a turned island, a child of that
island (§1). The answer to both questions is the mechanism the editor's selection ring already uses (§1.5), and
§2 measures it.

### 0.3 The critical reframe

**Report 2 and report 3 are not highlight faults in the way they read.**

- The ring round a receiver in a tilted window IS turned today (§2 scene B). What is not turned is the DOCK
  PREVIEW: it is its own widget, a child of the world, laid over the upright bounding box of a turned band
  (`bandHost.mapRectToScreen bandBox`).
- The toolbar cannot be put back because the RELEASE THROWS, not because the pointer misses. The offer is found,
  the dock arms; then `ActivePointerWdgt.drop` hands the dock the FIGURE the frame rides the hand in (a
  transform island) where the dock reads a frame: `TypeError: Cannot read properties of undefined (reading
  'dockThickness')` in `FrameWdgt._edgeDockSpecFor`. It throws for three of the four pairs of straight and tilted.

**And the stacking order has two rules today, by accident.** A target on the plain desktop is highlighted by a
world child above every window; a target inside a turned island is highlighted by a child of that island, so its
highlight lies at the island's place in the order, under any window above it. The second is the behaviour the
owner asks for, already there for turned targets only.

### 0.4 Words used here

- **Declaration**: what a producer asks for. Two slots on the world, kept as they are:
  `world.widgetsToBeHighlighted` (a `Map` target → style record) and `world.dragEmbedDockBandDeclared`
  (`{host, box}`, the box in the host's plane).
- **Style record**: `{form: "outline", color, alpha}` or `{form: "fill", color}`, built only by five factories
  (`candidateOutlineStyle`, `reluctantOutlineStyle`, `resizeTargetOutlineStyle`, `landingAreaStyle`,
  `namedByARowStyle`).
- **Ring / wash**: the two forms. A ring marks a thing that is there; a wash marks a place where nothing stands
  yet, and the one thing a hovered menu row names.
- **Plane**: the coordinate space a widget's bounds are in. A turned or scaled island and a scrolled viewport map
  their content's plane (`mapsPlaneOfChild`, defined by `TransformFrameWdgt` and `ViewportWdgt` only).
- **Painter**: the widget that paints a highlight, after its own subtree. The new term this plan adds.
- **Figure / sugar island**: a turned widget is wrapped in a `TrackingTransformFrameWdgt` marked
  `_materializedBySugar`; the island and its one content are the figure. A widget on the hand rides such a figure
  when it was picked out of a turned container.

## 0.5 How to run this plan cold

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`. The build FRESH (else `fg build`), no `fg` run in
   progress, and all three repos clean, with one allowed exception: this plan file and its section of
   `docs/BACKLOG.md` may still be uncommitted in the Fizzygum repo (the owner commits them, or they go in with
   the landing on the owner's word: leave them as they are). Anything else dirty: stop and ask. §8's four
   rulings are settled; read them, do not reopen them.
2. Read this file whole. Then read, by name, the code §1 quotes, `docs/architecture/transforms.md` §8.1,
   `docs/specs/drag-embed-interaction-spec.md` §4.1 and §11–12, and
   `docs/archive/selection-overlay-unification-plan.md` (the precedent: the same move, made for one ring).
3. Reproduce §2's "today" column before changing anything:
   `node Fizzygum-tests/.scratch/highlight-overlays/scenarios.js` (Appendix A; the directory is gitignored scratch
   on the authoring machine: if it is missing, Appendix A's recipes rebuild the scenes, and §6's tests are their
   durable form). A scene that does not reproduce: stop and reconcile.
4. Units in order: **U1 → U2 → U3**, then the Close (§9). Each unit writes its tests FIRST and sees them fail on
   the build as it stands, for the reason §2 gives; then the source change; `fg build`; its tests pass; its scenes
   read as §2's "prototype" column; `fg presuite` green apart from the set §6 predicts for that unit.
5. One `fg gauntlet` at the end (D4), launched once in the background with a log. Before it: the owner sees every
   picture that moved. After it: docs (§10), BACKLOG, the archive move, the commit proposal to the owner.

**Stop and ask** when: a picture moves that §6 does not predict; a gate finding is an invariant (not a budget or
a convention); two fix shapes for one unit have been falsified (the model is wrong, re-frame with the owner); a
ruling of §8 turns out not to fit what the code does.

**Never**: run a suite while a puppeteer probe runs; pipe a gating `fg` call; `git stash`; edit sources while an
`fg` run is in progress; aim a recursive delete at `Fizzygum-builds/latest/js/tests` (it is a link to the suite).

---

## 1. The mechanism today (exact current state)

### 1.1 The producers — unchanged by this plan

Four places declare a highlight, all into `world.widgetsToBeHighlighted` unless said:

| Producer | Site | Style |
|---|---|---|
| The hand, during a drag: the receiver a release reaches, or one that declines | `ActivePointerWdgt._declareDragEmbedEphemerals` (~596), taken down in `_endDragEmbedInteraction` (~656) | `candidateOutlineStyle` / `reluctantOutlineStyle` |
| The hand, over a dock offer: the band the release would make | same method; writes `world.dragEmbedDockBandDeclared = {host, box: host.bandBoxIfDocked payload._dropPolicyProxy(), side}` | `landingAreaStyle` (applied by the reconciler) |
| A window's resize grip: the window it would resize | `FrameGripWdgt._showMyActiveLookInTheWorld` (~147) | `resizeTargetOutlineStyle` |
| A menu row standing for a widget (the hierarchy menu, a chooser) | `MenuItemWdgt` (~533, ~536) → `Widget.turnOnHighlight` / `turnOffHighlight` (~3076) | `namedByARowStyle` |

### 1.2 The reconciler and the widget — `WorldWdgt._addHighlightingWidgets` (~1837), `HighlighterWdgt`

`WorldWdgt.doOneCycle` runs four steps between the layout flush and the paint (~2613):

```coffee
    @pinouts?.reconcile()
    @_addHighlightingWidgets()
    @_updateEditorSelectionOverlay()
    @addDragAffordanceWidgets()

    # here is where the repainting on screen happens
    @_repaintDamagedRects()
```

`_addHighlightingWidgets` keeps one `HighlighterWdgt` per declared target, in two tracking sets
(`currentHighlightingWidgets`, `widgetsBeingHighlighted`) and a back pointer on the widget
(`wdgtThisWdgtIsHighlighting`, declared on `Widget`, ~358). Its parent is the world, or the target's innermost
mapping ancestor:

```coffee
          desiredParent = target._enclosingMappedPlaneRoot() ? @
          desiredParent.add eachHighlightingWidget  if eachHighlightingWidget.parent != desiredParent
          eachHighlightingWidget.coverTarget target
```

`HighlighterWdgt extends RectangleWdgt` (`src/HighlighterWdgt.coffee`): an ephemeral (`_ephemeralOverlay: true`:
left out of hit tests, shadows, copies and saves), layout-inert (`isLayoutInert`, so it never counts as an
island's content), wearing `HighlightOutlineAppearance` or `HighlightWashAppearance`. `coverTarget` lays it over
`target.boxPresentedToOverlays()` with corners from `target.cornerRadiiFollowingMyOutline box`. Its header states
the stacking rule this plan retires: "These widgets are always at the top, so you can always see a widget being
highlighted even if it's (partially) occluded by other widgets."

### 1.3 The dock preview — the last block of `WorldWdgt.addDragAffordanceWidgets` (~1927–1950)

A second `HighlighterWdgt`, `world.dragEmbedDockBandWdgt`, always a child of the world:

```coffee
      bandHost = @dragEmbedDockBandDeclared.host
      bandBox = @dragEmbedDockBandDeclared.box
      bandRadii = if bandHost.isVisuallyTransformed() then undefined else bandHost.cornerRadiiFollowingMyOutline bandBox
      @dragEmbedDockBandWdgt.coverBox (bandHost.mapRectToScreen bandBox), bandRadii
```

Its comment says what that gives on a turned host: "a host inside such an island is washed square, its band on
the screen being the bounding box of a turned rectangle". That is report 2.

The other three blocks of the method (the charging ring, the armed label, the lock badge) follow the POINTER or
the payload, not a window. They stay as they are.

### 1.4 Kept on top — `Widget._bandAboveMe` (~4888)

A raise keeps pop-ups and ephemerals above the widget raised. That is how a world-child highlighter stays above
every window, the hierarchy menu included (a menu is raised under it). It stays, for the other ephemerals.

### 1.5 The precedent — the editor's selection ring (`docs/archive/selection-overlay-unification-plan.md`, 2026-07-21)

The selection ring was a world-attached `HighlighterWdgt` and was moved, for one of the reasons the owner gives
now (a click that raised the window buried it). Today:

- `WorldWdgt._updateEditorSelectionOverlay` (~2262), in the same cycle slot, derives which widget is selected and
  which HOST paints its ring when the ring lies outside the selected widget (a window in its page gutter, a
  viewport in its margin), compares with the last cycle, and on a change invalidates the old and new widgets and
  tells the old and new hosts through a public notification (`noteHostedSelectionRingChanged`, `FrameWdgt` ~2826,
  `ViewportWdgt` ~363: each invalidates itself).
- The ring is painted after the widget's whole subtree, by `Widget._paintEditorSelectionOverlayIfSelected`
  (~3332), called at three tails: `Widget._fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow`
  (~3317), `ClippingWdgt.fullPaintIntoAreaOrBlitFromBackBuffer` (~177, after its border re-draw), and
  `GlassBoxBottomWdgt` (~201, a hand-copied body kept in lockstep).
- The painter is `HighlightOutlineAppearance.paintRing` (a class-level function), shared with the drop outline,
  the page ring (`FrameWdgt._paintPageSelectionRing`, ~2848), the viewport's ring (`ViewportWdgt`, ~385) and a
  selected desktop icon's tile (`DesktopIconAppearance`, ~64).

Its comment on `Widget` (~580) is this plan's argument in one sentence: the selection "is a per-widget decoration
drawn ON TOP of the selected widget -- NOT a separate world/island widget -- so it rides that widget's own
z-order".

### 1.6 The release, and the dock — `ActivePointerWdgt.drop` (~801–935), `FrameWdgt` (~1617–1860)

```coffee
      wdgtToDrop = wdgtToDrop._deferredSettleDeclare => wdgtToDrop._reExpressFigureForPlaneOfNoSettle target
      target._beforeChildDropped? wdgtToDrop unless dockSide?
      ...
      target.add wdgtToDrop, beingDropped: true, positionInPlane: dropPositionInTargetPlane, dockSide: dockSide
      ...
      if wdgtToDrop._materializedBySugar
        wdgtToDrop = wdgtToDrop._unwrapIfIdentitySugar()
```

`_reExpressFigureForPlaneOfNoSettle` keeps the look the payload had on the hand: a sugar figure re-specs its turn
relative to the target's plane (`TransformFrameWdgt`, ~260), and a bare payload landing in a turned plane is
WRAPPED in a fresh compensating island (`Widget`, ~2290). Either way `wdgtToDrop` is an island at the `add`, and
an island at identity dissolves only AFTER it. With `dockSide`, `FrameWdgt._addNoSettle` (~1323) routes to:

```coffee
  _dockFrameNoSettle: (aFrame, side) ->
    payload = aFrame.contents
    dockSpec = @_edgeDockSpecFor aFrame, side
  ...
  _edgeDockSpecFor: (aFrame, side) ->
    payload = aFrame.contents
    unless payload.dockThickness?
```

An island has no `contents`. The preview does not have the fault: it asks `bandBoxIfDocked` of
`payload._dropPolicyProxy()`, the real frame through its sugar wrappers (`Widget._dropPolicyProxy`, ~2277, whose
comment forbids the proxy "at geometry/add sites, which must keep the figure": a dock is the one add where the
figure must NOT be kept, since a band is laid out by its host and has no look of its own to keep).

### 1.7 The pick-out — `Widget._pickOutRotatedFigureNoSettle` (~2206)

```coffee
    island._addNoSettle @                                  # extract me from my old container into the fresh island
    island._applyMoveTo island.position().add (screenCentreBefore.subtract @center())   # re-home so my centre lands where it was
    island
```

`screenCentreBefore` is a point mapped through a rotation, so the offset is fractional. The two sibling re-homes
in the method above it (the arms for a figure that already stands) round:
`figure._applyMoveTo screenCentreBefore.round().subtract figure.extent().floorDivideBy 2` and
`figure._applyMoveTo figure.position().add (screenCentreBefore.subtract centreAfter).round()`.

## 2. What is measured

All on `Fizzygum-builds/latest/index-sw.html` (SWCanvas, the dev build), dpr 1, the real pointer through
Puppeteer, on 2026-12-08. "Prototype" is the same build with a page patch loaded (Appendix A). Pictures:
`Fizzygum-tests/.scratch/highlight-overlays/shots/{today,proto-window,proto-target}/`; the review page the owner
read: `.../review/index.html`.

| # | Scene | Today | Prototype (painter = plane top) |
|---|---|---|---|
| A | Two windows, the back one under the front one. Right-click a rectangle in the back one; point at the menu row naming the back window | The wash covers the front window and the menu itself | The wash lies on the back window, under the front window and under the menu |
| B | A window held over a panel tilted 15°, another window over its corner | The ring is turned and lies under the other window (the highlighter is the island's child) | The same pixels |
| C | A tool column pulled out of a Drawings Maker tilted 15°, held over the left offer it left, released | The preview is an upright box `[356@176 \| 207@444]` on the world. Release: `TypeError … 'dockThickness'`, the frame lands on the desktop, the Error log opens | The preview is the turned band. Release: docked, `dockedFrames.left.length` 1, the band turned with its host |
| D | A straight tool column released on the left offer of a host tilted 15° | Same throw; the frame stays on the hand inside a compensating island (345°) | Docked, turned with its host |
| E | A tool column tilted 15° released on the left offer of a straight host | Same throw; the frame stays on the hand in its island | Docked, straight |
| F | A window nested in a panel tilted 15°, dragged out by its title, dropped on the desktop, resized | On the hand at `676.5176380902051@390.0681483474218`; on the desktop at `102.51763809020508@676.0681483474218`; `NON_INTEGER_GEOMETRY` console errors 6, then 20, then 28 | With the rounded re-home (a separate patch): `677@390`, `103@676`, 0 errors |
| G | The tool column of scene C at the grab | 21 to 23 `NON_INTEGER_GEOMETRY` errors as the band leaves its host | 0 errors with the rounded re-home |

Straight frame, straight host docks today and in the prototype. No suite test does scene C, D, E, F or G.

**The findings, named** (scenes are single letters; findings are F1 to F6, and the unit headings of §5 use them):

- **F1** the dock preview is not turned with its host (scene C, today).
- **F2** a release on a dock offer throws when the frame or its host is turned (scenes C, D, E).
- **F3** a highlight of a target on the plain desktop lies over every window and every menu (scene A).
- **F4** there are two stacking rules, one for plain targets and one for turned ones (scene A against scene B).
- **F5** a figure picked out of a turned container stands between pixels (scenes F, G).
- **F6** a dock preview can be taller than its host (below).

**A steady highlight asks no repaint in the prototype**: the derive ran 353 times through scene C's hold and asked
3 repaints, 243 times through scene B and asked 5, each at a transition. That is the requirement
`HighlighterWdgt`'s header states for the reconciler ("a steady highlight must emit ZERO damage").

**The whole suite under the prototypes** (581 tests, dpr 1, `run-all-headless.js --prelude=`):

| Patch loaded | Result |
|---|---|
| Highlights painted by the plane top, and the dock fix (U3 + U1) | 571 pass, 10 differ: the ten of §6.2 and §6.3, no other |
| The rounded pick-out alone (U2) | 580 pass, 1 differs: `SystemTest_macroTransformFramePickOutStaysRotated`, image 2 (a rectangle just picked out of a turned island stands under a pixel from where its reference has it) |
| Highlights painted by the target itself, and the dock fix (the answer D1 did not take) | 570 pass, 11 differ: the same ten, and `SystemTest_macroCompositeDragsAsUnitIntoScrollPanel` (six pictures: the scroll panel's own 1 px border is drawn over the outer pixel of the ring round it, on all four sides, so 1 px of ring shows where today and under the plane-top rule 2 px do) |

The first run of the first row had an eleventh failure, and it is a finding (F6 below): the prototype painted a
dock preview BELOW its host and left it there.

**F6 — a dock preview can be taller than its host.** `SystemTest_macroPinnedToolbarFontsMenuGreysWithItsTool`
carries a pinned Fonts menu over a Docs Maker. The offer's box is `[409@188 | 582@406]` in a host at
`[400@80 | 600@400]`: 114 px below the host's bottom edge. Today the world-child highlighter shows the overhang;
a painter cannot damage outside itself. The prototype then clipped a highlight to its painter's own box (§5 U3
rule 4) and the test passed unchanged. Whether a band that tall should be offered is a separate question, filed
in BACKLOG under this plan (§10).

## 3. Why it is shaped this way

- **A widget, always on top** was the cheapest form in the Morphic.js ancestry: add a translucent rectangle to
  the world, remove it later. The original reasons the owner recalls still hold as REQUIREMENTS: a highlight can
  mark a place where no widget stands (the dock band), it is transient and never interacted with, and it should
  not meddle with the tree during a gesture. The widget form meets the first and fails the other two: it is
  added to and removed from the tree mid-gesture, and needs five opt-outs to be "not really there"
  (hit tests, shadows, copies, saves, layout).
- **The island re-homing** (R2 of the affine arc) was added when turned targets arrived: a world child cannot be
  turned, so the highlighter moves into the island. It fixed the turn and, unnoticed, gave turned targets the
  other stacking rule.
- **The dock preview** came later (the drag-embed arc) and declared a BOX, not a widget, so it could not ride the
  per-widget channel and got a widget of its own on the world, mapped to the screen: the one highlight left
  without the turn.
- **The dock entry** predates turned figures on the hand; the release path was taught to re-express every payload
  (4D-2b, Bug F) with docks never tried on a turned plane.
- **The pick-out** rounds in two of its three re-homes; the third is the oldest and was written before the
  integer-geometry assertion.

## 4. The argument

1. **The question "out of the tree, yet aware of it" has a known answer in this codebase.** A paint-time record
   has no widget. The one fact of the tree it needs is WHICH widget paints it after its own subtree. Everything
   the owner lists then follows from that widget's own paint: the plane and the turn (it paints in its plane,
   into its island's buffer), the clip, the stacking order (its place in the order, so under any window above it
   and under every menu), the damage (its own invalidation).
2. **It is less code and one mechanism instead of two.** Three classes and a reconciler with two tracking sets
   become one derive step shaped like `_updateEditorSelectionOverlay` and one paint step at the tail that
   already exists. The five opt-outs have nothing left to opt out. The dock preview stops being a special case:
   it is one more record, painted by its host's painter, so it is turned by construction.
3. **The two stacking rules become one**, the one the owner asks for.
4. **The prototype says the cost is the tests' own reading of the old widgets, and nothing else**: ten tests of
   581 differ, two by pictures that show the wash over a menu, eight by reading `HighlighterWdgt`s directly.
5. **The dock and pick-out faults are independent of all this** and are fixed first, each at its cause, each
   with a test that fails today.

## 5. The fix: three units

### U1 — a frame released on a dock offer docks, whatever figure it rides and whatever plane its host is in (F2)

**Rule (D2).** A docked band is laid out by its host and stands in the host's plane: turned with a turned host,
straight in a straight one. The look it had on the hand is not kept. So at a dock, and only there, the payload
SHEDS its figure before the add, and is never wrapped in a compensating island.

**What the rule does not reach.** Only a frame is offered a dock (`_dockBandUnderPointerFor` asks
`payloadPolicy.isFrame?()`, which `FrameWdgt` alone answers), and only a release with `dockSide?` takes this
branch. Every other drop is as it is today and must stay byte-identical: a widget, or the same toolbar, released
on a window's content keeps the look it had on the hand (`_reExpressFigureForPlaneOfNoSettle`: a straight
payload into a turned plane gets its compensating island and stays straight on screen, a turned figure into a
straight plane stays turned, a figure returned to a plane of its own turn dissolves into plain content).

**Shape, proven by the prototype (Appendix A.2).** In `ActivePointerWdgt.drop`, where the payload is
re-expressed, a release with `dockSide?` takes the other branch:

- a sugar figure (`_materializedBySugar`) is set to identity (`_setRotationNoSettle 0`, `_setScaleNoSettle 1`,
  `TransformFrameWdgt` ~330, ~319) and dissolved (`_unwrapIfIdentitySugarNoSettle`, `Widget` ~2330), which
  returns the frame, now the hand's own child;
- a bare payload is returned as it is, whatever the target's plane.

Give it a home of its own beside `_reExpressFigureForPlaneOfNoSettle` (a `Widget` half answering itself, a
`TransformFrameWdgt` half doing the above), named for what it does; the call stays inside the existing
`_deferredSettleDeclare` window, since the cores it calls push a layout the `target.add` settles.

**Check before coding.** (a) An EXPLICIT island (authored, not sugar) carrying a frame: is it offered a dock at
all? The offer asks `payload._dropPolicyProxy()`, which stops at an explicit island. If such a payload can reach
`_dockFrameNoSettle`, the dock must refuse the offer up front (in `_dockBandUnderPointerFor`, ~512), never throw
at the release; the test asserts which. (b) The 4D-1 re-centre block and `_moveGutterDropInsideTarget` run before
the add and move the payload; a dock lays it out afterwards. Under the prototype scenes D and E read no console
error; scene C's first is the pick-out's (F5), so read C again after U2. Leave the two blocks unless the
integer-geometry assertion names them.

**Deleted by it:** nothing. **Tests:** §6.1 T1.

### U2 — a figure picked out of a turned container stands on whole pixels (F5; D3)

One change in `Widget._pickOutRotatedFigureNoSettle`: the re-home offset is rounded, as in its two siblings:

```coffee
    island._applyMoveTo island.position().add (screenCentreBefore.subtract @center()).round()
```

Proven by the prototype (Appendix A.3): scenes F and G read 0 errors, the figure at whole coordinates on the hand
and after the drop. The figure moves by at most half a pixel at the grab.

**Then look once at the drop-in side:** `drop`'s 4D-1 block moves a payload to
`virtualCentre.subtract wdgtToDrop.extent().floorDivideBy 2`, where `virtualCentre` comes from
`screenPointToMyPlane`. T2 asserts whole coordinates after a drop INTO a turned container too; if it fails, the
fix is the same rounding at that site, not a guard where the assertion fires.

**Tests:** §6.1 T2. **Pictures:** one, measured: `SystemTest_macroTransformFramePickOutStaysRotated` image 2 moves (the figure on the hand stands within half a pixel of where its reference has it). Look at it with `fg diffpage`, then recapture it at both densities and both pointers.

### U3 — a highlight is a record its painter paints (F1, F3, F4)

**The rules.**

1. **Producers do not change.** The two declaration slots of §0.4 stay; so do the four producers of §1.1 and the
   five style factories.
2. **The world derives, once a cycle, where `_addHighlightingWidgets` runs today:** a `Map` painter → list of
   records, each a VALUE: `{style, box, radii}`, the box in the painter's plane. For a declared target the box
   is `target.boxPresentedToOverlays()` and the radii `target.cornerRadiiFollowingMyOutline box`; for the dock
   band the box is the declared one and the radii `host.cornerRadiiFollowingMyOutline box` (in its plane, so
   always, the turned host included: the "washed square" exception goes). A target that is destroyed or on no
   screen (`isOrphan()`) yields no record. The world is named by a producer: the target, Attach, new-parent and
   bind choosers list it as a "Desktop" row (`world.plausibleTargetAndDestinationWidgets` includes the world
   itself), and hovering that row declares the world. By the owner's ruling D5 its wash lies on the bare desktop,
   under every window and menu: the world is its own painter (the climb of rule 3 starts and stops there), and
   it paints its records right after its own fill, before its children, never at a tail.
3. **The painter (D1).** The outermost widget that shares the target's plane: climb from the target
   while the parent is neither the world nor the hand and does not map the plane of the child climbed through
   (`parent.mapsPlaneOfChild?(child)`). For a target in a window on the plain desktop that is the window; for a
   widget standing on the desktop itself, or inside a composite standing there, the widget or the composite (so
   a highlight never lies over a separate desktop widget in front of its target); inside a turned island, the
   island's content; inside a scrolled pane, the pane's content. The box needs no mapping, because painter
   and target share a plane. The dock band's painter is its host's painter. So "over everything" holds
   inside one window or one composite, and stops there: where two separate desktop widgets overlap, the
   highlight of the back one is covered by the front one, as it is covered by another window.
4. **A highlight never leaves its painter.** It is clipped to what shows of the painter (its own box where it
   clips its children, its full bounds otherwise). F6 is why: a painter's invalidation cannot reach outside it.
5. **Damage is the painter's own.** The derive compares the new map with the last one, painter by painter, by
   value (same records in the same order: form, colour, alpha, box, radii). A painter whose records differ, or
   that gained or lost them, is TOLD through a public notification and invalidates itself, the way
   `noteHostedSelectionRingChanged` does (widget-citizenship point 2, `lint-and-static-checks.md`, the
   invalidation-receivers row: the world never reaches into a widget's `_changed`). A painter that left the
   screen is not told. A steady highlight tells nobody: assert it (§6.1 T3).
6. **The paint.** At the three tails of §1.5, after the selection overlay, never in the shadow pass: one `Map`
   read (`undefined` on the common path), then per record: clip to box ∩ rule 4 ∩ the damage, the style's alpha,
   logical pixels, origin at the box, then the ring (`paintRing … theme.dropOutlineWidth, radii, color, true`)
   or the wash (one `fillRoundRect` over the box at `ringEdgeRadii radii, 0`). Spell the scope the way
   `Widget._drawSelectionOverlay` and `FrameWdgt._paintPageSelectionRing` do (`calculateKeyValues`,
   `clipToRectangle`, `useLogicalPixelsUntilRestore`, `translate`): they are proven in an island's buffer. One
   tail method that paints both the selection overlay and the highlights keeps the three call sites, and the
   `GlassBoxBottomWdgt` lockstep, at one line each.

**What is deleted** (the mandate: nothing redundant is left):

- `src/HighlighterWdgt.coffee`, whole. Its header's account of ring and wash, and the five factories, move to
  the painter class below.
- `src/HighlightWashAppearance.coffee`, whole; the instance half of `HighlightOutlineAppearance`
  (`paintIntoAreaOrBlitFromBackBuffer`, `_outlineRadii`, `_ringRadii`). What remains is class-level: `paintRing`,
  `ringEdgeRadii`, a `paintWash` beside them, the factories. A class that skins no widget is not an Appearance:
  rename it for what it is (one file, class name = file name), and update its five callers
  (`Widget` ~620, `FrameWdgt` ~2861, `ViewportWdgt` ~385, `DesktopIconAppearance` ~64, and the comments in
  `Theme`, `BoxyAppearance`).
- `WorldWdgt._addHighlightingWidgets`; the fields `currentHighlightingWidgets`, `widgetsBeingHighlighted`,
  `dragEmbedDockBandWdgt` and their writes (constructor ~610, the two teardown sites ~3413 and ~3518, ~3618);
  `Widget.wdgtThisWdgtIsHighlighting` (~358); the dock-band block of `addDragAffordanceWidgets`.
- The comments that describe the old way: `WorldWdgt` ~318, ~2244, ~3508–3517; `Widget` ~362, ~580, ~3073,
  ~3420, ~3448; `ActivePointerWdgt` ~597–603; `HighlighterWdgt` mentions in `Theme` (~434, ~450),
  `PinoutsOverlay` (~71); `buildSystem/check-layering.js` (~344 names the reconciler).
- **Kept:** the teardown's `@widgetsToBeHighlighted.clear()` (a declaration surviving a reset would paint on the
  next world) with the derived map emptied beside it; `_ephemeralOverlay`, `isEphemeral`, `_bandAboveMe` (the
  charging ring, the label, the badge and the pin-out labels still use them); `Widget.turnOnHighlight` and its
  `@highlighted` flag.

---

## 6. Tests

Macro SystemTests, the only style (`Fizzygum-tests/CLAUDE.md`, the `/author-macro-test` skill). Each new test:
its four descriptive fields; proven with a FOLLOWER on both pointers; **one plant per rule it asserts**, seen
failing by that rule (a page plant through `--prelude=`), on the FINAL build. A finger cannot hover: a test
whose subject is a hover wash declares `pointerKinds: ["mouse"]` with its reason. `fg build` once after adding a
test (the macro gates read it).

### 6.1 New

- **T1 — a turned frame docks (U1).** Scenes C, D, E and the straight control, each asserting: the dock arms;
  after the release `host.dockedFrames[side].length` is 1, the frame's parent is the host, the hand carries
  nothing, no error was caught; the band's accumulated turn equals its host's. One screenshot of scene C docked.
  Today: C, D and E fail on `INPUT_ERROR`.
- **T2 — a picked-out figure stands on whole pixels (U2).** Scenes F and G: the figure's and its content's
  position are whole on the hand, after the drop on the desktop, after a resize; and after a drop into a
  container tilted 15°. Today: fails on `NON_INTEGER_GEOMETRY` (a gate token) at the grab.
- **T3 — a highlight lies in its window (U3).** (a) Scene A, a screenshot: the wash under the front window and
  under the menu, plus the value: the record's painter is the back window. (b) The dock preview on a host tilted
  15°: the declared box equals the docked band's box in the host's plane after the release (the existing
  "preview is the band it makes" assertion, now true on a turned host), and a screenshot. (c) A steady highlight:
  across N cycles with the pointer still, the world pushes no damage. (d) F6: a preview taller than its host
  paints nothing outside the host (screenshot after the drag ends: the desktop below the host is clean).

### 6.2 Recaptured (pictures that show a wash over a menu)

`SystemTest_macroHierarchyMenuHoverHighlightsExactSubtree` (images 2, 3, 4) and
`SystemTest_macroTargetingHighlightsCandidateWidget` (images 2, 3). Look at each with `fg diffpage <test>`: the
only change is the menu covering the wash where they overlap. Then `fg recapture --auto --dprs=1,2`, and the same
with `--pointer=finger` (BACKLOG's "G-D follow-up — two hover-wash tests replay under a finger" is about these
two tests' finger runs: read it first, and close it if this unit settles it).

### 6.3 Rewritten (they read the widgets this plan deletes)

Each keeps what it asserts and changes how it reads it: the declaration (`world.widgetsToBeHighlighted`,
`world.dragEmbedDockBandDeclared`) and the derived record (through one public read on the world, e.g. "the
records painted by this widget"), never a private field.

| Test | Reads today |
|---|---|
| `macroDockPreviewIsTheBandItMakes` | `world.dragEmbedDockBandWdgt.screenBounds()`, `…appearance instanceof HighlightWashAppearance` |
| `macroSecondBandJoinsItsSide`, `macroToolbarDocksAtTheDepthItFloatsAt` | `world.dragEmbedDockBandWdgt.screenBounds()` |
| `macroDocumentKeepsItsMargin`, `macroViewModeWindowOffersNoDockSlot` | `Array.from(world.currentHighlightingWidgets).filter (h) -> h.wdgtThisWdgtIsHighlighting is w` |
| `macroHighlightTracksRotatedIslandTarget` | the highlighter's class and parent (its subject becomes: the record's painter is inside the island, and the picture is turned) |
| `macroWindowGripStrip` | `Array.from(world.currentHighlightingWidgets)[0]` and its place in the world's children ("the outline stands in front of the window the press raised": now true by construction; assert the record's painter is that window) |
| `macroWindowKeepsItsSizeRoundATiltedContent` | `island.children.some(…)` for the drag's outline |

Comments only: `macroTargetingHighlightsCandidateWidget` (~14), `macroInspectorDoorOpensOnAMember` (~100).

### 6.4 The serialization rig

`Fizzygum-tests/scripts/serialization-roundtrip-headless.js` uses a live `HighlighterWdgt` as its EXAMPLE of an
ephemeral (~2890–2915, ~3835–3871, ~3951–3957, and the comments at ~4483, ~4739), and
`scripts/lib/serialization-expectations.js` (~130) names it. The rules it checks (an ephemeral is absent from a
snapshot and from a copy at any depth; a reset leaves no declaration behind) stay true for the ephemerals that
remain. Re-point each check at one of them (the drag label or the lock badge, both `_ephemeralOverlay` world
children; a pin-out label for the in-an-island case), keep each check's premise assertion, and re-run the rig's
own bite-proof (`serialization-roundtrip-selftest-headless.js`). The check that a load does not RE-MATERIALISE a
highlighter becomes: a declaration alive at a load paints nothing on the restored world.

### 6.5 Inspector member lists

`Widget` and `WorldWdgt` lose and gain members, so pictures of inspector member lists move (a prototype that only
replaces method bodies does not predict these). Derive the set (`node scripts/derive-inspector-churn-set.js
--check`), look at each, `fg recapture-inspector`. This is expected churn, not a finding.

## 7. Risks, and what answers each

- **R-a The island buffer.** A highlight painted by a widget inside an island is part of that island's buffer.
  The painter's own invalidation marks the buffer (`transforms.md` §8.1); the `islandtruth` gauntlet leg checks
  every cycle that a buffer equals a fresh raster. The prototype's scenes B and C are right in a buffer.
- **R-b A painter that clips its children inside a rounded outline.** The tail runs outside that clip, so a wash
  must round its own corners: `cornerRadiiFollowingMyOutline` is what does it, for the band box too. Check a
  wash reaching a rounded window's corner at dpr 1 and 2 (the owner's grey tell: a pixel of a tone nothing names).
- **R-c Occlusion culling.** The world paints from the frontmost opaque coverer of a damage rect. A highlight
  under such a coverer is rightly not painted. The suite under the prototype shows no missed paint; the `paint`
  audit leg is the check. `docs/plans/occlusion-culling-plan.md` §"Inheritance trap" names `HighlighterWdgt` as
  a translucent `RectangleWdgt` the cull must not take for opaque: that trap goes with the class; update the
  plan's text.
- **R-d dpr 2 and WebKit.** Measured at dpr 1 on Chrome only. The gauntlet's dpr 2, WebKit and finger legs
  decide; the recaptures are taken at both densities and both pointers.
- **R-e Whole-painter repaint.** A highlight change repaints its painter, which on the desktop is a window.
  Today's highlighter damages its own box, which for a ring round a window is the window too. Changes happen at
  transitions, not per frame. Measure one drag across three receivers in a large window on the SW page before and
  after; if a transition costs more than a frame, damage the record's box instead (the old one and the new one)
  and say why.
- **R-f A target on the hand, or the world as a target.** Rule 2 and rule 3 name both; T3 holds a case of the
  first if a producer can reach it. The second is reached (the choosers' "Desktop" row): D5 rules its look, and
  occlusion culling agrees with it, since a window covering a damaged rect hides the desktop's wash there as it
  hides the desktop.
- **R-g Gates the change meets.** New world fields are reset with the world (`WORLD_CONSTRUCTION_DRIFT`) and
  never saved; a new method name meets tier-naming's table (run its self-test before the gauntlet); the dead
  methods and unresolved sends gates see every leftover of the deleted classes, the harness and `scripts/`
  included (`Fizzygum-tests/CLAUDE.md`: grep the WHOLE tests repo for a deleted member).

## 8. Cost, and the owner's rulings

| | Question | Ruled (owner, 2026-12-08) | Not taken |
|---|---|---|---|
| **D1** | Who paints a highlight | The outermost widget of the target's plane: a highlight shows its target's whole area over everything in its own window, as a browser's inspector does, and lies under other windows and menus | The target itself: exactly the selection ring's rule; what overlaps the target in its own window covers the highlight (measured: one more test differs, the ring round a scroll panel half covered by the panel's own border) |
| **D2** | A docked band takes its host's turn | Yes: turned with a turned host, straight in a straight one | Keep the look it had on the hand (a band at its own angle inside a host: no layout for it exists) |
| **D3** | The pick-out re-home is rounded | Yes: at most half a pixel at the grab | — |
| **D4** | Landings | One: U1, U2, U3, one gauntlet | U1 + U2 first with their own gauntlet, U3 after |
| **D5** | The world as a target (a chooser's "Desktop" row, hovered); found during execution, ruled the same day | Its wash lies on the bare desktop, under every window and menu, as D1 has a window's lie under the windows in front: the world paints it right after its own fill, before its children | No highlight at all (the row's only cue lost); the wash over everything, today's look (against D1, and occlusion culling skips the world's own paint where an opaque window covers the damage) |

Cost: three classes become one painter class; one reconciler becomes one derive step; eight tests
are rewritten, two recaptured at two densities and two pointers, the serialization rig re-pointed, the inspector
member-list pictures recaptured; three new tests.

## 9. Verification protocol

Per unit: its new test fails first, for §2's reason; `/Users/davidedellacasa/code/Fizzygum-all/fg build`;
the test passes; its plants bite; `node Fizzygum-tests/.scratch/highlight-overlays/scenarios.js` reads as §2's
prototype column with NO patch loaded; `/Users/davidedellacasa/code/Fizzygum-all/fg presuite` (never piped),
green apart from §6's predicted set for the unit.

After U3: `grep -rn "HighlighterWdgt\|HighlightWashAppearance\|currentHighlightingWidgets\|widgetsBeingHighlighted\|wdgtThisWdgtIsHighlighting\|dragEmbedDockBandWdgt\|_addHighlightingWidgets"`
over `Fizzygum/src`, `Fizzygum/buildSystem` and the whole of `Fizzygum-tests` (not `automation-assets`) returns
nothing; over `Fizzygum/docs` only `archive/` and this plan.

Close: the owner sees every moved picture (a local HTML page, real renders); the recaptures of §6.2 and §6.5;
`fg doc-narration`; then ONE `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`
in the background, 21 legs. A leg that fails in-wave and passes alone is a load flake, said so. Then §10, and
the commit proposal (message in a file, `git commit -F`), and wait for the owner.

## 10. Docs to update at the close (present tense, woven in, no changelog prose)

- `docs/architecture/visual-design-system.md` (~676, ~702, ~709): a highlight's two forms, who paints them.
- `docs/specs/drag-embed-interaction-spec.md` (~101–102, ~187–188, ~404–405, ~414): the candidate ring and the
  dock band are records, the band turned with its host; the ephemerals that remain.
- `docs/architecture/layout.md` (~44): the cycle's pre-paint steps.
- `docs/architecture/toolbars.md` (~147): the dock preview; a frame docks from any figure into any plane (U1).
- `docs/architecture/serialization-duplication-reference.md` (~167): the ephemerals' example.
- `docs/architecture/transforms.md`: the pick-out's re-home is whole (U2); a highlight in an island is its
  painter's paint.
- `docs/plans/occlusion-culling-plan.md` (~6, ~172–176, ~349) and `docs/plans/affine-transforms-plan.md`,
  `docs/plans/inspector-overhaul-plan.md`: their mentions of `HighlighterWdgt`.
- Neither `Fizzygum/CLAUDE.md` nor `src/macros/CLAUDE.md` names these classes (checked 2026-12-08): nothing there.
- `docs/BACKLOG.md`: this plan's section holds five items, filed when it was authored. U1 closes the first, U3
  the second and third, U2 the fourth; the fifth (F6, a dock offer taller than its host) stays open as the
  owner's question. Close also "An inert child (a highlight, a drag outline) added inside a tracking island
  re-lays every tracking ancestor" if no inert child of the kind is left (it names exactly these two). An item
  fits 325 characters.
- Archive move of this plan, its `archive/INDEX.md` line, the ledger section.

## 11. Rejected alternatives (do not re-attempt)

- **Keep the widget, parent it into its target's window as inert chrome.** It gives the stacking order and the
  turn with a smaller diff, and deepens exactly what the owner wants less of: a widget added to and removed from
  a window's children mid-gesture, with the five opt-outs, the island single-content exception, and the open
  BACKLOG item that an inert child re-lays every tracking ancestor.
- **A third stacking slot for highlights ("over the windows, under the pop-ups").** It answers the menu and not
  the windows, and adds a band to `_bandAboveMe` for one consumer.
- **Painting highlights in a world-level pass after everything, clipped to the target's window's visible
  region.** It needs the visible region of a window under others (the cull's data, per damage rect), and a
  separate transform for a turned window: two things the painter's own paint gives for free.
- **The target paints its own highlight (the selection ring's rule, no climb).** Not taken (D1, owner,
  2026-12-08). What overlaps the target inside its own window covers the highlight, and a scroll panel's own
  1 px border is drawn over the outer pixel of the ring round it (§2's suite table: one more test differs, six
  pictures).
- **Keep the highlight widgets and only parent the dock-band one into its host's plane**
  (`(bandHost._enclosingMappedPlaneRoot() ? @).add`, `coverBox bandBox, radii` in the host's plane). It turns
  the preview and leaves the two stacking rules, the reconciler and the three classes; the owner ruled for U3.
- **A docked band that keeps the look it had on the hand.** Not taken (D2). A band at its own angle inside a
  host has no layout: the host lays a band out along its edge.
- **Fixing the dock throw by guarding `_edgeDockSpecFor` (`aFrame.contents?`) or by passing the proxy at the
  add.** The first hides the cause and docks nothing; the second leaves the island on the hand with no content.
- **A guard at the integer-geometry assertion, or rounding where a bounds is committed.** The value is wrong
  where it is produced (§1.7).

## 12. References

- `docs/archive/selection-overlay-unification-plan.md` — the precedent.
- `docs/archive/INDEX.md` — the landing-area wash, the drag-embed arc, the affine arc's R2.
- `docs/architecture/transforms.md` §8.1 — what an island keeps, and its standing check.
- `docs/architecture/lint-and-static-checks.md` — the invalidation-receivers row of §3, the three classes of a
  finding (§3b), the sanction-marker table.
- `docs/specs/drag-embed-interaction-spec.md` — the dwell-to-arm machine and the ephemerals.
- `Fizzygum-tests/DETERMINISM.md` — before trusting a picture that differs run to run.

## BACKLOG ledger

The five items this plan was opened with, as BACKLOG held them (section "plans/highlights-paint-time-records-plan.md"):
- [x] A toolbar cannot dock when it, or its host, is tilted: the release throws (`dockThickness` of undefined in
      `FrameWdgt._edgeDockSpecFor`) and the frame lands on the desktop or stays on the hand. Reachable, medium. —
      CLOSED: U1 (`SystemTest_macroAToolbarDocksWhateverTheTilt`).
- [x] A highlight of a target on the plain desktop (drop ring, hover wash, dock preview) lies over every window
      and over the menu that asks for it; a turned target's lies at its island's place. Reachable. — CLOSED: U3
      (`SystemTest_macroAHoverWashLiesInItsWindow`).
- [x] The dock preview on a tilted host is the upright bounding box of the band, on the world, not the turned
      band. Reachable. — CLOSED: U3 (`SystemTest_macroADockPreviewLiesInItsHost`).
- [x] A figure picked out of a tilted container stands between pixels (`Widget._pickOutRotatedFigureNoSettle`
      re-homes by an unrounded offset): `NON_INTEGER_GEOMETRY` errors at the grab, and no test does the gesture.
      Reachable. — CLOSED: U2 (`SystemTest_macroAPickedOutFigureStandsOnWholePixels`).
- [ ] A dock offer can be taller than its host (§2 F6). — LEFT OPEN in BACKLOG as the owner's question; the wash
      now stops at the host's edge (`SystemTest_macroADockPreviewLiesInItsHost`, image 1), the band does not.

Closed by it from another section ("archive/scroll-indicators-plan.md"):
- [x] An inert child (a highlight, a drag outline) added inside a tracking island re-lays every tracking ancestor
      (`Widget._invalidateLayout` does not ask `isLayoutInert`): idempotent, one per hover over an island target.
      Reachable, low. — CLOSED: U3, with nothing to re-lay: a highlight is no child any more, and the drag outline
      the item names was the same widget in its outline form. Noted, not queued: the mechanism stands for the two
      layout-inert children left, a caret and a halo's resize handles, added inside a tracking island once per
      edit or per halo, never per hover; unmeasured.

Noted, not queued (found at the close):
- The inspector churn set's derivation (`Fizzygum-tests/scripts/derive-inspector-churn-set.js`) cannot see a
  member list whose END moves: its plant adds a name sorting first, and a list scrolled to keep its selected row
  in view shows the same picture. This plan changed members after such a row and moved
  `macroInspectorGreyedVerbsSayWhy` (image 1), which the set does not list; the recapture's completeness gate
  caught it. Low: a recapture names it. The derivation itself ends INVALID on a green tree for the reason BACKLOG
  already holds ("The churn-set derivation ends INVALID on a no-picture test that fails its plant by design").

## Appendix A — the prototype harness (`Fizzygum-tests/.scratch/highlight-overlays/`, gitignored)

**A.1 The files.** `scenarios.js` plays scenes A to E on `index-sw.html`
(`node scenarios.js [--only=A,B,C,D] [--deg=15] [--mode=window|target] [--dpr=1] [--out=<dir>]`; no `--mode` is
today's build) and writes pictures and `results.json`. `pickout-fraction.js` and `pullout-trace.js` play scenes F
and G (`--fix` loads the rounded pick-out). `proto-paint-time.js` is the highlight and dock patch,
`proto-pickout-round.js` the pick-out patch; `suite-prelude-window.js`, `suite-prelude-target.js` and
`suite-prelude-pickout-round.js` are the same patches as `--prelude=` files for the runners; the three
`suite-under-*.log` files are the suite runs of §2. `review/index.html` is the page the owner read.

**A.2 The dock patch, whole** (it acts through the two re-expression methods because a page patch cannot edit the
middle of `drop`; the source change is U1's, in `drop`):

```js
const origDrop = ActivePointerWdgt.prototype.drop;
ActivePointerWdgt.prototype.drop = function (forced) { window.__dockingSide = undefined; return origDrop.call(this, forced); };
const origRelease = ActivePointerWdgt.prototype._releaseTargetFor;
ActivePointerWdgt.prototype._releaseTargetFor = function (...a) { const r = origRelease.apply(this, a); window.__dockingSide = r.dockSide; return r; };
for (const C of [Widget, TransformFrameWdgt]) {
  const orig = C.prototype._reExpressFigureForPlaneOfNoSettle;
  C.prototype._reExpressFigureForPlaneOfNoSettle = function (target) {
    if (!window.__dockingSide) return orig.call(this, target);
    window.__dockingSide = undefined;
    if (!this._materializedBySugar) return this;
    this._setRotationNoSettle(0); this._setScaleNoSettle(1);
    return this._unwrapIfIdentitySugarNoSettle();
  };
}
```

**A.3 The pick-out patch:** `_pickOutRotatedFigureNoSettle` re-stated in JavaScript with its last line
`island._applyMoveTo(island.position().add(screenCentreBefore.subtract(this.center()).round()))`.

**A.4 The highlight patch, in outline** (the file is the authority; `MODE` is `window` or `target`):

```js
const topInPlane = (w) => { let p = w;
  while (p.parent && p.parent !== world && !(p.parent.mapsPlaneOfChild && p.parent.mapsPlaneOfChild(p))) p = p.parent;
  return p; };
const painterOf = (w) => (MODE === 'target' ? w : topInPlane(w));
// WorldWdgt._addHighlightingWidgets is replaced by a derive: a Map painter -> records, one per declared target
// ({style, boxOf: target.boxPresentedToOverlays(), radiiOf: target.cornerRadiiFollowingMyOutline(box)}) and one
// for the declared dock band ({landingAreaStyle, box, band.host.cornerRadiiFollowingMyOutline(box)}, painter =
// painterOf(band.host)); each painter's records are signed (key|form|colour|box) and a painter whose signature
// changed, appeared or went gets _fullChanged() (the prototype's shortcut for rule 5's notification).
// addDragAffordanceWidgets runs with the band declaration hidden, so no band widget is made.
// Widget._paintEditorSelectionOverlayIfSelected is wrapped: after the original, outside the shadow pass, for each
// record of world.__overlaysByPainter.get(this):
const own = (this instanceof ClippingWdgt) ? this.bounds : this.fullBounds();     // rule 4
const part = box.intersect(own).intersect(clip).round();
ctx.save();
ctx.clipToRectangle(part.left() * dpr, part.top() * dpr, part.width() * dpr, part.height() * dpr);
ctx.globalAlpha = style.alpha == null ? 1 : style.alpha;
ctx.useLogicalPixelsUntilRestore();
ctx.translate(box.left(), box.top());
if (style.form === 'outline') HighlightOutlineAppearance.paintRing(ctx, box.width(), box.height(), WorldWdgt.theme.dropOutlineWidth, radii, style.color, true);
else { ctx.fillStyle = style.color.toString(); ctx.fillRoundRect(0, 0, box.width(), box.height(), HighlightOutlineAppearance.ringEdgeRadii(radii, 0)); }
ctx.restore();
```

What the prototype does NOT do, and the source change must: remove the classes; notify through a public method;
keep records as values; handle a target on the hand; anything at dpr 2.
