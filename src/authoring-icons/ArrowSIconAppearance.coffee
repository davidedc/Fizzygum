class ArrowSIconAppearance extends IconAppearance

  preferredSize: new Point 100, 100
  specificationSize: new Point 100, 100

  # my silhouette (IconAppearance.pictureOutlines): the polygon my paint fills first
  pictureOutlines: [[[98.5, 50.06], [79.35, 30.92], [63.15, 47.11], [63.15, 2.5], [36.86, 2.5], [36.86, 47.11], [20.65, 30.91], [1.5, 50.06], [50, 98.5]]]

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
    context.moveTo 95.56, 50.05
    context.lineTo 79.41, 33.92
    context.bezierCurveTo 79.41, 33.92, 70.35, 42.97, 61.43, 51.89
    context.lineTo 61.43, 4.46
    context.lineTo 38.58, 4.46
    context.lineTo 38.58, 51.89
    context.lineTo 20.59, 33.91
    context.lineTo 4.44, 50.05
    context.lineTo 50, 95.56
    context.lineTo 95.56, 50.05
    context.closePath()
    context.fillStyle = iconColorString
    context.fill()
