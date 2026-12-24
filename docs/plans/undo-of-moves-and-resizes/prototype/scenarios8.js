'use strict';
// SCENARIOS 8: THE ORDER, SEEN. Two rectangles of two colours that overlap; the back one dragged (it comes to the
// front), Cmd+Z (back in place and behind again), Shift+Cmd+Z; a made widget undone and redone at its depth.
//   node .scratch/undo-of-moves-and-resizes/scenarios8.js [order=false]
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const OPTS = {};
for (const a of process.argv.slice(2)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const TAG = OPTS.order === false ? 'order-out' : 'order-in';
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('OPTS: ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate((opts) => {
      Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.pg = () => slides.workpiece();
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.order = () => pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt).map((c) => (c === RED ? 'red' : 'blue') + '@' + c.position().subtract(pg().position()).toString()).join(', ');
      // what shows at a point both rectangles cover when both stand at their first places
      window.shows = (x, y) => { const d = world.worldCanvasContext.getImageData(x * ceilPixelRatio, y * ceilPixelRatio, 1, 1).data; return d[0] > 150 && d[2] < 100 ? 'red' : (d[2] > 150 && d[0] < 100 ? 'blue' : 'rgb(' + d[0] + ',' + d[1] + ',' + d[2] + ')'); };
    }, OPTS);
    await frames(page, 8);
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [300, 260]);
    await page.evaluate(() => { window.BLUE = pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt)[0]; BLUE.setColor(new Color(40, 60, 230)); });
    await drag(page, cell, [380, 320]);
    await page.evaluate(() => { window.RED = pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt && c !== BLUE)[0]; RED.setColor(new Color(230, 50, 40)); });
    await click(page, [660, 480]);     // the bare page: no ring over the two
    const say = async (label, name) => { await frames(page, 6); console.log(label + '\n   back to front: ' + await page.evaluate(() => order()) + ' | at (330, 290) the screen shows ' + await page.evaluate(() => shows(330, 290)) + ' | log=' + await page.evaluate(() => JSON.stringify(Proto.log.splice(0)))); if (name) await shot(page, path.join(OUT, 's8-' + TAG + '-' + name + '.png')); };
    await say('0. blue made, then red over its corner', '0');
    await drag(page, [215, 205], [430, 420]);
    await say('1. blue dragged by its corner down and right: it comes to the front', '1-moved');
    await click(page, [660, 480]);
    await chord(page, false);
    await say('2. a click on the bare page, Cmd+Z', '2-undone');
    await chord(page, true);
    await say('3. Shift+Cmd+Z', '3-redone');
    await chord(page, false);
    await say('4. Cmd+Z');
    await chord(page, false);
    await say('5. Cmd+Z: red, the newest made, to the bin');
    await chord(page, false);
    await say('6. Cmd+Z: blue to the bin');
    await chord(page, true);
    await say('7. Shift+Cmd+Z: blue back');
    await chord(page, true);
    await say('8. Shift+Cmd+Z: red back', '8-both-back');
    await chord(page, true);
    await say('9. Shift+Cmd+Z: blue moved again', '9');
    await chord(page, false); await chord(page, false);
    await say('10. Cmd+Z twice: blue back in place, red to the bin');
    await chord(page, true);
    await say('11. Shift+Cmd+Z: red back, in front of blue', '11');
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
