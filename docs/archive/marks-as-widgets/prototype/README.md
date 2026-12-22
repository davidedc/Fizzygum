# The marks-as-widgets prototype

The design input of `../marks-as-widgets-plan.md`: the code that measured the design before any source changed.
Nothing here is shipped, built or gated. It changes no source: `proto-page.js` is injected into a booted page of
the build, makes three classes through the meta-system (a mark, a fill, a feedback widget) and wraps the hand's
press, move and release.

## Where it runs

Node resolves `require` from a script's own directory, and these scripts load Puppeteer and the tests repo's
`scripts/lib/`. So they run from the tests repo's scratch directory, not from here:

```
mkdir -p /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/.scratch/marks-as-widgets
cp /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/archive/marks-as-widgets/prototype/*.js \
   /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/.scratch/marks-as-widgets/
cp /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/archive/marks-as-widgets/prototype/*.py \
   /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/archive/marks-as-widgets/prototype/*.sh \
   /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests/.scratch/marks-as-widgets/
cd /Users/davidedellacasa/code/Fizzygum-all/Fizzygum-tests
```

(`.scratch/` is gitignored. On the machine the plan was written on the directory is already there, with the
pictures and logs of every run under `out/` and the review page `review.html`.)

Rules: a full `dev` build must stand in `Fizzygum-builds/latest` (`fg build`); run one script at a time and never
beside another browser rig (`fg killz` first if `fg status` shows leftover browsers); there is no GNU `timeout`
here, so bound a run with `perl -e 'alarm shift; exec @ARGV' <seconds> node …`.

Configurations (the `tag` arguments): `sw@1`, `sw@2` (the SWCanvas page at pixel ratio 1 and 2), `native@1`,
`native@2`.

## Three kinds of script

**`strokes-oracle.js` is for the EXECUTION of the plan.** It names nothing the plan renames or removes and injects
no prototype: it records what 30 real strokes and fills on a drawing leave (painting, screen during the stroke,
screen at rest) and compares a later build against the record.

```
node .scratch/marks-as-widgets/strokes-oracle.js record  sw@1 sw@2 native@1 native@2   # once, before the first edit
node .scratch/marks-as-widgets/strokes-oracle.js compare sw@1 sw@2 native@1 native@2   # after each unit of Run A
node .scratch/marks-as-widgets/strokes-oracle.js compare --plant sw@1                  # its proof: must FAIL
node .scratch/marks-as-widgets/strokes-oracle.js compare --from-p6 sw@1 sw@2 native@1 native@2   # from the plan's P6 on
node .scratch/marks-as-widgets/strokes-oracle.js record  --from-p6 sw@1 sw@2 native@1 native@2   # once what P6 moved has been looked at
```

Exit 0 = nothing moved, 1 = something moved (the pictures as they are now are written beside the recorded ones
as `*.now.png`), 2 = it measured nothing. The plan's §8 says what to expect after each unit.

From the plan's P6 on a stroke on a drawing is a mark standing over the drawing until its release, its ink at
the drawing's own pixels, and the drawing then lays the mark's raster into its painting pixel for pixel.
`compare --from-p6` holds every opaque ink exactly as before in its painting and at rest, on the drawing at its
own size and on the drawing shown scaled, and reports apart what P6 moves: a half-transparent ink (within 3
levels of 255), and the screen DURING a brush's stroke or a fill on the drawing shown scaled (the pixels along
the ink's edge). `record --from-p6` then keeps what P6 moved, and only that (`<name>-mid.p6.png`,
`<name>-after.p6.png`, the paintings in `<tag>.p6.json`), so that everything is held exactly afterwards.

**The oracle's own proof of that mode** runs only on a build from BEFORE the plan, with `proto-page.js` beside
it. `ORACLE_PROTOTYPE=<state>` injects the prototype in one of five states, so the strokes played are that
state's: `runA` (the plan's P5: the hand, straight into the drawing, feedback on its widget), `design` (P6: a
mark over the drawing at the drawing's pixels, taken pixel for pixel), and the three ways of taking the mark
the plan rejects: `stamped` (its picture as it shows, by the drawing's stamp verb: resampled where the drawing
shows scaled), `laidAgain` (its stroke laid again into the painting) and `hybrid` (the stamp at the drawing's
own size, the stroke laid again on a scaled drawing). `ORACLE_DIR=<folder>` keeps the proof's record apart from
`oracle/`, the record of the real build. `T` stands for `sw@1 sw@2 native@1 native@2`:

```
ORACLE_PROTOTYPE=runA node .scratch/marks-as-widgets/strokes-oracle.js compare T                                       # what P5 leaves, against the P0 record
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=runA      node .scratch/marks-as-widgets/strokes-oracle.js record T            # P5's state, as the record a real run has by then
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=design    node .scratch/marks-as-widgets/strokes-oracle.js compare --from-p6 T # P6: OK, what it moved reported apart
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=design    node .scratch/marks-as-widgets/strokes-oracle.js record --from-p6 T  # keep what P6 moved
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=design    node .scratch/marks-as-widgets/strokes-oracle.js compare --from-p6 T # OK, everything held exactly
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=stamped   node .scratch/marks-as-widgets/strokes-oracle.js compare --from-p6 sw@1 native@1 # a rejected way of taking the mark: must FAIL
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=design    node .scratch/marks-as-widgets/strokes-oracle.js compare --from-p6 --plant sw@1 # a planted fault: must FAIL
ORACLE_DIR=oracle-proof ORACLE_PROTOTYPE=design    node .scratch/marks-as-widgets/strokes-oracle.js compare sw@1                  # P6 held to Run A's rule: must FAIL
```

`run-oracle-proof.sh <folder of Run A's record> <new folder>` runs the last six of those lines in order
against a fresh copy of the record (and the stroke-laid-again state between the stamped one and the plant),
writing each stage's exit code to `out/oracle-proof-chain.log`. What each printed is in the plan's Appendix
B.7.

**`census-strokes-prelude.js` is an instrument for the whole suite**, not a gate: it prints one line for every
stroke a test lays, with the tool, whether the drawing shows at another size than its grid's, and the alpha of
the tool's ink. It names `PaintTool.strokeOpensAt`, so it is for a build from before the plan's P2 (after it,
the same wrap goes on `MarkWdgt`). It answers "which tests lay a stroke that the plan's P6 changes":

```
node scripts/run-all-headless.js --audit-prelude=$PWD/.scratch/marks-as-widgets/census-strokes-prelude.js --audit-echo > .scratch/marks-as-widgets/out/census-suite.log 2>&1
grep -o 'MARKCENSUS .*' .scratch/marks-as-widgets/out/census-suite.log | grep -c .                   # every stroke the suite laid
grep -o 'MARKCENSUS .*' .scratch/marks-as-widgets/out/census-suite.log | grep -v 'scaled=0 alpha=1$' # the strokes P6 changes
```

Its result is in the plan's Appendix B.8.

**`shown-truth-prelude.js` is the observer of the plan's unit P5b** ("a drawing redraws what it shows only
when its painting changed"), on the same rail. At every paint of a painted drawing that the rule answers from
the kept buffer, it keeps the buffer's pixels, has the drawing redraw, and compares the two. A difference
prints `SHOWNTRUTH STALE <test>`: a writer of the painting that did not say so. It works on two kinds of page,
and its `installed` line says which:

- a page WITHOUT the rule (a build from before P5b): it plays the rule beside the build, marking at each of
  the build's writers itself. The drawing always ends freshly redrawn, so the suite's pictures are the
  build's own;
- a page WITH the rule (P5b landed, or `p5b-rule-plant-prelude.js` planted it: the drawing answers
  `_paintingChanged`): it wraps no writer and judges the page's own flag.

`p5b-rule-plant-prelude.js` is the unit's edit as a page plant, with no source change: the suite played with
it is the suite with the rule in force. Each has a bite variant, the same file less the undo's swap
(`shown-truth-bite-prelude.js`, `p5b-rule-bite-plant-prelude.js`).

```
UNDO=SystemTest_macroANewStrokeDropsTheRedo,SystemTest_macroDockedUndoActsOnItsWindowsDrawing,SystemTest_macroACancelledStrokeIsNoUndoStep
S=$PWD/.scratch/marks-as-widgets
# before P5b: the rule played beside the build
node scripts/run-all-headless.js --shards=1 --tests=$UNDO --audit-prelude=$S/shown-truth-bite-prelude.js --audit-echo   # must print STALE lines
node scripts/run-all-headless.js --audit-prelude=$S/shown-truth-prelude.js --audit-echo > $S/out/shown-truth.log 2>&1
grep -c 'SHOWNTRUTH STALE' $S/out/shown-truth.log          # must be 0
grep -o 'SHOWNTRUTH COUNT .*' $S/out/shown-truth.log       # the paints it judged, a test at a time
# the rule in force, as a plant: which pictures does it move?
node scripts/run-all-headless.js --audit-prelude=$S/p5b-rule-plant-prelude.js --audit-echo > $S/out/p5b-rule.log 2>&1
# the rule in force, judged (after P5b lands: the same line without --prelude)
node scripts/run-all-headless.js --prelude=$S/p5b-rule-plant-prelude.js --audit-prelude=$S/shown-truth-prelude.js --audit-echo > $S/out/shown-truth-rule.log 2>&1
node scripts/run-all-headless.js --shards=1 --tests=$UNDO --prelude=$S/p5b-rule-bite-plant-prelude.js --audit-prelude=$S/shown-truth-prelude.js --audit-echo   # must print STALE lines
```

Its result is in the plan's Appendix B.9.

**The `proto-*.js` drivers are the EVIDENCE for the design.** They compare the design against today's path (the
glass) on the build as it stood when the plan was written. They name `ToolbarWdgt.holderOfDrawingPieceFor`,
`PaintTool` and `CanvasGlassTopWdgt`, so they stop working when the plan's P1 lands (the climb moves to `User`:
they still install, and throw at the first stroke they host).

| script | what it shows | run |
|---|---|---|
| `proto-explore.js` | first contact: the prototype installs, a real stroke reaches the hand's host | `node .scratch/marks-as-widgets/proto-explore.js sw@1` |
| `proto-identity.js` | the same real stroke through the glass and through the prototype: painting, screen during the stroke, screen at rest | see below |
| `proto-pictures.js` | marks on a slide, the desktop, a turned slide; a window resized under its marks; a mark picked up, a mark dropped on a drawing; a fill; a finger | `node .scratch/marks-as-widgets/proto-pictures.js sw@1` |
| `proto-feedback.js` | the pen's outline and a shape's preview shown by the feedback widget, where it shows and where it goes | `node .scratch/marks-as-widgets/proto-feedback.js sw@1` |
| `proto-census-cost.js` | what a press with a tool in hand lands on, at every 6th pixel of a full desktop; cycle times during a stroke | `… proto-census-cost.js census sw@1`, `… proto-census-cost.js cost sw@2 native@2` |
| `proto-cost-drawing.js` | a stroke on a drawing five ways (as built, Run A's variant, a mark over the drawing taken by a re-lay, taken by the stamp, taken pixel for pixel), on a Draw window's drawing, a screen-sized one and one shown scaled: a move's cost and the release's | `node .scratch/marks-as-widgets/proto-cost-drawing.js sw@2 native@2` (`WAYS_ONLY="as built\|widget, taken pixel for pixel"` for some ways, `SCENES_ONLY=…` for some scenes, `OUT_NAME=cost-drawing-pixels` for the results under another name, `SHOWN_KEPT=1` to patch the page so that a drawing redraws the buffer it shows only when it changed: the plan's P5b) |
| `cost-drawing-table.py` | the plan's Appendix B.2 table of that run, as markdown rows | `python3 .scratch/marks-as-widgets/cost-drawing-table.py` |
| `run-shown-kept.sh`, `compare-shown.py` | the cost driver twice, without and with `SHOWN_KEPT=1`; then the two runs side by side, with the check that the drawing shows the same picture in both | `zsh .scratch/marks-as-widgets/run-shown-kept.sh`, then `python3 .scratch/marks-as-widgets/compare-shown.py` |
| `proto-cost-samesize.js` | the same stroke at the same size on a Draw window's drawing, on the desktop and on a Slides page: a move's cost with the mark's box grown with the stroke and with the box at its surface's, and whether the kept mark is the same | `… proto-cost-samesize.js sw@2 sw@1 native@2 native@1` |
| `probe-grow-diff.js` | the mark kept with the box grown against the one kept with the box at its surface's, channel by channel, by a call and by the mouse | `node .scratch/marks-as-widgets/probe-grow-diff.js sw@1 native@2` |
| `cmp-dirs.js`, `cmp-where.js` | every PNG of one folder against its twin in another; where two PNGs differ | `node .scratch/marks-as-widgets/cmp-dirs.js out-grown out` |
| `probe-small-canvas-aa.js` | a blank page, no Fizzygum code: the browser anti-aliases the same rectangles differently in its two ways of rasterizing a canvas | `node .scratch/marks-as-widgets/probe-small-canvas-aa.js` |
| `diffpic.js` | where two pictures differ | `node .scratch/marks-as-widgets/diffpic.js a.png b.png out.png` |
| `run-oracle-proof.sh` | the strokes oracle's own proof of its `--from-p6` mode, stage by stage | `zsh .scratch/marks-as-widgets/run-oracle-proof.sh oracle-proof oracle-proof-final` |
| `make-final-figures.py` | the review page's magnified figures of a stroke and a fill on a drawing shown scaled (today, the rejected stamp, the plan), from the oracle's pictures | `python3 .scratch/marks-as-widgets/make-final-figures.py` |
| `build-review.py` | `review.html` beside it, from the pictures and numbers under `out/` | `python3 .scratch/marks-as-widgets/build-review.py` |

`proto-identity.js` has these variants, chosen by the environment:

```
GROWS=1 FEEDBACK=widget LAND=pixels node .scratch/marks-as-widgets/proto-identity.js sw@1  # THE PLAN'S DESIGN (D17): a mark over the drawing at the drawing's own pixels, its box grown with the stroke; at the release the drawing lays its raster pixel for pixel
GROWS=1 FEEDBACK=widget LAND=stamp node .scratch/marks-as-widgets/proto-identity.js sw@1   # rejected: the mark at the screen's pixels, its picture taken by the drawing's stamp verb (resampled on a scaled drawing: a fill comes out fringed, striped on the native page)
GROWS=1 FEEDBACK=widget LAND=relay node .scratch/marks-as-widgets/proto-identity.js sw@1   # rejected: the stroke laid again into the painting (exact; the pen's lift pauses for a heavy brush)
GROWS=1 FEEDBACK=widget LAND=picture node .scratch/marks-as-widgets/proto-identity.js sw@1 # rejected: the stamp at the drawing's own size, the stroke laid again on a scaled drawing
STRAIGHT=1 FEEDBACK=widget node .scratch/marks-as-widgets/proto-identity.js sw@1           # Run A's variant: the hand, straight into the drawing, feedback as a widget
FEEDBACK=only node .scratch/marks-as-widgets/proto-identity.js sw@1                        # today's stroke, only the feedback moved off the glass
node .scratch/marks-as-widgets/proto-identity.js sw@1                                      # the first variant run: a mark at the drawing's whole box, laid again at the release
SCENES=scaled … proto-identity.js native@1                                                 # only some scenes: plain, scaled, leaves
OUT_DIR=out-sym-relay … proto-identity.js sw@1                                             # the pictures in a folder of their own
```

The plan's design grows the mark's box with its stroke on every surface (the plan's D16). The other drivers turn
it on, and the feedback widget with it, by the environment; give the pictures their own folder to compare them:

```
SHEET_GROWS=1 OUT_DIR=out-grown node .scratch/marks-as-widgets/proto-pictures.js sw@1
SHEET_GROWS=1 OUT_DIR=out-grown node .scratch/marks-as-widgets/proto-feedback.js sw@1
node .scratch/marks-as-widgets/cmp-dirs.js out-grown out     # the desktop pictures differ only in the clock's corner
```

The results of every run are in the plan's Appendix B.

## `proto-page.js`, by part

Everything hangs off `window.Proto`.

- `MARK_SOURCE` (`ProtoMarkWdgt`): a widget that keeps a stroke (tool name, grid points, seed, ink, pen size) and
  lays it with the real tool class's own code. `toolLayingThrough` is the ADAPTER: it hands a real `PaintTool`
  subclass stand-ins for its surface, so no source changes. The plan does not keep the adapter: there the tool
  class IS the widget class (the plan's §4.2).
- `FILL_SOURCE` (`ProtoFillWdgt`): the rows a flood took of its surface's picture, off a drawing.
- `fillThrough`, `_drawingIStandOn` (in `ProtoMarkWdgt`) with `Proto.fillThroughTheMark`: on a drawing the fill
  is a mark too: it floods the drawing's painting with the drawing's own flood, keeps the rows, and lays them
  on its own raster, which is at the drawing's pixels; the drawing takes it at the release like any mark (the
  plan's §4.8).
- `FEEDBACK_SOURCE` (`ProtoFeedbackWdgt`) with `Proto.declareFeedback`, `Proto.undeclareFeedback`,
  `Proto.reconcileFeedback`, `Proto.hover`: the plan's §4.5.
- `Proto.install`: the wrappers of the hand's `processPointerDown`, `processPointerMove`, `processPointerUp`,
  `processPointerCancel`, `_dispatchEventsFollowingMouseMove`: the plan's §4.3 as it was measured.
- `Proto.takesMarks`, `Proto.verdictFor`, `Proto.strokeHostAt`: the surface rule (the plan's §4.3 "Who hosts" and
  §4.4).
- `Proto.begin`, `Proto.reach`, `Proto.close`, `Proto.land`, `Proto.keep`: a stroke's life. `Proto.land` is a
  drawing taking a mark as paint, the plan's `takeAsPaint`, four ways by `Proto.landBy`: `'pixels'`, the
  mark's raster laid into the painting pixel for pixel (the plan's D17); `'stamp'`, the drawing's
  `stampPictureOf` of the mark as it shows (rejected); `'relay'`, the mark's `layOn` (its stroke laid again
  into the painting: rejected); `'picture'`, the stamp where the drawing shows at its own size and the re-lay
  where it shows scaled (rejected). With `Proto.straightOnDrawings` the stroke lays straight into the drawing
  instead (Run A's variant).
- `showsGridRasterStretched`, `_growGridRasterToHold`, and the second half of `_createRefreshOrGetBackBuffer`
  (in `ProtoMarkWdgt`): with `'pixels'`, on a drawing shown at another size than its grid's, the mark's raster
  is at the drawing's grid, grown by chunks of grid pixels, and shown stretched over the mark's box as the
  drawing shows its painting (the plan's §4.2, "My raster is at my surface's grid").
- `_growSheetToHold` (in `ProtoMarkWdgt`) with `Proto.sheetGrows` and `Proto.sheetChunk`: the mark's box is what
  it has laid so far, grown a chunk at a time (the plan's `_growToHold`, D16). With the option off the mark's box
  is its surface's for the whole stroke, which is what the plan rejects.
- Options: `enabled`, `feedbackAsWidget`, `sheetGrows` (D16), `landBy` (D17), `fillThroughTheMark` (§4.8),
  `straightOnDrawings` (Run A's variant), `gridOffADrawing` (`'logical'` is the plan's D5), `thicknessFollowsBox`
  (D6), `hitSlack` (D8). The plan's design: the first five as `true`, `true`, `true`, `'pixels'`, `true`, and
  `straightOnDrawings` off.

Three things the prototype does that the product must NOT: it makes a mark instance at every hover move (a
widget registers itself when constructed and must be destroyed; the plan keeps one), it finds a feedback's box by
running the paint on a measuring context (the plan passes the box), and it takes a seed off a drawing from a
counter of its own (the plan derives it from the press's grid point).
