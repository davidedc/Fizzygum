# Content room: every Maker keeps room round its content, and the content shows where it ends while edited

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.** Everything needed is inline or
one named-doc hop away. Authored 2026-12-04 from a prototype session; nothing in `src/` or `tests/` is changed yet.
**AUTHORED 2026-12-04 — ✅ COMPLETE 2026-12-05.** P0, U1, U2 and U3 built on one tree, then U4: the owner's review page,
the owner's go and answers (Q1: port the five tests pinning Draw's 16 and the sheet's edge; Q2: recapture three inspector
tests), ONE recapture wave (83 tests, dpr 1 and 2, mouse and finger, each `✅ RECAPTURE COMPLETE`) and ONE green
`fg gauntlet` (20/20; the `selftests` leg passed on its serial retry, a load flake).
ARCHIVED: the living rule is `architecture/visual-design-system.md` §4.10; the unit records are in this repo's history
and the loop's ledger (`Fizzygum-tests/.scratch/content-room/LEDGER.md`, gitignored).

| Unit | What | Status |
|---|---|---|
| P0 | Research and measurement: the readers of the gutter question, the stand-in prelude, the predicted set, the owner's pictures of what the prototype did not cover | LANDED 2026-12-05 (no source change; below) |
| U1 | ROOM: a window keeps the page gutter round a document and round a drawing's pane; Draw's own margin 16 → 8 | LANDED 2026-12-05 (T1, the margin test ported) |
| U2 | EDIT MODE: the content in the panel tone; a text's blend reads the page's view-mode fill | LANDED 2026-12-05 (T2, T3) |
| U3 | EDGES: no line round a scrolling content in its window (Docs' document, the sheet; the drawing's paper only while both its scroll bars show), so its scroll bars cross none; a page in view mode draws its edge only where it leaves room | LANDED 2026-12-05 (T4, T5) |
| U4 | One recapture wave, the owner's review page, the gauntlet, the docs, the close | LANDED 2026-12-05 (review page seen; the owner's go, Q1 and Q2 answered; five tests ported; 83 recaptured; gauntlet green) |

---

## 0. Orientation

### 0.1 Fizzygum in one paragraph (for a cold reader)

Fizzygum is a CoffeeScript GUI framework, a "web operating system" drawn on one HTML5 canvas (windows, a desktop,
drag and drop, live editing). The workspace `Fizzygum-all/` holds three sibling git repos: `Fizzygum/` (the source
and the build), `Fizzygum-tests/` (the SystemTest suite, 566 tests today: `fg status` prints the live count) and
`Fizzygum-builds/` (generated; never edit or commit it). Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and
`Fizzygum-tests/CLAUDE.md` before anything else: the build, the `fg` wrapper (always by ABSOLUTE path,
`/Users/davidedellacasa/code/Fizzygum-all/fg`, never piped), the gates and the test discipline live there. Every
class is a global; there are no imports. The theme (`src/Theme.coffee`, reached as `WorldWdgt.theme`) is the one
design system: colours and metrics are ROLES read at paint and at layout, never copied into widgets. The design
system's reference is `docs/architecture/visual-design-system.md`.

A **Maker** is one of the seven app windows: Docs (`DocumentWdgt`, holding a `DocumentViewportWdgt`), Draw
(`ImageWdgt`, holding a `DrawingViewportWdgt` that holds the drawing's page), Sheets (`SpreadsheetWdgt`, holding a
`SimpleSpreadsheetWdgt`), and Slides, Dashboards, Patch programming and Generic panel (`SlideWdgt`, `DashboardWdgt`,
`PatchProgrammingWdgt`, `GenericPanelWdgt`, each holding a `StretchableWidgetContainerWdgt` whose page is a
`StretchablePanelWdgt`). Each is a `MakerDocumentWdgt` (a `FrameWdgt`) and docks toolbars ("bands") on its sides. A
window has an EDIT mode (toolbars shown, content editable) and a VIEW mode (the eye/pencil toggle in its title bar;
view mode puts the tool bands away).

### 0.2 The problem, and what the owner ruled (2026-12-04)

Docs' document and Draw's drawing area lie FLUSH against the docked toolbars and the window's border (0 px), while
the five page Makers keep 8 px. It is invisible only because every fill involved is white: any background on the
content would sit attached to the toolbar. The owner asked for one rule for every Maker, saw a prototype across all
seven Makers and every docking arrangement, and ruled:

- **R-A, the one rule.** Every Maker's window keeps the theme's page gutter (`windowPageGutter`, 8) between its
  content and every docked toolbar and its own edges, page or pane.
- **R-B, Draw's own margin 8.** Draw's drawing area keeps `drawingPaneMargin` **8** (today 16) round the drawing, so a
  toolbar stays 16 px from the drawing (8 room + 8 margin), as today, and a fresh drawing fits its window with no
  scroll bar. (With the room alone and 16, the drawing no longer fits: 2 scroll bars, the drawing 24/24/8/8 px from
  its neighbours.)
