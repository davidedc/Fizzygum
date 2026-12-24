'use strict';
// SCENARIOS 11: A WIDGET THAT KEEPS STEPS OF ITS OWN, MOVED. A plain panel standing on a slide's page takes marks and
// keeps a history of what is made on it. A rectangle is made on it, then the panel itself is dragged on the page.
// Which undo do the keys reach: the panel's move (the page's step) or the rectangle made on the panel (its own)?
//   node .scratch/undo-of-moves-and-resizes/scenarios11.js [baseline] [subject=surface-first]
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const BASELINE = process.argv.includes('baseline');
const OPTS = {};
for (const a of process.argv.slice(2)) { if (!a.includes('=')) continue; const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log(BASELINE ? 'BASELINE: the product as it is' : 'PROTO ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: !BASELINE });
    await page.evaluate((opts) => {
      if (window.Proto) Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.pg = () => slides.workpiece();
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.state = (label) => {
        const subject = world.undoSubject();
        const rects = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof RectangleWdgt && P.isAncestorOf(w));
        return label + '\n   the panel @' + P.position().subtract(pg().position()).toString() + ' ' + P.extent().toString() + ' on ' + name_(P.parent) + ' takesMarks=' + P.takesMarks() + ' | rectangles on it: ' + rects.length + ' | its own canUndo=' + P.canUndo() + ' canRedo=' + P.canRedo()
          + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' | page canUndo=' + pg().canUndo() + ' canRedo=' + pg().canRedo()
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
      window.P = new PanelWdgt();
      pg().add(P);
      P.setBounds(new Rectangle(pg().left() + 60, pg().top() + 60, pg().left() + 300, pg().top() + 240));
    }, OPTS);
    await frames(page, 8);
    console.log(await page.evaluate(() => state('0. a plain panel a program put on the page (no step)')));
    const onPanel = (dx, dy) => page.evaluate((dx, dy) => { const p = P.localPointToScreen(P.position().add(new Point(dx, dy))); return [Math.round(p.x), Math.round(p.y)]; }, dx, dy);
    await drag(page, await page.evaluate(() => cellCentre('RectangleWdgt')), await onPanel(120, 110));
    console.log(await page.evaluate(() => state('1. a rectangle dragged out of the tool cell onto the panel')));
    await drag(page, await onPanel(12, 12), await page.evaluate(() => { const p = P.localPointToScreen(P.position().add(new Point(12 + 180, 12 + 120))); return [Math.round(p.x), Math.round(p.y)]; }));
    console.log(await page.evaluate(() => state('2. the panel dragged by a bare corner of its body by 180, 120')));
    await shot(page, path.join(OUT, 's11-2-dragged' + (BASELINE ? '-baseline' : '') + '.png'));
    await chord(page, false);
    console.log(await page.evaluate(() => state('3. Cmd+Z')));
    await shot(page, path.join(OUT, 's11-3-undone' + (BASELINE ? '-baseline' : '') + '.png'));
    await chord(page, false);
    console.log(await page.evaluate(() => state('4. Cmd+Z again')));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
