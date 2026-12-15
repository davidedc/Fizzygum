class ArrowNIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[1.5, 50.94], [20.65, 70.08], [36.85, 53.89], [36.85, 98.5], [63.14, 98.5], [63.14, 53.89], [79.35, 70.09], [98.5, 50.94], [50, 2.5]]]

  paintFunction: (context) ->
    #// Color Declarations
    iconColorString = @_iconColorString()
    outlineColorString = @_outlineColorString()
    #// Group
    #// Bezier 2 Drawing
    @_closedPolygon context, @pictureOutlines[0]
    context.fillStyle = outlineColorString
    context.fill()
    #// Bezier Drawing
    context.beginPath()
    context.moveTo 4.44, 50.95
    context.lineTo 20.59, 67.08
    context.bezierCurveTo 20.59, 67.08, 29.65, 58.03, 38.57, 49.11
    context.lineTo 38.57, 96.54
    context.lineTo 61.42, 96.54
    context.lineTo 61.42, 49.11
    context.lineTo 79.41, 67.09
    context.lineTo 95.56, 50.95
    context.lineTo 50, 5.44
    context.lineTo 4.44, 50.95
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