- **R-C, edit mode shows the content's extent.** While edited, the content is painted in a faint tone, the theme's
  existing **`panel`** (250, 250, 248; the owner proposed 250, 250, 250 and accepted the existing warm role). Why (the
  owner's words): the logical 8 px makes Docs' text sit 16 px in, out of line with the toolbar, "in a bad-looking
  way"; a visible background "explains away that seemingly odd positioning". The tone alone: no edge line comes with
  it on a scrolling content (R-F).
- **R-D, view mode: an edge only where it tells you something.** The toolbars are put away, the content stands
  alone and is white. A content that FILLS the room its window gives it draws no edge, the window's border is its
  edge ("not the common experience of text viewers that they have a border"): Docs, Sheets, an empty page. A page
  that does NOT fill it keeps one: a page whose shape is locked once the window's shape differs from it. (R-D first
  kept a drawing's own border too, for a drawing smaller than its window; R-G keeps it, and drops it only while both
  of the drawing's scroll bars show.)
- **R-E, option (b).** A page with white room round it in view mode (letterboxed) draws ALL FOUR edges, not only the
  ones on its letterboxed sides. Measured: (b) is pixel-identical to what such a page shows in view mode today.
- **R-F, no line round a scrolling content in its window; the scroll bars as they are** (ruled after
  `index-scroll.html`, below). Inside its window's room, in edit AND view mode: Docs' document draws no edge (today it
  draws none either; the first version of this plan gave it one in edit mode, withdrawn), the sheet draws none (today
  it always does), and a drawing's paper in a Draw window draws its border EXCEPT while both of its pane's scroll bars
  show (R-G). The scroll bars keep today's behaviour: thin at rest, fat while a pointer is over them. Why: with the
  room, a content's thin bar runs along the content's own edge, where it crowded or crossed those lines (the page's
  "Planned" column: Docs at rest and scrolled, Draw in both modes), and the owner found that worse than a barely
  visible tone; the lines had been there only so the faint tone would read. Without them, the bar standing 9 px from
  the window's border is accepted (owner: "leaving the border rects out as in 'Third design: no edge lines, bars as
  today' makes this OK"). Tried and rejected on the way: every bar always at its hover size ("put the size of the
  scrollbars back"). Pages (Slides, Dashboards, Patch programming, Generic panel) do not scroll and keep their edges
  as R-D and R-E say (owner, agreed: nothing crosses them); the sheet's thin bar standing 9 px from the window's
  border, 1 px further out than today, is agreed too.
- **R-G, the drawing's border: option C** (ruled after `index-border.html`, below). In a Draw window, the drawing's
  paper keeps its 1 px border, in edit and in view mode, EXCEPT while its pane overflows both ways (both scroll bars
  show), the only time a bar runs ACROSS that border (the right bar over its top line, the bottom bar over its left
  line); a single bar runs beside the drawing, never across it. Wherever else a drawing stands (in a document, on the
  desk, its canvas taken out alone) it keeps its border as today. Why not "no border" (R-F's first reading): in view
  mode the toolbars go away, so even a fresh drawing is smaller than its window, and without a border its edge cannot
  be seen at all (white on white): every Draw window in view mode, not a corner case; in edit mode the faint tone
  alone barely shows it. Why not "always": the crossings the owner ruled out. Owner: "do C".

The prototype (no source changed; a probe patches the running page) and its pages are in
`Fizzygum-tests/.scratch/band-gutter-prototype/` (gitignored): `index-final.html` (the rules at work, today beside the
final rules, edit and view mode, the (a)/(b) choice), `index-scroll.html` (where the scroll bars stand: today, the
first plan's edges, and the RULED design, the blue-framed "Third design: no edge lines, bars as today"; in the Draw
rows a fourth column keeps the paper's border, not chosen), `index-recommended.html`, `index.html` (seven Makers × ten
docking scenes), `index-tint.html` and `index-tint-pick.html` (the content in a pickable colour). The probe,
`probe.js`, has the variants `before`, `after`, `after8`, `rec`, `final-a`, `final-b`: `final-b` is the ruled room,
tone and page edges, but its edge on Docs' document and the sheet's edit-mode edge are what R-F withdraws. The second
probe, `scroll-probe.js`, has `before`, `new` (= `final-b`), `noedge` (THE RULED DESIGN: `final-b` less every line
round a scrolling content), `noedge-keep`, `fat` and `fat-keep` (rejected). The drawing's border (R-G) has its own
page beside this plan's scratch files, `Fizzygum-tests/.scratch/content-room/index-border.html` (A no border, B
always, C, the RULED one, "border, except while both scroll bars show", over four window sizes in edit and view mode),
made by `draw-border-probe.js` (variants `none`, `always`, `fits`, `cross` = C). **Open `index-final.html`,
`index-scroll.html` and `index-border.html` before you start.**

### 0.3 The critical reframes (read these before anything else)

1. **This overturns earlier owner rulings, KNOWINGLY (owner, 2026-12-04: "yes we ARE overturning previous
   decisions, I am aware, but we are doing that on the grounds of the previous decisions making sense visually only
   if the background and contents are all white").** Every ruling below was made in a world where window body, gutter
   and content were all paper, so a flush or aligned content looked right; that premise is what R-A to R-G remove.
   They are decided: never park them as questions. Say so wherever you change them.
   - **D2 (2026-10-22, `docs/archive/window-page-gutter-plan.md` §2):** Docs' "paragraphs stay exactly where they are
     today: as wide as the toolbar, 8 below it. (Rejected: the document keeping its own 8 inside the gutter —
     paragraphs at 16, narrower than the toolbar, a double top spacing; the owner disliked both.)" The 2026-12-04
     rulings choose exactly the rejected shape (paragraphs 16 in), with the edit-mode tone (R-C) as what makes it read
     right. The owner raised the misalignment and ruled through it: it is decided, not a question.
   - **The document as a PANE (2026-11-21, Fizzygum `b3d41643`, `docs/archive/scroll-indicators-plan.md` O2, O3, O4,
     P1):** the document was deliberately turned from a gutter page back into a flush pane keeping its own 8 px
     margin, so that its thin scroll bar stands by the WINDOW's edge (O2), scrolled content is not cut at the
     toolbar's edge (O3), and the viewport paints its plane's selection ring (O4). With R-A the document gains the
     window's room again: its thin bar will stand 1 px inside the DOCUMENT's edge, 9 px from the window's border
     (inside the toned document while edited, with no line at its edge: R-F). O3 and O4 still hold; O2 is overturned
     with the rest. The owner weighed O2's own reason again on 2026-12-04 (a bar far from the window's edge looks out
     of place: standard UIs put it at or on the edge) and accepted the 9 px once no line crowds the bar (R-F). The
     bars' places are shown, today beside the ruled design, in `index-scroll.html` (Docs at rest, fattened, scrolled
     and in view mode; Draw; Sheets, whose bar already stands inside its edge today).
   - The test that pins the pane, `SystemTest_macroDocumentKeepsItsMargin` (ten legs), asserts "its window keeps no
     gutter round it, so it reaches the window's lines" and "the first paragraph ... as wide as the band" (its L1).
     Those legs judge rulings the owner has now replaced: port them to judge the new rule (the document 8 in from the
     window body's edges and from the band; the paragraphs 8 inside the document), and keep every leg whose rule
     still holds (the margin as the viewport's plane margin, its write door, the ring, the caret margin). Porting a
     test's expectation is allowed HERE only because the owner ruled the new shape; say so in its provenance.
2. **Room is not page-ness. Do not re-declare the two panes as PAGES.** Today ONE declaration answers two different
   questions. `FrameWdgt._hostsAPage` (`!!@contents?.wantsWindowPageGutter?()`) decides (a) the ROOM the window keeps
   (`_bodyMargin`, `pageGutterAround`) AND (b) the window's PAGE services: a drop on the window's body goes to the
   page's `receiverOfDropsAroundMe` (`dropReceiverForPointsOnMyBody`), and the window paints the page's selection ring
   in its gutter (`hostsSelectionRingOf`). The owner asked for (a) only. `b3d41643` deleted the document's page
   services on purpose (its `receiverOfDropsAroundMe`, `_itemInset`, and the window's `_visibleBoxOnMyPage`
   translation climb, "no page a window keeps a gutter round scrolls"), and both panes scroll. Re-declaring them pages
   would bring all of that back and fight O4. **Split the question: room on one side, page services on the other**
   (§3).
3. **The text blend trap.** A text item (`SimpleTextWdgt`) on a page swaps its background at every mode flip: in
   view mode it "blends in" (takes the page's fill), in edit mode it "contrasts out" (takes `editableItemFill` back,
   but ONLY if its background equals the page's fill). Both read the page's fill LIVE (`_fillOfMyPage`), and the flip
   cores write the mode flag BEFORE they call the blend (`Widget._enableDragsDropsAndEditingNoSettle` /
   `_disableDragsDropsAndEditingNoSettle`). Once the page's fill depends on the mode (R-C), the edit-mode return reads
   the TONE, finds the text's white background unequal to it, and leaves the text white for ever: a text loses its
   edit fill after one view-and-back round trip. The prototype only went one way (edit → view) and did not see it.
   The blend must compare and set the page's VIEW-mode fill, whichever way the flip goes (§3, U2).
4. **One rule, one home.** Four content classes will ask the same question, "does my window show me in edit mode in
   its room?" (the tone): the document, the drawing's pane, a stretchable page, a sheet. Three will ask its mode-free
   twin, "do I stand in my window's room?" (the edges of R-D, R-F and R-G): the sheet, the drawing's paper (through its
   pane), a stretchable page (today's `standsInWindowPageGutter`). Answer both in ONE place on the window, which owns
   the room and the mode (§3), never copies of a parent climb.

### 0.4 Mandate

Make the rule TRUE everywhere it applies, not patched where it was seen: the room is the window's, declared by the
content's class and read live; the tone and the edges are theme roles read at paint; one question decides them; the
docs say it in the present tense; every rule has a test seen failing under its own plant. The pixels change for every
Maker window in edit mode (the tone), for every Docs and Draw window (the room; the drawing's paper loses its border while both its bars show),
for every Sheets window (its edge goes, so its thin bars stand 1 px further out), and for empty pages in view mode
(their edge goes); that is the ruled outcome, recaptured once, never avoided (owner: recapture churn must not dictate
design; byte identity is not sacred).

### 0.5 Cold-execution protocol

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status` first (repos clean? build fresh? stray browsers? `fg killz`
   clears only the ones a killed run left).
2. Read this plan whole, then open `Fizzygum-tests/.scratch/band-gutter-prototype/index-final.html` and
   `index-scroll.html` and `Fizzygum-tests/.scratch/content-room/index-border.html`, and read `probe.js`'s
   `installFixture` (its `rec` and `final-b` branches), `scroll-probe.js`'s `install` (its `noedge` branch) and
   `draw-border-probe.js`'s `install` (its `cross` branch): together they are the whole prototype of U1–U3.
3. Run P0 completely before any source edit. P0 changes nothing in `src/` or `tests/`.
4. Units U1 → U2 → U3 in order on ONE working tree: each with its own new tests and plants, each closing on
   `fg presuite` whose ONLY failures are pixel failures inside P0's predicted set (an assertion failure, a gate token,
   or a test outside the set is a finding: stop and look).
5. Do NOT recapture per unit: the tone (U2) repaints every picture the room (U1) moves, so U4 recaptures ONCE.
6. U4: the owner's review page BEFORE the gauntlet, then one recapture wave, the gauntlet, the docs, and the close.
7. **Commit and push only with the owner's word** (present the summary and both messages, wait). One commit per repo,
   Fizzygum first, at the close (a single landing: one recapture, one gauntlet). Never `git stash`, never amend a
   pushed commit, never touch `Fizzygum-builds`.
8. House rules that bite here: edit `.coffee` only with the Edit tool (never `perl -pi`/`sed -i`); no comment line
   may contain " extends <ClassName>" except a class line (the dependency scanner reads it); `undefined` is the one
   absence value; a running long op OWNS `src/`, `tests/`, `buildSystem` and the test scripts (docs and memory are
   safe to edit meanwhile); one long op at a time, in the background with a log; no GNU `timeout` (use
   `perl -e 'alarm shift; exec @ARGV' <secs> <cmd>`); parallel single-test runs need `FIZZYGUM_KEEP_STALE_BROWSERS=1`;
   commit messages through `git commit -F <file>`; ad-hoc Node probes under `Fizzygum-tests/.scratch/`.

---

## 1. Today's mechanism, exactly

Line numbers drift: the quoted method name and code are authoritative; grep them fresh.

### 1.1 The room a window keeps (`src/FrameWdgt.coffee`)

- `_bodyMargin` (~:469): `return WorldWdgt.theme.windowPageGutter if @_hostsAPage()`, else `@padding - @_borderInset()`
  (the theme's `frameBodyMargin`, 0). Every chrome term reads it: `_payloadOffset`, `_chromeBesidesStripsAcross`,
  `_slotThicknessFor`, `_dockedBandInset` (a band stands max(margin, `dockedBandInset` 8) in from the body, so the
  gutter moves no band: band and page share one 8), the band-run measure (~:1508), the side thickness (~:1665,
  ~:1696).
- `_hostsAPage` (~:477): `!!@contents?.wantsWindowPageGutter?()`, asked at every read, never stored.
- `pageGutterAround(aPayload)` (~:487): the gutter round `aPayload` when it is my content and a page, else 0. Asked by
  a page of its parent: `StretchableWidgetContainerWdgt.standsInWindowPageGutter` (~:181,
  `((@parent?.pageGutterAround? @) ? 0) > 0`), which `StretchablePanelWdgt._insetEdgeRects` reads.
- `dropReceiverForPointsOnMyBody` (~:511): `return (@contents.receiverOfDropsAroundMe?() ? @contents) if
  @_hostsAPage()`, else (not a window) `@contents.dropReceiverForPointsOnMyBody?()`.
- `hostsSelectionRingOf(aWdgt)` (~:2767): only `if @_hostsAPage() and @_bodyMargin() >= pageSelectionOutlineReach`.
- The declarations: `StretchableWidgetContainerWdgt.wantsWindowPageGutter: -> true` (~:148),
  `SimpleSpreadsheetWdgt` (~:233), `FridgeMagnetsWdgt` (`src/fizzytiles/`, ~:42). The two panes answer nothing.
- The theme (`src/Theme.coffee`): `frameBodyMargin = 0` (~:889), `windowPageGutter = 8` (~:896), `dockedBandInset = 8`
  (~:905). Their comments state today's page-or-pane rule and must be rewritten with the change.

### 1.2 The two panes

- **Docs** (`src/authoring/DocumentViewportWdgt.coffee`): `_defaultPaneFill` (~:56) → `theme.documentPageFill`
  (paper); `_surfaceStroke` (~:59) → `undefined` (no border: "a borderless sheet whose edge is where its fill ends,
  at the lines of a window holding me or bare on the desk"). It keeps `documentItemSpacing` (8, Theme ~:1179) as its
  viewport's plane margin (`ViewportWdgt.planeMargin`, written through `_writePlaneMargin`), windowed or bare. Its
  drops on the window's body reach its plane through `ViewportWdgt.dropReceiverForPointsOnMyBody` (~:322). Windows
  holding one: every Docs window (`DocumentWdgt` ~:25: the Docs Maker, the welcome message, "How to save?",
  `InfoDocs`, the sample document `src/examples/doc/SampleDocApp.coffee`), and `TemplatesWindowWdgt` (~:16, a plain
  `FrameWdgt`). `DemoMenus.createDocumentViewportWdgt` puts one bare on the desk (no window: no room).
- **Draw** (`src/authoring/DrawingViewportWdgt.coffee`): `_defaultPaneFill` (~:32) → `theme.windowBodyFill` (paper).
  `receiverOfDropsAroundMe` (~:107) → the drawing page's receiver (its canvas stamps); `dropReceiverForPointsOnMyBody`
  (~:115) → the same. `ImageWdgt` (~:58–59) builds it: `pane.setContents @_makeStartingPage(),
  WorldWdgt.theme.drawingPaneMargin` (content padding: the margin scrolls with the drawing; the value is stored in the
  pane, so a saved file keeps its own; there are no serialization compat obligations). `drawingPaneMargin = 16`
  (Theme ~:1192).

### 1.3 The pages' fills and edges

- `StretchablePanelWdgt` (`src/authoring/`): `_surfaceFill` (~:22) → `theme.stretchablePageFill` (paper), the fill it
  paints while holding no colour of its own and the one a text on it melts into in view mode. `_insetEdgeRects`
  (~:39): inside a window's gutter (`container.standsInWindowPageGutter()`) one edge on each of four sides; elsewhere
  one along each side where its container letterboxes it (offset > 0), none along a flush side. It locks its shape
  (`StretchableWidgetContainerWdgt.setRatio`) with its first added child (`_reactToChildAdded`); an empty page has no
  ratio and fills its room.
- `SimpleSpreadsheetWdgt`'s look is `SheetAppearance` (`src/spreadsheet/`): `paintIntoAreaOrBlitFromBackBuffer` paints
  nothing (the cells, transparent, and the headers paint the sheet), `paintStroke` (~:27) paints the 1 px
  `stretchablePageEdge` on four sides after the children, ALWAYS; `outlineIsStroked` → true, ALWAYS (the thin scroll
  indicators stand one pixel clear of the line it answers for).
- **A drawing's paper border** (measured 2026-12-04, `Fizzygum-tests/.scratch/content-room/paper-border-check.js`): in
  a Draw window, `StretchableCanvasWdgt` (the drawing) and `CanvasGlassTopWdgt` (its paint glass, same box) each
  stroke a 1 px `theme.panelStroke` line round the paper: both are `CanvasWdgt`s, whose border is `PanelWdgt
  ._surfaceStroke` (`panelStroke`, or `windowContentPanelStroke` as a window's whole content), and both
  `CanvasAppearance.outlineIsStroked` answer true. The page between (`StretchableWidgetContainerWdgt`), the plane
  (`ScrolledPaneWdgt`) and the pane (`DrawingViewportWdgt`) stroke nothing.
- **Where a thin scroll indicator stands** (`src/basic-widgets/ScrollIndicatorHostWdgt.coffee`): `_indicatorEdgeInset`
  = the theme's `scrollIndicatorEdgeClearance` (1) + `_borderWidthOverMyEdge` (the border width when the host's
  `appearance.outlineIsStroked()`, else 0); a FAT one (pointer in the scroll band) lies flush. Measured in the
  prototype: Docs today 1 px from the window's border; under the ruled design 1 px inside the document's edge, 9 px
  from the border; Sheets 10 px from the border today (2 px inside its edge line), 9 px under the ruled design.
- Theme roles: `panel = (0xFA, 0xFA, 0xF8)` (~:34), `windowBodyFill = @paper` (~:174), `documentPageFill = @paper`
  (~:571), `stretchablePageFill = @paper` (~:592), `stretchablePageEdge = @line` (~:593, 0xC9 0xC9 0xC4),
  `editableItemFill = @item` (0xF0 0xF0 0xEC).

### 1.4 The mode flip and the text blend

- `Widget._enableDragsDropsAndEditingNoSettle` (~:5657) / `_disableDragsDropsAndEditingNoSettle` (~:5710): set the
  flag, `@root().noteEditModeChanged?()`, `@_fullChanged()` (the whole flipped subtree repaints: a fill read at paint
  follows the flip with no extra invalidation), set `whereToAct` (my `@contents`)'s flag, then for each child
  `contrastOutFromPanelColor?()` (enable) or `lockToPanels()` + `blendInWithPanelColor?()` (disable).
- `SimpleTextWdgt` (~:164–177): `blendInWithPanelColor`: `page = @_fillOfMyPage()`; if my background is
  `editableItemFill`, take `page`. `contrastOutFromPanelColor`: if my background equals `page`, take
  `editableItemFill`. `_fillOfMyPage`: `@parent?.color ? @parent?._surfaceFill?()` (a colour the person set on the
  page wins; else the page's role).
- `ToolbarWdgt` (`src/app-kit/`, ~:336) calls `cell.blendInWithPanelColor?()` for its cells: a toolbar is no page;
  check it is untouched.
- `Widget.isInEditMode` (~:802) answers the widget's own `dragsDropsAndEditingEnabled`; `FrameWdgt.isInEditMode` asks
  its `@contents`. The prototype's patches asked the content itself (`this.isInEditMode()`) for the document, the
  drawing's pane and the stretchable PANEL (the window's grandchild) and every one followed the flip both ways in
  the pictures: confirm in P0 which flag each reads.

### 1.5 Why it is shaped this way

The redesign (`docs/archive/redesign/`) set `frameBodyMargin` 0 so panes such as the inspector run full width. The
window page gutter arc (2026-10-22/23, `docs/archive/window-page-gutter-plan.md`) split window contents into PAGES
(gutter) and PANES (flush), declared by the payload's class "never by the frame" (`regularity-principles.md`, the
frame model). Docs was a page there, its item inset yielding to the gutter (D2: paragraphs as wide as the toolbar).
The scroll-indicators arc (2026-11-21, `b3d41643`) made the document a pane with its own margin (O2–O4, P1). The
paint arc's U1 (2026-12-02, `e596a5f8`) put Draw's page inside a scrolling pane at the drawing's own size, so Draw
became a pane too, its air the pane's 16 px content padding. Each step was right for what it fixed; together they
left the two scrolling Makers flush against their toolbars, which the owner has now ruled against. The pane shape
had a reason of its own besides (O2: a thin bar 8 or more px from the window's edge looks out of place); the owner
weighed it again on 2026-12-04 from pictures and ruled the room anyway, with no line for the bar to crowd (R-F).

---

## 2. The argument, in short

The room between a window's toolbars and its content is the WINDOW's, so it must not depend on whether the content
happens to be a scrolling pane; a pane with any background shows that today. The class still declares what it is
(the house's frame model), but the ROOM question and the PAGE-SERVICES question are separated: every Maker content
asks for room, only pages get the window's page services. The inset this creates in Docs is explained by making the
content's extent visible while edited (a faint tone), and hidden again in view mode, where the content stands alone.
A scrolling content draws no line round itself, because its scroll bars now run along its own edge and a line there
crowds them (R-F); a drawing, whose border is its own, keeps it except where both its bars would cross it (R-G); a
page, which does not scroll, keeps its edge where it leaves room. The prototype showed every Maker × every docking
arrangement under the room and tone (`final-b`), the scrolling Makers without their lines (`noedge`) and the drawing's
border under C (`cross`), with no console error and the page Makers' pixels identical wherever the rule does not
touch them.

---

## 3. Fix shape (recommended; P0 confirms against the code)

### 3.1 Room, split from page-ness

- A content class declares that its window keeps ROOM round it: a capability asked through `?()`. Recommended: keep
  `wantsWindowPageGutter` as the PAGE declaration (page services) and add one ROOM question that every page answers
  implicitly and the two panes answer explicitly, for example `wantsWindowRoom` (choose the name with the naming
  rules of `docs/architecture/widget-authoring-guidelines.md`; a capability query, never a type test).
- `FrameWdgt`: `_bodyMargin` and `pageGutterAround` read ROOM; `dropReceiverForPointsOnMyBody` and
  `hostsSelectionRingOf` keep reading PAGE (`_hostsAPage`). Re-read each reader of `_hostsAPage` and
  `_bodyMargin` (§1.1 lists them) and decide which question it is really asking; write the answer into its comment.
- `DocumentViewportWdgt` and `DrawingViewportWdgt` answer room. Every window holding a document gets it, including
  `TemplatesWindowWdgt` (the class declares; P0 shows the owner the Templates window and the info documents).
- `Theme.drawingPaneMargin = 8`.
- Consequences to verify, not assume: the band inset (a band stands max(room, `dockedBandInset`): with room 8 no band
  moves); a window's grip floor (it counts its content's margin: `b3d41643` Q4, "a Docs Maker's floor stays 171 px");
  the document's scroll indicator (it stands in the document's margin, now 8 px in from the window's edge: §0.3.1);
  a drop released in the new room (it must still reach the document's plane / the drawing, both pointers); a press-drag
  in the room (it moves the window, D7; a finger's drag in the document's MARGIN scrolls, `b3d41643` Q2).

### 3.2 One question for "shown in edit mode in my window's room"

- One method on `FrameWdgt` answering, for its content, "do I keep room round you and am I in edit mode?" (for example
  `showsContentExtentOf(aPayload)`), asked by a content through `?()`; a stretchable PANEL asks through its container
  (the container is the window's content). Its answer is read at PAINT, so the flip's `_fullChanged` is enough.
- Mode: read the window's mode (`FrameWdgt.isInEditMode` asks its content), not the asker's own flag, unless P0 shows
  they always agree.
- Its mode-free twin, "do you stand in my room?", answers the edges (§3.4). Today's `pageGutterAround` /
  `standsInWindowPageGutter` pair is that question for a page; P0 decides whether it becomes the room question for
  every content (one name, one door) or stays the page's while the room question is added beside it. One of each
  thing: never two questions that answer the same.

### 3.3 Edit mode (R-C)

- A new theme role for the tone, its value `@panel`, its comment stating the rule (for example `contentEditingFill`;
  follow the theme's role-naming).
- `DocumentViewportWdgt._defaultPaneFill`: the role while shown in edit mode in its room, else `documentPageFill`.
  `DocumentViewportWdgt._surfaceStroke` stays `undefined` (R-F).
- `DrawingViewportWdgt._defaultPaneFill`: the role while shown in edit mode in its room, else `windowBodyFill`. No
  edge.
- `StretchablePanelWdgt._surfaceFill`: the role while shown in edit mode in its room, else `stretchablePageFill`.
- `SheetAppearance.paintIntoAreaOrBlitFromBackBuffer`: fill the sheet with the role while shown in edit mode in its
  room (the cells are transparent: the prototype's blue showed through them), else paint nothing as today.
- A colour the person set (a page's `color`, a builder's `paneFillRole`) wins in both modes: the tone replaces only the
  theme's default role.
- **The blend (§0.3.3):** `SimpleTextWdgt._fillOfMyPage` must answer the fill the page shows in VIEW mode, in both
  directions of the flip: blend-in sets it, contrast-out recognises it. Recommended: the page answers its view-mode
  fill through one question (for example `_viewModeSurfaceFill`, falling back to `_surfaceFill`), and
  `_fillOfMyPage` asks that; a colour the person set still wins. Grep every `_surfaceFill` reader to be sure nothing
  else needs the mode-free answer.

### 3.4 Edges (R-D, R-E, R-F, R-G)

- `DocumentViewportWdgt`: no edge in either mode (today's `_surfaceStroke`, unchanged).
- `SheetAppearance.paintStroke`: none while the sheet stands in its window's room, in either mode; unchanged elsewhere
  (a bare sheet on the desk keeps its edge). `SheetAppearance.outlineIsStroked` answers the same thing, read live
  (false in the room), so the thin indicators stand the theme's clearance inside the sheet's edge, as every unstroked
  host's do, and the selection overlay treats the outline as unstroked there (P0 measures what that overlay draws for
  a sheet in its window: the window paints a page's ring in its gutter, `hostsSelectionRingOf`).
- **The drawing's paper (R-G)**: `StretchableCanvasWdgt` and `CanvasGlassTopWdgt` draw no border while the drawing is
  the drawing of a Draw window's pane that stands in its window's room AND that pane overflows both ways (both its
  bars show), in either mode; otherwise, and wherever else a drawing stands (in a document, on the desk, its canvas
  taken out alone), they keep today's border. Both answer through `_surfaceStroke`, read at paint, so their
  `outlineIsStroked` follows. Both classes are `authoring/`; the paper asks its pane ONE question (for example
  "do you cross my border?", answered by `DrawingViewportWdgt` from its window's room question and its two axes'
  overflow: `ViewportWdgt._scrollAxisOverflows`, `isScrollableNow` reads both at once); `DrawingViewportWdgt` already
  finds its drawing (`drawingCanvas()`). P0 picks the direction of the ask with the layering rules in mind
  (`CanvasWdgt` itself is core and must not learn of a pane). The border appears and goes as the overflow changes (a
  window resized across the drawing's size, the drawing resized): P0 confirms the paper is repainted at that flip
  even when its own box does not move, and if not, the pane tells it through an intent-named public door (a widget
  invalidates only itself).
- `StretchablePanelWdgt._insetEdgeRects`, in its window's room: edit mode → four edges (today); view mode → four edges
  if its container letterboxes it on ANY side (R-E), none if it fills its room. Outside a window's room: today's
  per-side rule, unchanged (there the room round the page is the desk, another colour).
- A letterbox 1 or 2 px wide (a window resized slowly through the page's shape) switches the four edges on and off:
  keep the rule exact (offset > 0) unless the owner's pictures show a problem; if they do, park it, never add a
  threshold on your own.

### 3.5 What is NOT in this plan

Window contents that are not Makers' (inspectors, folders, the bin, code areas, plain panels, the placeholder, the
Super toolbar) stay flush panes. No toolbar moves. No change to how a drawing scales (it never does) or to the
document's margin (8). No new mode, no new mechanism beyond the room question, the one window question and the theme
role. Anything a person would see that the prototype and P0's pictures do not cover is PARKED as an owner question
in `docs/BACKLOG.md`, never decided, and never a reason to stop the other units.

---

## 4. Central risks

1. **The blend trap** (§0.3.3): a text loses its edit fill after a view round trip. Guarded by T3 and its plant.
2. **Page services leaking onto the panes**: a drop in the document's room landing on the viewport instead of its
   plane, the window painting a ring for a scrolling content, a press in the room selecting the wrong thing. Guarded
   by keeping `_hostsAPage` for services (§3.1), T1's drop legs, and the existing ring tests
   (`SystemTest_macroViewportPaintsItsPlanesRing`, `SystemTest_macroPageSelectionRingInWindowGutter`).
3. **The size of the recapture**: every Maker window in edit mode changes (the tone), every Docs and Draw window moves
   (the room), Sheets and empty pages change in view mode. Roughly 166 of the 566 tests mention a Maker; P0 measures
   the real set. Recapture only that set, after looking at the difference pages.
4. **Assertion tests that pin today's geometry** (positions computed from the window rather than by meaning): they
   fail as assertions, not pixels. Each is a finding to read: a test pinning a ruling the owner replaced is ported
   (§0.3.1); any other is a bug in the change.
5. **The mode the panel reads**: a stretchable panel is the window's grandchild; if its own flag lags the window's, the
   tone and the edges lag the flip. Guarded by T2's flip legs both ways.
6. **The drawing's border leaving everywhere**: a rule written on `CanvasWdgt`, or one that asks "am I in any Maker",
   would strip the border from a drawing placed in a document (a Docs window is a Maker too) or from a canvas on the
   desk. Guarded by T5's "elsewhere" legs.
7. **The sheet's outline answer**: `outlineIsStroked` is read by the indicators, the caret a viewport follows and the
   selection overlay; one left `true` where nothing is stroked leaves the indicators 1 px off. Guarded by T5's
   indicator leg.
8. **Gates**: `fg gauntlet`'s tier-naming leg has a name table (a new `_commit*`/`_apply*` method meets it: run its
   self-test early); the stink ratchets (`buildSystem/check-stinks.js`: method and file sizes; `FrameWdgt` is large).
   A ratchet that the right shape needs raised is raised with a dated reason in the same change (owner rule); never
   contort the shape to fit a count.

---

## 5. Units

### P0. Research and measurement (no source change)

1. **The readers.** Re-grep `_hostsAPage`, `wantsWindowPageGutter`, `pageGutterAround`, `standsInWindowPageGutter`,
   `_bodyMargin`, `_surfaceFill`, `_fillOfMyPage`, `blendInWithPanelColor`, `contrastOutFromPanelColor`,
   `drawingPaneMargin`, `documentPageFill`, `stretchablePageFill`, `stretchablePageEdge`, `windowBodyFill`,
   `outlineIsStroked`, `_borderWidthOverMyEdge`, `_surfaceStroke` (the canvas's, the sheet's), `panelStroke` across
   `Fizzygum/src`, `Fizzygum-tests/Automator-and-test-harness-src`, `Fizzygum-tests/tests` (macro sources are
   CoffeeScript inside `.js` files) and `Fizzygum-tests/scripts` (rigs read core internals inside `page.evaluate`).
   Classify each reader: ROOM, PAGE SERVICES, or FILL/EDGE. Write the table into this plan's P0 Landed paragraph.
2. **The stand-in prelude.** Turn the ruled design (`scroll-probe.js`'s `noedge` = `probe.js`'s `final-b` less
   every line round a scrolling content, plus `final-b`'s page-edge rule (b), which `scroll-probe.js` does not carry)
   into a page prelude modelled on §3, NOT on the probes' `instanceof MakerDocumentWdgt` (rejected, §7) nor on their
   "any Maker" climb for the paper (risk 6): the two panes answer the room question, `_bodyMargin` and
   `pageGutterAround` read it, `drawingPaneMargin` 8, the tone and edge rules of §3.3–3.4, and the blend fix. Write it
   as `Fizzygum-tests/.scratch/content-room/stand-in-prelude.js`, polling until the classes exist (copy the shape of
   a plant under `Fizzygum-tests/.scratch/paint-app/medium/plants/`, which logs `PLANT_APPLIED`), and prove it applies
   (a single run of `SystemTest_macroDocumentKeepsItsMargin` with `--prelude=` must show `PLANT_APPLIED` and fail its
   L1).
3. **The predicted set.** From `Fizzygum-tests/`, on a fresh dev build: `node scripts/run-all-headless.js
   --prelude=<abs path>` at dpr 1 (mouse), then `--pointer=finger`, then `--dpr=2`, each in the background with a log.
   Parse each run's summary through `scripts/lib/suite-summary.js` (never grep an interleaved log). Record per pointer
   and density: the pixel failures (the predicted recapture set), the assertion failures (each read: a ported
   ruling or a finding), any gate token (a finding). Look at a sample of the pixel failures with `fg diffpage
   <names>`: the difference must be the room, the tone, a line that R-D, R-F or R-G takes away, or a thin bar that moved
   with them, nothing else.
4. **The owner's pictures** (extend `probe.js` or write a new probe beside it; a local HTML page, opened): a Docs
   window with enough text to scroll, edit and view mode, today and under the stand-in (the scroll bar now stands by
   the document's edge: ruled, shown for the record, §0.3.1); a selected paragraph and a selected document in the
   room (the viewport's ring, O4); the Templates window; the welcome message and "How to save?"; Draw with a drawing
   larger than its window, scrolled to its far corner, and the same window resized across the drawing's size both
   ways (R-G's border going and coming back); a selected sheet in its window with no edge line. File one BACKLOG owner
   question per thing a person would see that the rulings of §0.2 and §0.3.1 do not already decide, with the
   picture's path; continue meanwhile.
5. Fill in this plan's P0 Landed paragraph (the readers table, the predicted set's counts per pointer and density,
   the assertion findings and how each is answered, the questions filed). Do not commit yet.

**P0 Landed (2026-12-05; nothing in `src/` or `tests/` changed; the working files are in
`Fizzygum-tests/.scratch/content-room/`, its `LEDGER.md` holding every run's detail).**

*The readers* (grepped across `src`, the harness, `tests/` and `scripts/`):

| Reader | Question it really asks |
|---|---|
| `FrameWdgt._bodyMargin` and every chrome term reading it (`_payloadOffset`, `_chromeBesidesStripsAcross`, `_slotThicknessFor`, `_dockedBandInset`, the band-run measure, the side thicknesses) | ROOM |
| `FrameWdgt.pageGutterAround(aPayload)`; its askers `StretchableWidgetContainerWdgt.standsInWindowPageGutter` and `SystemTest_macroSpreadsheetPageAndZoom` (:28, a sheet: its answer does not change) | ROOM (numeric: the one door a content asks) |
| `_hostsAPage` in `FrameWdgt.dropReceiverForPointsOnMyBody` | PAGE SERVICES |
| `_hostsAPage` + `_bodyMargin >= pageSelectionOutlineReach` in `FrameWdgt.hostsSelectionRingOf` | PAGE SERVICES (the room's width is the ring's precondition) |
| `wantsWindowPageGutter` (`StretchableWidgetContainerWdgt`, `SimpleSpreadsheetWdgt`, `FridgeMagnetsWdgt`) | PAGE (declaration) |
| `StretchablePanelWdgt._surfaceFill`; `_defaultPaneFill` (Doc `documentPageFill`, Draw `windowBodyFill`) → `ViewportWdgt._paneFill` → the plane's mimic (`ScrolledPaneWdgt`, `VerticalStackPanelWdgt._surfaceFill`) | FILL |
| `SimpleTextWdgt._fillOfMyPage` ← `blendInWithPanelColor` (the disable core; `ToolbarWdgt`'s cells: untouched, no mode fill there) and `contrastOutFromPanelColor` (the enable core) | FILL (the blend) |
| `drawingPaneMargin`: `ImageWdgt` (stored in the pane), 14 tests read it live; four Draw tests write the literal 16 | margin |
| `stretchablePageEdge` (`SheetAppearance`, `StretchablePanelAppearance`); `outlineIsStroked` (`Widget._drawSelectionOverlay`, `ScrollIndicatorHostWdgt._borderWidthOverMyEdge`); `_surfaceStroke` (`DocumentViewportWdgt`: none; `PanelWdgt`: the canvas and its glass inherit `panelStroke`) | EDGE |
| `scripts/` | none of these names (a rig reads `SpeechBubbleWdgt._surfaceFill` only) |

Mode flags (§1.4): a window's mode IS its content's flag; a stretchable panel's flag is written by its container's
core before its children blend, so panel and window agree. ⚠ `ViewportWdgt`'s two mode cores do NOT `_fullChanged()`
(the base core does): once the pane's fill reads the mode they must, or a window with no band (Templates) keeps a
stale fill.

*The stand-in* (`stand-in-prelude-v2.js`, every run logged `PLANT_APPLIED`), and **finding F1, answered in the shape**:
tilting a Docs Maker's document wraps it in a sugar island, which becomes the window's content; a room asked of
`@contents` itself is then lost, and the window shrinks by 2 × 8 as its document tilts
(`SystemTest_macroWindowShowsItsContentOnlyInItsBody` L5 caught it: "the Maker keeps its extent"). A tilted SHEET jumps the same way today
(`_hostsAPage` does not look through islands; measured, the owner's pictures `sheets-tilted`). The room is a CLASS
declaration, and the house's doctrine is that a classification must not be fooled by transform plumbing
(`Widget._parentThroughIslands`): the window asks the room of its content seen through a rotation's sugar island
(`_dropPolicyProxy`), and every asker asks its window through `_parentThroughIslands`. Page services stay as they are.

*The predicted set* (every pixel failure in any run; `predicted-set.txt`):

| Run | Tests played | Failed | Pixel tests (shots) | With assertions | Gate tokens |
|---|---|---|---|---|---|
| dpr 1, mouse | 566 | 84 → 83 under v2 | 80 (162) | 7 → 6 | 0 |
| dpr 1, finger | 550 | 80 → 79 under v2 | 76 (149) | 7 → 6 | 0 |
| dpr 2, mouse | 566 | 83 | 80 (162) | 6 | 0 |

The same 80 tests at both densities; the finger set is the mouse set less four mouse-only tests. The difference pages
of a 16-test sample (all 33 pictures CHANGED, none INVALID) show the tone, the room (fills and text 8 px further in, the
document's ring in its own margin moved with it: O4 holds), the sheet's edge gone, and anti-alias shades at tilted
edges, and one thing more, **F2**: in the two info documents a divider's rule now shows where today it does not — a
pre-existing SWCanvas quirk (a 1-px stroke at a whole-pixel y drawn at most widths and not at some), not this plan's
change (BACKLOG).

*The assertion failures, read:*
- `SystemTest_macroDocumentKeepsItsMargin` L1 ×4, L3, L8: the rulings this plan overturns (§0.3.1): PORTED in U1.
- `SystemTest_macroDrawWindowOpensShowingItsWholeDrawing`, `…DrawWindowShowsEveryCellAtItsDefaultSize` (b),
  `…DrawingPageHandsItsEditingToItsWindow`, `…DropAroundOrOnAScrolledDrawingStampsIt` (its `margin = 16`, which also
  moves its expected scroll and stamp spot): Draw's margin written as a literal 16 (R-B: 8). The window's default
  extent still shows the drawing whole: 542 + 2 × 8 + 2 × 8 = 574, today's pane.
- `SystemTest_macroSheetScrollIndicators` A and G: the sheet's outline stroked and its thin bars 2 in (R-F: none in
  its window's room, bars 1 in).
- `SystemTest_macroWindowShowsItsContentOnlyInItsBody` L5: F1, fixed in the shape; the test stands unchanged.

Every ported expectation but the margin test's is outside the start grant: filed and asked (BACKLOG, "Five tests pin
Draw's old margin or the sheet's edge line").

*The owner's pictures*: `Fizzygum-tests/.scratch/content-room/index-owner.html` (today beside the stand-in: Docs edit,
view, a selected paragraph, a selected document; Templates; the welcome message; "How to save?"; Draw at its far
corner, roomy, shrunk across the drawing's size and grown back, tall, roomy in view mode; Sheets selected and in view
mode; Slides empty in view mode, a text on it, a text's edit–view–edit round trip; a tilted document and a tilted
sheet). Each shows what §0.2 and §0.3.1 rule; the tilt pair shows F1. Questions filed: the two BACKLOG items above.

### U1. Room

- §3.1 exactly. New test **T1** `SystemTest_macroEveryMakerKeepsRoomRoundItsContent` (assertion, no screenshot, mouse
  and finger): for each of the seven Makers opened by its own door, at its first size, the content's box stands
  `windowPageGutter` from each docked band's inward edge and from the window body's inner edges, read live (the
  window's `dockedFrames`, the theme's dials); Draw: the drawing stands `drawingPaneMargin` inside the pane and no
  scroll indicator shows; a payload released in the room of a Docs window lands in the document, in a Draw window on
  the drawing. Plants (one per rule, each failing its own line, both pointers): the room read as page-ness (today's
  `_bodyMargin`) → the Docs and Draw legs; `drawingPaneMargin` 16 → the Draw leg; the drop route read as page
  services for the panes → the drop legs.
- Port `SystemTest_macroDocumentKeepsItsMargin`'s legs that pin "reaches the window's lines" and D2 (§0.3.1).
- `fg presuite`: failures only inside P0's predicted set.

### U2. Edit mode

- §3.2, §3.3, the blend fix. New tests: **T2** `SystemTest_macroContentShowsItsExtentWhileEdited` (assertion: for Docs,
  Draw, Sheets and Slides, the content's fill reads the tone role in edit mode and its view fill after the flip and
  again after flipping back). **T3** `SystemTest_macroATextKeepsItsEditFillAcrossAViewRoundTrip` (Docs' first paragraph
  and a text on a Slides page: edit → view → edit, its background `editableItemFill` before and after, the page's view
  fill in between). Plants: the tone in both modes → T2's view legs; `_fillOfMyPage` reading the live fill → T3's
  return leg.
- `fg presuite`: failures only inside the predicted set.

### U3. Edges

- §3.4. New test **T4** `SystemTest_macroAPageShowsAnEdgeInViewModeOnlyWhereItLeavesRoom` (assertion): an empty
  Slides page in view mode draws no edge; with a child added and the window made 45% wider (the probe's
  `s9-content-wide-view` scene), four edges; 45% taller, four edges; in edit mode, four. Plants: (a) per-side in view
  mode → the wide and tall legs; edges in view mode for a filling page → the empty leg.
- New test **T5** `SystemTest_macroAScrollingContentDrawsNoLineInItsWindow` (assertion, mouse and finger): in its
  window's room, in edit and in view mode, a Docs document and a sheet draw no line round themselves; a Draw window's
  drawing (its canvas and its glass) draws its border at the window's first size in both modes (no bar), in a window
  narrower than the drawing and taller (one bar), and not in a window smaller than it both ways (two bars), and the
  border comes back when that window is made larger again (read after the resize: the flip repaints); ELSEWHERE a bare
  sheet on the desk and a drawing placed in a document keep theirs; with the content overflowing, each thin indicator
  stands `scrollIndicatorEdgeClearance` inside its content's edge. Plants: the sheet's edge kept in its window → its
  legs; the paper's border kept with both bars → the two-bar leg; the border dropped whenever the pane scrolls (the
  `fits` rule) → the one-bar leg; the border dropped in every Draw window (A) → the no-bar legs; the border taken from
  every canvas (the "any Maker" climb, risk 6) → the "elsewhere" leg; `outlineIsStroked` left true on the sheet → the
  indicator leg.
- Read every edge by meaning (`_insetEdgeRects`, `_surfaceStroke`, `outlineIsStroked`) or by pixels of the world
  canvas along the content's box (prefer what the person sees); each test's assertions field says which.
- `fg presuite`: failures only inside the predicted set.

### U4. Review, recapture, gauntlet, docs, close

1. **The owner's review page, BEFORE any recapture and before the gauntlet**: today beside the built result, the
   probe's scenes re-shot on the real build (no patches) for all seven Makers, edit and view mode, plus P0.4's
   pictures; a local HTML file, opened (`open <path>`). Wait for the owner's word on anything new; answers that change
   the shape go back to the unit that owns them.
2. `fg diffpage <the set>` and LOOK at every changed picture (sample per test, every test). Then recapture the set
   only: `/Users/davidedellacasa/code/Fizzygum-all/fg recapture <names…> --dprs=1,2` (background, log), then the same
   with `--pointer=finger`; each must end `✅ RECAPTURE COMPLETE`.
3. `fg gauntlet` in the background with a log (~15–40 min; peek at `/tmp/fg-gauntlet.verdict` no more than every
   ~5 min). A leg that fails only in-wave and passes its serial retry is a load flake: keep its parallel log beside
   your notes and say so.
4. **Docs, in the same landing, present tense** (`docs/README.md` filing rules; the house's "no chronological notes
   in non-chronological docs"):
   - `docs/architecture/visual-design-system.md` §4.10 (rewrite: room for pages and for the two scrolling panes, page
     services for pages only, the tone, no line round a scrolling content in its window, a page's edges in edit and
     view mode, option (b)), the §5 rows (document, sheet, drawing, Maker page), §6 item 9 (the checklist's
     page-or-pane question gains the room question);
   - `docs/architecture/regularity-principles.md` (the frame model: room and page are two declarations);
   - `docs/architecture/viewports-and-planes.md` (the document's margin inside the window's room, its thin bar 1 px
     inside its edge; the drawing pane's 8);
   - `docs/architecture/paint.md` (the drawing pane's margin; the paper's border in its window, none while both bars
     show);
   - `src/spreadsheet/CLAUDE.md` (~:37 and ~:75: the sheet's edge, none in its window; its edit fill);
   - the theme comments of every role touched (`frameBodyMargin`, `windowPageGutter`, `dockedBandInset`,
     `drawingPaneMargin`, `documentPageFill`, `stretchablePageFill`, `stretchablePageEdge`, the new role) and every
     method comment §1 quotes;
   - `docs/BACKLOG.md`: close any item this answers — at least "The pane around a drawing is white, the window body's
     tone" (OWNER-PENDING from the paint plan: answered, white in view mode and the edit-mode tone of R-C; the owner
     chose white earlier on 2026-12-04, "consistent with all the other apps"); file what P0.4 and the review raised;
   - run `node buildSystem/check-doc-narration.js` from `Fizzygum/` (the `refs` leg runs it too).
5. Close: archive this plan (`git mv docs/plans/content-room-plan.md docs/archive/`, a status stamp at its top, an
   `docs/archive/INDEX.md` line with its lessons). Then present the summary and both commit messages (Fizzygum: src,
   docs, plan; Fizzygum-tests: the new and ported tests, the recaptured references) and WAIT for the owner's word.

---

## 6. Verification protocol

| When | Command (absolute `fg`; never piped) | Passes when |
|---|---|---|
| P0.3 | `cd Fizzygum-tests && node scripts/run-all-headless.js --prelude=/abs/stand-in-prelude.js [--pointer=finger] [--dpr=2] > log 2>&1` | the run completes (no DISCONNECTED/STALLED shard); its failures are recorded, not judged |
| each new test | `node scripts/run-macro-test-headless.js SystemTest_<T> [--pointer=finger]` | PASSED under both pointers |
| each plant | the same with `--prelude=/abs/plant.js` | FAILED, on exactly its own line, `PLANT_APPLIED` logged, both pointers |
| each new test's follower | `node scripts/run-sequence-headless.js SystemTest_<T> SystemTest_macroAnalogClockInspectEdit [--pointer=finger]` | exit 0, zero `WORLD_INVENTORY` lines, both pointers |
| each unit | `fg presuite` | failures ⊆ P0's predicted set, pixel only |
| U4 | `fg recapture <names…> --dprs=1,2`, then `--pointer=finger` | `✅ RECAPTURE COMPLETE` both |
| U4 | `fg gauntlet` | `GAUNTLET EXIT=0`, 20/20 legs |

---

## 7. Rejected alternatives (do not re-attempt)

1. **The room decided by the frame** (`FrameWdgt._bodyMargin` answering the gutter for `instanceof MakerDocumentWdgt`,
   the prototype's patch): a type test, and the frame deciding what only the payload's class may declare
   (`regularity-principles.md`, the frame model). It was a prototype device only.
2. **Re-declaring the document and the drawing's pane as PAGES** (`wantsWindowPageGutter`): brings back the page
   services `b3d41643` removed on purpose for a scrolling content (drops through `receiverOfDropsAroundMe`, the
   window's page ring and its deleted scroll-translation climb) and fights O4. The owner asked for room only (§0.3.2).
3. **The room with Draw's margin left at 16**: measured, 2 scroll bars at a fresh drawing's first size and the drawing
   24/24/8/8 px from its neighbours. Ruled out by R-B.
4. **Docs' plane margin cut to 0 to keep the paragraphs in line with the toolbar**: the text would then touch the
   document's own edge, the same problem one level in. The owner chose the tone instead (R-C).
5. **A new 250, 250, 250**: a cold neutral beside the house's warm greys and a second near-identical role; `panel`
   (250, 250, 248) exists.
6. **An edge instead of the tone on Draw's pane**: a line round a scrolling content, which R-F rules out (it would also
   double up with the drawing's own border 8 px inside it, which R-G keeps).
7. **Docs' edge kept in view mode**: "not the common experience of text viewers" (owner, from the pictures); R-F then
   took it out of edit mode too.
8. **(a), a letterboxed page's edge only on its letterboxed sides in view mode**: reads as two loose rules on the
   window, not a sheet's edge (seen, wide and tall); ruled (b).
9. **A line round Docs' document in edit mode, and the sheet's line kept in its window** (this plan's first version,
   `scroll-probe.js` variant `new`): the thin bars, along the content's edge, crowd or cross them (`index-scroll.html`,
   "Planned" column, Docs at rest and scrolled, Draw in both modes); the owner: "worse" than a barely visible tone.
10. **Every scroll bar always at its hover size** (variants `fat`, `fat-keep`): meant to justify the bar's distance from
    the window's border; it lies over 4 px of Docs' paragraph blocks at rest. The owner: "put the size of the
    scrollbars back".
11. **The drawing's border in a Draw window, any rule but C** (`index-border.html`): ALWAYS (today, `noedge-keep`,
    `always`): both bars cross it when the drawing overflows both ways; NEVER (`noedge`, `none`): its edge vanishes,
    in view mode for every drawing (white on white); ONLY WHILE THE WHOLE DRAWING IS IN VIEW (`fits`): drops the
    bottom edge of a drawing in a narrow, tall window, where no bar crosses it. The owner ruled C (R-G).
12. **The thin bar kept at the window's border while the content keeps its room**: not possible without the content
    flush again (a host's bars run along its own box), which is what R-A rules out.

---

## 8. References

- The prototype: `Fizzygum-tests/.scratch/band-gutter-prototype/` (`index-final.html` and `index-scroll.html` first;
  `probe.js` and `scroll-probe.js`, the patches; `assemble-final.js`, `assemble-scroll.js`, the pages; `report.txt`,
  the first agent's measurements; `tint2-check.js`, the proof the colour-picker recolouring is exact), and
  `Fizzygum-tests/.scratch/content-room/` (`paper-border-check.js`, which widgets stroke a drawing's paper;
  `index-border.html`, `draw-border-probe.js`, `assemble-border.js`, the drawing's border, R-G).
- `docs/archive/window-page-gutter-plan.md` (pages and panes; D2, D3, D7, D10), `docs/archive/scroll-indicators-plan.md`
  (O2–O6, P1; the document as a pane), Fizzygum `b3d41643` (its message lists every door it changed), `e596a5f8` (Draw
  in a pane).
- `docs/architecture/visual-design-system.md` §4.10, §5, §6; `docs/architecture/regularity-principles.md` (the frame
  model); `docs/architecture/viewports-and-planes.md` (plane margin, the viewport's ring, the drawing pane);
  `docs/architecture/paint.md`; `docs/architecture/widget-authoring-guidelines.md` (capability queries, naming);
  `docs/architecture/lint-and-static-checks.md` (the gates, and how a finding is answered by its class).
- Tests that guard the rulings this touches: `SystemTest_macroDocumentKeepsItsMargin`,
  `SystemTest_macroViewportPaintsItsPlanesRing`, `SystemTest_macroPageSelectionRingInWindowGutter`,
  `SystemTest_macroViewModeHidesOnlyToolBands`, `SystemTest_macroViewModeDisengagesDocks`,
  `SystemTest_macroSheetsMakerViewMode`, `SystemTest_macroDrawWindowOpensShowingItsWholeDrawing`.
- Authoring a macro test: `Fizzygum-tests/.claude/skills/author-macro-test/`, `Fizzygum/src/macros/CLAUDE.md`,
  `Fizzygum/src/macros/MACRO-PATTERNS.md` (the Paint section has a Draw window fixture and a stroke under both
  pointers).

---

## BACKLOG detail

### Five tests pin Draw's old margin or the sheet's edge line

Found in P0.3 (2026-12-05), read in its Landed paragraph. Four Draw tests write Draw's margin as the literal 16:
`SystemTest_macroDrawWindowOpensShowingItsWholeDrawing` ("its page 16 in"),
`SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize` (b) (`paneMargin = 16`, the pane 574 x 447), `SystemTest_macroDrawingPageHandsItsEditingToItsWindow`
("a fresh page ... 16 in"), `SystemTest_macroDropAroundOrOnAScrolledDrawingStampsIt` (`margin = 16`, feeding its
expected scroll and stamp spot); and `SystemTest_macroSheetScrollIndicators` asserts in A "the page edge is a line
along the sheet's whole outline" and its thin bars "2 in" from the edge (A, G). R-B and R-F replace those rules. The
start grant allows porting `SystemTest_macroDocumentKeepsItsMargin` alone, so these wait for the owner. The port
proposed: read the margin live (`WorldWdgt.theme.drawingPaneMargin`, as 14 tests already do) and, for Draw's default
size, the room too (the pane is the drawing and twice the margin, the window's extent unchanged); the sheet in its
window's room unstroked, its bars `scrollIndicatorEdgeClearance` in; each with a provenance note naming R-B / R-F.

### A document's divider rule vanishes at some widths on SWCanvas

Found in P0.3's sample (2026-12-05, finding F2). `DocumentViewportWdgt.addDivider` makes an empty paragraph with a
header line, whose rule `StringWdgt._drawHeaderUnderline` strokes 1 px wide at `lineBottom - pitch / 2`: with the
document role's pitch 22 that is a whole-pixel y, a stroke straddling two rows, and SWCanvas draws it at most widths
and not at some (`Fizzygum-tests/.scratch/content-room/divider-width-probe.js`: 352 none, 348 and 356 drawn; the info
documents' divider, 347 wide today, none). So today the Docs Maker's and the Super toolbar's info documents show no
divider under their titles; under this plan's room the paragraphs are 331 wide and it shows. Pictures:
`Fizzygum-tests/.scratch/content-room/crops/collapsed1-side.png`, `crops/super0.png`. Likely shape: stroke at a
half-pixel y, so the line covers one row on every backend. Not this plan's change.

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

- [x] **The pane around a drawing is white, the window body's tone** — ANSWERED 2026-12-05 by R-C (this plan, U2): the
      pane is the window body's paper, white, in view mode ("consistent with all the other apps", the owner,
      2026-12-04) and the theme's edit-mode tone (`contentEditingFill`) while its window is edited; no new role.
      (Section "plans/paint-app-plan.md".)

- [x] **Five tests pin Draw's old margin or the sheet's edge line** — ANSWERED 2026-12-05 by the owner ("yes", Q1):
      ported. The four Draw tests read the margin from the theme (`theme.drawingPaneMargin`) where they wrote 16;
      `SystemTest_macroSheetScrollIndicators` judges the sheet unstroked in its window's room (R-F), its thin bars 1 in.
      Each ported line was seen failing under a plant where the product strays from the rule.
      (Section "plans/content-room-plan.md".)
- [x] **A document's divider rule vanishes at some widths on SWCanvas** — FIXED 2026-12-05 (the owner's ask: two
      fixes). SWCanvas 2965f39: a stroke's unit direction was (p2 - p1) * (1 / length), an ulp short of 1 at some
      lengths (347 * (1 / 347) = 0.9999999999999999), so a 1-px line centred on a pixel boundary held neither pixel
      centre and drew nothing (37 of the lengths 1 to 600); now divided, held by its core test 102. Fizzygum: the header
      rule (StringWdgt._drawHeaderUnderline) on a pixel row's centre and its ends on pixel edges, drawn with strokeLine,
      so it fills whole pixels at every density. (Section "plans/content-room-plan.md".)
