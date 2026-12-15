# Hit shapes — a text's or an icon's empty part lets a press through — PLAN

> **ARCHIVED 2026-12-15 — COMPLETE, close gauntlet 34/34 (52 min).** Every unit landed as §4 wrote it; the living rule is
> `docs/architecture/widget-authoring-guidelines.md` §5; the two deferred items are BACKLOG lines under this plan.

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.** Everything needed is in this
file or one named hop away. Read §0 whole before touching anything.

**AUTHORED 2026-12-15. STATUS: COMPLETE 2026-12-15, ARCHIVED (executed the day it was authored, U0–U4 on one tree).** U0's baseline presuite was green
and the reference probe matched §5.1. U1–U3 landed §4's edits as written (plus comment updates in `Widget.coffee`'s
"97% ink-free" paragraph, `StringWdgt.catchesPointerAt`'s comment and `src/macros/MACRO-PATTERNS.md`, and the
ratchet's dated reason); each unit's presuite failed exactly in §7.3's eleven (U1 in one of them), no arrow picture
moved, and the ONE `fg recapture-inspector` followed U3. Three tests are new: `SystemTest_macroTextYieldsOffItsLines`
(U2), `SystemTest_macroIconYieldsOffItsPicture` and `SystemTest_macroIconPictureHoldsItsInk` (U3), each proven by
§7.2 (alone at dpr 1 and dpr 2, both pointers, by script, failing under a plant, a follower clean). U4 wrote §5 of
`architecture/widget-authoring-guidelines.md` and trimmed BACKLOG. The design was prototyped as a page patch and run
under the whole suite, and §4's exact source edits were applied, built, gated, run and REVERTED before execution
(§5); the prototype, the probes and that dry run's patch are in `Fizzygum-tests/.scratch/hit-shapes/` (gitignored,
on the authoring machine only).

**MANDATE: complete transformation, not a survey.** When this plan is done, a press, a release, a hover, a wheel turn,
a drop and a test's aim all agree that the empty part of a text or of an icon belongs to whatever other widget shows
there — through ONE rule in ONE place (`ActivePointerWdgt.topWdgtUnderPointer`) and ONE question a widget answers
(`yieldsPointerAt`). No size tiers, no pixel reads at run time, no second hit-test path, and nothing taken away from
the existing three hit-test members.

Lines cited as `file:line` were current at Fizzygum `88638304` and Fizzygum-tests `45e9e295e6`. **Lines drift: the
method name and the quoted code are authoritative. Grep them fresh before trusting a number.**

---

## 0. Orientation

### 0.1 The project, in five lines

- Fizzygum is a CoffeeScript GUI framework drawn on one HTML5 canvas. Every class is a global, one class per file,
  the file named after the class; classes ship as text and compile in the browser at boot.
- Three sibling repos under `Fizzygum-all/`: `Fizzygum/` (source, the build, this plan), `Fizzygum-tests/` (the
  SystemTest suite and its rigs), `Fizzygum-builds/` (generated; never edited by hand).
- Every build and test command goes through the wrapper, by absolute path:
  `/Users/davidedellacasa/code/Fizzygum-all/fg <cmd>` (bare `fg` prints its usage). Never `./fg`, never a gating `fg`
  call piped through `| tail` or `| grep`.
- The tests are macro SystemTests (`Fizzygum-tests/tests/SystemTest_<name>/`): a generator drives the live world with
  real input events and compares screenshots byte for byte, or asserts values.
- Read first: `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md`, `Fizzygum-tests/CLAUDE.md`, then
  `Fizzygum/docs/architecture/widget-authoring-guidelines.md` §5 (the hit-test members).

### 0.2 The problem

A press picks the frontmost widget whose BOX holds the point. For a sparse widget that is wrong where another
widget shows through its empty part:

- a paragraph whose last line stops halfway takes every press in the empty half of that line, so the rectangle
  visible there cannot be pressed;
- an arrow drawn corner to corner takes every press in its two empty corners (an axis arrow covers 43 % of its
  square, a diagonal one 54 %: §5.5);
- a one-line label in a wide box takes presses over the whole width.

The owner's brief asked for a fix that keeps the architecture "compact, clean and uniform / orthogonal".

### 0.3 ⚠ THE CRITICAL REFRAME — read this twice

**Nothing about `catchesPointerAt`, `shapeContainsPoint` or `isPointerTargetAt` changes.** The obvious fix, "make a
text's hit shape its lines and an icon's its picture", is WRONG and must not be attempted (§10.1): a text over the
bare page must stay pressable on its whole box, a label inside its own row must stay pressable between its glyphs,
and a toolbar button wearing an icon is a target first. That is standing case law (§2).

The fix is ADDITIVE and has two halves:

1. **A widget says where its claim is LOOSE.** A new question, `yieldsPointerAt(aPoint)`, asked only at a point the
   widget already is the pointer's target at. True means "this point is inside my box but off my substance". The
   default is false. A text answers true off its line boxes; an icon answers true off its picture.
2. **The hand lets a loose claim lose only to a widget that is NOT the loose widget's ancestor.** The pick is the
   frontmost widget whose claim is firm, unless the frontmost loose claim sits inside that widget's own subtree, in
   which case the loose one keeps the press.

So the empty part of a text is still the text's over the bare desktop, inside its own panel, row, cell or window,
and it is another widget's only when another widget (a sibling, a widget in another container) shows there.

### 0.4 What exists already

- **The hit-test rework of 2026-08-21** left three single-meaning members (`widget-authoring-guidelines.md` §5); this
  plan adds a fourth beside them and changes none.
- **The investigation of 2026-12-15** (this plan's author, with the owner): research into other editors (text is hit
  by line boxes or character cells everywhere; nobody uses size-dependent policies), cost measurements on four
  engines, a census of all 95 icon classes, and the prototype of §4 run under the whole suite. The owner's rulings
  so far: geometry over pixel reads for icons ("a lean, not a ruling"), and "make a plan for this". Everything else
  in §9 is the author's default, for the owner to confirm or overrule.
