# MapProducts -- the product table of the maps part: the two maps, in the grey a map comes in. What a row is, and
# why this table stands in this part: ProductCatalog, the tables' one reader.

class MapProducts

  # ONE LINE PER ROW, no blank line and no comment inside the object (ProductCatalog)
  @rows: ->
    "world map": {face: LittleWorldIconAppearance, extent: (new Point 240, 125), make: (-> new SimpleWorldMapIconWdgt Color.create 183, 183, 183)}
    "USA map": {face: LittleUSAIconAppearance, extent: (new Point 230, 145), make: (-> new SimpleUSAMapIconWdgt Color.create 183, 183, 183)}
