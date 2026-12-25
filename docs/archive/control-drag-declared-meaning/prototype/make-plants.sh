#!/bin/sh
# THE PLANTS: proto-page.js followed by an installer that waits for the methods it rebuilds. Each rides the plant rail:
#   cd Fizzygum-tests && node scripts/run-all-headless.js --prelude=$PWD/.scratch/control-drag/plant.js
# Each page prints "DRAG_PROTO installed" once: a run without that line from every shard measured nothing.
#   plant.js                  the prototype as designed
#   plant-fault-<Class>.js    the same, that control's anchor 3 px off (how many tests notice a wrong seam there)
#   plant-fault-teleport.js   the same, the anchor of a drag begun away from the pointer 3 px off
#   plant-fault-raw.js        the same, the hand handing every control the screen point unmapped
here="$(cd "$(dirname "$0")" && pwd)"
installer() {
  cat <<JS

;(function () {
  var needs = ['HandleWdgt', 'FrameGripWdgt', 'SliderButtonWdgt', 'PaletteWdgt', 'StackElementsSizeAdjustingWdgt', 'InspectorDividerWdgt', 'SplitGripWdgt'];
  var t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof ActivePointerWdgt === 'undefined' || typeof Point === 'undefined' || typeof SliderWdgt === 'undefined') return;
    if (typeof ActivePointerWdgt.prototype.determineGrabs !== 'function' || typeof ActivePointerWdgt.prototype.nonFloatDragWdgtFarAwayToHere !== 'function') return;
    for (var i = 0; i < needs.length; i++) {
      var c = window[needs[i]];
      if (typeof c === 'undefined' || typeof c.prototype.nonFloatDragging !== 'function') return;
    }
    if (typeof SplitGripWdgt.prototype._mySplitter !== 'function' || typeof InspectorDividerWdgt.prototype.sizeDraggedTo !== 'function') return;
    clearInterval(t);
    try { DragProto.opts.fault = '$1'; DragProto.install(); console.log('DRAG_PROTO installed ' + JSON.stringify(DragProto.opts)); } catch (e) { console.error('DRAG_PROTO_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
JS
}
{ echo "// THE PLANT (made by make-plants.sh; edit proto-page.js, not this file)"; cat "$here/proto-page.js"; installer ""; } > "$here/plant.js"
for f in HandleWdgt FrameGripWdgt SliderButtonWdgt PaletteWdgt StackElementsSizeAdjustingWdgt InspectorDividerWdgt SplitGripWdgt teleport raw; do
  { echo "// THE PLANT, $f's anchor 3 px off (made by make-plants.sh; edit proto-page.js, not this file)"; cat "$here/proto-page.js"; installer "$f"; } > "$here/plant-fault-$f.js"
done
ls "$here" | grep plant
