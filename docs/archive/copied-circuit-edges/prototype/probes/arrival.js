'use strict';
// WHAT A COPY HEARS ON ARRIVAL, on a build whose join walk declares wire edges (CIRCUIT_BUILD names it). Two arms on
// fresh pages: DECLARED (the build as it is) and OFFERED (the narrow reading of "told on arrival": a widget arriving
// with wires the index did not hold offers its value, as wireTo does on connect; ARM=offered).
// Three cases, each a panel copied whole (fullCopy + world.add) and loaded (serialize / deserialize + world.add):
//   settled      slider at 30 > text: the text says "30" on the original
//   handEdited   the same, then the text is set to "by hand" on the original (the wire is one-way: the slider keeps 30)
//   intoABang    slider A > the bang of slider B > text; B was set to 70 by hand after A's last change
// It reads the tail of each arrival BEFORE anything is driven, beside the original's.
const { launch, bootPage, BUILD } = require('./lib.js');
const ARM = process.env.ARM || 'declared';
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async (ARM) => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      if (ARM === 'offered') {
        const orig = Wiring.prototype.declareEdges;
        Wiring.prototype.declareEdges = function () {
          const widget = this.widget, flow = world.dataflow;
          const arriving = !!(widget.wires && widget.wires.length) && !flow._wireEdgesMatch(widget, widget.wires);
          const r = orig.apply(this, arguments);
          if (arriving && widget.wires && widget.wires.some((w) => !w.isTracking())) flow.duringWireConnection(() => this.fire());
          return r;
        };
      }
      const out = {};
      const panelOf = (parts, x) => { const p = new PanelWdgt(); world.add(p); p.moveTo(new Point(x, 120)); p.setExtent(new Point(260, 300)); parts.forEach((w, i) => { p.add(w); w.moveTo(new Point(x + 10, 130 + i * 60)); }); return p; };
      const tailOf = (panel) => { let t; panel.forAllChildrenBottomToTop((w) => { if (w instanceof SimpleTextWdgt) t = w; }); return t.text; };
      const arrive = async (panel) => {
        const copy = panel.fullCopy(); world.add(copy); copy.moveTo(new Point(700, 120)); await settle();
        const copied = tailOf(copy);
        const loaded0 = world.deserialize(panel.serialize()); world.add(loaded0); loaded0.moveTo(new Point(1000, 120)); await settle();
        const loaded = tailOf(loaded0);
        const r = { original: tailOf(panel), copied, loaded };
        copy.destroy(); loaded0.destroy(); panel.destroy(); await settle();
        return r;
      };
      { // settled
        const s = new SliderWdgt(); const t = new SimpleTextWdgt('start'); const p = panelOf([s, t], 100);
        s.wiring().wireTo(t, 'setText'); await settle(); s.setValue(30); await settle();
        out.settled = await arrive(p);
      }
      { // handEdited
        const s = new SliderWdgt(); const t = new SimpleTextWdgt('start'); const p = panelOf([s, t], 100);
        s.wiring().wireTo(t, 'setText'); await settle(); s.setValue(30); await settle();
        t.setText('by hand'); await settle();
        out.handEdited = await arrive(p);
      }
      { // intoABang
        const a = new SliderWdgt(); const b = new SliderWdgt(); const t = new SimpleTextWdgt('start'); const p = panelOf([a, b, t], 100);
        a.wiring().wireTo(b, 'bang'); b.wiring().wireTo(t, 'setText'); await settle();
        a.setValue(10); await settle();
        b.setValue(70); await settle(); t.setText('by hand'); await settle();
        out.intoABang = await arrive(p);
      }
      return out;
    }, ARM);
    console.log(JSON.stringify({ build: BUILD, arm: ARM, errors, ...got }));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });
