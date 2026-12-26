class KeyupInputEvent extends KeyboardInputEvent

  processEvent: ->
    # A key's release goes to no one: what takes a key acts as it goes down (WorldWdgt.pressKey). But for the
    # F2 key: it opens the macro test menu, which lives with the harness
    # (Automator-and-test-harness-src/MenusHelperTestSupport.coffee). The soak is what
    # makes the key inert in a build that ships no harness.
    if @key == "F2" and !@shiftKey and !@ctrlKey and !@altKey and !@metaKey
      menusHelper.testMenuForMacros?()
