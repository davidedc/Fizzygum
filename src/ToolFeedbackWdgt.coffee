# THE TOOL'S FEEDBACK: the one widget that shows what a held paint tool would do -- the outline of where it would land,
# the shape it would paint -- in front of the surface the feedback is declared on (a drawing: a mark's feedback verbs
# declare it, MarkWdgt.previewDot, previewShape, previewPolygon). The world makes and places me at its reconcile, once
# a cycle before paint (WorldWdgt.reconcileToolFeedback, reading WorldWdgt.toolFeedbackDeclared), and destroys me
# there once nothing is declared, unless my surface's own destruction took me with it; and
# I stand as the surface's front child over the declared box alone, my raster holding the feedback and nothing else.
#
# AN EPHEMERAL overlay (_ephemeralOverlay, read by Widget.isEphemeral): the pointer never lands on me, a copy or a
# save of the surface leaves me out, and I wear no shadow. LAYOUT-INERT (isLayoutInert): the surface's arrange, its
# content bounds and its re-fit leave me alone, so I stand where the reconcile put me.
#
# I never paint a drawing, never take an event, never hold a tool or a mark, and never decide what shows: the
# declaration does, and I lay it.

class ToolFeedbackWdgt extends CanvasWdgt

  # reconciler-owned tool-feedback overlay: never hit, never copied or saved, no shadow (Widget.isEphemeral)
  _ephemeralOverlay: true
  # THE DECLARATION I SHOW ({surface, box, paint}: WorldWdgt.toolFeedbackDeclared), undefined until I show one.
  # Kept to know a declaration I already show, which asks nothing of me (showFeedback).
  _declarationShown: undefined
  # THE SURFACE'S BOUNDS I laid that declaration for: the same declaration on a surface moved or resized is laid
  # again, at its new place and scale (showFeedback).
  _surfaceBoundsShown: undefined

  #: colour roles

  # I lay no paper: my raster starts clear, so the surface under me shows through everywhere the feedback is not
  _surfaceFill: ->
    undefined

  # and no border: the feedback's edge is its own
  _surfaceStroke: ->
    undefined

  #: layout

  # the surface's arrange leaves me where the reconcile puts me (TreeNode.childrenNotHandlesNorCarets)
  isLayoutInert: -> true

  #: drawing

  # SHOW `declared` (WorldWdgt.toolFeedbackDeclared: {surface, box, paint}), asked by the world's reconcile once a
  # cycle with me standing as the surface's front child (WorldWdgt.reconcileToolFeedback). The declaration I show
  # already, at the surface bounds I laid it for, asks nothing. Else I stand over the declared box -- its corners
  # taken to the surface's plane (_planePointOfGridPoint, whole units), with one spare unit outward on each side for
  # the rounding of a scaled drawing, within the surface's bounds -- placed by my own bounds core (_applyBounds: the
  # reconcile's seat is outside every layout flush, and I hold no children to schedule), my raster cleared, and
  # framed as the surface frames its grid (gridExtentForMarks, the grid its marks lay on): a grid pixel covers the
  # surface's width over the grid's at the pixel ratio, less where I stand within the surface. The declaration's
  # paint lays the feedback there. A box wholly off the surface shows nothing, and so does a box that is no number (a
  # size that is none), as the painting verb with the same arguments lays nothing.
  showFeedback: (declared) ->
    surface = declared.surface
    return if declared is @_declarationShown and surface.boundingBox().equals @_surfaceBoundsShown
    grid = surface.gridExtentForMarks()
    nearCorner = @_planePointOfGridPoint(surface, declared.box.topLeft()).subtract 1
    farCorner = @_planePointOfGridPoint(surface, declared.box.bottomRight()).add 1
    placed = nearCorner.corner(farCorner).intersect surface.boundingBox()
    shows = Number.isFinite(nearCorner.x + nearCorner.y + farCorner.x + farCorner.y) and !placed.isEmpty()
    @_applyBounds placed  if shows
    context = @_createRefreshOrGetBackBuffer().canvasContext
    context.setTransform 1, 0, 0, 1, 0, 0
    context.clearRect 0, 0, @backBuffer.canvas.width, @backBuffer.canvas.height
    if shows
      context.setTransform(ceilPixelRatio * surface.width() / grid.x, 0, 0, ceilPixelRatio * surface.height() / grid.y,
        -(@left() - surface.left()) * ceilPixelRatio, -(@top() - surface.top()) * ceilPixelRatio)
      declared.paint context
    @_declarationShown = declared
    @_surfaceBoundsShown = surface.boundingBox()
    @_changed()

  # THE POINT IN `surface`'s PLANE over the grid pixel `at` (a corner of a declared box): the surface's own mapping
  # where it has one (a drawing's, shown at any size over its grid: StretchableCanvasWdgt.planePointOf, whole units),
  # else the surface's top left moved by `at`, for a surface whose grid pixels are its plane units -- the inverse of
  # the one rule a mark takes its points to the grid by (MarkWdgt._gridPointOf), spelled once on this side
  _planePointOfGridPoint: (surface, at) ->
    return surface.planePointOf at  if surface.planePointOf?
    surface.position().add at
