# Open items whose arc has no plan file — their detail, moved from docs/BACKLOG.md

> The twin of `archive/backlog-closed-items-ledger.md`: when an arc that left open items behind never had a plan
> file, its items' full text lives here (docs/README.md filing rule 5) and `docs/BACKLOG.md` keeps a one-line
> entry pointing at its heading. An item that closes moves to the closed-items ledger.

## BACKLOG detail (open items, moved from docs/BACKLOG.md)

### Pointer hit-test rework 2026-08-21 — the backlog's note

`isTransparentAt` + the `noticesTransparentClick` flag retired for three single-meaning members —
`Appearance.shapeContainsPoint` (outline) / `Widget.catchesPointerAt` (does my surface stop the
pointer) / `Widget.isPointerTargetAt` (the whole question) — and `opaqueCoveredRect`'s exact-class
switch dissolved onto the appearances. Living truth: `architecture/widget-authoring-guidelines.md` §5
and `architecture/occlusion-culling.md` §2a. What it deliberately did not take on:

### `BubblyAppearance.shapeContainsPoint` OVER-CLAIMS its tail strip

- [ ] **`BubblyAppearance.shapeContainsPoint` OVER-CLAIMS its tail strip** (named in the class, not
      silent). A bubble's rounded body occupies only the top `h - h/5`; the bottom fifth is empty
      except for the spike. It inherits `BoxyAppearance`'s rounded-box test, so a click in the empty
      corner beside the spike stops on the bubble instead of falling through. Harmless today (a speech
      bubble is not a thing you click past; the tooltip is a plain rounded plate since W2), and correcting it needs an analytic body+spike
      point test — a BEHAVIOUR change with hover-pixel churn, not a rename. ⭐ Its `opaqueCoveredRect`
      twin was NOT harmless and is already refused: `BoxyAppearance`'s `insetBy cornerRadius + 1`
      reaches BELOW the fill for any bubble taller than ~5×(cornerRadius+1), and a `ToolTipWdgt` is a
      direct child of the world, so the culler asks it and would have dropped real pixels.

### Residue arc 2026-10-16 — the backlog's note

- Six of its follow-ups are CLOSED: `archive/backlog-closed-items-ledger.md` § "Residue arc 2026-10-16 — its six
  follow-ups".

### The corner-occupancy protocol does not see the temporary resize/move halo

- [ ] **The corner-occupancy protocol does not see the temporary resize/move halo** (2026-10-16). A halo's
      bottom-right handle is not a declared occupant, so a bar runs under it while the halo is up (its side
      handles already sat on the bars). Related, pre-existing: `Widget._setLayoutSpec` updates the
      visibility of only its FIRST handle child, so a halo handle that precedes a frame's resizer would
      keep the resizer's visibility, and its corner reserve, stale.

### The sw3d work is not vendored

- [ ] **The sw3d work is not vendored**: SWCanvas branch `sw3d-game` (6 commits, `examples/` only) forked from `main` before the pinned font-symbols commit and its `dist/sw3d.min.js` was never rebuilt; bring it in as its own pin bump, from a branch rebased onto `main` with a rebuilt dist, with its own whole-suite check (it reaches Fizzytiles).

### census-widget-conformance.js facet 1: lookahead defeated

