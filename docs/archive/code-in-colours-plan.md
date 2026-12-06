# Code in colours: syntax highlighting for the code text boxes

**Written to be executed COLD by an LLM/engineer with ZERO prior context.**
**STATUS: AUTHORED 2026-12-03 — ✅ COMPLETE 2026-12-06**, executed from Fizzygum `00c42807` / Fizzygum-tests
`5d3311d44c` (571 SystemTests, 574 after it). The look ruled from a prototype of eight (§1.8, F); U0 (two spikes:
the runs land on the line's pixels; the predicted failing set, 19), U1 to U3 on one tree, then U4: the owner's review
(the diff page of the 19 and a page of crops) and go, ONE recapture wave of the 19 by name (dpr 1 and 2, mouse and
finger, each `✅ RECAPTURE COMPLETE`, every new reference matched to a reviewed render), `fg homepage` OK and ONE
green `fg gauntlet` (20/20; `selftests`, `settle` and `refs` passed on their serial retries, each a timeout under
load, a load flake). Each unit's results are under it in §5. At the close the owner put Menlo first in the mono
stack, so a Mac's native canvas draws the looks' bold, and took the other questions as recommended; the lexer
measurement became `buildSystem/census-code-scanner.js` (U5's results). ARCHIVED: the living rule is `architecture/visual-design-system.md`
(§2's three tints, the code panes' paragraph in §5); the limits are BACKLOG lines under this plan.

The first draft coloured each kind in its own
ink. A prototype on the SWCanvas page showed those inks barely reading at dpr 1, and the owner ruled for the look
of §1.8 (F): keywords and definitions BOLD, literals and comments on pale TINTS, every glyph in the code's own
ink. §0.3, §4, §8 and §9 are written for that look. Line numbers drift: the quoted method or symbol name is
authoritative, so grep it fresh before trusting a number.

**ITS COMPANIONS** stay in `Fizzygum-tests/.scratch/syntax-colours/` (gitignored; they are tools of the work, not
source), beside `draft/` (the source edits as drafted while the spikes held the tree), `plants/` (the scanner test's
plants, one per rule, and `check-plants.js`, which proves each in Node) and `spikes/` (U0's suite logs):

| File | What it is |
|---|---|
| `CodeScanner.sketch.coffee` | The scanner of §4.1, exactly as measured. U1 makes it `Fizzygum/src/CodeScanner.coffee`. |
| `compare-scanner-with-lexer.js` | The measurement of §1.7. `node compare-scanner-with-lexer.js [--scanner=PATH]`; read-only. Re-run it after ANY change to the scanner. |
| `make-standins.js` | Generates the one-ink stand-in prelude of spike S1 (§5 U0). `node make-standins.js`. |
| `standin-one-ink.js` | Spike S1's prelude: code lines drawn in runs, every run in the text's own ink. |
| `proto/` | The prototype of §1.8: `make-proto-prelude.js` → `highlight-prelude.js` (eight looks, picked by `window.__SYNTAX_STYLE`), `shoot.js` (the code browser shot per look), `make-review.py` → `review/index.html`. Spike S2 runs its F look (`hybrid`) as the stand-in. |

## Mandate

**A code text box shows its CoffeeScript in its looks, as it is read and as it is typed.** Keywords, arrows and
the names a line defines as functions are BOLD; strings, regexes, numbers and the constant words sit on pale
TINTS of their own; a comment sits on a pale note tint, and the comment lines of a paragraph make ONE note block
as wide as its widest line. Every glyph stays in the code's own ink. The looks follow every keystroke and never
blink off while the code is half typed. One mechanism for every code text box (a member's editor, a script, the
console), under both backends, and nothing else about a text changes: not its wrapping, its caret, its selection,
its measure, or what a save keeps.

This is a transformation of what a code pane IS, done whole: no "read-only colours", no colours that vanish while a
quote is open, no second text widget for code.

**Out, by decision, and filed instead (§9):** italic, block bands (the prototype's look G), colouring the code
inside a string's `#{…}`, code blocks in documents, any language but CoffeeScript, and a person's switch to turn
the looks off.

---

## Decisions (RULED 2026-12-06)

The owner saw the prototype's eight looks (§1.8, `proto/review/index.html`) and ruled: "proceed with your
recommendation". That recommendation is recorded here; D2 to D4 stand at the defaults this plan was written for,
and D5 takes its alternative, for the reason given.

| # | Question | RULED |
|---|---|---|
| D1 | The look | **F**: keywords, arrows and definitions BOLD; strings and regexes on a pale green tint `#E2F0DC`; numbers and the constant words on a pale purple tint `#EEE2F4`; a comment on a pale note tint `#F6F1DE`, a paragraph of comment lines one note block; every glyph in the code's own ink; `@names` and capitalised names plain (§4.3). Rejected looks and why: §8 |
| D2 | Which boxes | Every code area but the error log: a member's editor, a script, the console (`showsCoffeeScript`, §4.4) |
| D3 | An open quote while typing | A plain `"` or `'` is a string to the end of ITS LINE only. Measured: none of the tree's 5,809 plain-quoted strings spans a line (§1.7) |
| D4 | A switch for the person | None: a code box is in its looks |
| D5 | A class's comment in its editor | **Plain** (`MemberEditorWdgt.showsCoffeeScript` answers false for a comment's reference). Under F every character of it would be one note tint, which says nothing; the draft's default (all in the comment ink) was ruled before the look was |

The accent blue and the danger red are NOT candidates for any look: the design system reserves the accent for
"selected, on, the editing focus" and danger for "destructive actions and error states only"
(`docs/architecture/visual-design-system.md` §4.8). No tint is near the pale blue a list's chosen row wears.

---

## 0. Orientation

### 0.1 What Fizzygum is

A CoffeeScript "web operating system" drawn on one HTML5 canvas. Every class's source ships as text and is compiled
in the browser by the CoffeeScript compiler the page carries; there is no module system (every class is a global).
Three sibling repos under `Fizzygum-all/`: `Fizzygum/` (source and build), `Fizzygum-tests/` (the SystemTest suite
and its rigs), `Fizzygum-builds/` (generated). **Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and
`Fizzygum-tests/CLAUDE.md` first**; they hold the commands and the rules this plan assumes. Everything runs through
the wrapper `/Users/davidedellacasa/code/Fizzygum-all/fg` (absolute path, never `./fg`).

Two rendering backends, fixed per page at build time: `index.html` paints with the browser's canvas; the test
harness page and `index-sw.html` paint with SWCanvas, a software canvas whose text is drawn from glyph atlases
without anti-aliasing and is byte-identical across engines. **Every reference picture of the suite is SWCanvas.**

### 0.2 The arcs this stands on

- **The visual redesign** (PUSHED 2026-10-22): ONE design system, `Theme` (`src/Theme.coffee`,
  `docs/architecture/visual-design-system.md`). Its lesson that binds here: a look is read where it is USED, at
  paint, never copied into a widget as it is built.
- **The inspector as a browser** (loop DONE 2026-11-30): the member editor (`MemberEditorWdgt`) every code view of
  the inspector is, on the code area family's base.
- **"Find in code"** (plan authored 2026-12-03, `Fizzygum/docs/plans/find-in-code-plan.md` or still
  `Fizzygum-tests/.scratch/find-in-code/PLAN.md`; possibly not executed yet). It and this plan ask the same thing
  of a text, "which code area do I stand in?", and share one seam for it (§4.4).
- **This plan's origin** (owner, 2026-12-03): "would it be hard for the code to have syntax highlighting? … not
  just when reading code but also while writing it". The answer, measured, is §3.

### 0.3 The critical reframes

1. **Nothing of the text's geometry changes.** A text's layout (wrapping, line pitch, slots, caret, hit test,
   selection) reads the text and its font, and the look never changes the font a text MEASURES in. A tint is a
   fill behind a run. A bold run is drawn in the bold face with each glyph placed where the measured face says
   its character stands (the measured width of the line before it, as the caret stands), so the bold face's own
   advances are never used. On SWCanvas they are equal anyway (§1.5); on the browser's canvas the mono stack's
   bold may advance otherwise, and the placement holds it to the measured cells.
2. **The compiler's lexer is the wrong reader for text being typed, and that is measured.** It is exact, it is
   already in the page, and it refuses 25.8% of the states a member passes through while it is typed (§1.7): an
   open quote, an open bracket, a half-made indent. A reader that never refuses is needed, and a small one agrees
   with the lexer on 99.99% of the tree's characters.
3. **A text's picture is already rebuilt at every keystroke** (its buffer's key holds the text, §1.2), and the
   selection already redraws part of a line in another ink (§1.3). "Colours while writing" is therefore not a new
   moment or a new mechanism: it is the existing rebuild, drawing each line as runs.
4. **Whether runs land where the whole line's glyphs landed is a hypothesis until measured.** SWCanvas advances
   glyph by glyph with kerning against the next character (§1.5). Spike S1 runs the whole suite with code lines
   drawn in runs of ONE ink: green means the placement is the same, byte for byte, and only then are looks added.
   MEASURED GREEN 2026-12-06 at both densities, both pointers and both engines (U0's results).

### 0.5 Cold-execution protocol

1. Read the three CLAUDE.md files, then this whole file. Do not start from a section.
2. **Check the tree is free.** `fg status`: no RUNNING verdict; and ask the owner whether another session still
   holds the tree. This plan edits `src/` and `tests/`; a running long op OWNS its inputs.
3. Run **U0** in full before any source edit (DONE 2026-12-06; the owner ruled the look from the prototype).
4. Units in order: **U0, U1, U2, U3, U4, U5**. U1 changes no pixel and is verified on its own; U1 to U4 land as
   ONE (the owner prefers one landing to several gauntlets): the suite is red between U2 and U4 by design, and the
   churn pictures are shown to the owner before U4 recaptures them.
5. **Never commit or push without asking**: present the summary and the message, and wait. Commit messages go
   through `git commit -F <file>`; `git -C <abs-repo>` for every git command.
6. A gate finding is answered by its CLASS (`Fizzygum/docs/architecture/lint-and-static-checks.md` §3b): an
   invariant is fixed at its cause or the work stops and reports; a convention is met or takes its gate's marker
   with a real reason; a budget may be raised with a dated reason. A shape is never bent to fit a count.
7. **Stop after two falsified fixes** of one failure: the model is wrong; write down what was measured and ask.
8. **Look at every picture a change moves** before recapturing it. A changed picture nobody looked at is not a
   pass. A fuzz or flake is never a reason to recapture.
9. Comments are a deliverable: every new method carries a comment in the house's form (the files this plan cites
   are the examples; the rubric is `Fizzygum-all/.claude/comment-rubric.md`). Present tense, no history.

---

## 1. The mechanism today (read at the commits above)

### 1.1 The code text boxes

`CodeAreaWdgt` (`src/CodeAreaWdgt.coffee`, core) is the base of "a code area on top, a footer band of buttons
below". Four classes derive from it:

| Class | Part | Its text |
|---|---|---|
| `MemberEditorWdgt` (`src/meta-tools/`) | lazy `meta-tools` | ONE member as CoffeeScript (`MemberRef.shownText`): a function's source with the member's comment above it, a field's recorded source, its value as code, else its printed form. Also a class's comment (`ClassCommentRef.shownText`: the lines above the `class` line "as written, each opening with its `#`") |
| `ScriptWdgt` (`src/`) | core | a script: CoffeeScript |
| `ConsoleWdgt` (`src/meta-tools/`) | lazy `meta-tools` | code typed to run against its target |
| `ErrorsLogViewerWdgt` (`src/`) | core | the error log: NOT code |

Each builds its code area through `CodeAreaWdgt._newCodeArea`:

```coffee
    codeArea = new TextAreaWdgt initialText, false, theme.codePanePadding, fontRole: theme.fonts.code, textColor: theme.codeText
```

A `TextAreaWdgt` (`src/TextAreaWdgt.coffee`, a `ViewportWdgt`) holds one `SimpleTextWdgt`
(`extends TextWdgt extends StringWdgt`) as its `textWdgt`; `CodeAreaWdgt.textWidget` is that text. So a code
text is an ordinary `SimpleTextWdgt`: born in `fonts.code` (`{family: StringWdgt::monoFontStack, size: 12, bold:
false, lineHeight: 18}`), its `color` the theme's `codeText` (`#3A3A36`), not soft-wrapped (the `false`; a person
may turn "Soft wrap" on), standing some parents below its `CodeAreaWdgt`. Nothing on the text says it is code.

Other texts wear `fonts.code` without being code areas and are NOT this plan's: a patch node's text boxes, a
document's "format as code" paragraphs (`DocumentViewportWdgt`, `FormatAsCodeButtonWdgt`).

### 1.2 How a text's picture is made

`TextWdgt._createRefreshOrGetBackBuffer` (`src/basic-widgets/TextWdgt.coffee`) builds the text's whole picture
into a back buffer, cached in `world.cacheForImmutableBackBuffers` (an `LRUCache` of 1000) under
`createBufferCacheKey()`:

- `StringWdgt.createBufferCacheKey` joins everything the picture depends on: the extent, the font, `@_textInk()`,
  the background, **the text itself**, the selection marks, the selection's two theme colours, the alignments and
  the fitting specs. `TextWdgt.createBufferCacheKey` is `super() + "-" + @softWrap`. So any keystroke, selection
  change or resize is a new key, and a new picture.
- On a miss it reflows (`reflowText`: `[@wrappedLines, @wrappedLineSlots, …] = @breakTextIntoLines
  @textPossiblyCroppedToFit, @fittingFontSize`), prepares the context (`_prepareTextBufferContext`: logical pixels,
  the font, the background fill), then draws line by line:

  ```coffee
      pitch = @linePitch @fittingFontSize
      inkOffset = @_lineInkOffset @fittingFontSize
      i = 0
      for line in @wrappedLines
        width = Math.ceil(@measureText line)
        x = @_textHorizontalPosition width
        lineTop = i * pitch
        i++

        # the line ends with its invisible break, which _drawTextLine strips
        @_drawTextLine backBufferContext, line, x, lineTop + inkOffset + textVerticalPosition
        …
      @drawSelection backBufferContext
  ```
- **One line is one `fillText` in one ink** (`StringWdgt._drawTextLine`):

  ```coffee
  _drawTextLine: (backBufferContext, line, x, y) ->
    backBufferContext.fillStyle = @_textInk().toString()
    backBufferContext.fillText (@eliminateInvisibleCharacter line), x, y
  ```
  `_textInk` is `@color ? @parent?.inkForChildText?(@) ? WorldWdgt.theme.defaultTextInk`: the precedent for a look
  asked at paint of where the text stands, and named in the key so that a change of it re-renders.
- **The wrapped-line model.** `wrappedLines` is one string per rendered line; `wrappedLineSlots` is one entry
  longer, `wrappedLineSlots[row]` being the slot of the text where that row starts (`"Hello\nWorld"` gives
  `["Hello", "World"]` and `[0, 6, 12]`: each line counts its trailing break). A line string keeps its break as an
  invisible character that `eliminateInvisibleCharacter` strips at the draw. **So character `col` of row `row` is
  slot `wrappedLineSlots[row] + col` of `@textPossiblyCroppedToFit`.** Both arrays are shared cache entries, never
  mutated in place (the class's header).
- `fillText` appears in `src/` for text widgets in exactly two places: `_drawTextLine` and the selection's draw.

### 1.3 The selection already draws a run in another ink

`StringWdgt.drawSelection`, called after the lines:

```coffee
    for [from, to] in TextSlots.spansOf @text.slice startSlot, endSlot
      p = @slotCoordinates(startSlot + from).subtract @position()
      c = @eliminateInvisibleCharacter @textPossiblyCroppedToFit.slice startSlot + from, startSlot + to
      backBufferContext.fillStyle = plateFill
      backBufferContext.fillRect p.x, p.y, Math.ceil(@measureText c) + 1, @linePitch @fittingFontSize
      backBufferContext.fillStyle = characterInk
      backBufferContext.fillText c, p.x, p.y + @_lineInkOffset @fittingFontSize
```

`slotCoordinates` places a slot at `Math.ceil @measureText @wrappedLines[row].substring(0, col)` from the line's
x: the measured width of the line's PREFIX. This is what the caret stands by too. The selection paints a plate
(`textSelectionFill`, the accent) and the selected characters in `textSelectionText` (paper) over whatever the
line drew, so a selected run shows no syntax colour, before and after this plan.

### 1.4 Measuring

`StringWdgt.measureText(text)` is `StringWdgt.widthOfTextIn font, text, …`: the width on the world's shared
measuring context, cached per font and text in `world.cacheForTextMeasurements`, an `LRUCache` of **1000**
entries. A miss measures for real.

### 1.5 How SWCanvas places glyphs (read in `vendor/swcanvas/swcanvas.js`, `BitmapText.drawTextFromAtlas`)

The pen starts at `x × pixelDensity` and advances glyph by glyph: `position_PhysPx.x +=
advancementFn_PhysPx(…, advChar, nextChar, …)`. The advancement of a glyph depends on the NEXT character
(kerning), and is rounded per glyph on "crisp" metrics or kept fractional on interpolated ones. Text in any ink
but the default takes a batched "coloured text" path; the code ink already does. `measureText` answers the "sum of
character advancements (minus kerning adjustments)", the last character advanced against nothing.

What follows for a line drawn in runs: inside a run every pair is the pair the whole line had, so the run's inner
spacing is the whole line's. The one thing that can differ is where a run STARTS: the whole-line draw reaches that
glyph by the summed advancements before it, a run starts where `measureText(prefix)` says. For a monospaced face
with no kerning the two should be equal. **That is a hypothesis; S1 measures it.**

The code font maps to SWCanvas's "Courier New" (`mapFontStackToSWCanvasFamily`,
`src/boot/extensions/SWCanvasElement-extensions.coffee`), which ships regular, bold, italic and bold italic
atlases at both densities. Measured 2026-12-06 on the SWCanvas page: at 12 px, 24 characters advance 168 px in
regular, bold and italic alike. A bold atlas loads on demand like any other face: its first draw paints
placeholders and the atlas's arrival repaints, the state the text-settle gate already waits out
(`anyTextDirty`).

### 1.6 The theme

`Theme` (`src/Theme.coffee`) assigns everything in its constructor: a PALETTE of named colours (`@code =
Color.create 0x3A, 0x3A, 0x36`, `@muted = … 0x6A, 0x6A, 0x66`, `@accent`, `@danger`, …), then ROLES, one per
surface, each pointing at a palette colour (`@codeText = @code`, `@codePaneFill = @paper`). The rules
(`docs/architecture/visual-design-system.md` §1, §2, §6): a colour literal outside `Theme` fails the build (the
`raw-chrome-color` stink); a new surface gets a ROLE "named for the surface"; a role is read where the look is
used, at paint; the palette table of §2 lists every token with its use.

### 1.7 Measured (Node only; `compare-scanner-with-lexer.js`), 2026-12-06 for the kinds of §4.1

The scanner of §4.1 against `CoffeeScript.tokens(text, {rewrite: false})` (CoffeeScript 2.7.0, the compiler the
page carries), character by character, every kind, over all 609 `.coffee` files of `Fizzygum/src` and the harness
sources. The lexer has no notion of a DEFINITION, so a character the scanner calls one is compared as plain (96,765
of them, the method names of the tree's class bodies):

| | |
|---|---|
| characters compared | 5,313,981 |
| characters where the two disagree (whitespace aside) | **132 (0.0025%)**, in 6 files |
| of those 132, code inside a string's `#{…}` (left plain by design, §9.2) | 126 |
| the other 6 | a variable named `own`, twice, read as the keyword |
| time for the whole tree | scanner 41 ms, lexer 783 ms |
| plain-quoted strings in the tree, and those spanning a line | 5,809, and **0** |

Half-typed code: every prefix of six real members (4,544 prefixes), each handed to both readers. The members are
line ranges read at `00c42807`, the commit measured, so the sample stays the same as the files are edited (re-run
2026-12-06 after U1 with the scanner as built: the same numbers, and the tree's 132 characters, 0.0025%):

| | |
|---|---|
| prefixes the lexer refuses (an open quote, an open bracket, an unmatched outdent) | **1,171 (25.8%)**: too high, the sample's own doing (U5's results: whole members give 4.7%) |
| prefixes the scanner throws on | 0 |
| prefixes at which a line ABOVE the one being typed changed kind | 0 |

The comparison's own definitions (which lexer tag is which kind) are the script's first function; it counts `not
in`, `Infinity`, `NaN` and the lexer's BOOL, UNDEFINED and NULL tags as the lexer tags them. (The first draft's
kinds, 2026-12-03: 434 characters, 0.0084%, most of them `@name` and capitalised names inside `#{…}`, kinds F
paints plain.)

### 1.8 The prototype, and what it showed (2026-12-06)

The owner asked for clever ways of highlighting for a light UI, bold allowed. `proto/` (companions table) is a page
prelude that paints a code text in any of eight looks, a script that shoots the real code browser on the SWCanvas
page (`index-sw.html`) on two real members at dpr 1 and 2, and the review page built from those shots, with the
sources read (tonsky's essay and Alabaster, BlueJ's scope colouring, Crockford's context colouring, Brooks's
semantic highlighting, Hillel Wayne, Algol's bold words). The looks: today; A the first draft's inks; B Alabaster
(strings, constants, comments, definitions only); C tints behind the runs (Alabaster BG); D type only (bold
keywords and definitions, grey italic comments); E block bands read off the indentation (BlueJ); F the hybrid
(ruled, D1); G F with E's bands.

What the pictures showed, the reason for F:
- **A dark ink barely reads on SWCanvas at dpr 1.** The code font's strokes are one pixel there, so an ink colours
  a few pixels of a glyph; the first draft's inks (each 5:1 or better against the pane) read as plain at a glance
  (its green string). At dpr 2 the strokes are two device pixels and the inks read.
- **Bold and a tint read at once at either density, and lighten no glyph.** Courier New Bold is crisp at 12 px.
- **Italic is jagged at dpr 1.**
- **A tint over Fizzygum's long prose comments, ragged at each line's end, is heavy**; one block per paragraph, as
  wide as its widest line, reads as a note.
- **The code pane's background is `panel` (#FAFAF8)**, not paper: a band in the panel's grey is invisible.
- **A member's editor shows a member WITHOUT its own name**: its text starts at `(args) ->`, the body indented as
  in its class. So a DEFINITION shows only where a member defines a local function, and in a script.

---

## 2. Why it is shaped this way

- A text draws a line as one `fillText` because, until now, a text had one ink. The selection is the one place
  that needed a second, and it draws its run on a plate, so it never had to match the line's own glyph positions.
- The picture is cached whole and keyed by everything it shows because SWCanvas text is expensive to draw and a
  text is repainted far more often than it changes.
- The look lives in `Theme` and is read at paint because a colour copied into a widget is serialized and pins the
  old look in every saved or duplicated widget (visual-design-system §6).
- The compiler is in the page because every class is compiled there; nothing but compiling has asked it to read
  text a person is still typing (`Widget.functionLiteralReading` and `Class._tokensOf` both catch its refusal and
  give up).

## 3. The argument

- **A scanner of one pattern, not the lexer and not a library.** The lexer blinks off for a fifth of typing
  (§1.7). CodeMirror's CoffeeScript mode is the same idea as this scanner at several times the size, written
  against a DOM editor, and a canned library in shipped code is against the house rule (runtime code is
  hand-written). The scanner here is 79 lines of code (110 with its comments), of which the pattern is ten, and its
  agreement with the lexer is a number anyone can re-run.
- **Kinds per slot.** The scanner answers one small integer per UTF-16 unit of the text, which is what a slot
  indexes. The wrap model already maps a line's characters to slots (§1.2), so a wrapped line needs no second
  scan and no token objects.
- **Runs at measured prefixes.** A run starts where the caret and the selection already say that character
  stands (`measureText` of the line's prefix), so glyphs, caret and selection keep one geometry.
- **Asked at paint, of the place.** Whether a text is code is a fact about where it stands, as its ink for a
  desktop icon's caption is (`inkForChildText`). Nothing is stored on the text, so nothing is saved, copied, or
  left behind when a text leaves a code area.
- **Why now.** The inspector became the place code is read and written (the browser arc), and the paint tools made
  editing a recipe a thing a non-developer does.

---

## 4. The design

### 4.1 The scanner (`src/CodeScanner.coffee`, core, class-side only)

The file beside this plan, `CodeScanner.sketch.coffee`, IS the design and the measured code; copy it whole. Its
shape:

- Six kinds, small integers: `PLAIN 0`, `COMMENT 1`, `STRING 2` (a regex too), `CONSTANT 3` (a number, and the
  words `true false yes no on off undefined null Infinity NaN`), `KEYWORD 4` (an arrow too), `DEFINITION 5`.
- `@kindsOf: (text)` answers a `Uint8Array`, one kind per UTF-16 unit. One global pattern (`@_TOKEN`), ten
  alternatives tried in order at each place: a block comment (`###` to its close or the text's end, never
  `####`); a line comment; a block string (`"""` or `'''`, to its close or the text's end); a plain string (to its
  close or its LINE's end: D3); a block regex; a regex; a number (hex, binary, octal, decimal, exponent); `@` with
  the member it names (plain: matched whole so that `@then` is never a keyword); a word; an arrow.
- `@_kindOf` reads which alternative matched. A word is a KEYWORD or a CONSTANT only where it stands as one
  (`@_kindOfWord`): not after one `.` or a `::` (a property; a range's or a splat's dots make none), not before a
  `:` (an object's key). A capitalised name is plain.
- Then ONE pass of a second pattern (`@_DEFINITION`, multi-line): a line whose first name is followed by `:` or `=`
  and a function's parameters, if any, and its arrow (`name: (a, b) ->`, `name = =>`, `@name: ->`) DEFINES that
  name, which becomes a DEFINITION where the first pass left it plain (`@_markDefinitions`): a line inside a
  comment or a string defines nothing.
- A `/` is the hard case, and it follows the compiler's own rule read off the text before it
  (`@_aRegexMayStartAt`): after nothing, an operator or an opener, a regex; after a name or a closer, only when a
  space parts them; after a number or a string, a division. A `/` that divides is passed alone and the text after
  it read afresh.
- In a double-quoted string each `#{…}` is left PLAIN, braces counted (`@_leaveInterpolationsPlain`).
- It keeps no state between calls and throws on no text.

Two notes for the copy:

1. The pattern's source strings hold `#` characters, and each line of the pattern ends in a real comment. Every
   gate that reads CoffeeScript through the compiler's lexer reads them right. Should a LINE-based reader of the
   build misread one, write the `#`s of the pattern as `\\x23` (the same regex) rather than reshape the pattern.
2. `@_TOKEN: new RegExp […]` is a class-level `new` of a native (precedents: `@ongoingTimeouts: new Set` in
   `ToolTipWdgt`, `@inFlightLoads: new Map` in `PartsRegistry`).

### 4.2 Drawing a line of code (core, `TextWdgt`)

A LOOK is a plain object the theme holds per kind (§4.3): `{tint}` (a `Color` filled behind the run) and/or
`{bold: true}`. A kind with no look is plain.

```coffee
  # THE RUNS OF ONE LOOK IN `line`, a wrapped line whose first character is slot `firstSlot`: each
  # {from, to, look}, columns of the line, `look` absent for a plain run. Adjacent characters of kinds
  # that share a look are one run. A query, of no text's state.
  @runsOf: (line, firstSlot, kinds, looks) ->
    runs = []
    from = 0
    while from < line.length
      look = looks[kinds[firstSlot + from]]
      to = from + 1
      to++ while to < line.length and looks[kinds[firstSlot + to]] is look
      runs.push {from, to, look}
      from = to
    runs
```

`_drawCodeLine (backBufferContext, line, x, boxTop, runs, note)` draws one wrapped line in two passes, each column
placed where my caret and my selection say it stands (`x + @measureText line.slice 0, column`: slotCoordinates'
rule):
1. **the tints**, each a fill over the whole line box (`boxTop`, `linePitch` tall), as far along it as
   `_tintSpanOf (run, line, x, note)` says: its run's columns, except the comment that opens a NOTE ROW (`note`
   given), which is its NOTE's block, from `codeNoteMargin` before the note's nearest first character to
   `codeNoteMargin` past its farthest last one, clipped to my width. (One method held both passes at first, and
   the complexity ceiling of 15 measured it at 16: where a tint reaches is the seam it splits along.)
2. **the glyphs**, all in my ink (`_textInk`): a plain run in one `fillText` at its first column, a bold run in my
   bold face (`StringWdgt.canvasFontOf @fontName, @fittingFontSize, true, @isItalic`), one `fillText` PER
   CHARACTER at that character's column, the context's font then put back. A blank run draws nothing.

A NOTE ROW is a row whose first character that is not a space is a comment; the note rows that follow one another
are ONE NOTE (`notesOf kinds`: per row, the note it stands in, `{left, right}` measured from the line's start,
else undefined), so a paragraph of comment lines, and a block comment's lines between blank ones, stand on one
block.

In `_createRefreshOrGetBackBuffer`, before the loop: `looks = @codeLooks()`; and where it answers some, `kinds =
CodeScanner.kindsOf @textPossiblyCroppedToFit` (the very string the reflow just wrapped, so slots agree) and
`notes = @notesOf kinds`. The loop becomes `for line, row in @wrappedLines` (its hand-kept counter `i` goes),
and where `@_drawTextLine …` is today:

```coffee
      if looks?
        @_drawCodeLine backBufferContext, line, x, lineTop + textVerticalPosition, (TextWdgt.runsOf line, @wrappedLineSlots[row], kinds, looks), notes[row]
      else
        @_drawTextLine backBufferContext, line, x, lineTop + inkOffset + textVerticalPosition
```

**A text that is not code takes today's line, the same
call with the same arguments**: its pixels cannot move. `runsOf` is class-side and pure so that a test reads a
line's runs without reading pixels.

`TextWdgt.createBufferCacheKey` becomes `super() + "-" + @softWrap + @_codeLooksKey()`: "" for a text that is not
code, else `-code`, each kind's look as its tint's `toString()` and a `b` where it is bold, joined by `;`, and the
note's margin. The kinds
need no place in the key: they are a function of the text, which is in it.

**If S1 says runs do not land where the whole line's glyphs did** (§5 U0.5), the order of remedies is in that
step; the design above is the one to build only on a green S1.

### 4.3 The looks (`Theme`)

PALETTE, after `@code` (each a new row of visual-design-system §2's table, "Use" column as written here):

```coffee
    @codeNote = Color.create 0xF6, 0xF1, 0xDE       # behind a comment in source code
    @codeStringTint = Color.create 0xE2, 0xF0, 0xDC  # behind a string or a regex in source code
    @codeConstantTint = Color.create 0xEE, 0xE2, 0xF4  # behind a number or a constant word in source code
```

ROLES, after `@codeText`:

```coffee
    # the LOOKS OF SOURCE CODE (a code area that shows CoffeeScript: TextWdgt.codeLooks), one per kind
    # CodeScanner tells: a tint filled behind the kind's characters, or the bold face; a kind with none
    # (plain) is drawn as any text is. Every glyph keeps the code's own ink, codeText.
    @codeLooks = []
    @codeLooks[CodeScanner.COMMENT] = tint: @codeNote
    @codeLooks[CodeScanner.STRING] = tint: @codeStringTint
    @codeLooks[CodeScanner.CONSTANT] = tint: @codeConstantTint
    @codeLooks[CodeScanner.KEYWORD] = bold: true
    @codeLooks[CodeScanner.DEFINITION] = bold: true
    # how far a comment's note block reaches past its text, on each side
    @codeNoteMargin = 4
```

The code ink (`#3A3A36`) on each tint is above 10:1, so the tints cost no legibility; that is the reason for them
(§1.8). The tints are pale greens, purples and yellows, so none reads as the accent's "selected".

### 4.4 Which texts are code (the seam shared with "Find in code")

```coffee
  # (CodeAreaWdgt)
  # a text standing in me stands in a code area (TextWdgt._codeAreaIStandIn)
  holdsCode: -> true
  # ... and my text is CoffeeScript, shown in its looks (TextWdgt.codeLooks); the error log's is not
  showsCoffeeScript: -> true

  # (ErrorsLogViewerWdgt)
  showsCoffeeScript: -> false

  # (MemberEditorWdgt: D5) as my memberRef says: a member's code in its looks, a class's comment plain
  showsCoffeeScript: -> @memberRef.showsCoffeeScript()

  # (MemberRef: showsCoffeeScript: -> true; ClassCommentRef: showsCoffeeScript: -> false, each under
  # its class's `#: testing`)

  # (TextWdgt)
  # THE CODE AREA I STAND IN: the nearest container of mine that says it holds code (holdsCode, asked
  # through ?()), or none. Asked of the place, never kept: _codeReceiver's shape.
  _codeAreaIStandIn: ->
    container = @parent
    while container?
      return container  if container.holdsCode?()
      container = container.parent
    undefined

  # THE LOOKS MY CODE IS DRAWN IN, by the scanner's kind (Theme.codeLooks), while I stand in a code
  # area that shows CoffeeScript; none for any other text, which paints as it always has.
  codeLooks: ->
    WorldWdgt.theme.codeLooks  if @_codeAreaIStandIn()?.showsCoffeeScript()
```

Two questions, not one: "Find in code" counts the error log's text as code (its names are worth finding), while
its text is no CoffeeScript to show in looks. So `holdsCode` says a container is a code area, and
`showsCoffeeScript` says whether the code area's text is CoffeeScript.

**The two orders.** "Find in code" adds `CodeAreaWdgt.holdsCode` and a `TextWdgt._standsInACodeArea` that climbs
for it.

- *That plan has NOT landed* (grep `holdsCode` in `src/`: nothing): add everything above. Its executor will then
  find `_codeAreaIStandIn` and must write `_standsInACodeArea` as `@_codeAreaIStandIn()?` (a note in that plan's
  §4.4 says so).
- *It HAS landed*: `holdsCode` exists; turn its `_standsInACodeArea` climb into `_codeAreaIStandIn` (it answers
  the container) and make `_standsInACodeArea: -> @_codeAreaIStandIn()?`. One climb, two questions.

### 4.5 What does not change, and why each is safe

| Thing | Why |
|---|---|
| Wrapping, caret, hit test, selection geometry | They read the text and the font it measures in; neither changes. A bold glyph is placed at its measured column (§4.2), whatever the bold face's advance |
| The selection's look | It paints its plate and its own ink over the line (§1.3): a selected run shows no look, a selected bold run its regular glyphs on the plate |
| What a save or a copy keeps | Nothing is stored on the text; `Theme` is never saved |
| Every text outside a code area | `codeLooks()` answers none: today's call (§4.2) |
| A `lean` build | `ScriptWdgt` and the scanner are core; a script shows its looks there too |
| `index.html` (the browser's canvas) | The same code path; no reference picture exists for it, so U3.5 LOOKS at it |

### 4.6 The members this adds

`CodeScanner` (new class): `PLAIN … DEFINITION`, `_TOKEN`, `_KEYWORD`, `_CONSTANT_WORD`, `_WORD_BEFORE_A_REGEX`,
`_DEFINITION`, `kindsOf`, `_kindOf`, `_kindOfWord`, `_aRegexMayStartAt`, `_leaveInterpolationsPlain`,
`_markDefinitions`. `TextWdgt`: `runsOf` (class side), `_drawCodeLine`, `_tintSpanOf`, `notesOf`, `codeLooks`,
`_codeLooksKey`, `_codeAreaIStandIn`. `CodeAreaWdgt`: `holdsCode`, `showsCoffeeScript`. `ErrorsLogViewerWdgt`,
`MemberEditorWdgt`, `MemberRef`, `ClassCommentRef`: `showsCoffeeScript`. `Theme`: three palette colours,
`codeLooks`, `codeNoteMargin`.

Every new method goes under a `#:` category of its class (`docs/architecture/method-categories.md`): the text's
under `#: drawing`; `CodeScanner` is a new class, so read that doc for whether a new class is born marked.

---

## 5. Units

### U0. Preflight and the two spikes (no source edit)

1. `fg status`. The tree is free; both repos clean or holding only what the owner says is theirs.
2. **Move this file** to `Fizzygum/docs/plans/code-in-colours-plan.md` (DONE 2026-12-06), its companions staying
   in `.scratch/`, and a section in `docs/BACKLOG.md` headed by the plan (`docs/README.md` rules 2 and 5).
3. **Re-verify §1** by grepping each quoted symbol: `_createRefreshOrGetBackBuffer`, `_drawTextLine`,
   `createBufferCacheKey`, `wrappedLineSlots`, `eliminateInvisibleCharacter`, `drawSelection`, `slotCoordinates`,
   `_textInk`, `_newCodeArea`, `codeText`, `fonts.code`, `cacheForTextMeasurements`, and whether `holdsCode`
   exists (§4.4's two orders). If one moved or changed meaning, re-read its method and correct the plan first.
4. **Baseline**: `fg presuite > /tmp/fg-presuite-run.log 2>&1` in the background; green before anything changes.
   Then `node compare-scanner-with-lexer.js` in the companions' folder: the numbers of §1.7, or an explanation of
   each that moved (the tree has grown since).
5. **Spike S1: do runs land where the whole line's glyphs did?** `node make-standins.js`, then from
   `Fizzygum-tests/`:

   ```
   node scripts/run-all-headless.js --prelude=/abs/…/standin-one-ink.js
   node scripts/run-all-headless.js --prelude=/abs/…/standin-one-ink.js --dpr=2
   node scripts/run-all-headless.js --prelude=/abs/…/standin-one-ink.js --pointer=finger
   node scripts/run-all-headless.js --prelude=/abs/…/standin-one-ink.js --browser=webkit
   ```
   Under it every code area's lines are drawn in runs, split where the kinds change, all in the text's own ink.
   First prove the stand-in is live: `node scripts/run-macro-test-headless.js
   SystemTest_macroInspectorCodePaneRunsAgainstItsSubject --prelude=…` prints `SYNTAX_COLOURS_STANDIN installed:
   one-ink` (it logs once; if a runner hides log lines, change the stand-in's `console.log` to a thrown-away
   `console.error` for that one check). A stand-in that did not install proves nothing.
   - **All four green**: runs land on the whole line's pixels, at both densities and both engines. §4.2 stands.
   - **Failures**: look at one with `fg diffpage <test>`. A shift of a run by one pixel is the placement
     hypothesis failing. Try, in this order, each as a one-line change of the stand-in and the same four runs:
     (a) start a run at `measureText(line.slice 0, from + 1) - measureText(line[from])` (the pen position the
     whole line reaches: §1.5); (b) draw the WHOLE line once per ink present, clipped to that ink's runs
     (`clipToRectangle` at the runs' measured edges), so every glyph is placed by the same call as today. The
     first that is green is the design; rewrite §4.2 for it. If neither is green after these two, STOP and report
     what the pictures show (protocol 7).
6. **Spike S2: the predicted set.** One suite run at dpr 1, mouse, under the prototype's F look as the stand-in:
   `proto/highlight-prelude.js` with `window.__SYNTAX_STYLE = 'hybrid'` set first (`proto/standin-f.js`, which
   is that one line followed by the prelude; it logs `SYNTAX_PROTO installed`). Every test that fails pictures a
   code box; write the list into this plan (a "Predicted recapture set" section). A failing test that pictures NO
   code box is a finding to explain before U1. U2.4 compares the build against this one run (the presuite's own
   suite run is dpr 1, mouse); the other densities and the finger are the recapture's completeness gate's to
   find (U4). The prototype's kinds are the first draft's plus four read after them, so a test whose code box
   shows only a kind the two readers tell apart (a capitalised name) may sit in one set and not the other: such a
   test is explained, not forced.
7. **The review page, and the owner's ruling: DONE 2026-12-06** by the prototype (§1.8; `proto/review/index.html`)
   and recorded in the decision table. The pictures of the build itself (the churn) are shown to the owner before
   U4 recaptures them (U2.6).

### U0's results (2026-12-06)

- **Baseline**: `fg presuite` green (571 tests; paint audit and the dpr 2 rider green).
- **Scanner**: §1.7's numbers, re-measured for the kinds of §4.1.
- **S1, all four green**: dpr 1 (571 tests), dpr 2 (571), finger (555 played), webkit (571), each with the
  one-ink stand-in proven live first. A line drawn in runs, each begun at its measured prefix, lands on the whole
  line's pixels: §4.2 stands as written, no remedy needed.
- **S2, the predicted recapture set** (dpr 1, mouse, the F stand-in proven live first): **19 tests**, every one a
  `SCREENSHOT_MISMATCH` and every one picturing a code box (an inspector's member editor, a script, the console):

  - `SystemTest_macroAddEditSaveRenameRemoveProperty`
  - `SystemTest_macroAnalogClockInspectEdit`
  - `SystemTest_macroCodeBrowserCategoryVerbs`
  - `SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod`
  - `SystemTest_macroDuplicateComplexWidgetPaintsCleanly`
  - `SystemTest_macroDuplicatedInspectorDrivesCopiedTargetOnly`
  - `SystemTest_macroDuplicatedInspectorsCloseIndependently`
  - `SystemTest_macroInspectorBodyStandsBelowItsLists`
  - `SystemTest_macroInspectorCodePaneRunsAgainstItsSubject`
  - `SystemTest_macroInspectorDoorOpensOnAMember`
  - `SystemTest_macroInspectorGreyedVerbsSayWhy`
  - `SystemTest_macroInspectorOpensAThingInANewInspector`
  - `SystemTest_macroInspectorRejectsDrops`
  - `SystemTest_macroInspectorResizingOKEvenWhenTakenApart`
  - `SystemTest_macroInspectorShowsAValueAsCode`
  - `SystemTest_macroInspectorWorkAreaEvaluatesCoffeeScript`
  - `SystemTest_macroMultilineTextInputScrollsWell`
  - `SystemTest_macroNakedInspectorRendersResizesAndEdits`
  - `SystemTest_macroPickingUpPartsFromInspector`

  The build may differ from it in one direction by design: the stand-in tints a class's comment, which D5 shows
  plain.

### U1. The scanner and its test (no pixel changes)

U1's green (step 2) is the proof that a text outside a code area is untouched. The owner's standing preference for a
long arc is to run straight through to ONE review at its end, so U1 is verified here and lands with U2 to U4 as one
landing (the commit messages proposed at U5).

1. `src/CodeScanner.coffee`: the sketch, with any ruling of D3 applied (the alternative is the pattern's fourth
   line without its two `\\n` exclusions and its `(?=\\n)` end).
2. A method no one calls fails the dead-method gate, and nothing calls the scanner until the text draws with it.
   So U1 lands the scanner WITH its caller, switched off: do U2.1 and U2.2 in this same build, with
   `CodeAreaWdgt.showsCoffeeScript` answering `false` and NO override on `ErrorsLogViewerWdgt` yet (an override
   that says what its base says is a finding). Every code text then takes today's line: `fg presuite` must be
   green with no picture moved by a look. That green is the proof that the else branch of §4.2 is today's call.
   One picture moves by the new CLASS, as measured on 2026-12-06: the code browser's list of the core package's
   classes holds one more (`CodeScanner`), so `SystemTest_macroCodeBrowserWalksPackageClassCategoryMethod`'s
   image_1 shows its chosen row, `Point`, scrolled 16 px lower. That test is in U0's 19 already, recaptured once
   at U4 for both reasons; any other failure at U1 is a finding.
3. **Test `SystemTest_macroCodeScannerReadsCoffeeScript`** (no picture; 142 tests of the suite assert without
   one). Use the `/author-macro-test` skill of `Fizzygum-tests`. The expected kinds are written BY HAND in the
   test, one letter per character, before any run, for a corpus that holds each rule once:
   a line comment after code; a block comment, closed and open; `####` (a line comment); each quote, closed and
   open, the open one ending at its line; a block string open to the text's end; `"a #{b} c"` and a nested
   `#{ {} }`; a regex after `=`, after a spaced name (`s.replace /x/g`), a division after a name (`a / b`, `a/b`)
   and after a number; a block regex; `0x1F`, `1.5e3`, `1..5` (two numbers), `Infinity`; `true`, `undefined`,
   `no`, and `true` as a key (`true: 1`, plain); a keyword, the same word as a property (`p.then`), as a key
   (`if: 1`), inside a name (`notify`); `@`, `@then` (plain); `Point` (plain); `->` and `=>`; definitions:
   `name: (a, b) ->`, `name = =>`, `@name: ->`, and `name: 1` and `f (a) -> 1` (neither defines), a definition's
   words inside a comment and inside a block string (neither defines); the empty text; a text of one open quote.
   Also assert `kindsOf(t).length is t.length` for a text holding an emoji (two units).
   One plant per rule (a prelude under `.scratch/syntax-colours/plants/`, run with `run-macro-test-headless.js
   <name> --prelude=`): each replaces `CodeScanner.kindsOf` or one helper with a version that breaks exactly one
   line of the corpus, and must fail that assertion and no other.
4. `node compare-scanner-with-lexer.js --scanner=<abs>/Fizzygum/src/CodeScanner.coffee`: the same numbers as the
   sketch's (§1.7). This is the scanner's standing measurement; say in `CodeScanner`'s header where the script is.
5. Gates likely to speak: **method categories**, **cognitive complexity** (each function is under 15 by reading;
   the gate measures), the **comment** stinks, **dead methods** (step 2), **call separation**. `fg presuite`,
   then the follower proof for the new test on both pointers (`node scripts/run-sequence-headless.js
   SystemTest_macroCodeScannerReadsCoffeeScript SystemTest_macroAnalogClockInspectEdit`, zero `WORLD_INVENTORY_`
   lines).

### U2. The looks (the suite goes red here, by design, until U4)

1. `src/Theme.coffee`: §4.3 at the ruled values. The `raw-chrome-color` stink allows literals in `Theme`.
   (Landed with U1, per U1.2.)
2. `src/basic-widgets/TextWdgt.coffee`: §4.2; `src/CodeAreaWdgt.coffee`: §4.4, in the order that applies.
   (Landed with U1, switched off, per U1.2.)
3. Flip `CodeAreaWdgt.showsCoffeeScript` to `true` and add the overrides of `ErrorsLogViewerWdgt` and
   `MemberEditorWdgt` (D2, D5) with `showsCoffeeScript` on the two references. `fg build`, then on the built
   `worldWithSystemTestHarness.html` (a probe under `.scratch/`, its pictures LOOKED at): a script window with a
   few lines of every kind; an open quote typed, only that line changing; closed; a selection across looks; "Soft
   wrap" on and the window narrowed.
4. `fg presuite`. **The failing set must be S2's predicted set, test for test.** A test in one list and not the
   other is investigated before going on: the stand-in and the build differ somewhere, and the difference is
   information.
5. **Time it.** On the harness page, a script of 300 lines: `performance.now()` around
   `text._createRefreshOrGetBackBuffer()` after changing one character (so the key misses), 20 times, before
   (stash nothing: use U1's commit in a `git worktree` build, or the `showsCoffeeScript: false` build) and after.
   Report both medians. Runs measure a prefix each through a cache of 1000 entries (§1.4), which a text of
   several hundred lines overflows at every rebuild. If the median more than doubles, the remedy is to keep each
   line's run starts beside its runs, keyed by the line's text, on the world's wrapping cache entry for that
   line; ask the owner before building it, with the two numbers.

#### U2's results (2026-12-06)

- **3, looked at** (`Fizzygum-tests/.scratch/syntax-colours/probe-u2.js`, its pictures in `u2-probe/`, dpr 1 and
  2, on `index-sw.html`): the sample's two comment lines stand on one note block, a trailing comment on its own
  columns, `12` and `0` on the constant tint, `"hi "` on the string tint, `greet`, `return`, `if` and `and` bold;
  an open quote's string runs to its line's end and no further; a selection's plate and paper ink cover the looks
  under it, the rest of the line keeping them; soft wrap carries a line's looks onto its next row. A member editor
  on `TextWdgt::_drawCodeLine` stands its five comment lines on one note, `columnX` (a function it defines) bold and
  `pitch` (a value) plain; the error log holding the same text draws plain. No console error.
- **An arrow barely reads bold at dpr 1**, measured glyph by glyph on SWCanvas: at 12 px the bold atlas draws `-`
  exactly as the regular face does and `>` with a few pixels more, so `->` in bold is the regular hyphen beside a
  slightly heavier `>`. Its run is bold (`runsOf` answers it so); the face is the limit, and the prototype the owner
  ruled on drew it the same way. At dpr 2 the arrow reads bold.
- **5, timed** (the same probe, the harness's code path on `index-sw.html`): a 300-line script (`TextWdgt`'s first
  300 lines, 15,487 characters), its back buffer rebuilt 15 times with the buffer cache emptied before each:
  median **71.5 ms with the looks, 69.9 ms without** (the same text, its code area answering
  `showsCoffeeScript` false); `CodeScanner.kindsOf` on it, median 0.1 ms. Far from double: no cache is built.
  A probe reading, not a benchmark-session claim.

### U3. The picture tests

Use the `/author-macro-test` skill. Neither test may declare `pointerKinds`: both must replay under a finger.

**Test A, `SystemTest_macroCodeShowsItsLooks`.** A script window whose text holds each kind, a two-line comment
paragraph among them. Assert by what the page holds, then one picture per state:

1. `text.codeLooks()` is the theme's list, and `TextWdgt.runsOf` of a code line, with the text's own
   `wrappedLineSlots[row]` and `CodeScanner.kindsOf text.textPossiblyCroppedToFit`, is the list of runs written
   in the test by hand (columns and kind names); `text.notesOf(kinds)` gives the comment paragraph's two rows
   ONE note, a code row none;
2. `text.createBufferCacheKey()` holds each tint's `toString()`;
3. the same text in a plain `TextWdgt` on the desktop and in the error log: `codeLooks()` answers none, and the
   picture shows no look;
4. typed by the keyboard verbs, one character at a time: an open `"` at a line's end, then a picture (that line's
   tail on the string tint, the line below unchanged); the closing quote, then a picture;
5. a selection across three looks: the plate and paper ink over it; cleared, the looks are back;
6. "Soft wrap" on and the window narrowed until a string wraps: the string's tint continues on the next row.

**Test B, `SystemTest_macroInspectorShowsAMembersCodeInItsLooks`.** A member editor on a method of a class of the
test's own (as `SystemTest_macroInspectorFindsByName` makes its `FindProbeWdgt`), whose body defines a local
function and holds a comment paragraph: one picture; then the class's comment view (D5): `codeLooks()` answers
none there, one picture.

**Plants, one per rule, re-run on the FINAL build**: `codeLooks` answering the list for every text (rule 3);
answering none in a code area (1); `runsOf` answering one run per line (1); `notesOf` making each row its own
note (1); `_drawCodeLine` drawing no tint (the pictures); a bold run drawn in the regular face (the pictures); a
run begun one pixel right (the pictures); the key without the looks (2); the scanner handed `@text` of another
length than the wrapped string (6); `ClassCommentRef.showsCoffeeScript` answering true (B). Each must fail its own
assertion and no other. Then the follower proof for both tests on both pointers.

5. **Look at `index.html`** (the browser's canvas, no reference exists): the same script by hand, at the desk.
   Colours present, no run visibly displaced. Say in the close report that this was looked at, not measured.

#### U3's results (2026-12-06)

- **Both tests pass** at dpr 1 and 2, mouse and finger (their references captured and verified, every picture
  looked at) and under WebKit once. Test A's plain text is a `SimpleTextWdgt` in the code font, sized to the
  sample (a bare `TextWdgt` crops to its default box and shows nothing to compare); both its windows are 300 tall,
  so every line of the sample shows. Test B's expected text was first written with the body at two spaces: a
  member editor shows a method's head from its parameters on and its body at the class's own indentation, four
  spaces (as every class member shows today), and its runs were counted again from that text.
- **Plants** (`.scratch/syntax-colours/plants/looks-*.js`, `run-looks-plants.js`), each run against both tests on
  the U2 build: `runs-one-per-line` fails every runs assertion of both; `notes-each-row` (each comment row its own
  note, as wide as its own text) the two notes assertions; `looks-everywhere` the three "no looks here" assertions
  (the desktop's text, the error log, the class's comment); `looks-nowhere` "drawn in the theme's looks" in both,
  and the key's (a key names the looks it has, so no looks, no names); `comment-as-code` Test B's comment assertion
  and its picture alone; `key-without-looks` Test A's key assertion AND all five of its pictures: the script's
  buffer is then the error log's plain one, cached under the same key, which is what the key's looks are there to
  prevent; `no-tint`, `bold-regular` and `bold-one-pixel-right` the pictures alone, as written. The plant "the
  scanner handed `@text`" is not built: a code area's text is never cropped (its box fits its text), has no
  display case and no password mask, so `@text` and the wrapped string are one string there, and no plant of
  that line can bite.
- **Followers**: `SystemTest_macroAnalogClockInspectEdit` is in the churn set (its picture of the member editor
  moves), so it fails after either test for its own pictures, with no `WORLD_INVENTORY_` line; the proof is made
  with `SystemTest_macroBareButtonFloatDragsWithoutTriggering` instead, clean after both tests under both pointers.
- **Two queries are public**, `codeLooks` and `notesOf` (this plan first named them `_codeLooks` and `_notesOf`):
  both tests read them, and the layering gate's rule D (`D_MACRO_PRIVATE_CALL`: a macro drives the world through
  input and reads it through public queries) refused the private names at the first build after the tests
  existed. Both are queries of no side effect, as `runsOf` beside them is; `_codeLooksKey`, read by no test,
  stays private.
- **5, looked at on `index.html`** (`probe-u2.js --page=index.html`, pictures in `u2-probe-native/`): every tint
  stands on its columns at dpr 1 and 2. **NOTHING IS BOLD on this Mac's native canvas.** Measured
  (`probe-native-bold.js`): the code font's stack resolves there to Andale Mono (Consolas, Lucida Console, DejaVu
  Sans Mono and the rest are not installed: each alone falls back to the default sans), which has no bold face,
  and Chrome's synthesised bold adds 6% of ink (Courier New's bold adds 133%, and Menlo, on every Mac and not in
  the stack, has a real one). SWCanvas, where every reference is taken and the owner works, draws its own Courier
  bold atlas and is not affected. **Owner question**: production is native, so on a Mac look F shows its tints
  and no weight. Leave it (Windows' Consolas and Linux's DejaVu have bold faces), or put a family with a bold face
  first for Macs (Menlo before Andale Mono: every native code text on a Mac changes face), or another remedy.

### U4. Recapture, once

1. `fg build`, then `fg recapture --auto --dprs=1,2`, then `fg recapture --auto --pointer=finger --dprs=1,2`.
   Each must end `✅ RECAPTURE COMPLETE`; a test it files as needs-a-fix or UNSTABLE is investigated, never
   recaptured by hand.
2. The recaptured set equals S2's predicted set plus the two new tests. `fg diffpage` over a sample of at least
   one test per kind of code box, and every test whose picture moved outside a code box (there should be none).
3. `node scripts/derive-inspector-churn-set.js --check`: the new `TextWdgt` and `CodeAreaWdgt` members show in
   inspector member lists pictured with Inherited on; those pictures are in the recapture already, and the churn
   set is re-derived only if the check says so.

#### U4's results (2026-12-06)

- The owner looked at the review (the diff page of the 19 at dpr 1 and 2, and a page of crops, the new tests and the
  questions) and said go. The recapture named the 19, never `--auto`, so a test failing outside them would have read
  INCOMPLETE rather than been recaptured unseen: mouse then finger, dpr 1 and 2, each `✅ RECAPTURE COMPLETE` (the full
  suite green at both densities after it).
- **What was recorded is what was reviewed**: the build changed after the review (two headers' comments, the public
  queries of U3), so each new mouse reference was matched by its raw-pixel hash to the render the review showed: 74 of
  74 identical. Of the finger references, 78 are identical to their mouse twins; the other 10 are the finger's own
  pictures (8 changed, 2 not), each looked at before and after: the looks alone (an arrow bold, a note under a
  selection, a string's and the numbers' tints).
- `derive-inspector-churn-set.js --check`: neither new test renders a member list a framework member reaches (neither
  is among its differences; Test B's list is its own class's, made after the plant). The comparison itself ends
  INVALID, as filed in BACKLOG (the ⛔ line on `macroEditCodeRowOpensTheToolsFirstMember`), and the file is 6 tests
  behind and 1 ahead of the measured set, every one of them born after the file was last derived (2026-11-26): drift
  of earlier arcs, left for that line's ruling; this arc changes nothing in the file.

### U5. Docs, gauntlet, close

1. Docs, present tense: `CodeScanner`'s header (what it reads, that it never refuses, where its measurement is);
   `TextWdgt`'s header and the comments of §4.2; `CodeAreaWdgt`'s header; `Theme`'s code roles;
   `docs/architecture/visual-design-system.md` §2 (three palette rows, §4.3's), and a paragraph where it describes the
   code pane (grep "code pane" in §5) saying which kinds take which role and that accent and danger are not
   code inks; the limits of §9 as `docs/BACKLOG.md` lines.
2. `fg homepage` (the production tree boots and round-trips), then `fg gauntlet > /tmp/fg-gauntlet-run.log 2>&1`
   in the background. All legs green; a "load-flake" warning is reported as one.
3. Use the `close-arc` skill: the end-of-arc review, the plan `git mv`'d to `docs/archive/` with its status stamp
   and its `archive/INDEX.md` line, the commit messages proposed, and the wait for the owner's word.

#### U5's results (2026-12-06)

- Docs as step 1 names them; the limits of §9 are eight BACKLOG lines under this plan, the native Mac's missing bold
  among them as the owner's to rule.
- `fg homepage` OK. `fg gauntlet`: 20 of 20 legs green in 3649 s. Three passed on their serial retry, each killed by
  its alarm in its wave with no failure counted: `selftests` (the parts-snapshot proof at 600 s; alone, 27 self-tests
  in 503 s), `settle` (at 543 of 574 tests, 900 s; alone, 493 s) and `refs` (600 s; alone, 62 s). The pre-flight read
  load at or above the cores, and Spotlight was still indexing at the end: load flakes, not findings.
- **The owner's rulings at the close**, on the end-of-arc review: Menlo first in `StringWdgt.monoFontStack`, so a Mac's
  native canvas draws the looks' bold (Andale Mono, which the stack reached first before, has no bold face; SWCanvas
  maps the stack by substring, `mapFontStackToSWCanvasFamily`, so its order changes no SWCanvas pixel); the rest as
  recommended: a class's comment stays plain (D5), the note keeps ONE 4 px margin on both sides (the prototype drew
  6 on the right), and the lexer measurement is tracked.
- **The measurement, tracked**: `buildSystem/census-code-scanner.js`, an advisory census (`lint-and-static-checks.md`
  §3c) reading the shipped scanner, gives §1.7's tree numbers on today's tree (132 characters, 0.0025%; 5,841
  plain-quoted strings, none spanning a line). Its half-typed sample is whole members, named, never line ranges, and
  that corrects §1.7's 25.8%: the sample's `CodeAreaWdgt` range began inside a method body, its later lines indented
  less than its first, and the lexer refused every prefix reaching one ("missing indentation", 616 of that range's
  1,279). Over whole members the lexer refuses 4.7% (0.6% to 16.1% by member, almost all inside an open quote or
  bracket), the scanner none; `CodeScanner`'s header says so.
- **Verified after the rulings** (src changed in two places only, the mono stack and `CodeScanner`'s header comment):
  `fg presuite` OK (the build's every gate with the census in the tree; 574 tests at dpr 1, failed 0, so no picture
  shows the stack; the paint audit and the dpr 2 rider green), `fg apps` OK, `fg homepage` OK. On the native page the
  stack now resolves to Menlo and a bold run draws 1.44 times the ink of a regular one (1.06 under Andale Mono), and
  the probe's renders, looked at before and after, show the keywords bold at dpr 1. The gauntlet above was not
  re-run for a change no SWCanvas pixel can see.

---

## 6. Central risks and predicted side effects

1. **Run placement** (§0.3, 4). Measured by S1 before any source is written, with two remedies in order.
2. **A large recapture.** Every picture of a code box moves, at two densities and two pointers. It is the look
   changing, which is the point; S2 predicts the set, U2.4 checks the build against the prediction, and U4 does it
   once. The look is ruled BEFORE it (§1.8), so it is not done twice.
3. **Cost on long texts** (U2.5). A member is tens of lines and unaffected; a long script measures a prefix per
   run. Measured, with the remedy named and the owner asked.
4. **Texts that are not quite code.** A member's printed form (a widget-valued field) and a class's comment go
   through the scanner as any text does; a class's comment is shown plain (D5).
5. **The pattern's `#`s and line-based readers** (§4.1 note 1).
6. **A regex the rule misreads** colours one line wrongly and no more: every alternative but the block ones ends
   at its line.
7. **A bold atlas loaded on demand.** The first bold glyph of a world paints a placeholder until its atlas
   arrives; the text-settle gate waits that out (§1.5). A test whose picture is the first to show bold code is
   where a settle gap would surface.
8. **`Theme` names `CodeScanner`'s kinds in its constructor**: a method body, run after every class is defined, so
   no load-order edge is needed (`Fizzygum/CLAUDE.md`, "No imports").

## 7. Verification protocol

| When | Command | Passes when |
|---|---|---|
| before any edit | `fg presuite`; `node compare-scanner-with-lexer.js` | green; §1.7's numbers |
| S1 | four suite runs under `standin-one-ink.js` | all green, the stand-in proven live |
| S2 | one dpr 1 suite run under `standin-f.js` | the failing set written down, each a code box |
| U1 | `fg presuite` | green but the one class-list picture (U1.2), no picture moved by a look |
| each new test | `run-macro-test-headless.js <name>` at dpr 1 and 2, mouse and finger; `--browser=webkit` once | TEST PASSED |
| each rule | the same with `--prelude=<its plant>` | THAT assertion fails, and only it |
| each new test | `run-sequence-headless.js <new> <any>` on both pointers | no `WORLD_INVENTORY_` line |
| U2 | `fg presuite` | fails exactly S2's set |
| U4 | `fg recapture --auto --dprs=1,2`, then with `--pointer=finger` | `✅ RECAPTURE COMPLETE`, twice |
| production tree | `fg homepage` | green |
| the commit point | `fg gauntlet` | every leg green |

Long runs go in the background with a log; never pipe a gating `fg` call through `tail` or `grep`.

## 8. Rejected alternatives (do not re-attempt blind)

1. **The compiler's lexer as the reader.** Refuses 25.8% of half-typed states (§1.7); the looks would vanish while
   a quote is open. A fallback to the scanner on refusal means two readers that draw a line differently.
2. **CodeMirror, or any editor library.** They draw into the DOM and cannot paint this canvas; their tokenizers
   alone are a canned library in shipped code.
3. **An ink per kind (the first draft, look A of §1.8).** On SWCanvas at dpr 1 the code font's strokes are one
   pixel, so an ink colours a few pixels of a glyph and reads as plain at a glance.
4. **Italic by kind (look D's comments).** Jagged at dpr 1, and the slanted face's glyphs lean out of their cells.
5. **Bold laid out by its own advances.** The bold face may advance otherwise on the browser's canvas, which would
   move wrapping, caret and selection geometry; each bold glyph is placed at its measured column instead (§0.3).
6. **A tint behind a comment's own columns only.** Over long prose comments, ragged at every line's end, it is
   heavy; one note block per paragraph reads as a note (§1.8).
7. **Block bands read off the indentation (looks E and G).** Shown and not chosen: filed (§9.1).
8. **Drawing the line in one ink, then tokens over it.** On an anti-aliased canvas the first ink fringes every
   redrawn glyph.
9. **A field on the text saying it is code.** It would be saved and copied, and would stay true for a text taken
   out of its code area. The place answers (§4.4).
10. **Advancing by each run's own width** (`x += measureText run`). Loses a pair's kerning at every boundary and
   accumulates along the line, parting glyphs from the caret, which stands by prefixes.
11. **Looks by the font role** (every `fonts.code` text). A patch node's formula and regex boxes are mono and not
   CoffeeScript.
12. **Scanning only the visible lines.** The picture is of the whole text; and a block string opened above the
   view decides the lines in it.

## 9. Limits, each to be filed as a `docs/BACKLOG.md` line under this plan when it closes

1. **Block bands** (the prototype's looks E and G): a pale band per indentation block, BlueJ's scope colouring,
   shown to the owner and left out of F; its prelude is in `proto/`.
2. **Code inside a string's `#{…}` is plain** (126 characters of the tree, §1.7). Drawing it as code needs the
   scanner to re-enter itself with the string's own quote in mind.
3. **A variable named like a keyword** is bold as one (`own`, twice in the tree).
4. **A plain string that spans lines** (legal CoffeeScript, absent from the tree) is tinted on its first line only
   (D3).
5. **A definition is found by its line's shape only**: `name: (args) ->` and `name = ->`; a function defined any
   other way (`f = do -> ->`, a method in an object literal written over several lines before its arrow) is
   plain.
6. **Only CoffeeScript, only code areas.** A document's code paragraphs and a patch node's boxes stay plain.
7. **No italic, no switch** (D4), and no second set of looks (a dark look would be a second `Theme`, which does not exist).

## 10. References

- `Fizzygum/docs/architecture/visual-design-system.md` (§1 where the look is decided, §2 the palette, §4.8 colour
  use, §6 how a surface picks its look); `lint-and-static-checks.md` (every gate, §3b on answering a finding);
  `method-categories.md`; `widget-authoring-guidelines.md`.
- `Fizzygum-tests/DETERMINISM.md` before debugging any picture that differs between runs.
- Source to read before editing: `src/basic-widgets/TextWdgt.coffee` (its header, `_createRefreshOrGetBackBuffer`),
  `src/basic-widgets/StringWdgt.coffee` (`createBufferCacheKey`, `_drawTextLine`, `_textInk`, `drawSelection`,
  `slotCoordinates`, `measureText`), `src/CodeAreaWdgt.coffee`, `src/Theme.coffee` (its header and the code roles),
  `src/TextSlots.coffee` (the form of a class-side-only helper class).
- Tests to read before writing any: `SystemTest_macroTextRunRowsReflectSelection` (a selection made by gesture),
  `SystemTest_macroInspectorCodePaneRunsAgainstItsSubject` (reaching a member editor's text),
  `SystemTest_macroInspectorFindsByName` (a class of the test's own).
- Skills in `Fizzygum-all/.claude/skills/`: `execute-plan-tier`, `monitor-long-op`, `close-arc`; in
  `Fizzygum-tests/.claude/skills/`: `author-macro-test`.

---

## Start prompt (paste into a fresh session)

```
Resume the plan "Code in colours" cold. It is at Fizzygum/docs/plans/code-in-colours-plan.md; its companion
files stay in Fizzygum-tests/.scratch/syntax-colours/. U0 is done and the look is ruled (its decision table).

1. Read Fizzygum-all/CLAUDE.md, Fizzygum/CLAUDE.md, Fizzygum-tests/CLAUDE.md, then the WHOLE plan.
2. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. If any verdict is RUNNING, or either repo is dirty with
   work that is not yours, STOP and ask me whether the tree is free: another session may hold it.
3. Follow the plan's §0.5 protocol exactly, from the first unit its STATUS line does not name as done.
4. U1 to U4 are one landing: before U4's recapture, show me the churn pictures and wait; then U5.
5. Never commit or push without showing me the summary and the message and waiting.
6. Give an ETA up front for each long run and a status line about every five minutes while one runs.
```
