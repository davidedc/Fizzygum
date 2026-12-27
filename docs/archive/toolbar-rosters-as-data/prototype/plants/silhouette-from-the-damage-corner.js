// THE FIX'S ABSENCE, PLANTED (no source change): the shadow silhouette of an art-painting appearance is rasterised
// in a scratch that starts at the corner of the DAMAGED area, as it was before the fix.
;(function () {
  var t = setInterval(function () {
    if (typeof Appearance === 'undefined' || typeof WorldWdgt === 'undefined' || typeof Point === 'undefined') return;
    clearInterval(t);
    Appearance.prototype._paintDamagedAreaAsBlackSilhouette = function (aContext, al, at, w, h, appliedShadow, paintColoredArt) {
      var scratch = HTMLCanvasElement.createOfPhysicalDimensions(new Point(w, h));
      var sctx = scratch.getContext('2d');
      sctx.translate(-al, -at);
      paintColoredArt(sctx);
      HTMLCanvasElement.blackenIntoSilhouetteInPlace(scratch, WorldWdgt.theme.shadowColor);
      aContext.save();
      aContext.globalAlpha = appliedShadow.alpha;
      aContext.drawImage(scratch, 0, 0, w, h, al, at, w, h);
      aContext.restore();
    };
    console.log('PLANT installed: silhouette from the damage corner (the fix absent)');
  }, 1);
})();
