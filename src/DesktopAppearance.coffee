class DesktopAppearance extends RectangularAppearance

  # The desktop paints exactly like a plain rectangular widget PLUS its wallpaper's pattern over it: rather than a
  # copy of RectangularAppearance::paintIntoAreaOrBlitFromBackBuffer (a fix to the rectangular paint would skip the
  # desktop), it answers the soft `?`-call the base paint offers after paintStroke, once the logical-pixels scope has
  # closed (device-space -- see below for why).

  # fill the wallpaper's pattern (the one the desktop lays, Wallpaper.laidPatternName; none where it is plain) over
  # the just-painted rectangle, through the one fill of a pattern (Wallpaper.fillPattern: a mark laying the
  # desktop's paper lays the same tile). DEVICE-space by declaration (the appearance paint convention's blit/pattern
  # exception): a CanvasPattern anchors to the coordinate space, so under the logical-pixels scope's CTM the
  # 5-device-px tile would scale with the dpr and its phase would follow the translate -- the base paint therefore
  # calls this hook AFTER the scope closes, in device pixels, the tile's top left at the device origin, where the
  # desktop's own top left stands.
  _paintBackgroundPatternFill: (aContext, toBePainted, appliedShadow) ->
    Wallpaper.fillPattern aContext, @widget.wallpaper.laidPatternName(), toBePainted, Point.ZERO,
      (if appliedShadow? then appliedShadow.alpha else 1) * @widget.alpha
    return
