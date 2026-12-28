'use strict';
// THE UNITS' PLANTS: one file per piece of the plan's edits, each taking that one piece away on a build that HAS the
// edits, so the test claim that names the piece is seen failing. Each rides the plant rail:
//   node scripts/run-macro-test-headless.js SystemTest_<name> --prelude=<abs>/unit-plants/<plant>.js
// Each page prints "UNIT_PLANT installed <name>" once it applied; a run without that line measured nothing.
// Run: node make-unit-plants.js   (writes the files beside itself)
const fs = require('fs'), path = require('path');
const PLANTS = {
  // the person's widget is sized to the mark box, as it was before the unit (the cell stands it in no frame)
  'u1-persons-widget-is-squeezed': ['GlassBoxBottomWdgt', `GlassBoxBottomWdgt.prototype.showSmall = function (tool) { return this.add(tool); };`],
  // the frame round a turned widget takes the widget's untransformed box, so its corners are cut
  'u1-a-turned-widget-is-cut': ['TransformFrameWdgt', `TransformFrameWdgt.prototype._slotRound = function (c) { var b = c.bounds; return new Rectangle(b.left(), b.top(), b.right(), b.bottom()); };`],
  // fitted by the longer side alone, with no floor: a line of text is a hair
  'u1-a-long-line-is-a-hair': ['TransformFrameWdgt', `var s = TransformFrameWdgt.prototype._setScaleNoSettle, m = TransformFrameWdgt.prototype._showSmallInNoSettle;
      TransformFrameWdgt.prototype._showSmallInNoSettle = function (box) { var fit = Math.min(1, Math.min(box.width() / this.width(), box.height() / this.height())); this._setScaleNoSettle = function () { return s.call(this, fit); }; try { return m.call(this, box); } finally { delete this._setScaleNoSettle; } };`],
  // a small widget is enlarged to fill the mark box
  'u1-a-small-widget-is-enlarged': ['TransformFrameWdgt', `var s = TransformFrameWdgt.prototype._setScaleNoSettle, m = TransformFrameWdgt.prototype._showSmallInNoSettle;
      TransformFrameWdgt.prototype._showSmallInNoSettle = function (box) { var fit = Math.max(Math.min(box.width() / this.width(), box.height() / this.height()), box.height() / 2 / this.height()); this._setScaleNoSettle = function () { return s.call(this, fit); }; try { return m.call(this, box); } finally { delete this._setScaleNoSettle; } };`],
  // the lid says only what the widget states as a tool or as a tooltip: a window, a list or a text has no words
  'u1-no-name-from-the-row': ['ToolPanelWdgt,Widget', `var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { var d = Widget.prototype.distinguishedRowName; Widget.prototype.distinguishedRowName = function () { return undefined; }; try { return c.apply(this, arguments); } finally { Widget.prototype.distinguishedRowName = d; } };`],
  // a turned widget is named by the frame that turns it
  'u1-a-turned-widget-is-named-by-its-frame': ['ToolPanelWdgt,TransformFrameWdgt', `var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (tool instanceof TransformFrameWdgt) tool.soleContent = function () { return undefined; }; try { return c.apply(this, arguments); } finally { if (tool instanceof TransformFrameWdgt) delete tool.soleContent; } };`],
  // the overflow row pictures the widget itself, re-laid at the glyph box's size
  'u1-overflow-row-pictures-the-widget-re-laid': ['OverflowChevronButtonWdgt,TransformFrameWdgt', `var m = OverflowChevronButtonWdgt.prototype._miniatureOf; OverflowChevronButtonWdgt.prototype._miniatureOf = function (tool) { return m.call(this, tool instanceof TransformFrameWdgt ? tool.soleContent() : tool); };`],
  // a cell goes on naming the frame that left it
  'u1-a-cell-keeps-a-frame-that-left': ['GlassBoxBottomWdgt', `var r = GlassBoxBottomWdgt.prototype._reactToChildRemoved; GlassBoxBottomWdgt.prototype._reactToChildRemoved = function (child) { var m = this.miniature; r.call(this, child); this.miniature = m; };`],
  // a person's widget gets no lid, so a press reaches the widget and its cell hands out nothing
  'u1-persons-tool-gets-no-lid': ['ToolPanelWdgt', `var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (lid) return c.apply(this, arguments); var was = Object.getOwnPropertyDescriptor(tool, 'actionableAsThumbnail'); tool.actionableAsThumbnail = true; try { return c.call(this, tool, lid); } finally { if (was) Object.defineProperty(tool, 'actionableAsThumbnail', was); else delete tool.actionableAsThumbnail; } };`],
};
for (const [name, [needs, body]] of Object.entries(PLANTS)) {
  const list = JSON.stringify(needs.split(','));
  fs.writeFileSync(path.join(__dirname, name + '.js'), `// THE UNIT PLANT ${name} (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ${list};
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED ${name}: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      ${body}
      console.log('UNIT_PLANT installed ${name}');
    } catch (e) { console.error('UNIT_PLANT_FAILED ${name} ' + (e && e.stack || e)); }
  }, 5);
})();
`);
}
