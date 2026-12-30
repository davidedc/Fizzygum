// THE PROTOTYPE OF "THE DESKTOP'S EDGES TAKE DOCKS" (the unification survey's §7), on TODAY's build, no source change:
// a page plant. The desktop answers the questions a window answers as a dock HOST -- which edge a point offers, the
// band a frame would make there, the dock itself, where each band stands -- by the window's own methods wherever
// they name nothing of a window, and by a few answers of its own where they do (its box, its margins, its mode).
// The hand's climb for a dock offer goes on to the desktop, which it stops short of today.
//
//   ScreenDocks.opts.inset   how far a band stands in from the screen's edge: a number of pixels, or 'theme'
//                            (the theme's dockedBandInset, what a window's band stands in by)
//   ScreenDocks.opts.room    'none': a band stands over the desktop's edge and nothing else moves
//                            'makeRoom': the windows, the icons and the corner furniture are kept in what the bands leave
//   ScreenDocks.opts.offer   'anywhere': an edge is offered whatever lies there (as a window's edge is)
//                            'bareDesktop': only where the desktop itself, or a band of its own, is under the pointer
//
// Injected into a page and installed by hand (ScreenDocks.install()), or loaded before the boot bundle, where it
// installs itself once what it hooks is in the page. Prints "SCREEN_DOCKS installed".
;(function () {
  var SD = window.ScreenDocks = { opts: Object.assign({ inset: 'theme', room: 'none', offer: 'anywhere' }, window.SCREEN_DOCK_OPTS || {}), installed: false, log: [] };
  var SIDES = ['top', 'bottom', 'left', 'right'];

  SD.install = function () {
    if (SD.installed) return;
    SD.installed = true;
    var F = FrameWdgt.prototype, W = WorldWdgt.prototype, A = ActivePointerWdgt.prototype;
    var lists = function (w) { if (!w.dockedFrames) w.dockedFrames = { top: [], bottom: [], left: [], right: [] }; return w.dockedFrames; };
    var inset = function () { return SD.opts.inset === 'theme' ? WorldWdgt.theme.dockedBandInset : SD.opts.inset; };

    // ---- the host's answers that are the desktop's own
    W._bodyMargin = function () { return 0; };
    W._bodyEdgeLeft = W._bodyEdgeRight = W._bodyEdgeTop = function () { return 0; };
    W._dockedBandInset = function () { return inset(); };
    W._myModeEngagesMyDocks = function () { return true; };
    W._bandsAt = function (side) { var me = this; return lists(this)[side].filter(function (b) { var s = b._myEdgeDockSpec(); return b.parent === me && s && s.engaged; }); };
    W._dockBandsBox = function () { return this.bounds; };
    W.dockSideAt = function (p) {
      if (SD.opts.offer === 'bareDesktop') {
        var top = this.hand.topWdgtUnderPointer();
        var onMine = false;
        for (var w = top; w && w !== this; w = w.parent) if (this._isMyDockedFrame(w)) onMine = true;
        if (top !== this && !onMine) return undefined;
      }
      var body = this._dockBandsBox();
      if (!body.containsPoint(p)) return undefined;
      var depth = WorldWdgt.preferencesAndSettings.dockBandDepth;
      var d = { top: p.y - body.top(), bottom: body.bottom() - p.y, left: p.x - body.left(), right: body.right() - p.x };
      var nearest;
      SIDES.forEach(function (side) { if (d[side] > depth) return; if (!nearest || d[side] < d[nearest]) nearest = side; });
      return nearest;
    };
    W.bandBoxIfDocked = function (aFrame, side) {
      var spec = this._edgeDockSpecFor(aFrame, side);
      var t = aFrame._bandThicknessUnder(spec), slot = this._slotThicknessFor(t);
      var topDock = this._dockThicknessAt('top') + (side === 'top' ? slot : 0);
      var bottomDock = this._dockThicknessAt('bottom') + (side === 'bottom' ? slot : 0);
      var boxes = this._bandBoxesAt(side, this._bandThicknessesAt(side).concat([t]), topDock, this.height() - topDock - bottomDock);
      return aFrame._bandBoxTakenOf(boxes[boxes.length - 1], spec);
    };
    W.wantsDetachOfChild = function (w) { return this._isMyDockedFrame(w); };
    W._dockFrameNoSettle = function (aFrame, side) {
      var spec = this._edgeDockSpecFor(aFrame, side);
      addNoSettle.call(this, aFrame, { layoutSpec: spec });
      lists(this)[side].push(aFrame);
      this._reflectDockVisibilityNoSettle();
      this._invalidateLayout();
      SD.log.push('docked at ' + side);
      if (SD.opts.report) console.error('SCREEN_DOCK_MADE at ' + side + ': ' + aFrame.constructor.name + ' holding ' + (aFrame.contents && aFrame.contents.constructor.name));
    };
    W.dockFrame = function (aFrame, side) { var me = this; return this._settleLayoutsAfter(function () { return me._dockFrameNoSettle(aFrame, side); }); };

    // ---- the host's answers a window and the desktop give alike: the window's own methods, as they stand
    ['_bandThicknessesAt', '_framesInMySlots', '_dockThicknessAt', '_sideThicknessFor', '_slotThicknessFor', '_freeDockSlotOf',
      '_bandBoundsAt', '_bandBoxesAt', '_isMyDockedFrame', '_edgeDockSpecFor', '_reflectDockVisibilityNoSettle', 'dockedPayloads', 'dockBandBoxAt']
      .forEach(function (name) { W[name] = F[name]; });
    SD.shared = 13;

    // ---- where the desktop's bands stand, and what they leave
    W._workArea = function () {
      var b = this.bounds;
      return new Rectangle(new Point(b.left() + this._dockThicknessAt('left'), b.top() + this._dockThicknessAt('top')),
        new Point(b.right() - this._dockThicknessAt('right'), b.bottom() - this._dockThicknessAt('bottom')));
    };
    W._placeDockBands = function () {
      var me = this;
      var topDock = this._dockThicknessAt('top'), stack = this.height() - topDock - this._dockThicknessAt('bottom');
      SIDES.forEach(function (side) {
        var boxes = me._bandBoxesAt(side, me._bandThicknessesAt(side), topDock, stack);
        me._bandsAt(side).forEach(function (band, i) { band._reLayout(boxes[i]); });
      });
      if (SD.opts.room === 'makeRoom') this._keepWhatIHoldInWorkArea();
    };
    // "make room": what the desktop holds stands in what its bands leave. A band at the left or the top moves the
    // corner everything is placed from, so everything moves with it by as much (the icons keep their grid, the
    // windows their arrangement); then whatever a band at the right or the bottom now covers is brought back in.
    W._keepWhatIHoldInWorkArea = function () {
      var me = this, area = this._workArea();
      var from = this._workAreaOriginApplied || this.position();
      var delta = area.origin.subtract(from);
      this._workAreaOriginApplied = area.origin;
      this.children.forEach(function (child) {
        if (child === me.hand || me._isMyDockedFrame(child) || (child.isLayoutInert && child.isLayoutInert())) return;
        if (child.layoutSpec && child.layoutSpec.isCornerInternal && child.layoutSpec.isCornerInternal()) return;
        if (child.isTransientPopUp && child.isTransientPopUp()) return;
        var to = child.position().add(delta);
        // kept inside, as the desktop's own reflow keeps them today: its windows and loose widgets (the children whose
        // place it records), never its icons, which only move with the corner
        if (me.consumesFractionalGeometryOf(child) && !(child.layoutSpec && child.layoutSpec.wasPositionedSlightlyOutsidePanel)) to = child._clampedPositionWithin(area, to, child.extent());
        if (!to.equals(child.position())) { child._applyMoveTo(to); if (child.layoutSpec && child.layoutSpec.isStretchElement && child.layoutSpec.isStretchElement()) me.pendingFractionalReRecords.add(child); }
      });
    };
    // the corner furniture (the clock, the bin's opener) stands in the corners of what the bands leave: each is
    // placed against the desktop's own corner by its corner spec, whenever it is laid out, and moved in from there
    var widgetReLayout = Widget.prototype._reLayout;
    Widget.prototype._reLayout = function () {
      var result = widgetReLayout.apply(this, arguments);
      var spec = this.layoutSpec, host = this.parent;
      if (host && host === window.world && SD.opts.room === 'makeRoom' && spec && spec.isCornerInternal && spec.isCornerInternal()) {
        var dx = 0, dy = 0, a = String(spec.anchor);
        if (/Right|right/.test(a)) dx = -host._dockThicknessAt('right');
        if (/Left/.test(a)) dx = host._dockThicknessAt('left');
        if (/top/.test(a)) dy = host._dockThicknessAt('top');
        if (/bottom/.test(a)) dy = -host._dockThicknessAt('bottom');
        if (dx || dy) this._applyMoveTo(this.position().add(new Point(dx, dy)));
      }
      return result;
    };

    // ---- the desktop's arrange places its bands; a dock comes in by the add every arrival comes in by
    var addNoSettle = W._addNoSettle;
    W._addNoSettle = function (aWdgt, opts) {
      if (opts && opts.dockSide) return this._dockFrameNoSettle(aWdgt, opts.dockSide);
      return addNoSettle.apply(this, arguments);
    };
    var reLayout = W._reLayout;
    W.implementsDeferredLayout = function () { return false; };
    W._reLayout = function () { reLayout.apply(this, arguments); if (this === window.world) this._placeDockBands(); };
    var reLayoutDesktop = W._reLayoutDesktop;
    W._reLayoutDesktop = function () { reLayoutDesktop.apply(this, arguments); this._placeDockBands(); };
    var childRemoved = W._reactToChildRemoved;
    W._reactToChildRemoved = function (child) {
      if (this === window.world && this._isMyDockedFrame(child)) {
        this._freeDockSlotOf(child);
        this._invalidateLayout();
        SD.log.push('a band left');
      }
      return childRemoved ? childRemoved.apply(this, arguments) : undefined;
    };

    // ---- a band of the desktop is no window's: its toolbar works for the person, as a floating one does
    var dockHost = F.dockHost;
    F.dockHost = function () { var host = dockHost.apply(this, arguments); return host === window.world ? undefined : host; };

    // ---- a band is the card its docking makes it, whoever its host: today a frame reads "am I a card?" off its
    // PARENT (anything but the desktop), which a band of the desktop is not. A band is never the focused window.
    var onTheDesktopsEdge = function (frame) { return frame.parent === window.world && !!frame._myEdgeDockSpec(); };
    var isInternal = F.isInternal;
    F.isInternal = function () { return onTheDesktopsEdge(this) ? true : isInternal.apply(this, arguments); };
    var isTopLevelWindow = F.isTopLevelWindow;
    F.isTopLevelWindow = function () { return onTheDesktopsEdge(this) ? false : isTopLevelWindow.apply(this, arguments); };

    // (a band's own "Dock" and "Float" rows ask their host three things -- wantsDetachOfChild, _freeDockSlotOf,
    // dockedFrames -- which the desktop now answers: FrameWdgt.dockAtSide and floatOutOfDock run as they stand)

    // ---- the hand's climb for a dock offer goes on to the desktop
    A._dockBandUnderPointerFor = function (payload) {
      var policy = payload._dropPolicyProxy();
      if (!(policy.isFrame && policy.isFrame())) return undefined;
      var w = this.topWdgtUnderPointer();
      while (w) {
        if (w.dockSideAt && !policy.isAncestorOf(w)) {
          var side = w.dockSideAt(w.screenPointToMyPlane(this.position()));
          if (side) return { host: w, side: side };
        }
        w = w.parent;
      }
      return undefined;
    };
    console.log('SCREEN_DOCKS installed');
    if (SD.opts.sayInstalled) console.error('SCREEN_DOCKS_LIVE: the plant is installed in this page');
  };

  // loaded before the boot bundle: installed as soon as what it hooks is in the page
  if (window.SCREEN_DOCK_AUTO !== false) {
    var polls = 0;
    var timer = setInterval(function () {
      if (++polls > 6000) { clearInterval(timer); return; }
      if (typeof WorldWdgt === 'undefined' || typeof FrameWdgt === 'undefined' || typeof ActivePointerWdgt === 'undefined' || !(window.world instanceof WorldWdgt)) return;
      clearInterval(timer);
      try { SD.install(); } catch (e) { console.error('SCREEN_DOCKS_FAILED ' + (e && e.stack || e)); }
    }, 10);
  }
})();
