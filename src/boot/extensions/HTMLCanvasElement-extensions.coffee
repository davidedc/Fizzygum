# before monkey-patching, consider whether you could/should
# just create a class that extends this one, and has the extra
# functionality that you want

# HTMLCanvasElement.createOfPhysicalDimensions takes physical size, i.e. actual buffer pixels.
# On non-retina displays, that's just the amount of logical pixels,
# which are used for all other measures of widgets.
# On retina displays, that's twice the amount of logical pixels.
# If the dimensions come from a canvas size, then those are
# already physical pixels.
# If the dimensions come form other measurements of the widgets,
# then those are in logical coordinates and need to be
# corrected with ceilPixelRatio before being passed here.
HTMLCanvasElement.createOfPhysicalDimensions = (extentPoint) ->
  # answer a new empty instance of Canvas, don't display anywhere
  ext = extentPoint or
    x: 0
    y: 0
  # The single backend switch: when the SWCanvas flag is on, every off-screen
  # buffer (and the world render canvas) is an SWCanvasElement instead of a DOM
  # canvas. SWCanvas surfaces must be >= 1px (a 0x0 measurement canvas becomes
  # 1x1; measureText doesn't need area).
  if window.FIZZYGUM_USE_SWCANVAS and window.SWCanvas?
    return window.SWCanvas.createCanvas (Math.max 1, Math.ceil ext.x), (Math.max 1, Math.ceil ext.y)
  canvas = document.createElement "canvas"
  canvas.width = Math.ceil ext.x
  canvas.height = Math.ceil  ext.y
  canvas

# Turn a canvas's pixels into a silhouette IN PLACE: every visible pixel becomes
# `shadowColor` (the theme's black for a shadow; blackSilhouetteOf's caller may
# pass another ink), per-pixel alpha (AA fringes, semi-transparent content) is kept.
# The one primitive behind the shadow-pass contract (Widget.coffee "How the
# shadow painting works"): a shadow is the caster's per-pixel COVERAGE, chroma
# always the shadow colour. "source-in" is a canvas-wide composite op on both
# backends (SWCanvas has a fillRect fast path for it). A boot extension knows
# no world: the colour comes in as an argument.
HTMLCanvasElement.blackenIntoSilhouetteInPlace = (canvas, shadowColor) ->
  ctx = canvas.getContext "2d"
  ctx.save()
  ctx.setTransform 1, 0, 0, 1, 0, 0
  ctx.globalCompositeOperation = "source-in"
  ctx.fillStyle = shadowColor.toString()
  ctx.fillRect 0, 0, canvas.width, canvas.height
  ctx.restore()

# A NEW canvas holding the silhouette of `sourceCanvas` (which is left untouched)
# in `shadowColor` — black for shadow passes that blit an existing buffer
# (island buffers, a widget's BackBuffer) rather than re-painting art; any
# other ink for a picture re-inked whole (a disabled menu row's picture,
# InertIconAppearance).
HTMLCanvasElement.blackSilhouetteOf = (sourceCanvas, shadowColor) ->
  HTMLCanvasElement.blackSilhouetteOfRect sourceCanvas, (new Rectangle 0, 0, sourceCanvas.width, sourceCanvas.height), shadowColor

# A NEW canvas the size of `rect` (a Rectangle of whole pixels inside `sourceCanvas`,
# in its own pixels) holding the silhouette of that part of `sourceCanvas`, in
# `shadowColor`: the part copied in (a step-1 blit), then the new canvas blackened
# whole. A pixel's silhouette is a function of that pixel alone, so the patch is
# pixel for pixel the same as that rect of the whole canvas's silhouette: what a
# rotated island's warped layer re-blackens after a partial refresh, copying the
# patch into its silhouette twin (TransformFrameWdgt._refreshWarpedLayerSilhouetteRect)
# rather than running the canvas-wide "source-in" under a clip on the twin itself,
# which SWCanvas makes several times slower. blackSilhouetteOf is its whole-canvas case.
HTMLCanvasElement.blackSilhouetteOfRect = (sourceCanvas, rect, shadowColor) ->
  sil = HTMLCanvasElement.createOfPhysicalDimensions rect.extent()
  sil.getContext("2d").drawImage sourceCanvas, rect.left(), rect.top(), rect.width(), rect.height(), 0, 0, rect.width(), rect.height()
  HTMLCanvasElement.blackenIntoSilhouetteInPlace sil, shadowColor
  sil


