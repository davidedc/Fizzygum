'use strict';
// SCENARIOS 9: AN UNDO IN THE SAME FRAME AS THE DRAG IT UNDOES. A handle's writes are deferred to the cycle's flush,
// and several events can drain in one frame (a slow frame under load; the suite at speed=fastest). Here the whole of
// a corner handle's drag (its read at the start, its deferred write, its end) and the undo that follows run in ONE
// script turn, so no flush comes between: the widget's applied box is still the one before the drag.
//   node .scratch/undo-of-moves-and-resizes/scenarios9.js [supersede=false]
const { path, launch, protoPage, frames, drag } = require('./proto-lib.js');
const OPTS = {};
for (const a of process.argv.slice(2)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
(async () => {
  console.log('OPTS: ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate((opts) => {
      Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.handleOf = (type) => world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof HandleWdgt && w.type === type && w.target === R1)[0];
      window.show = (label) => {
        const pg = slides.workpiece(); const fig = R1._enclosingIslandFigure(); const s = fig.layoutSpec;
        return label + '\n   R1 @' + fig.position().subtract(pg.position()).toString() + ' ' + fig.extent().toString()
          + ' | waiting: ' + (fig.desiredPosition ? 'place ' : '') + (fig.desiredExtent ? 'size ' : '') + (world.pendingFractionalReRecords.has(R1) ? 're-record' : '')
          + '\n   record ' + (s && s.isStretchElement && s.isStretchElement() ? [s.leftFraction, s.topFraction, s.rightFraction, s.bottomFraction].map((x) => x.toFixed(6)).join(' ') : 'none')
          + '\n   page canUndo=' + pg.canUndo() + ' canRedo=' + pg.canRedo() + ' | log=' + JSON.stringify(Proto.log.splice(0));
      };
    }, OPTS);
    await frames(page, 8);
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await page.evaluate(() => { window.R1 = slides.workpiece().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt)[0]; R1.showResizeAndMoveHandlesAndLayoutAdjusters(); });
    await frames(page, 6);
    console.log(await page.evaluate(() => show('0. a rectangle made on the page, its handles shown')));

    // A. a corner resize and its undo in one frame
    console.log(await page.evaluate(() => {
      const h = handleOf('resizeBothDimensionsHandle');
      h.pressBegan(new Point(0, 0));                                      // the prototype's read of the place before the drag
      R1._setExtentDeferredSettle(R1.extent().add(new Point(70, 40)));    // what the handle's drag writes
      h.endOfNonFloatDrag();                                              // the drag's end: the step, and the re-record asked for
      const mid = show('A1. in ONE script turn: a corner resize by 70, 40 is written and ended (nothing flushed yet)');
      slides.workpiece().undo();
      return mid + '\n' + show('A2. ...and undone in the same turn');
    }));
    await frames(page, 6);
    console.log(await page.evaluate(() => show('A3. after the frames that follow')));
    // B. the redo of it, alone in its frame, then a move and its undo in one frame
    console.log(await page.evaluate(() => { slides.workpiece().redo(); return show('B1. redo'); }));
    await frames(page, 6);
    console.log(await page.evaluate(() => show('B2. after the frames that follow')));
    console.log(await page.evaluate(() => {
      const h = handleOf('moveHandle');
      h.pressBegan(new Point(0, 0));
      R1._moveToDeferredSettle(R1.position().add(new Point(90, 50)));
      h.endOfNonFloatDrag();
      const mid = show('C1. in ONE script turn: a move by 90, 50 is written and ended');
      slides.workpiece().undo();
      return mid + '\n' + show('C2. ...and undone in the same turn');
    }));
    await frames(page, 6);
    console.log(await page.evaluate(() => show('C3. after the frames that follow')));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
