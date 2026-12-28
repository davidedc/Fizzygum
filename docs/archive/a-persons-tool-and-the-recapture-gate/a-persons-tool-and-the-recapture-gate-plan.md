# A person's own tool shown small and named, and a recapture gate that excuses nothing

> **ARCHIVED 2026-12-28 — CLOSED, COMPLETE, on one green gauntlet, 34 legs of 34.** The owner ruled its five
> decisions, each the recommended answer (§6: D1 to D5, all (a)). U1: Fizzygum `2d56abdb`, Fizzygum-tests
> `bd037d0dab`. U2: Fizzygum `41107c6c`, Fizzygum-tests `afe8dc9f17`. U3 is the commit that archives this plan.
> The fix of a stale layout it had accepted ("As built"): Fizzygum `af5df4e5`, Fizzygum-tests `5ddffce8eb`.
> The gauntlet's verdict: `GAUNTLET EXIT=0 OK — static:PASS(118s) dpr1:PASS(521s) script:PASS(373s) apihold:PASS(651s) dpr2:PASS(516s) webkit:PASS(601s) apps:PASS(117s) parts:PASS(98s) menusweep:PASS(31s) pinsweep:PASS(12s) graph:PASS(18s) selftests:PASS(1737s) paint:PASS(496s) tiernaming:PASS(535s) settle:PASS(941s) capstone:PASS(532s) refs:PASS(124s) revisits:PASS(541s) census:PASS(16s) serialization:PASS(146s) storage:PASS(528s) islandtruth:PASS(489s) vmtruth:PASS(484s) finger:PASS(737s) dpr2-script:PASS(393s) webkit-script:PASS(449s) paint-script:PASS(402s) tiernaming-script:PASS(399s) settle-script:PASS(871s) capstone-script:PASS(328s) revisits-script:PASS(342s) storage-script:PASS(384s) islandtruth-script:PASS(346s) vmtruth-script:PASS(364s) total=3649s (2026-12-28 12:14:07)`.
> What it did not foresee: "As built", below. Living truth: `docs/architecture/toolbars.md` §1, §3, §6 and §8,
> `docs/architecture/transforms.md`, `docs/architecture/world-lifetime-and-inventory.md` §4. The rest of this file
> is the plan as it was written, before it ran.

**STATUS: PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**
Authored 2026-12-28 on Fizzygum `ec283612` and Fizzygum-tests `13a8013a49` (680 SystemTests, the
last gauntlet green at 34 of 34 legs). No source, test or gate of the working trees was changed
to write it. Its edits were made in a scratch copy of both repositories, built, tested and
measured there (§5), and stand beside this file as patches (`patches/`). Every claim below is
marked MEASURED (a run or a probe of this authoring), READ (the code, at the line cited) or
UNVERIFIED.

**MANDATE.** Two items the closed arc "every stock toolbar cell is a row of the product table"
(`docs/archive/stock-cells-as-product-rows/`) filed for later in `docs/BACKLOG.md`. Remove what is
wrong in each, do not soften it:

1. **A person's own tool.** A widget a person drops into a toolbar is squeezed to 32 × 32 to be
   shown, and set back to its size when it is taken out. It comes back damaged for some kinds, its
   cell does not show which widget it is, and it has no name (§0.3).
2. **The recapture tool.** `recapture.js` prints "✅ RECAPTURE COMPLETE — the full suite is GREEN"
   and exits 0 over a suite that failed, whenever each failed test passes when run alone (§0.4).

They are independent: unit U1 is the first, U2 the second, U3 closes both.

**THE FILED ANSWER FOR ITEM 1 IS NOT WHAT THIS PLAN BUILDS.** The backlog line asks for a saved
table of a person's rows, a name for each and a copy as the recipe, "and the copying lid goes
entirely". Investigated, that table costs more than it gives (§4.1), and what was really wrong for
a person has a smaller answer. This is decision D1 (§6).

**WHAT A PERSON CAN MEET CHANGE**, today beside proposed (all MEASURED, §5.1):

| In a toolbar of a person's own | Today | After U1 |
|---|---|---|
| What the cell shows of a window (a Slides Maker, a document, a sheet) | the same corner of a window frame, whatever the window is | the whole window, small |
| What the cell shows of a line of text | the text laid out again in 32 px | the start of the line, half the cell's picture high |
| Resting the pointer on a cell | no words, but for the few widgets that state a tool name or have a tooltip | which widget it is: `Slides Maker`, `List`, `Text "A long line of a per…"` |
| The overflow menu's rows | an opened Slides, Docs or Dashboards Maker by its name; every other window "Internal window", every text "Text" | the same words as the cell, and the same small picture |
| What comes out of a list's, a panel's or a scrolled text's cell | the widget with the scroll thumbs of a 32 px one | the widget that went in, to the pixel |
| A widget turned before it was dropped in | squeezed; its overflow row named after its frame | shown turned and whole, and named after itself |
| A tool the toolbar itself offers (a text box, a heart) | as it is | unchanged: no picture of a stock toolbar moves |

**What a person can meet get WORSE**, seen and accepted (D2): a pale widget is a pale miniature; a
link shows part of its words; a speech bubble loses its outline at 32 px. In a toolbar saved and opened
again, a window's small picture shows its body about 3 px taller (§5.1); what comes out of the cell is
still the window that went in. An old saved toolbar
opens with no error and works, but its widgets stay the 32 × 32 squeezed ones it was saved with,
unnamed; the project keeps no obligation to old files.

**WHAT A TEST'S AUTHOR MEETS CHANGE** (U2): a recapture whose suite is not green says so and exits
1, always; and the suite names the test that left a widget behind, which until now a person had to
work out from the order of a shard.

---

## 0. Orientation

### 0.1 Fizzygum in ten lines (for a cold reader)

Fizzygum is a CoffeeScript GUI framework, a "web operating system" drawn on one HTML canvas.
Three sibling git repositories live under `/Users/davidedellacasa/code/Fizzygum-all/`:
`Fizzygum/` (the source, `src/**/*.coffee`, one class per file, every class a global, no imports;
the build; the `fg` wrapper), `Fizzygum-tests/` (the SystemTests: each drives the running world by
a macro and compares screenshots by hash; and the test harness) and `Fizzygum-builds/` (generated,
never edited). Read `Fizzygum-all/CLAUDE.md`, `Fizzygum/CLAUDE.md` and `Fizzygum-tests/CLAUDE.md`
before the first command. Every build and test command goes through
`/Users/davidedellacasa/code/Fizzygum-all/fg` by ABSOLUTE path.

