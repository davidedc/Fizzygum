// tell-on-arrival-plant.js — the OTHER answer to "what does a copy hear on arrival", as a plant on the build whose
// join walk declares wire edges (Wiring.declareEdges): each widget of a joining subtree that holds wires also FIRES,
// so what it drives is handed its value as it arrives. Rides --prelude= with the audit head joined in front.
(function () {
  'use strict';
  var H = window.__auditHead;
  if (!H) { console.error('AUDIT_HEAD_MISSING: tell-on-arrival-plant.js needs the audit head joined in front of it'); return; }
  H.applyPlant('tell-on-arrival-plant.js', function () {
    var W = window.Wiring;
    if (!(W && W.prototype && typeof W.prototype.declareEdges === 'function' && window.world && window.world.dataflow)) return false;
    var orig = W.prototype.declareEdges;
    W.prototype.declareEdges = function () {
      var r = orig.apply(this, arguments);
      if (this.widget.wires && this.widget.wires.length) this.fire();
      return r;
    };
    return true;
  });
})();
