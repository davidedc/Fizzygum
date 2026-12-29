'use strict';
// A FILE SAVED BEFORE THIS PLAN, OPENED AFTER IT: a Docs Maker (its text toolbar docked: ten property tools, each
// an instance of a class this arc removes), a sheet's window (twelve) and a paint window (an undo and a redo cell),
// each saved as a widget file, and a world snapshot showing the three, saved by one build and opened by another.
//   node probe-old-file.js --save=/abs/file.json --build=/abs/Fizzygum-builds/latest     (the build before)
//   node probe-old-file.js --load=/abs/file.json --build=/abs/Fizzygum-builds/latest     (the build after)
// A measurement, not a gate: exit 0 always.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const SAVE = arg('save', ''), LOAD = arg('load', ''), BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const open = async (browser) => {
  const page = await browser.newPage(); page.errors = [];
  page.on('pageerror', (e) => page.errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') page.errors.push(m.text().slice(0, 300)); });
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  return page;
};
// the classes of the tools standing in the page's tool cells, counted
const TOOLS = () => {
  const t = {}; const walk = (w) => {
    if (w instanceof GlassBoxBottomWdgt) { const tool = w.glassBoxItem && w.glassBoxItem(); const k = tool ? tool.constructor.name : 'nothing'; t[k] = (t[k] || 0) + 1; }
    (w.children || []).forEach(walk); }; walk(world); return JSON.stringify(t);
};
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  console.log('the build: ' + BUILD);
  if (SAVE) {
    const page = await open(browser);
    const saved = await page.evaluate(async () => {
      await world.parts.ensureAllLoaded(['authoring', 'spreadsheet']);
      const topWindows = () => new Set(world.children.filter((c) => c.isFrame && c.isFrame()));
      const opened = (open) => { const before = topWindows(); open(); return [...topWindows()].find((w) => !before.has(w)); };
      const docs = world.openFrameWith(new DocumentWdgt(), new Point(700, 330), new Point(60, 60));
      const sheet = opened(() => (new SpreadsheetApp()).launch());
      const paint = opened(() => (new FizzyPaintApp()).launch());
      await new Promise((res) => setTimeout(res, 500));
      return { widgetFiles: { 'a Docs Maker': docs.serialize(), "a sheet's window": sheet.serialize(), 'a paint window': paint.serialize() }, worldFile: world.serializeWorldSnapshot() };
    });
    fs.writeFileSync(SAVE, JSON.stringify(saved));
    console.log("SAVED a Docs Maker, a sheet's window and a paint window, each with its docked toolbar; the tools in their cells: " + await page.evaluate(TOOLS));
    console.log('  errors: ' + (page.errors.length ? page.errors.join(' | ') : 'none'));
    await page.close();
  }
  if (LOAD) {
    const files = JSON.parse(fs.readFileSync(LOAD, 'utf8'));
    for (const which of [...Object.keys(files.widgetFiles), 'world']) {
      const page = await open(browser);
      const before = await page.evaluate(() => world.children.length);
      const r = await page.evaluate(async (files, which) => {
        const out = { said: [] }; const inform = world.inform; world.inform = function (m) { out.said.push(String(m).replace(/\n/g, ' ').slice(0, 400)); };
        try { let answer;
          try { answer = which !== 'world' ? FileLoading.loadEnvelopeString(files.widgetFiles[which], new Point(300, 100)) : world.loadWorldSnapshot(files.worldFile, { skipConfirm: true }); } catch (e) { out.threw = String((e && e.message) || e).slice(0, 700); }
          if (answer && typeof answer.then === 'function') { try { await answer; } catch (e) { out.rejected = String((e && e.message) || e).slice(0, 400); } }
          await new Promise((res) => setTimeout(res, 500));
        } finally { world.inform = inform; }
        out.children = world.children.length;
        return out;
      }, files, which);
      console.log(`OPENED ${which !== 'world' ? 'the widget file of ' + which : 'the world snapshot showing the three'}: ` + (r.threw ? 'THREW: ' + r.threw : r.rejected ? 'REJECTED: ' + r.rejected : 'no error') + '; said to the person: ' + (r.said.length ? r.said.join(' || ') : 'nothing'));
      console.log('  desktop children before ' + before + ', after ' + r.children + '; the tools in cells: ' + await page.evaluate(TOOLS));
      console.log('  errors: ' + (page.errors.length ? page.errors.slice(0, 4).join(' | ') : 'none'));
      await page.close();
    }
  }
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
