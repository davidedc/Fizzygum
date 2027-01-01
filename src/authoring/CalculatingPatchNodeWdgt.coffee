# CalculatingPatchNodeWdgt — a patch node that computes its output from its inputs by a FORMULA a
# person types in its formula box. It is a cell outside a sheet: its formula is a Formula
# (src/dataflow), what a sheet's cell computes with, so a node and a cell say one language.
#
#   - THE TEXT IS AN EXPRESSION, as in a cell: `in1 * 2`, not a function. It may run over several
#     lines and hold comments; its last line is its value. It reads my inputs by the names `in1` to
#     `in4`, the names of my input pins, and, as any formula does, the FormulaHelpers names (`mix`)
#     and the time names `seconds` and `frame`, which make me compute again at each tick. `@` in it
#     is me.
#   - IT IS COMPILED ONCE, as it is committed, never at a recompute (formulaInForce).
#   - IT IS COMMITTED WHEN NOBODY IS TYPING IN IT: as an edit of my formula box ends, and at any
#     change of the box's text made with no caret in it (a program's, an undo from outside the box, a
#     wire's). While a person types I compute with the formula committed last (textContentModified).
#   - AN ERROR IS SHOWN, NOT DELIVERED. A text that does not compile shows `#SYNTAX` in my output box
#     and one that throws shows `#ERR`, a cell's badges (FormulaError); a text that says nothing (a
#     blank one, comments alone) shows an empty box. In each case my output, what my wires deliver,
#     stays the last value I computed, so what I drive keeps it.
#
# The shared dataflow-node behaviour (the node protocol, the connect-to-target menu, the input pins,
# the _reLayout scaffold, padding, and the input1/input2/output/textWidget preamble) lives on
# PatchNodeWdgt.

