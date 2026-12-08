# A turned figure always shows its content (the island buffer cache: cache ON ≡ cache OFF)

**STATUS: AUTHORED 2026-12-08 — ✅ COMPLETE 2026-12-08, ARCHIVED.** One landing (D1), executed the same day in the
order of §9: U0 first (the two tests and the `islandtruth` leg, every case and both findings seen failing on the
code as it stood), then U1 (the float-drag shortcut and `noteCarriedWidgetChanged` deleted), U2 (a widget painted
into a buffer records two places on that buffer and the island; the lanes map them at flush), U3 (a widget that is
not showing marks the buffers above it), U4 (pending buffer damage kept relative to the slot). The 22 scenes read 0
at dpr 1, dpr 2 and 33°; the island-truth profile is empty over the whole suite; its bite-proof plants all four
rules. §8's rows on the landed source: SW dpr 1 at 15° with the plot stepping 73.1 ms a frame (13.5 fps), nothing
stepping 12.8, straight 5.9; SW dpr 2 at 15° 302.9; native 1.7 and 2.0. References moved, each shown to the owner
first: the member lists of three inspector tests (`Widget`'s new members; mouse and finger, dpr 1 and 2), and the
finger shot of the two tests that hold §6.2's tie, by its one pixel, now the mouse shot byte for byte (the old
finger reference pinned a screen pixel its buffers do not give). The living truth: `docs/architecture/transforms.md`
§8.1 (everything an island keeps about its content is kept relative to its slot; the standing check) and §8.2.
Closed by `fg gauntlet` OK, 21/21 legs, 2026-12-08 (load-flake warning: `selftests`, `paint`, `settle` and `refs`
timed out in parallel on a loaded machine and passed run alone; no leg reported a finding).

The plan as it was written follows, unchanged. Written to be executed COLD by an LLM/engineer with ZERO
prior context: everything needed is in this file or one named-doc hop away. It comes from a measured investigation
with runtime prototypes (22 scenes, the whole suite run under the prototypes, no source changed at any point); every
citation was re-read against both repos on the day it was written. **Line numbers drift: the method name and the
quoted code are the authority, grep them fresh.**

The owner's standing rules apply throughout: ask before any commit or push, never recapture a reference silently,
raise a ratchet with a dated reason rather than contort the design, `fg` only by its absolute path.

**The owner's rulings (2026-12-08; §8), all four settled:** D1 the scope is all four causes, in one landing; D2 the
2015 shortcut is deleted; D3 content inside a carried figure is rastered while it changes, at the cost §8 measures;
D4 the standing check is a gauntlet leg of its own.

**Mandate.** Not "a carried rotated window's content repaints". After this plan there is no way, by hand or by code,
to make a turned or scaled figure show anything other than what a fresh raster of its content would show — while it is
carried, after it moved, turned, scaled, was scrolled, was hidden, was covered, or sat off the world — and a check
that runs over the whole suite sees the class, so it cannot come back unseen.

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

The rotated-window drag arc ([`../archive/rotated-window-drag-plan.md`](../archive/rotated-window-drag-plan.md),
closed 2026-12-08) made a rotated window drag at frame rate. Its probes found a fault it did not own, filed as the
owner question **B9**: *a carried rotated window's content stands still on screen until the drop.* A 3D plot inside
the window stops turning while the window is carried, and jumps to its current frame when it lands. The owner ruled it
a fault on 2026-12-08 and asked for this plan.

### 0.3 The critical reframe — B9 is one of six faults of one kind

A turned or scaled widget lives in an **island** (`TransformFrameWdgt`). The island keeps its content as a picture, the
**buffer**, rastered un-transformed once and warped at every composite, so a drag or a turn costs no re-raster
([`../architecture/transforms.md`](../architecture/transforms.md) §8.1). The cache is meant to be invisible: with
`WorldWdgt.islandBufferCacheEnabled` off every composite rasters the content afresh, and the screen must be the same
either way ("cache ON ≡ cache OFF", the subject of `SystemTest_macroIslandBufferCacheByteIdentity`).

The investigation measured **six ways the contract breaks today**, B9 among them (§2), and they reduce to **four
causes**, all in the same 150 lines of the damage machinery:

| | Cause | Faults |
|---|---|---|
| **R1** | A float-dragged widget's `_changed` never reaches the damage lanes (a 2015 shortcut) | V1 (= B9) |
| **R2** | A widget inside a buffer remembers *where it was painted* as a place on the SCREEN and in the island's plane, taken when the buffer was last rastered. The buffer outlives the island moving, turning, scaling and being scrolled; those records do not | V2, V3, V4 |
| **R3** | A widget that is not showing on screen skips its "where I am now" lane entirely, the buffer's share included | V6 |
| **R4** | Buffer damage that waits for a repaint is kept in the island's plane, so it is misplaced once the island moves | V5 |

**One principle answers all four.** The buffer is a picture of the island's content, kept relative to the island's
slot. So: (a) everything kept with it is kept relative to the slot too, as its pixels and its warped layer already
are; (b) it is told of every change to its content, whether or not the change can be seen now; (c) the screen is told
through the island as it stands when the damage is flushed, never through a place remembered from an earlier paint.

B9 alone is a one-branch deletion (U1). It is planned together with the rest because the six faults share one oracle,
one set of 150 lines and one reading of the code, and because fixing R1 alone makes V2 easier to reach: content that
keeps changing while its window is carried is exactly content whose records are stale.

**It is not only animated content, and the suite already meets it.** Four existing tests carry a tilted figure whose
SELECTION RING changes during the carry, and on today's code the carried figure shows the old ring until the drop,
570 to 1624 wrong pixels a frame (§2). No screenshot is taken mid-carry, and the drop repaints the whole slot, so all
four pass.

### 0.4 Words used here

- **island**: a `TransformFrameWdgt` (or its subclass `TrackingTransformFrameWdgt`, what `setRotationDegrees` /
  `setScaleFactor` wrap a plain widget in) whose `transformSpec` is not the identity.
- **slot**: the island's own `@bounds`, the un-transformed box its content is laid out in. **content plane**: the
  plane the island's children live in. Their `@bounds` are absolute in it, and move with the slot when the island moves.
- **buffer**: `_islandBuffer`, a canvas the size of the slot. Buffer pixel (0,0) is the slot's top-left, so a place on
  the buffer is a place **relative to the slot's origin**.
