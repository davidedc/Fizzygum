# Docks at the screen's edge

> **ARCHIVED 2026-12-30 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** U1 to U4 in one unattended session
> (Opus), by Appendix D's prompt: this plan committed (Fizzygum `06e40f8e`), U1 (Fizzygum `f44e3c42`, Fizzygum-tests
> `f100eb3282`), U2 (Fizzygum `83ff2956`, Fizzygum-tests `6b319d40fb`), U3 (Fizzygum `619afbf1`, Fizzygum-tests
> `68f30a0794`), then this close. The living rules are `docs/architecture/toolbars.md` §2 and §2.1 and
> `docs/specs/drag-embed-interaction-spec.md` §4.1. What the plan did not foresee is under "As built", before the
> ledger. The verdict line:
> `GAUNTLET EXIT=0 OK — static:PASS(99s) dpr1:PASS(456s) script:PASS(387s) apihold:PASS(718s) dpr2:PASS(487s) webkit:PASS(567s) apps:PASS(156s) parts:PASS(148s) menusweep:PASS(38s) pinsweep:PASS(15s) graph:PASS(23s) selftests:PASS(1907s) paint:PASS(508s) tiernaming:PASS(483s) settle:PASS(875s) capstone:PASS(531s) refs:PASS(227s) revisits:PASS(462s) census:PASS(20s) serialization:PASS(206s) storage:PASS(529s) islandtruth:PASS(451s) vmtruth:PASS(521s) finger:PASS(788s) dpr2-script:PASS(363s) webkit-script:PASS(455s) paint-script:PASS(356s) tiernaming-script:PASS(391s) settle-script:PASS(821s) capstone-script:PASS(379s) revisits-script:PASS(386s) storage-script:PASS(404s) islandtruth-script:PASS(337s) vmtruth-script:PASS(351s) total=3642s (2026-12-30 17:37:23)`

> **STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior
> context.** Authored 2026-12-30 on Fable (investigated, prototyped with no source change,
> shown to the owner as pictures and three pages to try, then built and proven on a scratch
> copy of both repositories, and rehearsed from its own patches on a second copy); to be
> executed by an Opus session from the start prompt in Appendix D.
> Everything needed is in this file, in the folder beside it (`patches/`, `messages/`,
> `prototype/`, `review/`), or one named document away.
>
> **RULED by the owner, 2026-12-30** (§6.1): all four of the author's recommendations. The
> screen's edges take docks; the desktop makes room for a band; any window docks there; a band
> stands 8 px in from the screen's edge. Nothing is left for the owner to decide before the
> run. §6.3 lists what the author settled inside those rulings and told the owner. No old saved
> world is supported: a file saved before this plan that holds a docked band is not migrated
> (the owner, the same day).
>
> **Mandate: move docking out of the window, do not copy it.** Everything a host does about
> the frames docked along its edges stands inside the window class today (the largest part of
> its second largest category), and the window keeps a list of bands a side beside its
> children. After this plan a host's docks are ONE object that any host answers, a side's
> bands are DERIVED from the host's children, and the desktop is a host by answering that one
> question. The window's lists and the twenty-six methods that kept, measured, placed,
> offered and made its bands are gone from it, not wrapped, and the desktop gains no second
> copy of any of them.

**The survey item.** `docs/plans/unification-survey-plan.md` §7, "Docking is a host's ability,
not the window's", with the two `docs/BACKLOG.md` lines it joins: "T5 — desktop-edge docking"
and, from the first cleanup survey, "§5's second candidate (unexamined): `FrameWdgt`'s docking
family … as a seam of its own — assess before assuming it".

## What a person can meet change

U1 changes nothing a person can meet. U2 and U3 change these, and nothing else:

1. **A window docks at a screen edge** (U2), by the gesture a window's edge takes today.
   Carried by its strip to within 50 px of a screen edge, a window is offered that edge: a
   blue wash shows the band it would make, and a ring fills by the window. Held still for
   half a second it is armed: a label reads "Drop to dock at the left of 'Desktop'" (it takes
   the ring's place at the pointer's next move: the hold is judged at a pointer event, the
   release included, as today). Released armed, it is a band along the screen's edge, 8 px in
   from it, with a band's look (a strip to hold it by, no close button, no resize handle);
   released sooner, it stays the window it was. Any window docks so, as on a window's edge: a
   toolbar, a document, a plain window. (MEASURED by real pointer gestures on the proving
   clones' build: the wash and the ring stand as soon as the window reaches the edge; after
   900 ms with no pointer event the ring still stands, a 1 px move puts the label in its
   place, and a release docks; a release on reaching the edge leaves a window.)
2. **The desktop makes room** (U2). What stands on the desktop stands in what the bands leave:
   the icons move over by as much as the room's top-left corner moved; a window keeps its
   place in proportion to the room (one standing flush against the edge follows the room's
   edge); the clock and the bin stand in the room's corners; a window opened, or an icon
   added, while a band stands lands clear of it. When the band leaves, each is back where it
   stood.
3. **Bands share the screen's edges as they share a window's** (U2): a band across the top
   and one down the left, two bands on one side, each moved by its "Dock ▸ side" row, floated
   by its "Float" row, lifted out by its strip, collapsed by the piece on its strip (a
   collapsed band gives its room up).
4. **Where a window lies along a screen edge, its own edge wins** (U2): held over the strip
   along the window's own edge, a carried window docks on that window; held anywhere else
   along the screen edge (over the lying window's title strip, say), it docks on the desktop.
5. **A toolbar at a screen edge works for the person** (U2), as a floating one does: its tools
   act on whatever the person works in. One docked on a window works for that window, as
   today.
6. **A dock at a screen edge, and a lift out of one, are no undo steps** (U2), as on a
   window's edge. A widget moved while a band stands is put back exactly by Undo. A saved
   desktop keeps its bands.
7. **The words of a held drag show at every screen edge** (U2). The charging ring and the
   armed label stand below what the hand carries, as today, EXCEPT where below would fall past
   the screen's bottom: there they stand above it; and they are kept inside the screen. This
   holds for every held drag of a window, not only a dock: a window whose foot hangs past the
   screen's bottom, held over a container, shows its label above itself where it showed none.
8. **A docked window comes back out as the window it was** (U3), on a window's edge and on
   the screen's. Until now a band lifted out, or floated by its row, became a window wrapped
   round its payload as the band had shaped it: a toolbox docked down a tall window came out
   that tall, and one docked at a screen edge would come out as tall as the screen. Now it
   comes out at the size it had before it docked. Two cases keep today's behaviour: a band its
   window built itself (a Maker's own toolbar), which was never a window; and a band lifted
   out while collapsed, which leaves as the bar it is (§11).

Nothing changes in: the gesture and its dwell, the wash and its colours, what may dock, a
window's view mode (a viewing window offers no slot and puts its tool bands away), the depth a
toolbar docks at, a Maker's own bands.

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

- A CoffeeScript GUI framework, a "web operating system" drawn on one `<canvas>`. Three
  sibling repositories under `/Users/davidedellacasa/code/Fizzygum-all`: `Fizzygum` (source,
  the build, the docs, this plan), `Fizzygum-tests` (the SystemTests and the harness),
  `Fizzygum-builds` (generated, never edited). Read the three `CLAUDE.md` files first.
- No modules: every class is a global, one class per file, the file named as the class. A new
  file under `src/` is picked up by the build with no list to edit; a file directly under
  `src/` or `src/basic-widgets/` belongs to core, one under `src/authoring/` to the lazy
  `authoring` part (`buildSystem/parts.json`).
- A widget changes through SETTLING public methods; a method named `…NoSettle` is a core that
  runs inside someone's settle (`docs/architecture/layout.md`). Gates hold the naming.
- A window is a `FrameWdgt`: a title strip (its "bar"), a body, one payload (`contents`). The
  desktop is the one `WorldWdgt` (`world`), a `PanelWdgt`. The pointer is the
  `ActivePointerWdgt` ("the hand"), which carries what a person drags.
- The tests are macros that play real input and compare pictures, byte for byte. Everything is
  run through `/Users/davidedellacasa/code/Fizzygum-all/fg` (absolute path, never piped).
- The build runs its static gates (the rows of `buildSystem/gates.js`). Read
  `docs/architecture/lint-and-static-checks.md` before judging a gate's line.

### 0.2 The arcs this one stands on

- **The dock bands** (`docs/archive/frame-lifetime-and-docking-plan.md`): a frame released
  over the strip along a window's edge docks there under an `EdgeDockLayoutSpec`; docking is a
  placement, never a rebuild.
- **Several bands a side** (`docs/archive/several-bands-per-side-plan.md`): a side holds a
  list of bands, view mode puts away only the tool bands, a toolbar docks at the depth it
  floats at. Its list a side is what U1 derives instead of keeping.
- **The drag-embed dwell** (`docs/specs/drag-embed-interaction-spec.md`): a carried window
  lands in a container, or docks, only after a hold; §4.1 is the dock offer.
- **Highlights as paint-time records** (`docs/archive/highlights-paint-time-records-plan.md`):
  the wash over a dock offer is a record its host paints, keyed to a box.
- **The desktop's corner pieces** (`docs/archive/desktop-corner-spec-dissolution-plan.md`) and
  **the stretch spec** (`docs/archive/stretch-layout-spec-unification-plan.md`): the desktop
  keeps a window's place as fractions of its box and lays itself out again at a browser
  resize (`WorldWdgt._reLayoutDesktop`). U2 makes that box the room the bands leave.
- **Undo of moves** (`docs/archive/undo-of-moves-and-resizes/`) and **one order of undo**
  (`docs/archive/one-order-of-undo/`): a surface records where a widget stood as fractions of
  itself (`PanelWdgt.standingOf`, `noteGestureEnded`). U2 passes a band over in both.
- **This plan's own shape** follows `docs/archive/one-order-of-undo/one-order-of-undo-plan.md`:
  edits proven on a scratch copy and shipped as patches, pictures captured by the run and
  checked hash by hash, a plant per rule.

### 0.3 What stands today (READ at Fizzygum `2e13d633`, Fizzygum-tests `200597ec65`)

- `src/FrameWdgt.coffee` is 3,277 lines; its `#: docking` category is 515 of them, the
  second largest after layout (605). MEASURED:
  `awk '/^  #: /{c=$0; sub(/^  #: /,"",c)} {n[c]++} END{for(k in n) print n[k], k}' Fizzygum/src/FrameWdgt.coffee | sort -rn | head -4`.
- A window keeps its bands in a field, `dockedFrames` (a side to a list, outermost first),
  beside its children: built in its constructor, pushed to by a dock, filtered when a child
  leaves, and pushed to by hand when a band changes side.
- `src/EdgeDockLayoutSpec.coffee`'s header: "I name no host type. Any container whose arrange
  drives its slots can hold docked frames; today FrameWdgt is the one that does."
- The hand's climb for a dock offer stops below the desktop
  (`ActivePointerWdgt._dockBandUnderPointerFor`: `while wdgt? and wdgt isnt world`), asking
  each widget `dockSideAt?`.
- The desktop lays out what stands on it against its own bounds: a window's fractions
  (`StretchLayoutSpec`, three reads of `fig.parent.bounds`), the keep-within clamp, the corner
  pieces, the icon grid's origin, and the record an undo of a move restores.
- 687 SystemTests. No test holds a window at a screen edge long enough to dock (MEASURED,
  §5.2).

### 0.4 The reframes (read these before the design)

1. **The seam is an object a host answers, not a mixin and not a base class.** The two hosts
   share no ancestor where docking belongs (`FrameWdgt` is a `ClippingWdgt`, `WorldWdgt` a
   `PanelWdgt`; their common ancestor is `Widget`, where docking would reach every widget),
   and the project keeps no mixin for behaviour that holds a rule. So what a host does about
   its docks is a class of its own, `EdgeDocks`, and being a host is answering
   `edgeDocks()` with one. The object keeps nothing: the host makes one at each asking.
2. **A side's bands are derived, never kept.** A band is a child of its host that carries an
   edge spec; its place among its side's bands is a `rank` on that spec. With no list beside
   the children there is nothing to keep in step when a band leaves, is destroyed, changes
   side, is copied, saved or loaded, and the desktop needs no list either.
3. **"Making room" is one box, asked by name.** The survey asked the owner for "the world's
   arrange precedence" between bands and what the desktop already places. No precedence is
   needed: the bands are placed by the docks, and everything else is placed in the room they
   leave (`workArea`). Every place the desktop's whole box was read as "the room" asks for
   the room instead, each by a named call, so a reader the plan missed still reads the whole
   box and shows as a widget behind a band, never as a crash.
4. **The desktop is asked last, and only that.** The hand's climb already goes up from what
   lies under the pointer; letting it reach the desktop gives "a window's own edge wins over
   the screen's" with no rule of its own.
5. **A band remembers the window it was, by the window's own size** (U3). The record is the
   CARRIER's extent (the frame's), not its payload's: a toolbar's window wears its bar across
   its run, so which window wraps a payload turns on the window's own shape, and re-wrapping a
   recorded payload gave another window (MEASURED, §5.6).

### The words this plan uses

- **host**: a widget that takes frames in at its four edges. A window; after U2, the desktop.
- **band**: a frame that is a child of a host and carries an `EdgeDockLayoutSpec`. Also "a
  docked frame". Its **payload** is what the frame holds (`contents`); the frame itself is
  the **carrier**.
- **side**: `top`, `bottom`, `left`, `right`. **rank**: a band's place among the bands of its
  side; a greater rank stands nearer the host's content.
- **slot**: what one band takes out of the host's body: the band's inset, the band, and the
  host's body margin toward what stands inward of it.
- **engaged**: a dock that counts. A window in view mode disengages the dock of a band whose
  payload is there for editing (a toolbar): hidden, no room taken, still docked.
- **offer**: the strips `dockBandDepth` (50) deep along a host's edges; a frame held there is
  offered that side. **wash**: the blue fill the host paints over the band a release would
  make.
- **work area**, also **the room**: what the bands at the desktop's edges leave of it.
- **the strip**: a window's title strip, which a person drags it by; a band's runs down its
  side or across its top.

## 0.5 Cold-execution protocol (how to run this plan)

`ROOT` stands for `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` for
`ROOT/Fizzygum/docs/plans/screen-edge-docks`. Write each path out in a command: a shell
variable does not outlive one command here, and the working directory is not kept between
commands. Use `git -C <absolute repository>` for every git command, and `ROOT/fg` by its
absolute path, never piped.

1. **Read first**, in this order: `ROOT/CLAUDE.md`, `ROOT/Fizzygum/CLAUDE.md`,
   `ROOT/Fizzygum-tests/CLAUDE.md`; this plan, whole (§3 is the design, §7 the steps, Appendix
   B the patches file by file); `Fizzygum/src/macros/CLAUDE.md` (how a macro test is written
   and driven).
2. **Where things stand**: `ROOT/fg status`. Expect:
   - Fizzygum with nothing under `src/` or `buildSystem/` changed since `2e13d633`:
     `git -C ROOT/Fizzygum diff --stat 2e13d633 HEAD -- src buildSystem` prints nothing, and
     `git -C ROOT/Fizzygum status --short` shows this plan's folder and two notes at most
     (` M docs/BACKLOG.md`, ` M docs/plans/unification-survey-plan.md`,
     `?? docs/plans/screen-edge-docks/`), or nothing if they are committed already;
   - Fizzygum-tests at `200597ec65` (`git -C ROOT/Fizzygum-tests rev-parse --short=10 HEAD`),
     clean; 687 tests; no leftover test browser (`ROOT/fg killz` if there is one).
   If source or tests moved since, the patches may still apply: §7 says what to do when one
   does not.
3. **Commit the plan first**, if step 2 showed it uncommitted: one docs commit in Fizzygum of
   exactly those three paths (`git -C ROOT/Fizzygum add docs/plans/screen-edge-docks docs/BACKLOG.md docs/plans/unification-survey-plan.md`),
   message `Docs: docks at the screen's edge, the plan` with your attribution lines, by
   `git commit -F <file>` (a backtick in a `-m` string is run by the shell). Run
   `ROOT/fg doc-narration` before it: its last line begins `OK — `.
4. **Then the units, in order: U1, U2, U3, U4** (§7). U1 to U3 are one loop each, the same
   eleven steps; U4 is the docs, the production tree, three audits, the notes, the ONE
   gauntlet and the close. A unit is committed only on its green gate, the tests repository
   first.
5. **Long operations** (the build, a capture, the axis matrix, the plant check, the presuite,
   the suite by finger, the gauntlet) are started ONCE in the background with their output
   redirected to a log, and waited for: the harness tells you when one ends. No polling loop.
   `fg` runs one long operation at a time, and nothing else heavy runs beside a suite whose
   verdict you quote. Expected, from the rehearsal on this machine: the build under a minute; a
   capture 1.5 to 2.5 minutes; the axis matrix 2 to 5; the followers 1 to 3; the plant check
   2.5 to 4; the presuite about 6; the suite by finger under 2; `fg homepage` 2; each of U4's
   audits 1.5 to 3; the gauntlet about an hour (3691 s). A unit's machine time there was 15
   minutes (U1), 22 (U2), 21 (U3) and 70 (U4).
6. **Never**: push; `git stash`; edit a patch's design to pass a gate; capture over a picture
   this plan does not list; touch anything under `Fizzygum-builds/` by hand; pipe an `fg`
   call whose exit code you act on.
7. **When this plan and the tree disagree**: names are the authority, line numbers are not
   (grep the method name). A step that fails as this plan did not foresee is reported, not
   worked around: say what failed, with its log, and stop. §9 has the risks this plan knows
   and what each looks like.

---

## 1. The mechanism as it stands (READ at Fizzygum `2e13d633`; names are the authority, line numbers drift)

### 1.1 Docking lives in the window

`FrameWdgt`'s `#: docking` category holds two things under one roof.

**What a host does** (twenty-six methods, all leaving in U1):

- *Which frames stand at a side.* `dockedFrames` (the field), `_bandsAt` (those that count),
  `_framesInMySlots`, `dockedPayloads`, `_isMyDockedFrame`, `_freeDockSlotOf` (drops a child
  from the lists as it leaves).
- *What they take.* `_bandThicknessesAt`, `_dockThicknessAt`, `_sideThicknessFor`,
  `_slotThicknessFor`, `_dockedBandInset`, and four one-line wrappers
  (`_topDockThickness` … `_rightDockThickness`).
- *Where each stands.* `_bandBoundsAt`, `_bandBoxesAt`.
- *The offer and its picture.* `dockSideAt`, `_dockBandsBox`, `dockBandBoxAt`,
  `bandBoxIfDocked`.
- *The dock.* `dockFrame`, `_dockFrameNoSettle`, `_edgeDockSpecFor`.
- *The mode.* `_myModeEngagesMyDocks`, `_reflectDockVisibilityNoSettle`,
  `_engageDocksNoSettle`.
- Two more names leave by a rename: `_bandThicknessUnder` and `_bandBoxTakenOf` are a BAND's
  own measures, which the host's code calls on the band; they become public
  (`bandThicknessUnder`, `bandBoxTakenOf`) since another class calls them. Twenty-eight
  names leave the window in all.

**What a band does** stays where it is: `_myEdgeDockSpec`, `dockHost`, `dockAtSide` and
`_reSideMyDockNoSettle` (the "Dock ▸ side" row), `floatOutOfDock` (the "Float" row), the
band's look derived from its spec, `wantsDetachOfChild` (the host's leave to lift a band out
by its strip), and a Maker's own bands (`_buildDockedToolbarsNoSettle`, `addToolbarAtSide`,
`_bandsMyContentBrought`).