- [ ] `census-widget-conformance.js` facet 1 (`declarationsOf`): its `(?!\(|->|=>)` lookahead is defeated by backtracking, so every class-level key counts as a declaration — and that is LOAD-BEARING (a naive fix makes the ratcheted gate report `FridgeMagnets3DCanvasWdgt`'s function-valued fields).

### A demo `PointerWdgt` holds its `target` only through a field

- [ ] **A demo `PointerWdgt` holds its `target` only through a field** (demos part): the world inventory reads the target as ESCAPED the moment a pointer is made (`RectangleWdgt#1@world.children.[0].target`) and after the pointers die; a single-widget save of a pointer is refused (`→ .target`) and a world snapshot CAPTURES the target as an off-tree record (`Fizzygum-tests/.scratch/arc-r3/R12/q2-pointer.js`). Same shape as the placeholder this arc dissolved: an owned widget kept off the tree.

### The overflow menu's miniature of a text tool races the glyph atlas

- [ ] **The overflow (») menu's miniature of a text-bearing tool races the glyph atlas on SWCanvas pages**: `OverflowChevronButtonWdgt._miniatureOf` pictures each hidden tool ONCE, from a throwaway copy, so a glyph typed cold into that picture is never repainted. The shipped toolbars' text-bearing tools no longer reach it: the logo with its word is worn live (`IconAppearance.typesGlyphs`, `archive/editing-residue-plan.md` §U10), and the speech bubble's words are left out of its picture (`SpeechBubbleWdgt.prepareForMenuRowPicture`, the same plan's ledger). What remains: a plain `StringWdgt`, or a later tool with a text child, pictured on a fresh SWCanvas page keeps its boxes for good. Reach (plausible, unverified): dev mode's demo Tools panel (`DemoMenus`, a `ToolPanelWdgt`) takes drops, so a text dropped into it and the panel narrowed until it overflows. Native pages are unaffected; `macroOverflowRowOfATypedLogoStaysLive` and `macroOverflowRowPicturesTheBubbleWithoutItsWords` open an overflow holding a text tool, warm.

### SWCanvas drawImage of a file:// image throws SecurityError

- [ ] **On `index-sw.html` in an ordinary browser, SWCanvas's `drawImage` of an image loaded over `file://` throws `SecurityError`** (it reads the image's pixels; the harness runs with `--allow-file-access-from-files`), so an image widget cannot paint on the SW page outside the harness. Nothing shipped draws an `HTMLImageElement` today (`.scratch/arc-r3/R34/logs/i4-noflag-sw.log`).

### Ellipses are flattened by their MINOR radius

- [ ] **Ellipses are flattened by their MINOR radius** (`Context2D._bakeEllipse`, `PathFlattener._flattenEllipse`): uniform-angle chords miss the major-axis ends by up to (a/b)×0.25 px — worst 0.52 px filled and 0.50 px stroked, against the 0.25 px tolerance. Fix, prototyped in `R-B2/v-chords`: size the count by the device semi-major radius (0.21 / 0.18 px). Fizzygum draws no ellipse.

### Path2D curves are flattened with a USER-space tolerance

- [ ] **Path2D curves are flattened with a USER-space tolerance** (`PathFlattener.flattenPath` takes no transform), so the device error grows with the scale: at scale 4 a Path2D arc misses by 0.92 px and an ellipse by 1.53 px (a device tolerance through the CTM's largest singular value gives 0.25 / 0.22). Béziers too (`R-A2/logs/bezier-scale-tolerance.log`). Fizzygum uses no Path2D.

### Arc segment counts read the CTM's largest column length

- [ ] **Arc segment counts read the CTM's largest COLUMN length, not its largest singular value** (`Context2D`'s `max(scaleX, scaleY)`): under scale-then-rotate they under-count. It moves 2 SWCanvas PNGs (51 px); no assertion catches it at test sizes (worst 0.125 px).

### Two `arcTo` flatteners disagree

- [ ] **Two `arcTo` flatteners disagree**: `Context2D._bakeArcTo` (a device-space count) and `PathFlattener._handleArcTo` (a user-space count, which also skips t1 within 0.01 and ends at cos/sin(end) rather than exactly at t2). `fillStadium` (a Path2D) differs from the path `roundRect` in 84 of 5376 cases, and from a `roundRect` clip in 42 (ties, scales 1 and 2). Fix: one sampler and one count (then 0 and 0). An in-page Fizzygum sample did not change.

### Open thick strokes end square to the last CHORD, not to the curve

- [ ] **Open thick strokes end square to the last CHORD, not to the curve** (`StrokeGenerator._generateCaps` takes the first and last segments' tangents): the error is ≈ halfWidth·sin(chord angle / 2), 0.76 / 1.51 / 2.31 px at lw 20 / 40 / 60 on r 60 open arcs (0.25 with the curve's own tangents). Closed rings are fine.

