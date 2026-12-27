'use strict';
// WHAT A PIECE OF ART IS CALLED, AND WHAT ITS CELL IS: for the Slides and the Dashboards toolbar of a build, each
// cell that is not a glyph creator's: the class of its lid, the words a resting pointer is told, the label its
// overflow row carries (asked of the real menu: the toolbar stands in a short window, so every cell but the first
// is behind the chevron), and what a click on it gives.
//   node probe-art-names.js [--build=/abs/Fizzygum-builds/latest]
// A measurement, not a gate: exit 0 always.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage(); const errors = [];
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  console.log('the build: ' + BUILD);
  const out = await page.evaluate(async () => {
    await world.parts.ensureAllLoaded(['authoring', 'maps', 'plots']);
    const lines = [];
    const frame = () => new Promise((res) => requestAnimationFrame(() => requestAnimationFrame(res)));
    for (const Bar of [SlidesToolbarWdgt, DashboardsToolbarWdgt]) {
      const toolbar = new Bar();
      const win = world.openFrameHuggingPayload(toolbar, new Point(300, 10));
      win.setExtent(new Point(win.width(), 160)); await frame();
      const cells = toolbar.contents.childrenNotHandlesNorCarets().filter((c) => c instanceof GlassBoxBottomWdgt);
      const art = cells.filter((c) => !(c.glassBoxItem() instanceof CreatorButtonWdgt));
      // the overflow menu's rows, as the chevron builds them
      let chevron; const walk = (w) => { if (!chevron && w instanceof OverflowChevronButtonWdgt) chevron = w; (w.children || []).forEach(walk); }; walk(win);
      // the real chevron's click, its rows read as it adds them (label, cell)
      const rows = new Map(); const add = MenuWdgt.prototype.addMenuItem;
      MenuWdgt.prototype.addMenuItem = function (label, target, action, opts) { if (opts && opts.arg1) rows.set(opts.arg1, label); return add.apply(this, arguments); };
      const before = new Set(world.children);
      try { chevron.actOnClick(); } finally { MenuWdgt.prototype.addMenuItem = add; }
      await frame();
      world.children.filter((c) => !before.has(c)).forEach((m) => m.fullDestroy());
      const labelOf = (cell) => rows.has(cell) ? rows.get(cell) : '(shown)';
      lines.push(Bar.name + ': ' + cells.length + ' cells, ' + art.length + ' of art; ' + rows.size + ' behind the chevron in a window 160 tall');
      for (const cell of art) {
        const lid = cell.lid; const pic = cell.glassBoxItem();
        const b = new Set(world.children); (cell.thumbnailClickReceiver()).activated(); await frame();
        const made = world.children.filter((c) => !b.has(c));
        lines.push('  ' + pic.constructor.name + ' | lid ' + (lid ? lid.constructor.name : 'none') + ' | hover ' + JSON.stringify(lid ? lid.toolTipMessage : pic.toolTipMessage) + ' | overflow row ' + JSON.stringify(labelOf(cell)) +
          ' | a click gives ' + made.map((m) => m.constructor.name + ' ' + m.width() + 'x' + m.height()).join(', '));
        made.forEach((m) => m.fullDestroy());
      }
      win.fullDestroy(); await frame();
    }
    return lines;
  });
  out.forEach((l) => console.log(l));
  console.log('errors: ' + (errors.length ? errors.slice(0, 4).join(' | ') : 'none'));
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
