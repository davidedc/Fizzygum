# A FANOUT: one value in (my `input` pin), handed on to my four pins, each of which drives what IT is wired to.
# I produce no value of my own and hold no wire: the wires are my pins' (FanoutPinWdgt).

class FanoutWdgt extends Widget

  pinUp: undefined
  pinDown: undefined
  pinLeft: undefined
  pinRight: undefined
  inputValue: undefined

  # no colour of my own until one is set on me (setColor, a wire into my color pin): until then my
  # art is in the theme's icon ink, read as it paints (FanoutAppearance)
  color: undefined

  constructor: ->
    super()
    @appearance = new FanoutAppearance @
    @_buildAndConnectChildren()

  # build via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()` returns settled).
  _buildAndConnectChildren: ->
    @_settleLayoutsAfter => @_buildAndConnectChildrenNoSettle()

  _buildAndConnectChildrenNoSettle: ->
    @pinUp = new FanoutPinWdgt
    @pinDown = new FanoutPinWdgt
    @pinLeft = new FanoutPinWdgt
    @pinRight = new FanoutPinWdgt

    @_addNoSettle @pinUp
    @_addNoSettle @pinDown
    @_addNoSettle @pinLeft
    @_addNoSettle @pinRight

    @_invalidateLayout()

  setInput: (newvalue, ignored) ->
    @inputValue = newvalue
    @updateTarget()

  updateTarget: ->
    for target in @children
      if target.isConnectionPin?()
        target.setInput @inputValue, undefined
    return

  # ── dataflow node protocol ───────────────────────────────────────────────────────────────
  # A fanout is a CONSUMER (a setInput target) that re-fans @inputValue to its pins in updateTarget; the pins are
  # the producers carrying their own out-edges (each marked stale by its own fire, Wiring.fire). dataflowValue answers
  # @inputValue for the cutoff. (homepage-excluded.)
  dataflowValue: -> @inputValue

  # ONE pin, "any" kind — a fanout forwards whatever it was handed, so the value's kind is none of
  # its business.
  pins: -> super().concat [ new PinSpec "input", "any", set: "setInput" ]

  _reLayout: (newBoundsForThisLayout) ->
    @_reLayoutWithOwnContents newBoundsForThisLayout

  # position my contents against my CURRENT frame (already committed by
  # _reLayoutWithOwnContents, so the @-geometry read below is the frame this layout grants me)
  _layOutOwnContents: ->

    # the largest square centred in my bounds: the fanout body fills it and the
    # four pins sit at its edge midpoints
    square = @boundingBox().largestCenteredSquare()
    squareDim = square.width()
    squareTopLeft = square.topLeft()

    pinSize = (new Point 22 * squareDim/100, 22*squareDim/100).round()

    @pinUp._applyExtent pinSize
    @pinDown._applyExtent pinSize
    @pinLeft._applyExtent pinSize
    @pinRight._applyExtent pinSize

    @pinUp._applyMoveTo (squareTopLeft.add new Point 39 * squareDim/100, 1 * squareDim/100).round()
    @pinDown._applyMoveTo (squareTopLeft.add new Point 39 * squareDim/100, 77 * squareDim/100).round()
    @pinLeft._applyMoveTo (squareTopLeft.add new Point 1 * squareDim/100, 39 * squareDim/100).round()
    @pinRight._applyMoveTo (squareTopLeft.add new Point 77 * squareDim/100, 39 * squareDim/100).round()

