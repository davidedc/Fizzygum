import os, sys
out = sys.argv[1]
HEADS = {
 'a-dying-target-keeps-the-wires-into-it': '// rig: scripts/graph-liveness-headless.js\n',
 'a-joining-widget-is-not-asked-for-its-tracking-edges': '// rig: scripts/serialization-roundtrip-headless.js\n',
 'a-tracking-wire-declares-no-edge-back': '// tests: SystemTest_macroSliderPromotedToFollowAScrollPanel SystemTest_macroBindTwoSlidersAndUnbind\n',
 'no-widget-answers-a-wiring': '// tests: SystemTest_scriptWirePinByItsLabel\n',
}
T = '''// A PLANT (wires-for-any-value-widget plan, unit %(unit)s): %(says)s
// Rides --prelude= on a runner: waits for the world, patches, prints "PLANT installed: <its file>".
%(head)s;(function () {
  var NAME = '%(name)s';
  var polls = 0, timer = setInterval(function () {
    if (++polls > 6000) { clearInterval(timer); console.error('PLANT_NOT_APPLIED ' + NAME); return; }
    if (typeof WorldWdgt === 'undefined' || typeof Wiring === 'undefined' || %(needs)s!(window.world instanceof WorldWdgt)) return;
    clearInterval(timer);
    try {
%(body)s
      console.log('PLANT installed: ' + NAME);
    } catch (e) { console.error('PLANT_NOT_APPLIED ' + NAME + ' ' + (e && e.stack || e)); }
  }, 5);
})();
'''
SW = "typeof SwitchButtonWdgt === 'undefined' || "
plants = [
 ('1', 'every-widget-answers-a-wiring', 'a widget answers its wiring whether or not it produces a value.', '',
  """      if (typeof Widget.prototype.wiring !== 'function') throw new Error('no wiring');
      Widget.prototype.wiring = function () { return new Wiring(this); };"""),
 ('1', 'no-widget-answers-a-wiring', 'no widget answers a wiring.', '',
  """      if (typeof Widget.prototype.wiring !== 'function') throw new Error('no wiring');
      Widget.prototype.wiring = function () { return undefined; };"""),
 ('1', 'a-wire-just-made-is-told-nothing', 'every widget has its own offer for a wire just made, an empty one, so none tells its value at once.', '',
  """      if (typeof Wiring.prototype.wireTo !== 'function') throw new Error('no wireTo');
      if (Widget.prototype.reactToTargetConnection !== undefined) throw new Error('Widget has a reactToTargetConnection');
      Widget.prototype.reactToTargetConnection = function () {};"""),
 ('1', 'a-fire-tells-the-engine-nothing', 'a fire neither derives an edge nor marks its widget.', '',
  """      if (typeof Wiring.prototype.fire !== 'function') throw new Error('no fire');
      Wiring.prototype.fire = function () {};"""),
 ('1', 'a-fire-derives-no-edge', 'a fire marks its widget stale and derives no edge from the wire list.', '',
  """      if (typeof Wiring.prototype.fire !== 'function') throw new Error('no fire');
      Wiring.prototype.fire = function () { world.dataflow.markStale(this.widget); };"""),
 ('1', 'a-widget-lists-no-flow-edge', 'a widget enumerates no flow edge for its wires.', '',
  """      if (typeof Widget.prototype.graphEdgesOut !== 'function') throw new Error('no graphEdgesOut');
      Widget.prototype.graphEdgesOut = function () { return []; };"""),
 ('1', 'a-tracking-wire-declares-no-edge-back', 'a tracking wire declares no edge from its target back to its widget.', '',
  """      if (typeof Wiring.prototype.ensureTrackingEdges !== 'function') throw new Error('no ensureTrackingEdges');
      Wiring.prototype.ensureTrackingEdges = function () {};"""),
 ('1', 'a-joining-widget-is-not-asked-for-its-tracking-edges', 'a widget joining the world is not asked to declare its tracking edges.', '',
  """      if (typeof Wiring.prototype.ensureTrackingEdges !== 'function') throw new Error('no ensureTrackingEdges');
      var add = Widget.prototype._addNoSettle;
      if (typeof add !== 'function') throw new Error('no _addNoSettle');
      Widget.prototype._addNoSettle = function () {
        var kept = Wiring.prototype.ensureTrackingEdges; Wiring.prototype.ensureTrackingEdges = function () {};
        try { return add.apply(this, arguments); } finally { Wiring.prototype.ensureTrackingEdges = kept; }
      };"""),
 ('1', 'a-wiring-adds-no-menu-row', "a wiring adds no row to its widget's menu.", '',
  """      if (typeof Wiring.prototype.addMenuEntriesTo !== 'function') throw new Error('no addMenuEntriesTo');
      Wiring.prototype.addMenuEntriesTo = function () {};"""),
 ('1', 'a-cell-wires-no-widget', 'a cell wires no widget it hosts.', "typeof CellWdgt === 'undefined' || ",
  """      if (typeof CellWdgt.prototype.wireValueWidget !== 'function') throw new Error('no wireValueWidget');
      CellWdgt.prototype.wireValueWidget = function () {};"""),
 ('1', 'a-dying-target-keeps-the-wires-into-it', 'the engine cuts no wire into a widget being destroyed.', '',
  """      if (typeof DataflowEngine.prototype.severWiresIntoDyingNode !== 'function') throw new Error('no severWiresIntoDyingNode');
      DataflowEngine.prototype.severWiresIntoDyingNode = function () {};"""),
 ('2', 'a-switch-names-no-kind', 'a switch button says no kind of value it produces.', SW,
  """      if (SwitchButtonWdgt.prototype.producesPinKind !== 'numerical') throw new Error('a switch produces ' + SwitchButtonWdgt.prototype.producesPinKind);
      SwitchButtonWdgt.prototype.producesPinKind = undefined;"""),
 ('2', 'a-switch-only-marks-itself-stale', 'a switch whose button changes marks itself stale and fires no wiring.', SW,
  """      var set = SwitchButtonWdgt.prototype._setToggleStateNoSettle;
      if (typeof set !== 'function') throw new Error('no _setToggleStateNoSettle');
      if (SwitchButtonWdgt.prototype.producesPinKind !== 'numerical') throw new Error('a switch produces ' + SwitchButtonWdgt.prototype.producesPinKind);
      SwitchButtonWdgt.prototype._setToggleStateNoSettle = function () {
        var me = this; this.wiring = function () { return { fire: function () { world.dataflow.markStale(me); } }; };
        try { return set.apply(this, arguments); } finally { delete this.wiring; }
      };"""),
 ('2', 'a-switch-tells-nothing-of-its-button', 'a switch whose button changes tells the dataflow nothing.', SW,
  """      var set = SwitchButtonWdgt.prototype._setToggleStateNoSettle;
      if (typeof set !== 'function') throw new Error('no _setToggleStateNoSettle');
      if (SwitchButtonWdgt.prototype.producesPinKind !== 'numerical') throw new Error('a switch produces ' + SwitchButtonWdgt.prototype.producesPinKind);
      SwitchButtonWdgt.prototype._setToggleStateNoSettle = function () {
        this.wiring = function () { return { fire: function () {} }; };
        try { return set.apply(this, arguments); } finally { delete this.wiring; }
      };"""),
 ('2', 'a-switchs-menu-gains-no-connection-rows', "a switch's menu does not end with its wiring's rows.", SW,
  """      if (!Object.prototype.hasOwnProperty.call(SwitchButtonWdgt.prototype, 'addWidgetSpecificMenuEntries')) throw new Error('a switch has no menu rows of its own');
      SwitchButtonWdgt.prototype.addWidgetSpecificMenuEntries = function (opener, menu) { return Widget.prototype.addWidgetSpecificMenuEntries.call(this, opener, menu); };"""),
]
os.makedirs(out, exist_ok=True)
for unit, slug, says, needs, body in plants:
    name = 'u%s-%s.js' % (unit, slug)
    open(os.path.join(out, name), 'w').write(T % dict(unit=unit, says=says, name=name, needs=needs, body=body, head=HEADS.get(slug, '')))
print(len(plants), 'plants written')
