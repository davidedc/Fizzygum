# Input and gestures — the pointer pipeline and the touch grammar

Present-tense reference for how pointer input reaches the world, and for the one gesture grammar
that lets a mouse, a pen and a finger drive the same geometry. Read
[`viewports-and-planes.md`](viewports-and-planes.md) for the scrolling-container side of the
grammar (the scroll-drag step this doc's hand installs the arming for),
[`widget-authoring-guidelines.md`](widget-authoring-guidelines.md) §9 for what a widget author
consults, [`../specs/drag-embed-interaction-spec.md`](../specs/drag-embed-interaction-spec.md) §6
for the dwell-to-arm machine the hold recognizer below is built on, and
[`../../Fizzygum-tests/DETERMINISM.md`](../../Fizzygum-tests/DETERMINISM.md) for the event-time
doctrine this whole pipeline obeys.

## The event family and the two construction boundaries

`PointerInputEvent extends InputEvent` (`src/events-input/PointerInputEvent.coffee`) is the ONE
family for every pointer kind: a mouse, a pen and a finger all arrive as W3C Pointer Events, so the
kind rides each EVENT as `pointerType` (`'mouse' | 'pen' | 'touch'`) rather than being implied by
which listener set delivered it — a hybrid machine (a trackpad and a touchscreen on the same
laptop) gets each stroke right with no device-level switch anywhere. Four subclasses carry no
fields of their own, only a `processEvent` that dispatches to the matching hand method —
`PointerdownInputEvent` → `world.hand.processPointerDown`, and the `move`/`up`/`cancel` siblings
the same way. Every event carries `worldX`/`worldY` (`undefined` when the event states no place —
see the position-head note below), `pointerId`, `isPrimary`, `pressure`, `button`/`buttons`, and
the four modifier keys.

Two construction boundaries build these events, and nothing else does:

- **`@fromBrowserEvent(event, isSynthetic, time)`** — the BROWSER boundary. A browser pointer
  event states PAGE coordinates; this is the one place `world.getCanvasPosition()` runs the
  page→world conversion, rounding to whole pixels (a pointer position can be fractional — a
  finger, a scaled page — and the rest of the system has no use for a fractional input position).
  `pointerType` is read straight off the DOM event, so it is real hardware fact, never a guess.
  Its callers are the four pointer listeners (on the canvas) of the world's input bridge,
  `world.browserInput` (`src/events-input/BrowserInputBridge.coffee`, a plain collaborator holding
  its world), whose other listeners build their own records the same way — each event family's
  `fromBrowserEvent` — for the keyboard, the wheel, the clipboard and a window resize. The world
  builds its bridge and installs the set at construction, and its dissolution removes it; the
  harness removes and re-installs it around every SystemTest, so a macro's synthetic events are the
  only input.
- **`@synthetic(...)` / `@syntheticTouch(...)`** — the MACRO boundary (the `Fizzygum-tests`
  toolkit is the one caller). Everything a browser reports about the pointer DEVICE is a
  deterministic constant here: `synthetic` bakes `pointerType: 'mouse', pointerId: 1,
  isPrimary: true, pressure: 0`; `syntheticTouch` bakes `pointerType: 'touch'` and
  `pressure: 0.5`. ONE factory per KIND, not one factory taking a kind argument, because what
  differs between them is exactly the device constants each bakes — the argument list is
  identical, so a caller learns nothing new to synthesise the other kind. Both take
  `worldX`/`worldY` last: a down/up usually states no place at all (only a move does), so no
  caller ever passes a hole to reach a later argument.

Every constructed event lands on `world.inputEventsQueue`, and the queue drains by EVENT TIME, not
arrival order or wall clock: `WorldWdgt._playQueuedEvents` walks the queue and stops the moment it
meets an event whose `.time` is later than the INPUT CLOCK, `WorldWdgt.inputClockNow()` — the rest waits
for a later cycle. With no macro playing (and in a build without the harness) the input clock is the
cycle's start, `WorldWdgt.dateOfCurrentCycleStart`; while a macro plays it is the macro's own due time
(`MacroToolkit.inputClockNow`), which runs with real time between the macro's steps, so a gesture still
drains over its own span of real frames, while every time the macro stamps is its schedule from a fixed
epoch — a hold across two of its steps is what it wrote, never how long its waits took (`src/macros/CLAUDE.md`,
"Playback speed"). It is the one "now" an input reader may compare an event's time with. It stops the same way at an event that must WAIT (`InputEvent.waitsBeforeProcessing`): a
release, or a press while the hand carries something, whose drop would land the carried widget ON one
that keeps what arrives on it as paint (a drawing: `StretchableCanvasWdgt.keepsArrivalsAsPaint`) — the drop's
own resolved destination (`ActivePointerWdgt._releaseTargetFor`, with the dwell's verdicts and the event's
own time and place), not any widget under the pointer — while that widget's OWN text is not in yet
(`ActivePointerWdgt.landingWouldBakeColdText`); and a press while it carries nothing that lays a stroke on a
drawing holding a text PENDING, off that text, whose commit the stroke's opening would stamp (the climb the press
itself will take from the widget at the event's own place, `ActivePointerWdgt.strokeHostOf`, answering the
surface's pending stamp: `ActivePointerWdgt.pressWouldBakeColdText`). Both ask ONE trial
(`ActivePointerWdgt._wouldBakeColdText`: a trial picture of the widget, then the SWCanvas seam's
record of what drew placeholder glyphs, `swCanvasAnyDrewColdGlyphs`, joined with `world.anyTextDirty()`).
The same press waits, too, where the stroke it opens READS its surface (its tool class says so,
`readsItsSurface`: the fill's and the colour picker's) while any text's letters are not in
(`MarkWdgt.pressWouldReadColdText`: a trial of the read the stroke begins with, the surface's picture of the
chunk the pressed pixel lies in, so a text never painted yet, put down in the cycle of the press, asks for its
letters too; then `world.anyTextDirty()`): a kept mark keeps what its stroke read.
That event and everything behind it stay queued, in order, each with its own time, and it is asked again
next cycle until the letters are in, because a stamp and a kept read keep their pixels for good and must never
keep placeholder boxes. The wait lasts until the payload's atlases SETTLE: a load that fails ends it (the stamp
then keeps the boxes every text of that size shows on the page), and a load that never settles holds
every input behind it until the browser gives the load up. The trial is a paint, and one that throws is
a paint error like any other (`WorldWdgt.notePaintError`: reported, its widget banned and hidden); a hidden
widget is never stamped; a playing macro's due time does not run on while an event is held
(`MacroToolkit.noteInputHeld`), so nothing behind it comes due in a burst. While an event is being
dispatched, `WorldWdgt.timeOfEventBeingProcessed` holds *that* event's own `.time` (and keeps it after:
it is cleared only at the world's teardown, so anything reading it between dispatches — a probe,
page-side tooling, a per-cycle re-entry — reads the LAST event's time, not a live one); this
is the ONE clock every deterministic recognizer in the hand reads. **This is the determinism law
the whole pipeline stands on: a recognizer decides on the EVENT's own time, never
`Date.now()`/`setTimeout`** — see `Fizzygum-tests/DETERMINISM.md`. A macro's non-scaled recognition
windows (`clickGuardWindowMs`, `dragFloorMs`, the hold's own margin) exist to keep a
compressed-speed replay crossing those same windows in real terms; none of them relax the law
itself.

## The hand's per-stroke model

`ActivePointerWdgt` — "the hand" — is the world's one pointer: hit-testing, grabs/drops,
multi-click recognition, the drag-embed dwell machine, pop-up dismissal, and the press-and-hold
recognizer below. Its entry points take the immutable event value directly:
`processPointerDown/Move/Up/Cancel(e)`. It records `@pointerType` off every down and every move —
**the branch key for the whole grammar, and it is per-STROKE, never a device mode**: a hybrid
machine mixes a trackpad, a pen and a finger in one session, and each stroke answers for itself. A
`'mouse'` or `'pen'` stroke takes exactly the paths it always has; only a `'touch'` stroke consults
anything below.

### The stroke's selection

A drag can mean a selection in the text the press landed on, beside a lift and a scroll, and the hand owns that
stroke as it owns the other two; a text has no press or pressed-move handler of its own. Three fields of the hand
carry it:

- **`textToSelectIn`** — the text a drag from this press selects in. Booked in `processPointerDown`, where what a
  drag would lift is booked (`wdgtToGrab`), when the pressed widget answers `selectsWhenDragged()`: the text holding
  the caret, or a text declared selectable (`enableSelecting`) that nothing would lift (`StringWdgt`). A press books
  at most one of the two. Cleared at the next press, with the press's other bookings.
- **`_strokeSelects`** — this stroke's drag is a selection in that text. Fixed once, in
  `_notePressTravelledPastDragThreshold`, at the drained event where the press crosses `grabDragThreshold` (where
  its scroll is fixed too), and only while the stroke does not scroll, means a mouse drag (`strokeMeansMouseDrag()`,
  below) and holds the left button; cleared with the press-and-hold recognizer. The commit anchors the selection at
  the slot the press went down on (`StringWdgt.beginDragSelection`, the press point mapped into the text's plane
  before anything of the stroke has moved it), and names that text the editor focus, as a click on it or a finger's
  hold on it does (`_focusAsAClickOnNoSettle`: the text tools act on what the stroke selected; a drag ends in no
  click), and from then on every drained move of the stroke extends it to the
  slot nearest the pointer, over the text or not (`_stepStrokeSelection` → `extendDragSelection`, after the move's
  own dispatch, only while a button is down: a pointer passing later extends nothing), the caret following where the
  text holds one. A selecting stroke owes no click (`_strokeOwesNoClick`).
- **`textWithStandingSelection`** — what a selecting stroke LEAVES: set at the commit when the text holds no caret,
  so its selection stands after the stroke, until a press anywhere but on that text or on editor chrome ends it
  (`_endStandingSelectionUnlessPressedOn`, the first act of the funnel that ends an edit,
  `stopEditingIfWidgetDoesntNeedCaretOrActionIsElsewhere`; a click on the text ends it there, `StringWdgt.activated`).
  A copy or a cut reads `WorldWdgt.textHoldingSelection()`: the text being edited, else this one. And SHIFT WITH A
  MOVEMENT KEY EXTENDS IT, as on a page that takes no typing: the text is the editor focus, so with no caret live
  the key comes to it (`WorldWdgt.pressKey`), and it takes Shift with a key the caret reads as a movement
  (`StringWdgt.processKeyDown`, the verb read by `CaretWdgt.verbFor` on the person's keyboard family). Its moving
  end (`endMark`) goes where a caret's move of that verb lands from it, the end the drag began at (`startMark`)
  stays, and the selection may cross it; an Up or a Down goes by the moving end's own column, no caret appears and
  nothing scrolls to follow. A key with no Shift is not the text's, nor is any key once it holds no selection (a
  click on it ended it, the hand still naming it) (`SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection`).

The two texts are WIDGET references, so a dying widget, or one put away, is forgotten from them too
(`_forgetBookingsLeavingWith`), and the world's teardown forgets the standing one (`_forgetGestureBookkeepingNoSettle`).

### The widget-facing dispatch surface, named by TIER

The hand's five entry points turn each event into dispatches onto widgets, and the names say which
of two tiers a handler is on — the boundary is legible in the name SHAPE, so a widget author can
see at a glance whether a verb carries a certified meaning or a raw phase:

- **Facts — stroke-phase narration, no interpretation.** `pressBegan(pos)`, `pressMoved(pos,
  button)`, `pressEnded(pos, button, buttons, ctrl, shift, alt, meta)`, `pressCancelled()`,
  `hoverEntered()`,
  `hoverMoved(pos)`, `hoverExited()`, plus the in-place drag pair `nonFloatDragging(point, anchor,
  travel)` / `endOfNonFloatDrag()`, a control's drag as the hand measures it ("What a drag means",
  below). A fact says what the pointer did and nothing about what it meant; the 3D
  plot's spin, a slider and a hover highlight all want the raw phase (a text's selection is the hand's: the
  stroke's selection, above).
- **Gestures — the guarantee the hand CERTIFIES before dispatching.** `activated(pos, …)` means
  "this stroke, examined, meant an activation": multi-click recognition ran, a drag away
  suppressed it (`w == @mouseDownWdgt`), a hold or a drag-scroll suppressed it
  (`_strokeOwesNoClick()`), and so did a gesture one click of which already acted for the whole of it
  (`_releaseGoesOnWithAnActedGesture`: one gesture, one act, below). `doubleActivated(pos, …)` /
  `tripleActivated(pos, …)` are the folded multi-click, told after the click that completes it;
  `contextMenuRequested(pos)` is the context gesture from either trigger;
  `scrolledBy(deltaX, deltaY, deltaZ, altKey, button, buttons)` is "a scroll step was asked of
  you". Buttons, toggles and menus consume gestures and never facts.

**The modifiers at a click are the RELEASE's.** A click is handed the facts of the release that made it —
`activated(pos, button, buttons, ctrlKey, shiftKey, altKey, metaKey, partOfDoubleClick, partOfTripleClick)`, the last
two saying whether it continues a double or a triple click — and the double or triple click that release completes
is handed the same seven facts (`processDoubleClick w, e` / `processTripleClick w, e`: `doubleActivated(pos, button,
buttons, ctrlKey, shiftKey, altKey, metaKey)`), so a gesture made with a key held is known as one at every verb it
reaches; a text that escalates its double click hands the facts on (`StringWdgt.doubleActivated`). No double or triple
click's receiver reads a key: the facts ride every click verb alike. A modifier is the
KEYBOARD's state, not the pointer's: a finger's tap carries the flags a mouse's click carries (a tablet with a keyboard
attached has both). Each key has its readers. **Shift** at a click EXTENDS an editable text's selection to the click
point instead of moving its caret (`StringWdgt.activated`; a scrolled pane holding one text hands the flag on with the
click, `ScrolledPaneWdgt.activated`). **Meta** — the key a Mac's keyboard calls Cmd — on a gesture's FIRST click, at a
button that names a thing to open in a new inspector (`ButtonWdgt.toOpenInANewInspector`: a row of an inspector's list,
its class button, a step of its trail), opens that thing in a window of its own INSTEAD of the button's action, before
any of it runs (`ButtonWdgt._opensApartOnClick`, read by `ButtonWdgt._actOnClick`, the one seat for both clicks of the
button family, `ButtonWdgt.activated` and `LabelButtonWdgt.activated`). That click is CONSUMED: it escalates no
further (`ButtonWdgt.activated` escalates only a click its act lets go on), so no holder it would climb to raises
itself over the new window (`PanelWdgt.activated`), and it tells the hand that it acted for its whole gesture
(`ActivePointerWdgt.noteClickActsForItsGesture`), whose later clicks then do nothing at all (one gesture, one act,
below): a Cmd-double-click opens one window and changes nothing else. A gesture whose first click was plain stays
plain: Cmd held on its second click does the plain double, the button's action, then its double action
(`ButtonWdgt.doubleActivated`). **Ctrl** is read at the PRESS, never at a click: a press with Ctrl held is a secondary press
(`processPointerDown`: `e.button is 2 or e.ctrlKey`), whose release dispatches the context gesture, so no `activated`
follows it. A PC keyboard therefore has no Ctrl+click left to give a click verb: on a PC a thing an inspector names
opens apart through its context menu's "Open in a new inspector" row, which a Cmd-click only shortens. A KEYSTROKE's
modifiers are another matter: the caret's chord table reads them (the keyboard family, below).

