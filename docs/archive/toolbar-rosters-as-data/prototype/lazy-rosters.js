'use strict';
// lazy-rosters.js -- WHAT A TOOLBAR OFFERS WHILE A PART IS ABSENT (the toolbar-rosters-as-data plan, U2). On index.html,
// where the maps and the plots load only when asked for, it brings in the authoring part alone and lists the creators
// of the Slides, Dashboards and Super toolbars by their hover words, then brings in the maps and lists them again, then
// the plots. A creator stands only for a product on offer: a toolbar built while a part is absent offers none of that
// part's products, and offers them once the part is in. The lines are the same before the plan and after it (a creator
// is named by its hover words, never by its class), so one run on each build and a diff is the check.
//   node lazy-rosters.js [--build=/abs/Fizzygum-builds/latest]
// A measurement, not a gate: exit 0 always.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage(); const errors = [];
  page.on('pageerror', (e) => errors.push(String(e.message).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  const lines = await page.evaluate(async () => {
    const out = [];
    const here = () => 'the maps part is ' + (typeof SimpleWorldMapIconWdgt !== 'undefined' ? 'IN' : 'absent') + ', the plots part is ' + (typeof PlotWithAxesWdgt !== 'undefined' ? 'IN' : 'absent');
    const offered = (toolbarClassName) => { const t = new window[toolbarClassName](); const words = [];
      const walk = (w) => { if (w instanceof CreatorButtonWdgt) words.push(String(w.toolTipMessage).replace(/\n/g, ' ')); (w.children || []).forEach(walk); }; walk(t); t.fullDestroy(); return words; };
    const list = () => { for (const name of ['SlidesToolbarWdgt', 'DashboardsToolbarWdgt', 'SuperToolbarWdgt']) { const words = offered(name); out.push('  ' + name + ' offers ' + words.length + ': ' + words.join(' | ')); } };
    out.push('at boot: the authoring part is ' + (typeof ToolbarWdgt !== 'undefined' ? 'IN' : 'absent') + ', ' + here());
    await world.parts.whenAllLoaded(['authoring'], () => 0);
    out.push('the authoring part brought in: ' + here()); list();
    await world.parts.whenAllLoaded(['maps'], () => 0);
    out.push('the maps brought in: ' + here()); list();
    await world.parts.whenAllLoaded(['plots'], () => 0);
    out.push('the plots brought in: ' + here()); list();
    return out;
  });
  for (const l of lines) console.log(l);
  console.log('page errors: ' + (errors.length ? errors.join(' | ') : 'none'));
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
