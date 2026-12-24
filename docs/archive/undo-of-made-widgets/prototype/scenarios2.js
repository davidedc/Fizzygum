'use strict';
// THREE MORE CHECKS with the prototype installed: the ring after a click placement, a turned Slides window,
// the text tool's note.   node .scratch/undo-of-made-widgets/scenarios2.js
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const OUT = path.join(__dirname, 'out');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate(() => {
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.constructor.name) : 'nothing');
      window.centreOf = (c) => { const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.cellCentre = (cn) => centreOf(world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]);
      window.placeOf = (w) => { const f = w._enclosingIslandFigure(); return w.constructor.name + ' box ' + w.bounds.toString() + (f !== w ? ' in ' + f.constructor.name + ' ' + f.bounds.toString() + ' deg ' + (w.rotationDegrees ? w.rotationDegrees() : '?') : '') + ' on ' + name_(w._parentThroughIslands()); };
    });
    await frames(page, 8);
    const pageState = () => page.evaluate(() => { const pg = slides.workpiece(); return 'focus=' + name_(world.editorFocusWdgt) + ' subject=' + name_(world.undoSubject()) + ' caret=' + (!!world.caret) + ' page canUndo=' + pg.canUndo() + ' canRedo=' + pg.canRedo() + ' children=' + JSON.stringify(pg.children.map((c) => c.constructor.name)) + ' bin=' + JSON.stringify(world.binContents().map((c) => c.constructor.name)) + ' log=' + JSON.stringify(Proto.log.splice(0)); });

    // A. the ring after a click placement
    await click(page, await page.evaluate(() => cellCentre('RectangleWdgt')));
    await page.mouse.move(900, 700); await frames(page, 6);
    console.log('A. click placement: ' + await pageState());
    await shot(page, path.join(OUT, 's2-A-click-placed.png'));
    await chord(page, false);
    console.log('A. Cmd+Z: ' + await pageState());

    // C. the text tool's note, told to the page as it is opened (the prototype's piece 6)
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'TextMarkWdgt'); });
    await click(page, [300, 200]);
    console.log('C. a tap with the text tool: ' + await pageState());
    await page.keyboard.type('hi', { delay: 30 }); await frames(page, 6);
    console.log('C. typed "hi": ' + await pageState());
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
    await page.keyboard.press('Escape'); await frames(page, 6);
    console.log('C. Escape: ' + await pageState());
    await click(page, [600, 480]);     // the bare page, no tool held
    console.log('C. a click on the bare page: ' + await pageState());
    await chord(page, false);
    console.log('C. Cmd+Z: ' + await pageState());
    await chord(page, true);
    console.log('C. Shift+Cmd+Z: ' + await pageState());
    // an empty note: a tap that types nothing leaves nothing, and the history drops it
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'TextMarkWdgt'); });
    await click(page, [300, 420]);
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
    await page.keyboard.press('Escape'); await frames(page, 6);
    console.log('C. an empty note, Escape: ' + await pageState());
    console.log('C. the history: ' + await page.evaluate(() => { const h = slides.workpiece()._markHistory; return h ? 'undo list ' + JSON.stringify(h.undoMarks.map((m) => m.constructor.name + (m.destroyed ? ' DESTROYED' : ''))) + ' canUndo=' + slides.workpiece().canUndo() : 'none'; }));
    await shot(page, path.join(OUT, 's2-C-note.png'));

    // B. a turned Slides window: a fresh rectangle dropped on its page, taken back, put back
    await page.evaluate(() => { slides.setRotationDegrees(20); });
    await frames(page, 10);
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    const target = await page.evaluate(() => centreOf(slides.workpiece()));
    console.log('B. turned: cell at ' + cell + ', page centre at ' + target);
    await drag(page, cell, target);
    console.log('B. dropped on the turned page: ' + await pageState());
    const before = await page.evaluate(() => { window.made = slides.workpiece().children.filter((c) => c instanceof RectangleWdgt || (c.children[0] instanceof RectangleWdgt)).pop(); window.madeRect = made instanceof RectangleWdgt ? made : made.children[0]; return placeOf(madeRect) + ' | direct child of the page: ' + made.constructor.name; });
    console.log('B. where it stands: ' + before);
    await shot(page, path.join(OUT, 's2-B-turned-dropped.png'));
    await chord(page, false);
    console.log('B. Cmd+Z: ' + await pageState());
    await chord(page, true);
    console.log('B. Shift+Cmd+Z: ' + await pageState());
    console.log('B. where it stands now: ' + await page.evaluate(() => placeOf(madeRect)));
    await shot(page, path.join(OUT, 's2-B-turned-redone.png'));

    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
