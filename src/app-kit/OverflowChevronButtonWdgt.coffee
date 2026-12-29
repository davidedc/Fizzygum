# The trailing piece of a toolbar strip that has more tools than it can show: it pops the
# REMAINDER as a menu (the macOS / tablet toolbar convention). One leaf of the shared icon-button
# family -- a toolThumbnailSize target drawing a chevron inset in it (ruling G3) -- built and
# retired by ToolPanelWdgt's own arrange, so it exists exactly while some tool is hidden and a
# strip that shows everything carries no chevron at all.
#
# I LOOK LIKE A TOOL in its cell (OverflowChevronAppearance): a plate in the tool cell's fill for my
# state -- none at rest, hovered, pressed -- under the drawn » at the glyph size my strip names
# (ToolPanelWdgt writes my glyphSize as it places me), in the toolbarGlyph ink in every state. The
# icon button's state inks (IconButtonWdgt._fillForMyState) never reach my glyph: my appearance
# inks it with its own colour, and reads my state off the hand as it paints, so I hold no colour.
#
# The remainder menu is DERIVED at pop time from the tools currently hidden -- each row's name and
# picture -- and it is a transient pop-up: there is no wiring keeping its rows in step with the
# strip, because a strip that re-arranges under an open menu dismisses that menu as it dismisses
# any other transient. One widget, one staleness signal. Pinned, it is a palette of the tools it
# was popped with: each row still names a tool and acts on the tool's cell, wherever the strip now
# shows it. What a row SHOWS of its tool's state is a VIEW, though, never a picture: its tick
# reflects the tool's cell (GlassBoxBottomWdgt.holdsActiveTool), which hears every move of that
# state and announces it, so a pinned copy ticks the tool that is active now.

