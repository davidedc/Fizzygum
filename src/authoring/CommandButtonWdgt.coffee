# THE CELL OF A COMMAND: a toolbar tool whose press asks one command of what the person is working on -- bold,
# italic, an alignment, a font, a font size, the undo pair, a sheet cell's fill, decimals and slider, the
# snippets window. Which command is DATA: I hold its name, and everything that tells me from another command's
# cell is read off its row (CommandCatalog says what a row holds): my hover words, what I act on, my act and the
# state I mirror. My face is the one thing its row does not hold (faces, below).
#
# WHAT I ACT ON is the LAST widget the user clicked or dropped (world.editorFocusWdgt) -- or the style it hands
# over (a spreadsheet hands over its selected cell's) -- or, for a command whose row names another of the
# world's subjects, that one (the undo pair: what an undo and what a redo act on, WorldWdgt.undoSubject and
# redoSubject). Which focus is mine
# to act on follows who my toolbar works for (ToolbarWdgt.hostWindowOf): a toolbar docked on a window works for
# that window, so I act on the focus only while it is in that window's reach; a floating toolbar works for the
# person, so I act on the focus wherever it is. Content in view mode hands over nothing
# (WorldWdgt.editableEditorFocus).
#
# THE CONTRACT: a SUBJECT, a NEED, ONE REFUSAL.
#   - My NEED is the one method or field my command's act needs a subject to offer, read off its row
#     (CommandCatalog.needOf: bold's "setBold"; a font size's "originallySetFontSize", the size it steps from).
#   - My SUBJECT is what I would act on now (_subjectNow): what I am handed, when my command can be asked of
#     it. An alignment has a second kind of subject, resolved there too: a widget standing in a document's
#     column, which it aligns in its stack.
#   - A PRESS on me (activated) asks my command of that subject, and with no subject it is REFUSED, here and
#     nowhere else: a tap on the cell I stand in and a toolbar overflow row standing for me
#     (OverflowChevronButtonWdgt.triggerToolFromMenu) both reach this activated.
#   - Whether I HAVE SOMETHING TO ACT ON (hasSomethingToActOn) is that same answer, asked without pressing.
#     The cell I stand in reads it for its look (GlassBoxBottomWdgt.holdsToolWithNothingToActOn), so in a
#     toolbar I show dimmed exactly while a press on me would be refused. The refusal does not wait for a cell
#     to show it: standing in none (every real home of mine is a toolbar), I refuse a press with nothing to act
#     on all the same -- the font cell opens no menu.
#   A command with no subject (the snippets window) always has something to act on.
#
# A CHOICE IS SHOWN AS A MENU OF MINE: a press on the cell of a command that picks one value from a list (a
# font) opens the values (or brings up the menu of them I already opened), and a row of it sets its value on
# whatever subject I am handed WHEN THE ROW IS CHOSEN, so the subject a press found is not kept. I KEEP NOTHING
# ABOUT MY MENU: which menu is mine is found at the press (_myOpenChoiceMenu), the value its rows tick is read
# off me (currentChoice) and who announces a move of either is picked as the menu is built
# (_choiceMenuAnnouncer). So a copy of me -- my own "Duplicate", or a copy of the window I stand in -- is a tool
# of its own and opens a menu of its own.
#
# MY LOOK: my hover, my press and whether I am the active tool show on the tool cell I stand in, never on me
# (the cell asks the hand about me as it paints, GlassBoxBottomWdgt, and I tell the cell when the hand's answers
# move). My glyph's INK is read as I paint (_fillForMyState, which my icon appearance asks:
# IconAppearance._iconColorString): the toolbar glyph ink, dimmed while the cell I stand in holds me with
# nothing to act on. A command that toggles or sets a state of what it acts on (bold, italic, the mono font, an
# alignment) makes me the ACTIVE tool while that state is on (isActiveTool, CommandCatalog.isOnFor), so my cell
# MIRRORS the edited text. The cell re-derives both answers whenever the world announces the focus, its style
# or the mode of the content holding it moved, or that what an undo would do changed
# (WorldWdgt.noteUndoAnswersChanged, which the undo pair's looks follow), and whenever my toolbar docks or
# leaves (ToolbarWdgt.noteToolStatesChanged). A command that shows no state (a font, a font size, the snippets
# window, the undo pair) never makes me the active tool.
#
# I am icon-shaped, hence the IconWdgt base: I paint through an icon appearance, like every other glyph-faced
# tool. Bold, italic and format-as-code TYPE their face (a "B", an "I", a "</>") from the glyph atlases in a
# theme font role (TypedFaceIconAppearance); the others draw theirs.
# scripting API calls: StringWdgt.setBold, StringWdgt.setItalic, StringWdgt.setFontName, StringWdgt.setFontSize, StringWdgt.alignLeft, StringWdgt.alignCenter, StringWdgt.alignRight, Widget.alignInStack, StringWdgt.undo, StringWdgt.redo, PanelWdgt.undo, PanelWdgt.redo, SimpleSpreadsheetWdgt.setCellStyle, SimpleSpreadsheetWdgt.enterSource

