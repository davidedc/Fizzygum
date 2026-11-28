# IMMUTABLE — see the InputEvent header.
class PointerupInputEvent extends PointerInputEvent

  # a release drops what the hand carries: it waits while that would stamp text whose letters are
  # not in yet (ActivePointerWdgt.landingWouldBakeColdText)
  waitsBeforeProcessing: ->
    world.hand.landingWouldBakeColdText @

  processEvent: ->
    world.hand.processPointerUp @
