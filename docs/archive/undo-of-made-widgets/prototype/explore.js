'use strict';
// What a Slides window holds: its page, its toolbars, the cells a person drags a widget out of, the creators.
//   cd Fizzygum-tests && perl -e 'alarm shift; exec @ARGV' 300 node .scratch/undo-of-made-widgets/explore.js
const { path, launch, protoPage, frames, shot } = require('./proto-lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: false });
    const facts = await page.evaluate(() => {
      const P = (x, y) => new Point(x, y);
      const out = {};
      const slides = world.openFrameWith(new SlideWdgt, P(700, 520), P(40, 60));
      window.slides = slides;
      return out;
    });
    await frames(page, 6);
    const more = await page.evaluate(() => {
      const out = {};
      const slides = window.slides;
      const lines = [];
      (function walk(w, depth) {
        const tl = w.localPointToScreen ? w.localPointToScreen(w.position()) : w.position();
        lines.push('  '.repeat(depth) + w.constructor.name + ' @' + Math.round(tl.x) + ',' + Math.round(tl.y) + ' ' + w.width() + 'x' + w.height() + (w.isTemplate ? ' TEMPLATE' : '') + (w.glassBoxItem ? ' item=' + (w.glassBoxItem() && w.glassBoxItem().constructor.name) : ''));
        if (depth < 6) for (const c of w.children) walk(c, depth + 1);
      })(slides, 0);
      out.tree = lines.slice(0, 140);
      out.pageClass = slides.workpiece().constructor.name;
      out.pageTakesMarks = slides.workpiece().takesMarks();
      out.worldChildren = world.children.map((c) => c.constructor.name);
      return out;
    });
    console.log(more.tree.join('\n'));
    console.log(JSON.stringify({ pageClass: more.pageClass, pageTakesMarks: more.pageTakesMarks, worldChildren: more.worldChildren }, null, 1));
    await shot(page, path.join(__dirname, 'out', 'explore.png'));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });
