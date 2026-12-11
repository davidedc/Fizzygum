# Paint — the drawing, its surface and its tools

What a Drawings Maker (Draw) holds and how a person paints on it: the drawing and its pixels, the stroke, the
glass's paint verbs, the pending stamp, a tool as a recipe of members, the person's own tools, the one seeded random
source and a drawing's history. Present tense, verified against `src/` on 2026-12-04. WHO a tool works for — the
holders of a drawing choice, the take-up at use, docking a toolbar of drawing choices, the keyed roster — is
[`toolbars.md`](toolbars.md) §4, and the undo protocol a drawing answers is its §5.4. The rulings this describes,
the alternatives they rejected and the measurements behind them live in `docs/plans/paint-app-plan.md` (§0.5
decisions D1–D16, §8 rejected alternatives, §9 the architecture questions ruled).

**The rule in one paragraph.** A drawing is pixels at its own size; a tool is a few lines of a person's code. The
paint surface owns the stroke and a vocabulary of paint verbs, each shape laid in whole pixels by integer rules the
same on every engine, and a tool is a RECIPE of members speaking those verbs, taken up by the surface at the event that uses
it. A stock tool is never edited: a person's change makes their own tool, a variant, which every toolbox of theirs
shows. Every stroke, stamp and size change is a step its history can take back.

---

## 1. The drawing

- **One door.** `ImageWdgt.openInWindowAt(position)` opens a fresh Drawings Maker in a window of
  `ImageWdgt.windowExtent()` (680 × 640) around a fresh drawing of `freshDrawingExtent()` (542 × 415), shown whole at
  1:1 beside its docked toolbox and colour band (`_toolbarClasses`: `PaintToolbarWdgt` on the left,
  `PaintColorsToolbarWdgt` along the bottom). Every opener of a fresh drawing comes through it (the Draw app, the demo
  menu). The window opens holding the tool the person holds, else the pencil ([`toolbars.md`](toolbars.md) §4.4, a
  new drawing).
- **What it holds.** Its payload is a `DrawingViewportWdgt`, a pane whose plane holds ONE page, a
  `StretchableWidgetContainerWdgt` over the drawing's canvas, a `StretchableCanvasWdgt`, whose child is the paint
  surface, `CanvasGlassTopWdgt` ("the glass"; its `underlyingCanvasWdgt` names the canvas). The drawing shows at its
  own size: a window smaller than it scrolls it, a larger one shows it whole with the pane around it, and no window
  size scales the picture. The page stands the theme's `drawingPaneMargin` (8) in from the pane, inside the room the
  window keeps round the pane; the pane is white in view mode and the edit-mode tone while edited. The drawing's
  edge is the canvas's border, and the glass's over it, kept except while the pane scrolls the drawing both ways
  (`StretchableCanvasWdgt.keepsItsBorder`) ([`viewports-and-planes.md`](viewports-and-planes.md), the drawing pane;
  [`visual-design-system.md`](visual-design-system.md) §4.10).