The host's part names a window in few places: the box the bands stand in (the body, inside
the title strip and the border), the body margin, the box whose edges are offered, the mode
(a window that holds an edit mode and is viewing), the collapsed window (no body, no bands),
and the content's height when a slot is added. Everything else is arithmetic on a box. MEASURED
on the first prototype (§5.1): with those few answers given, thirteen of the host's methods
ran on the desktop exactly as written for the window.

### 1.2 The hand asks each widget on its climb, and stops below the desktop

`ActivePointerWdgt._dockBandUnderPointerFor(payload)` goes up from the widget under the
pointer, and at each widget that answers `dockSideAt?` and is not inside the payload asks it
the side at the pointer, mapped into that widget's own plane. The loop ends before the
desktop (`while wdgt? and wdgt isnt world`). The first side answered arms a dock:
`world.dragEmbedDockBandDeclared = {host, box}` (the wash the host paints, the box being
`host.bandBoxIfDocked payload, side`), and the release adds the payload to the host with
`dockSide:` (`FrameWdgt._addNoSettle` routes that option to `_dockFrameNoSettle`).

### 1.3 The desktop lays out against its own bounds

The desktop keeps a free-standing window's place as four fractions of the desktop's box
(`StretchLayoutSpec`, which reads `fig.parent.bounds` in three places) and, at a browser
resize, grants each window its place again and re-seats the corner pieces
(`WorldWdgt._reLayoutDesktop`; `Widget._moveInDesktopToFractionalPosition`; the corner branch
of `Widget._reLayout`, which the clock and the bin opener stand by). The same whole box is
read by the keep-within clamp (`Widget._clampedPositionWithin`: a window an opener places, a
tooltip, a widget fresh on the hand), by the icon grid's origin
(`IconGridPanelWdgt._iconSlotTopLeft`), and by the record an undo of a move restores
(`PanelWdgt._edgesIKeepOf`, `_boxMyRecordGrants`). The desktop's icons carry no record: they
stand where a person put them, in pixels.

### 1.4 The words of a held drag hang below the payload

While a carried window charges and once it is armed, the hand declares a ring and a label
(`world.dragEmbedChargeRingDeclared`, `world.dragEmbedLabelDeclared`), each with a point it
computed itself: just below the payload's bottom edge, from its left edge. A window held at a
screen edge hangs past the screen's bottom or starts left of it, and its ring and label with
it: off the screen (MEASURED on the first build of U2, §5.5).

### 1.5 A band leaves wrapped round its payload

A band lifted out by its strip (`_beforeBeingGrabbed` reads the payload's extent while the
band still grants it; `_reactToBeingGrabbed` applies it once the frame is on the hand) or
floated by its row (`floatOutOfDock`) becomes a window that wraps its payload AT THE EXTENT THE
BAND GAVE IT (`extentWrappingPayloadAt`). A band is as long as the edge it stands along, so
the window that comes out is that long.

### 1.6 The gates that read this shape

- `buildSystem/check-complexity-ratchets.js`: a method ceiling per large class
  (`FrameWdgt` 194, `WorldWdgt` 168) and a complexity ceiling per large method
  (`FrameWdgt#_positionAndResizeChildren` 47).
- `buildSystem/lib/pointer-handlers.js`: the table of position queries the hand makes
  (`POSITION_QUERIES` names `dockSideAt`), read by the raw-pointer-reads gate and its
  self-test.
- The layering, tier-naming and call-separation gates: a method that settles is public and
  named so; a `…NoSettle` core is called only inside a settle; a public method is not called
  on `@` from a private path that already settles.
- `method-categories`: every method stands under a `#:` category of its class.
- The dead-method and unresolved-send gates: a method nobody calls, or a call nothing
  answers, fails the build. They are what proves U1 left no caller of a removed name.
- The two rigs that name a window's bands: `Fizzygum-tests/scripts/menu-click-sweep-headless.js`
  (its docking roots) and `scripts/serialization-roundtrip-headless.js` (its teardown
  fixture).

---

## 2. Why it is shaped this way

- **The window was the only host, so the host's code was the window's.** The dock bands
  arrived with the frame-lifetime arc as a property of a window; the spec they attach by was
  written host-neutral ("I name no host type") and nothing else was. Each later arc (several
  bands a side, the band's depth, the view mode) added to the same category.
- **The list beside the children came with several bands a side.** Order within a side had
  to live somewhere; a list a side was the direct way. Its cost is every place the two must
  agree: a child leaving, a re-side (the band leaves one list and joins another by hand), a
  copy, a load (the lists are rebuilt from the children's specs).
- **The hand stops below the desktop because the desktop offered nothing.** The climb for a
  dock offer was written with windows for hosts, and ends before the desktop
  (`while wdgt? and wdgt isnt world`).
- **The desktop's box was the room because nothing took room from it.** Every reader of
  "where may a thing on the desktop stand" reads `@parent.bounds` or `@bounds` directly; none
  is wrong today.
- **A band leaves wrapped round its payload because its chrome changes as it leaves.** A
  band wears a grip strip where a window wears a title strip, so a frame kept at the band's
  outer size would squeeze its payload; the frame re-wraps the payload at the extent it had
  in the band instead (`FrameWdgt._beforeBeingGrabbed`'s own comment says so). That keeps the
  payload's extent, which is the band's doing, not the window's it had been: right for a
  Maker's own toolbar, which was never a window, and wrong for a window a person docked.

---

## 3. The design, by unit

Four units. U1 moves the host's half of docking out of the window and derives a side's
bands; nothing a person can meet changes, and every existing docking test holds it. U2 makes
the desktop a host. U3 gives a band the window it was. U4 is the docs.

### 3.1 U1: a host's docks are an object it answers; a side's bands are its children

**The new class, `src/EdgeDocks.coffee`** (core; no widget, no state but `@host`). A host
answers `edgeDocks()` with `new EdgeDocks @`, at each asking. Its header is the reference for
what a host is. Its members:

| | |
|---|---|
| `framesAt(side)` | every frame docked at a side, outermost first: the host's children carrying an edge spec of that side, sorted by `layoutSpec.rank` |
| `frames()` | all of them, in the slots' order (`SIDES`, then each side's outermost first) |
| `bandsAt(side)` | those that COUNT: the dock engaged, and the host's body there to hold them |
| `payloads()` | the payloads of `frames()` |
| `holds(aWdgt)` | is it a band of this host |
| `letsLeave(aWdgt)` | may it leave by its own gestures: a band of this host, while the host's mode engages every dock |
| `thicknessAt(side)` | what the bands that count at a side take out of the body |
| `bandInset()` | how much further a band stands in than the host's body margin (the theme's `dockedBandInset`, 8, less that margin; never below 0) |
| `placements(stackHeight)` | `{band, box}` for every band that counts, for the host's arrange to apply |
| `sideOfferedAt(point)` | the offer: which side, if any, a point of the host's plane falls at |
| `offerBoxAt(side)` | the strip of the offer at a side: where to aim |
| `boxIfDocked(aFrame, side)` | the band a frame would be: what the wash shows |
| `dockNoSettle(aFrame, side)` | THE dock: build the spec, add the frame under it, reflect visibility, mark the host's layout, tell the host |
| `reSideNoSettle(aBand, side)` | move a band to another side: an edit of its spec |
| `reflectVisibilityNoSettle()` | a band is drawn exactly while it counts |
| `engageNoSettle(engaged)` | the host's mode flipped: engage or put away each band by what its payload is |
| `_specFor`, `_rankJoining`, `_boxesAt`, `_boundsOfSide`, `_sideThicknessFor`, `_slotThicknessFor`, `_bandThicknessesAt` | the terms above are built from |
| `@SIDES` | `["top", "bottom", "left", "right"]`, the order an arrange places them |

**What a host answers**, each OPTIONAL, with a plain box's answer for default (the class asks
`@host.x?() ? default`):

| the host's answer | a plain box | a window |
|---|---|---|
| `edgeDockBodyBox()` | its bounds | its body, inside the title strip, the border and the body margin |
| `edgeDockBodyMargin()` | 0 | its body margin |
| `edgeDockOfferBox()` | its bounds | the box inside its title strip and its grip strip |
| `offersEdgeDocksNow()` | always | not a pop-up, not collapsed, not while its mode puts a band away, not standing in view-mode content |
| `holdsEdgeBandsNow()` | always | not while collapsed |
| `engagesEveryEdgeDock()` | always | unless it holds an edit mode and is viewing |
| `contentHeightWithEdgeSlot(side, slot)` | what its top and bottom bands, and that slot, leave of its height | its own steady content height with the chrome so changed |

**What a host is told**, each a capability too: `noteBandDocked(aBand)` by the docks, once
the band is the host's child (a window tells the payload, `noteDockedOn`: a toolbox then moves
the tool between the person and the window); `noteBandLeft(aBand)` by the band itself as its edge spec goes
(`FrameWdgt._setLayoutSpec`), since leaving a slot is exactly dropping that spec (a window
tells the payload, `noteUndockedFrom`).

**A side's bands are derived.** `EdgeDockLayoutSpec` gains `rank` (a number, 0 until a dock
sets it). `_specFor` gives a docking frame one more than the greatest rank at its side
(`_rankJoining`), so it joins nearest the content, as a push to the end of a list did; a
re-side takes the new side's next rank the same way. `dockedFrames`, its constructor lines,
`_freeDockSlotOf` and the hand-kept push in `_reSideMyDockNoSettle` go. A copy, a save and a
load carry the docks because they carry the children and their specs; nothing rebuilds a
list.

**One dock.** `EdgeDocks.dockNoSettle`. From outside it is an add naming the side,
`host.add frame, dockSide: side` (`FrameWdgt._addNoSettle` routes the option to it): the
hand's release docks so, and so do the tests. A window building its content's own toolbars,
a settle already running, calls it itself (`_buildDockedToolbarsNoSettle`, which the
"Toolbar" row that brings a missing band back reaches too). The public `dockFrame` and its
core `_dockFrameNoSettle` go.

**The hand** asks `wdgt.edgeDocks?` on its climb and then
`wdgt.edgeDocks().sideOfferedAt wdgt.screenPointToMyPlane @position()`; the wash's box is
`host.edgeDocks().boxIfDocked payload, side`. The climb's bound is unchanged in U1.

**The window keeps** its seven answers, its two notes, `wantsDetachOfChild` (now
`@edgeDocks().letsLeave aWdgt`), and the band's half. Its arrange applies what the docks
answer: one loop over `@edgeDocks().placements stackHeight` where it walked sides and bands.

**The gates.** `FrameWdgt`'s method ceiling goes DOWN 194 to 178 and
`FrameWdgt#_positionAndResizeChildren`'s complexity ceiling 47 to 45, each with its dated
reason; `POSITION_QUERIES` names `sideOfferedAt` where it named `dockSideAt`, and the
raw-pointer-reads self-test plants the new call. No ceiling is raised in U1.

**The tests.** 114 tests and two rigs read a window's bands by the old names; U1 renames what
they ask (`host.edgeDocks().framesAt(side)`, `payloads()`, `sideOfferedAt`, `offerBoxAt`,
an add naming the side), with no claim changed. One test gains claims:
`SystemTest_macroSecondBandJoinsItsSide` holds that a band's place is its RANK, wherever it
stands among the window's children (two bands sent to another side and back), and that a
collapsed window counts no band and draws none. Until those claims no test could tell a
derived side from a kept list, or `holdsEdgeBandsNow` from "always" (three plants passed
every test, §5.4). One picture moves: the code browser's list of core classes shows
`EdgeDocks`.

### 3.2 U2: the desktop is a dock host, and makes room

**The desktop answers its docks**: `WorldWdgt.edgeDocks: -> new EdgeDocks @`. It answers none
of the seven optional questions and neither note. So its bands stand in its whole box with no
margin of its own (each the theme's band inset, 8, in from the screen's edge: the owner's
ruling 4), it always offers and always holds, and no mode of its puts a band away.
`WorldWdgt._addNoSettle` routes an add's `dockSide` to `@edgeDocks().dockNoSettle`, as the
window's does.

**The hand reaches the desktop**: the climb's bound becomes `while wdgt?`. The desktop is
asked last, so a window's own edge under the pointer wins, and elsewhere along a screen edge
the desktop's offer holds whatever lies there (the owner's ruling 3: any window, as on a
window's edge). The desktop paints the wash itself, under what stands on it.

**The room.** `PanelWdgt.workArea: -> @bounds` (a surface's room is its box), and
`WorldWdgt.workArea` answers its box less `edgeDocks().thicknessAt(side)` at each side: pure,
read off the bands' specs. The readers of §1.3 ask for it, each by name:

| reader | what it placed in the whole box, and now places in the room |
|---|---|
| `StretchLayoutSpec._holderBoxOf(fig)` (new; its three reads go through it) | the box a window's four fractions are of |
| `Widget._moveInDesktopToFractionalPosition(holderBox)` | a window granted its place at a reflow; an edge recorded AT the box's edge (a fraction of exactly 0) now follows that edge (it was left alone: `> 0` becomes `>= 0`) |
| `Widget._clampedPositionWithin` | whatever is kept inside the desktop: a window an opener places, a tooltip, a widget fresh on the hand |
| the corner branch of `Widget._reLayout` | the clock, the bin opener |
| `IconGridPanelWdgt._iconSlotTopLeft` | where a new icon lands |
| `PanelWdgt._edgesIKeepOf`, `_boxMyRecordGrants` | the record an undo of a move restores |

**The reflow.** The desktop gains an arrange of its own (`WorldWdgt._reLayout`): the base
pass, then, if the room is the one the desktop was last laid out by (a field,
`_workAreaLaidOut`), only the bands are placed (`_reLayoutEdgeBands`: each band driven to the
box `placements` answers); else the whole desktop is laid out again (`_reLayoutDesktop`, the
browser-resize reflow, now in the room). `_reLayoutDesktop` places the bands, grants each
window its place in the room, re-seats the corner pieces, and moves the free-standing desktop
icons by the shift of the room's top-left corner (icons keep no record, so a corner shift is
all that can be said of them: a band at the left or the top moves them over, its leaving
moves them back, and a band at the right or the bottom, or a smaller browser, leaves them
where they are). A dock and a re-side mark the desktop's layout through the docks (`dockNoSettle`,
`reSideNoSettle`); a band collapsed or opened changes the room too, and the desktop's next
arrange sees it by the same comparison; a band's LEAVING is seen by
`WorldWdgt._reactToChildRemoved`, which marks the layout when the room differs from the one
laid out (by the time the desktop hears, the frame is no band: its spec went as it was
lifted). A load ends by stating the room of the desktop it restored
(`_attachSnapshotChildrenNoSettle`: `@_workAreaLaidOut = @workArea()`), so what the file holds
is not moved over a second time.

