'use strict';
// SCENARIOS 3: THE HANDLES. A rectangle on a slide's page, its "Resize/move…" handles shown (the menu row's action,
// called here), each handle dragged by the mouse; then a rotation, with the turn kept in a place and without.
//   node .scratch/undo-of-moves-and-resizes/scenarios3.js [turn=false] [key=value ...]
const { path, launch, protoPage, frames, drag, chord, shot } = require('./proto-lib.js');
const OPTS = {};
for (const a of process.argv.slice(2)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('OPTS: ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate((opts) => {
      Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.kids = (s) => s.children.filter((c) => !/Launcher|Opener|Shortcut|Clock|SlideWdgt|ImageWdgt|Handle|Caret|Folder|Icon/.test(c.constructor.name)).map((c) => { const w = c._dropPolicyProxy(); return name_(w) + (c !== w ? ' in ' + c.constructor.name : '') + '@' + c.position().subtract(s.position()).toString() + ' ' + c.extent().toString() + (w.rotationDegrees() ? ' turned ' + w.rotationDegrees() : ''); });
      window.state = (label) => {
        const pg = window.slides.workpiece();
        const subject = world.undoSubject();
        return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' canRedo=' + (subject ? subject.canRedo() : '-')
          + '\n   page (back to front): ' + JSON.stringify(kids(pg))
          + '\n   log=' + JSON.stringify(Proto.log.splice(0));
      };
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.rects = () => slides.workpiece().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt);
      window.handleCentre = (type) => { const h = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof HandleWdgt && w.type === type && w.target === R1)[0]; if (!h) return null; const p = h.localPointToScreen(h.center()); return [Math.round(p.x), Math.round(p.y)]; };
    }, OPTS);
    await frames(page, 8);
    const say = async (label) => console.log(await page.evaluate((l) => state(l), label));
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await page.evaluate(() => { window.R1 = rects()[0]; R1.showResizeAndMoveHandlesAndLayoutAdjusters(); });
    await frames(page, 6);
    await say('0. a rectangle made on the page, its handles shown');
    await shot(page, path.join(OUT, 's3-0-handles.png'));

    let h = await page.evaluate(() => handleCentre('resizeBothDimensionsHandle'));
    await drag(page, h, [h[0] + 70, h[1] + 40]);
    await say('1. the corner resize handle dragged by 70, 40');
    await chord(page, false); await say('2. Cmd+Z');
    await shot(page, path.join(OUT, 's3-2-resize-undone.png'));
    await chord(page, true); await say('3. Shift+Cmd+Z');

    h = await page.evaluate(() => handleCentre('moveHandle'));
    await drag(page, h, [h[0] + 120, h[1] + 60]);
    await say('4. the move handle dragged by 120, 60');
    h = await page.evaluate(() => handleCentre('resizeHorizontalHandle'));
    await drag(page, h, [h[0] - 50, h[1]]);
    await say('5. the horizontal resize handle dragged by -50');
    await chord(page, false); await say('6. Cmd+Z');
    await chord(page, false); await say('7. Cmd+Z');
    await chord(page, true); await chord(page, true); await say('8. Shift+Cmd+Z twice');

    // a press on a handle that does not travel; a drag that ends where it began
    h = await page.evaluate(() => handleCentre('moveHandle'));
    await page.mouse.move(h[0], h[1]); await frames(page, 2); await page.mouse.down(); await frames(page, 3); await page.mouse.up(); await frames(page, 4);
    await say('9. a press on the move handle that does not travel');
    await page.mouse.move(h[0], h[1]); await frames(page, 2); await page.mouse.down(); await frames(page, 2);
    await page.mouse.move(h[0] + 50, h[1] + 30, { steps: 5 }); await frames(page, 2); await page.mouse.move(h[0], h[1], { steps: 5 }); await frames(page, 3); await page.mouse.up(); await frames(page, 4);
    await say('10. the move handle dragged away and back to the very place');

    // the rotation
    h = await page.evaluate(() => handleCentre('rotateHandle'));
    const c = await page.evaluate(() => { const p = R1.localPointToScreen(R1.center()); return [p.x, p.y]; });
    await drag(page, h, [c[0] + 10, c[1] - 140], { steps: 12 });
    await say('11. the rotate handle dragged round');
    await shot(page, path.join(OUT, 's3-11-rotated' + (OPTS.turn === false ? '-turnout' : '') + '.png'));
    await chord(page, false); await say('12. Cmd+Z right after the rotation');
    await shot(page, path.join(OUT, 's3-12-after-undo' + (OPTS.turn === false ? '-turnout' : '') + '.png'));
    await chord(page, true); await say('13. Shift+Cmd+Z');
    // a move of the turned rectangle by drag, and its undo
    let at = await page.evaluate(() => { const p = R1.localPointToScreen(R1.center()); return [Math.round(p.x), Math.round(p.y)]; });
    await drag(page, at, [at[0] - 90, at[1] + 50]);
    await say('14. the turned rectangle dragged by its body');
    await chord(page, false); await say('15. Cmd+Z');
    await chord(page, true); await say('16. Shift+Cmd+Z');
    // a TURNED widget resized by its corner handle (the handle stands in the island's plane, turned with it)
    await page.evaluate(() => { if (!handleCentre('resizeBothDimensionsHandle')) R1.showResizeAndMoveHandlesAndLayoutAdjusters(); });
    await frames(page, 6);
    h = await page.evaluate(() => handleCentre('resizeBothDimensionsHandle'));
    if (h) {
      await drag(page, h, [h[0] + 30, h[1] - 40]);
      await say('17. the turned rectangle resized by its corner handle');
      await shot(page, path.join(OUT, 's3-17-turned-resized' + (OPTS.turn === false ? '-turnout' : '') + '.png'));
      await chord(page, false); await say('18. Cmd+Z');
      await shot(page, path.join(OUT, 's3-18-turned-resize-undone' + (OPTS.turn === false ? '-turnout' : '') + '.png'));
      await chord(page, true); await say('19. Shift+Cmd+Z');
    } else console.log('17. no corner handle shows on the turned rectangle');
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
