# THE LOOK OF A VARIANT'S NUMBER (ToolVariantNumberWdgt, whose header says what it is): its number TYPED
# in the theme's toolVariantNumber font role, in the toolbar glyph ink, on a knockout of the colour behind
# it. Typed the way a typed face is (TypedFaceIconAppearance, whose header has why): in my widget's
# LOGICAL coordinates inside the standard scope (Appearance._paintInLocalScope), at a size within the
# sizes the glyph atlases carry, so both backends type the same glyphs crisply. Unlike a face, a number
# is not sized by its box: it is typed at its role's size, and its box is sized by it (extentOfNumber).
#   THE KNOCKOUT: my widget's whole box filled first, in the colour its knockoutColor answers as I paint
# (the cell's state fill, or the window body behind a cell at rest), then the number, its left edge
# 1 px in, its baseline 1 px above the box's bottom -- a digit's height (DIGIT_HEIGHT_SHARE) above the
# baseline is the top of the box less 1 px, so the knockout reaches 1 px past the number all round.
#   THE SHADOW PASS paints my silhouette in the shadow colour: the knockout's box where there is one,
# and the number.
class ToolVariantNumberAppearance extends TypedFaceIconAppearance

  # THE HEIGHT OF A DIGIT, as a share of its font's size: a lining digit of a sans-serif face stands as
  # tall as a capital (Arial's 0.716 em), so 8 px at 11 px. My widget's box is a digit's height and 1 px
  # above and below it.
  @DIGIT_HEIGHT_SHARE: 0.72

  #: drawing

  # the theme font role my widget's number is typed in, read at every use, so a world restored from a
  # snapshot wears the look of the page that loads it
  _faceFontRole: ->
    WorldWdgt.theme.fonts.toolVariantNumber

  paintIntoAreaOrBlitFromBackBuffer: (aContext, clippingRectangle, appliedShadow) ->
    @_paintInLocalScope aContext, clippingRectangle, appliedShadow, (ctx) =>
      ink = if appliedShadow? then WorldWdgt.theme.shadowColor.toString() else WorldWdgt.theme.toolbarGlyph.toString()
      knockout = @widget.knockoutColor()
      if knockout?
        ctx.fillStyle = if appliedShadow? then ink else knockout.toString()
        # art geometry from my widget's box (origin 0, 0), never from the damage box: the scope clips
        ctx.fillRect 0, 0, @widget.width(), @widget.height()
      role = @_faceFontRole()
      ctx.font = @_faceFont role, @_numberFontSize role
      ctx.textAlign = "left"
      ctx.textBaseline = "alphabetic"
      ctx.fillStyle = ink
      ctx.fillText @widget.numberText, 1, @widget.height() - 1
      return
    return undefined

  # THE SIZE my widget's number is typed at: `role`'s own, kept within the sizes the glyph atlases carry
  # (SWCANVAS_MIN_FONT_SIZE, SWCANVAS_MAX_FONT_SIZE). Read where the box is measured (extentOfNumber) and
  # where the number is typed, so the two cannot disagree.
  _numberFontSize: (role) ->
    Math.min window.SWCANVAS_MAX_FONT_SIZE, Math.max window.SWCANVAS_MIN_FONT_SIZE, role.size

  #: measuring

  # MY WIDGET'S BOX, asked as it is built: its number's width as typed (StringWdgt.widthOfTextIn, the one
  # measure of a text's width) by a digit's height (DIGIT_HEIGHT_SHARE), each in whole pixels, and 1 px
  # on every side.
  extentOfNumber: ->
    role = @_faceFontRole()
    size = @_numberFontSize role
    font = @_faceFont role, size
    width = Math.round StringWdgt.widthOfTextIn font, @widget.numberText
    new Point width + 2, Math.round(size * ToolVariantNumberAppearance.DIGIT_HEIGHT_SHARE) + 2
