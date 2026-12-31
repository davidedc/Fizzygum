// arriving-wire-offers-plant.js — the NARROW reading of "told on arrival", as a plant on a build whose join walk
// declares wire edges (Wiring.declareEdges): a widget whose wire list the index did NOT mirror before the declaration
// (it has just arrived: a copy, a load) and which holds a wire that is not a tracking one offers its value, as a wire
// made by wireTo does on connect. A tracking control, and a widget whose edges already stand (a re-parent, a drop),
// move nothing. Rides --prelude= with the audit head joined in front.
(function () {
  'use strict';
  var H = window.__auditHead;
  if (!H) { console.error('AUDIT_HEAD_MISSING: arriving-wire-offers-plant.js needs the audit head joined in front of it'); return; }
  H.applyPlant('arriving-wire-offers-plant.js', function () {
    var W = window.Wiring;
    if (!(W && W.prototype && typeof W.prototype.declareEdges === 'function' && window.world && window.world.dataflow)) return false;
    var orig = W.prototype.declareEdges;
    W.prototype.declareEdges = function () {
      var widget = this.widget, flow = window.world.dataflow;
      var arriving = !!(widget.wires && widget.wires.length) && !flow._wireEdgesMatch(widget, widget.wires);
      var r = orig.apply(this, arguments);
      if (arriving && widget.wires && widget.wires.some(function (wire) { return !wire.isTracking(); })) {
        var self = this;
        flow.duringWireConnection(function () { self.fire(); });
      }
      return r;
    };
    return true;
  });
})();