### fillArc and friends drop sub-0.5 px segments near the apex

- [ ] **`fillArc` / `outerStrokeArc` / `fillStrokeOuter` drop sub-0.5 px segments near the apex** (`ArcOps`'s `segRight - segLeft < MIN_EDGE_LENGTH`, six sites): `fillArc` misses 24 pixel centres (worst 0.39 px) and `outerStrokeArc` 23 (worst 0.31); and the pie keeps the half-open rule on the circle where `fillCircle` contracts by `FILL_EPSILON`. Fizzygum calls none of them.

### Path curves are inscribed chords

- [ ] **Path curves are inscribed chords**: a filled curve misses pixel centres up to 0.25 px inside the true curve (arc fills: 1075 px; `fillStadium` ≤ 0.023 px). Exact crossings are prototyped (`R-B/swc`, "EC9"; a start on the active-edge filler in `R-B2/v-exact/swc`, its curve layer not begun); they want the curve-tag layer two items down.

### Stroke flattening ignores the line width

- [ ] **Stroke flattening ignores the line width, and a curve's vertices are stroked as user joins**: arcs flatten for their radius alone, Béziers at 0.25 USER units, and every flattened vertex takes the stroke's `lineJoin` (miter spikes, bevel facets). Design in `R-A2/NOTES.md`: ONE curve-tag layer feeding the exact fills above, a sweep join at a vertex inside one curve, and flattening for max(r, halfWidth) device px. On 54 arc cases the stroke misses 5169–9544 px today and 1244 with all three. Test draft `R-A2/tests-draft/0NN-thick-curve-stroke-is-its-sweep.js`.

### A FILL's pixel at an exact tie can depend on where the fill is drawn

- [ ] **A FILL's pixel at an exact tie can depend on where the fill is drawn** (strokes are anchored since the follow-ons: SWCanvas §9 entry 32). Fills, clips and `isPointInPath` keep absolute device arithmetic, so an integer-vertex fill decides a pixel centre exactly on its edge by rounding at its own magnitude (10 of 836 renders differ between positions, 1 px each; 34 of 3576 integer-edge tie crossings). A device frame for fills was built and REFUSED (`Fizzygum-tests/.scratch/arc-sw/U17/NOTES.md`): a caller that computes its vertices at the device position (`FolderIconAppearance`'s slant, before it drew from its own box) is re-rounded consistently by absolute arithmetic, and the frame made such fills depend on position. It wants the path stored translation-free first: the default path is kept in DEVICE space and mapped back through the inverse, which is inexact at non-dyadic scales (0.75, 1.5, 3), so two spellings of one shape disagree on ties there (fill 232 / clip 116 of 5376 cases at scale 3). The rotated `strokeRect` (`RectOpsRot`) is not framed either. Fizzygum runs at dpr 1 and 2 only.

### A semi-transparent rotated `strokeRect` blends some pixels twice

- [ ] **A semi-transparent rotated `strokeRect` blends some pixels twice** (`RectOpsRot._stroke_Rot_Alpha`: the two opposite edges of a pair share a role, so where they overlap they blend twice): 48 of 648 cases, 1171 px, every one a rect with min(w, h) < lineWidth. The axis-aligned direct `strokeRect` does the same on tiny rects (lw 6 on a 4×4 rect paints alpha 193 for a 0.5 colour).

### `Color` stores premultiplied 8-bit components

- [ ] **`Color` stores premultiplied 8-bit components**, so a translucent colour's straight components drift: up to 127 levels at alpha 1–15, 7 at 16–63, 1 at ≥ 128 (rgba(200,100,50,1/255) reads back (255,0,0,1)). Fix prototyped in `R-C2/N2c-keep/` (exact straight storage, and `copy` of a transparent colour gives 0,0,0,0; faster; a core test draft): over opaque destinations it then matches Chrome (0 of 1270 samples differ, main 526 at 1 level). Fizzygum: ±1 level, INFERRED ~30–40 tests per density to recapture (from a 62-test sample).