### 0.2 The words this plan uses

| Word | Meaning here |
|---|---|
| tool cell, cell | the 44 px square a tool stands in on a toolbar (`GlassBoxBottomWdgt`) |
| mark box | the 32 px square centred in a cell, where the tool's picture stands |
| lid | a transparent widget over a cell's tool that takes the press (`cell.lid`) |
| a person's own tool | a widget a person dropped into a toolbar, under a `GlassBoxTopWdgt` lid that hands out copies of it |
| stock tool | a tool the toolbar's own class lists; made by a row of a product table; not touched here |
| island, transform frame | a widget that shows its one content turned or scaled (`TransformFrameWdgt`); its box is its SLOT and it clips what it shows to it |
| miniature | the transform frame U1 puts round a person's tool, inside its cell |
| overflow menu | the menu of the chevron a toolbar shows when it is too long for its window |
| shard | one browser page of the suite's parallel run, playing its share of the tests in order |
| leaver, victim | a test that leaves something behind in the page; a test failed by it |
| gate token | a word such as `WORLD_INVENTORY_` that the suite runner fails a test for when the page prints it |

### 0.3 Item 1 as a person meets it today (MEASURED on the build of `ec283612`)

Open an empty toolbar, press its window's pencil, drop a widget on it: it stands in a cell. To
show it, the cell SETS ITS SIZE to 32 × 32, and remembers the size it came in at. A click or a
drag makes a copy and sets the copy back to that size. Three faults follow:

- **Not everything survives being laid out at 32 px.** A list, a panel window with things in it and
  a scrolled text come out with other scroll thumbs than they went in with: 112, 1296 and
  516 pixels of each differ (0 after U1).
- **The cell does not say which widget it is.** A 460 × 400 window laid out at 32 × 32 is a corner
  of a frame. Eight windows of eight kinds, as a person gets them, show ONE and the same picture
  (`prototype/probe-names.js`).
- **It has no name.** The lid's hover words are `toolName`, which four classes state, or the
  widget's own tooltip. Everything else says nothing: none of those eight cells has a word. The
  overflow menu falls back to the widget's ordinary name: three Makers are named, the other five
  rows read "Internal window".

### 0.4 Item 2 as a test's author meets it today (MEASURED)

`recapture.js` captures the references it is told to, then plays the whole suite. Each test that
fails there is run again alone, and if it passes it is printed as `passes single-process -> infra
flake, ignored`. A test that leaves a widget behind fails EVERY later test of its shard (their
opening reset finds the leftover), and each of those passes alone. So the more a new test breaks,
the more is waved through. Both tools were run on one tree with one planted leak
(`prototype/results/recapture-gate-today.txt`, `recapture-gate-new.txt`):

| | Today | After U2 |
|---|---|---|
| The suite | 2 tests failed | 2 tests failed |
| Said of each | "passes single-process -> infra flake, ignored" | "passes alone: it failed by what `SystemTest_macroAttachTargetExcludesClippedWidget` left behind" |
| Verdict | "✅ RECAPTURE COMPLETE — the full suite is GREEN at every recaptured density" | "❌ THE SUITE IS NOT GREEN", with the command that reproduces it |
| Exit | **0** | **1** |

The second half of the fault (READ, filed separately as BACKLOG's "`recapture.js`'s completeness
gate waves a failing verify through"): a test that mismatches the reference THIS run captured for it
is listed as NEEDS RECAPTURE. It renders two ways, and capturing it again only keeps whichever
rendering came up.

### 0.5 Cold-execution protocol

1. Read the three `CLAUDE.md` files and this plan to the end of §9. Run
   `/Users/davidedellacasa/code/Fizzygum-all/fg status`: the repositories must be clean and level
   with origin EXCEPT this plan's own files (its folder and the edit of `docs/BACKLOG.md`),
   Fizzygum at `ec283612`, Fizzygum-tests at `13a8013a49`, 680 SystemTests. If either has moved,
   stop and report: the patches are cut against those two commits.
2. Nothing is asked of the owner before the run: the start prompt carries the rulings on §6. If it
   rules any decision otherwise than the recommended answer, §6 says what changes; where it says
   "stop and report", do that.
3. Commit the plan first, as its own commit of Fizzygum (docs only).
4. Take U1, U2, U3 in order (§7). For U1 and U2: `git -C <repo> apply --check <patch>` from the
   repository's ROOT, then without `--check` (`git apply` run from inside ANOTHER repository's tree
   skips every path and still exits 0); compare `git status --short` with the list §7 gives; build;
   do the unit's steps; then `fg presuite`. A unit closes on a green presuite and is ONE commit per
   repository.
5. A picture that moves and is not in the unit's list is a FINDING, never something to capture
   over: stop, look at it (`fg diffpage <test>`), report. The same for a gate that asks for a number.
6. After U2, one `fg gauntlet` with nothing running beside it closes the run. NEVER PUSH.
7. Names are the authority; line numbers drift. Grep a method's name before trusting a line.

---

## 1. The mechanism as it stands (READ at `ec283612` / `13a8013a49`)

### 1.1 A person's tool in its cell

- `src/app-kit/ToolPanelWdgt.coffee`, `_addNoSettle` (61) wraps a tool in a cell by
  `_cellFor tool, lid` (105). `_cellFor` records `cell.toolOwnExtent = tool.extent()`, adds the tool
  to the cell, and, for a tool that takes no taps of its own and comes with no lid, makes a
  `GlassBoxTopWdgt` whose `toolTipMessage` is `tool.toolName ? tool.toolTipMessage` (113).
- `src/GlassBoxBottomWdgt.coffee`: `toolOwnExtent` (65); `glassBoxItem` (85) is `@children[0]`;
  `copyOfToolToHandOut` (92) is `tool.fullCopy()`, no Template, then
  `copy.setExtent @toolOwnExtent` (97); `_reLayoutSelf` (208) seats the lid at the cell's whole side
  and every other child at the mark box's by `_seatAtSide` (229), which sets its extent.
- `src/app-kit/OverflowChevronButtonWdgt.coffee`, `actOnClick`: a row's label (56) is
  `cell.lid?.toolTipMessage ? tool.toolName ? tool.toolTipMessage ? tool.colloquialName()`, its
  picture (71) `@_miniatureOf tool`, a copy of the tool fitted to the glyph box by
  `InertIconHolderWdgt._takePictureOf`, which sets its size once more.
- `src/TransformFrameWdgt.coffee`: an island round one content, scaled and turned by an immutable
  `transformSpec` and never by laying the content out again; `_soleContent` (247) is that content.
  `TrackingTransformFrameWdgt` keeps the island's slot on its content's box (`_reLayoutChildren`).