- **Drawing pixels.** The drawing's GRID, `drawingExtent`, is fixed at the first paint (`extentWhenCanvasGotDirty`)
  and is the canvas's extent before it. ONE mapping takes a point of the canvas's plane to a drawing pixel,
  `drawingPointAt` (the pixel whose square holds the point), and one takes it back, for what is placed over a pixel,
  `planePointOf` (the pixel's top left, rounded up so it maps back to the pixel).
- **The first paint** fixes the grid at the canvas's extent and marks the drawing painted (`anythingPaintedYet`)
  wherever the canvas stands, in a page or out of any (a canvas picked up alone): the canvas shows its painting, and
  a resize keeps it, only once it is marked. A paint on a page holding no ratio also locks the page's ratio to the
  canvas's shape (`getContextForPainting`, `StretchableWidgetContainerWdgt.setRatio`); a cancelled first stroke gives
  back what its paint set, a ratio only where it took one (§2, `pressCancelled`). The painting is `behindTheScenesBackBuffer`, in physical pixels (`ceilPixelRatio` of them
  across a drawing pixel), and what shows is that painting drawn at the canvas's extent. A program reads it at
  drawing pixels, one (`paintingColorAt`) or the whole drawing (`drawingPixels`, an ImageData the drawing's size),
  each the painting's pixel at the square's top left, so a read is the same at every pixel ratio.
- **Rasters are made at use**: a drawing laid out but never shown has neither its painting nor the glass's raster.
  The canvas's painting door makes the painting at the first paint (`getContextForPainting`), and the glass makes its
  own raster when it first shows an outline (`_previewContext`), so a drawing that appears under a resting pointer
  can be hovered, and painted, before anything has drawn it.
- **Its size.** One door, `setDrawingExtent`, which a program calls and the "Canvas size…" prompt's answer reaches
  (`canvasSizePopout`, offered while the page places itself and the drawing is not in view-mode content,
  `_takesADrawingSize`; its answer, two whole numbers with an `x` or a `×` between them, read by
  `setDrawingExtentFromText`). A size is 1 to 2000 a side (a fraction rounded); one off that range, and any while the
  drawing takes no size, is refused (a `Refusal`, which the prompt's answer says in a bubble); the size the drawing
  has, and words that are no size, change nothing. The picture stays at its top left: a larger size adds paper, a
  smaller one crops (`_setDrawingExtentNoSettle`, through the one core an undo and a redo take,
  `_takeDrawingSizeNoSettle`). A size change is a step of its own (§8).
- **The close asks** whether anything is painted (`ImageWdgt.hasStartingContentBeenChangedByUser`, the drawing's
  `anythingPaintedYet`).

## 2. A stroke is a press of one glass

The paint surface, `CanvasGlassTopWdgt` ("the glass", over the drawing's canvas), owns the six pointer handlers as
CLASS methods. A STROKE is a press, and those handlers are its
whole life: each maps its point ONCE, through the canvas's `drawingPointAt` (the one mapping, which a stamp's
caller maps the stamped widget's top left through too), to a drawing pixel before any tool code sees it, and calls
the tool's HOOKS, each of which a tool may leave out:

- `pressBegan`, while a tool is in reach ([`toolbars.md`](toolbars.md) §4.2): on the glass's PENDING STAMP (§4), the press is kept and opens
  no stroke, so its release puts the caret back in the text; anywhere else on the glass, the pending stamp, if
  there is one, is COMMITTED first, a step of its own, then the press takes the tool up (`_takeUpToolInReach`),
  opens a STEP on the canvas (`beginStep`) and the stroke, started at that pixel (`strokeStart`) with no length run yet
  (`strokeLength`), a TRAIL of the points it has run through, each with its run (`strokePointAt` reads it), and a
  random source of its own (a `SeededRandom` seeded with the drawing's next stroke number,
  `StretchableCanvasWdgt.nextStrokeSeed`, so the same strokes on the same drawing draw the same numbers), then
  `strokeBegan point`.
- `pressMoved`, with a stroke open on this glass and a point other than the stroke's last: the point joins the
  trail, `strokeMoved point`, the stroke's length takes in the step from its last point, and the point becomes the
  stroke's last
  (`previousPoint`). A pressed move at the stroke's last point does
  nothing: the pointer re-sends a pressed move at a standing position every cycle, and paint is a function of the
  pointer's events, never of the clock, so a stroke held still paints once, whatever its ink. With none open here (a stroke begun on another drawing passing over, a press that is not
  primary) the move lays no paint: it is a hover, so ink stays on the drawing its stroke began on.
- `pressEnded`: the feedback goes (a shape's preview never outlives the release that paints it, nor waits for a
  move that, under a finger, never comes), `strokeEnded point`, then the stroke and the step close (`endStep`)
  whatever the hook did.
- `pressCancelled` (a scroll took the press, a lift, an abort, a close: the pointer's ending contract): no hook
  runs, and the canvas puts the drawing back as the step found it (`cancelStep`): its pixels, and on a drawing the
  step found never painted what a first paint sets, so a cancelled first stroke leaves it as never painted.
- `hoverMoved`, a move that lays no paint: takes the tool up, then `hovered point`, unless the hand carries a
  widget, whose drop is what a person aims then, or the pointer stands on the pending stamp, where a press types
  rather than paints.
- `hoverExited`: the feedback goes and the run BREAKS, so the stroke's next point over the glass starts it again
  and no join crosses the drawing where the pointer never went.

The step is what an undo takes back: the canvas keeps the picture as the step found it, and its close keeps, in the
drawing's history, what the step changed (§8).

## 3. The paint verbs

A hook paints only through the glass's PAINT VERBS (its `#: paint verbs` category), in whole drawing pixels:
- **reading**: `ink` (its nearest holder's of the ink), `paper` (the drawing's, `CanvasWdgt.paperColor`), `penSize`
  (the tool's `sizes` at its nearest holder's size step), `previousPoint`, `strokeStart`, `strokeLength` (the
  stroke's run so far: the distances between its points, a run the pointer broke adding nothing across the gap),
  `strokePointAt(length)` (the stroke's point that far along its run, on the trail between the two points it falls
  between, the point being painted among them during `strokeMoved`: the press's pixel at 0 or less, the last point
  past the run's end; whole along a row or a column, since it multiplies before it divides; a point between pixels
  is taken at its pixel by every painting verb), `drawingExtent`, `random` (the stroke's seeded source: never `Math.random`, whose numbers differ at every run) and
  `pixelAt` (a pixel's colour, read with no step);
- **painting**, each laid in whole pixels through the canvas's one painting door, `getContextForPainting`, told
  the rectangle it covers (by integer `fillRect` framed in drawing pixels; the fill in the painting's own device
  pixels), so every backend lays the same pixels and a step keeps exactly what it changed: `dot`, `segment` (the integer line between two pixels, both ends included, the round nib
  stamped at every step), `dots(points, ink)` (a pixel at each point, the whole run laid at once: the door told
  once, the box they span, and a pixel named twice laid once, one layer of a translucent ink -- for a tool that
  works out many single pixels at a time, where a `dot` apiece asks the door again for each), `sprayAt` (one-pixel
  dots at whole offsets inside a disc, drawn from `random`), `fillAt`
  (the region joined side by side and above and below to a pixel, within a tolerance of its colour in every
  channel, 64 unless told: `StretchableCanvasWdgt.fillFrom`, read and flooded in the painting's own device pixels,
  so a line one drawing pixel wide holds it at every pixel ratio), `shape(kind, from, to, ink, size, filled)` (a
  line, or a rectangle, an ellipse or a rounded rectangle in the box of its two corners, both included: filled, or
  a ring `size` thick, the shape less its erosion by `size`, so a ring is closed and holds a fill) and `polygon` (a
  closed outline of segments, or its inside by scanlines through the pixels' centres), `stamp(widget, at)` (a
  widget's picture, with no shadow, its top left at a drawing pixel: the canvas's one stamp verb,
  `stampPictureOf`); and, laying nothing yet, `openPendingText(at)` (a pending text there, in the ink and at the pen's size as they stand
  as it opens); and, for what no verb says,
  `paintContext`, the drawing's own context, through the door told no rectangle, so its step keeps the whole drawing;
- **choosing**: `setInk` (the nearest ink holder's ink becomes a colour) and `armPreviousTool` ([`toolbars.md`](toolbars.md) §4.1);
- **feedback**, on the glass's own raster, never on the drawing: `previewDot` (the nib's outline, in
  `Theme.paintPreviewOutline`), `previewShape` and `previewPolygon` (what the painting verb with the same arguments
  would lay) and `clearPreview`.

Every painting verb but `stamp` lays whole pixels by integer rules, the same on every engine: a stamp lays the
widget's own picture as its engine painted it (`StretchableCanvasWdgt._paintImage`), and `paintContext` lays
whatever the tool draws with it. A point is taken at its pixel, a
size at its nearest whole pixel, 1 at least (`_wholeSize`). The nib `size` across is the ellipse inscribed in a
`size` by `size` box centred on its pixel (`_nibRows`: size 6 covers from 3 before its pixel to 2 after, size 1 the
pixel alone). An ellipse is the pixels whose square's centre lies strictly inside it, measured at doubled whole
coordinates (`_inEllipse`); a rounded rectangle's corners are rounded at 8 drawing pixels, or half its shorter side
where that is less (`_roundedRectangleSpans`); a polygon's inside is the pixels whose centres lie between its edges'
crossings, even-odd, a crossing at a pixel's centre taking that pixel (`_polygonRuns`).

The paint tool cells' "Paint verbs" row opens this category (§6), so a person writing a tool reads the vocabulary
where it is defined.

## 4. The pending stamp

The glass holds at most one PENDING STAMP (`pendingStamp`, a field naming its child, so a save keeps it and a copy
names its own): a widget over the drawing, not in it yet — the text the text tool opens (`openPendingText`, at the
stroke's RELEASE, so the click lands on the glass and the drawing takes the focus) — typed in at once and always in place (`alwaysEditsInline`: never a pop-out prompt), the style
the drawing hands the text tools (`StretchableCanvasWdgt.textStyleSubject`, [`toolbars.md`](toolbars.md) §5.1), and refusing the lift
(`lockToPanels`: a grab climbs to the glass, which rejects drags), and going where the drawing goes, at its offset
from the drawing's top left (the drawing's layout moves its glass with the glass's children:
`StretchableCanvasWdgt._reLayout`). The next press on the glass off it, while the glass owns the drags that start
on it (a tool in reach, `ownsDragsStartingOnMe`), COMMITS it:
its picture is stamped into the drawing with no shadow, where it shows, then it is destroyed; Esc while it is
typed in CANCELS it (the caret's `cancel`, escalated to the glass); a press elsewhere only ends its edit. Its
arrival and its leaving are announced (`WorldWdgt.noteStyleChanged` of the drawing), the field cleared in one
place, as it leaves (`_reactToChildRemoved`). A press that would commit one whose letters are not in yet waits in
the input queue, as a drop does (`ActivePointerWdgt.pressWouldBakeColdText`, [`input-and-gestures.md`](input-and-gestures.md)).

Every picture laid into a drawing goes through the canvas's ONE stamp verb, `StretchableCanvasWdgt.stampPictureOf`:
a widget dropped on the drawing (with its shadow), a committed pending stamp and a recipe's `stamp` (with none). A
widget not shown is not stamped, and a picture that lays no pixel records no step (`_laysNoPixel`).

## 5. A tool is a recipe of members

- **A tool is MEMBERS**: a record of member name → CoffeeScript source, each a function literal or a value written
  as code, which the surface carries as its own instance members — the hooks the glass calls (§2), any helpers
  they call, and `sizes`, the pen's pixels at the three size steps a holder may hold. The stock tools are the records of
  `DrawingTool.stockRecipes` (pencil, toothpaste, spray, eraser, fill, color picker, line, text, rectangle, ellipse,
  filled rectangle, filled ellipse), answered by `DrawingTool.stockMembers`. The toolbox shows a cell for each key of its
  ROSTER, a table (`PaintToolbarWdgt._toolFaces`: key → the icon class of its face, in strip order), then a cell for
  each of the person's own tools (§6), each cell named by its key (its tooltip and its overflow row, whatever its
  face would say). Each record's first
  member, the one "Edit code" opens, starts with a comment line naming the verbs the record uses, and the build's
  syntax gate compiles every stock member as a tool compiles it (`STOCK_RECIPE_UNCOMPILABLE`), so a stock recipe
  that does not compile fails the build, not a person's first stroke. "No tool" is the absence of tool members.
- **The person's tool for a key** is one object, a `DrawingTool` (`src/authoring`), kept on the person
  (`User.drawingTools`) and made by `DrawingTool.of key` from what the key means now: a stock key its stock members,
  which no edit changes, a key of the person's own tools that tool's members (§6), made again whenever that
  meaning is another record than the one it was made from. Its own
  members ARE the tool, each a function kept with its source; every other member it has is its base's,
  `DrawingToolBase`, which services the instance edit protocol (the inspector's: `MemberRef`'s header), so the
  inspector edits a tool as it edits a widget's members — with no run rows: its members run with `@` the paint
  surface, so a tool answers no run verb. A tool and its palette button share one name (`"pencil tool"`,
  `DrawingToolBase.colloquialNameForKey`). A member whose text cannot be made (it does not compile, or it throws as
  it is evaluated: a field holding a lazy part's class, loaded where the part is not) stands on the tool as a
  STAND-IN, a function that does nothing and keeps the person's text as its source (`DrawingToolBase._standInFor`):
  the making tries every member, remembers the record first, and rethrows the first failure once (the asking
  gesture's catch says it in the Error log), so the tool's own door (its button's menu and its "Edit code" row) opens
  afterwards; the inspector shows the text, a Save of mended text makes the member, and the person's record keeps the
  text throughout. No surface gets a stand-in: its take-up fails the same text once and leaves the member off ([`toolbars.md`](toolbars.md) §4.2).
- **No member takes a name the paint surface already answers**, owned or inherited
  (`DrawingToolBase.nameTheSurfaceAnswers`: `name of CanvasGlassTopWdgt.prototype`): every member is put on
  each surface that takes the tool up as an own member and deleted from it at the next change of tool, so under
  such a name it would stand over the surface's own (`hoverMoved` / `pressMoved` over the class entries that take
  the tool up; `width` over the surface's own `width()`) or overwrite a field of the surface's and then
  delete it (`bounds`, `parent`). The one rule is asked at TWO doors and no third: the gestures that make a member
  under a new name, which refuse it, throwing the words the person reads (Add…, Duplicate…, Rename…: `DrawingToolBase._refuseAsAToolMemberName`),
  and the surface's take-up, the point of damage, which never puts such a member on a surface, whatever brought it
  into the tool (a loaded file's tools, vetted only by their shape: [`toolbars.md`](toolbars.md) §4.4, the load; code run elsewhere). A record carrying
  one is inert on every surface; the inspector on the tool still lists the member, and its Remove removes it.
- **The stock tools' sizes** (each `sizes`, the pen's pixels at the steps 1, 2 and 3): the pencil 1, 4, 12; the
  toothpaste 10, 18, 30; the spray 8, 16, 28, the radius of its disc, up to twelve dots at each press and move; the
  eraser 6, 14, 30, laying `paper`; the line and the rectangle and ellipse outlines 1, 4, 12, each previewed while
  dragged (`previewShape`) and painted at the release (`shape`); the text 12, 18, 28, the pending text's size. The
  filled shapes take no size (they pass 1, which a filled run ignores); the fill floods at the tolerance 64; the
  colour picker takes a pixel's colour as the ink and hands the tool back (`setInk`, `pixelAt`, `armPreviousTool`).
  A tool TAKES A SIZE exactly when its record has `sizes` (`DrawingTool.takesASize`, read from the record the key
  means, never by making the tool), which is what the colour band's size dots dim by ([`toolbars.md`](toolbars.md) §4.1).
- **The toothpaste** is Ward Cunningham's from Tektronix Smalltalk, after Ken Knowlton's dithered spheres: a tube of
  the ink laid with the nib along the stroke, lit from the upper left by a shine of the PAPER (`shineAt`): on each
  pixel of the nib round a point, the paper where the pixel lies nearer the light's centre, 2/7 of the tube's width
  up and left of the middle (in half pixels, rounded), than half the tube's width cut by the pixel's own threshold
  (`speckle`, 0 to 15, a hash of its place), all in whole numbers, so every backend lays the same pixels and the
  shines laid along the stroke agree where they overlap; the painting holds the ink and the paper and nothing
  between. The shine is laid a tube's width BEHIND the tip, at every whole pixel of the run (`shineAlong` over
  `strokePointAt`), so the tube still coming never paints over it, and the last tube's width at the release, so a
  click lays a sphere; laid by the run and never by the device's moves, the same path paints the same pixels however
  many moves deliver it. The discs of one run overlap all along it (at size 30 a pixel is lit some 27 times), so
  `shineAt` only GATHERS its pixels and `shineAlong` lays the run's at once with `dots`, each once.

## 6. The person's own tools

- **A stock tool is never edited: the person's own tools are VARIANTS of the stock ones**
  (`User.drawingToolVariants`, an ordered list of `{key, basedOn, number, members}`: `"spray 2"` is the spray's
  second, its `basedOn` the stock key its family starts at). The tool button's "Edit code" row, in a palette docked or
  floating (its `_memberToEdit`, `Widget.inspectMemberToEdit`; in user mode the first row of the menu a right-click or
  a finger's hold on the cell opens), opens the inspector on the person's tool for that key, its FIRST member chosen
  (`Widget.spawnInspector`'s `member:`), naming the holder a press on that cell arms (`holder:`, its window, else
  the person). The inspector's door tells the tool that holder as it opens (`DrawingToolBase.noteEditDoorOpenedFor`,
  kept as a `WeakRef`, since a tool holds no widget), and every other door tells it none — "Open in a new
  inspector", a step of an inspector browser (`InspectorBrowserWdgt.showChoice`) — so the last door opened on a
  tool is the one its next variant is armed by. A Save
  there compiles the member as typed and keeps it only if it can be written back as text (a function literal, or a
  value with a code form: `DrawingToolBase.injectProperty`); then the tool writes itself to the person
  (`DrawingToolBase.sourceChanged`), one of two ways. The person's own tool for its key is REWRITTEN in place
  (`User.rewriteDrawingToolVariant`). Any other — a stock tool, whatever the gesture (Save, Add…, Duplicate…,
  Rename…, Remove all end there), or a tool that is no longer the person's own for its key — becomes a NEW variant
  of its family (`User.addDrawingToolVariant`: its number one more than the highest its family has standing, 2 while
  it has none), and the same object is RE-KEYED as it, so the open inspector goes on editing it and reads its new
  name (`InspectorWdgt.noteSubjectsNameMayHaveChanged`, "spray 2 tool"); the person's next ask of the stock key makes
  a fresh stock tool, and the holder the door came from, while it stands, holds the variant. The record keeps exactly
  the members that can be read back as text, the same test the Save asks (`DrawingToolBase._sourceOfMember`): a
  member with no source to state, which only code run elsewhere can stitch onto a tool, is left out, stays on the
  tool for the session and reaches no drawing. Every surface using that key takes the edit up at its next use.
- **A variant's cell** wears its original's face with its number TYPED at the lower right, 1 px inside the plate, on
  a knockout of the colour behind it, read as it paints (`ToolVariantNumberWdgt`, the theme's `toolVariantNumber`
  role: Arial 11 px bold). Every paint tool cell's menu adds "Paint verbs", the code browser opened on
  `CanvasGlassTopWdgt` at its `paint verbs` category (`MenusHelper.openCodeBrowserAt`, through the browser's own walk),
  and a verb selected in a recipe's code leads to its declaration through the text's "Find in code" row, offered there
  though the recipe names no code receiver ([`visual-design-system.md`](visual-design-system.md), beside Find…);
  a variant's adds "Duplicate tool" (a new variant with a copy of its members, armed nowhere) and "Remove this tool"
  (`User.removeDrawingToolVariant`: every window holding it — `FrameWdgt.instances`, the bin's and the shelf's among
  them — and the person fall back to its original, and a tool held before that names it names the original). Both
  modes offer the same rows (`CodeInjectingSimpleRectangularButtonWdgt._addPaintToolMenuEntries`).

Every toolbox of the person's shows their own tools by its keyed roster ([`toolbars.md`](toolbars.md) §4.3). The person's own tools
are saved with the world, in the person's record, and a load states them before the object table is read
([`toolbars.md`](toolbars.md) §4.4, the load; [`serialization-duplication-reference.md`](serialization-duplication-reference.md)
§11, the world section's `users`).

## 7. One seeded random source

`SeededRandom` (`basic-data-structures`) is the house's ONE random source wherever what it draws must come out the
same again: the same seed answers the same numbers in the same order on every engine (mulberry32: one 32-bit
integer state, integer steps through `Math.imul` and shifts, one exact division into [0, 1)). A stroke's `random`
is one, seeded at its press with the drawing's next stroke number (`StretchableCanvasWdgt.nextStrokeSeed`, counting
`strokesBegun`, a field saved and copied with the drawing; an undo does not count back), so the same strokes on the
same drawing draw the same numbers, and `random` asked before any press draws from the count as it stands. The
plots' sample data draw from it too. `Math.random`, whose numbers differ at every run, is a stink held at its count
(`math-random`, [`lint-and-static-checks.md`](lint-and-static-checks.md)).

## 8. A drawing's history

A drawing's canvas answers the undo protocol for its picture ([`toolbars.md`](toolbars.md) §5.4: the protocol, what an undo acts
on, the cells, the keys).

- **A drawing's history** (`DrawingHistory`, a plain class the canvas makes at its first step, `_history`, in both
  `@serializationTransients` and `@copyTransients`: a loaded or copied drawing has nothing to undo, and the
  original keeps its history) holds two lists of steps, linear (a new step drops the redo list) and capped, at each
  step recorded, at 32 MB of step pixels (`DrawingHistory.MAXIMUM_BYTES`), the oldest dropped first, the newest
  always kept. Between records the lists may hold more: a size step swapped by an undo or a redo keeps the
  painting it replaced, which may be the larger, until the next record trims them. A step
  holds pixels, never a widget: a PAINT step is the rectangle of physical pixels its painters touched (the step's
  damage, rounded outward and clipped to the painting) cut from the copy `beginStep` took; a SIZE step is the
  whole painting, grid and extent the change found. A step is one press to release on the glass (§2), one
  stamp (`stampPictureOf`, the one stamp verb: a dropped widget, a committed pending stamp, a tool's `stamp`; a step
  of its own unless one is open, and none for a picture that lays no pixel), one clear (`clear`, the drawing's paper
  or a colour laid over all of it: a step of its own unless one is open, and none for a drawing never painted
  cleared to its paper) and one size change (`setDrawingExtent`); a step that touched no pixel records nothing, and neither does a cancelled one, nor one whose painting took
  another size while it stood open. An undo SWAPS the step
  with the drawing, so the step holds what it replaced and a redo takes that back (the world's key route sends
  the verb and the canvas refuses it when it has nothing); a size step goes through the
  one private core the change itself goes through (`_takeDrawingSizeNoSettle`), so neither records again. Pixels
  and size only: what a first paint sets (the grid, the page's ratio, `anythingPaintedYet`) is given back by a
  cancel, never by an undo, so a drawing whose every step is undone still reads as painted. Neither runs while a
  step is open: a stroke under way owns the painting until it closes.

## 9. Writing a paint tool

**A stock tool.** Add its recipe to `DrawingTool.stockRecipes` under a new key: the hooks it uses (§2), speaking
  the glass's paint verbs, its first member's text opening with the comment line naming those verbs, `sizes` if it
  reads `penSize`, no member under a name the surface answers (§5); the build compiles it. Then add its key and
  its face's icon class to the toolbox's roster (`PaintToolbarWdgt._toolFaces`, in strip order): the toolbox makes
  its cell, named by its key, its face built in `toolbarGlyph`. Nothing else: holders, take-up,
  transfers and the refresh are keyed generically.

**A person's own tool** needs none of this: an edit of a tool through its cell's "Edit code" makes one (§6), and the paint verbs are its
vocabulary (§3).

## 10. What guards it

SystemTests:

- the drawing at its own size: `SystemTest_macroDrawWindowOpensShowingItsWholeDrawing`,
  `SystemTest_macroDrawingLargerThanItsWindowScrolls`, `SystemTest_macroStrokeOnAScrollingDrawingPaintsAndDoesNotScroll`,
  `SystemTest_macroDragPansTheDrawingWhenTheToolIsDown`, `SystemTest_macroDrawingKeepsItsPixelsWhenItsWindowResizes`,
  `SystemTest_macroCanvasSizeGrowsAndCropsADrawing`, `SystemTest_macroDropAroundOrOnAScrolledDrawingStampsIt`,
  `SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize`, and a canvas out of any page
  (`SystemTest_macroADrawingOutOfAnyPageKeepsItsStrokes`);
- the stroke: `SystemTest_macroAStrokeHeldStillPaintsOnce`, `SystemTest_macroFastPencilStrokeHasNoGaps`,
  `SystemTest_macroACancelledStrokeLeavesNoPaint`, `SystemTest_macroHoverOverAFreshDrawingThrowsNothing`,
  `SystemTest_macroPencilAndEraserPaintAtTheirSizes`;
- the tool-code save and its refusal of a member under a name the surface answers: `SystemTest_macroToolCodeSaveRefusesCodeThatDoesNotCompile`;
- the paint verbs (§3), each reached by a recipe of its own: `SystemTest_macroPaintVocabularyReachesEveryVerb`;
  and the stock tools that compose them: the spray's dots set by the stroke's number
  (`SystemTest_macroSprayPaintsTheSameDotsForTheSameStroke`), the toothpaste's tube, its shine, its lag and its
  independence of the device's moves (`SystemTest_macroToothpasteLaysAShinyTube`), the fill held by a one-pixel line
  (`SystemTest_macroFillStopsAtAOnePixelLine`), the picker taking the ink and giving the tool back
  (`SystemTest_macroPickerTakesTheInkAndGivesTheToolBack`), the line's preview and its paint
  (`SystemTest_macroLinePreviewsThenPaints`) and the shapes inside their drag
  (`SystemTest_macroRectanglePaintsInsideItsDrag`, `SystemTest_macroEllipsePaintsTheInscribedRing`,
  `SystemTest_macroFilledShapesPaintTheirWholeBox`);
- the pending stamp: `SystemTest_macroTextToolTypesOnADrawingAndAPressCommitsIt`,
  `SystemTest_macroEscCancelsAPendingText`, `SystemTest_macroPendingTextStampsNoShadow`,
  `SystemTest_macroColdPendingTextStampsItsLetters`, `SystemTest_macroAPendingTextCannotBeCarriedOff`,
  `SystemTest_macroASavedDrawingKeepsItsPendingText`, `SystemTest_macroBoldActsOnAPendingText`,
  `SystemTest_macroUndoWhileTypingIsTheTextsThenTheDrawings`; the stamp verb on a drop still waiting for its letters:
  `SystemTest_macroColdTextDroppedOnADrawingStampsItsLetters`;
- the person's own tools: `SystemTest_macroFirstSaveOfAStandardToolMakesAVariant`,
  `SystemTest_macroAVariantCellShowsItsNumber`, `SystemTest_macroDuplicateAndRemoveAVariant`,
  `SystemTest_macroRemovedVariantFallsBackToItsOriginal`, `SystemTest_macroVariantsReachEveryToolboxOfThePerson`,
  `SystemTest_macroVariantsAreSavedWithTheWorld`, `SystemTest_macroEditCodeRowOpensTheToolsFirstMember`,
  `SystemTest_macroPaintVerbsRowOpensTheVocabulary`, `SystemTest_macroToolMemberThatCannotBeMadeErrsOnce`, and the vocabulary's acceptance test, six tools a person makes
  in a few lines each over the paint verbs: `SystemTest_macroSixVariantsInAFewLinesEach`;
- a drawing's history: the undo tests of [`toolbars.md`](toolbars.md) §9.

The build compiles every stock recipe member (`STOCK_RECIPE_UNCOMPILABLE`,
[`lint-and-static-checks.md`](lint-and-static-checks.md)).

Macro authors: `src/macros/MACRO-PATTERNS.md`, "Paint", teaches how a test opens a Draw window, arms a tool, draws a
stroke under both pointers and reads a drawing's pixels.
