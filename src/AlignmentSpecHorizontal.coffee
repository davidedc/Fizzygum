# AlignmentSpecHorizontal


class AlignmentSpecHorizontal
  @LEFT: 0
  @CENTER: 1
  @RIGHT: 2

  # Is `name` the name of one of my alignments, LEFT, CENTER or RIGHT -- the name a stored alignment is kept
  # by (a sheet cell's format.align, read back as AlignmentSpecHorizontal[name])? An enumerable own number of
  # mine: my constants, and nothing the language or the meta-system keeps on a class (its length, its name,
  # its meta-object).
  @isAlignmentName: (name) ->
    Object.prototype.propertyIsEnumerable.call(@, name) and typeof @[name] is "number"