- `Widget.distinguishedRowName` (`src/basic-widgets/Widget.coffee:3883`): the name a menu row gives a
  widget, with the detail that tells it from another of its kind: `Text "Hello world"`,
  `Window "Docs Maker"`.

### 1.2 The recapture's gate

- `Fizzygum-tests/scripts/recapture.js`: `completenessGate` (304) plays the suite at each density,
  then `verifyOne` each failure (316) and drops it when it passes (317, `flakes.push`); a second
  sample is taken for a failure with no pixel signal; `verdict` (335) prints; the run exits 0 when
  `gate.real.length === 0` (409, 428).
- `Fizzygum-tests/scripts/run-all-headless.js`, `fileGateViolation`: prints
  `<token> during <test> — FAILING it: <line>` (318) for each gate token a page prints.
- `Fizzygum-tests/scripts/lib/gate-tokens.js`, `caughtErrorsWindow`: the judge of a page's console
  lines, one per page, told the current test by a marker line. The two audits that run at a test's
  OPENING reset print `WORLD_INVENTORY_…` and `WORLD_CONSTRUCTION_DRIFT`: what they find was left by
  a test before it.

---

## 2. Why it is shaped this way

- **The squeeze is the original.** A toolbar was a bin of parts: widgets shown at thumbnail size by
  being made thumbnail size. `docs/archive/toolbar-template-one-size-plan.md` then made what comes
  out one size by recording it on the cell. That mends the widget's extent and nothing else of its
  layout.
- **The transform frame came later** (the affine-transform arc), and nobody went back to the cell. A
  widget can now be SHOWN small without being MADE small.
- **"Infra flake, ignored" dates from real flakes**: pages that did not boot under load, fixed at the
  root since. The gauntlet dropped the same excuse (a leg that fails and passes alone is
  `FAIL(passed-alone)`, never a pass); `recapture.js` kept it. In every transcript of 24 November
  to 28 December, 80 recapture verdicts, the branch fired in ONE session, on six tests, and all six
  were a real leak (MEASURED).

---

## 3. The design

### 3.1 U1: shown small, never made small

- The cell stands a person's widget inside a `TrackingTransformFrameWdgt` that claims no space
  (`GlassBoxBottomWdgt.showSmall`, field `miniature`), and fits only the FRAME to the mark box
  (`TransformFrameWdgt._showSmallInNoSettle box`): the scale at which the whole of it fits, never
  above 1. A wide one is never shown lower than half the box, since a line of text fitted by its
  length is a hair: it starts at the box's left edge and is cut at the cell's.
- So `toolOwnExtent` and the resize of the copy go. The copy is as large as the widget because the
  widget was never resized.
- The lid's words: `toolName`, else the tooltip, else `distinguishedRowName()`, read through the frame
  of a widget that came in turned (`soleContent`, public now since a holder reads it).
- The overflow row is given the frame to photograph, so `InertIconHolderWdgt._takePictureOf` shows it
  small by the same method, at the row's box.
- One fault of the transform frame, met on the way: a frame round a frame hugged the inner one's
  UNTURNED box, and a frame clips to its slot, so a turned rectangle lost its corners in its cell.
  `TransformFrameWdgt._slotRound` answers the box the content SHOWS in; both frame classes use it.
- One question of an AUDIT was wrong, and the new test is the first to reach it. The gauntlet's `islandtruth`
  leg compares, after every cycle, each island's kept picture with a fresh raster of its content. It asked
  that of islands in HIDDEN subtrees too, and a cell behind the chevron is hidden: a text draws nothing while
  an ancestor is hidden (`BackBuffer.blitOf`), so the fresh raster had no texts and the audit reported 72
  findings against pictures that were right. The audit's walk now enters no hidden or collapsed subtree, as
  paint does not. MEASURED: a tool whose content is changed while its cell is hidden shows the new content when
  the cell comes back, 0 pixels from a rebuilt one (`prototype/probe-hidden.js`).

### 3.2 U2: the suite's verdict stands

- A test that failed the suite is run alone only to say WHAT it is, never to excuse it. Five kinds,
  and any of them makes the gate not COMPLETE, exit 1:

| Kind | When | What the tool says to do |
|---|---|---|
| PIXEL | mismatches alone too, on a reference this run did not capture | recapture it (the one kind `--auto` recaptures) |
| UNSTABLE | mismatches the reference this run captured, or fails and passes across two runs alone | never recapture; find why it renders two ways |
| FIX | fails alone twice with no pixel signal | fix it |
| LEFT_BEHIND | passes alone, and the suite named the test that left something | fix the leaver; the command to reproduce is printed |
| SUITE_ONLY | passes alone and nothing says why | a fault to find |

- A suite run that could not be read stays INCONCLUSIVE, exit 3.
- The kinds and every word of the verdict are one pure module, `lib/recapture-verdict.js`, with its
  own self-test; `recapture.js` plays the runs and prints what it answers.
- The runner names the leaver, once per failed test:
  `LEFT BEHIND by <leaver>: what fails <victim> — node scripts/run-sequence-headless.js <leaver> <victim>`.
  The leaver is the test played just before the FIRST victim of the page; it is kept for the later
  ones, since what was left stays. It is written and read in `lib/gate-tokens.js` alone.

---

## 4. The argument

### 4.1 Why not the saved table of a person's rows (D1, b)

A stock tool is a row because its class KNOWS how to make it: the recipe is code. A person's widget
has no recipe but itself, so its row would hold a copy of it, kept off the tree. That is the state
the project's lifetime gates exist to forbid: a widget reachable from no root, or a store of widgets
to be emptied, saved, copied and destroyed with the toolbar by code written for it. The toolbar's own
tree already is that table: the cell holds the widget (the recipe), its picture, its size and now its
name, and it is saved, duplicated and destroyed with the toolbar by the mechanisms every widget uses.
After U1 the copying lid is the creator whose recipe is "a copy of what stands in my cell", which is
what a row would have said.

### 4.2 Why a scale and not another squeeze or a stored picture

A raster picture would have to be taken again after every change of theme, density or content. The
island redraws itself. It is also the mechanism the framework already has for "the same thing, shown
otherwise", and the cell gains no layout rule of its own.

### 4.3 Why a passed-alone failure must fail the recapture

The tool's one promise is its verdict: a unit is committed on it. The cost of the new rule is a
recapture that must be looked at when a load flake does occur; none was seen in 80 verdicts. The cost
of the old one is a commit over a red suite.

---

## 5. What was measured

