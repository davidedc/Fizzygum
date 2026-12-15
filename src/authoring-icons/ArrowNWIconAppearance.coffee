class ArrowNWIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[6.63, 83.38], [36.93, 83.24], [37.04, 57.61], [72.2, 92.77], [93.09, 71.88], [57.93, 36.72], [83.58, 36.61], [83.7, 6.3], [6.99, 6.66]]]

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
    context.moveTo 8.97, 81.04
    context.lineTo 34.52, 80.93
    context.bezierCurveTo 34.52, 80.93, 34.58, 66.6, 34.64, 52.48
    context.lineTo 72.02, 89.86
    context.lineTo 90.18, 71.7
    context.lineTo 52.8, 34.32
    context.lineTo 81.26, 34.2
    context.lineTo 81.37, 8.64
    context.lineTo 9.3, 8.98
    context.lineTo 8.97, 81.04
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()