### `putImageData` of (255,0,0,0) keeps its RGB

- [ ] **`putImageData` of (255,0,0,0) keeps its RGB**, where Chrome reads back 0,0,0,0. Invisible (alpha 0).

### `xor` is binary on partial alpha

- [ ] **`xor` is binary on partial alpha** (it gives 0,0,0,0; off by up to 127–178 levels), and **`lighter` and the blend modes fall back to source-over** (off by up to 220). Fizzygum uses only source-over, source-in and destination-out.

### `PaletteAppearance`'s rings sit at a radius ± 0.5 about a pixel centre

- [ ] (Fizzygum) **`PaletteAppearance`'s rings sit at a radius ± 0.5 about a pixel centre** (~:45-46), which puts both ring edges ON pixel centres, so the 3.5 ring is asymmetric at dpr 1. An integer radius 3 is symmetric at dpr 1 and 2 under every variant (`R-B2/logs/ring-symmetry.log`). Cosmetic; a fix moves the palette's pixels (a recapture).

### A screenshot whose reference never LOADED reports as a pixel mismatch.

- [ ] **A screenshot whose reference never LOADED reports as a pixel mismatch.** `AutomatorPlayer.compareScreenshots`
      falls through to "FAIL - no screenshots like this one" when `candidates` is EMPTY, the same words as a real
      mismatch. Seen at the arc's closing gauntlet (machine at load 54, battery 7%): the `settle` leg's parallel run
      failed `SystemTest_macroLockedCompositeWidgetPreventsDrag` image_1, and the picture the leg kept
      (`FIZZYGUM_FAILURE_IMAGES_DIR`) is pixel-identical to the committed reference (its hash `a329fa14…` IS the
      reference's) — so no reference was there to match, on a shard that had needed a boot-storm reload. Fix: an empty
      candidate set gets its own failure line ("no reference loaded for X — its pixels were not compared"), still a
      failure, so the next one classifies itself as infra at a glance; then ask why a reference record can go missing
      mid-run (the loader proceeds on the reference scripts' onload — does an onerror go unreported?).

### visual-review-sample.txt names a test that no longer exists

- [ ] (no plan; found 2026-11-12 by the mixin-removal loop's U10 docs sweep) `docs/tooling/visual-review-sample.txt` (~:14) names `SystemTest_macroEditModeTogglePencilEyeGlyph`, which has no test directory, so `fg diffpage` refuses the sample as given — drop the name or replace it with the test that now covers the edit-mode toggle's glyph.

### A StretchableWidgetContainerWdgt keeps a stale @contents

- [ ] (no plan; found 2026-11-12 by the mixin-removal loop's U7 review, `Fizzygum-tests/.scratch/mixin-removal-loop/u7-relay/` LEDGER) A `StretchableWidgetContainerWdgt` keeps a stale `@contents` once its page leaves it — "Pick up", "Delete" or "Attach" on the page of a slide, a dashboard, a generic panel or a patch-programming window — and nothing clears it: each re-lay of the container moves the departed page back to its box (`_reLayout` through `_reLayoutWithOwnContents`, no parent check), drops in its margin go to that page, `add` and "Attach" forward to it, and the window's edit toggle writes its flag (the state U7 found Phase 6's early bar call still needed for). Medium, by reading (the edit-toggle half measured: `u7-relay/probe-a1.js`). Fix shape: the container hears its child leave and lets it go; what the emptied window then shows is a product decision.

- Widened by the paint plan's U1 (`plans/paint-app-plan.md`, its review A's B1): a Drawings Maker's pane routes
  drops anywhere round its drawing to its page's canvas (`DrawingViewportWdgt.receiverOfDropsAroundMe`), so after
  a dev "Pick up" of the canvas a widget dropped in the pane lands loose on the desktop over the window and the
  departed canvas takes a stamp outside its own box; the window's close-ask reads that canvas too.

### View-mode and dock conformance 2026-11-23 — the backlog's note

- Three owner reports, answered in one arc with no plan file: the Sheets Maker was the one Maker with no
  view/edit toggle; a window dragged onto the dock slot of a window in view mode was docked hidden, and took
  the place of the hidden toolbar in a held slot; the outline of a dock was the fixed strip the offer is made
  from. Living truth: `architecture/toolbars.md` §2 and §3, `architecture/visual-design-system.md`
  ("Spreadsheet grid", "Drag feedback"), `specs/drag-embed-interaction-spec.md` §4.1,
  `architecture/widget-authoring-guidelines.md` (a Maker's content holds an edit mode).
- Noted, not queued: a grid standing BARE in a view-mode document takes no entry (the walk) but keeps its edit
  look, its headers, gridlines and formula field following its own mode, which nothing flips there, as a bare
  drawing or slide panel keeps its own flag in a view-mode document (`SimpleSpreadsheetWdgt.showsHeaders`).
  Reached only through the dev menu (a grid picked out of its window).

### The view-only badge reads "view-o…"

- [ ] (no plan; found 2026-11-23) The lock badge laid at a declining drop target is a `StringWdgt "view-only"`
      built without a width, so its text is cropped to "view-o…" (`WorldWdgt.addDragAffordanceWidgets`; the
      armed label beside it sets a width for this very reason). It is the cue of every view-mode target, and
      since 2026-11-23 also what a window dragged over the edge of a window in view mode shows, where a dock
      slot was outlined before. A fix changes every reference that shows the badge.

### A band whose payload keeps its own height stands short in a side column

- [ ] (no plan; found 2026-11-23) A frame docked in a LEFT or RIGHT slot wears its strip across its top, so its
      arrange makes it its payload's height plus its chrome when the payload does not set its height freely (a
      text): a text window docked at a side is a short card at the top of its column, the column below it
      empty, where every other band (a toolbar, a document, a panel, any band across the top or bottom) is
      exactly the box its host reserved. `FrameWdgt._bandBoxTakenOf` states the case, so the outline of the
      dock shows it truthfully. Open question for the owner: should a band always span its slot?

### The word "door" means four things

- [ ] (no plan; filed on the owner's word 2026-12-11, found while asking how a gate could hold every call of the
      scripting API to a test) "Door" stands on about 760 lines of `src/`, `buildSystem/`, the living docs
      (`architecture/`, both instruction files) and the tests repo's scripts and harness (counted 2026-12-11: the
      word alone, identifiers apart), in four senses:
      - **A lazy part's entry point**, the call site that brings a part in before it acts — the most formal
        sense: `PartsRegistry`'s header ("the lazy doors", THE DOOR-CALLBACK LAW),
        `architecture/build-and-packaging.md` ("ONE idiom and every door uses it"), the build's part analysis
        (`buildSystem/what-pins-core.js`: `behindDoor`, `doorParts`, `doorSites`), the Examples folder's five
        `example-*` doors (`SystemTest_macroExamplesDoorsNameTheirWindows`).
      - **The way into a tool or a file**: the inspector's door on a member (`Widget.spawnInspector subject,
        member:`; `SystemTest_macroInspectorDoorOpensOnAMember`), the code browser's
        (`SystemTest_macroCodeBrowserDoorOnAMemberGoesThroughItsCategory`), the two file doors (`FileLoading`,
        both asking `Deserializer.loadWhatItNeeds`). Most of these await a part, so they are the first sense too.
      - **The one method a family of callers goes through**, often a private one: `_writePlaneMargin` ("ONE
        door", `architecture/viewports-and-planes.md`), the drop door `Widget.wantsDropOfChild` and its mirror
        `grabsToParentWhenDragged` (`architecture/toolbars.md`), the text's door `StringWdgt.isTextEntryField`,
        `scrollTo` ("that pair's public door"), `StretchableCanvasWdgt.getContextForPainting`. The source also
        says "funnel" for this (55 lines of `src/`).
      - **A call a program makes for an intent, answering what it did** — the two-mode plan's Phase 9
        (`archive/two-mode-tests-plan.md` §5.9; living truth `src/macros/CLAUDE.md`, "Drive mode"): "a program's
        door to what the icon opens" (`WorldWdgt`), "the loading door" `world.parts.whenAvailable`, the stroke
        door (`archive/paint-tools-as-classes-plan.md` U4). It grew out of the first two (Phase 9 began from the
        lazy doors answering nothing), so for `launchApp`, `spawnInspector`, `openCodeBrowserAt` and
        `whenAvailable` the senses agree.

      In prose each use reads in its context. A term a gate checks cannot be ambiguous: a gate holding every call
      of the scripting API to a values test (the `scriptingApi` tests) needs a marker and rule names, and spelled
      "door", every method the third sense names, private ones among them, would read as owing both. That
      proposal ("Nothing marks the scripting API, so nothing requires a test of each call", below) takes
      "scripting API" — the tests' tag, and what
      `buildSystem/public-api-allowlist.txt` calls "deliberate end-user inspector/scripting API" — not "door".

      Options, the owner's call: (a) "door" keeps the first sense alone and the others take their own words —
      the third "funnel", the fourth "scripting API", the second to choose — a rename of comments, docs and
      identifiers, and of the test directories whose names carry the word; (b) the word keeps its senses, stated
      once as a vocabulary law, as `archive/damage-vocabulary-unification-plan.md` left one in
      `architecture/appearance-paint-convention.md` (pixels say DAMAGE, layout says DIRTY); (c) the prose stays
      as it is and only new, gate-checked terms take other words. Reach: none through the product; a reader's
      and a gate's — low.

### Other words may carry several meanings, as "door" does

- [ ] (no plan; filed on the owner's word 2026-12-11, beside the "door" item) Scout the source, the build and the
      living docs for other words used in several senses a reader can confuse, and fix each as the "door" item
      is fixed. Seen while filing that item, unmeasured:
      - **"verb"**: the macro toolkit's L3 verbs (`…_InputEvents_Macro`, `src/macros/CLAUDE.md`), the
        inspector's verbs band (`ObjectListWdgt.verbsOffered`), a drawing's paint verbs (`architecture/paint.md`),
        the caret's keyboard verbs (`buildSystem/public-api-allowlist.txt`).
      - **"command"**: the call-separation gate's public COMMAND (a settling or effectful method, as against a
        query: `architecture/lint-and-static-checks.md`, row 21), the menu's file commands (the menu sweep's),
        a menu command by its label (the two-mode plan's gap 7), the caret's keyboard command surface.
      - **"API"**: any method with no `_` (`architecture/layering-naming-convention.md`, "public API") and the
        scripting API (the `scriptingApi` tests, `src/macros/CLAUDE.md`, "Drive mode").

      How: measure each candidate as "door" was measured — count its lines, then sort them by meaning by
      READING (a keyword filter misfiles: the "door" count's crude buckets overlapped), and find more candidates
      the same way (the words the docs define, the words a gate or a marker names). `/naming-audit` is the
      nearest existing sweep, but it judges identifiers through their comments, not one word across prose. A
      word whose senses never meet — each in a subsystem of its own, reading clearly there — is no finding.
      Each finding's fix takes the "door" item's options, a word for each sense or a vocabulary law stating them
      once, proposed to the owner with its counts before the rename lands. Reach: none through the product; a
      reader's — low.

### Nothing marks the scripting API, so nothing requires a test of each call

- [ ] (no plan; filed on the owner's word 2026-12-11) The two-mode plan's Phase 9 (`archive/two-mode-tests-plan.md`
      §5.9) built the scripting API: the public calls PROMISED to a program, each named for an intent, leaving
      the world as the gesture would, answering what it made or opened, refusing by a thrown `Refusal`, and
      proven by a values test, a `SystemTest_script*` tagged `scriptingApi` (14 of them). Every public method
      is callable — JavaScript has no access control, and "public" here means called by other objects (the
      call-separation gate) — so the API is a promise, not a reach: `Class.applyMemberEdit` is public, and the
      plan rules it must never be the API (it tells no one, so a save loses the edit). Today that promise is
      written only in prose (`src/macros/CLAUDE.md`, "Drive mode"): no call is marked, so a call added without
      a test, or a test deleted, fails nothing, and a new widget owes nothing. `DRIVE_UNCONVERTED` holds every
      gesture a TEST makes to a script body, but not a gesture no test makes, and judges by pictures.
      The shape, in its order:
      1. **Mark the API in the code**: a marker in each call's own comment (`# scripting API`), which the parse
         in `src/meta/Class.coffee` keeps beside the member, so a build gate and a running page both read it.
         Not a method category: a method stands in one, named for its purpose. Seed it from the calls the 14
         tests make.
      2. **Every marked call made by a `scriptingApi` test**: wrap each marked call in the suite, log the calls
         made straight from a test's macro, and fail a marked call none made (`SCRIPTING_API_UNTESTED`), a run
         that logged none (vacuous), and a marker on no method. In the browser: names repeat across classes, so
         a text scan of the macros cannot tell the receiver, and `fg whoruns` knows what ran, not who called it
         (and gates nothing, by its header). Each rule planted and seen failing, as every gate's is.
      3. **Each marked call noticed**: one at a time, a planted no-op (it answers nothing, does nothing), with
         the tests the log says call it replayed; one must fail (`SCRIPTING_API_UNNOTICED`). Written plants
         need none. Its cost is unmeasured (calls × one or two replays): a probe first.
      4. **A new widget states its calls**: the method a two-mode test's script body calls for its act must be
         a marked call (or a toolkit verb), so a new widget's test owes a script body, a marked call, and a
         values test; and each class with gestures of its own (its own press handlers — `pressBegan` has 14
         definitions today — drop and key hooks) names its calls or carries `# no-scripting-api: <why>`, the
         ones with neither today under a budget that only falls. That class list is read from method NAMES,
         not checked against what each does: confirm it first. Menu rows and pins need no such rule: each has
         one generic call (a row by its label, `wirePinTo`) and a sweep (menusweep, pinsweep).
      No gate sees whether a call is at the level of intent rather than a gesture under another name: that
      stays a review question (`architecture/widget-authoring-guidelines.md`'s checklist). The name is open
      too: `architecture/layering-naming-convention.md` calls every public name "public API", so "scripting
      API" can read as "whatever a script can call" — the "Other words may carry several meanings" item above
      weighs a name that says the promise. Low today: what exists has its 14 tests.

### A `scriptingApi` test may reach its result through calls outside the API

- [ ] (no plan; filed on the owner's word 2026-12-11) Rule [D] of the layering gate holds every macro source —
      each test's and each toolkit verb's — to PUBLIC calls: no `_` method, no `raw*` pixel accessor, an
      exception marked `# macro-private-call-sanctioned: <why>` (109 today, 105 in the tests, 4 in the
      toolkit's verbs). Nothing narrower holds the `scriptingApi` tests: they make the API's call for their
      intent because they were written so, and their setup and the reads their assertions use may be any
      public method — a test proving the API through a reader a program is not promised. Once the API is
      marked (the item above), hold those tests to it: marked calls, the toolkit's verbs and its assertions.
      In the browser, inside that item's log, since names repeat across classes. Only those tests: a gesture
      test drives by events and reads state to judge, and a two-mode script body calls screen-level methods on
      purpose (the plan: they are not the API). Scripts outside the tests — a `ScriptWdgt`, the console, a
      method edited in an inspector, a file's `{"$src"}` text — are held to nothing, and can be held to no
      more than a warning (a class's own method must call its private ones, and JavaScript blocks no call):
      whether the code editor should warn when a standalone script leaves the API is a product call for the
      owner, not filed. Low.

