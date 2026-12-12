class KeydownInputEvent extends KeyboardInputEvent

  # the key goes down: the world's one funnel for a key (WorldWdgt.pressKey), which a program takes too
  processEvent: ->
    world.pressKey @key, @code, @shiftKey, @ctrlKey, @altKey, @metaKey

  asAnAct: ->
    "the key \"" + @key + "\""