class CalculatingPatchNodeWdgt extends PatchNodeWdgt

  # MY FORMULA, the text of my formula box COMPILED (Formula). DERIVED: the text is the truth, so a
  # save and a copy leave it out (it holds a function, which no save carries) and a loaded or copied
  # node compiles its own from its text the first time it is asked (formulaInForce).
  @serializationTransients: ["_formula"]
  @copyTransients: ["_formula"]
  _formula: undefined

  tempPromptEntryField: undefined
  defaultFormulaBoxContents: undefined

  formulaTextBoxLabel: undefined
  outputTextBoxLabel: undefined

  outputTextArea: undefined
  outputTextAreaText: undefined

  input3: undefined
  input4: undefined

  # The names a formula reads my inputs by, each where it stands as a bare name: the pattern I hand
  # my Formula (its client names). A FRESH global regex each call, as SheetModel.cellRefScan.
  @inputNameScan: ->
    /(?<![\w$.])in[1-4](?![\w$])/g

  #: initialization

  constructor: (@defaultFormulaBoxContents = "# formula here e.g.\n# in1 * 2\n") ->
    super()
    @_buildAndConnectChildren()


  #: pins and dataflow

  setInput1: (newvalue, ignored) ->
    @input1 = Number(newvalue)
    @updateTarget()

  setInput2: (newvalue, ignored) ->
    @input2 = Number(newvalue)
    @updateTarget()

  setInput3: (newvalue, ignored) ->
    @input3 = Number(newvalue)
    @updateTarget()

  setInput4: (newvalue, ignored) ->
    @input4 = Number(newvalue)
    @updateTarget()

  # COMPUTE MY FORMULA OVER MY INPUTS (the engine's recompute of me: PatchNodeWdgt.dataflowRecompute),
  # `@` in it bound to me and `in1`..`in4` read from my stored inputs. My output box says what the
  # formula says now: its value, the badge of a text that did not compile, or nothing. My OUTPUT, what
  # my wires deliver, takes a value only: an error or no value leaves it as it was, so the engine's
  # cutoff sees no change and what I drive keeps the last value I computed. A formula that THROWS is
  # the engine's to catch around this (dataflowNoteError).
  recalculateOutput: ->
    formula = @formulaInForce()
    value = formula.valueFor @, (inputName) => @["input" + inputName[2]]
    @outputTextAreaText._setTextConnector (if value? then value + "" else "")
    @output = value  if value? and not formula.error?
    return

  # The engine calls this when my formula THREW mid-recompute: my output box shows the "ERR" badge and
  # my output stays the last value I computed (answered, so the cutoff sees no change). The engine
  # logs the detail to the console outside its drain, as for a cell.
  dataflowNoteError: (error) ->
    @outputTextAreaText._setTextConnector (new FormulaError "ERR").toString()
    @output

  #: the formula

  # THE FORMULA I COMPUTE WITH: the one committed last (_takeTextAsFormula), or, for a node that holds
  # none yet (a new one; a loaded or copied one, my formula being left out of a save and a copy), the
  # text of my formula box compiled now and kept. A query: what it compiles it only keeps, and it
  # declares no edge. Public, as a cell's formula is (SheetCellRecord.formula): a program asks a node
  # what it computes with (its source, its names, its error).
  formulaInForce: ->
    @_formula ?= new Formula @textWidget.text, CalculatingPatchNodeWdgt.inputNameScan()

  # MY FORMULA BOX'S TEXT STANDS CHANGED. A text tells whoever follows its changes
  # (widgetToBeNotifiedOfTextModificationChange: me, for my formula box) at every change of it and as
  # an edit of it ends (StringWdgt.checkIfTextContentWasModifiedFromTextAtStart,
  # TextWdgt.noteEditEnded). The box keeps no reference text of its own, so this is the one notice it
  # gives; what its text is compared with is the formula I compute with.
  #   THE RULE: my formula is the text of the box whenever nobody is typing in it. So nothing happens
  # while the caret stands in the box (each letter typed lands here too), the text is committed as
  # the edit ends, however it ends (a tap elsewhere, Escape, the box put away), and at once when it
  # changes with no caret in it (a program setting it, an undo from outside the box, a wire driving
  # it). A text equal to the committed one commits nothing.
  textContentModified: ->
    return  if world.caret?.target is @textWidget
    return  if @_formula? and @_formula.source is @textWidget.text
    @_takeTextAsFormula()

  # TAKE THE TEXT OF MY FORMULA BOX AS MY FORMULA, as a cell commits its source
  # (SheetCellRecord.commitSource): compile it once, drop the time edges of the formula I held and
  # declare the new one's, and mark me to compute again, so my output box follows at the next drain
  # whether or not an input moves. A node outside the world declares nothing: its edges are declared
  # as it joins (_declareDataflowEdges).
  _takeTextAsFormula: ->
    @_formula = new Formula @textWidget.text, CalculatingPatchNodeWdgt.inputNameScan()
    unless @isOrphan()
      world.dataflow.removeReferenceEdgesInto @
      @_formula.declareTimeEdgesInto @, world.dataflow
    @updateTarget()
    return

  # THE EDGES I BRING AS I JOIN THE WORLD (asked of every widget of a joining subtree:
  # Widget._addNoSettle): my wires', as any widget's, and my formula's, one from each time source it
  # names. The engine's index is derived and never copied or saved, so a copied or loaded node
  # arrives with neither; and my formula's are declared here and not as I am copied or loaded, since
  # a node never added would stay in the engine's maps. Asked again at each join, where it adds
  # nothing (Formula.declareTimeEdgesInto).
  _declareDataflowEdges: ->
    super()
    # public-call-sanctioned: formulaInForce is a query, public because a program asks it of a node; the
    # one thing it writes is the formula it compiles for a node that holds none, which this join needs
    # compiled, and it settles and repaints nothing
    @formulaInForce().declareTimeEdgesInto @, world.dataflow
    return

  #: building

  _buildAndConnectChildrenNoSettle: ->

    theme = WorldWdgt.theme

    # my formula and output boxes are two of my text boxes (PatchNodeWdgt._newTextBox); the output one
    # is read-only. The formula box's text tells me its changes (textContentModified).
    @tempPromptEntryField = @_newTextBox @defaultFormulaBoxContents, true
    @textWidget = @tempPromptEntryField.textWdgt
    @textWidget.widgetToBeNotifiedOfTextModificationChange = @
    @_addNoSettle @tempPromptEntryField

    @outputTextArea = @_newTextBox "", false
    @outputTextAreaText = @outputTextArea.textWdgt
    @_addNoSettle @outputTextArea


    # my field labels, each over its header line: the small chrome labels' font, in the ink of a
    # patch node's field labels
    @formulaTextBoxLabel = new StringWdgt "Formula", fontRole: theme.fonts.buttonLabel, color: theme.patchNodeFieldLabelText
    @formulaTextBoxLabel.toggleHeaderLine()
    @_addNoSettle @formulaTextBoxLabel

    @outputTextBoxLabel = new StringWdgt "Output", fontRole: theme.fonts.buttonLabel, color: theme.patchNodeFieldLabelText
    @outputTextBoxLabel.toggleHeaderLine()
    @_addNoSettle @outputTextBoxLabel


    @_invalidateLayout()

  #: layout

  # subclass hook for PatchNodeWdgt::_reLayout — position my own children within the (already-applied) frame.
  # The formula box gets two thirds of the height the two labels leave and the output box the third
  # below it, but neither box shorter than one line of its text while both lines fit.
  _layOutOwnContents: ->

    availableHeight = @height() - 2 * @externalPadding - 3 * @internalPadding - 2 * 15
    [text1Height, text2Height] = @_heightsSplitByWeights availableHeight, [2, 1], [@tempPromptEntryField.heightShowingOneLine(), @outputTextArea.heightShowingOneLine()]

    textBottom = @top() + @externalPadding + 15 + @internalPadding + text1Height

    if @formulaTextBoxLabel.parent == @
      @formulaTextBoxLabel._applyBounds (new Point @left() + @externalPadding, @top() + @externalPadding), new Point @width() - 2 * @externalPadding, 15

    if @tempPromptEntryField.parent == @
      @tempPromptEntryField._applyBounds (new Point @left() + @externalPadding, @top() + @externalPadding + 15 + @internalPadding), new Point @width() - 2 * @externalPadding, text1Height

    if @outputTextBoxLabel.parent == @
      @outputTextBoxLabel._applyBounds (new Point @left() + @externalPadding, @tempPromptEntryField.bottom() + @internalPadding), new Point @width() - 2 * @externalPadding, 15

    if @outputTextArea.parent == @
      @outputTextArea._applyBounds (new Point @left() + @externalPadding, textBottom + @internalPadding + 15 + @internalPadding), new Point @width() - 2 * @externalPadding, text2Height
