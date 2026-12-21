# A FLOOD OF A PICTURE: the region a fill takes in `picture`, an ImageData of a surface's grid at the pixel ratio (what
# a surface hands its marks to read, pictureForMarks: a drawing's painting) -- the pixels joined to the SEED, the
# picture's pixel where the grid pixel pressed begins (pixelOf), side by side and above and below, never corner to
# corner, so a line 1 pixel wide, whose steps meet at their corners, holds it; each of them within `tolerance` of the
# seed pixel in every channel (red, green, blue and alpha), each channel judged apart and always against the SEED,
# never against the neighbour a pixel is reached through. Read and flooded in the picture's own pixels, so at a pixel
# ratio of 2, where a grid pixel is four of them, a thin line holds it just the same. The region is kept as its RUNS,
# each [row, first, last] in the picture's pixels, found by a scanline flood: each run of pixels the flood takes is
# taken whole, from its first pixel to its last (_runThrough), and the rows above and below it are searched within
# its own columns only (_searchRow); every pixel is taken at most once. A flood begun off the picture takes nothing.
#   About a picture alone, never about who reads it: a mark's fill floods the picture its surface handed its stroke
# and lays the runs through its own funnel (MarkWdgt.fillAt). A flood is made, read and dropped within one fill:
# nothing keeps one.

class PictureFlood

  # THE PICTURE FLOODED (an ImageData of a grid at the pixel ratio)
  _picture: undefined
  # HOW FAR a pixel may lie from the seed in each channel, judged apart, and still be taken
  _tolerance: 0
  # THE SEED'S COLOUR, its four channels as the picture holds them
  _seedColour: undefined
  # THE PICTURE'S PIXELS TAKEN, one byte each along the rows from the top left, 1 once taken
  _taken: undefined
  # THE PIXELS STILL TO VISIT, an x and a y in turn: the first pixel of each stretch a row's search found
  # (_searchRow), whose whole run a visit takes (_runThrough)
  _toVisit: undefined
  # MY REGION'S RUNS, each [row, first, last] in the picture's pixels, in the order they were taken
  _runs: undefined

  # THE PIXEL OF `picture` WHERE THE GRID PIXEL `at` BEGINS -- its top left, the grid pixel times the pixel ratio,
  # floored -- as a Point, or undefined where that lies off the picture. `picture` is anything with a width and a
  # height in its own pixels, a grid at the pixel ratio: a mark's picture of its surface (an ImageData) or a drawing's
  # painting (a canvas). Where a grid pixel stands in a picture for the readers that ask here: a flood's seed
  # (constructor), the pixel a mark's picker reads in the picture its open stroke keeps (MarkWdgt.pixelAt), and
  # whether a drawing's read of one pixel lies on its painting (StretchableCanvasWdgt.paintingColorAt). The same
  # floor is also taken by reads that compute it themselves: that read's own (BackBuffer.pixelColorAt), a drawing's
  # whole read (StretchableCanvasWdgt.drawingPixels) and its cut of a box of grid pixels
  # (StretchableCanvasWdgt._paintingAreaOf).
  @pixelOf: (picture, at) ->
    x = Math.floor at.x * ceilPixelRatio
    y = Math.floor at.y * ceilPixelRatio
    new Point x, y  if 0 <= x < picture.width and 0 <= y < picture.height

  #: initialization

  # THE FLOOD OF `picture` FROM THE GRID PIXEL `at`, within `tolerance`, taken whole as I am made: from the picture's
  # pixel where `at` begins (pixelOf), and none where that lies off the picture
  constructor: (picture, at, tolerance) ->
    @_picture = picture
    @_tolerance = tolerance
    @_runs = []
    seed = PictureFlood.pixelOf picture, at
    @_floodFrom seed  if seed?

  #: the region

  # DO I TAKE NO PIXEL: begun off the picture, or within a tolerance below 0, which not even the seed meets. A fill
  # whose flood takes none lays nothing
  takesNothing: ->
    @_runs.length is 0

  # THE GRID PIXELS MY RUNS COVER: their box, in grid pixels (the picture's own over the pixel ratio), its edges
  # rounded outward -- the box a fill tells the funnel it lays on, so the step that keeps it keeps exactly that
  gridBox: ->
    left = top = Infinity
    right = bottom = 0
    for [row, first, last] in @_runs
      left = Math.min left, first
      right = Math.max right, last + 1
      top = Math.min top, row
      bottom = Math.max bottom, row + 1
    new Rectangle Math.floor(left / ceilPixelRatio), Math.floor(top / ceilPixelRatio), Math.ceil(right / ceilPixelRatio), Math.ceil(bottom / ceilPixelRatio)

  # LAY `ink` OVER MY RUNS on `context`, a context framed in the grid pixels of the surface my picture is of (a
  # funnel's: a mark's raster, MarkWdgt._layingContext): each run one fillRect in the picture's own pixels -- the
  # context's frame divided by the pixel ratio for them, and put back after -- so the runs land on whole pixels of the
  # picture, and a translucent ink composites over the region once
  layOn: (context, ink) ->
    context.save()
    context.scale 1 / ceilPixelRatio, 1 / ceilPixelRatio
    context.fillStyle = ink.toString()
    context.fillRect first, row, last - first + 1, 1 for [row, first, last] in @_runs
    context.restore()
    return

  #: flooding

  # FLOOD FROM `seed`, a pixel of my picture: its colour kept as what every pixel is judged against, then each pixel
  # put to visit taken with its whole run (_runThrough), until none is left to visit
  _floodFrom: (seed) ->
    bytes = @_picture.data
    start = (seed.y * @_picture.width + seed.x) * 4
    @_seedColour = [bytes[start], bytes[start + 1], bytes[start + 2], bytes[start + 3]]
    @_taken = new Uint8Array @_picture.width * @_picture.height
    @_toVisit = [seed.x, seed.y]
    while @_toVisit.length > 0
      y = @_toVisit.pop()
      x = @_toVisit.pop()
      @_runThrough x, y
    return

  # THE RUN THROUGH the pixel `x`, `y`, if I take that pixel: stretched left and right while I take each next one,
  # taken, kept as a run of my region, and the rows above and below it searched along its columns
  _runThrough: (x, y) ->
    width = @_picture.width
    return unless @_takes y * width + x
    first = x
    first-- while first > 0 and @_takes y * width + first - 1
    last = x
    last++ while last < width - 1 and @_takes y * width + last + 1
    @_taken.fill 1, y * width + first, y * width + last + 1
    @_runs.push [y, first, last]
    @_searchRow y - 1, first, last  if y > 0
    @_searchRow y + 1, first, last  if y < @_picture.height - 1
    return

  # SEARCH ROW `y` from column `first` to `last` for the stretches I take there: the first pixel of each is put to
  # visit, and visiting it takes its whole run (_runThrough)
  _searchRow: (y, first, last) ->
    inAStretch = false
    for x in [first..last]
      takes = @_takes y * @_picture.width + x
      @_toVisit.push x, y  if takes and not inAStretch
      inAStretch = takes
    return

  # DO I TAKE my picture's pixel number `index` (counted along the rows from the top left): not taken yet, and within
  # my tolerance of the seed's colour in each of its four channels
  _takes: (index) ->
    return false if @_taken[index] is 1
    bytes = @_picture.data
    byte = index * 4
    seed = @_seedColour
    tolerance = @_tolerance
    Math.abs(bytes[byte] - seed[0]) <= tolerance and Math.abs(bytes[byte + 1] - seed[1]) <= tolerance and
      Math.abs(bytes[byte + 2] - seed[2]) <= tolerance and Math.abs(bytes[byte + 3] - seed[3]) <= tolerance
