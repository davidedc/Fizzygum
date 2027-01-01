# Macro reuse patterns (the per-mechanic catalogue)

Worked patterns distilled from the macro tests — **what** framework behaviour each exercises,
**which verbs** drive it, the **test** that demonstrates it, and the **gotchas**. This is the detailed
reference; the lean router is `CLAUDE.md`, the authoring *workflow* is the `/author-macro-test` skill
(`../../../Fizzygum-tests/.claude/skills/author-macro-test/`), and the verb *signatures* are the
doc-comments in `MacroToolkit.coffee`. "No new verb" means the pattern is pure reuse of existing verbs.

The `file:line` refs below are HINTS, not addresses: a line number rots with the next edit to that file, while the
`Class.method` name beside it does not — grep the SYMBOL and trust that.

Conventions used below: `@x` = a MacroToolkit helper; `world.x` = the live world; a bare `…_InputEvents_Macro`
call is an L3 verb. Drive every USER input through the event queue (`_InputEvents` verbs); only fixture
construction and genuinely-blocked UI triggers (`hide()/show()`, `toggleSoftWrap()`) are called directly.
See `CLAUDE.md` for those rules.

⛔ **A direct call is written as CODE, never as a string handed to `world.evaluateString`.** A macro body IS
CoffeeScript: anything the string could say can be a statement instead, and the statement keeps a real binding
for the widget, is covered by the syntax gate, and carries a name a rename sweep can find. (`evaluateString` is the
evaluation alone: it tells no one, as every edit verb does — the person's run gesture tells the receiver.) A test may call
`world.evaluateString` only if the eval is genuinely its SUBJECT, and it says so by carrying the `evaluateString`
tag in its metadata — which is what the build's `check-macro-source-discipline` gate enforces, along with the harder
rule that `@evaluateString` (MacroToolkit's own, `@` bound to the toolkit) is always wrong. `fg status` counts the
tests; the gate counts the declarations. Neither number belongs in this sentence.

Byte-equality pairs (the no-op / round-trip idiom many entries below lean on) are ASSERTED IN-RUN, not just
claimed: every within-test "image_A is byte-identical to image_B" MUST call
`@assertScreenshotsIdentical "…_image_A", "…_image_B"` right after the later shot (full image names, earlier
first). The shared reference dataHash in the filenames is corroborating evidence, not the check — without the
assertion a recapture after a regression silently stores two different hashes and the claim evaporates.

---

## Steps: a test said in acts, each by gesture and by script

A test is written in STEPS, one per act a person makes: `step_Macro what, bodies` (the drive mode and its rules:
`CLAUDE.md`, "Drive mode"). The suite plays every test both ways — by gesture (`events`, the default) and by public
method (`--drive=script`) — against the SAME references, and a script run FAILS a test that queues a person's act
outside a kept gesture and outside every verb with a script body (`DRIVE_UNCONVERTED`, naming the act and the step it
came in or after). A step takes one of three shapes:

- **Both bodies** (`macroSpreadsheetLiteralEntry`): `events:` the act as a person makes it, `script:` the same act by
  the widgets' public methods, leaving the world the gesture leaves — a cell entered by `sheet.enterSource "A1", "42"`
  and the selection moved by `sheet.selectCell "A2"`, as the Enter that commits it moves it. A step hands on what it
  built: `[sheet] = step_Macro …`, each body ending `return [sheet]`.
- **A fixture no menu builds** (`macroLonelySliderTargetsWorldOnly`): a `script:` body alone, which both modes run, and
  `why:` saying so (`"a fixture: no menu or maker builds a bare slider of a chosen size"`).
- **A gesture that IS the subject** (`macroWindowMovesByItsStripAlone`): an `events:` body alone, kept in both modes,
  and `why:` naming the subject (`"the subject is what a drag that starts in a window's content means: no move of the
  window, which only the press's climb to what it may lift decides"`). Every act inside it counts as kept.

Prefer a verb to a step of your own: a click on a control or a row, a window dragged by its title or resized by its
grip, a wheel on a scroller, a drop, a string typed — the toolkit's verbs play each by script already (`CLAUDE.md`,
"Drive mode"), so a test that calls them needs no step for them. A step is for an act no verb states, or one whose
script is the subject's own method (`enterSource`). Its script body meets the four rules there: it leaves everything
visible the gesture leaves, the pointer rests where the hand would, an action runs in the queue behind the pointer's
arrival, and a press's ambient effects (pop-ups closed, an edit ended, a window made active) are reproduced — or the
step keeps its gesture and says why. A raw primitive (`@syntheticEventsMouseDown_InputEvents`, an event a test queues
itself) outside a step fails the script run: put it in a step whose `why:` names what the test reads mid-gesture.

Run a new test both ways before calling it done: `node scripts/run-macro-test-headless.js SystemTest_<name>
--drive=script` passes against the references its gesture captured (a capture refuses `--drive`).

## Text & caret

- **Caret placement by click** (`macroTextWdgtCaretPlacementByClick`): clicking inside an EDITABLE text places
  `world.caret` at the nearest slot (`StringWdgt.activated`, gated on `isTextEntryField`: editable, and in no
  view-mode content unless declared an input). A
  directly-built StringWdgt/TextWdgt has **`isEditable = false`** (`:50`) — set `txt.isEditable = true` first
  (the demo widgets do). Aim at a SLOT, never at a fraction of the box: `@clickOnTextSlot_InputEvents txt, slot`
  presses where the text's own `slotAt` picks exactly that slot (`textSlotScreenPoint`), so a font or wrap change
  cannot move the caret it places. Name the slot from the content (`txt.text.indexOf("amet,") + "amet,".length`)
  and assert it: `@assertValuesEqual "…", slot, world.caret.slot`. A click past the last line's end clamps after
  the last letter (aim right of `textSlotScreenPoint txt, txt.text.length`, declaring `@pressMustLandOn txt`).
  Size the widget so the wrapped text FITS (a cropped one opens the "edit:" prompt instead).
  ⚠ A fraction into text picks whichever glyph the FONT puts there — the redesign changes every font size.
- **Caret is alignment-INVARIANT and placement is alignment-AWARE** (`macroTextWdgtCaretPlacementUnderAlignments`): TWO
  complementary halves (the alignment-aware sibling of caret-placement-by-click above, which is LEFT-only), both turning on the
  per-line shift `_textHorizontalPosition` (`StringWdgt`, switched on `@horizontalAlignment` LEFT/CENTER/RIGHT).
  (1) **INVARIANCE:** once the caret is placed on a character, changing the alignment keeps it on the SAME character — it
  re-renders at its slot with the new shift (`TextWdgt.coffee:515`) and the menu-driven alignment change does NOT stop editing
  (clicking a menu item ABOUT the edited text is the carve-out at `ActivePointerWdgt.coffee:344-349`, so `world.caret` keeps its
  slot). So change alignment via the menu WITHOUT re-clicking and the caret follows the shifting line (image_1..3). (2)
  **AWARENESS:** the SAME fractional click lands on a DIFFERENT character once the line is shifted, because `slotAtSingleLineString`
  SUBTRACTS the shift before resolving the slot (`:791`) — re-click the same `[0.40,0.5]` under right vs the original left placement
  (image_4). Set alignment through the REAL context menu — for a `world.add`-ed widget in dev mode the morph menu is TOP-LEVEL (no
  hierarchy-menu step, `Widget.buildContextMenu`); items carry a leading glyph, which is part of the EXACT label
  (`"Align center"` / `"Align right"`): `@openMenuOf_InputEvents txt` → `menu = @getMostRecentlyOpenedMenu()` →
  `bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, "Align center")` (a TextWdgt's menu is taller
  than the world and its alignment rows lie past the fold: see "Reach a row in an OVER-TALL menu") →
  `@moveToItemOfMenuAndClick_InputEvents menu, "Align center"`. Build an editable multi-line TextWdgt (`\n` via `String.fromCharCode 10`)
  with DISTINCT per-line widths so the shift is obvious. GOTCHAS: `isEditable = true`; extent WIDE enough that the longest line
  FITS (else a click opens the "edit:" prompt, not an inline caret); settle (`yield "waitNoInputsOngoing"`) after each alignment
  change before the screenshot (the caret re-shows on the next paint via `gotoSlot`, blink frozen in playback). (Beware: TextWdgt
  has a SECOND, dead `@alignment`/`setAlignmentTo*` system unwired to any menu — drive `@horizontalAlignment` via the `Align *`
  items, not that.) No new verb.
- **The caret stays GLUED to its slot through re-layouts — alignment AND style** (`macroTextWdgtCaretKeepsCorrectAlignment`):
  the RE-LAYOUT sibling of the invariance entry above — there the alignment changes under a parked caret; here the TEXT moves
  under it: in a CENTER+MIDDLE aligned TextWdgt an Enter at the caret adds a line and re-centers the WHOLE block (everything
  shifts up half a line), Backspace re-joins and shifts it back, and an "Italic" flip changes the font metrics and re-wraps
  every line — the caret must ride its logical slot through all three (any stale-pixel caret would detach visibly).
  GEOMETRY-FAITHFUL FIXTURE TRICK (reusable): when a recording's count-based selection (here Shift+ArrowDown×13 +
  Shift+ArrowLeft×9) depends on the wrap layout, reproduce the recorded box EXACTLY — `HandleWdgt.nonFloatDragging` is
  grab-offset-PRESERVING (`HandleWdgt.coffee:212-220`, the new extent is computed from the pointer minus the within-handle
  grab point), so press the recorded FRACTION of the handle (`@pointAtFractionOf cornerHandle, [0.733,0.667]`) and release at
  the recorded destination, and the resulting extent matches the recording to the pixel. Also here: the "Font size…" item
  opens a `PromptWdgt` (capture it fresh via `@getMostRecentlyOpenedMenu()`) whose field is focused with the caret at the
  END — `@repeatSpecialKey_InputEvents "Shift+ArrowLeft", 2` selects the old 2-digit value, type the new one over it, then
  press its "OK" button, `@clickPromptButton_InputEvents prompt, "OK"` (the colour/transparency popup idiom). REP note: absorbs the style-axis sibling recording
  (italic+bold flips under a LEFT-aligned caret) — the italic beat is folded in on the harder centered fixture; bold is the
  same metrics-change rule. No new verb.
- **Caret at and BELOW the last row** (`macroTextWdgtPointingAtLastRow`): the last-row/below-text edge of
  caret-placement-by-click above. `TextWdgt.slotAt` (`:541`) scans wrapped rows by the click's y, then `slotAtRow`
  (`:521`) resolves WITHIN a row per-column (x past the row's end clamps after its last character) — but when the
  computed row is PAST the last wrapped line, the row-overflow guard returns `textPossiblyCroppedToFit.length`: the
  slot after the very last character of the WHOLE text, the x IGNORED. So a click in the background strip below the
  text at a small x produces the IDENTICAL caret (and reference dataHash) as a click far past the last row's end —
  capture both shots and the byte-equality IS the assertion. Fixture: the direct-build caret fixture
  (`isEditable = true`) PLUS `txt.fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.FLOAT` — a
  directly-built TextWdgt defaults to SCALEUP (`TextWdgt.coffee:52`), which would scale the text to fill the box
  and make the below-text strip an unpredictable font-search leftover; FLOAT keeps the natural font so the strip is a
  fixture constant. Author the row-targeting fracs from a first capture (rows ≈ extent/lineCount bands). No new verb.
- **Caret arrow-key navigation** (`macroCaretArrowKeyNavigation`): once `world.caret` is editing, `CaretWdgt.processKeyDown`
  (`:62-68`) maps Arrow* to `goLeft/goRight/goUp/goDown` (Left/Right step a slot, wrapping over the soft break;
  Up/Down keep the column, clamping at first/last line). Place the caret (same `isEditable=true` fixture), then
  `@syntheticEventsShortcutsAndSpecialKeys_InputEvents "ArrowUp"` / `@repeatSpecialKey_InputEvents "ArrowDown", n`.
- **Shift-click extends a selection** (`macroShiftClickExtendsSelection`): a plain click drops a FIXED anchor caret;
  each `@shiftClickOnTextSlot_InputEvents txt, slot` grows the selection from the anchor to that slot
  (StringWdgt/TextWdgt.activated reads shiftKey → `_startSelectionUpToSlot`/`_extendSelectionUpToSlot`); assert
  `[txt.startMark, txt.endMark]` after each.
  Gotchas: TextWdgt softWrap wraps to the WIDGET width (`@width()`) so size it big with
  `setExtent` (tall enough not to crop); a shift-click PAST a line's end clamps to the line-end slot, so two
  clicks past the end produce identical shots — land clicks WITHIN the line text.
- **Keyboard selection — the anchor model in full** (`macroStringWdgtImprovedSelection`): the KEYBOARD sibling of
  shift-click above. The rules, all driven by the caret's keystroke handling off one clicked anchor slot: Shift+ArrowLeft/Right GROW
  a selection from the caret one slot at a time, and the moving end can cross THROUGH the anchor (the selection dies on
  one side and is reborn on the other, no special-casing); a PLAIN Arrow with a selection COLLAPSES it to an EDGE —
  Left/Up to the LEFT edge, Right/Down to the RIGHT edge — NOT to caret±1 and NOT to the text's extremities (mid-text
  collapses disambiguate); with NO selection, bare Up/Down act as Home/End in a single-line StringWdgt (and
  Shift+Up/Down select to start/end); a selection grown then shrunk back to nothing is EXACTLY cancelled — typing
  INSERTS, deleting nothing; `@syntheticEventsShortcutsAndSpecialKeys_InputEvents "Meta+a"` selects all, leaving the
  caret line drawn at its slot inside the highlight. ASSERT-BY-BYTE-EQUALITY trick (reusable): different key routes to
  the SAME caret slot/selection produce byte-identical screenshots (same dataHash) — a no-op round-trip (ArrowLeft,
  Shift+Left, Shift+Right, ArrowRight) shoots identical to its predecessor, and three routes to one slot
  (type-at-caret / collapse-left / re-select-then-ArrowUp) all share one hash; state the equality in the metadata
  `assertions` and assert it in-run with `@assertScreenshotsIdentical` (see the preamble). Geometry note: count-based Shift+Arrow runs are relative to ONE
  clicked slot — so pin what the counts are written against: grow the box to the EXTENT the wrap was authored for
  (`resizeWidgetBy_InputEvents`/`resizeWindowTo_InputEvents`, asserted) and place the anchor caret at a NAMED slot
  (`clickOnTextSlot_InputEvents`, asserted); the whole keyboard tail is then geometry-free (precedent:
  `macroTextWdgtCaretKeepsCorrectAlignment`).
- **Double/triple-click selects word/line** (`macroDoubleClickSelectsWord`, `macroTripleClickSelection`,
  `macroDoubleAndTripleClickThroughCaretWdgt`): `@doubleClickOnTextSlot_InputEvents` / `@tripleClickOnTextSlot_InputEvents
  text, slot` (or the `…AtFractionOf` forms for a non-text target) enqueue a move + 2/3 consecutive left click-pairs that
  the HAND turns into a double/triple-click; assert the selection (`txt.selection()`). Targeting `world.caret` selects
  word/line at its slot — a click THROUGH the caret, so declare what it lands on (`@pressMustLandOn textBox`). Recognition is
  proximity + the hand's 300ms EVENT-TIME window (deterministic, not a wall-clock timer — so it can't mis-fold under
  heavy-cycle load; no speed gate; the verb spaces its clicks inside it), so it works at every global speed level —
  the test carries NO speed metadata.
  GOTCHA: a TextWdgt opens an "edit:" PROMPT (not an inline caret) when its text is CROPPED, so ENLARGE the widget
  so the demo text fits → inline caret.
- **Double-click selects the WORD under the cursor (clean StringWdgt + wrapped TextWdgt)** (`macroDoubleClickSelectsWord`): the
  distinct sibling of the through-the-caret entry above. `StringWdgt.doubleActivated` reads the slot the prior click
  placed (`world.caret.slot`) and asks `TextSlots.wordAround` for the word it touches (a run of characters each beginning
  with a letter, a digit or `_` — spaces, punctuation and emoji are boundaries) then `selectBetween()`s it, so EXACTLY the word under the cursor
  selects (paper on an accent plate, `StringWdgt.drawSelection`, read at paint). TextWdgt inherits it verbatim (extends StringWdgt with no own
  `doubleActivated`), resolving the slot per WRAPPED visual line. `@doubleClickAtFractionOf_InputEvents widget, [fx,fy]` is
  self-sufficient — its FIRST click focuses + places `world.caret`, the SECOND is recognised as the double-click — so no separate prior
  click is needed; double-clicking the TextWdgt also CLEARS the StringWdgt's selection (focus moves). Fixture: a WIDE single-line
  StringWdgt + a wrapped multi-line TextWdgt, BOTH `isEditable=true` (the gate inside `doubleActivated`/`activated`), each sized to FIT (a cropped one
  opens the "edit:" prompt, not an inline caret). No speed metadata — the double-click verb is recognised at every speed.
  Tune the deep-word fraction to the LIVE wrap at capture (here `[0.25,0.87]`
  landed on "condimentum" on the second-to-last line — eyeball which word the highlight covers; the exact word doesn't matter, a clean
  interior word does). Distinct from `macroDoubleAndTripleClickThroughCaretWdgt` (double-clicks ON the caret of a tiny pre-typed
  TextWdgt — pass-through); this proves word-granularity from a CLEAN state on a single-line StringWdgt AND wrapped text. No new verb.
- **A character of several code units is one character: typing, stepping and aiming at an emoji**
  (`macroCaretStepsOverTheSmileyWhole`): a caret SLOT is a UTF-16 offset between two characters as a person sees them
  (`TextSlots`, grapheme clusters), so the smiley `String.fromCodePoint 0x1F600` (length 2) is stepped, deleted, hit,
  selected, cropped and masked whole. Type one with `@syntheticEventsStringKeys_InputEvents smiley` (the verb sends ONE
  keydown per character, as a keyboard does) or paste it (`@pasteText_InputEvents`); name slots from the text as always
  — `textSlotScreenPoint` REFUSES a slot inside a character, the way a caret can never stand there. The SWCanvas fonts
  draw 😊😀😃 as ☺ and 😢☹️ as ☹ (one glyph each), so assert the premise `txt.measureText(smiley)` equals the ☺'s. A
  crop only cuts a character in half where half of it would fit and the whole would not: give a crop fixture letters
  between its emoji (`'a😀b😀c😀😀d😀'`) and sweep every width, or no width reaches that case.
- **Triple-click scoping: whole string · VISUAL line · LOGICAL line** (`macroTripleClickSelection`): WHAT a triple-click
  selects, per class and wrap regime — the triple sibling of the word entry above. `StringWdgt.tripleActivated`
  (`:1556`) is `selectAll()` + caret to the text's END: on a single-line string ANY click point selects the whole
  string. `TextWdgt.tripleActivated` (`:684-690`) overrides it: it `selectBetween()`s the clicked ROW's first and end
  slots — "the whole line (if it's wrapped, just what sits on the very line)" — so in soft-wrapped text the unit is the
  VISUAL line: a full-measure line, a short paragraph-closing line (the highlight stops mid-measure, plus the break slot),
  or the EMPTY separator line (just its newline — a one-character sliver). With `softWrap` OFF the rows ARE the logical
  lines, so the same gesture takes the WHOLE paragraph. Within one line the click x is IRRELEVANT (same selection, same
  end-slot caret), and text morphs add no hover/tooltip pixels — so repeats from DIFFERENT click points are byte-EQUAL:
  anchor equality pairs on them (unlike window-switch shots, which embed the last-clicked switch's hover). Fixture mirrors
  `macroDoubleClickSelectsWord` (direct build, clean ASCII, `isEditable=true`) but keeps TWO paragraphs
  (`String.fromCharCode 10`) — the break is load-bearing for the short-line/empty-line/no-wrap beats. The no-wrap finale
  calls `toggleSoftWrap()` + `togglefittingSpecWhenBoundsTooSmall()` directly (the two menu items' methods; the
  CROP→SCALEDOWN shrink is LOAD-BEARING — a cropped TextWdgt opens the "edit:" prompt instead of the inline caret the
  triple needs). No speed metadata — the triple-click verb is recognised at every speed. Tune row fracs at capture — and
  remember the SCALEDOWN no-wrap rows are THIN (target the first row a few px under the box top). No new verb.
- **Clipboard cut/copy/paste** (`macroTextWdgtCutCopyPasteBasic`): after a Shift+Arrow selection,
  `clip = @cutSelection_InputEvents()` (or `@copySelection_InputEvents()`) reads + RETURNS the selection synchronously
  and enqueues a `Cut`/`CopyInputEvent`; later `@pasteText_InputEvents clip` enqueues a `PasteInputEvent`. Fizzygum has
  NO internal clipboard — synthetic Meta+x/c/v can't fire the browser's real clipboard EVENTS — so the text rides IN
  the event (a macro-local var), exactly as oncut/oncopy/onpaste → queue → `caret.process{Cut,Copy,Paste}`.
- **Undo** (`macroCaretResizesOKOnUndo`): `@repeatSpecialKey_InputEvents "Meta+z", 4` (Meta+a and Meta+z are the Mac
  family's chords, `CaretWdgt.chordVerbs`; the harness pins every test's keyboard to a Mac's, and a test sets
  `world.user.keyboardFamily = "pc"` to press a PC's — `macroCaretJumpsFollowTheKeyboardFamily`). image-before and image-after-undo come out pixel-identical — the round-trip proof the caret resizes back;
  assert the pair with `@assertScreenshotsIdentical` (preamble).
- **The caret resizes with the auto-fit font (SCALEUP)** (`macroTextWdgtCaretResizing`): the forward sibling of the
  Undo entry above, and the SCALEUP counterpart of the SCALEDOWN shrink-to-fit entry below. A TextWdgt made via the
  demo menu EXPANDS its font to fill its bounds — the ctor overrides the inherited FLOAT default to SCALEUP
  (`TextWdgt.coffee:52` vs `StringWdgt.coffee:73`; the `"Expand to fill"` menu
  row, ticked while SCALEUP, is ONE toggle, `togglefittingSpecWhenBoundsTooLarge`) — so whenever the text
  fits at its set size, `_fitToExtent` returns `searchLargestFittingFont` (`StringWdgt.coffee:286`, a deterministic
  binary search bounded at 200px and, under SWCanvas, at the largest shipped atlas size so the painted glyphs and the
  arithmetic `fontHeight` agree). DELETE a chunk and the font auto-GROWS to re-fill the box; the caret follows because
  `CaretWdgt.updateDimension` (`CaretWdgt.coffee:38-42`) sizes it from `@target.actualFontSizeUsedInRendering()` on
  every slot move/edit. Three Shift+Arrow-select + Backspace rounds make the growth monotone (~20→30→60→90px) with the
  caret glued to its slot throughout. Geometry-faithful fixture (the handle-fraction trick of the caret-glued entry):
  the wrap layout decides where the count-based selections end. A directly-built TextWdgt also defaults to SCALEUP —
  the below-text-strip entry above NEUTRALISES it with FLOAT for the opposite reason (a fixture constant). No new verb.
- **Editing a CROPPED string defers to the "edit:" prompt** (`macroStringWdgtEditDefersToPromptWhenCropped`):
  `StringWdgt.edit` (`:1419`) compares the rendered text with the full transformed text — equal → `world.edit @`
  (inline caret); different (the CROP spec ellipsised it) → `editPopout()` (`:1013`), the "edit:" `PromptWdgt` whose
  field is preloaded with `@text` and whose "OK" button commits via `setText` ("Close" discards — anchor that byte-exactly: a
  cancelled prompt leaves zero residue, same dataHash as the pre-prompt shot with the pointer parked). So the SAME click
  yields a caret or a modal purely by whether the text currently fits; widen the box (`setExtent`) and the click takes
  the inline branch. Locate the prompt's field structurally (the prompt's editable `StringWdgt`) and click it at the
  banked `topLeft+(3,8)` slot-0 idiom; capture the prompt via `getMostRecentlyOpenedMenu()` right after the opening click.
  This is the mechanic the NoJumps entry's tail deliberately skipped — now asserted. No new verb.
- **Inline typing refits per fitting mode — and hands off to the prompt when it crops**
  (`macroStringWdgtInlineTypingRefitsUnderFittingModes`): the StringWdgt LIVE-TYPING matrix (every other auto-fit
  macro is TextWdgt-based; a StringWdgt DEFAULTS to FLOAT+CROP, `:73`). Three same-text same-box fixtures, one per
  regime: under SCALEUP (toggled) each keystroke re-runs `searchLargestFittingFont` so the font steps DOWN live but keeps
  filling the box; under SCALEDOWN (toggled) typing past the width shrinks the whole single line so everything stays
  visible; under the defaults the SAME run ellipsises at the unchanged font — and the keystroke that makes the text no
  longer fit HANDS EDITING OFF to the "edit:" prompt MID-TYPING (the `edit()` deferral re-evaluated live): the rest of
  the typed run lands in the prompt's FIELD, not the morph; "Close" discards the tail and the morph keeps only its
  pre-crop inline prefix. Same-input fixtures make the contrast the assertion (shrink vs ellipsis from identical
  keystrokes). Bare `ArrowDown` = End (single-line) gives count-free end targeting. Also carries the caret-on-a-floated-
  line shot: `alignBottom()` + click → the caret stands ON the bottom-floated line. No new verb.
- **"Hide characters" masks the RENDERING, not the text** (`macroStringWdgtHideCharactersMasksTextNotEditing`):
  `toggleIsPassword` (the "Hide characters" menu row, ticked while hidden) flips a pure
  draw-time transform — `transformTextOneToOne` (`:520-521`) renders every glyph as "*" while `@text` is untouched. The
  masked string still edits INLINE (the masked render equals the transformed text, so the deferral rule is satisfied);
  keyboard selection works on real slots; `copySelection_InputEvents` returns the REAL characters (`selection()` slices
  `@text`, `:1152-1155`) even though the screen shows asterisks; pastes grow the masked run; toggling back reveals the
  blind edits exactly. Both toggles `world.stopEditing()` (the fitting-toggle precedent) — reveal shots carry no caret.
  Keep the box wide enough that the text NEVER crops, or clicks deflect into the edit prompt (the deferral entry). No new verb.
- **Text ellipsisation** (`macroStringEllipsisation`): a `StringWdgt` does NOT grow to its text — when too narrow it
  crops to the longest fitting prefix + "…" (`fittingSpecWhenBoundsTooSmall` defaults to `CROP`; SCALEDOWN scales instead,
  the "crop/shrink to fit" item). `new StringWdgt "long text", fontSize: 12, backgroundColor: bg` (give a `backgroundColor` so the bounds show) +
  `setExtent` to a narrow width ellipsises; a narrower extent crops more. The screenshot's settle re-crops.
- **Text shrink-to-fit (SCALEDOWN)** (`macroTextWdgtShrinksToFitLongToken`): the SCALEDOWN counterpart of the CROP
  ellipsisation above. When a wrapping `TextWdgt` holds a single UNBREAKABLE token wider than the box, the WHOLE text's
  font is scaled DOWN uniformly until the token fits — `StringWdgt._fitToExtent` (`:537`, inherited) takes the SCALEDOWN
  branch (`:563-567`): keeps the full text and returns `searchLargestFittingFont` (a deterministic binary search) →
  `@fittingFontSize`. An unbreakable token forces it because TextWdgt's token-level wrapping is commented out
  (`TextWdgt.coffee:107-150`), so a space-less token is one over-wide line that only a font shrink can fit. A TextWdgt
  DEFAULTS to CROP (`TextWdgt.coffee:53`), so the fixture MUST set `txt.fittingSpecWhenBoundsTooSmall =
  FittingSpecTextInSmallerBounds.SCALEDOWN` — LOAD-BEARING: without it image_2 ellipsises instead of shrinking (proving the
  wrong mechanic). Build the TextWdgt narrow (`setExtent` width < the token's pixel width) with `softWrap` ON
  (default), then `txt.setText "<words> <80+-char token> <words>"` (the clean deterministic equivalent of caret typing —
  same `@text`, same fitting result; as macroNonWrappingTextResizesToContent argues). image_1 normal font → image_2 whole
  text uniformly smaller. No clicks (so no "edit:" prompt trap; `isEditable` not needed). No new verb.
- **SCALEUP tracks a TYPED growing token — no jumps** (`macroTextWdgtNoJumpsInLayoutOfLongLine`): the LIVE-typing
  complement of shrink-to-fit above, on the OTHER branch: `fittingSpecWhenBoundsTooLarge = SCALEUP` is the TextWdgt
  constructor DEFAULT (`TextWdgt.coffee:52` — the demo "TextWdgt with background" ships it), and
  `StringWdgt._fitToExtent`'s SCALEUP branch (`:554`) re-runs `searchLargestFittingFont` on EVERY content change. So
  EMPTYING the text (click → `Meta+a` → `Backspace`, all queued input) maximises the font — the box shows a GIANT
  caret — and growing an unbreakable token through queued keystrokes (`@syntheticEventsStringKeys_InputEvents "aaaaaa"`)
  renders it giant on ONE line, stepping the whole line DOWN to the next largest fitting font exactly when one more
  character no longer fits (one step ≈ each glyph ~8% narrower: 12 glyphs span what 11 did), never wrapping (a
  space-less token can't split) and never jumping through a broken layout. Use the DEMO fixture (menu-create +
  resize/move) — it carries the spec under test and is editable. Burst sizes are tuned at capture so one shot pair
  straddles the first step-down. The recording's tail (at MINIMUM font the text finally crops and the "edit:" prompt
  pops mid-typing) is a separate cropped-text mechanic — deliberately not asserted here. No new verb.
- **Fill-mode SWITCHING mid-session, bold round-trip, paste-over-selection**
  (`macroTextWdgtFillModesWeightAndPasteOverSelection`): the residue laws of the retired endurance recording, in one
  9-shot fixture (a 320×360 editable TextWdgt, three short words — SCALEUP fits one giant word per line, so every
  transition is unmistakable). (1) `txt.togglefittingSpecWhenBoundsTooLarge()` (the "Expand to fill" row's
  method, ticked while SCALEUP) flips SCALEUP→FLOAT with content in place: the auto-grown font SNAPS back to
  the natural set size (the entries above assert each MODE; this asserts the live SWITCH). NB both fitting toggles call
  `world.stopEditing()` — the caret is gone after them, which is exactly what makes the next law shootable: (2)
  `txt.setBold true` then `txt.setBold false` (bold → normal weight) is a perfect round-trip — the pre-bold and post-normal
  shots share ONE reference dataHash (the no-op pixel-identical idiom; also the suite's only asserted BOLD pixels —
  italic is the caret-glued entry's). (3) a paste with a LIVE selection REPLACES it (`CaretWdgt.processPaste` →
  `insert` → `@target.deleteSelection()` first): dblClick a word, `clip = @copySelection_InputEvents()`,
  `@pasteText_InputEvents clip` → text UNCHANGED, caret after the word; paste again → duplicates (the clipboard entry
  above pastes only at a bare caret). (4) `txt.alignBottom()` asserts the TextWdgt BLOCK vertical-alignment axis
  (the alignment entry below is the StringWdgt 3×3). Finale: arm `txt.togglefittingSpecWhenBoundsTooSmall()`
  (CROP→SCALEDOWN) BEFORE pasting a ~650-char lorem over a dblClick-selected word — the replacement overflows the box
  HEIGHT and the whole text shrinks uniformly (the shrink-to-fit entry above is the WIDTH/long-token axis). Arming
  SCALEDOWN first is LOAD-BEARING twice: under default CROP the overflow would ellipsise AND the next click would open
  the "edit:" prompt instead of an inline caret (that prompt is exactly the retired recording's image_21 accident —
  its 18th paste overflowed under CROP). The double-click verb is recognised at every speed — no speed metadata.
  No new verb.
- **Text alignment** (`macroStringWdgtAlignments`): the converse — a StringWdgt LARGER than its text doesn't grow it
  either (`fittingSpecWhenBoundsTooLarge` defaults to `FLOAT`); the text floats per `horizontalAlignment` (default LEFT)
  and `verticalAlignment` (default TOP). Drive `str.alignLeft()/alignCenter()/alignRight()` and
  `str.alignTop()/alignMiddle()/alignBottom()` DIRECTLY (the "align …" item methods); a synthetic right-click won't open
  its menu (TextWdgt-family drift). Give it a `backgroundColor` so the float position is visible.
- **Soft-wrap toggle** (`macroSoftWrapTogglesTextReflow`): `textBox.toggleSoftWrap()` DIRECTLY (the method the "Soft wrap" row calls; the row is ticked while wrapping) —
  a synthetic right-click on a TextWdgt does NOT open a usable context menu in a macro (it does on plain widgets; and
  INSIDE a ViewportWdgt the panel's MERGED menu does open fine, its "Soft wrap" row acting through
  `SimpleTextWdgt.toggleSoftWrap` — see the Scroll section's in-panel soft-wrap entry).
  NB the box does NOT grow on toggle: the overflowing no-wrap line CROPS with an ellipsis at the unchanged box width
  (the default CROP spec) — see the desktop-editing entry below for the SCALEDOWN/editing interplay.
- **No-wrap desktop editing: caret-into-view slides the MORPH** (`macroSoftWrapping`): editing a no-wrap TextWdgt on
  the bare desktop composes three mechanics. (1) The morph's EXTENT is independent of its no-wrap text — logical lines
  wider than the box just CLIP at its right edge (`breakTextIntoLines` uses an unbounded measure when `softWrap` is off,
  `TextWdgt.coffee:314-317`; nothing resizes the box), with SCALEDOWN re-fitting the FONT on every text change. (2)
  Backspace/Enter genuinely JOIN/SPLIT logical lines — no-wrap rows are real fragments. (3) There is no panel to scroll,
  so `CaretWdgt.gotoSlot` (`CaretWdgt.coffee:128-142`, gated on `@target.isScrollable` — StringWdgt default true)
  SLIDES THE TARGET MORPH (`_moveLeftSideTo`) whenever the caret's new x falls outside the world's padded view:
  send the caret to the END of a wider-than-the-canvas line and the box's left edge drags OFF-canvas while the caret
  parks at the world's RIGHT edge — floating over the desktop BEYOND the box's painted width; land it near a line START
  (Enter at the text's end → empty last line, col 0) and the whole morph slides back right. The scroll-panel branch
  (`:147-148`) is the sibling the caret-into-view macros assert. AUTHORING RULES learned: after the first edit never
  trust a y-fraction (the SCALEDOWN re-fit moves every row) — click only the FIRST line at a live point
  (`txt.top() + 5`), drive everything else with keys; reach the tail's end with ArrowDown ON THE LAST LINE
  (`TextWdgt.downFrom` clamps to the text end, `:564-569`; a click BELOW the text does the same via `slotAtRow`'s
  row-overflow guard, `:521-524` — which is also how a stray low click can slide the morph when you didn't mean to);
  size the tail line to overshoot the world's right edge but keep the slid box partly on-canvas (~340 chars at the
  observed re-fit here — tune the split count at capture). Toggles direct, as in the soft-wrap entry above; the
  CROP→SCALEDOWN shrink is load-bearing for inline-caret clicks. No new verb.
- **Non-wrapping text self-resize** (`macroNonWrappingTextResizesToContent`): a `SimpleTextWdgt` (extends TextWdgt)
  resizes its OWN bounds to its text. Its ctor opts into `FIT_BOX_TO_TEXT` (`softWrap` defaults true = wrap to its own
  width); `softWrap = false` turns wrapping OFF (what unticking "Soft wrap" does, through `toggleSoftWrap`) — `softWrap`
  REPLACED the retired `maxTextWidth` knob in the FIT_BOX_TO_TEXT arc. Set it BEFORE `world.add`; the add settles the
  re-flow, so no explicit re-flow call is needed (the public verb, when you do need one mid-flight, is `reflowText()`).
  In that mode `setText` re-lays-out SYNCHRONOUSLY
  (`setText → TextWdgt::setText → _reLayoutSelf`; the trigger lives on the base `TextWdgt`, mode-gated, so ANY
  FIT_BOX_TO_TEXT TextWdgt re-flows on its own setText): width = LONGEST line, height = lineCount × fontHeight.
  Drive with `setText` (the clean deterministic equivalent of caret typing); multi-line strings via `String.fromCharCode(10)`
  (no literal newline in the backtick source). The WRAP branch — width kept, height follows — is the next entry.
- **Wrapping text self-resize — the WRAP branch: width KEPT, height follows**
  (`macroWrappingSimpleTextResizesCorrectlyAsTextIsAddedAndRemoved`): the wrap-mode twin of the entry above and the
  bare-desktop ground for the wrap-mode re-flow law: with `softWrap` ON, the FIT_BOX_TO_TEXT re-flow
  (`TextWdgt::_reLayoutSelf`, reached publicly as `reflowText()`) breaks the text at the widget's CURRENT width and re-extends to
  width = `@width()` — NEVER re-fit to content: gutting the lorem to four words leaves a ONE-LINE strip still the full
  500 wide, where the no-wrap branch would shrink to the longest line (THE distinguishing shot between the branches) —
  × height = lineCount × ceil(fontHeight(originallySetFontSize)). Every trigger converges there synchronously, via the base `TextWdgt` (which owns the
  FIT_BOX_TO_TEXT edit triggers, not `SimpleTextWdgt`): `setText` for the add/remove axes, `setFontSize` for the
  font axis (`SimpleTextWdgt` keeps only `setText`, for controller plumbing, delegating the reflow via super) — and the StringWdgt super parses
  a numeric `17` and the font prompt's string `"17"` to the IDENTICAL `originallySetFontSize`
  (`StringWdgt.coffee:1098-1112`), proven in pixels: the macro's direct `setFontSize 17` shot reproduced the retired
  prompt-driven recording's final shot hash-for-hash at both densities. Fixture:
  `demoMenus.createNewWrappingSimpleTextWdgtWithBackground()` (the banked creator, `DemoMenus.coffee:576`) +
  `@findTopWidgetByClassNameOrClass SimpleTextWdgt`; drive with setText/setFontSize per the entry above (a bare
  TextWdgt-family widget's synthetic right-click opens no usable menu — the scoped drift — so the recorded menu/prompt
  routes are out of reach on the desktop anyway). Deterministic setText/setFontSize round trips are EXACT: the pristine,
  the post-restore and the font-round-trip shots all carry the recordings' own pristine dataHash. Pick a font beat that
  keeps the grown widget's BOTTOM EDGE in frame (17, not the recorded 20 that hung off the canvas — the moving bottom
  edge IS the assertion). No new verb.
- **Text reflow under HANDLE resize — the box takes EXACTLY the dragged extent**
  (`macroTextRelayoutsCorrectlyOnResize`): a `TextWdgt`'s handle-resize law, and the suite's dedicated assertion for it.
  BOTH dims follow the handle: the drag's y is HONOURED, and `softWrap` merely re-flows the text into the new
  width (fewer, longer lines when widened; many short lines when narrowed). ⚠ This INVERTS the law of the deleted old
  text-widget family, whose box kept only the drag's WIDTH (as a `maxTextWidth` knob that no longer exists) and
  re-derived its HEIGHT from the wrapped line count — a recording written against that behaviour asserts the opposite
  of what the modern box does. Fixture: build the `TextWdgt` directly (the "Demo" → "Text" item makes an UNSIZED
  TextWdgt, not the old self-sizing 300-wide column), pin `fittingSpecWhenBoundsTooLarge = FittingSpecTextInLargerBounds.FLOAT`
  so only the wrapping changes, `isEditable = true`, then size it through PUBLIC methods on the ATTACHED widget —
  `world.add`, `setWidth 300` (self-settles, so the wrap is in place), measure that wrapped height with
  `breakTextIntoLines`, `setHeight` to it, `reflowText()`, `moveTo`. Then the REAL resize path:
  `@openMenuOf_InputEvents textM` → `"Resize/move…"` →
  `@dragResizeMoveHandleTo_InputEvents "resizeBothDimensionsHandle", (new Point textM.left()+560, textM.top()+64)`
  (wide+short) and again at `(+200, +260)` (narrow+tall) — live-bounds deltas make the both-dims-honoured proof
  explicit in both directions. The mode can stay on across BOTH drags (the handles follow the
  morph and appear in the shots). Distinct from `macroNonWrappingTextResizesToContent` (box
  follows CONTENT change, no user drag) and from the WINDOW-chrome resize tests (the same law through FrameWdgt). No
  new verb.
- **Edit a button's text label in place** (`macroEditButtonLabelText`): clicking a button TRIGGERS it, so call
  `button.label.edit()` DIRECTLY (`= world.edit label`, sets `world.caret`, no isEditable gate — the "edit" item's method),
  then reuse the caret verbs (`"Meta+a"` → `@syntheticEventsStringKeys_InputEvents "new"`) and `world.stopEditing()` to
  commit. Use a `MenuItemWdgt` — `new MenuItemWdgt (new CommandSpec "Click me"), fontSize: 24, fontStyle: "sans-serif",
  centered: true` — because its label is a self-sizing modern `TextWdgt` that re-measures on setText (a
  `SimpleButtonWdgt`'s `StringWdgt` face crops instead); `world.add` then `setExtent` a proper button face over the
  text-sized default. After each edit call `button.label.sizeToTextAndDisableFitting()` to re-hug the box to the new
  caption (otherwise the label SCALES DOWN into its stale box); a centred `LabelButtonWdgt` re-centres its label
  automatically on resize (`LabelButtonWdgt._reLayout`), so no explicit re-centre is needed.
  (`MenuItemWdgt` is the button-family widget that carries an
  editable label; the deprecated `TriggerMorph` it once extended was deleted and folded into `ButtonWdgt`.)
- **Caret brought into view only when MOVED** (`macroDocumentCaretBroughtIntoViewWhenMoved`): in a scrollable document the panel
  scrolls to keep the caret visible — but ONLY on a caret MOVE, not on a wheel scroll. `ViewportWdgt.scrollCaretIntoView` (`:504`)
  repositions the contents so `world.caret` sits in the viewport; it is called from `CaretWdgt.gotoSlot` (`:147`, gated on the caret
  being directly inside a scrollable panel), which fires on a click-placement or an arrow key — not on a wheel. Fixture: a small `new
  DocumentViewportWdgt` + `doc.addNormalParagraph lorem` ×N so it OVERFLOWS; place the caret in the default (editable) paragraph
  (`@moveToAndClickAtFractionOf_InputEvents (doc.contents.childrenNotHandlesNorCarets())[0], [fx,fy]`), then `@wheelOn_InputEvents doc,
  bigDelta` scrolls the caret OUT of view (it STAYS out — the scroll did not recall it), and `@syntheticEventsShortcutsAndSpecialKeys_InputEvents
  "ArrowRight"` MOVES it → the document scrolls back to reveal it. First caret-auto-scroll test.
- **Caret stays visible while EDITING in a scroll panel** (`macroEditingStringInScrollablePanelCaretAlwaysVisible`): the bare-`ViewportWdgt`
  sibling of the document caret-into-view above — the SAME `ViewportWdgt.scrollCaretIntoView` (`:504`) / `CaretWdgt.gotoSlot` (`:147`) path,
  but a large-font string overflows a small panel and the caret is WALKED with ArrowRight so the panel auto-scrolls HORIZONTALLY to keep it in
  view. Fixture: `panel = new ViewportWdgt; panel.setExtent (new Point 300,140); panel.add str` where
  `str = (new StringWdgt "Hello, World!", fontSize: 60).sizeToTextAndDisableFitting()` (~5× the default font → overflows
  the viewport) with `str.isEditable = true` (a directly-built StringWdgt defaults `isEditable=false`,
  `StringWdgt.coffee:50`). Drive: `@moveToAndClickAtFractionOf_InputEvents str, [0.04,0.5]` (click
  WITHIN the leading glyphs → inline caret at the start), then `@repeatSpecialKey_InputEvents "ArrowRight", n` walks the caret past the right
  edge → the content scrolls left and the hBar shifts. GOTCHA: `sizeToTextAndDisableFitting()` is what makes the click land
  INLINE — it hugs the box to the text, so the text always fits its OWN box and the "edit:" prompt-on-crop branch becomes
  unreachable (the PANEL does the clipping and scrolling). A single-line StringWdgt is `isScrollable`, so `gotoSlot`'s
  scroll-panel branch fires; drive the moves via the input-event verbs (never poke `world.caret`) so `scrollCaretIntoView` genuinely fires;
  the caret is non-blinking only while a test plays (`BlinkerWdgt.step`). The VERTICAL sibling
  (`macroScrollPanelCaretBroughtIntoViewWhenMoved`) exercises the SAME path via the V-branch (`:514-521`) and is the bare-`ViewportWdgt`
  counterpart of `macroDocumentCaretBroughtIntoViewWhenMoved`: an editable string at the TOP + a tall `RectangleWdgt` below it overflow
  VERTICALLY (a V-scrollbar); `@wheelOn_InputEvents panel, +Δ` scrolls the string+caret OUT of view above the viewport (the wheel alone does NOT
  recall it — `scrollCaretIntoView` fires on a caret MOVE, not a scroll), then `@syntheticEventsShortcutsAndSpecialKeys_InputEvents "ArrowRight"`
  MOVES the caret → the panel auto-scrolls back UP to reveal it. (An ArrowRight is a HORIZONTAL move, but `gotoSlot` runs the FULL
  `scrollCaretIntoView`, whose V-branch scrolls a caret that is above the viewport back into view.) Together the two tests cover the original
  recording's H and V caret-follow.
- **Typing multiline text AUTO-SCROLLS its input area** (`macroMultilineTextInputScrollsWell`): the growth variant of the
  caret-into-view family above — those MOVE the caret through non-growing content; here the CONTENT GROWS under the caret.
  Typing line after line (`@syntheticEventsStringKeys_InputEvents` + `"Enter"`) into an editable `TextWdgt` inside a
  `ViewportWdgt` makes every keystroke run `CaretWdgt.gotoSlot`'s scroll-panel branch (`amIDirectlyInsideViewport
  → @parent.parent.scrollCaretIntoView`, `CaretWdgt.coffee:147-148`), so once the text outgrows the pane the view tracks the
  typed TAIL line by line while `_reLayoutScrollbars` materialises the V-bar (button at the BOTTOM). The counter-beat:
  `@dragSliderButtonToFraction_InputEvents codeArea.vBar, [0.5, 0.05]` drags the scrollbar button back to the top — the first
  lines return WITHOUT recalling the caret (scrolling alone never does; the caret's `slot` stays at the text's end, asserted).
  Fixture: an inspector's MEMBER EDITOR (`MemberEditorWdgt`), whose code area `editor.tempPromptEntryField` (a
  `TextAreaWdgt`, a `ViewportWdgt`) holds the member's text `editor.textWidget` (a `SimpleTextWdgt`). The editor exists only
  once a member is CHOSEN, so choose one with `bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro "<memberName>"`,
  find the editor after that choice (`editor = @memberEditorFedBy memberList`), then clear its text (`setText ""`) and focus it
  with a DIRECT `editor.textWidget.edit()` (`world.edit`, the established idiom for focusing a pane without a click). The code
  area is 247 px tall in the 1000 × 808 window (the editor stands in the browser's body below the lists, across its
  width, and its inspector offers one view and stands no chooser band: the browser's 719 less its trail's 52, its strip
  of lists' 312 and its divider's 12 leaves the body 343, less the body's header 44 and the editor's footer 52: a code area
  247 tall, twelve whole lines of 18 px inside its 12-px padding), so type 30 short lines: the text overflows it by more than its height, part of it out of view at
  either end; assert the overflow (`codeArea.vBar.visibleBasedOnIsVisibleProperty()`) and
  each scroll (`codeArea.getScrollY()`) as values. (Re-authored from the old-inspector work-pane version; the recorded original
  sat on `SWCanvasBrokenTests` because clicking an EMPTY old `TextMorph` crashed SWCanvas's `measureText` — a `TextWdgt`
  focused via `edit()` avoids that and RESTORES SWCanvas coverage.) No new verb.
- ⚠⚠ **SELECTING AN INSPECTOR MEMBER: use the scroll-it-into-view verb, never a fixed offset from the located row.**
  `bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro "<memberName>"` scrolls the row into the list's visible
  area and THEN clicks it (`bringInViewAndClickOnListItem_InputEvents_Macro memberList.list, "<memberName>"` on a member list
  you hold). The tempting shorthand — locate the row (`memberList.list.topWdgtSuchThat (m) -> m.text == "…"`)
  and click `armRow.topLeft().translateBy new Point 10, 2` — is a fixed pixel offset from a widget whose position depends on
  where the member happens to fall in the list, so it MISSES whenever that row sits at or past the list's clipped bottom edge,
  and the click then lands on whatever is underneath. Underneath stands the list's button that adds a member, which opens a
  "new property name:" prompt (the band of verbs' add button; in the runs this story comes from, the footer's "Add…" text
  button, which opened the same prompt): two tests (`macroWrappingTextFieldResizesOK`, `macroMultilineTextInputScrollsWell`) carried
  that stray prompt in their committed references until a change to a member set slid the
  row and the prompt silently disappeared. A THIRD (`macroInspectorResizingOKEvenWhenTakenApart`, whose list is DETACHED so
  there is nothing underneath to react) simply selected NOTHING, and its references had recorded an empty detail pane —
  against its own comments — for as long as they existed. All three now use the verb.
  ⭐ The general rule: **locating a widget by MEANING and then clicking a fixed pixel offset from it throws away the
  resilience the lookup just bought** — clamp into the target or bring it into view. The toolkit's own list click does:
  `clickOnListItem_InputEvents list, name` aims into the row's VISIBLE slice (its label's box cut by the pane's window) and
  throws, naming the row, when none of it shows; the three tests were hand-rolling the unclamped version.
  ⇒ ⚠ The hazard is a click at a fixed offset from a widget that a CONTAINER MAY CLIP. Clicking a fixed offset INTO a
  widget's own box is fine and is a different thing — `str.topLeft().translateBy new Point 3, 8` to drop a caret near the
  start of a StringWdgt (four `macroStringWdgt*` tests) is nobody's bug: the target is standalone and taller than the offset.
- **A wrapping text FIELD re-wraps on every container resize** (`macroWrappingTextFieldResizesOK`): an inspector's MEMBER
  EDITOR (`MemberEditorWdgt`) holds its member's text in its code area, a `ViewportWdgt` (`editor.tempPromptEntryField`, a
  `TextAreaWdgt`) holding a `SimpleTextWdgt` (`editor.textWidget`, a `TextWdgt`). It defaults to NON-wrapping (long lines
  scroll horizontally); call `editor.textWidget.toggleSoftWrap()` (the text being the code area's lone text, it sets the code
  area's `isTextLineWrapping = true` too, `SimpleTextWdgt.toggleSoftWrap` — the method the "Soft wrap" menu item calls; driven directly because a synthetic right-click
  on a `TextWdgt` can't open that menu) so the typed text wraps to the code area's width. The editor exists only once a member
  is CHOSEN, and each member gets a new editor, so choose first, find it after the choice (`@memberEditorFedBy memberList`),
  then type and wrap. Then EVERY resize of the inspector WINDOW re-wraps it: drag the window resizer → the browser lays
  its cells out at its new extent (the member list, the set's one column, across the set; the editor's inspector, the
  body below the set, across the browser, and every pixel of height the strip of lists and the divider leave, the
  strip keeping its stated height) → the editor lays out its
  code area → `ViewportWdgt._positionAndResizeChildren` re-fits the wrapping text to the new width → `_reLayoutScrollbars` shows
  the V-bar when it no longer fits. Probe with a wide → narrow progression: WIDTH changes re-break the lines; assert each
  premise as a value (the bar's `visibleBasedOnIsVisibleProperty()`, `textWidget.wrappedLines.length` against the first
  count, the text intact). Narrow to the columns' natural widths together at most — read them off the set,
  `Math.ceil(row.getRecursiveDesiredDim().x) + (win.width() - browser.width())`, the member list's natural 365 (its
  widest cell, its band of filter toggles) in a 367 window, where the body below spans the browser, 365, past the
  editor's least, 280: narrower, the set overflows its
  viewport and scrolls. The code area is about 998 × 247 in the 1000 × 808
  window (the browser's full width; the body's 343 less its header's 44 and the editor's footer's 52: twelve whole
  lines of 18 px inside its 12-px padding), so the text that overflows it is ~2200 characters (55 pangram-fillers: about 17 wrapped lines, 306 px). To type into the editor, clear its text
  (`setText ""`) and focus with `editor.textWidget.edit()`; drop the caret with `world.stopEditing()` before the shots.
  (Re-authored from the old two-pane naked version, then ported to the member editor.) No new verb.
- **A text's run rows reflect its selection** (`macroTextRunRowsReflectSelection`): every text adds its RUN rows among its own
  rows (`TextWdgt._addTextMenuEntries`, after "Soft wrap", before "Connect"): "Run contents" always, and "Run selection" / "Show
  selection" / "Inspect selection" ONLY while the trimmed selection is non-empty — offered at all only while the text's PLACE
  names a code receiver (`TextWdgt._codeReceiver`: the nearest container defining `codeReceiver` answers — a console its target,
  a member editor its member's holder while that holder's members are edited as an object's, and nothing for a
  class's member, the world itself at the root). Fixture: a
  STANDALONE editable `new TextWdgt "@colloquialName()", backgroundColor: bg, backgroundTransparency: 1` on the world — a text on
  the world opens its OWN menu on a right-click, not a hierarchy menu — sized so the text FITS (else a click opens the "edit:"
  prompt). `@colloquialName()` answers the name of whatever it ran against, so "Show selection" showing the string "Desktop" --
  in its double quotes, the value's code form, its title shown as it is (`Widget._informOfValue`) -- proves the receiver (the
  test reads a piece whose text is `'"Desktop"'`). Assert the rows BY MEANING: the labels of the rows whose `target is` the text, joined into one string
  (`assertValuesEqual` compares arrays by identity, so compare a joined string). GOTCHAS: a text's full menu is taller than
  the screen and SCROLLS — bring its last row into view before a shot (`bringMenuRowIntoView_InputEvents_Macro
  (@getTextMenuItemFromMenu menu, "Connect")`: one wheel over the rows; the locator itself answers the row where it is and
  scrolls nothing), or the run rows are below the fold; dismissing a menu ENDS editing, so re-click into the text before
  Meta+a, or select-all routes nowhere and the selected menu silently equals the unselected one.
- **"Show selection" shows a value AS A VALUE** (`macroShowSelectionShowsAValueAsItIs`, assertion-only): the standalone
  editable `TextWdgt` of the entry above, its code run against the world. Per value: press its slot 0, "Meta+a", type the code,
  "Meta+a" (check `textBox.selection()` is the code), right-click the text and HOLD its menu, `bringMenuRowIntoView_InputEvents_Macro
  (@getTextMenuItemFromMenu menu, "Show selection")`, take `world.children` before the click on the row: the bubbles are the
  shown `MenuWdgt`s that were not there before (`Widget._informOfValue`: titled `Utils.printedFormOf value`, of the title kind
  "value"). Hold each bubble's stored `title` AND what its title piece shows (`label.textPossiblyCroppedToFit`) to written
  values: `'"color"'`, `true`, `42`, `new Point 3, 4`, `a WorldWdgt`, `undefined`; code that does not compile pops exactly ONE
  bubble, the compiler's (`Cannot run this as code (line 1, column 1): missing )` for `(false`). Pinned by its header
  (`@clickMenuHeaderToPin_InputEvents bubble`), a pop-up takes its rows' width and its strip hides a title that does not fit,
  so read its piece's shown form as `label.transformTextOneToOne(label.text)`. A title whose first character has no case (a
  quote mark, a digit) reads the same as a value and as a message: hold the never-re-cased claim on `true`, and a number's
  bubble -- a slider's "Show value" (its lower track right-clicked, the row brought into view) -- by its `titleKind`,
  "value". Put each bubble still shown away by its OK row (a press on one bubble's row closes any other it lands outside of).
  No new verb.
- **An inspector's code pane runs against its subject** (`macroInspectorCodePaneRunsAgainstItsSubject`): a member editor's
  text sits in a `TextAreaWdgt` (its code area, `editor.tempPromptEntryField`) that takes over its children's menus, nested in
  the editor, so a press in the text opens dev mode's HIERARCHY menu (`Widget.buildContextMenu` asks the TAKER); its row
  standing for the text area (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, editor.tempPromptEntryField`) opens the
  area's own menu, which merges the text's rows — its run rows among them. The selection survives both presses, on both
  pointers. Open the inspector the way a user does (`clickMenuItemOfWidget_InputEvents_Macro subject, "Inspect"`, then
  `memberList = @topMemberList()`), choose a member with an editable editor (`bringInViewAndClickOnListItem_InputEvents_Macro
  memberList.list, "selectAll"` on a StringWdgt subject — a subject whose class owns no member, e.g. RectangleWdgt, lists only
  `constructor`, whose editor is read-only), find its editor (`@memberEditorFedBy memberList`), type code over the shown source
  and select it. The editor of a CLASS's member offers NO run row (`MemberEditorWdgt.codeReceiver`: it holds no instance): the
  header's class button (`browser.inspectors()[0].classButton`) puts an inspector on the class's prototype beside the list,
  a second column in the same window, on the class's CATEGORIES, the member's editor gone (the body empty again); the
  member is reached through its category, as a person reaches it (`chooseRowOfColumn_InputEvents_Macro classColumn,
  "selecting"`, the category StringWdgt files `selectAll` under: read `StringWdgt.class.categoryOf "selectAll"` as the
  fixture's premise), a third column, the category's member list, and the member chosen there opens the browser's body
  below the three lists, its text the member's comment above its code; nothing scrolls (the set 365 + 12 + 383 + 12 + 225
  = 997 in its 998 viewport: the string's member list, the class's column at its chooser band's width, the named
  category's list at its band of verbs' width — no Fields toggle there —, the last column taking the 1 px left). A long line of a member's source can run past what its pane shows (the pane does not wrap it), putting
  the text's CENTRE where no source shows, so press where the text shows (`@clickOnTextSlot_InputEvents text, text.text.length, "right
  button"`: the end of its last line), never `openMenuOf` the text.
- **Add an indented paragraph to a document via its layout menu** (`macroSimpleDocumentCanAddIndentedParagraph`): a
  `DocumentViewportWdgt` ships ONE editable default paragraph ("A small string … here another.") as its first content child
  (`(doc.contents.childrenNotHandlesNorCarets())[0]`) — reformat THAT (add a Lorem paragraph below for reflow context). Drive its
  own row of the hierarchy menu, found by the widget (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, target`; it reads
  "Text") → `"Layout in stack"` submenu (`VerticalStackLayoutSpec.coffee:42-53`): `"Base width…"` opens a PromptWdgt
  (narrows the box), `"Align right"` (setAlignmentToRight) moves the box to the document's right edge; then click in, `Meta+a`, and type
  the indented body PER LINE with an `"Enter"` between (`@syntheticEventsStringKeys_InputEvents` has NO newline handling), the two leading
  spaces of `"  some code"` typed as literal space keys so the indent round-trips (Enter → `CaretWdgt` inserts `"\n"`). TWO gotchas make
  base-width actually bite — both were initially mistaken for "the layout menu doesn't work under synthetic input"; it DOES: (1) the
  prompt's value lives in a `StringFieldWdgt` (the single prompt entry field — was `StringFieldMorph`, now `StringWdgt`-backed)
  that DEFAULTS to the current width, opening with it selected (`Widget.prompt` → `PromptWdgt.editMyFieldAsIOpen`); the
  test CLICKS the field to focus it (`StringFieldWdgt.activated → @text.edit()`, the caret placed; reach it as
  `basePrompt.tempPromptEntryField`), `Meta+a`, type "300", then "OK"
  (`@clickPromptButton_InputEvents basePrompt, "OK"`) — which reads the field's `getValue()` into `setDesiredWidth` (pre-U4 name:
  `setWidthOfElementWhenAdded`; the prompt still says "base width"). An OK that finds the default still in the field
  re-applies the current width = no visible change.
  (If instead you drive the prompt's `SliderWdgt` via `@clickOnSliderTrackAtFraction_InputEvents`, pass a `[fx,fy]` POINT, NOT a
  scalar — a scalar indexes as `fraction[0]`=undefined → a NaN click point → a non-finite base-width → a "Point x must be finite"
  paint crash.) (2) under the grow model (`width = round(min(availW, desiredWidth + grow·(availW−desiredWidth)))`) an explicit
  base-width edit PINS the element (grow 0 — "I want THIS width"), so the knob always bites; the fixture's
  `target.layoutSpec.captureInitialPlacement target, doc.contents` re-anchor predates that pin (the OLD proportional model's
  width calc cancelled to full width when the remembered add-time stack width matched — the U1-deleted snapshot) and is now just
  a harmless re-capture.

## Menus & popups

- **Open a menu / click an item**: `@openMenuOf_InputEvents widget` (right-click) then `@moveToItemOfTopMenuAndClick_InputEvents
  "label"`, or the `clickMenuItemOfWidget_InputEvents_Macro widget, "label"` verb (composes both). Pop the WORLD menu at a
  deliberate spot: `@moveToAndClick_InputEvents (new Point X, Y), "right button"`.
- **`getMostRecentlyOpenedMenu()` is fresh-only.** It reads `world.freshlyCreatedPopUps`, which **every pointer-up clears**
  (`ActivePointerWdgt.processPointerUp`). Capture a popup reference RIGHT AFTER it opens and drive its later items through
  `@moveToItemOfMenuAndClick_InputEvents menu, "label"` whenever you touch the popup more than once (e.g. click a
  slider/palette INSIDE a prompt, THEN its "OK" — a prompt's OK is a BUTTON, pressed with
  `@clickPromptButton_InputEvents prompt, "OK"`; the row verbs cannot see it). ⚠ "Fresh" is a fact about CONSTRUCTION,
  not about opening: `MenuWdgt`'s and `PromptWdgt`'s constructors file themselves in that set, so a pop-up BUILT and never
  popped is found too. The menu assertions (`assertTopMenuItemCount`, `assertTopMenuItemStrings`) hold the menu to
  `@popUpIsShown menu` — in the world's tree, the product's own `isOrphan` test — and fail on one that is not; a step that
  reads the menu DIRECTLY (its `title`, a row's flag) asserts `@popUpIsShown menu` first
  (`SystemTest_macroHandleAttachShowsNoTargetsMessage`, whose plant, a message built and dropped, passed its title checks).
- **Finding a row: by its EXACT label, or by the WIDGET it stands for.** A WORDING row ("Duplicate", "Shrink to fit",
  "Layout in stack") is named by its exact label, any leading glyph included — `moveToItemOfMenuAndClick_InputEvents` /
  `getTextMenuItemFromMenu` (the row itself, where it is — it scrolls nothing, so a row past the fold of an over-tall
  menu is brought into view before its press, see "Reach a row in an OVER-TALL menu"; it throws a named error, listing
  the menu's labels, on no row or several) and
  `getTextMenuItemsFromMenu` to ASK (an array; never throws — "does the menu offer it", "how many"). A row that NAMES a widget — a hierarchy menu's row, the "new parent" chooser's (a widget's
  "Attach"), the "target" chooser's (a handle's "Attach", a controller's "Connect to"), the "bind with" chooser's, a
  controller's wire row — reads that widget's HUMAN name (`Widget.rowName`: "Rectangle", "Window", "Desktop" for the world;
  a wire row "Panel · color ➜"), told apart from the menu's other rows only where two would read alike
  (`CommandPanelWdgt.rowLabelsNaming`: 'Text "Hello"', then "Rectangle 2"). That wording therefore moves whenever the menu
  lists something else, so name the WIDGET the row stands for (`MenuItemWdgt.representedWidget`), the one the test built or
  holds: `@moveToRowOfMenuStandingForAndClick_InputEvents menu, widget` / `@moveToRowOfTopMenuStandingForAndClick_InputEvents
  widget`, `@rowOfMenuStandingFor menu, widget` for the row itself (it throws a named error, listing the widgets the rows do
  name, on no row or several — a controller wired twice into one widget: name such a wire row by its exact label), and
  `@rowsOfMenuStandingFor menu, widget` to ASK (an array; never throws). Assert the wording itself
  (`@assertTopMenuItemStrings ["Desktop"]`) only where the wording is the point. A row's tick and its submenu chevron are
  DRAWN beside its label, never typed into it, so neither needs a looser match: assert them by MEANING instead —
  `@tickedRowLabelOfMenu menu` (the plain label of the ticked row, read from the rows' tick state), a row's own
  `isTicked()` / `ticks()`, and the row's `opensSubmenu` flag (the fact its chevron shows:
  `(@rowOfMenuStandingFor menu, widget).opensSubmenu`, `(@getTextMenuItemFromMenu menu, "Attach").opensSubmenu`), each
  through `@assertValuesEqual`. A DISABLED row is read the same way, by meaning: `row.isDisabled()` (live, the answer
  its paint and its press read), asserted as one joined string over the menu's rows (`macroOverflowRowOfADimmedToolIsDisabled`
  joins "<label>: disabled|enabled" and checks each row against its source's own answer). Because the value is live, it
  cannot see a missed repaint: assert the LOOK with a screenshot, the menu set clear of anything else that repaints
  (a premise assertion that their bounds do not intersect), and press a disabled row to show it refuses (the menu stays
  open, nothing changes).
- **Hierarchy menu (a non-world child)**: right-clicking a widget whose parent ≠ world opens the framework's ANCESTOR
  HIERARCHY menu (`Widget.buildContextMenu`/`buildHierarchyMenu`) — one row per ancestor that has a menu, each a
  submenu row (`opensSubmenu: true`, drawn with its chevron) reading the ancestor's human name ("Rectangle", "Window" or
  "Internal window", "Text", "Slider knob"). Step into the ancestor you mean BY THE WIDGET
  (`@moveToRowOfTopMenuStandingForAndClick_InputEvents ancestor`) to open ITS own menu (used to resize a content-covered
  panel, duplicate a nested widget, "Pick up" an inspector part, …); `openOwnMenuAtFractionOf_InputEvents_Macro widget,
  fraction` right-clicks a widget and takes that step only when a hierarchy menu is what opened.
- **A merging scroll panel SUPPRESSES its child's hierarchy menu** (`macroScrollPanelMergesChildMenu`): the inverse of the
  rule above. A `TextAreaWdgt` sets `takesOverAndMergesChildrensMenus = true` (`TextAreaWdgt.coffee:25`),
  so `Widget.buildContextMenu` (`:2905-2908`) finds that ancestor and returns the PANEL'S OWN menu — right-clicking the inner text
  blurb produces no hierarchy disambiguation at all (the blurb is never offered as a separate target). A NEGATIVE assertion needs
  the baseline visible: pair it with a plain `PanelWdgt` + `RectangleWdgt` child whose right-click DOES build the 2-item hierarchy
  menu (`@assertTopMenuItemStrings ["Rectangle", "Panel"]`, plus `@assertValuesEqual …, true, ((@rowOfMenuStandingFor menu,
  rect).opensSubmenu is true)` per row — the labels are plain, so that each row LEADS ON is its own assertion) — same gesture, opposite menu. Build the panel directly:
  `new TextAreaWdgt "text", false, 5` (ctor `(textAsString, wraps, padding, opts = {})` auto-builds the inner blurb; `opts.fontRole` / `opts.textColor` reach it).
  image_1 (the panel's own merged menu) vs image_2 (the 2-item hierarchy menu) is the proof.
- **Submenu hopping — keep the common chain open** (`macroHoppingBetweenSubMenus`): a submenu row (`opensSubmenu: true`,
  drawn with its chevron) opens its submenu on click (the menu item's `trigger`, inherited from the `ButtonWdgt` family),
  keeping its own menu open, and the submenu stands BESIDE the row (`MenuWdgt.popUpAtHand`, from the row each submenu's
  builder hands as its opener): its left side against the menu's right side, its first row level with the row; against
  the menu's left side where the right has no room for it; on the side with more room, kept on the desktop by
  `popUp`'s clamp, where neither has. Clicking ANY item KEEPS the menus in its ASCENDING hierarchy
  (`FrameWdgt.hierarchyOfPopUps`) and DISMISSES the DOWNSTREAM submenus — so re-click a world-menu sibling IN THE CHAIN to
  swap the branch under it; the world menu survives every hop until one final desktop click. **OCCLUSION:** a submenu
  reads the desktop's room alone, never another pop-up, so one flipped left of its row's menu can stand over a menu
  further up the chain, and one with room on neither side over its own; a click at a sibling's LEFT
  (`@moveToAndClickAtFractionOf_InputEvents sibling, [0.3,0.5]`, further left `[0.1,0.5]` for deeper hops) stays
  clear of a submenu standing on the right; descend with a
  centre click. Do NOT re-grab a hopped-to submenu via `getMostRecentlyOpenedMenu()` — a hop's deferred auto-close re-clears
  the fresh-popup set; capture each menu while it is fresh and find its items by their exact label in THAT menu
  (`@getTextMenuItemFromMenu worldMenu, "Demo"`), never by a whole-world tree hunt; the make-a-widget menu is taller than
  the world, so its "Layout tests" is brought into view first (`bringMenuRowIntoView_InputEvents_Macro`).
- **Menu cascade auto-close on mouse-DOWN** (`macroMenusCloseOnMouseDownOutside`): an open menu (and any submenu) is dismissed
  by a mouse-DOWN on a NON-menu area (the hand's `cleanupMenuWdgts` tears down unpinned popups in
  `world.wdgtsDetectingClickOutsideMeOrAnyOfMeChildren`). The dismissal is on the DOWN, not the up, so capture it with
  `@moveToAndMouseDown_InputEvents (point)` (move + press, NO release) → `yield "waitNoInputsOngoing"` → screenshot →
  `@syntheticEventsMouseUp_InputEvents()`. (The same press-and-hold pattern captures a float-dragged morph being DROPPED.)
- **Right-click an UPSTREAM menu item closes its DOWNSTREAM submenus** (`macroRightClickClosesDownstreamSubMenus`): the right-click
  sibling of submenu-hopping. With a deep cascade open (world > "Test menu" > "Others 2" > "Icons"), a right-click (a mouse-DOWN) on an
  item in an UPSTREAM menu runs `cleanupMenuWdgts`, which KEEPS the pop-ups in that item's ASCENDING hierarchy
  (`FrameWdgt.hierarchyOfPopUps`, walks `getParentPopUp` UP) and DISMISSES its DESCENDANTS — so the world menu + test menu stay
  while "Others 2" + "Icons" close; the SAME right-click also opens the item's own hierarchy context menu (rows naming the
  item's text, the item and its menu, `Widget.buildContextMenu`/`buildHierarchyMenu`). Descend by each row's EXACT labelString
  (reuse the hopping pattern), then
  `@moveToAndClickAtFractionOf_InputEvents item, [0.35,0.5], "right button"` (LEFT-ish fraction — clear of a submenu
  standing against the right side of the item's menu, where the desktop has room for one).
  Screenshot only; do NOT re-grab `getMostRecentlyOpenedMenu()` after the auto-close (deferred cleanup re-clears the fresh set).
- **Dragging MENUS keeps the cascade open; only a non-menu press closes it**
  (`macroMenusAndSubMenusRemainOpenWhileDraggingMenusOnly`): the drag-side complement of cascade auto-close above. The
  mouse-down cleanup spares a press that lands ON a menu of the chain, so grabbing any menu by its HEADER
  (`@syntheticEventsMouseMovePressDragRelease_InputEvents menu.label.center(), dest` — press-then-move is a grab, a click
  would pin) float-drags just that menu while the WHOLE cascade stays open — repeatable across several menus of the same
  chain. The first press on an ordinary widget kills the entire chain at the DOWN and then float-drags that widget normally
  (capture the menu-less held frame with moveToAndMouseDown → screenshot → held move → screenshot → mouseUp). Capture each
  sub-menu reference fresh right after the item click that opens it (a straight DESCEND, unlike hopping, leaves
  getMostRecentlyOpenedMenu valid). No new verb.
- **Pin a menu by its header** (`macroMenuPinnedByHeaderClick`): `@clickMenuHeaderToPin_InputEvents menu` clicks the menu's
  title bar (`.label`, the frame bar's title piece, whose click escalates to the strip → `pinPopUp`) — takes the lifetime
  to `'persistent'`, so a later desktop click no longer dismisses it. The inverse of cascade auto-close. ⚠ The pinned menu
  is then a WINDOW, not a menu with a tighter shadow: skin is `f(lifetime, parentage)` (program ruling C4), so the strip
  swaps its rounded header for a window title bar with close + collapse, the body swaps the menu box for the boxy one, and
  the shadow becomes the desktop shadow — expect all of that in the after shot.
- **A menu carried into a panel becomes a CARD in it** (`macroSubMenuDroppedIntoPanelPinsItself`): the container sibling of the
  header-click pin above. Float-drag a transient pop-up (here the world menu's "Demo" sub-menu, titled "make a widget") OUT of its
  parent by its HEADER: the GRAB is what takes its lifetime to `'persistent'` (`FrameWdgt._reactToBeingGrabbed`, program ruling C8), so
  it survives the later dismissal wherever it lands. Release it INSIDE a `PanelWdgt` and `ActivePointerWdgt.drop` re-parents it under the
  panel (`_acceptsDrops:true`) — but ⚠ **a frame is a deliberate-embed payload, menus included**, so the release must be DWELL-ARMED
  (`yield 600` before the mouse-up, the non-scaled linger of the window-drop family); an unarmed release lands it on the WORLD at the
  release point instead. Nested and persistent, it wears the CARD manifestation (flat body, internal strip, no shadow). Open the sub-menu with
  `@moveToItemOfMenuAndClick_InputEvents (@getMostRecentlyOpenedMenu()), "Demo"` and capture `subMenu =
  @getMostRecentlyOpenedMenu()` while fresh, HOLDING the reference (the next mouseUp clears `freshlyCreatedPopUps`). **The
  FLOATING-vs-CLIPPED transition is the visible tell** (and is what the recording shows): grab by the HEADER and carry it on top of the
  panel with the held-button idiom — `@moveToAndMouseDown_InputEvents subMenu.label.center()` (press the header — a press on the body
  would hit a menu item; a press-then-MOVE is a grab, a CLICK would pin in place) → `@syntheticEventsMouseMove_InputEvents (panel point),
  "left button"` → screenshot WHILE held (the floating sub-menu is a hand-child drawn UNCLIPPED, overflowing the panel's bottom edge, and
  already wearing the window manifestation the grab gave it; the move just re-anchored the dwell, so the charge ring under it is empty) →
  `yield 600` → `@syntheticEventsMouseUp_InputEvents()` (the release arms and embeds it, now CLIPPED by the panel) → screenshot. image_1
  sub-menu cascading beside the empty panel → image_2 MID-DRAG floating on top, unclipped/overflowing → image_3 embedded as a card, now
  clipped, world menu STILL up → image_4 world menu dismissed (only then), the carried menu survives. Drop high (~`[0.5,0.1]`) so the overflow
  (floating) vs clip-at-the-edge (dropped) difference is pronounced.
- **A menu pinned in a SCROLLABLE panel is live scrolling content** (`macroMenuPinnedInScrollPanel`): the ViewportWdgt
  sibling of the carry-into-a-container entry above. Drop the demo sub-menu into the demo "Viewport" (350x250 `ViewportWdgt`
  via `world.create`; locate it with `@findTopWidgetByClassNameOrClass ViewportWdgt` — its getTextDescription says
  "Panel", so pass the CLASS, not the string) and the taller-than-viewport menu is CLIPPED and makes the panel's own
  `panel.vBar` appear. Thereafter it behaves as ordinary content that is still a LIVE menu: move the panel by an empty
  corner (`[0.93,0.05]` — the spare width right of the ~140px menu is the clean grab area; don't narrow the panel) and the
  menu travels; `@dragSliderButtonToFraction_InputEvents panel.vBar, [0.5,0.85]` scrolls it (the header slides out past the
  viewport top); and a click on one of its still-visible items (`@getTextMenuItemFromMenu subMenu, "Color palette"`
  — the subMenu reference captured before the drop stays valid through re-parenting and scrolling) still fires, the created
  palette riding the hand onto the desktop. Check the clicked item is INSIDE the viewport after the scroll (a clipped-away
  item can't be hit). No new verb.
- **A menu in a WINDOW in a scroll-STACK is still a live menu** (`macroMenuInWindowInScrollStackStaysLive`): the
  double-wrapping composition of the carry-into-a-container and in-panel-liveness entries. Drop the demo sub-menu by its HEADER into an
  empty internal window: the grab has already made it persistent, the placeholder accepts it, `_reactToChildDropped` adopts + retitles — and the window
  WRAPS down around the menu's natural narrow-tall shape (the wrap law applies to menus too; the preset extent is discarded).
  Drag that window by its TITLE BAR into a constrained scroll-stack: the stack CAPS a cell at its content width and does not
  stretch a narrower one, so the cell keeps the window's wrapped width; the tall cell overflows the viewport (scrollbar
  appears), a wheel slides the whole cell — bar and menu — under the viewport top, and a click on a still-visible item (`getTextMenuItemFromMenu`, by its exact label, on the subMenu
  reference captured BEFORE the drop — it survives both re-parentings) still FIRES, the made morph riding the hand to the
  desktop. GOTCHA: the header-drag's RELEASE point must be clear of every menu of the still-open world-menu cascade — a release
  over the cascade silently re-absorbs the dragged sub-menu (unpinned) and the later dismissal click destroys it. No new verb.
- **Pop-up (prompt/menu) shadow on drag** (`macroPromptShadowFollowsOnDrag`): a `PromptWdgt` (a framed citizen of `FrameWdgt`)
  casts a drop shadow like every transient frame (`FrameWdgt.popUp → addShadow`: the theme's one desktop shadow, `Theme.desktopShadowOffset`/`desktopShadowAlpha`). Drag it by its TITLE
  BAR: `@syntheticEventsMouseMovePressDragRelease_InputEvents prompt.label.center(), dest` (a press-drag GRABS the whole
  pop-up; a CLICK on the header would PIN it; dragging the CENTRE hits the inner field/slider). ⚠ That first grab is also what makes it
  PERSISTENT (C8), so from then on it rests as a WINDOW; on each drop `FrameWdgt._reactToBeingDropped` re-runs `_updatePopUpShadow`, so
  the shadow renders correctly at every position. Capture `prompt` fresh right after it opens.
- **Menu shadow is correct WHILE dragging and AFTER drop** (`macroMenuShadowCorrectWhileAndAfterDrag`): the mid-drag companion of the
  prompt-shadow entry above. A popped-up TRANSIENT menu casts the at-rest desktop shadow (`FrameWdgt.addShadow` → the theme's `desktopShadowOffset`/`desktopShadowAlpha`, the one every desktop object wears); while
  it is FLOAT-DRAGGED the grab swaps in the lifted drag shadow (`ActivePointerWdgt.grab` → addShadow offset (6,6) α0.1 — larger and
  fainter); on drop `FrameWdgt._reactToBeingDropped` derives the shadow the new home calls for — and since the grab already made it
  furniture, that is the desktop shadow of a WINDOW, not the pop-up one it opened with. The difference is an OFFSET/ALPHA change on pickup, NOT clipping
  at the screen corner (the positive down-right offset is never clipped at the top-left). CAPTURE THE MID-DRAG FRAME with the held-button
  idiom: `@moveToAndMouseDown_InputEvents menu.label.center()` (press the header — a press-then-MOVE is a grab; a CLICK would PIN it) →
  `@syntheticEventsMouseMove_InputEvents dest, "left button"` (move while held → grabs+carries the menu) → screenshot (button STILL held)
  → `@syntheticEventsMouseUp_InputEvents()` → screenshot. image_2 (held, lifted shadow) and image_3 (dropped, at rest) sit at the SAME
  position, so what differs between them is the shadow alone — the three dataHashes differ, so the change is real and deterministic. (Held-button
  screenshot idiom proven by `macroSliderButtonStateColors`, which captures a button mid-press/mid-drag.)
- **A pinned menu's shadow is untouched by bringToForeground** (`macroPinnedMenuKeepsCorrectShadowWhenBroughtToForeground`):
  completes the shadow trio (drag + prompt entries above). Raising a pinned menu must repaint the SAME shadow its window
  manifestation already carries, not re-apply the pop-up one it opened with. The user raise is a click on the menu's HEADER: `Widget.pressBegan` (`:2678`) calls
  `bringToForeground` (`:2664`, `rootForFocus().moveAsLastChild()` — so any click on the menu raises the WHOLE menu), and the
  strip's own pin gesture (`FrameBarWdgt.activated` → `frame.pinPopUp`) fires only while the frame is TRANSIENT, so a
  click on an ALREADY-pinned menu raises it and leaves its lifetime — and its shadow — exactly as they are.
  Two observables: with NOTHING overlapping, the raise is a pixel-perfect NO-OP (before/after shots share a
  dataHash — aim every header click at the header's CENTRE so the pointer ends identically placed, no parking moves needed);
  then a rectangle made the user's way (a second world menu → "Demo" → "Rectangle") is carry-dropped OVERLAPPING the menu,
  and one more header click lifts the menu above it with the tight shadow painted over the rectangle. The on-menu drop is
  safe twice over: a menu does not accept drops (`Widget._acceptsDrops:104` false; `dropTargetFor` walks up to the world, so
  the rectangle lands as a world child ABOVE the menu), and the drop CONSUMES the mouse-down
  (`ActivePointerWdgt.processPointerDown:372` → `drop()`, button nulled) so no `pressBegan` reaches the menu to raise it
  prematurely — while the same drop still dismisses the unpinned creation menus (the pinned one survives). The recording
  drove the raise via a console eval of "@bringToForeground()" — the header click invokes the same method, minus the console
  fixture noise. No new verb.
- **Pick a colour / set transparency via a popup**: colour: `"Color…"` opens a colour-picker prompt — capture
  `picker = @getMostRecentlyOpenedMenu()`, click `picker.topWdgtSuchThat((m)-> m instanceof ColorPickerWdgt).colorPalette`
  at `[fx,0.5]` (saturated; the palette is `hsl(360·fx,100%,50%)`), then `@clickPromptButton_InputEvents picker, "OK"` (a prompt's OK is a BUTTON: the row verbs cannot see it).
  COLOUR-PICKER TRAP: a `ColorPickerWdgt` holds both a hue×lightness `.colorPalette` and a thin `.grayPalette`, and both
  are `PaletteWdgt`s (SIBLINGS — a gray palette is-not-a colour palette), so reach the colour one via the `.colorPalette`
  accessor rather than by searching the subtree for a palette. Each palette also draws a ring where its own current
  choice sits on it, so a screenshot of a picked palette shows the pick, not just the field. transparency:
  `"Transparency…"` opens a `PromptWdgt` —
  `@clickOnSliderTrackAtFraction_InputEvents (prompt.rowsPanel.children.filter((m)-> m instanceof SliderWdgt))[0], [fx,0.5]`
  then its "OK". ⚠⚠ **Scope a slider search to `rowsPanel.children`, never the pop-up's whole subtree.** A pop-up keeps its
  rows in a scroll frame, so its subtree ALSO holds that frame's two scrollbars — themselves `SliderWdgt`s — and a
  `topWdgtSuchThat`/subtree search silently picks one of those. It fails SILENTLY in the worst way: the gesture "works",
  the prompt closes on "OK", and only the target's unchanged alpha shows it (a box that should be translucent stays
  opaque). Same rule for any "find the widget of kind K inside this pop-up" search.

- **Reach a row in an OVER-TALL menu** (`macroOverTallMenuScrollsToReachItsLastRow`): a pop-up is bounded to the world
  and SCROLLS its rows, so a menu with more rows than fit is capped at the world's height and grows a vertical
  scrollbar (`PopUpRowsViewportWdgt.preferredExtentForWidth` caps the rows' hug at the world minus the frame's own
  chrome, and the frame sizes itself from that measure). ⚠ **A macro brings a row past the fold into view before
  pressing it** — `bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, "<label>")` (or
  `(@rowOfMenuStandingFor menu, widget)`), on the menu captured before it — because the row is LOCATED by a tree walk
  (which finds it wherever it is, in view or not, and scrolls nothing) but PRESSED at its centre; a press aimed at a
  row that does not show WHOLE is refused with **MENU ROW OUT OF VIEW**, naming the row and how far past which edge of
  the shown rows it reaches (WHOLE, as for a list row: a clipped row shows only part of itself, a row past the fold not
  its centre at all). The verb is one wheel over the rows by the delta that centres the row, then
  `assertMenuRowInView`; it queues nothing for a row that already shows, so a step may say it for any row it presses.
  A test whose SUBJECT is the scrolling wheels the menu itself (`@wheelOn_InputEvents menu, 3000`: a delta far larger
  than the overflow lands the menu at its travel limit whatever its exact row count, so the test asserts "scrolled to
  the end" rather than becoming a tripwire for anyone who adds an unrelated menu row) and reads the row's own screen
  bounds inside the rows viewport's as its value. Which menus overflow is the world's height against their rows': at
  the 1920×880 harness with its 44 px rows, a `TextWdgt`'s own menu ("Bold" lies just past its fold), a slider's
  ("Connect" past it), a paragraph's and the world's Demo menu all do. The verb's contract — found where it is,
  refused while clipped, pressed once in view, in both directions — is `macroAMenuRowPastTheFoldIsPressedOnlyOnceInView`.
- **Popup repositioned to stay on-screen** (`macroMenuRepositionsToStayOnScreen`): a popup is never clipped by the
  world edge — it is shifted to stay fully visible. `FrameWdgt.popUp` puts the popup's top-left at the requested
  point, then `@_moveWithin world` (→ `Widget._moveWithin`, `:1337`) CLAMPS it into the world
  rectangle (right/bottom shifted in first, top/left nudged last so a too-big popup still shows its top-left). It is
  unconditional, self-protecting (can't end up off-screen), and universal to every pop-up. Demonstrate with the
  bare-desktop right-click (the world menu) at three points via `@moveToAndClick_InputEvents pt, "right button"` using the
  LIVE `world.right()`/`world.bottom()`: comfortable (menu at the pointer, the baseline), near the right edge (menu shifts
  LEFT), near the bottom-right corner (menu shifts UP and LEFT). The shift away from the pointer is what proves it.
  (Distinct from `macroMenuFromFramedItemNotClipped`, where a popup escapes a CONTAINER frame's clip — not the screen edge.)
- **Menu from a framed item is not clipped by the frame** (`macroMenuFromFramedItemNotClipped`): a context menu opened
  from a widget INSIDE a clipping frame overflows the frame and is drawn in FULL — a context menu is a WORLD-level popup
  (`ActivePointerWdgt.openContextMenuAtPointer` `:104` → `buildContextMenu()` → `popUpAtHand()` → `FrameWdgt.popUp(hand,
  world)`, attached to the WORLD), and clipping (`ClippingWdgt`) only crops a frame's own DESCENDANTS,
  so a world-level sibling menu drawn over the frame is never clipped by it. Build a narrow `PanelWdgt` (a clipping frame)
  with a child straddling an edge (cropped → proves the clip is active) and an inner item; `@moveToAndClickAtFractionOf_InputEvents
  innerItem, [0.5,0.5], "right button"` opens the item's hierarchy menu (one row per ancestor — a non-world child →
  `buildHierarchyMenu`), which overflows the frame's edge in full while the frame still crops its own child. The
  frame-clip counterpart of macroMenuRepositionsToStayOnScreen (which is about the SCREEN edge). The recorded original
  (poppingUpSubMenuNotClipped) used an inspector's clipped list column; a plain frame demonstrates the same point.
- **A duplicated menu is born pinned** (`macroDuplicatedMenuAutoPinsOnDesktop`): right-clicking a menu ITEM raises that item's
  ancestor hierarchy menu (a row for the item, a row for its menu); drilling the MENU's row, found by the menu
  (`@moveToRowOfTopMenuStandingForAndClick_InputEvents desktopMenu`), → "Duplicate" runs the MENU's own
  duplicate — `Widget.duplicateMenuAction`, which adds the copy to the world at the original's position + (10,10) and leaves it
  there. `FrameWdgt.fullCopy` sets the copy's lifetime to `'persistent'`, so `isPersistent()` is true the
  instant the copy exists — pinned from birth, with no drop involved. Show the differential with an explicit unpinned FOIL: leave the
  duplicate standing where it was born (top-left), re-open a NORMAL world menu on the right
  (`@moveToAndClick_InputEvents pt, "right button"`), screenshot the two menus, then ONE
  `@moveToAndClick_InputEvents emptyPt, "left button"` outside both — the unpinned foil closes, the pinned duplicate
  survives. GOTCHA-TURNED-GIFT: the ORIGINAL world menu CLOSES during the duplicate navigation (eyeball-confirmed), so it can't be the
  contrast — but that is also why the +10,+10 copy needs no carrying: there is nothing left underneath it, so it reads cleanly on its
  own and an explicit fresh foil supplies the contrast. (Baseline of a normal menu closing on an outside click: macroMenusCloseOnMouseDownOutside.)

## Windows (chrome + content)

- **Window-chrome buttons** (`macroWindowsEmptyClosing` / `…Collapsing…` / `…Resizing`): reach a window's OWN control by
  reference, not by hunting coordinates — `@closeWindow_InputEvents win` (`.closeButton`, a CloseIconButtonWdgt),
  `@collapseOrUncollapseWindow_InputEvents win` (`.collapseUncollapseSwitchButton` — the SAME verb collapses or uncollapses
  per current state), `@resizeWindowBy_InputEvents win, (new Point dW, dH)` (drags the `.resizer` grip, a non-float drag
  → setExtent, so the extent changes by exactly that delta; `@resizeWindowTo_InputEvents win, extent` for an absolute one).
  A window stops the drag at `win.smallestExtentKeepingMyControlsUsable()`: a strip carrying a title keeps close, collapse
  and its edit toggle whole (`macroGripKeepsTheTitleStripWhole`), each engaged docked bar keeps its one-slot run and stays
  inside (`macroGripStopsWhereDockedBarsStayUsable`), so a drag past it lands exactly there: state a far-too-small extent
  and assert that floor. Code still sets any extent (`win.setExtent`); in view mode the bands ask no floor, the strip
  still does.
- **A collapsed bar's grip, and the bar's own width** (`macroCollapsedBarGrip`, `macroCollapsedBarHasTheWindowsWidth`):
  the collapsed-bar follow-on to the chrome-button entry above. A collapsed `FrameWdgt` keeps its `.resizer` while the bar has
  room beside its pieces (`FrameWdgt.offersAResizeHandle`, `shortestBarKeepingMyGrip`: 129 px for close + collapse), so the
  ordinary `@resizeWindowBy_InputEvents win, delta` drives it. The drag sizes the BAR'S OWN width (`barsOwnWidth`): the bar keeps
  its height whatever the delta's y, the window comes back at the extent it had, and the bar goes back to that width at each
  collapse, also after the window has been resized. Past the floor the bar stops at `shortestBarKeepingMyGrip()`, so state a
  far-too-big delta and assert the floor. A press that travels less than `grabDragThreshold` is the bar's TAP, which expands the
  frame (ruling C17), so `@moveToAndClick_InputEvents win.resizer` expands. Under a finger, a tremble needs
  `@syntheticEventsTouchDrag_InputEvents`: the raw press-drag-release verb HOLDS first, and a hold on chrome opens its context
  menu, which consumes the click. The hand fires `activated` after a drag too when the release lands on the pressed widget, so to
  prove a drag is no tap, release it at its origin: `@moveToAndMouseDown_InputEvents win.resizer`,
  `@syntheticEventsMouseMoveWhileDragging_InputEvents` out and back, `@syntheticEventsMouseUp_InputEvents()`. A bar with no room
  gets its grip from a width set in code (`win.setWidth`), since there is no grip to drag; it comes and goes at exactly the
  floor. Assert `"ew-resize"`, not `"nwse-resize"`, on a hovered bar grip, behind `unless @fingerMode()`. To press a bar and be
  sure of a MOVE, aim clear of the corner: `titleGrabPoint` already does. A band collapsed in its dock and lifted out carries its
  edit toggle at that corner, so it shows no grip at any width. No new verb.
- **A toolbar window's bar crosses its run** (`macroToolbarWindowBarCrossesItsRun`, decision record
  `docs/archive/toolbar-grid-and-bar-run.md`): open a floating toolbar with `world.openFrameHuggingPayload (new TextToolbarWdgt),
  point` (it hugs a tall column) and SHAPE it with its own grip, `@resizeWindowTo_InputEvents win, extent`: wider than tall puts
  its bar down its left and its grip strip down its right, taller than wide puts the bar across its top, and the grip keeps its
  corner, so the verb works across the flip. Read the bar's side from public geometry (`win.bar.width()`/`height()` against the
  strip's thickness, `frameBorderWidth + barIconSize + barRuleWidth`), the title from `win.label.isInCollapsedSubtree()`, the grip
  strip from where the payload stops (`win.right() - win.contents.right()`), and the toggle's direction from its box
  (`win.editButton.height() > win.editButton.width()`); the private `_runAxis`/`_barAxis` are not for macro source. A tap on the
  standing toggle is `@moveToAndClick_InputEvents win.editButton`, read back with `win.isInEditMode()`. `titleGrabPoint` samples a
  bar down a side along its length, so a side bar whose buttons cover its middle is still taken by its margin. ⚠
  `assertValuesEqual` compares with `is`: compare two values at once as `[a, b].join()` on both sides, never as bare arrays.
  No new verb.
- **Duplicating a COLLAPSED window keeps state, extent and content** (`macroDuplicatedCollapsedWindowKeepsStateAndContent`):
  the chrome-state axis of the duplicate family (menu duplicates: the born-pinned entry; composite duplicates keep wiring: the
  slider/inspector entries). A collapsed `FrameWdgt` stores its pre-collapse geometry (`@extentWhenCollapsed` /
  `@contentsExtentWhenCollapsed`, `FrameWdgt._beforeChildCollapsed`) and keeps its adopted `@contents` attached — `fullCopy` deep-copies all
  of it, so the duplicate is BORN COLLAPSED (same content-derived title) and uncollapsing the COPY restores the COPIED stored
  extent (the CONTENT-WRAPPED one — the window shrank around its rectangle on adoption) and reveals the copied content, leaving
  the original bar untouched. Reach "Duplicate" through the ancestor HIERARCHY menu: a right-click on the bar lands on a chrome
  CHILD (label/background), so step into the WINDOW's row first, by the window
  (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, win`); then the standard carry-drop (no-button move + click).
  Locate the copy STRUCTURALLY (`world.topWdgtSuchThat` on class + position) — original and copy share their title. No new verb.
- **Window drop = DWELL-TO-ARM** (`macroInternalVsExternalWindowDrop` + the drag-embed dwell family — spec
  `docs/specs/drag-embed-interaction-spec.md` §6/§7): a WINDOW payload (`requiresDeliberateEmbedding → true`) embeds into a
  container ONLY after a **dwell** — held still over an eager/willing candidate for ≥ `dwellToArmMs` of elapsed EVENT-time
  (`ActivePointerWdgt._updateDragEmbedStateMachine`; the release is itself an evaluation point). `ActivePointerWdgt.drop` branches
  on the armed bit: armed → nests (`@dropTargetFor`); unarmed → lands on the WORLD at the release point; over a VIEW-MODE
  (reluctant) container → also lands on the WORLD at the release point (the container refuses; no offset, no pill — the
  offset-landing + land-and-offer pill were DROPPED 2026-07-06). The old
  internal/external gate is GONE (`FrameWdgt.wantsToBeDropped` no longer decides nesting — Phase 5 derives `@internal`). **KEY
  DETERMINISM CONSTRAINT:** `MacroToolkit.queueInputEvent` SCALES `event.time` by `spanFactor`, so the arming linger MUST be a
  NON-SCALED numeric `yield N` — a scaled linger would arm at one speed but not another. To ARM: carry over
  the candidate (`win.pickUp()` + no-button `@syntheticEventsMouseMove_InputEvents`), `yield <past dwellToArmMs>`, then drop it where
  it rests (`@dropCarriedWidgetHere_InputEvents()`) — the frozen hold arms on release. The hold is the macro's SCHEDULE, never the
  waits' wall-clock length (the macro input clock, `src/macros/CLAUDE.md` "Playback speed"): the `yield N` adds exactly N, and a
  release after a drain or a screenshot holds the carry's rest plus `MacroToolkit.stepGapMs` (16) — so a hold that must stay
  UNDER `dwellToArmMs` is safe after any wait, under any load. An explicit hold inside the carry's own step is
  `@dropAfterHoldingStill_InputEvents <ms>` (`…ReleaseWhileChargingLandsOnWorld`). To assert deterministically: assert the armed
  LABEL (binary) or an EMPTY ring (elapsed ~0), NEVER a partial ring (it quantises nondeterministically across densities); and
  avoid a post-drop frame captured right after a rapid move→release (the charging ring's invisible alpha=0 teardown residue can
  differ between capture/run at dpr2 — assert a mid-drag state instead). Prove nesting with `panel.moveTo …` (only the nested
  window travels). This test is the armed/unarmed PAIR (two identical windows: one released at once → world, one held then
  released → nests). Family: `macroDragEmbedWindowLingerArms` / `…TransitNeverArms` (Phase 2 visuals),
  `macroDragEmbedArmedPersistsWhileAiming` / `…CandidateChangeResets` / `…ReleaseWhileChargingLandsOnWorld` (Phase 3),
  `macroDragEmbedStillHoldReleaseArms` (Phase 6 — the isolated S2 arms-on-release witness: exactly two events
  `dwellToArmMs` apart with NO move between, so the RELEASE itself is the evaluation point that arms; `…LingerArms`
  instead nudges 3px within the radius to arm mid-hold so it can screenshot the armed LABEL).
- **Dwell-embed a window by its TITLE BAR** (`dwellDragWindowByGrabToEmbed_InputEvents_Macro grabPoint, destPoint` —
  `macroMenuInWindowInScrollStackStaysLive`, `macroWindowCellsInConstrainedScrollStackReflow`,
  `macroSimpleDocumentHandlesInspector`): the press-drag-release counterpart of the pickUp+click carry, for a window that
  must NEST via a title-bar drag. It presses at `grabPoint` (the window grabs past `grabDragThreshold` and rides the hand),
  drags to `destPoint`, LINGERS past `dwellToArmMs` (non-scaled `yield`), then releases → the release arms and embeds. The plain
  `@syntheticEventsMouseMovePressDragRelease_InputEvents` drops a window with NO linger → after the rule flip that lands it on
  the WORLD; use THIS verb wherever a window must nest into a NEW container (grab point + dest identical, so the nested result is
  byte-identical — only the torn-down-on-release linger differs). ⚠ REPOSITIONING a nested window WITHIN its own container is the
  EXCEPTION — Phase 3.5 sticky re-embed (below) keeps it nested with a PLAIN no-dwell drag; only embedding into a NEW container (or
  from the desktop) needs this dwell verb.
- **Sticky re-embed = reposition a nested window with NO dwell** (`macroDragEmbedRepositionNestedWindowStaysWithoutDwell` — spec
  `docs/specs/drag-embed-interaction-spec.md` §7/§12, plan Phase 3.5): after the rule flip an unarmed window release normally lands
  on the WORLD, but `ActivePointerWdgt.drop`'s window/not-armed branch first checks `@dropTargetFor wdgtToDrop is @grabOrigin.origin`
  (the PRE-grab container — `situation()` captured it at grab time, since the live `.parent` is the hand) and, if so, keeps the window
  nested there (no dwell, no offset). So a plain `@syntheticEventsMouseMovePressDragRelease_InputEvents` on the title bar REPOSITIONS a
  nested window inside its own container without detaching it — which is why `macroScrollPanelUpdatesCorrectlyOnCollapsingAndUncollapsing
  AndClosingWindow`'s reposition drags are the plain (no-dwell) form, byte-identical to pre-rule-flip. The plain drag never arms (its
  linger origin re-anchors every ~7px of travel), so it is unarmed at every speed; sticky is the ONLY thing keeping it nested. Prove
  each outcome by MOVING the relevant container and seeing whether the window travels: reposition-within → travels (sticky); drag OUT to
  desktop → stays behind (detached to world); drag into a DIFFERENT container → stays behind (lands on world on top, no sticky since the
  target isn't its container). ⚠ Take every screenshot AFTER the settling `container.moveTo`, never the raw post-drag-release frame (the
  charging-ring invisible-alpha teardown residue can differ at dpr2 — same caveat as the DWELL-TO-ARM entry).
- **Internal window dropped INTO a window → becomes its content** (`macroInternalWindowDroppedIntoWindowFits` /
  `macroResizeWindowContainingInternalWindow`): drop an internal window over an EMPTY external window — `FrameWdgt._addNoSettle`
  re-parents it as FRAME CONTENT, `_positionAndResizeChildren` (`:384`) COUPLES their bounds (the free-floating
  OUTER window sizes itself to WRAP the content + chrome), relabelled "window with an internal window". Then
  `@resizeWindowBy_InputEvents` resizes the outer and the inner content stretches to fill (the resizer lies in the
  outer window's grip strip, below the inner window). Shared fixture verbs: `buildExternalAndFreeInternalWindow_Macro()` (`return
  [extWin, intWin]`) + `dropInternalWindowIntoExternalWindow_InputEvents_Macro extWin, intWin` (`return extWin`) — see
  "Composing macros" in CLAUDE.md (one test owns the composite screenshot, the other reuses the fixture without re-shooting).
- **Close an inner (nested) window → the outer survives and stays reusable** (`macroClosingInnerWindowKeepsOuter`): the lifecycle
  follow-on to the bullet above. Once an internal window is the outer window's `@contents`, `@closeWindow_InputEvents intWin`
  (clicks the INNER window's own `.closeButton`) closes only it; the outer's `_reactToChildRemoved(child)` (`FrameWdgt`)
  detects `child is @contents` and calls `_resetToDefaultContents` — re-enabling drops and restoring the
  `FrameContentsPlaceholderText` ("Drop a widget in here") + the "empty window" label. The outer window is NEVER closed and stays
  functional: a fresh `@dragWidgetTo_InputEvents clock2, extWin` is accepted as its new content (relabelled "analog clock"). Build via
  the shared `buildExternalAndFreeInternalWindow_Macro()` and put an `AnalogClockWdgt` in the inner window with `intWin.add (new
  AnalogClockWdgt)` BEFORE `dropInternalWindowIntoExternalWindow_InputEvents_Macro extWin, intWin`. Three checkpoints (nested → inner
  closed, outer is a placeholder again → fresh clock dropped in) prove closing a CHILD window does not close its PARENT, which remains
  reusable. **DETERMINISM (this test is the one that exposed the SWCanvas cross-engine trig bug):** its nested clocks rendered 1–3 px
  differently between Safari's JavaScriptCore and Chrome's V8, because the platform `Math.sin/cos/atan2/acos` differ by ~1 ULP across JS
  engines and SWCanvas feeds them into `rotate()`/`arc()` flattening + the `acos`-driven arc segment count (axis-aligned window chrome,
  which avoids trig, matched byte-for-byte — the tell). FIXED at the framework level: the build installs `runtime-prelude/deterministic-
  trig.js` (a pure-arithmetic fdlibm port, only `+−×÷`/`sqrt`) over `Math.*` before any rendering, so all curved/rotated SWCanvas output
  is bit-identical on every engine (measured: matches native V8 pixel-for-pixel across the whole suite — a drop-in). So a dynamic
  `AnalogClockWdgt` is safe as a screenshot fixture; no need to swap it for a static stand-in. (A brief detour DID swap the clock for a
  static box; that masked the symptom — the right fix was making the engine deterministic, not avoiding curves.)
- **Window resizes to its content** (`macroWindowResizesToTextContent`): an empty `new FrameWdgt()` adopts a dropped
  widget as content and a free-floating window sizes itself to WRAP it. Drop a wrapping `SimpleTextWdgt` via
  `@dragWidgetTo_InputEvents text, window`, then `text.setText longerString` ⇒ window grows, `shorterString` ⇒ shrinks. No caret
  editing — `setText` is enough. The content-driven converse of the handle-driven window resize.
- **Window with COMPOSITE (stack) content follows EVERY mutation; a SCROLL-panel content follows NONE**
  (`macroWindowWithSimpleVerticalPanelResizesAsContentChanges`): with a `VerticalStackPanelWdgt` as window content the
  chain is cell → stack wraps its cells → `_positionAndResizeChildren` wraps the window: dropping a wrapping lorem in resizes the
  window AROUND the re-wrapped cell, dropping an icon ON a cell inserts it AFTER the cell whose span contains the drop point
  (the document-stack insertion rule) and GROWS the window, Enter×3 at a caret inside a cell grows it again, and deleting the
  cell through its hierarchy menu (right-click the nested cell → its own row, found by the cell, reading "Text" → "Delete") COLLAPSES the window
  around what remains. The CONTRAST: a `VerticalStackViewportWdgt` content (its ctor SEEDS a default "A small
  string / here another." paragraph, calls `disableDrops()` on the panel so drops route to the inner stack, and sets the
  inner stack `isLockingToPanels = true` so dragging it carries the WHOLE panel) absorbs overflow by CLIPPING — drop a big
  lorem after the seeded paragraph and the window's bounds are IDENTICAL before/after (no scrollbar at rest; the windowed
  scroll panel also adds the pencil/editing chrome to the titlebar). Fixture via the very creator methods the menu items
  call (they live on the guarded dev-only `DemoMenus` collaborator, reached as the `demoMenus` global):
  `demoMenus.createVerticalStackPanelWdgt()` ((35,30) 370×325), `demoMenus.createVerticalStackViewportWdgt()`
  ((430,25) 370×325), `demoMenus.createNewWrappingSimpleTextWdgtWithBackground()`, and `world.create new HeartIconWdgt`
  (carried on the hand exactly like the "Heart icon" menu item — drop it where it
  should land with `@dropCarriedWidgetAt_InputEvents point`). No new verb.
- **Handle-resizing a wrapping-text window: width from the USER, height from the CONTENT**
  (`macroWindowWithPlainWrappingTextResizingFollowsContentSize`): the HANDLE-driven axis of the entry above. With a wrapping
  `SimpleTextWdgt` as window content, a `@resizeWindowBy_InputEvents` drag only decides the WIDTH: the text re-wraps to
  the new measure and the window's height snaps to the re-wrapped content, IGNORING the release point's y — widen (+140) and the
  window ends SHORTER than where the handle was released; narrow hard (to ~190) and it grows hundreds of pixels PAST the release
  point (off the canvas bottom — keep that clipping, the original's last shot had it; the visible release-vs-bottom gap IS the
  assertion). Fixture reuse: `demoMenus.createNewWrappingSimpleTextWdgtWithBackground()` builds the canonical two-paragraph
  yellow lorem VERBATIM (the 'Simple plain text wrapping' menu item's own creator — locate it after with
  `@findTopWidgetByClassNameOrClass SimpleTextWdgt`); dropping the 500-wide lorem into a window wraps the window past the
  canvas's right edge — recover with the real user gesture, a TITLE-bar drag (`win.label.center()` + press-drag-release), not a
  programmatic move. No new verb.
- **Window CONTENT resize — free vs fixed width** (`macroWindowContentResizesFreely` / `macroWindowContentKeepsFixedWidth`): a
  dropped widget becomes `@contents`; on a window resize `FrameWdgt._positionAndResizeChildren` (`:384`) resizes it per its
  `FrameContentLayoutSpec`'s `canSetWidthFreely`/`canSetHeightFreely`. A `CircleBoxWdgt` has BOTH free → fills both dims; a
  `SliderWdgt` keeps a FIXED width (`initialiseDefaultFrameContentLayoutSpec` makes width un-free) → stretches only in height,
  centred. DROP GOTCHA: a CircleBoxWdgt drops fine with `@dragWidgetTo_InputEvents circle, win` (centre grab — no sub-widget),
  but a SliderWdgt must be dropped with `slider.pickUp()` + `@dropCarriedWidgetAt_InputEvents point`
  (`@dragWidgetTo_InputEvents` would grab the slider's CENTRE = its BUTTON at value 50, moving the button not the slider).
- **Window CONTENT resize — aspect-CONSTRAINED (stays square)** (`macroClockInWindowKeepsSquareOnResize`): the third window-content
  case after free/fixed-width. An `AnalogClockWdgt` as window content keeps a SQUARE aspect at every window size — its
  `initialiseDefaultFrameContentLayoutSpec` sets `canSetHeightFreely=false` (`AnalogClockWdgt.initialiseDefaultFrameContentLayoutSpec`) and it overrides
  `_setWidthSizeHeightAccordingly` to `@_applyExtent new Point newWidth, newWidth` (`:36`) so width drives an EQUAL height; so
  `FrameWdgt._positionAndResizeChildren` sizes the content from the recommended WIDTH and SKIPS the free-height branch (`:466-468`, gated
  on `contentsRecursivelyCanSetHeightFreely`). Build `new FrameWdgt()` + `new AnalogClockWdgt` (self-sizes — no extent
  needed), drop the clock in with `@dragWidgetTo_InputEvents clock, win` (centre grab — no sub-widget), then
  `@resizeWindowBy_InputEvents win, …` OUT and IN — the clock stays circular/square both ways. Also the first DYNAMIC content
  (the clock, frozen during playback like the anchor test) inside a container.
- **Dropping INTO a NESTED window — and the square constraint through TWO layers**
  (`macroWindowWithAClockInAWindowConstructionTwo`): a window's drop gate only closes once it has REAL content — the ctor
  calls `disableDrops()` only when built WITH contents (`FrameWdgt.coffee:65-68`) and `_reactToChildDropped` does it on the first
  real drop (`:264-268`) — so an internal window ALREADY adopted as an external window's content still ACCEPTS a drop while
  empty: `@dragWidgetTo_InputEvents clock, intWin` (the nested inner's centre is its placeholder) makes the clock the INNER
  window's content (the inner relabels "analog clock", the outer keeps "window with an internal window"), and the aspect
  constraint then propagates through BOTH layers — `@resizeWindowBy_InputEvents extWin, …` re-fits the inner to the
  outer's content area and the clock stays SQUARE within the inner (the clock-square entry above, one nesting deeper).
  Fixture: the shared window-in-window verbs + a frozen `AnalogClockWdgt`. CONSTRUCTION-ORDER NOTE (REP): this is assembly
  order TWO (nest the EMPTY inner first, then fill it in place); order ONE (fill the free inner first, then nest the loaded
  composite) decomposes into beats already asserted — clock-into-a-free-window is the entry above, window-adopts-a-window is
  macroInternalWindowDroppedIntoWindowFits, loaded-composite resizes are macroResizeWindowContainingInternalWindow — which is
  why only order Two has a macro. No new verb.
- **NESTED collapse/uncollapse cascades through window layers — the full resize matrix** (`macroWindowsNestedCollapsingUncollapsing`):
  a window always WRAPS its content, so collapse state CASCADES through nesting. The switch collapses the window's CONTENT
  (`CollapseIconButtonWdgt.actOnClick` → `@parent.parent.contents.collapse()`), the window reacts via
  `_beforeChildCollapsed`/`_reactToChildCollapsed`/`_reactToChildUnCollapsed` (`FrameWdgt.coffee:207-243`, store/restore extents) — with an
  internal window AS the outer's content (wrapping lorem AS the inner's), collapsing the INNER drops the OUTER to bar-plus-bar.
  The test resizes the EXTERNAL window in ALL FOUR (outer × inner) collapse combinations, each followed by the complete,
  step-by-step uncollapsing (a reviewer-requested matrix; the recording itself resized in only two of the four). The two
  regimes: a resize while the outer is UNCOLLAPSED (inner up or collapsed) is REAL — it persists through later uncollapses and
  the text re-wraps to it, both heights following the content, not the drag; a resize while the outer is COLLAPSED touches only
  the BAR (sticky across later collapses) and REVERTS on uncollapse — and what the revert restores depends on the INNER's state
  when the outer collapsed: the full composite (inner was up) or the short bar-plus-bar composite (inner was collapsed), which
  then needs the second, inner uncollapse step to re-inflate fully. (The single-EMPTY-window version of revert/stickiness is
  macroCollapsedWindowBarResizeRevertsOnUncollapse's.) TWO determinism gotchas pinned here: (1) macro shots deterministically
  include the LAST-CLICKED switch's hover, and its tooltip where the test rests the pointer before the shot
  (`restPointer_InputEvents`: the pointer rests on the icon that toggles into view under it, a new carrier, so the click that
  spent the old face's stay spent none of its own — approved convention since macroWindowsEmptyCollapsingUncollapsing), so anchor byte-equality pairs on states produced by the SAME last
  click (no pointer-parking needed) — this test lands two such pairs (its step-by-step double restore == the earlier full state;
  an extra outer round trip == the case-3 restore); (2) a strip glyph wears its strip's ink from the moment it is built
  (`FrameBarWdgt._inkGlyphButtons` sets every state colour at once, `IconButtonWdgt.setGlyphInk`), so a never-repainted
  fixture shot and a post-cycle restore draw the same glyph pixels: a geometry restore byte-matches the pristine fixture shot
  as well as its partner. Fixture: the shared window-in-window verbs + ONE lorem paragraph (same text/colors as
  `createNewWrappingSimpleTextWdgtWithBackground`) dropped into the inner window; drag the composite by its TITLE
  (`extWin.label.center()` + press-drag-release) so taller re-wrapped states stay on-canvas. No new verb.
- **Drop-to-dock: a frame docks into a host's edge BAND** (`macroDockAnyFrame` — spec
  `docs/specs/drag-embed-interaction-spec.md` §4.1): a host frame's four edge bands are drop candidates
  consulted BEFORE its ordinary content, for a FRAME payload only (`EdgeDocks.sideOfferedAt`), so docking reuses
  the exact same dwell-to-arm gesture as nesting a window (the DWELL-TO-ARM entries above) — grab the guest by
  its bar, hold over the band past `dwellToArmMs`, release. Drive it with the SAME verb:
  `dwellDragWindowByGrabToEmbed_InputEvents_Macro (@pointAtFractionOf guest.bar, [0.5,0.5]), bandPoint` — its
  `yield 600` non-scaled-linger idiom is unchanged (a scaled `yield` would arm at one speed only). `bandPoint`
  is an AUTHORED point inside the band: a band is a region of the host's body, not a widget to locate, so
  derive it from the host's own live bounds (e.g. `new Point (host.left()+12), (host.top()+200)` for the left
  band) and pre-assert the offer with `host.edgeDocks().sideOfferedAt bandPoint` — it answers the side string over a band,
  `undefined` over the host's own content (`macroDockAnyFrame` asserts both at the same host), and
  `undefined` everywhere on a host in VIEW mode, which offers no slot (`macroViewModeWindowOffersNoDockSlot`).
  `host.edgeDocks().offerBoxAt(side).center().round()` is the middle of the offer's strip at a side: a place to
  aim, not the picture of the dock. The preview the hand shows during the hold (a wash its host paints:
  `world.highlightRecordsPaintedBy host`, the record over `world.dragEmbedDockBandDeclared.box`) is the band the release makes; assert it against the docked frame's box read
  AFTER the release, never against `boxIfDocked` itself (`macroDockPreviewIsTheBandItMakes`). After the drop
  the docked frame is an ordinary `EdgeDockLayoutSpec` occupant, assertable by MEANING, not pixels:
  `guest.layoutSpec.side`, `guest in host.edgeDocks().framesAt(side)` (a side's list, outermost first: a frame that joins a side
  stands last, nearest the content), no close piece (`!guest.closeButton?`), resizer
  hidden (`guest.resizer.isVisible == false`) — C12's roster-follows-the-spec rule, provable on ANY frame
  regardless of what it started life as (`macroDockAnyFrame` docks a plain `DocumentWdgt` window into a bare
  `PanelWdgt` host — no toolbar involved, proving the mechanism has no toolbar-only special case).
- **A second band joins its side** (`macroSecondBandJoinsItsSide`): a side's bands are a list, outermost first, so
  assert a dock by the list's ORDER (`host.edgeDocks().framesAt("top")` is `[textBar, guest]`, the first still alive) and the
  gap between two bands of a side by an EQUALITY with the gap where sides meet (`b.top() - textBar.bottom()` against
  `leftColumn.top() - b.bottom()`), never a theme dial and never a private term (rule [D]). Guests that should stay
  one cell deep are toolbar windows HUGGED as the product opens them (`world.openFrameHuggingPayload`). A copy's
  bands are its own: `band.parent is copy` and `band not in host.edgeDocks().framesAt(side)`. No new verb.
- **Dock at a SCREEN edge** (`macroAWindowDocksAtAScreenEdge`, `macroBandsShareTheScreenEdges`): the desktop is a dock
  host too, read exactly as a window is (`world.edgeDocks().framesAt(side)`, `offerBoxAt(side)`), and the same dwell
  verb docks there. What a screen-edge test adds is the ROOM (`world.workArea()`): everything the desktop lays out
  moves when it changes, so read each icon's, each window's, the clock's and the bin's place before the dock and
  assert them again after the lift, exactly. A band there is no window (`band not in world.windows()`). A window
  lying along the edge does not hide the offer, and its own edge wins where the two meet
  (`macroAWindowsOwnEdgeWinsOverTheScreens`). In script mode a band at the desktop's edge is still moved by its strip
  (`dragWindowByTitleBy_InputEvents` keeps the gesture for a band in a slot: a `moveTo` would move what its host
  places). A frame held at a screen edge hangs past it and its armed label stands above it, inside the screen:
  picture the ARMED state (the label), never the ring mid-charge, which shows more segments at a slower speed
  (`macroSubMenuDroppedIntoPanelPinsItself` pictures it so).
- **A band leaves as the window it was** (`macroADockedWindowLeavesAtTheSizeItCameWith`): read the frame's and its
  payload's extents BEFORE the dock and assert them after the lift and after "Float", never against a number. A band
  its host built in place carries no record (`!band.layoutSpec.extentAtArrival?`). "Float" pops a band out IN
  PLACE, over its former host: drag it clear before the next press there.
- **Undock by dragging the grip — a PLAIN drag, NO dwell** (`macroDocsToolbarDockSidesAndFloat`): the inverse
  gesture is not a mirror of the drop above. Leaving a slot is the HOST's own opt-in
  (`FrameWdgt.wantsDetachOfChild` grants it to every band its docks hold, `EdgeDocks.letsLeave`, while the host's mode engages
  every dock — the spreadsheet-cell mechanism; a VIEWING host keeps its bands, and a drag on a strip moves the host), so
  an ordinary `@syntheticEventsMouseMovePressDragRelease_InputEvents (@pointAtFractionOf band.bar, [0.5,0.5]),
  destPoint` — no `yield`, no dwell verb — lifts the docked frame straight to the desktop, landing it as an
  ordinary free-floating window (close piece and resizer back the instant it lands — skin is
  `f(lifetime, parentage)`, same rule as the pin-by-header entries above — and its bar where its RUN puts it: a band
  holding a toolbar lands wide, so its bar stays down its side, untitled, as the next entry's test shows). Re-docking it is the drop-to-dock
  gesture again, grabbing the SAME frame's bar. Re-siding WITHOUT detaching is a menu action, not a drag — next.
- **The band's own context menu: re-side and float, on the BAND, never the host** (`macroDocsToolbarDockSidesAndFloat`):
  a docked frame owns its own placement question, so "Dock" → <the other three sides> (`dockSideMenu` →
  `dockAtSide`) and "Float" (`floatOutOfDock` — the one PROGRAMMATIC undock, for keyboard-free use) live in the
  DOCKED FRAME's own context menu, offered while the host lets the band go (`wantsDetachOfChild`: not while it
  views). Right-clicking its bar lands on a chrome child first, so step into the band's
  own row of the ancestor HIERARCHY menu exactly as everywhere else, by the band:
  `@openMenuOf_InputEvents band.bar` → `@moveToRowOfMenuStandingForAndClick_InputEvents
  (@getMostRecentlyOpenedMenu()), band` → `…, "Dock"` → `@moveToItemOfMenuAndClick_InputEvents
  (@getMostRecentlyOpenedMenu()), "Right"` (a side row is its value capitalised at the row: "Top", "Bottom", "Left",
  "Right"). The HOST's complementary row — "Toolbar" → <side>
  (`toolbarSideMenu` → `addToolbarAtSide`), offered, and acting, only while the host's kind declares a toolbar
  (`_toolbarClasses`: a Maker; a plain window never) that no band its content brought holds
  (`_missingToolbarClasses`; `band.layoutSpec.broughtByContent` tells such a band from one a person docked), docking
  each missing one — lives on the HOST's own menu instead (right-click the host directly; no
  hierarchy descent needed for its own top-level menu). Both rows are `check-menu-actions`/`fg menusweep`-gated.
  No new verb for either.
- **A collapsed docked frame is an edge SLIVER, not a bar-shaped rectangle** (`macroCollapsedDockIsAnEdgeSliver`):
  the docked counterpart of the collapsed-window entries above. `@collapseOrUncollapseWindow_InputEvents band`
  collapses a docked frame exactly like a free window — a band that OFFERS its piece: one thicker than its strip (a
  docked document, the two-cell paint toolbox) or collapsed; a one-row toolbar band offers none (next entries) — but a
  docked frame's collapsed shape follows its dock AXIS: expanded, a band docked across the top or bottom has its own
  bar running ACROSS it at the strip's leading end (C13: as tall as the band, `band.bar.height() == band.height()`, at
  its left end and short of its right); collapsed, the band IS its bar, so it flips to `band.bar.width() >
  band.bar.height()` and the whole band is exactly one bar thick (`band.height() == band.bar.height()`), still spanning
  the full body width. A band that collapses gives room back: tell the two states apart by its height and by what the
  page gains (exactly the band's thickness less its strip's). C17 (tap-anywhere-to-expand)
  applies here too: `@moveToAndClickAtFractionOf_InputEvents band.titlebarBackground, [0.7,0.5]` (a tap on the
  strip BACKGROUND, clear of the collapse button) re-expands it.
- **The toolbar grid: packed while it fits, spread only while full, a grid in a box**
  (`macroToolbarGridPacksAndSpreadsOnlyWhenFull`, decision record `docs/archive/toolbar-grid-and-bar-run.md`): read a toolbar's
  cells from its grid, `toolbar.contents.childrenNotHandlesNorCarets()` less `toolbar.contents.overflowChevron` and less any
  hidden cell (`cell.isVisible`), in strip order. Two Docs Maker windows of different widths give both docked cases at once
  (900 wide fits all ten text tools; 370 overflows): assert the packed band by its pitch
  (`theme.toolThumbnailSize + theme.toolInternalPadding` between neighbours, `theme.toolAlongPadding` in from the strip's start)
  and the full one by its chevron's distance from the far end (`toolAlongPadding`) and by the total spread being under one
  pitch. A box shape needs a floating toolbar shaped by its grip (see the bar-run entry), its rows told apart by `top()`.
  No new verb.
- **A one-row toolbar band is as deep as a strip; a cell is the target, its picture the mark** (`macroToolbarBandIsAsDeepAsAStrip`,
  `docs/architecture/toolbars.md` §1): line docked bands up by EQUALITIES between independently laid-out widgets (the left
  band's `right()` against `band.bar.right()` of the bands above and below it; its width, a top band's height and the
  window's own `bar.height()`), never against a theme dial. A cell's two roles are read off the cell: what a tap reaches is
  `cell.thumbnailClickReceiver()` (its box must be the cell's), the tool is `cell.glassBoxItem()`, a lidded cell answers
  `cell.lid?`; a tool that is its own target and draws a picture carries the side it is drawn at as `glyphSize` (a paint
  tool's `faceWidget` box shows it), a glyph-faced tool carries none. Read a property tool by its command within a bar
  (`bar.topWdgtSuchThat (w) -> w.commandName is "bold"`: every command's cell is one class, `CommandButtonWdgt`). A one-row band carries no collapse piece (collapsing it
  would free nothing): assert `!band.collapseUncollapseSwitchButton?` and its grip mark, `band.bar.gripMarkShows`. No
  new verb.
- **A band's strip offers its collapse piece only where it gives room back; a bare strip shows a field of dots**
  (`macroBandStripOffersCollapseOnlyWhereItGivesRoom`): read the roster by meaning (`band.collapseUncollapseSwitchButton?`,
  `band.bar.gripMarkShows`) and the dots by the canvas, counting the pixels in the strip that are not its fill (16 dots
  of 2 × 2 at dpr 1), never by a literal position. A band that collapses is told apart by the room it gives back: the
  page grows by exactly the band's thickness less its strip's. A one-row band collapsed by something other than its piece
  (the dev Test menu) shows its piece as the way back, the uncollapse glyph. A press on a marked strip is still the
  strip's: a drag lifts the band. No new verb.
- **View mode puts away the TOOL bands; the user's own collapse state survives the round trip**
  (`macroViewModeDisengagesDocks`, `macroViewModeHidesOnlyToolBands`): a host's mode flip
  (`@moveToAndClick_InputEvents win.editButton`) sets `dockedFrame.layoutSpec.engaged` for every band whose payload is
  there for editing (a toolbar, `isAnAmenityForEditing`); a docked document stays engaged and shown, where it stood, in
  both modes. A tool band is disengaged in view mode (zero layout contribution,
  content starts higher, `band.isVisible == false`, but the frame STAYS in its slot: `band in host.edgeDocks().framesAt(side)`
  throughout), re-engaged back in edit mode. `engaged` (the host's mode) and `collapsed` (the user's
  own choice) are different questions that survive each other: collapse a band that offers its piece (the Drawings
  Maker's two-cell toolbox), flip to view then back to edit,
  and it comes back at its COLLAPSED thickness, not its expanded one — assert the round trip with
  `@assertScreenshotsIdentical` between the pre-view and post-edit shots (byte-identical, GHOST-conform:
  visibility never feeds back into state). No new verb (drives the same `editButton` click the edit-toggle
  entries elsewhere in this file use).
- **Open an app from its opener, and tell the window it opened** (`macroExamplesDoorsNameTheirWindows`): build openers as the
  desktop does — `AppLauncherWdgt.addToDesktop "HowToSaveMessageApp"`, and the Examples folder with
  `world.makeFolder "Examples", new ExamplesFolderWindowWdgt` (EMPTY until first opened; its shortcut's click,
  `@moveToAndClick_InputEvents (world.topWdgtSuchThat (w) -> w instanceof FolderShortcutWdgt)`, fills it, and on the harness
  page every part is eager, so that is inline). The Examples doors are `examples.contents.contents.children.filter (w) -> w
  instanceof AppLauncherWdgt`, in the folder's order, and a door is opened by `@moveToAndClick_InputEvents door`: its centre
  is on its glyph, a press on the tile. The window a click opened is the desktop child it ADDED —
  `before = world.children.slice()`, then `world.children.filter (w) -> (w not in before) and w instanceof FrameWdgt` — never
  a window found by its title (the New York City slide holds a map window of the same name) or by its class (the door decides
  the class). Close each with `@closeWindow_InputEvents` before the next click: a door's window opens at a fixed spot over
  the folder. Open a desktop opener before the folder, which opens over the desktop's icon column. No new verb.
- **Close a Maker's document and save it** (`macroMakerDocumentsOfferToSaveOnClose`): a Maker's opener is
  `AppLauncherWdgt.addToDesktop "SpreadsheetApp"` (or `"SimpleDocumentApp"`, `"SimpleSlideApp"`, …), found again by its
  caption, `world.topWdgtSuchThat (w) -> w instanceof AppLauncherWdgt and w.label.text is "Sheets Maker"`. A Maker's FIRST
  launch in a world also opens its one-shot info window, itself a `DocumentWdgt`: the document the click opened is the
  added window of the document's class whose `closeFromFrameBarPolicy is "saveOrAsk"` (the info window's is `"destroy"`);
  close the info window with `@closeWindow_InputEvents`. Change the document with real input (type into a sheet's
  cell or a text's slot, `@dragWidgetTo_InputEvents widget, slideWindow.contents` into a panel kind), then
  `@closeWindow_InputEvents documentWindow`: a changed one opens a `SaveShortcutPromptWdgt` (a world child), whose OK is
  `@clickPromptButton_InputEvents prompt, "OK"`; it leaves one `ShortcutWdgt` on the desktop with
  `referencedWidget` the document and `representsContents` true, and files the window to the shelf. An unchanged one
  opens no prompt and ends `destroyed`. (`MakerDocumentWdgt._closeFromFrameBarWhenSaveOrAsk` is the whole rule.) The
  test's opening subroutine RETURNS the document window (`sheetWindow = openMakerDocument_InputEvents_Macro
  "Sheets Maker", SpreadsheetWdgt`, an explicit `return`). No new verb.

## Scroll & scrollbars

- **ListWdgt wheel scroll** (`macroListWdgtWheelScroll`): a `ListWdgt` (extends ViewportWdgt) is a clipped column of rows.
  Build standalone — `new ListWdgt ["Item 01", …]` (the ctor is `(@elements = [], opts = {})`) — `setExtent` SHORTER than its content so it overflows + shows
  a scrollbar; `@wheelOn_InputEvents list, deltaY` scrolls it (positive deltaY = DOWN). Tune the delta to the overflow (drop it
  if two later shots stop changing). Row-click highlight is NOT a reliable screenshot signal; scrolling is.
- **Slider/scrollbar TRACK click** (`macroSliderTrackClickMovesButton`): `@clickOnSliderTrackAtFraction_InputEvents doc.vBar,
  [0.5, fy]` clicks a SliderWdgt's TRACK (background, OUTSIDE the button) to JUMP the button there — for a ViewportWdgt's
  `@vBar`/`@hBar` this scrolls the content (`SliderWdgt.pressBegan` non-float-drags the button to the click when the
  slider's parent is a ViewportWdgt OR PromptWdgt; a slider parented to neither IGNORES it — the negative case). Click the
  TRACK not the button (a click ON the button just grabs it) — give enough overflow that the button is small.
- **Forcing two events into ONE world cycle — a shared timestamp** (`macroTrackPressInTheFatteningCycleStillPages`): when the
  subject is what happens if two inputs drain TOGETHER (load-dependent in the wild — `_playQueuedEvents` drains everything due
  by the input clock, `WorldWdgt.inputClockNow`), queue them at one absolute time `t = @stepTimeNow() + 50` and push them
  NON-scaled, so neither load nor the speed lever can separate them: `@queueInputEvent (PointermoveInputEvent.synthetic 0, 0, false, false, false, false, t, p.x, p.y), true`, then
  `@syntheticEventsMouseDown_InputEvents "left button", t, true` (and the release later, `t + 150`). Use a RAW move event for
  the single move: the move verb's path sampler never emits the destination itself when the move is one event long.
  Assertion-only tests of this kind carry no references; the pair it pins is a hover that fattens a thin scroll indicator plus
  the press on its track (a dataflow ring entered in the wrong place — `../../../Fizzygum-tests/DETERMINISM.md` §3j).
  Two COMPLETE gestures can share a timestamp too (`macroTwoEditsOnOneRingInOneCycle`: two thumb drags on bound sliders —
  each a move onto the thumb, press, a zero-delta pressed move that fixes the grab offset, the move, release), and edits
  that need no pointer reach one drain more simply: set both through the setter a gesture ends in (`setValue`) inside ONE
  macro step, with no yield between them.
- **Picking a row of a SPECIFIC list, and opening a covered widget's own menu** (`macroDuplicatedInspectorDrivesCopiedTargetOnly`):
  `bringInViewAndClickOnListItem_InputEvents_Macro memberList.list, "alpha"` brings the named row into view (the bar's thumb,
  then one wheel if the row does not show whole), faults a row that still does not show whole, and never presses a row
  with no visible slice — never a hand-rolled thumb drag plus a blind click,
  which on a long list (one thumb pixel worth whole rows, a thin indicator changing its thumb's size under the drag) lands
  anywhere and selects nothing while the test stays green. ⚠ Where the verb leaves the list depends on the row AND the list:
  the thumb goes to the row's share of the list's length, rounded to a thumb pixel, so a member added ANYWHERE in the list
  moves where a row the drag leaves whole comes to rest. A new member of a widely inherited class (a `Widget` method, listed
  with Inherited on) therefore moves the scroll in every later picture of such a list — this test's and
  `macroInspectorShowsAValueAsCode`'s, both in the inspector churn set (`Fizzygum-tests/scripts/inspector-churn-set.json`) —
  though the product scrolls nothing there (the scroll is the toolkit's drag): trace such a moved rest to the list's length
  (a control hiding the new names gives the old picture back) before recapturing, never by eye. The two member lists are told apart by where they stand: the
  original's from `@topMemberList()` before the duplicate, the copy's inside the copied panel by the same capability
  (`copyPanel.topWdgtSuchThat (w) -> w.selectionFromList? and w.list?`), and each one's editor, after its choice, by
  `@memberEditorFedBy memberList`. Give that list HEIGHT: a finger's translated scroll is a bounded
  number of swipes, each inside the pane, so a short pane cannot reach a row far down — and WIDTH: a window nested in a panel is
  never widened by a choice (a set that overflows scrolls), so size it for the list, its natural 365 plus the window's
  2 px at least (the editor a choice opens stands in the browser's body below the list, at the browser's full width).
  And `@openOwnMenuOf_InputEvents panel` opens the panel's own menu wherever its background is exposed. Back a pixel claim about
  an edit with a value assertion (`@assertValuesEqual …, 0.25, rect.alpha`): once references are captured over an edit that
  never lands, screenshots alone stay green.
- **Pressing a scrollbar THUMB — and holding it** (`macroThumbHighlightOnlyUnderAPointer`): aim a press of your own at
  `@sliderButtonPressPoint bar` (`@moveToAndMouseDown_InputEvents (@sliderButtonPressPoint viewport.vBar)`), never at the
  thumb you can see. A thin indicator's thumb is intangible and the pointer's arrival fattens the bar before the press
  lands — under a mouse as under a finger — so the press meets the FAT thumb, and the thin thumb's centre can sit on the
  track beside it (a track press: the thumb teleports, and no click reaches it). The thumb-pressing verbs
  (`dragSliderButtonToFraction`, the list and code scroll verbs) already aim through it. To hold the press across a
  `yield` and read the mid-press state, follow it with a pressed MOVE past the grab radius before the release
  (`@syntheticEventsMouseMove_InputEvents p, "left button", 300`): a finger resting still on a thumb is exactly what
  press-and-hold opens a menu for, and a travelling press can never become a hold. Read the thumb's look as an INVARIANT that
  holds under both pointers — while the hand drags nothing it shows hover (`_showsHover`) exactly when
  `world.hand.mouseOverList.has(thumb)` — so the
  same assertion is honest for a mouse that rests on the thumb and a finger that left the glass.
- **Nested scroll-panel wheel routing + limit escalation** (`macroNestedScrollPanelsRouteWheel`): the wheel scrolls the INNERMOST
  scrollable under the pointer and ESCALATES to the container once the inner is maxed (`ActivePointerWdgt.processWheel` walks up
  to the nearest `scrolledBy` handler; `ViewportWdgt.scrolledBy` scrolls itself UNLESS at the travel limit, then `escalateEvent 'scrolledBy'`).
  Hold the pointer STILL near the inner's top (one `@syntheticEventsMouseMove_InputEvents (@pointAtFractionOf inner, [0.5,0.15]),
  "no button"`) then fire repeated `@syntheticEventsWheel_InputEvents 0, bigDelta` (the L1 primitive, NOT `wheelOn` which re-moves):
  the 1st bottoms the INNER, the next escalates to the OUTER. Build with a `DocumentViewportWdgt` (`outer.add inner`
  between two `outer.addNormalParagraph "…"`) holding a fixed-height `ListWdgt` (the stack constrains only WIDTH, so the inner
  keeps its height and overflows). FLANK the inner above AND below so it stays VISIBLE when the outer is fully scrolled.
- **Scrollbars track content** (`macroScrollBarsTrackContentChange`): `ScrollIndicatorHostWdgt._reLayoutScrollbars` (through `ViewportWdgt._scrollAxisOverflows`) shows the hBar
  only when `contents.width() >= width()+1` and the vBar only when `contents.height() >= height()+1`, sizing each thumb to the
  viewport/content ratio and positioning it by the scroll offset. Add a wrapping `SimpleTextWdgt` as a real SUBMORPH of the
  inner `@contents` (`panel.add text`); NARROW it via the public `text.setWidth` (re-wraps it taller, since
  it is `FIT_BOX_TO_TEXT` with `softWrap` on) → vBar appears; MOVE it toward the bottom-right (`text.moveTo`) → hBar appears + vBar thumb shrinks.
  No manual recompute: each public setter's settle re-fits the enclosing panel (`_positionAndResizeChildren` +
  `_reLayoutScrollbars`) automatically. TRAP: a single-widget contents (`new
  ViewportWdgt child`) has no submorphs, so `_positionAndResizeChildren` re-fits it back to the viewport (undoing the overflow) —
  use a real submorph.
- **Adding a child to a ListWdgt recomputes its scroll** (`macroAddingWidgetToListUpdatesScroll`): the recompute-on-ADD
  sibling of the content-change entry above (which recomputes on child MUTATION). `ViewportWdgt.add` (`:186-194`) routes
  a non-handle widget into `@contents` and then AUTOMATICALLY calls `@_positionAndResizeChildren()` + `@_reLayoutScrollbars()` — so
  adding a tall morph to a `ListWdgt` (extends ViewportWdgt) that previously just fit its rows makes a vertical
  scrollbar APPEAR, with NO manual recompute call (the recorded "attach...→a List" gesture IS exactly this `@add` +
  recompute, `Widget.newParentChoice`). Build a standalone `new ListWdgt [rows]` sized to ≈ its rows' height
  (so no scrollbar yet) + a distinct `RectangleWdgt` positioned to PARTIALLY OVERLAP the list's lower edge and HANG BELOW
  it, then ATTACH it through the REAL menu (the recording's gesture — drive the menu, NOT an opaque `list.add`; reuses the
  `macroAttachResizingHandleToWidget` idiom): `@openMenuOf_InputEvents rect` → `@moveToItemOfTopMenuAndClick_InputEvents
  "Attach"` → `@moveToRowOfMenuStandingForAndClick_InputEvents attachTargetsMenu, list` (the "new parent" chooser
  captured right after it opens; its row is found by the LIST it stands for). The OVERLAP is REQUIRED — `"Attach"` lists only bounds-intersecting targets
  (`world.plausibleTargetAndDestinationWidgets`), so a non-overlapping rect would not be offered the list. Widget.attach →
  list.add (ViewportWdgt.add) re-parents the rect into `@contents` + auto-recomputes → image_2 shows the rect CLIPPED to
  the list (its hanging part cropped — proof it is now a child) AND a scrollbar APPEARED; then `@wheelOn_InputEvents list,
  delta` → rows + rect scroll together (image_3). Fills the gap `macroListWdgtWheelScroll` explicitly LEFT OPEN (it
  distilled the same recording family to just the wheel-scroll core). GOTCHAS: size the list height ≈ its rows' height (so
  the attached rect lands just below the rows, not far down in dead viewport space → an ugly empty gap on scroll); place the
  rect's CENTRE on the part HANGING BELOW the list so the right-click lands cleanly on the rect, not the list. No new verb.
- **Add/remove at the document's END — the viewport stays ANCHORED to the end**
  (`macroSimpleDocumentRemovingLastParagraphUpdatesScrollbarAndLeavesViewportAtEndOfDocument`): the anchoring sibling of the
  two recompute entries above. Every paragraph DROP into / float-GRAB out of a `DocumentViewportWdgt` re-runs
  `_positionAndResizeChildren` + `_reLayoutScrollbars` (`ViewportWdgt._reactToChildDropped`/`_reactToChildGrabbed`, `:236/:240`);
  `_positionAndResizeChildren` (`:244`) shrink-wraps the stack to its content (its `:277-290` comment NAMES the
  remove-at-the-bottom scenario) and `keepContentsInViewport` (`:328`) clamps the view: while content overflows the
  BOTTOM-clamp keeps a fully-scrolled viewport pinned to the document's END (no vacant space in view); once content fits,
  the stack is grown to viewport height (`:302`) and the TOP-clamp re-anchors at the top — and `_reLayoutScrollbars` hides the
  bar entirely. Fixture trick: use IDENTICAL lorem paragraphs (the Batch-47 document idiom — doc recipe at (35,30) 370×325
  + staged 500×300 lorems dropped in) so the bottom-anchored viewport is pixel-INVARIANT under removing the last paragraph
  (the window just slides up one identical paragraph): the only in-document delta is the SCROLLBAR — and an add-then-remove
  round-trip at the end restores the document region (text AND thumb) exactly. Dropping INTO the last visible paragraph's
  span while fully scrolled = append at the end JUST below the view (another scrollbar-only delta; wheel again to reach the
  new end). A freed paragraph lands on the desktop still wrapped at the document's content width
  (`macroDocumentPreservesDroppedWidgetSizes`'s mechanic, in reverse). Unlike a TIGHT-stack child (which needs the
  "Pick up" hierarchy-menu gesture), a document paragraph IS directly float-draggable — grab it with
  `@dragWidgetTo_InputEvents` provided its centre is inside the visible clip. The Enter-typing growth-with-caret-follow
  variant of this family is `scrollCaretIntoView` = `macroDocumentCaretBroughtIntoViewWhenMoved`'s mechanic. The font-size
  and wrap-toggle twins of this clamp resolution are the next two entries. No new verb.
- **Font-size change under an END-SCROLLED viewport — the clamp re-anchors at the top**
  (`macroWrappingSimpleTextScrollPanelResizesCorrectlyAsTexSizeIsChangedPartTwo`): the FONT-driven sibling of the
  end-anchoring entry above, on a `TextAreaWdgt`. `SimpleTextWdgt.setFontSize` (inherited from
  `StringWdgt`, not overridden on this class) re-breaks the text (`TextWdgt::_reLayoutSelf`: wrapped height = lineCount × fontHeight)
  and refreshes the enclosing panel, so the same `_positionAndResizeChildren` clamps resolve the new content extent: ENLARGING
  under a top-anchored view just grows the content downward (the V-bar appears, thumb at the top, viewport unmoved);
  SHRINKING back to the default WHILE FULLY SCROLLED DOWN makes the end offset impossible — the content fits again, so
  grow-to-viewport + TOP-clamp re-anchor the view at the top and `_reLayoutScrollbars` hides the bar, BYTE-identical to the
  pristine fixture (the retired no-wrap flavour restored byte-for-byte too — the clamp path is wrap-agnostic). FIXTURE:
  the 'Simple plain text scrollpanel wrapping' demo recipe (`demoMenus.createWrappingTextAreaWdgt`,
  `DemoMenus.coffee:609` —
  (20,25) 390×305, padding 10, one wrapping lorem at the default font 12, which FITS: no bar at baseline). MENU
  DISCOVERY: the text is `lockToPanels`'d and the panel sets `takesOverAndMergesChildrensMenus`
  (`TextAreaWdgt.coffee:25`), so a right-click opens ONE merged menu with 'Font size…' at TOP
  level — NO hierarchy descent (unlike a document paragraph); then the banked Meta+a-overtype prompt dance. While
  end-scrolled the tall text's centre is above the viewport clip — right-click a bottom FRACTION (`[0.5, 0.95]`).
  No new verb.
- **Soft-wrap toggle INSIDE a scroll panel — `SimpleTextWdgt.toggleSoftWrap` takes the panel with it**
  (`macroSimpleTextScrollPanelUpdatesWellWhenWrappingUnwrappingFromTheBottomOfContent`): on a `SimpleTextWdgt`
  inside its scroll panel the "Soft wrap" row is TextWdgt's own row, which `SimpleTextWdgt.addWidgetSpecificMenuEntries`
  keeps only while the text is the panel's LONE child: ticked while the text wraps (`isSoftWrapping`, a reflection),
  acting through `toggleSoftWrap`, which a lone text specialises — wrap OFF sets panel `isTextLineWrapping` false +
  `softWrap = false` (`softWrap` replaced the retired `maxTextWidth`), wrap ON sets both back, plus re-homing the panel's
  contents to the panel origin. The bare-TextWdgt no-menu drift does NOT apply here either: the
  merged in-panel menu OPENS for synthetic right-clicks, so drive the REAL row by its exact label, brought into view
  first since the merged menu is taller than the world and "Soft wrap" lies past its fold
  (`bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, "Soft wrap")`, then
  `moveToItemOfMenuAndClick … "Soft wrap"`) and assert its tick from the row itself (`row.isTicked()` before
  unwrapping; `row.ticks() and not row.isTicked()` after). Toggling OFF while scrolled at the END collapses the content to its
  unbounded logical rows (width = LONGEST line, `TextWdgt::_reLayoutSelf`) → it fits vertically → the view re-anchors at the
  TOP with the V-bar swapped for an H-bar (thumb at the LEFT: the x offset was never touched); toggling ON re-wraps tall
  with the view at the top. Produce "at the bottom" via the CLIPBOARD: Meta+a + `copySelection_InputEvents` + ArrowRight
  + 3× `pasteText_InputEvents` quadruples the text and each paste's caret-follow (`CaretWdgt.gotoSlot`'s scroll-panel
  branch) drags the view to the end — then drop the caret with a desktop click before the screenshot. Everything is
  exactly reversible: the wheel-to-end after the toggle round trip is byte-identical to the pre-toggle end view (this
  macro reproduced its recording's reference pixels hash-for-hash at both densities). No new verb.
- **A nested WINDOW's lifecycle re-syncs its scroll panel** (`macroScrollPanelUpdatesCorrectlyOnCollapsingAndUncollapsingAndClosingWindow`):
  the window-lifecycle sibling of the two recompute entries above. A `FrameWdgt` nested INSIDE a ViewportWdgt refreshes it:
  `_reactToChildCollapsed`/`_reactToChildUnCollapsed` both END with `@_invalidateLayout()` — the uniform dirty-tree climb (plus a direct
  grandparent invalidate when directly inside a non-text-wrapping scroll panel; the old announce-up helper was deleted 2026-07-01) —
  and the panel's `_positionAndResizeChildren` + `_reLayoutScrollbars` then run at settle
  — so collapsing the nested window (content shrinks to its bar), uncollapsing (the stored pre-collapse extent re-overflows
  the viewport), and closing it (panel empties) each snap the scrollbars to the new content extent with no manual recompute. Beats:
  carry-drop an internal window (`pickUp` + no-button move + click — it nests, `macroInternalVsExternalWindowDrop`'s mechanic) so it
  OVERFLOWS the panel's right edge → hBar appears; collapse → bar-only content, scrollbars track; move the bar by its TITLE + narrow it
  via its resizer + park it inside the viewport → scrollbars RETRACT (the in-panel application of
  macroCollapsedWindowBarResizeRevertsOnUncollapse — narrow is sticky for the BAR, the expanded extent untouched, which is exactly why
  the next uncollapse re-overflows); close via the chrome button → empty panel, clean viewport. SEQUENCING GOTCHA: the nested bar's
  resizer starts CLIPPED outside the viewport — drag the bar INTO view by its title FIRST, then narrow, then park (the recording's own
  three-gesture order, decoded by pixel-diffing its references). Anchor a byte-equality on two shots produced by the SAME switch click
  (here both UNCOLLAPSE clicks: image_7 == image_5) — the last-clicked switch's hover is part of macro shots, and its tooltip
  after the rest each shot is taken behind (`restPointer_InputEvents`), so equality
  pairs with different last gestures (the recording's bar-state pair) would differ by exactly that hover. Fixture: the demo
  "Viewport" via the real menu path + carry-drop (same as macroMenuPinnedInScrollPanel). No new verb.
- **Window CELLS in a constrained scroll-STACK: collapse/close reflow + live width tracking**
  (`macroWindowCellsInConstrainedScrollStackReflow`): the STACK-branch sibling of the entry above. The same
  `@_invalidateLayout()` climb reaches a STACK parent too (the settle re-runs the stack's `_positionAndResizeChildren`):
  collapsing/uncollapsing/closing a window CELL slides the cells below up/down and re-derives the enclosing panel's scrollbars.
  Fixture: a `VerticalStackViewportWdgt` (a ViewportWdgt whose contents is a constraining stack with
  `isLockingToPanels` — grabbing its interior grabs the WHOLE composite, which is how it drops into an outer window; clear its
  default `SimpleTextWdgt` first) + internal windows that adopt COLOURED RECTANGLES — the rectangles carry the width,
  because an adopting window WRAPS to its content (a preset extent is discarded), and they must be WIDER than the stack so the
  cap binds (it never stretches up). STAGE one drop at a time: grabs target widget CENTRES and the desktop is too small to park
  everything without something covering someone else's centre. Squeeze/widen via `resizeWindowBy_InputEvents` (an extent
  change, so no grip geometry is baked into the aim): the cells re-cap against the LIVE stack width both ways, and the round trip is byte-identical.
  The collapse round trip byte-matches the pre-collapse shot (strip glyphs are inked at build, gotcha (2) of the
  nested-collapse entry), and a SECOND round trip anchors it again. Park
  the pointer on one clear spot before every shot. No new verb.
- **Edge auto-scroll while dragging** (`macroListWdgtAutoScrollsNearDraggedEdge`): a ViewportWdgt auto-scrolls when a
  float-dragged morph it `wantsDropOfChild` is held near an edge band (≈`scrollBarsThickness*3`). Build a list overflowing BOTH ways,
  `pickUp` a rectangle (don't drop), then `@syntheticEventsMouseMove_InputEvents (a point in an edge band), "no button", …` and
  yield generously. MUST hold long enough that the auto-scroll's 500ms `Date.now()` settle (kept by its step, `_startAutoScrolling`) elapses and the scroll CLAMPS — via a
  NON-scaled numeric `yield N` (real-time settle, speed-independent), so it's deterministic at every speed and needs no speed metadata.
  ⚠ A fixed hold is not enough on its own: the scroll moves a fixed step per FRAME, so a hold of N ms clamps only while frames
  come fast enough (at ~128 ms a cycle every 2.5 s hold stops short). After the hold, keep holding — `yield 100` in a bounded
  loop — until the scroll reads its clamp at that edge (`0`, or `contents − viewport` on that axis), then ASSERT it clamped and
  shoot: the condition is what makes the endpoint cadence-independent (`DETERMINISM.md` §3m).
  The NEGATIVE — a WINDOW payload does NOT edge-auto-scroll (`macroDragEmbedWindowDoesNotAutoscrollPanel`): the same fixture +
  edge-band hold, but the payload is a window, so `ActivePointerWdgt` gates `maybeStartAutoScrollForDraggedWidget` on `not
  …requiresDeliberateEmbedding()` (`:1130`, drag-embed spec §12 — the wheel is a window's explicit mid-drag scroll channel) and the
  thumbs never move. ⚠ the window IS a drop candidate for the panel, so a still hold paints an animated (nondeterministic) charging
  ring — screenshot only when NO drag is active over the panel (before pickup / after carrying the window off and dropping it).
- **Unplug an inspector scrollbar + the duplicate's SYMMETRY** (`macroInspectorScrollbarUnplugged`): inspect a string
  (`clickMenuItemOfWidget_InputEvents_Macro str, "Inspect"`) → the inspector window, its one inspector a member list
  (`memberList = @topMemberList()`, the window `memberList.enclosingFrame()`); park the window left so the strip to its
  right is clear for the detached scrollbars. Capture `scrollbar1 = memberList.list.vBar` BEFORE detaching (the list doesn't
  rebuild it; only a re-filter of the member list builds its list again). Right-click its knob → hierarchy
  menu → the SLIDER's row, by the widget (`@moveToRowOfTopMenuStandingForAndClick_InputEvents scrollbar1`; the knob has its own row,
  "Slider knob", beside "Slider") → "Pick up" → carry + drop CLEAR. It STILL drives the list: `@dragSliderButtonToFraction_InputEvents
  scrollbar1, [0.5, fy]` (`detachesWhenDragged` is false when the button's parent is a SliderWdgt). DUPLICATE it ("Duplicate"
  instead of "Pick up"); `fullCopy` copies the `target` reference so the copy ALSO drives the list. SYMMETRY: dragging EITHER
  bar scrolls the list and the other FOLLOWS — the list announces its new scroll geometry and every bar tracking it re-reads
  the pin it drives (`Wiring.trackTarget`, connector §P8) — asserted as values too: the list's `getScrollY()` moves,
  and the two knobs stand equally far down their tracks (`bar.button.top() - bar.top()`), which two 4-px indicators show
  only faintly.
- **A vertical scrollbar IGNORES the sideways component of a button drag**
  (`macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways`): `SliderButtonWdgt.nonFloatDragging` (`:68`) pins a
  vertical slider's button to its own column (`newX = @left()` — the drag's x is DISCARDED) and clamps the y to the
  track; `parent.updateValue()` fires only when the button actually MOVED, and `endOfNonFloatDrag` (`:90`) resets the
  button's visual state on release. So a pure-sideways press-drag-release
  (`@syntheticEventsMouseMovePressDragRelease_InputEvents (@sliderButtonPressPoint scrollbar), (new Point (x-80), sameY)`)
  is a COMPLETE no-op — capture before/after shots and their byte-equality (same reference dataHash) IS the assertion,
  backed by the list's `getScrollX()`/`getScrollY()` as values — while a diagonal drag scrolls by its vertical component
  only. ⚠ Aim the press with `sliderButtonPressPoint`, never at the thin thumb's own centre: the list's scrollbar is a
  thin indicator the pointer's arrival fattens, and a press beside the FAT thumb lands on the track or a list row, where
  "nothing moved" holds because nothing was grabbed (the committed references once showed exactly that). Fixture: the inspector
  window's member-list scrollbar (`memberList.list.vBar`, the unplug entry above). PARK the pointer at one fixed empty-desktop
  spot before EVERY shot (a no-button `@syntheticEventsMouseMove_InputEvents`) so hover state can never break the equality —
  read off the window (`win.right() + 80`): the window's one member list runs the width of its set, and a park over its
  rows paints a row's hover plate under a mouse. No new verb.
- **A document flows, clips and scrolls live non-text widgets** (`macroDocumentScrollsMixedTextAndClocks`): a
  `DocumentViewportWdgt` is a general widget container, not just a text flow. `doc.add widget` re-parents any widget into its
  inner `VerticalStackPanelWdgt` content stack (`ViewportWdgt.add → @contents.add`, `:186-194`), which, a
  `ClippingWdgt`, clips to the panel box. On insert the stack re-squares an `AnalogClockWdgt` to its remembered width
  (`VerticalStackLayoutSpec.rememberInitialDimensions` + `AnalogClockWdgt._setWidthSizeHeightAccordingly`); getWidthInStack DISPLAYS
  that remembered width CLAMPED to the current column — so clocks added at distinct sizes stay distinct, one wider than the column is shown
  clamped (clipped at the panel edges as you scroll), and it GROWS BACK toward its remembered size when the document is WIDENED (the clamp
  relaxes). Build the fixture DIRECTLY (`doc.addNormalParagraph "…"` + `doc.add clock`): the test targets the
  SCROLL/FLOW/CLIP of mixed content, not the drop GESTURE (covered by macroIconDroppedIntoDocumentFlows — and dragging several
  oversized clocks by hand is needless flakiness: a mis-grabbed big clock leaks onto the desktop). `@wheelOn_InputEvents doc, delta`
  scrolls (positive = down; `ViewportWdgt._scrollY` clamps at the travel limits, so the top/bottom shots are deterministic). The
  clocks freeze (`new Date 2011,10,30,10,8,37`: every hand off the axes) during playback, so a LIVE dynamic widget is a safe screenshot fixture (precedent:
  macroAnalogClockInspectEdit). Interleave a tall text paragraph BEFORE and AFTER the clocks so the narrow-document scroll positions
  (top / oversized-clock-clipped / bottom-with-trailing-text) are distinct. Then `doc.setExtent` to near-fullscreen (a fixture-state
  change; the public setter's settle re-runs `_positionAndResizeChildren`/`_reLayoutScrollbars` for you): the text reflows wider and the clamped clock grows back, and a wheel-scroll back UP
  shows the reflowed content (image_4 widened+bottom / image_5 widened+mid / image_6 widened+top). First document-handles-a-dynamic-widget
  test. No new verb.
- **No SPURIOUS scrollbars on resize** (`macroNoSpuriousScrollbarsOnScrollPanelResize`): the NEGATIVE of
  `macroScrollBarsTrackContentChange` — a bar appears ONLY when content overflows, so moving content around inside a panel and
  RESIZING it while the content still FITS must spawn NONE. Same `_reLayoutScrollbars` gate (`ViewportWdgt.coffee:114`; hBar
  `:143-160` / vBar `:163-180`), re-evaluated on `_applyExtent` (`:232-233`) AND on entering resize/move mode
  (`showResizeAndMoveHandlesAndLayoutAdjusters` override, `:204-207`). Build `new ViewportWdgt` + a default `new BoxWdgt`
  (Widget defaults: 50×40, dark, fits with room to spare) added via `panel.add box` (routes into `@contents`); move the box around
  with `@dragWidgetTo_InputEvents box, pt` (re-drop re-parents into `@contents`, re-runs the gate — still fits, no bar); then
  `@openMenuOf_InputEvents panel` → `@moveToItemOfTopMenuAndClick_InputEvents "Resize/move…"` → `@dragResizeMoveHandleTo_InputEvents
  "resizeBothDimensionsHandle", dest` SHRINKS the panel (the final shot is taken WITH the handles showing — do NOT click empty
  desktop to leave the mode first, unlike `macroCanMoveAndResizeColorPaletteWdgt`). MUST shrink not grow (growing the bottom-right
  extends the world's scrollable extent → perturbs the SWCanvas frame; compute `dest` from `panel.bottomRight()` minus a positive
  delta). No new verb.
- **A wheel-scroll DESTROYS the temporary resize/move handles** (`macroResizingScrollFrameThenImmediatelyScrollingTheHandlesDontStickToScrollPanelContent`):
  the handles-vs-scroll guard — `ViewportWdgt.scrolledBy`'s FIRST act, before any scrolling or limit escalation, is
  `world.hand.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem @` (`ViewportWdgt.coffee:540-542`; the src
  comment names the regression: "if we don't destroy the resizing handles, they'll follow the contents being moved!"). The
  handle life cycle: "Resize/move…" runs `showResizeAndMoveHandlesAndLayoutAdjusters` (`Widget.coffee:2767-2790`) — a
  FREEFLOATING widget gets the four handles into `world.temporaryHandlesAndLayoutAdjusters`, a non-freefloating one RECURSES to
  its parent, so invoking it from a document's menu parks the handles on the freefloating scroll FRAME; `ViewportWdgt.add`'s
  HandleWdgt carve-out (`:186-194`) keeps them direct children of the frame (NOT inside the scrolled `@contents`); any
  mouse-DOWN on a non-handle also destroys them (`ActivePointerWdgt.coffee:378` — how a desktop click exits the mode). Fixture =
  the document-drop idiom (a `demoMenus.createDocumentViewportWdgt` doc + two `demoMenus.createNewWrappingSimpleTextWdgtWithBackground`
  yellow texts dragged in with `@dragWidgetTo_InputEvents`; the stack inserts a drop AFTER the sibling whose vertical span
  contains the drop point — crib `macroIconDroppedIntoDocumentFlows`). MENU GOTCHA: the doc's stack cells are width-constrained
  to the FULL content width, so virtually any right-click inside the doc hits a CELL and opens the hierarchy/disambiguation
  menu (the recording threaded the few-pixel inter-cell gap to hit the stack directly — do NOT try to reproduce that); navigate
  it instead — `@openMenuOf_InputEvents firstElement` → `@moveToRowOfMenuStandingForAndClick_InputEvents (@getMostRecentlyOpenedMenu()),
  doc` (the document's row, by the widget) → `"Resize/move…"` (the stack panel itself is EXCLUDED from the hierarchy menu as redundant,
  `Widget.getHierarchyMenuWidgets:2955`). Assert by screenshot pair: handles parked on the frame, then `@wheelOn_InputEvents text, deltaY`
  twice → handles GONE + content scrolled; pick deltas that overshoot so the view CLAMPS at the content bottom (robust to small
  delta drift). No new verb.
- **Free-width scroll-stack shows a HORIZONTAL scrollbar** (`macroFreeWidthScrollStackShowsHorizontalScrollbar`): the FIRST
  horizontal-bar macro (every other scroll macro is vertical). `new VerticalStackViewportWdgt false` (the
  `isTextLineWrapping=false` ctor arg) sets the inner stack's `constrainContentWidth=false` (`VerticalStackViewportWdgt.coffee:6-7`),
  so a NON-wrapping child keeps its natural width (`VerticalStackPanelWdgt.coffee:92-104` left-aligns + skips the width clamp)
  → `@contents.width()` exceeds the viewport → `_reLayoutScrollbars` shows the hBar (`ViewportWdgt.coffee:143-145`, the
  `contents.width() >= width()+1` gate). Append a wide non-wrapping `SimpleTextWdgt` with `para.softWrap = false`
  (the wrap-OFF idiom — `softWrap` replaced the retired `maxTextWidth`; cribbed from `macroNonWrappingTextResizesToContent`),
  then `panel.add para`, whose settle re-measures it at its natural un-wrapped width — its long lines CLIP at the right edge. Scroll horizontally with `@wheelOn_InputEvents panel, 0, deltaX`
  (deltaY=0, positive deltaX scrolls RIGHT — `wheelOn_InputEvents`'s 3rd positional arg) → the clipped-off right portion comes into
  view, the horizontal thumb travels right. GOTCHAS: the free-width DEFAULT doc is already wider than a small viewport, so the hBar
  is present from image_1 (faithful to the original — frame it as "bar present + scroll it", not "bar appears"); set `softWrap=false`
  BEFORE `panel.add` (the add's settle is what re-measures it); do NOT `setContents` (it wipes the default doc — use `add`). No new verb.

## Drag/drop, attach/detach, duplicate

- **Drag a tool out of a toolbar** (`macroTemplateDraggedOutOfToolbarInflates`, `macroEveryPieceOfArtIsMadeByItsRow`): open the toolbar FLOATING
  (`world.openFrameHuggingPayload (new SlidesToolbarWdgt), new Point 40, 40` shows every tool in a column), find the tool by
  its class (`bar.topWdgtSuchThat (w) -> w instanceof SpeechBubbleWdgt`) and drag its CELL (`template.parent`, the press
  meets the cell's lid) with `@dragWidgetTo_InputEvents cell, point`. A toolbar's own piece of art is a product: its cell's
  lid is the product's creator (`cell.lid instanceof CreatorButtonWdgt`, its hover words the product's name), and what lands
  is made afresh by its row, at the row's size (a speech bubble's 130 x 100), while the picture stays in its cell. A widget a
  PERSON put into a toolbar (`tb.contents.add w` on a `new ToolbarWdgt`, before its window opens) lies under a
  `GlassBoxTopWdgt`, standing in its cell at its own size inside the frame that shows it small (its cell is
  `w.parent.parent`, `cell.glassBoxItem()` answers it, `cell.miniature` is the frame), and what lands is the cell's one copy
  (`GlassBoxBottomWdgt.copyOfToolToHandOut`), as large as it. Either is centred under the pointer, so its top-left is the
  drop point minus half its extent, floored. A CLICK on the cell (`@moveToAndClick_InputEvents cell`) places the very same
  thing, at the same size, through the lid, a creator (`CreatorWdgt.activated`: floating, with no window to take it, beside
  the tool on the desktop). Assert the extent and place by value; a copy's size is the tool's own, so prove such a test by
  making `showSmall` add the tool itself through a `--prelude=` plant (the cell then sizes it to the mark box and the copy
  leaves at 32 x 32), and a product's is its row's, proven by a plant on `ProductCatalog.make`. A tool whose copy is refused hands
  out nothing, by either gesture (`macroRefusedToolCopyIsNotCarried`: a `DOMRect` planted on a person's own tool; the
  message the copier shows is found by the widget that raised it, `m.target`). No new verb.
- **Drag a widget into a container** (`macroSimpleDocumentManualBuildAndScroll`, `macroIconDroppedIntoDocumentFlows`):
  `@dragWidgetTo_InputEvents widget, target` float-grabs at the widget's centre (press-drag past the grab threshold) and drops it
  at a Point or onto a widget's centre. A SimpleDocument's INNER content panel (`VerticalStackPanelWdgt`,
  `_acceptsDrops:true`) flows arbitrary widgets, so a drop over its content area re-parents the widget as a flowing paragraph —
  no "Enable editing" needed (the OUTER scroll panel's `@disableDrops` only gates its chrome). INSERTION INDEX ↔ drop Y:
  `VerticalStackPanelWdgt._indexForDropAt` inserts BEFORE the first sibling whose vertical middle (`.center().y`, a whole
  pixel) is below the drop Y (rounded), and APPENDS when none is — so a drop on a sibling's upper half, in the gap above it or in
  the top padding lands before it. Aim at a sibling's upper quarter (`el.top() + floor(el.height() / 4)`) for "before it", at its
  `.center()` or lower half for "after it", below every middle (e.g. the view's foot) to append. ⚠ The drop point must be INSIDE
  the visible document: a tall paragraph's `.bottom()` can lie past the viewport, where the drop lands on the desktop instead.
- **`@dragWidgetTo_InputEvents` grabs the CENTRE — which may be a sub-widget.** For a SliderWdgt (button at the centre at value 50)
  it grabs/moves the BUTTON, not the slider (the drop silently does nothing). Drop such a widget programmatically: `widget.pickUp()`
  + `@dropCarriedWidgetAt_InputEvents point`, or grab it by a part that is not a sub-widget (`grabbedAt: [fx, fy]`). A plain shape
  (BoxWdgt/CircleBoxWdgt/RectangleWdgt) has no sub-widget, so `@dragWidgetTo_InputEvents` is fine.
- **Attach to a target** (`macroAttachResizingHandleToWidget`): drop the morph so it OVERLAPS the target (required —
  `Widget.attach` lists only morphs whose bounds INTERSECT it, `world.plausibleTargetAndDestinationWidgets`, excluding self +
  current parent), then `clickMenuItemOfWidget_InputEvents_Macro morph, "Attach"` → capture the chooser it opens — a
  widget's **"new parent"** chooser, or, for a HANDLE (the canonical test attaches one), a **"target"** chooser that lists
  the world too ("Desktop") — → `@moveToRowOfMenuStandingForAndClick_InputEvents menu, rect`: the row is found by the
  WIDGET it stands for. Its wording is the target's human name told apart from the other rows ("Rectangle", "Rectangle 2"),
  so it depends on what else overlaps; the same holds for the CONTROLLER's "target" chooser (whose rows open a property
  menu, so they also draw a submenu chevron).
  A HandleWdgt so attached becomes the target's resize handle → drag it with `@dragResizeMoveHandleTo_InputEvents`.
- **"Attach" with no targets → a message** (`macroAttachShowsNoTargetsMessage`): a morph alone (nothing overlapping) → `attach`
  pops a `MenuWdgt` titled **"no widgets to attach to"** (`Widget._attachToChosenParent`) instead of a target list; that titled,
  item-less menu IS the message. The negative path of attach.
- **Attach EXCLUDES the parent — a lonely widget attaches to NOTHING, not even the world**
  (`macroLonelySliderCantBeAttachedToAnything`): `Widget.attach` (`Widget.coffee:4525` → `_attachToChosenParent`) filters its
  `plausibleTargetAndDestinationWidgets` candidates by `each != @parent` — for a bare desktop widget the parent IS the world, so
  the list is EMPTY and the "no widgets to attach to" menu pops with ZERO items, while `"Connect"` → `"Connect to"`
  (`Wiring.openTargetSelector`) on the SAME fixture keeps the world (re-attaching to your parent is a no-op; controlling
  it is meaningful). Assert the zero-item shape with `@assertTopMenuItemCount 0` + `@assertTopMenuItemStrings []` — the menu's
  title is NOT an item (`MenuWdgt.testItems` excludes `@label`), so a titled-but-empty menu counts 0. Reuses
  macroLonelySliderTargetsWorldOnly's lone-slider fixture verbatim (right-click the LOWER track), so the attach-vs-set-target
  contrast is asserted on an identical scene. No new verb.
- **Attach/target candidates EXCLUDE a clipped morph** (`macroAttachTargetExcludesClippedWidget`): both "Attach"
  (`Widget.attach`) and a controller's `"Connect"` → `"Connect to"` (`Wiring.openTargetSelector`) build their candidate menus
  from `world.plausibleTargetAndDestinationWidgets` (`Widget.coffee:1092`), but a `PanelWdgt` (a
  `ClippingWdgt`) OVERRIDES it (`ClippingWdgt.plausibleTargetAndDestinationWidgets`) to recurse into its
  children ONLY where the PANEL's own bounds intersect the probe. So a child whose raw bounds stick out past the panel
  edge (clipped there) is UNREACHABLE as a candidate when the probe sits over the clipped-away part — the exclusion is a
  logical-AND of two raw-bounds intersections (`panel∩probe` AND `child∩probe`), NOT a per-pixel hit-test. Build `new
  PanelWdgt`, `panel.add rect`, `rect.moveTo` to STRADDLE the right edge; drop a probe ENTIRELY right of the panel
  (over the rect's clipped-away raw bounds): `clickMenuItemOfWidget… "Attach"` → `@assertTopMenuItemCount 0` ("no
  widgets to attach to"); a slider's `"Connect to"` → `@assertTopMenuItemStrings ["Desktop"]` + `@assertValuesEqual …, true,
  ((@rowOfMenuStandingFor @getMostRecentlyOpenedMenu(), world).opensSubmenu is true)` (the row leads on to the world's properties). KEY: the probe must
  overlap ONLY the clipped-away part — if it also overlaps the panel, the recursion runs and the rect reappears (leave a
  clear gap to the panel edge). Distinct from macroAttachShowsNoTargetsMessage (genuinely nothing overlapping) — here a
  morph IS there, but clipped out of the candidate list.
- **Detached morph stays float-draggable** (`macroDetachedWidgetStaysFloatDraggable`): float-vs-non-float dragging is computed LIVE
  from the parent, not a stored flag — `Widget.grabsToParentWhenDragged` (`:2513`) is false when the parent is the WORLD (the hand
  grabs the morph itself = float drag) and true when the parent is another morph (dragging grabs the PARENT, so they move
  together). "Attach" re-parents under the chosen target (`Widget.attach` → `newParentChoice` → `target.add`); "detaching" = pick up +
  drop on the desktop, which resets the parent to the world. So after attach + detach the morph float-drags independently again.
  GOTCHA: once attached, the morph is a NESTED widget, so a right-click opens the HIERARCHY menu and its "Pick up" is one level
  down, behind its own row — `clickMenuItemOfWidget …, "Pick up"` finds nothing and crashes; use `pickUp()` directly or step into
  the morph's own row by the widget (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, morph`).
- **Duplicate a widget — the copy appears IN PLACE, then you carry it** (`macroDuplicateSimpleWidgetPaintsCleanly` /
  `…ComplexWidget…`): a normal widget's context menu carries a TOP-LEVEL "Duplicate" (`Widget.duplicateMenuAction`), so
  `clickMenuItemOfWidget_InputEvents_Macro widget, "Duplicate"` deep-copies it, adds the copy to the world at the original's
  position **+ (10,10)** and leaves it there — nothing attaches to the pointer. **image_1 is taken with NO pointer movement after
  the click**: the copy is added last so it draws ON TOP of the original, which means the shot IS the copy and a blank or
  half-painted birth frame would be plainly visible. To then get a LEGIBLE separated shot (at +10,+10 two identical widgets are
  nearly indistinguishable — the reason every one of these tests needs a second shot), find the copy and carry it via its own
  "Pick up" item: `clickMenuItemOfWidget_InputEvents_Macro theCopy, "Pick up"` then
  `@syntheticEventsMouseMove_InputEvents dest, "no button"` (a grabbed hand-child follows even a no-button move), and DROP with
  `@dropCarriedWidgetHere_InputEvents()` if it must stay put ("Pick up" CENTRES what it lifts on the pointer, so for a large
  copy — the complex one is an inspector window with a member chosen, narrowed by its grip to 760 x 808 so two stand side
  by side — aim the carry at the copy's wanted centre: (1195, 420) stands it at (815, 16), its title strip inside the canvas). FIND THE COPY by the deterministic offset or by diffing the
  population across the click — never by child order: `world.topWdgtSuchThat (w) -> (w instanceof X) and (w isnt theOriginal)`, or
  `(world.children.filter (w) -> w.position().equals expectedPos)[0]`; and assert that offset, so the placement law is pinned and
  not merely assumed. Duplicating a COMPLEX/nested widget: right-click it → ancestor hierarchy menu → step into the desired
  ancestor's own menu by the WIDGET (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, win`) → the item — for a window the
  toolkit's `clickMenuItemOfWindow_InputEvents_Macro win, item` walks it, by the title strip, so macroDuplicateComplexWidgetPaintsCleanly
  takes the same route twice (once for "Duplicate", once for the copy's "Pick up"). (A MenuWdgt CONTAINER is not
  right-clickable for a context menu, but a MenuItemWdgt — an individual item — IS: see the next bullet.) HISTORY: until arc 3
  phase 7 the harness page wired this label to the pick-up variant (copy rides the hand) while the product page copied in
  place; copy-in-place won as the single behaviour.
- **Duplicate ONTO THE HAND — the verb with no menu item** (`macroDuplicateAndPickItUpRidesHand`): `Widget.duplicateAndPickItUp`
  is the second duplication verb — same FIGURE resolution, but the copy is anchor-normalised and `pickUp()`'d onto the hand
  instead of standing beside the original. It is **a public method with NO context-menu item** (phase 7 left one "Duplicate" item,
  meaning copy-in-place), so a **direct call** `widget.duplicateAndPickItUp()` from macro source is the only way to reach it —
  and is the sanctioned form: the "drive input through the event queue" rule (`src/macros/CLAUDE.md` rule 2) exempts behaviour
  whose UI trigger is genuinely absent. Everything AFTER the call is still real input (no-button move to carry, mouse-DOWN to
  drop). GOTCHA: `pickUp` CENTRES the copy on the hand, so park the pointer at a known point BEFORE calling — the hand position,
  not the original's, decides where the copy appears. The park must END IN A CLICK on bare desktop: a buttonless move emits nothing
  under the finger pointer kind (a finger has no resting place; the hand is wherever the last touch was), so a bare move leaves a
  finger run's copy centred on the canvas corner. Assert the hand position as a value — "the copy is centred on the hand" alone
  holds wherever the hand is; a sampled move ends exactly on its destination, so the position assert is exact. Find it with `world.hand.children`, not `world.children`; and assert the
  transformed case by VALUE (which island rode, carrying which TransformSpec) rather than with another screenshot.
- **Duplicate a MENU ITEM into the bare world** (`macroMenuItemDuplicatesToStandaloneWidget`): a `MenuItemWdgt` is an ordinary
  duplicable Widget. Right-click an item of an open menu (e.g. the world menu's "Demo") → its ANCESTOR hierarchy menu, where the
  item has its own row (it reads "Menu item"). Capture the "Demo" target item from `getMostRecentlyOpenedMenu()` WHILE the world menu
  is still fresh (`demoItem = @getTextMenuItemFromMenu @getMostRecentlyOpenedMenu(), "Demo"`; the next click clears
  `freshlyCreatedPopUps`), then drill the item's row BY THE ITEM (`@moveToRowOfTopMenuStandingForAndClick_InputEvents demoItem`) →
  `"Duplicate"`: the copy is added
  straight to the WORLD at the item's position + (10,10) — and since the same click closes the menu chain it came out of, the copy
  is simply left standing alone on the bare desktop, so the detachment needs no carry and no drop at all. image_1 = a standalone "Demo" menu-item morph alone on the desktop,
  its drawn chevron included — the `opensSubmenu` flag is an own field of the row, so the copy keeps it (assert
  `standaloneItem.opensSubmenu is true`). **The detached copy stays FUNCTIONAL:** because "Demo" is a submenu-opener,
  left-clicking the standalone item opens the demo
  menu (locate it via `world.topWdgtSuchThat (w) -> (w instanceof MenuItemWdgt) and (w.labelString == "Demo")` — the only menu
  item left once the menus close), then `@moveToItemOfTopMenuAndClick_InputEvents "Rectangle"` makes a rectangle that rides the
  hand → drop on the world. image_2 = the detached item + the rectangle it produced (reproducing the recording's full arc).
- **Duplicate an INSPECTOR WINDOW → an independent second inspector (independent close)** (`macroDuplicatedInspectorsCloseIndependently`): the
  duplication trio's third case (after a plain widget and a menu item). Inspect a string (`bringUpInspector_InputEvents_Macro string`; a
  demo `StringWdgt` is a plain widget, so NO TextWdgt right-click drift) → a window whose content is an inspector browser; find its parts by
  structure from the member list a person sees (`memberList = @topMemberList()`, `win = memberList.enclosingFrame()`, `browser =
  win.contents`), and
  choose a member first (`bringInViewAndClickOnListItem_InputEvents_Macro memberList.list, "selectAll"`) so the window holds the whole tool,
  the list and, below it in the browser's body, the member's editor. A window does not block duplication: right-click its TITLE bar → ancestor hierarchy menu → the
  window's row, by the window (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, win`) → `"Duplicate"` (`Widget.duplicateMenuAction`, a
  DEEP copy added to the world at the window's position + (10,10), NOT onto the hand — a move-and-click afterwards drops nothing; the
  toolkit's `clickMenuItemOfWindow_InputEvents_Macro win, "Duplicate"` is the menu walk). Place the copy with `moveTo` before any shot or press meant
  for the original: left at +10,+10 it covers the original's top-left. The copy is a fully INDEPENDENT live inspector window — its own browser,
  inspectors, list and editor — still on the ORIGINAL string, which stood outside the copied window (a copy re-points only what was copied
  with it; assert it: the copy's list's `inspectedObject` and its editor's `memberRef.holder` are the string). Close each via its WINDOW'S own
  button — `@closeWindow_InputEvents win`. Disambiguate by object identity — `win2 = (world.children.filter (w) -> (w instanceof FrameWdgt)
  and w isnt win1)[0]`. Two windows of the default 1000 × 808 do not fit side by side in the 1920-wide world, so narrow the
  first by its own grip to 760 wide before the copy (`@resizeWindowTo_InputEvents win, new Point 760, win.height()`): two
  760 × 808 windows stand at x 15 and 800, both whole. Closing one leaves the
  other untouched — assert the original's browser still holds its two inspectors and the same editor (`@memberEditorFedBy memberList`) — two
  → one → only the string, proving duplicated inspector windows have independent lifecycles. The last shot shows no window: keep the first
  window where it was, so the pointer the last close leaves on its close button stands where it did.
- **Locking** (`macroLockToDesktopPreventsDrag` / `macroLockedCompositeWidgetPreventsDrag`):
  `@moveToItemOfMenuAndClick_InputEvents menu, "Lock to desktop"` then later `"Unlock from desktop"` (its exact label) — the
  "Lock to/Unlock from <desktop|panel>" items appear only when the morph's parent is a PanelWdgt (the world is one). A locked morph's drag grabs its
  PARENT (`grabsToParentWhenDragged → @isLockingToPanels`), so `@dragWidgetTo_InputEvents` leaves it put; unlock and it moves.
- **Contents-lock REJECTS drops** (`macroLockedDocumentRejectsDrop`): the drop-side sibling of the drag-lock above. A
  `DocumentViewportWdgt` (ships its own default text; `new …; world.add`) accepts a dropped widget into its vertical
  stack while editing is ENABLED. Its "Disable editing" item → `disableDragsDropsAndEditing` (`VerticalStackViewportWdgt.coffee:34`
  → `ViewportWdgt.coffee:630` → `disableDrops`) clears the inner content panel's `_acceptsDrops`; now
  `ActivePointerWdgt.dropTargetFor` walks PAST the locked doc up to the WORLD, so the next drop lands as a world child ON TOP of the
  doc, NOT in its flow. Reach "Disable editing" in the document's OWN menu: `openOwnMenuAtFractionOf_InputEvents_Macro doc,
  [0.5, 0.12]` (a press on a doc blurb opens the hierarchy menu, and the verb steps into the row standing for the document,
  "Document") → `"Disable editing"`. Make the negative meaningful with the accepted-vs-rejected contrast: a blue box dropped while enabled
  flows into the stack (image_1), a red box dropped while locked floats over the doc (image_2). The accepted box uses
  `@dragWidgetTo_InputEvents box1, doc` (drops at the centre, flows in); **drop the REJECTED box STRADDLING the doc's right edge**
  (pass a Point, e.g. `@dragWidgetTo_InputEvents box2, (new Point 335, 170)` for a doc at x[50,370]) — an ACCEPTED in-flow widget is
  CLIPPED at the doc edge (a scroll panel crops its contents), so a visible right-side OVERHANG is unambiguous proof the rejected
  box is a world child painted ON TOP, not clipped document content. (Without the overhang, a box dropped at the doc centre reads
  ambiguously as "maybe inside".)
- **An inspector pane REJECTS a drop** (`macroInspectorRejectsDrops`): the inspector counterpart of the contents-lock reject above. An
  inspector's two content panes — the member list's `list` (in the set above, `MemberListWdgt._buildAndConnectMemberList`) and the member
  editor's code area `tempPromptEntryField` (in the browser's body below, `CodeAreaWdgt._buildEditableCodeAreaNoSettle`) — each `disableDrops()`, so neither pane adopts a
  dropped widget. The editor exists only once a member is CHOSEN: choose one first and find it after the choice (`@memberEditorFedBy
  memberList`). **A drop is resolved by the POINTER's position over the destination**, so drag a box and release it with the pointer over
  each pane in turn. Every time `ActivePointerWdgt.dropTargetFor` finds the pane refuses, walks PAST the view, its inspector, the set and its
  viewport (for the list), the browser and the window (none of which takes it) to the world (`WorldWdgt extends PanelWdgt`, `_acceptsDrops:true`), and `world.add` re-homes the box as a
  world SIBLING painted FULL-SIZE on top (assert `box.parent is world` after each drop). **Make non-nesting unambiguous by dropping the box
  STRADDLING a pane's edge** (release at `codeArea.right()-8` / `memberList.list.left()+8`): a world sibling shows WHOLE (overhanging the
  pane), whereas a widget truly nested into the pane would be CLIPPED at its bounds (the panes are clipping scroll/list widgets). Start the
  box and park the pointer clear of the 1000-wide window (it spans x 40..1040 here), read off its right edge. (Re-authored from the original two-naked-inspectors
  version: a single inspector window + a dropped box shows the same pane-rejects-drops law more cleanly.)
  image_1 inspector + box apart → image_2/3 box dropped straddling the code area's / list's edge, each landing full-size + overhanging.
- **Disassemble an inspector — pick its VIEWS out onto the desktop** (`macroPickingUpPartsFromInspector`): the tool is built from
  independent part widgets — a browser of a trail, a SET of lists, a divider and a BODY below, each inspector a header band (title,
  class button or split button), a CHOOSER band of view toggles
  where its subject offers more than one view (a widget: Members, Children), and ONE view below them, a member list
  (`MemberListWdgt`) in the set's column and, once a member is chosen, the member's editor (`MemberEditorWdgt`) in the body below
  it, the browser's divider between them. A view's own
  menu "Pick up" (`Widget.pickUpMenuAction` → `pickUp` → `world.hand.grab` on the view itself; contrast `duplicateAndPickItUp`, which grabs
  a COPY, and the "Duplicate" item, which stands a copy in place) detaches the REAL view, CENTRED on the pointer; dropped on the bare desktop it
  stands alone. The inspector it left keeps its bands (its header, and its chooser if it has one) with nothing below them, its column
  falling to their width (a column's natural width is what its cells desire), and the browser keeps both inspectors, the same divider and
  the body's split button — the browser's divider and its split button are derived from where its INSPECTORS stand, which stay (assert the
  structure after each pick-up: `browser.inspectors()`, `browser.splitterBefore inspector` (a column's: `browser.row.splitterBefore`), and
  the split button read among the header's pieces by class — one `SplitGripWdgt` in `inspector.header.children`, its first piece; require
  the splitter read up front to EXIST,
  since with none built "the same one" compares two absent splitters as equal). Those lines see a view's leaving disturb the split button or
  the divider, never the browser's reconcile itself: a view is its inspector's child, not the browser's, so its leaving never reaches the
  reconcile, which only the line before any pick-up reads (what it built). Choose a member first (the editor exists only
  then), and read the views and inspectors UP FRONT. Reach "Pick up" as a person does: `openOwnMenuAtFractionOf_InputEvents_Macro view,
  [0.5, 0.5]` (the right-click — a hold under a finger — meets a part inside the view, so dev mode's hierarchy menu opens and the verb steps
  into the row standing for the view), then `bringMenuRowIntoView` + "Pick up", then `@dropCarriedWidgetAt_InputEvents dropPoint` (the walk
  and the click; under a finger the buttonless carry stream and a tap) — the toolkit's `pickUpAndDropAt_InputEvents_Macro view, dropPoint`
  is the three. Drop points stand right of the window, narrowed by its grip to 600 (the 598 x 299 editor, the body's width and its 343 less
  its header's 44, centred on (920, 250) spans about x 621..1219, y 100..400). A
  view standing alone paints the inspector's body itself (`InspectorBodyAppearance`, asked at paint of its holder's
  `laysTheInspectorBodyUnderItsParts`: in an inspector the browser paints it, anywhere else the view does), one body under its bands, one
  shadow. First inspector-disassembly test. No new verb.
- **Dropped widgets keep their effective SIZE in a document** (`macroDocumentPreservesDroppedWidgetSizes`): the SimpleDocument does NOT
  normalise the size of widgets dropped into it — each keeps the effective extent it had when dropped. On a drop,
  `VerticalStackLayoutSpec.rememberInitialDimensions` (`VerticalStackLayoutSpec.coffee:18`) stores the widget's OWN width
  (`widthOfElementWhenAdded`), and `getWidthInStack` (`:31`, default elasticity 1) returns that remembered width CAPPED at the content
  width — it never stretches up; a plain `RectangleWdgt` (no `_setWidthSizeHeightAccordingly` override) keeps that width AND its
  constructed height. So three boxes built at distinct sizes, dropped in via `@dragWidgetTo_InputEvents box, (new Point doc.center().x,
  doc.bottom()-40)` (aim low to append below the default text), stay at THREE DISTINCT sizes stacked vertically — the distinct sizes ARE
  the assertion (a width-CONSTRAINING container would force one common width). Keep each box width BELOW the doc content width
  (~content − padding − scrollbar) so none is capped. A clean directly-built fixture sidesteps the recording's ambiguous
  duplicated-heart targets. The size-preserving sibling of the flow-in (`macroIconDroppedIntoDocumentFlows`) and reject
  (`macroLockedDocumentRejectsDrop`) document-drop facets.
- **A document HOSTS the inspector as flowing content** (`macroSimpleDocumentHandlesInspector`): a `DocumentViewportWdgt` can host
  the inspector window. KEY: a WINDOW nests into a container only after the DWELL-TO-ARM gesture (drag-embed spec §6) — there is no internal/external
  gate any more (Phase 3 removed it; Phase 5 deleted the toggle button, and a window's skin is now DERIVED from parentage via `FrameWdgt.isInternal`).
  Drag the inspector window by its TITLE (`dwellDragWindowByTitleToEmbed_InputEvents_Macro` in, `dragWindowByTitleTo_InputEvents` out; pressing a
  pane would grab the pane) and linger past `dwellToArmMs` to embed; it becomes flowing content below the default text, kept at its own size and
  CLIPPED at the doc's bottom edge where the page ends before it; dragged back out by its title it returns to a free-floating window. Its skin
  follows where it lives: boxy external on the desktop, flat internal once nested (assert `win.isInternal()` and the window's extent at each
  step). ⚠ A document CAPS a dropped widget at its column's width (the drop-law of `macroDocumentPreservesDroppedWidgetSizes`), and the window
  keeps the capped width when dragged back out — so size the document so its column holds the window at or above its row's least width (a member
  list's 364 px, its band of filter toggles'): the test uses a 450-wide document (column 434) and a 400-wide window. A window capped below that shows its member list's
  controls shrunk below their sizes. (Re-authored from the old naked-inspector version; an earlier draft called `win.makeInternal()` before the
  gate was removed — the embed/release is the core law.)
- **The inspector with NO window renders, edits, and resizes as any widget** (`macroNakedInspectorRendersResizesAndEdits`): a bare
  `world.add new InspectorBrowserWdgt target` (no `FrameWdgt`) is a first-class widget: the same browser "Inspect" puts in a window,
  painting its own opaque body (`inspectorBodyFill`, a `RectangularAppearance`) and clipping its children to its box (a `ClippingWdgt`).
  A choice lays its own default 1000 px out as a window's would (the list, the set's one column, across the set; the member's editor in
  the body below it, across the browser; a set wider than its viewport scrolls). It has NO resize handle of its own (assert
  `@assertHandleCountOn browser, 0`): resize it as any widget, by
  the halo — its own menu's "Resize/move…" (`openOwnMenuAtFractionOf_InputEvents_Macro browser, [0.2, headerMiddle]`, a right-click on its first
  inspector's header title, under the trail, its fraction read off the browser — `(browser.trail.height() +
  browser.inspectors()[0].header.height() / 2) / browser.height()` —, through the hierarchy menu's row standing for the browser; then
  `bringMenuRowIntoView` and a press on
  "Resize/move…"), then `@resizeWidgetBy_InputEvents browser, delta`, which finds the grip among the browser's OWN children; a click
  on bare desktop (`@clickOnDesktopAt_InputEvents parkPoint`) takes the halo down before the shot. Shrink its WIDTH to a width the test
  states (760): the list across the set and the editor across the browser both follow it, and the code still fits its pane, so no bar
  newly appears; narrower than the set's columns together (`Math.ceil browser.row.getRecursiveDesiredDim().x`, the list's natural 365),
  the set overflows and scrolls. The `*FromTopInspector*` verbs + the inspect→choose→edit→save flow work with no window exactly as windowed
  (they ride `topMemberList` / `topMemberEditor`; the edit mirrors `macroAnalogClockInspectEdit`). TWO traps: (1) DON'T drag the bar of a
  code area that already FITS — its vBar is hidden, so a drag pressed where it would be lands on the code area and float-drags what holds it,
  the window or the browser with none, instead of scrolling (`@bringcodeStringFromTopInspectorInView` presses nothing on such a code area; click
  the already-visible code directly); (2) SHRINK the WIDTH, not the height — dropping the height so the code newly overflows makes its
  alpha-blended scroll thumb + re-scroll render nondeterministically at dpr 2 (the known SWCanvas thumb flake), whereas a width shrink keeps
  the code fitting and the resize shot deterministic. No new verb.
- **The constraining stack CAPS oversized drops to its full width — it never stretches up**
  (`macroConstrainingStackForcesDroppedWidgetsToFullWidth`): `VerticalStackPanelWdgt`'s default
  (`constrainContentWidth = true`) runs `_setWidthSizeHeightAccordingly(getWidthInStack())` on every child, and
  `getWidthInStack` returns the remembered DROP-time width capped at the content width — so small widgets keep their sizes
  (`macroDocumentPreservesDroppedWidgetSizes`) and OVERSIZED ones come out at exactly ONE shared width (texts also get
  re-wrapped via `softWrap`, the retired `maxTextWidth`'s replacement). To show the cap, build the parade WIDER than the stack. GOTCHA: a bare `SliderWdgt` cannot be
  moved by a centre press — that lands on the value-50 BUTTON and non-float-drags it; grab a clear TRACK point
  (`@syntheticEventsMouseMovePressDragRelease_InputEvents (@pointAtFractionOf slider, [0.08, 0.5]), dest`).
- **The drag-to-scroll FLAGS — background pans, foreground pans** (`macroScrollPanelDragToScrollFlags`): two dedicated
  `ViewportWdgt` flags, default false (`ViewportWdgt.coffee:23-24`), distinct from the LOCK path:
  `canScrollByDraggingBackground` makes a held BACKGROUND drag pan the contents (`PanelWdgt.coffee:143`), and
  `canScrollByDraggingForeground` makes a held drag ON A CONTENT WIDGET pan too instead of float-dragging it out
  (`Widget.coffee:2520`). GOTCHAS: both are gated on `isScrollableNow()` — and that answers false the moment the content
  fits again, so build the fixture content BIGGER than the viewport; pans CLAMP at the content edge — drag TOWARD the unseen
  overflow or nothing visibly happens. Set the flags directly (the recording's inspector-eval route is covered ground).
  DETERMINISM — three cadence couplings live in the drag-to-scroll step: (1) POST-RELEASE MOMENTUM (a per-frame glide,
  friction 0.8 on the last frame's hand delta until <0.5px; its DISTANCE is cadence-dependent) — suppressed while a
  test plays (`aTestIsPlaying()`), and a live glide is asked of the stepping set (`world.anyScrollMomentumOngoing`, each viewport's `isScrollGliding`), which gates
  the macro pump's `noInputsOngoing`/`readyForMacroScreenshot` (never capture while momentum settles). The `Date.now()`-
  driven EDGE AUTO-SCROLL is NOT suppressed — it is load-bearing with its own test (the edge-auto-scroll entry above):
  its contract is the same saturation rule as (3); (2) RELEASE TRUNCATION — the step samples the hand per FRAME, so the pointer-path tail
  that plays in the mouse-up's frame was never scrolled; the release FLUSH, paid when the release is told to the pane
  (`ViewportWdgt.pressEnded`), makes the held-drag total exactly release − press, even when the release and the next press
  share one frame; (3) MID-RANGE PATH-DEPENDENCE — `_scrollX`/`_scrollY` clamp against the PREVIOUS frame's
  contents union while `_positionAndResizeChildren` re-derives it each frame, so a mid-range pan endpoint shifts a few pixels with
  event-into-frame batching. (3) is inherent: write drag-to-scroll macros by the SATURATION RULE — every pan axis either
  SATURATES (drag well past the clamp; the saturated state is the clamp's unique fixed point) or is exactly ZERO. And press
  the true background: the panel's bottom strip is the H-scrollbar, a press there silently does nothing.
- **Scroll-panel drag behaviour — default MOVES, locked SCROLLS, in a window SCROLLS** (`macroScrollPanelNotMovedViaNonFloatDragChild`
  / `macroLockedScrollPanelScrollsWhenDragged`; a pane in a window: `macroWindowMovesByItsStripAlone`): pressing+dragging a `ViewportWdgt`'s
  cream BACKGROUND resolves the grab via `Widget.findFirstLooseWidget` climbing `grabsToParentWhenDragged`. **DEFAULT desktop panel** (a plain
  `new ViewportWdgt` ships `canScrollByDraggingBackground=false` — never set true): the climb reaches the ViewportWdgt, which
  `detachesWhenDragged` → the whole panel **float-drags / MOVES** (it does NOT scroll — `ViewportWdgt.pressBegan`'s drag-scroll step is
  gated on `!wdgtToGrab.detachesWhenDragged()`, false here). Dragging a plain child (the panel's `TextWdgt`) **DETACHES** it; dragging a
  `nonFloatDragging` child (a `ColorPaletteWdgt`) does NEITHER — it colour-picks (the `Widget.coffee:2549` short-circuit) — so the panel
  can't be dragged via the palette (image_1==image_2) while a background drag moves it (contrast). **LOCKED** (`panel.lockToPanels()` →
  `@isLockingToPanels=true`, `Widget.lockToPanels`): `grabsToParentWhenDragged` now returns true, the climb hits the unpickable world →
  `findFirstLooseWidget` = `undefined` → no float-drag → the scroll-step runs → a background drag **SCROLLS** the contents (frame fixed, thumb moves).
  **IN A WINDOW** (the panel as a window's content): the climb reaches the window, which takes no drag through its content
  (`FrameWdgt.takesNoDragThrough`) → `findFirstLooseWidget` = `undefined`, as when locked → a background drag pans the pane and the
  window stays; the window moves by its title bar. DRY: the desktop pair builds the panel via the shared
  `buildOverflowingScrollPanelWithText_Macro(topLeft)` verb in `standardMacroSubroutines`. KEY: press a CLEAR background spot (right of the
  text, left of the scrollbar/handle), not a draggable child; in Automator PLAYING the grab threshold is skipped so even small drags grab.

- **A HandleWdgt is itself resizable** (`macroHandleWdgtIsItselfResizable`): a HandleWdgt is an ordinary resizable
  Widget (`HandleWdgt.coffee:4`), not just resize chrome on another morph — "Resize/move…" on it adds its OWN four
  sub-handles (a moveHandle at the top-left; resizers around it), so FIVE HandleWdgts coexist, and dragging the
  bottom-right one resizes the handle itself (`HandleWdgt.nonFloatDragging` `:219` → `@target.setExtent`). Build `new
  HandleWdgt` (exactly what the demo "Handle" item does — `world.widgetFactory.createNewHandle`, `WidgetFactory.coffee:60`;
  give it a `setExtent` so the
  striped-triangle glyph is visible), `@moveToAndClickAtFractionOf_InputEvents handle, [0.72,0.75], "right button"` (it
  declares `catchesPointerAt` over its whole box, so any point in it works; the painted part is the bottom-right) → "Resize/move…"
  → `@dragResizeMoveHandleTo_InputEvents "resizeBothDimensionsHandle", dest`; click empty desktop to leave the mode.
  DISAMBIGUATION: the target handle ALSO has `type == "resizeBothDimensionsHandle"`, but `topWdgtSuchThat` tests the
  sub-handle (a child, added later → frontmost) BEFORE the target, so the verb grabs the resizer, not the target.
  Distinct from using a handle to resize ANOTHER widget (macroCanMoveAndResizeColorPaletteWdgt).
- **A HandleWdgt attached to NOTHING just float-moves** (`macroHandleAttachedToNothing`): a handle's resize powers come
  entirely from its `@target` (`HandleWdgt.nonFloatDragging` returns early `unless @target`); built bare (`new HandleWdgt()` —
  the ctor takes only a `@type`, so a fresh handle has NO target — exactly what the demo "Handle" item makes via
  `world.widgetFactory.createNewHandle`) and parented by the world,
  `detachesWhenDragged` (`HandleWdgt.coffee:34`) is TRUE, so a press-drag-release
  (`@syntheticEventsMouseMovePressDragRelease_InputEvents` from a fraction of the handle to a desktop point) FLOAT-drags it
  like any plain morph: it relocates, resizes nothing, and the rest of the desktop is untouched. GOTCHA: the release leaves
  the pointer ON the dropped handle, whose `hoverEntered` (`:233`) renders it in its bluish HIGHLIGHTED state — park the pointer
  on the empty desktop (a no-button move) before the screenshot to show the NORMAL white grip. No new verb.
- **A pristine inspector window resizes via its resizer** (`macroResizingPristineInspector`): "Inspect" opens a 1000 × 808 window
  (`InspectorBrowserWdgt.defaultExtent`, the one statement of it, clamped to the desktop's extent; its browser 998 × 719: the trail
  52, the strip of lists 312, the divider 12, the body 343)
  whose content is an inspector browser (`InspectorBrowserWdgt`, which has no resizer of its own), and the WINDOW ships the bottom-right
  resizer. Inspect a string (`bringUpInspector_InputEvents_Macro s`), find the window by structure (`@topMemberList()` → its
  `enclosingFrame()`), park it near the top-left, then SHRINK it via `@resizeWindowBy_InputEvents win, (new Point
  -dW, -dH)` (a shrink keeps the grip on-screen and does not extend the world's scrollable extent), no narrower than the member
  list's least width (364, its band of filter toggles'). Just opened, the set holds ONE inspector and the body is the EMPTY one (no member chosen): the drag
  resizes the window, then the browser, which lays its cells out — the strip of lists keeps its stated 312 while the browser has
  room for every cell's desired height, so the header, the inspector's chooser band (a widget offers Members and Children), the
  member list's toggles band and its band of verbs keep their heights (44, 48, 48, 52) and the list its 120, and the body below takes the
  height the window lost (343 as opened), which the test asserts as values. A window resized by a
  DELTA from the default lands at the default less that delta, so state its size by that arithmetic (808 - 155 = 653). Move the pointer
  CLEAR before the post-resize shot (the drag ends on the window — a hover highlight would otherwise vary). (Re-authored from the
  old naked-inspector version, which dragged the inspector's OWN ctor resizer.) No new verb.
- **A gutted inspector still resizes — and the views picked out of it still WORK** (`macroInspectorResizingOKEvenWhenTakenApart`):
  the COMPOSITE of the pristine-resize entry above and the pick-up-views entry — pick both views (the member list, the member's editor)
  out of a window holding the whole tool onto the desktop (the toolkit's `pickUpAndDropAt_InputEvents_Macro`, as in that entry; here stacked, the
  list above the editor, so no shot repeats that test's; the window narrowed by its grip to 760 first, so the views, as wide as its
  browser, fit right of it), then resize the gutted WINDOW, and prove what survives. Three mechanics: (1) the
  gaps stay gaps — the browser keeps both inspectors, its divider and the body's split button, and each inspector keeps its view's PLACE
  (`InspectorWdgt.viewsPlace`, a spring 1 px each way that claims none of the inspector's width, standing after the inspector's chooser
  band where it has one): its header its 44 px band at its top over an empty body (assert each header's height and offset before and
  after, each title's shown text, `headerTitle.textPossiblyCroppedToFit`). The list's column then DESIRES its bands' width alone (its
  chooser band's 182: 12 + Members 76 + 8 + Children 73 + its spring's 1 + 12) and lies across the set all the same, as the set's last
  column; the body spans the browser. The window resizes as any window (`@resizeWindowBy_InputEvents win, delta`): shrunk 235 × 150 to
  525 × 658, the list's column lies across the 523 set (it desires 182: nothing scrolls), the body across the browser, the strip of lists
  keeps its 312 and the body below takes the 150 px the window lost (343 − 150 = 193), the headers still 44 at the top, both titles whole
  (assert
  the widths AFTER the resize: it is the first layout of the gutted inspectors, and the widths read
  before it are the last layout's, which no missing place can change); nothing comes back into the gaps; (2) a member list picked out feeds
  NO browser — a choice in it (`bringInViewAndClickOnListItem_InputEvents_Macro
  memberList.list, name`) opens the member in a window of its OWN (find it by diffing the windows on the desktop across the choice), whose
  browser stands its first inspector, on the member, as its body — its set holding no column, so its strip of lists hidden and no
  divider standing (`InspectorBrowserWdgt._reconcileMyStripNoSettle`) — and leaves the gutted browser alone; (3) a view standing alone lays itself out at whatever size its HALO gives it — reach "Resize/move…" through
  its own menu as "Pick up" is reached, drag with `@resizeWidgetBy_InputEvents view, delta`, take the halo down with a click on bare
  desktop: the member list's bands keep their heights and its list takes the change, the editor's code area takes it and its Save stays at
  its footer's right (assert both as values). Choose in the picked-out list BEFORE shrinking it: a finger cannot scroll a short list to a
  far row. Move the pointer CLEAR before each shot. No new verb.
- **The choice protocol by its COUNTS — read the cells by CLASS** (`macroInspectorMemberClickOpensItsEditorBelowTheLists`,
  assertion-only): a click on a member row (`bringInViewAndClickOnListItem_InputEvents_Macro memberList.list, name`, a real verified click)
  puts ONE inspector on that member in the browser's BODY, below the set, where the empty body stood, ONE divider between the set's
  viewport and it, the set keeping its one column and no column divider; another row REPLACES the body (a new inspector holding a new
  editor, the old ones `destroyed`, still one divider); the same row again RELOADS it (the same inspector, the same editor —
  `@memberEditorFedBy memberList` is the one read before). Read the cells by class, never through the rule under test: the set's
  children (`browser.row`) as `(c for c in row.children when c instanceof InspectorWdgt)` for its columns and as one string, each child
  mapped to "inspector" / "splitter" (`StackElementsSizeAdjustingWdgt`, whose kind the divider is) / "other"; the browser's children
  as one string the same way ("band" the trail, "lists" the child that is `browser.viewport`, "divider", "inspector" the body); the
  body as the `InspectorWdgt` among the browser's own children — `browser.inspectors()` and `splitterBefore` are the product's own
  answers. Read the cells BEFORE the first click too (one column alone, the empty body below it), in the same line as after it.
  Build the browser by code through the opener's own two calls
  (`browser = new InspectorBrowserWdgt subject; win = world.openFrameWith browser, browser.extent(), topLeft`, the subject never mounted, so destroyed
  beside the window in a `finally`). A RectangleWdgt's own members `toolName` and `constructor` show without the Inherited toggle.
  The reload's text and undo are `macroFormulaBarUndoStaysInItsEdit`'s. A DOUBLE-CLICK drills only into a value with members to show
  (`MemberListWdgt.inspectMemberValue`: an object, or a Fizzygum class, a function carrying the class marker): a plain METHOD's row keeps
  the editor its first click opened. To pin it, give the fixture a method of its own by code (`subject.injectProperty "probeMethod",
  "-> 6 * 7"`, the step a member editor's Save takes, so it keeps its source) before the row is built, and double-click the row on its
  NAME (`@doubleClickAtFractionOf_InputEvents label, [the middle of the name's text, 0.5]`, as `macroInspectorEditsAClassPrototypeAsAClass`
  aims): the list, the set's one column, stays where it stands, since the first click's choice shows in the body below it, so both
  clicks meet the row: still one column and the body, on that method, its editor's text the source. No new verb.
- **The set SCROLLS and stops on a column; nothing widens** (`macroInspectorColumnsScrollAndStopOnAColumn`, one shot): in a
  window the test states 900 wide at the default height (its set's viewport 898, which the drill's three columns pass) a
  drill (a member, whose editor stands in the body below the set, no column; the first column's class button; the
  second column's class button) adds a THIRD column, the column of the class's superclass; the window keeps its 900 × 808 at
  every choice, and the new column stands WHOLE in the set's viewport, the set scrolled the least way to a rest point
  (`InspectorRowViewportWdgt.revealColumn`). Each class column opens on its CATEGORIES (an object list, "all" first, the
  Categories toggle lit, nothing chosen: RectangleWdgt and Widget each name categories, so nothing follows the third).
  Hold every number to a WRITTEN value with its arithmetic, from the cells' own
  widths (the rectangle's member list 365, its band of filter toggles; each widget class's column 383, its chooser band):
  365 + 12 + 383 + 12 + 383 = 1155 against an 898 viewport overflows by 257, the set is widened so its scroll's end is the
  first column edge at or past 257 (377), and the reveal rests there; the lit Categories toggle of the second column removes what
  follows it, and the set HOLDS the offset it found (`row._heldScrollOffset`: the set at least 377 + 898 = 1275 wide, its last
  column lying across the rest, so the clamp has nothing to slide, though 760 fits — and only while the viewport keeps the
  width it had then, `row._heldAtViewWidth`); the set's next scroll lets go of it (a stroke where it comes to rest), and the
  clamp closes the gap, the offset 0. Then a browser with no window 450 wide on the plane of a
  plain viewport that has room to scroll: three lists (left edges 0, 377, 772; the scroll's end 772), sideways wheels of 200 px aimed at a COLUMN's list ROW
  (the first widget that takes the scroll; never aimed at the set's viewport; 200 because it is no column's width and no
  rest point's distance, and a finger's swipe stays inside the list it starts on — a class's categories list shows 359 px,
  the rectangle's member list 341 —, so it arrives whole; a 200 px swipe from 772 leaves 572, 195 from 377 and 200 from
  772) move ONE rest point each whatever their size — a
  notch under a mouse, a swipe that rests on the nearest rest point at its end under a finger —, a removal leaves the offset on
  the new end, and at the end a wheel toward it passes on to the PANE OUTSIDE (it moves by the wheel's travel; the set and the
  browser's extent do not). A plain wheel, not the toolkit's column verb, so a plant that scrolls by pixels or rests nowhere
  lands off a rest point and fails. Plants that each fail one line first: the window widened to its set, the reveal a no-op, the
  scroll's end off a column edge, a stroke resting nowhere (finger), the end keeping its notch (mouse); a notch scrolling its
  pixels (mouse) fails the toolkit's AIM check first instead, since the set it scrolls wrongly leaves the next wheel's row out of
  reach, which is that plant's failure too. No new verb.
- **A CUT list says so — an inspector on a plain Array of 1200** (`macroInspectorCutListSaysSo`): a member list lists at most
  `MemberListWdgt.MOST_ITEMS_LISTED` (1000) items of an indexed subject and puts a band under the list (`memberList.cutNoticeBand`, a
  `BandWdgt` whose `StringWdgt` piece reads "The first 1000 of 1200 items are listed."); an uncut list builds none. Build the row by code
  on the array in a window (`new InspectorBrowserWdgt [0...1200]`, `world.openFrameWith browser, browser.extent(), topLeft`). Count item rows by their
  LABEL (`r.labelString` matching a regular expression of digits — written `/^\\d+$/` inside the macro's template literal), never by
  the product's `_isAnIndex`, and assert the count against the number the notice STATES. Read the band's place structurally (the cell
  right after `memberList.list`, `band.top() is list.bottom()`) and its text as shown (`notice.textPossiblyCroppedToFit is
  notice.text`). An Array is read-only (`MemberRef.canEdit`: no class's prototype, no `injectProperty`): no band of verbs, the notice
  band the last cell. Read that absence BOTH ways the band can stand, the list's own record of it (`memberList.verbsBand`)
  and what a cell of the list answers (`@listVerbsOf memberList` reads no verb, `@listVerbButtonOf memberList, "add"` finds
  none), so a band built where it must not be shows whichever way it is found. After the 1000 items the list shows `chunk` and `remove` — Fizzygum's Array extensions, enumerable on `Array.prototype`. To
  show the END with the band, `bringListItemInView_InputEvents_Macro memberList.list, "999"`: the last item's share of the list is its
  end, so the thumb drag lands there (the last item rows up to 999, then chunk and remove: an Array offers one view, so no chooser
  band, and its list is 176 tall in the default window, the strip of lists' natural 312 less the header's 44, the toggles' 48 and the
  band's 44: four whole rows inside the rows panel's 4 px of padding at each end). The
  band is built by the one statement both list views share, `MemberListWdgt.cutNoticeBandFor listed, count`. An uncut list can be checked off-tree (`new InspectorBrowserWdgt [0...5]`,
  never shown, then `fullDestroy`). No new verb.
- **A sideways drag scrolls the set; a vertical one the list; a mouse's header drag the window**
  (`macroInspectorSidewaysDragScrollsTheSet`, assertion-only, `pointerKinds: ["mouse"]` with its reason): the toolkit's
  touch verbs send TOUCH events whatever the run's pointer, so ONE mouse run proves the contrast between the two pointers
  on the same set (the shape of `macroFingerPlainDragScrollsWhereMouseLifts`): a finger's sideways stroke on a list ROW
  scrolls the set (rows take no drag) and rests on the nearest column edge, choosing nothing; its vertical stroke
  scrolls that list and not the set (the direction latch); its stroke on a column's header title scrolls the set; a
  mouse's sideways drag on a row scrolls the set as a finger's does; a mouse's drag on a header title moves the WINDOW
  and lifts no column (the set's viewport holds the tool's own columns, never loose content); a tap chooses, and the
  choice brings its column whole into view (here a tap on a class's CATEGORY row, whose member list then stands as the
  column after it: a member shown in the body with the offset held is `macroInspectorBodyStandsBelowItsLists`'s, and the
  offset held after a choice of no subject `macroInspectorColumnsScrollAndStopOnAColumn`'s). Hold each rest to its arithmetic from the lefts (0, 377, 772: the
  rectangle's member list 365, then two class columns on their categories, 383 each) and the stroke's travel. No new
  verb.
- **The same drill in every holder** (`macroInspectorBehavesTheSameInEveryHolder`, assertion-only, both pointers): one
  drill (a member, its editor in the body below the set; the first column's class button; the second column's class button: three
  columns) in a window on the desktop, a window
  dwell-dropped into a Docs document, the browser standing with no window, a window dwell-dropped into a plain panel,
  and a window docked on another window's band (found by `sideOfferedAt`); in each, nothing resizes the holder, no column
  is narrower than its natural width, and the new column stands whole in view at the same offset (the columns 365, 383
  and 383 — the rectangle's member list, then two class columns on their categories —, lefts 0, 377, 772: for any
  viewport 778 to 1154 wide the 1155 of content passes it by at most 377, so the reveal rests at 377; the drill throws
  a fixture error outside its stated range rather than assert a different case). On the desktop the window and the
  browser with none stand at an extent the test states, 900 × 808; a window a holder holds opens at a stated 780 × 600
  (its set's viewport 778, the range's floor), which fits a document's 784 column and stands every cell of its browser
  at its desired height. No new verb.
- **A divider sizes ONE column, by mouse and by finger, at the set's start, middle and far end**
  (`macroInspectorDividerSizesOneColumn`, three shots): a set holding two list columns (the first column's class button pressed:
  the rectangle's member list, then the class's column on its categories; a member's editor stands in the browser's body,
  below the set, never a column) has a divider between them
  (`InspectorDividerWdgt`, a kind of `StackElementsSizeAdjustingWdgt`) and, first in the SECOND header only, a
  `SplitGripWdgt`: a TAB joined to the divider, `theme.splitButtonWidth` (32) wide and a chrome target's side
  (`theme.minimumTargetSize`, 44) tall, so the divider (12) and the tab make ONE flat grey piece a target's side across at the
  header (`SplitPieceAppearance`) -- hold the tab's width to the touch size less the divider's thickness
  (`theme.minimumTargetSize - theme.layoutAdjusterThickness`), never to the tab's own metric; find the button among the header's
  pieces by class (`c instanceof SplitGripWdgt` among `header.children`), never through what the inspector holds of it. Drag either
  in LEGS — the toolkit's `dragSplitControlBy_InputEvents_Macro control, delta` (a Point, its x read across a column divider; press,
  drain, one held move, drain, release); under
  `--pointer=finger` a plain touch stroke with no hold, which both controls arm at once (`ownsDragsStartingOnMe`); the first move
  sample lands on the press point, so both pointers size the column by exactly the travel. A drag STATES the width of the column on the
  divider's LEFT (`InspectorWdgt.statedWidth`): the width it had plus the travel, floored at its least (a widget's member list's
  364, its band of filter toggles' spring's 1 px not kept), the columns right of it shifting and none of them changing width (the
  set's last column takes what room is left). Hold each width to a WRITTEN value with its arithmetic, read from the cells (the
  list's natural 365, the divider 12, the viewport 998: the second list, the last column, 998 - 365 - 12 = 621). "Nothing else" = the divider 12, the window's bounds, the
  cells by class, the same widgets, `world.hand.isThisPointerFloatDraggingSomething()` false — read the baseline BEFORE the first
  drag. The stated width is the column's OWN: a member chosen in the list (shown in the body; the class's column goes), the same
  member again and a filter toggle leave it, and the class button again stands the class's column beside it at that width. A drag of
  300 on the divider widens the list by the whole travel, the set then OVERFLOWS its viewport rather than squeeze a
  column (its travel chosen so the set passes the viewport: 744 + 12 + 383 = 1139 past the 998), and the window keeps its
  width. A stray split button (put after its header's title, by code: `header.add grip,
  layoutSpec: grip.divisionBox()`) moves no column. Then a 450-wide window with three lists (the class button twice; lefts 0, 377,
  772): a drag in the middle, read MID-STROKE (the set's offset where the press found it: the divider KEEPS the press, so the
  viewport the set scrolls in does not scroll under it — a short drag that scrolled the set looks normal once it ends, since the set
  rests on a column at the release; and a mid-stroke read only tells while the pointer stays INSIDE the viewport, since a
  viewport's stroke scrolls only while the pointer is in it: derive each travel so the press point plus the travel ends
  inside the view, as the second divider's 30 px does, ending at 439 of the 448), and at the FAR END (scrolled to the end, where only the second divider's tab shows) a
  narrowing drag on the tab, the column narrowing by the travel to its least and the offset stepping with the end of the scroll,
  staying a rest point — assert the column's width and that the offset is a rest point, never that it is unchanged. A plant that
  makes a control GRAB TO ITS PARENT must also take its `nonFloatDragging` away: a widget that has one is its own grab root
  (`Widget.findFirstLooseWidget`).
  The PIECE shows one pointer state (`LayoutChromeWdgt`, the joined piece: a hover or a press on either part lights both); read it
  off the CANVAS, never off the parts' answers: one plate pixel of each part clear of every dot (the divider's at its middle across,
  4 px below its top; the tab's at its middle down, `layoutChromePlateRadius` in from its right edge) through
  `world.worldCanvasContext.getImageData` at `localPointToScreen` × (`world.worldCanvas.width / world.width()`), named by the Theme
  role (`splitPieceFill`, `splitPieceHoverFill`, `splitPiecePressFill`) -- a part that would ANSWER the joined state but is never
  told to repaint fails the line. Hover: park the pointer, then rest it on the divider's middle (its path never crosses the tab),
  `yield "waitForScreenshotReady"`, read; a finger rests nowhere (`not @fingerMode()`: both at rest). Press:
  `@moveToAndMouseDown_InputEvents tab`, drain, `waitForScreenshotReady`, read and shoot with the press held STILL (nothing moves, so
  only the press repaints), then a pressed move before the release -- a press that travels never becomes a hold, so a finger's
  release opens no menu. The DIVIDER BESIDE THE TAB (where a finger aimed at the piece's left part lands): `@pressMustLandOn
  splitter`, then `@moveToAndMouseDown_InputEvents (new Point splitter.center().x, tab.center().y)` and the same legs; it sizes the
  column as a drag on the tab does. Three shots: image_1 parked, image_2 resting on the divider, image_3 a held press. No new verb.
- **A WHOLE inspector taken out of its row, and a split button out of its header** (`macroInspectorTakenOutLeavesNoStraySplitter`,
  assertion-only): the two inspectors are two COLUMNS of the set, two lists (the subject's member list, and its class's
  categories list by the first column's class button), a column divider between them — a member's editor stands in the
  browser's body, never a column. An
  inspector's own menu is
  reached by the hierarchy menu's row standing for it — `openOwnMenuAtFractionOf_InputEvents_Macro inspector, [0.5, 0.5]` right-clicks
  (holds, under a finger) a part of its view and steps into the inspector's row — then "Pick up" and `@dropCarriedWidgetAt_InputEvents`
  clear of the window. The row then reads ONE inspector and NO splitter (cells by class), the inspector that left has no `SplitGripWdgt`
  in its header and still holds its own view; picking out the FIRST also strips the remaining inspector's button (no splitter before
  it). ⚠ Read a window's title as its strip SHOWS it, `win.label.text`: `FrameWdgt.titleText()` derives the title from the contents' name
  every time it is asked, so it "follows" the first inspector even when the strip was never re-titled (a plant of the missing re-title
  passed against it). A choice in the picked-out inspector's list opens ONE window of its own (diff the desktop's windows) and changes
  nothing else. A SPLIT BUTTON is picked out the same way, by the same verb (the toolkit's `pickUpAndDropAt_InputEvents_Macro
  widget, dropPoint`, any part: the right-click at the button's centre opens the hierarchy menu, whose row standing for the button opens its
  own): the row's cells stand as they were and the button stands on the desktop, the same widget (what the header holds until the next
  choice is not pinned: a button given back at once would be right too). A drag on that button where it stands, BEFORE the next
  choice (while its inspector still holds it), moves no split and carries nothing: a split button moves a split only for the
  inspector whose header it LEADS (`InspectorWdgt.splitterMovedBy`); read both widths before the drag and assert their change 0, the
  button where it was dropped, `world.hand.isThisPointerFloatDraggingSomething()` false. The SAME class
  chosen again (a real press on the first column's class button: a reload, which adds and removes no inspector) gives the header ONE
  button again, a NEW
  one (`isnt` the one on the desktop, which stays there, not destroyed), a tab 32 × 44 (held to `minimumTargetSize -
  layoutAdjusterThickness` by `minimumTargetSize`) with its left on the splitter's right, and a drag
  on it (the toolkit's `dragSplitControlBy_InputEvents_Macro`) moves the split by its travel. Read the button among the header's pieces by
  class before and after, never through what the inspector holds of it. When no button came back, give the drag's line
  a fixed found value instead of skipping it, so the line fails under a plant rather than vanishing. Destroy what the earlier
  sections left before opening a section's window, so its drop point is bare desktop. Destroy every inspector and button picked out:
  neither is under its window any more. The button left on the desktop shows a TAB ALONE, read off the canvas once the reload has let
  go of it: six pixels -- its four corners 'off' (rounded: the desktop shows there), its field's first dot at (6, 12) 'dot' (a 20 px
  field centred in 32 × 44), and its left edge at (0, 12), where a JOINED tab's first dot stands, 'plate'. PARTING (the divider and
  the button hold each other, `LayoutChromeWdgt.joinedPiece`): a DIVIDER picked out of its row by the same verb
  (`pickUpAndDropAt_InputEvents_Macro splitter, point`) stands alone, naming nothing, and the row's new divider is joined by the
  header's button -- but that join parts the old pair too (`noteJoinedBy` lets go of what each of the two held), so to see the
  divider's OWN parting take the button out FIRST: the reconcile then builds a fresh button, and only the divider's leaving
  (`StackElementsSizeAdjustingWdgt.noteLeftMyStack`) can part the two that left. A button destroyed through its own menu's "Destroy"
  (a per-test `destroyThroughItsOwnMenu_InputEvents_Macro`, the ChildrenView test's) leaves no divider naming it
  (`SplitGripWdgt._destroyNoSettle`); read it before any choice reconciles. Read what a part NAMES off its `joinedPiece` field and
  what its look reads as joined through `_myJoinedPiece()` (a sanctioned oracle: `# macro-private-call-sanctioned:`). No new toolkit
  verb.
- **Duplicate… on a widget and on a class, through its prompt** (`macroInspectorDuplicateCopiesAMember`, assertion-only): press the
  list's duplicate button and answer its prompt with the toolkit's `answerListVerbPrompt_InputEvents_Macro memberList, "duplicate",
  typed, options` (the band's button found by its verb, the prompt held from right after it opens, the typing either in place
  of the name it holds — the prompt opens with it selected — or, with `appending: true`, after it — an ArrowRight first
  ends the selection at the name's end: "Copy" makes `probeMethodCopy` — then its OK, a real button); Add… and Rename… are answered the same way, by their verbs, and Remove pressed by
  `clickListVerb_InputEvents_Macro memberList, "remove"`. Make a method by the editor's own Save (`editor.textWidget.setText`, then its `saveButton`): its copy is a function of its own
  with the same `Widget.keptSourceOf`. A NEW name the subject already ANSWERS -- its own member's, or one it inherits -- is refused by an
  inform: diff `world.children` across the gesture and read the new pop-ups' `title` ('"probeField" is a member\nalready: a
  duplicate\nreplaces no member'; write `\\n` in the template literal, and a single-quoted CoffeeScript string holds the
  quotes). "Add…", "Duplicate…" and "Rename…" each refuse it, in the one sentence their model steps share
  (`MemberRef.whyNameCannotBeTaken`, thrown as a `Refusal` the gesture says, `Refusal.saidBy`), naming the gesture's member ("…already: a new member…", "…a duplicate…", "…a
  rename…") and starting with the name in quotes: a message that starts with a member's name writes it in quotes, since a
  pop-up SHOWS its message as a sentence, its first character a capital, and a name shown capitalised names another member.
  Read what a bubble SHOWS off its message piece, `bubble.label.textPossiblyCroppedToFit` (the stored words in the piece's
  display case, never a case rule of the test's own), and hold its first line to a written value ('"probeField" is a member'),
  on the run's FIRST refusal, so a refusal written without its quotes fails that line before every line of stored words; a rename onto ANOTHER owned member is refused too, and a rename to the member's OWN name does nothing and
  says nothing (no pop-up, the same list). For an inherited name take a field the class chain declares and the subject does not hold
  itself (a never-mounted rectangle's `color`, `alpha`, `paddingLeft`: check that in the fixture, and use one name per gesture so a
  gesture wrongly made leaves the others inherited), and delete any own one in the `finally`. On a class's prototype a member the class
  defines is answered, and so is one its SUPERCLASS defines (Point has none: use RectangleWdgt's prototype and Widget's `color`, and
  take any `color` off RectangleWdgt in the `finally`); the refusal records nothing and tells no one. The way that STAYS to make an
  own version of an inherited member: press the Inherited toggle (`showInheritedToggle`), choose the member, set its editor's text and
  press Save -- the subject owns it, the class's default as it was; take it off again in the `finally`.
  A browser on a class's prototype opens on its CATEGORIES, so reach the class's member list as a person does: "all" chosen
  in the class's column by real input (`chooseRowOfColumn_InputEvents_Macro classColumn, "all"`), the member list then the
  second column (a test-local `openOnAClass` macro opens the window, keeps it among what the test built before any
  press, and answers the window, that list and the browser).
  On a class use Point's prototype, make the member through `Point.class.applyMemberEdit` (recorded nowhere, so every record read is a
  gesture's) and take every probe off in a `finally`; read records as the slice `world.sourceEditsRegistry.records` gained across the
  gesture, and count `WorldWdgt::noteCodeChanged` by wrapping it (restored in the `finally`). To compare a rename with a duplicate and a
  remove, diff `Point.class.nonStaticPropertiesSources` and the prototype's own names against the same start for each way, put the start
  back through the meta-object between them, and open a fresh window (the list is stale); hold EACH way to the move written out, its
  records included, never one way to the other: two ways that agree on a wrong record pass a comparison of one with the other. An
  editor's text there is set by code (`textWidget.setText`) before a real press of its Save. No new verb.
- **A list's band of verbs offers only its verbs, each while it applies** (`macroInspectorListFootersOfferOnlyTheirVerbs`,
  assertion-only, both pointers): read the band AS IT STANDS, never through the rule under test — the verbs a cell of the list
  answering as a band offers, in the band's own order (`@listVerbsOf listView`, which asks the band's `verbs()`), each verb's
  button (`@listVerbButtonOf listView, verb`),
  its `isEnabled`, its words (`toolTipMessage`), its left edge, and whether its parent is the list's last cell; fold the four
  states into one string in the band's one order (add, duplicate, rename, remove), a verb with no button reading "none", never
  `false`, so an absent button and a disabled one cannot pass for each other. On a never-mounted widget of a class of the test's
  OWN (made in the page, `classNamed (new Class source, false, true).name`, deleted in the `finally`, so its Instances and
  Subclasses lists hold only the test's objects) with a method injected (`injectProperty "ownProbe", "-> 2"`) and an inherited
  field it holds none of (`paddingTop`: check both in the fixture), read the states at every SEAT: as built, on `constructor`, on
  the own member, after a filter toggle (a re-filter: a fresh list chooses nothing), on the inherited member with Inherited on,
  and after a Save that makes it own (its editor's text set by code, a real press of its Save: the verbs follow at once, with no
  new choice). A press on a DISABLED button is a real press too (`clickListVerb_InputEvents_Macro`): diff `world.children`
  across it for the pop-up with words it raises (a tooltip carries none) — ONE bubble, its words the reason the verb's
  tooltip gives below its first line ("nothing is chosen:\nchoose a member to\nremove it") — and the subject's own
  names, so "nothing changed" is a value; press the bubble's "OK" before the next step. Each
  enabled verb then does what its text button did, read off the subject's own members and the list's rows (`answerListVerbPrompt`
  for add, duplicate and rename, `clickListVerb` for remove); the ADD line is read so that a press wired to duplicate or
  rename fails it, since all three answer a name prompt and a new name listed proves none of them. TWO member lists on
  one subject: a member step through one list's verb shows in the other list's verbs at once, with no choice made there
  (every step's one tail tells every member list on the holder, `MemberListWdgt.noteMembersMayHaveChanged`). The same band
  and rule on the class's PROTOTYPE, in its member list (as built, on a member the class defines, on `constructor`): a
  browser on the prototype opens on its CATEGORIES list, an object list whose band offers the verbs of the class's
  categories, add, rename and remove (no duplicate: a band of categories, not of members), their words "Add…",
  "Rename…", "Remove", only add enabled on its one row, "all" (the test's class names no marker, so "all" is chosen as
  the list opens; what the three do is `macroCodeBrowserCategoryVerbs`'s), and the class's member list is the view of
  the second inspector. The lists with NO band: a value's member list (a Point's, built by
  code and never shown, `verbsBand` undefined and its list its last cell) and an Instances list (pressed by
  `clickViewToggle_InputEvents_Macro` and read by `@listVerbsOf`). A SUBCLASSES list, pressed the same way, offers the verbs of
  classes, add and remove, and on the test's own class neither applies: the vault holds no text of a class the meta-system's
  constructor alone made, so a subclass added there has no package to stand in (`ObjectListWdgt._packageOfANewClass`), and
  nothing is chosen (what the two do is `macroCodeBrowserMakesAndRemovesAClass`'s). A CHILDREN list offers exactly the widget menu's two verbs,
  duplicate and remove, in developer mode: read `world.isDevMode` in the same line, so a world in the other mode cannot pass
  for the rule; what the two do is the next entry's. Its verbs are the toolkit's list-verb pair and
  locators (`src/macros/CLAUDE.md`, the inspector entry); no test-local verb.
- **A Children list duplicates and removes where the widget menu does; a browser with no column hides its strip**
  (`macroInspectorChildrenListDuplicatesAndRemoves`, assertion-only, both pointers, no `pointerKinds`): read the band as the
  entry above reads it (`bandOf`, `statesOf`: the verbs as the band answers them, each button's `isEnabled`, its words, a
  missing button "none"), with nothing chosen, on each child chosen by a click on its row
  (`bringInViewAndClickOnListItem_InputEvents_Macro list, label`: "Rectangle", "Rectangle 2", … by the house rule), and after
  each press (`clickListVerb_InputEvents_Macro list, verb`). Build each PARENT by code for the place it gives a copy
  (`Widget.copyPlaceBesideMe`): a `PanelWdgt` on the desktop for the FREE place — a plain rectangle answers no
  `childrenCanLockToMe`, so a free child of one offers no Duplicate at all — read as the panel's children (the copy its LAST
  child, `isFreeFloating()`, 10, 10 from the original, at its extent); a rectangle holding its children as cells of a division
  row (`add each, layoutSpec: each.divisionBox('x')`) for the NEXT place, read as the row's children in order, the copy's spec a
  division element of its own (`isnt` the original's, its `element` the copy) and the three boxes from the engine's
  arithmetic. Read a Remove off the copy's parent, `world.binWdgt.holds copy` and `copy.destroyed` (filed, alive), and the list
  read again (`labelsOf`, `list.objects`, nothing chosen). A window's PARTS and its docked band: a second window docked along the
  first's bottom by code (`add`, with its `dockSide` option), the band's row label read off the list by the object it stands for
  (`list.labels[list.objects.indexOf band]`: a frame's row names its kind and its title), the title bar's row "Title bar".
  Switch the mode through the DESKTOP'S rows by real input (a right-click, a hold under a finger, at a bare desktop point,
  `@getMostRecentlyOpenedMenu()`, the row brought into view, `moveToItemOfMenuAndClick_InputEvents menu, words`) and read the
  SAME list at once, never a fresh one: the list stays the inspector's view and only its band follows the switch
  (`WorldWdgt.toggleDevMode` tells every widget). An Instances list through the class button, then its toggle. L16: a member list moved to the desktop by code
  (`world.add`, as a drop re-homes it) and a click on its "constructor" row open ONE window whose browser holds no column; read
  `row.columns().length`, `viewport.parent is browser` and `viewport.isInCollapsedSubtree()`, `browser.splitterBefore body`
  (undefined) and the body's `splitGrip` (none), and the boxes: the trail at the browser's top, the body from the trail's foot to
  the browser's. Keep everything built in one list and destroy, in a `finally`, each one not yet destroyed — the copy the bin
  holds and the window the click opened among them. No new verb.
- **A member editor shows a value as CODE, and takes typing exactly while a Save can apply it**
  (`macroInspectorShowsAValueAsCode`, one picture): give a never-mounted widget own fields of each kind (`subject.probePoint =
  new Point 12, 68.5`, …), open the product's browser on it in a window (`new InspectorBrowserWdgt subject`, `world.openFrameWith
  browser, browser.extent(), position`), choose each member by its row (`bringInViewAndClickOnListItem_InputEvents_Macro memberList.list,
  name`, then `@memberEditorFedBy memberList`), and hold `editor.textWidget.text` to a WRITTEN code form (`MemberRef.shownText`
  through `Utils.printedFormOf`): `Color.create 80, 80, 80`, `new Point 12, 68.5` with its numbers unrounded, `new Rectangle 10,
  20, 110, 70` by its corners, `[5]`, `["color"]`, `{"a": 1, "b": "two"}`, `new Date <its time>`, `[(new Point 1, 2), (new
  Point 3, 4)]` (a call inside another in parentheses), a class by its name, and a widget, which has no code form, by its
  printed name (`a RectangleWdgt`), still editable. Edit by keys at a slot named from the text (`text.text.indexOf(piece) +
  piece.length`, then "Backspace" and the typing), press `editor.saveButton`, then read the value held and the editor again:
  after a Save the editor shows what its member shows (`MemberEditorWdgt.save`), so a value is read back as stored (`1 + 1`
  saved reads `2`, `Color.GRAY` reads `Color.create 128, 128, 128`), and where what it shows is the text typed (a function
  literal, a value typed in its code form) nothing moves. GOTCHAS: the Save is disabled while the text is as loaded, so a
  Save of an UNCHANGED text saves nothing and raises a bubble saying why ("nothing is edited:…",
  `MemberEditorWdgt.whySaveDoesNotApply`) -- "saved unchanged" is a Save of the shown text with one space typed before it
  (another text, the same value; the read-back drops the space) -- and a key typed and deleted leaves the Save disabled, the
  claim vacuous. A string holding `"`, `\`, `#{x}` and a line break: build it, and its expected form, from `String.fromCharCode
  34` / `92` / `10` and a single-quoted `'#{x}'`, never through the template literal's escapes, and never write `#{` in a
  double-quoted CoffeeScript string -- an assertion's description included -- where it interpolates. A member of a Point is
  reached by the drill a person makes, a double-click on the field's NAME (its row's `label`, at the middle of its text, the
  aim `macroInspectorEditsAClassPrototypeAsAClass` takes): its editor has no Save, and a press in its text puts no caret
  (`world.caret?.target`), so keys change nothing; the `constructor` row likewise takes no typing, though its holder's Save
  stands there. No new verb.
- **An inspector's CHILDREN view by real presses — its chooser found by what it holds** (`macroInspectorChildrenViewWalksTheWidgetTree`):
  a widget's inspector stands a chooser band right under its header (one `LabelledToggleWdgt` per view, Members then Children, the
  shown one ON). Find the chooser BY MEANING, the band among the inspector's OWN children whose pieces are toggles (a member list's
  filter toggles stand a cell deeper, in the member list), a toggle by the face it shows (`t.faceWidget.text`), its ON by `t.isOn`, never
  through `viewToggles` / `shownViewTitle`; press it with the toolkit's `clickViewToggle_InputEvents_Macro inspector, face` (it finds
  the toggle by what it shows and answers, clicks it verified, and throws NO VIEW TOGGLE where none shows that face). Read an inspector's cells by what each is (`c is
  inspector.header`, the chooser, `instanceof MemberListWdgt` / `ObjectListWdgt` / `BandSpaceWdgt`): a switch leaves header, chooser,
  objects, the same inspector, header and chooser widgets, the member list `destroyed`. An object list's rows are its `list`'s, read by
  `labelString` ("Rectangle", "Rectangle 2", "Circle-box": the house rule of the hierarchy menu's rows); press a row of a distinct label
  with `bringInViewAndClickOnListItem_InputEvents_Macro list, label`. Two rows that READ ALIKE (a widget whose own name reads as another's
  numbered name: `c.injectProperty "colloquialName", '-> "rectangle 2"'`) cannot be told apart by a label verb (`_listRowOf` answers the
  LAST row with that label): take each by its place among the rows (`r for r in list.listContents.children when r.labelString?`) and press
  its NAME (`@moveToAndClickAtScreenFractionOf_InputEvents row.label, [0.5, 0.5]`); the alike labels are the gap filed for
  `CommandPanelWdgt.rowLabelsNaming`, so the fixture changes if that gap is ever closed. Hold the widths at each step to their arithmetic,
  in a window the test states 700 wide at the default height (the default 1000 would hold all three columns): one inspector 698; two lists 182 | 12 | 504 (the first, switched to Children, at its natural width, its chooser band's 182; the
  last takes the rest); a third column overflows the 698 viewport (182 + 12 + 182 + 12 + 365 = 753, the circle box's member list at
  its natural 365), so the set scrolls to the first column edge at or past 55, 194, and the window keeps its 700. That the objects are the view's OWN, never the subject's live children array, shows only when the array changes under
  a built list: take a child that is NOT the last out of the subject by code (a destroy) and press a LATER child's row that is not the
  last either (of three, the first out, the second's row): it must open that child, where the live array would hand it the child after
  (a member too, so the membership rule cannot tell). A row carries its place (`ListWdgt` hands the target the label AND the row's
  place, `chooseRow (label, place)`), so a row a PERSON takes out of the list moves no row below it: take the first row out through its
  own menu (the test-local `destroyThroughItsOwnMenu`: `openOwnMenuAtFractionOf_InputEvents_Macro row, [0.5, 0.5]` reaches it through
  the hierarchy menu, then its dev-tail "Destroy") and press the row below: it opens its own object, where a lookup by the row's
  position among the rows left would open the one above. Pin only what a person can reach: a caret standing in a text child is met by
  no real press on a toggle (a press elsewhere accepts the edit at mouse-down). Hold children in an unmounted `PanelWdgt` (a window's
  own children are its chrome). One shot, the pointer parked off the window.
- **A class's Instances and Subclasses, on classes of the test's OWN** (`macroInspectorClassViewsListInstancesAndSubclasses`,
  assertion-only): never read a product class's lists (an Instances list holds the inspector's own widgets, a Subclasses list moves with
  every class added). Make the classes in the page as `macroClassEditShowsOnTheNextFrame` does (`classNamed (new Class source, false,
  true).name`, each source with one member, its newlines written `\\n` in the template literal), INSIDE the `try`, each pushed as it is
  made, and `delete window[eachClass.name]` in the `finally` after the instances are destroyed. Make the direct subclasses in an order
  other than their names' (zed before alpha) so "sorted by name" bites, and a subclass of a subclass so "direct only" does. Instances need
  no mounting (an instances set holds every live widget); destroy each in the `finally`. A widget class's prototype offers
  Categories|Comment|Instances|Subclasses; a class that is no widget class (no `extends`: its prototype inspected, never instantiated) offers
  Categories|Comment|Subclasses — read that chooser off a row built by code and never shown, then `fullDestroy` it. A
  class of the test's own names no category marker, so its categories list holds "all" alone, chosen as it opens: the
  class's member list (its own members and `constructor`, by name) stands as the SECOND inspector until a toggle's
  press takes it away, and a subclass the walk opens on its first view (it holds no subclass) brings a lone "all" column
  of its own. Instances read by the house rule
  ("Class views base" … "Class views base 2"), subclasses by class name; an instance destroyed by code is gone at a press on the LIT
  toggle; a subclass's row opens its PROTOTYPE (`inspectedObject is SomeClass.prototype`, titled with its class's name); an empty list's
  placeholder row "(empty)" is pressed by the list verb and opens nothing. Toggles by `clickViewToggle_InputEvents_Macro`.
- **What a view switch drops, keeps and refuses** (`macroInspectorViewSwitchDropsWhatWasChosen`, assertion-only): a toggle's press is a
  choice of NO subject — read the row's cells by class across it (the member's editor and its inspector, the browser's body,
  `destroyed`, an empty body in their place) — and Members comes
  back a FRESH member list (`isnt` the first, which is `destroyed`; its filter the default). The LIT toggle reads again IN PLACE: add or
  destroy a child by code BETWEEN two reads (the rows before the press and after it), and on Members set a filter of the person's own
  first (`memberList.showMethodsToggle`: Methods off keeps a panel's own fields such as `extraPadding` listed) and read the same member
  list, a new `list`, the toggle still off. A split kept across a switch reads in a window of its own size (`world.openFrameWith
  browser, (new Point 1100, browser.extent().y), topLeft`, its set 1098: no two columns overflow it, nothing scrolls), a column put
  right of the one read after each switch, since a switch closes what stood there (under Members by its class button: a member
  chosen would show in the body below the set, no column); drag the divider in legs (`dragSplitControlBy_InputEvents_Macro splitter,
  (new Point 40, 0)`) and read the widths after each switch (natural, Children's 182 | 12 | 904 and Members' 365 | 12 | 721; stated,
  405 | 12 | 681, held through both). A view taken out (the toolkit's `pickUpAndDropAt_InputEvents_Macro view, dropPoint`)
  and a toggle then pressed: the new view in its place, the one taken out where it was dropped (its bounds and its `list` the same);
  destroy it yourself, no window holds it. Press the LIT toggle so too, in a window of its own — what a person does to get back the list
  they took out: a fresh view in the place, and the one taken out not read again (its `list` the same object). A row whose child was
  destroyed by code after the list was built: its press opens nothing, the list not rebuilt. A copy (the toolkit's
  `clickMenuItemOfWindow_InputEvents_Macro win, "Duplicate"`): its view's `objects`
  undefined, its rows as they were, and its first press opens the row's object (the subject stood outside the window, so the copy shares
  it). A view's LIST taken out (`pickUpAndDropAt` on `view.list`) still dispatches to its view: read the view again twice around a
  child destroyed by code so the old list and the view disagree, then press the old list's rows: one whose place now reads another
  label in the view is no choice, one whose place still reads its own opens its object. A view ATTACHED BACK onto its inspector: drop
  it OVER the inspector (the "Attach" chooser offers only the widgets it overlaps; keep the drop point itself on bare desktop), then
  the test-local `attachThroughItsOwnMenu` (its own menu's "Attach", then the chooser's row standing for the inspector, by
  `rowOfMenuStandingFor`); count the inspector's views and places (`BandSpaceWdgt` children) after the next toggle, another and the
  lit one. Toggles by `clickViewToggle_InputEvents_Macro`. The test declares NO error: a view that cannot be built is the next entry's.
- **A view that cannot be built leaves the inspector whole, and the world tells it once** (`macroInspectorViewThatCannotBeBuiltLeavesItWhole`,
  assertion-only): a listed widget whose injected `colloquialName` answers a number (`injectProperty "colloquialName", "-> 42"`) throws as
  its row is named, so a real press on Children throws. Read the inspector back on Members, lit, one view, nothing right of it; count the
  `ObjectListWdgt.instances` standing in no world (walk each one's parents to the top; a follower's inventory sees a half-built view left
  alive too); and read that the world TOLD it, once, at that press, off its error log as the world shows it (`world.errorConsole`:
  `isVisible`, and the errors its `contents.textWidget.text` tells, each below a rule of dashes), before the press and after it — a line
  of its own, so a switch that recovers and swallows the error fails it first. The error is DECLARED in the metadata
  (`expectsCaughtErrors: ["INPUT_ERROR"]` with its `caughtErrorsReason`), and a declared error belongs in a test whose WHOLE subject is
  that error, never in a broad one: the runners excuse a declared token for the test's whole window, with no count and no message
  (`scripts/lib/gate-tokens.js`), so in a broad test it excuses every other throw too — a regression that throws after its visible work
  anywhere in it passes. The before-and-after reading of the log is what keeps even this test's excuse to the one press.
- **The opener ON a member, read as values** (`macroInspectorOpensOnAMember`, one shot): `world.spawnInspector subject,
  member: name` opens the window with that member chosen as a click on its row chooses it (`InspectorBrowserWdgt.chooseMember`).
  Call it BY CODE — the claim is the opener's, and no gesture calls it but through its callers (the next entry) — then find the
  window as after "Inspect" (`memberList = @topMemberList()`, `memberList.enclosingFrame()`). On an OBJECT (here a clock)
  the first view is the member list itself, its chooser Members and Children, and no step stands on a class's prototype
  or a category: say so in a line of its own, since on a class's prototype the opener goes through the member's category
  first (`macroCodeBrowserOpenedOnAMemberGoesThroughItsCategory`). Read the choice off the
  list: `memberList.list.selected.labelString`, the editor below it, in the browser's body (`@memberEditorFedBy memberList`, its `memberRef.name`),
  the scroll (`memberList.list.scrollOffsetY > 0`), and "WHOLE in view" in the ROW's plane — the list's box mapped into it
  (`row.screenPointToMyPlane new Point list.left(), list.top()`), the arithmetic the toolkit's list-choosing verbs aim by, since a row of a
  scrolled list never moves when it scrolls. Pick the member by a fact the list itself states (its LAST element, past its
  fifth, read as the fixture's premise); a member only the default filter hides (a rectangle's `color`, Widget's) is
  revealed by Inherited turned on (`memberList.showingInherited`, `showInheritedToggle.isOn`); a name the subject does not
  answer opens the window with nothing chosen and nothing said (exactly one new desktop child that is no ephemeral
  overlay, `isEphemeral()` left out, and no Error log: the opener opens each window at the hand, so under a mouse the new
  window's resize grip stands under the parked pointer and brings a hover outline, a second new child). A subject on
  no desktop (an analog clock never added) keeps its face out of the picture. Each call opens a window of its own.
- **One declaration, two ways in: the "Edit code" row and the user-mode menu**
  (`macroEditCodeRowOpensTheToolsFirstMember`, assertion-only): a widget that names code a person edits
  (`_memberToEdit`: a paint tool cell of a tool class MADE HERE names that class's prototype on its LEAD member, the
  first its nearest class below `MarkWdgt` owns; a stock tool's cell names none) is reached by its base menu's "Edit
  code" in dev mode (`@openMenuOf_InputEvents tool` — a hold under a finger — opens the HIERARCHY menu; its row
  standing for the button, `@rowOfMenuStandingFor`, reads the button's own name, "Pencil tool"; that row's menu holds
  "Edit code" right after "Inspect"), and in USER mode by the menu the button builds itself (the same right-click; the
  menu's `target` is the button, its `title` the tool's words, "pencil 2 tool", `@assertTopMenuItemStrings ["Edit
  code", "Make my own", "Paint verbs", "Remove this tool"]`; a stock cell's, "pencil tool", `["Make my own", "Paint
  verbs"]`), while any other widget in user mode — one naming no thing to open in a new inspector either (the next
  entry) — still opens the desktop's menu (`target is world`, title "Desktop"). Switch modes as a person does, through
  the desktop's own rows ("Switch to user mode", "Switch to dev mode", from `@clickOnDesktopAt_InputEvents point,
  "right button"`), and come back to dev mode before the end. Make the tool the test edits by the gesture ("Make my
  own" on the stock cell: the class `Pencil2MarkWdgt`, the cell's holder holding it, an inspector on
  `Pencil2MarkWdgt.prototype` with `strokeBegan` chosen), then reach it again by "Edit code": every way opens a window
  of its OWN on the class's prototype (`memberList.inspectedObject is Pencil2MarkWdgt.prototype`); hold each title and
  name to a WRITTEN string, never to a call of the product's naming method. Close each window by its close button
  (`@closeWindow_InputEvents`), so the drawing under it is free for the next gesture; a closed window rests in the
  bin, as any does. A Save there edits the class made here (`PencilMarkWdgt`'s own source unchanged), and the next
  press on a drawing holding it runs the edit (the drawing owns no member of that name: a mark of the class is made
  at the press). Remove the classes, last made first (the next entry): the removal gives every holder of each the class
  it was made from.
- **A person's own tools, made and given back** (`macroMakeMyOwnMakesAToolAndOpensIt` and its siblings): a tool of the
  person's own is a CLASS made at run time, so the test that makes one removes it, and a WORLD RESET DOES NOT FORGET
  IT — a class left behind changes every later test's toolboxes. A fixture whose claim is not the making states it BY
  CODE, `made = (new PackageRef SourceVault.partOf "MarkWdgt").addClassNamed "Spray2MarkWdgt", extending:
  SprayMarkWdgt`, its members by `yield world.changeMethod "Spray2MarkWdgt", "sizes", "[16, 32, 56]"` (a promise: the
  macro waits on it), and arms it where the test needs it (`holdDrawingChoice "tool", "Spray2MarkWdgt"` on the window
  or the person); a test whose claim IS the making makes it by gesture, a cell's "Make my own". Every toolbox shows
  the class's cell at the code change's notice (its keyed roster), so read cells after a settle, never in the step
  that made the class. At the end, for each class made, last made first (a class with a subclass standing is refused,
  and so is one while a stroke of it is open, a press held on a surface using it; the mark the hand keeps for the
  hovers of a surface the pointer rests on is let go by the removal, so a class may be removed while the pointer rests
  on a surface using it: `SystemTest_macroAToolClassGoesUnderAHoverNotDuringAStroke`):
  `PackageRef.removeClass klass`, which gives every holder of it (every window, the bin's and the shelf's among them,
  and the person, holding it or holding it before) the class it was made from, whichever door removes it
  (`MarkWdgt.beforeBeingRemoved`; the code browser's Remove: `SystemTest_macroAToolRemovedInTheCodeBrowserFallsBackToItsOriginal`);
  then assert `MarkWdgt.namesMadeHere().length is 0` in a line of its own, and give the person's hand back.
- **Open a thing in a new inspector: a menu row in each mode, a Cmd-click, one gesture one window — the original untouched**
  (`macroInspectorOpensAThingInANewInspector`, three shots, both pointers): every thing an inspector browser names
  (`ButtonWdgt.toOpenInANewInspector`, asked of the button's target) — column 1's object row (it opens that object), column
  2's member row on a Point (a value worth a list: it opens the VALUE), column 2's member row on a number (it opens the
  MEMBER, as the opener on a member opens it: its holder, the member chosen, its row selected and its editor below the list on
  it), column 2's class button (the class's prototype: the new window on its CATEGORIES, a class of the test's own naming
  none, so its lone "all" is chosen and its member list stands beside — the one case whose chosen row is no member, while
  no member is chosen), a trail level (its step's subject) and the body's trail level (the
  member it shows, in its holder) — opened SEVENTEEN times beside a first original: once by the developer's hierarchy menu
  (over the Point's row: its FIRST row "Open in a new inspector", standing for no widget — no `representedWidget` — and
  opening no submenu, a line second, then still one row standing for the member row and one for the window,
  `@rowsOfMenuStandingFor`); by six Cmd-clicks (`@cmdClickOn_InputEvents thing`, a Cmd-tap under a finger); by two
  gestures on the Point's row whose FIRST click is the Cmd one, a Cmd-double-click and a Cmd-click then a plain click
  (`@multiClickOnHolding_InputEvents thing, ["Meta", "Meta"]` and `["Meta", ""]`: ONE window each, the later click
  consumed — no choice of the row, no column for the value); by six user-mode one-row menus (`@openMenuOf_InputEvents
  thing`, a hold under a finger: `menu.target is thing`, `menu.title` the words the thing shows AS WRITTEN — 'aProbePoint',
  'ApartProbeWdgt', 'Child Apart probe', never re-cased —, its rows exactly "Open in a new inspector"), each menu's row
  pressed after `bringMenuRowIntoView_InputEvents_Macro`; and by two Cmd-clicks with the original's set SCROLLED where a
  plain press on the step would move it (the walk gone on into the Point, a third column, so the set rests at 194: the
  trail level whose column is scrolled out; then, the set brought back to 0, the body's level 'x', whose column reaches
  past the viewport). After each: ONE new desktop child that is no ephemeral overlay (`!w.isEphemeral()`), a window whose
  browser's first inspector is on the thing, its title by the opener's rule held to a WRITTEN string ('Inspector —
  rectangle', 'Inspector — point', 'Inspector — apart probe', 'Inspector — ApartProbeWdgt'), '1000x808' (the default extent
  against 1920 × 880, the smaller of each) at '896,40' (right of the original, 0 + 880 + 16, its top 40); and the ORIGINAL
  read as ONE string before the gesture and after it — its window's box and title, its trail's faces (its levels', the
  buttons pressing `revealTrailLevel`: its Find… names no level), each step's place
  among the steps held BEFORE the gesture (the same inspector object, or -1), its subject, view, width, lit toggles, chosen
  row, list scroll and rows, body text and Save state, and the set's scroll. A gesture whose first click is PLAIN stays
  plain: a plain click then a Cmd-click on the Point's row (`["", "Meta"]`) opens no window and does the plain double (the
  member chosen, the Point opened as a third column, the set resting at 194). A button that names nothing (column 2's lit
  Members toggle) still opens the desktop's menu in user mode, with no such row. Then two originals, each standing where
  what must not happen would show: a PANEL holder (a `PanelWdgt` 700 × 700 at (20, 40), which raises itself when a click
  reaches it, `PanelWdgt.activated`, a browser over its whole box), whose class button and trail level each open a window
  right of the panel, at '736,40', standing on top (`Widget.isInForeground`): the opening click climbs to no holder; and a
  DEFAULT-size original (1000 × 808 at (0, 40)), no side with room, so the new window CASCADES to (48, 88) and is kept
  inside the desktop at '48,72', over what was pressed — a Cmd-click on column 1's row, then a Cmd-double-click whose
  second click lands ON the new window, that window read as ONE string (each step's lit toggles among its facts) and
  required identical to the single Cmd-click's; and its first trail level, Cmd-clicked, then Cmd-double-clicked at a point
  the cascade leaves uncovered (`@pressMustLandOn rootLevel`, then `@multiClickOnHolding_InputEvents uncoveredAim,
  ["Meta", "Meta"]`, the aim's premise a line of its own), so the gesture's later PRESS lands on the original beside the
  new window, which stays on top: that press took no audience and raised nothing. Fixture: a class of the test's OWN, made
  in the page (`new Class source, false, true`, deleted from `window` in the `finally`, as
  `macroInspectorTrailNamesAndRevealsEachLevel` makes its own), so the class button opens and pictures a class no other
  test or product change touches; a holder RectangleWdgt (never mounted) holding an instance of it with three fields of
  its own (a number, a Point, a string) and a plain rectangle; the product's browser on the holder in a window 880 × 808
  at (0, 40) — 880 so its RIGHT has room (880 + 16 + 1000 = 1896 ≤ 1920, 40 + 808 = 848 ≤ 880) and every opening from it
  lands there; the walk a person walks: Children, the instance's row, its string field (three steps, the body on the
  member). Find each thing where it stands NOW, never kept from before a gesture; destroy each new window right after its
  checks (it covers the original's right, and where a window lands is read off the original alone); switch modes through
  the desktop's rows (the entry above). Shots: image_1 the hierarchy menu over the Point's row, image_2 the class's new
  window beside the original with the pointer parked off both, image_3 the user-mode menu over the Point's row, titled
  'aProbePoint' as the member's name is written. Where a window lands on the other sides is the next entry's. New verbs
  (L2): `cmdClickOn_InputEvents widget`, ONE click, on the ONE modifier click `syntheticEventsMouseClickHolding_InputEvents
  keysHeld` (L1, Shift's click generalised: `shiftClickOnTextSlot` rides it too); and `multiClickOnHolding_InputEvents
  positionOrWidget, keysOfEachClick`, one gesture of several clicks, each with its own keys held, through
  `_nLeftClicksAt_InputEvents` and `_syntheticEventsConsecutiveLeftClicks_InputEvents` (its `keysOfEachClick`), aimed at a
  widget's centre or at a point.
- **Where a new inspector lands, on a desktop of the test's own** (`macroInspectorNewInspectorLandsBesideItsOriginal`,
  assertion-only, both pointers): `InspectorBrowserWdgt._landingBeside` reads three values alone — the original window's box,
  the desktop's and the new window's extent — and answers RIGHT of the original, else LEFT of it (tops level), else BELOW it
  (lefts level), `APART_GAP` 16 between, the first where the whole window lies inside the desktop, else CASCADED
  `CASCADE_STEP` 48 right and down from the original's top-left. The suite's 1920 × 880 has no room below any original for
  an 808-tall window, nor room on both sides of one, so the test declares 2600 × 1400 (`testScreenExtent`,
  `macroInspectorOpensInsideATabletDesktop`'s precedent; its first assertion reads it): wide enough that a 560-wide original
  has room on BOTH its sides (1016 + 560 + 1016 = 2592 ≤ 2600), tall enough for room below a 500-tall one (40 + 500 + 16 +
  808 = 1364 ≤ 1400). It states four originals, each a RectangleWdgt (never mounted) in the product's browser in a window
  at a stated box, each opened ONCE by a Cmd-click on its first inspector's class button
  (`@cmdClickOn_InputEvents browser.inspectors()[0].classButton`: a Cmd-click puts no pop-up on the desktop, and the menu
  row runs the same action), so each of the three ORDERS is read where both of its sides have room: 560 × 500 at
  (1020, 40), room on all three sides, lands RIGHT, '1596,40' (1580 + 16, to 2596; left had room at (4, 40), below at
  (1020, 556): RIGHT before LEFT and before BELOW); 560 × 500 at (1030, 40), room left and below, not right (1590 + 16 +
  1000 = 2606 > 2600), lands LEFT, '14,40' (1030 - 16 - 1000: LEFT before BELOW); 600 × 500 at (1000, 40) BELOW alone,
  '1000,556' (right 2616 > 2600, left -16 < 0; 540 + 16, to 2000 and 1364); 1000 × 808 at (800, 300) the CASCADE,
  '848,348' (no side has room; to 1848 and 1156, inside the desktop, so moved nowhere). Each: ONE new desktop child, a
  window holding a browser on `RectangleWdgt.prototype`, '1000x808', at the top-left the rule gives, the original's box
  unchanged; each original and its window destroyed before the next, so each placing reads its own original alone. Every
  expected value a written string, its arithmetic in the macro. No new verb.
- **The CODE BROWSER walked as a person walks it: a package, a class, a category, a method**
  (`macroCodeBrowserWalksPackageClassCategoryMethod`, one shot, both pointers, `testScreenExtent` 1366 × 768): open it
  through its opener, the Dev tools menu's "Code browser" row (`MenusHelper.openCodeBrowser`), twice — from a widget's
  menu by the toolkit's `bringUpCodeBrowser_InputEvents_Macro widget` ("Dev", then "Code browser"), and from the
  DESKTOP's menu, which has no "Dev" row: a right-click at bare desktop, then "Test menu", "Others 2" (its menu titled
  "others"), "Dev tools", each row brought into view (`bringMenuRowIntoView_InputEvents_Macro`) and pressed in the menu
  the press before it opened (the desktop menu's own "Code browser" row, in developer mode, runs the same action). Each
  way opens ONE window whose browser has one step, on the packages, its rows the
  page's parts in the manifest's order (read `Object.keys(window.FIZZYGUM_PARTS)`, the record the list reads), titled
  "Code browser" (no level named yet; "Code browser — " and the trail's last level after each choice), its trail
  naming no level (the packages name none), its Find… button alone at its right end. The window opens at the code browser's default extent, as wide as its four columns
  need (`InspectorBrowserWdgt._codePathWidth`), clamped to the desktop (1139 × 768 here): hold that as a fixture, then carry it by its
  title to (0, 0) and size it by its grip (`@dragWindowByTitleTo_InputEvents`, `@resizeWindowTo_InputEvents`) for the
  picture, so the four columns stand whole. Walk with `chooseRowOfColumn_InputEvents_Macro column, label` at every
  level — "core" in the packages' column, "Point" in core's classes, "arithmetic" in Point's categories, "add" in its
  methods — and read after each choice the trail's faces as DATA ("core › Point › arithmetic › add", never re-cased),
  the sequence's subjects, and every column's width with its arithmetic: a list of values 236
  (`inspectorValueListWidth`), Point's column its chooser band's 296 (Categories, Comment, Subclasses: no Instances), a
  named category's 225 (its band of verbs), the last the rest. The body's text is the method's COMMENT above its code,
  held to `Class.withLeadingComment Point.class.commentOf("add"), Point.class.nonStaticPropertiesSources.add`. Read
  the class's members through a LOCAL name for its prototype (`pointPrototype[name]`): `Point.prototype[name]`, a computed
  key on a capitalised class, reads to `check-dead-methods.js` as a dispatch reaching every Point method, and wakes an
  allowlisted dead one. The path runs through a class the tool's own edits never touch (Point, in core), so the picture
  moves only with the tool; park the pointer on the trail band's bare stretch before the shot, midway between the last
  level's button (a piece pressing `revealTrailLevel`) and Find… (`@findButtonOf browser`), points read off the band as
  it stands, where nothing under it lights (the picture is the same under both pointers). New verbs: `bringUpCodeBrowser_InputEvents_Macro`, `chooseRowOfColumn_InputEvents_Macro`.
- **A class's CATEGORIES list and a CATEGORY's member list, on classes of the test's OWN**
  (`macroCodeBrowserCategoriesListAndFilter`, assertion-only, both pointers): make the classes from BLOCK STRINGS inside
  the `try` and delete them in the `finally`, as `macroClassKeepsItsCommentsAndCategories` does (a base filing a method
  and a FIELD under one marker and a method under another; a subclass filing two methods out of name order and a field
  under that same marker, and a method under a second; a bare class with no marker), and call the opener BY CODE,
  `world.spawnInspector K.prototype` (a class the meta-system's constructor alone makes from the test's own text belongs to
  no package, so no walk reaches it), every step
  after it by real input. Read the class's column: "all" FIRST, then the class's categories in the order its markers are
  first met, NOTHING chosen. `chooseRowOfColumn_InputEvents_Macro` a category: the next column on that category (a
  member list on the class's prototype) lists only the METHODS the class files there, by name — never the field written
  under its marker —, its toggles Methods and Inherited, no Fields; Inherited pressed adds the superclass's methods its
  OWN class files under the same name, never its field there nor its other categories. Add… in the category
  (`answerListVerbPrompt_InputEvents_Macro list, "add", name`, the name typed over the one the prompt offers, selected as it
  opens) makes a METHOD stub `->` filed there,
  which the list shows. The bare class opens with "all" alone and CHOSEN, its member list already in the second column,
  its toggles Methods, Fields, Inherited. Every expected value is read off the test's own texts by the rule under test.
  No new verb.
- **A class's COMMENT shown in the body and saved; a member's comment edited above its code**
  (`macroCodeBrowserClassCommentShowsAndSaves`, assertion-only, both pointers): on a class of the test's own (a two-line
  class comment; methods under one- and two-line comments), choose a category, then press the class column's Comment
  (`clickViewToggle_InputEvents_Macro classColumn, "Comment"`): two steps, the second the BODY on the class's comment,
  the category's column gone, the LIT toggles "Categories,Comment" (read each toggle's `isOn` off the chooser, the
  choice's toggle lit exactly while the body shows its subject). Type as a person types (`@clickOnTextSlot_InputEvents`,
  Meta+a, `@syntheticEventsStringKeys_InputEvents`), press the editor's `saveButton`, then read the class's
  `classComment`, the records the gesture added (the slice of `world.sourceEditsRegistry.records` it grew: ONE `{scope:
  "class", className, classComment}`) and the body. A text with a line of code is refused beside the hand, the FIRST
  such line named ("Cannot save this as a comment (line 2): each line of a class's comment is blank or opens with #"),
  nothing changed and nothing recorded; dismiss it by its "OK". A member's comment edited in its editor and Saved is the
  member's (`commentOf`), its code unchanged, its edit record carrying the comment, and it shows again when the member is
  chosen again after another. A compile error typed under a two-line comment is placed on the line AS TYPED (the shown
  text's line, comment lines counted). ⚠ A multi-line member's recorded source ENDS WITH A LINE BREAK (an empty last line
  in its editor): type an error right after the body's last character, never at the text's end, and hold the refusal's
  PLACE, not the compiler's words. No new verb.
- **The opener on a member of a CLASS goes through its category** (`macroCodeBrowserOpenedOnAMemberGoesThroughItsCategory`,
  assertion-only, both pointers): `world.spawnInspector K.prototype, member: name`, by code as its product callers call it,
  on classes of the test's own; read each browser's choices off its sequence as ONE string — its steps, the class
  column's chosen row, the category column's category and chosen row, its Inherited, the body's member, the trail. A
  method goes through the category its class files it under; a method in no category, a field written under a marker
  (a category lists methods only) and an inherited method filed under a category the class names nowhere go through
  "all", the inherited one with Inherited turned on. A Cmd-click on a member's row of a category's list
  (`bringListItemInView_InputEvents_Macro` first, then `@cmdClickOn_InputEvents row`, a Cmd-tap under a finger) opens ONE
  new window through the same opener — the original read as one string before and after, unchanged. No new verb.
- **Find by name: a browser's Find…, its walks, its menu and its bubbles** (`macroInspectorFindsByName`, one shot, both
  pointers): open the code browser through its opener (`bringUpCodeBrowser_InputEvents_Macro widget`) and carry its
  window by its title, then make every find as a person does, `found = findByName_InputEvents_Macro browser, typed`
  (Find… found by what it presses, `@findButtonOf browser`; its prompt answered by `answerPrompt`; `pressingEnter: true`
  for the Enter path), and READ WHAT IT ANSWERS: the pop-up the find BUILT once the answer began and shows — its menu
  ("Which class?" / "Which member?", its rows read by their labels as written, then a row chosen by
  `answerFindMenu_InputEvents_Macro menu, words`) or its bubble (its `title`, the words, then dismissed by its "OK") —
  or undefined for a walk. (A key clears nothing: after Enter the fresh pop-ups still hold the prompt it closed, which
  is why the verb answers only a pop-up built once the answer began, never `getMostRecentlyOpenedMenu()` alone.) Write each of the find's bubbles ONCE at the macro's head, as the product builds them from
  the typed name, so a ruling that changes the words changes one line. Derive every expected name from the source, never
  from the product's answer: the classes a package lists from `(new PackageRef part).namesOfMyClasses()` over
  `world.parts.partNames()` (what the find searches; a count past `InspectorBrowserWdgt.MOST_FOUND_LISTED` read off that
  listing, never off the bubble), a member's declaring classes from the class bodies, sorted as the find sorts them
  (code units: a capital before a small letter). Read a walk by the trail's LEVELS (the buttons pressing
  `revealTrailLevel`), the steps' subjects by identity (`steps[2].inspectedObject is Point.prototype`) and the body's
  member; read "NOT PRESSED AGAIN" by the IDENTITY of the steps a press would replace (a press on a row reloads IN PLACE
  the step that already shows that row's subject and replaces every step after it, so read the steps after that one: a
  re-press of core's row keeps core's step and replaces the class's) and by an editor KEEPING an unsaved edit (its text given a mark, never saved: a member chosen
  again reloads its editor); a row chosen that nothing follows by picking its column out (`pickUpAndDropAt_InputEvents_Macro`)
  and finding a fresh step there after the find; the last level REVEALED by a column whole in its set's viewport,
  both read on the SCREEN (`localPointToScreen`: a column's plane scrolls, the viewport's does not). In an object's
  inspector use a class of the test's OWN (made in the page by `new Class source, false, true` and deleted in the
  `finally`) declaring the members found, and read every toggle off the first step's view as it stands at each line,
  never off a view held from before a find (a walk may switch it). Assert Find… ABSENT where the browser shows one text
  (`InspectorBrowserWdgt.openInAWindowOn MemberRef.of(holder, name)`) and the prompt EMPTY as it opens. A lazy part's
  class is not on the harness page, whose parts are all eager: that walk is the parts rig's
  (`parts-lazy-load-headless.js`, `FIND_WALKS_TO_A_LAZY_CLASS`). Park the pointer on the bare desktop before the shot of
  the menu. New verbs: `findByName_InputEvents_Macro`, `answerFindMenu_InputEvents_Macro`, `answerPrompt_InputEvents_Macro`,
  and the locator `@findButtonOf`.
- **The VERBS of a class's categories, and a method moved to a category, on classes of the test's OWN**
  (`macroCodeBrowserCategoryVerbs`, two shots, both pointers): make the classes from BLOCK STRINGS inside the `try` and
  delete them in the `finally`, as `macroCodeBrowserCategoriesListAndFilter` does (one filing a method under a first
  category, only a FIELD under a second and a method under a third; a bare class with no marker), so every expected
  value is read off the test's own text; build the product's browser on the prototype BY CODE in windows at stated places
  (`world.openFrameWith browser, extent, topLeft`: 1000 × 808 at (100, 80), a second 780 wide at (1120, 80), so neither
  covers the other), every gesture after that by real input — rows by `chooseRowOfColumn_InputEvents_Macro`, the band's
  buttons by their verb (`clickListVerb_InputEvents_Macro`; `answerListVerbPrompt_InputEvents_Macro list, verb, name`
  for Add… and Rename…, the name typed over the one each prompt offers, selected as it opens). Read the categories list's band AS IT STANDS, as
  `macroInspectorListFootersOfferOnlyTheirVerbs` reads a band (`@listVerbsOf`, each verb's `@listVerbButtonOf`, its
  `isEnabled`, its words, its place, the band the list's last cell), the three states folded into one string, add,
  rename, remove, "none" for a verb not offered: nothing chosen and "all" read `true,false,false`, a category a method
  stands in `true,true,false`, an EMPTY one — no method; a field filed there counts for nothing — `true,true,true`; a
  press on the disabled Remove runs nothing and says why in a bubble beside the hand ('"<category>" holds 1
  method:\nonly an empty category\ncan be removed', `CategoryRef.whyItCannotBeRemoved`), the same words as its
  tooltip's second paragraph; dismiss it by its "OK". Count the world's notifications by wrapping `WorldWdgt::noteCodeChanged`
  (put back in the `finally`, as `macroInspectorDuplicateCopiesAMember` counts them) and read each verb's records as the
  slice of `world.sourceEditsRegistry.records` it grew: ONE `{categories}` per Add… or Remove, the WHOLE list it left,
  ONE `{renamesCategory, to}` per Rename…, ONE member record carrying `category` per move, each told once; after each
  verb its list is read again, nothing chosen. A refused name (one the class's categories hold, a capital, `extends x`)
  is a bubble beside the hand in the step's own words, with no record and no tell: read the desktop's NEW pop-ups that
  carry a title (a tooltip carries none), then press each one's "OK" (`@moveToItemOfMenuAndClick_InputEvents bubble,
  "OK"`). A method added in the empty category turns its Remove off in BOTH browsers' categories lists at once; the
  second browser, its chosen category renamed in the first, keeps it chosen under the new name (its column's header,
  its member list's `category` and rows), and loses that column when the first removes the category. The move: the
  menu over the method's row (`@openMenuOf_InputEvents row`; in developer mode the hierarchy menu, led by "Open in a
  new inspector", then "Move to category" opening a submenu, then a line), its "Move to category" pressed, the menu it
  opens read by `@getMostRecentlyOpenedMenu` — titled by the method's name, its rows the class's OTHER categories in
  its order, lower-case as written — and a row pressed; the emptied category's Remove turns on. The bare class's list,
  its lone "all" chosen as it opens, offers add alone. Shots: image_1 the band with the empty category chosen, all
  three enabled, the pointer parked on bare desktop first (a tooltip stands wherever a pointer rests on a widget that
  carries one); image_2 the Move to category menu open, the pointer kept where its opening press left it, on the menu,
  read before the shot to raise no tooltip (no `world.toolTipWdgt` in the line before it). No new verb.
- **The VERBS of CLASSES: a class added and removed, in a package's Classes list and a class's Subclasses list**
  (`macroCodeBrowserMakesAndRemovesAClass`, two shots, both pointers): the classes are the PRODUCT's own, made by its
  Add… and removed by its Remove, never by `new Class`; build the code browser on the packages BY CODE in a window at a
  stated place (`new InspectorBrowserWdgt new PackagesRef()`, `world.openFrameWith`), every gesture after that by real
  input, and walk to a SHORT package (dev-tools) so its rows stay in view. A list of classes offers its verbs in every
  mode, so read its band in USER mode too, switched as a person switches it: the desktop's own "Switch to user mode"
  row (a right-click on bare desktop at the park point, a hold under a finger), then its "Switch to dev mode". Read
  every expected value off the record that holds the truth, never the step under test: a package's classes off the
  parts manifest the build writes (`window.FIZZYGUM_PARTS[part].classes`, code point order), a shipped class's text
  off the vault (`SourceVault.get`, `isMadeHere` false), a shipped class's SUBCLASSES off the vault's texts too (each
  class whose text writes its class line extending it, read before anything is made — never off the class graph the
  Subclasses list reads), the name an Add offers off a test-local "is it free" (nothing `window` answers, no vault
  text, no class the manifest gives a part: the first such NewClassN), the refusals' and reasons' words written out
  from the rules. Read the band as the entries above read one (`@listVerbsOf`, `@listVerbButtonOf`, each `isEnabled`, the band
  the list's last cell), a button's WORDS as its tooltip's first line and its whole tooltip apart (a disabled Remove's
  reason stands below as a second paragraph, an empty line between: "Remove\n\nthe build ships PinoutsOverlay:\n…", and a
  press on it raises that reason in a bubble). Bring a column into view before each
  press of its band (`bringColumnIntoView_InputEvents_Macro`: a choice may have scrolled the set past it), answer an
  Add… by `clickListVerb` then its prompt — the name it offers read off `tempPromptEntryField`, then typed over (it opens
  selected) or left as offered — and its OK; read a refusal (a class's name, a browser's global, a lower-case name, a reserved
  word, `toString`, a name every object answers) as the desktop's NEW pop-ups that carry a title (a tooltip carries
  none), then press each one's "OK". Count the world's notifications by wrapping `WorldWdgt::noteCodeChanged` and read
  each step's records as the slice it grew (ONE `{defines: {source, part}}` per Add), as `macroCodeBrowserCategoryVerbs`
  does. A class made here lists no `constructor` row for the constructor the page generates for it
  (`Class.isAListedMethod`). It takes member edits as any class does: a member added through a member list's Add… is a
  field until its Save makes it a method, so read its row's kind tag and dimming before and after that Save, the member
  still chosen (every member list follows the members it lists at a code change,
  `MemberListWdgt._followMyMembersNoSettle`). A Remove's guards each from its own fixture: a class the build ships; an
  instance put on the desktop (a widget subclass made in RectangleWdgt's Subclasses list, its instances registering),
  its row chosen again after it is placed and after it is destroyed (an instance made or destroyed is no code change,
  so a choice asks the band again); a subclass made through the class's own Subclasses list; a method of another class
  saved to name it — `-> new LaterMadeProbe`, written BEFORE that class is added, which the Add accepts; then a string
  holding the name as a WORD of it, which names no class, and a string that is the name WHOLE
  (`-> classNamed "LaterMadeProbe"`), which does, as the lexer reads code (`Class._sourceNames`), the row chosen again
  after each so a choice asks the band —, then saved back, the band following at the code change itself, no choice
  made; and, for a class with no superclass, whose instances register nowhere, an object of it held in a desktop widget's field, so its band
  shows Remove ENABLED and its PRESS is refused beside the hand. A Remove's reach: a second browser on the class in a
  window and a third closed into the bin, both DESTROYED by the Remove, the bin holding the third no more, and a world
  save after it a string that names the class nowhere. Every class made is removed by the product's Remove; the
  `finally` puts `noteCodeChanged` back, destroys the windows and fixtures, then forgets any class still made here
  (`SourceVault.isMadeHere`) by the one forget, `Class.forgetMadeAtRunTime`, which takes the class's records with it,
  and puts back the mode the test began in where a failure left the world in the other, so the page ends as it began
  (its follower proves it). Shots: image_1 the Classes list on the class made, image_2 the Subclasses list on the subclass made, the
  pointer parked on bare desktop before each. No new verb.
- **Resizing a button via its handle does NOT trigger it** (`macroResizingButtonDoesntCauseItToClick`): dragging a widget's resize
  handle runs `HandleWdgt.nonFloatDragging → @target.setExtent`, never a click — `HandleWdgt.activated` is EMPTY and its
  `pressBegan` doesn't propagate ("otherwise the handle on a button will trigger the button when resizing"), so resizing a
  button cannot fire it. Fixture with a VISIBLE action: a standalone `new SimpleButtonWdgt target: box, action: "hide", face: "hide the box"`
  wired to a target box's `hide()` (a button takes ONE options object — target, action and face are all keys). Give the button a resize
  handle programmatically (`button.add new HandleWdgt` — a handle corner-attaches to whatever widget ADDS it
  (`defaultLayoutSpecWhenAddedTo`), and that widget becomes its `@target`; the same kind the
  resize/move menu adds; done directly because a small button offers no usable resize/move menu via synthetic right-click), then GROW
  it via `@dragResizeMoveHandleTo_InputEvents "resizeBothDimensionsHandle", dest` (selected by type) → the BOX is STILL visible (the
  negative assertion: resizing didn't fire `hide`). Then an ordinary `@moveToAndClickAtFractionOf_InputEvents button, [0.5,0.5]` → the
  box is hidden (the positive contrast). (Re-authored from the old version that picked the inspector's `buttonClose` onto the desktop:
  the new inspector has no such footer close button, and detaching the WINDOW's close button + clicking it to close the window triggers a
  SWCanvas "source rectangle outside image bounds" paint fault — a standalone button wired to `box.hide()` tests the exact same behaviour
  cleanly.) Fully deterministic at dpr 1 & 2 — an earlier round mistook a CAPTURE-FLOW artifact
  for nondeterminism: `--clean --no-build` removes the SOURCE refs but leaves STALE refs in the BUILD, and any image whose fresh (correct)
  render happens to match a stale ref is scored PASS during capture and therefore NOT re-saved — so `--clean` leaves it reference-less and
  verify then reports "no screenshots like this one". Use the capture script's own full flow (rebuild→drop refs, capture, rebuild→publish,
  verify), not a manual `--clean --no-build` + separate rebuild. (The `automatorV<M>_<m>_<r>` token in a reference's filename groups
  references that must agree on pixels; matching itself is purely the raw-pixel `dataHash`.)
- **A BARE button float-drags by its body and does NOT trigger mid-drag** (`macroBareButtonFloatDragsWithoutTriggering`): the third
  button-negative sibling (after the resize-handle case above and the same-morph-mouseup case `macroButtonTriggersOnlyOnSameWidgetMouseUp`).
  `ButtonWdgt.rejectDrags` returns false when the parent is the WORLD (and when the parent DECLARES the button a detachable payload —
  `wantsDetachOfChild`, which nothing in this fixture does), so a world-parented button does NOT arm its
  trigger on press: `Widget.findFirstLooseWidget` (`:2545`) returns the button ITSELF as the grab root (`grabsToParentWhenDragged` is false
  for a world child, `:2513-2536`), so the hand FLOAT-DRAGS it (`ActivePointerWdgt.determineGrabs → grab`). The action fires only via
  `activated → trigger()` (MenuItemWdgt's `activated`; `trigger` inherited from `ButtonWdgt.coffee:98-102`), gated on a same-morph mouse-up; a float-drag ends in a DROP
  (`ActivePointerWdgt.processPointerUp:435-436`), never a click → no trigger. Build the button DIRECTLY wired to a VISIBLE action: `new
  MenuItemWdgt (new CommandSpec "Demo", world, "popUpDemoMenu"), fontSize: 24, fontStyle: "sans-serif", centered: true`
  (the ctor is `(commandSpec, opts = {})`; the same action the world menu's "Demo" item uses,
  `WorldWdgt.coffee:1940`; `popUpDemoMenu` self-pops at the hand, `:2241`) + `world.add` + `setExtent` (a standalone
  item doesn't size its box to its label, so set the extent; a CENTERED `LabelButtonWdgt` re-centres its big 24pt label
  automatically on resize — `LabelButtonWdgt._reLayout` — so no explicit re-centre is needed).
  (Was a `TriggerMorph`; that deprecated class is gone — its label-bearing button role is now `MenuItemWdgt`, identical float-drag/trigger
  semantics. For a STANDALONE button with NO editable label, `SimpleButtonWdgt` is the modern idiom; here we need the flat big centred
  label, so MenuItemWdgt.) Held-button mid-drag idiom for the negative shots: `@moveToAndMouseDown_InputEvents
  button.center()` → `@syntheticEventsMouseMove_InputEvents pt, "left button"` (lifts onto the hand — image_2) → carry →
  `@syntheticEventsMouseUp_InputEvents()` (DROP, no menu — image_3) → then `@moveToAndClickAtFractionOf_InputEvents button, [0.5,0.5]` (a
  REAL click) → `@moveToItemOfTopMenuAndClick_InputEvents "Rectangle"` → carry+drop the new rectangle (image_4, the positive contrast). The
  button reads GREY in the dropped shot (the pointer rests on it post-drop: the hand's `restsOn`) and white once the pointer leaves —
  deterministic. Complement of `macroButtonTriggersOnlyOnSameWidgetMouseUp` (a CONTAINER button with `rejectDrags=true` that AVOIDS
  float-drag) and `macroResizingButtonDoesntCauseItToClick` (a resize handle, not a body drag): this covers the world-parented,
  rejectDrags-false body-float-drag branch. The fixture row is the torn-off item's twin: plain label "Demo" AND
  `opensSubmenu: true` on its `CommandSpec` (a hand-built row that opens a menu is a submenu row and draws its chevron, as
  the world menu's own "Demo" row does). No new verb.
- **A composite drags as one unit into/out of a scroll panel, clipped inside** (`macroCompositeDragsAsUnitIntoScrollPanel`): a
  composite (boxes parented under one top box) crosses a clipping container's boundary as a single assembly. A child parented under a
  non-world morph has `grabsToParentWhenDragged` true (`Widget.coffee:2513-2533`), so dragging any part climbs via `findFirstLooseWidget`
  (`:2545`) to the top box and carries the WHOLE subtree (children keep their relative offsets). A plain `new ViewportWdgt` already accepts drops (`_acceptsDrops:true` via PanelWdgt — no
  enableDrops) and clips at its bounds; dropping the composite over it routes `ActivePointerWdgt.drop → ViewportWdgt.add` (`:186`),
  which re-homes the whole composite into `@contents` (clipped where it overhangs), and `Widget.add` REMOVES the desktop shadow on the
  non-world re-parent (`removeShadow`, `:3206`) / RESTORES it on a world re-parent (`addShadow`, `:3196`). So dragging ANY of the three boxes (each by its exposed
  TOP-RIGHT corner — the part not overlapped by a sibling) carries the whole composite, demonstrated in THREE in/out cycles (grab the 1st,
  then 2nd, then 3rd box). Per cycle the held-button choreography captures it floating over the panel (a hand-child, UNCLIPPED), dropped in
  (re-parented + CLIPPED where the trailing boxes overhang an edge, shadow gone), picked back up (lifted/unclipped), dragging out, and
  dropped on the desktop (intact, shadow restored). Drop near the bottom-right (trailing boxes clip the bottom) or the top-left (leading
  boxes clip the left) — and keep the GRABBED box itself INSIDE the panel so it can be re-pressed for the out-grab. **The load-bearing
  idiom for a HELD drag (and the #1 trap): `@moveToAndMouseDown_InputEvents pt` → `yield "waitNoInputsOngoing"` →
  `@syntheticEventsMouseMove_InputEvents dest, "left button"`. The YIELD is MANDATORY — it drains the queued press so
  `world.hand.position()` is actually AT `pt`; without it the move's default `orig` reads a STALE hand position and the grab offset throws
  the morph far off-target (here off-canvas).** Build with `topBox.add child` (NOT the "attach…" menu — identical state, simpler; same
  fixture style as macroCompositeWidgetsHaveCorrectShadow); distinct box colours make "children keep their offsets" legible. Drop target =
  the POINTER position. CAPTURE GOTCHA (16 screenshots at dpr 2): building+returning all N large 2× reference images in ONE `page.evaluate`
  memory-blows the capture (and a refs-missing verify) to 30+ min — `run-macro-test-headless.js` extracts each ref in its OWN `page.evaluate`
  and frees it; a passing verify returns no failure images, so it stays fast. First composite-into-scroll-panel test. No new verb.
- **An embedded "Duplicate" button is self-replicating (copy-of-a-copy)** (`macroEmbeddedDuplicateButtonReduplicates`): a Panel's OWN
  context-menu "Duplicate" item, picked up out of the menu and dropped INTO the panel, becomes an in-panel `MenuItemWdgt` (target = the panel,
  action `"duplicateMenuAction"`). Clicking it deep-copies the whole panel and stands the copy at the panel's position + (10,10)
  (so each generation must then be carried clear via the copy's own "Pick up" — factored into the test-local verb
  `duplicateViaEmbeddedButtonAndCarryTo_InputEvents_Macro panel, dest`, which also identifies the new panel by DIFFING the panel
  population across the click); the deep copier rewires the COPIED button's target to the cloned panel (the `Duplicator`'s
  original->clone identity map), so clicking the COPY's embedded button duplicates the copy, not the original — the duplicator survives `fullCopy` and replicates
  across generations (1 → 2 → 3 → 4). SETUP reuses the `macroMenuItemDuplicatesToStandaloneWidget` idiom: `@openMenuOf_InputEvents panel` →
  `dupItem = @getTextMenuItemFromMenu @getMostRecentlyOpenedMenu(), "Duplicate"` → `@openMenuOf_InputEvents dupItem` (right-click the item → its ancestor
  hierarchy menu) → the item's own row, by the item (`@moveToRowOfTopMenuStandingForAndClick_InputEvents dupItem`) → `"Pick up"` → carried into the panel and dropped there
  (`@dropCarriedWidgetAt_InputEvents point`). Clicking the embedded button stands the copy IN PLACE at +10,+10, never on the hand: the copy reaches the hand only through its own
  "Pick up", after which a plain move-then-click carries-and-drops it (NOT a held-drag — that is only for a free morph not already on the
  hand). Locate each generation's button by a LIVE-WORLD query — the new `PanelWdgt` not yet seen, then its
  descendant `MenuItemWdgt` with `labelString == "Duplicate"` (`topWdgtSuchThat`) — never recorded coordinates. No new verb.
- **ABORT a gesture the way a browser does — `pointercancel`** (`macroPointerCancelAbortsDragWithoutClick`,
  `macroPointerCancelEndsNonFloatDrag`): `@syntheticEventsPointerCancel_InputEvents()` queues a position-less
  `PointercancelInputEvent`, the one synthetic event with no user gesture behind it — the BROWSER confiscates the
  stroke (a system gesture, palm rejection, the tab going away). The hand ABORTS
  (`ActivePointerWdgt.processPointerCancel`): a float-dragged payload lands on the WORLD where it visibly is even
  when the drag-embed dwell is ARMED, a non-float drag gets its `endOfNonFloatDrag`, and NOTHING that means "the
  user chose this" happens — no click dispatch, no menu dismissal, no armed multi-click candidate left behind.
  Use it to test what a half-finished gesture leaves behind. GOTCHAS: (a) the arm must be established BEFORE the
  cancel, because `processPointerCancel` deliberately does not re-run the dwell state machine the way `drop()`
  does — so linger with a NON-scaled numeric "yield" and then NUDGE 3px (inside `grabDragThreshold`, so no
  re-anchor) to fire the one event whose elapsed event-time arms, exactly as `macroDragEmbedWindowLingerArms`
  does; (b) to keep an open UNPINNED menu alive into the cancel, the press must land INSIDE the menu — a press
  anywhere outside dismisses it on the DOWN, so a menu item is the only state in which "did the cancel dismiss
  it?" is a real question; (c) after the abort the pointer still rests where it was, and the per-cycle hover
  re-sync (`reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges`) then sends `hoverMoved` to the widgets
  under it — so a slider knob reads HOVER, not resting, and that is itself the proof the PRESSED state was
  cleared (`SliderButtonWdgt.hoverMoved` returns early while pressed). Read the hand's state (`dragEmbedArmed`,
  `doubleClick.wdgt`, `mouseButton`) into a macro-local BEFORE the cancel: the abort clears it.

## Controllers (patch-programming)

- **Drive a TOGGLE like any other property** (`macroSliderDrivesAToggleButton`): a `SwitchButtonWdgt` declares
  `shown button` — the INDEX of the button it is showing — as its principal pin (`setToggleState`/`getToggleState`,
  `announces`), so a toggle is wired with the ordinary verb and needs nothing of its own:
  `setControllerTargetToWidgetProperty_InputEvents_Macro slider, toggle, "shown button", [0.5,0.85]`. The index is
  why a NUMERICAL wire drives it and there is no boolean payload kind — a two-button toggle is just the n=2 case — and
  the setter CLAMPS, so a slider running 0..100 lands on a real button at both extremes. Build the toggle with two
  visibly different faces (`new SwitchButtonWdgt [(new SimpleButtonWdgt face: "OFF"), (new SimpleButtonWdgt face: "ON")]`)
  or the flip is invisible in the references. GOTCHA: binding PUSHES the controller's current value, so the toggle moves
  ON CONNECT before any drag — that shot is the one that proves the wire is live, so take it.
- ⚠⚠ **THE `@` RULE, and the suffix tells you which: a `*_Macro` verb is a SUBROUTINE and takes NO `@`; a verb without
  the `_Macro` suffix is a `MacroToolkit` METHOD and takes `@`.** So
  `takeScreenshot_InputEvents_Macro "…"` and `setControllerTargetToWidgetProperty_InputEvents_Macro …` are bare, while
  `@dragSliderButtonToFraction_InputEvents`, `@moveToAndClick_InputEvents` and `@assertValuesEqual` carry it. (The
  subroutines are the ones `MacroToolkit.standardMacroSubroutines` adds as `Macro.fromString` bodies; the methods are
  the ones declared on the class.) Getting it wrong compiles fine and fails at RUN time with the thoroughly unhelpful
  `Cannot read properties of undefined (reading 'call')` — `yield*`-ing an undefined subroutine — attributed to your own
  macro body at a line number in the COMPILED generator, which is not the line you wrote.
- ⚠ **Build fixtures as CODE, not as a string for `world.evaluateString`** (the ⛔ rule in the preamble). Two mechanical
  traps if you ever write one anyway: a multi-line double-quoted string FOLDS its newlines into spaces (CoffeeScript
  string semantics), so a several-statement fixture becomes one unparseable line and fails at COMPILE time with
  `unexpected identifier` (`"""…"""` avoids that); and `@` inside the string is the WORLD while `@` in the macro body is
  the MacroToolkit — two meanings three characters apart.

- **Set target** (`macroPaletteSetTargetRecolorsPanel`): `setControllerTargetToWidgetProperty_InputEvents_Macro controller,
  panel, "color"` — the TARGET WIDGET, then the pin's label. It opens the controller's own menu (a ColorPaletteWdgt /
  GrayPaletteWdgt / SliderWdgt / … — a widget that produces a value) → "Connect" → "Connect to" (`openTargetSelector` lists only
  bounds-INTERSECTING widgets, so it MUST OVERLAP the target) → the target's row of the "target" chooser, picked BY THE WIDGET
  (`rowOfMenuStandingFor` — the rows read human names, "Panel", "Rectangle 2", "Desktop") → the property's row of the "target
  property" chooser (the pin label capitalised at the row, "Color"; pass the pin label as the pin states it); thereafter acting on
  the controller calls `target[setter](value)`. 4th arg `controllerMenuFraction` (default `[0.5,0.5]`): pass `[0.5,0.85]` for a
  SLIDER (its button covers the centre at value 50, so target the LOWER TRACK). A controller INSIDE a container needs no extra
  argument: the right-click then opens the ancestor hierarchy menu, and the verb steps into the controller's own row by the
  widget (`openOwnMenuAtFractionOf_InputEvents_Macro`).
- **Assert a controller's connection block by MEANING** (`macroTextMenuOffersOneConnectionBlock`): every controller's menu
  ends with ONE block — "Connect", then one row per live wire (`Wiring.addMenuEntriesTo`) — on
  every page, texts included (a plain `StringWdgt` is a controller too). Read it off the open menu with the two query
  lookups: exactly one row labelled "Connect" (`(@getTextMenuItemsFromMenu menu, "Connect").length`) and exactly one
  standing for each wired target (`(@rowsOfMenuStandingFor menu, target).length`); and the LAST two rows
  (`menu.testItems().filter (item) -> item instanceof MenuItemWdgt`) are "Connect" and the wire row. A text's menu is taller than the 880 world, so wheel it to its end (`@wheelOn_InputEvents menu, 3000`)
  before a screenshot that should show the block, then rest the pointer on bare desktop so no row is hovered.
- **Fan-OUT: one controller, many targets** (`macroPaletteFansOutAndDisconnects`): run connect AGAIN on a DIFFERENT target —
  since connector §P4 `wireTo` ADDS a `WireSpec` to the controller's `@wires` list instead of overwriting, so BOTH follow it and
  one click repaints both. ⚠ This is the OPPOSITE of the pre-§P4 behaviour, where a second connect silently dropped the first.
  Put ONE palette over TWO targets (PanelWdgt + RectangleWdgt); each is picked by the WIDGET the test holds, so two targets of
  one kind would be told apart just as well.
- **Disconnect ONE wire** (`macroPaletteFansOutAndDisconnects`): `disconnectControllerWire_InputEvents_Macro controller,
  panel` — a controller's own menu carries one row PER LIVE WIRE, reading `WireSpec.descriptionsOf`: the target's row name,
  " · ", the **PIN's label** (not the setter name: "Panel · color", never "Panel · setColor"), then its typed DIRECTION arrow
  (`" ➜"` one-way, `" ⇄"` two-way); the row also draws a submenu chevron, since it opens the wire's own menu, and it STANDS
  FOR the wire's target. The verb picks that row by the target WIDGET and clicks "Disconnect" in the little menu it opens.
  ⚠ A controller wired into one widget TWICE (two pins) has two rows standing for it, and the row finder throws: name such a
  row by its exact label instead. Takes the same 3rd `controllerMenuFraction` arg as set-target. The same row is also where a
  wire's **"Fires per event"** toggle lives (`macroConnectionFiresPerEventToggle` navigates it by hand: the wire row by its
  target, `@moveToRowOfMenuStandingForAndClick_InputEvents menu, slider2`, then the "Fires per event" row — its tick is DRAWN
  beside the plain label, so the label reads the same ticked or not).
- **Reach a SHAPE's own menu item ("Corner radius…")** (`macroCornerRadiusPromptOnANonBoxWidget`): an appearance
  contributes items to its widget's menu (`Widget.addShapeSpecificMenuItems` delegates), so they sit LAST. Two traps make
  the fixture, not the navigation, the hard part:
  ⚠⚠ **A right-click lands on the TOPMOST widget under it, and a widget with children answers with the ancestor
  HIERARCHY menu of the child** (rows "Text" / "Simple button"), not its own flat one. A `SimpleButtonWdgt` carrying a
  face is therefore two hops from its own items, and so is any widget inside a container — the flat menu is what a
  childless DIRECT world child gives you. Pick the fixture that gives you the menu you mean, or step into the widget's own
  hierarchy row first, by the widget (`@moveToRowOfTopMenuStandingForAndClick_InputEvents button`, or
  `openOwnMenuAtFractionOf_InputEvents_Macro button, fraction`).
  ⚠ **`ButtonWdgt` takes ONE options object** — `target:`, `action:` and `face:` are all keys, the face holding either a
  WIDGET or a plain string (a string is wrapped into a centred `StringWdgt` for you,
  `ButtonWdgt._buildAndConnectChildrenNoSettle`). A positional argument is silently taken AS the options object — a
  string yields a button with no face, a widget's own fields are read as options — with no throw.
  ⚠ A prompt opens with an edit already on its entry field and the CURRENT value in it, all of it SELECTED
  (`PromptWdgt.editMyFieldAsIOpen`, what Cmd+A does there), so typed digits replace it; a click into the field first
  places the caret instead, and then `@syntheticEventsShortcutsAndSpecialKeys_InputEvents "Meta+a"` before typing, or
  the new digits join the old.
- **PROMOTE a wire to two-way — "Follows it too"** (`macroSliderPromotedToFollowAScrollPanel`, connector §A2): the SAME row,
  one item further down. A wire only DRIVES; this makes the controller follow the pin it drives as well, so a slider wired onto
  a `ViewportWdgt`'s `scroll y` becomes a scrollbar for it. Navigate exactly as for "Fires per event" — the wire row by its
  target widget, then the `"Follows it too"` row — and click it again to demote.
  ⭐ **A copy of a pinned wire menu drives the REAL wire** (`macroCopiedWireMenuDrivesTheRealWire`): the rows name the wire by
  its (target, action) identity and tick by asking the controller's wiring (`Wiring.isWireFiringPerEvent`, `isWireTracking`),
  so a "Duplicate" of the pinned menu (its own menu, through the hierarchy menu) toggles and unticks with the original.
  ⚠ **The row is ABSENT unless the promotion would really work** (`Wiring._canTrackWire`): the pin must be readable
  AND declare `announces` on its `PinSpec`, the controller must be able to render that pin (`SliderWdgt.canReflectPin` wants a
  `SliderRange`, which a scroll frame and a spreadsheet's two scroll pins answer), and it must not already be following another
  wire. So a macro that expects the row must pick a target that qualifies — a scroll frame or a sheet — and `@assertTopMenuItemStrings` is how to prove it is
  there (or absent): `["Fires per event", "Follows it too", "Disconnect"]`, the plain labels. Which toggle is ON is the
  rows' TICK STATE, never their text (the tick is drawn): assert it by meaning, per row — the test folds each row into
  `"<label>: ticked" / ": unticked" / ": no tick"` from `row.ticks()` and `row.isTicked()` and asserts the joined string,
  so a promoted wire reads `"Fires per event: unticked | Follows it too: ticked | Disconnect: no tick"`.
  ⚠⚠ **Assert the wire's direction arrow BY STRING, never by pixel.** A wire row reads `… ➜` one-way and `… ⇄` two-way
  (typed wording), and NEITHER glyph is in the SWCanvas bitmap font — both render as the same box, so a reference image
  cannot tell them apart (connector §P2's lesson). A tick is drawn and shows in a picture, but the picture does not say
  which relationship it stands for, which is why the tick states are asserted too.
  ⚠ **Promoting PULLS: it takes the target's value and scale and moves the target not at all.** A macro asserting the effect
  should compare the target before/after (unchanged) and the controller before/after (adopted) — that pair is the whole proof.
  ⚠ **Drain after wiring before measuring anything**: making a wire fires the controller's connect-push, which is delivered on
  the NEXT drain, so a `yield "waitNoInputsOngoing"` must sit between the wiring and any reading of the target — otherwise the
  controller's constructed default lands on the target after your gesture and the numbers read as a coincidence.
- ⚠ **BOTH connection gestures live one level down, behind a single `"Connect"` row** (connector §P2; a submenu row, so it
  draws its chevron). A hand-rolled chain must click that row FIRST and then `"Connect to"` / `"Bind ⇄"` in the submenu it opens
  (`@moveToItemOfMenuAndClick_InputEvents @getMostRecentlyOpenedMenu(), …`); the shared verbs below already do.
  Grouping keeps the second gesture free of menu height, which is now a readability question rather than a correctness
  one: a pop-up too big for the world is bounded to it and SCROLLS its rows (`PopUpRowsViewportWdgt.preferredExtentForWidth`),
  so a row past the fold is reached with the wheel instead of being lost. ⚠ **A hand-rolled chain therefore brings
  "Connect" into view before pressing it** — a slider's and a text's own menus are taller than the world and "Connect"
  lies past their fold: `menu = @getMostRecentlyOpenedMenu()`, `bringMenuRowIntoView_InputEvents_Macro
  (@getTextMenuItemFromMenu menu, "Connect")`, `@moveToItemOfMenuAndClick_InputEvents menu, "Connect"` (the menu captured
  before the wheel, which under a finger is swipes ending in pointer-ups) — because the row is located by a tree walk
  (which finds it wherever it is) but PRESSED at its centre, and a press at a row that does not show whole is refused
  (MENU ROW OUT OF VIEW); the shared verbs do this at every row they press. See `macroOverTallMenuScrollsToReachItsLastRow` and
  `macroAMenuRowPastTheFoldIsPressedOnlyOnceInView`. ⚠ The `"Connect"` row, like every submenu row,
  passes `closesUnpinnedPopUps: false`: the chain of menus STANDS while each chooser opens beside its row. The candidate
  walk keeps it out all the same: `world.plausibleTargetAndDestinationWidgets` (every chooser's gather —
  attach, a handle's attach, connect, bind) prunes a TRANSIENT pop-up whole, standing or closing
  (`ClippingWdgt.plausibleTargetAndDestinationWidgets`, `isTransientPopUp`), so no menu, prompt or bubble, nor any of
  their `MenuItem`/`Text` parts, is offered as a target (three tests assert the chooser's contents BY STRING). A PINNED
  menu is a window, not a pop-up, and is offered like any widget.
- **BIND two widgets so each drives the other** (`macroBindTwoSlidersAndUnbind`): `bindControllerTo_InputEvents_Macro
  controller, target` — connector §P2's "Bind ⇄", which makes BOTH wires in one gesture and so takes **no property
  argument**: a wire delivers its producer's PRINCIPAL value, so each side's pin is forced to be its principal one. Same
  3rd `controllerMenuFraction` arg as the connect verb, and it picks the "bind with" chooser's row BY THE TARGET WIDGET.
  ⚠ The item is offered only when something can ACTUALLY be bound to, so a fixture with no bindable neighbour shows no
  "Bind ⇄" at all. ⭐ The chooser lists only widgets that can ACTUALLY be bound (read/write principal pin + producing a value, `Widget.wiring`
  + matching kinds) — a slider's knob owns no value, so it is never offered beside its slider. ⚠ PRECEDENCE is observable: the
  controller whose menu you open PUSHES its value, so start the two at different values if you want to photograph it.
- **A two-way wire's row reads `⇄`, and cutting it cuts BOTH halves** (`macroBindTwoSlidersAndUnbind`): the arrow is DERIVED
  (a tracking wire, or a target that wires back onto my principal pin), so a pair wired by hand in two "Connect to" gestures
  reads `⇄` too, and a 3-node ring correctly reads `➜` at every row. "Disconnect" on such a row removes the wire held by the
  OTHER widget as well. ⚠⚠ **Assert the arrow on the LABEL STRING, not from a screenshot alone:** `➜` and `⇄` are wording
  glyphs from the symbols atlas, a few pixels apart at 15 px, so a picture shows that a row carries an arrow far more
  surely than which one. Find the wire row by the widget
  it stands for and assert its exact label: `@assertValuesEqual "…", "Slider · value ⇄", (@rowOfMenuStandingFor bMenu,
  sliderA).labelString`. (Verified by planting the wrong arrow.) The shared `disconnectControllerWire_InputEvents_Macro` picks
  the row by its target widget and is deliberately blind to direction.
- **Fan-IN: two controllers, one target** (`macroTwoPalettesShareOneTarget`): two ColorPaletteWdgts both connected to the SAME
  panel's "color" (each overlapping the panel but NOT each other); clicking EITHER repaints, both bindings persist (most-recent
  click wins). Fan-in came free from duplication keeping the target reference; fan-out is what §P4 had to build.
- **Slider drives a target live** (`macroSlidersControlTextWidget`): wire with the 4th arg above, then
  `@dragSliderButtonToFraction_InputEvents slider, [0.5, fy]` does a press-drag-release ON the BUTTON (a non-float child drag →
  `SliderButtonWdgt.nonFloatDragging → SliderWdgt.updateValue → setValue → updateTarget`), driving `target[setter](value)` LIVE
  the whole drag (larger fy = larger value). A slider's property menu lists only NUMERIC setters; `setTargetAndAction` pushes the
  current value on binding. Use the BUTTON-drag verb (not the track-click) for a free-standing controller slider. DUPLICATING a
  controller+target composite (a panel holding a text + its sliders) deep-copies the bindings remapped to the COPY's target.
- **Hover-to-highlight a candidate** (`macroTargetingHighlightsCandidateWidget`): hovering a "target"/"new parent" chooser's
  item highlights the morph it represents (`MenuItemWdgt.hoverEntered → representedWidget().turnOnHighlight()`
  → `world.widgetsToBeHighlighted` → a record the outermost widget of its plane paints, `world.highlightRecordsPaintedBy`). Overlap a ColorPaletteWdgt with a
  rect, `clickMenuItemOfWidget… "Connect"` then `"Connect to"`, grab the menu, find the candidate BY THE WIDGET
  (`item = @rowOfMenuStandingFor menu, rect`), then
  `@syntheticEventsMouseMove_InputEvents item.center(), "no button", …` to HOVER (no click) and screenshot the highlight tint.
- **The highlight covers the EXACT SUBTREE, tracks the hover, clears on leave** (`macroHierarchyMenuHoverHighlightsExactSubtree`):
  the ancestor-HIERARCHY menu's rows stand for a widget too (`representsAWidget`) — same hoverEntered/hoverExited path — and on a nested
  composite (panel > box > rect) hovering an item floods exactly that ancestor's subtree, translucently, OVER the descendants'
  own colors: deeper item → strictly smaller region; moving between items moves the flood; hover-off clears with NO trace
  (final shot ≡ the menu-open baseline, the pixel-identical no-op idiom) while the menu stays open (menus dismiss on
  mouse-DOWN outside, not hover-out). Give the deepest fixture morph its own color (`new RectangleWdgt extent, color`) or it
  hides dark-on-dark in the un-highlighted shots.
- **A FORCED set-target choice is still PRESENTED — hand-rolled chain with screenshots between menus**
  (`macroUniqueTargetAndPropertyAreStillPresented`): a lonely ColorPaletteWdgt has exactly ONE plausible target (the world),
  yet `openTargetSelector` still opens the one-item "target" chooser (no silent auto-pick); clicking it opens the
  "target property" chooser (`ColorPaletteWdgt.openTargetPropertySelector`, `ColorPaletteWdgt.coffee:111`, from
  `target.pinsOfKind "color"` — the world offers "background color" + "color", its rows reading "Background color" + "Color"),
  and picking "Color" yields a binding a palette click then proves (the whole desktop recolours). To screenshot BETWEEN the
  menus, hand-roll the `setControllerTargetToWidgetProperty…` chain — remembering that BOTH connection gestures sit one level
  down behind the `"Connect"` row — and capture each popup fresh (`targetMenu = @getMostRecentlyOpenedMenu()` right
  after `"Connect to"`; `propertyMenu = …` right after the target click), driving later clicks via the captured refs; assert
  the one candidate with `@assertTopMenuItemStrings ["Desktop"]` (the wording is the point here) and that it leads on with
  `((@rowOfMenuStandingFor targetMenu, world).opensSubmenu is true)`, then click it by the widget
  (`@moveToRowOfMenuStandingForAndClick_InputEvents targetMenu, world`). GOTCHA: clicking the world's row parks the pointer on a
  candidate item whose hover highlight-tints the morph it represents — the WHOLE WORLD — and the property menu pops OVER the
  item so no hoverExited fires; hover the property menu's "Color" item (`@getTextMenuItemFromMenu propertyMenu, "Color"` + a
  no-button move) before the shot to clear the tint (and match the recording's hover-highlighted row). No new verb.
- **A two-way slider↔text patch cycle, text as SOURCE, guarded** (`macroSliderTextTwoWayPatchCycle`): wire `slider.value → text
  "text"` AND `text → slider "value"` so the two bind into a 2-node LOOP; driving either end chases the value to the other and the
  dataflow engine's visit-once rule (each node is applied at most once per drain pass, plus the equal-value cutoff) stops the loop
  after one hop. The TEXT is a controller SOURCE — TYPING into it moves the
  slider (visible, not just an internal back-edge). KEY: both controllers are world children positioned to OVERLAP, so each "set
  target" menu lists exactly ONE candidate of the wanted class (one text / one slider) and is unambiguous — **so NOTHING is
  repositioned to wire, and nothing jumps.** The minimal form of the cycle. A naive 3-node `slider→text→slider` ring tempts you to
  `moveTo`-PARK a slider mid-wiring to disambiguate its `text→slider2` leg (the text hub overlaps BOTH sliders) — which reads on
  screen as the slider "jumping around for no reason" (a reposition by a call = a teleport, the anti-pattern flagged for dropped morphs);
  DON'T. Either use this 2-node cycle, or wire the full 3-node cycle WITHOUT moving anything by selecting the ambiguous leg BY MEANING
  (see `macroSliderTextSliderPatchCycle` below). Drive: `@dragSliderButtonToFraction_InputEvents slider, [0.5,fy]` (slider→text), then edit the text via
  `world.edit text` (escape hatch — left-clicking a short number in a wide box overshoots the empty-text `slotAt`, see
  `macroInspectorWorkAreaEvaluatesCoffeeScript`) + `Meta+a` + typed digits (text→slider). FIXTURE gotchas: KEEP the ctor's
  wrap-to-own-width (`softWrap` on, the default — `softWrap = false` shrinks the box to its natural content width, so it stops overlapping the slider and `"Connect to"` can't find it);
  a plain slider's track is the opaque `chrome` groove (`Theme.sliderTrack`) and its thumb a `paper` knob inside a `line` wall, so the button (= the value)
  shows as built; a fixture that tints the track (`slider.color = …`) keeps its tint. No new verb.
- **The full 3-node slider→text→slider cycle — each component drives the other two, wired with NOTHING moved**
  (`macroSliderTextSliderPatchCycle`): the 3-node sibling of the above. `slider1 → text "text"`, `text → slider2 "value"`,
  `slider2 → slider1 "value"` close a ring, so dragging slider1, dragging slider2, OR typing the text each drives the other two (the
  guard stops each lap). Wiring it IN PLACE needs two tricks: (1) place the two sliders ADJACENT with a ~1px bounding-box OVERLAP —
  enough that `slider2`'s `"Connect to"` lists `slider1` (so `slider2→slider1` wires unambiguously) while their BUTTONS stay distinct
  (give them different track colours too, so the two sliders are easy to tell apart); and (2) wire the leg whose chooser lists
  BOTH sliders — `text→slider2`, since the text overlaps both — BY MEANING: right-click the text → `"Connect"` → `"Connect to"`,
  then in the "target" chooser pick the row whose target IS slider2. **The reusable bit — selecting a chooser row by the widget
  it stands for:** `Wiring.openTargetSelector` passes each candidate target widget as the row's `argumentToAction1`,
  which is what `MenuItemWdgt.representedWidget` answers, so `@moveToRowOfMenuStandingForAndClick_InputEvents menu, slider2`
  (the test spells the same query out, `menu.topWdgtSuchThat (item) -> (item instanceof MenuItemWdgt) and
  (item.argumentToAction1 == slider2)`), then `@moveToItemOfMenuAndClick_InputEvents @getMostRecentlyOpenedMenu(), "Value"`.
  The two sliders' rows read "Slider" and "Slider 2" by their order in the menu, which is why the wording is no handle on
  WHICH slider: when a chooser lists two candidates of one kind, NEVER park a widget to disambiguate — pick the row by the
  widget it stands for (the shared connect verb does exactly that). No new verb.

## Layout

- **Stretch-panel fractional reflow — pin the recorded proportions' VALUES** (`macroStretchPanelChildrenReflowOnResize`,
  `macroStretchChildHandleResizeSurvivesReflow`, `macroStretchChildDetachReaddKeepsProportions`): build a real stretch
  app fixture DIRECTLY in the macro
  (`win = (new SampleDashboardApp()).buildWindow()`) — the programmatic-add path is the mechanism under test, and its
  proportional record (a `StretchLayoutSpec` on each child, spec-unification arc) arrives via the framework seed
  (the auto-bookkeeping arc's fill drain), not per-site calls — then resize
  the WINDOW via sanctioned direct `win.moveTo` + `win.setExtent` (the outer corner resizer is OFF-CANVAS at the
  960×440 harness resolution — the off-canvas-resizer precedent; the resize gesture is not under test, the REFLOW is)
  and screenshot at two+ sizes: the children must sit at the same proportions in every shot. The ratio-preserving
  `StretchableWidgetContainerWdgt` letterboxes the panel at wide sizes — expected, and it gives the fractions a second
  imposition size for free. To reach a CHILD window inside the panel, walk from the returned window:
  `panel = win.topWdgtSuchThat (w) -> w.constructor.name is "StretchablePanelWdgt"` then filter
  `childrenNotHandlesNorCarets()` by class name (⚠ NOT `firstChildSuchThat`, which scans DIRECT children only —
  the panel is nested at `win.contents.contents`). A child's OWN corner resizer IS drivable as real input
  (`@resizeWindowBy_InputEvents child, (new Point dW, dH)`); the release re-records
  the child's spec (`HandleWdgt.pressEnded` → the world's post-flush re-record drain), so a later holder resize
  scales the USER's size — the second test pins exactly that. The third test pins the spec's per-ATTACHMENT
  lifecycle with value-asserts (detach nils the active spec; re-add derives a FRESH recorded spec whose four edge
  fractions are exactly equal at unchanged geometry — the heal→fill-drain provenance path end-to-end). ⚠ These
  tests are the only oracle for the record's VALUES: the census sees only self-consistency (a stable-but-wrong
  fraction passes it). ⚠ When planting wrong values to prove such a test can fail, overwrite the edge fractions ON
  the child's `layoutSpec` (e.g. shift `leftFraction`/`rightFraction` together) — the spec is atomic (it exists
  whole or not at all; the old plant-BOTH-fields gotcha died with the fields), and a plant must happen AFTER the
  drains have run (a provisional or missing spec is legitimately re-derived).
- **Proportional stack cells** (`macroLayoutBasicProportions`): make a holder a horizontal stack —
  `holder.add cell, layoutSpec: cell.divisionBox()` per cell (`add`'s shape is `(aWdgt, opts = {})`) +
  `cell.setMinAndMaxBoundsAndSpreadability(min,
  desired, k*DivisionStackLayoutSpec.SPREADABILITY_MEDIUM)` (k = its share of spare space). Position with `moveTo` BEFORE `world.add`, then
  `holder.add new HandleWdgt` — a handle corner-attaches to whatever widget ADDS it (`defaultLayoutSpecWhenAddedTo`),
  and that widget becomes its `@target`; lone holder ⇒ lone handle. Resize via
  `@dragResizeMoveHandleTo_InputEvents` and the cells redistribute by spreadability. Distilled from the first holder of
  `world.widgetFactory.setupTestScreen1` (`WidgetFactory.coffee:174`).
- **TEXT widgets as stack cells, via "Attach with horizontal layout"** (`macroStringWdgtAndTextWdgtResizingInLayout`): the
  text-in-layout bridge — the layout macros above use plain rectangles as cells, the text-resize macros resize FREE text; this
  one puts a `TextWdgt` and a `StringWdgt` INSIDE a stack and resizes the HOLDER. The menu mechanic: "Attach with horizontal
  layout" (`Widget.attachWithHorizLayout`) pops a "new parent" chooser of INTERSECTING morphs (rows reading their human
  names, no arrow — pick the holder's row BY THE WIDGET, `@moveToRowOfMenuStandingForAndClick_InputEvents menu, rect`) whose pick runs
  `newParentChoiceWithHorizLayout` = `holder.add child, layoutSpec: theWidget.divisionBox(axis)`, the axis the holder's
  cells already run (`'x'` in a holder with none yet) — turning a plain demo RectangleWdgt into a
  horizontal stack that FITS to its cells when small and SPLITS its width between them when grown. Resizing through the real
  resize/move handles re-wraps the TextWdgt's paragraphs to its CELL width (and re-fits the font SMALLER when the cell
  narrows); the StringWdgt cell honours its own menu (reached through the cell's row of its hierarchy menu, by the widget) —
  "Align center" (`StringWdgt.alignCenter:342`), "Align middle" (`.alignMiddle:351`), "Shrink to fit"
  (`.togglefittingSpecWhenBoundsTooSmall:1155`, inherited by TextWdgt) — the leading glyph decorations are part of each EXACT
  label, so click via `@moveToItemOfMenuAndClick_InputEvents menu, "Align center"` once
  `bringMenuRowIntoView_InputEvents_Macro (@getTextMenuItemFromMenu menu, "Align center")` has brought it into view
  (the string's own menu is taller than the world, its alignment rows past the fold); and caret editing keeps working in a
  cell (`@moveToAndClickAtFractionOf_InputEvents` → `@repeatSpecialKey_InputEvents "Shift+ArrowRight", 3` → overtype). FIXTURE
  GOTCHAS: create the widgets through the REAL demo/test menus (`world.create` floats them on the hand, a mouse-down drops them;
  the demo StringWdgt is `isEditable=true` unlike direct construction) and author the drop spots so the texts OVERLAP the
  rectangle (attach lists only intersecting morphs); reach the holder's menu from a CELL through the hierarchy menu ("a
  Rectangle" prefix); scope the corner-handle lookup to the holder's subtree (`rect.topWdgtSuchThat ... resizeBothDimensionsHandle`
  — mode handles attach to their TARGET); and `TextWdgt extends StringWdgt`, so locate the string with an
  instanceof-TextWdgt EXCLUSION. No new verb.
- **Re-proportion a stack LIVE by dragging the divider** (`macroStackDividerReproportionsCells`): the INTERACTIVE sibling of basic
  proportions above — a `StackElementsSizeAdjustingWdgt` placed BETWEEN two cells in the stack (`holder.add lime/divider/blue,
  layoutSpec: theCell.divisionBox()`; the shape of `WidgetFactory.setupTestScreen1`'s first adjustable holder, at the test's own
  sizes, BLUE with twice LIME's spreadability). A drag on the divider runs `StackElementsSizeAdjustingWdgt.nonFloatDragging`, which
  maps the pointer into the divider's plane, takes the grab grip off it, and asks the split's closed-form solve
  (`_maxDimsPuttingMyLeadingEdgeAt`) for the max widths that put the divider's leading edge exactly there: one flanking cell's max
  raised by as much as the other's is lowered, which re-apportions the stack's SPARE width (its width less its cells' desired widths
  together) between the two. Drive it with the HELD-DRAG idiom (a per-test helper, `dragStackDividerBy_InputEvents_Macro divider, Δ`):
  `p = divider.center(); @moveToAndMouseDown_InputEvents divider; yield "waitNoInputsOngoing"; @syntheticEventsMouseMove_InputEvents
  (new Point (p.x+Δ), p.y), "left button"; yield "waitNoInputsOngoing"; @syntheticEventsMouseUp_InputEvents()`. GOTCHAS: a plain CLICK
  on the divider is a NO-OP (it returns early on an absent drag delta) — you MUST move while held; the post-mouse-down
  `yield "waitNoInputsOngoing"` is mandatory (the target is the ABSOLUTE pointer less the grab grip, so a stale grip offsets the
  whole drag); a drag moves nothing unless the holder is wider than its cells' desired widths together (outside the division
  arrange's third regime the solve answers nothing), so widen the holder first; and the range is BOUNDED — the solve clamps a move
  so no flanking cell goes below its DESIRED width. Between the two bounds the divider lands exactly under the pointer by any route
  (one large move and many small ones reach the same split), and past a bound it stays on it and re-syncs once the pointer comes
  back — the sibling `macroStackDividerFollowsPointerExactly` asserts that tracking as values. This test pins the SPLIT in
  pixels: ONE firm rightward drag that overshoots BLUE's bound, so its shot shows the clamp, LIME the wider cell. Resize the holder
  by its lone HandleWdgt (`@resizeWidgetBy_InputEvents holder, delta`) to show the dragged split survives a container resize: the
  moved max widths are fields of the cells' division boxes, so each cell takes the same share of the new spare. First
  interactive-layout-re-proportioning test. No new verb.
- **VERTICAL division stack — the 'y' transpose of the proportional-cells recipe**
  (`macroStackDividerFollowsPointerExactlyVertical`): attach each cell with `holder.add cell, layoutSpec: cell.divisionBox('y')`
  and the cells divide the holder's HEIGHT — the same axis-parameterized `StackLayoutEngine` as the 'x' row, so the same
  `setMinAndMaxBoundsAndSpreadability(min, desired, spreadability)` boxes apply, with their HEIGHT halves as the main
  dims (the width halves are the cross axis; a nested container derives both recursively from its own children — SUM on
  its division axis, MAX on the cross). A divider is a `StackElementsSizeAdjustingWdgt` added with `divider.divisionBox('y')`
  between the cells: it drags vertically (`row-resize` cursor) with the same 0px-exact closed form — the named test
  value-asserts every beat against the live hand, incl. the past-bound re-sync; drive it with the HELD-DRAG idiom of the
  divider entry above. ⚠ ONE AXIS PER PARENT: mixed `divisionBox` axes under one holder are a loud console.error (first
  child wins — `Widget._divisionChildrenAxis`); to mix directions, nest a row INSIDE a cell (border entry below). No new verb.
- **Cross-axis alignment of a division cell — the crossAlign knob** (`macroDivisionCrossAlignment`): a cell opts out of
  the classic full-band stretch by setting `cell.divisionBox().crossAlign = 'start' | 'center' | 'end'` (default
  `'stretch'`) before/after the add: the engine's placement loop then gives the cell its own cross-axis DESIRED extent
  (recursively derived for a nested container) seated at the chosen edge/middle of the band — in an 'x' row the cross
  axis is VERTICAL, so start/center/end = top/middle/bottom. Growing the band (a taller `holder.setExtent`) shows the
  distinction: a stretch cell fills the new height while aligned cells KEEP their desired cross extent and track their
  edge. No new verb.
- **BORDER layout (N/W-C-E/S) is COMPOSITION, not an engine** (`macroVerticalDivisionBorderSkeleton` — THE
  border-composition template): a 'y' division stack `[North | divider | centerRow | divider | South]` whose middle cell
  is itself an 'x' division row `[West | divider | Center | divider | East]`. Near-fixed bands take `SPREADABILITY_NONE`
  boxes; the middle band and Center take spreadable ones, so they absorb the spare height/width respectively. The nested
  row also exercises the recursive box derivation: the middle cell's height box derives from its own x-children
  (cross-axis max), never a hand-set box. The test's three shots pin composed placement, a wider+shorter resize (fixed
  bands hold thickness), and a live vertical-divider drag inside the composition (North grows, the middle band shrinks,
  South stays). Product twin: `WidgetFactory.createBorderLayoutScaffold` (the "Border layout scaffold" demo-menu row).
  No new verb.
- **Hiding a stack cell does NOT redistribute — visibility is layout-blind** (`macroLayoutsAndVisibility`): `hide()`/`show()`
  only flip paint state (`Widget.hide:1841`/`show:1860` touch `@isVisible` + the bounds caches; NEITHER calls
  `invalidateLayout`), and `_reLayout`'s three stack-distribution loops filter children by `layoutSpec` only
  (`Widget.coffee:4334/4358/4392`) — `getDesiredDim`/`getMinDim` gate on `isInCollapsedSubtree()`, never on visibility (`:4089-4098`).
  So a HIDDEN cell keeps its allocated slot (the holder's own background — Widget default `Color.create 80,80,80` — shows
  through the gap), keeps receiving its spreadability share when the holder is resized WHILE hidden, and `show()` paints it
  straight back into the kept slot with no fresh layout pass: a hide/show round-trip at a fixed size is BYTE-EQUAL (assert via
  matching dataHashes), and hide → resize → show ends pixel-identical to never having hidden at all. CONTRAST: `isInCollapsedSubtree()`
  zeroes the layout dims, so COLLAPSE really does redistribute where HIDE does not — `macroLayoutsAndCollapsing`, the next
  entry, which reuses this fixture verbatim (the green|divider|blue equal-spreadability holder — `setupTestScreen1`'s second
  holder — plus its lone HandleWdgt). The recording had to `show()` the cell back through an
  INSPECTOR eval (a hidden morph can't be right-clicked); the macro drives `blue.hide()`/`blue.show()` directly, the
  `macroHideUnhideWidgetChain` convention. No new verb.
- **Collapsing a stack cell DOES redistribute — collapse is layout-aware** (`macroLayoutsAndCollapsing`): the contrast twin
  of the visibility entry above, same fixture VERBATIM, opposite mechanic. `collapse()`/`unCollapse()`
  (`Widget.coffee:1883/1895`) BOTH call `invalidateLayout()` (hide/show call neither), and the dimension getters the stack's
  distribution loops read — `getDesiredDim`/`getMinDim`/`getMaxDim` — gate on `isInCollapsedSubtree()` and return zero for a
  collapsed cell (`:4089-4098`): the moment a cell collapses, `_reLayout` re-runs and hands its WHOLE share to the siblings
  by spreadability (the divider rides to the holder's edge; no gap), every resize-while-collapsed keeps distributing to the
  others, and `unCollapse()` re-runs the same distribution off the UNTOUCHED division spec (the cell's `_divisionBox` knob) — a collapse/unCollapse
  round-trip at a fixed size is BYTE-EQUAL, and collapse → resize → unCollapse ends as if never collapsed. Verified
  cross-test: this macro's image_1/image_5 are byte-identical (same dataHash, both dprs) to `macroLayoutsAndVisibility`'s —
  the two tests share their exact endpoints and differ ONLY in who holds the space in between. Drive
  `blue.collapse()`/`blue.unCollapse()` DIRECTLY — they are the very methods the context "Test menu"'s `Collapse` /
  `Un-collapse` items call (`Widget.coffee:3284-3288`), and the un-collapse item is unreachable by right-click anyway (a
  collapsed cell is zero-size; the recording used an inspector eval — scaffolding). No new verb.
- **Layout spacer / spring** (`macroLayoutSpacerEatsSpareSpace`): a `LayoutSpacerWdgt` is a spring (ctor passes spreadability
  `weight*DivisionStackLayoutSpec.SPREADABILITY_SPACERS` = 1e8, a ~1e6 max that dwarfs any cell's), so in a stack it absorbs almost all spare
  width and the cells stay at DESIRED size. Reuse `world.widgetFactory.setupTestScreen1()` (8 holders, several `[spacer|adj|green|adj|blue|adj|yellow|adj|spacer(2)]`);
  locate holders as `world.children.filter (c) -> c instanceof RectangleWdgt and c.children.length > 0`, each handle a HandleWdgt
  among the holder's OWN children. DRIFT: the current layout settles a stretched stack's cells at DESIRED width, so two holders
  match ONLY if their cells share a desired size — pick the two desired-30 holders differing in spreadability (MEDIUM vs NONE).
- **Stack grows with content** (`macroVerticalStackPanelGrowsWithContent`): a `VerticalStackPanelWdgt`
  (`constrainContentWidth` defaults true) stacks children, constrains each child's WIDTH to the panel, and — being `tight` —
  grows its HEIGHT to the children (`_positionAndResizeChildren`, `VerticalStackPanelWdgt.coffee`: re-wraps each
  FIT_BOX_TO_TEXT text child to the available width via `softWrap` — the retired `maxTextWidth`'s replacement — sums child heights into `_applyHeight`). Reproduce the demo widgets exactly (`new
  VerticalStackPanelWdgt` at 370×325 = `demoMenus.createVerticalStackPanelWdgt`; each text = `demoMenus.createNewWrappingSimpleTextWdgtWithBackground`,
  a 2-paragraph Lorem + cream bg); DROP each in with `@dragWidgetTo_InputEvents text, panel` (fires `_reactToChildDropped →
  _positionAndResizeChildren`), so a second drop ~doubles the height. (A tight EMPTY box taller than one child SHRINKS on the first add
  — start from substantial content.) The reusable fixture for the big `Width*VerticalStackPanel` family.
- **Stack SHRINKS when a child is removed** (`macroVerticalStackPanelShrinksOnParagraphRemoval`): the SHRINK complement of the
  grows entry above — a tight, width-constraining `VerticalStackPanelWdgt` tracks its height DOWN as well as up. Removing a
  child fires `_reactToChildRemoved → _positionAndResizeChildren` (`VerticalStackPanelWdgt.coffee:52-57`), which re-sums the (now fewer)
  child heights with NO floor while tight & non-empty (`:130-131`) → the panel snaps down to hug the remaining paragraph. The
  removal hook fires when the dragged-out child is re-parented to the world (`Widget.coffee:2249-2250`). Build like the grows
  fixture (bare `new VerticalStackPanelWdgt`, two yellow wrapping `SimpleTextWdgt` dropped in via
  `@dragWidgetTo_InputEvents text, panel`), then REMOVE the last. KEY GESTURE: a child of a TIGHT stack is NOT independently
  float-draggable (a float-drag grabs the whole STACK — eyeball-caught: dragging the paragraph moved the entire stack), so detach
  it through its hierarchy menu's "Pick up", with the toolkit's `pickUpAndDropAt_InputEvents_Macro part, dropPoint`
  (right-click → the part's own row, by the widget, reading "Text" → "Pick up" = `Widget.pickUp → world.hand.grab`, then the drop:
  the walk and a click, the mouse-DOWN releasing what the hand carries). GOTCHAS: keep paragraphs MODERATE so the whole stack stays on-screen (a
  clean right-click on the last paragraph — tall paragraphs put its centre at the canvas edge); drop the removed paragraph well
  inside the desktop, clear of the stack, so the world extent (hence the SWCanvas frame) stays put. No new verb.
- **Font-size change REFLOWS the whole document — in place, and exactly reversibly**
  (`macroSimpleDocumentAllReflowsCorrectlyAsIChangeFontSize`): `SimpleTextWdgt extends TextWdgt` (default
  `originallySetFontSize = 12`, `SimpleTextWdgt.coffee:25`), so the real "Font size…" prompt (Meta+a selects the value,
  overtype, OK — the Text-section prompt idiom) re-renders a paragraph IN the flow; the width-constraining stack re-wraps the
  bigger glyphs to the document's width (at 90 the words wrap one per line), pushes the following siblings down, and the scroll
  panel's content extent — hence its scrollbar — tracks the growth while the VIEWPORT STAYS PUT (the reflow happens in place).
  The machinery is exactly reversible — assert the round-trips BY BYTE-EQUALITY: a wheel-down tour + wheel-back-to-top
  reproduces the pre-tour shot's dataHash (the clamp lands exactly on offset 0), and setting the size back to the DEFAULT 12
  reproduces the pre-change shot's dataHash pixel-for-pixel. FIXTURE: the document demo is just `new
  DocumentViewportWdgt` at (35,30) 370×325 (`demoMenus.createDocumentViewportWdgt`, `DemoMenus.coffee:651` — it ships with the
  default "A small string…" paragraph); drop-to-insert puts a dropped widget AFTER the sibling whose span contains the drop Y,
  appending below everything (`VerticalStackPanelWdgt._addNoSettle`) — three authored drops produce lorem/small/lorem,
  including a REORDER of an existing paragraph by dropping it onto another paragraph's span (pick a drop Y inside that span
  under BOTH the pre- and post-grab layouts — the flow tightens the moment the grabbed paragraph leaves it). GOTCHA: after the
  font change a paragraph's CENTRE can lie below the viewport clip, so `@openMenuOf_InputEvents` (a centre right-click) would
  miss the document entirely — right-click a VISIBLE fraction instead: `@moveToAndClickAtFractionOf_InputEvents para, [0.5,
  0.04], "right button"`. A paragraph inside a document opens the HIERARCHY menu — step into the paragraph's own row by the
  widget (`@moveToRowOfMenuStandingForAndClick_InputEvents menu, para`).
  No new verb.
- **Stack loose when empty, tight when filled — via the resize HANDLE** (`macroStackPanelLooseWhenEmptyTightWhenFilled`): a
  width-constraining `VerticalStackPanelWdgt` resizes COMPLETELY FREELY (both dims) while EMPTY but only in WIDTH once
  filled (HEIGHT fixed to the wrapped text). `_positionAndResizeChildren` (`:73`) sums child heights, then `if !@tight or
  childrenNotHandlesNorCarets.length == 0: newHeight = Math.max newHeight, @height()` (`:130-131`) keeps the dragged height ONLY
  when loose or EMPTY. Resize via the real HANDLE: `@openMenuOf_InputEvents panel` → "Resize/move…" →
  `@dragResizeMoveHandleTo_InputEvents "resizeBothDimensionsHandle", dest`. KEY: once filled the text COVERS the panel, so bring up
  its handles via the panel's row of the text's hierarchy menu, found by the panel (it reads "Stack"). Screenshot WITH the handles showing, then click
  empty desktop to exit. `world.add text` to detach the content and empty the stack.
- **A lone centered widget stays centered** (`macroCenteredWidgetStaysCenteredWhenAlone`): a stack child's
  `VerticalStackLayoutSpec.alignment` (`"left"|"center"|"right"`, default left) drives its horizontal placement; `setAlignmentToCenter`
  is what the "<the child's row> → Layout in stack → Align center" menu item calls — `heart.layoutSpec.setAlignmentToCenter()` is the direct
  equivalent (sets the field AND relayouts). The centering SURVIVES the child becoming the only element: `ViewportWdgt._positionAndResizeChildren`
  has dedicated lone-centered-child support (`:288-303`) that keeps it centered instead of snapping its left to the viewport. Drop a `new
  HeartIconWdgt (Color…)` into a `DocumentViewportWdgt`, center it, then `@dragWidgetTo_InputEvents defaultText, (a desktop point)`
  to remove the default text — the heart stays centered alone. GOTCHA: a widget has NO `.remove()`; drag it out (or re-parent via `world.add`).
- **Padding is real morph area — sliders + palette-reveal + drag-by-the-band** (`macroPaddingAreaIsPartOfWidget`): a RectangleWdgt paints
  two layers (`RectangularAppearance.coffee:71-88`) — `backgroundColor` over the FULL bounds, `color` over the padding-inset tight region
  `boundingBoxTight()` (`Widget.coffee:679-680`, edges inset by paddingTop/Bottom/Left/Right `:658-668`). The padding band between them is part
  of the morph, but while UNPAINTED it is click-through. Reproduce basicMorphPadding via PATCH-PROGRAMMING: build the rect + FIVE SliderWdgts
  + a ColorPaletteWdgt all OVERLAPPING it (REQUIRED — `"Connect to"` lists only widgets whose bounds intersect the controller), then
  `setControllerTargetToWidgetProperty_InputEvents_Macro slider, rect, "padding"|"padding top"|"…bottom"|"…left"|"…right", [0.5,0.85]`
  (the centred slider button covers a centre right-click → right-click the LOWER TRACK) and
  the palette → `"background color"`. `@dragSliderButtonToFraction_InputEvents slider,[0.5,frac]` insets the dark interior; a palette click
  (`@moveToAndClickAtFractionOf_InputEvents palette,[0.62,0.4]`) paints the BACKGROUND blue → the band shows (the morph extends beyond its paint);
  then DRAG the rect by that blue band to prove the padding area is a grabbable part of the morph. GOTCHAS: (a) wiring a slider applies its
  CURRENT value on bind, so padding is already on before you drive; (b) a free morph is dragged with the HELD-DRAG idiom
  (`@moveToAndMouseDown_InputEvents pt` → `yield "waitNoInputsOngoing"` → `@syntheticEventsMouseMove_InputEvents dest,"left button"` →
  `@syntheticEventsMouseUp_InputEvents()`), NEVER a one-shot press-drag-release (the grab never registers); (c) the drag-by-band works ONLY after
  the background is PAINTED — an unpainted band is click-through — so do the drag AFTER the palette click. Property labels read from the recording.
  First padding test (renamed from macroPaddingInsetsInterior).

## Sliders & popovers

- **Slider-button state colours + cross-slider grab** (`macroSliderButtonStateColors`): a `SliderButtonWdgt` paints, read at paint,
  `normalColor`/`highlightColor`/`pressColor` per state (else the theme's `sliderThumb*Fill` roles), inside a 1 px `sliderThumbStroke` wall
  (`sliderThumbPressStroke` while pressed), each look read off the hand as it paints (`_showsPressed`: the hand presses or
  non-float-drags it; `_showsHover`: the pointer rests on it and the hand is dragging nothing). `demoMenus.makeSlidersButtonsStatesBright()`
  (`DemoMenus.coffee:87` — the "Make sliders' buttons states bright" test-menu row; NOT the `menusHelper` global, which does
  not carry it) recolours every EXISTING slider button BLACK/BLUE/LIME — call it AFTER `world.add`; it writes the overrides without a repaint, so
  a test then calls `slider.button.setColor slider.button.normalColor`, which repaints. (A slider that is a viewport's scroll indicator ignores that scheme while it is one: its thumb wears the indicator's colours and no wall, `SliderButtonWdgt._fillForMyState` / `_strokeForMyState`.) HOLD each state:
  hover via a no-button move onto the button (highlighted, persists), then `@moveToAndMouseDown_InputEvents slider.button`
  (pressed, held). A plain slider and its thumb are opaque as built: no alpha fixture is needed. CROSS-SLIDER GRAB (two sliders): while one is GRABBED, a move with the button HELD (`…, "left button"`) over the OTHER
  handle does NOT highlight it (its hoverEntered early-returns while dragging), and the grabbed button FOLLOWS the hand vertically
  clamped to its own track.
- **Popover stays open while its slider is dragged out** (`macroPopoverStaysOpenWhenSliderDraggedOut`): a pop-up normally closes
  on a mouse-DOWN outside it, but DRAGGING its slider keeps it open even when the pointer leaves its bounds. Pressing a slider
  button whose slider's parent is a `PromptWdgt` starts a NON-float drag (`SliderWdgt.pressBegan → nonFloatDragWdgtFarAwayToHere`;
  `SliderButtonWdgt.detachesWhenDragged` is false while parented to a slider), and on the mouse-UP `cleanupMenuWdgts` is SKIPPED
  while a non-float drag is in progress. Open a RectangleWdgt's "Transparency…" popover, `prompt = @getMostRecentlyOpenedMenu()`,
  `slider = (prompt.rowsPanel.children.filter (c) -> c instanceof SliderWdgt)[0]` (the ROWS, not `prompt.children` — a pop-up's
  direct child is its scroll frame, and that frame's own scrollbars are SliderWdgts too), then press-drag-release its button to a point far OUTSIDE
  the popover. The alpha commits on "OK", so only the value FIELD changes live. The INVERSE of dismiss-on-mousedown-outside.
- **A slider dragged across surfaces keeps its button** (`macroSliderDraggedAcrossSurfacesKeepsButton`): grabbing a slider by
  its BACKGROUND (the track, NOT the button) and dragging it onto a plain panel, then a scroll panel, then the desktop never
  pages its button — a slider sitting on a panel/scroll-panel is NOT that panel's scrollbar. A standalone slider's track-press
  escalates (`SliderWdgt.pressBegan` gate at `:258` is false off a `ViewportWdgt`/`PromptWdgt` parent) and the float-drag
  grabs the WHOLE slider (`Widget.detachesWhenDragged` true; `findFirstLooseWidget` returns the slider) — so the slider moves and
  its button rides along, never calling `updateValue`. CRUX: dropping onto the scroll panel re-parents the slider into the panel's
  inner `@contents` (`ViewportWdgt.add :186-194`), NOT as the `@vBar`, so the paging gate STAYS false in every state and a later
  track-grab still doesn't page. Grabbing the BUTTON instead would non-float-drag it and PAGE the value
  (`SliderButtonWdgt.nonFloatDragging`) — so grab a track point OFF the button. There is NO from-a-fraction drag verb
  (`@dragWidgetTo_InputEvents` grabs at `center()` = the button), so compose the primitive:
  `@syntheticEventsMouseMovePressDragRelease_InputEvents (@pointAtFractionOf slider, [0.5, 0.15]), dropPoint` (one held drag-move
  is enough; the playback skips the grab threshold). Build a standalone vertical `new SliderWdgt 1, 100, 50, 10` + `slider.alpha = 1`
  (ctor defaults `@alpha = 0.1` ≈ invisible, `:38`) + `setExtent 22×130` (height>width ⇒ vertical) + a `PanelWdgt` + an EMPTY
  `ViewportWdgt` (empty ⇒ no bars ⇒ no extent growth). The button stays mid-track across all four shots = the proof. (The
  recorded original's DIGEST mislabels the drag source as the panel; its 4 screenshots show the SLIDER is the moving object —
  trust the screenshots. Don't over-distill to a bare track-CLICK no-op: the recording's real demonstration is this
  drag-across-surfaces, the scroll-panel surface being the crux.) No new verb.

- **A property PROMPT must store the TYPED value — which slot the value arrives in**
  (`macroSliderFloorPromptTakesTypedValue`): drive a "…" property prompt end-to-end and ASSERT what it stored.
  `clickMenuItemOfWidget_InputEvents_Macro` / `@moveToItemOfTopMenuAndClick_InputEvents "Floor…"` opens a
  `NumberPromptWdgt` (`SliderWdgt.floorPopout` → `Widget.prompt msg, target, "setStart", opts`); `Widget.prompt`
  already puts the caret in the entry field with the default contents selected (`PromptWdgt.editMyFieldAsIOpen`), so
  `@syntheticEventsStringKeys_InputEvents "25"` replaces them (a `Meta+a` before it selects the same, changing
  nothing); then `@clickPromptButton_InputEvents prompt, "OK"` and
  `@assertValuesEqual "…", 25, slider.start`. ⚠ CAPTURE the prompt with `@getMostRecentlyOpenedMenu()` the moment it
  opens — every mouseUp clears `world.freshlyCreatedPopUps`, and its "OK" is clicked several steps later.
  ⭐ **THE MECHANIC WORTH KNOWING: the prompt delivers the VALUE.** The prompt's "OK" button targets the PROMPT itself:
  `PromptWdgt.deliverValue` extracts the composed value from the prompt's own editor (`_promptValue` — the entry
  field's string, or `ColorPromptWdgt`'s picker Color) and calls `@target[@callback].call @target, value` — the same
  one-value shape a WIRE delivers by (`consumer[action] value`). So a prompt-reached setter takes ONE argument, the
  value (`SliderWdgt.setStart(num)` — the pin-setter contract, `widget-authoring-guidelines.md` §11), and this test
  asserts the TYPED number is what lands: the failure mode it guards is any delivery that hands the setter a widget
  answering `getValue` (the slider itself does), which a duck-typed probe would silently read instead of the typed
  number. The fixture keeps the slider's value (50) different from the typed 25 so that wrong answer is detectable.
  Also useful as the template for asserting any prompt-driven property. No new verb.
- **Enter in a ONE-LINE prompt presses its OK — and only there** (`macroPromptEnterPressesOK`, assertion-only, both
  pointers): a prompt's field holds one line (a `StringWdgt`, `enterKeyAccepts`), so Enter or Shift+Enter ends its
  edit by escalating "accept" with the key's name up to the prompt (`CaretWdgt.accept`), which presses its OK exactly
  as a click does (`PromptWdgt.accept`: `ButtonWdgt.activated`, then the pop-ups that press marked closed at once —
  a key has no pointer cleanup to close them). Drive each prompt the product's own way (a text's "Edit…" for a text
  prompt, its "Font size…" for a number prompt, a script window's close for the save-as prompt), held by
  `@getMostRecentlyOpenedMenu()` right after it opened, and answer it with `answerPrompt_InputEvents_Macro prompt,
  typed, pressingEnter: true` (or the key itself, `@syntheticEventsShortcutsAndSpecialKeys_InputEvents
  "Shift+Enter"`). Read each by what it delivered and whether a prompt still STANDS — `@popUpIsShown prompt` and the
  desktop's children ending in a row of buttons (`buttonsRow`) — never by a picture: a transient prompt is gone at
  once, a PINNED one (pinned by its title strip, `@clickMenuHeaderToPin_InputEvents`) delivers and stays, the save-as
  prompt runs ITS OK's action (a shortcut named as typed, the window filed away). The two mirror cases are the point:
  a click AWAY from the field (`@clickOnDesktopAt_InputEvents`) ends the edit with no key named and delivers nothing,
  the prompt closed as a click outside closes it; and a field of several lines (a member editor's code, a `TextWdgt`)
  takes Enter as a line break and saves nothing — type a character before the Enter, so a save would change the
  member and "nothing saved" can fail. Destroy what was built, and any prompt a failing step left standing, in the
  `finally`. New verb: `answerPrompt_InputEvents_Macro` (the prompt half `answerListVerbPrompt` and `findByName` share).

- **A menu row that SHOWS somebody's state follows a change it did not make**
  (`macroWallpaperMenuFollowsAChangeByACall`): open a ticked menu, change the underlying value with NO menu
  interaction at all — `world.wallpaper.setPattern world.wallpaper.pattern5` — and the open
  menu's tick MOVES. The rows carry a `MenuRowReflectionSpec` (they declare that their TICK reflects a
  value: ticked exactly while it is the row's choice; the tick is drawn, the label stays plain); the source is a
  dataflow node that `markStale`s itself on change, and each reflecting row subscribes ITSELF to it, or to the
  announcer its reflection names (one edge per row, `MenuItemWdgt`'s constructor), so the drain re-derives every subscribed row's tick wherever it is. Assert with
  `@assertValuesEqual "…", "Dots", (@tickedRowLabelOfMenu menu)` — the plain label of the row whose tick state is set (a
  wallpaper row is its value capitalised at the row, `CommandPanelWdgt.rowLabelOfValue`; the pattern's value stays "dots").
  ⚠ Grab the menu with `@getMostRecentlyOpenedMenu()` right after it opens, and do NOT pin it unless the
  test clicks elsewhere (pinning tightens its shadow, changing the pixels). ⭐ The path by a call is the sharp
  case and the cheap one: it needs no second-menu choreography, and it is what the hand-rolled tick
  fix-ups could not do AT ALL (they ran only from the clicked item's own menu). A reflecting row is also
  BORN correct, so the first screenshot proves the build path with no fix-up pass. No new verb beyond the
  reader.
- **A PINNED menu's ticks follow their state; a toggle row's click reads it** (`macroPinnedMenuTicksFollowTheirState`):
  pin the menu (`@clickMenuHeaderToPin_InputEvents`), set it aside by its title, then move the state and read
  `@tickedRowLabelOfMenu` again. A toolbar overflow: build a window too narrow for its docked strip
  (`world.openFrameWith (new DocumentWdgt), (new Point 300, 330), …` hides the align tools) or a floating
  `PaintToolbarWdgt` shaped into a short column (`@resizeWindowTo_InputEvents paint, new Point 46, 160` puts most of
  its tools, the pencil and the eraser among them, behind its chevron), and pop it from `<strip>.contents.overflowChevron`; its rows reflect their tool cells, so a text tool's
  tick follows the EDITED text (click into a paragraph first — a desktop click leaves no row ticked) and a paint
  tool's the armed tool (one cycle later: every toolbar tells its cells from the dataflow station,
  `ToolbarWdgt.noteToolStatesChanged`). Several rows can be
  ticked at once there (bold and an alignment); `tickedRowLabelOfMenu` answers the first, so read a row's own
  `isTicked()` when that matters. A toggle row: click the PINNED row twice and assert the state both times — a row
  whose action was fixed when it was built does nothing the second time. Prove such a test by planting the stale
  row through a `--prelude=` plant (`MenuItemWdgt::_rereadReflectionNoSettle` made a no-op, polled in once the class
  exists). No new verb.

## Spreadsheets

- **Aim at a cell through its widget, never through the sheet's sizes** (every `macroSpreadsheet*`): a cell's
  place is `(@spreadsheetCellAt sheet, "C3").center()` — the built `CellWdgt` for that address, which the sheet
  placed. The sheet's size fields (`colWidth`, `rowHeight`, `headerColWidth`, `headerRowHeight`) are its sizes at
  100%: its ZOOM multiplies them and its formula bar sits above the column headers, so arithmetic on them aims
  at the wrong pixel. A helper taking viewport slots maps them through the view origin
  (`sheet.model.addressFor (sheet.viewOriginCol + col), (sheet.viewOriginRow + row)`), and is a `=>` so that
  `@spreadsheetCellAt` is the toolkit's. A tilted sheet: `cell.localPointToScreen cell.center()`.
- **Commit-and-move keys** (`macroSpreadsheetEnterTabDeleteMoves`): type with
  `@syntheticEventsStringKeys_InputEvents`, then `@syntheticEventsShortcutsAndSpecialKeys_InputEvents` "Enter" /
  "Shift+Enter" / "Tab" / "Shift+Tab" (commit, move down / up / right / left), "Delete" (clear, format kept); read
  the selection as `sheet.model.addressFor sheet.selectedCol, sheet.selectedRow` and a value as
  `sheet.model.cellAt(address)?.value`. A click elsewhere commits without moving.
- **The toolbar on the selection** (`macroSpreadsheetToolbarActsOnSelection`): a click in a sheet makes the SHEET
  `world.editorFocusWdgt`, so the sheet window's own docked tool (`world.topWdgtSuchThat (w) -> w.commandName is "bold"`
  finds it while that Maker is the only one open) acts on the selected cell however the selection moved; assert the
  cell's `format` (document state) and the tool's `isActiveTool()`. ⚠ A tool acts on the focus only within the
  window its toolbar works for: a tool on a bar DOCKED on window A does nothing while the focus is in window B
  (`WorldWdgt.editableEditorFocus hostWindow`, through `ToolbarWdgt.hostWindowOf`), and a FLOATING bar's tool acts
  on the focus anywhere. With two Makers open, find the tool through the window it should act in (its docked bar),
  or use a floating bar — never the first tool of that class in the world. A tool with nothing to act on in its reach
  is DIMMED and REFUSES its press, wherever it stands, so the font tool opens no menu then: give it its subject first
  (click into a text, as `macroFontMenuOpensAtVisualPositionInScrolledPane` does), and read
  `tool.hasSomethingToActOn()` / its cell's `holdsToolWithNothingToActOn()` to assert either state
  (`macroDimmedToolsWakeWithTheirSubject`). The fill tool opens the colour prompt: `picker = @getMostRecentlyOpenedMenu()`, its
  `ColorPickerWdgt`'s palette at a fraction, then `@clickPromptButton_InputEvents picker, "OK"`.
- **The formula bar** (`macroSpreadsheetFormulaBarEditsAndErrors`, `macroSpreadsheetPageAndZoom`):
  `bar = @findTopWidgetByClassNameOrClass SheetFormulaBarWdgt`; read `bar.addressWdgt.text`, `bar.textWdgt.text`,
  `bar.errorWdgt?.text`; click `bar.textWdgt` to edit in the bar ("End" to reach the text's end); zoom by clicking
  `bar.zoomButton` and then `@moveToItemOfTopMenuAndClick_InputEvents "150%"` (the button is rebuilt with its new
  label, so look the bar's button up again before the next press).

## Paint

What a drawing is and how it is painted: `docs/architecture/paint.md`; whom a tool works for:
`docs/architecture/toolbars.md` §4. The toolkit has no paint verb of its own: a paint test composes the ones below.

- **A tool in hand makes the desktop paper** (`macroToolbarBandIsAsDeepAsAStrip`,
  `macroADrawingLeavingMidStrokeTakesTheStrokeWithIt`, `macroPinnedMenuTicksFollowTheirState`): the desktop, a plain
  panel and a Maker's page being edited take marks (`paint.md` §2, "The surfaces"), so with a tool in the person's
  hand a left press on the bare desktop lays a stroke and a finger's hold there draws. A click AWAY from everything
  is a click with an empty hand: empty it around the click (`world.user.holdDrawingChoice "tool", undefined`, the
  tool given back after where a later step reads it; `clickOnDesktopAt` fails `CLICK LAYS A STROKE` otherwise), and
  hold the tool only where the test reads it. A picture taken with a tool in hand and the pointer parked on the bare
  desktop shows the tool's outline at the parking spot, under a mouse (a finger has no hover between touches; before a
  page's first touch the hand stands at the top left, where the outline then shows under a finger too): say so beside the
  shot. What a hover leaves is named by its surface: the hand's hover mark answers `surfaceBegunOn()`, the declared
  feedback carries `world.toolFeedbackDeclared.surface`.

- **A Draw window as a fixture: find its parts by meaning** (`macroUndoRemovesTheLastStrokeAndRedoBringsItBack`,
  `macroBrushAndEraserPaintAtTheirSizes`, `macroDrawingLargerThanItsWindowScrolls`):
  open it through its one funnel, `win = ImageWdgt.openInWindowAt new Point 40, 40` (680 × 666, its fresh drawing
  542 × 441 shown one to one, the toolbox docked left, the colour band along the bottom). The drawing is
  `canvas = win.contents.drawingCanvas()` (a press on it with a tool in reach is the hand's stroke; its children are only
  what stands on it for a while: an open stroke's mark, a pending text it holds and the tool's feedback), the toolbox `win.edgeDocks().framesAt("left")[0]?.contents`. Read the toolbox's tools as
  `toolbox.contents.childrenNotHandlesNorCarets().map (cell) -> cell.glassBoxItem?()` (the overflow chevron holds
  none); a paint tool is the one whose `drawingPiece is "tool"` and `drawingChoice` its class's name (`"PencilMarkWdgt"`), Undo and Redo by their
  command (`tool.commandName is "undo"`). Give the drawing a size with the
  prompt's own answer, `canvas.setDrawingExtentFromText "1000 x 900"`.
- **Arming a tool, an ink, a size** (`macroInkCellSetsTheInk`, `macroCanvasSizeGrowsAndCropsADrawing`): a tap on a
  tool's cell (`@moveToAndClick_InputEvents tool`) has its HOLDER hold it — the window the toolbox is docked on, the
  person for a floating one — and a second tap on the tool in hand puts it DOWN (an empty hand). A fixture states a
  choice by code through the holder's one write, `win.holdDrawingChoice "ink", Color.BLUE` / `"sizeStep", 3` /
  `"tool", key`, the person's the same way (`world.user.holdDrawingChoice`), and reads it back with
  `heldDrawingChoice piece`. A bare drawing follows the person; a drawing in a window follows it for each piece it
  wears a cell of (the toolbox: the tool; the colour band: the ink and the size) and the person for the rest. A
  program that means "this drawing's tool" says it to the drawing, `canvas.holdTool "PencilMarkWdgt"` /
  `canvas.holdPenSizeStep 3`, which writes to whichever holder that drawing reads. Give back the
  person's ink, step and tool at the end.
- **A stroke on a drawing, on both pointers** (`macroStrokeOnAScrollingDrawingPaintsAndDoesNotScroll`): declare the
  drawing, `@pressMustLandOn canvas`, then `@strokeOnDrawing_InputEvents from, to` — a press-drag-release under a
  mouse, a plain touch drag under a finger (the raw press-drag-release verb HOLDS first under a finger, while the
  hand arms a press that lays a tool's stroke at once, so a plain touch drag paints); in script mode, under a
  mouse, the stroke by script, laid by the general call (`strokeThrough`, asked of the tool class in reach) at the very
  points the gesture's events hand the stroke (a stroke whose points leave the surface its press meets, or a press from which the hand's climb finds
  no surface with a tool in reach, keeps its gesture; so does a finger; a stroke on a slide's page or the desktop is
  laid by script alike, `_surfaceAStrokeLaysOn`). The hand lays the stroke: its press is booked on no widget, so no
  widget's spy on `pressBegan` or `activated` sees it — spy on the tool class's own verbs (`beginOn`, `goTo`,
  `finishAt`; a cancel and a drawing leaving mid-stroke run `_abandonNoSettle`, and `abandon` only a press that
  finds an earlier stroke never released) and read `world.hand._strokeMark` (a test oracle) for the stroke open. A dab, a fill, a pick of ink is `@clickOnDrawing_InputEvents`, a stroke of one point. A stroke whose
  subject is its own moves (their sampling, a press held still, what shows mid-stroke) keeps them in a step whose
  `why:` says so. A scripting test lays a stroke by a call, `canvas.strokeThrough [p, q]` in drawing pixels
  (`SystemTest_scriptStrokeByACall`); on any surface that takes marks, by the general call in the surface's plane,
  `MarkWdgt.strokeThrough surface, planePoints`, which answers the mark it keeps
  (`SystemTest_scriptStrokeOnASurfaceByACall`). Park the pointer off the drawing after each stroke: a mouse resting over the
  drawing shows the tool's outline in front of it (the world's tool feedback, `world.toolFeedbackWdgt`). A press held still paints once, and the spray's dots are set
  by the drawing's stroke count (`canvas.strokesBegun`), so the same strokes on a fresh drawing paint the same
  pixels; off a drawing, by the pressed grid pixel's number (`MarkWdgt.seedOfAStrokeAt`), so the same stroke at the
  same pixel paints the same.
- **A drawing pixel and the screen** (`macroDrawingLargerThanItsWindowScrolls`): a fresh drawing shows one to one,
  so the screen point over drawing pixel p is `(canvas.localPointToScreen canvas.topLeft()).add p`. Map through
  `localPointToScreen` every time, never through `canvas.topLeft()` alone: a drawing in a scrolled pane does not move
  when it scrolls (paint-time scroll). Where the drawing does not show one to one, `canvas.planePointOf at` gives the
  plane point over a drawing pixel and `canvas.drawingPointAt pos` the pixel under a plane point. Scroll the pane
  with `@wheelOn_InputEvents pane, deltaY, deltaX`; with a tool in reach a stroke never scrolls it, and with the tool
  put down a drag pans it.
- **Reading what a drawing holds** (`macroFillStopsAtAOnePixelLine`, `macroSprayPaintsTheSameDotsForTheSameStroke`):
  the painting is `canvas.behindTheScenesBackBuffer`, in DEVICE pixels, so read drawing pixel (x, y) at
  `x * ceilPixelRatio, y * ceilPixelRatio` (`getImageData`), and the same assertion holds at dpr 1 and 2 — or one
  pixel as a `Color` with `canvas.paintingColorAt at` (undefined off the drawing). Derive expected colours from the
  fixture (the ink held, `canvas.paperColor()`), never typed. A stroke still HELD is not in the painting either: its
  ink is on its mark (the hand's `world.hand._strokeMark`, the drawing's front child while the stroke is open), at
  drawing pixels on the mark's own raster, `mark.strokeRaster()` from `mark.strokeRasterOrigin()`, and the box it
  laid is `mark.strokeLaidBox()`; the painting takes it at the release (`macroPencilPaintsStrokeOnLeftDrag`,
  `macroACancelledStrokeLeavesNoPaint`). What a tool shows before it paints is never in the
  painting: a mark DECLARES it (`world.toolFeedbackDeclared`, read inside an event, before the cycle shows it), and
  the world's one feedback widget shows it once a cycle (`world.toolFeedbackWdgt`, its surface's front child over
  the declared box; read its `backBuffer` in device pixels, from where it stands within the drawing).
- **Undo and redo of a drawing** (`macroUndoKeysActOnTheFocusedDrawing`, `macroDockedUndoActsOnItsWindowsDrawing`,
  `macroACancelledStrokeIsNoUndoStep`): a press on a drawing makes its canvas the editor focus, as a whole, and the
  undo keys act on the focus while no caret is live: `@syntheticEventsShortcutsAndSpecialKeys_InputEvents "Meta+z"`,
  `"Shift+Meta+z"` on the Mac keyboard the harness pins. The toolbox's Undo and Redo act on their WINDOW's drawing
  wherever the focus stands; read `canvas.canUndo()` / `canRedo()` for the history, and the cell's
  `holdsToolWithNothingToActOn()` for a dimmed cell. A step is one stroke, one stamp (a drop, a committed pending
  text) or one "Canvas size…"; a cancelled stroke is none; a copied or reloaded drawing has nothing to undo. Expected
  pixels after an undo are the ones READ before the stroke.
- **Undo and redo of the marks off a drawing** (`macroUndoTakesBackTheLastMarkOnASlide`,
  `macroUndoSkipsAMarkThatStandsElsewhere`, `scriptUndoOffADrawingByACall`): every panel answers the undo protocol for the
  steps a person took on it, a mark kept there among them (`paint.md` §3, "The undo of what is made, moved and
  deleted on a surface"), and a stroke's release makes its surface the focus, so the undo keys and a toolbox floating on the
  desktop act on a slide's page or the desktop after a stroke there. Read `surface.canUndo()` / `canRedo()`; by call,
  `surface.undo()` / `redo()`. An undo sends the newest mark still standing on the surface to the bin
  (`world.binContents()`), a redo puts the newest one still resting there back at its offset from the surface's top
  left, in front; a mark a program put elsewhere is passed over until it is back (`world.embed mark, at:`, then
  `page.embed`: a PERSON's carry of it is a step of its own, below). Each is refused in words ("Nothing to
  undo", "Nothing to redo", and "A stroke is under way" while a stroke is open on the surface): a value step catches
  the `Refusal`. What a surface answers follows where its widgets stand, and the world reads it once a cycle, so read a
  cell's look after a settle, never in the step that changed it. A copied or loaded surface has nothing to undo.
- **Undo and redo of a widget made on a surface** (`macroUndoTakesBackAWidgetMadeOnASurface`,
  `macroAMadeWidgetIsAStepOnlyWhereItIsKept`, `macroACreatorsClickIsAStepOfItsSurface`,
  `macroATextToolsNoteIsAStepOfItsSurface`, `macroUndoKeysReachTheSurfaceUnderASelectedWidget`): a drag out of a tool
  cell, a creator's click and the text tool's note are each a step of the slide's page, plain panel or desktop the
  widget comes to stand on, in one order with its marks; one a program added and one in a document's flow are none. The
  widget made is the focus, and the undo keys reach the page under it. A note the text tool made goes with its
  letters: its first typing is no step of the text, so one undo after the edit takes the note away. In a turned window the focus after a drop is
  the island the plane wrapped the widget in, not the widget: ask whether the focus is an ancestor of it. A test that
  empties a surface by hand reads `surface.canUndo()` first, since a widget its fixture dropped there new is a step
  too.
- **Undo and redo of a widget moved, resized or turned on a surface** (`macroUndoPutsBackAWidgetMovedOnASlide`,
  `macroAMoveIsAStepOnlyWhereStepsAreKept`, `macroUndoPutsBackAWidgetAHandleChanged`): every drag of a widget that
  stays on its surface is a step, so count it wherever a test counts undos (one that ends on another surface is a
  step too, of both: the next entry); a window moved on the desktop, a drag that
  changes nothing and a program's `moveTo` are none. A page's drop brings the widget to the front and the undo puts it
  back behind what it stood behind; on the desktop the PRESS raised it, so there the undo leaves it in front. Say
  "back in its box" by the box read before the drag, and on a page resized since by its record
  (`page.placeOf(widget).edges`). Drag a corner inside a window by `resizeWidgetBy_InputEvents`, which names the
  widget: `dragResizeMoveHandleTo_InputEvents "resizeBothDimensionsHandle"` takes the topmost such handle, the
  window's own grip. Keep a second widget on a page whose record is asserted: lifting its only one empties the page,
  which then gives up its proportions. To prove a gesture was NO step, have a step undone first and assert `canRedo()`
  still true: a step recorded drops it.
- **A widget carried from one surface to another** (`macroACarriedWidgetIsOneStepOfBothItsSurfaces`): a person's
  drag from a slide's page to the desktop, or from a panel to the page under it, is ONE step kept by both, so an
  undo on either takes the widget back and a redo on either brings it over again: count it on both, and to take a
  widget off a surface with NO step use a program's `world.embed w, at:` and `page.embed w, at:`. A drop on the bin
  is the step a Delete makes (the surface left is the focus then); a drag out of the bin's window is a making where
  it lands. The step waits while its other surface shows on no screen (a collapsed window). Tell the kinds of the
  steps a surface keeps of a widget by an oracle of its history's list (`surface._history.undoSteps`, each `kind`),
  under a `macro-private-call-sanctioned` line. Off a turned page the widget rides an island on the desktop, and
  the focus is that island: assert a put-back by the widget's corners on the screen (`localPointToScreen`).
- **One order of undo on a page** (`macroUndoTakesTheNewestStepOnThePage`,
  `macroUndoKeysReachTheSurfaceUnderASelectedWidget`, `macroACopiedOrLoadedTextHasNothingToUndo`): with no caret
  live, Cmd+Z takes the NEWEST step on the page the focus stands on, whoever keeps it: the page, a panel standing on
  it, or a text box on it, whatever is selected there. Read whose it is by `world.undoSubject()` and
  `world.redoSubject()`, which can be two keepers. From outside a text one undo takes back a whole EDIT (click in
  to click out), inside it a letter or so: count undos of typing by edits once the caret is gone. A step recorded
  anywhere on the page ends every redo there, a text's too. A window's edge ends the reach from both sides: the
  desktop's steps and a slide's are two orders. A copied or a loaded text has nothing to undo.
- **Undo of a widget a person deleted** (`macroUndoPutsBackAWidgetAPersonDeleted`): the widget menu's Delete (Close, on
  a window), an inspector's Remove and a nested window's bar's close button are a person's close,
  `Widget.closeAsAStep`: a step of the surface the widget stood on, which becomes the focus, so the undo keys act
  there next whatever the focus was (press the bar's button after a click on the bare desktop to prove it). What left
  is what the close closes: a window's content's Delete takes its window. Read `world.binContents()` for "it rests",
  `surface.canUndo()` for the step, and after the undo the box read before the delete, or on a page resized since its
  record (`page.placeOf(widget).edges`), and the sibling it stands behind. No step, proven by a `canRedo()` left
  standing: a program's `close()`, a window closed on the desktop, a menu or prompt closed mid-gesture (destroyed, so
  nothing rests either), a widget deleted in a document's flow.
- **Delete and the arrow keys on the selected item** (`macroDeleteAndArrowKeysActOnTheSelectedItem`): with no caret
  live the keys act on the widget in the selection RING, where the surface it stands on keeps steps: an arrow nudges
  it 1 px, 10 with Shift (`"Shift+ArrowRight"`), and `"Delete"` or `"Backspace"` close it as its menu's Delete does.
  Select by a click on the widget (a drop leaves it selected) and assert `world.isEditorSelected widget` first: on
  the desktop a shape is the focus yet wears no ring, and takes no key. Expect a nudge by the box read before the
  key plus the arrow's reach; a turned widget by its corners on the screen (`localPointToScreen`). The nudges of one
  widget are ONE undo step until another step of the surface or an undo comes between, so count undos by RUNS. To
  say a key was left alone, ask `world.keyIsACommand key, code, shift, ctrl, alt, meta` (false: the browser keeps
  its default) and assert nothing moved or left. A text takes the keys itself while its caret is live: press
  `"Escape"` first to nudge the text box.
- **Shift and a movement key on a selection with no caret** (`macroShiftAndAMovementKeyExtendAStandingSelection`):
  a drag on a text that takes no typing (a paragraph of a document in view mode) leaves a selection STANDING with no
  caret, and Shift with an arrow, Home, End or the family's word, line and document chords
  (`"Shift+ArrowRight"`, `"Shift+Alt+ArrowLeft"`, `"Shift+Meta+ArrowDown"`; a PC's `"Shift+Ctrl+End"` after
  `world.user.keyboardFamily = "pc"`) moves its far end. Make the selection by a kept-gesture step (only a stroke
  that travels leaves one: `@syntheticEventsMouseMovePressDragRelease_InputEvents` between two
  `@textSlotScreenPoint`s, the press declared with `@pressMustLandOn`), park the pointer, then assert the two marks
  and the text between them (`text.startMark`, `text.endMark`, `text.selection()`): the end the drag began at stays
  and the other may cross it, so `startMark` can be the larger. Derive line ends from where the text wraps
  (`text.wrappedLineSlots`), stated first as a premise. Assert `world.caret?` false after the keys, what a copy
  takes through the copy funnel, and `world.keyIsACommand` for the keys left alone (no Shift, typing, the other
  family's chord). A click on the text ends the selection and the keys then select nothing, though the hand names
  the text until a press elsewhere.
- **The pending text** (`macroTextToolTypesOnADrawingAndAPressCommitsIt`, `macroEscCancelsAPendingText`,
  `macroColdPendingTextStampsItsLetters`): the text tool opens it at a tap's RELEASE, where the tap began: read
  `canvas.pendingStamp` (the drawing holds it, its child in front of its painting; none while the press is held),
  type with `@syntheticEventsStringKeys_InputEvents`, cancel with `"Escape"`. A press on the drawing off it with a
  tool in reach COMMITS it, a step of its own before the stroke's (one Undo takes the stroke back, a second the letters); a
  press on it, past a short line's end too, puts the caret back and opens no stroke.
  While its letters are not in, a press that would commit it WAITS in the input queue (`@noInputsOngoing()` false,
  nothing stamped): assert the wait, never sleep past it.
- **A drawing's menu under a finger: put the tool down first** (`macroCanvasSizeGrowsAndCropsADrawing`): a finger's
  hold on a drawing with a tool in reach is the tool's stroke and opens no menu (`macroEveryPressIsToldItsEnding`),
  so a test that opens the drawing's menu (`@openMenuOf_InputEvents canvas`) taps the tool in hand again first and
  asserts the window holds none.
- **A kept mark: its stroke, its raster, its ring** (`macroMarksFollowASlideWindowsResize`,
  `macroAMarkSurvivesASaveAndACopy`, `macroASelectedMarkIsRingedByWhatHoldsIt`): a stroke laid on a slide's page, a
  plain panel or the desktop is KEPT (`paint.md` §3), a widget of the tool's class standing on its surface, cut to
  its ink. Its stroke is its kept fields (`points`, `seed`, `inkColor`, `penSizeAsMade`, `madeBox`,
  `madeGridExtent`, `paperAsMade`): read those, never a transient (an underscore field). A copy, a loaded mark and a
  resized one lay their stroke again when they next build what they show, so ask for it before reading the raster:
  `BackBuffer.isPaintedAt mark, mark.topLeft()`, then `mark.strokeRaster()`. Write the expected box and ink from the
  test's own numbers (the points it laid, the page's extents), never from the mark's own carrier or cut. A selected
  kept mark's ring is painted OUTSIDE its box by what holds it: `world.editorSelectionRingHost()` names it,
  `host.hostedSelectionRingBox mark` gives the ring's box. What a ring's change repaints is read from paint stamps
  in the cycle it lands in (`@captureAtEndOfCycle`; a widget painted that cycle has `childrenBoundsUpdatedAt` equal
  to the frame count), against a far witness only a whole-host repaint would touch: the world's damage rects are
  emptied before any end-of-cycle reader.
- **A person's own tool by code**: "Drag/drop, attach/detach, duplicate", "A person's own tools, stated and given
  back".

## Rendering & hit-testing

- **Order-dependent transparency compositing** (`macroBoxTransparencyAndColorChanging`): two TRANSLUCENT, differently-coloured
  boxes overlapping a text backdrop blend differently depending on STACKING ORDER (which is in front). Set each box's colour +
  transparency via its "Color…"/"Transparency…" popups (see Menus), then a left-click on a box raises it
  (`Widget.pressBegan → bringToForeground`), swapping the blend (image_1 green-over-magenta, image_2 magenta-over-green) with
  the text reading through both. Only TWO shots — the one variable that matters is the stacking order; a third would just repeat.
  (Transparency + colour set via a test-local helper in `extraSubroutineSources`.)
- **Panel + transparency + CROP + shadow; alpha does NOT cascade to children** (`macroPanelInPanelTransparencyAndStroke`): a
  `PanelWdgt` ships a cream fill + a dark 1px stroke (the `defaultPanels*` colours) and, as a
  `ClippingWdgt`, CROPS its children to its bounds and re-paints the stroke AFTER the children (border on
  top of nested content). Nest a child inner panel AND a child box, each MOVED so part of it crosses the outer's RIGHT edge → both
  are CROPPED there (the crop), right where the outer (a world child) casts its desktop drop-shadow. Each widget multiplies only its
  OWN `@alpha` when painting (`RectangularAppearance`; stroke and fill share that one alpha — there is NO opaque-stroke-over-
  transparent-fill, the original test name notwithstanding), and a parent's alpha is NOT propagated to children — so
  `outer.setAlphaScaled 10` (the method the "Transparency…" prompt's OK calls) fades the outer (fill + border, desktop showing
  through) while the CROPPED inner panel + box stay FULLY opaque (alpha-non-cascade). First PanelWdgt-rendering test (stroke + crop +
  shadow + alpha-non-cascade; unlocks the panel-rendering family). GOTCHA: the children must STRADDLE the panel's edge (be moved so
  part crosses it) for the crop to be visible — fully-inside children show no clipping.
- **Composite drop-shadow** (`macroCompositeWidgetsHaveCorrectShadow`): a shadow comes from `Widget.add`, NOT `attach` — `world.add
  widget` gives the desktop shadow (`Widget.addShadow`, the theme's `desktopShadowOffset`/`desktopShadowAlpha`), re-parenting to a non-world parent calls
  `removeShadow` (`Widget._addNoSettle`). The shadow is the whole subtree RE-PAINTED faintly at the offset (every descendant's actual pixels —
  fill and content — not just an edge/silhouette), so `world.add parent` then `parent.add child` makes the parent's shadow show
  the WHOLE composite faintly. A widget never bakes its own shadow into its back-buffer — this unified recursive re-paint is the
  only shadow. To force a shadow on a morph that never routed through `world.add`, call `widget.addShadow()` explicitly.
- **A widget is painted correctly the INSTANT it is picked up** (`macroPanelPaintedOkAsSoonAsPickedUp`): the grab path produces a complete,
  correct first frame WHILE the morph is held — synchronously, no settle. `ActivePointerWdgt.grab` does `@add aWdgt` (which FORCES the
  morph's first paint — its comment: "the shadow needs the image of the widget"), then `addShadow new Point(6,6),0.1` (the floaty drag
  shadow — larger+fainter than the at-rest desktop shadow), then `_fullChanged()`. A `PanelWdgt` (cream fill + dark 1px stroke via
  `RectangularAppearance`, painted synchronously; the `panelFill` / `panelStroke` roles of `Theme.coffee`) overrides nothing in the grab
  path, so its held frame is deterministic — no timer/animation/frame-race, and axis-aligned chrome (no trig → immune to the cross-engine
  `Math.sin/cos` issue). Build `new PanelWdgt` + `setExtent` + `world.add` + `moveTo` (equivalent to the demo "Panel" item, since
  `WorldWdgt.create` IS `pickUp()` and PanelWdgt overrides nothing in the grab path), then the held mid-drag idiom:
  `@moveToAndMouseDown_InputEvents panel.center()` → `@syntheticEventsMouseMove_InputEvents pt, "left button"` (lifts onto the hand) →
  `takeScreenshot…` (the held panel, fully painted with its drag shadow) → `@syntheticEventsMouseUp_InputEvents()`. The paint-on-pickup
  sibling of `macroDuplicateSimpleWidgetPaintsCleanly` (a DUPLICATE painted-OK the instant it appears) and the held-shadow companion of
  `macroCompositeWidgetsHaveCorrectShadow`. No new verb.
- **Bare text widget casts the unified drop-shadow, lifted while dragged** (`macroBareTextWidgetDropShadowRestAndDrag`): a
  `StringWdgt` + a `TextWdgt` added straight to the world (transparent, so the shadow is the GLYPHS, not a box) each get the
  at-rest desktop shadow via `Widget.add` -> `addShadow` (the theme's `desktopShadowOffset`/`desktopShadowAlpha`); float-dragging the TextWdgt
  by its body swaps in the lifted shadow (`ActivePointerWdgt.grab` -> (6,6) α0.1), and dropping restores the at-rest one. Proves
  a text widget's shadow IS the ONE unified widget drop-shadow — there is NO per-glyph shadow baked into its back-buffer
  (roadmap #3 closed-SUBSUMED; the deleted `StringMorph`/`TextMorph` `shadowOffset`/`shadowColor` is not reintroduced). The
  bare-world-child float-drag + held-button mid-drag idiom follow `macroBareButtonFloatDragsWithoutTriggering`; the
  rest -> lifted -> rest three-shot follows `macroMenuShadowCorrectWhileAndAfterDrag`. Three distinct dataHashes (the shadow
  genuinely changes); no `@assertScreenshotsIdentical` (the states must DIFFER). No new verb.
- **Shape hit-test / click-through** (`macroRoundedBoxCornerClickThrough`): the pointer resolves to a widget by SHAPE, not bounding
  box — `ActivePointerWdgt.topWdgtUnderPointer` keeps only widgets that answer `isPointerTargetAt` the pointer, whose surface half
  is `catchesPointerAt`, and lets a widget whose claim there is loose (`yieldsPointerAt`: a text off its lines, an icon off its
  picture) lose to a widget behind it that is not its ancestor. A `BoxWdgt` with a large `cornerRadius` catches nothing at its corners
  (`BoxyAppearance.shapeContainsPoint` is false outside the rounded arc). Put a
  RectangleWdgt backdrop behind a `new BoxWdgt 55`, then `@moveToAndClickAtFractionOf_InputEvents box, [0.96,0.96]` (a corner —
  click passes THROUGH, backdrop comes forward) vs `[0.1,0.4]` (the body — box comes forward). The z-order flip on left-click
  (`bringToForeground`) is the observable.
- **Rectangular clipping** (`macroClippingBoxClipsChildAtBounds`): a `ClippingBoxWdgt` is a `ClippingWdgt` with a
  box's look (its whole class body is BoxWdgt's constructor) — `ClippingWdgt` clips children to its bounds. `new
  ClippingBoxWdgt` (setColor/setExtent/moveTo/world.add), `clipBox.add child`, then move the child
  (`child.moveTo …`) to STRADDLE each edge in turn — it's cut off at that edge, proving the clip is the box's fixed
  rectangle on every side.
- **Hide / show + subtree** (`macroHideUnhideWidgetChain`): `widget.hide()` / `widget.show()` flip `@isVisible`; the paint
  recursion short-circuits at an invisible morph BEFORE its children (`Widget.preliminaryCheckNothingToDraw`), so hiding a
  mid-chain morph hides its WHOLE subtree, and `show()` restores it. Drive them DIRECTLY — `hide()` is the "Hide" item's method,
  and `show()` MUST be programmatic (a hidden morph can't be right-clicked; recordings un-hide via an inspector `show()` eval).
  `show()` no-ops if the morph is already effectively visible (ancestor-chain AND), so a hide→show round-trip is image-identical.
- **Canvas / pen turtle drawing** (`macroSierpinskiInCanvas`): `canvas = new CanvasWdgt; canvas.setExtent (new Point W, H)`
  (REQUIRED — CanvasWdgt ships no default extent), `canvas.moveTo …; world.add canvas`; `pen = new PenWdgt; canvas.add
  pen` — a PenWdgt draws on its PARENT when that parent is a CanvasWdgt (`PenWdgt.forward → @parent.drawLine`), so attaching it
  to the canvas wires the turtle to the surface. Place with `pen.moveTo …` and call a drawing method DIRECTLY, e.g.
  `pen.sierpinski 400, 40` (synchronous).

- **How a text WRAPS, read without a screenshot** (`macroTextOwnCodeKeysTheCachesItRunsIn`): ask the text's own
  `breakTextIntoLines text` (its first element is the lines) — the query the render wrap asks and the world's shared text
  caches serve, deterministic at any moment. `wrappedLines` is the wrap a default `FIT_TEXT_TO_BOX` text fills at PAINT,
  so it reads only what the last paint left: two texts of one font, extent and text share ONE immutable back buffer, and
  the second, meeting its twin's, reflows before it shows it (`StringWdgt._createRefreshOrGetBackBuffer`;
  `macroTwinTextWrapsOnItsOwn` holds a twin's wrap, and a twin StringWdgt's crop).
  Ask the twin first when the claim is that a second text must NOT meet the entries the first filled. A text's OWN
  code (a member editor's Save of an inherited member on an inspector of the text — click its member list's
  `showInheritedToggle` first, `measureText` is StringWdgt's) is keyed apart in every cache whose work runs its code (`Widget._ownCodeKeySuffix`); `world.noteCodeChanged()`
  is the flush a class edit makes.

- **An inspector on a CLASS, and a long text compared as a fact** (`macroInspectorOnAClassShowsItsStaticsSource`):
  `browser = new InspectorBrowserWdgt Color`, framed at `browser.extent()` (the class FUNCTION, not `Color.prototype`, whose members
  an inspector edits as the class's) — its member list (`browser.inspectors()[0].view`) lists the class's statics as they
  are — they are the function's own properties, so "Inherited" need not
  be clicked (clicking it adds the enumerable members a function inherits — today none: neither `Function.prototype`
  nor `Object.prototype` carries one); a static function's row, chosen, opens its member editor in the browser's body below the list, whose
  text (`(@memberEditorFedBy memberList).textWidget.text`, asked after the choice) reads the CoffeeScript kept with
  that very function (`Class.memberRecordOf`) — its class's, the declaring
  ancestor's for one `extend` copied down (the copy IS that function), a harness class's for one the harness
  installs — else its compiled text. ⚠ Assert a multi-line text as a FACT —
  `@assertValuesEqual "…", true, (text is expected)` — not by passing the text: the runner relays only the console's
  TAIL, so assertion lines printing whole sources push the earlier assertions out of the log you read.

## Assertions & eval

- **Verified aims — a press must meet what it means** (every test; rule 4 of `CLAUDE.md`): the verbs that know their
  widget check it when the press drains (`AimCheckInputEvent` → `verifyPressLanding`) and fail with "AIM MISSED" otherwise.
  A `wheelOn` named for a scroller is checked against the scroll's TAKER too (rule 4): aim it on the pane's own
  surface, clear of nested scrollers (`macroMenuInWindowInScrollStackStaysLive`'s `besideTheCell`).
  For a press aimed at a raw Point, declare its receiver on the line before: `@pressMustLandOn rect` (a spreadsheet cell:
  `@pressMustLandOn sheet.topWdgtSuchThat (w) -> (w instanceof CellWdgt) and (w.address is "B2")`). A deliberate
  click-THROUGH declares what lies behind (`macroRoundedBoxCornerClickThrough`: aimed at the box's transparent corner,
  `@pressMustLandOn backdrop`). Bare desktop is `@clickOnDesktopAt_InputEvents point, "right button"`; the drop of a carried
  widget is `@dropCarriedWidgetAt_InputEvents point` — unchecked, so a drop INTO a container is followed by
  `@assertValuesEqual "…landed inside…", true, container.isAncestorOf payload`. Why it exists: before it, a click aimed at a
  stale label centre or at a "desktop" spot a grown menu had swallowed landed elsewhere, the test still passed, and a
  recapture baked the misdelivery into the references (`macroMenuPinnedInScrollPanel`'s "dismiss" click opened the
  Wallpapers submenu; `macroDragEmbedRepositionNestedWindowStaysWithoutDwell` dragged the PANEL, never the window).
  ⚠ The check proves the press met the widget, not WHICH part of it: a click into text still needs its slot named and
  asserted (`clickOnTextSlot_InputEvents`).
- **Non-screenshot assertions** (`macroCheckNumberOfItemsInWorldMenu`, `macroLonelySliderTargetsWorldOnly`): with a menu open,
  `@assertTopMenuItemCount n` and `@assertTopMenuItemStrings ["label", …]` (reads each item's `labelString` via the menu's
  `testItems()`, compares the ordered array) → `world.automator.player.recordMacroAssertion(passed, desc, expected, found)` (the
  generic sink: flips `allTestsPassedSoFar`, records the failing test, logs expected-vs-found, but does NOT stop the macro). These
  MUST be `@assert…` toolkit methods — `recordMacroAssertion` has "Macro" mid-token, which the invocation rewriter would mangle in
  macro SOURCE. `macroLonelySliderTargetsWorldOnly`: a lone controller can only target the WORLD — `openTargetSelector` lists
  bounds-intersecting widgets + always the world (`Widget.plausibleTargetAndDestinationWidgets`, `Widget.coffee:1092`); with nothing overlapping, the world's row, "Desktop", is the only item (assert its label AND that it leads on: `(@rowOfMenuStandingFor menu, world).opensSubmenu`).
- **A gesture over typed code answered, not crashed — and nothing changed** (`macroScriptSaveRefusesCodeThatDoesNotCompile`,
  `macroInspectorSaveRefusesCodeThatDoesNotCompile`, `macroInspectorSaveOfAClassMemberRefusesCodeThatDoesNotCompile`,
  `macroToolCodeSaveRefusesCodeThatDoesNotCompile`): set the editor's text (`script.textWidget.setText …`, a member
  editor's `textWidget` — `@memberEditorFedBy memberList`, asked once the member is chosen, since the choice builds it,
  a paint tool's member editor as any other's, opened by the tool's "Edit code" row), press the gesture's real button
  (`saveButton`), then
  assert four things. (1) The message is SHOWN and says what the person reads: `message = @getMostRecentlyOpenedMenu()`,
  `@popUpIsShown(message)`, and `message.title` equal to the full "Cannot save this as code (line L, column C): …" (a line and
  no column for a statement after a member's function; no place at all for a member a paint tool cannot keep as text, which
  compiles). Read the
  expected position off the CoffeeScript compiler run on the TYPED text alone, never off the build under test. (2) The crash
  path never ran: `world.errorConsole is undefined` (each test starts on a freshly constructed world, so the Error log exists
  only if something threw into it). (3) Nothing changed: the route's own state by IDENTITY (`script.savedScript
  is savedBefore`, the class member the Save was refused for unchanged). (4) The edit
  survived: the editor still holds the text, Save is still enabled (`saveButton.isEnabled`), and a "… + close" gesture
  left its window up (`win.parent is world`); a member list asked again still feeds the SAME
  editor (`(@memberEditorFedBy memberList) is editor`: a refused Save chooses nothing). Dismiss with `@moveToItemOfMenuAndClick_InputEvents
  message, "OK"` before the next gesture. A behaviour no gesture can reach any more (a gesture now refuses before the edit
  would happen) is checked by a direct call inside a `try` in the macro body, saying so in `provenance`.
- **Count a framework call — a spy on the method, restored before the macro ends** (`macroInstancesRegistry`,
  `macroInspectorEditTellsOnce`): when the claim is HOW OFTEN something runs ("a construction registers a widget once",
  "a class edit tells every live widget once"),
  replace the method with a wrapper that records each call's receiver and calls through, `register =
  Widget::registerThisInstance` then `Widget::registerThisInstance = -> registered.push @; register.apply @, arguments`,
  act inside a `try` whose `finally` restores it, and count per object (`(r for r in registered when r is clock).length`),
  so a widget built on the way is no miscount. Restore it the way it was held: ASSIGN it back when the method is the
  object's own (Widget.prototype's own `registerThisInstance`, `_codeChangedNoSettle`), `delete` the spy when it shadows an
  INHERITED one (so no same-valued own property is left behind) — always before the end, since the next test runs on the
  same page. Assertion-only; each assertion is proven by a plant on `--prelude=` that breaks it — a no-op
  `registerThisInstance`, a second registration from `assignUniqueID`, a class's set deleted, the old per-level
  recursion re-planted — and seen failing by its own line.
- **Button-trigger discipline** (`macroButtonTriggersOnlyOnSameWidgetMouseUp`): a button fires only when mouse-down AND mouse-up
  land on the SAME morph (`ActivePointerWdgt.processPointerUp` fires only `when w == @mouseDownWdgt`). To show "press then release
  elsewhere does NOT trigger", press on the button and release off it: `@syntheticEventsMouseMovePressDragRelease_InputEvents
  (@pointAtFractionOf button, [0.5,0.5]), (new Point X, Y)`. Parent the button INSIDE a container (window/panel), NOT bare on the
  world (`ButtonWdgt.rejectDrags` is false when the parent is the world — or when the parent declares the button a detachable payload
  via `wantsDetachOfChild` — so a loose button float-drags on the press instead).
- **Drag a COMMAND out of a pinned menu and keep it** (`macroExtractMenuRowFromPinnedMenu`): a menu row IS a button already pointed at
  something (`MenuItemWdgt extends LabelButtonWdgt extends ButtonWdgt`, four dispatch slots resolved at construction against the TARGET,
  not the menu), so extracting one needs no new machinery — only permission. `CommandPanelWdgt.wantsDetachOfChild` grants it for a row
  carrying an `action` when the enclosing pop-up `isPersistent()`, and both halves of a grab read that one declaration
  (`ButtonWdgt.rejectDrags` for "is this drag cancelled", `Widget.grabsToParentWhenDragged` for "does it lift my parent instead"). The
  gesture is therefore: `@openMenuOf_InputEvents widget` → capture `menu = @getMostRecentlyOpenedMenu()` → `@clickMenuHeaderToPin_InputEvents
  menu` → `@syntheticEventsMouseMovePressDragRelease_InputEvents (@pointAtFractionOf (@getTextMenuItemFromMenu menu, "Hide"), [0.5,0.5]),
  dropSpot`. The dropped row is an ordinary world child: click it with `@moveToAndClick_InputEvents row` and it fires at its original
  target. No new verb — every step is an existing one.
  ⚠⚠ **The unpinned CONTRAST costs you the menu**: a press-drag-release whose RELEASE lands off an unpinned menu dismisses it (that release
  IS a click outside), so the two halves cannot share one menu and the shots are NOT a byte-identical no-op pair — open the menu, attempt
  the drag (menu vanishes, desktop stays bare), then RE-OPEN and pin. Assert the real question at meaning level instead, with
  `@assertValuesEqual`, over `(child for child in world.children when child instanceof MenuItemWdgt).length` — 0 unpinned, 1 pinned.
  ⚠ Park the pointer at a fixed empty-desktop spot before EVERY shot: a row under the pointer draws highlighted, so otherwise a shot
  differs merely by where the mouse stopped.
- **In-system eval** (`macroEvaluateString`): `world.evaluateString "code"` runs arbitrary CoffeeScript against the live world
  INLINE (compile, run with `@`=world; the evaluation alone, telling no one — the snippet's own setters repaint what they
  change) — this is what the old recorded `AutomatorEventCommandEvaluateString` command did (that command no longer exists).
  Do NOT write `@evaluateString` (MacroToolkit's own binds `@` to the toolkit). No new verb; no input events, so just `yield
  "waitNoInputsOngoing"` before a screenshot. ⭐ **A test may call `world.evaluateString` only where the eval IS the
  subject, as here** — this one and `macroEvaluateStringReturnsItsValue` are the tests that qualify, and each says so
  with the `evaluateString` tag the build gate reads. Everywhere else the string is just code that lost its bindings —
  see the ⛔ rule in the preamble.
- **Staleness diff-oracles: incremental-vs-full and incremental-vs-REBUILD** (`macroClosingRotatedIslandChildClearsFootprint`,
  `macroOversizedShadowRemovalLeavesNoGhost`, `macroOversizedShadowChildIn{,Scaled}IslandRepaintsBuffer`,
  `macroShadowAnyDirectionRendersAndErases`, `macroShadowAsymmetricInIslandRepaintsBuffer`): pin a damage-rect
  invariant DIRECTLY, reference-independent — gesture/mutation, `yield "waitNoInputsOngoing"` + `yield "waitForScreenshotReady"`,
  `getImageData` read A off `world.worldCanvasContext` (NO takeScreenshot — a capture-side repaint would hide the bug), then the
  oracle, yield(s), read B, `@assertValuesEqual` an exact-0 RGB-differing-pixel count. TWO oracles, pick by WHERE the staleness
  can live: `world._fullChanged()` (macro-private-call-sanctioned; ground-truth full REPAINT) catches screen-plane staleness but
  NOT island-buffer-internal staleness — the composite re-reads the SAME kept buffer, so incremental and plain-full AGREE on
  stale buffer px; for anything inside a kept island buffer the oracle must be `world.resetImmutableBackBuffersCache()` (public;
  epoch-bump REBUILD of every buffer), followed by `yield "waitNoInputsOngoing"` + `yield "waitForScreenshotReady"` (the pump
  advances a macro at most one step per cycle, so the read's segment runs a full painted cycle after the reset flushed). The
  REBUILD verb's full repaint is intrinsic self-invalidation (it `_fullChanged`s ITSELF), so it is also the PREFERRED oracle for a
  plain scene when the screen-lane-vs-buffer diagnostic distinction isn't needed — no sanctioned private call
  (`macroShadowAnyDirectionRendersAndErases` and `macroHiddenShadowChildLeavesNoBand` use it island-free;
  `macroOversizedShadowRemovalLeavesNoGhost` and the two shadow-contract isolation tests adopted it too); reach for the
  sanctioned `world._fullChanged()` only when the PLAIN-full oracle is itself load-bearing — a failure must distinguish A≠B
  (screen lane) from A==B≠C (buffer interior), the kept buffer IS the subject (`macroIslandBufferCacheByteIdentity` — a
  rebuild would destroy the state under test), or a diagnostic depends on the buffer generation staying put
  (`macroClosingRotatedIslandChildClearsFootprint`'s gen= atlas-warm forensics — the public verb bumps gen by construction). Two fixture rules
  learned by falsified non-vacuity plants: (1) a move-transition fixture must move AWAY from the shadow/overhang trail
  (up-left for a down-right shadow) or the NEW position's damage covers the vacated band and the test can't see a source-side
  regression; (2) prove non-vacuity with a SURGICAL revert — a whole-mechanism kill can cancel (with the destination reach also
  dead, an oversized shadow is never fully PAINTED in a quiescent world, so under-paint and under-erase cancel exactly at the
  remove step and the test passes vacuously); (3) an ASYMMETRIC-shadow staleness fixture must pick an offset whose shadow-pass
  mis-cull error (|offset.x − offset.y|, shifting the effective paint window by (0, y−x)) EXCEEDS the flesh-out lanes'
  `.expandBy(1).growBy WorldWdgt.damageRectMargin` slack in the direction it shifts — that slack is corner-ward (≈+7px
  bottom-right, +1 top-left), so (12,4) (window shifts UP 8) is fully absorbed and passes vacuously under a scalar-cull plant,
  while (−12,4) (window shifts DOWN 16 into 1px of top slack) fails it with a ~120-px stale band (measured, arbitrary-direction-shadows
  arc Phase 0). Inside `fullImage` there is no such margin, so probe-level checks there catch even the absorbed offsets.
- **A live code edit shows on the next frame: a class of the test's OWN, and a shot against a REBUILD**
  (`macroClassEditShowsOnTheNextFrame`): (1) never edit a shipped class — every later test in the page would meet it.
  Make the class in the test with the meta-system, as a lazy part's classes are made: `[K] = (classNamed (new Class
  source, false, true).name for source in [...])`, the source a CoffeeScript string (`\\n`-escaped inside the JS
  template, or CoffeeScript joins the lines with spaces), its members the ones the test edits, so the member list of an
  inspector on its prototype lists them as its own (a short list — `bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro`
  presses no bar on a list that fits). (2) `delete window[K.name]` in the `finally`: a class kept for the page reads, at the next reset,
  as page state that drifted (`WorldInventory` gates `classes.count`). (3) Make the edit with real presses — the row,
  `@clickOnCodeBoxFromTopInspectorAtCodeString_InputEvents` before or after a code string, Backspaces, typed text,
  `@clickOnSaveButtonFromTopInspector_InputEvents` (the member's editor, opened below the list, in the browser's body, by the
  browser's choice) — in an inspector framed AWAY from the fixture (`browser = new InspectorBrowserWdgt K.prototype`, or the widget for
  its own code; `world.openFrameWith browser, (new Point 760, browser.extent().y), at`, a width the test states, since the default
  1000 would stand over more of the fixture), and close it
  before the shot, so no member list (which churns whenever a class gains a member) is in any reference; read the code
  a Save wrote off `(@memberEditorFedBy memberList).textWidget.text`, after the choice; keep the edited code lines short, or the press at the code string lands past the pane. (4) The
  claim is a shot after the edit `@assertScreenshotsIdentical` to a shot of the same fixture REBUILT from scratch,
  with the oracle's OWN flush first — the six `world.cacheForText*`/`cacheForParagraphs*` caches `.reset()` and
  `world.resetImmutableBackBuffersCache()`, never the notification under test (`world.noteCodeChanged`), so a refresh
  that misses a cache cannot also blind its oracle.
- **Eval a snippet against the inspected object via the CONSOLE** (`macroInspectorWorkAreaEvaluatesCoffeeScript`): the new `InspectorWdgt`
  has no work/execution pane, but each widget's **"Dev → Console"** menu opens a `ConsoleWdgt` — an editable code area (`@textWidget`) plus
  "Run selection" / "Run all" buttons. **"Run all" dispatches the code area's own `runContents`** (the run row "Run contents"), which runs
  its text with `@` = the code receiver the console names, its target (`ConsoleWdgt.codeReceiver`) — the direct equivalent of the old
  inspector work-pane's "do all". So open the console on a string
  (`clickMenuItemOfWidget_InputEvents_Macro s, "Dev"` → `@moveToItemOfTopMenuAndClick_InputEvents "Console"`), find it
  (`@findTopWidgetByClassNameOrClass ConsoleWdgt`), set the code with `consoleWdgt.textWidget.setText "@inform 'coffeescript!'"` (a fixture
  convenience — the EVAL is driven by the real UI button), then click `consoleWdgt.runAllButton` → the snippet runs against the string and
  pops an `@inform` bubble. The console run-all sibling of `macroEvaluateString` (which calls `world.evaluateString` directly). Single quotes
  inside the snippet dodge double-quote escaping in the backtick source. No new verb.
- **No-op invariants via pixel-identical references** (`macroResizeMoveModeIsLosslessAndReenterable`): to assert "X changes
  NOTHING", screenshot the baseline, do X, screenshot again — SWCanvas + the event queue are deterministic, so the second
  capture comes out with the SAME `dataHash` as the first, and ANY side effect of X breaks the second match. Shipped example:
  a resize/move-mode enter/exit with no handle drag (right-click → "Resize/move…" → click the empty desktop) is LOSSLESS
  (image_2 ≡ image_1, equal dataHash at both dprs) and the mode is RE-ENTERABLE (three sessions on one rectangle — no-op,
  grow, shrink — each entry building a fresh set of the four mode handles). Inherited from the recorded
  fiddlingWithResizerHandles, whose own references already held the law (its image_4 ≡ image_3 byte-identical in all six
  reference families: native/SWCanvas/Windows × dpr 1/2). No new verb.
- **Idempotence by a call, via direct re-invocation + a count assertion** (`macroResizeMoveHandlesIdempotent`): when the claim is
  "calling the public method AGAIN changes nothing", drive the first invocation through the UI (right-click →
  "Resize/move…"), then call the method DIRECTLY (`rect.showResizeAndMoveHandlesAndLayoutAdjusters()`) — the direct call
  is the point: the UI path runs the menu-open teardown of temporary handles first
  (`ActivePointerWdgt.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem`), which would mask a stacking bug.
  Screenshots CANNOT see this failure mode (duplicate handles overlap pixel-for-pixel bar hairline double-blending), so
  assert the structural fact in-run with `@assertHandleCountOn rect, 5` before AND after, plus
  `@assertScreenshotsIdentical` for the pixel half. Guard under test: the early return in
  `Widget._showResizeAndMoveHandlesAndLayoutAdjustersNoSettle` (bails when a child is already a tracked temporary handle).
- **A REFUSED gesture / a mode round-trip, proven by byte-identical shots** (`macroScrollPolicyNeverFlip`): to assert a
  gesture does NOTHING (a 'never'-policy scroll panel refusing a wheel), the two shots around it must differ only if the
  gesture moved something — so park the pointer ONCE (`@syntheticEventsMouseMove_InputEvents (@pointAtFractionOf w, [fx,fy]),
  "no button"`), screenshot, fire the L1 wheel `@syntheticEventsWheel_InputEvents 0, delta` (the L1 primitive does NOT
  re-move the pointer; `@wheelOn_InputEvents` does and would shift the playback pointer between shots), screenshot,
  `@assertScreenshotsIdentical`. The same parking discipline proves a MODE ROUND-TRIP restores the exact prior pixels:
  park at the same spot before the pre-flip and post-round-trip shots and assert those identical too (there the reference
  dataHashes collapsing to one is corroboration; the in-run assertion is the check). Flip the mode through the real menu:
  a right-click on the construct lands on a CONTAINED widget, so the ancestor hierarchy menu opens first — step into the
  construct's row by the widget, `@moveToRowOfMenuStandingForAndClick_InputEvents @getMostRecentlyOpenedMenu(), sp`, then click
  the policy row on the construct's own menu ("Don't scroll (crop)" / "Allow scrolling"). No new verb.
- **A member row's double-click shows its value BESIDE; a class's prototype is edited as its class however it is reached**
  (`macroInspectorEditsAClassPrototypeAsAClass`, assertion-only, no screenshots): a member row's double-click (`ListWdgt.openRow` →
  `MemberListWdgt.inspectMemberValue`) shows the member's VALUE, when it has members to show -- an object, or a Fizzygum CLASS, a function
  carrying the class marker, as a `constructor` row's value is (a plain method's row keeps its editor) -- in the inspector after the list's, a column right of it, in the same browser
  (`InspectorBrowserWdgt.showChoice`) — read it there by structure, `browser.inspectors()[i]`, and assert its `inspectedObject`. There is one kind of
  inspector: whether its subject's members are edited, and how, is the member reference's to say (`MemberRef.of` / `MemberRef.canEdit`, by
  the HOLDER), so a class's prototype shows the edit row (the member list's band of verbs, `verbsBand`: add, duplicate, rename,
  remove) however it was reached — a `__super__` row, Inspect, a row built by code — and a class FUNCTION (a `constructor` row's
  value) shows none. A class's prototype opens on its CATEGORIES (an object list: no member's edit row there, its band the
  categories' own, add, rename and remove, "true|add rename remove" read the same two ways), so the edit row is
  read on the member list "all" opens in the next column (`chooseRowOfColumn_InputEvents_Macro classColumn, "all"`, a
  test-local `chooseAllIn` answering that inspector; a class naming no category has its lone "all" chosen at the build,
  its member list `inspectors()[1]`), and the window is stated wide enough for the class columns' 383 beside the lists. Read the row both ways it can stand, the view's own record of it (`view.verbsBand?`) and the verbs a cell of the
  view answering as such a band offers (`@listVerbsOf view`, "add duplicate rename remove"), so a band that the record forgets or
  that stands where it must not still shows; nor does a
  member chosen in its list (`memberList.list.select row`, the dispatch a click on the row makes): that member's editor has no Save and no
  footer band, while a member of a class's prototype gets both (`MemberEditorWdgt` asks `MemberRef.canEdit` of the member's HOLDER). Read
  the editor from outside, never through the rule under test: the Save buttons among its children, and its code area's bottom against its
  own — 0 px apart with no band, the band's 52 with one. Drive the
  double-click as real input aimed at the member's NAME, the middle of its row label's text
  (`[(label.calculateTextWidth label.text) / 2 / label.width(), 0.5]` of `row.label`, capped at 0.5): a row is as wide as its list,
  and a list that is its set's last column runs the rest of the set, while the name stands at the label's start; the
  gesture's first click CHOOSES the member, whose editor then stands in the browser's body below the set, leaving the list where it
  stood, so the second click meets the same row. Open the window wide enough that every column stands in view, so no choice
  scrolls the set under a double-click. The row must SHOW to take the press (the aim
  check fails it otherwise): bring it into view first, whatever the subject (`bringListItemInView_InputEvents_Macro memberList.list,
  "__super__"` — the test does so for `ClippingBoxWdgt` and its superclass `ClippingWdgt`). The double-click replays under a finger as a
  double tap, unchanged. WHICH reference a prototype's member takes (a class's, `MemberRef.of`) shows in no band and no Save — those are
  `MemberRef.canEdit`'s — so read it off what an edit through the row DOES: an Add… there (`memberList.addProperty name`) makes a member
  the CLASS defines (`klass.class.definesMember`), with one class-scope record in `world.sourceEditsRegistry.records` and no instance one;
  a member taken for an object's throws inside the step (a class's prototype services no instance edit), so catch the throw and read it
  in the same assertion rather than let it out of the macro. A class edit inside a test (a member added through a browser on a prototype, `new
  InspectorBrowserWdgt Point.prototype`, saved through `@memberEditorFedBy`'s Save) is taken off again in a `finally`, since the page outlives
  the test.
- **What a class's record keeps of its text beside its code, on a class of the test's OWN made from a BLOCK STRING**
  (`macroClassKeepsItsCommentsAndCategories`, assertion-only, no screenshots, no input): the class's comment, each member's comment
  and method category (the `  #: <category>` markers, `docs/architecture/method-categories.md`), the class's categories, an edit with
  and without its `comment` / `category` options and with `""` for each, `setClassComment` / `setCategories`, `removeMember`, the
  meta-object's REFUSALS, and `Class.splitLeadingComment` / `Class.withLeadingComment`. A refusal is read twice, in ONE assertion:
  that the verb threw (a test-local `throws` catching it inside the macro, so it never leaves the generator) and that the class is
  as it stood — the refused edit's code answering a value the test can tell (`-> 99`), so an edit that compiled before it refused
  shows too. (1) Never a product class: a page's class edits outlive a test and no
  reset compares a class's record to its boot, so an edit of a product class's notes would leak unseen. Make ONE class inside the
  `try`, `klass = classNamed (new Class ownClassText, false, true).name`, extending nothing, and `delete window[klass.name] if klass?`
  in the `finally` (a class the page did not boot with reads, at the next reset, as page state that drifted). The meta-object's verbs
  are called directly and record nothing (the gestures record: a class's comment Saved in its body, a member's comment Saved
  above its code, Add… in a category; `macroCodeBrowserClassCommentShowsAndSaves` holds the records of the first two,
  and `macroCodeBrowserCategoriesListAndFilter` that the third's method lands in its category), so the test leaves no record. (2) The text is a CoffeeScript block string (`"""`), which keeps its lines as they stand less the indentation of its
  least indented one: the class comment and the `class` line at the first column, the members at the member column, blank lines
  and `#` lines as typed (a `#` inside it is text; only `#{` interpolates). ⚠ A QUOTED text — one `\\n`-escaped string, as
  `macroClassEditShowsOnTheNextFrame` writes classes whose members override methods the tree already defines, or a list of quoted
  lines joined — does NOT serve a class whose own NEW members the test then calls: the build's `check-unresolved-sends.js` reads
  every macro source's sends, and its definitions are LINE-ANCHORED (`buildSystem/lib/name-definitions.js`): a block string's
  lines are lines of code to it, so the class's own `value: -> @n` and `last: -> 2` define the `.value(` and `.last(` the test
  sends, while inside a quoted string the same text is a run in the middle of a line — and with no other class defining either
  name, the build fails on `UNRESOLVED_SEND`. (3) Every expected value is
  read off the test's own text by the rule under test, never off the product, and compared as the JSON of a list, so a line break
  in a comment shows in a failure as itself.

## Touch and the finger run mode

- **A split press-then-carry says "carry"** (`macroCompositeDragsAsUnitIntoScrollPanel`): a test that presses, screenshots
  while held, carries in "left button" legs and releases (`moveToAndMouseDown` → `syntheticEventsMouseMove …, "left button"` →
  `syntheticEventsMouseUp`) is, under a finger, a PLAIN touch drag — and over content in a scrolling pane a plain finger drag
  SCROLLS the pane instead of lifting (ruling I2: only a held press means "take this with you"). Press with
  `@pressToCarry_InputEvents target` instead: a mouse emits exactly `moveToAndMouseDown`'s events, a finger HOLDS (the hold
  opens the widget's menu for a moment; the first carrying move removes it). Keep `moveToAndMouseDown_InputEvents` where the
  press itself is the subject or the pressed surface is chrome that owns its drags (a handle, a divider, a title strip).
  Assert the lift (`world.hand.isThisPointerFloatDraggingSomething()`, the payload's parent after the drop) — the finger
  references had baked a scrolled pane in where the composite never left it.
- **A look in the middle of a gesture holds no time — assert a hold that must NOT fire by what a person sees, beside a
  control that fires it** (`macroAScreenshotMidGestureHoldsNoTime`): a window carried over a panel, a drain, a screenshot
  and a click lands on the desktop, and a finger's press, a drain, a screenshot and a release opens no menu, because the
  release is stamped a step gap after the gesture whatever the look took (the macro input clock, `src/macros/CLAUDE.md`
  "Playback speed"). Assert the negative by its consequence — the window's parent is the world; the count of
  `instanceof MenuWdgt` among `world.children` unchanged (never `getMostRecentlyOpenedMenu`, whose fresh set a pointer-up
  clears, and never the recognizer's own flag) — and give it a POSITIVE CONTROL in the same test: the same gesture held by
  a numeric `yield 600` nests the window and opens the menu, so a press that missed or a widget with no menu cannot pass
  it. ⚠ The selection is no witness here: a tap selects the pressed widget (`world.editorFocusWdgt`) exactly as a fired
  hold does. A finger-only control goes inside `if @fingerMode()` and takes no screenshot (a shot a mouse run never
  takes is MACRO INCOMPLETE).

New L1 touch primitives (doc-commented in full in `MacroToolkit.coffee`) compose the four
gestures a finger stroke can be: `syntheticEventsTouchTap_InputEvents` (a position-carrying
down+up, no hover before it — a tap IS a click), `syntheticEventsTouchHold_InputEvents` (down,
then a same-position move scheduled past `pressAndHoldMs` — the event that CROSSES the window is
what fires the hold; `alsoRelease:` — default true — false keeps the finger down for a
hold-then-drag), `syntheticEventsTouchDrag_InputEvents` (down + sampled move path + up, one
gesture), `syntheticEventsTouchDragFromHeldPress_InputEvents` (carry-then-release ONLY — the
second half of a hold-then-drag: the stroke never releases between the hold and the drag, which
is the whole point of witnessing one). A composed "hold-then-drag" verb deliberately does not
exist — the split pair is what lets a witness screenshot the held state before continuing the
same stroke: hold with `alsoRelease: false`, drain, assert/screenshot the open menu, then
`syntheticEventsTouchDragFromHeldPress_InputEvents` carries on
(`macroFingerHoldThenDragLifts`). The hold's own window is scheduled in NON-scaled real time
(`pressAndHoldMs` + a margin, `holdWindowMarginMs`) — the same idiom `clickGuardWindowMs`/
`dragFloorMs` already use: a RECOGNITION window the speed lever must not compress, or it would be
recognised at one speed and not another.

**A tooltip is asked for the same way, by resting** (`restPointer_InputEvents`, both pointers'
tests): a tooltip comes once a pointer has stood still for `toolTipDelayMs` on a widget carrying a
`toolTipMessage`, no button held and nothing carried. The wait runs from the pointer's last move, so a
walk raises none whatever its span, at every playback speed; and it is counted on event time, so a wait
(`yield 600`) raises none either — while a test plays only a drained event decides. The verb queues that
event: a move at the place the pointer stands,
AS the pointer is (buttonless at rest; with a button held, that press's move; a finger's touch move,
or its carry move while the hand carries), stamped the delay and `holdWindowMarginMs` past the step
time, in non-scaled time.
It refuses, by name, while events are still queued (the pointer has not arrived: `yield
"waitNoInputsOngoing"` first), and a finger off the glass with nothing carried queues nothing, since
a finger rests nowhere, so the same lines serve both runs. Rest BEFORE the shot that is to hold the tip, and not after a
click on the same face: a press or a release spends the stay, and none comes for that widget until
the pointer leaves it and returns (`macroATooltipComesOfARest` holds each rule). A wait past the delay
with the pointer on such a widget, followed by a walk, is a rest too: the walk's first sample is a move
at the place the pointer stands, and the tip it earns stands until the walk leaves the widget. The one tip is
`world.toolTipWdgt`, its host its `widgetInvokingThis`; it goes with its host, so a test that
destroys what it built owes it no clean-up.

Finger WITNESS tests are ordinary suite members with ordinary references — no run-level finger
mode needed (a macro may synthesize touch events directly, exactly as the pointer-cancel tests
synthesize cancels): `macroFingerHoldOpensTitledContextMenu`,
`…FingerPlainDragScrollsWhereMouseLifts`, `…FingerHoldThenDragLifts`,
`…FingerChromeDragNeedsNoHold`, `…FingerTapEditSummonsVirtualKeyboard` (assertion-only — DOM
element presence/absence, no pixels), plus three TABLET-extent tests at a declared 1024×768
(`…TabletDockedToolbarChevron`, `…TabletFingerDragsWindowByBar`,
`…TabletFingerHoldOpensWorldMenu`) — the extent is the TEST's own declared metadata fact, honoured
by the reset seam, never a display setting. Playback applies the hand's own grab threshold exactly
as a user meets it — there is no test-side switch, and a metadata file still declaring the retired
`grabDragThreshold` key is refused at replay — so a hold's own same-position move lifts nothing: a
touch press that has not moved is not a drag (`ActivePointerWdgt.checkDraggingThreshold`).

Separately, the FULL suite can replay under **`?pointer=finger`** (`--pointer=finger` on the
headless runners) — a second global axis beside speed, `MacroToolkit.currentPointerKind()` ∈
`{mouse, finger}`, resolved LAZILY against `@defaultPointerKind` ("mouse") from
`window.FIZZYGUM_POINTER_KIND` (set once at boot from `?pointer=`, the exact `?speed=`/`?dpr=`
pattern) and read via `fingerMode()`. No macro source ever mentions it and no test declares it —
the same 300+ committed macros replay under either device unedited, matched against their OWN
reference axis (`../../../Fizzygum-tests/CLAUDE.md`).

**The verb's NAME states the user's intent; the translation preserves that intent, never the raw
events** — the one design rule every translated verb below follows. A click's intent is "activate
this" → a tap. A right-click's intent is "show this widget's menu" → a press-and-hold (a finger
has no second button; `docs/architecture/input-and-gestures.md` is the grammar's own deep home).
A wheel's intent is "move this pane's content by this much" → a drag over the pane. A
press-drag-release's intent is "move this to there" → a hold-then-drag, EXCEPT where the calling
verb already knows it is pressing CHROME (a handle, a slider's button, a scrollbar's thumb) —
there a hold would open, then instantly dismiss, that surface's own context menu, so those verbs
(`dragResizeMoveHandleTo_InputEvents` and siblings) go straight to a plain touch drag instead
(`_dragChromeFromTo_InputEvents`).

Two spans keep a translated gesture inside the same frame-cadence budget its mouse twin
observes: **a translated drag plays in the span its mouse twin plays in** — `dragFloorMs` of real
time, at every speed (the mouse's through `queuedDragSpan`, the finger's handed that span
itself), so a per-frame sampler (a viewport's scroll-drag step, drag-enter/leave) sees the same
number of real frames whichever device drove it, and no speed rests a drag long enough to arm
the drag-embed dwell.

**A translated wheel aims at the resolved PANE — never at overflowing content — and PARKS the
pointer at the aim afterwards.** `_scrollPaneAt` asks the product's own question
(`ViewportWdgt.claimsPlainDragsForScrolling`, walked from the aim point first and the named
widget second) rather than assuming the widget named IS what scrolls — a menu's rows live in a
viewport BELOW it, and content that overflows its pane can have its centre outside that pane. The
swipe is boxed to `_swipeBoxOf` that pane: the part of it that SHOWS on the screen (its
`clippedThroughBounds` — the box cut by every enclosing clip; a pane nested in a scrolled document
can stand partly outside the document's viewport, and a swipe started there would press the bare
desktop), inset clear of its own chrome (the bar band, widened while a resize/move handle is parked
on it — a swipe means to press CONTENT, and one that lands on chrome would resize instead of
scroll); a pane nothing of which shows keeps its whole box, so the press's aim check names the
miss. Each swipe is queued only once the one before it has drained (the pump delivers the HELD rest,
`MacroToolkit._deliverHeldSwipe`) and reads the box as the pane shows then — a swipe that scrolled an enclosing pane moved
this one on the screen — and every swipe after the first is aim-checked against the pane; so a finger wheel MUST be
followed by `yield "waitNoInputsOngoing"` before anything else is queued (`queueInputEvent` throws otherwise). **A wheel notch has no reach limit
and a finger does, so a delta longer than one swipe is delivered as successive EVEN swipes** —
`_touchScrollBy` queues the first and the pump the rest (bounded by `@maxScrollSwipes`), each leg SHIFTED to fit inside the box
rather than shortened, until the whole delta is spent or the swipe bound is reached. Each leg is an even share
of what remains over the fewest swipes that carry it (`_swipeLegWithin`, the reach floored to whole pixels),
never the reach with a sliver left over: a stroke that ends within `grabDragThreshold` of its press is a TAP —
a click on whatever it lands on (a caret placed in text, a list row selected, a button fired). Every leg of a
split is at least half the reach, so none is a tap while the reach exceeds twice the threshold; a delta needing
more swipes than the bound leaves is divided by the swipes left, so each leg is then the full reach. A wheel
whose whole delta is within the threshold goes out as that one short drag — a tap, as a person's finger would
make it — so a macro that means a scroll asks for more. Each swipe is a
stroke of its own, so each latches afresh (the direction latch, `docs/architecture/viewports-and-planes.md`):
the travel a swipe carries past its pane's clamp is dropped, so a delta that overshoots lands the pane
exactly on its clamp, and once that pane is at its clamp the next swipe goes to an enclosing pane that
can still move that way, if there is one. Witness:
`macroFingerPlainDragScrollsWhereMouseLifts`; both `wheelOn_InputEvents` and
`syntheticEventsWheel_InputEvents` translate this way.

**A no-button move emits NOTHING under finger mode, unless the hand is already carrying a
payload — the carry stream.** A finger has no hover: a mouse's no-button move is it WALKING to
where it will act, which a finger simply skips (every touch event states its own place — there is
no hover to have walked it there). But a widget already riding the hand (mid float-drag) must
still travel to its destination even with no finger notionally "down" on it —
`_queueTouchCarryMove` emits a buttonless touch-move stream for exactly that case
(gated on `world.hand.isThisPointerFloatDraggingSomething()`), so a carried window is not dropped
where it was picked up. A PRESSED move mid-drag is a different thing again —
`syntheticEventsMouseMoveWhileDragging_InputEvents`'s finger branch carries an ALREADY-DOWN finger
through one more leg of a multi-point drag (A to B to C…) with no release in between, so it emits
the ordinary pressed touch-move stream, not the buttonless carry: a released-and-re-pressed pair
would be a different gesture, and the arming the press earned would be gone with it.

**No pointer rests before the first touch** (`macroNoPointerRestsBeforeTheFirstTouch`). A hand is
born with no pointer on the glass, and meets a world just loaded the same way
(`ActivePointerWdgt._pointerIsAbsent`): nothing is hovered, no tooltip comes and no tool shows its
outline until a mouse or a pen moves, or any pointer presses (the test reads a world just loaded
after a wait with no event in it: a rest, `restPointer_InputEvents`, is a mouse's move, the very
coming of a pointer whose absence it claims). Under a mouse the toolkit's opening
placement is that first move, so every macro starts with the pointer resting at the corner; under a
finger nothing rests until the first press, and nothing after each lift. So a buttonless CARRY moves
its payload over nothing while no finger is on the glass — no container is entered, none
auto-scrolls toward it: a carry meant to be OVER something is a press's, `pressToCarry_InputEvents`
then "left button" moves (`macroListWdgtAutoScrollsNearDraggedEdge`), never a program's `pickUp()`
walked by buttonless moves. A test reading what rests after a world's load moves or presses first.

A test that cannot translate by MEANING (a wheel-mechanics test, a hover-assertion test) declares
itself mouse-only in its metadata — `pointerKinds: ["mouse"]` + a `mouseOnlyReason` string, the
allowlist-with-reasons idiom (`macroScrollIndicatorFattensAndDrags` is a worked example: its
subject IS the hover-fattened indicator, and a finger never hovers) — and the finger loader
filters it out; an UNdeclared test that fails to translate is a finding, not a skip.

## Affine transforms (islands)

- **Screenshotting a thin STROKE: deselect first** (`macroRotatedStrokedRectSingleComposite`): the teal editor-selection overlay is
  drawn exactly ON a widget's 1-logical-px border ring, so a freshly-dropped payload's black stroke is fully covered in the shot —
  click the empty desktop (`@moveToAndClick_InputEvents (new Point X, Y)`) to deselect before rotating/screenshotting, and the ring
  IS the stroke. (Keep the selection when the OVERLAY is the subject — `macroDropStrokedRectIntoRotatedPanel` pins overlay + border
  together on the compensating-wrapper face.)
- **Pinning the SCALE-sampling policy: rescale ONE island across the integer boundary**
  (`macroScaledStrokedRectSmooth`): build the stroked-box fixture programmatically (strokeColor
  before `world.add`, no clicks → no selection overlay to deselect), wrap at a NON-integer scale
  (`new TransformFrameWdgt box, new TransformSpec(0, 1.5)` — smooth/bilinear look, matching
  native), screenshot; then `island.setScale 2` + `yield "waitNoInputsOngoing"` — the SAME island
  at an INTEGER scale renders crisp NN pixel duplication (`_compositeScaleOnly`'s
  `imageSmoothingEnabled = false` opt-out), screenshot. One test, both faces of the policy;
  the sampling contract itself lives in `docs/architecture/transforms.md` §8.
- **Tilted-island fixture discipline** (`macroDropIntoTiltedStackInsertsAtVisualSlot`, `macroStackAdjusterInTiltedIslandMapsDragDelta`):
  tilt via the public sugar (`widget.setRotationDegrees deg` + `yield "waitNoInputsOngoing"` — wraps in a `TrackingTransformFrameWdgt`).
  **Prefer 180° for screen-vs-plane catch tests**: it inverts the visual order / flips the sign EXACTLY, while at 45° the bug class
  often SELF-MASKS (the screen coordinate still falls inside the intended child's plane span) and at 90° a mapped axis just goes dead —
  both make the un-fixed build pass. Compute every on-screen anchor from the live world with the public geometry methods:
  `w.localPointToScreen w.center()` (a point), `w.screenBounds()` (the mapped footprint — exact; `mapRectToScreen` of a box pads ≤2px,
  so assert with a small tolerance). A cross-plane DROP wraps the payload in a compensating sugar island (reparent-transparency), so
  locate it among the target's children as "IS the payload or CONTAINS it" before asserting its sibling index.
- **Overlay-position asserts (pinout)** (`macroPinoutLabelScreenAnchoredOnTiltedWidget`): trigger the pinout reconciler with the
  public method the menu item calls — `w.showOutputPins()`, which takes NO parameters — then find the label in
  `world.pinouts.currentPinoutingWidgets` (the guarded `PinoutsOverlay` collaborator holds the set) by its
  `wdgtThisWdgtIsPinouting`. World-child overlays anchored NEXT TO a widget (pinout label,
  drag-embed lock badge) must sit at the SCREEN-mapped box (`mapRectToScreen clippedThroughBounds()`); overlays that COVER the
  target's box (highlighters) are instead parented IN-PLANE — that in-plane pattern is WRONG for beside-the-box overlays (clipped at
  the island slot + breaks the sugar sole-content predicate; see affine plan §7 item 11).
- **Divider/handle drags inside an island**: the raw
  `@syntheticEventsMouseMovePressDragRelease_InputEvents (adj.localPointToScreen adj.center()), (from.add new Point dx, dy)` drives the
  non-float drag stream through the island's hit-testing; assert the resize DIRECTION (grew/shrank) rather than magnitudes (the
  adjuster's transfer function is nonlinear).
- **Scrolled-pane aiming discipline** (the scroll twin of the island rules above; case law:
  `macroDuplicatedInspectorDrivesCopiedTargetOnly`,
  `macroSimpleDocumentRemovingLastParagraphUpdatesScrollbarAndLeavesViewportAtEndOfDocument` — both carried
  in-plane aims that silently missed once the offset model landed): a scrolled plane's residents NEVER move when
  the pane scrolls (paint-time scroll — the viewport's stored offset translates them at paint), so `row.top()`,
  `w.center()` etc. are PLANE values sitting offset-pixels away from the pixels. Every point fed to an input verb
  must be mapped at the AIM SITE (`w.localPointToScreen p` / `@screenPointAtFractionOf w, [fx,fy]`) — the identity
  (same object) when nothing is scrolled, so mapping costs nothing where it isn't needed. Same law for
  CONTAINMENT guards: never compare a plane point against a viewport's screen box
  (`list.bounds.containsPoint row.center()` is false for every scrolled-to row — the click silently SKIPS);
  map the point first (`list.bounds.containsPoint (row.localPointToScreen row.center())`). Keep plane values
  un-mapped where they feed plane arithmetic (slot math, extent asserts) — map only what aims.
- **claimsSpace-mode fixtures** (`macroTransformFrameFootprintDefaultSugarInStack`, `macroTransformFrameSlotScrollReachability`,
  `macroTransformFrameSweepScrollSpinStable`; re-points in `macroTransformFrameFootprintReflow`/`macroTransformFrameSweepReserve`/
  `macroRotateChildInsideStretchablePanelThenResize`): **'footprint' is the DEFAULT claimsSpace** (owner decision D1 2026-07-17) — a
  test whose subject is a NON-default mode must PIN it, either in the constructor (`new TransformFrameWdgt content,
  new TransformSpec(deg, 1, "slot")`; the ctor is `(rotationDegrees, scale, claimsSpace, anchor)`, so `claimsSpace` is
  the THIRD argument — there is no hole to skip) or right after a sugar materialize (`w.setRotationDegrees 30` then
  `w.parent.setClaimsSpace "slot"`). Testing the DEFAULT'S reach = drive the property sugar on a plain stack element with NOTHING
  set (the tracking island must read 'footprint' — assert `pic.parent.transformSpec.claimsSpace`). Scroll-reachability fixtures (D2)
  use a PLAIN freshly-built free-floating `ViewportWdgt` (`panel.add island`; NEVER the bin — complected) sized so the
  rotated ink pokes past the viewport while the slot box stays inside: assert the vBar visibility rule
  (`panel.contents.height() >= panel.height() + 1`), wheel to prove the ink reachable, and assert the rotate-back round-trip
  byte-identical (`@assertScreenshotsIdentical`). Sweep spin-stability asserts EXACT integer equality of
  `panel.contents.width()/height()` across angles.

- **Numeric shadow-darkness assert (survives recapture)** (`macroTiltedFigureShadowAsDarkAsStraight`): to pin a shadow's
  DARKNESS (not just its shape), isolate it with a shadow-on/off A/B — screenshot the shadowed scene (leaves a settled,
  fully-painted canvas), `getImageData` read A, then `widget.removeShadow()` on each shadow owner (the SUGAR ISLAND owns a
  tilted figure's shadow — `tilted.parent`, not the widget), `world._fullChanged()` (sanctioned test oracle), yield, read B,
  and assert per-region `max(lumaB − lumaA)` — the flat interior of a black shadow, which darkens the bare desk by its luma times the shadow's alpha (both read live; the floor is 3/4 of that).
  Geometry-free (no hand-derived rotated sample points ⇒ dpr-invariant), and the numeric assert is what makes the guard
  survive a batch recapture: a screenshot-only shadow test would be silently re-baselined by the next `fg recapture --auto`.
  Born with the 2026-08-02 tilted-window faint-shadow fix (the faint-copy bug scores the tilted half ≤ 0 — it only LIGHTENS).
- **Wrapped-content SPEC-SHARING oracles (the island LENS law)** (`macroIslandLensWindowHeightLock`): a window whose CONTENT
  is rotated gets the sugar island as its `contents`, and the island's content-stack preferences must BE the content's knob —
  one shared object (island-content-preferences plan). Fixture = `clock = new AnalogClockWdgt; win = new FrameWdgt clock;
  win.moveTo …; world.add win; win.setExtent …` (the clock's own knob declares `canSetHeightFreely = false`). Drive the
  rotation via the public sugar (`clock.setRotationDegrees 30` — fixture-altitude; the rotate GESTURE is pinned elsewhere),
  then assert the law twice over: PIXELS — `@resizeWindowBy_InputEvents win, (a delta with a much larger height)` before,
  during and after the wrap; the window's height IGNORES the drag's height in all three shots because the height-lock rides the
  ONE knob — and IDENTITY — `@assertValuesEqual` on `win.contents.layoutSpec == clock._contentStackSpec` (slot) and
  `win.contents._contentStackSpec == clock._contentStackSpec` (field), each read carrying
  `# macro-private-call-sanctioned: identity ORACLE …` (the layering gate's rule [D] flags private reads in macro source;
  the sanction is for exactly this — the law under test IS which object the island carries). ⚠ The clock's-own-knob VALUE
  assert (`canSetHeightFreely` false) is NOT the sharp oracle — it stays true even when the lens is broken (the fresh island
  spec, not the knob, then governs); the identity asserts + the wrapped-resize screenshot are what a lens regression flips
  (proven by the non-vacuity plant: disabling the materialize pre-seed failed exactly those two asserts + the pixels).
  The window BAR keeps naming the clock ("analog clock", shown "Analog clock") while wrapped — the island's `colloquialName` is a lens read-through to its
  content, and since the bar CAPTURES the name while the materialize still holds the island EMPTY, the island nudges the
  frame's `noteContentsNameMayHaveChanged()` when its content arrives (assert it with
  `win.contents.colloquialName() == "analog clock"`).
- **Neutrality assert (the shadow-COLOUR guard)** (`macroColoredCastersShadowNeutralBlack`): the same A/B isolation, read
  against the BARE backdrop (the desk is not a neutral grey, so the shadowed pixel's own channel balance would test the
  desk): over shadowed pixels whose unshadowed twin is the bare desk, estimate the pixel's one shadow factor f from its three
  channels (capped to the caster's alpha) and assert every channel equals the backdrop's times (1 − f) within 2 — a
  contract-true black shadow scales all channels alike, while a shadow that re-tints the caster's own colours pulls each
  channel toward its hue (a red tint strays ~14). Assert at least one such pixel per caster, so the check cannot pass
  vacuously. Fixture = one caster per PAINT PATH, since
  each path enforces the contract separately (Widget.coffee "How the shadow painting works"): coloured text (its
  `BackBuffer`'s blit), a coloured icon (Appearance scratch-silhouette), the ColorPaletteWdgt (immutable palette buffer). Also assert no
  pixel LIGHTENED (> 2 luma) — the ghost-copy failure mode. Born with the 2026-08-03 shadow-colour alignment arc.

## The verb-establishing pilots

- **`macroBasicWorldMenuAndBubble`** (from 89 cmds): open the world menu, hover "Demo", `yield <ms>` for the help bubble, screenshot.
- **`macroAddEditSaveRenameRemoveProperty`** (from 1057 cmds, 5 shots): inspect a string → the inspector window, then add /
  set-value+save / rename / remove a property via the inspector's DIRECT buttons — the member list's band of verbs (`memberList =
  @topMemberList()`), each button pressed by its verb, `clickListVerb_InputEvents_Macro memberList, verb`: "add" (its tooltip "Add…"
  → a "new property name:" prompt), "rename" ("Rename…" → a prompt), "remove" ("Remove"; and "duplicate", which this test does not
  press) — and the member EDITOR's `saveButton` ("Save" → `MemberEditorWdgt.save`
  → `MemberRef.save` → `injectProperty`), the editor a choice opens in the browser's body below the list, found after that choice
  (`@memberEditorFedBy memberList`). Rename and Remove are enabled only while the selected row is a member the subject OWNS and is not
  `constructor` (`MemberListWdgt.verbApplies`, derived from `whyVerbDoesNotApply`, which asks `MemberRef.whyItCannotBe`; their
  actions refuse the same rows, so a direct call is no way round it): an object's default member list is its widget's CLASS's members, so rename an own one (a field the widget sets
  on itself, or one added with "Add…", as this test does). An injected method carries no companion row: its function keeps its source (`Widget.keptSourceOf`). INSPECTOR gotchas: the member list HIDES inherited props by default and a property like `alpha`/`autoSizeBoxToText`
  sorts below the first rows, so SCROLL the list to the row by name before clicking it
  (`bringInViewAndClickOnListItemFromTopInspector_InputEvents_Macro`); the editor's text is a `TextWdgt` in its code area — set it with
  `editor.textWidget.setText` (which enables the Save), not a click; every Add…/Rename…/Remove re-filters the list and drops the choice
  (the editor goes with it), so choose again after each (an Add… or a Rename… to a name the subject already answers, its own or
  inherited, is refused, says so, and re-filters nothing: give a fresh name). The add→remove round-trip is asserted byte-identical (image_1 ≡ image_5,
  `@assertScreenshotsIdentical`): the removal's re-filter builds the list again at its top, as the first one was, so the re-chosen base
  property stands where it stood. (Re-authored when the old `InspectorMorph` was removed and the inspect path was made windowed; the
  old "edit..." menu became these direct buttons; ported to the row of inspectors, which gave the round-trip back its byte identity.)
- **`macroCanMoveAndResizeColorPaletteWdgt`** (from 523 cmds): enter resize/move mode (`@openMenuOf_InputEvents` → "Resize/move…")
  then drag a corner handle; click empty desktop to exit before the screenshot.
- **`macroSimpleDocumentProgrammaticBuildAndScroll` / `…ManualBuildAndScroll`**: build the SAME scrollable `DocumentViewportWdgt`
  — one fills it via `doc.add`, the other by DRAGGING two desktop text widgets in (`@dragWidgetTo_InputEvents`) — then wheel-scroll.
  GOTCHA: `SimpleTextWdgt` width floors ~330px, so narrow the doc and place draggables SIDE BY SIDE (stacking overlaps them).
- **`macroDemoMenuCatalogueParade`** (from the recorded buildAllWidgets, 70 steps → 1 shot): the whole-catalogue construction smoke —
  every STATIC "Demo" item built via the real menu (a per-test `makeDemoWidget itemLabel, dropPoint` helper: right-click a
  RESERVED bare menu-home spot → "Demo" → item → the fresh widget rides the hand → a click at the authored grid spot drops it
  centered), one reference asserting every catalogue widget's constructor, defaults and first paint at once. When a new demo item
  lands, ADD it to the parade and re-capture. "Animation demo" is deliberately excluded: its BouncerMorphs keep moving after the
  drop, so the single reference would depend on cycle count.