### 5.1 Item 1, in the scratch copy

**What comes out against what went in** (`prototype/probe-fidelity.js`, 25 kinds of widget: each is
photographed on the desktop, put into a toolbar, and what a click on its cell makes is photographed at the
same place; pixels that differ):

| | Today | After U1 |
|---|---|---|
| a list | 112 | 0 |
| a panel window holding two things | 1296 | 0 |
| a scrolled text in a window | 516 | 0 |
| every other kind but the two below | 0 | 0 |

Two rows of the probe say nothing about a toolbar: a scatter plot draws new random points when it is laid
out again (2275 on both builds); its turned rectangle is compared with its unturned self (3740 on both, a
plain copy too: `probe-kept.js` measures that one, and it comes out turned by 30°).

**Names and pictures** (`prototype/probe-names.js`, eight windows and two texts as a person gets them):
today one picture for all eight windows and no words on any cell; after U1 ten different pictures, ten
different names, and the same names in the overflow menu.
`prototype/results/cells-and-overflow-rows-today-and-after.png` shows both, today on the left.

**A toolbar kept** (`prototype/probe-kept.js`, a window, a turned rectangle, a scaled icon and a text box):

| | Today | After U1 |
|---|---|---|
| Duplicated: its picture / what its cells make | same / right | same / right |
| Saved and opened on a fresh page: what its cells make | right | right, 0 px from what went in (`probe-out-after-reopen.js`, four windows) |
| Saved and opened: its picture | same | 139 px differ, all in the window's miniature |
| A file saved TODAY, opened after U1 | | opens with no error, each cell makes a 32 × 32 widget, unnamed |

The 139 px: a window on the desktop keeps a 42 px strip under its body for its resize grip, one laid out
inside something keeps none. In the cell it still has its desktop layout until something lays it out
again, and opening a file does. Taken out, it is laid out for the desktop again. Seen and accepted.

### 5.2 The tests

| | Result |
|---|---|
| The whole suite, dpr 1, mouse, on U1's edits of `src/` before any test was edited | 680 played; exactly the four existing tests U1 touches failed, no other |
| The new test's plants (`prototype/unit-plants/`) | 10 plants, each fails its test by its own claim, from a green test |
| The new test and the four edited ones on 13 axes, twice each | 130 plays, all pass |
| The new test followed by another, mouse and finger | 0 `WORLD_INVENTORY_` lines |
| U1 applied from these patches on clean clones, steps 1 to 9 | 7 minutes; every step as written, the 32 pictures by their hashes |
| `fg presuite` on U1 | `EXIT=0 OK`, 13 legs, 355 s |
| `fg presuite` on U1 and U2 applied from these patches | `EXIT=0 OK`, 13 legs, 339 s |
| The island audit's own proof | 20 cases pass; before its edit the audit reported 72 findings on the new test |

