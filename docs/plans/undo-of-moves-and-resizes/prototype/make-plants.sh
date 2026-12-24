#!/bin/sh
# THE PLANTS: proto-page.js followed by an installer that waits for the classes it patches (plant.js), and the same
# with a window's and an icon's gestures left out of the steps (plant-windows-out.js). Each rides the plant rail:
#   cd Fizzygum-tests && node scripts/run-all-headless.js --prelude=$PWD/.scratch/undo-of-moves-and-resizes/plant.js
# Each shard prints "MOVE_PROTO installed" once: a run without that line in every shard measured nothing.
here="$(cd "$(dirname "$0")" && pwd)"
installer() {
  cat <<JS

;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof SurfaceHistory === 'undefined' || typeof ActivePointerWdgt === 'undefined' || typeof PanelWdgt === 'undefined' || typeof HandleWdgt === 'undefined' || typeof StretchLayoutSpec === 'undefined' || typeof Widget === 'undefined') return;
    clearInterval(t);
    try { $1 Proto.say = function () {}; Proto.install(); console.log('MOVE_PROTO installed ' + JSON.stringify(Proto.opts)); } catch (e) { console.error('MOVE_PROTO_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
JS
}
{ echo "// THE PLANT (made by make-plants.sh; edit proto-page.js, not this file)"; cat "$here/proto-page.js"; installer ""; } > "$here/plant.js"
{ echo "// THE PLANT, windows and icons out (made by make-plants.sh; edit proto-page.js, not this file)"; cat "$here/proto-page.js"; installer "Proto.opts.windows = false; Proto.opts.icons = false;"; } > "$here/plant-windows-out.js"
{ echo "// THE PLANT, windows out and the surface asked first (made by make-plants.sh; edit proto-page.js, not this file)"; cat "$here/proto-page.js"; installer "Proto.opts.windows = false; Proto.opts.subject = 'surface-first';"; } > "$here/plant-surface-first.js"
