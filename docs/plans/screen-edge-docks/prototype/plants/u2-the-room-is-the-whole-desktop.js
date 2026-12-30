// A PLANT (screen-edge docks plan, unit 2): the desktop's work area is its whole box, whatever bands it holds.
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
;(function () {
  var NAME = 'u2-the-room-is-the-whole-desktop.js';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof EdgeDocks === 'undefined' || !(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
      if (!WorldWdgt.prototype.hasOwnProperty('workArea')) throw new Error('no workArea of the world\'s own');
      WorldWdgt.prototype.workArea = function () { return this.bounds; };
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