**A band at a screen edge is a band, and no window of the desktop's.**
`FrameWdgt.isInternal` answers true for any band (the card look, on whichever host);
`isTopLevelWindow` excludes a band (so it is never the window in front, and not among
`world.windows()`). Its menu rows and `floatOutOfDock` ask `dockHost().edgeDocks().letsLeave`
where they asked the parent's `wantsDetachOfChild`, which the desktop does not have.

**A toolbar there works for the person.** `ToolbarWdgt.hostWindow` answers a FRAME host only
(`host if host?.isFrame?()`), so a toolbar docked at the desktop's edge reads as floating to
every tool, and the desktop, which answers neither note, is told nothing: no tool changes
hands. The one place that asked "do I float" by `hostWindow` to re-hug the toolbar's window
(`ToolbarWdgt`'s depth reconcile) asks `dockHost` instead: a band is placed by its host on
either.

**Undo.** `PanelWdgt.standingOf` answers undefined for a band and `noteGestureEnded` returns
for one: a band stands at no place a surface keeps, so docking, lifting out and re-siding are
no steps, on the desktop as on a window. A widget moved beside a band records its place as
fractions of the room and is put back exactly (the readers above).

**The words of a held drag.** The hand declares `carriedBox: payload.bounds` with the ring
and with the label, in place of a point. `WorldWdgt.dragAffordancePlaceBy(carriedBox, extent)`
(public, pure) answers where an affordance of that extent stands: the row just below the box
from its left edge, or the row just above it where below would fall past the screen's bottom,
then clamped inside the screen. The label's reconciler and the ring
(`DragChargingRingWdgt.updateChargeDeclaration`) both ask it. At a dock the label reads
"Drop to dock at the left of 'Desktop'" (the hand's existing words with the desktop's name).

**The toolkit.** In script mode `dragWindowByTitleBy_InputEvents` moves a window by `moveTo`;
for a band in a slot it keeps the gesture (a drag of its strip lifts it out, and no `moveTo`
moves what a host's docks place).

**The gate.** `WorldWdgt`'s method ceiling goes 168 to 175, with its dated reason: `edgeDocks`,
`workArea`, `_reLayout`, `_reLayoutEdgeBands`, `_addNoSettle`, `_reactToChildRemoved`,
`dragAffordancePlaceBy`. It is the one number of the run that goes up.

**The tests.** Five new (Appendix C.1 to C.5), 40 pictures. Two existing pictures move, both
by the affordances: `SystemTest_macroDockPreviewIsTheBandItMakes` `image_0` (the armed label
now inside the screen) and `SystemTest_macroSubMenuDroppedIntoPanelPinsItself` `image_2`,
whose step is restated to picture the menu ARMED, its label above it, where it pictured the
menu mid-charge: the ring, off the screen until now, shows, and how far it has filled when a
picture is taken follows the playing speed (§5.5). The menu sweep gains a root for a band at
a screen edge, and the serialization rig's teardown fixture declares the affordances by the
carried box.

### 3.3 U3: a docked window comes back out as the window it was

`EdgeDockLayoutSpec` gains `extentAtArrival`: the extent the CARRIER had as it arrived from
somewhere. `EdgeDocks._specFor` records it for a frame that stands somewhere (a parent: a
window on the desktop, a frame on the hand): the frame's extent, or, for one that arrives
collapsed, the extent it keeps to open at (`extentWhenCollapsed`). A frame fresh from its
constructor (a band its host builds in place) records none.

Both exits take it back. Lifted by its strip: `_beforeBeingGrabbed` reads the record beside
the payload's extent (into `_extentBeforeTheBand`), and `_reactToBeingGrabbed` sets the
extent to the record, else to the payload wrapped as before. Floated by its row:
`floatOutOfDock` reads the record before the frame leaves, and sets it the same way. A re-side
keeps the record (it edits the same spec); a save carries it (a spec's fields are saved).

A band lifted out while COLLAPSED is untouched (`_beforeBeingGrabbed` reads nothing for a
collapsed payload, as today): it leaves as the bar it is, as long as its edge. §11 files it.

This changes what happens at a window's edge too (item 8 of "What a person can meet
change"). Three existing tests say so: `SystemTest_macroToolbarDocksAtTheDepthItFloatsAt`
(its steps 4 and 7 claimed the lifted toolbar kept the band's shape; they now claim the
window it was, and step 7 shapes it by its grip before the next dock),
`SystemTest_macroSecondBandJoinsItsSide` and
`SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom` (each pictures a toolbar lifted
out of a window's band, now as tall as it floated; five pictures). One new test (Appendix
C.6) and two claims more in the save-and-load test (its fifth and its seventh).

No gate's number moves in U3. (A helper for the one-line rule both exits share would be
`FrameWdgt`'s 179th method against its ceiling of 178; the rule is one expression, so it is
written at both exits.)

### 3.4 U4: the docs

Seven living documents brought to the present tense, and one line of the survey: Appendix
B.4. Then the production tree, three audits on the touched tests, the notes, the one
gauntlet, the close.

---

## 4. The argument

### 4.1 Why an object the host answers

The alternatives were a shared base class, a mixin, and leaving the code in the window with
the desktop calling it. A base class has no home (§0.4). A mixin is what the project removed
and keeps out (`docs/archive/mixin-removal-plan.md`). The desktop calling the window's
methods is what the first prototype did to prove the code is host-neutral, and it is not a
design: thirteen methods of a window borrowed by a widget that is no window. An object the
host answers is the project's own pattern for a behaviour two unrelated classes share (a
plain collaborator class, as `MacroToolkit` is), and it lets a host be defined by ONE question
(`edgeDocks()`), which is also what the hand asks on its climb.

### 4.2 Why the object keeps nothing

A kept `EdgeDocks` would be a second place the docks live: a field to build, to save or to
skip in a save, to copy or to rebuild in a copy, to clear in a teardown. A view built at each
asking has none of that, and costs an allocation where a method call stood. MEASURED: the
suite's times do not move (§5.7).

### 4.3 Why bands are derived by a rank

Order within a side is the one fact the children's order cannot give once a band changes
side (it keeps its place among the children and must join the new side last). A rank on the
spec states it where every other fact of the dock already lives, so a copy and a load carry
it for nothing. The list a side could not be kept AND shared with the desktop without the
desktop keeping one too.

### 4.4 Why a work area, and not a precedence in the arrange

A precedence says who wins where two layouts want the same pixels. Nothing here competes:
the bands take the edges, and everything else is placed in what is left. One box says "what
is left"; the readers were already reading one box. The alternative, shrinking the desktop
itself, would move the canvas's own coordinates and every screen-point mapping with them.

### 4.5 Why windows move in proportion and icons by the corner

A window's place on the desktop IS four fractions of the desktop's room (what makes it keep
its place at a browser resize). Making room is a change of that room, so a window moves as
at a resize: in proportion, kept inside. An icon has no record and stands in pixels; the only
change of the room that says where an icon should go is its corner's shift. The first
prototype's pictures showed both moving over by the band's width; §6.3 tells the owner the
difference.

### 4.6 Why the carrier's extent

§0.4, reframe 5, and §5.6: the payload's recorded extent, re-wrapped in the chrome the frame
wears as it leaves, gave a 201×213 window for one that had been 114×300.

### 4.7 Why now

The survey ranks it Medium to High against Medium to Large; the owner picked it. And the
arcs it needs are closed: several bands a side (the placement is one function), the
highlights as records (the wash needs no window), the undo of moves (a surface's record is
one pair of methods to pass a band over in).

---

## 5. What was measured

Every claim here is MEASURED (run, with its line), READ (from the code named) or UNVERIFIED
(said so). Three trees were used, none of them the working trees: today's build with a plant
over it (the first prototype), the PROVING clones (real clones of both repositories under
`Fizzygum-tests/.scratch/`, where the edits were made and each unit committed), and the
REHEARSAL clones (fresh clones, the plan's own patches applied by the plan's own steps).
Appendix A.2 has every run's line.

### 5.1 The first prototype: the host's half does not need a window

`prototype/first-prototype/screen-dock-plant.js`, loaded over today's build with no source
change, gives the desktop the few answers of §1.1 and lets the hand's climb reach it. MEASURED
(`results/probe-2.txt`, `probe-3.txt`, a 1280×760 page):

- Thirteen of the window's host methods ran on the desktop as written. A toolbox released at
  the left edge after the dwell became a band at `[8@8 | 96@744]` with the card look; with a
  text bar across the top, `[8@62 | 96@690]` beside `[8@8 | 1264@46]`: the corners as a window
  gives them.
- The band's own rows worked with no change ("Dock ▸ Right": `[1176@8 | 96@744]`; "Float": a
  window again), and so did the lift by its strip.
- A toolbox docked there painted on a slide and on the desktop (`marks: onPage 1, onDesktop 1`),
  its tools the person's (`host: undefined`).
- Three rough edges, each of which the design settles: a floated band kept the screen's
  height (`[1176@0 | 96@786]`: U3); a dock at the screen edge left an undo step that changed
  nothing (`canUndo: true` after it, where a dock on a window leaves `false`: U2's two lines
  in `PanelWdgt`); the wash is painted under a window lying there (kept: §6.3).

### 5.2 The prototype in the suite: no test docks at a screen edge by accident

