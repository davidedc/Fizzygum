// DISABLE-THE-MECHANISM PROOF (no source change): an art-painting appearance's shadow silhouette is rasterised in a
// scratch whose origin is the widget's own corner, whatever the damage rectangle, instead of the damage rectangle's.
;(function () {
  var t = setInterval(function () {
    if (typeof Appearance === 'undefined' || typeof WorldWdgt === 'undefined' || typeof Point === 'undefined') return;
    clearInterval(t);
    Appearance.prototype._paintDamagedAreaAsBlackSilhouette = function (aContext, al, at, w, h, appliedShadow, paintColoredArt) {
      var ox = Math.round(this.widget.left() * ceilPixelRatio), oy = Math.round(this.widget.top() * ceilPixelRatio);
      var W = Math.round(this.widget.width() * ceilPixelRatio), H = Math.round(this.widget.height() * ceilPixelRatio);
      var scratch = HTMLCanvasElement.createOfPhysicalDimensions(new Point(W, H));
      var sctx = scratch.getContext('2d');
      sctx.translate(-ox, -oy);
      paintColoredArt(sctx);
      HTMLCanvasElement.blackenIntoSilhouetteInPlace(scratch, WorldWdgt.theme.shadowColor);
      aContext.save();
      aContext.globalAlpha = appliedShadow.alpha;
      aContext.drawImage(scratch, al - ox, at - oy, w, h, al, at, w, h);
      aContext.restore();
    };
    console.log('PLANT installed: silhouette at the widget own origin');
  }, 1);
})();
