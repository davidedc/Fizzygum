'use strict';
// THE IN-PAGE PROTOTYPE of "a control's drag is the hand's fifth declared meaning"
// (docs/plans/control-drag-declared-meaning/control-drag-declared-meaning-plan.md). Patches of the running page
// only; no source file changes. The pieces, as in the plan's section 3:
//   1. THE HAND'S PART. The hand maps the pointer into the plane the control names for its drag (dragPlane; the
//      control's own where it names none), takes the drag's anchor once, at the drag's first sample (what the
//      control's dragAnchorAt answers; where in the control the pointer took hold where it has none), and hands
//      every step the three: nonFloatDragging(point, anchor, travel).
//   2. THE SEVEN HANDLERS take (point, anchor, travel): none maps a pointer, none keeps an anchor.
//   3. A REMOTE (SplitGripWdgt) names its divider's plane and anchor and hands its drag on.
//   4. A DRAG BEGUN AWAY FROM THE POINTER (a slider's track press) is handed the point its caller already holds in
//      the control's plane, and is never mapped again.
// The hand's two fields keep their OLD names here (nonFloatDragPositionWithinWdgtAtStart holds the anchor,
// previousNonFloatDraggingPos the previous point in the drag's plane), so the three methods that clear them are
// left alone; the plan renames them.
// Each handler is REBUILT FROM ITS OWN COMPILED TEXT with the mapping expression replaced, so every line the plan
// does not change is the product's own; a replacement that does not apply exactly once throws, and the plant fails.
window.DragProto = {
  // fault: '' for the prototype as designed; a class name (or 'teleport') puts that control's anchor 3 px off, to
  // count the tests that notice a wrong seam on that control; 'raw' hands every control the screen point unmapped
  opts: { fault: '' },
  ran: new Set(),
  testName() {
    const player = window.world && world.automator && world.automator.player;
    return (player && player.nameOfTestBeingPlayed) || 'no-test';
  },
  // one line per (what, test) per page: which tests run which control's drag
  noteRan(what) {
    const key = what + ' ' + DragProto.testName();
    if (DragProto.ran.has(key)) return;
    DragProto.ran.add(key);
    console.log('DRAG_PROTO_RAN ' + key);
  },
  off(anchor, control, isTeleport) {
    const f = DragProto.opts.fault;
    if (!f) return anchor;
    if (f === 'raw') return anchor;
    const hit = isTeleport ? f === 'teleport' : (f !== 'teleport' && control instanceof window[f]);
    if (!hit || anchor == null) return anchor;
    return typeof anchor === 'number' ? anchor + 3 : anchor.add(new Point(3, 3));
  },
  // a method rebuilt from its compiled text: `edits` are [from, to] pairs, each of which must apply exactly once
  rebuilt(cls, name, signature, edits) {
    let src = String(cls.prototype[name]);
    const head = /^function \w*\([^)]*\)/;
    if (!head.test(src)) throw new Error(cls.name + '.' + name + ': no function head');
    if (signature) src = src.replace(head, 'function ' + name + '(' + signature + ')');
    for (const [from, to] of edits) {
      const parts = src.split(from);
      if (parts.length !== 2) throw new Error(cls.name + '.' + name + ': ' + (parts.length - 1) + ' occurrence(s) of ' + JSON.stringify(from));
      src = parts.join(to);
    }
    const code = src.split('\n').filter((l) => !/^\s*\/\//.test(l)).join('\n');
    if (signature) for (const old of ['nonFloatDragPositionWithinWdgtAtStart', 'deltaDragFromPreviousCall', 'ignored_grabPointInMe', 'screenPointToMyPlane(pos']) {
      if (code.includes(old)) throw new Error(cls.name + '.' + name + ': the rebuilt text still reads ' + old);
    }
    return (0, eval)('(' + src + ')');
  },

  install() {
    const P = DragProto;
    const H = ActivePointerWdgt.prototype;

    // ---- 1. the hand's part
    // THE POINTER, at `screenPoint`, IN THE PLANE THE DRAG I HOLD IS MEASURED IN: the plane the dragged widget names
    // (dragPlane), its own where it names none; undefined where it names one and stands in none
    H._pointInDragPlane = function (screenPoint) {
      const control = this.nonFloatDraggedWdgt;
      // the fault 'raw': the hand hands the screen point unmapped (the one mistake left to make, at one site)
      if (DragProto.opts.fault === 'raw') return screenPoint;
      const plane = control.dragPlane != null ? control.dragPlane() : control;
      return plane != null ? plane.screenPointToMyPlane(screenPoint) : undefined;
    };
    // THE ANCHOR OF THE DRAG I HOLD, which begins with the pointer at `screenPoint`: what the dragged widget says
    // (dragAnchorAt), or, where it says nothing, where in it the pointer took hold
    H._anchorOfADragBeginningAt = function (screenPoint) {
      const point = this._pointInDragPlane(screenPoint);
      if (point == null) return undefined;
      const control = this.nonFloatDraggedWdgt;
      const anchor = control.dragAnchorAt != null ? control.dragAnchorAt(point) : point.subtract(control.position());
      return P.off(anchor, control, false);
    };
    // ONE STEP OF THE DRAG I HOLD, the pointer at `point` in the drag's plane
    H._stepNonFloatDragTo = function (point) {
      if (!this.mouseButton) return undefined;
      let travel;
      if (this.previousNonFloatDraggingPos != null) travel = point.subtract(this.previousNonFloatDraggingPos);
      this.previousNonFloatDraggingPos = point;
      const control = this.nonFloatDraggedWdgt;
      if (typeof control.nonFloatDragging !== 'function') return undefined;
      P.noteRan(control.constructor.name);
      return control.nonFloatDragging(point, this.nonFloatDragPositionWithinWdgtAtStart, travel);
    };
    // determineGrabs, from its own compiled text: the anchor asked of the control, and the step handed on
    {
      let src = String(H.determineGrabs);
      const a = 'this.nonFloatDragPositionWithinWdgtAtStart = this.nonFloatDraggedWdgt.screenPointToMyPlane(pos).subtract(this.nonFloatDraggedWdgt.position());';
      if (src.split(a).length !== 2) throw new Error('determineGrabs: the anchor line was not found once');
      src = src.replace(a, 'this.nonFloatDragPositionWithinWdgtAtStart = this._anchorOfADragBeginningAt(pos);');
      const step = /if \(this\.mouseButton\) \{\s*if \(this\.previousNonFloatDraggingPos != null\) \{[\s\S]*?base\.nonFloatDragging\(this\.nonFloatDragPositionWithinWdgtAtStart, pos, deltaDragFromPreviousCall\) : void 0;\s*\}/;
      if (!step.test(src)) throw new Error('determineGrabs: the step block was not found');
      src = src.replace(step, 'var protoPoint = this._pointInDragPlane(pos); if (protoPoint != null) { return this._stepNonFloatDragTo(protoPoint); }');
      if (src.includes('deltaDragFromPreviousCall = ')) throw new Error('determineGrabs: the old step is still there');
      H.determineGrabs = (0, eval)('(' + src + ')');
    }
    // ---- 4. a drag begun away from the pointer: `point` is in the control's plane already
    H.nonFloatDragWdgtFarAwayToHere = function (wdgtFarAway, point) {
      const mouseOverNew = new Set(wdgtFarAway.allParentsBottomToTop());
      this.previousNonFloatDraggingPos = wdgtFarAway.center();
      this.nonFloatDragPositionWithinWdgtAtStart = P.off((new Point(wdgtFarAway.width() / 2, wdgtFarAway.height() / 2)).round(), wdgtFarAway, true);
      const previouslyDragged = this.nonFloatDraggedWdgt;
      this.nonFloatDraggedWdgt = wdgtFarAway;
      this._tellPointerStateChanged([previouslyDragged, wdgtFarAway]);
      P.noteRan('teleport');
      this._stepNonFloatDragTo(point);
      return this._dispatchEventsFollowingMouseMove(wdgtFarAway, mouseOverNew);
    };

    // ---- 2. the seven handlers
    const sig = 'point, anchor, travel';
    const offset = ['(this.screenPointToMyPlane(pos)).subtract(nonFloatDragPositionWithinWdgtAtStart)', 'point.subtract(anchor)'];
    HandleWdgt.prototype.nonFloatDragging = P.rebuilt(HandleWdgt, 'nonFloatDragging', sig, [offset]);
    FrameGripWdgt.prototype.nonFloatDragging = P.rebuilt(FrameGripWdgt, 'nonFloatDragging', sig,
      [['(this.screenPointToMyPlane(pos)).distanceTo(this._tapPressOrigin)', 'point.distanceTo(this._tapPressOrigin)']]);
    SliderButtonWdgt.prototype.nonFloatDragging = P.rebuilt(SliderButtonWdgt, 'nonFloatDragging', sig, [offset]);
    PaletteWdgt.prototype.nonFloatDragging = P.rebuilt(PaletteWdgt, 'nonFloatDragging', sig,
      [['this.screenPointToMyPlane(pos.add(deltaDragFromPreviousCall || new Point(0, 0)))', 'point.add(travel || new Point(0, 0))']]);
    StackElementsSizeAdjustingWdgt.prototype.nonFloatDragging = P.rebuilt(StackElementsSizeAdjustingWdgt, 'nonFloatDragging', sig, [
      ['deltaDragFromPreviousCall == null', 'travel == null'],
      ['mainOf(this.screenPointToMyPlane(pos)) - mainOf(nonFloatDragPositionWithinWdgtAtStart)', 'mainOf(point) - mainOf(anchor)']]);
    // the divider: the hand holds its anchor (dragAnchorAt, asked in dragPlane), so its own goes
    InspectorDividerWdgt.prototype.nonFloatDragging = function (point, anchor, travel) {
      if (!(travel != null && anchor != null)) return undefined;
      const sized = this.sizeDraggedTo(anchor, point);
      return sized != null ? sized.cell._setStatedSizeDeferredSettle(sized.size) : undefined;
    };
    delete InspectorDividerWdgt.prototype.endOfNonFloatDrag;   // only cleared the anchor: its base's is what is left
    InspectorDividerWdgt.prototype._dragAnchor = 'THE PROTOTYPE READS NO _dragAnchor';

    // ---- 3. the remote: my divider's plane, its anchor, and my drag handed on to it
    const S = SplitGripWdgt.prototype;
    S.dragPlane = function () { const d = this._mySplitter(); return d != null ? d.dragPlane() : undefined; };
    S.dragAnchorAt = function (point) { const d = this._mySplitter(); return d != null ? d.dragAnchorAt(point) : undefined; };
    S.nonFloatDragging = function (point, anchor, travel) { const d = this._mySplitter(); return d != null ? d.nonFloatDragging(point, anchor, travel) : undefined; };
    delete S.endOfNonFloatDrag;
    S._dragAnchor = 'THE PROTOTYPE READS NO _dragAnchor';

    // ---- a census, not a change: is a control's own grabsToParentWhenDragged ever asked? (the plan reads it as never)
    for (const cls of [HandleWdgt, StackElementsSizeAdjustingWdgt, SliderButtonWdgt, SplitGripWdgt]) {
      const own = cls.prototype.grabsToParentWhenDragged;
      if (!Object.prototype.hasOwnProperty.call(cls.prototype, 'grabsToParentWhenDragged')) throw new Error(cls.name + ' has no grabsToParentWhenDragged of its own');
      cls.prototype.grabsToParentWhenDragged = function () { P.noteRan('ASKED_grabsToParentWhenDragged_of_' + cls.name); return own.apply(this, arguments); };
    }
  },
};
