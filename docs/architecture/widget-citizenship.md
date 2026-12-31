# Widget citizenship — one live object carries state, presentation, and behaviour

A widget is a self-contained live object: it holds its own data, draws itself, and handles
its own input. That fusion — the three MVC roles united in one object — is the founding
design decision of the Morphic family Fizzygum descends from, and everything a widget is
expected to *do* for the rest of the system (the citizenship contract below) follows from it.

## The stance: MVC united in one object

Classic MVC (Trygve Reenskaug, Xerox PARC, 1979; institutionalised in Smalltalk-80) splits a
UI element across three classes: a Model holding the data, a View drawing it, a Controller
handling input. Morphic collapsed the split, from two observations:

- View and Controller classes were so interdependent they could only ever be used as an
  inseparable pair — the separation was ceremony, not modularity.
- Many graphical objects need no external model at all, and some are their own model: a
  string widget holds its own string rather than a reference to a potentially shared
  StringModel. (In Fizzygum: `SimpleTextWdgt` holds its text; a spreadsheet cell holds its
  value and formula.)

Uniting the roles does **not** forfeit MVC's one genuine power, multiple views on one model.
Fizzygum recovers it where it is actually wanted, through connections rather than class
structure: any widget can be *targeted* by any number of controllers and observed through
inspectors (`InspectorWdgt` is a live view onto any object), and the dataflow engine lets many
widgets derive from one source — in BOTH directions, since a controller in turn holds a list of
wires and drives as many targets as it is connected to (connector plan §P4). Fan-in came free with
duplication; fan-out is the half that had to be built.

One separation IS kept, inside the object: what a widget *is* (state, geometry, behaviour) is
distinct from how it *draws* — painting lives in a pluggable `*Appearance` object, so a skin
can be swapped without touching identity (see
[`regularity-principles.md`](regularity-principles.md)). This is an internal seam of the
widget, not a return of MVC: the appearance has no independent life, no separate lifecycle,
and moves with the widget through duplication and serialization.

## Lineage

Fizzygum's widgets are the current end of a thirty-year line; "Wdgt" is the modern name for
what every ancestor system called a *Morph* (Greek *morphé*: shape), and Fizzygum itself was
called **Zombie Kernel** in its early years — older notes and commits use both legacy names.

- **Morphic in Self** (Randall B. Smith & John Maloney, Sun Microsystems, ~1993–95; UIST '95
  paper *"Directness and Liveness in the Morphic User Interface Construction Environment"*).
  The original statement of the two ruling qualities: **directness** (you manipulate the
  object itself, not a description of it) and **liveness** (the world is always running —
  there is no separate edit mode).
- **Morphic in Squeak Smalltalk** (Maloney's port, ~1997). Squeak's main UI, host of EToys
  and of Scratch 1.x; Maloney's chapter *"An Introduction to Morphic"* (2001) is the source
  of the classic formulations quoted throughout this doc (the StringMorph example, the
  "uniformity as a physics of morphs" framing). Continued today in Cuis and Pharo.
- **Lively Kernel** (Dan Ingalls et al., 2008) brought Morphic to JavaScript in the browser.
- **morphic.js** (Jens Mönig; the UI substrate of Snap!) — Morphic on a single HTML5 canvas.
  **Fizzygum forked morphic.js (2012)** and has rewritten most of it: display-list rendering,
  the settle/layout engine, class+instance tracking, serialization, dataflow. Every
  widget class is a `*Wdgt`.

## The citizenship contract

What the system may assume of every widget, and what a new widget must provide to be a good
citizen:

1. **It carries its own state.** Everything the widget needs to function travels with it:
   duplicating any widget or subtree (the one graph copier, the `Duplicator` engine —
   `src/duplication/Duplicator.coffee`) yields an
   independent working copy — state, connections among the copied group, and ongoing
   processes included — and serialization ships the same closure to disk. A widget that
   quietly depends on state parked elsewhere breaks both.
2. **It draws itself** — through its pluggable `*Appearance`, never by reaching into another
   widget's rendering. A widget invalidates only itself (`_changed()` /`_fullChanged()`): if
   A's action affects B, B marks itself changed in the method A invoked on it. Two sanctioned
   exception families, each carrying an explicit `# cross-invalidation-sanctioned: <reason>`
   marker and gated by `buildSystem/check-invalidation-receivers.js` (see
   [`lint-and-static-checks.md`](lint-and-static-checks.md)): (a) *dispatcher plumbing* — the
   structural movers (`Widget._addNoSettle`, `ActivePointerWdgt.drop`, `bringToForeground`,
   the shadow walk-up `_fullChangedIncludingShadowOwner`) and the world's selection-overlay
   reconciler invalidate the widget being moved/retargeted, because the mechanism runs there
   and the widget has no method of its own in which to do it; (b) *own-sub-part* — an owner
   invalidates a part it just mutated through a deliberately non-invalidating NoSettle tier.
   No receiver is otherwise exempt — not even the shared singletons: a widget that needs the
   world/caret to repaint calls an intent-named PUBLIC method on it and the singleton
   invalidates itself — or mutates its own bookkeeping — inside
   (`WorldWdgt.noteWallpaperChanged` / `noteWidgetCopied` /
   `resetImmutableBackBuffersCache`, `CaretWdgt.noteTextChanged`). A widget the hand carries
   asks nothing of the hand: it marks itself like any widget, and the hand repaints itself
   whenever it moves. And invalidation is PRIVATE (the 2026-07-22
   rename): `_changed`/`_fullChanged` are no public method anywhere, and there is
   deliberately NO general-purpose repaint verb (the old "restore display" menu entry was
   removed with the rename — owner decision). The paint executor `_repaintDamagedRects` (the world's
   once-per-cycle damage-rect flush) is private under the same rule. The only external callers
   are the test oracles that force a ground-truth full repaint
   (`world._fullChanged()` + `world._repaintDamagedRects()`), each under an explained sanction marker
   (see `check-layering.js` rule [D] and the harness paint audit's in-file sanction).
3. **It handles its own input**, and exposes its affordances uniformly: the right-click menu
   is the universal way in (edit, inspect, resize, attach, duplicate…), so every widget
   is automatically editable and inspectable without any per-widget tooling.
4. **It exposes pins.** A citizen is *wireable*: it enumerates the properties others may
   drive (`pins()`, one `PinSpec` each — which populate the target-chooser menus)
   and, if it produces a value (`producesPinKind`), can itself drive ANY NUMBER of them (its
   `wires`, one `WireSpec` per connection, made and cut by its `Wiring`). These wires are not decoration: a wire IS a dataflow edge (the engine's edge index
   derives from the wire list — [`../specs/dataflow-engine-spec.md`](../specs/dataflow-engine-spec.md)
   §8). The standing direction is to prefer such connector endpoints over bespoke
   callbacks/firing methods, because only pins are discoverable, rewireable, and
   serializable by the generic machinery. In patch programming the pins are literal widgets
   (`FanoutPinWdgt` on a `FanoutWdgt`).
5. **It composes, and decomposes.** Any widget can contain widgets and be contained
   (`TreeNode` → `Widget` is the whole ontology); a composite behaves like an atomic widget.
   The flip side is mandatory: parts can be *taken out* and reused in other combinations —
   e.g. menu entries are widgets, so a handy command is dragged off a PERSISTENT frame's rows
   — a pinned desktop menu, or the same rows nested as a window's content, since
   `CommandPanelWdgt.wantsDetachOfChild` asks only its immediate holder, never a climb — and
   kept, going on working as a standalone button on a control panel of your own (the
   parent-side opt-in `ButtonWdgt.rejectDrags` consults to know a payload from a part). A
   widget that only works inside the assembly it was born in is a bad citizen.
6. **It doesn't bake in its editing chrome.** Content, manipulation chrome, and editing
   tools are separate citizens (the `Simple*` / plain / `FrameWdgt` tiers —
   [`regularity-principles.md`](regularity-principles.md)): a `Simple*Wdgt` is a naked
   capability (data + self-mutation methods), and rich editing arrives from *outside*, as an
   external toolbar operating on whichever compatible widget has focus (`TextToolbarWdgt`
   over any text; a toolbar docked on a window works only within that window). This keeps content embeddable anywhere and lets any number of editor
   styles serve the same content methods.
7. **It steps politely.** A widget wanting a process subscribes itself to the world's
   activity list (`world.steppingWdgts`, hook `step:`) rather than owning a timer — that is
   how a clock ticks (`AnalogClockWdgt`) and how the stepping survives duplication and
   serialization with the widget.
8. **It obeys the house mechanics** — the settle/naming tiers, the notification grid, and
   integer placement ([`layering-naming-convention.md`](layering-naming-convention.md),
   [`layout.md`](layout.md),
   [`integer-pixel-placement-and-sizing.md`](integer-pixel-placement-and-sizing.md)).

## The acid test

> A mark of whether an application fits in the general citizenship of Fizzygum is whether it
> could be assembled manually using existing, simpler components.

Take the clock, the inspector, a paint app: each should be — at least in principle — a plain
assembly of simpler citizens plus small scripts, not a sealed special-case. The converse
test is disassembly: a good-citizen application can be taken apart and its parts recombined
into things its author never anticipated (mashups). The tools pass their own test: the
inspector is itself an assembly of ordinary widgets — a browser (`InspectorBrowserWdgt`), a division stack of a trail
band of buttons, a viewport whose plane is a division row of inspectors (`InspectorRowWdgt`) with a divider between
each two, and, below them, a divider and the body, an inspector on the member chosen, or a class's comment (an empty
one while none is); each inspector
(`InspectorWdgt`) a division stack of a header band, a chooser band of toggles when its subject offers
more than one view, and one view at a time, a member list, an object list or a code area (`MemberListWdgt`, itself a
stack of bands around its list; `ObjectListWdgt`, a list of the objects its subject holds, or of the code browser's
packages, classes or a class's categories; `MemberEditorWdgt`), every band a row of plain controls
(`BandWdgt`: buttons, toggles, a drawn chevron), and none of
the browser, the row, the inspectors or the bands with a layout of its own — and each part can in turn be picked out,
inspected, copied and recomposed.

The acid test is expanded into per-facet admission criteria for candidate widgets/apps
in [`app-fit-criteria.md`](app-fit-criteria.md).

## Worked examples

- **`SimpleTextWdgt` + `TextToolbarWdgt`** — the tiering in action: the Simple widget owns
  the text and its mutation methods; the external toolbar edits whichever text is focused (a
  docked one, only while that text is in its window); nothing is baked into the content.
- **`AnalogClockWdgt`** — a widget with a subscribed step function, not a special mechanism;
  duplicate it and both copies tick.
- **`SliderWdgt` / `ColorPaletteWdgt`** — generic controllers: pick any target from the
  chooser menu and drive any of its advertised numerical/colour pins.
- **`PatchNodeWdgt` family + `FanoutWdgt`/`FanoutPinWdgt`** — computing citizens whose
  inputs and outputs are explicit pins, wired into the same dataflow engine that serves the
  spreadsheet.
- **`FrameWdgt`** — manipulation chrome as a separate citizen wrapped around content;
  whether a content type is framed is intrinsic to the type, while its runtime `lifetime`
  crossed with parentage derives which of the three manifestations — menu, window, card —
  the same frame wears, down to `MenuWdgt`/`PromptWdgt` being framed citizens rather than a
  parallel hierarchy.

See [`design-principles.md`](design-principles.md) for the system-wide principles this
contract serves, and
[`widget-authoring-guidelines.md`](widget-authoring-guidelines.md) for the per-facet house
rules that discharge it when writing a class (with
[`../measurements/widget-practices-survey-2026-08-14.md`](../measurements/widget-practices-survey-2026-08-14.md)
recording how the existing widgets score against them).
