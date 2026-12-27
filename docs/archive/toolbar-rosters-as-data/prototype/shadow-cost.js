'use strict';
// shadow-cost.js -- what one shadow repaint of an art-painting widget costs, by the routine as it stands at 64c67779 (a
// scratch the size of the DAMAGE) and by the plan's (a scratch the size of the WIDGET'S BOX): a world map at the size
// its creator gives it and stretched five times, a small damage and the whole widget, on both backends, at dpr 1 and 2.
// A third column: the box's scratch with only the damaged part blackened (HTMLCanvasElement.blackSilhouetteOfRect).
// It changes no source: the routines are functions of the page. A measurement, not a gate.
//   node shadow-cost.js [--build=/abs/Fizzygum-builds/latest]
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  for (const pageName of ['index-sw.html', 'index.html']) for (const dpr of [1, 2]) {
    const page = await browser.newPage();
    await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: dpr });
    await page.goto('file://' + path.join(BUILD, pageName) + '?intro=0', { waitUntil: 'load', timeout: 120000 });
    const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
    if (!boot.started) throw new Error(notStartedLine(boot));
    await page.evaluate(() => world.parts.whenAllLoaded(['maps'], () => 0));
    const rows = await page.evaluate(async () => {
      const fromTheDamage = function (aContext, al, at, w, h, appliedShadow, paintColoredArt) {
        const scratch = HTMLCanvasElement.createOfPhysicalDimensions(new Point(w, h)); const sctx = scratch.getContext('2d');
        sctx.translate(-al, -at); paintColoredArt(sctx); HTMLCanvasElement.blackenIntoSilhouetteInPlace(scratch, WorldWdgt.theme.shadowColor);
        aContext.save(); aContext.globalAlpha = appliedShadow.alpha; aContext.drawImage(scratch, 0, 0, w, h, al, at, w, h); aContext.restore(); };
      const fromTheBox = function (aContext, al, at, w, h, appliedShadow, paintColoredArt) {
        const cornerX = this.widget.left() * ceilPixelRatio, cornerY = this.widget.top() * ceilPixelRatio;
        const scratch = HTMLCanvasElement.createOfPhysicalDimensions(new Point(this.widget.width() * ceilPixelRatio, this.widget.height() * ceilPixelRatio)); const sctx = scratch.getContext('2d');
        sctx.translate(-cornerX, -cornerY); paintColoredArt(sctx); HTMLCanvasElement.blackenIntoSilhouetteInPlace(scratch, WorldWdgt.theme.shadowColor);
        aContext.save(); aContext.globalAlpha = appliedShadow.alpha; aContext.drawImage(scratch, al - cornerX, at - cornerY, w, h, al, at, w, h); aContext.restore(); };
      const fromTheBoxDamageBlackened = function (aContext, al, at, w, h, appliedShadow, paintColoredArt) {
        const cornerX = this.widget.left() * ceilPixelRatio, cornerY = this.widget.top() * ceilPixelRatio;
        const scratch = HTMLCanvasElement.createOfPhysicalDimensions(new Point(this.widget.width() * ceilPixelRatio, this.widget.height() * ceilPixelRatio)); const sctx = scratch.getContext('2d');
        sctx.translate(-cornerX, -cornerY); paintColoredArt(sctx);
        const silhouette = HTMLCanvasElement.blackSilhouetteOfRect(scratch, new Rectangle(al - cornerX, at - cornerY, al - cornerX + w, at - cornerY + h), WorldWdgt.theme.shadowColor);
        aContext.save(); aContext.globalAlpha = appliedShadow.alpha; aContext.drawImage(silhouette, 0, 0, w, h, al, at, w, h); aContext.restore(); };
      const target = HTMLCanvasElement.createOfPhysicalDimensions(new Point(1920 * ceilPixelRatio, 880 * ceilPixelRatio)).getContext('2d');
      const out = [];
      for (const [label, extent] of [['240x125 (its creator\'s)', new Point(240, 125)], ['1200x625 (stretched)', new Point(1200, 625)]]) {
        const map = new SimpleWorldMapIconWdgt(Color.create(183, 183, 183)); world.add(map); map.setExtent(extent); map.moveTo(new Point(100, 100));
        await new Promise((r) => setTimeout(r, 400));
        const a = map.appearance, L = map.left() * ceilPixelRatio, T = map.top() * ceilPixelRatio, W = map.width() * ceilPixelRatio, H = map.height() * ceilPixelRatio;
        for (const [what, al, at, w, h] of [['a 24x24 damage', L + Math.round(W / 2), T + Math.round(H / 2), 24 * ceilPixelRatio, 24 * ceilPixelRatio], ['the whole widget', L, T, W, H]]) {
          const time = (routine) => { const art = (sctx) => a._paintColoredIcon(sctx, al, at, w, h); const n = 30; for (let i = 0; i < 3; i++) routine.call(a, target, al, at, w, h, { alpha: 0.2 }, art);
            const t0 = performance.now(); for (let i = 0; i < n; i++) routine.call(a, target, al, at, w, h, { alpha: 0.2 }, art); return (performance.now() - t0) / n; };
          const before = time(fromTheDamage), after = time(fromTheBox), third = time(fromTheBoxDamageBlackened);
          out.push(`${label} | ${what} | scratch of the damage ${before.toFixed(2)} ms | scratch of the box ${after.toFixed(2)} ms | scratch of the box, the damage alone blackened ${third.toFixed(2)} ms`);
        }
        map.fullDestroy();
      }
      return out;
    });
    for (const r of rows) console.log(`${pageName === 'index.html' ? 'native  ' : 'SWCanvas'} dpr ${dpr} | ${r}`);
    await page.close();
  }
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
