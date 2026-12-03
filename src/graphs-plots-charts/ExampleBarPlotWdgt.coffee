class ExampleBarPlotWdgt extends GraphsPlotsChartsWdgt

  fps: 0.5

  #: printing

  colloquialName: ->
    "bar plot"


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

    availableHeight = height

    context.globalAlpha = @alpha

    for i in [0..20]
      xPos = (i/21)*width
      heightPerc = 0.2 + Math.sin(i/100)*3 - i/10000 + @seeded_randn_bm(random) / 20
      if random.next() > 0.5
        context.fillStyle = '#325FA2'
      else
        context.fillStyle = '#FF0000'
      context.fillRect Math.round(xPos), Math.round(availableHeight - (availableHeight * heightPerc)), Math.round((1/20)*width - 2), Math.round(availableHeight * heightPerc)

    @drawBoundingBox context
