# A prompt is the FRAMED CITIZEN of the prompt kind: it asks for one value and reports it
# back via a callback. Like a menu (it is NOT a MenuWdgt) it wraps a rows payload — a
# CommandPanelWdgt inside a PopUpRowsViewportWdgt, holding the value editor, a divider and
# one row of real BUTTONS, [Close] [OK] (a PromptButtonsRowWdgt of SimpleButtonWdgts, OK the
# primary action, which Enter in its one-line field presses too: accept) — and, like a menu,
# it is born TRANSIENT: it closes on a click outside it, and pinning it makes it furniture.
# The frame draws the box, the title strip (from @msg) and the shadow.
#
# Per-value-type subclasses fill in only the editor row:
#   TextPromptWdgt   — a StringFieldWdgt.
#   NumberPromptWdgt — a numeric StringFieldWdgt + a SliderWdgt.
#   ColorPromptWdgt  — a ColorPickerWdgt (the folded Widget.pickColor).
# SaveShortcutPromptWdgt re-bases here too, swapping the buttons.

class PromptWdgt extends FrameWdgt

  # pattern: children declared here so a duplicate has the handles to remap
  # (whether they are set in the constructor or lazily).
  target: undefined
  msg: undefined
  callback: undefined
  # the value my editor OPENS with (the `defaultContents` option every prompt funnel takes).
  defaultValue: undefined
  intendedWidth: undefined
  # the CommandPanelWdgt my rows live in, and the viewport that holds it — my @contents.
  rowsPanel: undefined
  rowsViewport: undefined
  # the value editor for the text-bearing prompts (Text / Number / SaveShortcut);
  # kept under this conventional name because Widget.prompt and the macro tests
  # reach it as `<prompt>.tempPromptEntryField`.
  tempPromptEntryField: undefined
  # the row my buttons stand in (the last row of my rows panel), and the buttons by what they do:
  # OK delivers my value, Close dismisses me. SaveShortcutPromptWdgt has its own three, OK among
  # them, and no Close. A button aimed at me is aimed at the copy in a duplicate of me, since the
  # duplicate remaps every reference into the tree it copies.
  #   ⚠ My [Close] is `dismissButton`, NEVER `closeButton`: that name is FrameWdgt's alias of my
  # STRIP's close piece (the × a pinned prompt's window strip carries), re-pointed at the bar's
  # piece whenever my roster is re-derived, and handed to my bar as its "supplied" close piece
  # whenever my frame rebuilds its chrome. A field of mine under that name would be overwritten
  # by the strip's × on pinning, and adopted -- or destroyed -- by the strip on a rebuild.
  buttonsRow: undefined
  okButton: undefined
  dismissButton: undefined

  # A prompt is a menu-family pop-up: it answers isMenu? like a MenuWdgt does. The one isMenu?()
  # consumer is the hand's click-outside dismissal (ActivePointerWdgt.processPointerDown), so a
  # mouse-down landing inside a prompt counts as a click inside menu chrome and does NOT fire the
  # sweep that dismisses every menu, freshly created ones included.
  isMenu: ->
    true

  # I am a prompt only while I am mid-gesture UI. Pinned I am furniture, and I am named for what I
  # then am -- a window (program ruling C4). My MESSAGE is my title and it crosses that change of
  # kind: titled, I answer "<msg>" window, the symmetric twin of my transient "<msg>" prompt, in
  # both parentages (the window/card difference is what I LOOK like, never what I am called).
  # Untitled I have no name of my own to offer, so my frame's plain window / internal window stands.
  colloquialName: ->
    unless @isTransientPopUp()
      return super() unless @msg
      return "\"" + @msg + "\" window"
    if @msg then "\"" + @msg + "\" prompt" else "prompt"

  # the KIND names me: my message is my title, not my payload's colloquial name
  _titleForContents: (unused_aWdgt) ->
    @msg

  # Only widgetOpeningThePopUp and target are OPERANDS: they are the two every
  # member supplies. msg and callback ride opts because SaveShortcutPromptWdgt
  # supplies neither (its msg is the class-level constant above its head, and it
  # has no callback at all) — as positionals they would force it to punch two
  # `undefined`s through to reach opts, which is exactly the hole R3 forbids
  # (docs/architecture/constructor-and-parameter-conventions.md).
  #   The rows payload is built BEFORE super: it IS my frame's content operand, and the
  # message my strip titles itself from is mine to know first.
  constructor: (@widgetOpeningThePopUp, target, opts = {}) ->
    # msg is read GUARDED: absence must leave a subclass's class-level default
    # standing (SaveShortcutPromptWdgt's "save as…"), which a bare assignment
    # would overwrite with undefined. The rest have no prototype default to keep.
    @msg = opts.msg if opts.msg?
    @target = target
    @callback = opts.callback
    @defaultValue = opts.defaultContents
    @intendedWidth = opts.intendedWidth
    # a prompt is born mid-gesture UI, like a menu: the lifetime entry enrols me in the open set
    # and arms the click-outside dismissal that ends me.
    @_setLifetimeNoSettle 'transient'
    super @_buildRowsPayload()
    @rowsViewport = @contents
    @rowsPanel = @rowsViewport.contents
    @isLockingToPanels = false
    # freshlyCreatedPopUps is a fact about CONSTRUCTION: the hand skips a pop-up born under the
    # very click that is still being processed, and clears the set at mouse-up.
    world.freshlyCreatedPopUps.add @
    # NOTE: subclasses call @_buildPromptRows() from their OWN constructor,
    # so that a subclass's extra options (e.g. NumberPromptWdgt's ceiling) are read
    # before the editor hook runs — building here would dispatch into the subclass
    # hook while those fields are still unset (same reason CommandPanelWdgt keeps
    # its label build out of a virtual _buildAndConnectChildren).

  # My payload: the empty rows panel inside the rows viewport, which is what bounds a prompt
  # to the world and scrolls whatever does not fit. The ROWS go in through _buildPromptRows.
  _buildRowsPayload: ->
    # my rows lie in my content box: the panel keeps my content padding inside my border
    panel = new CommandPanelWdgt target: @target, padding: WorldWdgt.theme.menuContentPadding
    # dragging a prompt by its title must move the PROMPT, and a child of a panel detaches
    # instead unless it locks to panels.
    panel.isLockingToPanels = true
    # the panel is TRANSPARENT chrome: my own box is the prompt box (FrameWdgt
    # ._deriveAndSetBodyAppearance paints it), and a second box inside it would double the
    # stroke. Its shape still takes its own clicks — alpha is about painting, never hit-testing.
    panel.alpha = 0
    new PopUpRowsViewportWdgt panel

  # Compose my rows via the NoSettle core, settle ONCE at the end (orphan-settledness: `new X()`
  # returns settled). Distinct from the frame's own chrome build (_buildAndConnectChildren), which
  # my constructor has already run: these are my PAYLOAD's rows, and only a concrete subclass
  # knows what the editor row is.
  _buildPromptRows: ->
    @_settleLayoutsAfter => @_buildPromptRowsNoSettle()

  _buildPromptRowsNoSettle: ->
    @_buildAndAddValueEditorInto @rowsPanel
    @_addButtonsInto @rowsPanel
    # take my size from the rows I have just composed: the viewport's absorb lays the panel out,
    # re-fits the viewport to its capped measure and re-takes my own extent from it. A prompt is
    # composed at BUILD time (a menu is composed by its opener, and hugs at popUp instead), so
    # this is where a prompt reaches its size.
    @rowsViewport._reLayOutAfterContainedPanelChange()

  # Subclass hook: build the type-specific editor and add it to the panel.
  _buildAndAddValueEditorInto: (panel) ->

  # The shared core of the text-bearing editors (Text / Number): build the
  # StringFieldWdgt entry field, surface it under the conventional
  # @tempPromptEntryField name (see its declaration above), and add it to the
  # panel. isNumericField flips the field's numeric mode — NumberPromptWdgt
  # passes whether a ceiling exists.
  _buildAndAddEntryFieldInto: (panel, isNumericField) ->
    @tempPromptEntryField = new StringFieldWdgt (@defaultValue or ""),
      minTextWidth: @intendedWidth or 100
      fontRole: WorldWdgt.theme.fonts.prompt
      isNumeric: isNumericField
    panel._addNoSettle @tempPromptEntryField
    # _addNoSettle skips the child's calculateAndUpdateExtent (which measures the
    # text and applies width >= minTextWidth, feeding the panel's width via
    # menuEntryPreferredWidth); run it explicitly.
    @tempPromptEntryField.calculateAndUpdateExtent()

  # MY FIELD'S EDITING AS I OPEN: the one step both funnels take as I open, Widget.prompt and
  # SaveShortcutPromptWdgt's constructor, and only then. My entry field's editing begins
  # (StringWdgt.edit), its caret at the end of what the field holds. A prompt a person OPENS -- a verb,
  # a menu row, a click on a text that does not show whole -- opens with its default SELECTED, all the
  # field shows, what Cmd+A does there (CaretWdgt.selectAll), so what they type replaces it. A prompt
  # that takes over typing in progress (`continuesTyping`: a text's hand-off of a run that stopped
  # fitting, StringWdgt.handOffToPopoutEditorIfOverflowing) selects nothing: what was typed is never
  # under a selection the next key replaces, and that key adds to it. A later click into the field
  # places its caret, and my slider's re-edit (NumberPromptWdgt._takeSliderValueNoSettle) selects
  # nothing. A field whose text does not fit hands its editing to a prompt of its own
  # (StringWdgt.editPopout), which opens through the same funnel; no caret stands in my field then, and
  # nothing of mine is selected.
  editMyFieldAsIOpen: (opts = {}) ->
    field = @tempPromptEntryField.text
    field.edit()
    world.caret.selectAll()  if world.caret?.target is field and not opts.continuesTyping

  # The everyday buttons: a divider, then one row holding [Close] (dismisses this prompt) and
  # [OK], the primary action (delivers the composed value to the caller's callback, via
  # deliverValue below). Both are ordinary buttons, dispatched through ButtonWdgt's four slots
  # like any menu row, and like a menu row they close an unpinned pop-up when activated -- so OK
  # on a transient prompt delivers and closes it, and on a pinned one delivers and leaves it
  # standing. SaveShortcutPromptWdgt overrides with its own three buttons and no leading divider.
  _addButtonsInto: (panel) ->
    panel.addLine()
    # "Close" rather than "Cancel" because nothing this prompt changed is undone -- that would be
    # difficult with several prompts pinned down and changing the property concurrently.
    @dismissButton = new SimpleButtonWdgt target: @, action: "close", face: "Close"
    @okButton = new SimpleButtonWdgt target: @, action: "deliverValue", face: "OK", primary: true
    @_addButtonsRowInto panel, [@dismissButton, @okButton]

  # My buttons, in order, left to right, as the last row of my rows panel (PromptButtonsRowWdgt
  # lays them out right-aligned and widens me to fit them).
  _addButtonsRowInto: (panel, buttons) ->
    @buttonsRow = new PromptButtonsRowWdgt buttons
    panel._addNoSettle @buttonsRow

  # The OK adapter: a prompt delivers ONE argument — the value composed in its
  # editor — to the caller's callback verb on the target, the same one-value
  # convention a wire delivers by (`consumer[action] value`). Delivery is the
  # whole job: closing belongs to the pop-up teardown (a transient prompt dies on
  # the click, or on the Enter that presses OK: accept; a pinned one stays and can deliver again).
  deliverValue: ->
    @target[@callback].call @target, @_promptValue()

  # ENTER PRESSES MY OK. My field holds one line (a StringWdgt, whose enterKeyAccepts is true), so the
  # caret ends its edit on Enter or Shift+Enter by escalating "accept" up its chain to me, the first
  # there that answers it, `how` naming the key (CaretWdgt.accept); a text of several lines (a TextWdgt)
  # inserts its newline instead and accepts nothing. A key presses OK exactly as a click on it does
  # (ButtonWdgt.activated: an unpinned pop-up I sit in marked for closure, then OK's action), and what
  # that press marked closes at once (WorldWdgt.closePopUpsMarkedForClosure): a click's marks close in
  # the pointer's own cleanup, which a key has none of, so a transient prompt would stand until the next
  # click. Pinned, I deliver and stay, as at a click on my OK. An edit ended by acting ELSEWHERE escalates
  # "accept" too, `how` undefined (a click away from my field): that presses nothing.
  accept: (how) ->
    return unless how in ["Enter", "Shift+Enter"]
    @okButton.activated()
    world.closePopUpsMarkedForClosure()
    return

  # What my editor currently holds. The text-bearing prompts deliver the field's
  # string (value-consuming setters parse/clamp their own property's type);
  # ColorPromptWdgt overrides to deliver the picker's Color.
  _promptValue: ->
    @tempPromptEntryField.getValue()
