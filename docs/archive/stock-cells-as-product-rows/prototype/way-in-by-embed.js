// THE PROTOTYPE "a click lands by the drop's own way in" (unification 2), on TODAY's build, no source change: the two
// contents that place a creator's click (StretchableWidgetContainerWdgt, DocumentViewportWdgt: smartPlace) hand the
// made widget to their window's receiver of drops through Widget.embed, at the place today's click picks (the
// centre of a slide; the end of a document), where today they call their own add.
// Rides the plant rail: node scripts/run-all-headless.js --prelude=<abs>/way-in-by-embed.js
// Prints "WAY_IN_BY_EMBED installed" once applied; a run without that line measured nothing.
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ['StretchableWidgetContainerWdgt', 'DocumentViewportWdgt', 'Point'];
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 4000) { clearInterval(t); console.error('WAY_IN_BY_EMBED_FAILED: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      var receiverOf = function (content) { var f = content.parent; while (f && !(f.isFrame && f.isFrame())) f = f.parent; return (f && f.dropReceiverForPointsOnMyBody && f.dropReceiverForPointsOnMyBody()) || content.contents; };
      StretchableWidgetContainerWdgt.prototype.smartPlace = function (made, creator) {
        receiverOf(this).embed(made, { at: this.center().round().subtract(made.extent().floorDivideBy(2)) });
        this.bringToForeground(); creator.bringToForeground();
      };
      DocumentViewportWdgt.prototype.smartPlace = function (made, creator) {
        var r = receiverOf(this);
        r.embed(made, { at: new Point(r.left(), r.bottom() + 10) });
        this.scrollToBottom(); this.bringToForeground(); creator.bringToForeground();
      };
      console.log('WAY_IN_BY_EMBED installed');
    } catch (e) { console.error('WAY_IN_BY_EMBED_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
