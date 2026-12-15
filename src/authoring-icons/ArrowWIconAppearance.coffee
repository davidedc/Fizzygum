class ArrowWIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[49.44, 99], [68.58, 79.85], [52.39, 63.65], [97, 63.65], [97, 37.36], [52.39, 37.36], [68.59, 21.15], [49.44, 2], [1, 50.5]]]

  paintFunction: (context) ->
    #// Color Declarations
    iconColorString = @_iconColorString()
    outlineColorString = @_outlineColorString()
    #// Bezier 2 Drawing
    @_closedPolygon context, @pictureOutlines[0]
    context.fillStyle = outlineColorString
    context.fill()
    #// Bezier Drawing
    context.beginPath()
    context.moveTo 49.45, 96.06
    context.lineTo 65.58, 79.91
    context.bezierCurveTo 65.58, 79.91, 56.53, 70.85, 47.61, 61.93
    context.lineTo 95.04, 61.93
    context.lineTo 95.04, 39.08
    context.lineTo 47.61, 39.08
    context.lineTo 65.59, 21.09
    context.lineTo 49.45, 4.94
    context.lineTo 3.94, 50.5
    context.lineTo 49.45, 96.06
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