What only the gauntlet plays, run over the WHOLE suite on that same final tree (on the virtual clock; the
gauntlet's is the real one), each with 0 failures:

| | Tests |
|---|---|
| dpr 2 · WebKit | 681 · 681 |
| a finger, under WebKit at dpr 2 | 662 (the others are mouse tests by their own declaration) |
| the audits: tier naming, notification settle, end-of-cycle capstone, revisits, storage, island truth, VM truth | 681 each |

NOT run: the gauntlet itself, so the real clock at those settings, the script twins past dpr 1, `apihold`
and the rest of the self-test leg.

### 5.3 Item 2

| | Result |
|---|---|
| `lib/recapture-verdict-selftest.js` | 95 cases pass |
| `lib/gate-tokens-selftest.js` | 46 cases pass, four of them new |
| Each rule removed in turn (`prototype/verdict-plants.js`) | 8 of 8 caught by a self-test |
| Today's tool and the new one on one leaking tree | §0.4's table |
| The runner's proof, `suite-gate-{chrome,webkit}-selftest-headless.js` | 135 cases pass on each engine |

NOT proven end to end: an UNSTABLE of a test this run captured. No test that renders two ways was at
hand; the self-test covers the classification.

---

## 6. The decisions

The patches are the answers marked **recommended**. The start prompt (Appendix B) states them as
ruled; the owner changes that line to rule otherwise.

| | The question | The answers, and what each changes for a person | |
|---|---|---|---|
| **D1** | What becomes of a widget a person puts into a toolbar? | **(a)** It stands in its cell as itself, shown small and named; the copying lid stays. **(b)** The filed answer: a saved table of a person's rows, no copying lid. A person sees nothing more than with (a); §4.1 says what it costs. **(c)** Leave it as it is. | **(a) recommended** |
| **D2** | What does the cell show? | **(a)** The widget itself, small: a window is recognised, a pale or fine-lined widget is faint. **(b)** Today's squeeze, with the names only. **(c)** The icon of its class: sharp, but every window the same. | **(a) recommended** |
| **D3** | What is it called? | **(a)** Its tool name, else its tooltip, else its row's name with its detail. **(b)** As (a), plus a menu command to rename a tool: a new control, not designed here. | **(a) recommended** |
| **D4** | Does a test that fails the suite and passes alone fail a recapture? | **(a)** Yes, as in the gauntlet. **(b)** Only when the suite names what was left behind; an unexplained one is reported and the run still exits 0. | **(a) recommended** |
| **D5** | May the `islandtruth` audit stop asking about islands that are hidden? | It narrows a gate, so it is the owner's to rule. **(a)** Yes: it asks about an island whenever it shows (§3.1, last bullet; §9 risk 5). Nothing a person sees changes. **(b)** No: the audit stays, and the new test may not hide a cell that holds text, so its overflow half (image_2 and its claims) goes. | **(a) recommended** |

**Another answer in the run.** D1 (c): skip U1. D4 (b), D1 (b), D2 (b) or (c), D3 (b): stop and
report; the patches are not written for them. D5 (b): stop and report too; the test would be cut down first.

---

## 7. The units

`ROOT` is `/Users/davidedellacasa/code/Fizzygum-all`, `PLAN` is
`ROOT/Fizzygum/docs/plans/a-persons-tool-and-the-recapture-gate`, `FG` is `ROOT/fg`. Write each path
out in a command: a shell variable does not outlive one command.

**One ceiling moves, downwards, inside U2's patch**: `Fizzygum-tests/CLAUDE.md`'s, 69342 to 69207 bytes,
because its line on `recapture.js` got shorter. No other ceiling, record or baseline moves (MEASURED). If a
gate asks for one, stop.

**Expected time.** The arc before this one, of the same shape, took 1 h 45 min from its first commit to its
last, an hour of it the gauntlet. Here U1's steps 1 to 9 ran in 7 minutes side by side and a presuite takes
6 to 7: plan on about 20 minutes for U1, 15 for U2, 70 for U3. What does not depend on each other may run at
once as long as the browsers add up to 15 or fewer: the four captures of U1 step 4 (one
`capture-both.sh` a test), its plants beside its followers, the two proofs of U2 step 4, the audits of U3
step 1. Nothing runs beside a presuite or the gauntlet.

**If a patch does not apply**, do not force it: Appendix A says for each file what changes and why.
If that does not settle it, stop and report.

### U1. A person's widget is shown small and named

1. Apply `PLAN/patches/u1-fizzygum.patch` in `ROOT/Fizzygum` and `PLAN/patches/u1-tests.patch` in
   `ROOT/Fizzygum-tests`. Expect in Fizzygum 11 files modified (3 under `docs/architecture/`, 8 under
   `src/`, one of them `src/macros/MACRO-PATTERNS.md`); in Fizzygum-tests 8 files modified (three under
   `scripts/`, five files of three tests) and one new test directory,
   `tests/SystemTest_macroAPersonsWidgetIsShownSmallAndNamedInItsCell/`.
2. `FG build` (background, its output in a log). Expect `BUILD EXIT=0 OK`.
3. Before any capture, so that no picture is taken of a test that leaves something behind, play the follower: from `ROOT/Fizzygum-tests`,
   `node scripts/run-sequence-headless.js SystemTest_macroAPersonsWidgetIsShownSmallAndNamedInItsCell SystemTest_macroAnalogClockInspectEdit > /tmp/follower.log 2>&1`.
   The new test has no references yet, so it FAILS on its two pictures and on nothing else; what
   matters is `grep -c WORLD_INVENTORY_ /tmp/follower.log`, which prints 0.
4. Capture these four tests, and no other:
   `sh PLAN/prototype/capture-both.sh ROOT/Fizzygum-tests /tmp SystemTest_macroAPersonsWidgetIsShownSmallAndNamedInItsCell SystemTest_macroToolCellHandsOutOneSizeHoweverTaken SystemTest_macroRefusedToolCopyIsNotCarried SystemTest_macroToolbarChevronPopsOverflow`.
   One line a test, `mouse rc=0 finger rc=0`.
5. `node PLAN/prototype/check-moved-references.js --unit=u1`. Its last line begins `OK — `: 32
   pictures added, 24 of them replacing one, each with the hash measured here.
6. LOOK at every new picture, on both pointers. Right is: the new test's image_1 shows five cells
   (a turned rectangle, WHOLE; a small Slides window; a small list; the start of a line of text; a
   small square) and beside the toolbar the list and the turned rectangle the clicks made; image_2 a
   menu whose rows show the same pictures and names. The chevron test's cells and rows show its
   person's text small instead of laid out again. The other two change only in their cell's picture.
7. The plants: `node PLAN/prototype/unit-plants/plant-check.js --tests-repo=ROOT/Fizzygum-tests --unit=u1`.
   Ends `PLANT CHECK OK: 10 plants, each seen failing by its claim`.
8. Every axis:
   `node PLAN/prototype/axis-matrix.js --tests-repo=ROOT/Fizzygum-tests --times=2 --at-once=8 SystemTest_macroAPersonsWidgetIsShownSmallAndNamedInItsCell SystemTest_macroToolCellAddedToAToolPanelIsNotWrappedAgain SystemTest_macroToolCellHandsOutOneSizeHoweverTaken SystemTest_macroRefusedToolCopyIsNotCarried SystemTest_macroToolbarChevronPopsOverflow`.
   Ends `AXIS MATRIX OK: 130 plays`.
9. The follower again, now green, then with `--pointer=finger`: exit 0 and 0 `WORLD_INVENTORY_` lines.
10. The island audit's own proof, whose control now plays the new test: from `ROOT/Fizzygum-tests`,
    `node scripts/island-truth-gate-selftest-headless.js` (about a minute). Ends `SELFTEST PASS — 20 cases`.
11. `FG presuite` (background). Expect `PRESUITE EXIT=0 OK`, 681 tests. Commit each repository:

    ```
    A person's widget in a toolbar is shown small, never made small, and named

    A tool cell laid a person's widget out at 32 px to show it and set a copy
    back to its size: lists, panels and scrolled texts came out with a 32 px
    widget's scroll thumbs, every window showed the same corner, and its cell
    named almost none. It now stands in its cell at its own size inside a transform frame
    that shows the whole of it small, and its hover words and its overflow row
    say which widget it is. A frame round a turned figure hugs the box the
    figure shows in.
    ```

    ```
    Tests: a person's widget is shown small and named in its cell

    The island audit asks about the islands that show: a hidden one is painted
    by nothing, and a raster of it lacks its texts.

    Unit U1 of the a-persons-tool-and-the-recapture-gate plan (Fizzygum).
    ```

### U2. A recapture excuses no failed test, and a leak is named

1. Apply `PLAN/patches/u2-fizzygum.patch` (2 files: one doc, and the byte ceiling
   `buildSystem/check-doc-narration-baseline.json`) and `PLAN/patches/u2-tests.patch` (6 files
   modified, 2 new: `scripts/lib/recapture-verdict.js` and its self-test).
2. The self-tests, each a second or two, from `ROOT/Fizzygum-tests`:
   `node scripts/lib/recapture-verdict-selftest.js` (95 cases) and
   `node scripts/lib/gate-tokens-selftest.js` (46 cases). Each prints `SELFTEST PASS`.
3. Each rule removed in turn: `node PLAN/prototype/verdict-plants.js ROOT/Fizzygum-tests`. Ends
   `all 8 bite`; `git status` afterwards shows only the patch's own files (it puts each file back).
4. `FG build`, then the runner's own proof on both engines, which pins the new line:
   from `ROOT/Fizzygum-tests`, `node scripts/suite-gate-chrome-selftest-headless.js` and
   `node scripts/suite-gate-webkit-selftest-headless.js`, each in the background with its log (both at once: about 5 minutes). Each ends
   `SELFTEST PASS — 135 cases`.
5. No picture moves: `git -C ROOT/Fizzygum-tests status --short` lists no `.png`.
6. `FG presuite`. Expect `PRESUITE EXIT=0 OK`. Commit each repository:

    ```
    Docs: the suite names the test that left something behind

    Unit U2 of the a-persons-tool-and-the-recapture-gate plan.
    ```

    ```
    A recapture excuses no failed test, and a leak names its test

    recapture.js dropped every suite failure that passed when run alone and
    printed COMPLETE, exit 0, over a red suite: a test that leaves a widget
    behind fails every later test of its shard, and each passes alone. The
    suite's verdict now stands; a failed test is run alone only to say what it
    is. The suite runner names the test that left something behind, and a test
    that mismatches its own fresh capture is unstable, never recaptured.
    ```

### U3. Close

Docs only: after the gauntlet NOTHING under `src/`, `buildSystem/`, the tests or the harness changes.

1. Four audits the presuite does not play, on the five tests U1 touched. From `ROOT/Fizzygum-tests`,
   each in the background with its log, all four at once with 2 shards each (the argument `2`):
   `node scripts/tier-naming-audit/tier-naming-gate.js 2 --tests=<the five names of U1 step 8, comma separated>`,
   and the same with `scripts/notification-settle-audit/settle-gate.js`,
   `scripts/end-of-cycle-audit/capstone-gate.js` and `scripts/island-truth-gate.js`. Each exits 0; the
   first three print a line that begins `✓` and says `across 5 tests`, the last `islandtruth-gate: OK`.
   Exit 2 means nothing was measured. A finding is a fault of U1: stop and report.
2. The ONE gauntlet, nothing beside it: `FG gauntlet > /tmp/fg-gauntlet-run.log 2>&1` in the
   background (about an hour; peek at `/tmp/fg-gauntlet.verdict` every five minutes, no more). Expect
   `GAUNTLET EXIT=0 OK` and every leg PASS. If not: stop, name each failing leg, its tally
   (`FAIL(passed-alone)` is a fault to find, never a pass) and its kept log
   `/tmp/fg-<leg>.parallel-fail.log`. Do not run it again hoping it passes.
3. `docs/BACKLOG.md`, by `docs/README.md`'s filing rules 2 and 5 (read them). A closed item is never
   ticked there; it moves VERBATIM, as `- [x]` beside how it closed and the commits, into a new
   section of THIS plan placed just before "## 12. References" and titled
   `## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)`:
   - under this plan's own section, the "Execute it" line; no item is then left open there, so the
     whole section leaves BACKLOG;
   - under `archive/stock-cells-as-product-rows/…`, both items. "A person's own tool as a row" closes
     as ANSWERED OTHERWISE (D1 (a)): no table was built and the copying lid stays. With none left,
     that section leaves BACKLOG too, its note going to the ledger;
   - "**`recapture.js`'s completeness gate waves a failing verify through**", whose full text stands
     in `docs/archive/gate-contortions-undo-plan.md`, section `## BACKLOG detail`: that text moves to
     the ledger and its one line leaves BACKLOG.
4. Read `.claude/skills/close-arc/SKILL.md`; where it differs from this step, this step stands (the
   run is unattended). `git mv` the plan's folder to `docs/archive/`; stamp its head (CLOSED, the date,
   each unit's commits, the verdict line); add its `docs/archive/INDEX.md` lines, shaped as the
   neighbours; write "As built", what this plan did not foresee, before the ledger. Then
   `git grep -n 'plans/a-persons-tool-and-the-recapture-gate'` in both repositories: point every doc
   line outside the folder at the archive path. (The new test's `provenance` names the old path. Leave
   it: no test is edited after the gauntlet. Say so in "As built".)
5. `FG doc-narration`: its last line begins `OK — `.
6. The memory note `a-persons-tool-and-the-recapture-gate-arc.md` in the session's memory directory,
   and its line in `MEMORY.md`: done, the commits, what a later session would otherwise learn again.
7. Commit Fizzygum (one commit). NEVER PUSH.

    ```
    Docs: a person's tool is shown small, a recapture excuses nothing; the plan archived
    ```

---

## 8. Rules of the road

- A long operation is launched ONCE in the background with its output in a log, and waited for by its
  completion notice. Never pipe `fg` through `tail` or `grep`: the pipe hides the exit code.
- While a build, a suite, a capture or a plant check runs, edit no source, test or build input.
- A capture refuses a stale build: build first.
- `.scratch/` under Fizzygum-tests is where an ad-hoc script goes; the plan's own tools find the tests
  repository by themselves or by `--tests-repo=`.
- Before each long run, kill the legacy screensaver if it runs (`pgrep -lf legacyScreenSaver`).
- Commit with `git commit -F <file>`: backticks in `-m` are run by the shell.

---

## 9. Risks

1. **A frame's slot round a turned content changed** (`_slotRound`), for every tracking frame that
   holds a frame. MEASURED: no picture of the suite moves but the ones listed. If a picture of a
   turned figure moves, that is this change: stop.
2. **A widget kept at its own size in a 44 px cell** still takes part in the world's cycle: a clock in
   a cell ticks. It did before too, at 32 px.
3. **The leaver is a deduction** (the test played before the first victim). A page whose first test is
   already failed by what boot left names nobody; the runner then prints no line.
4. **Old saved toolbars** (the head of this plan): their widgets stay squeezed.
5. **An audit now asks about fewer islands** (§3.1, last bullet). It cannot hide a wrong picture a person
   could see: an island is asked about at every cycle in which it shows, the first after it comes back
   included. Its proof still catches both of its planted faults.

---

## 10. Rejected, with the evidence

- **A saved table of a person's rows** (D1 b): §4.1.
- **A stored picture of the widget in the cell**: it goes stale, and the software backend's averaged
  32 px picture of a window was no clearer than the island's (looked at, side by side).
- **The class's icon** (D2 c): every window alike, the very fault to fix.
- **Fitting a long line of text by its length**: at 32 px it is a hair, one or two pixels high.
- **Naming the leaver by re-running pairs of tests** in `recapture.js`: minutes, for what the shard's
  order already says.
- **A retry that must fail twice before it counts** (the old rule, softened): a leak's victims pass
  alone every time.

---

## 11. Out of scope

- BACKLOG's "R0 follow-up": a mass recapture re-verifies each failure one at a time, which is slow.
  U2 keeps those single runs (they now say what a failure is). It stays filed.
- A menu command to rename a tool (D3 b).
- The hash of both renderings of an UNSTABLE test in the verdict, which the older item asked for: the
  verdict names the test, and `fg diffpage` shows both pictures.

---

## As built (2026-12-28)

Every patch applied as written, every captured picture had the hash §7 lists, and every plant bit. What this plan did
not foresee:

**The difference §5.1 accepts was a fault, and is fixed.** The 139 px between a kept toolbar's picture and the one it
shows when opened again are a window's grip strip, 42 px, seen at the cell's scale of 32/460. Opening the file does
not cause it; it corrects it. A window put into another window tells the windows standing in it whether it is viewed,
and one in a viewed window offers no grip and keeps no strip. That was skipped at the FIRST mount of a window's
contents: the constructor names its contents before it adds them, so the add read as a chrome rebuild's re-add. A
toolbar put into a window with a window already in it therefore kept that window's grip and strip until something laid
it out again. Dropped in by hand with the pencil on, a window never met this. The owner asked for the fix with the
order to execute. It is a change of its own beside the three units (Fizzygum `af5df4e5`, Fizzygum-tests `5ddffce8eb`), in
`FrameWdgt._addNoSettle`, held by `SystemTest_macroAWindowInsideWhatIsFramedFollowsItsMode`. With it `prototype/probe-kept.js` reads 0 px where §5.1
reads 139. It stood in the tree the gauntlet ran on.

**Its first shape met the complexity gate.** Asking in one more condition whether the contents already stand in the
window put `_addNoSettle` at 16, one above its ceiling. The method already asked that question three lines below, to
decide whether to detach them; asked once, the ceiling stands and no number moved.

**A picture read out of a widget waits for its glyphs.** The fix's test compares two pictures it takes itself, and
under WebKit they differed (183 and 708 values) on the fixed build: each was read before its glyphs had arrived. It
yields `"waitForScreenshotReady"` before each, as a reference shot does.

**Side by side, where §7 plays one after another.** The four captures of U1 ran at once; its axis matrix ran as two
halves of 7 browsers instead of one run of 8; the audits, the followers and the plants ran together, within 15
browsers. The commands and the number of plays are §7's. The presuites and the gauntlet ran with nothing beside them.

**One sentence of §7 is looser than its picture.** U1's step 6 says the chevron test shows a person's text small. Its
cells hold a blue square. The hashes are the measured ones.

**Seen, not changed.** In the new test's image_2 the Slides Maker's row in the overflow menu shows the grip strip its
cell does not: the row photographs a copy that stands in no window.

**The new test names the plan's old folder.** Its `provenance` says `docs/plans/a-persons-tool-and-the-recapture-gate`,
the path it had that day. No test changes after the gauntlet, so it is left.

**The gauntlet.** Taken once, green at once: 34 legs of 34 in 3649 s. Nothing under `src/`, `buildSystem/`, the tests or
the harness changed after it. The presuites closed U1 in 330 s, U2 in 332 s and the fix
in 390 s.

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The section's own paragraph, as it stood there: AUTHORED 2026-12-28, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. It answers the two items above and, further down, "`recapture.js`'s completeness gate waves a failing verify through". Its decisions are its §6.

- [x] Execute it, U1 to U3: a person's widget stands in its cell at its own size inside a frame that shows it small, and its cell says which it is; `recapture.js` fails whenever its suite fails, and the suite names the test that left something behind. — CLOSED 2026-12-28: U1 is Fizzygum `2d56abdb` with Fizzygum-tests `bd037d0dab`, U2 is Fizzygum `41107c6c` with Fizzygum-tests `afe8dc9f17`, and U3 is the commit that archives this plan.

Under `archive/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md`, a section that leaves BACKLOG with its last two items. Its paragraph, as it stood there: A click on a cell places its product and a drag out of it carries one, as before. Pick-then-press, the survey's first answer for 5b, is DECLINED by the owner (its §10.1).

- [x] **A person's own tool as a row** — a widget dropped into a toolbar becomes a row its cell makes from, and the copying lid goes entirely: it needs a saved table of a person's rows, a name for each and a copy as the recipe (its §11) — a follow-on; planned, with another answer (the section below). — CLOSED 2026-12-28: ANSWERED OTHERWISE (D1 (a)): no table was built and the copying lid stays; the widget stands in its cell at its own size, shown small and named. U1 is Fizzygum `2d56abdb` with Fizzygum-tests `bd037d0dab`.
- [x] **A recapture's gate reads a leak's victims as load** — a test that leaves a widget behind fails the tests after it in its shard, each passes alone, and `recapture.js` counts each "infra flake, ignored"; it could name a `WORLD_INVENTORY_` token as a leak (its §11) — low to medium; planned (below). — CLOSED 2026-12-28: a suite that failed fails the recapture, and the suite names the test that left something behind. U2 is Fizzygum `41107c6c` with Fizzygum-tests `afe8dc9f17`.

Among the items filed by `archive/gate-contortions-undo-plan.md`:

- [x] **`recapture.js`'s completeness gate waves a failing verify through** — a parallel failure that passes one single-process re-run is "infra flake, ignored", and a test recaptured in that very run that then mismatches is listed as NEEDS RECAPTURE, not UNSTABLE (U18) — medium (plan §BACKLOG detail). — CLOSED 2026-12-28: by the same commits of U2: a failed test run alone only says what the failure is, never excuses it, and a recaptured test that then mismatches reads UNSTABLE. The hash of both renderings is not printed (§11).

Its full text, moved from that plan's `## BACKLOG detail`:

> Filed by U18 (§U18, "Filed for U19"); its re-sample half is R7's retry-on-any-failure. In
> `Fizzygum-tests/scripts/recapture.js`, `completenessGate` and `verdict`:
> - each test that fails the gate's parallel suite run is re-verified single-process, and one that passes there is
>   logged `passes single-process -> infra flake, ignored` and dropped: the run can then end `✅ RECAPTURE COMPLETE`,
>   exit 0, over a test that failed under load — by `DETERMINISM.md`, a finding;
> - a test this run recaptured whose verify then pixel-mismatches is listed under "NEEDS RECAPTURE (screenshot mismatch
>   — a stale/missing ref)", with a re-run command naming it (`--auto` already declines to recapture it again: its
>   `freshPixel` excludes the recaptured set). A reference that does not match the next run of its own test is
>   U18's UNSTABLE at batch level, a nondeterminism finding, never a stale reference.
> - Right shape: the U18 split at batch level — a fail-under-load-pass-alone is reported as its own outcome, never
>   ignored; a recaptured test that mismatches reads UNSTABLE, with both hashes, exit non-zero.
> - Medium: an on-demand tool whose COMPLETE verdict a unit trusts before its commit.

