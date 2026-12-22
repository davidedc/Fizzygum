# A FLOOD OF A PICTURE: the region a fill takes in `picture`, an ImageData of an area of a surface's grid at the pixel
# ratio (what a surface hands its marks to read, pictureForMarks), whose top left lies at a grid pixel I am told -- the
# pixels joined to the SEED, the picture's pixel where the grid pixel pressed begins (pixelOf, counted from the
# picture's top left), side by side and above and below, never corner to corner, so a line 1 pixel wide, whose steps
# meet at their corners, holds it; each of them within `tolerance` of the seed pixel in every channel (red, green, blue
# and alpha), each channel judged apart and always against the SEED, never against the neighbour a pixel is reached
# through. Read and flooded in the picture's own pixels, so at a pixel ratio of 2, where a grid pixel is four of them,
# a thin line holds it just the same. The region is kept as its RUNS, one flat list of numbers, three for each run --
# its row, its first column, its last -- in the surface's picture pixels (the surface's whole grid at the pixel ratio,
# counted from its top left), found by a scanline flood: each run of pixels the flood takes is taken whole, from its
# first pixel to its last (_runThrough), and the rows above and below it are searched within its own columns only
# (_searchRow); every pixel is taken at most once. A flood begun off the picture takes nothing. I also say which
# sides of my picture my region reaches (sidesReached): a region that reaches no side of its picture save the
# surface's own edges is the whole region the surface's whole picture would give.
#   About a picture alone, never about who reads it: a mark's fill floods the pictures of the boxes it reads of its
# surface (MarkWdgt._floodGrowingFrom) and lays the runs through its own funnel, at a scale where it lays them again
# (gridBox, layOn: the one box and the one laying of runs, a flood's own and a kept fill's alike). A flood is made,
# read and dropped within one fill: nothing keeps one, and a mark keeps its runs.

class PictureFlood

  # THE PICTURE FLOODED (an ImageData of an area of a grid at the pixel ratio)
  _picture: undefined
  # WHERE MY PICTURE'S TOP LEFT LIES among the surface's picture pixels, across and down: the grid pixel I am told
  # times the pixel ratio, what each of my runs is shifted by
  _offsetX: 0
  _offsetY: 0
  # HOW FAR a pixel may lie from the seed in each channel, judged apart, and still be taken
  _tolerance: 0
  # THE SEED'S COLOUR, its four channels as the picture holds them
  _seedColour: undefined
  # THE PICTURE'S PIXELS TAKEN, one byte each along the rows from the top left, 1 once taken
  _taken: undefined
  # THE PIXELS STILL TO VISIT, an x and a y in turn: the first pixel of each stretch a row's search found
  # (_searchRow), whose whole run a visit takes (_runThrough)
  _toVisit: undefined
  # MY REGION'S RUNS, three numbers each -- row, first, last -- in the surface's picture pixels, in the order they
  # were taken
  _runs: undefined
  # THE SIDES OF MY PICTURE MY REGION REACHES ({left, top, right, bottom}, each true where a run lies along it)
  _sidesReached: undefined

  # THE PIXEL OF `picture` WHERE THE GRID PIXEL `at` BEGINS -- its top left, the grid pixel times the pixel ratio,
  # floored -- as a Point, or undefined where that lies off the picture. `picture` is anything with a width and a
  # height in its own pixels, a grid at the pixel ratio counted from the picture's top left: a mark's picture of an
  # area of its surface (an ImageData) or a drawing's painting (a canvas). Where a grid pixel stands in a picture for
  # the readers that ask here: a flood's seed (constructor, `at` counted from its picture's top left), and whether a
  # drawing's read of one pixel lies on its painting (StretchableCanvasWdgt.paintingColorAt). The same floor is also
  # taken by reads that compute it themselves: that read's own (BackBuffer.pixelColorAt), a drawing's whole read
  # (StretchableCanvasWdgt.drawingPixels) and its cut of a box of grid pixels (StretchableCanvasWdgt._paintingAreaOf).
  @pixelOf: (picture, at) ->
    x = Math.floor at.x * ceilPixelRatio
    y = Math.floor at.y * ceilPixelRatio
    new Point x, y  if 0 <= x < picture.width and 0 <= y < picture.height

  # THE GRID PIXELS `runs` COVER (a region's runs, three numbers each, in a surface's picture pixels), laid at `scale`
  # (a Point, each way: layOn's): the box of the device pixels their rectangles cover, in grid pixels (device pixels
  # over the pixel ratio), its edges rounded outward -- the box a fill tells the funnel it lays on, so the step that
  # keeps it keeps exactly that. A run whose rectangle has no width or no height at `scale` covers nothing.
  @gridBox: (runs, scale) ->
    left = top = Infinity
    right = bottom = 0
    for index in [0...runs.length] by 3
      [runLeft, runTop, runRight, runBottom] = PictureFlood._runAt runs, index, scale
      continue unless runRight > runLeft and runBottom > runTop
      left = Math.min left, runLeft
      right = Math.max right, runRight
      top = Math.min top, runTop
      bottom = Math.max bottom, runBottom
    new Rectangle Math.floor(left / ceilPixelRatio), Math.floor(top / ceilPixelRatio),
      Math.ceil(right / ceilPixelRatio), Math.ceil(bottom / ceilPixelRatio)

  # LAY `ink` OVER `runs` (a region's runs, three numbers each, in a surface's picture pixels) on `context`, a context
  # framed in the grid pixels of that surface (a funnel's: a mark's raster, MarkWdgt._layingContext), at `scale` (a
  # Point, each way): each run one fillRect in device pixels -- the context's frame divided by the pixel ratio for
  # them, and put back after -- from its row's and its columns' edges carried by `scale` and taken at the nearest
  # device pixel (_runAt), drawn only where it has width and height. At 1 and 1 each run lands on whole pixels of the
  # picture it was read from; carried, the rows and the columns of runs side by side stay side by side, so a
  # translucent ink composites over the region once at any scale. The one laying of runs: a fill's own flood
  # (MarkWdgt.fillAt), and its kept runs as its stroke is laid again.
  @layOn: (context, runs, ink, scale) ->
    context.save()
    context.scale 1 / ceilPixelRatio, 1 / ceilPixelRatio
    context.fillStyle = ink.toString()
    for index in [0...runs.length] by 3
      [left, top, right, bottom] = PictureFlood._runAt runs, index, scale
      context.fillRect left, top, right - left, bottom - top  if right > left and bottom > top
    context.restore()
    return

  # THE RECTANGLE OF THE RUN at `index` of `runs`, in device pixels, at `scale`: [left, top, right, bottom], each
  # edge of its row and of its columns carried by `scale` and rounded to the nearest -- the top round(row times the
  # scale down), the bottom round(the next row times it), likewise across -- so neighbouring rows and runs meet
  # edge to edge, never overlapping
  @_runAt: (runs, index, scale) ->
    row = runs[index]
    [Math.round(runs[index + 1] * scale.x), Math.round(row * scale.y),
      Math.round((runs[index + 2] + 1) * scale.x), Math.round((row + 1) * scale.y)]

  #: initialization

  # THE FLOOD OF `picture` FROM THE GRID PIXEL `at`, within `tolerance`, taken whole as I am made, my picture's top
  # left lying at the grid pixel `origin` (a Point of whole grid pixels, both `at` and `origin` counted from the
  # surface's top left): from the picture's pixel where `at` begins (pixelOf, `at` counted from `origin`), and none
  # where that lies off the picture
  constructor: (picture, at, tolerance, origin) ->
    @_picture = picture
    @_tolerance = tolerance
    @_offsetX = origin.x * ceilPixelRatio
    @_offsetY = origin.y * ceilPixelRatio
    @_runs = []
    @_sidesReached = {left: false, top: false, right: false, bottom: false}
    seed = PictureFlood.pixelOf picture, at.subtract origin
    @_floodFrom seed  if seed?

  #: the region

  # MY REGION'S RUNS: one flat list of numbers, three for each run -- row, first, last -- in the surface's picture
  # pixels; what a fill lays (layOn) and keeps. Empty where I take no pixel: begun off the picture, or within a
  # tolerance below 0, which not even the seed meets, and a fill whose flood takes none lays nothing
  runs: ->
    @_runs

  # THE SIDES OF MY PICTURE MY REGION REACHES, {left, top, right, bottom}, each true where one of my runs lies along
  # it: where a side my region reaches is not the surface's own edge, the region may go on past my picture
  sidesReached: ->
    @_sidesReached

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
  # taken, kept as a run of my region in the surface's picture pixels, the sides of my picture it lies along noted,
  # and the rows above and below it searched along its columns
  _runThrough: (x, y) ->
    width = @_picture.width
    return unless @_takes y * width + x
    first = x
    first-- while first > 0 and @_takes y * width + first - 1
    last = x
    last++ while last < width - 1 and @_takes y * width + last + 1
    @_taken.fill 1, y * width + first, y * width + last + 1
    @_runs.push y + @_offsetY, first + @_offsetX, last + @_offsetX
    @_sidesReached.left = true  if first is 0
    @_sidesReached.right = true  if last is width - 1
    @_sidesReached.top = true  if y is 0
    @_sidesReached.bottom = true  if y is @_picture.height - 1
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
