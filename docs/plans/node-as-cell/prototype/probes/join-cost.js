'use strict';
// What does the join walk cost, before and after it asks each widget a question? On the build NODE_CELL_BUILD names:
// a panel of N slider > text pairs (3N+1 widgets, a slider holding its button; N of them hold a wire) and a panel of
// 2N plain rectangles (2N+1 widgets). Times,
// in ms, of the walk alone over a structure whose edges stand (a re-parent, a drop), 300 walks timed together and
// divided (the page's clock steps by 0.1 ms): `walkMean`. The walk is the build's own body of Widget._addNoSettle's:
// each._declareDataflowEdges() where the build has it, else each.wiring().declareEdges() if each.wires?.
// Also `addCopy`: world.add of a fresh copy of the panel (the whole add), median of REPS.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async (N, REPS) => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 4 ? done() : requestAnimationFrame(tick)); tick(); });
      const median = (xs) => { const s = xs.slice().sort((a, b) => a - b); return s[Math.floor(s.length / 2)]; };
      const asked = typeof Widget.prototype._declareDataflowEdges === 'function';
      const walk = asked ? (root) => root.forAllChildrenBottomToTop((each) => each._declareDataflowEdges())
                         : (root) => root.forAllChildrenBottomToTop((each) => { if (each.wires != null) each.wiring().declareEdges(); });
      const build = (wired) => {
        const panel = new PanelWdgt(); panel.setExtent(new Point(900, 500));
        for (let i = 0; i < N; i++) {
          if (wired) { const s = new SliderWdgt(), t = new SimpleTextWdgt('?'); panel.add(s); panel.add(t); s.wiring().wireTo(t, 'setText'); }
          else { panel.add(new RectangleWdgt(new Point(10, 10))); panel.add(new RectangleWdgt(new Point(10, 10))); }
        }
        return panel;
      };
      const measure = async (wired) => {
        const panel = build(wired); world.add(panel); panel.moveTo(new Point(20, 20)); await settle();
        let widgets = 0; panel.forAllChildrenBottomToTop(() => { widgets++; });
        const addCopy = [];
        for (let r = 0; r < REPS; r++) {
          const copy = panel.fullCopy();
          const t0 = performance.now(); world.add(copy); addCopy.push(performance.now() - t0);
          await settle(); copy.fullDestroy(); await settle();
        }
        const rounds = [];
        for (let k = 0; k < 5; k++) { const t0 = performance.now(); for (let r = 0; r < 300; r++) walk(panel); rounds.push((performance.now() - t0) / 300); }
        const out = { widgets, addCopy: median(addCopy), walkMean: Math.round(median(rounds) * 1000) / 1000 };
        panel.fullDestroy(); await settle();
        return out;
      };
      return { walk: asked ? 'each._declareDataflowEdges()' : 'each.wiring().declareEdges() if each.wires?', N, REPS, wired: await measure(true), plain: await measure(false) };
    }, Number(process.env.N || 1000), Number(process.env.REPS || 7));
    console.log(JSON.stringify({ build: BUILD.replace(/^.*\/Fizzygum-all\//, '<workspace>/'), errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });
