# As usual in Widgetic widgets are visual interactable things, and
# this widget embodies a script.
#
# A script is
#   * an easy-to modify piece of code
#     (i.e. it opens in its own panel, where you can edit and run it)
#   * it's standalone, i.e. it's independent i.e.
#     it's code that doesn't belong to any other widget
#     (i.e.: if this code should belong to a widget, add it to a widget)
#   * it's probably temporary "glue" or "scaffolding" or "utility"
#     code that is not meant to be around for long (i.e.: this code,
#     if really useful, should really find its place in a proper class)
#
# When writing a script, consider the alternatives:
#   * a menu entry invoking a proper method from a widget
#   * a button invoking a proper method from a widget
#   * an iconic link on the desktop... invoking a proper method from a widget

class ScriptWdgt extends CodeAreaWdgt

  runItButton: undefined
  saveButton: undefined

  # the script's text, run by its press (doAll); my editor holds the text being worked on until a Save
  savedScript: undefined

  constructor: (@savedScript = "") ->
    super()
    @_buildAndConnectChildren()


  representativeIcon: ->
    new ScriptIconWdgt

  # As window content I yield a SPECIAL desktop reference -- a script shortcut that runs the
  # script on a press, not a plain window reference. FrameWdgt consults this (from its menu
  # createReference AND its _buildShortcutWidget core seam, so a FILED script window keeps its
  # script-ness) instead of testing `@contents instanceof ScriptWdgt`; other contents don't
  # define it and fall to the default reference. (type-test-elimination campaign)
  # opts.representsContents = the arrow-contract declaration (plan §4.4), threaded exactly as in
  # the base shortcut builder: a filing declares content, "Create shortcut" stays an alias.
  specialFrameReferenceShortcut: (window, referenceName, opts = {}) ->
    new ScriptShortcutWdgt window, referenceName, representsContents: opts.representsContents

  # Does closing my window ask whether to save me? When nothing reaches into it: a script no shortcut or
  # wire keeps is saved at its close or lost. My close below asks it, and so does my window's
  # FrameWdgt.asksToBeSavedAtClose, which a program's closeWindow asks.
  asksToBeSavedWhenItsWindowCloses: (containerWindow) ->
    !world.anyReferenceOrWireIntoWdgt containerWindow

  closeFromContainerFrame: (containerWindow) ->
    if @asksToBeSavedWhenItsWindowCloses containerWindow
      prompt = new SaveShortcutPromptWdgt @, containerWindow
      prompt.popUpAtHand()
    else
      containerWindow.closeAsAStep()

  _buildAndConnectChildrenNoSettle: ->

    @_buildEditableCodeAreaNoSettle @savedScript

    # buttons -------------------------------
    # "Try it" runs the typed script as my text's own "Run contents" row does -- against the world,
    # which names the code receiver of a text no tool claims (TextWdgt._codeReceiver) -- and so
    # reports text that is not code beside the hand
    @runItButton = new SimpleButtonWdgt target: @textWidget, action: "runContents", face: "Try it"
    @_addNoSettle @runItButton

    @saveButton = new SimpleButtonWdgt target: @, action: "saveScriptAndClose", face: "Save + close", primary: true
    @_addNoSettle @saveButton
    # ---------------------------------------

    # now that we added the buttons there is a "Save + close" button
    # to disable (because the reference text has not been
    # changed yet), so trigger the content check now
    @tempPromptEntryField.checkIfTextContentWasModifiedFromTextAtStart()

    @_invalidateLayout()

  # The save COMPILES before it stores: text that is not code leaves the saved script as it was, is
  # reported, and stays in my editor, still modified (Widget._savingTypedCode). Answers whether it saved.
  saveScript: ->
    text = @textWidget.text
    saved = @_savingTypedCode => compileFGCode text, true
    return false unless saved
    @savedScript = text

    @textWidget.considerCurrentTextAsReferenceText()
    @tempPromptEntryField.checkIfTextContentWasModifiedFromTextAtStart()
    true

  # a refused save keeps the window open, with the person's text in it
  saveScriptAndClose: ->
    @closeFromContainerFrame @parent  if @saveScript()

  # My press (ScriptShortcutWdgt): run my saved script exactly as my "Try it" runs my editor's text --
  # against the world, as a run gesture (Widget._runningTypedCodeAgainst) -- so a script runs one way:
  # text that does not compile (one a save from before a check could hold) is said beside the hand, and
  # the world is told once it has run. Answers what the script answers.
  doAll: ->
    @_runningTypedCodeAgainst world, @savedScript  if @savedScript

  textContentModified: ->

  textContentUnmodified: ->

  # My footer band: "Try it" at its LEFT; "Save + close", the primary action, at its right.
  _footerLeftButtons: ->
    [@runItButton]

  _footerRightButtons: ->
    [@saveButton]