class OverflowChevronButtonWdgt extends IconButtonWdgt

  toolTipMessage: "more tools"

  createAppearance: -> new OverflowChevronAppearance @, WorldWdgt.theme.toolbarGlyph

  # MY FACE IS A PICTURE (Widget.isPointerTargetAt, AM-I-A-PICTURE): the empty face every icon
  # button carries covers my whole box, so it would catch a press in my plate's corner notches.
  # Nothing in it is a pointer target: the press, the release and the click are mine, and where I
  # catch the pointer is my plate's shape.
  _showsChildAsAPicture: (child) ->
    child is @faceWidget

  # I wear a tool cell's look, so a press or a hover on me lights it as it lights a cell
  # (GlassBoxBottomWdgt.fillForToolState, which asks this of the widget whose state it shows): on my
  # own plate, since I stand in no cell.
  lightsAToolCell: ->
    true

  actOnClick: ->
    # the strip owns the answer to "what is behind me" -- capability via ?(), so a chevron that
    # somehow sits outside a tool panel simply has nothing to offer.
    hiddenCells = @parent?.cellsBehindTheOverflowChevron?() ? []
    return if hiddenCells.length is 0
    menu = new MenuWdgt @, target: @, title: "more tools"
    for cell in hiddenCells
      tool = cell.glassBoxItem?() ? cell
      # The row names its tool as a pointer resting on its cell is told: by the hover words of the cell's
      # LID where it wears one with words (a piece of art's is its product's creator, whose words are the
      # product's name: "heart"; a person's own widget's say which widget it is, ToolPanelWdgt._cellFor), else by the
      # tool's own word: the name it states as a tool in a panel (toolName: a toothpaste icon's
      # "toothpaste" -- a fact of its own, since it shows no tooltip), else the tooltip it shows, which
      # names it ("change font"), else its colloquial name -- capitalised as a row is ("Change font"); the
      # word itself reads as it does.
      label = CommandPanelWdgt.rowLabelOfValue (cell.lid?.toolTipMessage ? tool.toolName ? tool.toolTipMessage ? tool.colloquialName())
      # a tool that can be the ACTIVE one (isActiveTool: the armed paint tool, a text tool
      # mirroring the edited text) says so with its row's tick, as its cell does with its plate:
      # the row reflects the cell. A tool that is never active, or a cell that is no tool cell,
      # gives a row with no tick. A command's cell is one class for the commands that show a state and for those
      # that show none, so it says which its command is (showsAState).
      reflection = if tool.isActiveTool? and (tool.showsAState?() ? true) and cell.holdsActiveTool?
        MenuRowReflectionSpec.tickWhen cell, "holdsActiveTool", true, label
      # a tool that can have NOTHING TO ACT ON (hasSomethingToActOn, the capability its cell dims it by)
      # is refused while it has none, and its row says so as its cell does: disabled exactly while the
      # cell holds the tool with nothing to act on -- greyed, refusing the tap, the menu left open. The
      # row re-reads it whenever the cell announces, as it does its tick.
      enablement = if tool.hasSomethingToActOn? and cell.holdsToolWithNothingToActOn?
        MenuRowReflectionSpec.enabledWhile cell, "holdsToolWithNothingToActOn", false
      menu.addMenuItem label, @, "triggerToolFromMenu",
        arg1: cell
        icon: @_miniatureOf (cell.miniature ? tool)
        reflection: reflection
        enablement: enablement
    menu.popUpAtHand()

  # A ROW SHOWS WHAT ITS TOOL LOOKS LIKE: a picture of the tool at glyph size, beside the name.
  # The picture is taken HERE, at pop time, from the tool as it stands -- the same derive-at-pop
  # rule the rest of this menu follows, so a strip that re-arranges never leaves a stale portrait
  # behind; the menu is transient and goes with the strip.
  #   A widget of the person's own is pictured as its cell shows it: what is handed here is the frame that
  # shows it small (GlassBoxBottomWdgt.miniature).
  #   A COPY is photographed rather than the tool itself, because fitting it to the glyph box
  # means resizing it, and the tool on the strip must not move. A copy comes back a detached root
  # (Duplicator), so neither its resize nor its destruction reaches the strip. It exists for one
  # shot and is destroyed straight after: what the row keeps is a picture (InertIconHolderWdgt: pixels, or
  # for a face that types glyphs a live copy of the face's appearance, never the tool), which is also what keeps
  # the row's tap the ROW's -- a live tool held on a row would take the tap itself. The copy stands in
  # no cell, so the picture is taken in the plain toolbar glyph ink; a row of a dimmed tool greys it
  # as it greys its label, while the row is disabled (InertIconHolderWdgt._fillForMyState).
  #   A tool may leave out of its picture what a glyph box cannot show: the copy is asked to
  # prepareForMenuRowPicture before the shot (a speech bubble hides its words), and a tool that has
  # no such answer is pictured whole.
  #   An undefined icon is simply a label-only row (MenuItemWdgt), so a tool that cannot be copied
  # costs its row its picture (its copy's refusal, thrown by Widget.fullCopy, is said: Refusal.saidBy).
  _miniatureOf: (tool) ->
    # settling-call-sanctioned: fullCopy has no NoSettle core -- it self-settles only to file copied
    # referent figures to the shelf, which a toolbar tool contributes none of; a refused copy is told by
    # an inform (Refusal.saidBy). The picture settles too, sizing a copy that has children
    # (InertIconHolderWdgt._takePictureOf). I am reached ONLY
    # from actOnClick, an event-stream handler, so a settle here is legal and never mid-pass.
    toolCopy = Refusal.saidBy tool, => tool.fullCopy?()
    return undefined unless toolCopy?
    toolCopy.prepareForMenuRowPicture?()
    glyphBox = WorldWdgt.theme.menuRowGlyphSize
    icon = new InertIconHolderWdgt toolCopy, fitInto: new Point glyphBox, glyphBox
    toolCopy._fullDestroyNoSettle()
    icon

  # THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): dispatch fills the
  # leading slots with the menu item + the menu's subject, so the cell this row stands for rides
  # slot 3.
  #   ONE DISPATCH CONTRACT, no per-family case: a row does what a TAP on its grid cell does, and
  # a tap is an activated on whatever the cell puts under the pointer -- the LID over a
  # drag-out thumbnail, or the tool itself where it handles its own clicks. The cell answers
  # which; clicking the wrapped tool instead leaves every lid-covered tool inert, because such a
  # tool is there to be COPIED and carries no click at all. Capability via ?() throughout, so a
  # cell with nothing clickable in it is simply inert. A tool with nothing to act on never gets here:
  # its row is disabled and refuses the tap itself (MenuItemWdgt.activated), and the tool would
  # refuse it anyway, as it refuses a tap on its cell (CommandButtonWdgt.activated).
  triggerToolFromMenu: (ignored, ignored2, cell) ->
    (cell.thumbnailClickReceiver?() ? cell).activated?()