---

## 12. References

- `docs/archive/stock-cells-as-product-rows/stock-cells-as-product-rows-plan.md`: the arc before, its
  §11 filed both items; `docs/archive/toolbar-template-one-size-plan.md`: why a cell hands out one size.
- `docs/architecture/toolbars.md` §1, §3, §6, §8; `docs/architecture/transforms.md`;
  `docs/architecture/world-lifetime-and-inventory.md` §4.
- `Fizzygum-tests/DETERMINISM.md`: why a test that renders two ways is never recaptured.
- `docs/archive/gate-contortions-undo-plan.md`, `## BACKLOG detail`: the older recapture item.

---

## Appendix A. The patches, file by file

**`u1-fizzygum.patch`**

| File | What changes, and why |
|---|---|
| `src/GlassBoxBottomWdgt.coffee` | `toolOwnExtent` goes, `miniature` comes; `showSmall tool` puts the tool in a frame that claims no space; `glassBoxItem` reads through the frame; `copyOfToolToHandOut` no longer resizes; `_reactToChildRemoved` forgets a frame that left; `_reLayoutSelf` fits the frame to the mark box |
| `src/app-kit/ToolPanelWdgt.coffee` | `_cellFor`: a tool with a lid of its own, or that takes its own taps, stands in the cell directly; any other goes through `showSmall` under a `GlassBoxTopWdgt` with its name |
| `src/TransformFrameWdgt.coffee` | `_soleContent` becomes the public `soleContent`; new `_showSmallInNoSettle box` and `_slotRound content` |
| `src/TrackingTransformFrameWdgt.coffee` | the rename; the slot is `_slotRound content` |
| `src/app-kit/OverflowChevronButtonWdgt.coffee` | a row photographs `cell.miniature ? tool` |
| `src/basic-widgets/menu-system/InertIconHolderWdgt.coffee` | `_takePictureOf`: a widget that can show itself small does, instead of being resized |
| `src/app-kit/GlassBoxTopWdgt.coffee` | its header comment |
| `src/macros/MACRO-PATTERNS.md`, `docs/architecture/{toolbars,transforms,visual-design-system}.md` | say the above |

