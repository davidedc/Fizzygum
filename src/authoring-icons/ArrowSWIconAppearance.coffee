class ArrowSWIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[83.88, 92.87], [83.74, 62.57], [58.11, 62.46], [93.27, 27.3], [72.38, 6.41], [37.22, 41.57], [37.11, 15.92], [6.8, 15.8], [7.16, 92.51]]]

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
    context.moveTo 81.54, 90.53
    context.lineTo 81.43, 64.98
    context.bezierCurveTo 81.43, 64.98, 67.1, 64.92, 52.98, 64.86
    context.lineTo 90.36, 27.48
    context.lineTo 72.2, 9.32
    context.lineTo 34.82, 46.7
    context.lineTo 34.7, 18.24
    context.lineTo 9.14, 18.13
    context.lineTo 9.48, 90.2
    context.lineTo 81.54, 90.53
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()
