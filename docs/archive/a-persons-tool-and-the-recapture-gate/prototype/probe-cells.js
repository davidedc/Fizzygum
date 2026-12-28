'use strict';
// WHAT THE CELLS OF A TOOLBAR OF A PERSON'S OWN SHOW, and the overflow menu's rows.  node probe-cells.js [--build=…] [--dpr=N] --out=NAME
const L = require('./lib.js');
(async () => {
  const b = await L.launch(); const page = await L.openPage(b); const D = +L.arg('dpr', '1');
  // what a cell shows of each kind, at three times its size
  await page.evaluate(async () => { world.children.slice().forEach((c) => c.fullDestroy()); if (world.isDevMode) world.toggleDevMode(); const tb = new ToolbarWdgt();
    const mks = [() => { const f = new FrameWdgt(new SlideWdgt()); f._applyExtent(new Point(460, 400)); return f; }, () => { const f = new FrameWdgt(new DocumentWdgt()); f._applyExtent(new Point(420, 300)); return f; }, () => ProductCatalog.make(AuthoringProducts, 'calculating node'), () => { const f = new FrameWdgt(new SimpleSpreadsheetWdgt()); f._applyExtent(new Point(420, 260)); return f; }, () => ProductCatalog.make(PlotProducts, Object.keys(PlotProducts.rows())[0]), () => ProductCatalog.make(AuthoringProducts, 'color palette'),
      () => { const t = TextWdgt.textBox('my own words'); t._applyExtent(new Point(150, 75)); return t; }, () => new SimpleTextWdgt('A plain text of my own'), () => { const l = new ListWdgt(['one', 'two', 'three']); l._applyExtent(new Point(140, 90)); return l; }, () => { const h = new HeartIconWdgt(); h._applyExtent(new Point(140, 140)); return h; }, () => ProductCatalog.make(AuthoringProducts, 'slider node'), () => ProductCatalog.make(AuthoringProducts, 'external link'), () => new RectangleWdgt(new Point(120, 70)), () => { const w = new SpeechBubbleWdgt(); w._applyExtent(new Point(300, 200)); return w; }];
    for (const m of mks) tb.contents.add(m()); window.w2 = world.openFrameHuggingPayload(tb, new Point(100, 60)); await frames(30); w2.setExtent(new Point(260, 420)); await frames(20);
    const tb2 = new ToolbarWdgt(); for (const m of mks) tb2.contents.add(m()); window.w3 = world.openFrameHuggingPayload(tb2, new Point(500, 60)); await frames(10); w3.setExtent(new Point(130, 200)); await frames(20); });
  await page.evaluate(async () => { const c = w3.contents.contents.overflowChevron; world.hand._applyMoveTo && 0; c.actOnClick(); await frames(20); const m = world.children.filter((x) => x instanceof MenuWdgt)[0]; if (m) { m._applyMoveTo(new Point(660, 60)); await frames(20); } });
  await page.setViewport({ width: 1600, height: 880, deviceScaleFactor: 1 });
  await page.screenshot({ path: L.OUT + '/cells-' + L.arg('out', 'today') + '.png', clip: { x: 90, y: 50, width: 800, height: 700 } });
  console.log(await page.evaluate(() => all(w2, (x) => x instanceof GlassBoxBottomWdgt).map((c) => JSON.stringify(c.lid && c.lid.toolTipMessage)).join('\n')));
  console.log('errors:', page.errors.join(' | ') || 'none'); await b.close();
})().catch((e) => { console.log('PROBE FAILED', e.stack); process.exit(0); });
