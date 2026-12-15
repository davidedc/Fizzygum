class ArrowNEIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[16.12, 7.13], [16.26, 37.43], [41.89, 37.54], [6.73, 72.7], [27.62, 93.59], [62.78, 58.43], [62.89, 84.08], [93.2, 84.2], [92.84, 7.49]]]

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
    context.moveTo 18.46, 9.47
    context.lineTo 18.57, 35.02
    context.bezierCurveTo 18.57, 35.02, 32.9, 35.08, 47.02, 35.14
    context.lineTo 9.64, 72.52
    context.lineTo 27.8, 90.68
    context.lineTo 65.18, 53.3
    context.lineTo 65.3, 81.76
    context.lineTo 90.86, 81.87
    context.lineTo 90.52, 9.8
    context.lineTo 18.46, 9.47
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