**`u1-tests.patch`** (no pictures in it: step 4 captures them): the new test; three tests whose
fixture reached a person's tool as the cell's direct child or whose claims named the old mechanism;
`scripts/serialization-roundtrip-headless.js`, the rename;
`scripts/audit-preludes/island-truth-prelude.js`, whose walk enters no hidden or collapsed subtree, and
`scripts/island-truth-gate-selftest-headless.js`, whose control plays the new test. The chevron test's text is unchanged; only
its pictures move.

**`u2-fizzygum.patch`**: `docs/architecture/world-lifetime-and-inventory.md` §4, the attribution bullet;
`buildSystem/check-doc-narration-baseline.json`, the tests repository's `CLAUDE.md` ceiling, lowered.

**`u2-tests.patch`**: `scripts/lib/gate-tokens.js` (the two tokens of an opening reset, the line that
names a leaver, its reader, and the judge that works out who it is) and its self-test;
`scripts/run-all-headless.js` (prints the line); `scripts/lib/suite-gate-proof.js` (pins it, and no longer
prints a made-up line for the two tokens it also plants for real, since a page's first test has none before it);
`scripts/lib/recapture-verdict.js` and its self-test (new); `scripts/recapture.js` (rebuilt on it);
`CLAUDE.md` (its line on `recapture.js`, shorter than before: that file is at its byte ceiling).

---

## Appendix B. Start prompt for the executing session

Paste this as the first message of a fresh session (Opus) whose working directory is
`/Users/davidedellacasa/code/Fizzygum-all`. Its second paragraph holds the owner's rulings on §6: change it
before pasting to rule otherwise.

```
Execute, cold, the plan at
  Fizzygum/docs/plans/a-persons-tool-and-the-recapture-gate/a-persons-tool-and-the-recapture-gate-plan.md
("A person's own tool shown small and named, and a recapture gate that excuses nothing"). Use the
execute-plan-tier skill.

I rule its five decisions (its §6): D1 (a), D2 (a), D3 (a), D4 (a), D5 (a). The patches are those answers.
Nothing is left to ask me before you start.

Read first, in this order: the workspace CLAUDE.md, Fizzygum/CLAUDE.md, Fizzygum-tests/CLAUDE.md, then
the plan from its head to the end of its §9. Read an appendix when a step names it. Then run
/Users/davidedellacasa/code/Fizzygum-all/fg status and check it against the plan's §0.5 step 1:
Fizzygum at ec283612, Fizzygum-tests at 13a8013a49, both clean but for the plan's own files (its folder
and an edit of Fizzygum/docs/BACKLOG.md). If either repository has moved, or anything else is
uncommitted, stop and tell me.

What the plan is: a widget a person drops into a toolbar stands in its cell at its own size, inside a
frame that shows it small, and its cell and its overflow row say which widget it is (U1); recapture.js
fails whenever its suite fails, and the suite names the test that left something behind (U2); then the
audits, one gauntlet, the notes and the archive (U3). The edits are PATCHES beside the plan, played from
these same patches on clean clones when it was written. You apply them, build, capture the pictures the
plan lists, check each against the plan's hashes, look at them, run the plants, the axes and the
followers, then the unit's gate.

Grants for this run:
- Commit the plan's own files first (docs only), as one commit of Fizzygum.
- Commit each unit, one commit per repository, when its gate is green: U1 and U2 on `fg presuite`, U3
  on `fg gauntlet` and `fg doc-narration`. Use the plan's suggested messages (git commit -F <file>,
  never a message with backticks on the command line), each ending with your attribution lines.
- Capture the reference pictures the plan lists for U1, and no other. U2 moves none.
- Apply the tests patches as they are. They edit test tooling: U1's the island audit's walk and its
  self-test (D5), U2's the recapture tool, the suite runner's line, their self-tests and one byte
  ceiling (downwards). That is the whole of what you may change there.
- Archive the plan and update the notes as U3 says, and update the memory note.
- NEVER push. NEVER raise a ceiling, edit a baseline or a gate beyond the patches, or capture a picture
  the plan does not list: each of those is a finding. Stop and tell me.

How to work: run straight through the three units without asking. Tell me the expected time at the
start (the plan's §7 has it). Every long operation goes in the background with its output in a log;
wait for its completion notice; tell me in a line every five minutes or so where you are. Invoke fg by
its absolute path, never piped. Before each long run, kill the legacy screensaver if it runs. Run
nothing beside a presuite or the gauntlet.

Stop and report, without working around it, if: a patch does not apply and Appendix A does not settle
it; a picture moves that the plan does not list, or a listed hash differs; a plant leaves its test
passing; a gate asks for a number; the gauntlet is not green (name the leg and its kept log; do not run
it again in the hope that it passes).

When done: the commits of both repositories, the gauntlet's verdict line, everything that differed from
the plan, and what the plan leaves for later. Do not push.
```
