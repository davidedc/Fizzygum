// A PLANT (screen-edge docks plan, unit 1): a window does not say how tall its content stands with one more slot.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u1-a-window-answers-no-content-height-with-edge-slot.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    // an optional answer of a window as a dock host, taken away: the docks fall back to a plain box's
    var withoutAnswer = function (name) {
      if (!FrameWdgt.prototype.hasOwnProperty(name)) throw new Error('no ' + name + ' of FrameWdgt\'s own');
      delete FrameWdgt.prototype[name];
    };
    try {
      withoutAnswer('contentHeightWithEdgeSlot');
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