class CommandButtonWdgt extends IconWdgt

  actionableAsThumbnail: true

  # Most faces are GLYPHS drawn for the whole tool cell, carrying their own white space (the script A, B, I,
  # `</>`, the align trio, ...), so the cell I stand in names me no smaller side to draw at. A command whose
  # face is a PICTURE that fills its box says true, set as I am made (the paint bucket, the slider node: faces'
  # inTheMarkBox), and the cell then names it the mark box's side (GlassBoxBottomWdgt._reLayoutSelf).
  drawsFaceInToolMarkBox: false

  # THE SIDE MY FACE IS DRAWN AT inside my box, read by my icon appearance: the tool cell I stand in writes it
  # as it seats me, when my face is a picture (drawsFaceInToolMarkBox), my box staying the cell's whole target;
  # unset, my face fills my box.
  glyphSize: undefined

  # MY COMMAND: its name in the command tables (CommandCatalog), which is also my hover words
  commandName: undefined

  # THE FACES: the icon appearance class each command's cell is drawn by, in the toolbar's glyph ink, keyed by
  # the command's name. They stand here and not in the commands' rows because a face is an icon of this part,
  # which core's table cannot name, and only a cell draws it: a menu's row for the same command shows its
  # words. inTheMarkBox: the face is a picture that fills its box. ONE LINE PER FACE, no blank line and no
  # comment inside the object (CommandCatalog).
  @faces: ->
    "change font": {face: ChangeFontIconAppearance}
    "bold": {face: BoldIconAppearance}
    "italic": {face: ItalicIconAppearance}
    "format as code": {face: FormatAsCodeIconAppearance}
    "increase font size": {face: IncreaseFontSizeIconAppearance}
    "decrease font size": {face: DecreaseFontSizeIconAppearance}
    "align left": {face: AlignLeftIconAppearance}
    "align center": {face: AlignCenterIconAppearance}
    "align right": {face: AlignRightIconAppearance}
    "undo": {face: UndoIconAppearance}
    "redo": {face: RedoIconAppearance}
    "fill color": {face: PaintBucketIconAppearance, inTheMarkBox: true}
    "fewer decimals": {face: FewerDecimalsIconAppearance}
    "more decimals": {face: MoreDecimalsIconAppearance}
    "slider in cell": {face: SliderNodeIconAppearance, inTheMarkBox: true}
    "useful snippets": {face: TemplatesIconAppearance}

  # A CELL FOR EACH OF THESE COMMANDS, named as their tables name them and in the order given (a toolbar's item
  # list asks, as it asks ToolbarWdgt._creatorsOf for its creators)
  @cellsFor: (commandNames) ->
    (new CommandButtonWdgt each for each in commandNames)

  #: initialization

  # A cell is made for ONE command, by its name: a name no table and no face has is refused here, in words, before
  # anything is built on it (my icon base asks for my appearance, which is my command's face).
  constructor: (@commandName) ->
    throw new Error "CommandButtonWdgt: no command is named " + @commandName  unless @_row()? and @_faceRow()?
    super()
    @toolTipMessage = @commandName
    @drawsFaceInToolMarkBox = true if @_faceRow().inTheMarkBox

  _faceRow: ->
    CommandButtonWdgt.faces()[@commandName]

  # my command's face, given no colour of its own, so that my ink reaches it (_fillForMyState)
  createAppearance: ->
    Face = @_faceRow().face
    new Face @

  #: printing

  # stated, not derived: one class shows every command, so my class's name says nothing of mine
  colloquialName: ->
    @commandName + " button"

  #: drawing

  # MY HOVER AND PRESS show on the tool cell I stand in, never on me (GlassBoxBottomWdgt.fillForToolState
  # asks this of the widget whose state a cell shows).
  lightsAToolCell: ->
    true

  # MY INK, read by my icon appearance as it paints me (IconAppearance._iconColorString): the toolbar
  # glyph ink, or its dimmed twin while the cell I stand in holds me with nothing to act on
  # (GlassBoxBottomWdgt.holdsToolWithNothingToActOn). The cell answers for its own fill and for my ink
  # alike, so the two never disagree. Standing in no cell -- the detached copy a toolbar overflow row
  # takes its picture of (OverflowChevronButtonWdgt._miniatureOf) -- I wear the plain ink, which the
  # row greys while it is disabled.
  _fillForMyState: ->
    if @parent?.holdsToolWithNothingToActOn?()
      WorldWdgt.theme.toolbarGlyphDimmed
    else
      WorldWdgt.theme.toolbarGlyph

  #: notifications

  # The hand's answers about me may have moved (ActivePointerWdgt._tellPointerStateChanged): my glyph's
  # ink does not follow the pointer (_fillForMyState), so I tell the cell I stand in, which repaints over
  # me. A parent that is no cell answers nothing.
  notePointerStateChanged: ->
    @parent?.noteItemStateChanged?()

  #: accessing

  _row: ->
    CommandCatalog.rowOf @commandName

  # WHAT I AM HANDED, within the window I work for (ToolbarWdgt.hostWindowOf): the world's subject my command's
  # row names (the undo pair's: what an undo and what a redo act on, WorldWdgt.undoSubject and redoSubject -- the
  # text a live caret edits, else whichever keeps the newest step on the page the editor focus stands on),
  # and for a row naming none the style the editor focus hands over (WorldWdgt.editorStyleSubject -- a
  # spreadsheet's selected cell's style, SheetCellStyle, or a text itself). While my toolbar is docked on a
  # window, only a focus in that window's reach hands me anything, and a focus anywhere else hands me nothing;
  # while it floats (or I stand in no toolbar) I work for the person, and the focus anywhere does. So a cell
  # works the same on a text and on a sheet's selected cell, and the focus decides what that is. A focus
  # sitting in content in view mode hands over nothing (WorldWdgt.editableEditorFocus), whatever toolbar I
  # stand in, docked or floating.
  _handedSubject: ->
    world[@_row().subject ? "editorStyleSubject"] ToolbarWdgt.hostWindowOf @

  # MY SUBJECT NOW: what I am handed, when my command can be asked of it (CommandCatalog.canBeAskedOf: it offers
  # what the act needs, and for the undo pair it answers that it can), else undefined. An alignment's second
  # kind of subject is answered here too: the layout spec of the focus's grab root, when that root is an active
  # vertical-stack element (a widget dropped into a document), whose widget the alignment's act aligns in its
  # stack (the row's orInAStack). Read by a press on me (activated) and by whether I have something to act on.
  _subjectNow: ->
    handed = @_handedSubject()
    if CommandCatalog.canBeAskedOf @commandName, handed
      handed
    else if @_row().orInAStack?
      @_activeStackSpecOfMyFocus()

  # The layout spec of the editable focus's grab root, when that root is an active vertical-stack
  # element, else undefined: the same focus my handed style comes from, within the window I work for.
  _activeStackSpecOfMyFocus: ->
    spec = world.editableEditorFocus(ToolbarWdgt.hostWindowOf @)?.findRootForGrab()?.layoutSpec
    if spec?.isStackElementActive?() then spec else undefined

  #: testing

  # Editor CHROME (Frame-model plan §5.D D2a): pressing me acts ON the editor
  # focus, so the press must neither steal the focus pointer nor end the
  # ongoing edit (the caret reads the selection my action needs). Honored BY
  # ANCESTRY at ActivePointerWdgt's focus-set sites and its caret-survival
  # policy — one capability for both, declared here for buttons standing
  # outside a toolbar (inside one, the toolbar's own declaration covers them).
  excludedFromEditorFocusTracking: ->
    true

  # HAVE I SOMETHING TO ACT ON now -- a subject my command can be asked of? A capability query, read by the
  # cell I stand in for its look and for my ink (GlassBoxBottomWdgt.holdsToolWithNothingToActOn), and
  # by the rows of a menu of mine for their enablement (a choice's values). It answers what a
  # press on me would do: act (true), or be refused (false). A command with no subject always acts (the
  # snippets window). Destroyed, I have nothing: a menu of mine left open past my window's end greys and
  # refuses, rather than act for whoever holds the focus.
  hasSomethingToActOn: ->
    return true if @_row().launches?
    not @destroyed and @_subjectNow()?

  # CAN I BE THE ACTIVE TOOL at all? Only a command that shows a state can (bold, an alignment: its row's flag
  # or `lit`); a step, a choice, a launch and an undo never light. My one class holds both kinds, so a reader that
  # tells a tool that can be active by its having the query (isActiveTool) asks me this as well: a toolbar
  # overflow row, which ticks for the first kind and reserves no tick for the second (OverflowChevronButtonWdgt).
  showsAState: ->
    CommandCatalog.showsAState @commandName

  # ACTIVE while the state my command shows is on for what I am handed (CommandCatalog.isOnFor): what a press
  # would undo -- a text that is bold, in its mono stack, at my alignment. A widget in a document's column,
  # which an alignment's cell aligns in its stack, is not mirrored.
  isActiveTool: ->
    CommandCatalog.isOnFor @commandName, @_handedSubject()

  # A CONTROL'S BOX IS ITS TARGET (ruling G3): I am an icon by class and a button by role, so no
  # part of my box is loose, whatever my picture leaves empty.
  yieldsPointerAt: (aPoint) -> false

  #: event handling

  # A PRESS ON ME -- a tap on the cell I stand in, or a toolbar overflow row standing for me
  # (OverflowChevronButtonWdgt.triggerToolFromMenu) -- and THE ONE REFUSAL: I ask my command of my subject
  # (CommandCatalog.perform; a choice opens its values instead, _openChoiceMenu), and with none I do nothing,
  # whatever delivered the press. A subject that refuses the act in words (a drawing asked to undo in the middle
  # of a stroke) is heard as any gesture hears a refusal: I say its words in a bubble beside the hand
  # (Refusal.saidBy). I am reached at event time and outside any pass, which is what the act needs: it calls its
  # subject's own public setter, whose settle is the point.
  activated: ->
    row = @_row()
    subject = @_subjectNow()
    return unless subject? or row.launches?
    if row.choice?
      @_openChoiceMenu()
    else
      Refusal.saidBy @, (=> CommandCatalog.perform @commandName, subject)
    return

  #: menus

  # MY CHOICE'S MENU, BROUGHT UP AT ME: my open one, pinned or not, rather than a second one stacked on it;
  # with none open, a fresh one.
  _openChoiceMenu: ->
    (@_myOpenChoiceMenu() ? @_newChoiceMenu()).popUp @_menuPopUpPoint(), world

  # the menu is a WORLD child, so it opens at my on-SCREEN position — my own @position()
  # is plane-local and lands offset-pixels away when I sit in a scrolled pane (or inside an
  # island); mapped + rounded because the screen family can be fractional under tilt and
  # popUp commits integer bounds (same shape as ToolTipWdgt's bubble).
  _menuPopUpPoint: ->
    (@localPointToScreen @position()).round().subtract new Point 80, 0

  # MY OPEN CHOICE MENU, asked at every press of the set of open pop-ups (world.openPopUps: transient
  # and pinned alike; a close or a destroy takes a pop-up out of it): the one with my choice's title (its
  # row's: "Fonts"), which is what tells it from the other pop-ups I open (the prompts and the hierarchy menu
  # my context gesture opens name me as their opener too), whose opener is me (widgetOpeningThePopUp) and that
  # still stands in the world or on the hand (isOrphan, as the world's own sweep reads "open"). undefined when
  # there is none: a copy of me opened nothing, and a pinned menu closed to the bin is not open, so a press
  # opens a fresh one. A copy of a pinned menu never joins the set (FrameWdgt.fullCopy), so a press never
  # brings it up.
  _myOpenChoiceMenu: ->
    title = @_row().choice.title
    for each from world.openPopUps
      return each if each.widgetOpeningThePopUp is @ and each.title is title and not each.destroyed and not each.isOrphan()
    undefined

  # A FRESH MENU OF MY CHOICE'S VALUES, opened by me (its widgetOpeningThePopUp, what _myOpenChoiceMenu finds it
  # by) and targeting me: the values the choice offers (CommandCatalog.choicesOf: the fonts every fonts menu
  # offers), each row ticked while it is the value of what I am handed (currentChoice) -- a VIEW, so the tick
  # follows a new selection and a new font, in this menu and in any pinned copy -- and enabled while I have
  # something to act on, which is what my cell dims by and a press on me refuses by. Both are re-read whenever
  # the announcer _choiceMenuAnnouncer picks (the toolbar I stand in, else the world) announces, so a pinned
  # copy greys with me.
  _newChoiceMenu: ->
    announcer = @_choiceMenuAnnouncer()
    menu = new MenuWdgt @, target: @, title: @_row().choice.title
    enabled = MenuRowReflectionSpec.enabledWhile @, "hasSomethingToActOn", true, announcedBy: announcer
    for [ value, valueLabel ] in CommandCatalog.choicesOf @commandName
      menu.addMenuItem valueLabel, @, "chooseFromMenu",
        arg1: value
        reflection: MenuRowReflectionSpec.tickWhen @, "currentChoice", value, valueLabel, announcedBy: announcer
        enablement: enabled
    menu

  # WHO ANNOUNCES what my menu's rows show: I only PICK it here, and the one picked announces (I
  # announce nothing myself). The toolbar I stand in (ToolbarWdgt.toolbarOf), which passes on every
  # move of the focus, its style or the mode holding it, and also announces when it docks or leaves,
  # which changes whom I work for (ToolbarWdgt.noteToolStatesChanged); standing in no toolbar, the
  # world, which announces those moves itself. Picked as each menu is built, from where I stand then.
  _choiceMenuAnnouncer: ->
    ToolbarWdgt.toolbarOf(@) ? world

  # the value my choice holds for what I am handed (the font of the edited text within the window my toolbar
  # works for; the person's focus wherever it is while I stand in no toolbar or my toolbar floats), undefined
  # while I am handed nothing: what my menu's rows read to decide which is ticked
  # (MenuRowReflectionSpec.readerName)
  currentChoice: ->
    CommandCatalog.chosenFor @commandName, @_handedSubject()

  # THE MENU ADAPTER (see StringWdgt's note on the dispatch's slots): my rows carry their value in arg1,
  # which slot 3 of the dispatcher's fixed convention delivers here. A row refuses its press first,
  # while I have nothing to act on (its enablement); the choice's own `?` stays the defence for
  # an action delivered by other means (CommandCatalog.choose).
  chooseFromMenu: (ignored1, ignored2, value) ->
    CommandCatalog.choose @commandName, @_handedSubject(), value
