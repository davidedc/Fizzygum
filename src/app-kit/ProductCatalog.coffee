# ProductCatalog -- THE ONE READER OF THE PRODUCT TABLES. A PRODUCT is a thing a person takes out of a toolbar
# ready-made: a text box, a link, a plot in its window, a map, a kind of window, a toolbar in a window of its own.
# What each one is stands in ONE row of a table: the face its creator shows, what makes it, the size it comes at.
# A creator reads its row through me (CreatorButtonWdgt), and a toolbar lists its creators by product name through
# me (ToolbarWdgt._creatorsOf).
#
# ⚠⚠ A TABLE LIVES IN THE PART OF WHAT ITS ROWS MAKE, which is why there are three (AuthoringProducts, PlotProducts,
# MapProducts) and not one. A creator has no seam to wait at: a click places its product and a drag carries it within
# the one task (CreatorWdgt.activated, grabbedWidgetSwitcheroo), so by the time a creator stands, the classes its row
# names must be in the page. A row names them bare -- its face, and whatever its recipe builds -- so it can stand
# only where they do: a plot's row with the plots, a map's with the maps. A table that is in the page therefore
# proves its part is, and a creator, which holds its table, proves its product can be made (a saved creator names
# its table by class, so the file that holds one brings that part in before it lands).
#   I am the one place that knows which tables there are. Each is asked for behind its own existence test, so a
# product of a part that is absent, or not fetched yet, is simply not on offer (tableOffering), and a toolbar's
# list keeps its order without it. A product's NAME is its key across all the tables: tableOffering answers the
# first table that has it, so no two tables offer one name.
#
# A ROW is a plain object, and its key in its table is the product's NAME:
#   face               the IconAppearance class of its creator's face, drawn in the toolbar's glyph ink
#                      none: its creator shows the PRODUCT ITSELF in its cell and lies over it (a piece of art)
#   make               a function answering the product, fresh and in no world yet
#   extent             the size it comes at (a Point); none: the size it makes itself at
#   toolTip            its creator's hover words, where they are not the product's name
#   opensOnTheDesktop  true for a toolbar in a window of its own: a click on its creator stands it on the desktop
#                      beside the creator, whichever window the creator's toolbar works for
#   faceFillsTheCell   true where the face is a glyph drawn for the whole tool cell, with its own white space,
#                      and not a picture for the cell's mark box
#
# ⚠ A row is written on ONE LINE, and `rows` is a method (AppCatalog.entries says why: the meta-system compiles
# each member's body alone, and a continuation line or a field starting on the next line does not survive that).

class ProductCatalog

  # THE TABLES THAT ARE IN THE PAGE, in the order a product is looked for
  @tables: ->
    tables = []
    tables.push AuthoringProducts if AuthoringProducts?
    tables.push PlotProducts if PlotProducts?
    tables.push MapProducts if MapProducts?
    tables

  # THE TABLE THAT OFFERS A PRODUCT, by its name; undefined: none in the page does
  @tableOffering: (productName) ->
    for table in @tables()
      return table if @rowOf(table, productName)?
    undefined

  # A PRODUCT'S ROW in its table; undefined when the table has none by that name (an own row only: a name is data,
  # and `constructor` is no product)
  @rowOf: (table, productName) ->
    rows = table.rows()
    if Object::hasOwnProperty.call(rows, productName) then rows[productName] else undefined

  # THE PRODUCT, MADE: what its row's recipe answers, at its row's size
  @make: (table, productName) ->
    row = @rowOf table, productName
    product = row.make()
    product._applyExtent row.extent if row.extent?
    product
