# Paint — the drawing, its strokes and its tools

What a Drawings Maker (Draw) holds and how a person paints, on a drawing and on any surface that takes marks: the
drawing and its pixels, the stroke, the mark a stroke leaves off a drawing and its undo, the paint verbs, the pending
stamp, a tool as a widget class, the person's own tools, the one seeded random source and a drawing's history.
Present tense, verified against `src/` on 2026-12-22. WHO a tool works for — the holders of a
drawing choice, the tool asked for at use, docking a toolbar of drawing choices, the keyed roster — is
[`toolbars.md`](toolbars.md) §4, and the undo protocol a drawing answers is its §5.4. The rulings this describes,
the alternatives they rejected and the measurements behind them live in `docs/plans/paint-app-plan.md` (§0.5
decisions D1–D16, §8 rejected alternatives, §9 the architecture questions ruled),
`docs/archive/paint-tools-as-classes-plan.md` (a tool as a class) and
`docs/archive/marks-as-widgets/marks-as-widgets-plan.md` (a tool as a widget class, the stroke the hand lays, a mark
kept off a drawing and its undo: its §5 decisions, §10 rejected alternatives).

**The rule in one paragraph.** A drawing is pixels at its own size; a tool is a CLASS, a widget class that
subclasses `MarkWdgt`, whose few members speak the paint verbs it inherits, each shape laid in whole pixels by
integer rules the same on every engine. The hand lays the stroke, the drawing holds its pending stamp; the hand
makes a MARK at each press on a SURFACE with a tool in its reach, an instance of the tool class its holder names,
which holds that stroke; at the release a drawing takes the stroke into its painting as one step of its history,
while the desktop, a plain panel and a Maker's page being edited keep the mark itself, a widget standing where it
was drawn. A program lays the same stroke by a call, on the same path.
A stock tool's class is not edited from its cell: "Make my own" makes a subclass of it, a class like any other,
which every toolbox of the person's shows. Every stroke, stamp and size change on a drawing is a step its history
can take back, and every widget a person newly makes on any other surface, a kept mark among them, is one that
surface's history can take back.

---

## 1. The drawing

- **One funnel.** `ImageWdgt.openInWindowAt(position)` opens a fresh Drawings Maker in a window of
  `ImageWdgt.windowExtent()` (680 × 666) around a fresh drawing of `freshDrawingExtent()` (542 × 441), shown whole at
  1:1 beside its docked toolbox and colour band (`_toolbarClasses`: `PaintToolbarWdgt` on the left,
  `PaintColorsToolbarWdgt` along the bottom). Every opener of a fresh drawing comes through it (the Draw app, the demo
  menu). The window opens holding the tool the person holds, else the pencil ([`toolbars.md`](toolbars.md) §4.4, a
  new drawing).
- **What it holds.** Its payload is a `DrawingViewportWdgt`, a pane whose plane holds ONE page, a
  `StretchableWidgetContainerWdgt` over the drawing's canvas, a `StretchableCanvasWdgt`. A stroke on it is the
  hand's (§2), and its children are only what it shows for a while: the mark of a stroke open on it (§2), a pending
  text it holds (§5) and the tool's feedback (§4). Each part a person can take away leaves a fresh one behind, by the
  one rule every holder keeps ([`widget-authoring-guidelines.md`](widget-authoring-guidelines.md), "A holder that keeps
  a part"): a page that leaves the pane, a blank page; a drawing that leaves its page, a blank drawing
  (`freshPageOfMyKind`) — as a sheet does its Sheets window. The drawing shows at its
  own size: a window smaller than it scrolls it, a larger one shows it whole with the pane around it, and no window
  size scales the picture. The page stands the theme's `drawingPaneMargin` (8) in from the pane, inside the room the
  window keeps round the pane; the pane is white in view mode and the edit-mode tone while edited. The drawing's
  edge is the canvas's border, kept except while the pane scrolls the drawing both ways
  (`StretchableCanvasWdgt._keepsItsBorder`) ([`viewports-and-planes.md`](viewports-and-planes.md), the drawing pane;
  [`visual-design-system.md`](visual-design-system.md) §4.10).
- **Drawing pixels.** The drawing's GRID, `drawingExtent`, is fixed at the first paint (`extentWhenCanvasGotDirty`)
  and is the canvas's extent before it. ONE mapping takes a point of the canvas's plane to a drawing pixel,
  `drawingPointAt` (the pixel whose square holds the point), and one takes it back, for what is placed over a pixel,
  `planePointOf` (the pixel's top left, rounded up so it maps back to the pixel wherever the drawing shows at its
  size or larger); a stroke named in drawing pixels passes through each pixel's centre (`planePointAtCentreOf`,
  which maps back to the pixel at every scale).
