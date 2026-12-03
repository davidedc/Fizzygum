class ExampleScatterPlotWdgt extends GraphsPlotsChartsWdgt

  fps: 1

  #: printing

  colloquialName: ->
    "scatter plot"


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

    context.globalAlpha = @alpha

    context.lineWidth = 1

    context.beginPath()
    for i in [0...100]
      widthPerc = 0.4 + @seeded_randn_bm(random) / 10
      heightPerc = 0.4 + @seeded_randn_bm(random) / 10

      context.moveTo Math.round(2 * circleRadius + availableWidth * widthPerc),Math.round(circleRadius + availableHeight * heightPerc)
      context.arc Math.round(circleRadius + availableWidth * widthPerc),Math.round(circleRadius + availableHeight * heightPerc),circleRadius,0,2*Math.PI
    context.strokeStyle = '#325FA2'
    context.stroke()

    context.beginPath()
    for i in [0...100]
      widthPerc = 0.6 + @seeded_randn_bm(random) / 10
      heightPerc = 0.6 + @seeded_randn_bm(random) / 10

      context.moveTo Math.round(2 * circleRadius + availableWidth * widthPerc),Math.round(circleRadius + availableHeight * heightPerc)
      context.arc Math.round(circleRadius + availableWidth * widthPerc),Math.round(circleRadius + availableHeight * heightPerc),circleRadius,0,2*Math.PI

    context.strokeStyle = '#FF0000'
    context.stroke()

    @drawBoundingBox context