MEASURED: with the plant riding every test's page (`suite-plant.js`, the desktop offering its
edges anywhere, each dock made there said aloud as an error the runner fails on), the suite
passed whole: 687 tests, 0 failed. A control run showed the plant live in a test's page (its
own `SCREEN_DOCKS_LIVE` line). So no existing test holds a frame at a screen edge past the
dwell, and letting the hand's climb reach the desktop moves no existing picture by a dock.
(What DID move two pictures in U2 is the affordances' place, §5.5.)

### 5.3 What the owner tried and saw

`review/index.html`: twelve pictures of the prototype, a table of four decisions with a
recommendation each, and three pages to try (today; the desktop makes room; a band stands
over the edge). The owner ruled all four as recommended (§6.1). The page told the owner the
three rough edges of §5.1 and that the gesture by finger and a save and a load were not yet
tried; both are held by tests now (every new test plays under the finger; Appendix C.4).

### 5.4 U1 on the proving clones

- MEASURED: the build passes with `FrameWdgt`'s ceiling lowered to 178 (its methods: 178)
  and no other number touched. The dead-method and unresolved-send gates pass: nothing calls
  a removed name, and no moved method is left uncalled.
- MEASURED: `'EdgeDocks' in window` on a blank page answers `false`, and
  `'EdgeDockLayoutSpec' in window` too. (A class named like a browser global makes a plant
  pass falsely; this one is not.)
- MEASURED: three plants PASSED every existing test before U1's added claims: a side listed
  by the children's order alone, a re-side that kept its rank, and a window that always holds
  its bands. No test put a band's rank out of step with its place among the children, and
  none collapsed a window holding bands. `SystemTest_macroSecondBandJoinsItsSide` gained
  both, and the three plants bite (`prototype/first-prototype/proof/u1-collapsed-host.js` is
  the probe that asked whether the collapsed rule shows: a collapsed Docs Maker, with and
  without the window's answer).
- MEASURED on the rehearsal, from the patches: the build; the one picture
  (`unit u1, expected: 4 pictures added (0 a new test's), 4 replaced`);
  `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`; the followers clean;
  `PLANT CHECK OK: 17 plants, each seen failing by its claim`; the presuite green on 687
  tests; the suite by finger green on 668.

### 5.5 U2 on the proving clones

- MEASURED (`proof/u2-probe.js`, the product as U2 leaves it, real pointer gestures, a
  1280×760 page). A toolbox docked at the left edge: room `[104@0 | 1176@760]`; the icons'
  first column from x 16 to x 120 (the corner's shift, 104); the clock and the bin where they
  stood; nothing to undo. With a text bar across the top too: the toolbox `[8@62 | 96@690]`,
  the bar `[8@8 | 1264@46]`, room `[104@54 | 1176@706]`, the clock at `[1177@68]`. A
  document docked at the right: `[972@8 | 300@744]`, room `[0@0 | 972@760]`.
- MEASURED, the browser's window made smaller with two bands docked (1280×760 to 1000×600
  and back): the bands follow the screen's edges (`[8@62 | 96@530]`, `[8@8 | 984@46]`), the
  room is `[104@54 | 896@546]`, the Slides window keeps its place in proportion
  (`[619@203]` to `[480@169]`), the clock and the bin stand in the room's corners, the icons
  stay; back at 1280×760 every box reads as before (`same: true`). **No SystemTest holds
  this**: the harness canvas is one size for a whole test. §11 files it.
- MEASURED (`proof/u2-over-band.js`): a window dragged over a band stays where it is dropped
  (`[20@200]`, over a band at `[8@8 | 96@744]`), in front of it; pressing the band's strip
  brings the band in front. A band and a window stack as two windows do.
- MEASURED, the affordances. On the first build of U2 a toolbox held at the left screen edge
  showed no label: it hung past the screen's bottom, and the label with it. With
  `dragAffordancePlaceBy` the label reads whole at the right and at the left edge (claims 3
  and 4 of Appendix C.1 hold it, by the label's box against the screen's). Two existing
  pictures moved, one each of `SystemTest_macroDockPreviewIsTheBandItMakes` and
  `SystemTest_macroSubMenuDroppedIntoPanelPinsItself`, and no other (the rehearsal's step 5
  and its presuite hold that).
- MEASURED: the second of those pictured a carried menu MID-CHARGE. Its ring, off the screen
  until now, shows in the picture, and at `--speed=normal` it had filled further than at
  `fastest`: the picture differed by speed. Restated to picture the menu ARMED (a hold past
  the dwell, a nudge inside the threshold, then the shot), it passes at `fastest` and at
  `normal` (the axis matrix plays both).
- MEASURED: the menu sweep with a root for a band at a screen edge:
  `MENU CLICK SWEEP OK (9211 items + 165 prompt OKs across 1276 menus; 23/23 menu contributors reached; …)`,
  five items and two menus more than without the root, none failing.
- MEASURED on the rehearsal, from the patches: the build;
  `unit u2, expected: 48 pictures added (40 a new test's), 8 replaced`, each by its hash;
  `AXIS MATRIX OK: 273 plays, 7 test(s) × 13 axes × 3`; the followers clean (20 runs, no
  `WORLD_INVENTORY_` line); `PLANT CHECK OK: 33 plants, each seen failing by its claim`;
  the presuite green on 692 tests; the suite by finger green on 673.
- LOOKED at, on the rehearsal's own captures: the two crops (the dock's label whole inside
  the screen where its left end was cut; the carried menu armed, "Drop to insert into
  'panel'" above it, where the old picture had no label), identical under the finger; and
  the five new tests' pictures: the hold (the wash down the left edge under the icons, the
  label on screen), the toolbox a band 8 px in with the icons, the windows and a new icon
  clear of it, two and three bands sharing the edges with the clock and the bin in the
  room's corners, a stroke painted on a slide and one on the desktop from the docked
  toolbox, and the loaded desktop with its two bands.

### 5.6 U3 on the proving clones

- MEASURED, why the carrier's extent (`proof/u3-depth.js`). For a toolbar window shaped
  114×300 by its grip (its payload 112×211), recording the PAYLOAD's extent and re-wrapping
  it on the way out gave a 201×213 window. Recording the frame's extent: lifted out of a
  left band, 114×300; out of a top band (542×96), 114×300, its payload 112×211.
- MEASURED: a helper method for the rule both exits share failed the build by
  `METHOD_COUNT_ABOVE_CEILING` (`FrameWdgt`: 179 methods against a ceiling of 178); the rule
  inlined at both, the build passes with no number moved.
- MEASURED: the depth test's step 7 used the top band to shape its toolbar wider than deep
  (lifted out, it kept the band's shape). The toolbar now leaves as the window it was, so
  the step shapes it by its grip (`resizeWindowTo` 420×130) and claims what it needs: wider
  than deep, more than two columns of cells, in two rows.
- LOOKED at, on the rehearsal's own captures: the five crops and the whole pictures behind
  them. The slides toolbar's window, lifted out of a window's band and put down on the
  desktop, was as tall as the band it left and is 46×849, the extent the fixture opened it
  at before it docked; put down at y 60, its foot and its grip are past the screen's bottom
  (it was opened at y 40, 9 px past it already). The same under the finger. The new test's
  two pictures: the toolbox a short band down a short window's left, its lower tools behind
  the chevron, and the document a band across a wide window's top; then both floating again
  at 96×499 and 300×210, the windows empty of bands.
- UNVERIFIED: whether a COPY of a band carries the record. A spec is copied with its fields,
  so it should; nothing asserts it, and no comment or document claims it.
- MEASURED on the rehearsal, from the patches: the build;
  `unit u3, expected: 28 pictures added (8 a new test's), 20 replaced`, each by its hash;
  `AXIS MATRIX OK: 195 plays, 5 test(s) × 13 axes × 3`; the followers clean (4 runs);
  `PLANT CHECK OK: 40 plants, each seen failing by its claim`; the presuite green on 693
  tests; the suite by finger green on 674.

### 5.7 The cost of deriving

READ: `framesAt` filters the host's children and sorts the few it finds; a window has a
handful of children, the desktop a few tens. `workArea` is asked by each reader of the room,
and builds one `EdgeDocks` and four small sums. Neither runs in paint. MEASURED, as far as a
presuite can see it: its `dpr1` leg took 114 s on the tree before this plan
(2026-12-29, the last run of the arc before) and 108 s, 150 s and 114 s on the rehearsal's
trees after U1, U2 and U3 (U4 changes no source). The 150 s did not come back on U3's tree,
which holds all of U2's code. That is no benchmark (the runs were hours apart); it says only
that nothing a suite run can see got slower.

### 5.8 Every axis a leg plays

`prototype/axis-matrix.js` plays a test alone on each of thirteen axes (the mouse and the
finger at dpr 1 and 2, the script drive alone and with the finger and dpr 2, the virtual
clock alone and by script, WebKit at dpr 1, 2 and by finger at dpr 2, and
`--speed=normal`), three times each. MEASURED on the rehearsal: U1's two tests, 78 plays; U2's seven, 273;
U3's five, 195. Each new test, and each test a unit restates, passed every play.

### 5.9 Before a unit its tests fail; every rule has a plant

- MEASURED on the rehearsal, each of U2's and U3's axis tests played with the unit's tests
  in place on the tree BEFORE the unit:
  - U2's five new tests fail (`Uncaught TypeError: world.edgeDocks is not a function`: the
    desktop answers no docks). An uncaught error is found by the runner's stall bound, two
    minutes a test.
  - U2's two tests whose picture moves PASS there, the restated
    `SystemTest_macroSubMenuDroppedIntoPanelPinsItself` too: before U2 the ring and the
    label stand past the screen's bottom, so the menu armed and the menu mid-charge are
    one picture. What holds U2's change there is each picture's hash (step 5); the
    rule itself is held by two plants on the new test's claims
    (`u2-affordances-stand-below-only.js`, `u2-affordances-are-not-kept-inside-the-screen.js`,
    Appendix A.3).
  - U3's five fail by the claim U3 adds: the depth test (`… the window it was: on the
    desktop, two columns across, its payload as wide as it floated — expected:
    true,true,2,114 found: true,true,2,94`), the two band tests (`… the window it was, at
    the extent it floated at — expected: 46@849 found: 46@429`, and `found: 46@409`), the
    save-and-load test (`each loaded band floats at the extent its window had before it
    docked … expected: 46@599 | 96@499 found: 1946@46 | 96@852`), and the new test by seven
    of its claims (the first: `lifted out by its strip and put down where it stood, the
    toolbox is the window it was … expected: 1300,60,96,499 | 94x410 found: 1300,60,96,177 |
    94x88`) beside its two pictures, which no tree has before a capture.
- Forty plants (`prototype/plants/`, Appendix A.3), one per rule a unit adds: each is a small
  script that takes the rule away in the page, and each is seen failing a named test by the
  claim the plan recorded for it. MEASURED on the rehearsal:
  `PLANT CHECK OK: 17 plants` on U1's tree, `33 plants` on U2's (U1's seventeen again, and
  U2's sixteen), `40 plants` on U3's (all of them).

### 5.10 The audits, the production tree, the gauntlet

MEASURED on the rehearsal, on the tree U3 left with U4's docs patch applied:

- **The production tree.** `HOMEPAGE EXIT=0 OK`; its smoke says
  `[PASS] snapshot round-trip clean`. `EdgeDocks` is in the production image: no part of
  `buildSystem/parts.json` names it (READ), and a build of the `homepage` profile on that tree
  holds the name in `js/pre-compiled.js` (MEASURED; `EdgeDockLayoutSpec` too).
- **The three audits, each on the plan's 122 tests**, each exit 0:
  `✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 122 tests`,
  `✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 122 tests.`,
  `✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout schedules during paint across 122 tests.`
- **The notes.** `close-notes.py` printed the line §7.4's step 5 quotes; `fg doc-narration`'s
  last line began `OK — ` after it, and again after the plan's folder moved to `docs/archive/`.
- **The gauntlet, once, with no other suite or build beside it**: `GAUNTLET EXIT=0 OK`, 34 legs of 34 `PASS`,
  `total=3691s` (Appendix A.2 has the line whole). Its suites: 693 tests, `failed: 0`, at dpr
  1, at dpr 2 and under WebKit, each again by the script drive; 674 by finger. Its
  `revisits` leg: `re-visit profile matches the baseline (0 tests with allowed up-edge
  re-visits, 0 flushes; 693/693 test buckets observed a layout visit)`. Its menu sweep:
  `MENU CLICK SWEEP OK (9211 items + 165 prompt OKs across 1276 menus; 23/23 menu contributors reached; …)`.
- **The close.** No file outside the plan's folder names `plans/screen-edge-docks`, in
  either repository (0 and 0).

---

## 6. Decisions

### 6.1 Ruled by the owner, 2026-12-30 (each was the author's recommendation)

From `review/index.html`, its pictures and three pages to try.

| # | Question | Ruling |
|---|---|---|
| 1 | Do the screen's edges take docks? | **Yes.** The desktop is a dock host. |
| 2 | What does the desktop do about a band? | **It makes room**: icons, windows, the clock and the bin move over, and move back when the band leaves. |
| 3 | What may dock at a screen edge? | **Any window**, as on a window's edge today. |
| 4 | A gap, or flush? | **A gap of 8 px**, the gap a band keeps inside a window. |

And, the same day: **no support for old saved worlds**, no legacy path, no backwards
compatibility. A world file saved before this plan that holds a docked band carries no rank
and no arrival extent; it is not migrated (its bands of one side would read in the order of
the children).

### 6.2 Still the owner's

Nothing before the run. After it, at leisure: any line of §6.3 the owner wants otherwise.

### 6.3 Settled by the author inside those rulings, and told to the owner (say if any should be otherwise)

1. **The seam is an object a host answers** (`EdgeDocks`), built at each asking and keeping
   nothing; no mixin, no base class.
2. **A side's bands are the host's children by a rank on their spec**; the window's lists go.
3. **The desktop is asked last on the hand's climb**, so a window's own edge wins over the
   screen's where the two meet. Along the rest of a screen edge the desktop's offer holds
   whatever lies there, and its wash is painted UNDER a window lying there (a wash over
   everything would need a layer above the windows; the label still names the dock).
4. **Making room: a window moves in proportion, an icon by the room's corner.** A window
   keeps its fractions of the room, as at a browser resize, so it moves by less than the
   band's width (one flush against the edge follows the edge). Icons move by exactly the
   shift of the room's top-left corner, so a band at the right or the bottom leaves them
   where they are (the clock and the bin move in). The prototype's picture showed icons and
   the Slides window both moved over by the band's width: the real change differs for the
   window.
5. **A band at a screen edge is a band**: the card look, no close button, no resize handle;
   never the window in front, and not counted among the desktop's windows. A band and a
   window stack as two windows do, and a window can be dragged over a band.
6. **A toolbar at a screen edge works for the person**, and the desktop hands it no tool.
7. **No undo step for a dock, a lift or a change of side** at a screen edge, as on a
   window's; a widget moved beside a band is undone exactly.
8. **A collapsed band gives its room up**, and takes it back opened.
9. **The ring and the label of a held drag stand above the carried window where below is off
   the screen, and inside the screen.** This is wider than docking (item 7 of "What a person
   can meet change"); it moved two existing pictures.
10. **U3 changes what happens at a WINDOW's edge too**: a window lifted out of a window's
    band is the window it was, not one as long as the edge. Three existing tests said
    otherwise and are restated. It is its own unit and its own commit: left out, U1 and U2
    stand without it, and a band lifted off a screen edge is then a window as tall as the
    screen.
11. **A band lifted out while collapsed stays a bar as long as its edge** (§11): filed, not
    fixed.
12. **The browser-resize reflow with bands is measured by a probe and held by no test**
    (§5.5, §11).

---

## 7. The units

Each of U1, U2 and U3 closes on a green presuite and a green suite by finger; U4 closes on
the one gauntlet. A unit is two commits, the tests repository first, each with the message
file this plan ships (`PLAN/messages/`), ended by your attribution lines.

**If a patch does not apply**, the tree moved since this plan was cut. Do not force it
(`--3way`, `--reject`) and do not edit it. Appendix B says, file by file, what each patch
does; where a hunk's context moved but the method it changes stands, make the same edit by
hand, then go on. Where what the patch changes is no longer there, stop and report.

**The numbers that move.** Three numbers of one gate (`buildSystem/check-complexity-ratchets.js`),
each inside a patch: `FrameWdgt`'s method ceiling 194 to 178 and
`FrameWdgt#_positionAndResizeChildren`'s complexity ceiling 47 to 45 (U1, both down), and
`WorldWdgt`'s method ceiling 168 to 175 (U2, up, its dated reason beside it). No other
ceiling, baseline or gate changes in this plan. A gate that prints any other number is a
finding: stop and report.

**A command's working directory.** A script of the tests repository is run as
`cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests && node scripts/…` in ONE
command (the guard hook refuses a tests script run from another repository). Give
`--prelude=` and `--tests-repo=` absolute paths. The plan's own programs
(`PLAN/prototype/*.js`, `*.sh`) are run by absolute path from anywhere; each finds the tests
repository beside the `Fizzygum` folder it stands in.

### The loop of U1, U2 and U3 (eleven steps; `uN` is `u1`, `u2` or `u3`)

1. **Apply.** `git -C ROOT/Fizzygum apply --check PLAN/patches/uN-fizzygum.patch`, then the
   same without `--check`; then both for `git -C ROOT/Fizzygum-tests` with
   `PLAN/patches/uN-tests.patch`. `git status --short` of each repository shows what the
   unit's section says.
2. **Read** the unit's source diff against Appendix B: every file listed is changed, and no
   other.
3. **Build.** `ROOT/fg build > /tmp/fg-build-run.log 2>&1`, in the background;
   `/tmp/fg-build.verdict` reads `BUILD EXIT=0 OK`. The build runs every static gate.
4. **Capture** the pictures the unit lists, on both pointers:
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt > /tmp/uN-capture.log 2>&1`,
   in the background. The log holds one line a test, each `<name> mouse rc=0 finger rc=0`.
   A capture cleans and writes again EVERY reference of the test it captures. A picture that
   did not change keeps its name (the name carries the pixels' hash) and its `.png`; its
   `.js` record also holds the capturing machine's display (`screenWidth`, `screenHeight`,
   `screenColorDepth`, `hashOfSystemInfo`: provenance, no part of a picture's identity), so
   it shows ` M` where the record was last captured on another display. Commit such records
   as they come. How many there are follows the display of the day; each unit's step 11
   says what the rehearsal saw.
5. **Check what moved.** `node PLAN/prototype/check-moved-references.js --unit=uN`: its line
   beginning `unit uN, expected:` is the one the unit's section quotes, and its last line
   begins `OK — `. A picture that moved and is not listed, or a listed one with another hash,
   is a FINDING: stop and report. Never capture over it.
6. **LOOK.** `node PLAN/prototype/crop-replaced-references.js --out=/tmp/uN-crops`, then
   `--out=/tmp/uN-crops-finger --pointer=finger`: one PNG a replaced picture, the old crop
   left, the new right. Read each; the unit's section says what it must show. Open each NEW
   test's pictures too (`tests/<name>/automation-assets/…/ceilPixRatio_1/*.png`), and read
   them against the test's own words (Appendix C).
7. **Every axis.**
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 --from=PLAN/prototype/results/uN-axis-tests.txt > /tmp/uN-axis.log 2>&1`,
   in the background. Its last line is the unit's `AXIS MATRIX OK: …`.
8. **Followers.** For each test of `PLAN/prototype/results/uN-follower-tests.txt`, four runs
   from `Fizzygum-tests`:
   `node scripts/run-sequence-headless.js <test> SystemTest_macroAnalogClockInspectEdit >> /tmp/uN-followers.log 2>&1`,
   then with `--pointer=finger`, with `--drive=script`, and with both. Each exits 0, and
   `grep -c WORLD_INVENTORY_ /tmp/uN-followers.log` prints 0.
9. **Plants.**
   `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN > /tmp/uN-plants.log 2>&1`,
   in the background. Its last line is the unit's `PLANT CHECK OK: <n> plants, each seen failing by its claim`.
   A plant that leaves its test passing means a rule nothing holds: stop and report.
10. **The gate.** `pgrep -lf legacyScreenSaver` prints nothing (else `pkill -f legacyScreenSaver`).
    `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1`, in the background:
    `/tmp/fg-presuite.verdict` reads `PRESUITE EXIT=0 OK`, every leg `PASS`, and
    `/tmp/fg-dpr1.log` holds the unit's test count with `failed: 0`. Then, from
    `Fizzygum-tests`:
    `node scripts/run-all-headless.js --clock=virtual --pointer=finger > /tmp/uN-finger.log 2>&1`,
    in the background: exit 0, the unit's finger count, `failed: 0`.
11. **Commit**, the tests repository first. Copy `PLAN/messages/uN-tests.txt` to
    `/tmp/msg.txt`, append a blank line and your attribution lines,
    `git -C ROOT/Fizzygum-tests add -A`, read `git status --short` against the unit's
    section, `git -C ROOT/Fizzygum-tests commit -F /tmp/msg.txt`. Then the same for
    `ROOT/Fizzygum` with `PLAN/messages/uN-fizzygum.txt`.

### 7.1 U1: a host's docks are an object it answers; a side's bands are its children

Both repositories. What a person can meet change: nothing.

1. Apply `u1-fizzygum.patch` and `u1-tests.patch`. Fizzygum: 12 ` M` and 1 `??`
   (`src/EdgeDocks.coffee`). Tests: 125 ` M` (123 files of 114 tests, and the two rigs).
2. Read against Appendix B.1. `src/EdgeDocks.coffee` whole: it is the reference for §3.1.
   In `src/FrameWdgt.coffee`, `grep -n 'dockedFrames\|_bandsAt\|dockFrame\|dockSideAt'`
   prints nothing; in `buildSystem/check-complexity-ratchets.js` the two ceilings read 178
   and 45, each with a reason dated 2026-12-30.
3. Build.
4. Capture `u1-pictures.txt` (1 test).
5. `unit u1, expected: 4 pictures added (0 a new test's), 4 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
6. The crop is `SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod` `image_1`: the
   code browser's list of core classes, the same rows a row lower (the list holds one class
   more above them, `EdgeDocks`). Nothing else differs.
7. `AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3`.
8. Followers of `u1-follower-tests.txt` (1 test, restated).
9. `PLANT CHECK OK: 17 plants, each seen failing by its claim`.
10. Presuite: 687 tests. By finger: 668.
11. Commit. Tests: 125 `M`, 8 `A`, 8 `D` (a picture is a `.png` and its `.js`; the test has
    no other picture, so step 4 rewrites no record). Fizzygum: 12 `M`, 1 `A`.

### 7.2 U2: the desktop is a dock host, and makes room

Both repositories. What a person can meet change: items 1 to 7.

1. Apply `u2-fizzygum.patch` and `u2-tests.patch`. Fizzygum: 15 ` M`. Tests: 4 ` M` and 5
   `??` (the five new tests' folders).
2. Read against Appendix B.2. In `src/WorldWdgt.coffee` read `edgeDocks`, `workArea`,
   `_reLayout`, `_reLayoutEdgeBands`, `_reLayoutDesktop`, `_addNoSettle`,
   `_reactToChildRemoved` and `dragAffordancePlaceBy`; in
   `buildSystem/check-complexity-ratchets.js` `WorldWdgt`'s ceiling reads 175 with its reason
   dated 2026-12-30.
3. Build.
4. Capture `u2-pictures.txt` (7 tests: the five new, and the two whose picture moves).
5. `unit u2, expected: 48 pictures added (40 a new test's), 8 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
6. Two crops a pointer. `SystemTest_macroDockPreviewIsTheBandItMakes` `image_0`: the armed
   label, which stood partly off the screen, stands whole inside it; the wash and the
   windows are unchanged. `SystemTest_macroSubMenuDroppedIntoPanelPinsItself` `image_2`: the
   carried menu ARMED, its label reading whole above it inside the screen, where the old
   picture showed the menu with no ring and no label (both stood past the screen's bottom). Then the new tests' ten pictures,
   each against Appendix C: the band 8 px in from the screen's edge with a band's look; the
   icons, the windows, the clock and the bin clear of every band; the wash along the edge
   under a window lying there.
7. `AXIS MATRIX OK: 273 plays, 7 test(s) × 13 axes × 3`.
8. Followers of `u2-follower-tests.txt` (the 5 new tests; 20 runs).
9. `PLANT CHECK OK: 33 plants, each seen failing by its claim` (U1's seventeen run again on
   U2's tree, and U2's sixteen).
10. Presuite: 692 tests. By finger: 673.
11. Commit. Tests, by `git -C ROOT/Fizzygum-tests diff --cached --no-renames --name-status | cut -c1 | sort | uniq -c`:
    106 `A` (the five new tests' ten files, and 48 pictures), 16 `D` (8 pictures), and 4 `M`
    (the patch's) plus the records of step 4: 12 on the rehearsal, the three unchanged
    pictures of `SystemTest_macroSubMenuDroppedIntoPanelPinsItself` in its four folders,
    last captured on a 2560-wide display and written on a 1512-wide one. (`git status --short`
    pairs some replaced pictures as renames: 98 `A`, 8 `D`, 16 `M`, 8 `R` on the rehearsal.)
    Fizzygum: 15 `M`.

### 7.3 U3: a docked window comes back out as the window it was

Both repositories. What a person can meet change: item 8.

1. Apply `u3-fizzygum.patch` and `u3-tests.patch`. Fizzygum: 3 ` M`. Tests: 8 ` M` and 1
   `??` (the new test's folder).
2. Read against Appendix B.3: `EdgeDockLayoutSpec.extentAtArrival`, its one writer
   (`EdgeDocks._specFor`) and its two readers (`FrameWdgt._beforeBeingGrabbed`,
   `floatOutOfDock`). No file under `buildSystem/` changes.
3. Build.
4. Capture `u3-pictures.txt` (3 tests: the new one, and the two whose pictures move).
5. `unit u3, expected: 28 pictures added (8 a new test's), 20 replaced; 0 test(s) removed whole (0 pictures gone with them)`.
6. Five crops a pointer: `SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom`
   `image_1`, `image_2`, `image_3` and `SystemTest_macroSecondBandJoinsItsSide` `image_2`,
   `image_3`. In each the only difference is the slides toolbar's window, lifted out of a
   window's band and standing on the desktop: it was as tall as the band it left (46×429 in
   one test, 46×409 in the other, its grip showing), and is now as tall as it floated before
   it docked (46×849, the extent the fixture opens it at; put down at y 60, its foot is past
   the screen's bottom). Then the new test's two pictures against Appendix C.6.
7. `AXIS MATRIX OK: 195 plays, 5 test(s) × 13 axes × 3`.
8. Followers of `u3-follower-tests.txt` (the 1 new test; 4 runs).
9. `PLANT CHECK OK: 40 plants, each seen failing by its claim`.
10. Presuite: 693 tests. By finger: 674.
11. Commit. Tests, counted as in U2: 58 `A` (the new test's two files, and 28 pictures), 40
    `D` (20 pictures), and 8 `M` (the patch's) plus the records of step 4: 4 on the
    rehearsal, the one unchanged picture of
    `SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom` in its four folders.
    Fizzygum: 3 `M`.

### 7.4 U4: the docs, the closing checks, the close

Fizzygum only.

1. **Apply** `git -C ROOT/Fizzygum apply --check PLAN/patches/u4-fizzygum.patch`, then
   without `--check`: 8 ` M` (Appendix B.4). Read each against the code as the three units
   left it: a sentence the code does not bear out is a finding.
2. **Build** (`src/macros/MACRO-PATTERNS.md` stands under `src/`): `BUILD EXIT=0 OK`.
3. **The production tree.** `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1`, in the
   background: `/tmp/fg-homepage.verdict` reads `HOMEPAGE EXIT=0 OK`. (It builds the
   production profile, runs its smoke, and puts the dev build back. `EdgeDocks` is core, so
   it is in the production image; the smoke's snapshot round trip is the one check that
   loads a world on that tree.)
4. **Three audits on the tests this plan touched**, from `Fizzygum-tests`, one at a time,
   each in the background:
   `L="$(paste -sd, /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/screen-edge-docks/prototype/results/touched-tests.txt)"; node scripts/tier-naming-audit/tier-naming-gate.js --tests=$L > /tmp/u4-tiernaming.log 2>&1`,
   then the same with `node scripts/notification-settle-audit/settle-gate.js` and with
   `node scripts/end-of-cycle-audit/capstone-gate.js`. Each exits 0 and prints a line
   beginning `✓` that says `GATE PASSED`. Exit 2 means the run measured nothing: report it,
   it is no pass. (The gauntlet runs all three on the whole suite; these find a fault in
   minutes, with the test named.)
5. **The notes**, by one script:
   `python3 PLAN/prototype/apply/close-notes.py /Users/davidedellacasa/code/Fizzygum-all/Fizzygum <today as YYYY-MM-DD>`.
   It prints
   `close-notes: BACKLOG.md (4 items out, 2 lines reworded, 3 filed), the survey (4 edits), the plan's ledger (4 items)`.
   It moves the four `docs/BACKLOG.md` items this run closes into this plan's ledger
   (verbatim, each with how it closed), files §11's three items under the archived plan's
   name, rewords the two lines that name a removed method or the plan's old place, and stamps
   the survey's §7 done. It stops, changing nothing, if a line it expects is not there
   exactly once: then report.
6. `ROOT/fg doc-narration`: its last line begins `OK — `.
7. **The ONE gauntlet**, alone on the machine. `pgrep -lf legacyScreenSaver` prints nothing.
   `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`, in the background (about 50 to 60
   minutes); `/tmp/fg-gauntlet.verdict` reads `GAUNTLET EXIT=0 OK`. If it is not green: stop
   and report, naming the leg, its tally (`FAIL` or `FAIL(passed-alone)`) and its kept log
   (`/tmp/fg-<leg>.parallel-fail.log`). Do not run it again in the hope that it passes.
8. **The close**, as `ROOT/.claude/skills/close-arc/SKILL.md` says, with this run's grant in
   place of its wait:
   - `git -C ROOT/Fizzygum mv docs/plans/screen-edge-docks docs/archive/screen-edge-docks`;
   - in the moved plan: an archive stamp ABOVE the status block, which stays, in the form of
     the first block of `docs/archive/one-order-of-undo/one-order-of-undo-plan.md`
     (`> **ARCHIVED <date> — CLOSED, COMPLETE, on one green gauntlet, <n> legs of <n>.**`,
     then each commit's sha, where the living rules stand, and the gauntlet's verdict
     line), and a section `## As built (<date>): what the plan did not foresee` before
     `## BACKLOG ledger`, saying everything that differed from this plan, or that nothing
     did;
   - one line in `docs/archive/INDEX.md`, above the line of `one-order-of-undo/` and in its
     form (`- **`screen-edge-docks/screen-edge-docks-plan.md`** — COMPLETE <date> (…). …`:
     how it was authored, then what stands now, in the present tense);
   - `git -C ROOT/Fizzygum grep -n 'plans/screen-edge-docks'` and the same in
     `ROOT/Fizzygum-tests` print nothing outside the plan's own folder (the new tests'
     `provenance` names the plan by its file's name, not its path);
   - the memory note `screen-edge-docks-arc.md` and its `MEMORY.md` line: done, the two
     shas, and what the run learned;
   - `ROOT/fg doc-narration` again: `OK — `;
   - one commit of Fizzygum with `PLAN/messages/u4-fizzygum.txt` (now under
     `docs/archive/screen-edge-docks/messages/`) and your attribution lines.
9. **NEVER PUSH.** Report: the commits of both repositories, the gauntlet's verdict line,
   everything that differed from this plan, and what §11 files. Your final report IS the
   end-of-arc review.

---

## 8. Verification protocol (the commands)

| What | Command | A pass reads |
|---|---|---|
| Where things stand | `ROOT/fg status` | both repositories' shas, the build FRESH, the test count |
| A build and its static gates | `ROOT/fg build > /tmp/fg-build-run.log 2>&1` | `/tmp/fg-build.verdict`: `BUILD EXIT=0 OK` |
| A unit's pictures | `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp --from=PLAN/prototype/results/uN-pictures.txt` | a line a test, `mouse rc=0 finger rc=0` |
| Only the listed pictures moved | `node PLAN/prototype/check-moved-references.js --unit=uN` | last line begins `OK — ` |
| Old beside new, cropped | `node PLAN/prototype/crop-replaced-references.js --out=<dir> [--pointer=finger]` | one PNG a replaced picture |
| One test, one axis | from `Fizzygum-tests`: `node scripts/run-macro-test-headless.js <test> [--dpr=2] [--pointer=finger] [--drive=script] [--clock=virtual] [--browser=webkit] [--speed=normal]` | `TEST PASSED`, exit 0 |
| A unit's tests on every axis | `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=3 --at-once=8 --from=<list>` | `AXIS MATRIX OK: …` |
| A new test leaves the world as it found it | from `Fizzygum-tests`: `node scripts/run-sequence-headless.js <test> SystemTest_macroAnalogClockInspectEdit` | exit 0, no `WORLD_INVENTORY_` line |
| Every rule bites | `node PLAN/prototype/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=uN` | `PLANT CHECK OK: <n> plants, each seen failing by its claim` |
| One plant by hand | from `Fizzygum-tests`: `node scripts/run-macro-test-headless.js <test> --prelude=PLAN/prototype/plants/<plant>.js` | `TEST FAILED`, the claim of Appendix A.3 |
| A unit's gate | `ROOT/fg presuite > /tmp/fg-presuite-run.log 2>&1` | `/tmp/fg-presuite.verdict`: `PRESUITE EXIT=0 OK` |
| The suite by finger | from `Fizzygum-tests`: `node scripts/run-all-headless.js --clock=virtual --pointer=finger` | exit 0, `failed: 0` |
| The menu sweep alone | `ROOT/fg menusweep` | `MENU CLICK SWEEP OK (…)` |
| The production tree | `ROOT/fg homepage > /tmp/fg-homepage-run.log 2>&1` | `/tmp/fg-homepage.verdict`: `HOMEPAGE EXIT=0 OK` |
| The docs' gate | `ROOT/fg doc-narration` | last line begins `OK — ` |
| The arc's gate | `ROOT/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` | `/tmp/fg-gauntlet.verdict`: `GAUNTLET EXIT=0 OK` |
| A failure's pictures | `ROOT/fg diffpage <test>` | a local page: reference, render, difference |

**Rules of the road.**

- `fg` by its absolute path, never piped into `tail` or `grep` when its exit code decides
  anything: read the verdict file.
- One long operation at a time. Nothing beside a suite whose verdict you quote, and nothing
  at all beside the gauntlet.
- A long operation goes in the background with a log; wait for the harness's notice. No
  `sleep` loop, no `until`.
- Kill the legacy screensaver before each long run (`pkill -f legacyScreenSaver`): while it
  runs, `fg` refuses.
- No GNU `timeout` here: `perl -e 'alarm shift; exec @ARGV' <seconds> <command…>`.
- Never aim a recursive delete at a path under `Fizzygum-builds/latest/js/tests`: it is a
  link to the suite.
- A commit message goes through `git commit -F <file>`.
- `git -C <absolute repository>`, always.

**What the presuite cannot see**, and what sees it here: the real clock's cadence (the axis
matrix's `--speed=normal` plays and its real-clock plays; the gauntlet), dpr 2 past two
tests (the matrix; the gauntlet), WebKit (the matrix; the gauntlet), the finger (step 10's
second run; the gauntlet's `finger` leg), the three audits (U4's step 4; the gauntlet), the
production tree (`fg homepage`; no gauntlet leg builds it), the menu sweep's own proof
(`menu-click-sweep-selftest-headless.js`, the gauntlet's `selftests` leg: U2 adds a root to
that rig).

---

## 9. Risks, and what bounds each

| Risk | What it looks like | What bounds it |
|---|---|---|
| The tree moved since the plan was cut | step 1's `apply --check` fails | §7's rule: the same edit by hand where the method stands (Appendix B), else stop |
| A reader of "the desktop's room" the plan missed | a widget behind a band, or placed by the whole screen, in a new test's picture or by hand | each reader asks by name (§3.2's table); the missed one still reads the whole box and nothing throws. `grep -n 'parent.bounds\|world.bounds\|@parent.width()\|world.width()' src` finds the candidates; report one, do not patch it in the run |
| A picture outside the lists moves | step 5 prints a name not listed, or the presuite fails a test by `no screenshots like this one` | never captured over; a FINDING. Most likely cause: a class list (the code browser, an inspector) reached by a test this plan did not foresee, or an affordance now inside the screen in some held-drag picture |
| The armed picture of `SubMenuDroppedIntoPanelPinsItself` differs by speed or load | a `speed normal` or dpr-2 play of the matrix fails that test | the step pictures the ARMED state, which no longer depends on how far a ring filled (§5.5); a failure there is a finding with its picture (`fg diffpage`) |
| A dock nobody meant, at the top edge | not a test failure: a person parks a window at the screen's top, holds still, and it docks | the dwell (450 ms within 7 px), the wash and the label say so before the release; one drag of the strip undoes it. Told to the owner (review page); §11 notes it |
| The desktop's new arrange changes when the desktop lays out | `fg census` or `fg revisits` (gauntlet) reports a re-visit; a layout loop | `_reLayout` re-lays the desktop only when the room differs from the one laid out; MEASURED green: the presuite's `census` leg on each unit, and the gauntlet's `revisits`, `revisits-script` and `census` legs on the rehearsal's last tree (§5.10) |
| A load moves what the file already placed | `ADesktopWithBandsIsSavedAndLoaded` fails "stands as it was saved" | the load states the room it restored; plant `u2-a-load-forgets-the-room-laid-out` |
| `EdgeDocks` built at each asking costs time | a slower suite | §5.7: no leg slower; not in paint |
| The gauntlet fails a leg the presuite does not hold | `GAUNTLET EXIT=1`, a leg `FAIL` or `FAIL(passed-alone)` | stop and report with the kept log; never re-run for a pass. MEASURED on the rehearsal: green, 34 legs of 34 (§5.10) |
| A band at a screen edge meets a generic dev-menu row nobody tried | a throw from a row clicked on a desktop band by hand | UNVERIFIED beyond the band's own rows, which the sweep's new root fires; §11 |

---

## 10. Rejected alternatives (do not re-attempt without new evidence)

- **A mixin for "dock host".** The project has none and keeps none
  (`docs/archive/mixin-removal-plan.md`); a behaviour two unrelated classes share is a plain
  collaborator class.
- **A common base class.** The two hosts meet at `Widget`. Docking there would put a dock
  host's members on every widget.
- **The desktop borrowing the window's methods** (what the first prototype did:
  `FrameWdgt.prototype.x.call world`). It proved the code host-neutral and is no design.
- **An `EdgeDocks` kept in a field.** A second place the docks live: to save or skip, to
  copy or rebuild, to clear at teardown. The view costs an allocation at an asking and
  nothing else (§4.2).
- **Keeping the list a side, shared.** The desktop would keep one too, and every place the
  list and the children must agree would exist twice. Three plants showed no test could tell
  a derived side from a kept one until U1 added the claims (§5.4): the list was holding
  nothing the children and a rank do not.
- **A band that stands OVER the desktop** (no room made). The owner's ruling 2, from the page
  to try.
- **Toolbars only at a screen edge.** The owner's ruling 3.
- **A band flush against the screen's edge.** The owner's ruling 4.
- **Shrinking the desktop itself to the room.** It would move the canvas's coordinates and
  every screen-point mapping (§4.4).
- **Moving windows over by the band's width** (a translation, as the prototype's picture
  showed). A window's place IS its fractions of the room; translating would need a second
  rule beside the one a browser resize already uses, and the two would disagree the first
  time both happened.
- **Recording the PAYLOAD's extent for the way out.** MEASURED wrong: 201×213 for a window
  that was 114×300 (§5.6).
- **A helper method for U3's one-line rule.** It is `FrameWdgt`'s 179th method against a
  ceiling of 178 that U1 has just lowered to the count; the rule is one expression. (Had the
  right shape needed the method, the ceiling would have been raised with its reason: it did
  not.)
- **A step of undo for a dock at a screen edge.** A dock on a window is none; the prototype's
  step undid nothing (§5.1).
- **Giving the desktop's wash a layer above the windows.** The wash is a record its host
  paints, under the host's children, on a window as on the desktop; a layer of its own for
  one host is a second mechanism.
- **Migrating old world files** (a rank for each saved band). The owner: no support for old
  saved worlds.

---

## 11. Out of scope, filed, and the limits that stay

Filed in `docs/BACKLOG.md` at the close (U4's step 5), under the archived plan's name:

- **A band collapsed in its slot and lifted out stays a bar as long as its edge.** The lift
  reads no extent for a collapsed payload (as before this plan), so the bar that comes out
  is as wide, or as tall, as the edge it stood along, and opens to a window that long.
  Reachable by a person, low: collapse a band, then drag it out.
- **No test resizes the browser with a band at a screen edge.** The reflow is MEASURED by a
  probe (§5.5) and held by no SystemTest: the harness canvas is one size for a whole test. A
  test would need the harness to resize the canvas mid-test. Medium.
- **A taskbar strip.** The backlog's "T5" named one beside desktop-edge docking; this plan
  makes the docking and builds no strip. Filed on its own.

Noted in the plan's ledger at the close, and filed in `docs/BACKLOG.md` the same day, at the
owner's word (2026-12-30):

- **A plain panel as a third dock host.** `EdgeDocks`' defaults are a plain box's; a panel
  that answered `edgeDocks()`, routed an add's `dockSide`, and placed `placements` in its
  arrange would be one. Nothing asks for it.
- **A dock nobody meant, at the top edge** (§9). If it proves a nuisance, the remedies are a
  longer dwell at a screen edge or a narrower offer there: a dial, not a design.
- **The generic dev-menu rows on a band at a screen edge** are UNVERIFIED beyond the band's
  own rows.
- **Whether a copy of a band carries its arrival extent** is UNVERIFIED (§5.6).

The limits that stay as they are: a window in view mode offers no slot and puts its tool
bands away (the desktop has no mode); the dwell, the offer's depth (50) and the band's inset
(8) are the dials they were; a Maker's own bands are built in place and leave wrapped round
their payload.

---

## As built (2026-12-30): what the plan did not foresee

**The code landed as planned.** Every patch applied unedited, with the file counts §7 states, and every figure a unit
asks to compare was the one given: the pictures by their hashes (4 added and 4 replaced, 48 and 8, 28 and 20), the
plants, each failing by its claim (17, 33, 40), the axis matrices (78 plays, 273, 195), the followers (4 runs, 20, 4)
with no `WORLD_INVENTORY_` line, the presuites (687 tests, 692, 693) and the suites by finger (668, 673, 674) with no
failure, the two ceilings of U1 and the one of U2, the commits' file counts, the three audits of U4 across the 122
touched tests, the production tree. No other picture moved. The crops of the replaced pictures were looked at for both
pointers, and each new test's pictures at density 1. Nothing was stopped on. What follows is the rest.

**Two figures of this plan are a line or a few pixels out**, and nothing turned on either. Appendix B.4 counts 143
lines added by `u4-fizzygum.patch`, 90 of them in `toolbars.md`: the patch holds 144, 91 of them there. §7.1 says U1's
crop shows the same rows "a row lower": they stand 16 px lower, less than a row, in the picture whose hash is the one
listed.

**One phrase of the drag-embed spec is behind the code.** The charging ring's row in its table of affordances still
opens "new cursor-anchored type"; the same row, as U4 leaves it, says where the ring stands: by what the hand carries
(`WorldWdgt.dragAffordancePlaceBy`). The phrase is in no patch and was left; it was corrected after the close, the same
day, and the same words in two source comments are filed in `docs/BACKLOG.md`.

**The removed names stand in dated records.** The `provenance` of thirteen older tests and the dated reasons in
`buildSystem/check-complexity-ratchets.js` name methods U1 removed (`dockSideAt`, `dockFrame`, …). They say what was
true on their date. No living document names one.

**The mouse and the finger differ in one replaced picture** (`SystemTest_macroSecondBandJoinsItsSide`, `image_2`):
the lifted window's border is a focused window's under the mouse and not under the finger. It was so before U3 too.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3642 s. Nothing under `src/`, `buildSystem/`, the tests
or the harness changed after it. The presuites closed U1 in 327 s, U2 in 353 and U3 in 374.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] **T5 — desktop-edge docking** — the world's edges as dock slots, a taskbar strip; needs a dock loop in the world's arrange, a fill gesture and a precedence against its `StretchLayoutSpec`s, all unruled.
  CLOSED 2026-12-30: the owner's rulings 1 to 4 (2026-12-30), U2: the desktop is a dock host and makes room (`SystemTest_macroAWindowDocksAtAScreenEdge`, `SystemTest_macroBandsShareTheScreenEdges`); the arrange precedence is the work area, which a kept place is a fraction of; no fill gesture was needed (a band fills its edge); the taskbar strip is filed again, on its own.
- [x] §5's second candidate (unexamined): `FrameWdgt`'s docking family (`dockSideAt` to `floatOutOfDock`) as a seam of its own — assess before assuming it
  CLOSED 2026-12-30: assessed and done, U1: what a host does about its docks is `EdgeDocks`, an object a host answers; the window keeps its answers to it and a band's own half.
- [x] §7 (Medium to Large): docking as a host's ability, and the desktop a dock host; ruled 2026-12-30, planned (section below); joins "T5 — desktop-edge docking" and the docking family line above
  CLOSED 2026-12-30: this run, U1 to U3.
- [x] Execute it, U1 to U4: a host's docks are an object it answers, and a side's bands are its children by rank; the desktop is a dock host, and it makes room for a band at a screen edge; a window docked comes back out as the window it was.
  CLOSED 2026-12-30: this run.

Noted at the close and not queued then; filed in `docs/BACKLOG.md` the same day, at the owner's word (2026-12-30):

- A plain panel as a dock host: any widget that answers `edgeDocks()` and places what `placements()` answers
  in its arrange is one; nobody has asked for a third host (§11).
- The dev menu's generic rows on a band at a screen edge are tried by no test and no rig: the menu sweep
  fires the band's own rows there, with the desktop for host (§11).
- Whether a copy of a band carries its arrival extent is asserted nowhere (§5.6).
- A dock nobody meant, most likely at the top edge where a window is often parked: the half-second hold
  guards it and the band's strip takes it back out; told to the owner with the ruling (§6.1).

---

## 12. References

- The survey: `docs/plans/unification-survey-plan.md` §7. The backlog: `docs/BACKLOG.md`
  ("T5 — desktop-edge docking"; the docking family line of the first cleanup survey).
- Living truth, after U4: `docs/architecture/toolbars.md` §2 and §2.1;
  `docs/specs/drag-embed-interaction-spec.md` §4.1; `docs/architecture/layout.md` (the
  desktop's arrange); `src/EdgeDocks.coffee`'s header.
- The arcs of §0.2: `docs/archive/frame-lifetime-and-docking-plan.md`,
  `several-bands-per-side-plan.md`, `docked-and-floating-toolbars-plan.md`,
  `toolbar-band-depth-plan.md`, `highlights-paint-time-records-plan.md`,
  `desktop-corner-spec-dissolution-plan.md`, `stretch-layout-spec-unification-plan.md`,
  `undo-of-moves-and-resizes/`, `one-order-of-undo/`, `mixin-removal-plan.md`.
- The rules a class and a plan are held to: `docs/architecture/widget-authoring-guidelines.md`
  §16 (where a shared behaviour lives), `docs/architecture/lint-and-static-checks.md`,
  `Fizzygum-tests/DETERMINISM.md`, `src/macros/CLAUDE.md`.
- The skills: `ROOT/.claude/skills/execute-plan-tier/SKILL.md`, `close-arc/SKILL.md`.

---

## Appendix A. What stands beside this plan, how it was proven, the plants

### A.1 What stands beside this plan

```
screen-edge-docks/
  screen-edge-docks-plan.md      this file
  patches/                       seven patches: uN-fizzygum.patch, uN-tests.patch (U4 has no tests patch);
                                 no picture in any (a unit CAPTURES its pictures, step 4)
  messages/                      seven commit messages, one a commit (add your attribution lines)
  review/                        the page the owner ruled from (index.html, twelve pictures)
  prototype/
    capture-both.sh, capture-one.sh        step 4
    check-moved-references.js              step 5 (reads results/moved-references-uN.json)
    crop-replaced-references.js            step 6
    axis-matrix.js                         step 7
    plant-check.js, plant-table.json       step 9
    plants/                                forty plants, uN-<what is taken away>.js
    derive-moved-references.js             how results/moved-references-uN.json were made (not run by the plan)
    apply/file-as-planned.py               the two notes' edits as the plan was authored (already applied)
    apply/close-notes.py                   U4's step 5
    results/
      moved-references-u1.json, -u2, -u3   every picture a unit adds or replaces, with its hash
      uN-pictures.txt                      the tests a unit captures
      uN-axis-tests.txt                    the tests a unit plays on every axis
      uN-follower-tests.txt                the tests a unit proves with a follower
      touched-tests.txt                    every test this plan edits or adds (122), for U4's audits
    first-prototype/                       the prototype the owner tried: a plant over today's build
      screen-dock-plant.js, lib.js, probe-1.js … probe-3.js, results/probe-2.txt, probe-3.txt
      make-try.js, try-scene.js, check-try.js, make-review.py, suite-plant.js, live-control-head.js
      proof/                               the probes §5 cites, run against the proving clones' build
```

`review/index.html` links three pages to try; they stood in the author's scratch folder over
the build of the day, and are not kept (the prototype patched methods U1 removes).

The probes under `first-prototype/` are records, not steps: they read their library by a
relative path and the build from `SCREEN_DOCKS_BUILD`, and need a copy under
`Fizzygum-tests/.scratch/` to run (Node resolves `puppeteer` from the script's folder).

### A.2 How the edits were proven, and every run's line

1. **The first prototype** (today's build, a plant, no source change): §5.1, §5.2.
2. **The proving clones.** Real clones of both repositories under
   `Fizzygum-tests/.scratch/screen-docks/proof/`, with their own build output and their own
   `fg` (`FG_TEST_RAILS=1 FG_TMP=<dir>`), so nothing touched the working trees or `/tmp`.
   Each unit was edited there by scripts (every anchor asserted to occur once), built, its
   pictures captured, its plants run, and committed; the patches are `git diff` between the
   units' tags, pictures left out.
3. **The rehearsal clones.** Fresh clones at the base commits; the plan's folder committed
   first; then §7's steps, by the plan's own programs, patches, lists and messages, one unit
   after another. What follows is its record.

Every file the plan ships was the one its unit rehearsed from: each unit's patches are
byte for byte the ones this folder holds, as are the programs, the lists and the plants. The
exceptions are words: this document's text went on being corrected after each unit ran, and
three commit messages (`u1-fizzygum.txt`, `u1-tests.txt`, `u2-tests.txt`) had a sentence
reworded after their unit's rehearsal. The picture lists
(`prototype/results/moved-references-uN.json`) are the rehearsal's own captures:
`derive-moved-references.js` run on the rehearsal's tests clone between each unit's commits
gives each list again, byte for byte.

U2 was started once before, at 12:13, and stopped at 12:17 during its before-the-unit plays:
the five new tests' `provenance` named the plan by its `docs/plans/` path, which the close
moves. It names the plan by its file now; the tests patches of U2 and U3 were cut again and
U2 begun again from U1's commits. That first start is left out below. The lines `before
the unit:` are the author's check of §5.9, no step of §7.

**U1**

```
[11:57:39] u1 ---- begins
[11:57:39] u1 applied. Fizzygum status:   12  M    1 ??  :: untracked: src/EdgeDocks.coffee
[11:57:40] u1 applied. tests status:  125  M  :: untracked:
[11:58:29] u1 build: BUILD EXIT=0 OK (2026-12-30 11:58:29)
[11:59:52] u1 capture: 1 of 1 tests read 'mouse rc=0 finger rc=0'
[11:59:52] u1 after capture, tests status:    8  D  125  M    8 ??
[11:59:53] u1 check-moved-references rc=0: unit u1, expected: 4 pictures added (0 a new test's), 4 replaced; 0 test(s)
    removed whole (0 pictures gone with them) :: OK — the references that moved are the ones measured, each with its
    hash, and no other
[11:59:53] u1 crops mouse rc=0: 2 lines
[11:59:53] u1 crops finger rc=0: 2 lines
[12:02:08] u1 axis matrix rc=0: AXIS MATRIX OK: 78 plays, 2 test(s) × 13 axes × 3
[12:03:04] u1 followers: every run exit 0; WORLD_INVENTORY_ lines: 0
[12:05:40] u1 plants rc=0: PLANT CHECK OK: 17 plants, each seen failing by its claim
[12:11:18] u1 presuite: PRESUITE EXIT=0 OK — static:PASS(211s) dpr1:PASS(108s) script:PASS(130s) apps:PASS(121s)
    parts:PASS(98s) menusweep:PASS(37s) pinsweep:PASS(13s) graph:PASS(17s) paint:PASS(120s) refs:PASS(0s)
    census:PASS(18s) serialization:PASS(175s) fracplane:PASS(7s) total=338s (2026-12-30 12:11:18)
[12:11:18] u1 presuite dpr1: wall-clock: 1.79 min  |  tests: 687  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 5/5
[12:13:00] u1 finger suite rc=0: wall-clock: 1.70 min  |  tests: 668  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 8/8
[12:13:01] u1 tests to commit:    8 A     8 D   125 M
[12:13:01] u1 Fizzygum to commit:    1 A    12 M
[12:13:01] u1 ---- DONE: tests 348608ba98, Fizzygum 29a77cf7
```

**U2**

```
[12:21:44] u2 ---- begins
[12:21:44] u2 plan folder synced and committed
[12:23:48] u2 before the unit: SystemTest_macroAWindowDocksAtAScreenEdge rc=1 ::   [log] UNCAUGHT ERROR during test:
    SystemTest_macroAWindowDocksAtAScreenEdge -- Uncaught TypeError: world.edgeDocks is not a function
[12:25:51] u2 before the unit: SystemTest_macroBandsShareTheScreenEdges rc=1 ::   [log] UNCAUGHT ERROR during test:
    SystemTest_macroBandsShareTheScreenEdges -- Uncaught TypeError: world.edgeDocks is not a function
[12:27:55] u2 before the unit: SystemTest_macroAWindowsOwnEdgeWinsOverTheScreens rc=1 ::   [log] UNCAUGHT ERROR during
    test: SystemTest_macroAWindowsOwnEdgeWinsOverTheScreens -- Uncaught TypeError: world.edgeDocks is not a function
[12:29:58] u2 before the unit: SystemTest_macroADesktopWithBandsIsSavedAndLoaded rc=1 ::   [log] UNCAUGHT ERROR during
    test: SystemTest_macroADesktopWithBandsIsSavedAndLoaded -- Uncaught TypeError: world.edgeDocks is not a function
[12:32:02] u2 before the unit: SystemTest_macroAToolboxAtAScreenEdgeWorksForThePerson rc=1 ::   [log] UNCAUGHT ERROR
    during test: SystemTest_macroAToolboxAtAScreenEdgeWorksForThePerson -- Uncaught TypeError: world.edgeDocks is not
    a function
[12:32:09] u2 before the unit: SystemTest_macroDockPreviewIsTheBandItMakes rc=0 ::
[12:32:14] u2 before the unit: SystemTest_macroSubMenuDroppedIntoPanelPinsItself rc=0 ::
[12:32:15] u2 applied. Fizzygum status:   15  M  :: untracked:
[12:32:15] u2 applied. tests status:    4  M    5 ??  :: untracked:
    tests/SystemTest_macroADesktopWithBandsIsSavedAndLoaded/
    tests/SystemTest_macroAToolboxAtAScreenEdgeWorksForThePerson/ tests/SystemTest_macroAWindowDocksAtAScreenEdge/
    tests/SystemTest_macroAWindowsOwnEdgeWinsOverTheScreens/ tests/SystemTest_macroBandsShareTheScreenEdges/
[12:33:02] u2 build: BUILD EXIT=0 OK (2026-12-30 12:33:02)
[12:35:36] u2 capture: 7 of 7 tests read 'mouse rc=0 finger rc=0'
[12:35:36] u2 after capture, tests status:   16  D   16  M   21 ??
[12:35:36] u2 check-moved-references rc=0: unit u2, expected: 48 pictures added (40 a new test's), 8 replaced; 0
    test(s) removed whole (0 pictures gone with them) :: OK — the references that moved are the ones measured, each
    with its hash, and no other
[12:35:36] u2 crops mouse rc=0: 13 lines
[12:35:37] u2 crops finger rc=0: 13 lines
[12:40:10] u2 axis matrix rc=0: AXIS MATRIX OK: 273 plays, 7 test(s) × 13 axes × 3
[12:42:48] u2 followers: every run exit 0; WORLD_INVENTORY_ lines: 0
[12:46:40] u2 plants rc=0: PLANT CHECK OK: 33 plants, each seen failing by its claim
[12:52:36] u2 presuite: PRESUITE EXIT=0 OK — static:PASS(200s) dpr1:PASS(150s) script:PASS(124s) apps:PASS(118s)
    parts:PASS(91s) menusweep:PASS(23s) pinsweep:PASS(7s) graph:PASS(14s) paint:PASS(146s) refs:PASS(0s)
    census:PASS(10s) serialization:PASS(170s) fracplane:PASS(9s) total=355s (2026-12-30 12:52:36)
[12:52:36] u2 presuite dpr1: wall-clock: 2.49 min  |  tests: 692  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 5/5
[12:54:18] u2 finger suite rc=0: wall-clock: 1.70 min  |  tests: 673  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 8/8
[12:54:19] u2 tests to commit:   98 A     8 D    16 M     8 R
[12:54:19] u2 Fizzygum to commit:   15 M
[12:54:19] u2 ---- DONE: tests 7f710b03f0, Fizzygum 011297e3
```

**U3**

```
[12:55:14] u3 ---- begins
[12:55:14] u3 plan folder synced and committed
[12:55:27] u3 before the unit: SystemTest_macroADockedWindowLeavesAtTheSizeItCameWith rc=1 ::   [log] FAIL - no
    screenshots like this one: SystemTest_macroADockedWindowLeavesAtTheSizeItCameWith_image_0
[12:55:36] u3 before the unit: SystemTest_macroToolbarDocksAtTheDepthItFloatsAt rc=1 ::   [log] FAIL (assertion)
    SystemTest_macroToolbarDocksAtTheDepthItFloatsAt: ... the window it was: on the desktop, two columns across, its
    payload as wide as it floated — expected: true,true,2,114 found: true,true,2,94
[12:55:48] u3 before the unit: SystemTest_macroSecondBandJoinsItsSide rc=1 ::   [log] FAIL (assertion)
    SystemTest_macroSecondBandJoinsItsSide: ... the window it was, at the extent it floated at — expected: 46@849
    found: 46@429
[12:55:53] u3 before the unit: SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom rc=1 ::   [log] FAIL
    (assertion) SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom: dragged from that dot, the slides band is
    the window it was, at the extent it floated at — expected: 46@849 found: 46@409
[12:55:57] u3 before the unit: SystemTest_macroADesktopWithBandsIsSavedAndLoaded rc=1 ::   [log] FAIL (assertion)
    SystemTest_macroADesktopWithBandsIsSavedAndLoaded: each loaded band floats at the extent its window had before it
    docked [the text bar, the toolbox] — expected: 46@599 | 96@499 found: 1946@46 | 96@852
[12:55:58] u3 applied. Fizzygum status:    3  M  :: untracked:
[12:55:58] u3 applied. tests status:    8  M    1 ??  :: untracked:
    tests/SystemTest_macroADockedWindowLeavesAtTheSizeItCameWith/
[12:56:43] u3 build: BUILD EXIT=0 OK (2026-12-30 12:56:43)
[12:58:55] u3 capture: 3 of 3 tests read 'mouse rc=0 finger rc=0'
[12:58:55] u3 after capture, tests status:   40  D   12  M   41 ??
[12:58:55] u3 check-moved-references rc=0: unit u3, expected: 28 pictures added (8 a new test's), 20 replaced; 0
    test(s) removed whole (0 pictures gone with them) :: OK — the references that moved are the ones measured, each
    with its hash, and no other
[12:58:55] u3 crops mouse rc=0: 8 lines
[12:58:56] u3 crops finger rc=0: 8 lines
[13:03:34] u3 axis matrix rc=0: AXIS MATRIX OK: 195 plays, 5 test(s) × 13 axes × 3
[13:04:33] u3 followers: every run exit 0; WORLD_INVENTORY_ lines: 0
[13:08:26] u3 plants rc=0: PLANT CHECK OK: 40 plants, each seen failing by its claim
[13:14:34] u3 presuite: PRESUITE EXIT=0 OK — static:PASS(241s) dpr1:PASS(114s) script:PASS(123s) apps:PASS(120s)
    parts:PASS(101s) menusweep:PASS(25s) pinsweep:PASS(14s) graph:PASS(22s) paint:PASS(125s) refs:PASS(3s)
    census:PASS(19s) serialization:PASS(178s) fracplane:PASS(15s) total=367s (2026-12-30 13:14:34)
[13:14:34] u3 presuite dpr1: wall-clock: 1.89 min  |  tests: 693  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 5/5
[13:16:16] u3 finger suite rc=0: wall-clock: 1.70 min  |  tests: 674  |  failed: 0  |  gate-violations: 0  |  shards
    complete: 8/8
[13:16:17] u3 tests to commit:   58 A    40 D    12 M
[13:16:17] u3 Fizzygum to commit:    3 M
[13:16:17] u3 ---- DONE: tests 02e6416431, Fizzygum 8eb355e5
```

**U4**

```
[13:16:39] u4 ---- begins
[13:16:39] u4 plan folder synced and committed
[13:16:40] u4 applied. Fizzygum status:    8  M
[13:17:34] u4 build: BUILD EXIT=0 OK (2026-12-30 13:17:34)
[13:19:30] u4 homepage: HOMEPAGE EXIT=0 OK (2026-12-30 13:19:30)
[13:21:06] u4 audit tier-naming-gate rc=0: ✓ TIER-NAMING GATE PASSED — 0 leaf/arrange leaks across 122 tests;
    [K]-positive coverage reported above.
[13:23:46] u4 audit settle-gate rc=0: ✓ NOTIFICATION-SETTLE GATE PASSED — every callback is settle-neutral across 122
    tests.
[13:25:21] u4 audit capstone-gate rc=0: ✓ CAPSTONE GATE PASSED — zero careless end-of-cycle pushes and zero layout
    schedules during paint across 122 tests.
[13:25:22] u4 close-notes rc=0: close-notes: BACKLOG.md (4 items out, 2 lines reworded, 3 filed), the survey (4
    edits), the plan's ledger (4 items)
[13:25:22] u4 after the notes, Fizzygum status:   10  M
[13:25:22] u4 doc-narration rc=0: OK — 27 docs in architecture/tooling; 0 narration line(s), baseline 0; BACKLOG.md
    417 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-tests/CLAUDE.md 69207 of 69207
    bytes.
[14:26:53] u4 gauntlet: GAUNTLET EXIT=0 OK — static:PASS(216s) dpr1:PASS(446s) script:PASS(317s) apihold:PASS(494s)
    dpr2:PASS(485s) webkit:PASS(571s) apps:PASS(123s) parts:PASS(94s) menusweep:PASS(31s) pinsweep:PASS(9s)
    graph:PASS(16s) selftests:PASS(2519s) paint:PASS(473s) tiernaming:PASS(480s) settle:PASS(991s) capstone:PASS(497s)
    refs:PASS(175s) revisits:PASS(501s) census:PASS(11s) serialization:PASS(174s) storage:PASS(477s)
    islandtruth:PASS(489s) vmtruth:PASS(486s) finger:PASS(740s) dpr2-script:PASS(306s) webkit-script:PASS(351s)
    paint-script:PASS(263s) tiernaming-script:PASS(281s) settle-script:PASS(897s) capstone-script:PASS(318s)
    revisits-script:PASS(345s) storage-script:PASS(391s) islandtruth-script:PASS(389s) vmtruth-script:PASS(346s)
    total=3691s (2026-12-30 14:26:53)
[14:26:54] u4 mentions of plans/screen-edge-docks outside the plan's folder: Fizzygum 0, tests 0
[14:26:54] u4 doc-narration after the move rc=0: OK — 27 docs in architecture/tooling; 0 narration line(s), baseline
    0; BACKLOG.md 417 open item(s), 0 closed; Fizzygum/CLAUDE.md 35632 of 35632 bytes, Fizzygum-tests/CLAUDE.md 69207
    of 69207 bytes.
[14:26:54] u4 Fizzygum to commit:   10 M   109 R
[14:26:54] u4 ---- DONE: Fizzygum 9429e5f2
```

### A.3 The plants: one per rule, each with the claim it fails

A plant is a script that rides `--prelude=` into the test's page and takes ONE rule away
(by patching the method that holds it, once its class is in the page). `plant-check.js`
plays each against the test of its row and passes only if the plant said it installed, the
test FAILED, and a fail line holds the row's words. Rows whose words begin `no screenshots
like this one` fail by a picture; the others by the claim quoted.

**U1 (17)**

| plant (`plants/`) | test (`SystemTest_macro…`) | fails by |
|---|---|---|
| `u1-a-band-may-leave-a-viewing-host` | `ViewModeHidesOnlyToolBands` | "viewing: a press on the note band's strip takes hold of the Maker" |
| `u1-a-dock-does-not-reflect-which-bands-count` | `SecondBandJoinsItsSide` | "collapsed, the window counts no band at its top and draws none, all three still docked" |
| `u1-a-host-is-not-told-a-band-docked` | `PaletteDockUndockKeepsTheTool` | "the re-dock: W adopts the hand's toothpaste, the hand keeps it" |
| `u1-a-host-is-not-told-a-band-left` | `PaletteDockUndockKeepsTheTool` | "the undock: the hand takes W's toothpaste and W holds no tool" |
| `u1-a-mode-switch-engages-no-dock` | `ViewModeHidesOnlyToolBands` | "viewing: the text bar and the slides toolbar are disengaged and not drawn, the note band engaged and drawn" |
| `u1-a-newcomer-takes-the-first-rank` | `SecondBandJoinsItsSide` | "B joins the top after the text bar, which stays first and alive" |
| `u1-a-re-side-keeps-the-rank-it-had` | `SecondBandJoinsItsSide` | "B, sent to the left and back, joins the top after C, though it stands before C among the window's children" |
| `u1-a-side-lists-its-bands-as-its-children-stand` | `SecondBandJoinsItsSide` | "B, sent to the left and back, joins the top after C, though it stands before C among the window's children" |
| `u1-a-window-answers-no-content-height-with-edge-slot` | `SecondBandJoinsItsSide` | "LEFT, an empty side: the outline was the band the dock made" |
| `u1-a-window-answers-no-edge-dock-body-box` | `SecondBandJoinsItsSide` | a picture: `SecondBandJoinsItsSide_image_0` |
| `u1-a-window-answers-no-edge-dock-body-margin` | `SecondBandJoinsItsSide` | a picture: `SecondBandJoinsItsSide_image_0` |
| `u1-a-window-answers-no-edge-dock-offer-box` | `SecondBandJoinsItsSide` | a picture: `SecondBandJoinsItsSide_image_0` |
| `u1-a-window-answers-no-holds-edge-bands-now` | `SecondBandJoinsItsSide` | "collapsed, the window counts no band at its top and draws none, all three still docked" |
| `u1-a-window-answers-no-offers-edge-docks-now` | `SecondBandJoinsItsSide` | a picture: `SecondBandJoinsItsSide_image_0` |
| `u1-a-windows-mode-engages-every-dock` | `SecondBandJoinsItsSide` | a picture: `SecondBandJoinsItsSide_image_0` |
| `u1-the-docks-hold-no-band` | `SecondBandJoinsItsSide` | "A docks alone at the left" |
| `u1-the-preview-is-not-the-band-a-dock-makes` | `SecondBandJoinsItsSide` | "LEFT, an empty side: the outline was the band the dock made" |

**U2 (16)**

| plant (`plants/`) | test (`SystemTest_macro…`) | fails by |
|---|---|---|
| `u2-a-band-is-a-top-level-window` | `AWindowDocksAtAScreenEdge` | "it wears a band's look and is no window of the desktop's: no close piece, no resize handle, never the window in front, not among the desktop's windows, working for the person" |
| `u2-a-band-leaving-does-not-lay-the-desktop-out` | `AWindowDocksAtAScreenEdge` | "and the desktop gives the room back: the icons, the Slides window, the flush window, the clock, the bin, the room and the card, each where it stood" |
| `u2-a-desktop-band-wears-a-windows-skin` | `AWindowDocksAtAScreenEdge` | a picture: `AWindowDocksAtAScreenEdge_image_2` |
| `u2-a-dock-is-a-step-of-the-desktops-undo` | `AWindowDocksAtAScreenEdge` | "docking at the desktop's edge is no step to undo" |
| `u2-a-load-forgets-the-room-laid-out` | `ADesktopWithBandsIsSavedAndLoaded` | "the loaded desktop stands as it was saved: the bands at their sides in their boxes, the icons and the windows where they stood, the room the same" |
| `u2-a-toolbox-works-for-the-desktop` | `AWindowDocksAtAScreenEdge` | "it wears a band's look and is no window of the desktop's: no close piece, no resize handle, never the window in front, not among the desktop's windows, working for the person" |
| `u2-affordances-are-not-kept-inside-the-screen` | `AWindowDocksAtAScreenEdge` | "held over the right edge: the dock armed at the desktop's right, the label naming it, whole on the screen and above the toolbox, its right edge the screen's" |
| `u2-affordances-stand-below-only` | `AWindowDocksAtAScreenEdge` | "held over the right edge: the dock armed at the desktop's right, the label naming it, whole on the screen and above the toolbox, its right edge the screen's" |
| `u2-icons-do-not-follow-the-rooms-corner` | `AWindowDocksAtAScreenEdge` | "the icons moved over by the shift of the room's corner" |
| `u2-records-are-fractions-of-the-whole-desktop` | `AWindowDocksAtAScreenEdge` | "the card dragged beside the band moved; the undo keys put it back in its box, the redo keys in the box it was dragged to, the undo keys back again" |
| `u2-the-clamp-reads-the-whole-desktop` | `AWindowDocksAtAScreenEdge` | "a window opened at the screen's edge is kept clear of the band, and an icon added takes the grid's next slot, in the column the others stand in" |
| `u2-the-climb-stops-below-the-desktop` | `AWindowDocksAtAScreenEdge` | "held over the right edge: the dock armed at the desktop's right, the label naming it, whole on the screen and above the toolbox, its right edge the screen's" |
| `u2-the-icon-grid-starts-at-the-screen-corner` | `AWindowDocksAtAScreenEdge` | "a window opened at the screen's edge is kept clear of the band, and an icon added takes the grid's next slot, in the column the others stand in" |
| `u2-the-room-is-the-whole-desktop` | `AWindowDocksAtAScreenEdge` | "the room left starts at the band's right edge and keeps the desktop's other three" |
| `u2-the-toolkit-moves-a-desktop-band-by-script` | `AWindowDocksAtAScreenEdge` | "lifted out by its strip, the toolbox is a window on the desktop again, in no slot" |
| `u2-windows-reflow-in-the-whole-desktop` | `AWindowDocksAtAScreenEdge` | "the card dragged beside the band moved; the undo keys put it back in its box, the redo keys in the box it was dragged to, the undo keys back again" |

**U3 (7)**

| plant (`plants/`) | test (`SystemTest_macro…`) | fails by |
|---|---|---|
| `u3-a-band-built-in-place-records-an-arrival` | `ADockedWindowLeavesAtTheSizeItCameWith` | "the premise: the Slides Maker wears its own toolbar band, which records no arrival" |
| `u3-a-collapsed-arrival-records-its-bar` | `ADockedWindowLeavesAtTheSizeItCameWith` | "lifted out, the document that arrived collapsed is the window it was before it collapsed" |
| `u3-a-dock-records-no-arrival` | `ADockedWindowLeavesAtTheSizeItCameWith` | "lifted out by its strip and put down where it stood, the toolbox is the window it was" |
| `u3-a-lift-leaves-at-the-bands-shape` | `ADockedWindowLeavesAtTheSizeItCameWith` | "lifted out by its strip and put down where it stood, the toolbox is the window it was" |
| `u3-a-load-forgets-the-arrival` | `ADesktopWithBandsIsSavedAndLoaded` | "each loaded band floats at the extent its window had before it docked" |
| `u3-a-re-side-forgets-the-arrival` | `ADockedWindowLeavesAtTheSizeItCameWith` | "lifted out after the change of side, the toolbox is the window it was" |
| `u3-the-float-row-leaves-at-the-bands-shape` | `ADockedWindowLeavesAtTheSizeItCameWith` | "floated by its row, the document is a window of the extent it had, its payload of the extent it had, the payload's top-left where it stood in the band" |

---

## Appendix B. What each patch changes, file by file

Counts are `git apply --numstat`'s (lines added, removed).

### B.1 `u1-fizzygum.patch` (13 files, 582 lines added, 476 removed) and `u1-tests.patch` (125 files, 352 added, 313 removed)

| file | +/− | what |
|---|---|---|
| `src/EdgeDocks.coffee` | new, 367 | the class of §3.1, whole |
| `src/FrameWdgt.coffee` | 165/440 | the `dockedFrames` field and its constructor lines go; twenty-eight methods go (§1.1's list); twelve arrive: `edgeDocks`, the seven answers (`edgeDockBodyBox`, `edgeDockBodyMargin`, `edgeDockOfferBox`, `offersEdgeDocksNow`, `holdsEdgeBandsNow`, `engagesEveryEdgeDock`, `contentHeightWithEdgeSlot`), the two notes (`noteBandDocked`, `noteBandLeft`), and a band's two measures made public (`bandThicknessUnder`, `bandBoxTakenOf`). `_addNoSettle` routes `dockSide` to `@edgeDocks().dockNoSettle`; `_setLayoutSpec` tells the host a band left; `_positionAndResizeChildren` applies `@edgeDocks().placements`; `_buildDockedToolbarsNoSettle`, `_reSideMyDockNoSettle`, `wantsDetachOfChild`, the mode flip and every reader of a side ask the docks |
| `src/EdgeDockLayoutSpec.coffee` | 13/5 | the field `rank`; the header names a host by its docks |
| `src/ActivePointerWdgt.coffee` | 4/4 | the climb asks `wdgt.edgeDocks?` and `edgeDocks().sideOfferedAt`; the wash's box is `edgeDocks().boxIfDocked` |
| `src/app-kit/ToolbarWdgt.coffee` | 4/4 | `host.edgeDocks().payloads()`; three comments name the new homes |
| `src/GlassBoxBottomWdgt.coffee`, `src/Highlight.coffee`, `src/Theme.coffee`, `src/basic-widgets/Widget.coffee` | 2/3, 1/1, 1/1, 1/1 | comments that named a moved method |
| `src/macros/MACRO-PATTERNS.md` | 12/12 | the docking patterns ask `edgeDocks()` |
| `buildSystem/check-complexity-ratchets.js` | 9/2 | the two ceilings down, each with its reason |
| `buildSystem/lib/pointer-handlers.js` | 1/1 | `POSITION_QUERIES`: `sideOfferedAt` for `dockSideAt` |
| `buildSystem/check-raw-pointer-reads-selftest.js` | 2/2 | its two plants follow the new call |

`u1-tests.patch`: 123 files of 114 tests, and two rigs. In 113 of the tests the edit is a
rename of what is asked, no claim changed:

| before | after |
|---|---|
| `host.dockedFrames.left` (`.top`, `.bottom`, `.right`, `[side]`) | `host.edgeDocks().framesAt("left")` (…) |
| `host.dockedPayloads()` | `host.edgeDocks().payloads()` |
| `host.dockSideAt(point)` | `host.edgeDocks().sideOfferedAt(point)` |
| `host.dockBandBoxAt(side)` | `host.edgeDocks().offerBoxAt(side)` |
| `host.dockFrame frame, side` | `host.add frame, dockSide: side` |
| `host.bandBoxIfDocked`, `_bandBoxesAt`, `_bandBoxTakenOf`, `_bandThicknessUnder`, `_myModeEngagesMyDocks`, `_engageDocksNoSettle` (in words and in a few reads) | `EdgeDocks.boxIfDocked`, `placements`, `bandBoxTakenOf`, `bandThicknessUnder`, `engagesEveryEdgeDock`, `EdgeDocks.engageNoSettle` |

`SystemTest_macroSecondBandJoinsItsSide` (53/14 in its source) gains its steps 5b (two
bands sent to the left and back: B joins the top after C though it stands before C among
the children) and 5c (the window collapsed: no band counted or drawn at its top, all three
still docked; opened: as before). `scripts/menu-click-sweep-headless.js` (3/3) and
`scripts/serialization-roundtrip-headless.js` (1/1) dock their fixtures by the add and read
`edgeDocks()`.

### B.2 `u2-fizzygum.patch` (15 files, 233 added, 78 removed) and `u2-tests.patch` (14 files, 705 added, 13 removed)

| file | +/− | what |
|---|---|---|
| `src/WorldWdgt.coffee` | 95/4 | `edgeDocks`; `workArea`; the field `_workAreaLaidOut`; `_reLayout`, `_reLayoutEdgeBands`; `_reLayoutDesktop` places the bands, lays windows and corner pieces out in the room, moves the icons by the corner's shift; `_addNoSettle` routes `dockSide`; `_reactToChildRemoved`; `_attachSnapshotChildrenNoSettle` states the room; `dragAffordancePlaceBy`; the label's reconciler places by it |
| `src/basic-widgets/Widget.coffee` | 31/21 | `_clampedPositionWithin` reads the holder's `workArea`; the corner branch of `_reLayout` too; `_moveInDesktopToFractionalPosition(holderBox)` takes the box and follows an edge at fraction 0 |
| `src/basic-widgets/PanelWdgt.coffee` | 28/11 | `workArea` (a surface's box); `_edgesIKeepOf` and `_boxMyRecordGrants` read it; `standingOf` and `noteGestureEnded` pass a band over |
| `src/FrameWdgt.coffee` | 16/11 | `isInternal` true for any band; `isTopLevelWindow` excludes a band; the band's rows and `floatOutOfDock` ask `dockHost().edgeDocks().letsLeave` |
| `src/ActivePointerWdgt.coffee` | 11/8 | the climb's bound is `while wdgt?`; the ring and the label are declared with `carriedBox` |
| `src/app-kit/ToolbarWdgt.coffee` | 11/6 | `hostWindow` answers a frame host only; the re-hug asks `dockHost` |
| `src/StretchLayoutSpec.coffee` | 10/3 | `_holderBoxOf`; its three reads go through it |
| `src/DragChargingRingWdgt.coffee` | 6/4 | the ring's centre from `world.dragAffordancePlaceBy` |
| `src/IconGridPanelWdgt.coffee` | 4/2 | the grid's origin is the work area's |
| `src/EdgeDocks.coffee` | 3/1 | the header names the desktop as the second host |
| `src/authoring/PaintToolbarWdgt.coffee`, `PaintColorsToolbarWdgt.coffee`, `TextToolbarWdgt.coffee` | 3/2, 2/1, 2/2 | comments: a toolbar at the desktop's edge works for the person |
| `src/macros/MacroToolkit.coffee` | 3/1 | the script path of `dragWindowByTitleBy_InputEvents` keeps the gesture for a band |
| `buildSystem/check-complexity-ratchets.js` | 8/1 | `WorldWdgt`'s ceiling 168 to 175, with its reason |

`u2-tests.patch`: ten new files (five tests, Appendix C.1 to C.5);
`SystemTest_macroSubMenuDroppedIntoPanelPinsItself` (13/9 in its source, 1/1 in its
metadata: its third picture is taken of the menu armed, after a hold past the dwell);
`scripts/menu-click-sweep-headless.js` (9/0: the root `FrameWdgt[band at a screen edge]`);
`scripts/serialization-roundtrip-headless.js` (5/3: the teardown fixture declares the ring
and the label with `carriedBox`).

### B.3 `u3-fizzygum.patch` (3 files, 48 added, 17 removed) and `u3-tests.patch` (10 files, 211 added, 26 removed)

| file | +/− | what |
|---|---|---|
| `src/EdgeDockLayoutSpec.coffee` | 14/0 | the field `extentAtArrival` and what it records |
| `src/EdgeDocks.coffee` | 6/1 | `_specFor` records it for a frame that has a parent (collapsed: `extentWhenCollapsed`) |
| `src/FrameWdgt.coffee` | 28/16 | the field `_extentBeforeTheBand`; `_beforeBeingGrabbed` reads the record; `_reactToBeingGrabbed` and `floatOutOfDock` set the extent to the record, else to the payload wrapped |

`u3-tests.patch`: two new files (Appendix C.6);
`SystemTest_macroToolbarDocksAtTheDepthItFloatsAt` (15/9, 4/4: steps 4 and 7);
`SystemTest_macroSecondBandJoinsItsSide` (5/2, 1/1) and
`SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom` (4/2, 1/1): each claims the
lifted toolbar's extent; `SystemTest_macroADesktopWithBandsIsSavedAndLoaded` (8/2, 5/5: the
premise that a loaded band stands longer than its window floated, and the claim that it
floats at its window's extent).

### B.4 `u4-fizzygum.patch` (8 files, 143 added, 50 removed)

| file | +/− | what |
|---|---|---|
| `docs/architecture/toolbars.md` | 90/25 | §2 around `EdgeDocks` (what a host answers, the one dock, a side by rank, "A band leaves as the window it was"); a new §2.1, "The desktop is a dock host" |
| `docs/specs/drag-embed-interaction-spec.md` | 22/15 | §4.1: the desktop asked last; the homes of the offer and the preview; where the ring and the label stand |
| `src/macros/MACRO-PATTERNS.md` | 15/0 | two patterns: "Dock at a SCREEN edge", "A band leaves as the window it was" |
| `docs/architecture/layout.md` | 5/2 | the desktop's work area and its arrange |
| `docs/architecture/regularity-principles.md` | 5/2 | the docking entry names the host by its docks |
| `docs/architecture/visual-design-system.md` | 3/3 | the band inset's reader; the affordances' place |
| `docs/plans/unification-survey-plan.md` | 2/2 | §8's record names the product's dock without a removed method |
| `docs/architecture/method-categories.md` | 1/1 | `FrameWdgt`'s docking category as it stands |

---

## Appendix C. The tests

Each new test is a macro: it builds its scene as a program does, plays the gesture with real
input on both pointers, states its claims by value, and pictures what a person sees. Its
`intent`, `scenario` and `assertions` fields say the rest. The claims below are each test's
own words, in order; `[image_n]` marks a picture.

### C.1 `SystemTest_macroAWindowDocksAtAScreenEdge` (U2; 21 claims, 3 pictures)

What it holds: the desktop as a dock host: the offer and its words at two edges, the band, the room made and given back, a move beside a band undone.

1. the fixture: no band stands, so the room is the whole desktop; the flush window stands at the screen's left edge; nothing to undo
   - `[image_0]`
2. the desktop offers its left and its right edge at the two hold points, and no edge at its middle
3. held over the right edge: the dock armed at the desktop's right, the label naming it, whole on the screen and above the toolbox, its right edge the screen's
4. held over the left edge: the dock armed at the desktop's left, the label naming it, whole on the screen and above the toolbox, its left edge the screen's
5. held over the left edge: the hand carries the toolbox, the dock is armed and the desktop washes a band
   - `[image_1]`
6. released there, the toolbox is a band of the desktop's left edge: the desktop's child, carrying that side, the first of its bands
7. the wash was the band the release made
8. the band stands the band inset in from the screen's edges, down the whole edge
9. it wears a band's look and is no window of the desktop's: no close piece, no resize handle, never the window in front, not among the desktop's windows, working for the person
10. the room left starts at the band's right edge and keeps the desktop's other three
11. the icons moved over by the shift of the room's corner
12. the Slides window keeps its place in proportion: it moved over, by less than the room's corner did, at its height on the desktop
13. the window flush against the screen's edge follows the room's edge
14. the clock and the bin stand in the corners no band took, where they stood
15. docking at the desktop's edge is no step to undo
16. a window opened at the screen's edge is kept clear of the band, and an icon added takes the grid's next slot, in the column the others stand in
   - `[image_2]`
17. the card dragged beside the band moved; the undo keys put it back in its box, the redo keys in the box it was dragged to, the undo keys back again
18. lifted out by its strip, the toolbox is a window on the desktop again, in no slot
19. and the desktop gives the room back: the icons, the Slides window, the flush window, the clock, the bin, the room and the card, each where it stood
20. the window opened beside the band follows the room's edge back, and the icon added stands in its column still
21. neither the dock nor the lift left a step to undo: the one step, the card's move, stands undone

### C.2 `SystemTest_macroBandsShareTheScreenEdges` (U2; 19 claims, 3 pictures)

What it holds: the desktop's docks are the one docks mechanism: corners, a change of side, a second band by rank, any window, a collapsed band.

1. the desktop offers its top and its left edge at the two hold points
2. each is a band of the side its release named
3. the top band runs across the whole screen, the band inset in from its edges
4. the left band stands below it, a band inset apart, down to the screen's bottom edge
5. the room left starts at the left band's right edge and the top band's bottom edge
6. the icons moved over and down with the room's top-left corner; the clock moved down with its top-right one; the bin stands where it stood
   - `[image_0]`
7. the same frames stand at the other sides, and the first two sides hold none
8. the bottom band runs across the whole screen; the right band stands above it, from the screen's top edge
9. the room left ends at the right band's left edge and the bottom band's top edge
10. the icons are back where they stood; the clock moved in from the right band; the bin moved in from both
   - `[image_1]`
11. the desktop offers its right edge at the hold point, over the band that side holds
12. the document is the right side's second band, after the toolbox, which stands where it stood
13. it stands beside the toolbox, a band inset nearer the middle, between the same two edges, a band as any: no close piece, no resize handle
14. the room left ends at the document's left edge now
   - `[image_2]`
15. collapsed, the document band is narrower and stands beside the toolbox still; the room's right edge, the clock and the bin each moved out by what the band gave up
16. pressed again, the band, the room, the clock and the bin are as they were, and the toolbox never moved
17. floated, the document is a window on the desktop again and the room ends at the toolbox
18. all three floated, no band stands, and the icons, the Slides window, the clock, the bin and the room are as found
19. none of it left a step to undo

### C.3 `SystemTest_macroAWindowsOwnEdgeWinsOverTheScreens` (U2; 5 claims, 2 pictures)

What it holds: the order of the hand's climb: a window's own edge first, the desktop last.

1. the fixture: the window stands flush against the screen's left edge; over its own left edge both the window and the desktop offer their left; over its title strip only the desktop does
2. the toolbox is the window's band, at its left; the desktop holds none and the room is the whole desktop; the window stands where it stood
   - `[image_0]`
3. lifted out, the toolbox floats and the window wears no band
4. the toolbox is the desktop's band, at its left; the window wears none
5. and the window made room: it stands at the room's left edge, the band's right one
   - `[image_1]`

### C.4 `SystemTest_macroADesktopWithBandsIsSavedAndLoaded` (U2, two claims more in U3; 8 claims, 1 picture)

What it holds: a saved desktop keeps its bands and its room, and nothing is moved over twice.

1. the fixture: the text bar is the top band and the toolbox the left one; two icons and two windows stand in the room they leave, which starts at the toolbox's right edge and the text bar's bottom edge
2. the toolbox floated, the desktop stands otherwise than it was saved: no left band, the room back at the screen's left edge
3. the loaded desktop stands as it was saved: the bands at their sides in their boxes, the icons and the windows where they stood, the room the same
4. its bands are new frames, bands as any: the desktop's children, no close piece, no resize handle, not among its windows; the frames the test made are destroyed
   - `[image_0]`
5. in their slots the loaded bands stand longer than their windows floated: the text bar wider, the toolbox taller
6. both floated, no band stands, the room is the whole desktop, and the icons and the two plain windows stand where they stood before any band came
7. each loaded band floats at the extent its window had before it docked
8. the world holds no window, no icon and no band again

### C.5 `SystemTest_macroAToolboxAtAScreenEdgeWorksForThePerson` (U2; 6 claims, 1 picture)

What it holds: who a toolbox at the desktop's edge works for.

1. the fixture: the toolbox floats, working for the person, and shows the pencil the person holds; no mark stands on the page or on the desktop
2. docked at the screen's left edge, the toolbox is the desktop's band and works for no window; it shows the pencil, the person's tool still
3. a tap on the toothpaste sets the person's tool, and the toolbox shows it
4. the page keeps a toothpaste mark and so does the desktop
   - `[image_0]`
5. lifted out, the toolbox floats and shows the toothpaste, the person's tool still
6. the world holds no window and no mark again

### C.6 `SystemTest_macroADockedWindowLeavesAtTheSizeItCameWith` (U3; 17 claims, 2 pictures)

What it holds: the record of the arriving frame's extent, and both ways out.

1. the premise: the toolbox is the short window's band at its left, shorter than it floated; the document is the wide window's band at its top, wider than it floated
   - `[image_0]`
2. lifted out by its strip and put down where it stood, the toolbox is the window it was
3. ... and so is the document
4. both float in no slot, and the windows they left stand as found
   - `[image_1]`
5. the premise: the document is the wide window's band again, wider than it floated
6. floated by its row, the document is a window of the extent it had, its payload of the extent it had, the payload's top-left where it stood in the band
7. put back where it stood, the document's box reads as found
8. the premise: the toolbox is the wide window's band at its right, shorter than it floated
9. lifted out after the change of side, the toolbox is the window it was
10. the premise: the toolbox is the desktop's band at its left, taller than it floated
11. lifted off the screen's edge, the toolbox is the window it was
12. the premise: the document is collapsed to its bar on the desktop
13. the premise: collapsed, it is the wide window's band at its top
14. the premise: opened in the band, it is wider than it floated
15. lifted out, the document that arrived collapsed is the window it was before it collapsed
16. the premise: the Slides Maker wears its own toolbar band, which records no arrival
17. lifted out, the Maker's own toolbar floats with its payload at the extent it had in the band

### C.7 Tests restated

- `SystemTest_macroSecondBandJoinsItsSide` (U1: steps 5b and 5c, §B.1; U3: "lifted out, the
  toolbar is as tall as it floated", two pictures).
- `SystemTest_macroSubMenuDroppedIntoPanelPinsItself` (U2: its third picture is the menu
  armed).
- `SystemTest_macroDockPreviewIsTheBandItMakes` (U2: no word changed; its first picture is
  captured again).
- `SystemTest_macroToolbarDocksAtTheDepthItFloatsAt` (U3: steps 4 and 7; no picture moves).
- `SystemTest_macroBandStripOffersCollapseOnlyWhereItGivesRoom` (U3: the lifted toolbar's
  extent claimed; three pictures).
- 113 tests whose reads of a window's bands are renamed (U1), no claim changed.

---

## Appendix D. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`.

```
Execute, cold, the plan at
Fizzygum/docs/plans/screen-edge-docks/screen-edge-docks-plan.md
("Docks at the screen's edge"). Use the execute-plan-tier skill.

Every decision in it I ruled before it was written (its §6.1), and I accept
what its author settled inside those rulings (its §6.3). Nothing is left to
ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md,
Fizzygum-tests/CLAUDE.md, then the plan from its head to the end of its §9.
Read an appendix when a step names it. Then run
/Users/davidedellacasa/code/Fizzygum-all/fg status and check it against the
plan's §0.5 step 2: Fizzygum at 2e13d633, Fizzygum-tests at 200597ec65, both
level with origin and clean but for the plan's own files (the plan's folder,
and two notes under Fizzygum/docs that its authoring edited: BACKLOG.md and
plans/unification-survey-plan.md). If either repository has moved, or
anything else is uncommitted, stop and tell me.

What the plan is: docking moves out of the window class into an object any
host answers (EdgeDocks), a side's bands become the host's children by a rank
(U1, nothing a person can meet changes); the desktop becomes a dock host and
makes room for a band at a screen edge (U2); a window docked comes back out
as the window it was, at a window's edge too (U3); the docs and the closing
checks (U4). Every edit is a patch in the plan's folder, proven on a scratch
copy and rehearsed from the patches on a second one; each unit captures its
own pictures and checks them hash by hash against the plan's lists.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, the tests repository first,
  when its gate is green: U1 to U3 on fg presuite and the suite by finger,
  U4 on fg gauntlet and fg doc-narration. Use the plan's message files
  (git commit -F <file>, never a message with backticks on the command
  line), each ending with your attribution lines.
- Capture the reference pictures the plan lists for a unit, and no other.
- Archive the plan and update the notes as U4 says, and update the memory
  note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate beyond what a
  patch holds, or capture a picture the plan does not list: each of those is
  a finding. Stop and tell me.

How to work: run straight through the four units without asking. Tell me the
expected time at the start (the plan's §0.5 has it). Every long operation
goes in the background with its output in a log; wait for its completion
notice; tell me in a line every five minutes or so where you are. Invoke fg
by its absolute path, never piped. Before each long run, kill the legacy
screensaver if it runs. Run nothing beside the gauntlet.

Stop and report, without working around it, if: a patch does not apply and
Appendix B does not settle it; a picture moves that the plan does not list,
or a listed hash differs; a plant leaves its test passing; a gate prints a
number the plan does not state; the gauntlet is not green (name the leg and
its kept log; do not run it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line,
everything that differed from the plan, and what the plan files for later.
Do not push.
```