**One gesture, one act.** A click that acts for its whole gesture (the opening click above, told by its widget at the
click, never guessed from what the click left) arms the hand's record of that gesture, `_actedGesture` — a
`MultiClickRecognizer` armed with that release's position and EVENT time — and every later press and release of the
gesture is consumed, wherever it lands and whatever keys it carries. "Later" is measured as a double click is folded,
by the gesture's own measures and never by the widget under the pointer, which the act may just have covered with a
window of its own: a PRIMARY press or release (the left button, no Ctrl) within `doubleClickWindowMs` (300) of EVENT
time and `grabDragThreshold` (7 px) of the gesture's click before it (`MultiClickRecognizer.continuedBy`), read through
ONE query at both ends of a click, `_pointerContinuesAnActedGesture`. Such a PRESS takes no audience
(`processPointerDown`'s own branch): no `pressBegan`, so nothing is raised over the window just opened
(`Widget.pressBegan`); no edit ended, no menu or handle put away, nothing booked to grab, drag or hold, and it lands on
no widget (`mouseDownWdgt` cleared), so no release of it is a click. Every RELEASE meets the record once, before
`processPointerUp` picks its branch (`_releaseGoesOnWithAnActedGesture`): a later click carries the record on to
itself, so the click after it is measured from it, as a triple click's third is from its second, and takes the branch
that owes no click; any other release ends the gesture and forgets the record. Arming the record forgets the double
and triple candidates the opening release armed, so the gesture folds into no double or triple click either. A teardown
and a cancelled stroke forget it with the rest of a press's bookkeeping (`_forgetPressBookkeeping`).

A gesture is named for what it certifies, never for the presumed use — `activated`, not `chosen`
or `buttonPressed`, because whether the consumer treats an activation as a choice is the
consumer's business. Nothing at this boundary carries a device word: `scrolledBy` is the WIDGET
verb, while `wheel`/`WheelInputEvent`/`processWheel` name the W3C stream on the pipeline side,
where the device is the literal truth.

### The press lifecycle — one beginning, exactly one ending

A primary press is a BEGINNING told to an AUDIENCE, and every member of that audience is told
exactly one ENDING (but for a later press of a gesture that acted, which begins nothing and takes no audience: one
gesture, one act, above). The contract lives once, beside the hand's `_pressAudience`:

- **The climb.** The hand drives it (`_climbPressFrom`): `pressBegan` goes to the widget the press
  hit, with the pointer in its own plane, then to its parent, for as long as each receiver answers
  that it passes the press on — `pressBegan` RETURNS `true` to hand it up and anything else to keep
  it (`Widget.pressBegan` raises and answers `true`, and a text passes every press on, its drag the hand's;
  a halo handle, a 3D plot, a slider's jump, a palette, a piece of
  layout chrome that owns its drags — a division stack's divider and the split button joined to it, an
  inspector browser's divider among them, between two columns of its set or between its set and its body below,
  with its tab across or turned a quarter, `LayoutChromeWdgt.pressBegan`, so a pane around it that scrolls by a
  plain drag never scrolls under its drag — and the world keep it). Who heard the press is RECORDED, leaf first,
  and never re-walked: a lift re-parents what it picks up, so the chain at the release is not the
  chain the press climbed.
- **The endings.** `pressCancelled()` the moment the stroke becomes something that is not a press
  on that content — a SCROLL (decided once, at the drained event where the press leaves the grab
  radius, by `_strokeScrolls`, the same predicate the click decision reads): the members INSIDE the
  pane that took the stroke are cancelled, since the pane carries them and does not press them,
  while that pane and the members above it keep the press; a LIFT (the hand starts a float-drag):
  the whole audience, and the drop owes nothing more; an ABORT (`processPointerCancel`): whatever is
  still owed; a CLOSE (`noteWidgetClosed`): the members inside a widget put away mid-stroke. Otherwise `pressEnded(pos, …)` at the RELEASE, to every member still owed one, leaf
  first, each with the pointer in its own plane — wherever the release lands, on every release,
  a hold-consumed one and a scroll's included. A member is struck off before it is told, so nobody
  hears twice; a member that dies mid-stroke leaves the audience with its subtree, and one put away
  mid-stroke is told `pressCancelled` as it goes.
- **A scroll ends where its stroke does.** The pane a stroke's scroll went to keeps the press, so it
  hears the ending too, and its drag-scroll step pays the stroke's release flush THERE —
  `pressEnded` from the release point, `pressCancelled` from where the pointer stands — never in
  whichever frame first sees the hand let go (`ViewportWdgt.pressEnded`). A release and the next
  press drained in one frame therefore lose nothing: the next press stopping the step ends only a
  glide (`Fizzygum-tests/DETERMINISM.md` §3l).
- **The look.** Neither ending says where the pointer is. A receiver picks the look it ends in from
  where the pointer actually stands, by asking the hand (`restsOn` — a mouse or a pen rests on what
  it stopped over; a finger never rests anywhere), never by assuming it is still over it. The hover
  look on ARRIVAL asks the same fact (`pointerCanRest`, of which `restsOn` is the per-widget form), so
  a finger lights nothing as it arrives: were it lit on arrival and left at rest by its press's
  ending, the look under a finger would depend on whether a burst of its moves got ahead of content
  its drag-scroll had not moved yet and came back over it at the next re-sync
  (`Fizzygum-tests/DETERMINISM.md` §3n). That holds while a finger CARRIES something too: what it
  carries a payload over shows no hover look. What a drag shows is the drop's own feedback — the
  target's ring, a dock band's wash, a window's charging ring and armed label
  (`_updateDragEmbedStateMachine`) — and every pointer gets that. So after either ending a widget
  shows what the hand answers as it paints: hovered under a resting mouse over it, at rest otherwise.
  **The page's cursor is one of these looks, and no widget shows it.** A widget whose press or rest
  the pointer should say DECLARES its cursor (`pointerCursor`, a CSS cursor name: a split's piece its
  axis, a frame's grip its resize, a link's button a link's hand); the hand derives the page's cursor
  from the same facts its other answers read (the widget it drags in place first, then the innermost
  widget it rests on or presses that declares one, else the page's own) and writes it to the world's
  canvas, once a cycle, before paint (`ActivePointerWdgt.reconcilePageCursor`, called by the world's
  cycle beside the tooltip's station: the one write there is). So a cursor cannot be left up by a widget that went away under the pointer, nor
  taken down by one the pointer left for another that declares its own. A list row's look of being its list's SELECTION is no state it keeps, so neither ending
  has a selection to restore: the row reads it from the list's model as it paints
  (`MenuItemWdgt._shownState` → `CommandPanelWdgt.showsAsItsSelection`, the list's `selected`), a
  live press on one of the list's rows taking it off the others while it lasts — so either ending
  leaves the row at rest and the list showing its model's selection, whether the release clicked,
  landed elsewhere, or the stroke scrolled.
- **The click** is a separate verdict, made after the endings and gated exactly as before.

It is what iOS (`touchesCancelled` when a scroll view takes the touch), Android (`ACTION_CANCEL`
when a parent intercepts) and the web (`pointercancel` when the browser pans) do: the container
taking the gesture cancels the content's press. Pinned by `SystemTest_macroEveryPressIsToldItsEnding`
(both pointers) and `SystemTest_macroMouseDragScrollOfMenuRowsFiresNoRow` (mouse).

### The press-and-hold recognizer

Built to the drag-embed dwell machine's exact template (`drag-embed-interaction-spec.md` §6): the
decision is elapsed EVENT time from the press origin while the pointer stays within
`grabDragThreshold` (7 px — the dwell's own notion of "stationary", reused rather than duplicated)
of it, decided on `WorldWdgt.timeOfEventBeingProcessed`, never a wall-clock timer.
`_beginPressAndHoldRecognition` starts it at every press booked on a widget (`_bookThePressOn`; a press
that lays a tool's stroke is booked on none and starts none), recording
`pressOriginPoint`/`pressOriginEventTime`; a `'mouse'`/`'pen'` stroke arms immediately and consults
no clock at all: all the recognizer keeps for it is whether the stroke travelled past
`grabDragThreshold` (`_pressTravelledPastDragThreshold`), which the release's click decision reads.

A `'touch'` press arms immediately too, in exactly one case: `_touchPressArmsAtOnce` walks the
pressed widget's ancestry and answers `true` the moment it finds a chrome surface
(`ownsDragsStartingOnMe?()`), or answers `true` if NOTHING in the ancestry would claim a plain
drag for scrolling (`claimsPlainDragsForScrolling?()`) — a hold is demanded only where a plain drag
would already mean a scroll. Otherwise the press must HOLD: `_advancePressAndHoldRecognition` runs
at every drained pointer event of a live press **and** at the per-cycle hover re-sync
(`WorldWdgt.doOneCycle` → `@hand.reCheckMouseEntersAndMouseLeavesAfterPotentialGeometryChanges()`
→ `_dispatchEventsFollowingMouseMove` → the recognizer's own tail) — the same seat the dwell
machine uses, so a moving finger and a motionless one are both advanced. The between-events check
reads `_holdDecisionTime`: at a drained event that IS the event's own time, and only that — an
event processed late, behind a release the world held (above), still says when the finger did what it
did, so a tap replayed a second late is still a tap. Between events (the per-cycle re-sync) it may
also consult the input clock (`world.inputClockNow()`), never past the time of input already queued (that is
news from the finger, which the clock may not overrule): the head of `world.inputEventsQueue`, an
`InputEventsQueue`, which `clear` empties by taking its elements out (it extends `Array`, and assigning its
`length` would remove nothing, leaving an event played long ago at its head and the clock held at the press
for ever). That consultation is SUPPRESSED whenever
a test is playing (`aTestIsPlaying()`, the boot's one answer to that question) — the momentum glide's
own idiom (see `viewports-and-planes.md`) — so a replayed macro stroke stays purely
event-determined and its screenshots reproduce, while a real finger holding perfectly still off
the harness still gets its menu on time. Once elapsed time crosses `pressAndHoldMs` (500,
`PreferencesAndSettings.pressAndHoldMs`) the hold FIRES, at most once per stroke. It is the context
gesture's alternate trigger: it SELECTS the pressed widget as a right-click release does (the leaf the press
hit, under the same ancestry opt-out — `world._setEditorFocusNoSettle`, focus first), then dispatches
`contextMenuRequested` on it, so a finger sees which widget the menu acts on. A plain finger drag leaves
the hold radius first, so the hold never selects for it: over a scrolling surface it scrolls and selects
nothing (a scroll is not a click, on any pointer — below), and where a press arms at once (a tool's
stroke; a press no pane above would scroll) its release selects what it acted on, exactly as a mouse stroke's
does.

**That suppression is an IDIOM with three applications, and the third one is the pressed-move
channel.** Anything a per-cycle re-entry produces is counted in CYCLES — wall clock — while
everything a drained event produces is counted in EVENT time; where the two can disagree
visibly, the cycle-driven half is suppressed while a test is playing (`aTestIsPlaying()`). Beyond the momentum glide (`viewports-and-planes.md`) and the
hold's between-events check above, `_dispatchEventsFollowingMouseMove` takes an `atDrainedEvent`
seat argument — `true` from the move pipeline and the teleport, `false` from the per-cycle hover
re-sync — and under a paced replay it dispatches `pressMoved` only from the drained-event seat.
The reason is reproducibility of what a pressed move does: every pressed-move consumer is idempotent at a
standing position, so off the harness the re-sync's extra moves cost nothing and a finger holding
perfectly still keeps receiving them; but a cycle landing between the event that ARMS a touch
stroke and the next queued move turns one withheld move into a delivered one, which another run does not
deliver. A tool's stroke is not among them: no widget is handed a pressed move while the hand lays one
(`pressedMovesAreWithheld`), and the stroke takes drained moves alone. Hover moves are unaffected —
re-deriving who the pointer is over is exactly what the re-sync exists for.

Two things silence it first: a press that has already become a float-drag (the dwell machine owns
that territory), and a booked non-float target that has already MOVED away from the press origin
(a slider or handle actually being dragged) — but NOT one that is merely booked and hasn't moved
yet, so a finger resting on a slider still gets its hold. And a move past `grabDragThreshold`
before the hold fires does NOT re-anchor the way the dwell's linger does: it commits the stroke as
a plain drag — a scroll — for the rest of its life, and if a hold menu was already standing, that
move dismisses it: the same dismissal sweep the press-down path runs, asked to take the pop-up the
hold opened (`_pressHoldMenu`, booked as its menu request opens it) and no other fresh one
(`cleanupMenuWdgts alsoKillTheseFreshMenus:`). It does so BEFORE the move is hit-tested: while the
hold's menu stands, `processPointerMove` advances the recognizer ahead of its hit test, as the
release does, so the move goes to what the drag is about and not to the menu it removes. A tool's stroke
never meets one: its press is booked on no widget, so a finger held still on it past the hold time opens no
menu, and every later move is the stroke's, one line (`SystemTest_macroAStrokeHeldStillBeforeItTravelsIsOneLine`).
The move's lift runs after (`determineGrabs`), so a pop-up the lift raises — the message a refused
copy shows — is fresh, and stays for the person to read. Test:
`SystemTest_macroRefusedToolCopyIsNotCarried` under the finger.

### Arming and its two capabilities

The recognizer's one derived fact is `_pressArmedForMouseSemantics` — do this stroke's drags mean
what a mouse's would? — read everywhere as `strokeMeansMouseDrag()`
(`pointerType isnt 'touch' or _pressArmedForMouseSemantics`). It becomes true at the down for
`'mouse'`/`'pen'`, for a press that lays a tool's stroke under any pointer (`ActivePointerWdgt._beginHostedStroke`),
and for a touch press the grammar arms at once (`_touchPressArmsAtOnce`: on chrome, or where nothing would claim a
plain drag for scrolling), and at the hold's firing otherwise. Two
capability queries decide chrome and scroll-claiming, dispatched `?()` — nothing stubbed on
`Widget`, the capability-query idiom `widget-authoring-guidelines.md` §14 documents — and asked by
ANCESTRY, so a leaf of composed chrome (a bar's close button, a slider's thumb) answers through
its owner:

- **`ownsDragsStartingOnMe()`** — does a chrome surface own a press that starts on me? — answered
  `true` by `HandleWdgt`, `PaletteWdgt`, `FrameBarWdgt`, `StackElementsSizeAdjustingWdgt`, an
  inspector's split button (`SplitGripWdgt`), and `SliderWdgt` (whose thumb only answers while its indicator presentation is `'fat'` — a thin
  indicator is intangible and can't be pressed at all), and a drawing (`StretchableCanvasWdgt`) while a tool is
  in its reach — asked of a press that climbs to it from its pending text or from chrome standing on it, which then
  arms at once and is never latched by the pane around a drawing larger than it (a press on the drawing itself lays
  the tool's stroke, armed without asking); with no tool in reach it answers `false` and a drag pans the pane
  (`toolbars.md` §4.2).
- **`claimsPlainDragsForScrolling()`** — would a plain drag here be claimed by a scroll surface? —
  answered by `ViewportWdgt`: `isScrollingByfloatDragging and isScrollableNow()`, the same three
  facts (takes drags at all, policy allows scrolling, overflow to move) its own scroll-drag step
  installs on.

### The four consumers of `strokeMeansMouseDrag()`

- **The float arms** (`ActivePointerWdgt.determineGrabs`) — a widget that `detachesWhenDragged()`
  (or a template) is picked up onto the hand only while the stroke means a mouse drag; an
  un-armed touch stroke falls through and the scroll surface underneath takes the gesture
  instead. The non-float arm (sliders, handles) is untouched — reaching it already means the
  press landed on chrome, which arms at the down.
- **`ViewportWdgt`'s scroll-drag step** — see [`viewports-and-planes.md`](viewports-and-planes.md).
- **The `pressMoved` channel**, at its ONE dispatch site: the over-list loop in
  `_dispatchEventsFollowingMouseMove`, which dispatches `hoverMoved(pos)` when no button is down and
  `pressMoved(pos, button)` when one is. While a touch stroke is un-armed, no pressed move is
  dispatched at all — a finger sliding over the 3D plot must not spin it, while the surface beneath
  it scrolls instead. Hover moves are
  untouched; `'mouse'`/`'pen'` always mean a mouse drag, so the channel reads exactly as it did
  before the grammar existed. **One pressed move per pressed event, from one site**: the
  `button` on `pressMoved` is a plain FACT (`"left"`/`"right"`), not a discriminator between
  meanings. No tool's stroke takes the channel: while the hand lays one no widget is handed a pressed move
  (`pressedMovesAreWithheld`), and a drag under another button over a surface with a tool in reach shows where the
  tool would land and lays nothing (`_showTheToolInReach`). The
  pressed move reaches every widget under the pointer, whoever's press it is: a receiver that acts
  only on its OWN press (the 3D plot's spin, `Example3DPlotWdgt`) knows that press by an anchor set
  at `pressBegan` and dropped at either ending — and while that press is live, its ending, not a
  `hoverExited`, is what ends the press's effects.
- **The selection's commit** (`_notePressTravelledPastDragThreshold`). A stroke from a press on a text that
  selects when dragged becomes a selection (`_strokeSelects`, the stroke's selection above) only while it means a
  mouse drag, and the pane above then yields it (`ViewportWdgt._strokeActsOnWhatItPressed`, the pane's gate). An
  un-armed touch stroke commits nothing: its press may be the start of a scroll, so the pane takes the stroke, as
  iOS and Android give a scroll view the touch over its text; a hold, then slide selects. A tap is still the
  text's (its release clicks it, and an editable text opens its edit at the click), and so is a finger press the
  grammar arms at once (no scroll surface above), which selects at once. Pinned by
  `SystemTest_macroFingerSwipeOverSelectableTextScrolls` and `SystemTest_macroDragOnTextSelects`.

### What a drag means

Where the press lands decides what a drag from it means, and the four meanings a stroke can take beside a control's
own (a lift, a scroll, a selection, a tool's stroke) are each the hand's, as the measuring of a control's own is
(a control's drag, below): a primary press on a surface that takes marks
(a drawing, the desktop, a plain panel, a Maker's page being edited), or on what stands on it, with a tool in its
reach lays that tool's stroke (`ActivePointerWdgt.strokeHostOf`: the first widget up from the pressed one that takes
marks, `Widget.surfaceTakingMarksOnMe`, short of editor chrome, a widget a tool is still making — a drawing's pending
text, a press on which puts the caret back in it — and a window's edge; the tool, the class its holder of the tool
holds, `User.toolClassHeldFor`, unless that tool leaves the press to the widget pressed, `leavesThePressTo`: the text
tool does, on a text that takes typing, so the press puts the caret there), booked on no widget, so its release is no
click and a finger's
hold opens no menu (a right-click, or Ctrl, is no stroke: the menu is the mouse's); a window moves by its strip alone, since it takes no drag
through its content (`FrameWdgt.takesNoDragThrough`, asked by `Widget.findFirstLooseWidget` of the child the climb
came through); a document takes none through a paragraph it places that is declared selectable and is no template
(`DocumentViewportWdgt.takesNoDragThroughItemOnPlane`, asked through its page, `VerticalStackPanelWdgt.
takesNoDragThrough`), which its grip lifts instead, as every item of an edited document moves by its grip (below); a text selects where it holds the caret or is declared
selectable and nothing would lift it (the stroke's selection, above); a pane takes what is left that it can scroll.

| the press lands on | a mouse's drag | a finger's plain drag | a finger's hold, then slide |
|---|---|---|---|
| a window's strip: its bar, a band's grip, its border | moves the window | moves the window | (the same; a bar arms at once) |
| a pane's own ground, something to scroll | pans the pane | scrolls it | opens the menu, then pans |
| a pane's own ground, nothing to scroll; any other content that is not loose | nothing | nothing | opens the menu |
| text declared selectable where nothing lifts (view-mode content, a paragraph of a document, a field or code pane in a window), and any text holding the caret | selects | scrolls the pane; selects at once where nothing scrolls | opens the menu, then selects |
| an item's grip (beside each item of a document being edited: a paragraph, a clock, a picture) | lifts the item | lifts the item | (the same; the grip arms at once) |
| a loose item with no caret in it (a text or shape on a slide or the desktop, a template) | lifts it | scrolls the pane where one scrolls, else lifts it | opens the menu, then lifts it |
| a control (a slider, a button, a scroll bar, a divider) | its own gesture | its own gesture | its own gesture |
| a thing with no strip (an untitled pop-up, a desktop icon, a bare widget on the desktop) | moves it by its body | moves it | moves it |
| a surface that takes marks with a tool in its reach, or what stands on it (not a drawing's pending text; with the text tool, not a text that takes typing) | the tool's stroke | the tool's stroke, at once | the tool's stroke, no menu |

A pen's drag means what a mouse's does. No row differs in what is DRAWN between the pointers. Pinned by
`SystemTest_macroWindowMovesByItsStripAlone`, `SystemTest_macroDragOnTextSelects`,
`SystemTest_macroDocumentItemMovesByItsGrip`, and, for the stroke's row, `SystemTest_macroAToolInHandMakesNoMarkOnChrome`
and `SystemTest_macroAFingerDrawsAtOnceOnASlide`.

**A control's drag.** A control is a widget the hand drags IN PLACE: it defines `nonFloatDragging` and does not detach
when dragged (`detachesWhenDragged`: a slider's button, a handle on the widget it sizes or moves, a window's grip, a stack's
divider, a palette). The grab funnel hands a control back before it asks any holder (`Widget.findFirstLooseWidget`), so
no drag climbs past one, and under a finger its drag arms at once where it, or a widget holding it, owns the drags that
start there (`ownsDragsStartingOnMe`). What the drag DOES is the control's; how it is MEASURED is the hand's, once for
them all. At every move the hand hands the control one step, `nonFloatDragging(point, anchor, travel)`
(`ActivePointerWdgt._stepNonFloatDragTo`): `point` is the pointer in the plane the drag is measured in, `anchor` what
the drag is measured from, taken once as the drag began, and `travel` the pointer's travel in that plane since the step
before, absent at the first step. So a control maps no pointer and keeps no anchor. It may say two things, each asked by
existence: `dragPlane()`, the widget whose plane its drag is measured in (its own where it says nothing:
`_pointInDragPlane`), and `dragAnchorAt(point)`, what a drag beginning at that point is measured from (where in the
control the pointer took hold where it says nothing: `_anchorOfADragBeginningAt`). An inspector browser's divider says
both (`InspectorDividerWdgt`): its drag is measured in the plane its holder's scroll leaves still, and from one number,
the pointer along its axis less the size of the cell it sizes. The split button that moves the same divider for a finger
answers both with the divider's and hands every step on, so one handler makes the one write (`SplitGripWdgt`). A drag
can also begin away from the pointer: a press on a scroll bar's track asks the hand to drag the bar's button as if the
pointer had taken hold of its centre (`SliderWdgt.pressBegan`, `ActivePointerWdgt.nonFloatDragWdgtFarAwayToHere`),
handing on the point it was itself handed, which is in that plane already, and its first step has a travel: from the
button's centre to the press. The drag ends with `endOfNonFloatDrag()`. Pinned by
`SystemTest_macroTrackPressPagesTheSameInAnyPlane` (one press pages the same document alike upright, turned on an
island and inside a scrolled document); by a control dragged on a turned or scaled island, each family once:
`SystemTest_macroSliderDragTracksAxisInRotatedIsland`, `SystemTest_macroTransformFrameResizeInsideScaledIsland`,
`SystemTest_macroStackAdjusterInTiltedIslandMapsPointerToPlane` and
`SystemTest_macroPaletteDragPicksCorrectColourInRotatedIsland`; and, for the divider's two answers and the button's
relay, by `SystemTest_macroInspectorDividerSizesOneColumn`.

**A document's items and their grips.** While a document is edited its page keeps a room on its left as wide as a
band's strip (`barStripThickness`; `DocumentViewportWdgt.leftPaddingOfPlane`, read by every reader of the stack's
left inset through `VerticalStackPanelWdgt._leftPadding`), when it holds an item: none in view mode, none on a page
of templates. Its left margin narrows to the frame border's width then (`ViewportWdgt.planeLeftMargin`), so the
room is the strip's own column, under a docked toolbar's strip, and its items start where the toolbar's first tool
does. Beside each item of the page (`_isAnItemOfMyPage`: whatever the page lays out, text or not, never a
drop slot, an adder or a template) ONE grip (`ItemGripWdgt`) stands in that column: a BAR a strip cell wide
(`barIconSize`) and as tall as the item, wearing the strip's grip dots (the look: `visual-design-system.md`); a
text's bar joins the text's block, the two facing corners of each square (`DocumentViewportWdgt._gripJoins`,
`itemShapeOfTextOnPlane`), a seam of the page between them. The dots' middle stands at the LOWER of the middle
of a text's first line and the middle of the item's top cell (the item's top a cell tall, the whole item when
shorter): a one-line text's dots by its line, a taller text's no higher than its bar's first cell, a large first
line's by that line, a clock's by its top (a tall item scrolled past its top takes its grip's dots out of view
with it). The grip's box is the bar and a cell centred on the dots, so it is never a smaller target than the
44 rule asks. It is placed at each arrange of the document
(`DocumentViewportWdgt._placeItemGrips`), so an item arriving gets its grip, one leaving takes its grip with
it, and the grips come and go with edit mode. Every row moves the same way, by its grip, whatever a drag on the item
itself means: a paragraph's selects in it (the row above), a list's scrolls, a drawing's paints, and an item whose
drag means nothing else (a clock, a picture) still lifts on it too. A grip shows exactly while its item shows
(`ItemGripWdgt.showAsMyItemShows`): a hidden item keeps its place and looks as gone as one in the bin, and since a hide
moves no layout, `Widget.hide` and `show` tell the holder (`_reactToChildShownOrHidden`), whose page's document shows
or hides the item's grip with it (`DocumentViewportWdgt.noteItemShownOrHidden`), pixels only. A copy of a document
holds no grip and schedules the arrange that stands them (`DocumentViewportWdgt._reactToBeingCopied`), as a restored
one does. A press on a grip lifts its item (`ItemGripWdgt.findRootForGrab`),
which ends any edit; a finger's arms at once, the grip owning the drags that start on it. A grip is the edit's chrome:
no layout counts it (`isLayoutInert`), a click on it keeps an edit in progress (`excludedFromEditorFocusTracking`), a
copy or a save leaves it out.

### The context gesture's two triggers, and what a hold's release owes

The context gesture is ONE widget verb, `contextMenuRequested(pos)`, with TWO triggers that meet
AT the widget rather than one level below it. A secondary press's release climbs to a
`contextMenuRequested` implementor and calls it; the hold fires by climbing from the pressed
widget to the same implementor and calling the same verb. `Widget.contextMenuRequested` is the
base every widget inherits — its body is `world.hand.openContextMenuAtPointer @` — so the titled
menu, the dev-mode disambiguation, the world's own menu (the climb reaches the world's
`buildContextMenu` the same way a raw right-click over empty desktop does) AND any override a
widget declares are inherited whole by BOTH triggers. Every widget's context menu is already
titled with its class-derived name (`Widget.buildBaseWidgetClassContextMenu`), so the hold needs
no title mechanism of its own. (A secondary press dispatches no down-fact of its own: there is no
secondary-press channel on the widget surface, only the hand's own right-press bookkeeping.)

A hold-consumed stroke's release dispatches no click — the same shape a right press has always
had (a right press never fires `activated` either) — via `_strokeOwesNoClick()`, which is
also true for a SCROLL, on any pointer (`_strokeScrolls`): **a stroke selects what it acts on, and
a scroll acts on the pane alone.** A finger's scroll is decided by the grammar (an un-armed touch
stroke that left the hold radius is a plain drag, i.e. a scroll, for its whole life); a mouse's or a
pen's is a stroke whose scroll owner — the innermost pane the press reaches with something to scroll,
told at the press (`ViewportWdgt.pressBegan` → `notePressTakenForScrolling`, not derived from the
pressed widget's ancestry, because a widget in between — a selectable text on a mouse or pen stroke, a
3D plot — can take the press for itself) — latched a pane as the press left the grab radius (it latches none for a stroke
that is lifting what it pressed), with no value control dragging. Neither a hold nor a scroll
withholds the press's ENDING: a hold-consumed release still ends the press (`pressEnded`), and a
scroll's release ends it for the pane and the members above it, the ones inside having been
cancelled at the commit (the press lifecycle, above). That rule is load-bearing,
not cosmetic: a scroll-drag carries the pressed row WITH the pointer, so the release lands on the
very widget the press landed on, and a plain `w == @mouseDownWdgt` test cannot tell a scroll from
an ordinary click — without it, every scroll would end in a click on whatever it scrolled past,
selecting it and firing it (a menu row's action, closing the menu). Pinned by
`SystemTest_macroMouseDragScrollOfMenuRowsFiresNoRow` (mouse) and the finger reference axis. A hold menu still
standing at release (the finger let go without moving) stays open as an ordinary transient menu;
the next outside tap dismisses it like any other.

### The tooltip: what a rest earns

A widget's `toolTipMessage` is a DECLARATION: the words shown when a pointer has rested on it. Nothing
calls a tooltip up and nothing takes one down. The hand keeps the pointer's STAY (`_toolTipStay`: the
host, where in it the pointer stands and the event time it came to stand there, whether it has rested,
whether a press spent it) and, at every dispatch of the over-list — a drained move and the per-cycle
hover re-sync alike (`_declareToolTip`) — writes `world.toolTipDeclared` exactly while the stay has
rested, is unspent, and the pointer is free. The world reconciles its one tip from that slot once a cycle, after layout, beside the
drag's ring and a held tool's feedback (`WorldWdgt.reconcileToolTip`, `world.toolTipWdgt`): made when
one is declared, placed by its host every cycle (`ToolTipWdgt.standByMyRaiser`, so it follows a host
that moves), destroyed when the declaration goes or names another. It is an ephemeral overlay as they
are: no pointer lands on it or on its words (`ToolTipWdgt._showsChildAsAPicture`), no copy or save
holds it, and a window raised under it stays under it. Unlike the ring and the feedback it casts the
desktop shadow (`ToolTipWdgt.castsShadow`): a plate lying on the desktop. The other labels the world
floats by a thing, a drag's armed label, its view-only badge and a pin-out's name, are the same plate,
each opened, placed and destroyed by its own reconciler.

- **The host** is the innermost widget of the over-list that carries a message
  (`_toolTipHostInReach`), whatever the pointer is doing.
- **A tip comes of a REST.** The stay has rested once the pointer, free, has stood at ONE PLACE of its
  host for `toolTipDelayMs` (`PreferencesAndSettings`), counted from its last move. A pointer that
  keeps moving within a widget is shown none, however long it has been on it. So a walk never raises a
  tip, whatever its span, which a test's playback speed compresses: a picture holds a tip at every
  speed or at none. A stay that has rested keeps its tip wherever in its host the pointer then moves:
  a person reads a tip with a hand that is never quite still.
- **A tip is declared only while the pointer is FREE**: no button held, nothing carried. The stay is
  kept through a press, so a spent stay stays spent; it is the declaration that waits. So a finger is
  shown none: its stroke is a press, and once it lifts nothing is under it (`_pointerIsAbsent`).
- **A new host is a new stay.** The pointer walking onto another carrier, or another carrier coming
  under a pointer that stands still (a switch's other face after its click, a window dropped under
  the pointer), starts the wait again.
- **A press or a release SPENDS the stay** (`spendToolTipStay`): the tip goes, and none comes for
  that host until the pointer leaves it and returns. A click on a button is never followed by its tip.
- **The wait is counted on EVENT time**, through `_holdDecisionTime`, the clock the press-and-hold
  recognizer reads: at a drained event the event's own time; at the per-cycle check, off the harness,
  the world's input clock bounded by the next queued event. While a test plays only a drained event
  decides, so a replay raises a tip at the same event however its cycles fall, and a test asks for
  one as a person does, by resting (`MacroToolkit.restPointer_InputEvents`: a move in place, as
  the pointer is, stamped past the delay).
- **A teardown** clears the world's two slots (`_teardownWorldStructureNoSettle`) and the hand's
  stay (`_forgetGestureBookkeepingNoSettle`).

### Touch hover dissolution and the pointer-absence state

A mouse or a pen rests where it stops; a finger does not rest anywhere between strokes — the
finger left the glass. And NO pointer rests anywhere until one comes: a hand is born with
`_pointerIsAbsent` true (its class-level value), and a world teardown leaves it so
(`_forgetGestureBookkeepingNoSettle`, reached by both callers, a reset and a file's load), since a
replacement world has been walked over by nobody. So a fresh page or a loaded world hovers
nothing — no tooltip, no hover look, no tool's outline at the corner the hand stands in — until the
first move of a mouse or a pen, or any press. At a touch stroke's up or cancel, `_dissolveHoverStateOfTouchStroke`
dispatches `hoverExited` to the whole `mouseOverList` and empties it, then sets
`@_pointerIsAbsent = true`. That flag is what makes the dissolution STICK: the
per-cycle hover re-sync would otherwise re-derive the over-list from wherever the hand happens to
stand a cycle later, re-entering whatever the finger last touched — a represented widget's highlight
included. While `_pointerIsAbsent` is true, `_dispatchEventsFollowingMouseMove` treats the
mouse-over set as empty: nothing is under a pointer that is not there. The next
`processPointerDown` of ANY kind clears the absence (a down states a position — the pointer is
back), and so does any hover-capable move (a real mouse/pen move). A `'mouse'`/`'pen'` stroke
never sets the flag: once one has come it rests where it stops, its over-list kept between strokes.
A touch MOVE ends nothing either — a finger's moves belong to its press — so a widget a program
puts on the hand before any touch rides the hand's moves while nothing is under the pointer (no
container is hovered, none auto-scrolls), until a press brings the finger to the glass.

The dissolution is the stroke's LAST act: the up (or the cancel) tells the press's audience its
ending and clears the stroke's press and drag state FIRST, so the exit it delivers is final (and
an ending's look never sees a finger resting: `restsOn` answers no for a touch stroke). A drag's looks outlast an exit
delivered while the drag still stands: a slider thumb keeps its pressed look while the pointer outruns it and a halo
handle its pressed plate (each asks `world.hand.pressesOn` as it paints, which answers yes while the hand drags it in
place), and a split adjuster or an inspector's split button keeps its resize cursor (the hand answers the page's
cursor from the widget it drags in place before any other: `reconcilePageCursor`, below).
That matters most for a thumb a finger dragged and let go of ON the thumb: the release is a click
on it, and `SliderButtonWdgt.activated` lights it up, so the dissolution is the only thing left
that can put it out.

A touch stroke still makes exactly ONE hover move: its down's own position head
(`processPointerDown` runs the move pipeline before the press, with no button recorded yet), so
the finger ARRIVING is delivered as a pointer walking to the press point. That move is
load-bearing: it is how a finger reaches a scroll indicator. Landing within a viewport's scroll band
fattens the bars (`ScrollIndicatorHostWdgt.hoverMoved`), so the press lands on a fat, tangible bar —
chrome the finger then drags or pages like a mouse does.

The arrival is a hover move even when the finger lands exactly where the previous stroke went
down. `_dispatchEventsFollowingMouseMove` sends moves only "if the pointer actually moved", measured
against the stroke's down position (`@mouseDownPosition`) so that a press held still is not
dragging; a press beginning drops the previous stroke's down position before its position head
runs, so that comparison can never swallow the arrival. Kept, it would make a finger re-touching
the spot its last stroke started from arrive with no hover move: the bar under it would stay thin
and the press fall through to the content, and an armed text selection would open an edit.

Nor is the arrival skipped when the finger lands exactly where its previous stroke ENDED. The head
itself is skipped for a down whose stated position equals the hand's — a pointer that already
stands there needs no second move — but an ABSENT pointer stands nowhere, even on the pixel it
lifted from, so `processPointerDown` reads the absence before clearing it and runs the head
whenever it was set. Skipped, a re-landing on the lift pixel would meet the over-list its lift
emptied: the same thin bar and the same fall-through onto the row beneath. That re-landing is
routine, not contrived — a one-pixel thumb drag lifts exactly where the next one-pixel drag of the
moved thumb presses, so two one-pixel thumb drags in a row would lose the second to a stray row
click.

The fattening and the press are therefore ALWAYS in one event for a finger, which is why a
dataflow drain must not depend on whether they share a cycle (`Fizzygum-tests/DETERMINISM.md`
§3j).

### Cancel semantics

`processPointerCancel` is its own method, not a flag on the up — an up means exactly what a
cancel does not: the browser confiscated the stroke (a system gesture, a palm rejection, the tab
going away), so nothing that means "the user chose this spot" may happen — no click, no menu
dismissal, no embed, no dock. A float-drag's payload still lands on the world where it visibly is
(it may be the user's only copy of something); a non-float drag is told it ended; the shared
press clear (`_forgetPressBookkeeping` → `_forgetPressAndHoldRecognition`) takes the recognizer's
state with it, the press's audience having been told `pressCancelled` first — a confiscated press states no intent, so it can neither arm nor open a menu,
though a menu that had ALREADY opened stays (the cancel is not a click outside it). Touch hover
dissolution runs on cancel exactly as it does on an ordinary up.

### A widget that dies or is put away mid-stroke

A press books widgets the rest of its stroke acts on — `wdgtToGrab` (what a drag picks up),
`mouseDownWdgt` (what the release's click and a finger's hold are about), `nonFloatDraggedWdgt`
(what a non-float drag steps), the pane that took the press and the one its latch chose, the
pop-up a finger's hold opened — and the hand carries a float drag's payload. A booking left naming a widget that has left the world the
stroke acts on would be acted on at a later event of the same stroke: a pressed move lifts it onto
the hand, and the release drops it back on the desktop. A widget leaves that world two ways, and
each way has ONE funnel that tells the hand:

- **A death.** `Widget._destroyNoSettle`, the funnel every death passes through, tells the hand
  (`ActivePointerWdgt.noteWidgetDestroyed`), as it tells the world's other registries of live
  widgets (the caret, the editor focus, stepping, dataflow). A corpse is
  owed nothing.
- **Being put away** — into storage alive (the bin, or the shelf when something still reaches it).
  `Widget._closeNoSettle`, the funnel every close passes through (a close button, a menu's Close or
  Move to trash, a filing, a drop on the bin's icon, which IS Move to trash), tells the hand the
  FIGURE that leaves (`noteWidgetClosed`; the island a tilted widget rides in), before it leaves its
  parent. Two storage moves state the same fact where they happen, since neither can pass through
  the close funnel: the storage sorter, when it files a resident of the bin (which an open bin
  window shows) away to the shelf, and the bin itself, when its window closes and takes it off the
  desktop. A widget put away can come back, so it is owed what the stroke owes it before it goes:
  the audience members inside it are told `pressCancelled`, and the widget a non-float drag steps
  is told `endOfNonFloatDrag`, as a release would tell it — either look left standing would come
  back out of storage with it.

Either way the hand forgets every booking the leaving widget IS OR CONTAINS — containment, because
a single-widget `destroy()` orphans the subtree under it — forgets the pick-up when its carried
payload leaves (that pick-up can be the template the payload was copied from), and prunes the
press's AUDIENCE the same way, so no ending reaches a widget that has left. The stroke goes on
without them. Not forgotten: the over-list (the next dispatch re-derives it, and it owes the leaving
widget its last `hoverExited`), the multi-click candidates (they recognize only the widget a release
lands on), the record of a gesture that acted (it compares no widget at all), and the drag-embed
state (the next dispatch takes it down once nothing rides the hand).
No built-in gesture closes a booked widget mid-stroke — every close control fires at a release or a
drop —; a program does (a formula fed by the stroke's own slider, a timer). Test:
`SystemTest_macroWidgetDestroyedOrClosedMidStrokeIsNotPickedUpAgain`.

The same two funnels let go of the MARKS the hand holds (`ActivePointerWdgt._letMarksGo`): the mark of a
tool's open stroke, when that MARK leaves with the widget (it stands on its surface as a child, so a surface
leaving takes it, and so does the mark leaving alone), is abandoned (`MarkWdgt._abandonNoSettle`: its feedback
gone, the mark destroyed once, nothing put back, since what it laid is on its own raster), and the mark kept to
show where the tool would land between strokes is destroyed when its surface leaves. The rest of the press goes
on as a press booked on nothing: its release lays nothing.
Test: `SystemTest_macroADrawingLeavingMidStrokeTakesTheStrokeWithIt`.

### The grab-threshold rules

A press lifts nothing until the pointer has travelled `grabDragThreshold` from where it went down,
and what lifts then is the widget under the PRESS; `grab` moves it by that travel, so the hand
carries it by the very point the press went down on. That correction — and every other placement
relative to the hand, and the switcheroo centring — is applied only AFTER the
release settle (`_beforeBeingGrabbed`): the release re-lays the host being left, and a host that
places its children (a document's flow) would otherwise put the widget back, leaving it riding the
hand off by the threshold travel. Playback runs these exact rules: there is no Automator carve-out,
so a replayed mouse drag waits out the threshold as a user's does, and a test cannot ask otherwise
(`AutomatorPlayer._checkNoRetiredMetadataKeys` refuses the retired `grabDragThreshold` metadata key).
Pinned by the value assertions of `SystemTest_macroSimpleDocumentHandlesInspector` (a window
dragged out of a document lands exactly where the drag puts it, on either pointer).

A tool dragged out of a toolbar's cell is a CREATOR's product: the cell's lid answers the drag
through `grabbedWidgetSwitcheroo` with the cell's one copy, already at the size the tool came into the
cell at ([`toolbars.md`](toolbars.md) §1), and the switcheroo centring puts it under the pointer. A
creator that makes nothing (a refused copy, the person told why) gives the hand nothing to carry, and
the rest of that press tries nothing again. A Template standing anywhere else (a snippet in the
snippets window, a sample magnet) takes the template branch of `determineGrabs`: its copy is a
detached root (`serialization-duplication-reference.md` §2) that stands nowhere yet, so the branch
states where the pick-up starts itself (`grab`'s `origin`: the template's situation), which the drop's
sticky re-embed reads (`@grabOrigin.origin`). Pinned by `SystemTest_macroTemplateDraggedOutOfToolbarInflates`
and `SystemTest_macroRefusedToolCopyIsNotCarried`.

THE HAND KNOWS WHETHER WHAT IT CARRIES IS NEW (`carryingANewWidget`, set at the grab, read and cleared at the drop): it
is when, seen through any island it rides, it stood in nothing as it was lifted. That one fact covers a creator's
product, a template's copy and a widget a menu made, with no list of sources; the lifted figure's own parent would not
tell, since a part picked out of a turned holder comes to the hand in a fresh island that stands nowhere either. Once
the drop's reactions are over the hand tells the surface the new widget then stands on
(`PanelWdgt.noteWidgetMadeOnMe`), so an undo there takes it back: after the reactions, because a drawing hands what is
dropped on it on to the desktop in its own, and the widget itself, never the island a turned plane wraps it in. A
creator's click ends the same way (`CreatorWdgt._noteMadeByMyClick`): the surface is told, and what was placed is the
editor focus, as a drop leaves what it drops. Which surfaces record: [`paint.md`](paint.md) §3, "The undo of what is
made, moved and deleted on a surface". Pinned by `SystemTest_macroUndoTakesBackAWidgetMadeOnASurface`,
`SystemTest_macroAMadeWidgetIsAStepOnlyWhereItIsKept` and `SystemTest_macroACreatorsClickIsAStepOfItsSurface`.

THE HAND KNOWS WHERE WHAT IT CARRIES STOOD (`liftedFrom`, what `PanelWdgt.standingOf` answers: the surface, the
widget and its place there, whether that surface keeps its steps and whether it rests in the bin or on the shelf; or
undefined), and at the drop, after the same reactions, says the gesture is over (`PanelWdgt.noteGestureEnded`), which
reads what the gesture is off where the widget stands by then: on the surface it left, a placing again there; in the
bin, a removal from that surface, the step a Delete makes; out of the bin, a making where it lands; on another
holder, a move, ONE step kept by both surfaces ([`paint.md`](paint.md) §3, the table of a gesture's end). So an undo
puts it back. It is read as a person is about to lift
(`noteAboutToLift`), BEFORE the lift resolves the figure it carries, since a part picked out of a turned holder rides a
fresh island that stands nowhere; the grab keeps it only if it is of the very widget grabbed, and the drop lets go of
it. Two lifts tell it, a drag's (`liftAsADragLifts`) and the menu's "Pick up" (`Widget.pickUpMenuAction`); a program's
`pickUp` does not. Between the two moments the widget is on the hand and no child of its surface, and the surface may
ask whether a child leaving it is the one a person is lifting (`isLiftingOff`); the drop, in the same reactions' settle,
tells it the lift is over wherever the widget came to stand (`_reactToChildLiftEnded`, a hook only a surface that
asked defines). A slide's page asks: it gives up its proportions once it holds no widget, and a lift of its last one
is no such moment until the drop shows it stands elsewhere ([`paint.md`](paint.md) §3). A HANDLE's drag has the same
two moments with nothing on the hand
(`HandleWdgt.noteDragOfMyTargetBegins`, `endOfNonFloatDrag`): where its target stands is read at the drag's FIRST
SAMPLE, never at the press, since a press that drags nothing reaches no end. Pinned by
`SystemTest_macroUndoPutsBackAWidgetMovedOnASlide`, `SystemTest_macroAMoveIsAStepOnlyWhereStepsAreKept`,
`SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces`, `SystemTest_macroUndoPutsBackAWidgetAHandleChanged` and
`SystemTest_macroAPageKeepsItsProportionsWhileItsLastWidgetIsCarried`.

`checkDraggingThreshold` (reached from `determineGrabs`) carries two touch-specific rules ahead
of the ordinary grab-threshold test: a zero-displacement move on a touch stroke NEVER grabs — a
finger holding perfectly still still emits a move to cross its hold window, and floating the
pressed widget on that move would end the gesture before the hold ever got to recognise it. And
the desktop's instant-grab carve-out (no threshold at all for a non-editable widget sitting
directly on the desktop) is MOUSE/PEN-ONLY: a touch stroke always takes the full
`grabDragThreshold` before it can grab, because the press-and-hold recognizer is *defined* as
staying inside that same radius — a trembling finger needs the full threshold to ever hold long
enough to open anything.

### The virtual keyboard, keyed on the starting tap

`WorldWdgt.edit` (the caret-creation seam) summons the hidden DOM input that the world's input bridge
(`world.browserInput.initVirtualKeyboard`, `src/events-input/BrowserInputBridge.coffee`) builds iff
`@hand.pointerType is 'touch' and WorldWdgt.preferencesAndSettings.useVirtualKeyboard`
— the STARTING tap's kind, not a session-level device flag: an edit begun by a finger has no
physical keyboard behind it and needs the on-screen one; an edit begun by a mouse or a pen leaves
the canvas's own keyboard listeners to do the typing. A machine that mixes the two answers per
stroke, exactly like every other branch of this grammar. `useVirtualKeyboard` (default `true`) is
the opt-out for a touch machine that has a real keyboard anyway.

### The keyboard family: whose chords a caret follows

A caret follows its person's KEYBOARD FAMILY, `User.keyboardFamily`: "mac" (Cmd and Option) or "pc"
(Ctrl), from the page's `?keys=mac|pc` (stashed raw at boot as `?pointer=` is), else the platform's
own (`User.keyboardFamilyOfThisPage`: a Mac, an iPhone or an iPad is "mac", every other machine
"pc"). It is never saved with a world, so a world saved on a Mac imposes no Cmd on a PC.
- ONE definition maps a key to a caret verb, `CaretWdgt.verbFor`: `chordVerbs[family]` first (a Mac's
  Cmd+Left/Right line ends, Cmd+Up/Down text ends, Option+Left/Right word jumps, Option+Backspace and
  Option+Delete word deletes, Cmd+Backspace to the line's start, Cmd+A, Cmd+Z; a PC's Ctrl+Home/End,
  Ctrl+Left/Right, Ctrl+Backspace and Ctrl+Delete word deletes, Ctrl+A, Ctrl+Z, Ctrl+Y), then `keyVerbs`
  (every family's arrows, Home and End, with any modifier but Ctrl or Cmd: a PC's Alt+Left is Left).
  STRICT: a Mac's Ctrl chords and a PC's Cmd chords do nothing. A chord's character
  (`CaretWdgt._chordCharacterOf`) is the key's own when the key is an ASCII letter or digit, else the
  character its `code` names (`_characterNamedByCode`, below), else the key: a Latin layout goes by the
  letter (QWERTZ's Ctrl+Z is the key marked Z), any other by the key's place (Ctrl+Я on a Russian layout
  is Ctrl+Z), as Windows does; `verbFor` and every receiver's `actsOnKeyAsCommand` are asked with the key
  and its code. A word jump to the right lands at the
  word's END on a Mac, at the next word's START on a PC (`TextSlots.wordEndAfter` / `wordStartAfter`; a
  word is TextSlots's); a delete chord deletes from the caret to where its family's move of the same
  reach lands (one character where that move goes nowhere). Where each movement verb lands is said ONCE,
  `CaretWdgt.slotAMoveLandsOn`, beside `verbFor`: the caret's moves, its delete chords and the keys that extend
  a selection standing in a text with no caret (`textWithStandingSelection`, above) all read it. Both families redo with Shift and their undo
  chord, a PC also with Ctrl+Y. Undo steps back over deleting as over typing: insert and the one delete
  (`CaretWdgt._deleteSelectionOrCharacter`: Backspace, Delete, the delete chords, a cut of a selection) each push an undo
  state before and after the change, so an undone delete brings back what it took, selected if it took a
  selection (a further undo then only drops that selection), and the caret where it stood, unless it had
  moved by one character only since the last state, a move `StringWdgt.pushUndoState` merges as it
  merges typing's; a delete of nothing pushes nothing. A program's edit of a text, `StringWdgt.replaceRange`, is
  typing over a selection made with no caret, and refused where no person's edit reaches (view-mode content,
`StringWdgt._whyNoEditReachesMe`): it pushes the same two states, so the undo chord brings back what a
  script replaced, and a caret editing that text stays beside the text around it. A cut or a copy with nothing selected does nothing,
  as in a platform's text field: `CaretWdgt.processCut` deletes only a selection, and
  `ClipboardInputEvent.fromBrowserEvent`, which both clipboard listeners call, claims the browser's event
  (`preventDefault` + `setData`) only while the edited text has something selected, so otherwise the
  browser's default stands and the clipboard keeps what it held. A text its owner loads with ANOTHER
  subject's text (a sheet's formula bar another edit's) forgets its undo and redo history
  (`StringWdgt.forgetUndoHistory`); an inspector shows another member in another member editor, whose text has a
  history of its own. Reloaded with the SAME subject's text (an inspector's member chosen again,
  `MemberEditorWdgt._reloadNoSettle`), it keeps the history and records the reload as one more undo step
  (`StringWdgt.pushUndoState`), so the undo chord brings back the typing the reload replaced.
- ONE place turns a chord into a HISTORY verb, `CaretWdgt.historyVerbFor`: the family's undo chord is `"undo"`,
  with Shift `"redo"`, and a PC's Ctrl+Y `"redo"`; the caret's own keystroke handling reads it before `verbFor`.
  While NO caret is live, the WORLD takes those chords for what an undo or a redo acts on (`WorldWdgt.undoSubject`,
  `redoSubject`: the keeper whose step is the newest on the page the editor focus stands on, whatever is selected
  there; `toolbars.md` §5.4).
  ONE route, `WorldWdgt.pressKey`, which a keydown event (`KeydownInputEvent.processEvent`) and a program typing
  both call: a key goes to the live caret; with none, to the editor focus where it takes keys of its own (it
  answers `processKeyDown`, and answers true for a key that was one of them: a spreadsheet, for the keys of its
  grid; a text, for Shift with a movement key while a drag's selection stands in it); and a key the focus leaves the world reads as a verb of its own (`WorldWdgt.focusVerbForKey`) and acts on
  there, in `pressKey`: an undo chord's verb is sent to the subject of that verb while its `canUndo` or `canRedo`
  answers yes (a key with nothing to take back or bring again does nothing; a drawing or a panel would refuse it in
  words), and Delete and the arrows act on the selected item (the next point). No widget is registered to hear the
  keyboard: who takes a key is read off the caret and the focus as it arrives. The rule that while a caret is live the keys are
  its own is stated once more where the world would act, in `WorldWdgt.focusVerbForKey`, which answers no verb while
  a caret is live: the focus can build a caret for a key and hand it over (a sheet's edit left open resumes), and
  the world must not then act on that key a second time. The bridge asks the world whether a key is a command
  along the same order (`WorldWdgt.keyIsACommand`, read in `_theWorldActsOnAsCommand`), so the browser's default
  stays off a chord the world takes.
- THE SELECTED ITEM takes Delete and the arrows. With no caret live, none of Ctrl, Alt and Cmd held and a key the
  focus leaves, the world acts on the widget wearing the selection ring (`WorldWdgt._widgetBeingEdited`) where the
  surface that widget itself stands on keeps as a step what a person does to it (`WorldWdgt._itemTakingKeys`, through
  `PanelWdgt.surfaceKeepingStepsOf`: a slide's page being edited, a plain panel, the desktop). Delete and
  Backspace close it as its menu's Delete does (`Widget.closeAsAStep`): it rests in the bin, a step of its surface,
  which is the focus then, so the undo chord puts it back. An arrow nudges it one pixel its way, ten with Shift
  (`WorldWdgt.arrowDirectionOf`, the one reading of an arrow, a spreadsheet's move of its selection too), where no
  layout places the figure that shows it (`Widget.isFreeFloating`), by the surface's own verb,
  `PanelWdgt.nudgeAsAStep`: the figure is placed as a program's `moveTo` places it, and the surface records a
  placing IN A RUN. The nudges of one widget are ONE step of the surface while that step stays open
  (`PanelWdgt.noteWidgetPlacedOnMe`, `UndoHistory.openStep`): any other step recorded there closes it, and so does an undo, so one
  undo chord takes a whole run back and a nudge after it starts another. One condition serves both verbs, so a key
  acts nowhere a step would not be kept: not on a page ringed in its own window, which stands on that window, nor on
  a window's content, nor in a document's flow, nor on a shape standing on the desktop, which wears no ring, nor in
  view mode. A panel or a kept mark standing on the desktop wears the ring, and takes them. The browser's default
  stays off exactly the keys acted on (`keyIsACommand` asks `focusVerbForKey`), so an arrow that nudges nothing
  scrolls the page as before (`SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem`).
- ONE rule says whether a keystroke that is no verb may TYPE, `CaretWdgt.keystrokeMayType`, asked by
  the caret and by a spreadsheet's type-to-edit: with neither Ctrl nor Cmd held, or as AltGr on a PC.
  Windows reports AltGr as Ctrl+Alt, so a one-character key with Ctrl and Alt and no Win key types
  unless it is the character its `code` names (`CaretWdgt._characterNamedByCode`: a key's US-layout
  letter or digit, a numpad digit, space): AltGr+Q's @ types, Ctrl+Alt+A on a US layout is a chord. A
  code names a US-layout place, so on another layout, or on a punctuation key, Ctrl+Alt on a key with
  no AltGr character types that key's own character, where Windows types nothing. Linux reports AltGr
  with neither held; a Mac's Option types without Ctrl. Synthetic keystrokes carry their key as their
  code (`MacroToolkit.syntheticEventsShortcutsAndSpecialKeys_InputEvents`), so a test of this rule
  queues `KeydownInputEvent`s with real codes.
- The caret's keystroke handling reads it, and so, through the caret, does the browser bridge: every key
  the world acts on as a command has its browser default kept off, on the canvas and on the
  virtual keyboard's input alike (`BrowserInputBridge._theWorldActsOnAsCommand` asks `WorldWdgt.keyIsACommand`,
  which asks whoever the key goes to, by its `actsOnKeyAsCommand`: the live caret's verbs through `verbFor`; with
  no caret, the focused spreadsheet's arrows while it shows on a screen, which it moves on whatever modifier is
  held; a focused sheet put away, its window collapsed or closed, stays the focus but takes no key, so its arrows'
  defaults are not kept off; a focused text's Shift with a movement key, while a drag's selection stands in it).
  The question is put with the key as it came, Shift among its modifiers. That keeps off the page's scroll on the arrows, Home and End; typing is never
  prevented.
- The browser's PAGE-LEAVING CHORDS stay off whenever the world's canvas has the keyboard, mid-edit or
  idle, whatever a receiver claims (owner rulings 2026-11-19 and 2026-11-20): `BrowserInputBridge._leavesThePage`,
  asked by both keydown listeners, over one family-free table (`pageLeavingChords`: a Mac browser's Back
  and Forward on Cmd+Left/Right and Cmd+[ / ] and its home page on Shift+Cmd+H, a PC's Back and Forward on
  Alt+Left/Right and its home page on Alt+Home). A keydown is spelled Shift first, then as the caret spells
  a chord (`CaretWdgt.chordOf`, so a non-Latin layout's Shift+Cmd+Р at KeyH is Shift+Cmd+H), and must
  match EXACTLY, so a modifier more or fewer is another chord: Shift+Cmd+[ and Cmd+Option+Left (tab
  switches), Cmd+H (a Mac's Hide) and Cmd+C/V/X (their default fires the clipboard events) stay the
  browser's. Backspace, a Back key in several browsers, is kept off on the canvas always. The
  rule covers keys only: the toolbar's Back and Home and the mouse's back button stay the browser's (whether the
  wheel listener's `preventDefault` also keeps a history swipe off is unmeasured), and no `beforeunload`
  guard asks.
- The test harness pins "mac" on every test's world (`WorldTestSupport._afterWorldResetNoSettle`), as
  it pins the screen's extent; a test exercises a PC by setting `world.user.keyboardFamily = "pc"`. That
  the prevention stops a headed browser's Back is a hand check: a headless browser has no accelerators.

## See also

- [`viewports-and-planes.md`](viewports-and-planes.md) — the scroll-drag step's own side of the
  grammar (the widened detach gate, the direction latch).
- [`widget-authoring-guidelines.md`](widget-authoring-guidelines.md) §9 — the two capability
  queries a widget author may declare or consult.
- [`../specs/drag-embed-interaction-spec.md`](../specs/drag-embed-interaction-spec.md) §6 — the
  dwell-to-arm machine the press-and-hold recognizer is built on.
- [`../../Fizzygum-tests/DETERMINISM.md`](../../Fizzygum-tests/DETERMINISM.md) — the event-time
  doctrine binding every recognizer above.
- `src/macros/CLAUDE.md` / `MACRO-PATTERNS.md` — how a macro synthesises a touch stroke, and how
  the finger run mode translates an existing mouse-flavoured macro into one.
