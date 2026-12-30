// A PLANT (screen-edge docks plan, unit 3): a frame that arrives collapsed records the bar it shows, not the extent it keeps to open at.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u3-a-collapsed-arrival-records-its-bar.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    // the spec the docks build for a frame, edited as it is handed out
    var specEdited = function (edit) {
      var E = EdgeDocks.prototype, orig = E._specFor;
      if (typeof orig !== 'function') throw new Error('no _specFor');
      E._specFor = function (aFrame, side) { var spec = orig.apply(this, arguments); edit(spec, aFrame, side); return spec; };
    };
    try {
      specEdited(function (spec, aFrame) { if (aFrame.parent && aFrame.contents.collapsed) spec.extentAtArrival = aFrame.extent(); });
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
