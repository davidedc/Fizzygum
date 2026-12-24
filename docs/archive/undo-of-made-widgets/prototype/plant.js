// THE PLANT: proto-page.js (below, unchanged) followed by an installer that waits for the classes it patches.
// It rides the plant rail of every runner (--prelude=), so the whole suite plays on the prototype:
//   cd Fizzygum-tests && node scripts/run-all-headless.js --prelude=$PWD/.scratch/undo-of-made-widgets/plant.js
// Each shard prints "UNDO_PROTO installed" once: a run without that line in every shard measured nothing.
'use strict';
// THE IN-PAGE PROTOTYPE of "a surface's undo takes back any widget newly made on it"
// (docs/plans/undo-of-made-widgets/undo-of-made-widgets-plan.md). Patches of the running page only; no source
// file changes. Six pieces, numbered as in the plan's section 4:
//   1. the hand remembers, at a grab, whether what it lifts, seen through any island it rides, stood in nothing;
//   2. at the drop of a new widget, the surface it comes to stand on is told, as a mark tells it;
//   3. a creator's click placement tells the surface too, and selects what it placed (Proto.clickSelects);
//   4. what an undo acts on: the focus where it keeps a step; else the surface a stroke on the focus would mark;
//   5. an undo that takes back the widget holding the focus leaves the surface the focus;
//   6. the text tool's note is told to the surface as it is opened.
// The surface is told through today's PanelWdgt.noteMarkKept, and only where it takes marks and keeps them as
// widgets (Proto.recordsOn): the plan renames the verb and puts that rule inside it.
window.Proto = {
  log: [],
  clickSelects: true,
  newRule: 'bare',
  recordsOn(home) { return !!(home && home.noteMarkKept && home.takesMarks && home.takesMarks() && !home.keepsMarksAsPaint()); },
  tell(home, w, how) {
    const ok = Proto.recordsOn(home);
    Proto.log.push(how + ': ' + w.constructor.name + ' on ' + (home ? home.constructor.name : 'nothing') + (ok ? ' RECORDED' : ' not recorded'));
    if (ok) home.noteMarkKept(w);
  },
  install() {
    const AP = ActivePointerWdgt.prototype;
    const grab0 = AP.grab;
    AP.grab = function (aWdgt) {
      const carrying = this.isThisPointerFloatDraggingSomething();
      // NEW: what I lift, seen through any island it rides, stood in nothing. A part picked out of a turned
      // holder comes onto the hand in a FRESH island that itself stands nowhere
      // (Widget._pickOutRotatedFigureNoSettle), so the lifted figure's own parent cannot tell a new widget from a
      // moved one: Proto.newRule = 'parent' is that first reading, kept so scenarios4.js can show it wrong.
      const stoodNowhere = Proto.newRule === 'parent' ? !aWdgt.parent : !aWdgt._dropPolicyProxy().parent;
      const r = grab0.apply(this, arguments);
      if (!carrying && aWdgt !== world) { this._protoFresh = stoodNowhere; Proto.log.push('grab ' + aWdgt.constructor.name + (stoodNowhere ? ' FRESH' : ' (stood on ' + 'a parent)')); }
      return r;
    };
    const drop0 = AP.drop;
    AP.drop = function () {
      const carrying = this.isThisPointerFloatDraggingSomething();
      const payload = carrying ? this.children[0]._dropPolicyProxy() : undefined;   // the widget, never an island it rides
      const fresh = this._protoFresh;
      this._protoFresh = false;
      const r = drop0.apply(this, arguments);
      if (payload && !payload.destroyed) {
        if (fresh) Proto.tell(payload._parentThroughIslands(), payload, 'drop'); else Proto.log.push('drop of a moved ' + payload.constructor.name + ': not told');
      } else if (payload) Proto.log.push('drop: the payload was destroyed (stamped?)');
      return r;
    };
    for (const name of ['_placeIntoMyHost', '_placeForThePerson']) {
      const orig = CreatorWdgt.prototype[name];
      CreatorWdgt.prototype[name] = function () {
        const make = this._createWidgetToBeHandled; let made;
        this._createWidgetToBeHandled = function () { made = make.apply(this, arguments); return made; };
        try { return orig.apply(this, arguments); }
        finally { delete this._createWidgetToBeHandled; if (made && !made.destroyed && made.parent) { Proto.tell(made._parentThroughIslands(), made, 'click'); if (Proto.clickSelects) world.hand._focusAsAClickOnNoSettle(made); } }
      };
    }
    // 4. what an undo acts on: the focus where it keeps a step to take back or put back; else the surface a
    //    stroke on the focus would lay its mark on (the hand's climb, strokeHostOf: the first holder that takes
    //    marks, a window's edge ending it); else the focus where it answers the protocol, as today
    const us0 = WorldWdgt.prototype.undoSubject;
    WorldWdgt.prototype.undoSubject = function (hostWindow) {
      if (this.caret) return us0.call(this, hostWindow);
      const focus = this.editableEditorFocus(hostWindow);
      if (!focus) return undefined;
      if (focus.undo && (focus.canUndo() || focus.canRedo())) return focus;
      let each = focus;
      while (each) {
        if (each.takesMarks()) break;
        if (each.isFrame && each.isFrame()) { each = undefined; break; }
        each = each.parent;
      }
      if (each && each.undo) return each;
      return focus.undo ? focus : undefined;
    };
    // 5. an undo that takes back the widget holding the focus leaves the surface the focus, as a stroke's
    //    release does: the keys reach the surface again (a redo, a further undo)
    const take0 = MarkHistory.prototype.takeForUndo;
    MarkHistory.prototype.takeForUndo = function () { const t = take0.apply(this, arguments); Proto.lastTaken = t; return t; };
    const undo0 = PanelWdgt.prototype._undoNoSettle;
    PanelWdgt.prototype._undoNoSettle = function () {
      Proto.lastTaken = undefined;
      const r = undo0.apply(this, arguments);
      const taken = Proto.lastTaken, focus = world.editorFocusWdgt;
      if (taken && focus && (taken === focus || taken.isAncestorOf(focus) || taken._enclosingIslandFigure().isAncestorOf(focus))) {
        world._setEditorFocusNoSettle(this);
        Proto.log.push('undo took the focus away: the focus is now ' + this.constructor.name);
      }
      return r;
    };
    // 6. the text tool's note (PanelWdgt.openPendingText) is told to the surface as it is opened; one left empty
    //    is destroyed by its own rule, and the history drops a destroyed widget
    const open0 = PanelWdgt.prototype.openPendingText;
    PanelWdgt.prototype.openPendingText = function () {
      const before = this.children.slice();
      const r = open0.apply(this, arguments);
      const made = this.children.filter((c) => before.indexOf(c) < 0 && c instanceof TextWdgt)[0];
      if (made) Proto.tell(this, made, 'note');
      return r;
    };
  },
};

;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof CreatorWdgt === 'undefined' || typeof MarkHistory === 'undefined' || typeof ActivePointerWdgt === 'undefined' || typeof PanelWdgt === 'undefined' || typeof TextWdgt === 'undefined') return;
    clearInterval(t);
    try { Proto.install(); console.log('UNDO_PROTO installed'); } catch (e) { console.error('UNDO_PROTO_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
