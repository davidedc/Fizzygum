# IMMUTABLE — see the InputEvent header.
class PointerdownInputEvent extends PointerInputEvent

  # a press while the hand carries something drops it (ActivePointerWdgt.processPointerDown), and a press
  # on a paint glass off its pending stamp commits that stamp (CanvasGlassTopWdgt.pressBegan): it waits
  # while either would stamp text whose letters are not in yet (ActivePointerWdgt.landingWouldBakeColdText,
  # ActivePointerWdgt.pressWouldBakeColdText)
  waitsBeforeProcessing: ->
    world.hand.landingWouldBakeColdText(@) or world.hand.pressWouldBakeColdText(@)

  processEvent: ->
    world.hand.processPointerDown @

  asAnAct: ->
    "a press"
