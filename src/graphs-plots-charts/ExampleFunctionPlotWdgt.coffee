class ExampleFunctionPlotWdgt extends GraphsPlotsChartsWdgt

  fps: 2

  #: printing

  colloquialName: ->
    "function plot"


  #: drawing

  # The paint scaffold is GraphsPlotsChartsAppearance, inherited via
  # GraphsPlotsChartsWdgt (the whole plot family shares it); this class
  # supplies only its drawPlot tail below.


  # step() (advance @graphNumber, frozen under SystemTest replay) is inherited from GraphsPlotsChartsWdgt.

  drawPlot: (context, appliedShadow) ->

    random = new SeededRandom @graphNumber
    circleRadius = 5
    height = @height()
    width = @width()

    if appliedShadow?
      @simpleShadow context, appliedShadow
      return

    context.fillStyle = WorldWdgt.theme.plotBackgroundFill.toString()
    context.fillRect 0, 0, width, height

    availableHeight = height - 2 * circleRadius
    availableWidth = width - 2 * circleRadius

    context.globalAlpha = (if appliedShadow? then appliedShadow.alpha else 1) * @alpha

    context.fillStyle = '#325FA2'
    angle = random.next()
    for xPos in [0..width]
      i = xPos/width * 1000
      heightPerc = 0.5 + Math.sin(10*angle+i/(300*(angle+0.01)))/3 - i/(5000+50000*angle)
      context.fillRect xPos, availableHeight * heightPerc, 2,2

    @drawBoundingBox context
