'use strict';
// SCENARIOS 7: TWO CORNERS.
//   node .scratch/undo-of-moves-and-resizes/scenarios7.js wire      TODAY's product: a wire's resize of a widget on a page, then the page laid again
//   node .scratch/undo-of-moves-and-resizes/scenarios7.js least     the prototype: a resize handle dragged smaller on a widget already at its least size
//   node .scratch/undo-of-moves-and-resizes/scenarios7.js collapsed the prototype, windows in: a window resized by its grip, collapsed, then Cmd+Z on the desktop
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'wire';
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('MODE: ' + MODE);
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: MODE !== 'wire' });
    await page.evaluate(() => {
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.pg = () => slides.workpiece();
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.centreOf = (w) => { const p = w.localPointToScreen(w.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.handleCentre = (target, type) => { const h = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof HandleWdgt && w.type === type && w.target === target)[0]; if (!h) return null; const p = h.localPointToScreen(h.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.log_ = () => (window.Proto ? ' | log=' + JSON.stringify(Proto.log.splice(0)) : '');
    });
    await frames(page, 8);
    if (MODE === 'collapsed') {
      const grip = await page.evaluate(() => centreOf(slides.resizer));
      await drag(page, grip, [grip[0] + 80, grip[1] + 50]);
      console.log('1. the window resized by its grip: ' + await page.evaluate(() => slides.extent().toString() + log_()));
      await page.evaluate(() => { slides.collapse(); }); await frames(page, 8);
      console.log('2. the window collapsed (a program stands in for its bar button): ' + await page.evaluate(() => slides.extent().toString() + ' collapsed=' + slides.collapsed + log_()));
      await click(page, [1300, 700]);
      await chord(page, false);
      console.log('3. a click on the bare desktop, Cmd+Z: ' + await page.evaluate(() => slides.extent().toString() + ' collapsed=' + slides.collapsed + log_()));
      await shot(page, path.join(OUT, 's7-collapsed-undone.png'));
      await page.evaluate(() => { slides.unCollapse(); }); await frames(page, 8);
      console.log('4. uncollapsed: ' + await page.evaluate(() => slides.extent().toString() + log_()));
      await shot(page, path.join(OUT, 's7-collapsed-uncollapsed.png'));
    } else {
      await drag(page, await page.evaluate(() => cellCentre('RectangleWdgt')), [300, 260]);
      await page.evaluate(() => { window.R = pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt)[0]; });
      const box = () => page.evaluate(() => R.position().subtract(pg().position()).toString() + ' ' + R.extent().toString());
      if (MODE === 'wire') {
        await page.evaluate(() => { window.S = new SliderWdgt(1, 400, 150); world.add(S); S.setBounds(new Rectangle(900, 200, 920, 420)); S.wirePinTo(R, 'width'); S.setValue(60); });
        await frames(page, 8);
        console.log('1. a slider wired to the rectangle\'s width, set to 60: ' + await box());
        await page.evaluate(() => { slides.setExtent(new Point(702, 520)); }); await frames(page, 8);
        console.log('2. the window made 2 px wider (its page lays what it holds again): ' + await box() + ' | the slider says ' + await page.evaluate(() => S.value));
      } else {
        await page.evaluate(() => { R.showResizeAndMoveHandlesAndLayoutAdjusters(); }); await frames(page, 6);
        for (let i = 1; i <= 3; i++) {
          const h = await page.evaluate(() => handleCentre(R, 'resizeBothDimensionsHandle'));
          await drag(page, h, [h[0] - 400, h[1] - 300]);
          console.log(i + '. the corner handle dragged far up and left: ' + await box() + await page.evaluate(() => log_()));
        }
        await chord(page, false); console.log('4. Cmd+Z: ' + await box() + await page.evaluate(() => log_()));
        await chord(page, false); console.log('5. Cmd+Z: ' + await box() + await page.evaluate(() => log_()));
        await chord(page, false); console.log('6. Cmd+Z: ' + await box() + await page.evaluate(() => log_()));
      }
    }
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
