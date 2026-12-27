# THE CREATOR OF A PRODUCT: a toolbar tool whose click places its product and whose drag carries one
# (CreatorWdgt). Which product is DATA: I hold the table my product is a row of and its name in it, and
# everything that tells me from another creator is read off that row (ProductCatalog says what a row
# holds): my face (or none: then the cell I stand in shows my product itself and I lie over it), my hover words,
# what I make and at what size, and whether what I make is a toolbar
# in a window of its own, which a click opens on the desktop.
#   I hold my TABLE and not only the name because the table is a class in the part of what my product
# is made of: it cannot be in the page without that part, so I cannot stand where my product cannot be
# made, and a file that saved me names the table by class and brings its part in before I land.

class CreatorButtonWdgt extends CreatorWdgt

  actionableAsThumbnail: true

  # MY FACE IS A PICTURE that fills its box, so the tool cell I stand in -- whose whole square is my
  # target -- names the side it is drawn at (GlassBoxBottomWdgt._reLayoutSelf, the mark box). A
  # creator whose face is a glyph drawn for the whole cell carries its own white space and says false
  # (its row's faceFillsTheCell).
  drawsFaceInToolMarkBox: true

  # THE SIDE MY PICTURE IS DRAWN AT inside my box, read by my icon appearance
  # (IconAppearance.calculateRectangleOfIcon, SizeAwareIconAppearance): the tool cell I stand in
  # writes it as it seats me, my box staying the cell's whole target; unset, my picture fills my box.
  glyphSize: undefined

  # MY PRODUCT: the table it is a row of (a class: AuthoringProducts, PlotProducts, MapProducts) and
  # its name there
  productTable: undefined
  productName: undefined

  # Editor CHROME (Frame-model plan §5.D D2a): a creator button acts on the
  # editor focus (smart-place into the focused content), so its press must not
  # steal the focus pointer nor end the ongoing edit. Ancestry-honored at
  # ActivePointerWdgt's focus-set sites + caret-survival policy — the one
  # capability, for a creator standing outside a toolbar.
  excludedFromEditorFocusTracking: ->
    true

  # my hover words are my product's name unless my row says others; my face, where my row has one, is set after super
  constructor: (@productTable, @productName) ->
    super()
    row = @_row()
    @toolTipMessage = row.toolTip ? @productName
    @drawsFaceInToolMarkBox = false if row.faceFillsTheCell
    @appearance = @createAppearance()

  # my row's face, in the toolbar's glyph ink; none where my row states none: I then paint nothing, as a lid
  createAppearance: ->
    Face = @_row().face
    new Face @, WorldWdgt.theme.toolbarGlyph  if Face?

  # A PICTURE OF MY PRODUCT FOR THE CELL I STAND IN, where my row states no face: the product itself, made as my
  # click makes it. The tool panel that seats me shows it as my cell's tool and lays me over it as the cell's LID
  # (ToolPanelWdgt._addNoSettle asks, through ?()): the cell's whole square is then my target, and what the
  # person sees in it is what a click or a drag gives. Undefined where my row has a face: I am then the cell's
  # tool myself.
  pictureForMyCell: ->
    @_createWidgetToBeHandled()  unless @_row().face?

  # stated, not derived: one class makes every product, so my class's name says nothing of mine
  colloquialName: ->
    @productName + " creator button"

  _row: ->
    ProductCatalog.rowOf @productTable, @productName

  # what a click on me places and a drag out of me carries (CreatorWdgt): my product, made afresh
  _createWidgetToBeHandled: ->
    ProductCatalog.make @productTable, @productName

  # A TOOLBAR IN A WINDOW OF ITS OWN OPENS ON THE DESKTOP, beside me, whichever window the toolbar I
  # stand in works for and whatever windows are open: a toolbar is no content for a document. Nothing
  # hears of it as a widget made on a surface, and it is not made the editor focus: it is a tool, and
  # the person's work stays where it was. Any other product is placed as every creator places
  # (CreatorWdgt.activated).
  activated: (ignored, ignored2, ignored3, ignored4, ignored5, ignored6, ignored7, partOfDoubleClick) ->
    unless @_row().opensOnTheDesktop
      return super
    return if partOfDoubleClick
    @_standBesideMeOnTheDesktop @_createWidgetToBeHandled()
