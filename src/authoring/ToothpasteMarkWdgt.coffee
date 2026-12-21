# THE TOOTHPASTE: a tube of the ink along the stroke, lit from the upper left by a shine of the paper,
# laid a tube's width behind the tip
class ToothpasteMarkWdgt extends MarkWdgt

  #: the stroke

  # verbs: dot, dots, segment, previousPoint, strokeLength, strokePointAt, ink, paper, penSize, previewDot
  # Ward Cunningham's toothpaste, from Tektronix Smalltalk, after Ken Knowlton's dithered spheres: a
  # tube of the ink, lit from the upper left by a shine of the paper, which is laid a tube's width
  # behind the tip (_shineAlong), so the tube still coming never paints over it
  strokeBegan: (pos) -> @dot pos, @ink(), @penSize()

  strokeMoved: (pos) ->
    @segment @previousPoint(), pos, @ink(), @penSize()
    @_shineAlong @strokeLength(), @strokeLength() + @previousPoint().distanceTo(pos)

  # the shine still owed: the last tube's width of the stroke (a click's own sphere among them)
  strokeEnded: (pos) -> @_shineAlong @strokeLength(), @strokeLength() + @penSize()

  #: the hover

  hovered: (pos) -> @previewDot pos, @penSize()

  #: drawing

  # THE SHINE for the tip's run from `from` to `to` (strokeLength's measure): a shine at each whole
  # drawing pixel of the stroke a tube's width behind the tip (strokePointAt), from its start on, the
  # pixels of them all gathered and laid at once in the paper (dots), since the discs overlap all along
  _shineAlong: (from, to) ->
    # public-call-sanctioned: dots is a paint verb, the vocabulary a tool's hooks lay with, and it has no core
    # beside it: my shine is my hooks' own laying, gathered here so the discs that overlap all along the stroke
    # are laid once, through the one verb (and its funnel's one growth of my raster) a hook would call
    lag = @penSize()
    lit = []
    run = Math.max 0, Math.ceil from - lag
    while run <= to - lag
      @_shineAt @strokePointAt(run), lit
      run++
    @dots lit, @paper()

  # THE SHINE of the tube round `middle`, gathered into `lit`: each pixel of the nib there (the
  # round nib a dot lays) that the light reaches -- a disc half the tube across whose centre sits
  # up and left of the tube's, dithered by each pixel's own threshold (_speckle), so the shines
  # gathered all along the stroke agree where they overlap: a pixel is lit while its distance from
  # the light's centre is less than the disc's radius cut by its threshold. Measured at twice the
  # coordinates, in whole numbers, so every backend lays the same pixels.
  _shineAt: (middle, lit) ->
    size = @penSize()
    half = Math.floor size / 2
    left = Math.floor(middle.x) - half
    top = Math.floor(middle.y) - half
    centreX = 2 * Math.floor(middle.x) + size % 2
    centreY = 2 * Math.floor(middle.y) + size % 2
    light = Math.round size * 2 / 7
    for y in [top...top + size]
      for x in [left...left + size]
        acrossX = 2 * x + 1 - centreX
        acrossY = 2 * y + 1 - centreY
        continue unless acrossX * acrossX + acrossY * acrossY < size * size
        fromLightX = acrossX + light
        fromLightY = acrossY + light
        reach = 16 - @_speckle x, y
        if 256 * (fromLightX * fromLightX + fromLightY * fromLightY) < size * size * reach * reach
          lit.push new Point x, y
    return

  # A PIXEL'S OWN THRESHOLD, 0 to 15: a hash of its place, so every shine reads the same at it
  _speckle: (x, y) ->
    h = Math.imul(x, 374761393) + Math.imul(y, 668265263)
    h = Math.imul h ^ (h >>> 13), 1274126177
    (h ^ (h >>> 16)) & 15

  # my pen's pixels at the size steps 1, 2 and 3 (User.DRAWING_SIZE_STEPS)
  sizes: [10, 18, 30]
