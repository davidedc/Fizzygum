'use strict';
// THE UNITS' PLANTS: one file per piece of the plan's edits, each taking that one piece away on a build that HAS the
// edits, so the test claim that names the piece is seen failing. Each rides the plant rail:
//   node scripts/run-macro-test-headless.js SystemTest_<name> --prelude=<abs>/unit-plants/<plant>.js
// Each page prints "UNIT_PLANT installed <name>" once it applied; a run without that line measured nothing.
// Run: node make-unit-plants.js   (writes the files beside itself)
const fs = require('fs'), path = require('path');
const PLANTS = {
  // ---- unit U1: a piece of art is a product row
  // the lid of a piece of art hands out its cell's copy of the picture, as the lid of every Template did
  'u1-art-is-copied-from-its-picture': ['CreatorButtonWdgt,GlassBoxBottomWdgt', `var m = CreatorButtonWdgt.prototype._createWidgetToBeHandled;
      CreatorButtonWdgt.prototype._createWidgetToBeHandled = function () { var cell = this.parent; if (!this._row().face && cell && cell.lid === this && cell.copyOfToolToHandOut) return cell.copyOfToolToHandOut(); return m.apply(this, arguments); };`],
  // one row states another size: what comes out of its cell follows the row
  'u1-art-row-at-another-size': ['AuthoringProducts,Point', `var r = AuthoringProducts.rows; AuthoringProducts.rows = function () { var rows = r.call(this); rows["heart"] = Object.assign({}, rows["heart"], { extent: new Point(90, 90) }); return rows; };`],
  // a piece of art's lid carries no hover words, as sixteen of the twenty did
  'u1-art-has-no-hover-words': ['ToolPanelWdgt,CreatorButtonWdgt', `var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (lid instanceof CreatorButtonWdgt) lid.toolTipMessage = undefined; return c.apply(this, arguments); };`],
  // a creator with no face brings no picture: its cell shows nothing and it is the cell's tool
  'u1-art-cell-shows-no-picture': ['CreatorButtonWdgt', `CreatorButtonWdgt.prototype.pictureForMyCell = function () { return undefined; };`],
  // a toolbar's roster leaves one name out
  'u1-a-roster-name-dropped': ['ToolbarWdgt', `var c = ToolbarWdgt.prototype._creatorsOf; ToolbarWdgt.prototype._creatorsOf = function (names) { return c.call(this, names.filter(function (n) { return n !== "heart"; })); };`],
  // a widget a person puts into a tool panel gets no lid (the panel lays one only where a creator brought itself)
  'u1-persons-tool-gets-no-lid': ['ToolPanelWdgt', `var c = ToolPanelWdgt.prototype._cellFor; ToolPanelWdgt.prototype._cellFor = function (tool, lid) { if (lid) return c.apply(this, arguments); var was = Object.getOwnPropertyDescriptor(tool, 'actionableAsThumbnail'); tool.actionableAsThumbnail = true; try { return c.call(this, tool, lid); } finally { if (was) Object.defineProperty(tool, 'actionableAsThumbnail', was); else delete tool.actionableAsThumbnail; } };`],
  // ---- unit U2: the overflow row of a cell is named as the cell's hover names it
  // the row goes back to the tool's own word (its toolName, else its colloquial name: "heart icon")
  'u2-overflow-row-named-by-the-tool': ['OverflowChevronButtonWdgt,CreatorButtonWdgt', `var a = OverflowChevronButtonWdgt.prototype.actOnClick; OverflowChevronButtonWdgt.prototype.actOnClick = function () {
        var cells = (this.parent && this.parent.cellsBehindTheOverflowChevron ? this.parent.cellsBehindTheOverflowChevron() : []).filter(function (c) { return c.lid instanceof CreatorButtonWdgt; });
        var words = cells.map(function (c) { return c.lid.toolTipMessage; }); cells.forEach(function (c) { c.lid.toolTipMessage = undefined; });
        try { return a.apply(this, arguments); } finally { cells.forEach(function (c, i) { c.lid.toolTipMessage = words[i]; }); } };`],
};
for (const [name, [needs, body]] of Object.entries(PLANTS)) {
  const src = `// THE UNIT PLANT ${name} (made by make-unit-plants.js; edit that, not this file)
;(function () {
  var seen = 0, t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    var needs = ${JSON.stringify(needs.split(',').concat(['PanelWdgt']))};
    for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++seen > 2000) { clearInterval(t); console.error('UNIT_PLANT_FAILED ${name}: ' + needs[i] + ' never came'); } return; }
    clearInterval(t);
    try {
      ${body}
      console.log('UNIT_PLANT installed ${name}');
    } catch (e) { console.error('UNIT_PLANT_FAILED ${name} ' + (e && e.stack || e)); }
  }, 5);
})();
`;
  fs.writeFileSync(path.join(__dirname, name + '.js'), src);
}
console.log(Object.keys(PLANTS).join('\n'));