- **The first paint** fixes the grid at the canvas's extent and marks the drawing painted (`anythingPaintedYet`)
  wherever the canvas stands, in a page or out of any (a canvas picked up alone): the canvas shows its painting, and
  a resize keeps it, only once it is marked. A paint on a page holding no ratio also locks the page's ratio to the
  canvas's shape (`getContextForPainting`, `StretchableWidgetContainerWdgt.setRatio`). A stroke reaches the painting
  only at its release (§2), so a first paint is a first stroke's release, a stamp or a clear, and a cancelled stroke
  sets nothing. The painting is `behindTheScenesBackBuffer`, in physical pixels (`ceilPixelRatio` of them
  across a drawing pixel), and what shows is that painting drawn at the canvas's extent. A program reads it at
  drawing pixels, one (`paintingColorAt`) or the whole drawing (`drawingPixels`, an ImageData the drawing's size),
  each the painting's pixel at the square's top left, so a read is the same at every pixel ratio.
- **What shows is kept until the painting, or the code drawing it, changes.** The canvas shows its painting through
  a second buffer at its extent (`backBuffer`), and draws the painting into it only when what it shows is STALE
  (`_shownIsStale`): when the painting changed, the buffer is new (`_createNewFrontFacingBuffer`), or code changed
  under it (below). Every writer of the painting says so through ONE private member, `_paintingChanged` — the
  painter's funnel (`getContextForPainting`), an undo's or a redo's swap, a new size — and never through
  `_changed()` alone; any other paint
  of a painted canvas is answered from the kept buffer (`_createRefreshOrGetBackBuffer`). So what moves over a
  drawing (an open stroke's mark, the pen's outline, a shape's preview, a carried widget, a menu) costs by what
  moves, not by the picture: a scaled drawing redraws itself at each pointer move otherwise. A tool lays paint through its verbs, or through the
  context a verb hands it, in the same call: a context kept and written into later says nothing. The flag is neither
  saved nor copied, so a restored or a copied drawing starts stale. One writer cannot say so: a restored painting's
  saved pixels land after the restore, when its `$Canvas` record's decode does (`Deserializer`), so a restored
  drawing keeps no buffer (`_paintingMayStillArrive`) until its painting next changes; until then it draws its
  painting at every paint. A buffer that is not the canvas's extent at its pixel ratio is made again, whatever
  resized it. And a code change makes what shows stale: the kept buffer was drawn by code that may have changed, so it
  is stamped with the code version it was drawn at (`_shownCodeVersion`), as every cache filled by running code is
  ([`widget-authoring-guidelines.md`](widget-authoring-guidelines.md), "A cache of what code computed"), and an edit
  of the drawing's display code shows at once. A drawing never
  painted shows its paper, filled at every paint.
- **Rasters are made at use**: a drawing laid out but never shown has no painting. The canvas's painting funnel
  makes the painting at the first paint (`getContextForPainting`), and a tool's outline stands in a widget of its own
  that the world makes when one is declared (the feedback, below), so a drawing that appears under a resting pointer
  can be hovered, and painted, before anything has drawn it.
- **Its size.** One funnel, `setDrawingExtent`, which a program calls and the "Canvas size…" prompt's answer reaches
  (`canvasSizePopout`, offered while the page places itself and the drawing is not in view-mode content,
  `_takesADrawingSize`; its answer, two whole numbers with an `x` or a `×` between them, read by
  `setDrawingExtentFromText`). A size is 1 to 2000 a side (a fraction rounded); one off that range, and any while the
  drawing takes no size, is refused (a `Refusal`, which the prompt's answer says in a bubble); the size the drawing
  has, and words that are no size, change nothing. The picture stays at its top left: a larger size adds paper, a
  smaller one crops (`_setDrawingExtentNoSettle`, through the one core an undo and a redo take,
  `_takeDrawingSizeNoSettle`). A size change is a step of its own (§9).
- **The close asks** whether anything is painted (`ImageWdgt.hasStartingContentBeenChangedByUser`, the drawing's
  `anythingPaintedYet`).

## 2. A stroke is the hand's, or a call

A STROKE is a press the hand lays (or a program's call, below). A primary press — neither the right button nor Ctrl
— with a tool in reach is that tool's stroke: the hand climbs from the widget the press meets to the SURFACE it lays
on (`ActivePointerWdgt.strokeHostOf`: the first widget up that takes marks, `takesMarks`, below; none from editor
chrome, from a widget a tool is still making — the drawing's pending stamp,
§5 — or past a window's edge), and the tool is the class the surface's holder of the tool holds
([`toolbars.md`](toolbars.md) §4.2). Such a press is booked on no widget: no pane, holder or receiver takes it, its
release is no click and a finger's hold opens no menu, and a finger draws at once ([`input-and-gestures.md`](
input-and-gestures.md), "What a drag means"). The press makes a mark, `new toolClass`: a widget that holds the
stroke's state, runs its HOOKS, each of which a tool may leave out, and, while its stroke is open, stands on its
surface and lays on a raster of its own (the open mark, below). The hand hands it each point, and the mark maps it
ONCE, by the one rule every point of a stroke is taken by (`MarkWdgt._gridPointOf`: a drawing's `drawingPointAt`, the
one mapping a stamp's caller maps the stamped widget's top left through too; on any other surface the plane unit
counted from its top left, "The surfaces" below), to a pixel of its surface's grid before any tool code sees it. The
hand keeps it for that
press alone (`_strokeMark`) until it is destroyed at the stroke's end or cancel, so an edit of a tool's class reaches
the next stroke through the class itself:

- the PRESS (`ActivePointerWdgt._beginHostedStroke`): the press is armed at once under every pointer
  (`_pressArmedForMouseSemantics`), the feedback goes, the hover's mark goes, the surface is raised as a press raises
  what it lands on, then the mark is made and its stroke opened at that pixel (`MarkWdgt.beginOn`: the surface is told
  a stroke opens, `aStrokeOpens`, on which a drawing COMMITS its pending stamp, a step of its own, and opens no step;
  the mark stands on the surface as its front child, its box at the press the least a widget takes, 5 by 5 plane
  units (`Widget.minimumExtent`); then the stroke opens): started there (`strokeStart`) with no length run yet
  (`strokeLength`), a TRAIL of the points it has run through, each with its run (`strokePointAt` reads it), and a
  random source of its own (§8), then `strokeBegan point`. The mark's class is the one in reach AT THE PRESS: the
  colour picker, which hands the hand back inside its `strokeBegan`, keeps the rest of its press.
- each PRESSED MOVE (`processPointerMove`, once the move is dispatched): the stroke REACHES the point
  (`MarkWdgt.goTo`), wherever the pointer is — over its surface, off it, over another surface: its pressed moves
  reach no widget while the stroke is open, nothing hovers or shows on another surface (`_showTheToolInReach` asks
  nothing then), ink stays on the surface the stroke began on, and the surface's grid cuts what falls off it, so a
  stroke that leaves its surface and comes back is joined where the pointer went. A point other
  than the stroke's last joins the trail, the feedback goes, `strokeMoved point` runs, the stroke's length takes in
  the step from its last point, and the point becomes the stroke's last (`previousPoint`). A pressed move at the
  stroke's last point does nothing: the pointer re-sends a pressed move at a standing position every cycle, and paint
  is a function of the pointer's events, never of the clock, so a stroke held still paints once, whatever its ink.
- the RELEASE (`_finishHostedStroke`): the feedback goes (a shape's preview never outlives the release that paints
  it, nor waits for a move that, under a finger, never comes), `strokeEnded point`, then, whatever the hook did, the
  stroke has one of three endings (`MarkWdgt.finishAt`): a mark that laid nothing is destroyed alone; on a surface
  that keeps what arrives on it as paint (`keepsArrivalsAsPaint`: a drawing) the drawing TAKES the mark as its paint (`takeAsPaint`:
  the mark's raster laid into the painting pixel for pixel, as ONE step of its history, which keeps the box the
  stroke laid, `strokeLaidBox`) and the mark is destroyed; on any other surface the mark is KEPT (§3); then what a
  click on the surface does: the surface becomes the editor focus (a drawing as a whole, §9) and the menus a click there leaves are put
  away.
- a CANCEL (the browser confiscating the stroke, `processPointerCancel`; a world's teardown; the surface leaving the
  world mid-stroke, destroyed or put away, `ActivePointerWdgt._letMarksGo`, which lets the mark go as the MARK leaves
  the world, so it is destroyed once whichever way it goes): no hook runs, the feedback goes and the mark is
  destroyed (`MarkWdgt._abandonNoSettle`; `MarkWdgt.abandon` settles round it where a press finds an earlier stroke
  never released). What the stroke laid is on the mark's raster alone, so the surface is as the press found it: a
  cancelled first stroke leaves a drawing never painted.

THE OPEN MARK. While its stroke is open the mark is its surface's front child, and it is no content of it
(`isLayoutInert`: no layout counts it, a page's included), never what the pointer is over (`catchesPointerAt`: over
the mark's ink its surface is under the pointer, as anywhere else on it), and left out of a copy or a save of its
surface (`isLeftOutOfCopiesAndSaves`); it rides its surface's moves as any child does. It lays on its own RASTER,
through ONE funnel every verb of a mark asks (`_layingContext`, told the box about to be laid): whole pixels of its
surface's grid at the pixel ratio, grown by whole chunks of 64 grid pixels (`MarkWdgt.RASTER_CHUNK`) to hold each
box, cut at the grid, the mark's box the whole plane units that hold it (5 by 5 at least, so a chunk cut at the
grid's edge may reach up to 4 units past its surface, which clips it). On a drawing shown at its own size the raster
is what the mark shows; on one shown scaled the mark shows it stretched over its box, as the drawing shows its
painting. A drawing's painting is untouched until the release, so a pressed move repaints what the stroke laid, never
the drawing, and on every surface an undo or a redo is refused until the release (§3, "The undo of what is made on a
surface"; §9). What a stroke
reads of its surface (`pixelAt`, `fillAt`) is what the surface shows there as each read is made (its picture,
`pictureForMarks`, told the box it reads: `pixelAt` the one pixel, a hover's and a stroke's alike, `fillAt` the boxes
its flood grows through), never the stroke's own ink, which stays on the mark's raster until the release. The drawing's grid against its extent is read
as it stands, never kept from the press (`MarkWdgt._gridPixelsPerPlaneUnit`), so a drawing a program resizes under a
held stroke takes a later stamp at its new size. Where the mark lays a half-transparent ink, its whole stroke is
composited once over the drawing at the release, so a pixel may land a level of 255 off a stroke laid dab by dab.

THE SURFACES. A widget is a surface when it says so (`takesMarks`, false on `Widget`); the hand's climb asks it of
each widget it passes, the pressed one first, and the first to answer true is the surface. Four answer true: a drawing
(`StretchableCanvasWdgt`), and a Maker's page (`StretchablePanelWdgt`) alike, while in edit mode and in no view-mode
content; a PLAIN panel (`PanelWdgt` itself, no subclass: `@constructor is PanelWdgt`) in no view-mode content; and the
desktop (`WorldWdgt`, always: its own answer, not the icon grid's it extends, so a folder's panel takes none). A
document, a sheet, a scrolled pane, a toolbar's panel, a folder and every other kind of panel place their children and
take no marks. With a tool in reach, what stands on a surface is paper: a press on a text, a plain button or a slider's
track begins a stroke, the climb passing them; editor chrome (a window's bar, a toolbar's cell, a menu, a slider's
knob, an icon button) keeps its press, and a window stops the climb, so a stroke never reaches past one. A surface
answers what a mark on it asks (`PanelWdgt`'s `#: marks` answers, which the desktop and a page take as they are):
whether it keeps what arrives on it as paint (`keepsArrivalsAsPaint`, false), its grid (`gridExtentForMarks`: its extent, a grid pixel
a plane unit, where a drawing answers its own grid) and its paper (`paperForMarks`, a `Paper`: the background it is
shown with, which an eraser lays -- a ground colour, and over it the pattern the surface wears: the desktop's colour
under the pattern its wallpaper lays, a Maker's page its presenting fill even while it is edited, a drawing its paper
colour, flat). Every point of a stroke and of a hover is taken to the grid by ONE rule (`MarkWdgt._gridPointOf`: the
surface's own `drawingPointAt` where it has one, else the plane unit counted from the surface's top left), and the
tool's feedback back to the plane by its one inverse (`ToolFeedbackWdgt._planePointOfGridPoint`). A stroke's random
source is seeded with the surface's own count where it keeps one (a drawing's `nextStrokeSeed`), else with the number
of the pressed grid pixel (`MarkWdgt.seedOfAStrokeAt`), so the same stroke at the same pixel draws the same. Every
surface offers its PICTURE (`pictureForMarks(box)`: the ImageData of a box of its grid at the pixel ratio, undefined
where the box misses the grid): a drawing its painting, any other surface what a person sees of its plane there
(`PanelWdgt.pictureForMarks`: its `fullImage` of that box painted in PICTURE MODE, `world.paintingAPictureForMarksOf`
naming the surface while it paints, in which a widget a copy and a save leave out is painted nowhere — an open mark,
the tool's feedback, the caret, a grip — nor are the overlays, the highlights, the selection rings, the hand or the
surface's own shadow; hidden and collapsed widgets are left out as on the screen). So the fill and the colour picker
read every surface. A press that opens a stroke whose tool reads its surface (`readsItsSurface`: the fill's and the
picker's) waits on the SWCanvas page while any text's letters are not in yet
(`ActivePointerWdgt.pressWouldBakeColdText`, asking the tool class's `pressWouldReadColdText`: a trial of the read
the stroke begins with, the chunk the pressed pixel lies in, so a text never painted yet asks for its letters too;
a trial asks a chunk's picture, never the whole surface's, though a transform island that chunk meets is rasterised
whole, as in any picture of a panel), since what such a stroke reads a kept mark keeps. The text tool's
stroke asks its surface to open a text at its press (`openPendingText`): a drawing holds it PENDING (§5); any other
surface holds it as any child of its own (`PanelWdgt.openPendingText`): a TEXT BOX, made as the Text button of a
toolbar makes one (`TextWdgt.textBox`: editable, its letters fitting its box both ways), in the ink, started as one
line at the pen's size and typed in at once. While that first edit lasts its box follows its letters
(`TextWdgt.boxFollowsItsLetters`), a line of two words or more measured with the space soft wrap reads after it, and
a page that records its place is told the new box at once ([`layout.md`](layout.md) §4.2, the record law); once the
edit ends it is an ordinary text box, whose handle and whose page's resize scale its letters. Letters typed while the
page shows it at another size may come back a size smaller. An empty text box of either making shows the largest size
whose one line fits its box (`StringWdgt.searchLargestFittingFont`), so its caret is no taller than its box. A text
the tool opens that ends an edit EMPTY goes (`TextWdgt.goesWhenLeftEmpty`, asked as every edit ends, `WorldWdgt.
_editOfTextEnded`), so a tap that types nothing leaves nothing; one with letters is a step of the surface it was
opened on (below). The text tool pressed on a text that takes
typing (`StringWdgt.isTextEntryField`) leaves the press to that text (`TextMarkWdgt.leavesThePressTo`, asked by the
hand's climb): the caret goes where it was pressed, and no second text opens over it; every other tool draws over
texts, and a stroke pressed on the text being typed ends its edit, as a press on the stroke's surface does.

BETWEEN STROKES the hand shows where the tool in reach would land, once per dispatch of the pointer's position
(`ActivePointerWdgt._showTheToolInReach`): where the pointer stands over a surface with a tool in reach whose class
has a `hovered`, off its last press, with no button down or with pressed moves handed on, the mark the hand keeps
for hovers runs `hovered point`
(`MarkWdgt.hoverAt`, its random source made afresh at each hover). The feedback is cleared, and that mark let go,
while the hand carries or drags something (whose drop is what a person aims then), while the pointer is absent (a
finger between strokes, or no pointer come yet: a fresh page, a loaded world), and where no surface is in reach or
the tool there has no `hovered`. Over the drawing's
pending stamp no tool is in reach (the climb stops at the text, §5), so a press there types rather than paints. The
mark is made at the first hover that needs one, and made anew only when another class or another surface comes into
reach: never one per move (a widget takes its class's next number when it is made). It goes too where the hand
forgets the pointer's place without an exit (its recovery after a thrown error, `forgetHoverAndNonFloatDrag`),
where its surface leaves the world, and where its class is removed: a class a person made goes while the pointer
rests on a surface using it, its removal letting that mark go before the class is forgotten
(`PackageRef.removeClass`, `ActivePointerWdgt.letGoTheHoverMarkOf`; the refusal does not count it,
`keepsAHoverMarkOf`), and the next hover finds no tool of it in reach: its holders now hold the tool it was made
from (§7), whose own hover mark the next hover makes where that tool has a `hovered`. A stroke's mark does count: a class is not
removed while a stroke of it is open ("has 1 instance", `PackageRef.whyClassCannotBeRemoved`).

A STROKE BY A CALL runs the same path, on any surface that takes marks: `MarkWdgt.strokeThrough surface,
planePoints` lays the stroke of the tool class in reach through points in the surface's plane, one or more: as a
press at the first, pressed moves through the rest and a release at the last lay it. The call makes the mark and
holds it for itself alone (a local: nothing outlives the call), opens its stroke (`beginOn`, the seed a press asks),
takes it through each later point as a press's moves do (`goTo`) and ends it at the last (`finishAt`, in a
`finally`, as at a release), each point taken at its grid pixel by the one rule every stroke's points are
(`MarkWdgt._gridPointOf`: the surface's own `drawingPointAt` where it has one); before the stroke opens the
feedback goes, and the stroke's opening commits a pending stamp (`aStrokeOpens`). The call answers the mark where
it still stands after it, else nothing. A program holding a drawing asks the drawing in its pixels,
`drawing.strokeThrough points`: the drawing refuses in its own words, then hands each pixel on as the point at its
centre (`planePointAtCentreOf`, §1) to the general call. So a call is one step of the drawing's history, laid
where the press's events would lay it. What a press does as a PRESS
stays the pointer's: a call raises no window and names no focus. A call is REFUSED, by a thrown `Refusal` and before
anything changes, where a press would lay nothing — no tool in reach: "No paint tool / reaches here" from the general
call (the surface takes no marks, or its holder holds no tool), "No paint tool / reaches this drawing" from a
drawing's (the drawing in view-mode content, or its holder holding none) — and while a stroke is open on that
surface, a call's or the one the hand lays, its own `strokeEnded` included ("A stroke is being / laid here": the
surface's `aStrokeIsOpenOnMe`, the question every surface answers, `PanelWdgt`'s); a call naming no point is an
Error. The tool and the
pen's size are held by a call too, `drawing.holdTool name` (a name `MarkWdgt.named` answers, else an Error) and
`drawing.holdPenSizeStep step` (1 to `User.DRAWING_SIZE_STEPS`, else an Error), each written to the holder that
drawing reads (`User.holderOfDrawingPieceFor`), a Draw window for its own drawing, so a call never changes a
choice the drawing does not read. Their tests are `SystemTest_scriptStrokeByACall` (a drawing's call) and
`SystemTest_scriptStrokeOnASurfaceByACall` (the general call, on a slide's page and on the desktop); in script mode the macro
toolkit's stroke verbs lay the gesture suite's strokes through the general call, asked of the tool class in reach
(each tool class carries `MarkWdgt`'s statics, and the toolkit names no class of the `authoring` part:
`src/macros/CLAUDE.md`, "Drive mode").

The step is what an undo takes back: the canvas keeps the painting as the step found it, and its close keeps, in the
drawing's history, what the step changed (§9). A stroke's release and a stamp tell their step the box they paint
(`beginStep box`), so it keeps the painting under that box alone, read in one go: what the release reads of the
painting follows the stroke, not the drawing's size.

## 3. A mark off a drawing

On every surface but a drawing (§2, "The surfaces") a stroke's mark outlives its release: a widget of the tool's
class, standing where it was drawn, keeping its stroke and laying it again wherever it stands, which an undo on the
surface takes back and a redo brings again.

THE KEPT MARK. On a surface that keeps no paint the mark outlives its stroke: at its release it is CUT to what it laid
(`MarkWdgt._cutToWhatILaid`: its box the laid box outward to whole plane units, widened to a widget's least extent
where it is thinner and CENTRED on what it laid there, `_keptBoxAround`, so a thin line stands in the middle of its
box; set in one settle; a mark whose laid box is off the surface's grid by then is destroyed instead), its surface
let go, and then made CONTENT of its surface by the surface's one `add`, as any widget it takes: a page records its
proportional place and takes its ratio from its first content, so a Slides window holding only marks asks to be
saved. (An open mark stands on its surface through that same `add`, so on the desktop it wears the desktop's shadow
from the press; the eraser's casts none, there, carried, turned or dropped on a drawing: `Widget.castsShadow`, which
`MarkWdgt` answers by its tool's `erases`.) From then on it is a widget like any other, picked up near its ink (below), moved, resized,
copied, saved, and destroyed with its surface. It takes no drops (`_acceptsDrops: false`:
a widget let go over it lands on its surface) and has no opinion on editing amenities; selected, it wears the
selection ring OUTSIDE its box, painted by the panel holding it, the desktop included
([`visual-design-system.md`](visual-design-system.md), "Who paints a ring that must not scroll"). It names itself in the product's words
(`colloquialName`: "pencil mark", "spray 2 mark"). A stroke begun on a surface stays that surface's: carried off a
page onto the desktop it is cut at the page's edge, and one begun on the desktop and carried over a window stands in
front of it.

WHAT A KEPT MARK KEEPS is its STROKE, never its picture: in the frame it was laid in (grid pixels from its surface's
top left), its points (`points`), its release's point (`closedAt`), its seed (`seed`), the ink of its press
(`inkColor`), the pen's size it was laid in (`penSizeAsMade`), the box it was cut to (`madeBox`), the grid it was
laid on (`madeGridExtent`), what it read of its surface (`_reads`: each colour `pixelAt` answered it and each region
`fillAt` flooded, as its runs and the pixel ratio they were read at, kept by the PLACE of the hook that read it, its
point's index in the points and the release's after them, so a hook a laying again skips skips its own reads alone)
and the paper it read (`paperAsMade`, undefined where it read none). Those fields are what a save and a copy carry; its raster is no content of either.
What it shows is that raster where it still stands for it (`_myRasterStands`: its extent at the pixel ratio, and,
where its stroke read the paper, laid with the paper what holds it hands now, `paperForMarks`; where it stands there
is not asked, so a move never lays it again and what it shows travels with it, a pattern's phase included: an eraser's
patch dragged over a patterned desktop drops where it drops, and laid again for a reason of its own it is laid at the
phase of where it stands then, `_containersPhase`, `Paper.phaseAt`), else its
stroke LAID AGAIN at its box as it stands, inside the paint or the hit test that asks (`_bufferOfMyKeptStroke` →
`_relayOnMyRaster`). One carrier (`_myCarrier`) takes the points, the release and the grid from the made box to the
box as it stands, the pen's margin kept (a stroke that read a flood is carried by its made box's corners instead,
since a fill's one point can lie anywhere in its region, and its runs are laid at the carrier's scale, each run's
edges at the nearest device pixel), and the stroke's hooks run again with `_relaying` set: the verbs lay on the
mark's raster and tell no damage, grow and settle nothing, the feedback verbs do nothing, the choosing verbs change
no one's choice, `pixelAt` and `fillAt` answer what they read as the stroke laid, nothing read anew, the ink starts at the press's and follows the
hooks' own `setInk` (`_inkNow`), the pen's size is the made one times the lesser of the box's two scales
(`_penSizeAtMyBox`), and what is laid is then cut at the carried grid (`_cutAtTheGrid`), so at the extent it was cut
to a laying again is the cut raster byte for byte. So a mark resized by its holder (a slide page's resize grants it
its proportional box), copied, loaded, set on a surface of another paper (a toothpaste copied to the desktop shines
with the desktop's background, its pattern included) or whose tool's code changed (the raster is stamped with the code version it was made at, `_myRasterStands`) shows its stroke
laid again, thicker as its box grows. A hook that throws lets the raster go and throws on out of the paint, as any
widget's paint throw does. A stamp is refused (a `Refusal`, "A stamp is laid on a drawing") off a surface that
keeps its marks as paint, and while a stroke is laid again.

A kept mark is PICKED UP within `MarkWdgt.REACH` (3) plane units of its ink, by mouse and finger alike: its hit test
reads a reach mask (`_reachAt`: 2 on ink, 1 within reach, 0 elsewhere), made from one read of its raster each time
it is laid (`_reachMaskOfMyRaster`, the reach laid round the units at its ink's edge alone). Off its ink its claim
is LOOSE (`yieldsPointerAt`), so a widget behind its reach that does not hold it (a button on its page, another
mark's ink) keeps its press there, while on the ink the press is the mark's. A click selects it as it selects any
widget, and a selected kept mark is what the editor's tools act on: a swatch, and More colors' answer, recolour it
(`setTextColor`: the ink its stroke is laid in), and a size dot lays it again at the pen's size that dot holds and
RE-CUTS its box (`DrawingSizeButtonWdgt.activated` → `setPenSizeAtStep`): the stroke is measured at that size in
the frame it was made in, over the grid it was laid on, and cut by the cut every stroke ends with
(`_cutOfMyStrokeAtSize`, through the one laying again, `_layMyStrokeAgainThrough`; `_keptBoxAround`), so a thicker
pen grows the box and is never cropped and a thinner one shrinks it; a mark standing resized keeps its scale
(`_boxCarriedFromMadeBox`, by the re-lay's carrier), and its new box is stated as a program states a place
(`setBounds`), so a page's proportional record of it follows and its next resize grants that box. Each also sets
the choice the person holds, as a swatch
on a selected text does, and a dot stays lit by the holder's step alone. In view mode the click still selects the
mark, but the swatch sets the person's ink alone and the dots are dimmed. Neither change keeps a step to undo.
Carried onto a drawing, a kept mark is stamped there as any widget dropped on a drawing is (its picture and its
shadow taken into the painting as one step of the drawing's history), and goes back to the desktop where it was
released. A tool class is not removed while one of its marks is kept anywhere, the bin included
(`PackageRef.whyClassCannotBeRemoved`, the words any class with instances gets).

THE UNDO OF WHAT IS MADE, MOVED AND DELETED ON A SURFACE. A surface that takes marks and keeps them as widgets (`takesMarks`,
and not `keepsArrivalsAsPaint`: a slide's page being edited, a plain panel, the desktop) keeps the history of the STEPS a
person's gestures took on it, and answers the undo protocol for it ([`toolbars.md`](toolbars.md) §5.4; every panel
answers, `PanelWdgt`'s `canUndo`, `canRedo`, `undo` and `redo`, one with no history that there is nothing to undo). A
step is of one widget, and of one of four kinds: the widget was newly MADE there, a kept mark being one; it was
PLACED AGAIN there: moved, resized or turned, and standing on the same surface before and after; a person REMOVED it
from there, by a close or by carrying it into the bin; or a person MOVED it between that surface and another, which
is ONE step kept by both.

What made a widget tells the surface it then stands on, `PanelWdgt.noteWidgetMadeOnMe`, where that rule is stated once:
- a mark at its release, after its add (`MarkWdgt.finishAt`);
- the hand at the drop of a NEW widget: a tool cell's or a template's copy, a creator's product, a widget a menu made
  (`ActivePointerWdgt.drop`; what counts as new: [`input-and-gestures.md`](input-and-gestures.md), "The
  grab-threshold rules");
- a creator whose click placed its product (`CreatorWdgt._noteMadeByMyClick`);
- the surface itself, for the text the text tool opens on it (`PanelWdgt.openPendingText`);
- the end of a gesture that carried it out of the bin or off the shelf (the table below).

A text the text tool opens goes when an edit leaves it empty (`TextWdgt.goesWhenLeftEmpty`), and its typing from no
letters BELONGS TO ITS MAKING: as that edit ends the text forgets the typing (`TextWdgt.noteEditEnded`), so what takes
the letters back is the step that takes back the note, and no undo leaves an empty note standing. A later edit of it
starts from letters, and its typing is kept.

A gesture that moves a widget reads where the widget STANDS before it changes anything (`PanelWdgt.standingOf`: the
surface, the widget, its place there, whether that surface keeps its steps, whether it rests in the bin or on the
shelf) and hands that back once it is over (`PanelWdgt.noteGestureEnded`, where the rule below is stated once). WHERE
THE WIDGET CAME TO STAND says what the gesture was:

| the widget came to stand | the step | who hears of it |
|---|---|---|
| on the surface it stood on | PLACED AGAIN there | that surface (`noteWidgetPlacedOnMe`) |
| in the bin or on the shelf (a drop on the bin; a drop into a folder, which files it and rests it on the shelf) | REMOVED from the surface it left, the step a Delete makes; that surface is the focus then | that surface, where it kept the widget's steps (`noteWidgetCarriedOffToStorage`) |
| on a holder, having rested in the bin or on the shelf | MADE on that holder: its undo sends it back to the bin | the holder (`noteWidgetMadeOnMe`) |
| on another holder that keeps places | MOVED: ONE step both keep | each of the two that keeps the widget's steps (`noteWidgetMovedBetween`) |
| on a holder that keeps no place (a document's flow, a window taking it as its content), or nowhere, destroyed | none | no one |

Two gestures read and hand back:
- the hand, from a person's lift to the drop that ends it (`ActivePointerWdgt.noteAboutToLift`, `drop`), a drag's or
  the menu's "Pick up"; a lift the browser cancels drops the widget on the desktop, a carry there like any other;
- a handle, the halo's or a window's grip, from its drag's first sample to the drag's end
  (`HandleWdgt.noteDragOfMyTargetBegins`, `endOfNonFloatDrag`).

A MOVED step is one record, `{widget, kind, on, kept: {surface, place}}`: the holder the widget stands on, and the
holder it left with its place there. The surface left is told where it kept the widget's steps as the gesture began,
the holder reached where it keeps them once the widget stands there: a widget carried between a slide's page and the
desktop is a step of both. Its undo and its
redo are one act (`PanelWdgt._swapHolderOfNoSettle`): the widget goes to the other holder, placed as kept
(`_standAsKeptNoSettle`), and the step then names the two the other way round. The surface that did not take it hears
it was taken (`noteStepTakenElsewhere`, `UndoHistory.noteTakenElsewhere`) and has the step change sides as well, so
whichever of the two a person stands on, the step's next taking is the same. THE FOCUS FOLLOWS THE WIDGET: where it
is the figure that shows the widget (the island turning it, off a turned page), it is the figure that shows it on
the holder reached, an island coming or going as the widget changes plane. The step can be taken while its widget
stands on the holder it names and the other holder shows on a screen (`PanelWdgt._stepCanBeTaken`): with the other
surface collapsed away or put in the bin, it is passed over and waits.

An ARROW KEY'S NUDGE of the selected widget is a placing the surface makes itself (`PanelWdgt.nudgeAsAStep`; which
widget the keys act on: [`input-and-gestures.md`](input-and-gestures.md), "THE SELECTED ITEM"): it reads the place,
moves the figure that shows the widget as a program's `moveTo` moves it, and records a placing IN A RUN. The nudges of
one widget are one step while that step stays open (`UndoHistory.openStep`): a nudge of that widget joins it, the
step going on keeping where the widget stood before the first, and any other step recorded on the surface closes it,
as an undo does (a redo only ever follows one). So one undo takes a whole run back, and a nudge made after a drag, an
undo or a nudge of another widget begins a step of its own.

A PERSON'S CLOSE of a widget is `Widget.closeAsAStep`: the widget menu's Delete (Close, on a window), an inspector's
Remove of a child (`ObjectListWdgt.removeChosenChild`), and a window's bar's close button where its press ends in a
close (`FrameWdgt.closeButtonInBarPressed` and what it reaches: a save prompt and a destroy are no close). What leaves
is what a close of the widget closes, its window where it is a window's content (`Widget.windowClosedInMyPlace`), and
the surface that keeps its steps (`PanelWdgt.surfaceKeepingStepsOf`, which asks `keepsStepsOf`, where
that rule is stated once) takes it off as a step and becomes the editor focus, whatever was
(`PanelWdgt._removeAsAStepNoSettle`): the person acted on that surface, so the undo keys act on it next. Where no
surface keeps the step the close is a program's (`Widget.close`): the widget goes to the bin, nothing takes that back
but the bin, and the focus stays where it was.

On a slide's page the place read and the place put back are fractions of the page's box, and a page holding no widget
has no proportions of its own: it gives them up and fills the room its window leaves it
(`StretchablePanelWdgt._giveUpProportionsIfEmpty`, the container's `resetRatio`). A page therefore KEEPS its
proportions while a person's lift carries its last widget (`ActivePointerWdgt.isLiftingOff`), and gives them up at the
drop only if the widget stands elsewhere by then (`_reactToChildLiftEnded`): put down on the page, it meets the page it
left, and an undo of the move puts it back in the very box. A program's `pickUp` tells the hand nothing, and the page
it empties takes its room at the lift.

A PLACE (`PanelWdgt.placeOf`) is the widget's offset from the surface's top left, its extent, the record the surface
keeps of its box where it keeps one (a slide's page, the desktop: `StretchLayoutSpec.edges`), its turn, and the sibling
right behind it. A step keeps the whole place and, for a widget placed again, which of its four ASPECTS the gesture
changed (where, size, turn, order), so an undo of a move leaves a size a program gave since; a gesture that changed
none is no step.

No step is made of a window moved, resized or closed on the desktop (one nested on a page is a widget of that page like
any other), of a menu or a prompt still mid-gesture, which its close destroys (`FrameWdgt.isTransientPopUp`), of
what a program adds, embeds, moves or closes, of a menu's Duplicate, of
its "Move to trash", which cuts what reaches the widget, of a kept mark given another size step, or of a window a
launcher opens; nor where the holder ARRANGES what it takes (a document's flow, a folder), which takes no marks. A drawing keeps its steps instead (§9): a widget dropped on it is
stamped, a step of the drawing, and handed on to the desktop, where it is a step of the desktop.
  The history (`PanelWdgt._history`, an `UndoHistory`, the one class behind every undo:
[`toolbars.md`](toolbars.md) §5.4) is made with the first step told, and holds the
steps, each naming its widget, never its pixels, in the one order they were taken: LINEAR (a step recorded drops every
step kept for redo, here and in every other keeper of the page's reach) and capped at `PanelWdgt.MAXIMUM_STEPS` (100,
each step weighing one), the oldest dropped first. An undo takes the
newest step, and a redo the newest undone one, whose widget is WHERE THE ACT FINDS IT (`PanelWdgt._stepCanBeTaken`).
The act that puts a widget back on the surface, a removed step taken back or a made step taken again, finds it RESTING
in the bin or on the shelf (`PanelWdgt.restsInStorage`); a moved step's finds it standing on the holder the step
names; every other finds it STANDING on the surface (alive, and its
home, seen through any island that turns it, the surface itself). The made and the removed kinds mirror each
other. A made widget taken back, like a removed one taken again, goes to the bin as a close sends it, its place kept
(`PanelWdgt._takeOffNoSettle`); where it holds the editor focus, itself or in what it holds, the surface takes the
focus, as a stroke's release gives it (§2), so the undo keys go on acting there. A removed widget taken back, like a
made one taken again, comes back as its surface kept it (`PanelWdgt._putBackOnNoSettle`), and writes no focus. A
widget placed again goes back to the place the step keeps, in the aspects it keeps, and the step then keeps the place
it had, for the redo (`PanelWdgt._swapPlaceOfNoSettle`); the focus stays where it is. A step whose widget is elsewhere
(carried or put off the surface since, taken out of the bin since) is passed over and kept, and counts again once the
widget is back where the act finds it; a destroyed widget's steps are dropped, one that dies on the surface (destroyed
by a program, or with it) as it dies (`PanelWdgt._reactToChildRemoved`). Putting back (`PanelWdgt._putBackAtNoSettle`)
turns the widget first, so it is the widget or the island turning
it that is placed; then, where the surface keeps a record of its box, states the one the step keeps
(`StretchLayoutSpec.restate`) and gives the box it grants on the surface as it is now, so on a page resized since the
widget stands at its place on the page, not at its old pixels (the part of the record the gesture did not change comes
from the kept one too while the widget stands, in pixels, as it did: the gesture's end re-took it from the pixels,
which rounds it on a page of another size; `PanelWdgt._boxToPutBack`); then takes its place in the order, right in
front of the sibling it stood in front of (`TreeNode.moveToStandInFrontOf`), left where it is if that sibling stands
there no more. Its writes supersede any the gesture left waiting for the cycle's end, an undo being able to come in the
same cycle as the drag it takes back. An undo and a redo each refuse by a thrown `Refusal`, in words, with nothing to
act on ("Nothing to undo", "Nothing to redo") and while a stroke is open on the surface ("A stroke is under way",
`aStrokeIsOpenOnMe`: the mark being laid is the newest at its release). The history tells the world where one of its
lists comes to hold a step or to hold none (`UndoHistory._changing`); what the surface answers follows also where the
widgets of its steps stand, and they leave it and come back through writes no teller could list (the bin emptied, a
program's add elsewhere), so the world reads the answers of the undo and the redo subject no window names once a cycle
and announces a flip (`WorldWdgt._keepEditingOnScreenNoSettle`, [`toolbars.md`](toolbars.md) §7). The history is in memory only, in both the
surface's `@serializationTransients` and its `@copyTransients`: a loaded or copied surface has nothing to undo, the
original keeps its own, and a world's teardown lets the desktop's go
([`serialization-duplication-reference.md`](serialization-duplication-reference.md)). Each surface keeps its own
steps, and a person's undo takes the newest in the REACH of the focus: the page it stands on with every surface and
text standing on that page, short of a window nested there ([`toolbars.md`](toolbars.md) §5.4). So a plain panel
standing on a slide's page and the page itself are undone in the one order their steps were taken, with the typing of
the text boxes on them, while a Draw window standing on that page undoes its drawing's strokes, the page what was
made, moved and deleted on it. A drawing answers the same protocol with steps of another kind in the same history
(§9).

## 4. The paint verbs

A hook paints only through the PAINT VERBS every tool inherits (`MarkWdgt`'s `#: paint verbs` category), in whole
pixels of its surface's grid (a drawing's pixels; elsewhere plane units, §2 "The surfaces"); a verb reaches the
surface through the mark's `_surface`, the surface its stroke is on (laying
through the mark's one funnel, `_layingContext`, and its ink by ONE road, `_layInkOver`: a colour filled as it is, a
paper laid as its background where the laying covers -- the laying run once onto a cover, the paper's ground and its
pattern's tile painted in device pixels from where its surface's own tile starts, cut to the cover, drawn onto the
raster at whole device pixels, one composite a laying (`_layPaperOver`), a flat paper by the same road, so an eraser
on the desktop lays the very pixels the desktop shows (the desktop paints its pattern through the same fill,
`Wallpaper.fillPattern`)), and declares its feedback, which the world shows over its surface:
- **reading**: `ink` (its nearest holder's of the ink, else the person's), `paper` (its surface's `Paper`,
  `paperForMarks`; a verb given it as its ink lays it as its background, by the road above), `penSize` (the tool's `sizes` at its nearest holder's size step), `previousPoint`,
  `strokeStart`, `strokeLength` (the stroke's run so far: the distances between its points, a run the pointer broke
  adding nothing across the gap), `strokePointAt(length)` (the stroke's point that far along its run, on the trail
  between the two points it falls between, the point being painted among them during `strokeMoved`: the press's
  pixel at 0 or less, the last point past the run's end; whole along a row or a column, since it multiplies before
  it divides; a point between pixels is taken at its pixel by every painting verb), `drawingExtent`, `random` (the
  stroke's seeded source: never `Math.random`, whose numbers differ at every run) and `pixelAt` (a pixel's colour
  as the surface shows it as the read is made, the one pixel of its picture, never in the stroke's own ink, read with
  no step);
- **painting**, each laid in whole pixels on the mark's raster through its one funnel, `_layingContext`, told the
  rectangle it covers (by integer `fillRect` framed in drawing pixels; the fill in the raster's own device pixels,
  which are the painting's), so every backend lays the same pixels and the stroke's step keeps exactly what it laid:
  `dot`, `segment` (the
  integer line between two pixels, both ends included, the round nib stamped at every step), `dots(points, ink)` (a
  pixel at each point, the whole run laid at once: the funnel told once, the box they span, and a pixel named twice
  laid once, one layer of a translucent ink -- for a tool that works out many single pixels at a time, where a `dot`
  apiece asks the funnel again for each), `sprayAt` (one-pixel dots at whole offsets inside a disc, drawn from
  `random`), `fillAt` (the region joined side by side and above and below to a pixel, within a tolerance of its
  colour in every channel, 64 unless told, as the surface shows it: read in growing boxes, first the chunk of 64
  grid pixels holding the pixel, then each side the region reaches moved out by the box's own size, to whole chunks
  and cut at the grid, until the region stops short of every side but the grid's edge (`MarkWdgt._floodGrowingFrom`),
  so a small region asks a chunk's picture, never the whole surface's; each box flooded in its picture's own device pixels
  (`PictureFlood`), so a line one drawing pixel wide holds it at every pixel ratio, and the region laid as its runs
  (`PictureFlood.layOn`), so a translucent ink composites over the region once), `shape(kind, from, to, ink, size,
  filled)` (a line, or a rectangle, an ellipse or a rounded rectangle in the box of its two corners, both included:
  filled, or a ring `size` thick, the shape less its erosion by `size`, so a ring is closed and holds a fill) and
  `polygon` (a closed outline of segments, or its inside by scanlines through the pixels' centres), `stamp(widget,
  at)` (a widget's picture, with no shadow, its top left at a drawing pixel, laid on the raster by the drawing's own
  lines for a stamp: the picture a stamp lays, `StretchableCanvasWdgt.pictureToStampOf`, laid by `layImageOn`); and,
  laying nothing yet, `openPendingText(at)` (a text there, in the ink and at the
  pen's size as they stand as it opens, opened by the surface: a drawing holds it pending,
  `StretchableCanvasWdgt.openPendingText`, any other surface as its child, `PanelWdgt.openPendingText`); and, for what
  no verb says, `paintContext`, the raster's context grown to its surface's whole grid, through the funnel told
  no rectangle (on a drawing the release's step then keeps the whole drawing);
- **choosing**: `setInk` (the nearest ink holder's ink becomes a colour) and `armPreviousTool`
  ([`toolbars.md`](toolbars.md) §4.1);
- **feedback**, shown and never laid: `previewDot` (the nib's outline, in `Theme.paintPreviewOutline`),
  `previewShape` and `previewPolygon` (what the painting verb with the same arguments would lay) and
  `clearPreview`. A feedback verb DECLARES what it would lay, replacing what was declared before
  (`WorldWdgt.toolFeedbackDeclared`: the surface, the box it lays in, in pixels of its grid, and the paint that lays
  it), and `clearPreview` clears the declaration. Once a cycle, before paint, the world shows the declaration in
  one widget (`WorldWdgt.reconcileToolFeedback`, `ToolFeedbackWdgt`): an ephemeral overlay, never hit, copied or
  saved, that no layout counts, standing as the surface's front child over the declared box and framed in its grid's
  pixels as the surface shows them (`ToolFeedbackWdgt._planePointOfGridPoint`); with nothing declared, or the surface
  out of the world (closed, filed in the bin or on the shelf), the widget goes. The hand clears the declaration where a stroke's or a hover's outline ends: at a press, and at a dispatch
  that finds no surface with a hovering tool in reach, or finds one other than the surface its hover mark was asked
  about (§2); a dispatch over that same surface that asks no hover (the pointer back on its press point, a button
  down with no pressed moves handed on) leaves the outline standing. So do a call's `strokeThrough`, a cancel
  (`clearPreview`) and the drawing's hold of a pending text.

What is the hand's is the pointer's part of a stroke: its press, moves, release and cancel, and the marks it keeps
(§2); the pending stamp is the drawing's own (§5); a stroke's step is the drawing's, opened and closed as it takes
the stroke's mark as its paint at the release (`takeAsPaint`), and a cancelled stroke has none.
Every painting verb but `stamp` lays whole pixels by integer rules, the same on every engine: a stamp lays the
widget's own picture as its engine painted it (`StretchableCanvasWdgt.layImageOn`), and `paintContext` lays
whatever the tool draws with it. A point is taken at its pixel, a size at its nearest whole pixel, 1 at least
(`_wholeSize`). The nib `size` across is the ellipse inscribed in a `size` by `size` box centred on its pixel
(`_nibRows`: size 6 covers from 3 before its pixel to 2 after, size 1 the pixel alone). An ellipse is the pixels
whose square's centre lies strictly inside it, measured at doubled whole coordinates (`_inEllipse`); a rounded
rectangle's corners are rounded at 8 drawing pixels, or half its shorter side where that is less
(`_roundedRectangleSpans`); a polygon's inside is the pixels whose centres lie between its edges' crossings,
even-odd, a crossing at a pixel's centre taking that pixel (`_polygonRuns`). These rules are `MarkWdgt`'s own
(`#: drawing`), which a tool calls through the verbs.

The paint tool cells' "Paint verbs" row opens this category (§7), so a person writing a tool reads the vocabulary
where it is defined.

## 5. The pending stamp

The drawing holds at most one PENDING STAMP (`StretchableCanvasWdgt.pendingStamp`, a field naming its child, so a
save keeps it and a copy names its own): a widget over the drawing, not in it yet, standing in front of its
painting — the text the text tool opens (`openPendingText`, at the stroke's RELEASE, so the stroke's release makes
the drawing the focus first) — typed in at once and always in place (`alwaysEditsInline`: never a pop-out prompt), the
style the drawing hands the text tools (`textStyleSubject`, [`toolbars.md`](toolbars.md) §5.1), and never lifted off
the drawing: the drawing takes no drag through it (`takesNoDragThrough`, answered from the field, which no flip of the
drawing's mode undoes, where the text's own lock, `lockToPanels`, the row its menu shows, is undone by the flip to
edit mode). It
goes where the drawing goes, at its offset from the drawing's top left: the drawing's layout moves it first, and the
move carries every child with it, the pending stamp and the caret in it among them, before it takes its granted
extent (`StretchableCanvasWdgt._reLayout`). A press on it is the text's, past a short line's end too (the text's
loose claim there is met as the text, `ActivePointerWdgt.topWdgtUnderPointer`, and the hand's climb stops at a
widget a tool is still making, `TextWdgt.isStillBeingMadeByATool`); while a tool is in reach the drawing KEEPS that press,
which climbs to it from the text, and owns the drags that start there (`pressBegan`, `ownsDragsStartingOnMe`, which a
finger's arming asks): a drag from the text selects in it while it holds the caret and does nothing otherwise, never
a pane's scroll, and a click on it puts the caret back. A stroke opening on the drawing, by a press off the text
(on the drawing, or on another widget standing on it) or by a call, COMMITS it (`aStrokeOpens`):
its picture is stamped into the drawing with no shadow, where it shows, then it is destroyed; Esc while it is
typed in CANCELS it (the caret's `cancel`, escalated to the drawing, its parent); a press elsewhere only ends its edit.
An edit of it that ends with it EMPTY, any of those ways, destroys it (`TextWdgt.goesWhenLeftEmpty`, as on every surface), so
nothing empty is ever stamped and a tap that typed nothing leaves no step to undo. A
swatch pressed while it is pending colours it, as it colours any text in its reach, and so does a colour picked
in More colors ([`toolbars.md`](toolbars.md) §5.5), so it is stamped in the colour it took; a size cell changes the tool, not the text. Its
arrival and its leaving are announced (`WorldWdgt.noteStyleChanged` of the drawing), the field cleared in one
place, as it leaves (`_reactToChildRemoved`). A press that would commit one whose letters are not in yet waits in
the input queue, as a drop does (`ActivePointerWdgt.pressWouldBakeColdText`, which asks the press's own climb,
`strokeHostOf`, for the surface's pending stamp, [`input-and-gestures.md`](input-and-gestures.md)).

Every picture stamped into a drawing is the one a stamp lays (`StretchableCanvasWdgt.pictureToStampOf`), laid by
the drawing's one set of lines for it (`layImageOn`): a widget dropped on the drawing (with its shadow) and a
committed pending stamp (with none) through the canvas's ONE stamp verb, `_stampPictureOf`, and a tool's `stamp`
(with none) on its mark's raster, reaching the drawing with the rest of its stroke. A widget not shown is not
stamped, and a picture that lays no pixel records no step (`_laysNoPixel`).

## 6. A tool is a widget class

- **A tool is a WIDGET CLASS, a subclass of `MarkWdgt`** (itself a `CanvasWdgt`; `src/authoring`), one file each for the
  twelve stock tools: `PencilMarkWdgt`, `ToothpasteMarkWdgt`, `SprayMarkWdgt`, `EraserMarkWdgt`, `FillMarkWdgt`,
  `ColorPickerMarkWdgt`, `LineMarkWdgt`, `TextMarkWdgt`, `RectangleMarkWdgt`, `EllipseMarkWdgt`,
  `FilledRectangleMarkWdgt`, `FilledEllipseMarkWdgt`. A subclass writes the hooks its stroke calls (§2), any helpers
  they call, and `sizes`, the pen's pixels at the three size steps a holder may hold; it writes no constructor, and
  inherits a widget's, the paint verbs (§4) and the stroke's state. "No tool" is a holder holding nothing, or a name
  that names no tool: either lights the toolbox's pointer (`PointerButtonWdgt`, [`toolbars.md`](toolbars.md) §4.1).
- **A holder holds a tool by its class's NAME** (`"PencilMarkWdgt"`), which is data: `MarkWdgt.named` turns it back
  into the class through boot's `classNamed`, and answers only for a subclass of `MarkWdgt` — never `MarkWdgt`
  itself, another class, a name every object answers (`constructor`) or a name that names none (a key of the old
  roster, `"pencil"`). A person reads the name in words, never the code: `MarkWdgt.wordsFor` (`"PencilMarkWdgt"`:
  "pencil", `"FilledRectangleMarkWdgt"`: "filled rectangle", `"Spray2MarkWdgt"`: "spray 2"), which a cell's tooltip, its
  overflow row and its menu's title say ("pencil tool"), and the number a name closes with, `MarkWdgt.numberIn`,
  none for a stock tool.
- **The toolbox's roster** follows the classes that stand: its one table (`PaintToolbarWdgt._toolFaces`: each stock
  tool's class name to the icon class of its face, in strip order), then each tool class made here, in the order
  made (`MarkWdgt.namesMadeHere`), on the face of the nearest class it descends from that the table holds
  (`_faceClassFor`: a tool made from the spray wears the spray can) ([`toolbars.md`](toolbars.md) §4.3).
- **A tool's code is a class's code.** An inspector on a tool class's prototype edits it as it edits any class's
  members (`MemberRef.of`: a class's prototype is edited as its class), its Save the ordinary class Save: refused
  while the text does not compile, recorded for the world's save (`SourceEditsRegistry`), and read by every
  surface's next stroke, whose mark is made from the class then. A tool's members stand on its class, never on a
  surface, so a hook named like one of a surface's own members shadows nothing there. A stock tool is ordinary class
  source, which the build compiles as it compiles every class.
- **The stock tools' sizes** (each `sizes`, the pen's pixels at the steps 1, 2 and 3): the pencil 1, 4, 12; the
  toothpaste 10, 18, 30; the spray 8, 16, 28, the radius of its disc, up to twelve dots at each press and move; the
  eraser 6, 14, 30, laying `paper` (it says `erases: true`, so its marks cast no shadow: §3); the line and the rectangle and ellipse outlines 1, 4, 12, each previewed while
  dragged (`previewShape`) and painted at the release (`shape`); the text 12, 18, 28, the pending text's size. The
  filled shapes take no size (they pass 1, which a filled run ignores); the fill floods at the tolerance 64; the
  colour picker takes a pixel's colour as the ink and hands the tool back (`setInk`, `pixelAt`, `armPreviousTool`).
  A tool TAKES A SIZE exactly when its class answers `sizes`, its own or inherited (`MarkWdgt.takesASize`, read
  from the class the name names, never by making the tool), which is what the colour band's size dots dim by
  ([`toolbars.md`](toolbars.md) §4.1).
- **The toothpaste** is Ward Cunningham's from Tektronix Smalltalk, after Ken Knowlton's dithered spheres: a tube of
  the ink laid with the nib along the stroke, lit from the upper left by a shine of the PAPER (`_shineAt`): on each
  pixel of the nib round a point, the paper where the pixel lies nearer the light's centre, 2/7 of the tube's width
  up and left of the middle (in half pixels, rounded), than half the tube's width cut by the pixel's own threshold
  (`_speckle`, 0 to 15, a hash of its place), all in whole numbers, so every backend lays the same pixels and the
  shines laid along the stroke agree where they overlap; the painting holds the ink and the paper and nothing
  between. The shine is laid a tube's width BEHIND the tip, at every whole pixel of the run (`_shineAlong` over
  `strokePointAt`), so the tube still coming never paints over it, and the last tube's width at the release, so a
  click lays a sphere; laid by the run and never by the device's moves, the same path paints the same pixels however
  many moves deliver it. The discs of one run overlap all along it (at size 30 a pixel is lit some 27 times), so
  `_shineAt` only GATHERS its pixels and `_shineAlong` lays the run's at once with `dots`, each once.

## 7. The person's own tools

- **A person's own tool is a CLASS MADE HERE**, a subclass of the tool it was made from. A stock tool's class is not
  edited from its cell: the cell's "Make my own" row (`PaintToolButtonWdgt.makeMyOwn`, offered
  where the artifact ships the code tools, through the door every reach into the lazy `meta-tools` part takes) makes
  a subclass of the cell's tool class in that class's package (`PackageRef.addClassNamed`, `SourceVault.partOf`)
  under the first name free (`MarkWdgt.aNameAToolMadeFromCanTake`: `"Spray2MarkWdgt"` from `SprayMarkWdgt`, then
  `"Spray3MarkWdgt"` from either), has the holder a press on that cell arms hold it (`_holder`: the window its toolbox
  works for, else the person), and opens the ordinary inspector on its prototype at its LEAD member
  (`_leadMemberOf`: the first own member of the nearest class below `MarkWdgt` that has any — for a tool just made
  from a stock one, that stock tool's first hook, chosen with the list's Inherited on). The class is made as any
  class made here is, so every widget is told (`WorldWdgt.noteCodeChanged`) and every toolbox gains its cell
  (`ToolbarWdgt._codeChangedNoSettle`). A Save in that inspector makes the member the new class's own, the class it
  was made from keeping its own; a member calling `super` runs the original's.
- **A tool made here offers its code**: its cell's "Edit code" row (its `_memberToEdit`, `Widget.inspectMemberToEdit`;
  in user mode the first row of the menu a right-click or a finger's hold on the cell opens) opens the inspector on
  its class at its lead member, and a stock tool's cell offers none. Every paint tool cell's menu offers "Make my own"
  (a subclass of whatever its tool is, a tool made here included) and "Paint verbs", the code browser opened on
  `MarkWdgt` at its `paint verbs` category (`MenusHelper.openCodeBrowserAt`, through the browser's own walk); a verb
  selected in a tool's code leads to its declaration through the text's "Find in code" row, offered there though a
  tool's member names no code receiver ([`visual-design-system.md`](visual-design-system.md), beside Find…). A tool
  made here adds "Remove this tool": the class removed as any class made here is, by whichever door — this row, the
  code browser's Remove, a program's call (`PackageRef.removeClass`, refused in words while a class stands on it:
  "Spray3MarkWdgt is a subclass of Spray2MarkWdgt"). Once the refusal passes, the removal asks the class first
  (`MarkWdgt.beforeBeingRemoved`, which every tool class answers), and every holder that held it — every window,
  `FrameWdgt.instances`, the bin's and the shelf's among them, and the person — and every tool held before that names
  it, is given the class it was made from (`User.everyHolderOfTheToolHolds`): none is left holding a name of nothing,
  and none comes to hold, unasked, the next tool made from that class, which takes the freed name. Both modes offer the same
  rows (`PaintToolButtonWdgt._addPaintToolMenuEntries`), a menu titled by the tool's words ("spray 2 tool").
- **A made tool's cell** wears its original's face with its number TYPED at the lower right, 1 px inside the plate,
  on a knockout of the colour behind it, read as it paints (`ToolVariantNumberWdgt`, the theme's `toolVariantNumber`
  role: Arial 11 px bold).

Every toolbox of the person's shows the tool classes made here by its keyed roster ([`toolbars.md`](toolbars.md)
§4.3). A class made here rides the world's file as every class made here does, in the world's record of class edits;
a load forgets each class made here that the file does not define, then makes the file's, before the widgets come
back (`SourceEditsRegistry.replayClassEdits`), and the holders' names ride the person's record and each window's
([`serialization-duplication-reference.md`](serialization-duplication-reference.md) §11, the world section's
`users`). A hand holding a name that names no tool class is empty, and a file whose records name a class this build
does not have is refused whole (`Deserializer.whyItCanNeverBeRestored`).

## 8. One seeded random source

`SeededRandom` (`basic-data-structures`) is the house's ONE random source wherever what it draws must come out the
same again: the same seed answers the same numbers in the same order on every engine (mulberry32: one 32-bit
integer state, integer steps through `Math.imul` and shifts, one exact division into [0, 1)). A stroke's `random`
is one, held by the stroke's mark and seeded as its stroke opens: on a drawing with its next stroke number
(`StretchableCanvasWdgt.nextStrokeSeed`, counting `strokesBegun`, a field saved and copied with the drawing; an undo
does not count back), so the same strokes on the same drawing draw the same numbers; on any other surface with the
number of the pressed grid pixel (`MarkWdgt.seedOfAStrokeAt`), so the same stroke at the same pixel draws the same.
`random` asked of a mark whose stroke never opened (a hover's, made afresh at each hover) draws from a drawing's count
as it stands, else from the hovered pixel's number. The plots' sample data draw from it too.
`Math.random`, whose numbers differ at every run, is a stink held at its count (`math-random`,
[`lint-and-static-checks.md`](lint-and-static-checks.md)).

## 9. A drawing's history

A drawing's canvas answers the undo protocol for its picture ([`toolbars.md`](toolbars.md) §5.4: the protocol, what
an undo acts on, the cells, the keys): its own cores (`_undoNoSettle`, `_redoNoSettle`), round which `PanelWdgt`'s
`undo` and `redo` settle, over steps of pixels in the history every panel keeps; every other panel answers it for what a person made, moved, resized, turned or deleted on it (§3, "The
undo of what is made, moved and deleted on a surface").

- **A drawing's history** (`PanelWdgt._history`, the `UndoHistory` every panel keeps its steps in, made at the first
  step and in both `@serializationTransients` and `@copyTransients`: a loaded or copied drawing has nothing to undo,
  and the original keeps its history) holds two lists of steps, linear (a new step drops the redo list) and capped, at
  each step recorded, at 32 MB of step pixels (`StretchableCanvasWdgt.MAXIMUM_STEP_BYTES`, the budget it states,
  `_historyBudget`; a step weighs the bytes it holds, `_weightOfStep`), the oldest dropped first, the newest
  always kept. Between records the lists may hold more: a size step swapped by an undo or a redo keeps the
  painting it replaced, which may be the larger, until the next record trims them. A step
  holds pixels, never a widget: a PAINT step is the rectangle of physical pixels its painters touched, rounded
  outward and clipped to the painting — for a step told its box (`beginStep box`: a stroke's release, the box it
  laid; a stamp, its picture's box) that box, read alone when the step opens, the painters painting nowhere else;
  for one told none (a clear, a program's step) the damage its painters told the funnel, cut from the whole
  painting `beginStep` read; a SIZE step is the
  whole painting, grid and extent the change found. A step is one stroke, taken at its release (`takeAsPaint`, §2:
  the box the stroke laid), one stamp (`_stampPictureOf`, the one stamp verb: a dropped widget, a committed pending
  stamp; a step of its own unless one is open, and none for a picture that lays no pixel), one clear (`clear`, the drawing's paper
  or a colour laid over all of it: a step of its own unless one is open, and none for a drawing never painted
  cleared to its paper; refused in view-mode content, as a stroke is) and one size change (`setDrawingExtent`); a
  step that touched no pixel records nothing, nor does one whose painting took another size while it stood open,
  and a cancelled stroke opens none. An undo SWAPS the step
  with the drawing, so the step holds what it replaced and a redo takes that back (the world's key route sends
  the verb while `canUndo` or `canRedo` answers yes; a program's undo or redo with nothing to act on is refused in
  words, "Nothing to undo"); a size step goes through the
  one private core the change itself goes through (`_takeDrawingSizeNoSettle`), so neither records again. Pixels
  and size only: what a first paint sets (the grid, the page's ratio, `anythingPaintedYet`) is never given back by
  an undo, so a drawing whose every step is undone still reads as painted. Neither acts while a stroke is open on
  the drawing — ONE fact, the mark's own: a child of the drawing whose stroke is open (`aStrokeIsOpenOnMe`, `PanelWdgt`'s,
  asks its children `MarkWdgt.strokeIsOpen`), a call's stroke or the hand's alike, through the stroke's own `strokeEnded`
  too: its release lays it in as the newest step, and each refuses in words then, "A stroke is under way" — a
  program's call, and the Undo cell and the undo keys alike, which say it beside the hand. Nor while a program's own
  step is open (`beginStep` without its `endStep` yet), whose "before" an undo's swap would corrupt: "A step is under
  way".

## 10. Writing a paint tool

**A stock tool** is a file of its own in `src/authoring`, `class <Name>MarkWdgt extends MarkWdgt`: the hooks it uses
(§2), speaking the paint verbs (§4), its first member's comment line naming those verbs, `sizes` if it reads
`penSize`, helpers it calls under a private name (`_shineAt`), no constructor. Then add its class name and its
face's icon class to the toolbox's table (`PaintToolbarWdgt._toolFaces`, in strip order): the toolbox makes its
cell, named in the words its class's name reads as, its face built in `toolbarGlyph`. Nothing else: holders, the
tool asked for at each press, transfers and the refresh go by the class's name generically.

**A person's own tool** needs none of this: a cell's "Make my own" makes one (§7), a class like any other, and the
paint verbs are its vocabulary (§4). Its members call `super` for what the tool it was made from does (a dashed
pencil: `super pos  if Math.floor(@strokeLength() / 20) % 2 is 0`), and reach their surface as `@_surface` for
what no verb says.

**The vocabulary ends at `MarkWdgt`.** The class declares the line, `@inheritedMembersEndAt: -> MarkWdgt`, which
every tool class inherits, and one reader takes it (`MemberListWdgt.prototypesListedFor`: the class's chain walked
up, the OUTERMOST line any class on it declares). A tool's member list with Inherited on lists the members from its
class up to `MarkWdgt` (its hooks, its sizes, the paint verbs) and no widget's own; so does what the browser's find
reads (`MemberListWdgt.namesAFreshListShows`). A member a tool would make under a name a class above the line holds
(`step`, `bounds`, `children`) would stand over the widget's on every mark, so every step that would make one
refuses it before anything changes, in the words "'step' is a widget's own member: a tool can't redefine it"
(`ClassMemberRef.whyNameIsAboveTheLine`, asked by a Save, a change by a call, an Add, a Duplicate and a Rename;
an editor on such a member takes no typing, its Save disabled with that reason). A hook or a paint verb, a parent
tool's included, is below the line: a variant redefines its parent tool's hooks, which is what a variant is for,
and a class below `MarkWdgt` that declared a line of its own would move nothing down. A load replays what a file
holds and refuses nothing (a file holds what the editors took). The line governs what a tool DEFINES, not what it
calls: a tool lays its stroke through the paint verbs (§4), and a widget's own member called from a hook acts on the
mark as a widget, outside what its stroke keeps. On an open mark `clear` and `drawLine` (`CanvasWdgt`'s) paint onto
what it shows, which at a drawing's own size is its raster (`_createRefreshOrGetBackBuffer`), so their pixels reach
the drawing at the release with no part in the stroke's step, and `close` or `moveToTrash` files the half-made mark
as any widget is filed. No tool of the build calls one, and nothing refuses such a call.

## 11. What guards it

SystemTests:

- the drawing at its own size: `SystemTest_macroDrawWindowOpensShowingItsWholeDrawing`,
  `SystemTest_macroDrawingLargerThanItsWindowScrolls`, `SystemTest_macroStrokeOnAScrollingDrawingPaintsAndDoesNotScroll`,
  `SystemTest_macroDragPansTheDrawingWhenTheToolIsDown`, `SystemTest_macroDrawingKeepsItsPixelsWhenItsWindowResizes`,
  `SystemTest_macroCanvasSizeGrowsAndCropsADrawing`, `SystemTest_macroDropAroundOrOnAScrolledDrawingStampsIt`,
  `SystemTest_macroDrawWindowShowsEveryCellAtItsDefaultSize`, and a canvas out of any page
  (`SystemTest_macroADrawingOutOfAnyPageKeepsItsStrokes`); what it shows following each change of its painting (a
  stroke, an undo, a redo, a clear, a new size that keeps its box): `SystemTest_macroADrawingShowsEachChangeOfItsPainting`,
  and an edit of its own display code: `SystemTest_macroADrawingShowsAnEditOfItsOwnCode`;
- the stroke: `SystemTest_macroAStrokeHeldStillPaintsOnce`, `SystemTest_macroFastPencilStrokeHasNoGaps`,
  `SystemTest_macroACancelledStrokeLeavesNoPaint`, `SystemTest_macroHoverOverAFreshDrawingThrowsNothing`,
  `SystemTest_macroPencilAndEraserPaintAtTheirSizes`; the mark made at each press and kept for that press alone, an
  edit of its class reaching the next stroke: `SystemTest_macroAnEditOfAToolClassReachesTheNextStroke`; a stroke by
  a call, its refusals and the tool and pen size held by a call: `SystemTest_scriptStrokeByACall`;
  a stroke on a drawing shown scaled, at its pixels: `SystemTest_macroAStrokeOnAScaledDrawingLandsOnItsPixels`; a
  finger held still before it travels, one line and no menu: `SystemTest_macroAStrokeHeldStillBeforeItTravelsIsOneLine`;
  a drawing leaving mid-stroke: `SystemTest_macroADrawingLeavingMidStrokeTakesTheStrokeWithIt`;
- the surfaces and where a press is a stroke (§2): `SystemTest_macroEveryStrokeToolLeavesAMarkOnASlide`,
  `SystemTest_macroEllipseDrawnOnASlideIsAWidget`, `SystemTest_macroToothpasteSquiggleOnTheDesktop`,
  `SystemTest_macroAToolInHandMakesNoMarkOnChrome`, `SystemTest_macroAStrokeBelongsToTheSurfaceItBeganOn`,
  `SystemTest_macroAFingerDrawsAtOnceOnASlide`, `SystemTest_macroAStrokeOnATurnedSlideLandsUnderThePointer`; the
  outline between strokes and a hover's read: `SystemTest_macroPenOutlineFollowsThePointerOnASlide`,
  `SystemTest_macroNoPointerRestsBeforeTheFirstTouch`, `SystemTest_macroAHoverReadsOnePixel`; a stroke by a call on
  any surface: `SystemTest_scriptStrokeOnASurfaceByACall`;
- a mark off a drawing (§3): following its surface's resize, `SystemTest_macroMarksFollowASlideWindowsResize`,
  `SystemTest_macroAMarkRunOffItsPageFollowsAResize`; picked up, ringed and recoloured,
  `SystemTest_macroAThinMarkIsPickedUpNearItsInk`, `SystemTest_macroASelectedMarkIsRingedByWhatHoldsIt`,
  `SystemTest_macroASwatchRecoloursASelectedMark`; saved, copied and stamped, `SystemTest_macroAMarkSurvivesASaveAndACopy`,
  `SystemTest_macroAMarkDroppedOnADrawingIsStamped`; its class kept while it stands,
  `SystemTest_macroAVariantWithMarksCannotBeRemoved`; what its stroke reads and the paper it lays,
  `SystemTest_macroFillOnASlideIsAWidgetOfItsShape`, `SystemTest_macroPickerTakesAnInkFromTheDesktop`,
  `SystemTest_macroEraserOnASlideLaysThePagesPaper`, `SystemTest_macroEraserOnAPatternedDesktopLaysThePattern`; the
  text tool's text, `SystemTest_macroTextToolLeavesATextOffADrawing`, a step of its surface,
  `SystemTest_macroATextToolsNoteIsAStepOfItsSurface`; its undo,
  `SystemTest_macroUndoTakesBackTheLastMarkOnASlide`, `SystemTest_macroUndoSkipsAMarkThatStandsElsewhere`,
  `SystemTest_scriptUndoOffADrawingByACall`; the undo of any widget made on a surface,
  `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`, `SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept`,
  `SystemTest_macroACreatorsClickIsAStepOfItsSurface`, `SystemTest_macroRedoPutsAWidgetBackAsItsSurfaceKeptIt`, and of
  one moved, resized or turned there, `SystemTest_macroUndoPutsBackAWidgetMovedOnASlide`,
  `SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept`, `SystemTest_macroUndoPutsBackAWidgetAHandleChanged`, of
  one carried to another surface, into the bin or out of it, `SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces`, of
  one a person deleted, `SystemTest_macroUndoPutsBackAWidgetAPersonDeleted`, and of one nudged or deleted by a key,
  `SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem`; the one order of a page's steps and its texts' typing,
  `SystemTest_macroUndoTakesTheNewestStepOnThePage`;
- a tool's name: `SystemTest_macroAToolNamesItselfFromItsClass`;
- the tool-code save and its refusal of code that does not compile: `SystemTest_macroToolCodeSaveRefusesCodeThatDoesNotCompile`;
- the paint verbs (§4), each reached by a tool of its own: `SystemTest_macroPaintVocabularyReachesEveryVerb`;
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
  `SystemTest_macroAPendingTextStaysOnItsDrawing`,
  `SystemTest_macroASavedDrawingKeepsItsPendingText`, `SystemTest_macroBoldActsOnAPendingText`,
  `SystemTest_macroUndoWhileTypingIsTheTextsThenTheDrawings`; the stamp verb on a drop still waiting for its letters:
  `SystemTest_macroColdTextDroppedOnADrawingStampsItsLetters`;
- the person's own tools: `SystemTest_macroMakeMyOwnMakesAToolAndOpensIt`,
  `SystemTest_macroAVariantCellShowsItsNumber`, `SystemTest_macroDuplicateAndRemoveAVariant`,
  `SystemTest_macroRemovedVariantFallsBackToItsOriginal`, `SystemTest_macroVariantsReachEveryToolboxOfThePerson`,
  `SystemTest_macroVariantsAreSavedWithTheWorld`, `SystemTest_macroEditCodeRowOpensTheToolsFirstMember`,
  `SystemTest_macroPaintVerbsRowOpensTheVocabulary`, and the vocabulary's acceptance test, six tools a person makes
  in a few lines each over the paint verbs, one calling `super`: `SystemTest_macroSixVariantsInAFewLinesEach`;
- where a tool's vocabulary ends (§10): `SystemTest_macroAToolsMemberListEndsAtTheMark`,
  `SystemTest_macroAToolsSaveRefusesAWidgetsOwnMember`, `SystemTest_macroAVariantRedefinesItsParentToolsHook`; a
  tool class removed under a hover, never during a stroke: `SystemTest_macroAToolClassGoesUnderAHoverNotDuringAStroke`;
  its holders given the tool it was made from whichever door removes it, the code browser's Remove among them:
  `SystemTest_macroAToolRemovedInTheCodeBrowserFallsBackToItsOriginal` (the cell's door:
  `SystemTest_macroRemovedVariantFallsBackToItsOriginal`);
- a drawing's history: the undo tests of [`toolbars.md`](toolbars.md) §9.

A test that makes a tool class removes it before it ends and asserts none is left (`MarkWdgt.namesMadeHere`): a
world reset does not forget a class made at run time. The serialization rig holds a tool class made here across a
save and a load (`world.users.aToolSurvivesASnapshot`, `world.inspector.onAToolSurvivesSnapshot`), and the menu
sweep fires every row of a stock tool's cell and of a tool made here, in both modes.

Macro authors: `src/macros/MACRO-PATTERNS.md`, "Paint", teaches how a test opens a Draw window, arms a tool, draws a
stroke under both pointers and reads a drawing's pixels.
