# The world's queue of input events: the browser's listeners and a playing macro push onto it, and the
# world drains it once a cycle (WorldWdgt._playQueuedEvents).
#   ⚠ I extend Array, and under this compiler that makes me an ordinary object wearing Array's methods:
# `push`, `splice` and `indexOf` keep my `length` and my elements together, but ASSIGNING `length` removes
# nothing -- the elements stay where they were, and `queue[0]` goes on answering an event that was
# played long ago. So I am emptied by taking my elements out (clear), and whoever reads my head reads
# an event that is really waiting (ActivePointerWdgt._holdDecisionTime: a still finger's hold is timed
# against the event queued next, when one is).
class InputEventsQueue extends Array

  isEmpty: ->
    @length == 0

  removeUpToIndex: (i) ->
    @splice 0, i

  removeEventsUpTo: (theEvent) ->
    @removeUpToIndex @indexOf(theEvent)

  clear: ->
    @splice 0, @length
