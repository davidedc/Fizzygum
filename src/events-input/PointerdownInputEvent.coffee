# IMMUTABLE — see the InputEvent header.
class PointerdownInputEvent extends PointerInputEvent

  # a press while the hand carries something drops it (ActivePointerWdgt.processPointerDown): it waits
  # while that would stamp text whose letters are not in yet (ActivePointerWdgt.landingWouldBakeColdText)
  waitsBeforeProcessing: ->
    world.hand.landingWouldBakeColdText @

  processEvent: ->
    world.hand.processPointerDown @
