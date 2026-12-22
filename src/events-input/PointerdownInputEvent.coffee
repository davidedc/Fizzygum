# IMMUTABLE — see the InputEvent header.
class PointerdownInputEvent extends PointerInputEvent

  # a press while the hand carries something drops it (ActivePointerWdgt.processPointerDown), and a press
  # on a drawing with a tool in its reach, off the drawing's pending stamp, commits that stamp (the stroke it opens:
  # StretchableCanvasWdgt.aStrokeOpens): it waits while either would stamp text whose letters are not in
  # yet, and while a stroke it opens would read its surface with any text's letters not in
  # (ActivePointerWdgt.landingWouldBakeColdText, ActivePointerWdgt.pressWouldBakeColdText)
  waitsBeforeProcessing: ->
    world.hand.landingWouldBakeColdText(@) or world.hand.pressWouldBakeColdText(@)

  processEvent: ->
    world.hand.processPointerDown @

  asAnAct: ->
    "a press"