- **the lanes**: `WorldWdgt._fleshOutFullDamage` and `_fleshOutDamage`, which turn each widget that called
  `_fullChanged()` / `_changed()` into damage rects. Each has a **source** half (where the widget's pixels were) and a
  **destination** half (where they are now).
- **deposit**: `TransformFrameWdgt._depositIslandBufferDamageRect`, "raster this part of my buffer again".
- **the truth**: the screen after a whole-world repaint with the buffer cache off.

---

## 0.5 How to run this plan cold

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos clean, the build FRESH (else `fg build`).
   No `fg` run in progress.
2. Read this file whole. Then read, by name, the code §1 quotes, and `docs/architecture/transforms.md` §8, §8.1, §8.2.
3. Reproduce §2's "today" column before changing anything: `Fizzygum-tests/.scratch/carried-island/matrix.sh none`
   (Appendix A; the directory is gitignored scratch on the authoring machine — if it is missing, Appendix A's recipes
   rebuild the scenes, and §6's tests are their durable form). A scene that does not reproduce: stop and reconcile.
4. Units in order: **U0 → U1 → U2 → U3 → U4**, then the Close (§9). U0 writes the two tests and the standing check
   and SEES THEM FAIL on the current build, each case with the magnitude §2 gives. Then, for each fix unit: make the
   source change; `fg build`; its cases pass; its matrix rows read 0; the standing check's findings for it are gone;
   `fg presuite` is green.
5. One `fg gauntlet` at the end, launched once in the background with a log. Then docs (§10), BACKLOG, the archive
   move, and the commit proposal to the owner.

**Stop and ask** when: a reference picture moves (none is expected, §7 R-a); the standing check reports a finding
outside the list §6.2 expects; a gate finding is an invariant (not a budget or a convention); two fix shapes for one
unit have been falsified (the model is wrong, re-frame with the owner); a ruling of §8 turns out not to fit what
the code does.

**Never**: run a suite while a puppeteer probe runs (the probe's timings and the suite's both go wrong); pipe a gating
`fg` call; `git stash`; edit sources while an `fg` run is in progress.

---

## 1. The mechanism today (exact current state)

### 1.1 The buffer — `Fizzygum/src/TransformFrameWdgt.coffee`

- `_refreshIslandBuffer` (~657) decides, per composite: cache not active (`_islandBufferCacheActive()`: the global
  switch and the island's own `cachesBuffer`) → a throwaway raster; no buffer, a slot EXTENT change or a stale glyph
  epoch → a full rebuild; pending damage → a partial rebuild of each rect; else reuse. Its header: *"A pure slot MOVE
  keeps the buffer: content and origin move together"*.
- `_rasterizeIslandContent` (~710) is the one place the buffer's pixels change. While the content paints it sets
  `world.paintingIntoIslandBuffer = @` (cache on OR off; not for a picture) and restores the previous value, so inside
  it the flag always names the INNERMOST island being rastered.
- `_freshRasterForAPicture` (~690) rasters the content into a fresh canvas for a PICTURE of the island: the buffer
  and its bookkeeping are left as they were, and no descendant records anything. The standing check (U0) is built on
  it.
- `_depositIslandBufferDamageRect` (~602) records pending damage in `_islandBufferDamageRects`, a coalesced list of
  rects **in the content plane (absolute)**: `damage = aRect.expandBy(1).growBy world.damageRectMargin`. The refresh
  reads them back as `clip = damageRect.intersect slot`.
- A transform change never dirties the buffer; on the SWCanvas page a rotated island also keeps the buffer warped once
  (the warped layer), re-warped at the raster funnel. The layer is keyed slot-relative, "so a move keeps it".
- The plane-mapping protocol (~1098): `mapsPlaneOfChild`, `mapDamageRectFromChildPlane(aRect, depositBufferDamage)`
  (deposits when asked, then `@transformSpec.mapRect aRect, @bounds`), `mapClipFromChildPlane`. `ViewportWdgt`
  answers the same protocol for its scrolled contents with a translation
  (`Fizzygum/src/basic-widgets/ViewportWdgt.coffee` ~475).

### 1.2 What a widget records when it is painted — `Widget._recordDrawnAreaForNextDamageRects` (~3090)

```coffee
      fullVirtual = @shadowExtendedRect @fullClippedBounds()
      @clippedBoundsWhenLastPainted = @mapRectToScreen @shadowExtendedRect @clippedThroughBounds()
      @fullClippedBoundsWhenLastPainted = @mapRectToScreen fullVirtual
      if world.paintingIntoIslandBuffer?
        @_islandBufferSourceIsland = world.paintingIntoIslandBuffer
        @_islandBufferSourceVirtualRect = fullVirtual
      else if @_islandBufferSourceIsland?
        @_islandBufferSourceIsland = undefined
```

Two SCREEN rects (mapped through the islands above, at paint time), and, when painting into a buffer, the **stash**:
that island and the widget's full rect in its own plane (absolute). The method runs once per frame per widget
(`@childrenBoundsUpdatedAt < WorldWdgt.frameCount`) and only when the widget is actually painted: a widget inside a
buffer that is reused, not re-rastered, records nothing.

`Widget.mapRectToScreen(aRect, depositBufferDamage = false)` (~1776) climbs the mapping ancestors with
`_enclosingMappedPlaneRoot` (~1849), each mapping the rect (and depositing, when asked) and each island replacing the
clip; one final intersect.

### 1.3 The lanes — `Fizzygum/src/WorldWdgt.coffee`

`_repaintDamagedRects` (~1590) runs `_fleshOutFullDamage` (~1189), then `_fleshOutDamage` (~1126). For each enrolled
widget, both do the same three things with their own rect (full / own):

```coffee
      # SOURCE, the screen: the rect recorded at paint
      if damagedWidget.clippedBoundsWhenLastPainted?
        if damagedWidget.clippedBoundsWhenLastPainted.isNotEmpty()
          sourceDamageRect = damagedWidget.clippedBoundsWhenLastPainted.expandBy(1).growBy @damageRectMargin
      # SOURCE, the buffer: the stash, into the ONE island it names
      if damagedWidget._islandBufferSourceIsland?
        damagedWidget._islandBufferSourceIsland._depositIslandBufferDamageRect damagedWidget._islandBufferSourceVirtualRect
        damagedWidget._islandBufferSourceIsland = undefined
      # DESTINATION: only for a widget that can show; deposits in EVERY island crossed
      unless damagedWidget.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
        boundsToBeChanged = damagedWidget.clippedThroughBounds()
        if boundsToBeChanged.isNotEmpty()
          destinationDamageRect = (damagedWidget.mapRectToScreen (damagedWidget.shadowExtendedRect boundsToBeChanged), true).spread().expandBy(1).growBy @damageRectMargin
```

### 1.4 The float-drag shortcut — `Widget._changed` (~3857)

```coffee
    # if the widget is attached to a hand then there is also a shadow to
    # change, so the whole carried composite must repaint — the hand
    # invalidates itself in this public notification
    if @isBeingFloatDragged()
      world.hand.noteCarriedWidgetChanged()
      return
```

`isBeingFloatDragged` (~4813) is true for every descendant of what the hand carries.
`ActivePointerWdgt.noteCarriedWidgetChanged` (~754) is `@_fullChanged()` on the hand, and has this one caller.
`_fullChanged` (~3899) has no such branch.

### 1.5 Why no gate sees these faults today

- `SystemTest_macroIslandBufferCacheByteIdentity` compares cache ON against cache OFF after each of a list of
  mutations, but (a) its cache-off pass rasters every island, which **re-records every widget**, so the records are
  fresh again before the next mutation; (b) both sides are whole-world repaints (`world._fullChanged()` before each
  capture, "isolating the BUFFER cache from the incremental broken-rect path" in its own words), so no source rect
  on the screen is ever under test; (c) its island is an explicit one that stands still ("a genuine move WITHIN a
  stationary island"): nothing is carried, moved, turned again, hidden or covered.
- The paint audit (`AutomatorPlayer._checkPaintTruthfulness`, the `paint` gauntlet leg) repaints the whole world and
  compares. A whole-world repaint composites each island's KEPT buffer again: it cannot see a buffer that is wrong.
  It also runs at the END of a test, when most tests have destroyed what they built: with its truth repaint made to
  rebuild every buffer, it still reads 0 offenders of 579 on today's code.
- A reference picture catches a stale buffer only if the shot is taken while it is stale. None is: the four tests
  of §2 are stale mid-carry, between their shots, and the whole suite passes unchanged under the candidate, so no
  reference holds a stale picture either.

---

## 2. What is measured

Instrument: `Fizzygum-tests/.scratch/carried-island/b9.js` (Appendix A), on `index-sw.html`, dpr 1, a 400×260 grey
backing box turned 15° holding an 80×60 red box. **bad** = pixels where the screen differs from the truth; 0 is the
pass. "Candidate" is the four units of §5 as runtime patches (`noshortcut+surface+hidden+reldeposits`).

| | Scene (the checkpoint is mid-carry where the figure is carried) | Today | Candidate |
|---|---|---|---|
| V1 | `recolour` — the box changes colour while its turned figure is carried **(B9)** | 4940 | 0 |
| V1 | `nested` — a turned box inside the carried turned figure changes colour | 4991 | 0 |
| V2 | `carriedarrange` — the box is moved by its arrange primitive inside the carried figure | 4753 | 0 |
| V2 | `movedisland` — not carried: the figure is moved by code, then the box moves within it | 4940 | 0 |
| V2 | `carrierthenmove` — a straight holder of the figure is carried and dropped, then the box moves | 4940 | 0 |
| V2 | `carrierthenremove` — the same, the box is destroyed instead | 4940 | 0 |
| V2 | `turnthenmove` — the figure is turned again (15° → 40°), then the box moves | 186 | 0 |
| V2 | `scalethenmove` — the figure is scaled ×1.4, then the box moves | 2156 | 0 |
| V2 | `scrollthenmove` — the figure stands in a scrolled pane; the pane scrolls, then the box moves | 4938 | 0 |
| V3 | `nestedmove` — a turned holder inside the turned figure; the box moves within the holder | 5056 | 0 |
| V4 | `scrolledmove` — a scrolled pane inside the turned figure; the box moves within the pane | 4941 | 0 |
| V5 | `occludedmove` — an opaque cover hides the figure; the box moves; the figure is moved by code; the cover goes | 7504 | 0 |
| V5 | `occludedrecolourthenmoved` — the same with a colour change | 4210 | 0 |
| V6 | `hiddenmove` — the figure is hidden; the box moves; the figure is shown | 4940 | 0 |
| V6 | `offworldmove` — the figure is taken off the world (`removeFromTree`); the box moves; it is added back | 4940 | 0 |
| – | `recolourdrop` — V1, checked after the drop (the drop rasters the whole slot) | 0 | 0 |
| – | `dropthenmove` — the figure itself is carried and dropped, then the box moves (the drop re-records) | 0 | 0 |
| – | `straight` — V1 in a straight figure: no island | 0 | 0 |
| – | `turnthenrecolour` — turned again, then a colour change in place: no source lane needed | 0 | 0 |
| – | `hiddenrecolour` — hidden, a colour change in place, shown: the source lane's deposit covers it | 0 | 0 |
| – | `overhang` — a child overhanging its carried straight parent changes alpha | 0 | 0 |

(`collapsedmove` — collapsed and uncollapsed — reads 0 / 0 and proves nothing: the move is not applied while
collapsed. It is in the matrix as a reminder, not as evidence.)

**Each unit is necessary for its fault** (the candidate minus one part):

| Removed | Scene | bad |
|---|---|---|
| U1 (`noshortcut`) | `recolour` | 4940 |
| U2 (`surface`) | `movedisland` / `nestedmove` | 4940 / 5056 |
| U3 (`hidden`) | `hiddenmove` / `offworldmove` | 4940 / 4940 |
| U4 (`reldeposits`) | `occludedmove` / `occludedrecolourthenmoved` | 7504 / 4210 |

**The whole suite under the candidate, as a prelude** (`run-all-headless.js --audit-prelude=…`, 8 shards, dpr 1):
579 tests, 0 failed, so no reference picture moved; 3.88 min against 3.80 without it. Over that run 1654 changes of
carried widgets reached the lanes instead of the hand, 550 source rects were carried to the screen through an island,
and 657 buffer marks came from widgets that were not showing: the suite exercises every unit.

**The invariant asked after every cycle of the whole suite** (the two questions of §6.2, as the preludes
`fix-buffertruth.js` + `fix-screentruth.js`; neither leaves a trace, and the suite passes under them):

| | Today's code | Candidate |
|---|---|---|
| Kept buffers compared with a fresh raster | 1842, **42 differ**, in four tests | 1746, 0 differ |
| Cycles whose screen was compared with a whole repaint | 706, 0 differ | 682, 0 differ |
| Suite, 579 tests | 0 failed, 3.80 min | 0 failed, 3.97 min |

The four tests, each a tilted figure carried while its selection ring changes
(`WorldWdgt._updateEditorSelectionOverlay` calls `_changed()` on the widget that stopped being selected; the 2015
shortcut sends it to the hand; the buffer keeps the ring):

| Test | Buffer pixels wrong | Screen pixels wrong a frame | Frames |
|---|---|---|---|
| `SystemTest_macroMenuPickUpKeepsTiltNoStrandedIsland` (30°, ×1.5, picked up from its menu) | 584 | 1624 | 2 |
| `SystemTest_macroDuplicatePreservesTransform` (the copy, picked up from its menu) | 584 | 1624 | 2 |
| `SystemTest_macroDropKeepsHandOrientation` (a payload dragged out of a 45° container) | 864 | 912 | 16 |
| `SystemTest_macroTransformFrameDropBackUnwraps` (a box dragged out of a 35° panel) | 464 | 570 | 16 |

A fresh raster of the first: a 90×60 box with no ring; its kept buffer: the same box with a two-pixel ring in the
selection colour all round. Each is cured by U1 alone (run singly: today 2–3 reports, with `fix-noshortcut.js` none).

---

## 3. Why it is shaped this way

- **The shortcut (R1)** dates from 2015 (commit `113fbbd4`, 2015-11-18). Then a carried widget's shadow was a
  separate thing drawn under it, so a change anywhere in what the hand carried had to repaint the whole composite,
  and telling the hand was both needed and enough. Shadows are now `@shadowInfo`, painted live from the content, with
  the damage rect grown to cover them (`shadowExtendedRect`), on the desktop and under the hand alike. The buffer
  cache arrived in 2026-07 with exactly one way in: the lanes. The shortcut returns before the lanes.
- **The screen record (R2)** comes from the affine arc: a widget closed or destroyed is detached between its paint and
  the flush, so mapping its rect at flush time went through a severed parent chain and erased the wrong place (the
  owner's bug: closing a tilted converter's inner window, `SystemTest_macroClosingRotatedIslandChildClearsFootprint`).
  Recording the mapped rect at paint fixed that, and was true as long as every repaint of an island re-rastered its
  content and so re-recorded it. The buffer cache broke that premise — a kept buffer repaints the island without
  painting its content — and added the stash for the buffer's side, with the assumption written in its own comments:
  *"If this widget later MOVES within (or is removed from) the **stationary** island"*.
- **The skip when not showing (R3)** predates the buffer: for an unseen widget there was nothing to repaint. A buffer
  is not the screen; it has to be right when it shows again.
- **Damage in the content plane (R4)**: `"Kept virtual (this island's plane) — the composite maps it to screen"`.
  True while the refresh follows the deposit inside one repaint, which holds only when the island is painted in that
  repaint. Covered, clipped away or hidden, it is not.

---

## 4. The argument

**Why this shape.** Each fault is a second copy of a fact going stale: where the content's pixels are. The buffer
holds that fact exactly — relative to its slot — and the island knows at any moment how its buffer reaches the screen.
So a widget painted into a buffer remembers its place *on that buffer*, and at flush the island carries the place to
the screen. Nothing is remembered that a move, a turn, a scale or a scroll could falsify, so nothing needs refreshing
when they happen. The detached-widget case that motivated the screen record still holds: the island is remembered and
outlives the widget's detachment.

**Why the screen rect derived at flush is the right one.** What is on screen is the last painted frame. If the
island's mapping to the screen has not changed since, the map at flush is the map of that frame. If it has changed in
this very cycle — the island or something above it moved, turned, scaled or scrolled — then whatever changed it issued
its own full damage, whose source rect covers the island's whole old footprint, and the buffer is slot-sized, so no
content pixel lies outside that footprint.

**Why now.** B9 is ruled a fault; fixing it alone makes V2 easier to meet (§0.3). All four causes are measured, each
fix is a few lines in code already open, and the whole suite runs under the candidate with no reference moved.

**Why earlier shapes failed** (§11 has each with its evidence): re-basing only the stash fixes the buffer and leaves
the screen rect stale; refreshing the records when an island moves has to find every island and every content widget
at every move, turn, scale and scroll, and still misses nesting.

---

## 5. The fix: four source units

The sketches are transliterations of the tested prototypes (Appendix A). Names and layout are the executor's to fit
to each file's idiom and the gates (§7 R-f); the behaviour is not.

### U1 — a carried widget's change reaches the lanes (R1 → V1)

`Widget._changed`: delete the float-drag branch (the comment, the `if`, the call, the `return`). A carried widget then
enrols like any other, and the destination lane's walk reaches the island above it, under the hand as on the desktop.

`ActivePointerWdgt.noteCarriedWidgetChanged`: delete it (its one caller is gone; the dead-methods gate would refuse it
anyway). Update the three places that name it: `docs/architecture/widget-citizenship.md` (the list of intent-named
notifications in point 2), the `invalidation-receivers` row of `docs/architecture/lint-and-static-checks.md`, and the
header comment of `buildSystem/check-invalidation-receivers.js` (~26).

The selection reconciler (`WorldWdgt._updateEditorSelectionOverlay`) is the caller that makes this visible today: it
calls `previous._changed()` on a widget that stopped being selected, "in the world or carried by the hand", and for a
carried one inside an island that call reaches no buffer.

Nothing else calls for the hand's whole repaint: the hand issues its own `_fullChanged` whenever it moves, and a
carried widget's own damage rect is grown by its own shadow like any widget's. *(D2 rules the call out as well as
the `return`: keeping the call measures equally correct, costs a whole-composite repaint per change, and keeps a
notification with no reason left. §8.)*

### U2 — the last-painted record lives on the surface that holds the pixels (R2 → V2, V3, V4)

One rule: **a widget remembers where it was painted on the surface that holds its pixels** — the world canvas (a
screen rect, as today) or an island's buffer (a rect relative to that island's slot origin, and the island).

1. **Paint** (`Widget._recordDrawnAreaForNextDamageRects`):

```coffee
      ownRect = @shadowExtendedRect @clippedThroughBounds()
      fullRect = @shadowExtendedRect @fullClippedBounds()
      island = world.paintingIntoIslandBuffer
      if island?
        # painted into that island's buffer: the places are ON THE BUFFER (relative to its slot's origin), the
        # coordinates that stay true while the island moves, turns or scales and whatever happens above it
        @clippedBoundsWhenLastPainted = @_rectOnBufferOf island, ownRect
        @fullClippedBoundsWhenLastPainted = @_rectOnBufferOf island, fullRect
        @_islandBufferSourceIsland = island
      else
        @clippedBoundsWhenLastPainted = @mapRectToScreen ownRect
        @fullClippedBoundsWhenLastPainted = @mapRectToScreen fullRect
        @_islandBufferSourceIsland = undefined if @_islandBufferSourceIsland?
```

```coffee
  # A rect of my plane, as a place on the buffer of `island` (an island above me, rastering me now): carried up to
  # the island's content plane through the mapping ancestors between us -- scrolled panes only, the world's flag
  # naming the INNERMOST island being rastered -- then made relative to the island's slot.
  _rectOnBufferOf: (island, aRect) ->
    result = aRect
    root = @_enclosingMappedPlaneRoot()
    while root? and root isnt island
      result = root.mapDamageRectFromChildPlane result, false
      root = root._enclosingMappedPlaneRoot()
    result.translateBy island.bounds.origin.neg()
```

   The walk through the scrolled panes in between is V4's fix: today's stash is the rect in the widget's own
   scrolled plane, deposited as if it were the island's.

   **`_islandBufferSourceVirtualRect` is deleted** (the field, its comment): the full record is that rect now.
   `_islandBufferSourceIsland` keeps its name, so `Widget.isDerivedStateField` (`/^_islandBufferSource/`) still keeps
   it out of files, copies and the inventory.

2. **Flush**: a new `TransformFrameWdgt` verb, `screenRectOfBufferRect(aRect, depositBufferDamage)`: translate the
   rect by the slot's origin NOW, then run `mapRectToScreen`'s walk **begun at the island itself** (at the island's
   own enclosing root if the island has since become the identity). With `depositBufferDamage` the walk deposits in
   this island's buffer and in the buffer of every island above it (V3's fix). The walk is shared: split
   `Widget.mapRectToScreen`'s loop into a helper that takes the first root.

```coffee
  # Widget
  mapRectToScreen: (aRect, depositBufferDamage = false) ->
    @_carryRectToScreenFrom @_enclosingMappedPlaneRoot(), aRect, depositBufferDamage

  # mapRectToScreen's walk, begun at `firstRoot` (undefined: nothing maps, the rect comes back unchanged)
  _carryRectToScreenFrom: (firstRoot, aRect, depositBufferDamage) ->
    result = aRect
    outermostIslandClip = undefined
    root = firstRoot
    while root?
      result = root.mapDamageRectFromChildPlane result, depositBufferDamage
      outermostIslandClip = root.mapClipFromChildPlane outermostIslandClip
      root = root._enclosingMappedPlaneRoot()
    if outermostIslandClip?
      result = result.intersect outermostIslandClip
    result

  # TransformFrameWdgt
  # WHERE A PLACE ON MY BUFFER SHOWS ON SCREEN, as I stand now. With depositBufferDamage the place is also marked
  # for rastering again, in my buffer and in the buffer of every island above me.
  screenRectOfBufferRect: (aRect, depositBufferDamage) ->
    firstRoot = if @transformSpec.isIdentity() then @_enclosingMappedPlaneRoot() else @
    @_carryRectToScreenFrom firstRoot, (aRect.translateBy @bounds.origin), depositBufferDamage
```

   In both lanes the source half becomes (own record in `_fleshOutDamage`, full record in `_fleshOutFullDamage`):

```coffee
      record = damagedWidget.clippedBoundsWhenLastPainted
      if record? and record.isNotEmpty()
        onScreen = @_screenRectOfLastPaintedRecord damagedWidget, record
        sourceDamageRect = onScreen.expandBy(1).growBy @damageRectMargin  if onScreen?
```

```coffee
  # WHERE A LAST-PAINTED RECORD SHOWS ON SCREEN NOW, or undefined for nowhere. A widget painted on the world canvas
  # recorded the screen rect itself. One painted into an island's buffer recorded a place on that buffer: the island
  # carries it to the screen as it stands now, and the walk marks it for rastering again in that buffer and in every
  # buffer above. An island that is not showing gets the marks and no screen rect: what hid it or took it off
  # damaged its place.
  _screenRectOfLastPaintedRecord: (damagedWidget, record) ->
    island = damagedWidget._islandBufferSourceIsland
    return record if !island?
    onScreen = island.screenRectOfBufferRect record, true
    return undefined if island.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage() or onScreen.isEmpty()
    onScreen
```

   The two "§4.4 island buffer cache — source lane" blocks (the stash deposit) are deleted: the walk deposits.

3. **The full lane spends everything** for a widget painted into a buffer. After clearing its own record it also
   clears `clippedBoundsWhenLastPainted` and `_islandBufferSourceIsland` when the island is set: the own rect lies
   inside the full rect it just erased, and a record must never outlive the island that gives it meaning (read without
   it, a place on a buffer would pass for a screen rect). The own lane clears only its own record. Off any island both
   lanes do exactly what they do today.

4. **A copy carries no record made on a buffer.** The Duplicator copies the two record fields and never the island
   (derived state), so in `Widget.alignCopiedWidgetToDamageInfoDataStructures`, when the original's
   `_islandBufferSourceIsland` is set, clear both records on the copy. (A copy has never been painted; today's copied
   records can only over-erase the original's box.)

Each lane now deposits, at the source, **the same rect it sends to the screen** (today the own lane deposits the full
stash). That is the screen's own rule applied to the buffer, and the suite and the per-cycle check hold it (§2).

### U3 — a buffer is told of a change it cannot show yet (R3 → V6)

In both lanes the destination half gains an `else`:

```coffee
      unless damagedWidget.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
        …as today…
      else if damagedWidget._enclosingMappedPlaneRoot()?
        # not on screen now, yet still content of every island above it: their buffers must hold it where it stands
        # when they show again. The screen is told nothing.
        damagedWidget.mapRectToScreen (damagedWidget.shadowExtendedRect damagedWidget.boundingBox()), true
```

(`fullBounds()` in the full lane. The clipped bounds answer EMPTY for a widget that is not showing, hence the plain
ones; the island clamps a deposit to its slot.) Name the intent rather than call a mapper for its side effect: a small
`Widget` method, "the islands above me are told `aRect` must be rastered again", wrapping that one call.

The source half needs nothing more: U2's `_screenRectOfLastPaintedRecord` already deposits before it asks whether the
island shows.

### U4 — damage that waits is kept on the buffer (R4 → V5)

`TransformFrameWdgt._depositIslandBufferDamageRect`: store the rect relative to the slot's origin —
`damage = (aRect.translateBy @bounds.origin.neg()).expandBy(1).growBy world.damageRectMargin` (the grow, the merge and
the coalesce are translation-blind). `_refreshIslandBuffer`: read it back at the slot's origin NOW —
`clip = (damageRect.translateBy slot.origin).intersect slot`. Update the field's comment
(`Array<Rectangle> (coalesced disjoint, relative to my slot's origin)`). No other code reads the list.

---

## 6. U0 — the tests and the standing check, written first

U0 changes no product source. It lands the two tests (§6.1) and the standing check (§6.2), and sees both fail on
today's build with the findings §2 lists; U1–U4 then empty them.

### 6.1 Two new SystemTests

Assert-only: each case asserts a pixel count against the oracle below, and a reference picture would add a
recapture surface and no information. Use
`SystemTest_macroRotatedWindowHiddenContentClaimsNoCover` as the template for style, premises and cleanup, and
`SystemTest_macroIslandBufferCacheByteIdentity` for the capture-and-compare helpers and the
`macro-private-call-sanctioned` markers on `world._fullChanged()`. Authoring rules: `Fizzygum/src/macros/CLAUDE.md`
and the `/author-macro-test` skill in `Fizzygum-tests`.

**The oracle of every case** (a local helper in the macro): read the world canvas; set
`WorldWdgt.islandBufferCacheEnabled = false`; `world._fullChanged()`; let the frame paint; read again; restore the
switch; assert **0** differing pixels. **One truth pass per case, at its end**: the pass re-records every widget, so a
case must build its whole stale situation between two passes (this is what blinds the existing test, §1.5).

1. **`SystemTest_macroCarriedTiltedFigureContentKeepsChanging`** (mouse and finger: press with the toolkit's
   `pressToCarry`, carry with "left button" moves, check mid-carry, release at the end). Cases, from §2: `recolour`
   (U1; expect ≈4940 differing px at dpr 1 before the unit), `nested` (U1), a move within the carried figure (U2 —
   a public route: under the hand a descendant ignores `moveTo`, so add a child to a stack inside the carried figure
   so the arrange moves its siblings, or equivalent; the prototype used the private `_applyMoveBy`), and `straight` as
   the control. Premises asserted in the test: the island is on the hand (`world.hand.children`), the change arrived
   (the box's colour / bounds read back), the checkpoint is before the release.
2. **`SystemTest_macroIslandBufferTrueAfterItsIslandChanges`** (no pointer). Cases: `movedisland`,
   `carrierthenremove` done by code (move the holder, destroy the box), `turnthenmove`, `scalethenmove`,
   `scrollthenmove`, `nestedmove`, `scrolledmove` (U2); `hiddenmove`, `offworldmove` (U3); `occludedmove`,
   `occludedrecolourthenmoved` (U4). Premises: the island has a buffer before the action
   (`island._islandBuffer?`); the box's bounds changed; for U4, damage is waiting when the island moves
   (`island._islandBufferDamageRects?` after the change, before the move) — without it the case proves nothing; for
   `scrolledmove`, the pane is scrolled (`mapsPlaneOfChild` true).

Rules that have bitten before: build once right after writing a test (the layering gate's rule D reads macro
sources: a private call needs its `# macro-private-call-sanctioned: <reason>` marker; the call-arguments gate reads
local helpers); a helper must not reuse an outer name; assert every premise (an expected value equal to a default
proves nothing); leave the world as found and prove it with a FOLLOWER
(`node scripts/run-sequence-headless.js SystemTest_<new> SystemTest_<any>`, both pointers, zero `WORLD_INVENTORY_`
lines). Each case is seen failing before its unit and passing after: that is its bite proof — record both numbers.

**Existing tests that must stay green and are the closest neighbours**: `SystemTest_macroIslandBufferCacheByteIdentity`,
`SystemTest_macroClosingRotatedIslandChildClearsFootprint` (the detached-widget case U2 must keep),
`SystemTest_macroOversizedShadowChildInIslandRepaintsBuffer`, `…InScaledIslandRepaintsBuffer`,
`SystemTest_macroShadowAsymmetricInIslandRepaintsBuffer`, `SystemTest_macroTransformFrameOverlappingRotatedIslands`,
and the three whole-pixel-rule tests named in `transforms.md` §8.1.

### 6.2 The standing check: `island-truth`, an audited-suite gate (D4)

**The two questions.** A prelude asks them after every cycle of every test; together they are the invariant.

1. **Is each kept picture its content?** For every island in the world or on the hand whose buffer is current (the
   three conditions `_refreshIslandBuffer` tests: no damage waiting, the slot extent it was built at, the glyph epoch
   it was built at): the buffer's bytes equal those of `island._freshRasterForAPicture()`. No warp is involved.
2. **Is the screen its kept pictures, composited?** After a cycle in which an island was composited: copy the world
   canvas, repaint the whole world through the ordinary route (cache ON), compare, write the copy back. During that
   pass no widget records a last-painted place (`Widget::_recordDrawnAreaForNextDamageRects` stubbed), no island
   refreshes (`_refreshIslandBuffer` hands back the buffer it holds; with none, a picture raster), and the world's
   own `clippedBoundsWhenLastPainted` / `fullClippedBoundsWhenLastPainted` / `childrenBoundsUpdatedAt` are put back:
   the pass heals nothing, so what the next cycle does with a stale record is seen too.

The first sees a buffer that is wrong, the second a screen that was not told, and neither is enough alone:

| Scenes of §2, today's code | Kept buffer ≠ fresh raster | Screen ≠ whole repaint |
|---|---|---|
| `recolour`, `recolourdrop` (mid-carry), `nested`, `carriedarrange`, `movedisland`, `carrierthenmove`, `carrierthenremove`, `nestedmove`, `scrolledmove`, `hiddenmove`, `offworldmove`, `occludedmove`, `occludedrecolourthenmoved` | **differs** (4071 to 7251 buffer pixels) | same |
| `turnthenmove`, `scalethenmove`, `scrollthenmove` — the buffer is right, the place the box left is erased at the wrong place on SCREEN | same | **differs** (186 / 2156 / 4938) |
| `straight`, `dropthenmove`, `turnthenrecolour`, `overhang`, `hiddenrecolour`, `collapsedmove` | same | same |
| all 22 with the candidate | same | same |

**Why not one comparison with a cache-off repaint** (the oracle of the scenes and of §6.1's tests): at an exact tie the
direct warp and the warped layer give different answers by design (R-g), so a whole-suite run of that shape reports
one pixel in each of two tests that stand a compensating island in a 45° container
(`SystemTest_macroDropIntoRotatedStretchablePanelStretchesOnResize`, `SystemTest_macroDropStrokedRectIntoRotatedPanel`,
the same pixel 218@190). Right for a scene at 15°, wrong for a gate at zero. Both questions above warp exactly as
the screen does, or not at all.

**Files**, each modelled on its storage-gate sibling (`Fizzygum-tests/scripts/storage-invariant-gate.js`, 131 lines;
`audit-preludes/storage-audit-prelude.js`; `audit-preludes/storage-plant.js`;
`storage-invariant-gate-selftest-headless.js`) and on `scripts/lib/audited-suite.js`, whose header is the contract:

- `scripts/audit-preludes/island-truth-prelude.js` — the two prototypes `fix-buffertruth.js` and `fix-screentruth.js`
  (Appendix A) as one instrument: the audit head's `testStarted` for the per-test buckets, its `installed` line, a
  per-bucket end marker carrying the two comparison counts, one `LAYOUTAUDIT` finding line per difference (which
  half, the differing pixel count, its box, the island's class and slot, the frame).
- `scripts/island-truth-gate.js` — the profile must be EMPTY, with no baseline file (the storage gate's rule: a
  standing exception is a design conversation). Rules: `BUFFER_NOT_ITS_CONTENT`, `SCREEN_NOT_ITS_BUFFERS`. INVALID
  (exit 2): a test with no bucket, a bucket with no end marker, or a run that compared NO buffer at all — a run that
  measured nothing never reads as a pass.
- `scripts/audit-preludes/island-truth-plant.js` and `scripts/island-truth-gate-selftest-headless.js` (`proveLeg`,
  `lib/gate-bite-proof.js`): the control passes on §6.1's two tests; plant 1 puts the 2015 shortcut back (wrap
  `Widget::_changed` to return early for a float-dragged widget) and must fire `BUFFER_NOT_ITS_CONTENT` alone; plant 2
  wraps `WorldWdgt::_mergeDamageRectsIfCloseOrPushBoth` to push only the destination rect of a widget with a mapping
  ancestor (the buffers told by the walks that ran before it, the place it left on screen not erased) and must fire
  `SCREEN_NOT_ITS_BUFFERS` alone; a plant that removes the prelude's end marker reads INVALID. Both plants hook
  methods that exist before and after U1–U4. Neither plant was run in the investigation: seeing each fire its rule
  alone is part of the work. The proof's CONTROL passes only once U4 is in (today's code is the fault): write the
  self-test in U0, run it at the Close, and until then run the gate itself.
- `Fizzygum/buildSystem/legs.js` (a wave-B row beside `storage`) and `Fizzygum/buildSystem/fg-verbs.js` (the verb
  `fg islandtruth`, its usage lines, the `LONG` and `VERDICT_VERBS` sets), then the docs of §10.

**Seen failing first.** Before U1, on today's build, the gate must report exactly: the four suite tests of §2
(`BUFFER_NOT_ITS_CONTENT`), and every case of §6.1's two tests by the half the table above names. A finding outside
that list is new information: stop and read it before fixing anything. After each fix unit its findings are gone;
after U4 the profile is empty.

**Cost.** None measurable: the whole suite takes 3.80 min under the two prototypes and 3.80 to 3.89 without (8
shards, dpr 1; 1842 buffer comparisons and 706 whole repaints over 73,460 cycles). As a leg it is one more dpr-1
suite pass in wave B, beside the six that run there.

---

## 7. Risks, and what answers each

- **R-a A reference picture moves.** Not expected: the whole suite ran under the candidate as a prelude at dpr 1
  with no test failing (§2). Not run under the prelude: dpr 2, WebKit and the finger legs, which the gauntlet runs.
  If one moves at execution: stop, build `fg diffpage <test>`, show the owner, ask.
- **R-b The dormant path.** Off any island every walk returns its input unchanged and the lanes' new code is not
  reached (`_islandBufferSourceIsland` is never set; `_enclosingMappedPlaneRoot()` is undefined). The suite is the
  proof; `SystemTest_macroTransformFrameIdentityMatchesNoIsland` is its named witness.
- **R-c The cache-off path.** `paintingIntoIslandBuffer` is set with the cache off too, so records are buffer places
  there as well, mapped at flush. With the cache off every composite re-records, so the derived rect and the old
  paint-time rect agree wherever the old one was right. The byte-identity test runs both sides.
- **R-d A record without its island** would be read as a screen rect. Three places keep them together: paint writes
  all three fields; the full lane spends all three; a copy gets none (U2 points 3 and 4). A snapshot never holds any.
- **R-e Retention.** A parked widget may keep pointing at an island it left (today too, for the descendants of
  whatever was closed). The field is derived state for the serializer, the duplicator and the inventory; `fg vmtruth`
  in the gauntlet is the check that a destroyed island is not held.
- **R-f Gates on new names.** Tier naming reads `_commit*` / `_apply*` / `…NoSettle` prefixes by a name table (run
  its self-test before the gauntlet when adding such a name — none is needed here); the call-arguments gate refuses a
  call that must pass `undefined` to reach a later argument (shape the walk helper's parameters accordingly); the
  dead-methods gate refuses a method left without a caller (`noteCarriedWidgetChanged`); the comment rubric
  (`Fizzygum-all/.claude/comment-rubric.md`) applies to every new comment. Read
  `docs/architecture/lint-and-static-checks.md` before answering a finding: an invariant is fixed at its cause, a
  budget may be raised with a dated reason, a shape is never bent to fit a count.
- **R-g Ties.** The truth pass warps the direct way while the screen copied the warped layer; the two differ at
  exact ties (`transforms.md` §9: odd multiples of 45°, a scaled quarter turn, a compensating island inside a rotated
  container). The new tests use 15° and 25° at whole-pixel slots, as the scenes do. The standing
  check has no tie by construction (§6.2).
- **R-h Under the hand.** U1 changes what repaints when carried content changes: its own rect instead of the whole
  composite. `SystemTest_macroTiltedWindowDropRequiresDwell`, the drag-embed family and the finger leg exercise
  carries; the per-cycle check ran over all of them (§2).

---

## 8. Cost, and the owner's rulings

**What the fix costs is what the content costs.** Measured with `Fizzygum-tests/.scratch/sw-perf/probe.js` (the
prior arc's probe: a 1600×1000 "Interactive doc" window dragged by its title bar, headless Chrome; its 3D plot steps
every frame), the candidate injected with `--inject=` (`cost.sh` in the prototype directory runs the first six
cells; `--dpr=2` and `--native` give the rest):

| Drag, ms a frame (median) | Today | Candidate |
|---|---|---|
| SWCanvas page, dpr 1: rotated 15°, the plot stepping | 11.9 (57 fps), **the plot frozen** | 80.4 (12 fps), the plot live |
| SWCanvas page, dpr 1: rotated 15°, nothing stepping (`--nosteppers`) | 12.7 | 12.8 |
| SWCanvas page, dpr 1: straight, the plot stepping | 7.4 | 4.4 |
| SWCanvas page, dpr 2: rotated 15°, the plot stepping | 40.3 (23 fps), the plot frozen | 283 (3.5 fps), the plot live |
| Native page (production's backend), dpr 1: rotated 15°, the plot stepping | 1.3 (60 fps), the plot frozen | 1.7 (60 fps), the plot live |
| Native page, dpr 2: rotated 15°, the plot stepping | 1.0 (60 fps), the plot frozen | 1.9 (60 fps), the plot live |

The same rotated window AT REST on the SWCanvas page, the plot stepping, costs 71.7 ms a frame at dpr 1 and 278 at
dpr 2, today and with the candidate (the same work: one partial raster a frame, `stillcheck.js`).

Read: a drag whose content does not change costs the same. A straight carried window gets cheaper, because a change
inside it repaints its own rect and no longer the whole carried composite (U1). On the native page, which production
ships, the fix costs under a millisecond a frame. On the SWCanvas page a rotated carried window whose content
animates pays, while carried, what it already pays standing still (the raster of the plot and the refresh of its
turned box: the prior arc's banked item B8, `archive/rotated-window-drag-plan.md` §6), plus the drag. That is the
whole of D3: there, today's frame rate while carrying is the price of a frozen picture.

**A trap for whoever re-runs the probe.** Its zig-zag ends over a desktop folder icon, and its release reaches the
page several frames after its last move. At 12 fps that gap passes the 450 ms dwell that arms a drop into a container
(`ActivePointerWdgt._dwellHasArmedBy`, on the events' own times), so the folder icon takes the drop, the window
leaves the desktop (its parent chain then ends in `ShelfWdgt`) and the probe's "still, after the drop" figure reads
0.1 ms: nothing is left on the desktop to repaint. It is the probe's
timing and not the fix: the same happens on TODAY's code with the CPU throttled ×7
(`stillcheck.js --zigzag --nohold --throttle=7`), and not with the candidate when nothing steps. The at-rest
milliseconds above are the probe's on today's code; that the candidate does the same work at rest comes from
`stillcheck.js`, whose short carry ends away from the icon: one partial raster a frame before the carry, during it
(today: none) and after the drop.

The owner ruled on all four on 2026-12-08. Each is stated with its reason, so that a later reader does not
re-open it without new evidence.

**D1 — scope: all four causes, in one landing.** B9 alone is U1; it is correct on its own, and would leave five
measured faults, one of them (V2) easier to meet than before.

**D2 — the 2015 shortcut is deleted**, the hand's notification with it, rather than kept beside the lanes. Both
measure 0 on every scene. Deleting removes a rule with no reason left, a walk to the root from every `_changed`
(`isBeingFloatDragged` asks `@root()`), and a whole-composite repaint per change of carried content (the straight
row above).

**D3 — content inside a carried figure is rastered while it changes, and its cost is accepted.** On the native page
nothing is felt. On the SWCanvas page a carried rotated window with animated content moves at the rate it already
animates at when it stands still (12 fps at dpr 1 and 3.5 at dpr 2 for this plot); the cure for that rate is B8's
(make an animated plot in a turned window cheap), which helps it at rest too, and is not part of this plan. Letting
carried content stand still on purpose is the behaviour ruled a fault. Do not add a throttle, a freeze or a
lower-rate path for carried content to win the frame rate back.

**D4 — the standing check is a gauntlet leg of its own** (§6.2). Without it the class is held only by the scenes
someone thought of, and it found the fault in four tests nobody wrote for it. Its price is one more dpr-1 suite pass
in wave B.

---

## 9. Verification protocol

Per fix unit (U0 done: its cases and the gate's findings seen failing):

```
/Users/davidedellacasa/code/Fizzygum-all/fg build
/Users/davidedellacasa/code/Fizzygum-all/fg test SystemTest_macroCarriedTiltedFigureContentKeepsChanging
/Users/davidedellacasa/code/Fizzygum-all/fg test SystemTest_macroIslandBufferTrueAfterItsIslandChanges
Fizzygum-tests/.scratch/carried-island/btmatrix.sh buffertruth+screentruth   # no fix file: the landed source IS the fix
/Users/davidedellacasa/code/Fizzygum-all/fg islandtruth > /tmp/fg-islandtruth-run.log 2>&1      # in the background
/Users/davidedellacasa/code/Fizzygum-all/fg presuite
```

(`fg` runs one long operation at a time: the gate, then the presuite. The matrix is a puppeteer probe: never beside
either.)

After U4, the matrix reads 0 on every row and both checks are silent, at dpr 1, with `--dpr=2`, and with
`--rotate=33`.
Re-run §8's cost rows and put the numbers in the commit message.

Close:

```
/Users/davidedellacasa/code/Fizzygum-all/fg lint
/Users/davidedellacasa/code/Fizzygum-all/fg doc-narration
/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1      # once, in the background
```

Gauntlet OK (a leg that fails in its wave and passes its serial retry is a load flake, said so by `fg`). Then, in
order: the docs of §10; the BACKLOG section rewritten to what is left; this file moved to `docs/archive/` with its
status stamped and an `archive/INDEX.md` line; the two commit messages (Fizzygum, Fizzygum-tests) proposed to the
owner with a summary; nothing committed or pushed before the owner's yes.

---

## 10. Docs to update at the close (present tense, woven in, no changelog prose)

- `docs/architecture/transforms.md` §8.1: the field list (`_islandBufferDamageRects` is relative to the slot's
  origin), the paragraph on where deposits come from (the source lane walks from the island; a widget not showing
  still deposits), and the statement that everything an island keeps about its content is kept relative to its slot.
  §8.2: the source rect is the island's map of a place on its buffer.
- `docs/architecture/widget-citizenship.md` point 2 and `buildSystem/check-invalidation-receivers.js`'s header:
  `noteCarriedWidgetChanged` is gone.
- The comments in `Widget.coffee` above the record fields and in `_recordDrawnAreaForNextDamageRects`, the two lanes'
  comments in `WorldWdgt.coffee`, `TransformFrameWdgt`'s field comments: rewritten to the present mechanism.
- For the gate: `docs/architecture/lint-and-static-checks.md` (the audited-suite gates' section and its list of
  them), `scripts/lib/audited-suite.js`'s header (it names the six gates it serves), `Fizzygum-tests/CLAUDE.md`'s
  maintenance-scripts list and its list of headless bite-proofs, `fg`'s usage text, and `Fizzygum-all/CLAUDE.md`'s
  description of the gauntlet (its leg count and wave B's list). The last lives in the workspace's own private
  repo: a separate commit, proposed with the others.
- `docs/BACKLOG.md`: this plan's section, rewritten to what is left (with nothing left it leaves the index and its
  note moves to this file's ledger, `docs/README.md`'s filing rules).

---

## 11. Rejected alternatives (do not re-attempt)

- **Re-base only the stash** (`rebase` in the investigation: read the stashed rect against the slot's origin now).
  Fixes the buffer deposit (`carriedarrange` → 0) and leaves `movedisland` and `carrierthenmove` at 4940: the trace
  shows the deposit at the right place and the SCREEN source rect still at the old one. Half of R2.
- **Refresh the records at flush from a slot-relative copy kept beside them** (`derive`, `fix-derive.js`). Correct on
  every scene and the suite, and rejected as the landed shape: it keeps two records of one fact and computes at every
  paint two screen rects nobody reads. U2 is the same rule with one record.
- **Keep telling the hand** (`fallthrough`). Correct, and ruled out by D2 (§8).
- **Mark the carried island's whole buffer damaged on any carried change.** Rasters the whole content every time
  anything in it changes (the at-rest cost of the window, per change), and fixes V1 only.
- **Re-record every content widget when an island moves, turns, scales or is scrolled.** A walk of the content at
  every such change — the cost the buffer exists to avoid — and it must find islands under moved holders and scrolled
  panes too.
- **Drop a buffer whenever anything's visibility changes** (keyed on `WorldWdgt.visibilityVersion`) for V6. Every menu
  and tooltip would re-raster every island.
- **Rely on the end-of-test paint audit with its truth repaint made to rebuild buffers.** Measured: 0 offenders of
  579 on today's code, with all six faults present. Tests clean up before it runs.
- **A cache-off repaint as the standing check's one comparison.** It heals nothing and sees every scene, and it
  reports ties (§6.2): two tests, one pixel each, with the fix in. The two questions of §6.2 replace it.

---

## 12. References

- Subsystem: `docs/architecture/transforms.md` (§3 the two-vocabulary law, §8 rendering, §8.1 the buffer cache,
  §8.2 damage under rotation, §9 ties), `docs/architecture/viewports-and-planes.md`,
  `docs/architecture/occlusion-culling.md` §2a, `docs/architecture/widget-citizenship.md` point 2.
- History: `docs/archive/island-buffer-cache-plan.md`, `docs/archive/island-buffer-cache-rectlist-plan.md`,
  `docs/archive/paint-time-scroll-translation-plan.md`, `docs/archive/rotated-window-drag-plan.md` (§6, where B9 was
  filed), `docs/plans/affine-transforms-plan.md` §4.5.
- Gates: `docs/architecture/lint-and-static-checks.md`; `Fizzygum-tests/DETERMINISM.md` before touching the lanes.
- Evidence on disk: `Fizzygum-tests/.scratch/carried-island/` (Appendix A).

---

## Appendix A — the prototype harness (`Fizzygum-tests/.scratch/carried-island/`, gitignored)

`node b9.js --scene=NAME [--fix=A+B…] [--rotate=15] [--dpr=1] [--still] [--trace] [--png=PATH]` boots
`index-sw.html`, builds the scene, acts, and prints one `B9 {json}` line with `bad` (the truth oracle of §6),
samples of the place the box left and the place it is, and the fixes' counters. `matrix.sh FIX` runs every scene.
`--trace` logs every buffer raster and deposit with the slot's origin. A fix is a file `fix-<name>.js` evaluated in
the page; they patch prototypes and change no source:

| File | What it is |
|---|---|
| `fix-noshortcut.js` | U1 |
| `fix-surface.js` | U2 in its landed shape (the record on the buffer, both lanes re-stated, the copy rule) |
| `fix-hidden.js` | U3 (a flag `fix-surface.js` reads) |
| `fix-reldeposits.js` | U4 |
| `fix-fallthrough.js`, `fix-derive.js` | the rejected shapes of §11 |
| `fix-buffertruth.js`, `fix-screentruth.js` | the two questions of §6.2 (instruments, not fixes); `btmatrix.sh FIX` prints both beside the oracle for every scene |
| `fix-cycletruth.js` | the first per-cycle check, against a cache-off repaint (rejected as a gate, §11: ties) |
| `gen-prelude.js` | turns fix files into one suite prelude (`run-all-headless.js --audit-prelude=`); `agg.py LOG…` totals the counters a suite log carries |
| `cost.sh`, `stillcheck.js` | §8's six cost rows (through `../sw-perf/probe.js --inject=`), and the rasters a frame of the rotated doc window at rest, carried and after the drop |

Once the source units land, the fix files are obsolete: run the scenes with the two instruments alone
(`--fix=buffertruth+screentruth`). `fix-surface.js` restates both lanes, so it cannot be combined with landed source.

**The base scene**, should the harness need rebuilding:

```coffee
back = new RectangleWdgt (new Point 400, 260), (Color.create 230, 230, 230)
world.add back
back.moveTo new Point 420, 300
box = new RectangleWdgt (new Point 80, 60), (Color.create 200, 30, 30)
back.add box
box.moveTo new Point 560, 380
back.setRotationDegrees 15            # wraps `back` in a TrackingTransformFrameWdgt: the island is back.parent
world.steppingWdgts.clear()           # nothing may animate between the two reads of the oracle
```

Variants: `nested` turns the box 25° too; `nestedmove` puts a 200×200 holder turned 25° between them; `scrolledmove`
puts a 300×200 `ViewportWdgt` in the backing box with a 260×700 filler (moved to the viewport's top-left after the
add) holding the box, scrolled by `setScrollY 150`; `scrollthenmove` puts the turned figure on a tall filler inside a
560×380 `ViewportWdgt` on the desktop and scrolls it by 120 before the box moves; the `carrier…` scenes put the
figure in a 640×440 straight box and carry that; the `occluded…` scenes add a 1000×720 opaque `RectangleWdgt` at
230@120 over everything, act, move the island by 60@40, then destroy the cover. "The box moves" is
`box.moveTo` 90 px down; "carried" is a real press at 14@14 inside the figure and 8 pointer moves of 9@4.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

Closed items relocated VERBATIM from `docs/BACKLOG.md`, so that file stays an index of OPEN work only
(`docs/README.md` filing rule 2). With nothing left open, this plan's section left the index.

- [x] U0–U4: a turned or scaled figure shows stale content in six measured ways (a carried one's content stands still until the drop; a carried one keeps a selection ring it lost; a box moved after its figure moved leaves a ghost). Four causes in the damage lanes, and a standing check → "5. The fix: four source units"
- Noted, not queued: `Fizzygum-tests/scripts/inspector-churn-set.json` does not hold
  `SystemTest_macroInspectorGreyedVerbsSayWhy`, whose member list shows inherited members and which the members U2 and
  U3 added to `Widget` moved; `fg recapture --auto` recaptured it, `fg recapture-inspector` would have left it failing.
  Whether the set is stale or the derivation's plant does not reach an inherited view is not measured.
- Noted, not queued: `docs/archive/rotated-window-drag-plan.md` names this plan at its `docs/plans/` path (the
  archive is immutable; `archive/INDEX.md` finds it).
