'use strict';
// THE REACH WALK'S COST: what a cycle pays to read the undo and redo subjects (WorldWdgt.undoSubject + redoSubject, as
// _keepEditingOnScreenNoSettle reads them every cycle), on a slide's page holding N widgets, a share of them text
// boxes and plain panels (keepers), with one selected.
const { launch, protoPage, frames } = require('./lib.js');
(async () => {
  const browser = await launch();
  const { page, errors } = await protoPage(browser, {});
  // 5,000 is the largest page here: making 20,000 widgets takes the page longer than the driver waits for an answer.
  for (const n of [0, 100, 1000, 5000]) {
    const out = await page.evaluate(async (count) => {
      const slides = world.openFrameWith(new SlideWdgt(), new Point(1000, 700), new Point(20, 40));
      await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
      const sheet = slides.workpiece();
      const at = (i) => sheet.position().add(new Point(10 + (i % 90) * 10, 10 + Math.floor(i / 90) % 60 * 10));
      let first;
      for (let i = 0; i < count; i++) {
        let w;
        if (i % 10 === 0) w = TextWdgt.textBox('t' + i);
        else if (i % 10 === 1) w = new PanelWdgt();
        else w = new RectangleWdgt(new Point(8, 8), Color.create(200, 200, 230));
        sheet.embed(w, { at: at(i) });
        first = first || w;
      }
      await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
      const focus = first || sheet;
      world._setEditorFocusNoSettle(focus);
      await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
      const keepers = UndoHistory.keepersInReachOf(focus).length;
      const rounds = count > 4000 ? 200 : 2000;
      let t0 = performance.now();
      for (let k = 0; k < rounds; k++) { world.undoSubject(); world.redoSubject(); }
      const perCycle = (performance.now() - t0) / rounds;
      // a whole cycle's time with the page idle, for scale
      const cycles = [];
      for (let k = 0; k < 30; k++) { const c0 = performance.now(); world.doOneCycle(); cycles.push(performance.now() - c0); }
      cycles.sort((a, b) => a - b);
      const idleCycle = cycles[Math.floor(cycles.length / 2)];
      const focusName = world.editorFocusWdgt && world.editorFocusWdgt.constructor.name;
      slides.fullDestroy();
      await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
      return { count, keepers, focusName, perCycleMs: +perCycle.toFixed(4), idleCycleMs: +idleCycle.toFixed(3) };
    }, n);
    console.log(JSON.stringify(out));
  }
  console.log('errors: ' + errors.length + (errors.length ? ' ' + errors[0] : ''));
  await browser.close();
})();
