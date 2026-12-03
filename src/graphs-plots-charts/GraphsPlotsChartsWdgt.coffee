class GraphsPlotsChartsWdgt extends RatioLockedWdgt

  drawOnlyPartOfBoundingRect: false
  graphNumber: 1

  #: initialization

  constructor: (@drawOnlyPartOfBoundingRect)->
    super()
    @appearance = new GraphsPlotsChartsAppearance @
    @_applyExtent new Point 200, 200
    world.steppingWdgts.add @

  #: lifecycle

  # true while a SystemTest replays (aTestIsPlaying) -- animated widgets must then render a FIXED,
  # deterministic frame (mirrors AnalogClockAppearance._calculateHandsAngles, which pins
  # @dateLastTicked to a fixed date under the same condition).
  _animationFrozenForDeterministicReplay: ->
    aTestIsPlaying()

  # The example plots animate by advancing @graphNumber each step (each concrete plot's
  # drawPlot tail draws its sample data from a SeededRandom seeded with @graphNumber). Freeze
  # that advance under replay so the plot renders a fixed frame. Subclasses that animate
  # differently (Example3DPlotWdgt, via @currentAngle) override step() but reuse the guard above.
  # (@graphNumber is declared on this base; each concrete plot supplies only its own @fps and
  # drawPlot — the PUBLIC drawing tail
  # GraphsPlotsChartsAppearance dispatches to — the shared ctor adds them to steppingWdgts.)
  step: ->
    @graphNumber++ unless @_animationFrozenForDeterministicReplay()
    @_changed()


  #: plot data

  # Standard Normal variate using Box-Muller transform, from two numbers `random` draws (a
  # SeededRandom: the plot's own, made as its drawPlot starts, so a frame draws the same data again)
  # see https://stackoverflow.com/a/36481059
  seeded_randn_bm: (random) ->
    u = 0
    v = 0
    while u == 0
      u = random.next()
    #Converting [0,1) to (0,1)
    while v == 0
      v = random.next()
    return Math.sqrt(-2.0 * Math.log(u)) * Math.cos(2.0 * Math.PI * v)

  #: drawing

  simpleShadow: (context, appliedShadow) ->

    height = @height()
    width = @width()

    if appliedShadow?
      context.globalAlpha = appliedShadow.alpha * @alpha
      # shadow-pass paint contract (Widget.coffee "How the shadow painting works"):
      # the plot box's shadow is BLACK, like every other caster's
      context.fillStyle = WorldWdgt.theme.shadowColor.toString()
      context.fillRect 0, 0, width, height
      # let's avoid paint 3d stuff twice because
      # of the shadow
  
  # My BOX, the 1 px line round my area, in the theme's plotFrameStroke: along my top and my right
  # when I stand in a plot with axes, whose axes run along the other two (drawOnlyPartOfBoundingRect),
  # all round otherwise. Stroked inset half a pixel, the house crisp spelling, so each side is exactly
  # my outermost row or column of pixels at every dpr; the top stops where the right side starts, so
  # no pixel is stroked twice. The normal pass only: the shadow pass fills my silhouette instead.
  drawBoundingBox: (context) ->

    height = @height()
    width = @width()

    context.strokeStyle = WorldWdgt.theme.plotFrameStroke.toString()
    context.lineWidth = 1
    if @drawOnlyPartOfBoundingRect
      context.beginPath()
      context.moveTo 0, 0.5
      context.lineTo width - 1, 0.5
      context.moveTo width - 0.5, 0
      context.lineTo width - 0.5, height
      context.stroke()
    else
      context.strokeRect 0.5, 0.5, width - 1, height - 1