- **The scratch directory** `Fizzygum-tests/.scratch/hit-shapes/` holds the prototype (`hit-rule-reference.js`: §4 in
  JavaScript, patched onto the prototypes of a built page), its plants (`hit-rule-plant.js`,
  `hit-rule-oneshape-plant.js`), the probes (`measure-reference.js`, `picture-oracle.js`, `oneshape-ab.js`,
  `icon-shape-census.js`) and a page to try the rule by hand (`plan-tryout.html`, made by
  `make-plan-tryout-page.js`). It also holds the dry run of §5.7: `dry-run-source.patch` (every source edit of U1 to
  U3 as one patch, which passed every static gate) and `tests-draft/` (U2's test, which passed on that build).
  Write the units from §4 and compare with the patch; do not apply it whole, the units have their own gates.
  **If that directory is absent** (another machine, a cleaned tree), nothing is lost: §4 is the complete design and
  §6 builds it in source; skip the steps marked "(scratch)".

### 0.5 How to run this plan cold

1. `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos must be clean and the build FRESH. If the
   SHAs differ from the header's, re-grep every citation of the unit you are about to do.
2. Kill the legacy screensaver if `fg status` names it (`fg` refuses long runs beside it).
3. Do the units of §6 IN ORDER. Each ends with its own gate; do not start a unit while the previous gate is red
   for any reason other than the member-list pictures §7.3 names.
4. Edit only `Fizzygum/src/**/*.coffee`, `Fizzygum/buildSystem/check-complexity-ratchets.js` (one number, U1),
   `Fizzygum/docs/**`, and new test directories under `Fizzygum-tests/tests/`. Use the Edit tool for `.coffee`
   (never `perl -pi` or `sed -i`: they de-indent CoffeeScript).
5. Long runs: launch ONCE in the background with the output redirected to a log, wait for the completion notice,
   then read the log. Never write a foreground `until`/`while … sleep` poller. One rig at a time: every headless
   runner kills all test browsers when it starts.
6. **Never commit or push on your own.** Run straight through U0 to U4 with nothing committed; at the close (U4)
   show the owner the review and the proposed commit messages, one per repo, and wait (commit through
   `git commit -F <file>`: backticks in a `-m` string get mangled). Never `git stash`.
7. **Stop and report** when: a gate fails for a reason this plan does not predict; a fix for it has been falsified
   twice (the model is wrong, re-frame instead of trying a third shape); a picture changes outside the inspector
   churn set (§7.3); or a step would need a file outside item 4.
8. Comments are a deliverable: present tense, say what the code is and why, no history ("now", "used to", "new").
   The build's stink ratchets fail narration in comments.

---

## 1. The hit test today

**One seam.** `ActivePointerWdgt.topWdgtUnderPointer(screenPoint = @position())`
(`src/ActivePointerWdgt.coffee:325`):

```coffee
  topWdgtUnderPointer: (screenPoint = @position()) ->
    result = world.topWdgtSuchThat (m) =>
      # (comment: each candidate is tested against the pointer mapped INTO its own plane)
      mappedPointerPosition = m.screenPointToMyPlane screenPoint
      m.isPointerTargetAt mappedPointerPosition
    if result?
      return result
    else
      return world
```

- `TreeNode.topWdgtSuchThat` (`src/basic-data-structures/TreeNode.coffee:501`) walks the tree depth first, CHILDREN
  BEFORE THEIR PARENT, the last child (the frontmost) first, and answers the first widget the predicate accepts.
- `Widget.isPointerTargetAt(aPoint)` (`src/basic-widgets/Widget.coffee:519`): inside my clipped bounds, visible, not
  collapsed, `catchesPointerAt`, not ephemeral; then one walk up my ancestors (a parent showing me as a picture, a
  rounded child clip, a transform island's shown box). `CaretWdgt` alone overrides it, to false.
- `Widget.catchesPointerAt(aPoint)` (`Widget.coffee:577`): my appearance's `shapeContainsPoint`, or my whole box when
  I have no appearance. Thirteen classes define it (`grep -rn "^  catchesPointerAt:" src`).
- `StringWdgt.catchesPointerAt` (`src/basic-widgets/StringWdgt.coffee:43`): the whole box (a rounded block when
  dressed as an item). `TextWdgt extends StringWdgt`, `SimpleTextWdgt extends TextWdgt`.
- An icon: `IconWdgt` (`src/IconWdgt.coffee`) has an `IconAppearance` (`src/icons/IconAppearance.coffee`), which
  inherits `Appearance.shapeContainsPoint` (`src/Appearance.coffee:56`): the widget's whole box.

**Who asks the seam** (all get the new rule at once, which is the point):
`ActivePointerWdgt.coffee` at 409 (`_dropClimbStart`), 446 (`pressWouldBakeColdText`), 483
(`_targetReachedThroughAGutter`), 502 (`_dockBandUnderPointerFor`), 1430 (`processPointerDown`), 1479
(`processPointerUp`), 1774 (`processWheel`), 1828 (the mouse-over set), 2070
(`reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`); `LayoutChromeWdgt.coffee:194`; and the macro
toolkit, `src/macros/MacroToolkit.coffee` at 450, 1682, 1771, 1775, 2376, 2689, 2882.

**One duplicate of the predicate.** `MacroToolkit._topWdgtAtScreenPoint` (`MacroToolkit.coffee:2233`) spells the same
walk itself:

```coffee
  _topWdgtAtScreenPoint: (aPoint) ->
    world.topWdgtSuchThat (m) -> m.isPointerTargetAt (m.screenPointToMyPlane aPoint)
```

Its callers (1223, 2221, 2481, 2753, 2757) choose and check the point a test presses. It must ask the hand, or a
test would aim by one rule and press by another.

**Direct askers of `isPointerTargetAt` that stay as they are:** `CanvasGlassTopWdgt.coffee:118` and `:156`, and
`MacroToolkit.coffee:1773`, each asking a paint glass's pending stamp. `isPointerTargetAt` does not change, so
neither do they.

**How a text paints its lines** (the hit rule must read the same numbers):

- one line, `StringWdgt._createRefreshOrGetBackBuffer` (`StringWdgt.coffee:1277`):
  `text = @textPossiblyCroppedToFit`, `widthOfText = @calculateTextWidth text`,
  `heightOfText = @linePitch @fittingFontSize`, `lineTop = @_textVerticalPosition heightOfText`,
  `textHorizontalPosition = @_textHorizontalPosition widthOfText`;
- wrapped, `TextWdgt._createRefreshOrGetBackBuffer` (`TextWdgt.coffee:568`): `contentHeight = @reflowText()`, then
  for `FittingSpecText.FIT_BOX_TO_TEXT` `contentHeight = @wrappedLines.length * @linePitch @originallySetFontSize`;
  `textVerticalPosition = @_textVerticalPosition contentHeight`; `pitch = @linePitch @fittingFontSize`; for each
  `line, row` of `@wrappedLines`: `width = Math.ceil(@measureText line)`, `x = @_textHorizontalPosition width`,
  `lineTop = row * pitch`.
- `@reflowText()` is pure geometry and cached; `TextWdgt.slotCoordinates` (`TextWdgt.coffee:664`) calls it for the
  same reason and says so: "this read has no side effect and is safe inside the flush / at paint".

**How an icon places its picture.** `IconAppearance.calculateRectangleOfIcon` (`IconAppearance.coffee:74`) answers the
square the paint draws in: aspect-fitted to the widget's box (or to `@widget.glyphSize` where the widget names one),
centred, rounded, in the widget's plane. `_paintColoredIcon` (`:143`) translates to that square's corner and scales
by `square.width() / @specificationSize.width()`, so `paintFunction` draws in `specificationSize` units.

**The icon classes** (counted from the class graph at the header's SHAs): 95 classes extend `IconWdgt`. 75 extend it
directly and define no input handler of their own: content a person places on a slide or a dashboard. 20 sit under
two bases that ARE controls: `EditorContentPropertyChangerButtonWdgt`
(`src/authoring/EditorContentPropertyChangerButtonWdgt.coffee:61`) and `ExternalLinkButtonWdgt`
(`src/authoring/ExternalLinkButtonWdgt.coffee:1`). Chrome buttons are a different family (`IconButtonWdgt`,
`src/buttons/`): they WEAR an `IconAppearance` without being an `IconWdgt`.

---

## 2. Why it is shaped this way

Each of these is a decision, not an accident. The design of §4 keeps all of them true.

- **"Clicking text means clicking the LINE, not the strokes."** 97 % of a string's box is ink-free (measured: 1946
  of 2000 px), so a per-pixel test would make text pressable only on its letters. The comment blocks above
  `StringWdgt.catchesPointerAt` and `Widget.catchesPointerAt` state it.
- **A plain widget catches the pointer over its whole box.** Flipping the default regressed about 70 tests
  (`docs/archive/container-regularization-plan.md` §5.6): menus, inspectors, spreadsheets and sliders rely on it.
- **A control is a TARGET first** (ruling G3, in `IconAppearance.calculateRectangleOfIcon`'s comment and
  `src/buttons/IconButtonWdgt.coffee`): "the bar arrange must never equate glyph with box". A press anywhere in a
  button's box is the button's.
- **ONE geometry serves mouse and finger alike** (ruling G1, `src/Theme.coffee`, with `minimumTargetSize = 44`).
- **The walk asks children first**, so a widget cannot give a point to its own parent by refusing it; that is why
  the new rule compares the two candidates by ancestry rather than letting the loose one refuse.
- **Neither shape test consults `@alpha`**: where a widget is, is not how it is painted
  (`widget-authoring-guidelines.md` §5).

---

## 3. The argument, distilled

- **Why a second question and not a narrower shape.** A shape answer is absolute: a point outside it falls to
  whatever is behind, the bare page included. The complaint is relative: the text should lose only to something a
  person can see there. A relative rule needs both candidates, and only the hand has both.
- **Why ancestry is the comparison.** Inside its own container a widget's empty part has nothing else to mean: the
  panel, the row, the cell and the window body are what the text is IN, not something showing through it. A sibling
  or a widget in another container is something else on the page. One `isAncestorOf` call separates the two.
- **Why geometry, never pixels.** A text's line boxes and an icon's square or outline are numbers the paint already
  computes. Reading the painted pixels costs a scratch canvas, differs per backend at the edges, and on native Chrome
  one GPU-held buffer drawn into a scratch slows every later read (measured). Geometry is also what every other
  editor does for text.
- **Why now.** The seam is single (§1), the suite states every aim through it, and the prototype proves the change
  moves one press in 4,302 across the suite (§5.3).
- **What was tried in the investigation and dropped:** ink shapes for icons (works, but reaches controls and costs a
  scratch), a reach around thin shapes for fingers (it swallows the very case the brief starts from: §10.4), size
  tiers (no precedent, three behaviours to explain: §10.3).

---

## 4. The design

Seven small pieces. The CoffeeScript below is the intended source; names are the author's proposals (§9 D1).

### 4.1 The question — `Widget.yieldsPointerAt`

`src/basic-widgets/Widget.coffee`, in the `#: hit testing` category, directly after `catchesPointerAt`:

```coffee
  # IS MY CLAIM ON THE POINTER LOOSE HERE? Asked only of a point I am the pointer's target at
  # (isPointerTargetAt), and it takes nothing back from that answer: it says the point is inside
  # my box but OFF MY SUBSTANCE -- beside a text's lines (StringWdgt, TextWdgt), outside an icon's
  # picture (IconWdgt). A loose claim is still a claim: over the bare page the press is mine, and
  # so it is over my own ancestors (a label in its panel, a row's text in its row). It gives way
  # only to a widget that is not my ancestor and takes the pointer at that point behind me: what
  # a person sees there and means to press (ActivePointerWdgt.topWdgtUnderPointer holds the rule).
  # A widget's box is its substance unless it says otherwise.
  yieldsPointerAt: (aPoint) -> false
```

### 4.2 The rule — `ActivePointerWdgt.topWdgtUnderPointer`

```coffee
  # ActivePointerWdgt navigation:
  # The widget the pointer is on -- where it is now, or at `screenPoint`, a place an event states that I
  # have not been moved to yet (landingWouldBakeColdText asks it of a queued release, pressWouldBakeColdText
  # of a queued press).
  #   It is the frontmost widget whose claim there is FIRM (isPointerTargetAt, and not yieldsPointerAt)
  # -- unless the frontmost widget whose claim there is LOOSE stands in that widget's own subtree, and
  # then it is the loose one. So a text's empty part, or an icon's, is the text's or the icon's over
  # the bare desktop and inside its own container, and is another widget's where another widget shows.
  topWdgtUnderPointer: (screenPoint = @position()) ->
    loose = undefined
    solid = world.topWdgtSuchThat (m) =>
      # (keep the existing comment about mapping the pointer into each candidate's plane, unchanged)
      mappedPointerPosition = m.screenPointToMyPlane screenPoint
      return false unless m.isPointerTargetAt mappedPointerPosition
      return true unless m.yieldsPointerAt mappedPointerPosition
      loose ?= m
      false
    solid ?= world
    if loose? and solid.isAncestorOf loose then loose else solid
```

- The walk is front to back, so the first loose widget met is the frontmost loose one, and the first firm one is
  the frontmost firm one. `TreeNode.isAncestorOf` (`TreeNode.coffee:350`) is "am I `widget` or one of the widgets
  holding it".
- With no widget yielding, `loose` stays undefined and the answer is today's, widget for widget.
- `ActivePointerWdgt` gains no method.

### 4.3 The toolkit asks the hand

`src/macros/MacroToolkit.coffee`, `_topWdgtAtScreenPoint`:

```coffee
  # The widget a press at this SCREEN point would hit: the hand's own answer
  # (ActivePointerWdgt.topWdgtUnderPointer) for a point that is not its position.
  _topWdgtAtScreenPoint: (aPoint) ->
    world.hand.topWdgtUnderPointer aPoint
```

(It answers the world where the old body answered `undefined` for a point no widget takes. Its five callers compare
the answer with a widget or walk up from it, and the suite passes with this body: §5.2.)

### 4.4 Text — `StringWdgt` and `TextWdgt`

`src/basic-widgets/StringWdgt.coffee`, in its `#: hit testing` category, after `catchesPointerAt`:

```coffee
  # MY SUBSTANCE IS MY LINE, not my box: off the line box my text is painted in -- past its end,
  # above or below it in a taller box -- my claim is loose (Widget.yieldsPointerAt), so another
  # widget showing there takes the press. The line box is the paint's own
  # (_createRefreshOrGetBackBuffer): one line pitch tall at _textVerticalPosition, my text's width
  # wide at _textHorizontalPosition. Never by ink: between the letters and in the line's leading
  # the line is mine.
  yieldsPointerAt: (aPoint) ->
    return false if @_holdsMyWholeBox()
    @reflowText()
    pitch = @linePitch @fittingFontSize
    width = @calculateTextWidth @textPossiblyCroppedToFit
    top = @top() + @_textVerticalPosition pitch
    left = @left() + @_textHorizontalPosition width
    not (aPoint.y >= top and aPoint.y < top + pitch and aPoint.x >= left and aPoint.x < left + width)

  # DO I HOLD MY WHOLE BOX? Where the box itself is something a person sees or works in, none of
  # it is loose: a background fill or an item's block (the box is drawn), the text the caret is in
  # (a press past a line's end places the caret there), and a text with no characters (its box is
  # all there is of it to press).
  _holdsMyWholeBox: ->
    @text is "" or @_itemShape()? or @_backgroundFill()? or world.caret?.target is @
```

`src/basic-widgets/TextWdgt.coffee`, in a `#: hit testing` category of its own (see the marker rule in U2):

```coffee
  # MY SUBSTANCE IS MY LINES, each as wide as its own text: the row the point is in (rows one line
  # pitch tall from _textVerticalPosition, as my paint lays them: _createRefreshOrGetBackBuffer), and
  # within it the span that row's text covers. Off them -- past a short line's end, under my last
  # line in a taller box -- my claim is loose (Widget.yieldsPointerAt; what holds my whole box
  # instead: StringWdgt._holdsMyWholeBox).
  yieldsPointerAt: (aPoint) ->
    return false if @_holdsMyWholeBox()
    contentHeight = @reflowText()
    if @fittingSpec == FittingSpecText.FIT_BOX_TO_TEXT
      contentHeight = @wrappedLines.length * @linePitch @originallySetFontSize
    pitch = @linePitch @fittingFontSize
    return false unless pitch > 0
    row = Math.floor (aPoint.y - @top() - @_textVerticalPosition contentHeight) / pitch
    return true unless row >= 0 and row < @wrappedLines.length
    width = Math.ceil @measureText @wrappedLines[row]
    left = @left() + @_textHorizontalPosition width
    not (aPoint.x >= left and aPoint.x < left + width)
```

Write the comparisons spelled out as above. A chained comparison on a property (`top <= aPoint.y < bottom`) makes
the compiler hoist a temporary, which the syntax gate watches for.

### 4.5 Icons — `IconAppearance`, `IconWdgt`, the two button bases

`src/icons/IconAppearance.coffee`, in its `#: geometry` category, after `widthWithoutSpacing`:

```coffee
  # MY PICTURE'S SILHOUETTE, where it is far from filling its square: closed polygons in my own
  # specification units (the units paintFunction draws in), a point inside ANY of them being on
  # the picture. Undefined -- the default, and what most faces want -- is the whole fitted square
  # (calculateRectangleOfIcon). A face declares it when most of its square is empty and what it
  # draws is one plain figure (the eight arrows, whose paint fills this same polygon). A rough
  # hull is right: this says where a press MEANS the picture, it is not a test of its ink.
  pictureOutlines: undefined

  # IS THIS POINT ON MY PICTURE? aPoint is in my widget's plane. Not shapeContainsPoint: that is
  # my widget's SHAPE, its whole box (a chrome button wears me and is a target first: ruling G3);
  # this is the picture alone, which IconWdgt.yieldsPointerAt asks. The square my paint draws in,
  # and within it my declared outlines where I declare some, tested at the logical pixel's centre
  # carried into specification units by the mapping _paintColoredIcon paints through.
  pictureContainsPoint: (aPoint) ->
    square = @calculateRectangleOfIcon()
    return false unless square.containsPoint aPoint
    return true unless @pictureOutlines?
    x = (Math.floor(aPoint.x) + 0.5 - square.left()) * @specificationSize.width() / square.width()
    y = (Math.floor(aPoint.y) + 0.5 - square.top()) * @specificationSize.height() / square.height()
    for outline in @pictureOutlines
      return true if IconAppearance.outlineContainsPoint outline, x, y
    false

  # Is (x, y) inside this closed polygon, an array of [x, y] corners? Even-odd, by the crossings of
  # a ray to the right. Asked of the CLASS: it needs only the corners.
  @outlineContainsPoint: (outline, x, y) ->
    inside = false
    previous = outline[outline.length - 1]
    for corner in outline
      if (corner[1] > y) isnt (previous[1] > y) and x < (previous[0] - corner[0]) * (y - corner[1]) / (previous[1] - corner[1]) + corner[0]
        inside = not inside
      previous = corner
    inside
```

and in its `#: path building` category, beside `oval`, `circle` and `arc`:

```coffee
  # a closed polygon through these [x, y] corners, as the current path
  _closedPolygon: (context, corners) ->
    context.beginPath()
    context.moveTo corners[0][0], corners[0][1]
    for corner in corners[1..]
      context.lineTo corner[0], corner[1]
    context.closePath()
```

`src/IconWdgt.coffee`, in a new `#: hit testing` category (place it before `#: geometry`):

```coffee
  # MY SUBSTANCE IS MY PICTURE: off it -- the bars a wide or tall box leaves beside the fitted
  # square, the empty corners of an arrow -- my claim is loose (Widget.yieldsPointerAt), so another
  # widget showing there takes the press. The picture's shape is my appearance's
  # (IconAppearance.pictureContainsPoint).
  yieldsPointerAt: (aPoint) ->
    not @appearance.pictureContainsPoint aPoint
```

`src/authoring/EditorContentPropertyChangerButtonWdgt.coffee` and `src/authoring/ExternalLinkButtonWdgt.coffee`,
each (neither file names a category, so no marker is needed):

```coffee
  # A CONTROL'S BOX IS ITS TARGET (ruling G3): I am an icon by class and a button by role, so no
  # part of my box is loose, whatever my picture leaves empty.
  yieldsPointerAt: (aPoint) -> false
```

The two bodies are identical to each other but each differs from the nearest definition up its chain
(`IconWdgt.yieldsPointerAt`), so the identical-override gate has nothing to say.

**The eight arrows** (`src/authoring-icons/Arrow{N,S,E,W,NE,NW,SE,SW}IconAppearance.coffee`) each declare
`pictureOutlines` (Appendix A) and fill their silhouette from it: in `paintFunction`, the FIRST subpath (from the
first `context.beginPath()` to the first `context.closePath()`, the one filled with `outlineColorString`) becomes

```coffee
    @_closedPolygon context, @pictureOutlines[0]
    context.fillStyle = outlineColorString
    context.fill()
```

The second subpath (the inner fill, `iconColorString`) stays as it is. One statement of the silhouette then serves
the paint and the hit test (§5.6 proves the pixels do not move on SWCanvas).

### 4.6 What does not change

- `catchesPointerAt`, `shapeContainsPoint`, `isPointerTargetAt`, every override of them, and every direct asker.
- Chrome buttons (`IconButtonWdgt` and its family): they are not `IconWdgt`s and never yield.
- An icon used as a button's FACE or a row's glyph: it is a child of the control, the control is its ancestor, so
  the icon keeps the press exactly as today.
- A desktop icon's glyph (`DesktopLinkWdgt._showsChildAsAPicture`): never a target at all.
- Serialization: no new field on any instance; `pictureOutlines` is class-level data.

### 4.7 The answers, in one table

| the point is… | another widget (not an ancestor) shows there | only the page or the widget's own container is there |
|---|---|---|
| on a text's line box | the text | the text |
| in a text's box, off its lines | **the other widget** | the text |
| anywhere in a text that has a fill, an item block, the caret, or no characters | the text | the text |
| on an icon's picture (its square, or its declared outline) | the icon | the icon |
| in an icon's box, off its picture | **the other widget** | the icon |
| anywhere in a button's box (either family) | the button | the button |

Only the two bold cells differ from today.

---

## 5. What the prototype measured (2026-12-15, at the header's SHAs)

The prototype is §4 in JavaScript patched onto a built page (`hit-rule-reference.js`). Numbers are from this
machine (Apple M4 Max, Chrome for Testing 127 headless, SWCanvas unless said).

### 5.1 Picks, today and under the rule (`measure-reference.js`, same answers on SWCanvas and native)

| place | today | the rule |
|---|---|---|
| on a paragraph's first line | the text | the text |
| past the end of its last line, a rectangle showing beneath | the text | **the rectangle** |
| in the paragraph's box, only the desktop beneath | the text | the text |
| on an arrow's shaft | the arrow | the arrow |
| in the arrow's empty corner, a box showing beneath | the arrow | **the box** |
| in the arrow's other empty corner, only the desktop beneath | the arrow | the arrow |
| in a button's box, off its mark (`BoldButtonWdgt`) | the button | the button |
| on the bare desktop | the desktop | the desktop |

### 5.2 The whole suite with the rule answering (612 tests, dpr 1, the virtual clock)

| run | result |
|---|---|
| mouse, events drive | 612 / 612 passed, 0 gate violations |
| finger (`--pointer=finger`) | 595 / 595 passed |
| script drive (`--drive=script`) | 612 / 612 passed |
| the capstone layout audit (`capstone-gate.js`) | 0 careless end-of-cycle pushes, 0 layout schedules during paint, 612 tests |

The fourth row matters because `yieldsPointerAt` calls `@reflowText()` inside a hit test: no layout is scheduled by it.

⚠ The prototype's members were hidden from enumeration. With them enumerable, 11 tests failed, every one in the
inspector churn set, because their pictures list a class's members (§7.3).

### 5.3 How many picks move (mouse run, an observer logging every hit test)

4,302 presses and 1,802,329 hit tests; 3,112 hit tests (0.17 %) answer another widget, in 114 tests.

| what moves | tests | what it is |
|---|---|---|
| hover: `StringWdgt` to `BoxWdgt` | 108 | a window bar's title over the bar's backdrop (see §8 R2) |
| hover: `TextWdgt` to `BoxWdgt` | 3 | the same, a multi-line title |
| **press and release: `StringWdgt` to `BoxWdgt`** | **1** | `SystemTest_macroCollapsedDockIsAnEdgeSliver`, in a window bar; the test passes |
| hover and release: `MapPinIconWdgt` to `SimpleUSAMapIconWdgt` | 1 | a pin stretched non-square over a map, off its fitted square |
| hover: `SimpleTextWdgt` to `SimpleTextWdgt` | 1 | one text over another |
| hover: `TextWdgt` to `CanvasGlassTopWdgt` | 1 | a text box floating over a drawing |

### 5.4 Cost (µs per hit test, 4,000 calls, an almost empty desktop)

Today 0.2 to 2.6; under the rule 0.2 to 3.7 (the highest: a point on a wrapped text's first line, 1.0 to 3.7). A
pointer move asks a handful of hit tests. Not a concern.

### 5.5 The picture shapes (`picture-oracle.js`, `icon-shape-census.js`)

- All 95 icon classes at six box sizes on SWCanvas: no painted pixel outside `pictureContainsPoint`.
- The declared arrow outlines cover 43 % of a square box (N, S, E, W) and 54 % (the diagonals).
- On native the default-square icons have none outside; the arrows have antialiasing-fringe pixels outside, each one
  pixel off the outline.
- At dpr 2 an edge device pixel can be painted while its logical pixel's centre is off the outline (9,433 of
  1,969,700 on SWCanvas), every one beside a logical pixel that is on it. Hence the one-pixel tolerance of U3's
  oracle test.

### 5.6 One statement of an arrow's silhouette (`oneshape-ab.js`, `hit-rule-oneshape-plant.js`)

Each arrow painted twice, by its own path commands and with its outer polygon filled from `pictureOutlines[0]`, at
eight box sizes from 16 to 300:

- SWCanvas, dpr 1 and dpr 2: **identical, every arrow at every size**. The whole suite under that plant: 612 / 612
  at dpr 1 and 612 / 612 at dpr 2.
- Native: 10 pixels differ in all at dpr 1 and 23 at dpr 2, at most 4 per arrow, every one an antialiasing pixel
  on an edge: the four diagonal arrows at 137 px and above, and one pixel of `ArrowW` at 61 px at dpr 2 (each path
  holds one near-straight bezier, which becomes a straight side). No reference is native.

### 5.7 The exact source, dry-run (applied, built, gated, run, reverted)

§4's CoffeeScript for U1, U2 and U3 was applied to the source tree, then reverted (`dry-run-source.patch` keeps it).

- **Every static gate passes** (`fg build`: `0 violations`). One gate objected on the first attempt and shaped §4:
  call separation's rule [U] refuses a public method that only `@`-self calls ask, so the polygon helper is
  private (`_closedPolygon`).
- **The suite: 601 of 612 pass, in both drives.** The 11 that fail are member-list pictures, every one in the
  inspector churn set, each differing in a band of list rows (looked at: a member list one row down, the new member
  above it). They are named in §7.3. The paint audit and the dpr-2 rider pass.
- **U2's draft test passes** on that build: mouse, finger, dpr 2, and with a follower (no `WORLD_INVENTORY_` line).
- All eight outlines of Appendix A equal their file's first subpath (checked by a script).

Not dry-run: U3's two tests, the docs, the gauntlet's other legs.

---

## 6. The units

Each unit: edit, build and gate, expected result, what to do if not. Before each, `fg status`.

### U0 — orient and baseline (no change)

1. §0.5 items 1 and 2.
2. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` in the background; expect
   `PRESUITE EXIT=0`. This is the baseline: if it is red before any edit, stop and report.
3. (scratch) `cd Fizzygum-tests && node .scratch/hit-shapes/measure-reference.js sw`: the table of §5.1 must come
   back as printed there. A different answer means the tree moved under the design: stop and report.

### U1 — the question and the rule, nobody yielding (behaviour-neutral)

Edits:

1. `Widget.coffee`: add `yieldsPointerAt` (§4.1) after `catchesPointerAt`, before the `#: drawing` marker that
   follows it.
2. `ActivePointerWdgt.coffee`: replace `topWdgtUnderPointer` and its comment (§4.2). Keep the inner comment about
   plane mapping.
3. `MacroToolkit.coffee`: replace `_topWdgtAtScreenPoint`'s body and comment (§4.3).
4. `buildSystem/check-complexity-ratchets.js`: `Widget` holds exactly its ceiling of methods (420), so raise
   `METHOD_CEILINGS.Widget` to 421 and append the reason to the comment block above the line, in that block's own
   form: `Raised 420 -> 421 on <today> under the owner's standing ruling of 2026-11-16 (the right shape over the
   count): yieldsPointerAt, the one question the hand asks of a pointer target whose box is not all substance.`
   (If the gate prints another count, use the count it prints: the ceiling is "as many as there are".)
5. `src/macros/MACRO-PATTERNS.md`, near line 3182: the sentence saying `topWdgtUnderPointer` "keeps only widgets that
   answer `isPointerTargetAt`" gains the second half of the rule in one clause.

Gate: `fg presuite`.

Expected: green, or failing ONLY in tests among the eleven of §7.3 (member-list pictures: `Widget` gained a
member). With nobody yielding the rule is today's, so no other picture and no pick can change.

- A `METHOD_COUNT_ABOVE_CEILING` line: step 4 was missed or the count differs.
- A failure outside those eleven: stop and report. Do not adjust the rule to make a test pass.

### U2 — a text yields off its lines

Edits:

1. `StringWdgt.coffee`: add `yieldsPointerAt` and `_holdsMyWholeBox` (§4.4) after `catchesPointerAt`, before the
   `#: printing` marker.
2. `TextWdgt.coffee`: add a `#: hit testing` marker line and `yieldsPointerAt` (§4.4).
   ⚠ **The marker rule.** A `  #: <category>` line gives its category to EVERY member after it up to the next
   marker (`docs/architecture/method-categories.md`). So insert the new marker and method **immediately before an
   existing marker line** (for instance right before `  #: drawing`, `TextWdgt.coffee:466`), never in the middle of
   a category, or the methods after it silently change category.
3. Update the comment above `StringWdgt.catchesPointerAt` with one sentence pointing at `yieldsPointerAt` (the box
   takes the pointer; off the line the claim is loose), and the "97% ink-free" paragraph above
   `Widget.catchesPointerAt` the same way. Do not weaken either: they stay true.

New test `SystemTest_macroTextYieldsOffItsLines` (use the `/author-macro-test` skill in `Fizzygum-tests`; the model
for the two files is `tests/SystemTest_macroRoundedBoxCornerClickThrough/`). It takes no screenshot: values only.
Draft of the macro (verify every name against the toolkit and the classes before trusting it):

```coffee
theTest_InputEvents_Macro = ->
  # A text's SUBSTANCE is its lines. Off them, inside its box, its claim on the pointer is loose
  # (Widget.yieldsPointerAt): another widget showing there takes the press, while over the bare desktop
  # the text still does (ActivePointerWdgt.topWdgtUnderPointer). A text with a fill holds its whole box.
  words = "A paragraph whose last line stops short: press past its end, where the rectangle shows."
  textOver = (left, top, backdropColor) ->
    if backdropColor?
      backdrop = new RectangleWdgt (new Point 300, 110), backdropColor
      backdrop.moveTo new Point left + 120, top + 20
      world.add backdrop
    text = new SimpleTextWdgt words
    world.add text
    text.moveTo new Point left, top
    text.setExtent new Point 380, 60
    [text, backdrop]
  [text, backdrop] = textOver 500, 130, Color.create 205, 95, 80
  [lone] = textOver 500, 330
  [filled, filledBackdrop] = textOver 500, 530, Color.create 90, 160, 110
  filled.setBackgroundColor Color.create 240, 240, 200
  yield "waitNoInputsOngoing"
  # a point past the end of a text's last line, on that line's height
  pastLastLine = (t) ->
    t.reflowText()
    pitch = t.linePitch t.fittingFontSize
    new Point t.right() - 20, t.top() + (t.wrappedLines.length - 1) * pitch + Math.floor pitch / 2
  onFirstLine = new Point text.left() + 20, text.top() + Math.floor (text.linePitch text.fittingFontSize) / 2
  # THE PREMISES, or the answers below prove nothing
  @assertValuesEqual "the text wraps", true, text.wrappedLines.length > 1
  @assertValuesEqual "the point is in the text's box", true, text.boundingBox().containsPoint pastLastLine text
  @assertValuesEqual "the point is over the backdrop", true, backdrop.boundingBox().containsPoint pastLastLine text
  @assertValuesEqual "the text's claim there is loose", true, text.yieldsPointerAt pastLastLine text
  @assertValuesEqual "the text's claim on its first line is firm", false, text.yieldsPointerAt onFirstLine
  @assertValuesEqual "the lone text's point is in its box", true, lone.boundingBox().containsPoint pastLastLine lone
  @assertValuesEqual "the lone text's claim there is loose", true, lone.yieldsPointerAt pastLastLine lone
  @assertValuesEqual "the filled text has a fill", true, filled.backgroundColor?
  @assertValuesEqual "the filled text's point is over its backdrop", true, filledBackdrop.boundingBox().containsPoint pastLastLine filled
  # THE ANSWERS
  @assertValuesEqual "on a line: the text", text, world.hand.topWdgtUnderPointer onFirstLine
  @assertValuesEqual "past the last line's end, the backdrop showing: the backdrop", backdrop, world.hand.topWdgtUnderPointer pastLastLine text
  @assertValuesEqual "past the last line's end over the bare desktop: the text", lone, world.hand.topWdgtUnderPointer pastLastLine lone
  @assertValuesEqual "a filled text holds its whole box", filled, world.hand.topWdgtUnderPointer pastLastLine filled
  # A REAL PRESS AGREES. Last, because a click raises what it lands on: after it the backdrop is in front.
  @pressMustLandOn lone
  @moveToAndClick_InputEvents pastLastLine lone
  yield "waitNoInputsOngoing"
  world.stopEditing()
  @pressMustLandOn backdrop
  @moveToAndClick_InputEvents pastLastLine text
  yield "waitNoInputsOngoing"
```

Add to it, in the same style, each with its premise asserted first:

- **the caret** (before the real presses): put the caret in `text` (`text.edit()`; premise
  `world.caret?.target is text`), assert the point past the last line answers the text, then `world.stopEditing()`
  and assert it answers the backdrop again;
- **a one-line `StringWdgt`** in a box wider and taller than its line, over a backdrop: on the line, the string;
  beside the line and under it, the backdrop;
- **a text with no characters** over a backdrop: the text.

⚠ A left click RAISES the widget it lands on (`Widget.pressBegan`), and a click on a text may put the caret in it:
every direct `topWdgtUnderPointer` assertion therefore comes before the first real press, as in the draft. The four metadata
fields (`intent`, `scenario`, `assertions`, `provenance`) are mandatory; tags `macro`, `hit-test`.

Gate: `fg presuite`; then the test alone on both pointers and with a follower (§7.2).

Expected: green apart from the eleven of §7.3. `SystemTest_macroCollapsedDockIsAnEdgeSliver` passes with its press
on the bar's backdrop (§5.3). A failure elsewhere: `fg diffpage <test>`, LOOK at the picture, and report
what moved and why before changing anything. The likely real cause is a hover highlight or tooltip on a text over a
non-ancestor (§8 R2), which is a product question for the owner, not a bug to patch round.

### U3 — an icon yields off its picture

Edits:

1. `IconAppearance.coffee`: `pictureOutlines`, `pictureContainsPoint`, `@outlineContainsPoint`, `_closedPolygon` (§4.5).
   Mind the marker rule: add each inside the category §4.5 names, not across a marker.
2. `IconWdgt.coffee`: `#: hit testing` and `yieldsPointerAt`, placed before the `#: geometry` marker.
3. The two button bases: `yieldsPointerAt: (aPoint) -> false` with its comment.
4. The eight arrow appearances: add `pictureOutlines` (Appendix A) after `specificationSize`, and make the first
   subpath `@_closedPolygon context, @pictureOutlines[0]`. **For each file, check Appendix A's corners against the
   file's own first subpath before deleting it**: they are the end points of its `moveTo`, `lineTo` and
   `bezierCurveTo` commands in order (a bezier contributes its LAST pair), without the closing repeat of the first
   point. A mismatch means the paint changed since this plan: derive the corners from the file, and say so.
5. `widget-authoring-guidelines.md` gets its icon note in U4.

New tests:

- `SystemTest_macroIconYieldsOffItsPicture` (values only), each premise asserted first:
  an `ArrowNEIconWdgt` 260 × 260 over a `RectangleWdgt` lying inside its box: at 45 % across and 60 % down (the
  shaft) the arrow; at 50 % across and 88 % down (an empty corner) the rectangle; a second arrow over the bare
  desktop, same empty corner: the arrow. An icon that declares no outline, stretched non-square (for instance a
  `HeartIconWdgt` 300 × 100 over a rectangle): in the bar beside the fitted square the rectangle; inside the square,
  off the ink, the heart. A `BoldButtonWdgt` over a rectangle: its box's corner answers the button. Real presses
  with `@pressMustLandOn` for the arrow's corner and the button.
- `SystemTest_macroIconPictureHoldsItsInk` (values only): **the picture oracle as a standing test.** For every class
  whose prototype is an `IconWdgt` and whose appearance declares `pictureOutlines` (enumerate with
  `allClassFunctions()`; premise: at least eight), at box sizes 24, 61 and 137 × 251: add the widget, settle, paint it
  into a scratch as `picture-oracle.js` does —

  ```coffee
  k = ceilPixelRatio
  box = w.boundingBox()
  canvas = HTMLCanvasElement.createOfPhysicalDimensions new Point box.width() * k, box.height() * k
  context = canvas.getContext "2d"
  context.translate -box.left() * k, -box.top() * k
  w.paintIntoAreaOrBlitFromBackBuffer context, box
  data = (context.getImageData 0, 0, box.width() * k, box.height() * k).data
  ```

  — and count the painted device pixels (alpha above 0) whose logical pixel
  `(box.left() + Math.floor(px / k), box.top() + Math.floor(py / k))` is off `w.appearance.pictureContainsPoint` AND
  has none of its eight neighbours on it. Assert that count is 0 and that the painted count is above 0, per class.
  Destroy each widget. It guards a future icon that declares an outline its paint does not keep to.

Gate: `fg presuite`; the new tests alone at dpr 1 and dpr 2
(`node scripts/run-macro-test-headless.js SystemTest_macroIconPictureHoldsItsInk --dpr=2`), both pointers, with a
follower (§7.2).

Expected: green apart from the eleven of §7.3, **and no picture of an arrow moves** (§5.6). If one does,
`fg diffpage` it and LOOK: a moved arrow edge means a corner in Appendix A was mistyped or a subpath other than the
first was replaced.

Then, with U1 to U3 in and every other test green: the ONE recapture of §7.3, and `fg presuite` again, all green.

⚠ From U1 on, do not run the scratch probes that install `hit-rule-reference.js` (`measure-reference.js`,
`picture-oracle.js`, `oneshape-ab.js`, the plants): they patch the very members the source now defines. They are
evidence about the tree BEFORE this plan; the tests above replace them.

### U4 — the docs, then close

1. `docs/architecture/widget-authoring-guidelines.md` §5: the heading sentence says FOUR members; the table gains

   `| "part of my box is empty: let a press there reach another widget showing through" | yieldsPointerAt: (aPoint) -> … | your **Widget** |`

   and the list a bullet for `Widget.yieldsPointerAt` (what it is asked, the default, the three answerers, and that
   the rule lives in `ActivePointerWdgt.topWdgtUnderPointer`); the `shapeContainsPoint` bullet gains a clause that an
   icon's PICTURE is a separate answer (`IconAppearance.pictureContainsPoint`, `pictureOutlines`) and why it is not
   the shape (ruling G3); the "97% ink-free" warning gains one sentence: off its lines a text's claim is loose.
   Present tense, no history.
2. `docs/BACKLOG.md`, section `plans/hit-shapes-plan.md`: remove the units line; the two deferred items stay.
3. Close the arc with the `/close-arc` skill: `fg gauntlet` in the background (about 50 min), then the end-of-arc
   review, then `git mv docs/plans/hit-shapes-plan.md docs/archive/` with a status stamp and its `archive/INDEX.md`
   line, then the proposed commit messages for the owner. No commit without the owner's word.

---

## 7. Verification protocol

### 7.1 Commands

| when | command | expect |
|---|---|---|
| after every unit | `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-run.log 2>&1` (background, 5 to 7 min) | `PRESUITE EXIT=0` in `/tmp/fg-presuite.verdict`; before §7.3's recapture, `EXIT=1` is the expected state when `static`, `paint` and `fracplane` PASS and the `dpr1` and `script` legs fail only in §7.3's eleven (read the `failed tests (N): [...]` line of each leg in the log) |
| a quick look at the finger | `cd Fizzygum-tests && node scripts/run-all-headless.js --pointer=finger` (after a build) | `failed: 0` |
| closing | `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1` (background) | `GAUNTLET EXIT=0`, every leg PASS |
| before editing tests | `/Users/davidedellacasa/code/Fizzygum-all/fg lint` | clean |

Read a verdict with `cat /tmp/fg-<cmd>.verdict`, at most every five minutes while it says RUNNING.

### 7.2 A new test's proof

For each new test `T`, after a build, from `Fizzygum-tests/`:

1. `node scripts/run-macro-test-headless.js SystemTest_T` and again with `--pointer=finger`, and `--dpr=2`: TEST PASSED.
2. **It must be seen failing.** Temporarily make the member it tests answer the default (`yieldsPointerAt` returning
   false in the class under test), rebuild, run: TEST FAILED on the bold assertions and not on a premise. Restore,
   rebuild, run: TEST PASSED. A test never seen failing is a hypothesis.
3. **The follower.** `node scripts/run-sequence-headless.js SystemTest_T SystemTest_macroRoundedBoxCornerClickThrough`
   and again with `--pointer=finger`: both pass and the log holds no `WORLD_INVENTORY_` line. A test cannot show its
   own leak when run alone.

### 7.3 Member-list pictures (the inspector churn set)

A class that gains a member moves the pictures of tests that show an inspector's member list: the rows below the
new member sit one row lower. Those tests are listed in `Fizzygum-tests/scripts/inspector-churn-set.json` (24). The
dry run (§5.7) measured which ones this plan moves, all units in: **eleven**,

`macroAddEditSaveRenameRemoveProperty`, `macroDuplicatedInspectorDrivesCopiedTargetOnly`,
`macroDuplicatedInspectorsCloseIndependently`, `macroInspectorCodePaneRunsAgainstItsSubject`,
`macroInspectorRejectsDrops`, `macroInspectorResizingOKEvenWhenTakenApart`, `macroInspectorScrollbarUnplugged`,
`macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways`, `macroMultilineTextInputScrollsWell`,
`macroPickingUpPartsFromInspector`, `macroWrappingTextFieldResizesOK` (each `SystemTest_…`).

The rule:

- after U1 and after U2, a failure set that is a SUBSET of those eleven is the expected state: carry on. Open one
  with `fg diffpage <test>` the first time and confirm the difference is rows of a member list.
- after U3, recapture ONCE: `fg recapture-inspector` in the background (the build must be fresh; it recaptures the
  mouse and the finger references through the gated recapture and prints COMPLETE or INCOMPLETE). The owner's
  standing word covers this benign recapture; name it in the close's summary.
- a failure OUTSIDE those eleven, at any point: never recapture. §0.5 item 7.

### 7.4 The static gates this change meets

| gate | what it wants here |
|---|---|
| complexity ratchets, method count | `Widget` at its ceiling: raise by one with the dated reason (U1 step 4) |
| method categories | every method of a class that names categories stands under a marker; mind the marker rule (U2 step 2) |
| identical-override | the two button bases' body differs from `IconWdgt`'s: nothing to do |
| dead-method, unresolved-sends | every new member is called in the unit that adds it: `_closedPolygon` and `pictureOutlines` land together with the arrows (U3) |
| call separation, rule [U] | a public method only `@`-self calls ask is refused (`U_QUERY_SELF_ONLY`, a baseline of 97 that must not rise): the polygon helper is private, `_closedPolygon`. `oval`, `circle` and `arc` beside it are public because the baseline holds them |
| call arguments | `_closedPolygon` is a name of its own on purpose: `PaintTool.polygon` exists with another signature |
| the syntax gate | spell comparisons out (§4.4) |
| comment stinks | present-tense comments, no narration |

If a gate not listed here fires, read its section in `docs/architecture/lint-and-static-checks.md` (§3b: an invariant
is fixed at its cause, a convention is met, a budget may be raised with a dated reason) before changing any shape.

---

## 8. Risks

- **R1 — a hit test that schedules layout.** `yieldsPointerAt` runs `@reflowText()` at event time and from
  `reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`. Measured clean (§5.2, capstone row). The
  gauntlet's `capstone` leg re-proves it on the real source; a `careless push` or `paint-time schedule` naming a text
  widget is this risk: stop and report.
- **R2 — a window bar's title.** A bar's title (`StringWdgt` or `TextWdgt`, built by
  `FrameBarWdgt._buildTitleNoSettle`) and its backdrop (`@titlebarBackground`, a `BoxWdgt`) are SIBLINGS, and the
  bar itself catches nothing. So beside the title's letters the pick becomes the backdrop where today it is the
  title. Both hand the press up to the same bar; the suite is green on all four runs with it. It is listed for the
  owner (§9 D6) because it is the one place the rule reaches chrome.
- **R3 — hover.** The mouse-over set changes where a pick does: moving from a text's line to its empty part over
  another widget now leaves the text and enters the other widget. 113 tests see it in window bars, none fails. A
  hover highlight or a tooltip on a text or icon that sits over a non-ancestor could show it to a person.
- **R4 — an outline that drifts from its paint.** Removed for the arrows by painting from the outline; guarded for
  any later icon by `SystemTest_macroIconPictureHoldsItsInk`.
- **R5 — a stretched icon.** An icon that declares no outline yields in the bars a non-square box leaves beside its
  fitted square (the map pin of §5.3). That is the rule working; it surprises only if one expects the whole box.
- **R6 — member-list churn** on every unit that adds a member (§7.3).
- **R7 — the finger.** No reach is added (§9 D2): a fingertip aimed at small text that lies over another widget
  must land on the line box. Filed (BACKLOG detail).

---

## 9. Decisions for the owner (the author's defaults are what §4 builds)

| | decision | default | if overruled |
|---|---|---|---|
| D1 | the names `yieldsPointerAt`, `pictureContainsPoint`, `pictureOutlines`, `_holdsMyWholeBox`, `_closedPolygon` | as written | a rename before U1, nothing else moves |
| D2 | a reach round thin shapes for a finger | none in v1 | a design of its own (BACKLOG detail) |
| D3 | what holds a text's whole box | a fill, an item block, the caret, no characters. NOT "being selected" | adding "selected" brings the complaint back after the first click on the text |
| D4 | which icons declare an outline | the eight arrows; every other icon is its fitted square | one `pictureOutlines` line per further icon, the oracle test covers it |
| D5 | the arrows paint their silhouette from the outline | yes (SWCanvas identical; native moves at most 4 edge pixels per arrow: §5.6) | keep the paint's own path and rely on the oracle test alone |
| D6 | a window bar's title yields to the bar's backdrop | accepted | the bar's title holds its whole box: a small follow-up |
| D7 | reaching a widget that is wholly covered | not in this plan | an "under the pointer" list (BACKLOG detail) |

---

## 10. Rejected — do not re-attempt

1. **Narrowing `catchesPointerAt` or `shapeContainsPoint` to the lines or the picture.** A point outside a shape
   falls to the bare page too: text over the desktop would be pressable only on its lines, a label in a row only on
   its letters' line, and an `IconAppearance.shapeContainsPoint` would reach the chrome buttons that wear it
   (ruling G3). The appearance-less-default flip of the same kind regressed about 70 tests
   (`docs/archive/container-regularization-plan.md` §5.6).
2. **Asking the painter (an ink test) at run time.** Measured on four engines: 4 to 44 µs per pixel test, fine in
   itself; but it needs a long-lived scratch flagged `willReadFrequently` (Safari native 12 to 32 µs with it, about
   175 without), and on native Chrome one GPU-held text buffer drawn into the scratch costs about 290 µs and leaves
   that scratch slow for every later read. It also makes a hollow shape (a heart's outline is 12 % ink, its
   silhouette 53 %) unpressable in its middle, and reaches every button that is an icon. Kept offline only, as the
   oracle.
3. **Size-dependent tiers** (box when small, line boxes when medium, ink when large; the brief's own idea). No editor
   surveyed does it; it gives one widget three behaviours that change as it is resized; and the relative rule makes
   it unnecessary: a small text over nothing is already its whole box.
4. **A reach (tolerance) round the substance.** For small text a geometric reach wide enough to help a finger is
   taller than a line: a long line's reach covers the empty part of the short line under it, which is the case the
   brief starts from. And ruling G1 wants one geometry for both pointers. Deferred with the analysis.
5. **`isPointInPath`.** Present on both backends and unused in `src`; it needs the path rebuilt on a context for
   every test and answers in device space. An array of corners and twelve lines of arithmetic are smaller.
6. **Deriving an outline by running the paint against a recording context.** Used by the prototype to READ the
   arrows' corners once. As a mechanism it depends on "the first subpath is the silhouette", true of the arrows and
   of little else.
7. **Letting the loose widget refuse the point.** The walk asks children first and never returns to a widget it
   passed, so a refusal cannot be conditional on what lies behind. The comparison has to be in the hand.
8. **A "pointer-through unless selected" mode.** It answers the complaint only before the first click.

---

## 11. References

- `docs/architecture/widget-authoring-guidelines.md` §5 — the hit-test members (updated by U4).
- `docs/architecture/method-categories.md` — the `#:` marker.
- `docs/architecture/lint-and-static-checks.md` §3, §3b — the gates and how a finding is answered.
- `docs/archive/container-regularization-plan.md` §5.6 — the case law of §2.
- `src/macros/CLAUDE.md`, `Fizzygum-tests/.claude/skills/author-macro-test/` — writing a macro test.
- `Fizzygum-tests/DETERMINISM.md` — before touching `ActivePointerWdgt`.
- `docs/BACKLOG.md`, "Pointer hit-test rework 2026-08-21 — residue": the speech bubble's tail strip over-claims in
  `BubblyAppearance.shapeContainsPoint`. That is a FIRM shape to correct, not a loose claim; it stays where it is
  filed.
- The author's memory note `hit-shapes-brainstorm.md` (the investigation's numbers and dead ends).
- (scratch) `Fizzygum-tests/.scratch/hit-shapes/`: `hit-rule-reference.js`, `hit-rule-plant.js`,
  `hit-rule-oneshape-plant.js`, `measure-reference.js`, `picture-oracle.js`, `oneshape-ab.js`,
  `icon-shape-census.js`, `plan-tryout.html`.

---

## BACKLOG detail

### A finger gets no reach beyond a small text's lines or a thin picture

Under this plan a press takes a text over another widget only on its line boxes, and an icon only on its picture.
A mouse lands there easily. A fingertip aimed at 12 px text can land a few pixels off the line and press the widget
beneath instead. A reach round the substance was designed and dropped for v1 (§10.4): at the size that helps a
finger it covers the empty part of a neighbouring short line. What a design would need: a measurement by finger of
how often the miss happens on real slides, and a rule that prefers the exact hit and widens only when the exact
point hits nothing better (the order Inkscape uses). Ruling G1 (one geometry for both pointers) applies.

### No way to reach a widget wholly covered by another

A press takes the frontmost widget at the point. A widget entirely under another's substance cannot be pressed
without moving the one above. Other editors offer a way through (a "select under" modifier, a list of what lies
under the pointer). Here it would be a row of the context menu listing each widget under the pointer, front to
back, the hierarchy menu's sibling. Independent of this plan; noted because the investigation surveyed it.

---

## Appendix A — the eight arrows' outlines

Class-level, after `specificationSize`, in specification units (100 × 100). One polygon each, under the comment
line `# my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first`.

```coffee
# ArrowNIconAppearance
  pictureOutlines: [[[1.5, 50.94], [20.65, 70.08], [36.85, 53.89], [36.85, 98.5], [63.14, 98.5], [63.14, 53.89], [79.35, 70.09], [98.5, 50.94], [50, 2.5]]]
# ArrowSIconAppearance
  pictureOutlines: [[[98.5, 50.06], [79.35, 30.92], [63.15, 47.11], [63.15, 2.5], [36.86, 2.5], [36.86, 47.11], [20.65, 30.91], [1.5, 50.06], [50, 98.5]]]
# ArrowEIconAppearance
  pictureOutlines: [[[49.56, 2], [30.42, 21.15], [46.61, 37.35], [2, 37.35], [2, 63.64], [46.61, 63.64], [30.41, 79.85], [49.56, 99], [98, 50.5]]]
# ArrowWIconAppearance
  pictureOutlines: [[[49.44, 99], [68.58, 79.85], [52.39, 63.65], [97, 63.65], [97, 37.36], [52.39, 37.36], [68.59, 21.15], [49.44, 2], [1, 50.5]]]
# ArrowNEIconAppearance
  pictureOutlines: [[[16.12, 7.13], [16.26, 37.43], [41.89, 37.54], [6.73, 72.7], [27.62, 93.59], [62.78, 58.43], [62.89, 84.08], [93.2, 84.2], [92.84, 7.49]]]
# ArrowNWIconAppearance
  pictureOutlines: [[[6.63, 83.38], [36.93, 83.24], [37.04, 57.61], [72.2, 92.77], [93.09, 71.88], [57.93, 36.72], [83.58, 36.61], [83.7, 6.3], [6.99, 6.66]]]
# ArrowSEIconAppearance
  pictureOutlines: [[[93.37, 16.62], [63.07, 16.76], [62.96, 42.39], [27.8, 7.23], [6.91, 28.12], [42.07, 63.28], [16.42, 63.39], [16.3, 93.7], [93.01, 93.34]]]
# ArrowSWIconAppearance
  pictureOutlines: [[[83.88, 92.87], [83.74, 62.57], [58.11, 62.46], [93.27, 27.3], [72.38, 6.41], [37.22, 41.57], [37.11, 15.92], [6.8, 15.8], [7.16, 92.51]]]
```

Each was read from the file's first subpath on 2026-12-15 and checked against it again by a script (the end points
of its `moveTo`, `lineTo` and `bezierCurveTo` commands, the closing repeat dropped): all eight match. U3 step 4
re-checks each against its file before use.

---

## Appendix B — start prompt for a fresh session

```
Execute the plan Fizzygum/docs/plans/hit-shapes-plan.md, cold.

1. Read /Users/davidedellacasa/code/Fizzygum-all/CLAUDE.md, then the plan WHOLE (§0.3 twice), then
   Fizzygum/docs/architecture/widget-authoring-guidelines.md §5.
2. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. All three repos clean, build FRESH. If the SHAs differ
   from the plan's header, re-grep each citation of a unit before doing it.
3. Do U0, U1, U2, U3, U4 in order, each to its own gate (plan §6, §7). Use the execute-plan-tier skill's protocol.
   Edit only what plan §0.5 item 4 allows. One long run at a time, in the background, never polled in a loop.
4. Do not change the rule to make a test pass. Stop and report on anything the plan does not predict (§0.5 item 7).
5. Run straight through. Never commit or push without my word: say in one line when each unit's gate is green
   (and name any recapture done), and at the end give me one review and the proposed commit messages, one per repo.
6. The owner's defaults in plan §9 stand unless I say otherwise here: <none>.
```
