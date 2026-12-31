'use strict';
// Which circuits survive a COPY and a SAVE-AND-LOAD? Each scenario builds a small circuit in one panel, drives it,
// copies the panel whole (fullCopy) and loads it from its saved form (serialize, deserialize), drives the head of
// each arrival, and reads its tail. On the build CIRCUIT_BUILD names (default: the build beside the real repos).
// Prints one JSON document; a scenario row says `delivers` per arrival.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async (patch) => {
      // RUN-TIME STAND-INS for a source change (CIRCUIT_PATCH), to compare where the edges could be derived:
      //   U   a calculating node derives its wire edges as it marks itself (PatchNodeWdgt.updateTarget)
      //   M   the engine derives wire edges during a drain too (today ensureWireEdges returns at once mid-drain)
      //   J   a subtree joining the world declares every wire edge it brings (after Widget._addNoSettle)
      //   T   ...and each widget of it that holds wires fires (the value told on arrival); implies J
      if (/U/.test(patch)) PatchNodeWdgt.prototype.updateTarget = function (fireBecauseBang) { world.dataflow.ensureWireEdges(this, this.wires); world.dataflow.markStale(this, fireBecauseBang === true); };
      if (/M/.test(patch)) { const E = DataflowEngine.prototype; E.ensureWireEdges = function (producer, wires) { if (this._wireEdgesMatch(producer, wires)) return; this._removeOutgoingWireEdgesOf(producer); if (!wires) return; for (const w of wires) this.addEdge(producer, w.target, w.edgeOpts()); }; }
      if (/[JT]/.test(patch)) { const orig = Widget.prototype._addNoSettle; Widget.prototype._addNoSettle = function (aWdgt) { const r = orig.apply(this, arguments); if (r && !aWdgt.isOrphan()) aWdgt.forAllChildrenBottomToTop((each) => { if (each.wires) { world.dataflow.ensureWireEdges(each, each.wires); if (/T/.test(patch)) each.wiring().fire(); } }); return r; }; }
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 6 ? done() : requestAnimationFrame(tick)); tick(); });
      const pathOf = (root, w) => { const p = []; let x = w; while (x !== root) { p.unshift(x.parent.children.indexOf(x)); x = x.parent; } return p; };
      const at = (root, p) => p.reduce((w, i) => w.children[i], root);
      const node = (src) => new CalculatingPatchNodeWdgt(src);
      const place = (panel, widgets) => widgets.forEach((w, i) => { panel.add(w); w.moveTo(panel.topLeft().add(new Point(10 + 150 * i, 10))); });
      const edgesOut = (w) => { const s = world.dataflow.edgesFrom.get(w); let n = 0; if (s) s.forEach((r) => { if (!r.firesOnAnyChange) n += 1; }); return n; };

      // each: build(panel) -> { chain: [widgets head..tail], drive(head, v, chain), read(tail, chain), expect(v, chain) }
      const scenarios = {
        'slider > text': (panel) => {
          const s = new SliderWdgt(), t = new SimpleTextWdgt('?'); place(panel, [s, t]);
          s.wiring().wireTo(t, 'setText');
          return { chain: [s, t], drive: (c, v) => c[0].setValue(v), read: (c) => c[1].text, expect: (v) => String(v) };
        },
        'slider > node > text': (panel) => {
          const s = new SliderWdgt(), n = node('(in1) -> 2 * (in1 ? 0)'), t = new SimpleTextWdgt('?'); place(panel, [s, n, t]);
          s.wiring().wireTo(n, 'setInput1'); n.wiring().wireTo(t, 'setText');
          return { chain: [s, n, t], drive: (c, v) => c[0].setValue(v), read: (c) => c[2].text, expect: (v) => String(2 * v) };
        },
        'slider > node > node > text': (panel) => {
          const s = new SliderWdgt(), n1 = node('(in1) -> 2 * (in1 ? 0)'), n2 = node('(in1) -> 1 + (in1 ? 0)'), t = new SimpleTextWdgt('?'); place(panel, [s, n1, n2, t]);
          s.wiring().wireTo(n1, 'setInput1'); n1.wiring().wireTo(n2, 'setInput1'); n2.wiring().wireTo(t, 'setText');
          return { chain: [s, n1, n2, t], drive: (c, v) => c[0].setValue(v), read: (c) => c[3].text, expect: (v) => String(2 * v + 1) };
        },
        'node (input set by a program) > text': (panel) => {
          const n = node('(in1) -> 2 * (in1 ? 0)'), t = new SimpleTextWdgt('?'); place(panel, [n, t]);
          n.wiring().wireTo(t, 'setText');
          return { chain: [n, t], drive: (c, v) => c[0].setInput1(v), read: (c) => c[1].text, expect: (v) => String(2 * v) };
        },
        'slider > slider > text': (panel) => {
          const s = new SliderWdgt(), s2 = new SliderWdgt(), t = new SimpleTextWdgt('?'); place(panel, [s, s2, t]);
          s.wiring().wireTo(s2, 'setValue'); s2.wiring().wireTo(t, 'setText');
          return { chain: [s, s2, t], drive: (c, v) => c[0].setValue(v), read: (c) => c[2].text, expect: (v) => String(v) };
        },
        'slider > text > text': (panel) => {
          const s = new SliderWdgt(), t1 = new SimpleTextWdgt('?'), t2 = new SimpleTextWdgt('?'); place(panel, [s, t1, t2]);
          s.wiring().wireTo(t1, 'setText'); t1.wiring().wireTo(t2, 'setText');
          return { chain: [s, t1, t2], drive: (c, v) => c[0].setValue(v), read: (c) => c[2].text, expect: (v) => String(v) };
        },
        'slider > fanout > its pin > text': (panel) => {
          const s = new SliderWdgt(), f = new FanoutWdgt(), t = new SimpleTextWdgt('?'); place(panel, [s, f, t]);
          f.setExtent(new Point(100, 100));
          s.wiring().wireTo(f, 'setInput'); f.pinUp.wiring().wireTo(t, 'setText');
          return { chain: [s, f, t], extra: (c) => ({ pinEdges: edgesOut(c[1].pinUp) }), drive: (c, v) => c[0].setValue(v), read: (c) => c[2].text, expect: (v) => String(v) };
        },
        'slider > the bang of a slider > text': (panel) => {
          const s = new SliderWdgt(), s2 = new SliderWdgt(), t = new SimpleTextWdgt('?'); place(panel, [s, s2, t]);
          s.wiring().wireTo(s2, 'bang'); s2.wiring().wireTo(t, 'setText');
          // the text is first set aside, so the bang's delivery of the second slider's standing value can be seen
          return { chain: [s, s2, t], drive: (c, v) => { c[2].setText('aside'); c[0].setValue(v); }, read: (c) => c[2].text, expect: (v, c) => String(c[1].value) };
        },
        'palette > colour picker > a rectangle\'s colour': (panel) => {
          const p = new ColorPickerWdgt(), r = new RectangleWdgt(new Point(40, 40)); place(panel, [p, r]);
          p.setExtent(new Point(140, 120));
          p.wiring().wireTo(r, 'setColor');
          // the pick a press makes: the colour under a point of the palette
          return { chain: [p, r], drive: (c, v) => c[0].colorPalette.pickColorAt(c[0].colorPalette.topLeft().add(new Point(v, 20))), read: (c) => String(c[1].color), expect: (v, c) => String(c[0].getColor()) };
        },
      };

      const out = {};
      let y = 20;
      for (const name of Object.keys(scenarios)) {
        const row = out[name] = {};
        const panel = new PanelWdgt(); world.add(panel); panel.setExtent(new Point(900, 130)); panel.moveTo(new Point(20, y)); y += 20;
        const sc = scenarios[name](panel);
        const paths = sc.chain.map((w) => pathOf(panel, w));
        await settle();
        const play = async (root, v, label) => {
          const c = paths.map((p) => at(root, p));
          const before = sc.read(c);
          const edgesBefore = c.map(edgesOut);
          const extraBefore = sc.extra ? sc.extra(c) : undefined;
          sc.drive(c, v); await settle();
          const after = sc.read(c), wanted = sc.expect(v, c);
          // a second change, to tell "dead" from "one change late"
          sc.drive(c, v + 7); await settle();
          const after2 = sc.read(c), wanted2 = sc.expect(v + 7, c);
          row[label] = { tailOnArrival: before, wireEdgesOnArrival: edgesBefore, ...(extraBefore || {}), tailAfterDrive: after, wanted, delivers: after === wanted,
            tailAfterSecondDrive: after2, wantedSecond: wanted2, deliversSecond: after2 === wanted2, wireEdgesAfter: c.map(edgesOut) };
        };
        await play(panel, 10, 'original');
        const copy = panel.fullCopy(); world.add(copy); copy.moveTo(new Point(20, 2000)); await settle();
        await play(copy, 33, 'copied');
        const loaded = world.deserialize(panel.serialize()); world.add(loaded); loaded.moveTo(new Point(20, 4000)); await settle();
        await play(loaded, 44, 'loaded');
        row.originalTailAtEnd = sc.read(paths.map((p) => at(panel, p)));
        copy.fullDestroy(); loaded.fullDestroy(); panel.fullDestroy(); await settle();
      }
      return out;
    }, process.env.CIRCUIT_PATCH || '');
    console.log(JSON.stringify({ build: BUILD, patch: process.env.CIRCUIT_PATCH || 'none', errors, scenarios: got }, null, 1));
    const word = (x) => (x.delivers ? 'delivers    ' : (x.deliversSecond ? 'ONE LATE    ' : 'DEAD        '));
    const rows = Object.entries(got).map(([name, r]) => `${name.padEnd(50)} original ${word(r.original)} copied ${word(r.copied)} loaded ${word(r.loaded)}`);
    console.error('\n' + rows.join('\n'));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });
