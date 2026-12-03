class KeydownInputEvent extends KeyboardInputEvent

  processEvent: ->
    # SNAPSHOT the receivers: this event is delivered to the receivers registered when it
    # ARRIVED. A receiver added while it is being processed (world.edit creating a caret from
    # inside a receiver's handler — a Tab hop's switchTextFieldFocus, the spreadsheet starting
    # a cell edit on a printable/Enter key) must NOT also receive it: iterating the live Set
    # made one Tab press runaway-hop through every entry field (each new caret was visited and
    # re-handled the same Tab), and made an edit-starting key double-deliver into the fresh
    # caret (a seeded char typed twice; Enter-to-edit instantly self-accepted).
    #   Then the WORLD is handed the key, for what it acts on with no caret live (an undo chord sent to a drawing:
    # WorldWdgt.processKeyDownAsFocusVerb). The rule that while a caret is live the keys are its own is the
    # world's, stated once where it would act (WorldWdgt.focusVerbForKey, which the browser bridge asks too), and
    # it is asked once the receivers are done: a receiver can build a caret and hand it the key (a sheet's edit
    # left open resumes inside them), and the world would then act on that key a second time.
    for eachKeyboardEventsReceiver in Array.from world.keyboardEventsReceivers
      eachKeyboardEventsReceiver.processKeyDown @key, @code, @shiftKey, @ctrlKey, @altKey, @metaKey
    world.processKeyDownAsFocusVerb @key, @code, @shiftKey, @ctrlKey, @altKey, @metaKey
    return
