'use strict';
// A FILE SAVED BEFORE THIS PLAN, OPENED AFTER IT: a Slides toolbar in a window of its own (five creators' cells and
// twenty pieces of art, each a picture under a copying lid) saved as a widget file and inside a world snapshot by one
// build, opened by another.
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
// every tool cell of the page: what stands in it, and what kind of lid lies over it
const CELLS = () => {
  const out = []; const walk = (w) => {
    if (w instanceof GlassBoxBottomWdgt) { const tool = w.glassBoxItem && w.glassBoxItem(); out.push((w.lid ? w.lid.constructor.name : 'no lid') + ' over ' + (tool ? tool.constructor.name : 'nothing')); }
    (w.children || []).forEach(walk); }; walk(world); return out;
};
const tally = (cells) => { const t = {}; cells.forEach((c) => { const k = c.replace(/ over (?!CreatorButtonWdgt).*/, ' over a picture'); t[k] = (t[k] || 0) + 1; }); return JSON.stringify(t); };
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  console.log('the build: ' + BUILD);
  if (SAVE) {
    const page = await open(browser);
    const saved = await page.evaluate(async () => {
      await world.parts.ensureAllLoaded(['authoring', 'maps']);
      const win = world.openFrameHuggingPayload(new SlidesToolbarWdgt(), new Point(20, 60));
      return { widgetFile: win.serialize(), worldFile: world.serializeWorldSnapshot() };
    });
    fs.writeFileSync(SAVE, JSON.stringify(saved));
    console.log('SAVED a Slides toolbar in its window; its cells: ' + tally(await page.evaluate(CELLS)));
    console.log('  errors: ' + (page.errors.length ? page.errors.join(' | ') : 'none'));
    await page.close();
  }
  if (LOAD) {
    const files = JSON.parse(fs.readFileSync(LOAD, 'utf8'));
    for (const which of ['widget', 'world']) {
      const page = await open(browser);
      const r = await page.evaluate(async (files, which) => {
        const out = { said: [] }; const inform = world.inform; world.inform = function (m) { out.said.push(String(m).replace(/\n/g, ' ').slice(0, 300)); };
        try { let answer;
          try { answer = which === 'widget' ? FileLoading.loadEnvelopeString(files.widgetFile, new Point(300, 100)) : world.loadWorldSnapshot(files.worldFile, { skipConfirm: true }); } catch (e) { out.threw = String((e && e.message) || e).slice(0, 300); }
          if (answer && typeof answer.then === 'function') { try { await answer; } catch (e) { out.rejected = String((e && e.message) || e).slice(0, 300); } }
          await new Promise((res) => setTimeout(res, 500));
        } finally { world.inform = inform; }
        return out;
      }, files, which);
      const cells = await page.evaluate(CELLS);
      console.log(`OPENED the ${which === 'widget' ? 'widget file' : 'world snapshot'}: ` + (r.threw ? 'THREW: ' + r.threw : r.rejected ? 'REJECTED: ' + r.rejected : 'no error') + '; said to the person: ' + (r.said.length ? r.said.join(' || ') : 'nothing'));
      console.log('  its cells: ' + tally(cells));
      // a click on the saved heart's cell (its lid's own click), and a fresh Slides toolbar's cells beside it
      const after = await page.evaluate(async () => {
        let heart; const walk = (w) => { if (!heart && w instanceof GlassBoxBottomWdgt && w.glassBoxItem && w.glassBoxItem() instanceof HeartIconWdgt) heart = w; (w.children || []).forEach(walk); }; walk(world);
        const before = new Set(world.children);
        heart.lid.activated();
        await new Promise((res) => setTimeout(res, 300));
        const made = world.children.filter((c) => !before.has(c));
        return { lid: heart.lid.constructor.name, words: String(heart.lid.toolTipMessage), made: made.map((c) => c.constructor.name + ' ' + c.width() + 'x' + c.height() + ' template=' + (c.isTemplate === true)) };
      });
      console.log('  a click on the saved heart cell (lid ' + after.lid + ', hover words ' + JSON.stringify(after.words) + ') gives: ' + after.made.join(', '));
      console.log('  errors: ' + (page.errors.length ? page.errors.slice(0, 4).join(' | ') : 'none'));
      await page.close();
    }
  }
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });
