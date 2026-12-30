# StretchLayoutSpec

# The fifth member of the per-child LayoutSpec family: the proportional placement RECORD
# a child carries inside a fractional-consuming holder (StretchablePanelWdgt: full
# proportional re-lay; the WorldWdgt desktop: position-only reflow on browser resize).
#
# Unlike its four siblings this spec does NOT own the child's placement (`ownsPlacement`
# false — the family base declares true): it is FOLLOWER memory. The child's actual
# geometry stays authoritative — the user moves/resizes the child freely (it stays
# free-floating in every Widget.isFreeFloating sense while carrying me), and the record
# TRAILS the gestures through the framework's record moments; the holder reads it only at
# its OWN re-lay, to re-derive the child's place proportionally at the new holder size.
#
# EDGE encoding (not position+extent): the four fractions are the child's EDGES in the
# holder's box, and imposed extents are DERIVED from independently rounded edges
# (grantedBoundsWithin) — so two children recorded abutting share the same edge fraction
# and round identically at EVERY holder size: seams/overlaps are unrepresentable. Same
# round-the-boundary idiom as StackLayoutEngine's placement loop.
#
# The record LAW (stretch-fractional auto-bookkeeping arc, measured): edges are recorded
# at INTENT moments — the world's fill drain when the child enters a holder, and the F6
# re-record family (drop / duplicate / file-load / app re-home / uncollapse /
# handle-release) — and never re-derived from imposed integers (rounding
# drift). `provisional` is the ONE sanctioned overwrite gate: the stretch arrange's
# pre-placement heal marks its guess provisional, and the fill drain re-derives
# provisional records ONCE at builder-final geometry, recording them.
#   Two more intent moments re-take HALF of the record, at once, the other half kept as
# recorded: a text box whose box follows its letters (TextWdgt.boxFollowsItsLetters: the
# text tool's, in its first edit) states its EXTENT at each change of its letters that
# changes its box (reTakeExtentFor: the far edges), and a caret's keep-in-view sliding its text along its
# line states the text's PLACE (CaretWdgt._slideTargetBy, reTakePlaceFor: the near and far
# edges moved together by the slide).
#   And one states the WHOLE record again: a surface's undo or redo puts back the four edges it
# kept at an earlier moment, as they were recorded then (edges, restate).
#
# LIFECYCLE is per ATTACHMENT (the family's per-class lifecycle law): created at record
# moments and armed as the child's ACTIVE layoutSpec, cleared by grab/reparent like any
# active spec — re-entry into a holder derives a fresh record. It serializes/duplicates
# with the child like every spec.
class StretchLayoutSpec extends LayoutSpec

  leftFraction: undefined
  topFraction: undefined
  rightFraction: undefined
  bottomFraction: undefined

  # the child was deliberately placed sticking out of its holder: the desktop's reflow
  # then skips its keep-within clamp, so the widget stays outside on purpose
  wasPositionedSlightlyOutsidePanel: false

  # true = a pre-placement guess (the stretch arrange's heal); recorded specs are never
  # overwritten by the fill drain (the fill-only law) — provisional ones are, once
  provisional: false

  isStretchElement: ->
    true

  # I FOLLOW the child, I don't place it between the holder's re-lays — the child stays
  # free-floating (user-movable, non-climbing) while carrying me. See the family base.
  ownsPlacement: ->
    false

  # Record the figure's CURRENT edges in its holder. Called only from the framework's
  # record moments (the world drains, the F6 recorder, the stretch arrange's heal) —
  # never from feature code, which states only half of a record, by the two re-takes below, or states again edges
  # it read from one (restate).
  recordFor: (fig, provisional = false) ->
    holder = @_holderBoxOf fig
    @leftFraction = (fig.left() - holder.left()) / holder.width()
    @topFraction = (fig.top() - holder.top()) / holder.height()
    @rightFraction = (fig.right() - holder.left()) / holder.width()
    @bottomFraction = (fig.bottom() - holder.top()) / holder.height()
    @wasPositionedSlightlyOutsidePanel = !holder.containsRectangle fig.bounds
    @provisional = provisional
    return

  # A TEXT BOX STATES ITS EXTENT while its box follows its letters (TextWdgt._followMyLettersNoSettle, at each
  # change of them, at once: before the holder's re-lay that change schedules, which would grant the box as
  # recorded): the far edges re-taken as the near ones plus the figure's extent over the holder's, the near edges
  # and wasPositionedSlightlyOutsidePanel kept as recorded -- typing states a box's extent, never its place, and
  # near edges re-derived from the place a scaled holder imposed would drift a pixel at each change. A
  # provisional record is re-taken too, and stays provisional: letters typed before the fill drain records me
  # need the holder to grant their box meanwhile, and the drain still re-derives the record from it.
  reTakeExtentFor: (fig) ->
    holder = @_holderBoxOf fig
    @rightFraction = @leftFraction + fig.width() / holder.width()
    @bottomFraction = @topFraction + fig.height() / holder.height()
    return

  # A CARET'S KEEP-IN-VIEW STATES ITS TEXT'S PLACE (CaretWdgt._slideTargetBy: the figure slid `dx` whole pixels of
  # its holder's plane along its line, so its caret shows): the near and far edges moved by that slide alike, so the
  # holder's next re-lay, at its size or at another, keeps the figure where it slid. The record's extent and its top
  # and bottom edges are kept, and no edge is re-derived from a place the holder imposed: the move is the slide
  # itself. Whether the figure sticks out of its holder is asked again where it slid, so the desktop's reflow neither
  # pulls a longer line back in nor leaves out one that slid inside. A provisional record is moved too, and stays
  # provisional, as above.
  reTakePlaceFor: (fig, dx) ->
    holder = @_holderBoxOf fig
    slide = dx / holder.width()
    @leftFraction += slide
    @rightFraction += slide
    @wasPositionedSlightlyOutsidePanel = !holder.containsRectangle fig.bounds
    return

  # THE BOX `fig`'S EDGES ARE FRACTIONS OF: the room its holder keeps for what stands on it, where the holder says
  # what that is (PanelWdgt.workArea: a surface's bounds; the desktop's, what the bands at its edges leave of it),
  # else the holder's bounds. The one box every record of mine is taken in, so a record and the grant made from it
  # (the desktop's reflow, a surface's put-back) cannot be of two boxes.
  _holderBoxOf: (fig) ->
    fig.parent.workArea?() ? fig.parent.bounds

  # MY FOUR EDGES as one record {left, top, right, bottom}: what a surface keeps of a widget's place where it keeps
  # a record of it (PanelWdgt.placeOf), read as recorded, never re-derived from the box I granted.
  edges: ->
    {left: @leftFraction, top: @topFraction, right: @rightFraction, bottom: @bottomFraction}

  # A SURFACE'S UNDO OR REDO STATES MY EDGES AGAIN (PanelWdgt._boxToPutBack): the four as given, edges read from a
  # record at an earlier moment (edges) or derived then from the box about to stand, so nothing here is re-derived
  # from a box I granted. A record stated again is recorded, never provisional. Whether the box sticks out of its
  # holder is asked of the edges themselves: one below the holder's near side or beyond its far side.
  restate: (edges) ->
    @leftFraction = edges.left
    @topFraction = edges.top
    @rightFraction = edges.right
    @bottomFraction = edges.bottom
    @wasPositionedSlightlyOutsidePanel = edges.left < 0 or edges.top < 0 or edges.right > 1 or edges.bottom > 1
    @provisional = false
    return

  # The child's integer target box at holder size `holderBounds` — each edge rounded
  # independently, so abutting children (equal edge fractions) share every rounded
  # boundary. PURE: inputs are spec fields + the granted holder bounds, never laid-out
  # pixels (the engine rulebook's no-read-backs rule).
  grantedBoundsWithin: (holderBounds) ->
    new Rectangle \
      holderBounds.left() + Math.round(@leftFraction * holderBounds.width()),
      holderBounds.top() + Math.round(@topFraction * holderBounds.height()),
      holderBounds.left() + Math.round(@rightFraction * holderBounds.width()),
      holderBounds.top() + Math.round(@bottomFraction * holderBounds.height())
