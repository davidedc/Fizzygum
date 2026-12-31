'use strict';
// What does the join walk cost? On the build CIRCUIT_BUILD names: a panel of N slider > text pairs (2N+1 widgets, N of
// them holding a wire) and a panel of 2N plain rectangles; each copied whole and added to the world. Times, in ms:
//   addCopy     world.add of a fresh copy (the whole add: the walk, the layout, the damage), median of REPS copies
//   walkFresh   the walk alone on a fresh copy, before anything declared its edges (it declares them where the build's
//               walk does), median of REPS copies
//   walkAgain   the walk alone on a structure already declared (a re-parent, a drop), median of 200
// The walk is the body of Widget._addNoSettle's own: each.wiring().<the build's verb>() if each.wires?
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async (N, REPS) => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 4 ? done() : requestAnimationFrame(tick)); tick(); });
      const median = (xs) => { const s = xs.slice().sort((a, b) => a - b); return s[Math.floor(s.length / 2)]; };
      const verb = Wiring.prototype.declareEdges ? 'declareEdges' : 'ensureTrackingEdges';
      const walk = (root) => root.forAllChildrenBottomToTop((each) => { if (each.wires != null) each.wiring()[verb](); });
      const countAll = (root) => { let n = 0, w = 0; root.forAllChildrenBottomToTop((each) => { n++; if (each.wires) w++; }); return { widgets: n, holdingWires: w }; };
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
        const addCopy = [], walkFresh = [], copyTime = [];
        for (let r = 0; r < REPS; r++) {
          let t0 = performance.now(); const copy = panel.fullCopy(); copyTime.push(performance.now() - t0);
          t0 = performance.now(); walk(copy); walkFresh.push(performance.now() - t0);
          copy.fullDestroy();
          const copy2 = panel.fullCopy();
          t0 = performance.now(); world.add(copy2); addCopy.push(performance.now() - t0);
          await settle(); copy2.fullDestroy(); await settle();
        }
        // the page's clock steps by 0.1 ms, so the walks are also timed 300 at a time and divided (MEAN, in ms):
        //   walkAgainMean    the walk over a structure whose edges stand (a re-parent, a drop)
        //   walkFreshMean    the walk over a structure with none of its wire edges in the index (they are taken out
        //                    of the index before each walk, outside the timing): what an arrival costs
        const holders = []; panel.forAllChildrenBottomToTop((each) => { if (each.wires) holders.push(each); });
        const walkAgain = [];
        for (let r = 0; r < 200; r++) { const t0 = performance.now(); walk(panel); walkAgain.push(performance.now() - t0); }
        let t0 = performance.now(); for (let r = 0; r < 300; r++) walk(panel); const walkAgainMean = (performance.now() - t0) / 300;
        let fresh = 0;
        for (let r = 0; r < 300; r++) { for (const h of holders) world.dataflow._removeOutgoingWireEdgesOf(h); const t1 = performance.now(); walk(panel); fresh += performance.now() - t1; }
        const undeclaredAfterTheWalk = holders.filter((h) => !world.dataflow._wireEdgesMatch(h, h.wires)).length;
        for (const h of holders) world.dataflow.ensureWireEdges(h, h.wires);
        const out = { ...countAll(panel), fullCopy: median(copyTime), addCopy: median(addCopy), walkFresh: median(walkFresh), walkAgain: median(walkAgain),
          walkAgainMean: Math.round(walkAgainMean * 1000) / 1000, walkFreshMean: Math.round(fresh / 300 * 1000) / 1000, undeclaredAfterTheWalk };
        panel.fullDestroy(); await settle();
        return out;
      };
      return { verb, N, REPS, wired: await measure(true), plain: await measure(false) };
    }, Number(process.env.N || 1000), Number(process.env.REPS || 7));
    console.log(JSON.stringify({ build: BUILD, errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });
