# Regularity principles — separate the fused axes; the name encodes the role

The house law, stated once. Fizzygum's recurring de-byzantination move is always the same
two-step, and new code is expected to follow it from the start:

1. **Separate the fused axes.** When one object, method, or name is serving two orthogonal
   concerns at once (what a thing *is* vs how it *draws*; which *plane* a coordinate lives in;
   which *phase* of a mutation a hook runs in), split them — don't special-case the fusion
   deeper in.
2. **The name encodes the role.** After the split, a reader must be able to tell from the
   symbol name alone which axis it serves — no call-site archaeology, no "check the class to
   know what this returns."

## Where this already holds (the standing embodiments)

- **Geometry — the two-vocabulary law** ([`transforms.md`](transforms.md)). The layout-box
  family (`width`/`height`/`bounds`/`center`/…) is plane-local and integer; the `screen*`
  family (`screenBounds()`/`localPointToScreen()`/…) is derived, post-transform, possibly
  fractional. Every name containing `screen` reads through the affine islands; every name
  without it stays in the widget's own plane. Layout/content code uses only the first
  vocabulary; hit-test/damage/paint the second.
- **Method tiers** ([`layering-naming-convention.md`](layering-naming-convention.md)). Public
  `name` (self-settling entry point) / `_name` (orchestrator, runs inside an enclosing settle)
  / `__name` (leaf commit, notifies nobody). The prefix *is* the settle/layering contract, and
  the static gates enforce that callers respect it.
- **The notification grid** ([`layout.md`](layout.md)). Structural events are named on a
  `(event × perspective × phase)` grid — `_beforeChildDropped`, `_reactToBeingAdded`, … — so
  the name spells out which event, seen from whose side, at which phase. Callbacks are
  settle-neutral; the dispatcher owns the one settle.
- **Words** ([`words.md`](words.md)). A word that names a role means one thing in comments, docs, test names and
  identifiers alike: a lazy part comes in at a door, a tool opens from its opener, every caller of an act passes
  its funnel, and a program is promised the scripting API.
- **`*Appearance`.** What a widget *is* (behaviour, geometry, children) is separate from how
  it *draws*: painting lives in pluggable `*Appearance` objects. A skin swap never changes
  identity — a window flips `BoxyAppearance`/`RectangularAppearance` on (un)nesting without
  changing class.

## The frame model — content vs chrome

The same law applies to content vs chrome (the frame model, see
[`../archive/onion-widget-composition-plan.md`](../archive/onion-widget-composition-plan.md)). The
vocabulary below is the convention for all new code:

- **`Simple*Wdgt` — naked capability.** Data plus self-mutation methods, no chrome; a payload.
- **Plain `*Wdgt` — manipulable citizen.** A first-class thing you can directly edit, move,
  resize, remove. Plain means *citizen*, not *framed*: a self-affording citizen is naked
  (text), one that isn't self-affording is framed (image).
- **`FrameWdgt` — the one manipulation chrome.** Whether a content type is framed at all is
  **intrinsic to the type** (settled once, holds everywhere it sits). Everything else about a
  frame is a separate axis, never fused into a class or a flag:
  - `lifetime: 'transient' | 'persistent'` (`setLifetime`) is the one runtime **state**. Pin —
    a tap on the title, or simply grabbing a transient frame, which pins it at the grab rather
    than at the drop ("you moved it, it stays") — is the sole user-facing verb that sets it;
    there is no reverse gesture.
  - Parentage (on the world vs nested in another container) is **context**.
  - Crossing lifetime with parentage gives exactly three manifestations — never a stored flag,
    never a subclass: **menu** (transient, always a world child), **window** (persistent on
    the world), **card** (persistent, nested). Skin, bar roster, shadow, colloquial name and a
    pop-up's width are all **derived** from the pair, re-derived at every (re)parenting and every lifetime
    change, never read back from a field. The look half of that derivation is one query, `FrameWdgt._frameLook()`
    ([`visual-design-system.md`](visual-design-system.md) §5): a pinned or grabbed menu is a window and wears
    the window's skin, with no fourth, "pinned menu" look (a derived look never keys on what a frame once was).
  - **Focus is a derived INPUT of the window's look, never a state.** The frontmost visible top-level
    window (`isTopLevelWindow`: persistent, its home the desktop, seen through a transform island) is the
    focused frame, and a persistent frame the hand carries is focused for the whole carry; the world derives
    it once per cycle from z-order (`WorldWdgt._updateFocusedFrameNoSettle`, before the geometry settle) and
    tells the frame that gained it and the one that lost it (`noteFocusChanged`), which re-skin narrowly.
    No event handler sets it, so every way a window comes to the front — a press, an open, a drop, a close
    of the one in front, a load — is covered by construction. A card and a menu are never focused.
  - **A top-level window is FOCUSED, never SELECTED.** The editor selection (`editorFocusWdgt`) has ONE
    write, `WorldWdgt._setEditorFocusNoSettle`, and it refuses a top-level window (and clears a selection
    that IS one, a nested item just carried out onto the desktop); the selection's one reading,
    `_widgetTheFocusSelects`, never answers one either. Focus is for the window you work IN, selection for
    the thing you work ON: everything inside a window, and a window nested as content, stays selectable.
  - **Where the selection STANDS is derived too.** Putting a widget away (a close to the bin, a hide, a
    collapse, a drag out of a window) leaves the selection pointing at it; what reads it goes through a funnel
    that answers for what the person can see (`WorldWdgt.editableEditorFocus`; a sheet's keys ask the same
    showing question themselves, `SimpleSpreadsheetWdgt._keysAreMine`, since its arrows still act in view
    mode), and the world compares the
    funnel's inputs once per cycle and announces a change (`WorldWdgt._keepEditingOnScreenNoSettle`), ending an
    edit whose text left the screen on the way. No close, hide or collapse core knows about editing, so every
    way a widget leaves the screen is covered by construction, and it is selected again once it shows.
  - The bar roster follows the same derivation: transient wears its title alone (tap pins);
    a free-floating persistent frame wears close + collapse + title + an edit toggle (iff its
    payload affords editing); one whose host owns its membership drops close, since you leave
    by dragging out, not by a button; a docked band goes further and keeps only collapse +
    title, because editing what a band holds is not a band's gesture, and its collapse only where
    collapsing gives room back (a one-row toolbar band, as deep as its strip, shows neither piece
    nor title, and its strip shows a grip mark). Close button and resize
    handle need **`isFreeFloating()`**, and the handle also asks `FrameWdgt.offersAResizeHandle`
    (a window in view mode around it, or a collapsed bar with no room beside its pieces, takes it
    away); right-click → close stays the universal fallback
    everywhere, and closes the nested frame **alone** — a frame's own content redirects a
    close to its frame, but a frame reached that way does not redirect again, so the host
    reverts to empty rather than leaving with its content.
  - **Which side a frame's bar takes is derived from its RUN** (`FrameWdgt._runAxis`), never a knob:
    a host's slot gives the length of its edge; a payload that identifies itself while it shows
    (`identifiesItself`: a toolbar, whose tools are its identity) gives the frame's longer side;
    anything else gives none. No run, the bar runs across the top, where a title reads; expanded, it
    runs across the run at its leading end, the grip strip at the opposite end; collapsed, along the
    run. So a docked band and a floating toolbar wear the same bar, a collapsed free frame is held by
    nothing and wears its bar on top with its title, and a window whose title matters never changes
    chrome whatever shape it is dragged to. On any bar a lone piece alone on its strip centres, and
    anything more keeps its ends.
  - A frame's **edit mode is its payload's**: the edit toggle switches the payload's
    `dragsDropsAndEditingEnabled` directly, and the frame keeps no copy — it answers
    `isInEditMode()` from its payload. So a reader that may be handed a window (the editor-selection
    rule, the drop climb's reluctant tier, the edit toggle of a window nested as another's content) asks
    `isInEditMode()`, never the field.
  - **Docking is a placement, not a rebuild**: a docked frame is a card under a host-owned
    `EdgeDockLayoutSpec` (`side` / `rank` / `thickness` / `depthInCells` / `extentAtArrival` / `engaged` /
    `broughtByContent`) — the same widget that sits in the
    slot floats free the moment it is dragged out, because leaving the slot is exactly
    dropping the spec, and it floats at the extent it arrived with. The host is any widget that answers its
    docks (`edgeDocks()`, an `EdgeDocks`): a window, and the desktop at the screen's edges
    (`architecture/toolbars.md` §2). The payload receives what the spec grants it, exactly
    (`EdgeDockLayoutSpec.thicknessGrantedTo`: its own `dockThickness`, asked at every measure, if it
    declares one, at the depth in cells the spec records for a toolbar that arrived with a shape of its own;
    else the cross extent it arrived with, which the spec records); the band contributes
    only its own chrome across it (its border and body margin), and the host keeps the band
    `dockedBandInset` in from its body on the band's three outer sides (its own body margin, when
    that is wider) and its body margin from the payload on the fourth. A
    collapsed frame **is** its bar, and the whole bar — not just the collapse control, and the
    grip it keeps when it has room included — taps to expand it. A bar nobody has resized is as
    wide as its frame. A width given to the bar is the bar's own (`FrameWdgt.barsOwnWidth`): the
    frame comes back exactly as it was, and resizing the frame leaves the bar's width alone. The
    frame expands from wherever its bar is, so moving a bar moves the frame.
  - `MenuWdgt` / `PromptWdgt` are framed citizens (`extends FrameWdgt`, born transient): a
    menu or a prompt is a frame around a rows payload, not a parallel hierarchy alongside it.
  - **What a frame wraps is a PAGE or a PANE, and whether the frame keeps ROOM round it — two
    declarations of the payload's class, never the frame's**: a page (a canvas, a board, a sheet)
    answers `wantsWindowPageGutter`, a Maker's scrolling pane (a document, a drawing area)
    `wantsWindowRoom`, and either gets the theme's room as the frame's body margin, read at every
    measure and arrange and asked of the payload seen through a rotation's island, so the same
    content keeps its room in any window, tilted or not, and a saved or duplicated window lays out
    in the current theme; any other pane runs flush. Room is space; PAGE SERVICES are a page's
    alone: round a page the room is the frame's, so the frame paints what lies in it (the page's
    selection ring) and hands its points' drops to the page. A pane that scrolls keeps any
    air of its own as its viewport's plane margin (a document), and the same rule holds one level
    in: the margin is the viewport's space, so the viewport paints its plane's ring there and hands
    its points' drops to the plane, and the window hands its own body's drops to what that margin
    names ([`visual-design-system.md`](visual-design-system.md) §4.10).

## How to apply it

When introducing a class, method, or field, ask which axis it serves; if the honest answer is
"two", split it first. When touching code where the fusion already exists, prefer the
separation over another special case — and when a rename would make the role legible, the
rename is part of the fix, not churn (recapture/serialization fallout is accepted; there are
no serialization compat obligations).
