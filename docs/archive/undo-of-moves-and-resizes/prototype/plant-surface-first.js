// THE PLANT, windows out and the surface asked first (made by make-plants.sh; edit proto-page.js, not this file)
'use strict';
// THE IN-PAGE PROTOTYPE of "undo takes back a move and a resize within one surface"
// (docs/archive/undo-of-moves-and-resizes/undo-of-moves-and-resizes-plan.md). Patches of the running page only; no
// source file changes. The pieces, numbered as in the plan's section 4:
//   1. A STEP: a surface's history holds steps {widget, before, after}; a place of undefined is "nowhere on me".
//      A widget MADE has before undefined; a widget PLACED again (moved, resized, turned) has the place it left.
//   2. A PLACE: where a widget's figure stands on a surface (Proto.placeOf), put back by Proto.putAt.
//   3. THE HAND tells the surface at the drop of a widget that stood on that same surface when lifted.
//   4. A HANDLE (move, resize, rotate; a window's grip) keeps its target's place at the press and tells the
//      surface at the end of its drag.
//   5. AN UNDO of a placed step puts the widget back where the step found it and keeps where it stood for the
//      redo; a redo is the same act the other way.
// Proto.opts chooses among the readings the plan's decisions table lists, so each is measured.
window.Proto = {
  log: [],
  opts: {
    keep: 'record',     // 'record': a place keeps the holder's own record of the box where it keeps one; 'pixels': the pixel box alone
    order: true,        // a place keeps which sibling stood right behind the widget, and an undo restores it
    turn: true,         // a place keeps the widget's turn, so a rotation by the handle is a step
    windows: true,      // a window's move and resize are steps of the surface it stands on
    icons: true,        // a desktop icon's move is a step
    restore: 'changed', // 'changed': a step keeps, and an undo restores, only what its gesture changed (where, size, turn, order); 'whole': the whole place
    madeRedo: 'place',  // 'place': a made widget's redo puts it back at its kept place, record and all; 'today': at its pixel offset
    unchanged: 'none',  // 'none': a gesture that leaves the place as it was records no step; 'step': it records one
    supersede: true,    // a place put back supersedes what a gesture left waiting on the widget: a write not yet applied (a handle's are deferred) and the re-record its drag's end asked for
    subject: 'focus-first', // what the undo keys act on with no caret live: 'focus-first' (the product's resolver: the selected widget where it keeps a step of its own, a text's typing, else its surface) or 'surface-first' (the surface under the selection where it has a step, else the selected widget)
  },
  say(s) { Proto.log.push(s); },
  name(w) { return w ? (w === world ? 'the desktop' : w.constructor.name) : 'nothing'; },
  excluded(w) {
    if (!Proto.opts.windows && w.isFrame && w.isFrame()) return 'a window';
    if (!Proto.opts.icons && w.isDesktopIcon && w.isDesktopIcon()) return 'an icon';
    return undefined;
  },
  keepsSteps(surface) { return !!(surface && surface.noteWidgetMadeOnMe && surface.takesMarks && surface.takesMarks() && !surface.keepsMarksAsPaint()); },

  // WHERE `w` STANDS ON `surface`, or is about to once a pending write settles (a handle's writes are deferred)
  placeOf(surface, w) {
    const fig = w._enclosingIslandFigure();
    const pos = fig.desiredPosition || fig.position();
    const ext = fig.desiredExtent || fig.extent();
    const spec = fig.layoutSpec;
    let record;
    if (Proto.opts.keep === 'record' && surface.consumesFractionalGeometryOf(fig)) {
      // the surface keeps a record of this figure's box. The record that STANDS is the truth; where none stands yet
      // (the fill drain has not recorded it), or one is about to be re-taken (a handle's drag, a pending write), it
      // is the record the next drain will take: the box about to stand, in my box.
      const standing = spec && spec.isStretchElement && spec.isStretchElement() && !spec.provisional && !world.pendingFractionalReRecords.has(w) && !fig.desiredPosition && !fig.desiredExtent;
      if (standing) record = { l: spec.leftFraction, t: spec.topFraction, r: spec.rightFraction, b: spec.bottomFraction };
      else {
        const h = surface.bounds;
        record = { l: (pos.x - h.left()) / h.width(), t: (pos.y - h.top()) / h.height(), r: (pos.x + ext.x - h.left()) / h.width(), b: (pos.y + ext.y - h.top()) / h.height(), derived: true };
      }
    }
    const sibs = surface.children; const i = sibs.indexOf(fig);
    return {
      offset: pos.subtract(surface.position()), extent: ext, record,
      degrees: w.rotationDegrees(),
      inner: fig !== w ? (w.desiredExtent || w.extent()) : undefined,
      behind: i > 0 ? sibs[i - 1] : null,
    };
  },
  samePlace(a, b) {
    if (!a || !b) return a === b;
    if (!a.offset.equals(b.offset) || !a.extent.equals(b.extent)) return false;
    if (Proto.opts.turn && a.degrees !== b.degrees) return false;
    if (Proto.opts.order && a.behind !== b.behind) return false;
    return true;
  },
  // WHAT DIFFERS between two places: 'where' (the top left), 'size', 'turn', 'order'
  changedBetween(a, b) {
    const out = [];
    if (!a.offset.equals(b.offset)) out.push('where');
    if (!a.extent.equals(b.extent) || !(a.inner || a.extent).equals(b.inner || b.extent)) out.push('size');     // the figure's box, and what it holds where an island turns it
    if (Proto.opts.turn && a.degrees !== b.degrees) out.push('turn');
    if (Proto.opts.order && a.behind !== b.behind) out.push('order');
    return out;
  },
  // THE PART of a place that `aspects` names: what a step keeps, and what an undo reads before it writes
  partOf(place, aspects) {
    const part = { aspects };
    if (aspects.includes('where')) { part.offset = place.offset; if (place.record) part.at = { l: place.record.l, t: place.record.t }; }
    if (aspects.includes('size')) { part.extent = place.extent; part.inner = place.inner; if (place.record) part.span = { w: place.record.r - place.record.l, h: place.record.b - place.record.t }; }
    if (aspects.includes('turn')) part.degrees = place.degrees;
    if (aspects.includes('order')) part.behind = place.behind;
    return part;
  },
  ALL: ['where', 'size', 'turn', 'order'],
  showPart(p) { return '{' + p.aspects.map((a) => a === 'where' ? 'where @' + p.offset.toString() + (p.at ? ' rec ' + p.at.l.toFixed(4) + ' ' + p.at.t.toFixed(4) : '') : a === 'size' ? 'size ' + p.extent.toString() + (p.span ? ' span ' + p.span.w.toFixed(4) + ' ' + p.span.h.toFixed(4) : '') : a === 'turn' ? 'turn ' + p.degrees : 'order behind=' + (p.behind ? p.behind.uniqueIDString() : 'none')).join(', ') + '}'; },
  show(p) { return p ? ('@' + p.offset.toString() + ' ' + p.extent.toString() + (p.degrees ? ' turned ' + p.degrees : '') + (p.record ? ' rec[' + [p.record.l, p.record.t, p.record.r, p.record.b].map((x) => x.toFixed(4)).join(' ') + (p.record.derived ? ' derived' : '') + ']' : '') + (Proto.opts.order ? ' behind=' + (p.behind ? p.behind.uniqueIDString() : 'none') : '')) : 'nowhere'; },

  // PUT BACK ON `surface` THE PART OF `w`'s PLACE that `part` keeps, inside the surface's settle (the undo's and the
  // redo's); every other aspect of its place stays as it stands
  putAt(surface, w, part) {
    const has = (a) => part.aspects.includes(a);
    if (has('turn') && Proto.opts.turn && w.rotationDegrees() !== part.degrees) w._setRotationDegreesNoSettle(part.degrees);
    const fig = w._enclosingIslandFigure();
    if (has('size') && fig !== w && part.inner && !(w.desiredExtent || w.extent()).equals(part.inner)) { if (Proto.opts.supersede) w.desiredExtent = undefined; w._setExtentNoSettle(part.inner); }
    if (has('where') || has('size')) {
      const now = Proto.placeOf(surface, w);
      const offset = has('where') ? part.offset : now.offset;
      const extent = has('size') ? part.extent : now.extent;
      let box = surface.position().add(offset).extent(extent);
      const recorded = (has('where') ? part.at : true) && (has('size') ? part.span : true) && now.record;
      if (recorded && surface.consumesFractionalGeometryOf(fig)) {
        let spec = fig.layoutSpec;
        if (!(spec && spec.isStretchElement && spec.isStretchElement())) { spec = new StretchLayoutSpec(); fig._setLayoutSpec(spec); }
        const l = has('where') ? part.at.l : now.record.l, t = has('where') ? part.at.t : now.record.t;
        const sw = has('size') ? part.span.w : now.record.r - now.record.l, sh = has('size') ? part.span.h : now.record.b - now.record.t;
        spec.leftFraction = l; spec.topFraction = t; spec.rightFraction = l + sw; spec.bottomFraction = t + sh; spec.provisional = false;
        if (surface === world) {
          // the desktop grants a place from its record and never a size (Widget._moveInDesktopToFractionalPosition)
          const h = surface.bounds;
          const x = spec.leftFraction > 0 ? h.left() + Math.round(spec.leftFraction * h.width()) : box.left();
          const y = spec.topFraction > 0 ? h.top() + Math.round(spec.topFraction * h.height()) : box.top();
          box = new Point(x, y).extent(extent);
        } else box = spec.grantedBoundsWithin(surface.bounds);
        spec.wasPositionedSlightlyOutsidePanel = !surface.bounds.containsRectangle(box);
        if (Proto.opts.supersede) { world.pendingFractionalReRecords.delete(w); world.pendingFractionalReRecords.delete(fig); }
      } else if (Proto.opts.supersede && surface.consumesFractionalGeometryOf(fig)) world.pendingFractionalReRecords.add(w);     // a record stands that the pixel box put back does not follow: re-taken after the flush
      if (Proto.opts.supersede) { fig.desiredPosition = undefined; fig.desiredExtent = undefined; }
      fig._setBoundsNoSettle(box);
    }
    if (has('order') && Proto.opts.order) {
      const sibs = surface.children; const i = sibs.indexOf(fig);
      if (i >= 0) {
        const j = part.behind === null ? -1 : sibs.indexOf(part.behind);
        if (part.behind === null || j >= 0) {
          const wanted = part.behind === null ? 0 : (j < i ? j + 1 : j);
          if (wanted !== i) { sibs.splice(i, 1); sibs.splice(wanted, 0, fig); WorldWdgt.noteStructureChange(); fig._fullChanged(); }
        }
      }
    }
  },

  tellPlaced(surface, w, before, how) {
    if (!Proto.keepsSteps(surface)) { Proto.say(how + ': ' + Proto.name(w) + ' on ' + Proto.name(surface) + ', which keeps no steps'); return; }
    const why = Proto.excluded(w);
    if (why) { Proto.say(how + ': ' + Proto.name(w) + ' is ' + why + ': no step'); return; }
    surface.noteWidgetPlacedOnMe(w, before, how);
  },

  install() {
    // ---- 1. the history holds steps
    const SH = SurfaceHistory.prototype;
    SH._undoable = function (step, surface) { return this._stands(step.widget, surface); };
    SH._redoable = function (step, surface) { return step.before === undefined ? this._rests(step.widget) : this._stands(step.widget, surface); };
    SH.canUndo = function (surface) { return this.undoWidgets.some((s) => this._undoable(s, surface)); };
    SH.canRedo = function (surface) { return this.redoWidgets.some((s) => this._redoable(s, surface)); };
    SH.remembers = function (w) { return this.undoWidgets.some((s) => s.widget === w) || this.redoWidgets.some((s) => s.widget === w); };
    SH.forget = function (w) { this.undoWidgets = this.undoWidgets.filter((s) => s.widget !== w); this.redoWidgets = this.redoWidgets.filter((s) => s.widget !== w); };
    SH.record = function (w, before) {
      this.undoWidgets = this.undoWidgets.filter((s) => !s.widget.destroyed);
      this.redoWidgets = [];
      this.undoWidgets.push({ widget: w, before });
      while (this.undoWidgets.length > SurfaceHistory.MAXIMUM_WIDGETS) this.undoWidgets.shift();
    };
    SH.takeForUndo = function (surface) {
      this.undoWidgets = this.undoWidgets.filter((s) => !s.widget.destroyed);
      const step = this._newestOf(this.undoWidgets, (s) => this._undoable(s, surface));
      if (!step) return undefined;
      this.undoWidgets.splice(this.undoWidgets.indexOf(step), 1);
      this.redoWidgets.push(step);
      return step;
    };
    SH.takeForRedo = function (surface) {
      this.redoWidgets = this.redoWidgets.filter((s) => !s.widget.destroyed);
      const step = this._newestOf(this.redoWidgets, (s) => this._redoable(s, surface));
      if (!step) return undefined;
      this.redoWidgets.splice(this.redoWidgets.indexOf(step), 1);
      this.undoWidgets.push(step);
      return step;
    };

    // ---- the surface
    const PW = PanelWdgt.prototype;
    PW.canRedo = function () { return !!(this._surfaceHistory && this._surfaceHistory.canRedo(this)); };
    PW.noteWidgetMadeOnMe = function (w) {
      if (!(this.takesMarks() && !this.keepsMarksAsPaint())) return;
      (this._surfaceHistory || (this._surfaceHistory = new SurfaceHistory())).record(w, undefined);
      Proto.say('made: ' + Proto.name(w) + ' on ' + Proto.name(this));
    };
    PW.noteWidgetPlacedOnMe = function (w, before, how) {
      if (!(this.takesMarks() && !this.keepsMarksAsPaint())) return;
      const now = Proto.placeOf(this, w);
      let aspects = Proto.changedBetween(before, now);
      if (Proto.opts.unchanged === 'none' && aspects.length === 0) { Proto.say((how || 'placed') + ': ' + Proto.name(w) + ' stands where it stood: no step'); return; }
      if (Proto.opts.restore === 'whole') aspects = Proto.ALL;
      (this._surfaceHistory || (this._surfaceHistory = new SurfaceHistory())).record(w, Proto.partOf(before, aspects));
      Proto.say((how || 'placed') + ': ' + Proto.name(w) + ' on ' + Proto.name(this) + ' STEP keeps ' + Proto.showPart(Proto.partOf(before, aspects)) + ' (it now stands ' + Proto.show(now) + ')');
    };
    // ---- 5. an undo and a redo: the made step as today, the placed step a swap of places
    PW._undoNoSettle = function () {
      if (!this.canUndo()) throw new Refusal('Nothing\nto undo');
      if (this.aStrokeIsOpenOnMe()) throw new Refusal('A stroke is\nunder way');
      const step = this._surfaceHistory.takeForUndo(this);
      const w = step.widget;
      if (step.before === undefined) {
        step.after = Proto.partOf(Proto.placeOf(this, w), Proto.ALL);
        const focus = world.editorFocusWdgt;
        const heldTheFocus = focus && w._enclosingIslandFigure().isAncestorOf(focus);
        w._closeNoSettle();
        if (heldTheFocus) world._setEditorFocusNoSettle(this);
        Proto.say('undo: ' + Proto.name(w) + ' to the bin');
      } else {
        step.after = Proto.partOf(Proto.placeOf(this, w), step.before.aspects);
        Proto.putAt(this, w, step.before);
        Proto.say('undo: ' + Proto.name(w) + ' put back ' + Proto.showPart(step.before) + ' (it had ' + Proto.showPart(step.after) + ')');
      }
    };
    PW._redoNoSettle = function () {
      if (!this.canRedo()) throw new Refusal('Nothing\nto redo');
      if (this.aStrokeIsOpenOnMe()) throw new Refusal('A stroke is\nunder way');
      const step = this._surfaceHistory.takeForRedo(this);
      const w = step.widget;
      if (step.before === undefined) {
        const figure = w._enclosingIslandFigure();
        const topLeft = this.position().add(step.after.offset);
        figure._applyMoveTo(topLeft);
        this._addNoSettle(figure);
        if (Proto.opts.madeRedo === 'today') figure._moveToNoSettle(topLeft);
        else Proto.putAt(this, w, step.after);     // the place as the surface kept it: its record, its turn and its order with it
        Proto.say('redo: ' + Proto.name(w) + ' put back');
      } else {
        step.before = Proto.partOf(Proto.placeOf(this, w), step.after.aspects);
        Proto.putAt(this, w, step.after);
        Proto.say('redo: ' + Proto.name(w) + ' put again ' + Proto.showPart(step.after));
      }
    };
    // ---- 3. the hand: where what it lifts stood, read before the lift resolves the figure it carries
    const W = Widget.prototype;
    const resolve0 = W._resolvePickUpFigure;
    W._resolvePickUpFigure = function () {
      const w = this._dropPolicyProxy();
      const surface = w._parentThroughIslands();
      world.hand._protoStood = (surface && Proto.keepsSteps(surface)) ? { widget: w, surface, place: Proto.placeOf(surface, w) } : undefined;
      return resolve0.apply(this, arguments);
    };
    const AP = ActivePointerWdgt.prototype;
    const grab0 = AP.grab;
    AP.grab = function (aWdgt) {
      const carrying = this.isThisPointerFloatDraggingSomething();
      const stood = this._protoStood; this._protoStood = undefined;
      if (!carrying && aWdgt !== world) {
        // a grab that came through no resolve (a program's pickUp, the re-grab of determineGrabs): read here
        const w = aWdgt._dropPolicyProxy();
        const surface = w._parentThroughIslands();
        this._protoLifted = (stood && stood.widget === w) ? stood : ((surface && Proto.keepsSteps(surface)) ? { widget: w, surface, place: Proto.placeOf(surface, w) } : undefined);
      }
      return grab0.apply(this, arguments);
    };
    const drop0 = AP.drop;
    AP.drop = function () {
      const carrying = this.isThisPointerFloatDraggingSomething();
      const lifted = this._protoLifted; this._protoLifted = undefined;
      const wasNew = this.carryingANewWidget;
      const r = drop0.apply(this, arguments);
      if (carrying && lifted && !wasNew && !lifted.widget.destroyed) {
        const home = lifted.widget._parentThroughIslands();
        if (home === lifted.surface) Proto.tellPlaced(home, lifted.widget, lifted.place, 'drop');
        else Proto.say('drop: ' + Proto.name(lifted.widget) + ' left ' + Proto.name(lifted.surface) + ' for ' + Proto.name(home) + ': no step');
      }
      return r;
    };

    // ---- 4. a handle: its target's place at the press, told at the end of its drag
    const HP = HandleWdgt.prototype;
    const press0 = HP.pressBegan;
    HP.pressBegan = function () {
      this._protoAtPress = undefined;
      if (this.target) {
        const w = this.target._dropPolicyProxy();
        const surface = w._parentThroughIslands();
        if (surface && Proto.keepsSteps(surface)) this._protoAtPress = { widget: w, surface, place: Proto.placeOf(surface, w) };
      }
      return press0.apply(this, arguments);
    };
    const end0 = HP.endOfNonFloatDrag;
    HP.endOfNonFloatDrag = function () {
      const at = this._protoAtPress; this._protoAtPress = undefined;
      const r = end0.apply(this, arguments);
      if (at && !at.widget.destroyed && at.widget._parentThroughIslands() === at.surface) Proto.tellPlaced(at.surface, at.widget, at.place, 'handle(' + this.type + ')');
      return r;
    };
    // ---- the resolver, for the reading 'surface-first' (Proto.opts.subject), asked at each call
    const WP = WorldWdgt.prototype;
    const subject0 = WP.undoSubject;
    WP.undoSubject = function (hostWindow) {
      if (Proto.opts.subject !== 'surface-first') return subject0.apply(this, arguments);
      if (this.caret && (!hostWindow || (hostWindow.contents && hostWindow.contents.isAncestorOf(this.caret.target)))) return this.caret;
      const focus = this.editableEditorFocus(hostWindow);
      if (!focus) return undefined;
      const surface = focus.surfaceTakingMarksOnMe();
      if (surface && surface.undo && (surface.canUndo() || surface.canRedo())) return surface;
      if (focus.undo && (focus.canUndo() || focus.canRedo())) return focus;
      if (surface && surface.undo) return surface;
      return focus.undo ? focus : undefined;
    };
    Proto.say('installed');
  },
};

;(function () {
  var t = setInterval(function () {
    if (typeof WorldWdgt === 'undefined' || typeof SurfaceHistory === 'undefined' || typeof ActivePointerWdgt === 'undefined' || typeof PanelWdgt === 'undefined' || typeof HandleWdgt === 'undefined' || typeof StretchLayoutSpec === 'undefined' || typeof Widget === 'undefined') return;
    clearInterval(t);
    try { Proto.opts.windows = false; Proto.opts.subject = 'surface-first'; Proto.say = function () {}; Proto.install(); console.log('MOVE_PROTO installed ' + JSON.stringify(Proto.opts)); } catch (e) { console.error('MOVE_PROTO_FAILED ' + (e && e.stack || e)); }
  }, 5);
})();
