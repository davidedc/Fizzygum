# The drag-embed CHARGING RING overlay (docs/specs/drag-embed-interaction-spec.md §6/§11): a small
# ring by what the hand carries (WorldWdgt.dragAffordancePlaceBy says where) that fills while a WINDOW
# payload lingers over a receptive candidate, giving
# the user visible feedback of the dwell-to-arm charge. It is an EPHEMERAL (reconciler-owned,
# hit-test-excluded, shadow-free, snapshot-excluded — the Phase-1 isEphemeral capability).
#
# PRESENTATION ONLY. The arm DECISION is the hand's pure event-time elapsed check
# (ActivePointerWdgt._updateDragEmbedStateMachine); the ring never feeds it. The FILL amount is a pure
# function of ELAPSED time from the linger origin, computed the analog-clock way (src/apps/
# AnalogClockAppearance.coffee): deterministic EVENT-time while a test plays (aTestIsPlaying) so a
# byte-exact screenshot mid-charge is reproducible, WALL-time in production so the ring
# keeps filling smoothly during a physically frozen hold (which emits zero events — the S2 finding).
#
# No stepping registration: WorldWdgt.addDragAffordanceWidgets calls updateChargeDeclaration every
# cycle (the hand's state machine runs on the per-cycle hover re-sync too), so the fill advances each
# cycle and paint stays read-only.

class DragChargingRingWdgt extends Widget

  _ephemeralOverlay: true          # reconciler-owned drag-affordance overlay (Phase-1 capability)
  ringSteps: 5
  chargeStep: 0                    # how many segments are filled (0..ringSteps) — read by the appearance
  lingerOriginEventTime: undefined
  lingerOriginWallTime: undefined
  # last ring centre, kept to skip the move when the centre has not actually changed
  _lastRingCenter: undefined

  # my look (the filled and the empty segments' colours) is the theme's, read by my appearance as it
  # paints (DragChargingRingAppearance), so I hold none of it
  constructor: ->
    super()
    @appearance = new DragChargingRingAppearance @
    @ringSteps = WorldWdgt.preferencesAndSettings.dwellRingSteps

  # Reposition by what the hand carries (the box it declares; where by it, the world says:
  # WorldWdgt.dragAffordancePlaceBy, asked for the cell I stand in, my 22 across and a pixel each side) and
  # recompute the fill from ELAPSED time. Called every cycle the ring is declared. @_changed() only on a
  # quantised step change (paint stays read-only); bounds re-applied only when my place actually moved (no
  # spurious dirties during a still hold).
  updateChargeDeclaration: (decl) ->
    @lingerOriginEventTime = decl.lingerOriginEventTime
    @lingerOriginWallTime = decl.lingerOriginWallTime
    c = (world.dragAffordancePlaceBy decl.carriedBox, new Point 24, 22).add new Point 12, 11
    unless @_lastRingCenter? and @_lastRingCenter.equals c
      @_applyGrantedBounds new Rectangle(c.x - 11, c.y - 11, c.x + 11, c.y + 11)
      @_lastRingCenter = c
    dwellMs = WorldWdgt.preferencesAndSettings.dwellToArmMs
    newStep = Math.max 0, Math.min(@ringSteps, Math.floor(@_elapsedForCharge() / dwellMs * @ringSteps))
    if newStep isnt @chargeStep
      @chargeStep = newStep
      @_changed()

  # Elapsed ms from the linger origin. Event-time (deterministic) under the harness, wall-time in
  # production — the analog-clock precedent (AnalogClockAppearance._calculateHandsAngles). The wall
  # side reads the clock the input queue drains by (world.inputClockNow), the one its origin was taken
  # from (ActivePointerWdgt._reAnchorDragEmbedLinger), so the two terms are always of one clock.
  _elapsedForCharge: ->
    if aTestIsPlaying()
      if WorldWdgt.timeOfEventBeingProcessed? and @lingerOriginEventTime?
        WorldWdgt.timeOfEventBeingProcessed - @lingerOriginEventTime
      else
        0
    else
      if @lingerOriginWallTime? then (world.inputClockNow() - @lingerOriginWallTime) else 0

