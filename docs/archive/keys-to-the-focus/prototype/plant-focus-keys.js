// PROTOTYPE, no source change: with no caret live, Delete / Backspace and the arrows act on the SELECTED ITEM (the
// widget wearing the selection ring, never the page being edited itself), and a surface that keeps steps takes
// back a delete. Installed at document start through the runners' --prelude= rail.
//   Delete, Backspace   the item goes to the bin, as the menu's "Delete" row sends it (Widget.close); the surface
//                       it stood on keeps a REMOVED step with its place; the surface becomes the focus
//   an arrow            the item moves 1 px (10 with Shift), a PLACED step of its surface
//   undo of a removed step puts the widget back as the surface kept it (what a made step's redo does);
//   its redo sends it to the bin again (what a made step's undo does)
;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof PanelWdgt === 'undefined' || typeof SurfaceHistory === 'undefined' ||
        typeof BrowserInputBridge === 'undefined' || typeof Point === 'undefined') return;
    clearInterval(t);
    var W = WorldWdgt.prototype, P = PanelWdgt.prototype, H = SurfaceHistory.prototype, B = BrowserInputBridge.prototype;
    var ARROWS = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] };

    W._protoKeyItem = function () {
      if (this.caret) return undefined;
      var item = this._widgetBeingEdited();
      if (!item) return undefined;
      if (item.providesAmenitiesForEditing && item.isInEditMode()) return undefined;   // the page itself, selected
      return item;
    };
    W._protoKeyAct = function (key, shift, ctrl, alt, meta) {
      if (ctrl || alt || meta) return undefined;
      if (!this._protoKeyItem()) return undefined;
      if (key === 'Delete' || key === 'Backspace') return 'delete';
      if (ARROWS[key]) return 'nudge';
      return undefined;
    };
    var origProcess = W.processKeyDownAsFocusVerb;
    W.processKeyDownAsFocusVerb = function (key, code, shift, ctrl, alt, meta) {
      var act = this._protoKeyAct(key, shift, ctrl, alt, meta);
      if (!act) return origProcess.apply(this, arguments);
      var item = this._protoKeyItem(), stood = SurfaceHistory.standingOf(item);
      if (act === 'delete') {
        item.close();
        if (stood) {
          stood.surface.noteWidgetRemovedFromMe(stood.widget, stood.place);
          this._setEditorFocusNoSettle(stood.surface);
        }
      } else {
        var d = ARROWS[key], by = shift ? 10 : 1, figure = item._enclosingIslandFigure();
        figure.moveTo(figure.position().add(new Point(d[0] * by, d[1] * by)));
        SurfaceHistory.notePlacedAgain(stood);
      }
      console.log('FOCUS_KEYS acted: ' + act + ' by ' + key + ' on a ' + item.constructor.name);
    };
    var origActs = B._aKeyboardReceiverActsOnAsCommand;
    B._aKeyboardReceiverActsOnAsCommand = function (event) {
      return origActs.call(this, event) || !!this.world._protoKeyAct(event.key, event.shiftKey, event.ctrlKey, event.altKey, event.metaKey);
    };

    // a REMOVED step: {widget, made: false, removed: true, kept}
    P.noteWidgetRemovedFromMe = function (aWdgt, placeBefore) {
      if (!(this.takesMarks() && !this.keepsArrivalsAsPaint())) return;
      (this._surfaceHistory || (this._surfaceHistory = new SurfaceHistory())).recordRemoved(aWdgt, { place: placeBefore, aspects: this._placeAspects() });
    };
    H.recordRemoved = function (aWdgt, kept) { this._record({ widget: aWdgt, made: false, removed: true, kept: kept }); };
    H._canBeUndone = function (step, surface) { return step.removed ? this._rests(step.widget) : this._stands(step.widget, surface); };
    H.canUndo = function (surface) { var me = this; return this.undoSteps.some(function (s) { return me._canBeUndone(s, surface); }); };
    var origCanBeRedone = H._canBeRedone;
    H._canBeRedone = function (step, surface) { return step.removed ? this._stands(step.widget, surface) : origCanBeRedone.call(this, step, surface); };
    H.takeForUndo = function (surface) {
      var me = this;
      this.undoSteps = this.undoSteps.filter(function (e) { return !e.widget.destroyed; });
      var step = this._newestOf(this.undoSteps, function (e) { return me._canBeUndone(e, surface); });
      if (!step) return undefined;
      this.undoSteps.splice(this.undoSteps.indexOf(step), 1);
      this.redoSteps.push(step);
      return step;
    };
    var origUndo = P._undoNoSettle, origRedo = P._redoNoSettle;
    P._undoNoSettle = function () {
      var h = this._surfaceHistory, me = this;
      if (!this.canUndo() || this.aStrokeIsOpenOnMe()) return origUndo.call(this);
      var next = h._newestOf(h.undoSteps.filter(function (e) { return !e.widget.destroyed; }), function (e) { return h._canBeUndone(e, me); });
      if (!next || !next.removed) return origUndo.call(this);
      var step = h.takeForUndo(this), figure = step.widget._enclosingIslandFigure();
      figure._applyMoveTo(this.position().add(step.kept.place.offset));
      this._addNoSettle(figure);
      this._putBackAtNoSettle(step.widget, step.kept.place, step.kept.aspects);
    };
    P._redoNoSettle = function () {
      var h = this._surfaceHistory, me = this;
      if (!this.canRedo() || this.aStrokeIsOpenOnMe()) return origRedo.call(this);
      var next = h._newestOf(h.redoSteps.filter(function (e) { return !e.widget.destroyed; }), function (e) { return h._canBeRedone(e, me); });
      if (!next || !next.removed) return origRedo.call(this);
      var step = h.takeForRedo(this);
      step.kept = { place: this.placeOf(step.widget), aspects: this._placeAspects() };
      var focus = world.editorFocusWdgt, held = focus && step.widget._enclosingIslandFigure().isAncestorOf(focus);
      step.widget._closeNoSettle();
      if (held) world._setEditorFocusNoSettle(this);
    };
    console.log('FOCUS_KEYS_PLANT installed');
  }, 5);
})();
