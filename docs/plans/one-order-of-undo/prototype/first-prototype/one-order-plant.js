// THE PROTOTYPE OF "ONE ORDER OF UNDO" (the unification survey's §1, what is left of it), on TODAY's build, no source
// change: a page plant. Three things, each a rule the real change would state once:
//
//   1. EVERY STEP IS STAMPED by one counter, whichever of the three histories keeps it (a text's states, a drawing's
//      steps, a surface's steps): when it is recorded, when it is taken back, when it is taken again.
//   2. AN UNDO TAKES THE NEWEST STEP IN REACH, a redo the one taken back last. The reach is what is selected, where it
//      keeps steps of its own (a text, a panel, a drawing), and the surface it stands on. Today the first of the two
//      that has any step takes every key, so a move and the typing around it never undo in the order they happened.
//      While a caret is live the keys stay the caret's, as today.
//   3. A MOVE BETWEEN TWO SURFACES IS ONE STEP, kept by both: an undo on either puts the widget back where it stood
//      on the surface it left, a redo where it came to stand on the other.
//
// A text with no caret live is taken back a whole EDIT at a time (textBy: 'edit', the default): every state its newest
// edit left goes in one undo, as the nudges of one run do; inside the text, its caret live, the keys go on taking
// back a state at a time, as today. With textBy: 'state' a text with no caret is taken back to the state before its
// letters last changed (states that only moved the caret are passed over: with no caret they show nothing).
//
// Rides the plant rail (--prelude=<abs>/one-order-plant.js), or is injected into a page and installed by hand
// (OneOrder.install()). Prints "ONE_ORDER installed" once applied. OneOrder.opts turns each rule off:
//   order: false     rule 2 off (the resolver as it stands today)
//   between: false   rule 3 off
//   reach: 'page'    the reach is EVERYTHING ON THE PAGE the selection stands on (the outermost surface under it, short
//                    of a window's edge: a slide's page, the desktop): that surface, and every text and panel standing
//                    in it that keeps steps, whichever is selected. With 'selected' (the default) it is what is
//                    selected and the surface it stands on.
;(function () {
  var clock = 0;
  var tick = function () { return ++clock; };
  var OneOrder = window.OneOrder = { log: [], opts: Object.assign({ order: true, between: true, textBy: 'edit', reach: 'selected' }, window.ONE_ORDER_OPTS || {}), installed: false, verbNow: undefined };
  var say = function (line) { OneOrder.log.push(line); };

  // ---- when was the newest step a keeper can take (back: for an undo; else for a redo)? -1 with none
  var textAt = function (text, back) {
    if (back) {
      var h = text.undoHistory || [];
      if (h.length < 2) return -1;
      var i = h.length - 1, top = h[i];
      while (i > 0 && h[i - 1].textContent === top.textContent) i--;
      return i === 0 ? -1 : (h[i].at || 0);
    }
    var r = text.redoHistory || [];
    for (var j = r.length - 1; j >= 0; j--) if (r[j].textContent !== text.text) return r[j].at || 0;
    return -1;
  };
  var atOf = function (keeper, back) {
    if (keeper instanceof StringWdgt) return textAt(keeper, back);
    if (typeof DrawingHistory !== 'undefined' && keeper._history instanceof DrawingHistory) {
      var list = back ? keeper._history.undoSteps : keeper._history.redoSteps;
      return list.length ? (list[list.length - 1].at || 0) : -1;
    }
    if (keeper._surfaceHistory instanceof SurfaceHistory) {
      var h = keeper._surfaceHistory;
      var step = h._newestOf(back ? h.undoSteps : h.redoSteps, function (each) { return !each.widget.destroyed && h._canBeTaken(each, keeper, back); });
      return step ? (step.at || 0) : -1;
    }
    if (keeper instanceof PanelWdgt) return -1;
    return keeper[back ? 'canUndo' : 'canRedo']() ? 0 : -1;
  };
  OneOrder.atOf = atOf;

  // ---- the reach: what is selected, where it answers the protocol, and the surface it stands on
  // THE PAGE a widget stands in: the outermost surface at or above it, short of a window's edge; undefined with none
  var pageOf = function (aWdgt) {
    var each = aWdgt, page;
    while (each) {
      if (each.takesMarks()) page = each;
      if (each.isFrame && each.isFrame()) break;
      each = each.parent;
    }
    return page;
  };
  // every widget standing in `page`, at any depth short of a window's edge, that answers the undo protocol
  var keepersIn = function (page) {
    var found = [];
    var walk = function (w) {
      for (var i = 0; i < w.children.length; i++) {
        var child = w.children[i];
        if (child === world.hand || (child.isFrame && child.isFrame())) continue;
        if (child.undo && child.canUndo) found.push(child);
        walk(child);
      }
    };
    walk(page);
    return found;
  };
  var reachOf = function (aWorld, hostWindow) {
    var focus = aWorld.editableEditorFocus(hostWindow);
    if (!focus) return undefined;
    var keepers = [];
    if (OneOrder.opts.reach === 'page') {
      var page = pageOf(focus);
      if (page && !(typeof DrawingHistory !== 'undefined' && page._history instanceof DrawingHistory)) {
        keepers = [page].concat(keepersIn(page));
        if (focus.undo && keepers.indexOf(focus) < 0) keepers.push(focus);
        return { focus: focus, keepers: keepers, todaySurface: focus.surfaceTakingMarksOnMe() };
      }
    }
    if (focus.undo) keepers.push(focus);
    var todaySurface = focus.surfaceTakingMarksOnMe();
    var stoodOn = todaySurface === focus ? (focus.parent ? focus.parent.surfaceTakingMarksOnMe() : undefined) : todaySurface;
    if (stoodOn && stoodOn.undo && keepers.indexOf(stoodOn) < 0) keepers.push(stoodOn);
    return { focus: focus, keepers: keepers, todaySurface: todaySurface };
  };
  var keeperFor = function (aWorld, hostWindow, back) {
    if (aWorld.caret && (!hostWindow || (hostWindow.contents && hostWindow.contents.isAncestorOf(aWorld.caret.target)))) return aWorld.caret;
    var reach = reachOf(aWorld, hostWindow);
    if (!reach) return undefined;
    var pick = function (forBack) {
      var best, bestAt = -1;
      reach.keepers.forEach(function (k) { var at = atOf(k, forBack); if (at > bestAt) { best = k; bestAt = at; } });
      return best;
    };
    var best = pick(back) || pick(!back);
    if (best) return best;
    if (reach.todaySurface && reach.todaySurface.undo) return reach.todaySurface;
    return reach.focus.undo ? reach.focus : undefined;
  };
  OneOrder.keeperFor = keeperFor;

  OneOrder.install = function () {
    if (OneOrder.installed) return;
    OneOrder.installed = true;

    // ---- 1. the stamps
    var SH = SurfaceHistory.prototype;
    var shRecord = SH._record, shUndo = SH.takeForUndo, shRedo = SH.takeForRedo, shPlaced = SH.recordPlaced;
    SH._record = function (step) { step.at = tick(); return shRecord.call(this, step); };
    SH.recordPlaced = function (w, kept, inARun) { var step = shPlaced.call(this, w, kept, inARun); if (step) step.at = tick(); return step; };
    SH.takeForUndo = function (surface) { var step = shUndo.call(this, surface); if (step) step.at = tick(); return step; };
    SH.takeForRedo = function (surface) { var step = shRedo.call(this, surface); if (step) step.at = tick(); return step; };

    // A NOTE'S FIRST EDIT IS PART OF ITS MAKING: the text the text tool opens (PanelWdgt.openPendingText) is a step of
    // its surface, taken back with its letters; the letters typed in that first edit are no steps once it ends, so no
    // undo leaves an empty note standing on the page
    {
      var editEnded = TextWdgt.prototype.noteEditEnded;
      TextWdgt.prototype.noteEditEnded = function () {
        var first = this.boxFollowsItsLetters;
        var answer = editEnded.apply(this, arguments);
        if (first) this.forgetUndoHistory();
        return answer;
      };
    }
    var ST = StringWdgt.prototype;
    var push = ST.pushUndoState, popU = ST.popUndoState, popR = ST.popRedoState;
    // THE EDIT a state is pushed in: the live caret's, one number a caret; a state pushed with no caret on the text
    // (a program's) is an edit of its own
    var caretSerial = new WeakMap(), serial = 0;
    var editNow = function (text) {
      var caret = world.caret;
      if (!caret || caret.target !== text) return ++serial;
      if (!caretSerial.has(caret)) caretSerial.set(caret, ++serial);
      return caretSerial.get(caret);
    };
    ST.pushUndoState = function (slot, first) {
      var answer = push.call(this, slot, first);
      var top = this.undoHistory[this.undoHistory.length - 1];
      if (top && top.at === undefined) { top.at = tick(); top.edit = editNow(this); }
      return answer;
    };
    ST.popUndoState = function () { var popped = popU.call(this); if (popped) popped.at = tick(); return popped; };
    ST.popRedoState = function (slot) { var popped = popR.call(this, slot); if (popped) popped.at = tick(); return popped; };

    // a text with no caret live: back to the state before its letters last changed, and forward the same way
    var stUndo = ST.undo, stRedo = ST.redo;
    ST.undo = function () {
      if ((world.caret && world.caret.target === this) || textAt(this, true) < 0) return stUndo.call(this);
      var now = this.text, h;
      if (OneOrder.opts.textBy === 'edit') {
        // every state of the newest edit goes, and of the one before it while the letters still read the same
        do {
          h = this.undoHistory;
          var edit = h[h.length - 1].edit;
          while (this.undoHistory.length > 1 && this.undoHistory[this.undoHistory.length - 1].edit === edit) this.popUndoState();
          h = this.undoHistory;
        } while (h.length > 1 && h[h.length - 1].textContent === now);
      } else {
        while (this.undoHistory.length > 1) { this.popUndoState(); if (this.undoHistory[this.undoHistory.length - 1].textContent !== now) break; }
      }
      this.setText(this.undoHistory[this.undoHistory.length - 1].textContent);
    };
    ST.redo = function () {
      if ((world.caret && world.caret.target === this) || textAt(this, false) < 0) return stRedo.call(this);
      var now = this.text, state;
      if (OneOrder.opts.textBy === 'edit') {
        // every state of the edit taken back last comes again, and of the next while the letters still read the same
        do {
          var r = this.redoHistory, edit = r[r.length - 1].edit;
          while (this.redoHistory.length > 0 && this.redoHistory[this.redoHistory.length - 1].edit === edit) state = this.popRedoState();
        } while (this.redoHistory.length > 0 && state.textContent === now);
        this.setText(state.textContent);
      } else {
        while (this.redoHistory.length > 0) { state = this.popRedoState(); if (state.textContent !== now) { this.setText(state.textContent); break; } }
      }
    };

    // ---- 2. the resolver
    var W = WorldWdgt.prototype;
    var undoSubject = W.undoSubject;
    W.undoSubject = function (hostWindow) {
      if (!OneOrder.opts.order) return undoSubject.call(this, hostWindow);
      return keeperFor(this, hostWindow, OneOrder.verbNow !== 'redo');
    };
    W.redoSubject = function (hostWindow) {
      if (!OneOrder.opts.order) return undoSubject.call(this, hostWindow);
      return keeperFor(this, hostWindow, false);
    };
    var pressKey = W.pressKey;
    W.pressKey = function (key, code, shiftKey, ctrlKey, altKey, metaKey) {
      OneOrder.verbNow = CaretWdgt.historyVerbFor(key, code, shiftKey, ctrlKey, altKey, metaKey, this.user.keyboardFamily);
      try { return pressKey.call(this, key, code, shiftKey, ctrlKey, altKey, metaKey); } finally { OneOrder.verbNow = undefined; }
    };
    var rows = CoreCommands.rows;
    CoreCommands.rows = function () {
      var all = rows.call(this);
      if (OneOrder.opts.order && all.redo) all.redo = { does: 'redo', subject: 'redoSubject', onlyWhile: 'canRedo' };
      return all;
    };
    var keep = W._keepEditingOnScreenNoSettle;
    W._keepEditingOnScreenNoSettle = function () {
      var answer = keep.call(this);
      if (OneOrder.opts.order) {
        var u = this.undoSubject(), r = this.redoSubject();
        var seen = (u ? u.canUndo() === true : false) + ' ' + (r ? r.canRedo() === true : false);
        if (seen !== this.__oneOrderSeen) { this.__oneOrderSeen = seen; if (this.dataflow) this.dataflow.markNonValueChange(this); }
      }
      return answer;
    };

    // ---- 3. a move between two surfaces is one step, kept by both
    var canBeTaken = SH._canBeTaken;
    SH._canBeTaken = function (step, surface, back) {
      if (step.kind !== 'moved') return canBeTaken.call(this, step, surface, back);
      var here = back ? step.to : step.from, there = back ? step.from : step.to;
      return !here.surface.destroyed && !there.surface.destroyed && typeof there.surface._addNoSettle === 'function'
        && (there.surface === world || there.surface.root() === world) && this._stands(step.widget, here.surface);
    };
    var swapMoved = function (step, back, takenBy) {
      var here = back ? step.to : step.from, there = back ? step.from : step.to;
      if (here.surface.placeOf) here.place = here.surface.placeOf(step.widget);
      // a holder that keeps places gets the widget back as it kept it; one that places what it is given (a document's
      // flow, a folder) is handed it, as a drop hands it
      if (there.place && typeof there.surface._putBackOnNoSettle === 'function') there.surface._putBackOnNoSettle({ widget: step.widget, kept: { place: there.place, aspects: there.surface._placeAspects() } });
      else there.surface._addNoSettle(step.widget._enclosingIslandFigure());
      var other = takenBy === step.from.surface ? step.to.surface : step.from.surface;
      var h = other._surfaceHistory;
      if (h) {
        var out = back ? h.undoSteps : h.redoSteps, into = back ? h.redoSteps : h.undoSteps;
        var at = out.indexOf(step);
        if (at >= 0) { out.splice(at, 1); into.push(step); }
      }
      say((back ? 'undo' : 'redo') + ' of a move between surfaces');
    };
    var P = PanelWdgt.prototype;
    P._undoNoSettle = function () {
      if (!this.canUndo()) throw new Refusal('Nothing\nto undo');
      if (this.aStrokeIsOpenOnMe()) throw new Refusal('A stroke is\nunder way');
      var step = this._surfaceHistory.takeForUndo(this);
      if (step.kind === 'made') this._takeOffNoSettle(step);
      else if (step.kind === 'removed') this._putBackOnNoSettle(step);
      else if (step.kind === 'moved') swapMoved(step, true, this);
      else this._swapPlaceOfNoSettle(step);
    };
    P._redoNoSettle = function () {
      if (!this.canRedo()) throw new Refusal('Nothing\nto redo');
      if (this.aStrokeIsOpenOnMe()) throw new Refusal('A stroke is\nunder way');
      var step = this._surfaceHistory.takeForRedo(this);
      if (step.kind === 'made') this._putBackOnNoSettle(step);
      else if (step.kind === 'removed') this._takeOffNoSettle(step);
      else if (step.kind === 'moved') swapMoved(step, false, this);
      else this._swapPlaceOfNoSettle(step);
    };
    var AP = ActivePointerWdgt.prototype;
    // whether the surface a widget is lifted off keeps its steps is read AT THE LIFT, while it still stands there (a
    // window standing on the desktop is no step of it, and is no such window once it stands elsewhere)
    var aboutToLift = AP.noteAboutToLift;
    AP.noteAboutToLift = function (aWdgt) {
      var answer = aboutToLift.apply(this, arguments);
      var stood = this.liftedFrom;
      if (stood) stood.keptSteps = !!(stood.surface.keepsStepsOf && stood.surface.keepsStepsOf(stood.widget));
      return answer;
    };
    var drop = AP.drop;
    AP.drop = function (forcedTarget) {
      var carrying = this.isThisPointerFloatDraggingSomething();
      var stood = this.liftedFrom, wasNew = this.carryingANewWidget;
      var answer = drop.call(this, forcedTarget);
      if (OneOrder.opts.between && carrying && stood && !wasNew && !stood.widget.destroyed) {
        var now = stood.widget._parentThroughIslands();
        var rests = (world.binWdgt && world.binWdgt.holds(stood.widget)) || (world.shelfWdgt && world.shelfWdgt.holds(stood.widget));
        if (rests) {
          // A DRAG TO THE BIN IS A REMOVAL, the step a close of the widget leaves: an undo on the surface it left puts
          // it back as it stood, a redo sends it to the bin again; and that surface is the focus, as after a close
          if (stood.keptSteps) {
            (stood.surface._surfaceHistory || (stood.surface._surfaceHistory = new SurfaceHistory))._record({ widget: stood.widget, kind: 'removed', kept: { place: stood.place, aspects: stood.surface._placeAspects() } });
            world._setEditorFocusNoSettle(stood.surface);
            say('a drag to the bin recorded as a removal, by the surface left');
          }
        } else if (now && now !== stood.surface) {
          var w = stood.widget;
          var fromKeeps = !!stood.keptSteps;
          var toKeeps = !!(now.keepsStepsOf && now.keepsStepsOf(w));
          if (fromKeeps || toKeeps) {
            var step = { widget: w, kind: 'moved', from: { surface: stood.surface, place: stood.place }, to: { surface: now, place: undefined } };
            if (fromKeeps) (stood.surface._surfaceHistory || (stood.surface._surfaceHistory = new SurfaceHistory))._record(step);
            if (toKeeps) (now._surfaceHistory || (now._surfaceHistory = new SurfaceHistory))._record(step);
            say('a move between surfaces recorded (' + (fromKeeps ? 'by the one left' : '') + (fromKeeps && toKeeps ? ' and ' : '') + (toKeeps ? 'by the one reached' : '') + ')');
          }
        }
      }
      return answer;
    };

    console.log('ONE_ORDER installed');
  };

  // a drawing's history is in a part that may arrive later: stamped once its class is in the page
  var drawingHooked = false;
  var hookDrawing = function () {
    if (drawingHooked || typeof DrawingHistory === 'undefined') return;
    drawingHooked = true;
    var DH = DrawingHistory.prototype;
    var record = DH.record, dUndo = DH.takeForUndo, dRedo = DH.takeForRedo;
    DH.record = function (step) { step.at = tick(); return record.call(this, step); };
    DH.takeForUndo = function () { var step = dUndo.call(this); if (step) step.at = tick(); return step; };
    DH.takeForRedo = function () { var step = dRedo.call(this); if (step) step.at = tick(); return step; };
  };

  // on the plant rail: installed as soon as what it hooks is in the page
  var needs = ['SurfaceHistory', 'StringWdgt', 'TextWdgt', 'WorldWdgt', 'PanelWdgt', 'ActivePointerWdgt', 'CaretWdgt', 'CoreCommands', 'Refusal'];
  var polls = 0;
  var timer = setInterval(function () {
    hookDrawing();
    if (!OneOrder.installed) {
      for (var i = 0; i < needs.length; i++) if (typeof window[needs[i]] === 'undefined') { if (++polls > 24000) { clearInterval(timer); console.error('ONE_ORDER_FAILED: ' + needs[i] + ' never came'); } return; }
      try { OneOrder.install(); } catch (e) { clearInterval(timer); console.error('ONE_ORDER_FAILED ' + (e && e.stack || e)); return; }
    }
    if (drawingHooked) clearInterval(timer);
  }, 5);
})();
