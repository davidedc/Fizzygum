# IMMUTABLE (whole family) — an input event is a value: fields are set at
# construction and never written again (see docs/architecture/immutable-value-classes.md).

class InputEvent
  isSynthetic: false

  # in theory you could get the time from the event,
  # see https://developer.mozilla.org/en-US/docs/Web/API/Event/timeStamp
  # however that timeStamp field seems a bit fidgety, so
  # we'll just create this time ourselves.
  time: 0

  constructor: (@isSynthetic, @time = Date.now()) ->

  # MUST I WAIT before the world processes me? Asked by the world's input drain
  # (WorldWdgt._playQueuedEvents) just before it would: a yes keeps me queued, with every event
  # after me, in order, each with its own time, and I am asked again the next cycle. Only an event
  # that would STAMP text before its letters are in ever waits: one that would land a carried widget's
  # text on a widget that stamps it (PointerupInputEvent, PointerdownInputEvent), and a press that
  # would commit a drawing's pending stamp, a press on the drawing off the stamp (PointerdownInputEvent).
  waitsBeforeProcessing: ->
    false

  # WHAT A PERSON DID BY ME, in words, where I am an ACT: a press, a wheel notch, a key going down, a clipboard
  # command. Every other event is the rest of what an act began (a move, a release) or no act of a person's (a resize,
  # a check a test queues), and answers undefined. Asked of every event a test queues
  # (MacroToolkit._queueInputEvent): its account of a test played by script counts the acts it queued as input.
  asAnAct: ->
    undefined

  processEvent: ->
